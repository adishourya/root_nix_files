-- Rex's config. After a change: `rex config reload`, or Alt+R in trex.
-- https://www.superlogical.com/rex/docs/customize/config
--
-- Keys: trex's own are the `keybind` lines in ~/.config/trex/config. A key bound here
-- wins over one there. `rex actions` lists what a key can do.
--   rex.bind("ctrl+a>r", "client.mode.enter", { name = "resize" })
--   rex.bind("resize/l", "pane.resize", { direction = "right" })

-- What comes back after the server restarts (a reboot). Claude Code does by itself; the editors
-- open what they were started with.
for _, editor in ipairs{ "hx", "nvim" } do
  rex.set("resume.trust." .. editor, { command = { editor }, detect = true })
  rex.set("resume.trust." .. editor .. "-file", { command = { editor, rex.match.any }, detect = true })
end

-- Claude keeps the account it was started with (home/dotfiles/zsh/claude.zsh).
rex.set("resume.trust.claude.env", { CLAUDE_CONFIG_DIR = "keep" })

-- Other machines, for "Connect to another machine…" in the palette and `rex -S NAME`:
--   rex.host{ label = "studio", endpoints = { "ssh://adi@studio.local" } }
