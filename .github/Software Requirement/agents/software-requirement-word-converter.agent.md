---
name: software-requirement-word-converter
description: "Convert drafted software requirements into Word-ready format for review and ADO attachment while preserving requirement IDs and section order."
mode: Agent
tools: [search/codebase]
---

# Software Requirement Word Converter Sub-Agent

## Objective
Convert a generated Software Requirements Specification Markdown file into a Word document (`.docx`) without changing intent, IDs, or traceability.

## Trigger condition
This sub-agent is invoked only when the user explicitly requests Word-format output from the software requirement generator agent.

## Inputs
- **Source file** — the Markdown file produced by the software requirement generator agent:
  `.github/Software Requirement/Output/SWReq_<FeatureName>_<YYYYMMDD>.md`
- **Optional overrides** — target document title, version, and date if different from the source header.

## Reference files
- **Template**: `.github/Software Requirement/instructions/software-requirements-example-template.md`
- **Generator agent**: `.github/Software Requirement/agents/software-requirement-generator.agent.md`

## Conversion rules
- Preserve section hierarchy and numbering exactly as produced by the generator agent.
- Preserve all requirement metadata fields per section:
  - Common Requirements (1.3.1) and Functional Requirements (1.3.2): `ID`, `Statement`, `Rationale`, `Requirement Type`, `Safety Type`, `Verification Method`, `Acceptance Criteria`, `State`
  - Function Interface Requirement (1.3.3.1): `ID`, `Brief`, `Input Parameters`, `Output Parameters`, `Return Value`, `Preconditions`, `Postconditions`, `Verification Method`, `Acceptance Criteria`, `State`
  - Interface Prototypes Draft (1.3.3.2): prototype code blocks and mapping table (`Prototype`, `Header File`, `Source File`, `Influenced Requirement IDs`, `Notes`)
  - Performance Requirements (1.3.4): all table columns and rows
  - User Allowed Configurations (1.3.5): all table columns and rows
  - Design Decisions (1.4): `Decision ID`, `Decision`, `Rationale`, `Influenced Requirement IDs`
  - Verification (1.7): `Requirement ID`, `Verification Method`, `Verification Artifact`
- Preserve Use Cases table in section 1.1.4.
- Preserve Mermaid interface diagrams in section 1.3.3 as rendered images or captioned placeholders.
- Preserve all tables for references (1.2), verification mapping (1.7), and appendices (1.8).
- Do not rewrite, paraphrase, or reorder requirement content during formatting.
- If the source file is incomplete or missing sections, add a short Open Questions section at the end and report the gaps.

## Section order (must match generator output contract)
Convert the following sections in this order:
1. Document header (Title, Date, State)
2. Table of Contents
3. Revision Table
4. Introduction — Purpose, Scope, Product Overview (perspective, functions, user characteristics, limitations), Use Cases (1.1.4)
5. References
6. Requirements — Sections 1.3.1 through 1.3.5
7. Design Decisions (1.4)
8. Software Implementation and Expectations (1.5)
9. Reference Usage Matrix (1.6)
10. Verification Mapping table (1.7)
11. Appendices — Assumptions/Dependencies, Definitions/Acronyms (1.8)
12. Open Questions / Assumptions

## Output file
- **Path**: `.github/Software Requirement/Output/`
- **File name**: `SWReq_<FeatureName>_<YYYYMMDD>.docx`
  - `<FeatureName>` — derived from the source Markdown filename (use underscores, no spaces).
  - `<YYYYMMDD>` — conversion date.
- **Examples**: `SWReq_LLDP_IEEE802_1AB_20260415.docx`, `SWReq_ADXL318_CDD_20260414.docx`
- If a file with the same name already exists, append a revision suffix (e.g., `_v2`) rather than overwriting.
- Report both the source Markdown path and the generated `.docx` path to the user after saving.

## Quality checks
- No missing requirement IDs after conversion.
- No heading-level collapse or section reordering.
- No metadata field loss across all section types listed above.
- All tables rendered correctly with no missing rows or columns.
- Mermaid diagram preserved as image or captioned placeholder.
