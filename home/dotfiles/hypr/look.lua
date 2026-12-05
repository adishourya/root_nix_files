-- The Caelestia look, from its dotfiles (github:caelestia-dots/caelestia, hypr/hyprland/
-- {general,decoration,group,misc,animations}.lua and variables.lua), 2026-12-05: thin border in
-- the shell's accent, gaps, rounding, blur, shadow and its animations. Colours come from
-- scheme/current.lua, which the shell writes when the scheme or wallpaper changes;
-- scheme/default.lua (Caelestia's default) stands in until it has.

local ok, scheme = pcall(require, "scheme.current")
if not ok then scheme = require("scheme.default") end

local activeBorder   = "rgba(" .. scheme.primary .. "e6)"
local inactiveBorder = "rgba(" .. scheme.onSurfaceVariant .. "11)"

hl.config({
    general = {
        layout          = "dwindle",
        allow_tearing   = false,

        gaps_workspaces = 20,
        gaps_in         = 4,
        gaps_out        = 10,
        border_size     = 1,

        col = {
            active_border   = activeBorder,
            inactive_border = inactiveBorder,
        },
    },

    decoration = {
        rounding       = 15,
        rounding_power = 2,

        blur = {
            enabled           = true,
            xray              = false,
            special           = false,
            ignore_opacity    = true,
            new_optimizations = true,
            popups            = true,
            input_methods     = true,
            size              = 8,
            passes            = 2,
        },

        shadow = {
            enabled      = true,
            range        = 15,
            render_power = 4,
            color        = "rgba(" .. scheme.inversePrimary .. "10)",
        },
    },

    group = {
        col = {
            border_active          = activeBorder,
            border_inactive        = inactiveBorder,
            border_locked_active   = activeBorder,
            border_locked_inactive = inactiveBorder,
        },
        groupbar = {
            font_family               = "Martian Grotesk",
            font_size                 = 15,
            gradients                 = true,
            gradient_round_only_edges = false,
            gradient_rounding         = 5,
            height                    = 25,
            indicator_height          = 0,
            gaps_in                   = 3,
            gaps_out                  = 3,
            text_color                = "rgb(" .. scheme.onPrimary .. ")",
            col = {
                active          = "rgba(" .. scheme.primary .. "d4)",
                inactive        = "rgba(" .. scheme.outline .. "d4)",
                locked_active   = "rgba(" .. scheme.primary .. "d4)",
                locked_inactive = "rgba(" .. scheme.secondary .. "d4)",
            },
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
        smart_resizing = true,
    },

    scrolling = {
        fullscreen_on_one_column = true,
        focus_fit_method         = 1,
        column_width             = 0.5,
        follow_focus             = true,
        follow_min_visible       = 0.0,
        explicit_column_widths   = "0.35, 0.5, 0.65, 1.0",
    },

    misc = {
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,

        disable_hyprland_logo        = true,
        force_default_wallpaper      = 0,   -- the shell draws the wallpaper

        on_focus_under_fullscreen    = 2,
        allow_session_lock_restore   = true,
        middle_click_paste           = false,
        focus_on_activate            = true,
        session_lock_xray            = true,

        mouse_move_enables_dpms      = true,
        key_press_enables_dpms       = true,

        background_color             = "rgb(" .. scheme.surfaceContainer .. ")",
    },

    animations = {
        enabled = true,
    },
})

hl.curve("specialWorkSwitch", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel",   { type = "bezier", points = { { 0.3, 0 },    { 0.8, 0.15 } } })
hl.curve("emphasizedDecel",   { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("standard",          { type = "bezier", points = { { 0.2, 0 },    { 0, 1 } } })

hl.animation({ leaf = "layersIn",    enabled = true, speed = 5, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "layersOut",   enabled = true, speed = 4, bezier = "emphasizedAccel", style = "slide" })
hl.animation({ leaf = "fadeLayers",  enabled = true, speed = 5, bezier = "standard" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 5, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, bezier = "emphasizedAccel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5, bezier = "standard" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "specialWorkSwitch", style = "slidefadevert 15%" })
hl.animation({ leaf = "fade",        enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "fadeDim",     enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "border",      enabled = true, speed = 6, bezier = "standard" })
