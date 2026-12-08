## ADDED Requirements

### Requirement: Ports carry their tests
A plan that ports, rewrites or migrates code SHALL move the tests with the code in each step, SHALL keep coverage at least as high as before, and SHALL keep the old code until every old test has a passing twin. The plan's tasks SHALL list this test work without the user asking.

#### Scenario: Port to another language
- **WHEN** the user asks to port a Java job to TypeScript
- **THEN** each phase of the plan moves that phase's tests across with the same cases, measures coverage on both sides, and the cutover waits until every Java test has its TypeScript twin

#### Scenario: Migration to a new library
- **WHEN** the plan replaces one library with another
- **THEN** the existing tests stay and pass against the new library, and the plan says how coverage is compared
