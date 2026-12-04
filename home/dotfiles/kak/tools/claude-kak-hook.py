#!/usr/bin/env python3
"""Claude Code hook -> kakoune.

Registered (async) for PreToolUse on Read|Grep|Glob|Bash and PostToolUse on
Edit|Write|MultiEdit|NotebookEdit in ~/.claude/settings.json. Does nothing
unless Claude was started from kak with `- a`, which sets KAK_CLAUDE_SESSION.

- reads / searches / commands -> one-line notification in your kak window
- writes -> the "claude" follow window opens the file, reloads it and selects
  the changed lines
"""
import json
import os
import subprocess
import sys


def q(s: str) -> str:
    return "'" + str(s).replace("'", "''") + "'"


def short(path: str) -> str:
    cwd = os.getcwd()
    if path == cwd:
        return "."
    return os.path.relpath(path, cwd) if path.startswith(cwd + os.sep) else path


def changed_range(tool: str, inp: dict) -> tuple[int, int]:
    """(first line, line count) of the text Claude just wrote, best effort."""
    path = inp.get("file_path", "")
    if tool == "Write":
        return 1, 0
    if tool == "MultiEdit":
        edits = inp.get("edits") or [{}]
        new = edits[0].get("new_string", "")
    else:
        new = inp.get("new_string", "")
    try:
        text = open(path, encoding="utf-8", errors="replace").read()
    except OSError:
        return 1, 0
    idx = text.find(new) if new else -1
    if idx < 0:
        return 1, 0
    return text.count("\n", 0, idx) + 1, new.count("\n") + (0 if new.endswith("\n") else 1)


def main():
    session = os.environ.get("KAK_CLAUDE_SESSION")
    if not session:
        return
    ev = json.load(sys.stdin)
    tool, inp = ev.get("tool_name", ""), ev.get("tool_input") or {}

    if ev.get("hook_event_name") == "PreToolUse":
        if tool == "Read":
            msg = f"reads {short(inp.get('file_path', ''))}"
        elif tool == "Grep":
            msg = f"greps “{inp.get('pattern', '')}”" + (f" in {short(inp['path'])}" if inp.get("path") else "")
        elif tool == "Glob":
            msg = f"globs {inp.get('pattern', '')}"
        elif tool == "Bash":
            cmd = (inp.get("command") or "").strip().splitlines()[0:1]
            msg = "runs " + (cmd[0][:80] if cmd else "")
        else:
            return
        msg = msg.replace("\\", "\\\\").replace("{", "\\{")  # kak markup
        cmd = f"claude-notify {q(msg)}"
    else:
        path = inp.get("file_path") or inp.get("notebook_path")
        if not path:
            return
        line, count = changed_range(tool, inp)
        cmd = f"claude-show {q(path)} {line} {count} {q(short(path))}"

    subprocess.run(["kak", "-p", session], input=cmd.encode(), timeout=5,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass  # never get in Claude's way
