## ADDED Requirements

### Requirement: Pitfall check by part
In a project that adopted the `ui-design` guide, the agent SHALL read the sections of `pitfalls.md` for the parts its change touches before it builds, SHALL run the matching groups of the pitfall check in `checklist.md` before it reports, and SHALL name those groups in the report.

#### Scenario: Change to a header
- **WHEN** the agent changes a fixed header or a menu
- **THEN** it runs the group "Header, menu, dialog, toast", and the report names the group and says whether a real phone was used

#### Scenario: Second failed fix
- **WHEN** a second fix for the same defect did not hold
- **THEN** the agent stops patching, names the mechanism, and proves it before the next fix

### Requirement: No undefined custom properties
`undefined-vars.sh DIR...` SHALL list each `var(--name)` without a fallback whose name is set nowhere in the given folders, and exit 1 if it finds any. Names set in CSS, in a style attribute, with `@property`, in quotes in script, or built at run time from a fixed start SHALL pass, and so SHALL a line with a `token-ok` comment.

#### Scenario: Component copied from another project
- **WHEN** a copied component uses `var(--radius-3)` and the project has no such token
- **THEN** `undefined-vars.sh src` prints the file, line and name, and exits 1
