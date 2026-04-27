---
applyTo: "**/*.md"
description: "Use when generating, authoring or reviewing system requirements documents for system engineering outputs."
---

# System Requirements Generator Instructions

## Purpose
Define quality guardrails for writing system requirements.

## Structure alignment
Generated system requirement content must follow:
.github/System Requirement/instructions/system-requirements-example-template.md

## Quality writing rules

**Statement**
- Use "shall" for mandatory behavior; never use "should", "may", or "will".
- One testable assertion per requirement — no compound statements.
- State the condition, action, and measurable outcome explicitly.
- Include boundary conditions and fault/error states where applicable.
- Avoid vague qualifiers: "fast", "robust", "appropriate", "sufficient", "etc."

**Required fields** — every requirement entry must include:
- `ID` — unique identifier matching the section prefix (e.g., SR-COM-001, SR-FUN-001, SR-IF-EXT-001, SR-IF-SUB-001, SR-PERF-001)
- `Statement` — what the system shall do
- `Rationale` — why the requirement exists
- `Verification Method` — Test | Analysis | Inspection | Demonstration
- `Acceptance Criteria` — measurable pass/fail condition
- `Assumption` — requirement-relevant assumption (Optional)
- `State` — Draft | Review | Approved

**Section-specific fields** (include only for the relevant section):
- Common System (1.3.1): `Statement`, `Rationale`, `Verification Method`, `Acceptance Criteria`
- System Functional (1.3.2): `Statement`, `Rationale`, `Verification Method`, `Acceptance Criteria`
- External System Interface (1.3.3.1): `Interface Name`, `Connected Systems`, `Interface Type`, `Protocol / Standard`, `Data Exchanged`, `Direction`, `Timing / Rate`
- Subsystem Interface (1.3.3.2): `Interface Name`, `Connected Subsystems`, `Interface Type`, `Protocol / Standard`, `Data Exchanged`, `Direction`, `Timing / Rate`
- Performance (1.3.4): `Statement` (with measurable threshold and condition)
- Diagnostic (1.3.5): `DTC Reference`
- Functional Safety (1.3.6): `FMEA / Hazard Reference`
- Security (1.3.7): `Threat Reference`

**Mandatory vs. Optional sections:**
- Sections 1.3.1–1.3.4 are mandatory and must always be populated.
- Sections 1.3.5–1.3.7 are optional; include only when applicable to the feature.

**Process**
- Preserve domain terminology and unit conventions from source references.
- If user input is incomplete, ask clarifying questions before generating content.
- Do not assume or infer unstated behavior — log gaps under Open Questions / Assumptions.

## Diagram artifacts
Two Mermaid diagrams are required per section 1.1.3 of the template:

**System-Level Diagram** (section 1.1.3.5)
- Type: `flowchart LR`
- Show: system of interest, external actors, external systems, and directional interfaces between them.

**ConOps Diagram** (section 1.1.3.6)
- Type: `sequenceDiagram`
- Show: primary operational flow — actor triggers, system responses, and external interface exchanges.

Rules:
- Base diagrams strictly on user-provided input or referenced documents.
- Do not invent components, actors, or interactions not supported by inputs.
- If an interface or interaction is unclear, log it under Open Questions / Assumptions.
