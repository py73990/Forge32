description: "Use when generating technical documentation for automotive ECU software — user manuals, API references, configuration guides, or test documentation. Covers Mermaid diagram generation, requirement traceability, and safety-critical documentation standards."

## File naming convention
Output file: `.github/Documentation/Output/<ModuleName>_<DocType>_<YYYY-MM-DD>.md`
Examples:
- `UDS_ACU_UserManual_2026-04-03.md`
- `SecSafe_API_Reference_2026-04-03.md`

# Documentation Generator Instructions

## Objective
Guide the production of accurate, traceable, and standards-compliant technical documentation for EMB32 automotive ECU software modules.

## Mandatory pre-documentation steps
1. Read all source files listed in user input before writing any documentation.
2. Identify all public functions, macros, typedefs, and configuration parameters in scope.
3. Locate any requirement IDs referenced in comments, commit messages, or linked requirement documents.

## Documentation quality rules
- **Only document implemented behavior** — never include planned, assumed, or desired features.
- **Never guess parameter ranges or return codes** — derive them from source code or header definitions.
- **All Mermaid diagrams must match actual code flow** — validate using `renderMermaidDiagram` tool.
- Use clear, unambiguous language. Avoid passive voice in procedural steps.
- Keep descriptions concise; prefer code examples over lengthy prose for tips.
- Ensure every documented function has: signature, parameter descriptions, return values, and error codes.

## Section-specific guidance

### Introduction
- State the module name, purpose, and what problem it solves in 3–5 sentences.
- List direct software and hardware dependencies (include header file names when possible).
- Include ISO 26262 ASIL level and relevant safety mechanisms if the module is safety-relevant.

### Configuration
- Document every `#define`, `#ifdef`, and configurable parameter that affects module behavior.
- For each parameter: name, type, valid range, default value, and effect.
- Group into: Build Configuration, Memory Configuration, Module Parameters, Integration Configuration.

### Code Flow Diagrams (Mermaid)
Generate diagrams following these rules:
- **Initialization flow**: always include for modules with explicit init functions.
- **Main processing loop**: include for cyclic/runnable tasks.
- **Error handling path**: always show what happens on NULL input, out-of-range, or module-not-initialized.
- **State transitions**: include for any module with an explicit state variable or mode.
- Diagram node labels must match actual function or variable names from source code.
- Validate every diagram with `renderMermaidDiagram` before including in output.
- **Save each validated diagram as a standalone file** in `.github/Documentation/Output/diagrams/` with the naming convention `<ModuleName>_<DiagramType>_<YYYY-MM-DD>.md`. Diagram type tokens: `Flowchart`, `Sequence`, `StateMachine`, `Architecture`. Each standalone file contains only the fenced Mermaid code block.
- Embed the same diagrams inline in the main documentation output file.

Preferred diagram types by use case:
```
flowchart TD   → initialization, data processing, error paths
sequenceDiagram → inter-module calls, CAN/UDS interactions  
stateDiagram-v2 → state machines, operating modes
graph TB        → architecture layers, module dependencies
```

### How to Test
- Reference actual test files by path (e.g., `UnitTest/Tests/ModuleName_UT/`).
- Include exact commands to build and run tests based on project tooling (`UnitTestBuild.bat`).
- Provide a test case table: ID, description, type (Functional/Boundary/Error), expected result.
- Specify MC/DC coverage requirements for ASIL B/C/D modules.

### Debugging and Diagnostics
- List all DTCs the module can set: DTC code, trigger condition, severity, recommended action.
- Document available debug interfaces relevant to the target ECU.
- Include common failure scenarios: symptom, probable cause, step-by-step resolution.

### Definitions and Abbreviations
- Include all abbreviations used in the document, not just general ones.
- Add technical terms specific to this module with precise definitions.

### Tips and Tricks
- Include only tips that apply to this specific module, not generic C coding advice.
- Code examples must compile and reflect actual project type conventions (`UInt8_T`, `Bool_T`, etc.).
- Use the project's actual error code macros (e.g., `UDS_RC_GR`, `UDS_RC_CNC`) in examples.

### High-Level Test Scenarios
Each scenario must follow this structure:
- **Objective** — one-sentence statement of what is being verified
- **Preconditions** — system state required before executing
- **Test Steps** — numbered, concrete actions
- **Expected Results** — measurable, observable outcomes
- **Success Criteria** — explicit pass/fail condition

Mandatory scenarios for every User Manual:
1. Normal Operation Flow
2. Error Recovery (invalid input or dependency failure)
3. Communication Loss (CAN/LIN timeout behavior)
4. Stress / Maximum Load
5. Safety Mechanism Verification (if ASIL-relevant)
6. Power Cycle Resilience (if NVM is used)
7. Integration Testing (if module communicates with other modules)



## Output file requirements
- Format: Markdown (`.md`)
- Main document location: `.github/Documentation/Output/`
- Main document filename: `<ModuleName>_<DocType>_<YYYY-MM-DD>.md`
- Diagram files location: `.github/Documentation/Output/diagrams/`
- Diagram filename: `<ModuleName>_<DiagramType>_<YYYY-MM-DD>.md`
  - DiagramType tokens: `Flowchart`, `Sequence`, `StateMachine`, `Architecture`
  - Each file contains only the fenced Mermaid code block for that diagram
- Include Document Control header: Version, Date, Status, Requirements, ASIL.
- Include Revision History table at the end.
- Include Approval table (Author / Reviewer / Approver).

## Document Control header template
```markdown
## Document Control
- **Module**: <Module Name>
- **Version**: 1.0
- **Date**: YYYY-MM-DD
- **Status**: Draft
- **Requirements**: <REQ-IDs or N/A>
- **ASIL Level**: <A/B/C/D or QM>
```

## Revision History template
```markdown
## Revision History
| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | YYYY-MM-DD | AI-Generated | Initial release |
```

## Abbreviations reference (automotive ECU context)
Always include relevant entries from this set; add module-specific terms as needed:

| Abbreviation | Full Form |
|---|---|
| ACU | Armrest Control Unit |
| ASIL | Automotive Safety Integrity Level |
| AUTOSAR | AUTomotive Open System ARchitecture |
| BSW | Basic Software |
| CAN | Controller Area Network |
| DTC | Diagnostic Trouble Code |
| ECU | Electronic Control Unit |
| E2E | End-to-End protection |
| EEPROM | Electrically Erasable Programmable Read-Only Memory |
| FMI | Failure Mode Indicator |
| FMEA | Failure Mode and Effects Analysis |
| HIL | Hardware-in-Loop |
| ICU | Instrument Cluster Unit |
| LIN | Local Interconnect Network |
| MC/DC | Modified Condition/Decision Coverage |
| MISRA-C | Motor Industry Software Reliability Association C |
| NVM | Non-Volatile Memory |
| RTE | Runtime Environment |
| SPN | Suspect Parameter Number |
| SWC | Software Component |
| UDS | Unified Diagnostic Services |

## Anti-patterns to avoid
- Do not copy-paste comments verbatim as documentation — paraphrase and clarify.
- Do not include TODO/FIXME items from source code in documentation.
- Do not document private/static helper functions in User Manual API sections.
- Do not omit NULL pointer checks or error paths from diagrams — they are safety-critical.
- Do not produce generic diagrams that do not reference actual function names.
