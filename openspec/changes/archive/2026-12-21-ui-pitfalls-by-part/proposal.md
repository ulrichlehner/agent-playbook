## Why

Six web projects fixed the same kinds of UI defects again and again: a header fixed four times on iPhones, layouts that break between phone and desktop, styles that reach a component they were not meant for, a missing token that fails without an error. The fixes stayed in each project's history. The guide's pitfalls file held about 40 of these lessons, but in one flat list that an agent reads once, and no step asked it to check them before reporting.

## What Changes

- **`pitfalls.md` covers the lessons of all six projects**, sorted by the part of the UI an agent touches, with a table that says which sections to read. New sections: shared styles, fixed bars and overlays, page loads and scroll position, themes, controls and forms, text and data, media, search and sharing, builds and deploys, and what to do when a fix does not hold.
- **`checklist.md` gets a pitfall check by part.** The agent runs the groups its change touches and names them in the report.
- **New `undefined-vars.sh`** lists CSS custom properties that are used but set nowhere. A browser drops such a declaration silently.
- **`guide.md`** points to both, before building and before reporting.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-design`: pitfall check by part, undefined custom properties.

## Impact

- Kit: `.agents/skills/ui-design/` (`pitfalls.md`, `checklist.md`, `guide.md`, new `undefined-vars.sh`). No step in projects.
- Footprint: nothing that every session loads. `pitfalls.md` grows from about 9 to 30 KB; an agent reads the sections it needs.
