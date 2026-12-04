#!/usr/bin/env python3
"""Convert a Helix theme (toml) into a Kakoune colorscheme.

usage: helix-theme-to-kak.py THEME.toml [OUT.kak]
       helix-theme-to-kak.py --all   # ~/.config/helix/themes/*.toml -> ~/.config/kak/colors/

Besides kakoune's builtin faces it also emits the custom faces the kakrc uses
(CursorLine, TrailingWhitespace, Nbsp, Bufferline*, Breadcrumbs*, ModeNormal/
Insert/Select, cursor per mode, kakoune-lsp faces).
"""
import sys
import tomllib
from pathlib import Path

HELIX_THEMES = Path.home() / ".config/helix/themes"
KAK_COLORS = Path.home() / ".config/kak/colors"

# helix named colors -> kakoune named colors
NAMED = {
    "black": "black", "red": "red", "green": "green", "yellow": "yellow",
    "blue": "blue", "magenta": "magenta", "cyan": "cyan", "gray": "bright-black",
    "light-red": "bright-red", "light-green": "bright-green",
    "light-yellow": "bright-yellow", "light-blue": "bright-blue",
    "light-magenta": "bright-magenta", "light-cyan": "bright-cyan",
    "light-gray": "white", "white": "bright-white", "reset": "default",
}
MODS = {
    "bold": "b", "italic": "i", "underlined": "u", "dim": "d",
    "crossed_out": "s", "reversed": "r", "slow_blink": "B", "rapid_blink": "B",
}
UNDERLINE = {"line": "u", "curl": "c", "dashed": "u", "dotted": "u", "double_line": "U"}


class Theme:
    def __init__(self, path: Path):
        self.raw = tomllib.loads(path.read_text())
        self.palette = self.raw.pop("palette", {})
        self.raw.pop("inherits", None)

    def color(self, c):
        if c is None:
            return None
        c = self.palette.get(c, c)
        if c.startswith("#"):
            return "rgb:" + c[1:7].upper()
        return NAMED.get(c.lower(), "default")

    def style(self, *scopes):
        """First matching scope, trying each scope then its parents (a.b.c -> a.b -> a)."""
        for scope in scopes:
            parts = scope.split(".")
            while parts:
                v = self.raw.get(".".join(parts))
                if v is not None:
                    return v if isinstance(v, dict) else {"fg": v}
                parts.pop()
        return {}

    def fg(self, *scopes):
        return self.color(self.style(*scopes).get("fg"))

    def bg(self, *scopes):
        return self.color(self.style(*scopes).get("bg"))


def face(fg=None, bg=None, ul=None, attrs=""):
    s = f"{fg or 'default'},{bg or 'default'}"
    if ul:
        s += f",{ul}"
    if attrs:
        s += "+" + attrs
    return s


def convert(t: Theme) -> str:
    text_fg = t.fg("ui.text") or "default"
    bg = t.bg("ui.background") or "default"

    def from_style(st, default_fg=None, default_bg=None, extra=""):
        attrs = "".join(MODS.get(m, "") for m in st.get("modifiers", []))
        ul = None
        if "underline" in st:
            u = st["underline"]
            ul = t.color(u.get("color"))
            attrs += UNDERLINE.get(u.get("style", "line"), "u")
        f, b = t.color(st.get("fg")) or default_fg, t.color(st.get("bg")) or default_bg
        if "r" in attrs and "fg" not in st and "bg" not in st:
            # helix "reversed" on an unset style == swap default text/background
            attrs, f, b = attrs.replace("r", ""), bg, text_fg
        return face(f, b, ul, "".join(dict.fromkeys(attrs + extra)))

    def sf(*scopes, **kw):
        return from_style(t.style(*scopes), **kw)

    out = {}
    # --- code
    out["value"] = sf("constant")
    out["type"] = sf("type")
    out["variable"] = sf("variable")
    out["module"] = sf("namespace")
    out["function"] = sf("function")
    out["string"] = sf("string")
    out["keyword"] = sf("keyword")
    out["operator"] = sf("operator", "keyword.operator")
    out["attribute"] = sf("attribute")
    out["comment"] = sf("comment")
    out["documentation"] = sf("comment.block.documentation", "comment")
    out["meta"] = sf("keyword.directive", "function.macro")
    out["builtin"] = sf("variable.builtin", "function.builtin")
    # --- markup
    out["title"] = sf("markup.heading")
    out["header"] = sf("markup.heading")
    out["mono"] = sf("markup.raw.inline", "markup.raw")
    out["block"] = sf("markup.raw.block", "markup.raw")
    out["link"] = sf("markup.link.url", "markup.link")
    out["bullet"] = sf("markup.list.unnumbered", "markup.list")
    out["list"] = sf("markup.list")

    # --- builtin ui faces
    out["Default"] = face(text_fg, bg)
    out["PrimarySelection"] = face(t.fg("ui.selection.primary"), t.bg("ui.selection.primary", "ui.selection"), attrs="g")
    out["SecondarySelection"] = face(t.fg("ui.selection"), t.bg("ui.selection"), attrs="g")
    cur = t.style("ui.cursor.primary", "ui.cursor")
    out["PrimaryCursor"] = from_style(cur, extra="fg")
    out["SecondaryCursor"] = from_style(cur, extra="fg")
    out["PrimaryCursorEol"] = "PrimaryCursor"
    out["SecondaryCursorEol"] = "SecondaryCursor"
    linenr_bg = t.bg("ui.linenr") or bg
    out["LineNumbers"] = face(t.fg("ui.linenr"), linenr_bg)
    out["LineNumberCursor"] = face(t.fg("ui.linenr.selected", "ui.linenr"), t.bg("ui.cursorline") or linenr_bg)
    out["LineNumbersWrapped"] = face(t.bg("ui.linenr") or bg, linenr_bg)
    out["MenuForeground"] = sf("ui.menu.selected")
    out["MenuBackground"] = sf("ui.menu")
    out["MenuInfo"] = face(t.fg("comment"), t.bg("ui.menu"))
    out["Information"] = sf("ui.popup.info", "ui.popup")
    out["InlineInformation"] = sf("ui.popup")
    out["Error"] = face(t.fg("error"), t.bg("ui.statusline"), attrs="b")
    out["DiagnosticError"] = sf("diagnostic.error")
    out["DiagnosticWarning"] = sf("diagnostic.warning")
    sl_fg, sl_bg = t.fg("ui.statusline") or text_fg, t.bg("ui.statusline") or bg
    out["StatusLine"] = face(sl_fg, sl_bg)
    out["StatusLineMode"] = face(t.fg("ui.statusline.insert"), t.bg("ui.statusline.insert"), attrs="b")
    out["StatusLineInfo"] = face(t.fg("function", "ui.text"), sl_bg)
    out["StatusLineValue"] = face(t.fg("constant.numeric", "constant"), sl_bg)
    out["StatusCursor"] = face(sl_bg, sl_fg)
    out["Prompt"] = face(t.fg("keyword"), sl_bg)
    out["MatchingChar"] = sf("ui.cursor.match")
    out["Whitespace"] = face(t.fg("ui.virtual.whitespace", "ui.virtual"), attrs="f")
    out["WhitespaceIndent"] = face(t.fg("ui.virtual.indent-guide", "ui.virtual"), attrs="f")
    out["BufferPadding"] = face(t.fg("ui.virtual.indent-guide", "ui.virtual"), bg)
    out["WrapMarker"] = face(t.fg("ui.virtual.ruler", "ui.virtual"), attrs="f")

    # --- custom faces used by the kakrc
    out["CursorLine"] = face(None, t.bg("ui.cursorline", "ui.cursorline.primary"))
    # exact lookups: falling back to the parent "ui.virtual" would make these invisible
    tw = t.raw.get("ui.virtual.trailing-whitespace")
    tw = {"fg": tw} if isinstance(tw, str) else tw
    out["TrailingWhitespace"] = from_style(tw) if tw else face(None, t.fg("error"))
    nb = t.raw.get("ui.virtual.nbsp")
    nb = {"fg": nb} if isinstance(nb, str) else nb
    out["Nbsp"] = from_style(nb) if nb else face(t.fg("warning"), attrs="u")
    out["Bufferline"] = face(t.fg("ui.bufferline"), sl_bg)
    out["BufferlineActive"] = face(t.fg("ui.bufferline.active"), sl_bg, attrs="b")
    out["Breadcrumbs"] = face(t.fg("ui.breadcrumbs", "ui.virtual"), sl_bg)
    out["BreadcrumbsSymbol"] = face(t.fg("ui.breadcrumbs.symbol", "ui.text"), sl_bg)
    out["BreadcrumbsSeparator"] = face(t.fg("ui.breadcrumbs.separator", "ui.virtual"), sl_bg)
    for mode in ("normal", "insert", "select"):
        st = t.style(f"ui.statusline.{mode}")
        out[f"Mode{mode.title()}"] = face(t.color(st.get("fg")) or sl_fg, t.color(st.get("bg")) or sl_bg, attrs="b")
    # cursor per mode: insert/select tinted like their mode badge (helix color-modes)
    for mode in ("insert", "select"):
        st = t.style(f"ui.cursor.{mode}")
        out[f"Cursor{mode.title()}"] = (
            from_style(st, extra="fg") if st.get("bg")
            else face(bg, t.bg(f"ui.statusline.{mode}") or text_fg, attrs="fg")
        )
    out["CursorNormal"] = out["PrimaryCursor"]
    out["DiffPlus"] = face(t.fg("diff.plus"))
    out["DiffMinus"] = face(t.fg("diff.minus"))
    out["DiffDelta"] = face(t.fg("diff.delta"))
    out["HunkPlus"] = face(t.fg("diff.plus"), t.bg("ui.popup"))
    out["HunkMinus"] = face(t.fg("diff.minus"), t.bg("ui.popup"))

    # --- kakoune-lsp
    out["DiagnosticHint"] = sf("diagnostic.hint")
    out["DiagnosticInfo"] = sf("diagnostic.info")
    out["DiagnosticTagUnnecessary"] = sf("diagnostic.unnecessary")
    out["DiagnosticTagDeprecated"] = sf("diagnostic.deprecated")
    out["InlayHint"] = sf("ui.virtual.inlay-hint")
    out["InlayCodeLens"] = sf("ui.virtual.inlay-hint")
    for lvl in ("Error", "Warning", "Hint", "Info"):
        c = t.fg(lvl.lower())
        out[f"InlayDiagnostic{lvl}"] = face(c, attrs="i")
        out[f"LineFlag{lvl}"] = face(c)
    out["Reference"] = face(None, t.bg("ui.cursor.match"))
    out["ReferenceBind"] = face(None, t.bg("ui.cursor.match"), attrs="u")
    out["SnippetsNextPlaceholders"] = face(None, t.bg("ui.selection"))
    out["SnippetsOtherPlaceholders"] = face(None, t.bg("ui.selection"))

    lines = [f"# generated by ~/.config/kak/tools/helix-theme-to-kak.py — edit the helix theme, then rerun", ""]
    lines += [f"set-face global {k} {v}" for k, v in out.items()]
    return "\n".join(lines) + "\n"


def main(argv):
    if argv[1:] == ["--all"]:
        KAK_COLORS.mkdir(parents=True, exist_ok=True)
        for p in sorted(HELIX_THEMES.glob("*.toml")):
            (KAK_COLORS / f"{p.stem}.kak").write_text(convert(Theme(p)))
            print(f"{p} -> {KAK_COLORS / (p.stem + '.kak')}")
        return
    if len(argv) not in (2, 3):
        sys.exit(__doc__)
    src = Path(argv[1])
    res = convert(Theme(src))
    if len(argv) == 3:
        Path(argv[2]).write_text(res)
    else:
        sys.stdout.write(res)


if __name__ == "__main__":
    main(sys.argv)
