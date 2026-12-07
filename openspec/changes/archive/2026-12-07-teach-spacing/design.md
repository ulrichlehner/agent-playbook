## Context

The `ui-design` guide is optional and loaded on demand. `guide.md` is always read when the guide applies and is near its token budget (1431 of 1500); `ux.md`, `pitfalls.md` and `checklist.md` are read when the task needs them. So the rules go into `ux.md`, and `guide.md` only names the new check.

## Decisions

### Rules: seven lines, one idea each

Draft of the new section in `ux.md` (final wording in the build):

1. **One scale.** Spacing comes from one scale on a 4 px grid (for example 4, 8, 12, 16, 24, 32, 48, 64, 96). Components use role tokens: inset (inside a box), inline gap (icon and label), stack gap (items in a group), group gap, section gap.
2. **Space shows what belongs together.** Related items sit closer; unrelated groups sit further apart. If a reader must use a line or a box to see a group, the spacing failed.
3. **Inside is smaller than between.** A box's padding and the gaps inside a group are smaller than the gap to the next group. Each level up the structure takes at least one step more on the scale.
4. **Headings and labels belong to what follows.** The space above a heading is at least twice the space below it. A field label sits closer to its field than to the field before it.
5. **Nothing touches.** Text never meets a border, an edge or another element. Keep at least the smallest inset step between any two elements.
6. **Same relation, same token.** Equal relations use equal spacing everywhere. Running text spaces its breaks in multiples of the body text size (paragraph, block, heading by level, section), one step each.
7. **Margins stay inside.** Use `gap` in flex and grid layouts rather than margins on children. A box resets the outer margin of its first and last child, and a container's first block drops its top margin.

### Inspect visually, not only by numbers

Tokens can be right while the page reads wrong. Verify adds: screenshots at 375 px and desktop width in every theme, once plain and once with the spacing overlay, then the self-check:

- Squint (or blur the screenshot): do the groups show as clusters without the lines and boxes?
- In every group, is inside smaller than between?
- Is every heading and label closer to what follows than to what comes before?
- Does anything touch?

### `spacing-check.js`: a browser script, not a framework

It must work in any web stack and in the cloud container, so it is one plain script with no dependencies. The agent runs it with Playwright (`page.addScriptTag` then `page.evaluate`) or pastes it into the console. It returns a list of findings (selector, measured gaps, rule) and draws the overlay on request. Thresholds read from options: heading ratio 2, minimum gap 4 px. It skips hidden and zero-size elements. It reports, it does not fail CI: layouts have deliberate exceptions, so the agent judges each finding and says what it accepted.

Non-web platforms use the platform's layout inspector for the overlay and the same self-check.

### `literals.sh`: flag raw spacing lengths

A second pattern finds `margin`, `padding`, `gap`, `row-gap`, `column-gap` and `inset` declarations with a number and unit outside the token source. `0`, `1px`, `auto` and percentages pass. The existing `token-ok` comment allows a bespoke value. The script's usage and exit code stay the same.

## Before and after

A small image shows the same card list with uniform spacing (before) and with spacing that groups (after). It goes in the plan PR for review, not into the kit.

## Risks

- **False findings from the script.** It reports and the agent decides; it never gates CI.
- **`literals.sh` lists more in adopted projects.** The migration turns them into audit items with "no visible change", as for colour literals.
- **Token cost.** About +350 tokens in `ux.md`, +60 in `pitfalls.md` and `checklist.md`, under +20 in `guide.md`. The script is never loaded as text.
