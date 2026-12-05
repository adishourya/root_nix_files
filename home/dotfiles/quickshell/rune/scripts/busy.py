#!/usr/bin/env python3
"""Is the laptop doing real work? Idle.qml asks before it suspends.

Samples for SAMPLE seconds, then prints one JSON line and exits 0 when something heavy is
running (with the reasons), 1 when it's quiet:

    {"busy": true, "reasons": ["python3 at 98% of a core", "nvidia compute: python3"]}

Heavy means any of: one process over PROC_CPU of a core, the whole CPU over TOTAL_CPU,
NVIDIA use over GPU_UTIL, network over NET_BPS, disk over DISK_BPS,
or one process holding GPU_MEM of it, or audio playing. A powered-down dGPU isn't woken to ask. `busy.py -v` prints it readably.
"""
import glob
import json
import os
import re
import subprocess
import sys
import time

SAMPLE = 10            # seconds
PROC_CPU = 50          # % of one core, for a single process
TOTAL_CPU = 30         # % of the whole CPU
GPU_UTIL = 50          # % NVIDIA utilisation (an idle desktop on the dGPU reads ~20%)
GPU_MEM = 1536         # MiB held by one process: a real job (desktop apps hold 300-600)
NET_BPS = 1_000_000    # bytes/s, in + out, all interfaces but lo
DISK_BPS = 5_000_000   # bytes/s, read + write, whole disks

TICK = os.sysconf("SC_CLK_TCK")
WHOLE_DISK = re.compile(r"^(nvme\d+n\d+|sd[a-z]+|vd[a-z]+|mmcblk\d+)$")


def cpu_total():
    with open("/proc/stat") as f:
        v = [int(x) for x in f.readline().split()[1:]]
    idle = v[3] + v[4]                      # idle + iowait
    return sum(v), idle


def proc_times():
    out = {}
    for d in glob.glob("/proc/[0-9]*"):
        try:
            with open(d + "/stat") as f:
                s = f.read()
        except OSError:
            continue
        # comm is in parentheses and may contain spaces
        comm = s[s.index("(") + 1:s.rindex(")")]
        rest = s[s.rindex(")") + 2:].split()
        out[int(d[6:])] = (comm, int(rest[11]) + int(rest[12]))   # utime + stime
    return out


def net_bytes():
    total = 0
    with open("/proc/net/dev") as f:
        for line in f.readlines()[2:]:
            name, data = line.split(":", 1)
            if name.strip() == "lo":
                continue
            v = data.split()
            total += int(v[0]) + int(v[8])
    return total


def disk_bytes():
    total = 0
    with open("/proc/diskstats") as f:
        for line in f:
            v = line.split()
            if WHOLE_DISK.match(v[2]):
                total += (int(v[5]) + int(v[9])) * 512    # sectors read + written
    return total


def nvidia():
    """Reasons the NVIDIA GPU is busy; [] if it's idle, absent or asleep."""
    for info in glob.glob("/proc/driver/nvidia/gpus/*/information"):
        addr = os.path.basename(os.path.dirname(info)).lower()
        try:
            with open(f"/sys/bus/pci/devices/{addr}/power/runtime_status") as f:
                if f.read().strip() == "suspended":
                    return []               # asleep: nothing runs on it, don't wake it
        except OSError:
            pass
    if not glob.glob("/proc/driver/nvidia/gpus/*"):
        return []
    reasons = []
    try:
        # Everything drawing on the dGPU is listed as a compute app; only big ones count.
        rows = subprocess.run(
            ["nvidia-smi", "--query-compute-apps=pid,used_memory", "--format=csv,noheader,nounits"],
            capture_output=True, text=True, timeout=10).stdout.splitlines()
        jobs = []
        for row in rows:
            pid, mem = [x.strip() for x in row.split(",")]
            if mem.isdigit() and int(mem) >= GPU_MEM:
                try:
                    with open(f"/proc/{pid}/comm") as f:
                        jobs.append(f"{f.read().strip()} ({int(mem) / 1024:.1f} GiB)")
                except OSError:
                    jobs.append(f"pid {pid} ({int(mem) / 1024:.1f} GiB)")
        if jobs:
            reasons.append("GPU job: " + ", ".join(jobs))
        util = subprocess.run(
            ["nvidia-smi", "--query-gpu=utilization.gpu", "--format=csv,noheader,nounits"],
            capture_output=True, text=True, timeout=10).stdout.split()
        if util and int(util[0]) >= GPU_UTIL:
            reasons.append(f"GPU at {util[0]}%")
    except (OSError, subprocess.SubprocessError, ValueError):
        pass
    return reasons


def audio():
    """Apps playing sound (paused streams are corked and don't count)."""
    try:
        streams = json.loads(subprocess.run(
            ["pactl", "-f", "json", "list", "sink-inputs"],
            capture_output=True, text=True, timeout=5).stdout or "[]")
    except (OSError, subprocess.SubprocessError, ValueError):
        return []
    playing = [s.get("properties", {}).get("application.name", "something")
               for s in streams if not s.get("corked", False)]
    return ["audio playing: " + ", ".join(sorted(set(playing)))] if playing else []


def main():
    t0, i0 = cpu_total()
    p0, n0, d0 = proc_times(), net_bytes(), disk_bytes()
    time.sleep(SAMPLE)
    t1, i1 = cpu_total()
    p1, n1, d1 = proc_times(), net_bytes(), disk_bytes()

    reasons = []
    total = 100 * (1 - (i1 - i0) / max(1, t1 - t0))
    if total >= TOTAL_CPU:
        reasons.append(f"CPU at {total:.0f}%")

    me = os.getpid()
    heavy = []
    for pid, (comm, t) in p1.items():
        if pid == me or pid not in p0:
            continue
        pct = 100 * (t - p0[pid][1]) / TICK / SAMPLE
        if pct >= PROC_CPU:
            heavy.append((pct, comm))
    for pct, comm in sorted(heavy, reverse=True)[:3]:
        reasons.append(f"{comm} at {pct:.0f}% of a core")

    net = (n1 - n0) / SAMPLE
    if net >= NET_BPS:
        reasons.append(f"network at {net / 1e6:.1f} MB/s")
    disk = (d1 - d0) / SAMPLE
    if disk >= DISK_BPS:
        reasons.append(f"disk at {disk / 1e6:.1f} MB/s")

    reasons += nvidia() + audio()

    busy = bool(reasons)
    if "-v" in sys.argv:
        print("busy: " + "; ".join(reasons) if busy else
              f"quiet (CPU {total:.0f}%, net {net / 1e3:.0f} kB/s, disk {disk / 1e3:.0f} kB/s)")
    else:
        print(json.dumps({"busy": busy, "reasons": reasons}))
    sys.exit(0 if busy else 1)


if __name__ == "__main__":
    main()
