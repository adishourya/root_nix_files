-- Keybindings, from ~/code/hyprland-rune/hypr/binds.lua (2026-12-05), for Hyprland on NixOS:
-- the rune bar's launcher became spotlight, media keys use playerctl, and the
-- rune bar / dunst keys (Super+Y files, Super+N notices) and the window screenshot are left out
-- until the new shell has its own. scripts/ holds volume, mic, brightness, keyboard light and
-- screenshots; each change shows a notification with a meter (scripts/osd.sh), which bongobar
-- replaces in place.
-- Bind descriptions mirror niri's hotkey-overlay titles.

---------------------
---- MY PROGRAMS ----
---------------------

local home        = os.getenv("HOME")
local terminal    = "trex"       -- from PATH (home/trex.nix here, /usr/bin on rune-linux)
local ghostty     = home .. "/.local/bin/ghostty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"
local scripts     = home .. "/.config/hypr/scripts"

local mod = "SUPER"
local function key(k) return mod .. " + " .. k end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end


------------------------------
---- APPS & LAUNCHERS --------
------------------------------

hl.bind(key("Return"), exec(terminal),                 { desc = "Open Terminal" })
-- spotlight (~/code/spotlight): apps, files in ~, calculator, dictionary, clipboard history.
-- hl.bind(key("D"),         exec("spotlight toggle apps"),      { desc = "Application Launcher" })
hl.bind(key("a"),     exec("spotlight toggle apps"),      { desc = "Application Launcher" })
hl.bind(key("t"), exec("spotlight toggle files"),  { desc = "Find File" })
-- hl.bind(key("equal"),     exec("spotlight toggle calc"),   { desc = "Calculator" })
hl.bind(key("q"),     exec("spotlight toggle calc"),   { desc = "Calculator" })
hl.bind(key("d"), exec("spotlight toggle dict"),   { desc = "Dictionary" })
-- hl.bind(key("R"),      exec(menu),                     { desc = "Application Launcher" })
hl.bind(key("C"),         exec("spotlight toggle clip"),   { desc = "Clipboard History" })
-- bongobar's notification centre (Esc closes it) and do-not-disturb
hl.bind(key("N"),         exec("bongobar ipc panel"),      { desc = "Notifications" })
hl.bind(key("SHIFT + N"), exec("bongobar ipc dnd"),        { desc = "Do Not Disturb" })
-- hl.bind("CTRL + ALT + Delete", exec(ghostty .. " -e sh -c 'btop || htop || top'"), { desc = "Task Manager" })


------------------------------
---- SESSION & POWER ---------
------------------------------

-- Lock: hypridle hears it and runs hyprlock (hypridle.conf)
hl.bind(key("Escape"),    exec("loginctl lock-session"), { desc = "Lock Screen" })
hl.bind(key("SHIFT + E"), exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"), { desc = "Quit Hyprland" })


------------------------------
---- SCREENSHOTS -------------
------------------------------

hl.bind("Print",               exec(scripts .. "/screenshot.sh region"), { desc = "Screenshot: Region" })
hl.bind("CTRL + Print",        exec(scripts .. "/screenshot.sh screen"), { desc = "Screenshot: Full Screen" })
hl.bind("XF86Launch1",         exec(scripts .. "/screenshot.sh region"), { desc = "Screenshot: Region" })
hl.bind("CTRL + XF86Launch1",  exec(scripts .. "/screenshot.sh screen"), { desc = "Screenshot: Full Screen" })


------------------------------
---- AUDIO & MEDIA -----------
------------------------------

-- Each sends a notification with a meter (scripts/osd.sh), for whichever shell shows them.
hl.bind("XF86AudioRaiseVolume", exec(scripts .. "/volume.sh up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", exec(scripts .. "/volume.sh down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        exec(scripts .. "/volume.sh mute"), { locked = true })
hl.bind("XF86AudioMicMute",     exec(scripts .. "/mic.sh mute"),    { locked = true })
-- Media players over MPRIS.
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  exec("playerctl next"),      { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),  { locked = true })


------------------------------
---- DISPLAY & MONITORS ------
------------------------------

-- brightnessctl (through logind, no root), with a meter (scripts/brightness.sh).
hl.bind("XF86MonBrightnessUp",   exec(scripts .. "/brightness.sh up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", exec(scripts .. "/brightness.sh down"), { locked = true, repeating = true })
-- Laptop keyboard light off / back on (scripts/kbd-light.sh, through logind too).
hl.bind(key("B"),            exec(scripts .. "/kbd-light.sh toggle"), { desc = "Keyboard Light" })
hl.bind("XF86KbdLightOnOff", exec(scripts .. "/kbd-light.sh toggle"), { locked = true })

hl.bind(key("CTRL + H"),     hl.dsp.focus({ monitor = "l" }))
hl.bind(key("CTRL + J"),     hl.dsp.focus({ monitor = "d" }))
hl.bind(key("CTRL + K"),     hl.dsp.focus({ monitor = "u" }))
hl.bind(key("CTRL + L"),     hl.dsp.focus({ monitor = "r" }))
-- hl.bind(key("CTRL + left"),  hl.dsp.focus({ monitor = "l" }))
-- hl.bind(key("CTRL + right"), hl.dsp.focus({ monitor = "r" }))


------------------------------
---- WINDOWS -----------------
------------------------------

hl.bind(key("X"),         hl.dsp.window.close(), { desc = "Close Window" })
hl.bind(key("F"),         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { desc = "Fullscreen" })
hl.bind(key("SHIFT + F"), hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }), { desc = "Maximize" })
hl.bind(key("SHIFT + T"), hl.dsp.window.float({ action = "toggle" }), { desc = "Toggle Floating" })
hl.bind(key("P"),         hl.dsp.window.pseudo())                  -- dwindle
hl.bind(key("W"),         hl.dsp.layout("togglesplit"))            -- dwindle

-- Focus: niri's columns (H/L) and windows within them (J/K), plus arrows.
hl.bind(key("H"),     hl.dsp.focus({ direction = "left" }))
hl.bind(key("L"),     hl.dsp.focus({ direction = "right" }))
hl.bind(key("J"),     hl.dsp.focus({ direction = "down" }))
hl.bind(key("K"),     hl.dsp.focus({ direction = "up" }))
-- hl.bind(key("left"),  hl.dsp.focus({ direction = "left" }))
-- hl.bind(key("right"), hl.dsp.focus({ direction = "right" }))
-- hl.bind(key("up"),    hl.dsp.focus({ direction = "up" }))
-- hl.bind(key("down"),  hl.dsp.focus({ direction = "down" }))

-- Move the window.
hl.bind(key("SHIFT + H"), hl.dsp.window.move({ direction = "left" }))
hl.bind(key("SHIFT + L"), hl.dsp.window.move({ direction = "right" }))
hl.bind(key("SHIFT + J"), hl.dsp.window.move({ direction = "down" }))
hl.bind(key("SHIFT + K"), hl.dsp.window.move({ direction = "up" }))

-- Width (niri: column width ±10%) and height (window height ±10%).
-- hl.bind(key("equal"),         hl.dsp.window.resize({ x = 256,  y = 0,    relative = true }), { repeating = true })
-- hl.bind(key("minus"),         hl.dsp.window.resize({ x = -256, y = 0,    relative = true }), { repeating = true })
-- hl.bind(key("SHIFT + equal"), hl.dsp.window.resize({ x = 0,    y = 160,  relative = true }), { repeating = true })
-- hl.bind(key("SHIFT + minus"), hl.dsp.window.resize({ x = 0,    y = -160, relative = true }), { repeating = true })

-- Mouse: drag to move, right-drag to resize; horizontal scroll moves focus.
hl.bind(key("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })
hl.bind(key("mouse_left"),          hl.dsp.focus({ direction = "left" }))
hl.bind(key("mouse_right"),         hl.dsp.focus({ direction = "right" }))
hl.bind(key("CTRL + mouse_left"),   hl.dsp.window.move({ direction = "left" }))
hl.bind(key("CTRL + mouse_right"),  hl.dsp.window.move({ direction = "right" }))

-- hl.bind("SUPER SHIFT", "right", "movewindow", "mon:+1")
-- hl.bind("SUPER SHIFT", "left", "movewindow", "mon:-1")


hl.bind("SUPER + CTRL + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + CTRL + SHIFT + L", hl.dsp.window.move({ direction = "r" }))


------------------------------
---- WORKSPACES --------------
------------------------------

-- 1–5 are on the LG ultrawide, 6–10 on the laptop (rules.lua). Super+0 is workspace 10.
for i = 1, 10 do
    local k = tostring(i % 10)
    hl.bind(key(k),             hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ workspace = i }))
end

-- Next / previous (niri: workspace down / up). r±1 can reach the empty one past the end.
-- hl.bind(key("U"),         hl.dsp.focus({ workspace = "r+1" }))
-- hl.bind(key("I"),         hl.dsp.focus({ workspace = "r-1" }))
-- hl.bind(key("Next"),      hl.dsp.focus({ workspace = "r+1" }))   -- Page_Down
-- hl.bind(key("Prior"),     hl.dsp.focus({ workspace = "r-1" }))   -- Page_Up
hl.bind(key("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Move the window up a workspace (niri: move-column-to-workspace-up).
-- hl.bind(key("CTRL + I"),        hl.dsp.window.move({ workspace = "r-1" }))
-- hl.bind(key("CTRL + up"),       hl.dsp.window.move({ workspace = "r-1" }))
-- hl.bind(key("CTRL + mouse_up"), hl.dsp.window.move({ workspace = "r-1" }))

-- Scratchpad (Hyprland's special workspace).
-- hl.bind(key("S"),         hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(key("SHIFT + S"), hl.dsp.window.move({ workspace = "special:magic" }))
