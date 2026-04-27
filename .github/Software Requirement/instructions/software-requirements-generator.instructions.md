---
applyTo: "**/*.md"
description: "Use when authoring or reviewing software requirements documents for system engineering outputs."
---

# Software Requirements Generator Instructions

## Purpose
Define quality guardrails for writing software requirements.

## Structure alignment
Generated software requirement content must follow:
.github/Software Requirement/instructions/software-requirements-example-template.md

## Quality writing rules

**Statement**
- Use "shall" for mandatory behavior; never use "should", "may", or "will".
- One testable assertion per requirement — no compound statements.
- State the condition, action, and measurable outcome explicitly.
- Include boundary conditions and fault/error states where applicable.
- Avoid vague qualifiers: "fast", "robust", "appropriate", "sufficient", "etc."

**Required fields** — every requirement entry must include:
- `ID` — unique identifier matching the section prefix (e.g., SW-CR-001, SW-FR-001, SW-IF-001, SW-DD-001)
- `Statement` — what the software shall do
- `Rationale` — why the requirement exists
- `Verification Method` — Test | Analysis | Inspection | Demonstration
- `Acceptance Criteria` — measurable pass/fail condition
- `Assumption` — requirement-relevant assumption (Optional)
- `State` — Draft | Review | Approved

**Section-specific fields** (include only for the relevant section):
- Common Requirements (1.3.1): `Statement`, `Rationale`, `Requirement Type`, `Safety Type`, `Verification Method`, `Acceptance Criteria`
- Functional Requirements (1.3.2): `Statement`, `Rationale`, `Requirement Type`, `Safety Type`, `Verification Method`, `Acceptance Criteria`
- Function Interface Requirement (1.3.3.1): `Brief`, `Input Parameters`, `Output Parameters`, `Return Value`, `Preconditions`, `Postconditions`, `Verification Method`, `Acceptance Criteria`
- Interface Prototypes Draft (1.3.3.2): public prototypes and mapping table (`Prototype`, `Header File`, `Source File`, `Influenced Requirement IDs`, `Notes`)
- Performance Requirements (1.3.4): measurable values for periodicity, response time, timeout behavior, and jitter tolerance
- User Allowed Configurations (1.3.5): parameter ranges/defaults and runtime change allowance
- Design Decisions (1.4): `Decision ID`, `Decision`, `Rationale`, `Influenced Requirement IDs`
- Use Cases (1.1.4): `Use Case ID`, `Use Case Name`, `Primary Actor`, `Brief Description`
- Verification (1.7): requirement-to-verification traceability entries

**Mandatory vs. Required sections (ALL sections required for every output — NO SKIPPING):**
- **Mandatory sections** (1.3.1–1.3.5, 1.1.4, 1.7): must always be populated with full content
- **Required sections** (1.4, 1.5, 1.6, 1.8): must be present in every output; if information is unavailable, log as Open Questions and populate with TBD placeholders, but DO NOT omit the section header or structure
- If information for any required section is unavailable, include the section with "TBD — pending <source>" and log the gap under Open Questions. Never skip a required section.

**Requirement field completeness:**
- NEVER omit Requirement Type or Safety Type from any requirement entry
- NEVER use bullet-list shortcuts; always use full field-based format
- NEVER leave required fields empty

**Process**
- Preserve domain terminology, API naming conventions, and units from source references.
- If user input is incomplete, ask clarifying questions before generating content.
- Do not assume or infer unstated behavior — log gaps under Open Questions / Assumptions.

## Software interface diagrams
One Mermaid diagram is required for section 1.3.3 of the template:

**Software Interface Diagram** (section 1.3.3)
- Type: `flowchart LR`
- Show: module/API boundary, input parameters, output parameters, and return/status path.
- Include relevant external or internal interface dependencies when supported by input references.

Rules:
- Base diagrams strictly on user-provided input or referenced documents.
- Do not invent interfaces, data flows, actors, or dependencies not supported by inputs.
- If interface details are unclear, log them under Open Questions / Assumptions.

## Gap handling
If source input is incomplete or ambiguous, log the gap under Open Questions / Assumptions and list all assumptions explicitly.
