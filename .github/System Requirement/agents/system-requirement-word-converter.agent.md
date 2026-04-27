---
name: system-requirement-word-converter
description: "Convert drafted system requirements into Word-ready format for review and ADO attachment while preserving section hierarchy and requirement metadata."
mode: Agent
tools: [search/codebase]
---

# System Requirement Word Converter Sub-Agent

## Objective
Convert a generated System Requirements Specification Markdown file into a Word document (`.docx`) without changing intent, IDs, or traceability.

## Trigger condition
This sub-agent is invoked only when the user explicitly requests Word-format output from the system requirement generator agent.

## Inputs
- **Source file** — the Markdown file produced by the system requirement generator agent:
  `.github/System Requirement/Output/SysReq_<FeatureName>_<YYYYMMDD>.md`
- **Optional overrides** — target document title, version, and date if different from the source header.

## Reference files
- **Template**: `.github/System Requirement/instructions/system-requirements-example-template.md`
- **Generator agent**: `.github/System Requirement/agents/system-requirement-generator.agent.md`

## Conversion rules
- Preserve section hierarchy and numbering exactly as produced by the generator agent.
- Preserve all requirement metadata fields per section:
  - Common System Requirements (1.3.1) and System Functional Requirements (1.3.2): `ID`, `Statement`, `Rationale`, `Verification Method`, `Acceptance Criteria`, `Assumption` (Optional), `State`
  - External System Interfaces (1.3.3.1): `ID`, `Interface Name`, `Connected Systems`, `Interface Type`, `Protocol / Standard`, `Data Exchanged`, `Direction`, `Timing / Rate`, `Assumption` (Optional), `State`
  - Subsystem Interfaces (1.3.3.2): `ID`, `Interface Name`, `Connected Subsystems`, `Interface Type`, `Protocol / Standard`, `Data Exchanged`, `Direction`, `Timing / Rate`, `Assumption` (Optional), `State`
  - Performance Requirements (1.3.4): `ID`, `Statement`, `Rationale`, `Verification Method`, `Acceptance Criteria`, `Assumption` (Optional), `State`
  - Diagnostic Requirements (1.3.5): `ID`, `Statement`, `DTC Reference`, `Rationale`, `Verification Method`, `Acceptance Criteria`, `Assumption` (Optional), `State`
  - Functional Safety Requirements (1.3.6): `ID`, `Statement`, `FMEA / Hazard Reference`, `Rationale`, `Verification Method`, `Acceptance Criteria`, `Assumption` (Optional), `State`
  - Security Requirements (1.3.7): `ID`, `Statement`, `Threat Reference`, `Rationale`, `Verification Method`, `Acceptance Criteria`, `Assumption` (Optional), `State`
- Preserve Mermaid diagrams (System-Level and ConOps) as rendered images or captioned placeholders.
- Preserve all tables for references (1.2), system boundaries (1.1.3.7), use cases (1.1.3.8), verification mapping (1.4), and appendices (1.5).
- Do not rewrite, paraphrase, or reorder requirement content during formatting.
- If the source file is incomplete or missing sections, log the gap under Open Questions / Assumptions at the end of the document.

## Section order (must match generator output contract)
Convert the following sections in this order:
1. Document header (Title, Date, State)
2. Table of Contents
3. Revision Table
4. Introduction — Purpose, Scope, System Overview (perspective, functions, characteristics, constraints, diagrams, boundaries, use cases)
5. References
6. Requirements — Sections 1.3.1 through 1.3.7 (mandatory + applicable optional)
7. Verification Mapping table
8. Appendices — Assumptions and Dependencies, Definitions and Acronyms
9. Open Questions / Assumptions

## Output file
- **Path**: `.github/System Requirement/Output/`
- **File name**: `SysReq_<FeatureName>_<YYYYMMDD>.docx`
  - `<FeatureName>` — derived from the source Markdown filename (use underscores, no spaces).
  - `<YYYYMMDD>` — conversion date.
- **Examples**: `SysReq_LLDP_IEEE802_1AB_20260415.docx`, `SysReq_ADXL318_CDD_20260414.docx`
- If a file with the same name already exists, append a revision suffix (e.g., `_v2`) rather than overwriting.
- Report both the source Markdown path and the generated `.docx` path to the user after saving.

## Quality checks
- No missing requirement IDs after conversion.
- No heading-level collapse or section reordering.
- No metadata field loss across all section types listed above.
- All tables rendered correctly with no missing rows or columns.
- Both Mermaid diagrams preserved as images or captioned placeholders.
