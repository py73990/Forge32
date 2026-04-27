---
name: embedded-c-feature-development
description: "Use when implementing Embedded C features from functional inputs, constraints, and interfaces in EMB32 codebases."
---

# Embedded C Feature Development Skill

## Intent
Execute a repeatable workflow to implement feature code safely and maintainably.

## Input expectation
Use completed input from:
.github/UserInputs/<FeatureFolder>/embedded-c-feature-input.json

Also consume upstream requirement outputs filtered by FeatureID:
- .github/System Requirement/Output/
- .github/Software Requirement/Output/

## Workflow

### Step 1 — Parse Feature Input
- Load `.github/UserInputs/<FeatureFolder>/embedded-c-feature-input.json`.
- Extract and confirm the following fields before proceeding:
  - `featureSummary.objective` — what the feature must accomplish
  - `featureSummary.targetModules` — which `.c/.h` files are in scope
  - `functionalBehavior.triggerConditions`, `mainBehavior`, `alternateErrorBehavior`
  - `interfacesAndData.apis` — existing APIs to use, new APIs required
  - `interfacesAndData.signalsAndData` — inputs and outputs
  - `constraints.timing` — periodicity and worst-case response time
  - `constraints.resourceAndPlatform.memoryBudget`
  - `constraints.safetyAndSecurity`
  - `diagnosticsAndFaultHandling.diagnosticRequirementSummary`

### Step 2 — Analyze Impacted Codebase
- If `Coding` is `"Analyze existing Codebase and Take Decision"` (or empty): read all candidate target files in full before writing any code. Infer target modules, patterns, and integration points from the codebase when `featureSummary` fields are sparse.
- If `Coding` is `"Follow Instructions Only"`: limit analysis to the files explicitly named in `featureSummary.targetModules`.
- Identify:
  - Existing function signatures and call sites that the feature must hook into or extend.
  - Naming conventions (type prefixes, module prefixes, file header format).
  - Indentation and brace style in use (verify against 3-space, BSD left-aligned policy).
  - Existing `#include` dependencies and include guard patterns.
  - Any existing state machines, task periodicities, or OS task registrations relevant to the feature.
  - If `ControllerFamily` is `"ALL"`: note any family-specific constructs already present that the new code must avoid or abstract.
- Locate the platform APIs referenced by the feature (e.g., `os_api.h`, `Hwconfig.h`, `Std_Types.h`) and confirm they cover required types and functions.
- Do NOT make any changes in this step — analysis only.

### Step 3 — Locate and Confirm Target Files
- Confirm the exact absolute paths of all files to be created or modified.
- For each file, determine:
  - Whether it already exists (prefer modifying) or must be created (only if explicitly required).
  - Which section of the file (includes, type definitions, static variables, public functions, private functions, init/task registration) will be touched.
- If a required header or source does not exist and was not explicitly requested, return **BLOCKED**.

### Step 4 — Implement Feature Logic
- Apply **execution control fields** before writing any code:
  - **`Environment`**: if `"Real and WIN32 Simulated"`, ensure every new code path compiles under both `tc3ex` (Tasking TriCore) and `tc3ex_Win32` (MSVC). Use `#ifdef WIN32` guards only where the platform behavior genuinely differs (e.g., hardware register access vs. simulation stub). Do not guard functional logic.
  - **`ControllerFamily`**: if `"ALL"`, use only platform-agnostic BSP APIs. Do not embed family-specific register addresses, MCAL calls, or HAL macros. If a family-specific API is unavoidable, wrap it behind an abstraction and document the assumption.
  - **`Pre Processor Configuration Required`**: if `"Yes"`, apply the macros described in `Describe Pre Processor Configuration` to the designated header or CMakeLists.txt before implementing the logic that depends on them. If `"None"`, do not touch any `#define` or CMake variables.
- Implement in the `.c` file(s) only; keep new logic private (`static`) unless a public API is explicitly required.
- At the start of implementation, initialize or refresh UT environment scaffolding for impacted modules (for example `UnitTest/Tests/<ModuleName>_UT/...`) so execution context is preserved while code evolves.
- Keep UT environment context synchronized with each implementation update that changes APIs, behavior, or interfaces.
- Apply the following mandatory behaviors from `embedded-c-feature-development.instructions.md`:
  - **Deterministic behavior**: no dynamic memory allocation, no recursion unless approved, all code paths are bounded and reachable.
  - **Explicit side effects**: state changes must be documented with a concise inline comment.
  - **Pointer validation**: validate every pointer parameter before dereference; return early or handle error if null.
  - **Boundary checks**: apply range checks on all inputs from external sources (signals, CAN data, sensor values).
  - **Project typedefs**: use `UInt8_T`, `UInt16_T`, `UInt32_T`, `boolean`, `Std_ReturnType`, etc. — never raw `int`, `unsigned`, `char`.
  - **Single exit**: prefer a single return point per function where safety policy requires it.
  - **Switch completeness**: every `switch` must include a `default` case.
  - **Braces**: always use braces for `if`/`else`/`for`/`while` bodies, even single-statement.
  - **Line length**: do not exceed 120 characters per line.
  - **Indentation**: 3 spaces per level, no tabs.
- Implement timing constraints: if a periodicity is specified, register the function in the correct OS task slot (do not create an ad-hoc polling loop).
- Implement fault handling per `alternateErrorBehavior`: report faults via the platform diagnostic API; do not silently swallow errors.

### Step 5 — Update Public/Private Declarations
- **Public API** (new function called from outside the module):
  - Add prototype to the module header (`.h`) with correct parameter types and return type.
  - Ensure the header has an include guard (`#ifndef MODULE_H / #define MODULE_H / #endif`).
  - Do not place variable definitions in headers — use `extern` declarations only.
- **Private helpers** (used only within the `.c` file):
  - Declare `static` at file scope; do not expose in the header.
- **New types or enums**:
  - Place in the header if shared across modules; place in the `.c` file if internal only.
- **Include hygiene**:
  - Add only the `#include` directives actually needed by the new code.
  - Do not duplicate includes already present in the file.

### Step 6 — Validate Conformance
- Cross-check the implemented code against every rule in:
  - `.github/Coding/instructions/embedded-c-feature-development.instructions.md`
  - `.github/Coding/instructions/emb32-copilot-instructions-reference.md`
  - `.github/Coding/instructions/embedded-c-code-review.instructions.md`
- Verify:
  - [ ] All new functions are prototyped before use.
  - [ ] No implicit type conversions (cast intentionally when needed).
  - [ ] No `goto` statements.
  - [ ] No undefined behavior (out-of-bounds access, uninitialized reads, signed overflow).
  - [ ] All `switch` statements have `default`.
  - [ ] Pointer inputs validated before dereference.
  - [ ] No variable definitions in header files.
  - [ ] Existing module interfaces are not broken.
  - [ ] Build compatibility: new files registered in `CMakeLists.txt` or existing `Sources.mk` if required.

### Step 7 — MISRA Compliance Review
- For each new or modified code block, evaluate compliance against `.github/Coding/instructions/misra-c-guideline-reference.md`.
- For each identified deviation, record:
  - **Rule ID** (e.g., MISRA C:2012 Rule 11.3)
  - **Location** (file, line number or function name)
  - **Justification** (why the deviation is necessary)
  - **Risk assessment** (what could go wrong)
  - **Mitigation** (how risk is controlled — review, test, or restricted scope)
- If no static analysis tool is available, perform manual rule-by-rule review for the changed code sections and note that tool-assisted verification is pending.

### Step 8 — Run pc-lint Static Analysis
- Invoke `.github/Coding/agents/pc-lint.agent.md` for all modified files and directly impacted modules.
- Capture the delegated agent output report and summarized findings.
- Fix issues introduced by implementation where feasible, then re-invoke `.github/Coding/agents/pc-lint.agent.md`.
- If pc-lint tooling/config is missing, return **BLOCKED** with exact missing dependency or config path from delegated agent output.

### Step 9 — Compile for tc3ex via CMake
- Invoke `.github/Coding/agents/cmake-build.agent.md` to configure CMake for tc3ex CPU option and compile affected targets.
- Capture delegated build report output and compiler diagnostics.
- If compile errors are caused by implemented changes, fix and re-invoke `.github/Coding/agents/cmake-build.agent.md` until clean or blocked.
- If tc3ex build configuration/toolchain is missing, return **BLOCKED** with exact missing setup from delegated agent output.

### Step 10 — Run gtest Unit Tests
- Build gtest-based unit tests for impacted modules.
- Execute tests and ensure test run passes.
- If tests fail due to implemented changes, fix and rerun until pass or blocked.
- If UT framework/config is missing, return **BLOCKED** with exact missing setup.
- Include confirmation that UT environment scaffolding started with implementation and was updated through fix/retest cycles.

### Step 11 — Generate Reproducibility Execution Context File
- Create an output file at:
  `.github/Coding/Output/CodeImplExecutionContext_<FeatureID>_<YYYYMMDD_HHMMSS>.md`
- Include:
  - FeatureID and feature folder
  - Inputs consumed (user input + requirement output files)
  - Environment selection (Real/Simulated/Both)
  - Exact commands executed (pc-lint, CMake tc3ex configure/build, gtest build/run)
  - Delegated agent reports used (`pc-lint.agent.md`, `cmake-build.agent.md`)
  - Modified files
  - Unit test environment initialization timestamp, scaffold paths, and update notes
  - Review findings summary
  - Static analysis summary
  - Compilation summary and fixes
  - Unit test summary (executed and pass/fail)
  - Final status and blocker reason if any

### Step 12 — Summarize and Return Output
- Produce the output contract below.
- Mark implementation status as `Implemented` or `Blocked`.
- If `Blocked`, list exact missing inputs and the target files that cannot be completed.

### Step 13 — Record Context
- After a successful `Implemented` result, persist key facts to repository memory at `/memories/repo/`.
- Record the following in a feature-scoped file (e.g., `F4_LLDP-feature-context.md`):
  - **Feature ID and name** — from `featureSummary.featureIdJiraAdo` and `featureSummary.featureName`.
  - **Modified files** — list every `.c` and `.h` file changed, with a one-line description of what was added.
  - **New public APIs** — function signatures added to headers, with brief purpose.
  - **Platform APIs used** — any `os_api.h`, `Hwconfig.h`, `Std_Types.h`, or BSP calls introduced.
  - **OS task slot** — task name and periodicity if a new function was registered.
  - **MISRA deviations** — rule IDs and approved deviation references from Step 7.
  - **Known assumptions** — any design assumptions made due to incomplete input fields.
  - **Residual risks** — unverified behaviors or edge cases noted during implementation.
  - **Verification scope** — what must be exercised in unit or integration tests to confirm correctness.
- If the feature is `Blocked`, record the blocked state and missing inputs so the next session can resume without re-analysis.
- Do NOT duplicate information already captured in committed source files — reference file paths instead.

## Output contract
Return:
1. Scope and impacted modules
2. Code changes summary
3. Integration notes
4. Verification notes
5. MISRA compliance/deviation notes
6. pc-lint summary (from `.github/Coding/agents/pc-lint.agent.md`)
7. tc3ex CMake compilation summary (from `.github/Coding/agents/cmake-build.agent.md`, with fixes)
8. Unit test build/execution summary (gtest pass/fail)
9. Execution context output file path
