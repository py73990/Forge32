---
name: software-requirements-generator
description: "Use when converting feature inputs into structured software requirements using ISO 29148 sections and quality checks."
---

# Software Requirements Generator Skill

## Intent
Transform user-provided feature information into a complete, ISO 29148-aligned Software Requirements Specification document.

## Input expectation
Use completed user input from:
`.github/UserInputs/<FeatureFolder>/software-requirements-agent-input.json`

## Reference files
- **Template**: `.github/Software Requirement/instructions/software-requirements-example-template.md`
- **Instructions**: `.github/Software Requirement/instructions/software-requirements-generator.instructions.md`

## Workflow

### Step 0 - Pre-Generation Verification (GATE — MUST PASS)
Before generating any content:
- [ ] Load and parse the template file; verify all section headings 1.1–1.8 are present
- [ ] Parse user input JSON and extract: feature name, purpose, scope, functions, constraints, references
- [ ] If parent system requirement exists, confirm file path and load it
- [ ] Read `requirementAction` from JSON and confirm it is "Create New Requirement" or "Update Existing Requirement"
- [ ] Verify input is sufficient; if not, stop and request clarifications from user
- If any check fails, **STOP and report blocker; DO NOT proceed to generation**

### Step 1 - Extract inputs
Parse the user input JSON to identify: software/module name, purpose, scope, runtime context, functions, interfaces, timing expectations, configuration constraints, design decisions, and referenced artifacts.

### Step 2 - Populate document header
- Document Title: `<Product or Module> - Software Requirements Specification`
- Date: `<YYYY-MM-DD>`
- State: Draft
- Revision Table with initial version entry.
- Table of Contents matching the template section structure.

### Step 3 - Populate Introduction (1.1)
| Section | Content |
|---|---|
| 1.1.1 Purpose | Purpose of the software |
| 1.1.2 Scope | Software scope, boundaries, expected functionality |
| 1.1.3.1 Product Perspective | Context, interfaces, and constraints |
| 1.1.3.2 Product Functions | Bulleted high-level software functions |
| 1.1.3.3 User Characteristics | User/operator and runtime environment characteristics |
| 1.1.3.4 Limitations | Platform, resource, regulatory, safety, and security limitations |
| 1.1.4 Use Cases | Use case table with Use Case ID, Use Case Name, Primary Actor, Brief Description |

### Step 4 - Populate References (1.2)
Include ISO 29148 and all user-provided references used to generate requirements.

### Step 5 - Draft requirements by section (1.3)
Apply quality rules, required fields, section-specific fields, and mandatory/optional policy from:
`.github/Software Requirement/instructions/software-requirements-generator.instructions.md`

Generate entries for each section in this order:
- **1.3.1 Common Requirements** `[Mandatory]` — ID prefix: `SW-CR-nnn`
- **1.3.2 Functional Requirements** `[Mandatory]` — ID prefix: `SW-FR-nnn`
- **1.3.3 Interface Requirements** `[Mandatory]` — ID prefix: `SW-IF-nnn`; include Mermaid `flowchart LR` diagram and interface prototypes
- **1.3.4 Performance Requirements** `[Mandatory]` — scheduling/periodicity and response/timeout/jitter with measurable values and explicit units
- **1.3.5 User Allowed Configurations** `[Mandatory]` — configuration parameters, ranges/defaults, runtime change allowance, and file separation

### Step 6 - Populate design decisions (1.4)
Capture architecture, interface/data, and error handling decisions with rationale and influenced requirement IDs.

### Step 7 - Populate software implementation and expectations (1.5)
Document implementation intent, runtime/quality expectations, and testability expectations.

### Step 8 - Populate reference usage matrix (1.6)
Map each reference to influenced requirement IDs and summarize influence.

### Step 9 - Build verification table (1.7)
Map each requirement ID to verification method and artifact.

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| `SW-XXX-nnn` | `<Method>` | `<Test case ID or artifact>` |

### Step 10 - Populate appendices (1.8)
- 1.8.1 Assumptions and Dependencies
- 1.8.2 Definitions, Acronyms, and Abbreviations

### Step 11 - Generate software interface diagram (1.3.3)

**Software Interface Diagram**:
- Type: `flowchart LR`
- Show: module/API boundary, input parameters, output parameters, and return/status path.
- Include only supported internal/external dependencies from the provided input.

**Rules:**
- Base diagrams strictly on user-provided input or referenced documents.
- Do not invent interfaces, data flows, actors, or dependencies not supported by inputs.
- If interface details are unclear, log them under Open Questions / Assumptions.

### Step 12 - Validate Output (GATE — MUST PASS before saving)
**Mandatory validation checklist (FAIL if any item fails):**
- [ ] Document header present with Title, Date (YYYY-MM-DD), State, FeatureID
- [ ] Table of Contents contains complete numbered entries (1.1–1.8)
- [ ] Revision Table populated with version, date, author, description
- [ ] Section 1.1 contains all subsections: 1.1.1, 1.1.2, 1.1.3.1–1.1.3.4, 1.1.4 (all required)
- [ ] Section 1.2 contains at least ISO 29148 and all user-provided references
- [ ] Section 1.3 has subsections 1.3.1–1.3.5; EVERY requirement entry has: ID, Statement, Rationale, Requirement Type, Safety Type, Verification Method, Acceptance Criteria, State
  - [ ] No collapsed bullet lists; all requirements in full field-based format
  - [ ] Mermaid flowchart LR diagram present in section 1.3.3
  - [ ] Performance tables (1.3.4) have measurable values with units
  - [ ] Configuration table (1.3.5) includes parameter ranges and runtime change allowance
- [ ] Section 1.4 (Design Decisions) present with minimum 3 DD-xxx entries; each has: Decision ID, Decision, Rationale, Influenced Requirement IDs
- [ ] Section 1.5 (Software Implementation) present with 1.5.1, 1.5.2, 1.5.3 subsections; all required
- [ ] Section 1.6 (Reference Usage Matrix) present with all references mapped to influenced requirement IDs
- [ ] Section 1.7 (Verification) present with table mapping all requirement IDs to Verification Method and Artifact
- [ ] Section 1.8 (Appendices) present with 1.8.1 Assumptions/Dependencies and 1.8.2 Definitions/Acronyms
- [ ] Open Questions / Assumptions section present for any unresolved gaps
- [ ] No unresolved placeholder text in content (TBD/TBG must be logged in Open Questions, not left in body)
- [ ] Section numbering and order exactly matches template

**If ANY validation check fails:**
- [ ] STOP and report the specific missing or invalid item(s)
- [ ] DO NOT save the file
- [ ] Return error to user with list of gaps

### Step 13 - Record Response (only if Step 12 validation passed)
### Step 13 - Record Response (only if Step 12 validation PASSED)
- Save the complete validated document to `.github/Software Requirement/Output/SWReq_<FeatureName>_<YYYYMMDD>.md`.
- Derive `<FeatureName>` from the feature folder name or `featureSummary.featureName` in the input JSON.
- If a file with the same name already exists, append a revision suffix (e.g., `_v2`).
- Confirm the output file path and validation status to the user after saving.
- If Step 12 validation FAILED, do NOT save and report all failures to the user.

## Output contract (ALL items required in EVERY output)
Return:
1. Document header (Title, Date, State, FeatureID)
2. Table of Contents (complete numbered sections 1.1–1.8)
3. Revision Table (minimum 1 entry)
4. Introduction (1.1.1–1.1.4 all required)
5. References (1.2 with at minimum ISO 29148)
6. Requirements (1.3.1–1.3.5 all required; EVERY requirement has ALL mandatory fields)
7. Design Decisions (1.4 with minimum 3 DD-xxx entries)
8. Software Implementation and Expectations (1.5.1–1.5.3 all required)
9. Reference Usage Matrix (1.6)
10. Verification Mapping table (1.7)
11. Appendices (1.8.1–1.8.2 all required)
12. Open Questions / Assumptions (any unresolved gaps)
