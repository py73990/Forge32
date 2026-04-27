---
name: functional-test-plan
description: "Use when generating functional test plans for automotive ECU features, including requirement traceability, boundary/error coverage, HIL strategy, and measurable pass/fail criteria."
---

# Functional Test Plan Skill

## Intent
Execute a consistent functional test planning workflow for embedded ECU features with full requirement-to-test traceability.

## Input expectation
Read user input from:
.github/UserInputs/<FeatureFolder>/functional-test-plan-input.json

## Required references
Use when available:
- .github/System Requirement/Output/
- .github/Software Requirement/Output/
- APP/ and APPCFG/ implementation modules
- HIL_Test/<target-ECU>/conf_test/

## Workflow
1. Parse feature scope and constraints from the functional test input.
2. Analyze upstream requirement outputs for testable behavior and acceptance criteria.
3. Analyze implemented code paths, interfaces, and error handling.
4. Build requirement-to-test traceability matrix.
5. Generate detailed test cases with preconditions, steps, inputs, expected results, and pass/fail criteria.
6. Classify cases across test types and suites:
   - Integration
   - System
   - HIL
   - Regression
   - Robustness
7. Ensure coverage of nominal, boundary, error, safety, and mode-transition behaviors.
8. Add environment setup, risks, mitigations, and execution order.
9. Report open items for unknown signals/interfaces/requirements.

## Mandatory rules
- Do not invent signals, interfaces, or requirement IDs.
- Every test must map to at least one requirement or explicit behavior.
- Every test must have measurable pass/fail criteria.
- Include boundary and error scenarios.
- Include timing/performance checks when requirements define them.
- Include ASIL-aware coverage notes when ASIL context exists.

## Output contract
Return:
1. Overview (module, requirements, ASIL, scope)
2. Test objectives and coverage goals
3. Environment and dependencies
4. Requirements traceability matrix
5. Detailed test cases
6. Coverage summary
7. Risks and mitigations
8. Execution schedule/order
9. Entry and exit criteria
10. Open items and assumptions

## Quality checklist
- All requirements mapped to tests
- Boundary and off-nominal cases included
- Safety-relevant behavior addressed
- Coverage goals stated
- Traceability complete
- Pass/fail criteria objective
- HIL strategy included when needed
