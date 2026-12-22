-- The cat paw cursors (../cat-paw, drawn by its make.py; ./build.sh there redraws them).
-- Apps pick the pose by the cursor they ask for: a round paw, one toe with its nail on links, an
-- open paw with the claws out while dragging. No app asks for "right button down", so that one
-- is done here: the theme changes to cat-paw-right, the same paws with two toes up, and back.

local SIZE = 48    -- the default cursor was 24
local HOLD = 250   -- ms the two toes stay up after the button does, so a quick click shows them

hl.env("XCURSOR_THEME", "cat-paw")
hl.env("XCURSOR_SIZE", tostring(SIZE))
hl.env("HYPRCURSOR_THEME", "cat-paw")
hl.env("HYPRCURSOR_SIZE", tostring(SIZE))

-- GTK's own setting stays on cat-paw (home/dotfiles.nix) instead of changing at every right click
hl.config({ cursor = { sync_gsettings_theme = false } })

local function theme(name) hl.exec_cmd("hyprctl setcursor " .. name .. " " .. SIZE) end

local down, clicks = false, 0
hl.bind("mouse:273", function()
    down, clicks = true, clicks + 1
    theme("cat-paw-right")
end, { non_consuming = true })

-- ignore_mods: also when a modifier was pressed in between, or the two toes would stay up
hl.bind("mouse:273", function()
    if not down then return end
    down = false
    local click = clicks
    hl.timer(function()
        if clicks == click then theme("cat-paw") end   -- not if it's already down again
    end, { timeout = HOLD, type = "oneshot" })
end, { non_consuming = true, release = true, ignore_mods = true })
