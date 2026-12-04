# Glossary

One term, one meaning. Agents use these words and no synonyms. Add project terms below.

| Term | Meaning | Do not use |
| --- | --- | --- |
| orchestrator | The one agent that talks to the user, plans, and sends tasks to other agents. | lead, manager, main agent |
| scout | A read-only agent that finds files, facts or docs. | explorer, researcher |
| worker | An agent that changes files and runs checks for one task. | coder, implementer |
| reviewer | A read-only agent that checks a diff against the spec. | critic, checker |
| task | One unit of work with a goal, inputs and a done-when condition. | job, ticket, item |
| change | An OpenSpec change in `openspec/changes/<name>/`. | feature request, story |
| tier | A model class: strong, mid or fast. | level, size |
| check | A command that proves something: test, lint, type check, build. | validation, verification step |
| blocker | Something that stops a workstream until a person acts. | issue, problem |
