-- The layout: a rounded frame around the columns, a two-tone path in the header and a quiet
-- status line. Colours come from theme.toml, bar the few greys here (beside helix, from its
-- theme: it sets YAZI_COLORS). It overrides yazi's own components (written against 26.9), so look here first if an update breaks the look.

local GIVEN = {}
for name, value in (os.getenv("YAZI_COLORS") or ""):gmatch("(%w+)=(%S+)") do
	GIVEN[name] = value
end
local BLUE, WHITE = GIVEN.accent or "#87c3ff", GIVEN.text or "#ffffff"
local DIM, FAINT = GIVEN.muted or "#898989", GIVEN.faint or "#5d5d5d"
local LEFT, RIGHT = "\u{e0b6}", "\u{e0b4}" -- the round ends of a pill

local function pill(text, style)
	local bg = style:bg(true)
	return ui.Line {
		ui.Span(LEFT):fg(bg),
		ui.Span(text):style(style),
		ui.Span(RIGHT):fg(bg),
	}
end

-- Columns: in a narrow split the parent goes, and below that the preview too. With YAZI_SOLO
-- set (the `yy` alias in ../zshrc) only the current folder shows, at any width.
local SOLO = os.getenv("YAZI_SOLO") ~= nil
local tab_layout = Tab.layout
function Tab:layout()
	local r, w = rt.mgr.ratio, self._area.w
	if w >= 100 and not SOLO then
		return tab_layout(self)
	end
	local preview = w >= 60 and not SOLO and r[3] or 0
	self._chunks = ui.Layout()
		:direction(ui.Layout.HORIZONTAL)
		:constraints({
			ui.Constraint.Length(0),
			ui.Constraint.Fill(r[2]),
			preview > 0 and ui.Constraint.Fill(preview) or ui.Constraint.Length(0),
		})
		:split(self._area)
end

-- Columns: a rounded frame, joined to the lines between them
local tab_build = Tab.build
function Tab:build()
	local c, area, style = self._chunks, self._area, th.mgr.border_style
	local base = { ui.Border(ui.Edge.ALL):area(area):type(ui.Border.ROUNDED):style(style) }

	local function join(x, y, symbol)
		base[#base + 1] = ui.Bar(ui.Edge.LEFT):area(ui.Rect { x = x, y = y, w = 1, h = 1 }):symbol(symbol):style(style)
	end
	if area.h > 2 and c[2].w > 2 then
		for i, x in ipairs { c[2].x, c[2].right - 1 } do
			if c[i == 1 and 1 or 3].w > 0 then
				join(x, area.y, "┬")
				join(x, area.bottom - 1, "┴")
			end
		end
	end

	self._base = base
	self._chunks = { c[1]:pad(ui.Pad.y(1)), c[2]:pad(ui.Pad.y(1)), c[3]:pad(ui.Pad.y(1)) }
	tab_build(self)
end

-- Header: the parent path in grey, the folder itself bright
function Header:cwd()
	local max = self._area.w - self._right_width - 5
	if max <= 0 then
		return ""
	end

	local path, flags = ya.readable_path(tostring(self._current.cwd)), self:flags()
	path = ui.truncate(path, { max = math.max(1, max - ui.width(flags)), rtl = true })
	local parent, name = path:match("^(.*/)([^/]+)$")
	return ui.Line {
		ui.Span("  \u{f07c}  "):fg(BLUE),
		ui.Span(parent or ""):fg(DIM),
		ui.Span(name or path):fg(WHITE):bold(),
		ui.Span(flags):fg(DIM):italic(),
	}
end

-- ... and on the right, how many files are selected, copied or cut
function Header:count()
	local selected, yanked = #self._tab.selected, #cx.yanked
	if selected > 0 then
		return ui.Line { pill(selected .. " selected", th.mgr.count_selected), " " }
	elseif yanked == 0 then
		return ""
	elseif cx.yanked.is_cut then
		return ui.Line { pill(yanked .. " cut", th.mgr.count_cut), " " }
	else
		return ui.Line { pill(yanked .. " copied", th.mgr.count_copied), " " }
	end
end

-- Icons: yazi's hundreds of icon colours, each moved to the nearest one in the theme
local PALETTE = {
	{ 0x87, 0xc3, 0xff }, { 0x82, 0xd2, 0xce }, { 0xa8, 0xcc, 0x7c }, { 0xeb, 0xc8, 0x8d },
	{ 0xe0, 0x9b, 0x70 }, { 0xcc, 0x7c, 0x8a }, { 0xe3, 0x94, 0xdc }, { 0xaf, 0x9c, 0xff },
}
if GIVEN.palette then
	PALETTE = {}
	for r, g, b in GIVEN.palette:gmatch("#(%x%x)(%x%x)(%x%x)") do
		PALETTE[#PALETTE + 1] = { tonumber(r, 16), tonumber(g, 16), tonumber(b, 16) }
	end
end
local GREY = GIVEN.muted or "#a0a0a0"

local function hue(r, g, b)
	local max, min = math.max(r, g, b), math.min(r, g, b)
	local d = max - min
	if d < 40 then
		return nil -- as good as grey
	elseif max == r then
		return ((g - b) / d % 6) * 60
	elseif max == g then
		return ((b - r) / d + 2) * 60
	else
		return ((r - g) / d + 4) * 60
	end
end

local nearest = {}
local function soften(colour)
	if nearest[colour] then
		return nearest[colour]
	end

	local best, r, g, b = GREY, colour:match("^#(%x%x)(%x%x)(%x%x)$")
	local h = r and hue(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
	if h then
		local least = 360
		for _, p in ipairs(PALETTE) do
			local at = hue(p[1], p[2], p[3])
			local d = at and math.abs(at - h) or 360
			d = math.min(d, 360 - d)
			if at and d < least then
				least, best = d, string.format("#%02x%02x%02x", p[1], p[2], p[3])
			end
		end
	end
	nearest[colour] = best
	return best
end

function Entity:icon()
	local icon = th.icon:match(self._file, { hovered = self._file.is_hovered })
	if not icon then
		return ""
	end
	local fg = self._file.cha.is_dir and BLUE or soften(tostring(icon.style:raw().fg or ""):lower())
	return ui.Line(ui.Span(icon.text .. "  "):fg(fg))
end

-- Right of each file: its size, and when it changed if the column is wide enough; in a very
-- narrow one (beside helix) nothing, for the names
local current_redraw = Current.redraw
function Current:redraw()
	Linemode._wide, Linemode._narrow = self._area.w >= 48, self._area.w < 30
	return current_redraw(self)
end

function Linemode:details()
	if Linemode._narrow then
		return ""
	end
	local fg = self._file.is_hovered and (GIVEN.hovered or "#d1d1d1") or FAINT
	local text = self:size()
	if Linemode._wide then
		local time, date = math.floor(self._file.cha.mtime or 0), ""
		if time > 0 then
			local this_year = os.date("%Y", time) == os.date("%Y")
			date = os.date(this_year and "%d %b" or "%b %Y", time)
		end
		text = string.format("%s  %8s", text, date)
	end
	return ui.Span(text):fg(fg)
end

-- Status line: mode, size and name on the left; permissions and position on the right
function Status:mode()
	local mode = tostring(self._tab.mode):lower()
	return ui.Line { " ", pill(mode, self:style().main) }
end

function Status:length()
	local h = self._current.hovered
	return h and ui.Span("  " .. ya.readable_size(h.cha.len)):fg(DIM) or ""
end

function Status:name()
	local h = self._current.hovered
	if not h then
		return ""
	end
	local link = h.link_to and " \u{2192} " .. ui.printable(tostring(h.link_to)) or ""
	return ui.Line { "  ", ui.Span(ui.printable(h.name)), ui.Span(link):fg(FAINT) }
end

-- Permissions: only where they don't run into the left side
local status_perm = Status.perm
function Status:perm()
	return self._area.w >= 40 and status_perm(self) or ""
end

function Status:percent() return "  " end

function Status:position()
	local length = #self._current.files
	local at = math.min(self._current.cursor + 1, length)
	return ui.Line { pill(string.format("%d / %d", at, length), self:style().alt), " " }
end
