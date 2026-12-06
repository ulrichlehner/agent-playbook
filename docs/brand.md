# Brand

The logo is a coach with a cap, a brush moustache and a wink, on a night tile with a purple glow. A playbook needs a coach.

## Change an asset

1. Edit `brand/logo.svg`. It is the only source.
2. Run `sh brand/build.sh` (editor task "Build brand assets").
3. Commit `brand/` and `docs/assets/` together.

The build converts all text to paths, so no asset needs a font. `sh scripts/check.sh` and CI fail when an asset is out of date.

## Files

`sh brand/build.sh` writes these to `docs/assets/`. To change the before/after rows, edit `BEFORE_AFTER` in `brand/build.py` and build again:

| File | Use |
| :-- | :-- |
| `logo.svg` | The mark alone: avatar, app icon. Works from 16 px up. |
| `wordmark-light.svg` | Mark and name, for light backgrounds. The README uses it. |
| `wordmark-dark.svg` | Mark and name, for dark backgrounds. The README uses it. |
| `before-after-light.svg`, `before-after-dark.svg` | The README's before/after picture. Its rows are `BEFORE_AFTER` in `brand/build.py`. |
| `chat-light.svg`, `chat-dark.svg` | The README's chat example, built by `chat()` in `brand/build.py`. |
| `journey-light.svg`, `journey-dark.svg` | The README's "How it works" picture. Its cards are `JOURNEY` in `brand/build.py`. |
| `social-preview.png` | GitHub social preview, 1280 × 640. `social-preview.svg` is its source. |
| `favicon.svg`, `favicon.ico` | Browser tab icon. The `.ico` holds 16, 32 and 48 px. |
| `apple-touch-icon.png` | Home screen icon, 180 px. |
| `icon-192.png`, `icon-512.png` | Web app manifest icons. |

`brand/assets.sha256` records the source and asset hashes of the last build.

## Colours

| Name | Value | Use |
| :-- | :-- | :-- |
| Night | `#151719` | The tile, dark background |
| Ink | `#24282d` | Text on light |
| Paper | `#f1f2f3` | Text on dark |
| Sunset | `#ff3e8e` to `#ff6a4d` to `#ffb347` | The coach, top to bottom, badges |
| Teal | `#6ff3e4` to `#3ac8e0` | The eyes, the work-in-progress label |
| Purple | `#7b2ff7` | The glow at the bottom of the tile |

## Type

- Name: Syne ExtraBold.
- Small caps label and text: Schibsted Grotesk.

Both fonts use the SIL Open Font License. The font files and licenses are in `brand/fonts/`.

## Work in progress

While the version is 0.x, the social preview and the repo description say "work in progress".
