import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Sleep when you're away and the laptop isn't working.
//   1. No input for `idleMinutes` (Wayland's idle protocol, so it works on Hyprland and sway;
//      idle inhibitors count as activity: a playing video keeps it awake).
//   2. scripts/busy.py samples 10 s: a busy process, CPU, a GPU job, network, disk or audio.
//      Busy: ask again every `recheckSeconds` while you're still away.
//   3. Quiet: a notification, and `graceSeconds` later, if you're still away and it's still
//      quiet, `systemctl suspend`. Any input cancels it.
// IPC (qs -c rune ipc call idle …): status, keepAwake (toggle: never sleep on idle).
// Decisions go to the bar's log: qs log -c rune | grep idle
Scope {
    id: root

    property real idleMinutes: 15
    property int recheckSeconds: 60
    property int graceSeconds: 60
    property bool keepAwake: false
    property bool dryRun: false          // log instead of suspending (for testing)

    property string state: "active"     // active | checking | busy | warning
    property string why: ""             // what was busy, last check
    property bool armed: false          // the next quiet check suspends

    function log(msg) { console.info("idle: " + msg) }

    function check() {
        if (!monitor.isIdle || keepAwake || probe.running) return;
        state = "checking";
        probe.running = true;
    }

    function result(text) {
        if (!monitor.isIdle || keepAwake) return;          // you came back meanwhile
        let r;
        try { r = JSON.parse(text) } catch (e) { r = { busy: true, reasons: ["busy.py failed"] } }
        if (r.busy) {
            why = r.reasons.join("; ");
            if (state !== "busy" || armed) log("busy, staying awake: " + why);
            if (armed) notify("Staying awake", why, 4000);
            state = "busy"; armed = false;
            recheck.restart();
        } else if (armed) {
            log("still quiet, suspending");
            state = "active"; armed = false;
            if (!dryRun) Quickshell.execDetached(["systemctl", "suspend"]);
            recheck.restart();                              // woken without input: try again later
        } else {
            log("quiet; sleeping in " + graceSeconds + " s unless there's input");
            state = "warning"; armed = true; why = "";
            notify("Sleeping in " + graceSeconds + " s", "Move the mouse or press a key to stay awake.",
                   graceSeconds * 1000);
            grace.restart();
        }
    }

    function wake() {
        recheck.stop(); grace.stop();
        if (state === "warning") {
            log("input, sleep cancelled");
            notify("Staying awake", "", 1200);
        }
        state = "active"; armed = false;
    }

    function notify(title, body, ms) {
        Quickshell.execDetached(["notify-send", "-a", "Sleep", "-u", "low", "-i", "system-suspend",
                                 "-t", String(ms), "-h", "string:x-dunst-stack-tag:idle-sleep",
                                 title, body]);
    }

    IdleMonitor {
        id: monitor
        timeout: Math.round(root.idleMinutes * 60)
        respectInhibitors: true
        enabled: !root.keepAwake
        onIsIdleChanged: isIdle ? root.check() : root.wake()
    }

    Process {
        id: probe
        command: ["python3", Quickshell.shellDir + "/scripts/busy.py"]
        stdout: StdioCollector { onStreamFinished: root.result(text) }
    }

    Timer { id: recheck; interval: root.recheckSeconds * 1000; onTriggered: root.check() }
    Timer { id: grace; interval: root.graceSeconds * 1000; onTriggered: root.check() }

    IpcHandler {
        target: "idle"
        function status(): string {
            return (root.keepAwake ? "keep-awake on; " : "") + root.state
                 + (root.why ? " (" + root.why + ")" : "")
                 + (monitor.isIdle ? ", away" : ", in use");
        }
        function settings(): string {
            return "idle " + root.idleMinutes + " min (" + monitor.timeout + " s), recheck " + root.recheckSeconds
                 + " s, grace " + root.graceSeconds + " s" + (root.dryRun ? ", dry run" : "");
        }
        function keepAwake(): string {
            root.keepAwake = !root.keepAwake;
            if (root.keepAwake) root.wake();
            root.log("keep awake " + (root.keepAwake ? "on" : "off"));
            root.notify(root.keepAwake ? "Keep awake: on" : "Keep awake: off",
                        root.keepAwake ? "Won't sleep when idle." : "Sleeps after " + root.idleMinutes + " min idle.", 2000);
            return root.keepAwake ? "on" : "off";
        }
    }
}
