---
name: system-requirements-generator
description: "Use when transforming system-level feature inputs into structured system requirements with verification mapping."
---

# System Requirements Generator Skill

## Intent
Transform user-provided feature information into a complete, ISO 29148-aligned System Requirements Specification document.

## Input expectation
Use completed user input from:
`.github/UserInputs/<FeatureFolder>/system-requirements-agent-input.json`

## Reference files
- **Template**: `.github/System Requirement/instructions/system-requirements-example-template.md`
- **Instructions**: `.github/System Requirement/instructions/system-requirements-generator.instructions.md`

## Workflow

### Step 1 — Extract inputs
Parse the user input JSON to identify: system name, scope, use cases, constraints, interface expectations, system boundaries, external actors, external systems, and subsystem relationships.

### Step 2 — Populate document header
- Document Title: `<System Name> - System Requirements Specification`
- Date: `<YYYY-MM-DD>`
- State: Draft
- Revision Table with initial version entry.
- Table of Contents matching the template section structure.

### Step 3 — Populate Introduction (1.1) `[Mandatory]`
| Section | Content | Tag |
|---|---|---|
| 1.1.1 Purpose | Purpose of the system | `[Mandatory]` |
| 1.1.2 Scope | System scope, boundaries, intended outcomes | `[Mandatory]` |
| 1.1.3.1 System Perspective | System context, external entities, interfaces | `[Mandatory]` |
| 1.1.3.2 System Functions | Bulleted list of high-level system functions | |
| 1.1.3.3 User/Operational Characteristics | User profiles, operators, environment | |
| 1.1.3.4 Constraints and Limitations | Regulatory, platform, environmental, safety, security constraints | |

### Step 4 — Generate diagrams (1.1.3.5, 1.1.3.6) `[Mandatory]`

**System-Level Diagram** (1.1.3.5):
- Type: `flowchart LR`
- Show: system of interest, external actors, external systems, directional interfaces between them.

**ConOps Diagram** (1.1.3.6):
- Type: `sequenceDiagram`
- Show: primary operational flow — actor triggers, system responses, external interface exchanges.

**Rules:**
- Base diagrams strictly on user-provided input or referenced documents.
- Do not invent components, actors, or interactions not supported by inputs.
- If an interface or interaction is unclear, log it under Open Questions / Assumptions.

### Step 5 — Populate system boundaries and use cases

**System Boundaries** (1.1.3.7) `[Mandatory]`:

| Element | Inside Boundary | Outside Boundary |
|---|---|---|
| `<Component / Actor>` | Yes/No | Yes/No |

**System Level Use Cases** (1.1.3.8) `[Mandatory]`:

| Use Case ID | Use Case Name | Primary Actor | Brief Description |
|---|---|---|---|
| UC-001 | `<Name>` | `<Actor>` | `<Description>` |

### Step 6 — Populate References (1.2)
Include ISO 29148 and all referenced documents/standards from user input.

### Step 7 — Draft requirements by section (1.3)
Apply quality rules, required fields, section-specific fields, and mandatory/optional policy from:
`.github/System Requirement/instructions/system-requirements-generator.instructions.md`

Generate entries for each section in this order:
- **1.3.1 Common System Requirements** `[Mandatory]` — ID prefix: `SR-COM-nnn`; pattern: `<System> shall <action> when <condition>.`
- **1.3.2 System Functional Requirements** `[Mandatory]` — ID prefix: `SR-FUN-nnn`; pattern: `<System> shall <action> when <condition>.`
- **1.3.3 Interface Requirements** `[Mandatory]` — External interfaces (`SR-IF-EXT-nnn`) and subsystem interfaces (`SR-IF-SUB-nnn`) with required interface fields
- **1.3.4 Performance Requirements** `[Mandatory]` — ID prefix: `SR-PERF-nnn`; pattern: `<System> shall <action> within <measurable threshold> under <condition>.`
- **1.3.5 Diagnostic Requirements** `[Optional]` — ID prefix: `SR-DIAG-nnn`; include `DTC Reference`; only when applicable
- **1.3.6 Functional Safety Requirements** `[Optional]` — ID prefix: `SR-SAF-nnn`; include `FMEA / Hazard Reference`; only when applicable
- **1.3.7 Security Requirements** `[Optional]` — ID prefix: `SR-SEC-nnn`; include `Threat Reference`; only when applicable

### Step 8 — Build verification table (1.4)
Map each requirement ID to its verification method and verification artifact.

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| `SR-XXX-nnn` | `<Method>` | `<Test case ID or artifact>` |

### Step 9 — Populate appendices (1.5)
- **1.5.1 Assumptions and Dependencies** — List all assumptions made and external dependencies.
- **1.5.2 Definitions, Acronyms, and Abbreviations** — Define domain-specific terms used in the document.

### Step 10 — Validate
- Check consistency across sections — no conflicting requirements.
- Verify completeness — all mandatory sections populated.
- Confirm testability — every requirement has measurable acceptance criteria.
- Log any gaps, ambiguities, or incomplete inputs under Open Questions / Assumptions.

### Step 11 — Record response
- Save the complete generated document to `.github/System Requirement/Output/SysReq_<FeatureName>_<YYYYMMDD>.md`.
- Derive `<FeatureName>` from the feature folder name or `featureSummary.featureName` in the input JSON.
- If a file with the same name already exists, append a revision suffix (e.g., `_v2`).
- Confirm the output file path to the user after saving.

## Output contract
Return a complete document matching the template structure:
1. Document header (Title, Date, State)
2. Table of Contents
3. Revision Table
4. Introduction — Purpose, Scope, System Overview (perspective, functions, characteristics, constraints, diagrams, boundaries, use cases)
5. References
6. Requirements — Sections 1.3.1 through 1.3.7 (mandatory + applicable optional)
7. Verification Mapping table
8. Appendices — Assumptions and Dependencies, Definitions and Acronyms
9. Open Questions / Assumptions — for any incomplete or unclear inputs
