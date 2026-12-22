#!/usr/bin/env python3
"""Draws the cat paw cursors and packs them into two themes, themes/cat-paw and
themes/cat-paw-right (the same, with two toes up: shown while the right button is down).

Run ./build.sh, which brings the tools. Each theme holds hyprcursors (the SVGs, drawn sharp at any
size, for Hyprland) and xcursors (PNGs, for XWayland and apps that load their own cursor)."""
import math, shutil, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
THEMES = HERE / "themes"
SIZES = [24, 32, 40, 48, 56, 64, 72, 80, 96, 128]
BOX = 128  # every cursor is drawn on a 128x128 canvas

FUR = "#ffb05c"                             # the resize arrows
PAW, FOLD = "#fffaf3", "#ecd2c0"           # the white paw, and the soft lines between its toes
INK, CLAW, BEAN, BEAN_LIT = "#6b3f33", "#ffffff", "#ff9fb2", "#ee4f78"
LINE = 4.5  # outline width


# ---- drawing: a paw stands upright around (0, 0) -----------------------

def rot(x, y, deg):
    a = math.radians(deg)
    return x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)

class Toe:
    """A finger from (x, y), leaning `lean` degrees, `length` long; `claw` is how far it's out."""
    def __init__(self, x, y, lean=0, length=0, width=17, claw=0):
        self.x, self.y, self.lean, self.length, self.width, self.claw = x, y, lean, length, width, claw
    def at(self, dx, up):
        rx, ry = rot(dx, -up, self.lean)
        return self.x + rx, self.y + ry
    def tip(self):
        return self.at(0, self.length + self.width / 2 + self.claw)
    def line(self, color, width):
        x, y = self.at(0, self.length + 0.01)
        return (f'<path d="M{self.x:.2f} {self.y:.2f}L{x:.2f} {y:.2f}" stroke="{color}" '
                f'stroke-width="{width:.2f}" stroke-linecap="round" fill="none"/>')
    def claws(self):
        if not self.claw:
            return ""
        base, w = self.length + self.width / 2 - 3, self.width * 0.26
        p = [self.at(*q) for q in [(-w, base), (-w, base + self.claw * .6), (0, base + self.claw + 5),
                                   (w * 1.1, base + self.claw * .7), (w, base)]]
        d = "M{} {}Q{} {} {} {}Q{} {} {} {}Z".format(*(f"{v:.2f}" for q in p for v in q))
        return f'<path d="{d}" fill="{CLAW}" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/>'

PALM = '<ellipse cx="0" cy="1" rx="30" ry="25" {}/>'
PAD = "M0 -11C8 -11 11 -4 15 0C21 6 17 15 9 14C5 13.5 3 12 0 12C-3 12 -5 13.5 -9 14C-17 15 -21 6 -15 0C-11 -4 -8 -11 0 -11Z"

def paw(toes, lit=None):
    """The paw from below, beans and all."""
    ink = f'fill="{INK}" stroke="{INK}" stroke-width="{2 * LINE}" stroke-linejoin="round"'
    # everything once in ink and fat, then again in fur: one soft outline round the whole paw
    out = [PALM.format(ink)]
    out += [t.line(INK, t.width + 2 * LINE) for t in toes]
    out += [t.claws() for t in toes]  # they come out from behind the toes
    out += [PALM.format(f'fill="{PAW}"')]
    for t in sorted(toes, key=lambda t: t.length):
        out += [t.line(FOLD, t.width + 3), t.line(PAW, t.width)]
    out.append(f'<ellipse cx="0" cy="3" rx="27.5" ry="21" fill="{PAW}"/>')
    for i, t in enumerate(toes):
        x, y = t.at(0, t.length + .5)
        rx, ry = t.width * .27, t.width * .33
        out.append(f'<g transform="translate({x:.2f} {y:.2f}) rotate({t.lean})">'
                   f'<ellipse rx="{rx:.2f}" ry="{ry:.2f}" fill="{BEAN_LIT if i == lit else BEAN}"/>'
                   f'<ellipse cx="{-rx*.3:.2f}" cy="{-ry*.42:.2f}" rx="{rx*.36:.2f}" ry="{ry*.24:.2f}" fill="#fff" opacity=".75"/></g>')
    out.append(f'<g transform="translate(0 3)"><path d="{PAD}" fill="{BEAN}"/>'
               '<ellipse cx="-4.5" cy="-4" rx="4.2" ry="2.6" transform="rotate(-35 -4.5 -4)" fill="#fff" opacity=".75"/></g>')
    return "".join(out)

def place(art, tip, to, turn, scale=1.0):
    """Turns the paw by `turn` degrees and puts its point `tip` on `to`, the hotspot."""
    return (f'<g transform="translate({to[0]} {to[1]}) rotate({turn}) scale({scale}) '
            f'translate({-tip[0]:.2f} {-tip[1]:.2f})">{art}</g>')

def badge(inner, color, x=82, y=76, r=20):
    return (f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}" stroke="{INK}" stroke-width="4"/>'
            f'<g transform="translate({x} {y})" stroke="#fff" stroke-width="6" stroke-linecap="round" '
            f'stroke-linejoin="round" fill="none">{inner}</g>')

def spinner(k, x=100, y=36, r=15):
    out = ""
    for i in range(8):
        dx, dy = rot(0, -r, i * 45)
        c = [BEAN_LIT, BEAN, "#fbc3cc"][min((k - i) % 8, 2)]
        out += f'<circle cx="{x+dx:.1f}" cy="{y+dy:.1f}" r="5" fill="{c}" stroke="{INK}" stroke-width="2"/>'
    return out


# ---- poses -----------------------------------------------------------------------------------

TUCKED = [(-25, -13, -24), (-10, -23, -8), (10, -23, 8), (25, -13, 24)]

def tucked(*skip):
    return [Toe(x, y, lean, 0, 23) for i, (x, y, lean) in enumerate(TUCKED) if i not in skip]

# the toe that points comes first: the tip of its nail is the hotspot
def closed():    return [Toe(-10, -23, -8, 1, 23, 7)] + tucked(1)
def one():       return [Toe(-9, -20, -4, 25, 23, 12)] + tucked(1)
def two():       return [Toe(-11, -18, -17, 25, 22, 11), Toe(11, -18, 17, 25, 22, 11)] + tucked(1, 2)
def one_more():  return [one()[0], Toe(11, -18, 19, 25, 22, 11)] + tucked(1, 2)  # one(), and a second toe
def spread(claw, length=12, fan=1.0):
    return [Toe(-24, -8, -58 * fan, length - 2, 22, claw), Toe(-11, -18, -19 * fan, length, 23, claw),
            Toe(11, -18, 19 * fan, length, 23, claw), Toe(24, -8, 58 * fan, length - 2, 22, claw)]

def pointing(toes, to, turn, scale=1.0):
    return place(paw(toes), toes[0].tip(), to, turn, scale)

def open_paw(claw, lit=None, length=12, fan=1.0, scale=.92):
    return place(paw(spread(claw, length, fan), lit=lit), (0, 0), (64, 62), 0, scale)

DEFAULT = pointing(closed(), (18, 10), -30, .95)
SMALL = lambda x, y: pointing(closed(), (x, y), -38, .6)  # a little paw beside a precise mark

def mark(d, x=64, y=64, w=6):
    """A thin precise mark: white with an ink edge, readable on any background."""
    return "".join(f'<path d="{d}" transform="translate({x} {y})" stroke="{c}" stroke-width="{k}" '
                   'stroke-linecap="round" stroke-linejoin="round" fill="none"/>' for c, k in ((INK, w + 6), ("#fff", w)))

def arrows(turn, bar=False):
    head = "M-24 0H24" if not bar else "M-20 0H-44M20 0H44"
    d = "M-30 0H30M-44 0L-28 -14V14ZM44 0L28 -14V14Z"
    out = (f'<path d="{d}" stroke="{INK}" stroke-width="18" stroke-linejoin="round" fill="{INK}"/>'
           f'<path d="{d}" stroke="{FUR}" stroke-width="8" stroke-linejoin="round" fill="{FUR}"/>')
    if bar:
        out += (f'<path d="M0 -30V30" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>'
                f'<path d="M0 -30V30" stroke="{CLAW}" stroke-width="8" stroke-linecap="round"/>')
    # a paw print in the middle, always upright
    print_ = (f'<circle r="17" fill="{FUR}" stroke="{INK}" stroke-width="4"/>'
              f'<ellipse cy="5" rx="7.5" ry="6" fill="{BEAN}"/>' +
              "".join(f'<circle cx="{x}" cy="{y}" r="3" fill="{BEAN}"/>' for x, y in ((-9, -2), (-3.4, -8), (3.4, -8), (9, -2))))
    return f'<g transform="translate(64 64)"><g transform="rotate({turn})">{out}</g>{"" if bar else print_}</g>'

# name: (hotspot, [frames], milliseconds a frame, other names for it)
C, TIP = (64, 64), (18, 10)
PTIP = (40, 6)
CURSORS = {
    "default": (TIP, [DEFAULT], 0, "left_ptr arrow top_left_arrow X_cursor right_ptr center_ptr "
                "context-menu text xterm ibeam vertical-text"),
    "pointer": (PTIP, [pointing(one(), PTIP, -12, .92)], 0,
                "hand1 hand2 pointing_hand e29285e634086352946a0e7090d73106 9d800788f1b08800ae810202380a0822"),
    "grab": (C, [open_paw(0, length=5, fan=.7)], 0, "openhand 5aca4d189052212118709018842178c0"),
    "grabbing": (C, [open_paw(11)], 0,
                 "closedhand move dnd-move all-scroll fleur size_all all-resize dnd-none "
                 "208530c400c041818281048008011002 4498f0e0c1937ffe01fd06f973665830 9081237383d90e509aa00f00170e968f"),
    "crosshair": ((48, 48), [SMALL(58, 60) + mark("M-34 0H-9M9 0H34M0 -34V-9M0 9V34M0 0V0", 48, 48, 5)], 0,
                  "cross tcross cross_reverse diamond_cross cell plus"),
    "help": (TIP, [DEFAULT + badge('<path d="M-6 -6Q-5 -12 1 -11Q8 -9 5 -3Q0 0 0 4M0 11V11"/>', "#3478d4")], 0,
             "question_arrow whats_this left_ptr_help d9ce0ab605698f320427677b458ad60b"),
    "copy": (TIP, [DEFAULT + badge('<path d="M-9 0H9M0 -9V9"/>', "#2e9e52")], 0,
             "dnd-copy 1081e37283d90000800003c07f3ef6bf 6407b0e94181790501fd1e167b474872"),
    "alias": (TIP, [DEFAULT + badge('<path d="M-8 8L7 -7M-4 -8H8V4"/>', "#3478d4")], 0,
              "link dnd-link dnd-ask 3085a0e285430894940527032f8b26df 640fb0e74195791501fd1ed57b41487f"),
    "not-allowed": (C, [open_paw(0) + badge('<path d="M-9 -9L9 9M9 -9L-9 9"/>', "#d32f3c", 96, 92)], 0,
                    "no-drop forbidden crossed_circle dnd-no-drop 03b6e0fcb3499374a867c041f52298f0"),
    "wait": (C, [open_paw(0, lit=i) for i in (0, 1, 2, 3, 2, 1)], 130, "watch"),
    "progress": (TIP, [DEFAULT + spinner(k) for k in range(8)], 90,
                 "left_ptr_watch half-busy 00000000000000020006000e7e9ffc3f 08e8e1c95fe2fc01f976f1e063a24ccd"),
    "zoom-in": (TIP, [DEFAULT + mark("M14 14L22 22", 80, 74, 9) + badge('<path d="M-7 0H7M0 -7V7"/>', "#6d7f94", 80, 74, 18)], 0, ""),
    "zoom-out": (TIP, [DEFAULT + mark("M14 14L22 22", 80, 74, 9) + badge('<path d="M-7 0H7"/>', "#6d7f94", 80, 74, 18)], 0, ""),
    "ew-resize": (C, [arrows(0)], 0, "e-resize w-resize left_side right_side sb_h_double_arrow size_hor h_double_arrow"),
    "ns-resize": (C, [arrows(90)], 0, "n-resize s-resize top_side bottom_side sb_v_double_arrow size_ver v_double_arrow"),
    "nwse-resize": (C, [arrows(45)], 0, "nw-resize se-resize top_left_corner bottom_right_corner bd_double_arrow size_fdiag"),
    "nesw-resize": (C, [arrows(-45)], 0, "ne-resize sw-resize top_right_corner bottom_left_corner fd_double_arrow size_bdiag"),
    "col-resize": (C, [arrows(0, True)], 0, "split_h"),
    "row-resize": (C, [arrows(90, True)], 0, "split_v"),
}

# While the right button is down. Each is placed as the paw it stands in for, palm on palm and at
# the same size, so only the toes move; the hotspot stays on the same spot of the paw.
RIGHT = CURSORS | {
    "default": ((42, 40), [place(paw(two()), closed()[0].tip(), (42, 40), -30, .95)], 0, CURSORS["default"][3]),
    "pointer": (PTIP, [place(paw(one_more()), one()[0].tip(), PTIP, -12, .92)], 0, CURSORS["pointer"][3]),
    "grab": ((64, 70), [place(paw(two()), (0, 0), (64, 68), 0, .92)], 0, CURSORS["grab"][3]),
}


# ---- packing ---------------------------------------------------------------------------------

def svg(art):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{BOX}" height="{BOX}" viewBox="0 0 {BOX} {BOX}">{art}</svg>\n'

def theme(name, comment, cursors, tmp):
    src, out = tmp / f"{name}-src", THEMES / name
    (src / "hyprcursors").mkdir(parents=True)
    (src / "manifest.hl").write_text(
        f"name = {name}\ndescription = {comment}\nversion = 1.0\ncursors_directory = hyprcursors\n")
    xcur = tmp / f"{name}-x"
    xcur.mkdir()
    for shape, (hot, frames, ms, names) in cursors.items():
        d = src / "hyprcursors" / shape
        d.mkdir()
        meta = [f"hotspot_x = {hot[0]/BOX:.4f}", f"hotspot_y = {hot[1]/BOX:.4f}", "resize_algorithm = bilinear"]
        meta += [f"define_override = {n}" for n in names.split()]
        lines = []
        for i, art in enumerate(frames):
            f = d / f"{shape}-{i}.svg"
            f.write_text(svg(art))
            meta.append(f"define_size = 0, {f.name}" + (f", {ms}" if ms else ""))
            for s in SIZES:
                png = tmp / f"{name}-{shape}-{i}-{s}.png"
                subprocess.run(["rsvg-convert", "-w", str(s), "-h", str(s), "-o", png, f], check=True)
                lines.append(f"{s} {round(hot[0]*s/BOX)} {round(hot[1]*s/BOX)} {png}" + (f" {ms}" if ms else ""))
        (d / "meta.hl").write_text("\n".join(meta) + "\n")
        subprocess.run(["xcursorgen", "-", xcur / shape], input="\n".join(lines) + "\n", text=True, check=True)
        for n in names.split():
            (xcur / n).symlink_to(shape)
    subprocess.run(["hyprcursor-util", "--create", src, "--output", tmp], check=True, stdout=subprocess.DEVNULL)
    shutil.rmtree(out, ignore_errors=True)
    shutil.move(tmp / f"theme_{name}", out)
    shutil.move(xcur, out / "cursors")
    (out / "index.theme").write_text(f"[Icon Theme]\nName={name}\nComment={comment}\nInherits=Adwaita\n")

def main():
    if sys.argv[1:2] == ["--svg"]:  # just the drawings, to look at
        d = Path(sys.argv[2]); d.mkdir(parents=True, exist_ok=True)
        for shape, (hot, frames, *_) in CURSORS.items():
            (d / f"{shape}.svg").write_text(svg(frames[0] + (f'<circle cx="{hot[0]}" cy="{hot[1]}" r="2" fill="#00f"/>' if "--hot" in sys.argv else "")))
        return
    THEMES.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as t:
        theme("cat-paw", "A round paw with pink beans", CURSORS, Path(t))
        theme("cat-paw-right", "The same with two toes up, while the right button is down", RIGHT, Path(t))

main()
