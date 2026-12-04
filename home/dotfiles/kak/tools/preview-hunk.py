#!/usr/bin/env python3
"""Print kakoune commands showing the VCS hunk under the cursor in an info box.

usage: preview-hunk.py BUFFILE CURSOR_LINE BUFFER_CONTENT_FILE
Diff base is HEAD (like helix's diff gutter); removed lines use {HunkMinus},
added lines {HunkPlus}.
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path


def kak_quote(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"


def markup_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace("{", "\\{")


def main():
    buffile, line, current = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    path = Path(buffile)
    git = ["git", "-C", str(path.parent)]
    try:
        rel = subprocess.run(git + ["ls-files", "--full-name", "--", path.name],
                             capture_output=True, text=True, check=True).stdout.strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        print("fail 'preview-hunk: not in a git repository'")
        return
    base = b""
    if rel:
        base = subprocess.run(git + ["show", f"HEAD:{rel}"], capture_output=True).stdout
    with tempfile.NamedTemporaryFile() as b:
        b.write(base)
        b.flush()
        diff = subprocess.run(["git", "diff", "--no-index", "--no-color", "-U0", b.name, current],
                              capture_output=True, text=True).stdout

    hunks, cur = [], None
    for l in diff.splitlines():
        m = re.match(r"@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@", l)
        if m:
            start, count = int(m[1]), int(m[2] if m[2] is not None else 1)
            # a pure deletion "+n,0" sits between lines n and n+1
            lo, hi = (start, start + 1) if count == 0 else (start, start + count - 1)
            cur = {"lo": lo, "hi": hi, "lines": []}
            hunks.append(cur)
        elif cur is not None and l[:1] in "+-" and not l.startswith(("+++", "---")):
            cur["lines"].append(l)

    hunk = next((h for h in hunks if h["lo"] <= line <= h["hi"]), None)
    if hunk is None:
        print("echo -markup '{Information}no change under cursor'")
        return
    body = "\n".join(
        ("{HunkMinus}" if l[0] == "-" else "{HunkPlus}") + markup_escape(l)
        for l in hunk["lines"][:60]
    )
    if len(hunk["lines"]) > 60:
        body += "\n{Information}…"
    print(f"info -markup -title hunk -anchor {hunk['lo']}.1 -style above -- {kak_quote(body)}")


if __name__ == "__main__":
    main()
