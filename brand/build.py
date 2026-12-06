"""Build every brand asset from brand/logo.svg, plus the README before/after visual.

    python brand/build.py            write the assets to docs/assets/
    python brand/build.py --check    exit 1 if the assets are out of date

Run it through `sh brand/build.sh`, which installs the pinned tools first.
Text is converted to paths, so no output needs a font.
"""
import hashlib
import io
import re
import struct
import sys
from pathlib import Path

import resvg_py
import uharfbuzz as hb
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = ROOT / "docs" / "assets"
LOCK = HERE / "assets.sha256"
SYNE = HERE / "fonts" / "Syne.woff2"
SCHIBSTED = HERE / "fonts" / "SchibstedGrotesk.woff2"

NIGHT, INK, PAPER, PAPER_DIM, PAPER_FAINT = "#151719", "#24282d", "#f1f2f3", "#d3d7da", "#9ba3a2"
TEAL = "#6ff3e4"
SUNSET = [(0, "#ff8a00"), (0.35, "#ff2800"), (0.65, "#ff2e88"), (1, "#7b2ff7")]
NAME = "Agent Playbook"


# ---------- logo ----------

def logo_parts(prefix):
    """Return (defs, body) of brand/logo.svg with ids prefixed, to embed it in another SVG."""
    src = (HERE / "logo.svg").read_text()
    src = re.sub(r"<!--.*?-->", "", src, flags=re.S)
    src = re.sub(r"<title>.*?</title>", "", src, flags=re.S)
    src = re.sub(r'id="([\w-]+)"', lambda m: f'id="{prefix}{m.group(1)}"', src)
    src = re.sub(r"url\(#([\w-]+)\)", lambda m: f"url(#{prefix}{m.group(1)})", src)
    defs = src[src.index("<defs>") + 6:src.index("</defs>")]
    body = src[src.index("</defs>") + 7:src.rindex("</svg>")]
    squash = lambda s: re.sub(r">\s+<", "><", s.strip())
    return squash(defs), squash(body)


# ---------- text to paths ----------

_fonts = {}


def _font(path, wght):
    key = (path, wght)
    if key not in _fonts:
        font = instantiateVariableFont(TTFont(path), {"wght": wght})
        font.flavor = None
        data = io.BytesIO()
        font.save(data)
        _fonts[key] = data.getvalue()
    return _fonts[key]


def text_path(path, text, wght, size, tracking=0.0):
    """Shape text with HarfBuzz (kerning on). Return (SVG path data, width); baseline at y=0."""
    data = _font(path, wght)
    face = hb.Face(data)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(hb.Font(face), buf, {"kern": True, "liga": True})
    tt = TTFont(io.BytesIO(data))
    glyphs, order, scale = tt.getGlyphSet(), tt.getGlyphOrder(), size / face.upem
    pen = SVGPathPen(glyphs, ntos=lambda v: f"{v:.2f}".rstrip("0").rstrip("."))
    x = 0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        tp = TransformPen(pen, (scale, 0, 0, -scale, (x + pos.x_offset) * scale, -pos.y_offset * scale))
        glyphs[order[info.codepoint]].draw(tp)
        x += pos.x_advance + tracking * face.upem
    return pen.getCommands(), (x - tracking * face.upem) * scale


def svg(width, height, inner, label=NAME):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width:g} {height:g}" '
            f'role="img" aria-label="{label}"><title>{label}</title>{inner}</svg>\n')


# ---------- assets ----------

def wordmark(fg):
    """Logo plus the name: AGENT in Schibsted Grotesk over Playbook in Syne."""
    defs, body = logo_parts("w-")
    small, _ = text_path(SCHIBSTED, "AGENT", 650, 13, tracking=0.22)
    big, width = text_path(SYNE, "Playbook", 800, 40)
    return svg(round(80 + width + 2), 64,
               f"<defs>{defs}</defs>{body}<g fill=\"{fg}\">"
               f'<path transform="translate(81.5 21)" d="{small}"/>'
               f'<path transform="translate(80 55)" d="{big}"/></g>')


def social():
    """GitHub social preview, 1280 x 640, with the work-in-progress label (0.x versions)."""
    defs, body = logo_parts("s-")
    agent, _ = text_path(SCHIBSTED, "AGENT", 650, 34, tracking=0.22)
    name, _ = text_path(SYNE, "Playbook", 800, 108)
    line1, _ = text_path(SCHIBSTED, "How to develop with LLM agents:", 450, 40)
    line2, _ = text_path(SCHIBSTED, "specs first, clear messages, proven results.", 450, 40)
    url, _ = text_path(SCHIBSTED, "github.com/ulrichlehner/agent-playbook", 500, 26)
    wip, wip_w = text_path(SCHIBSTED, "Work in progress · 0.x", 600, 26)
    pill_w = wip_w + 62
    stops = "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in SUNSET)
    inner = (
        f"<defs>{defs}"
        '<radialGradient id="glow" cx="0.78" cy="1.05" r="0.75"><stop offset="0" stop-color="#ff2e88" stop-opacity="0.55"/>'
        '<stop offset="0.45" stop-color="#7b2ff7" stop-opacity="0.22"/><stop offset="1" stop-color="#151719" stop-opacity="0"/></radialGradient>'
        f'<linearGradient id="bar" x1="0" x2="1">{stops}</linearGradient></defs>'
        f'<rect width="1280" height="640" fill="{NIGHT}"/><rect width="1280" height="640" fill="url(#glow)"/>'
        '<rect y="628" width="1280" height="12" fill="url(#bar)"/>'
        f'<g transform="translate(96 104) scale(3.5)">{body}</g>'
        f'<g fill="{PAPER}"><path transform="translate(349 172)" d="{agent}"/><path transform="translate(342 284)" d="{name}"/></g>'
        f'<g fill="{PAPER_DIM}"><path transform="translate(96 440)" d="{line1}"/><path transform="translate(96 494)" d="{line2}"/></g>'
        f'<path fill="{PAPER_FAINT}" transform="translate(96 572)" d="{url}"/>'
        f'<g transform="translate({1184 - pill_w:.1f} 56)"><rect width="{pill_w:.1f}" height="52" rx="26" fill="none" stroke="{TEAL}" stroke-width="2.5"/>'
        f'<circle cx="22" cy="26" r="6" fill="{TEAL}"/><path fill="{TEAL}" transform="translate(38 35)" d="{wip}"/></g>'
    )
    return svg(1280, 640, inner, f"{NAME}: how to develop with LLM agents. Work in progress.")


BEFORE_AFTER = [
    ("Starts coding at once", "Writes a spec you approve"),
    ("Walls of text", "Short reply, clear next step"),
    ("Says done, shows nothing", "Shows the checks it ran"),
    ("Forgets why it decided", "Records decisions as ADRs"),
    ("New habits in every repo", "One set of conventions"),
]
BA_THEMES = {
    # GitHub light and dark backgrounds: the cards sit on them.
    "light": {"card": "#f6f7f8", "line": "#d8dce0", "text": INK, "dim": "#5f666c", "cross": "#9aa1a7"},
    "dark": {"card": NIGHT, "line": "#2c3136", "text": PAPER, "dim": PAPER_FAINT, "cross": "#6b7278"},
}


def before_after(theme):
    """README visual: what an agent does without the playbook, and with it. Two cards, one row per problem."""
    c = BA_THEMES[theme]
    width, col, rowh, top = 870, 400, 64, 70
    x2 = width - col
    height = top + rowh * len(BEFORE_AFTER) + 16
    sun = '<linearGradient id="ba-sun" x1="0" x2="1"><stop offset="0" stop-color="#ffb347"/><stop offset="0.5" stop-color="#ff6a4d"/><stop offset="1" stop-color="#ff3e8e"/></linearGradient>'
    teal = '<linearGradient id="ba-teal" y2="1" x2="0"><stop offset="0" stop-color="#6ff3e4"/><stop offset="1" stop-color="#3ac8e0"/></linearGradient>'

    def text(s, wght, size, x, y, fill, tracking=0.0):
        d, w = text_path(SCHIBSTED, s, wght, size, tracking)
        if w > col - 92:
            raise SystemExit(f"before/after text too wide for its card: {s!r}")
        return f'<path fill="{fill}" transform="translate({x:g} {y:g})" d="{d}"/>'

    p = [f"<defs>{sun}{teal}</defs>",
         f'<rect x="0.5" y="0.5" width="{col - 1}" height="{height - 1}" rx="18" fill="{c["card"]}" stroke="{c["line"]}"/>',
         f'<rect x="{x2 + 1.5}" y="1.5" width="{col - 3}" height="{height - 3}" rx="18" fill="{c["card"]}" stroke="url(#ba-sun)" stroke-width="3"/>',
         text("WITHOUT", 650, 17, 28, 44, c["dim"], 0.16),
         text("WITH AGENT PLAYBOOK", 650, 17, x2 + 28, 44, c["text"], 0.16)]
    for i, (before, after) in enumerate(BEFORE_AFTER):
        y = top + i * rowh + rowh / 2
        for x in (0, x2):
            p.append(f'<path d="M{x + 24} {y - rowh / 2}H{x + col - 24}" stroke="{c["line"]}"/>')
        p.append(f'<path d="M33 {y - 7}l14 14m0 -14l-14 14" stroke="{c["cross"]}" stroke-width="3.2" stroke-linecap="round"/>')
        p.append(text(before, 450, 23, 66, y + 8, c["dim"]))
        p.append(f'<circle cx="{x2 + 40}" cy="{y}" r="15" fill="url(#ba-teal)"/>'
                 f'<path d="M{x2 + 33} {y}l5 5l9 -10" fill="none" stroke="{NIGHT}" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>')
        p.append(text(after, 550, 23, x2 + 68, y + 8, c["text"]))
        p.append(f'<path d="M{col + 20} {y}h30m-9 -8l9 8l-9 8" fill="none" stroke="url(#ba-sun)" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>')
    label = "Without the playbook, an agent: " + "; ".join(b.lower() for b, _ in BEFORE_AFTER) + \
        ". With it: " + "; ".join(a[0].lower() + a[1:] for _, a in BEFORE_AFTER) + "."
    return svg(width, height, "".join(p), label)


def png(svg_text, size):
    return bytes(resvg_py.svg_to_bytes(svg_string=svg_text, width=size, height=size if size else None))


def png_wh(svg_text, width):
    return bytes(resvg_py.svg_to_bytes(svg_string=svg_text, width=width))


def ico(pngs):
    """An .ico file that holds PNG images (supported by every current browser)."""
    head = struct.pack("<HHH", 0, 1, len(pngs))
    offset = 6 + 16 * len(pngs)
    entries, blobs = b"", b""
    for size, data in pngs:
        entries += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(data), offset)
        offset += len(data)
        blobs += data
    return head + entries + blobs


def build():
    """Return {file name: bytes} for every asset. SVGs come first; they are cheap to compare."""
    logo = (HERE / "logo.svg").read_text()
    soc = social()
    files = {
        "logo.svg": logo.encode(),
        "favicon.svg": logo.encode(),
        "wordmark-light.svg": wordmark(INK).encode(),
        "wordmark-dark.svg": wordmark(PAPER).encode(),
        "social-preview.svg": soc.encode(),
        "before-after-light.svg": before_after("light").encode(),
        "before-after-dark.svg": before_after("dark").encode(),
    }
    files["social-preview.png"] = png_wh(soc, 1280)
    for size, name in ((180, "apple-touch-icon.png"), (192, "icon-192.png"), (512, "icon-512.png")):
        files[name] = png(logo, size)
    files["favicon.ico"] = ico([(s, png(logo, s)) for s in (16, 32, 48)])
    return files


# ---------- lock ----------

def inputs_hash():
    h = hashlib.sha256()
    for path in [HERE / "logo.svg", HERE / "build.py", HERE / "requirements.txt", SYNE, SCHIBSTED]:
        h.update(path.name.encode() + b"\0" + path.read_bytes())
    return h.hexdigest()


def lock_text(files):
    lines = [f"{inputs_hash()}  inputs"]
    lines += [f"{hashlib.sha256(data).hexdigest()}  docs/assets/{name}" for name, data in sorted(files.items())]
    return "\n".join(lines) + "\n"


def check():
    """Out of date if a source changed since the last build, or an asset differs from the lock."""
    problems = []
    lock = LOCK.read_text() if LOCK.exists() else ""
    recorded = dict(reversed(line.split("  ", 1)) for line in lock.splitlines() if "  " in line)
    if recorded.get("inputs") != inputs_hash():
        problems.append("brand/logo.svg, build.py, requirements.txt or a font changed since the last build")
    for target, digest in recorded.items():
        if target == "inputs":
            continue
        path = ROOT / target
        if not path.exists() or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            problems.append(f"{target} differs from brand/assets.sha256 (edited by hand?)")
    # SVGs are text: rebuild them and compare, so a change in the build is caught too.
    fresh_svgs = {"wordmark-light.svg": lambda: wordmark(INK), "wordmark-dark.svg": lambda: wordmark(PAPER),
                  "social-preview.svg": social, "before-after-light.svg": lambda: before_after("light"),
                  "before-after-dark.svg": lambda: before_after("dark")}
    for name, make in fresh_svgs.items():
        fresh = make().encode()
        if not (OUT / name).exists() or (OUT / name).read_bytes() != fresh:
            problems.append(f"docs/assets/{name} does not match a fresh build")
    if problems:
        print("Brand assets are out of date. Run: sh brand/build.sh")
        for p in problems:
            print(f"  - {p}")
        return 1
    print("Brand assets match brand/logo.svg.")
    return 0


def main():
    if "--check" in sys.argv[1:]:
        return check()
    files = build()
    OUT.mkdir(parents=True, exist_ok=True)
    for name, data in files.items():
        (OUT / name).write_bytes(data)
    LOCK.write_text(lock_text(files))
    print(f"Wrote {len(files)} assets to docs/assets/ and brand/assets.sha256.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
