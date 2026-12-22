-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/configuring/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
-- Mine, from ~/code/hyprland-rune: every monitor at its highest resolution, and at the highest
-- refresh rate it offers at that resolution ("highres"; "highrr" would trade resolution for refresh).

-- Built-in 16" 2560x1600 panel (165Hz).
hl.monitor({
    output   = "eDP-1",
    mode     = "highres",
    position = "0x0",
    scale    = 4/3,
    -- scale    = 1,
})

-- Any other monitor (external displays)
hl.monitor({
    output   = "",
    mode     = "highres",
    position = "auto",
    scale    = 1.33,
})


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

-- What the session runs (packages in modules/hyprland.nix and home/bongobar.nix). Locking and
-- idle are hypridle's (a systemd user service, hypridle.conf), which runs hyprlock.
hl.on("hyprland.start", function ()
  hl.exec_cmd("bongobar")           -- bar, notifications, bongo cats (~/code/bongobar)
  hl.exec_cmd("swaybg -m fill -i " .. os.getenv("HOME") .. "/Pictures/Wallpapers/workatation.png")
  hl.exec_cmd("polkit-agent")       -- password prompts for pkexec and friends
  hl.exec_cmd("spotlight daemon")   -- my launcher, waiting hidden so its keys (binds.lua) open it at once
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

require("cursor")   -- the cat paw cursors: theme, size, two toes up on right click

-- From hyprland-rune: ~/.local/bin (runeterm, the Super+Return terminal) on PATH; GDM's session
-- doesn't have it.
do
    local localbin = os.getenv("HOME") .. "/.local/bin"
    local path = os.getenv("PATH") or ""
    if not (":" .. path .. ":"):find(":" .. localbin .. ":", 1, true) then
        hl.env("PATH", localbin .. ":" .. path)
    end
end

-- Prefer native Wayland so apps scale sharply instead of being upscaled (blurry) via XWayland
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")

-- XWayland apps aren't bitmap-upscaled (blurry on a fractional scale)
hl.config({ xwayland = { force_zero_scaling = true } })


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Caelestia's (borders, gaps, rounding, blur, shadow, animations, misc), in look.lua, in place
-- of the default ones.
require("look")


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 0,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})



---------------------
---- KEYBINDINGS ----
---------------------

-- Mine, in binds.lua (from ~/code/hyprland-rune) instead of the default ones.
require("binds")
require("lid")    -- lid: sleep when undocked, panel off when docked
require("solo")   -- no border on a lone window while there's no external monitor


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Mine, in rules.lua (from hyprland-rune): window rules, and workspaces 1-5 on the external
-- monitor and 6-10 on the laptop (all ten on the laptop when it's alone).
require("rules")
