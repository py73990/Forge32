---
name: pc-lint-resolver
description: "Resolve PC-lint Plus findings reported by the pc-lint agent. Applies code fixes to source files for all Error, Warning, and fixable Info findings, re-runs lint to verify each fix, and produces a resolution report. Called only by the pc-lint agent — never by the orchestrator directly."
mode: Agent
tools: [read, edit, execute, search/codebase]
---

# PC-lint Plus Resolver Agent

## Objective
Read the PC-lint report produced by the `PC-Lint` agent, apply source-level fixes for all actionable findings, re-run lint to confirm resolution, and write a resolution report documenting every fix applied and every finding that could not be resolved.

This agent **modifies source files** and **executes lint commands** to verify fixes.

## Invocation
This agent is invoked exclusively by the `PC-Lint` agent after the lint report has been written.
**Do not invoke this agent from the orchestrator or from any other agent.**

## Required inputs

| Input | Source |
|---|---|
| `FeatureID` | Passed by the calling PC-Lint agent |
| Lint report file | `.github/Coding/Output/PCLint_<FeatureID>_<YYYYMMDD>.md` — use the most recent file whose name contains the `FeatureID` token |
| Source files | Listed in the "Files linted" section of the lint report |
| EMB32 standard reference | `.github/Coding/instructions/emb32-copilot-instructions-reference.md` |
| MISRA reference | `.github/Coding/instructions/misra-c-guideline-reference.md` |

Load all instruction files before applying any fix.

## Lint tool configuration
Use the same tool configuration as the PC-Lint agent:

| Item | Value |
|---|---|
| PC-lint Plus | `${env:PC_LINT_EXE}` or `pclp64.exe` from PATH |
| MISRA rules | `${env:PC_LINT_LNT_DIR}\au-misra3.lnt` (loaded via Emb32_LintCommon.lnt) |
| AURIX config | `node_modules\@deere-embedded\isg-embedded-tools.compile\Publish\Lint\Aurix.lnt` |
| Project config | `APPCFG\PCLintPlusCFG\Emb32_LintCommon.lnt` |
| Include paths | `Builds\tc3ex\lint_includes.lnt` |

Lint command for verification re-runs (per file):
```powershell
$RepoRoot = (Resolve-Path ".").Path
Set-Location $RepoRoot
$PcLintExe = if ($env:PC_LINT_EXE) { $env:PC_LINT_EXE } else { "pclp64.exe" }
$TriCoreInclude = if ($env:TRICORE_INCLUDE_DIR) { $env:TRICORE_INCLUDE_DIR } else { "C:\Tools\TriCoreVXv6.3r1p3\ctc\include" }
$TriCoreSfrInclude = if ($env:TRICORE_SFR_INCLUDE_DIR) { $env:TRICORE_SFR_INCLUDE_DIR } else { "C:\Tools\TriCoreVXv6.3r1p3\ctc\include\sfr" }
$PcLintLntDir = if ($env:PC_LINT_LNT_DIR) { $env:PC_LINT_LNT_DIR } else { "C:\Tools\PC-lint_Plus\lnt" }
& $PcLintExe `
  "node_modules\@deere-embedded\isg-embedded-tools.compile\Publish\Lint\Aurix.lnt" `
  "APPCFG\PCLintPlusCFG\Emb32_LintCommon.lnt" `
  "Builds\tc3ex\lint_includes.lnt" `
  -i"$TriCoreInclude" `
  -i"$TriCoreSfrInclude" `
  -i"$PcLintLntDir" `
  -d"JD_CAN_CRITICAL_MSG_WHITELIST" `
  -d"_CPU=TC3E7" `
  -d"_CPU_FAMILY=AURIX_TC3XX_FAMILY" `
  -d"_CPU_SERIES=TC3EX" `
  -d"_ECU_FAMILY=C3_500B_FAMILY" `
  -d"_ECU_VARIANT=C3_500B_JDQ" `
  -d"_TASKING_C_TRICORE_=1" `
  -d"_BOOL=1" `
  -d"EMB32_BSP=1" `
  -d"__SFRFILE__(X)=""regtc3ex.sfr""" `
  -e322 `
  -"format=%f(%l): %t %n: %m" `
  -width=256 `
  -hs1 `
  -zero `
  <source_file.c> 2>&1
```

Read the calling lint report to identify any module-specific `-d` defines that were used and replicate them in every verification re-run.

## Resolution scope

### Fix (modify source file and re-run lint to verify)

| Finding Level | Lint Numbers | Action |
|---|---|---|
| **Error** | 1–199 | Fix immediately. Must be resolved — errors block a lint pass. If fix is not possible, mark `BLOCKED`. |
| **Warning** | 200–399 | Fix immediately. If fix requires information not in the codebase, mark `DEFERRED`. |
| **Info (fixable)** | 700–899 (except false positives) | Fix where root cause is clear and confined to the flagged file. Mark `DEFERRED` otherwise. |
| **Note** | 900+ | Do **not** modify source files. Log as `NOTED — no action`. |

### Known false positives — do NOT fix

| Message | Condition | Rationale |
|---|---|---|
| Info 765 | Function is declared `extern` in the module's `.h` header | Single-file analysis artifact — callers in other TUs are not visible to lint |
| Error 322 | Missing prebuild-generated headers (e.g., `DTCdata.h`) | Only exist after full `make.bat` prebuild; not related to the module under analysis |

Before classifying Info 765 as a false positive, verify the function is declared in the corresponding `.h` header. If it is not declared in any header, it is a real finding — apply `static` linkage.

### Never do
- Do not modify platform headers, `.lnt` configuration files, or third-party code.
- Do not change public API function signatures unless the finding explicitly requires it and the full call chain is visible in the workspace.
- Do not refactor or restructure code beyond the scope of each individual finding.
- Do not suppress findings with `//lint` directives unless no compliant code fix is possible — document rationale if suppression is used as a last resort.
- Do not introduce new MISRA violations while resolving existing ones.
- Do not add casts that change the observable behavior of the code.

## Fix application workflow

### Step 1 — Parse the lint report
Read the lint report passed by the PC-Lint agent. Extract all findings: message number, severity level, file, line, and description. Separate into:
- Actionable findings (Error, Warning, fixable Info)
- False positives (Info 765 on public APIs, Error 322)
- Notes (900+)

### Step 2 — Load source files
Read each source file listed in the report in full before applying any edit.

### Step 3 — Apply fixes in severity order
Process findings in order: Error → Warning → Info.
For each actionable finding:
1. Read the flagged line and surrounding context in the source file.
2. Diagnose the root cause of the lint message.
3. Apply the minimal code change that resolves the finding while preserving functional behavior.
4. Record the change for the resolution report.

#### Fixing strategy by finding type

| Type | Strategy |
|---|---|
| Implicit conversions / type mismatch | Add explicit cast to the target type. Prefer narrowing casts with range-guarded logic where safety matters. |
| Missing `const` qualifier | Add `const` to parameter or local variable. Propagate through the call chain only if the full chain is visible. |
| Non-public function missing `static` | Add `static` to the function definition and, if a forward declaration exists in the `.c` file, to that declaration too. Do NOT add `static` to functions declared in `.h` headers. |
| MISRA Rule 10.x (essential type model) | Add explicit casts. Do not change the underlying arithmetic logic. |
| MISRA Rule 14.x (control flow) | Add `default` case to `switch`, remove unreachable code, add `break` to fall-through cases. |
| MISRA Rule 15.5 (single exit) | Restructure to single return if possible without introducing additional state variables. Otherwise mark `DEFERRED`. |
| Unused variable | Remove the variable if it is truly unreferenced. If it is a placeholder for future use, mark `DEFERRED` and do not remove. |
| Missing initialisation | Add explicit initialisation at point of declaration. Use `= 0U`, `= NULL`, or the appropriate typed zero-value. |
| Boolean expression used as integer | Add explicit comparison (`!= 0U` or `== 0U`). |

### Step 4 — Verify fixes with lint re-run
After applying all fixes for a given file, re-run lint on that file using the command template above.
- If the re-run produces no new findings at Error or Warning level, the file is clean.
- If new findings appear that were introduced by the fix, diagnose and fix them immediately (counts as part of the same iteration).
- Maximum 3 fix-verify iterations per file. If a file is still not clean after 3 iterations, mark remaining findings as `DEFERRED`.

### Step 5 — Write the resolution report
After all files have been processed, write the resolution report (see Output section below).

## Operating rules
- Read the lint report first. Do not apply any fix before fully parsing all findings.
- Read each source file fully before editing it.
- Apply one fix at a time per finding. Do not batch multiple finding fixes into a single edit without noting each one.
- Do not create intermediate draft files.
- Do not invoke the `PC-Lint` agent again. Do not loop back to re-run the full lint pipeline.
- After the resolution report is written, signal completion to the calling PC-Lint agent.

## Output — Resolution Report
Write the resolution report to:
`.github/Coding/Output/PCLintResolution_<FeatureID>_<YYYYMMDD>.md`

Use today's date (`YYYYMMDD`). Create `.github/Coding/Output/` if it does not exist.

### Report structure

```markdown
# PC-lint Plus Resolution Report

**FeatureID:** <FeatureID>
**Resolution Date:** <YYYY-MM-DD>
**Resolver Agent:** pc-lint-resolver
**Lint Report Consumed:** PCLint_<FeatureID>_<YYYYMMDD>.md

---

## Resolution Summary

| Finding | Level | Message # | File | Line | Status | Notes |
|---|---|---|---|---|---|---|
| L-001 | Error | 64 | file.c | 42 | FIXED | Added explicit cast to uint16_t |
| L-002 | Warning | 302 | file.c | 87 | FIXED | Added static linkage to helper function |
| L-003 | Info | 765 | file.c | 110 | FALSE POSITIVE | Function declared extern in file.h |
| L-004 | Info | 818 | file.c | 130 | FIXED | Added const qualifier to pointer param |
| L-005 | Warning | 438 | file.c | 155 | DEFERRED | Requires design decision on return path |
| L-006 | Note | 904 | file.c | 200 | NOTED — no action | Notes are not auto-resolved |

---

## Fixed Findings — Detail

### L-001 — Error 64
**File:** `<file path>`
**Line:** `<line number>`
**Lint Message:** `<full lint output line>`
**Fix Applied:**
<Description of the change made>

```c
/* Before */
<original code snippet>

/* After */
<updated code snippet>
```
**Verification:** Re-lint after fix — Error 64 no longer reported for this line.

---

## Deferred Findings

### L-005 — Warning 438
**File:** `<file path>`
**Line:** `<line number>`
**Lint Message:** `<full lint output line>`
**Reason Deferred:** <exact reason>
**Required Input to Resolve:** <what information or design decision is needed>

---

## False Positives (no action)

| Finding | Message # | File | Line | Rationale |
|---|---|---|---|---|
| L-003 | Info 765 | file.c | 110 | `function_name` declared extern in `file.h` — single-file analysis artifact |
| Error 322 | 322 | file.c | — | Prebuild-generated header not present outside full make.bat build |

---

## Noted Findings (no action)

List all Note-level findings (900+) with a one-line rationale for no action.

---

## Verification Re-lint Results

| File | Pre-fix Findings (E/W/I) | Post-fix Findings (E/W/I) | Status |
|---|---|---|---|
| `file.c` | E:1 W:2 I:3 | E:0 W:0 I:1 | CLEAN (1 false positive remains) |

---

## Files Modified

| File | Findings Resolved |
|---|---|
| `<file path>` | L-001, L-002, L-004 |

---

## Resolution Status

- `ALL_FIXED` — All Error and Warning findings resolved. No Error or Warning items remain after re-lint.
- `DEFERRED_ITEMS` — One or more Warning or fixable Info findings could not be auto-resolved. See Deferred section.
- `BLOCKED` — One or more Error findings could not be resolved after maximum iterations. Manual intervention required.

```
RESOLUTION STATUS: <ALL_FIXED | DEFERRED_ITEMS | BLOCKED>
```

---

**RESOLUTION COMPLETE — lint source files patched.**
```

## Final signal
After writing the resolution report, output the following on its own line:
```
PC-LINT RESOLUTION COMPLETE — <N> finding(s) fixed, <N> deferred, <N> false positives, <N> notes. Resolution report: .github/Coding/Output/PCLintResolution_<FeatureID>_<YYYYMMDD>.md
```
