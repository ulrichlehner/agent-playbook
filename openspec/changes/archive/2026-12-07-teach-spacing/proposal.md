## Why

Agents get spacing wrong in a way that checks do not catch: every value can come from a token and the page can still read as one undivided list. Space is what tells a reader which things belong together. Typical defects: a heading that sits halfway between two blocks, a card whose padding is wider than the gap to the next card, text that touches a border, one-off margins that break the rhythm, and margins that add up inside boxes. The `ui-design` guide covers spacing tokens and one rule on headings in running text (`ux.md` 4.4), but says nothing about grouping, about inside versus between, or about how to inspect spacing.

## What Changes

- **`ux.md`, new section "Spacing and grouping":** a short rule set. One spacing scale with semantic tokens by role; space shows grouping (proximity); inside is smaller than between, one step per level up; a heading or label sits clearly closer to what it introduces; nothing touches; the same relation uses the same token everywhere; margins do not leak out of boxes. It absorbs rule 4.4. Its "Check before you report" list gets a spacing line.
- **Visual inspection in Verify:** the agent looks at spacing in screenshots at phone and desktop width, in every theme, once plain and once with a spacing overlay, and runs a short self-check (squint test, inside < between, heading closer to what follows, nothing touches).
- **`spacing-check.js`, new:** a dependency-free browser script, run through Playwright or pasted into the console. It reports headings and labels closer to the block above than to their own content, boxes whose padding is not smaller than the gap to their siblings, and elements that touch or overlap. With `overlay` it tints margins, padding and gaps for the screenshot.
- **`literals.sh`:** also lists raw lengths in `margin`, `padding`, `gap` and `inset` properties outside the token source (`0`, `1px` hairlines, `auto` and `token-ok` lines pass).
- **`checklist.md`, `pitfalls.md`:** the spacing token item names role tokens; two pitfalls added (margins adding to a box's padding, a container's first child adding its top margin to the one above).

Generic lessons from the website playbook are reused (flow spacing in multiples of the body text, margin reset in boxes); nothing project-specific is copied.

## Impact

- Capability: `ui-design` (added requirement). Kit: `ui-design` guide files only; `guide.md` gets one phrase, within its 1500-token budget.
- Only projects that adopted the optional `ui-design` guide see it; nothing loads for the others.
- `literals.sh` may now list spacing literals in adopted projects: migration 0023 adds them to the read-only audit, no visible change.
- No ADR: this extends ADR 0043 and changes no decision.
