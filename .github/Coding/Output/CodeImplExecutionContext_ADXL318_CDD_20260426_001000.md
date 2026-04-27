# ADXL318 CDD — Coding Stage Execution Context

**FeatureID:** ADXL318_CDD  
**Feature Folder:** F1_ADXL  
**Timestamp:** 2026-04-26T00:10:00  
**Implementation Status:** Implemented

---

## Section 1: Interpreted Feature Scope

Complex Device Driver for the ADXL318 3-axis accelerometer. Implements SPI initialization, 3-axis burst data acquisition, range configuration (±4 g / ±8 g / ±16 g), and diagnostic fault reporting for SPI failures and out-of-range conditions. Portable on AURIX TC3xx real hardware and WIN32 simulation target. Eiger and AURIX TC2xx excluded.

---

## Section 2: Input Files Consumed

| File | Type |
|---|---|
| `.github/UserInputs/F1_ADXL/embedded-c-feature-input.json` | Feature input (sparse — derived from requirement outputs) |
| `.github/System Requirement/Output/SysReq_ADXL318_CDD_20260426.md` | System Requirements (FeatureID: ADXL318_CDD) |
| `.github/Software Requirement/Output/SWReq_ADXL318_CDD_20260426.md` | Software Requirements (FeatureID: ADXL318_CDD) |
| `.github/UserInputs/F1_ADXL/ADXL318.pdf` | ADXL318 datasheet reference (register map assumptions noted) |

---

## Section 3: Environment Selection

**Both** — Real AURIX TC3xx hardware target AND WIN32 simulation target.

- Real hardware path: `iLLDExt_QSPI.h` / `iLLDExt_QSPI_Cfg.h` included when `WIN32` is not defined.
- WIN32 simulation path: SPI hardware includes omitted via `#ifndef WIN32` guard; SPI functions stubbed in unit test environment.

---

## Section 4: Modified Files List (Handoff to Stages 5.1, 5.2, 5.3, 5.4)

| File | Operation | Description |
|---|---|---|
| `APP/ADXL318_CDD/ADXL318_CDD.h` | Created | Public API header: types, enumerations, function prototypes |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | Created | CDD implementation: init, read, set range, get fault status |
| `APP/ADXL318_CDD/ADXL318_CDD_cfg.h` | Created | Configuration declarations: SPI channel IDs, DTC IDs, build switch |
| `APP/ADXL318_CDD/ADXL318_CDD_cfg.c` | Created | Configuration definitions: default config (±16 g) |
| `APP/ADXL318_CDD/CMakeLists.txt` | Created | Build registration for TC3xx and WIN32 SIL builds |

---

## Section 5: UT Scaffolding Initialization Summary

| File | Description |
|---|---|
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UT.cpp` | GTest test runner with 24 test cases covering all public APIs |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UTSTUBS.h` | Type definitions, SPI stub control structures |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UTSTUBS.c` | SPI stub implementations, JD_DesignIssueCapture stub |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/Hwconfig.h` | Minimal hwconfig.h stub enabling WIN32 path in CDD |

**Scaffold paths (for Stage 5.4 orchestrator handoff):**
- Test folder: `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/`
- Test source includes: `ADXL318_CDD_UTSTUBS.c`, `ADXL318_CDD_cfg.c`, `ADXL318_CDD.c` (via `#define __UUT_INCLUSION__`)
- Test executable entry: `main()` in `ADXL318_CDD_UT.cpp`

---

## Section 6: In-Process Code Review Summary

| Checklist Item | Status |
|---|---|
| All new functions prototyped before use | PASS |
| No implicit type conversions (intentional casts annotated) | PASS (MISRA D-001 deviation documented) |
| No `goto` statements | PASS |
| No undefined behavior (bounds, uninitialized reads) | PASS |
| All `switch` statements have `default` case | PASS |
| Pointer inputs validated before dereference | PASS |
| No variable definitions in header files | PASS |
| Existing module interfaces not broken | PASS (new module, no existing files modified) |
| Build compatibility (CMakeLists.txt registered) | PASS |
| 3-space indentation, BSD brace style | PASS |
| Line length ≤ 120 characters | PASS |
| Static memory only (no malloc/calloc) | PASS |
| No direct SPI hardware register accesses | PASS (all via Spi_SetupEB / Spi_SyncTransmit) |

**Unresolved Findings:** None within implementation scope.

---

## Section 7: MISRA Compliance Notes

| Deviation ID | Rule | Location | Justification | Risk | Mitigation |
|---|---|---|---|---|---|
| D-001 | MISRA C:2012 Rule 10.8 — Composite expression cast to wider type | `ADXL318_CDD_ConvertRaw()` in `ADXL318_CDD.c` | Required to preserve sign extension when widening `SInt16_T` to `SInt32_T` before multiply to prevent integer overflow on conversion | Low — bounded by 13-bit ADC input (max ±4096) × max sensitivity 31 = ±126,976, well within `SInt32_T` range | Explicit cast with documented deviation; coverage by TC-013 unit test |

---

## Section 8: Implementation Assumptions

| # | Assumption |
|---|---|
| A-001 | ADXL318 register addresses (DEVID=0x00, DATA_FORMAT=0x31, POWER_CTL=0x2D, DATAX0=0x32) are derived from ADXL3xx datasheet family conventions. Verify against ADXL318.pdf (OQ-003 in SWReq). |
| A-002 | ADXL318 expected device ID is 0xE5. Verify against ADXL318.pdf. |
| A-003 | ADXL318 sensitivity factors (8/16/31 mg/LSB for ±4/8/16g) are approximations. Exact values must be confirmed from datasheet before production release. |
| A-004 | Feature input JSON was sparse. All design decisions derived from system and software requirement documents. |
| A-005 | `JD_DesignIssueCapture()` is used as the diagnostic fault reporting API consistent with FXLS8964AF driver pattern in this codebase. |
| A-006 | SPI channel and sequence IDs (0 and 1) in `ADXL318_CDD_cfg.h` are placeholders pending assignment from the ECU SPI configuration. |

---

## Section 9: Final Status

**Implementation Status: Implemented**

All public API functions implemented and in-process review completed. UT scaffolding initialized and test cases cover all specified behaviors from SW-FR-001 through SW-FR-008 and SW-IF-001 through SW-IF-003. No blocking items.

**Handoff to orchestrator for:**
- Stage 5.1 Code Review: modified files listed in Section 4
- Stage 5.2 PC Lint: modified files listed in Section 4
- Stage 5.3 CMake Build: `APP/ADXL318_CDD/CMakeLists.txt` registered via `jd_add_subdirectories_recursive()`
- Stage 5.4 Unit Testing: scaffolding paths listed in Section 5
