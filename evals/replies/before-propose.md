Spec: Explore ✓ → Propose ● → Apply ○ → Archive ○ (add-page-guide)

The plan for the guide is written and passes OpenSpec's strict check. I split it in two, as you chose. This first change covers everything except the "What's new" markers. Those come in a second change, `add-whats-new`, after this one is merged.

**What the plan covers:**

- **Guide button** in the top bar, on every view. It opens a menu: take the tour, browse the concepts, or read "How to read this view".
- **Welcome card** the first time someone opens Lens. It sits above the lead card with "Start tour" and "Later" and never blocks the page. The browser remembers the answer, and the Guide button can show the tour again at any time.
- **Guided tour** with one to three steps per view. Each step opens its view, puts a spotlight on one element and explains it in up to three sentences. You can go back and forward, close it, and pick up later at the same step. It works with the keyboard and screen readers. Steps whose element isn't on the page are skipped.
- **18 concepts** in plain words, such as look-through, excess return, time-weighted return, IRR, percentage points, overlap, drawdown, tracking error and TER. Terms in headings and column headers open their explanation right where they are.
- **"How to read"** notes on each main chart and table, with an example from your own numbers. For example, the treemap note names your largest company, its share and the funds behind it.
- **Privacy:** the browser stores only the guide's state: whether the welcome card was answered, the tour step and the last version seen. No portfolio data is stored and nothing is sent anywhere. The guide explains what figures mean and never gives buy or sell advice.

Without JavaScript, the concepts and "How to read" notes still show up as plain text. The tour itself needs JavaScript. The page also starts remembering the last version you saw, which the "What's new" change will use.

The plan is in [proposal.md](openspec/changes/add-page-guide/proposal.md), [spec.md](openspec/changes/add-page-guide/specs/page-guide/spec.md), [design.md](openspec/changes/add-page-guide/design.md) and [tasks.md](openspec/changes/add-page-guide/tasks.md). It's on the new branch `feat/add-page-guide` and not committed yet.

**Needs you:** review the plan.
**Next:** I build it once you say go, then show you screenshots from the browser before opening a PR.

Should I build it now, or do you want to change the plan first?
