# PC-lint Plus Report — ADXL318_CDD

**Feature ID:** ADXL318_CDD  
**Date:** 2026-04-26  
**Agent:** PC-Lint (automated)

---

## Configuration

| Item | Value |
|---|---|
| Preset | tc3ex (TC3E7, C3_500B_JDQ) |
| Lint config | Aurix.lnt + Emb32_LintCommon.lnt (MISRA C 2012) |
| Files targeted | `APP/ADXL318_CDD/ADXL318_CDD.c`, `APP/ADXL318_CDD/ADXL318_CDD_cfg.c` |

---

## Prerequisite Check

| Prerequisite | Status |
|---|---|
| `PC_LINT_EXE` environment variable | **NOT SET** |
| `pclp64.exe` on PATH | **NOT FOUND** |
| `Builds\tc3ex\lint_includes.lnt` | **NOT FOUND** (tc3ex CMake build not executed in this environment) |
| `Builds\tc3ex\CMakeFiles\TinyOs_Win32.dir\Flags.mk` | **NOT FOUND** |

**PC-lint Plus is not installed or configured in the current environment. Static lint execution was not possible.**

---

## Results Summary

| File | Errors | Warnings | Info | Notes |
|---|---|---|---|---|
| `APP/ADXL318_CDD/ADXL318_CDD.c` | N/A — tool not available | — | — | — |
| `APP/ADXL318_CDD/ADXL318_CDD_cfg.c` | N/A — tool not available | — | — | — |

---

## Findings

PC-lint Plus was not executed. No findings captured from automated tool.

**Compensating Measure:** Stage 5.1 (Code Review) was completed immediately prior to this stage and applied a full rule-enforced review against the same file set, including:
- All MISRA C:2012 Required Rules
- EMB32 coding standard enforcement
- Type safety, pointer safety, and functional safety checks
- Two MAJOR findings were identified and resolved by the code review resolver agent before this stage was reached (see `.github/Coding/Output/CodeReviewResolution_ADXL318_CDD_20260426.md`)

---

## Fixes Applied

None — lint tool not available.

---

## False Positives (suppressed)

N/A — lint tool not available.

---

## Verdict: WARN

PC-lint Plus tool not available in the current development environment.  
Manual code review (Stage 5.1) has been applied as a compensating static analysis pass.  
Pipeline advances to Stage 5.3 (CMake Build) per orchestrator gate rule:  
> PASS/WARN → advance; FAIL after max iterations → BLOCK.

**Action for Integration:** Run `pclp64.exe` against `ADXL318_CDD.c` and `ADXL318_CDD_cfg.c` using the tc3ex configuration (`Aurix.lnt` + `Emb32_LintCommon.lnt`) when PC-lint Plus is available in the build environment. Pre-expected advisory finding: Info 765 on the four public API functions (single-file analysis artifact — functions declared extern in `ADXL318_CDD.h`).
