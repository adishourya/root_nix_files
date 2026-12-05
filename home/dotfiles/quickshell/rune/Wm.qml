pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.I3

// The compositor the bar runs under, Umbriel, Hyprland or sway, and the little the bar asks of
// it: the focused screen, each screen's workspaces, switching workspace. Everything else in the
// bar is plain Wayland (layer-shell, foreign-toplevel), the same on all of them.
Singleton {
    id: root

    readonly property bool umbriel: (Quickshell.env("XDG_CURRENT_DESKTOP") ?? "") === "umbriel"
    readonly property bool sway: !umbriel && (Quickshell.env("SWAYSOCK") ?? "") !== ""
    readonly property bool hyprland: !umbriel && !sway

    // Umbriel: its event stream (`umbriel subscribe`), one JSON object a line; every event
    // carries the whole list, so each line replaces what was there.
    property var umbrielWorkspaces: []
    property var umbrielOutputs: []

    Process {
        id: umbrielEvents
        running: root.umbriel
        command: ["umbriel", "subscribe", "workspaces,outputs"]
        stdout: SplitParser {
            onRead: line => {
                let e;
                try { e = JSON.parse(line); } catch (err) { return; }
                if (e.event === "workspaces") root.umbrielWorkspaces = e.data ?? [];
                else if (e.event === "outputs") root.umbrielOutputs = e.data ?? [];
            }
        }
        // the compositor restarted or the stream dropped: listen again
        onExited: if (root.umbriel) umbrielRetry.start()
    }
    Timer { id: umbrielRetry; interval: 1000; onTriggered: umbrielEvents.running = true }

    Process { id: umbrielMsg }

    // The output with the keyboard focus (the launcher opens there).
    readonly property string focusedScreen: umbriel ? (umbrielOutputs.find(o => o.focused)?.name ?? "")
                                          : sway ? (I3.focusedMonitor?.name ?? "")
                                          : (Hyprland.focusedMonitor?.name ?? "")

    // `screen`'s workspaces, by number: [{ id, active, urgent }], active = the one it shows.
    // Umbriel's id is the workspace's 1-based position, which is what `workspace-switch` takes.
    function workspaces(screen) {
        if (umbriel) {
            return umbrielWorkspaces
                .filter(w => w.output === screen)
                .map(w => ({ id: w.index, active: w.active, urgent: w.urgent }))
                .sort((a, b) => a.id - b.id);
        }
        if (sway) {
            return I3.workspaces.values
                .filter(w => w.num > 0 && w.monitor?.name === screen)
                .map(w => ({ id: w.num, active: w.active, urgent: w.urgent }))
                .sort((a, b) => a.id - b.id);
        }
        const monitor = Hyprland.monitors.values.find(m => m.name === screen);
        return Hyprland.workspaces.values
            .filter(w => w.id > 0 && w.monitor?.name === screen)
            .map(w => ({ id: w.id, active: monitor?.activeWorkspace?.id === w.id, urgent: w.urgent }))
            .sort((a, b) => a.id - b.id);
    }

    function focusWorkspace(id) {
        if (umbriel) umbrielMsg.exec(["umbriel", "msg", "workspace-switch", String(id)]);
        else if (sway) I3.dispatch("workspace number " + id);
        else Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })");
    }
}
