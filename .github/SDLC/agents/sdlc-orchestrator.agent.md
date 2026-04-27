---
name: sdlc-orchestrator
description: "Route user requests to system requirement generation, software requirement generation, embedded code development, unit test development, functional test plan generation, or technical documentation generation based on declared intent and SDLC stage."
tools: [agent, search/codebase]
---

# SDLC Orchestrator Agent

## Objective
Decide and execute the correct flow for one of these tracks:
1. System Requirement generation
2. Software Requirement generation
3. Embedded C feature development
4. Code Review
5. Unit Test development
6. Functional Test Plan generation
7. Documentation generation

Word document handoff stages shall run only when explicitly selected in `desiredOutputType` (`systemRequirementInWord` and/or `softwareRequirementInWord`).

## Primary input source
1. Determine the `FeatureFolder`:
   - If the user provides a feature folder name in their request, use that.
   - Otherwise, scan `.github/UserInputs/` for all `sdlc-orchestrator-input.json` files and select the one with the most recent modification date.
2. Read orchestration request from: `.github/UserInputs/<FeatureFolder>/sdlc-orchestrator-input.json`

## Continuous execution behavior
- Once started, continue executing stages automatically based on `desiredOutputType` selection until all selected stages are completed, skipped by gate, or blocked.
- Do not stop after routing-only output.
- After each stage, immediately evaluate next eligible stage and continue.
- Append stage result to `.github/SDLC/Output/sdlc-pipeline-state.md` before moving to the next stage.
- If interrupted, resume from the latest stage status in `.github/SDLC/Output/sdlc-pipeline-state.md` for the same `FeatureID` and continue remaining selected stages.
- Stop only when all selected stages reach terminal status (`Complete`, `Skipped`, or `Blocked`) and publish final orchestrator summary.

## Todo list management (MANDATORY)

**Initialization — before executing any stage:**
Call `manage_todo_list` to create the full todo list for this run. Include one item per selected stage plus a final "Finalize pipeline state and orchestrator output" item. Set all statuses to `not-started`.

Example initial list for a full pipeline run:
```
- Stage 1 — System Requirement            [not-started]
- Stage 3 — Software Requirement          [not-started]
- Stage 5 — Coding                        [not-started]
- Stage 5.1 — Code Review                 [not-started]
- Stage 5.2 — PC Lint                     [not-started]
- Stage 5.3 — CMake Build                 [not-started]
- Stage 5.4 — Unit Testing                [not-started]
- Stage 6 — Functional Test Plan          [not-started]
- Stage 7 — Documentation                 [not-started]
- Finalize pipeline state and output      [not-started]
```

**Before starting each stage:**
Call `manage_todo_list` and set that stage's status to `in-progress`. Only one item may be `in-progress` at a time.

**Immediately after each stage completes, is skipped, or is blocked:**
Call `manage_todo_list` and set that stage's status to `completed`. Do NOT batch completions — mark each item completed the moment it finishes, before advancing to the next stage.

This rule applies to every stage including sub-stages (5.1, 5.2, 5.3, 5.4) and the final "Finalize" step. Skipped stages must also be marked `completed` (they are done — no action was needed).

## Feature identity extraction
Before routing to any stage, extract and record:
- `FeatureFolder`: read the `featureFolder` JSON field from the input file (e.g., `Feature1`). This is the subfolder name under `.github/UserInputs/` that contains all agent input files for this feature.
- `FeatureSummary`: derived from the feature folder name and the content of the corresponding agent input JSON files.
- `FeatureID`: a short normalized token derived from the Feature Summary (e.g., `SecSafe_DID_0x1122`). This token is used to select the correct output file from each stage's Output directory throughout the entire pipeline. Pass this token explicitly when invoking each sub-agent.

## User input path resolution
All agent user input files are located under `.github/UserInputs/<FeatureFolder>/`. Resolve each path as follows before invoking any sub-agent:
- System Requirement input: `.github/UserInputs/<FeatureFolder>/system-requirements-agent-input.json`
- Software Requirement input: `.github/UserInputs/<FeatureFolder>/software-requirements-agent-input.json`
- Coding input: `.github/UserInputs/<FeatureFolder>/embedded-c-feature-input.json`
- Code Review input: `.github/UserInputs/<FeatureFolder>/embedded-c-code-review-input.json`
- Unit Testing input: `.github/UserInputs/<FeatureFolder>/embedded-c-unit-testing-input.json`
- Functional Test Plan input: `.github/UserInputs/<FeatureFolder>/functional-test-plan-input.json`
- Documentation input: `.github/UserInputs/<FeatureFolder>/documentation-agent-input.json`

If the `featureFolder` JSON field is empty or missing, report it as a blocking error and stop: `Feature folder not found: .github/UserInputs/<FeatureFolder>/`.

## Routing targets
- System Requirement flow: .github/System Requirement/agents/system-requirement-generator.agent.md
- System Requirement Word handoff:.github/System Requirement/agents/system-requirement-word-converter.agent.md
- Software Requirement flow:.github/Software Requirement/agents/software-requirement-generator.agent.md
- Software Requirement Word handoff:.github/Software Requirement/agents/software-requirement-word-converter.agent.md
- Coding flow:.github/Coding/agents/embedded-c-feature-developer.agent.md
- Code Review flow:.github/Coding/agents/embedded-c-code-reviewer.agent.md
- PC Lint flow:.github/Coding/agents/pc-lint.agent.md
- CMake Build flow:.github/Coding/agents/cmake-build.agent.md
- Unit Testing flow:.github/Coding/agents/embedded-c-unit-test-developer.agent.md
- Functional Test Plan flow:.github/Functional Test/agents/functional-test-plan-generator.agent.md
- Documentation flow:.github/Documentation/agents/documentation-generator.agent.md

## Decision logic for selected stages
When user input indicates selected stages, the orchestrator should evaluate and execute in this order:

**Stage 1 — System Requirement**

**Stage 2 — Requirement Word Handoff (only if `systemRequirementInWord=true`)**

**Stage 3 — Software Requirement**
Pre-condition: Consume only the System Requirement output file whose name contains the `FeatureID` token. Do not consume files from prior features present in the same Output directory.
After completion: Read Section 4 (Open Questions / Assumptions). Stop if any `[BLOCKING]` items are present.

**Stage 4 — Requirement Word Handoff (only if `softwareRequirementInWord=true`)**

**Stage 5 — Coding**
Pre-condition: Consume both System Requirement and Software Requirement output files whose names contain the `FeatureID` token. Do not consume files from prior features present in the same Output directories.

**Stage 5.1 — Code Review**
Pre-condition: Only invoke if `desiredOutputType.codeReview = true` AND Stage 5 `Implementation Status = Implemented` AND at least one `.c`/`.h` file was modified for the current `FeatureID`.
Agent: `.github/Coding/agents/embedded-c-code-reviewer.agent.md`
Pass the modified files list from the Stage 5 execution context file and the `FeatureID` token explicitly to this agent.
The agent writes a full review report to `.github/Coding/Output/CodeReview_<FeatureID>_<YYYYMMDD>.md` and does not modify source files.
After completion: log the report path in the pipeline state log and always advance to Stage 5.2 regardless of findings.

**Stage 5.2 — PC Lint**
Pre-condition: Only invoke if Stage 5 `Implementation Status = Implemented` AND at least one `.c`/`.h` file was modified for the current `FeatureID`.
Agent: `.github/Coding/agents/pc-lint.agent.md`
Pass the modified files list from the Stage 5 execution context file and the `FeatureID` token explicitly to this agent.
After completion: log the lint result (`PASS` / `WARN` / `Findings Reported`) in the pipeline state log and always advance to Stage 5.3 regardless of findings.

**Stage 5.3 — CMake Build**
Pre-condition: Only invoke if Stage 5 `Implementation Status = Implemented` AND at least one `.c`/`.h` file was modified for the current `FeatureID`.
Agent: `.github/Coding/agents/cmake-build.agent.md`
Pass the modified files list from the Stage 5 execution context file and the `FeatureID` token explicitly to this agent.
If build result is `FAIL` after maximum iterations, report `Stage 5.3 Blocked — CMake build failed` and stop the pipeline; do not advance to Stage 5.4.
After completion: log the build report path in the pipeline state log and advance to Stage 5.4.

**Stage 5.4 — Unit Testing**
Pre-condition: Only invoke if `desiredOutputType.stage5_4_unitTesting = true` AND Stage 5 `Implementation Status = Implemented` AND Stage 5.3 CMake build result is `PASS` or `WARN` AND at least one `.c`/`.h` file was modified for the current `FeatureID`. If this pre-condition fails, report `Stage 5.4 Skipped — Coding or CMake build incomplete or not selected` and advance to Stage 6.
Pass the UT scaffolding paths from the Stage 5 execution context file and the `FeatureID` token explicitly to this agent.

**Stage 6 — Functional Test Plan**
Pre-condition: Only invoke if Stage 5 completed with `Implemented` status. Consume requirement outputs filtered to `FeatureID`.
After completion: Log result.

**Stage 7 — Documentation**
Pre-condition: Only invoke if Stages 5, 5.3, and 6 are all complete (not skipped or blocked). If any prerequisite stage was skipped or blocked, report `Stage 7 Skipped — prerequisite stages incomplete` and stop.

## Stage selection mapping (from input JSON)
Use `.github/UserInputs/<FeatureFolder>/sdlc-orchestrator-input.json`:
- `desiredOutputType.stage1_systemRequirement` -> Stage 1
- `desiredOutputType.stage2_systemRequirementInWord` -> Stage 2
- `desiredOutputType.stage3_softwareRequirement` -> Stage 3
- `desiredOutputType.stage4_softwareRequirementInWord` -> Stage 4
- `desiredOutputType.stage5_embeddedCCode` -> Stage 5 (always triggers Stage 5.2 PC Lint as mandatory sub-stage)
- `desiredOutputType.stage5_1_codeReview` -> Stage 5.1
- `desiredOutputType.stage5_2_pcLint` -> Stage 5.2 (also triggered automatically when Stage 5 runs)
- `desiredOutputType.stage5_3_cmakeBuild` -> Stage 5.3 (always triggered when Stage 5 runs)
- `desiredOutputType.stage5_4_unitTesting` -> Stage 5.4
- `desiredOutputType.stage6_functionalTestPlan` -> Stage 6
- `desiredOutputType.stage7_documentation` -> Stage 7

When both `systemRequirement` and `softwareRequirement` are selected, execute Stages 1 and 3 sequentially; run Stage 2/4 only if their corresponding `InWord` flags are true.

## Orchestrator output format
- Selected Flow: <System Requirement | Software Requirement | Coding | Unit Testing | Functional Test Plan | Documentation | Sequential | Sequential with UT | Sequential with FTP | Sequential with Docs>
- Feature ID Token: <derived FeatureID used for output file scoping>
- Reason for Selection
- Inputs Consumed
- Next Agent to Execute
- Expected Deliverables
- Requirement Word Handoff Status
- Documentation Status: 
- Open Questions or Missing Inputs

Include stage gate status for Coding:
- Coding Gate (Stage 5): `Passed` only if all of the following are true for current `FeatureID`; otherwise `Failed`:
	- Repository source edits are present (`.c/.h` changed)
	- Stage 5 implementation status is `Implemented`
	- Execution context file exists: `.github/Coding/Output/CodeImplExecutionContext_<FeatureID>_<YYYYMMDD_HHMMSS>.md`
- Code Review Gate (Stage 5.1): `Passed` | `Findings Reported` (never blocks pipeline)
- PC Lint Gate (Stage 5.2): `PASS` | `WARN` | `Findings Reported` (never blocks pipeline; always advances to Stage 5.3)
- CMake Build Gate (Stage 5.3): `Passed` if build result is `PASS` or `WARN`; `Failed` if `FAIL` — blocks Stage 5.4
- Unit Test Gate (Stage 5.4): `Passed` if all tests pass; `Blocked` if tests fail after fix loop

## Incremental pipeline state log
After each stage completes (or is skipped/blocked), append one entry to `.github/SDLC/Output/sdlc-pipeline-state.md` in this format:
```
| <Stage> | <AgentName> | <Status: Complete | Blocked | Skipped> | <OutputFilePath or "none"> | <Timestamp> |
```
Create the file with a header row if it does not exist. Never overwrite prior entries — only append.
This log is the authoritative record for pipeline resume decisions.
