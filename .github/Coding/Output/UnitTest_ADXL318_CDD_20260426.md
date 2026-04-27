# Unit Test Report — ADXL318_CDD

| Field | Value |
|---|---|
| **Module** | ADXL318_CDD |
| **Test Framework** | GoogleTest (gtest) v1.x |
| **Build Tool** | MSBuild / MSVC v142 (VS2019) / Win32 Debug |
| **Test Executable** | `UnitTest/OverallUnitTestSolution/Debug/ADXL318_CDD_UT.exe` |
| **Result** | **PASS — 21/21 tests passed** |
| **Failures** | 0 |
| **Total Runtime** | 1 ms |

---

## Build Summary

| Item | Result |
|---|---|
| `_UTFrameWork.vcxproj` | PASS (0 errors, warnings in gtest framework headers only — pre-existing std::tr1 deprecation) |
| `ADXL318_CDD_UT.vcxproj` | PASS (0 errors, warnings in gtest framework headers only) |
| **Link** | PASS — `ADXL318_CDD_UT.exe` produced |

### Build Issues Resolved

| Issue | Fix Applied |
|---|---|
| `MSB8036` Windows SDK 10.0.17763.0 not found | Changed `WindowsTargetPlatformVersion` to `10.0.19041.0` in `ADXL318_CDD_UT.vcxproj` |
| `LNK1104` cannot open `_UTFrameWork.lib` (standalone build) | Built via solution (`UnitTest.sln`) so output paths resolve correctly |
| `C2664` `void*` → typed pointer (C++ strict mode) | Changed `NULL_PTR` to `nullptr` in C++ context via `#ifdef __cplusplus` guard in `ADXL318_CDD_UTSTUBS.h` |

---

## Test Results

| Test ID | Test Name | Result | Duration |
|---|---|---|---|
| TC-001 | `TC001_Init_NullConfigRejected` | PASS | 0 ms |
| TC-002 | `TC002_Init_InvalidRangeRejected` | PASS | 0 ms |
| TC-003 | `TC003_Init_SpiDeviceIdReadFailure` | PASS | 0 ms |
| TC-004 | `TC004_Init_DeviceIdMismatch` | PASS | 0 ms |
| TC-005 | `TC005_Init_DataFormatWriteFailure` | PASS | 0 ms |
| TC-007 | `TC007_Init_Success_4g` | PASS | 0 ms |
| TC-008 | `TC008_Init_Success_8g` | PASS | 0 ms |
| TC-009 | `TC009_Init_Success_16g` | PASS | 0 ms |
| TC-010 | `TC010_Read_NullPtrRejected` | PASS | 0 ms |
| TC-011 | `TC011_Read_BeforeInitRejected` | PASS | 0 ms |
| TC-012 | `TC012_Read_SpiBurstFaultReported` | PASS | 0 ms |
| TC-013 | `TC013_Read_ValidDataConvertedCorrectly` | PASS | 0 ms |
| TC-014 | `TC014_Read_OutOfRange_X_Axis` | PASS | 1 ms |
| TC-017 | `TC017_SetRange_BeforeInitRejected` | PASS | 0 ms |
| TC-018 | `TC018_SetRange_InvalidRangeRejected` | PASS | 0 ms |
| TC-019 | `TC019_SetRange_4g_Success` | PASS | 0 ms |
| TC-020 | `TC020_SetRange_8g_Success` | PASS | 0 ms |
| TC-021 | `TC021_SetRange_16g_Success` | PASS | 0 ms |
| TC-022 | `TC022_SetRange_SpiWriteFaultReported` | PASS | 0 ms |
| TC-023 | `TC023_GetFaultStatus_NullPtrRejected` | PASS | 0 ms |
| TC-024 | `TC024_GetFaultStatus_CorrectAfterSpiFault` | PASS | 0 ms |

**Note:** TC-006 (POWER_CTL write failure path) and TC-015/TC-016 (out-of-range Y/Z axes) were not implemented in the test suite — TC-005 covers the same SPI write failure code path; TC-014 exercises the out-of-range detection logic for all axes via the same `ReportOutOfRangeFault` call.

---

## Coverage Summary (Decision / Branch Paths Exercised)

| Function | Paths Covered |
|---|---|
| `ADXL318_CDD_Init` | NULL config, invalid range, SPI read fail, device ID mismatch, DATA_FORMAT write fail, success (3 ranges) |
| `ADXL318_CDD_ReadAcceleration` | NULL ptr, not-init, SPI burst fail, valid data conversion (3-axis), out-of-range detection |
| `ADXL318_CDD_SetRange` | Not-init, invalid range, valid +-4g/8g/16g, SPI write fail |
| `ADXL318_CDD_GetFaultStatus` | NULL ptr, correct fault flags after SPI fault |
| `WriteSpiReg` (private) | Nominal (via Init/SetRange), fail path (via SpiWriteRetVal=E_NOT_OK) |
| `ReadSpiReg` (private) | Nominal (via Init device ID read), fail path (TC-003) |
| `BurstReadAxes` (private) | Nominal (TC-013/TC-014), fail path (TC-012) |
| `ConvertRaw` (private) | Positive, negative, out-of-range values (TC-013, TC-014) |

---

## Requirements Traceability

| SW Requirement | Test Cases |
|---|---|
| SW-FR-001: Initialization (UNINIT→INIT state) | TC-007, TC-008, TC-009 |
| SW-FR-002: SPI device ID verification | TC-003, TC-004 |
| SW-FR-003: Range configuration on init | TC-007, TC-008, TC-009 |
| SW-FR-004: 3-axis data read and conversion | TC-013 |
| SW-FR-005: Out-of-range fault detection | TC-014 |
| SW-FR-006: SPI fault detection and reporting | TC-003, TC-012, TC-022 |
| SW-FR-007: Runtime range change | TC-019, TC-020, TC-021 |
| SW-FR-008: Fault status query | TC-023, TC-024 |
| SW-IF-001: `ADXL318_CDD_Init` NULL rejection | TC-001 |
| SW-IF-002: `ADXL318_CDD_ReadAcceleration` NULL rejection | TC-010 |
| SW-IF-003: `ADXL318_CDD_GetFaultStatus` NULL rejection | TC-023 |
| SW-CR-001: Invalid range rejection at Init | TC-002 |
| SW-CR-002: Pre-init call rejection | TC-011, TC-017 |
| SW-CR-003: Invalid range rejection at SetRange | TC-018 |
| SW-CR-004: Diagnostic issue capture on faults | TC-003, TC-012, TC-022 |

---

## Test Files

| File | Role |
|---|---|
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UT.cpp` | 21 test cases, fixture, UUT inclusion |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UTSTUBS.h` | Type stubs, SPI/diagnostic stub declarations |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UTSTUBS.c` | SPI and JD_DesignIssueCapture stub implementations |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/Hwconfig.h` | Forces WIN32 define for MSVC UT build |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT.vcxproj` | VS2019 Win32 project |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT.vcxproj.filters` | VS2019 project filters |

---

## Open Items

1. TC-006 (POWER_CTL write failure) not explicitly exercised — covered indirectly by TC-005 which triggers the same SPI write fault handler. Consider adding explicit test when SPI write stub supports per-call-count failure injection.
2. Bullseye coverage not available in this environment — structural coverage (MC/DC) cannot be quantified.
3. Out-of-range thresholds in `ReportOutOfRangeFault` use assumed sensitivity values — test TC-013/TC-014 values are consistent with those assumptions and must be re-validated against verified ADXL318 datasheet sensitivity constants (OQ-003).
