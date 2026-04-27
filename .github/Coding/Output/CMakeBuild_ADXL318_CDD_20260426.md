# Build Report — ADXL318_CDD

| Field | Value |
|---|---|
| **Target CPU** | tc3ex (TC3E7, CPU_SERIES TC3EX) |
| **ECU Variant** | C3_500B_JDQ |
| **Build Type** | TARGET (Tasking TriCore) |
| **Toolchain** | Tasking TriCore v6.3r1p3 (`cctc.exe`) |
| **Generator** | Ninja |
| **Result** | PASS |
| **Iterations** | 2 (1 fail → fix → 1 pass) |

---

## Iteration Summary

| Iteration | Errors | Warnings | Fixes Applied |
|---|---|---|---|
| 1 | 5 (ctc E208 in ADXL318_CDD.c) | 0 | Replaced `Spi_DataBufferType` → `Spi_DataType`; replaced `(Spi_NumberOfDataType)` cast → `(UInt16_T)` |
| 2 | 0 | 0 | — |

---

## Iteration 1 — Errors

| File | Line | Error | Diagnosis |
|---|---|---|---|
| `APP/ADXL318_CDD/ADXL318_CDD.c` | 151 | ctc E208: syntax error before `ADXL318_SpiTxBuf` | `Spi_DataBufferType` undefined on TC3xx — type does not exist in `iLLDExt_QSPI_Defs.h` |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | 154 | ctc E208: syntax error before `ADXL318_SpiRxBuf` | same root cause |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | 253 | ctc E208: syntax error before `value` | `(Spi_DataBufferType)` cast unresolved |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | 298 | ctc E208: syntax error before `0x00U` | `(Spi_DataBufferType)` cast unresolved |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | 361 | ctc E208: syntax error before `0x00U` | `(Spi_DataBufferType)` cast unresolved |

**Root cause:** `iLLDExt_QSPI_Defs.h` (the TC3xx QSPI platform header) defines `Spi_DataType` (typedef `uint8`), not `Spi_DataBufferType`. The AUTOSAR SPI handler interface was assumed during design; the TC3xx project uses the iLLD QSPI abstraction instead.

---

## Fixes Applied (cumulative)

| File | Change | Error Fixed |
|---|---|---|
| `APP/ADXL318_CDD/ADXL318_CDD.c` | Replaced all `Spi_DataBufferType` → `Spi_DataType` (static buffer declarations and cast sites) | ctc E208 on lines 151, 154, 252, 253, 297, 298, 356, 361 |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | Replaced `(Spi_NumberOfDataType)` cast → `(UInt16_T)` on Spi_SetupEB count arg (lines 260, 304, 368) | Removed undefined cast type |
| `APP/ADXL318_CDD/ADXL318_CDD_cfg.h` | WIN32 stub block: changed `Spi_DataBufferType` → `Spi_DataType`; removed `Spi_NumberOfDataType` | Type consistency with TC3xx platform |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UTSTUBS.h` | Changed `Spi_DataBufferType` → `Spi_DataType`; removed `Spi_NumberOfDataType` | UT type consistency |
| `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UTSTUBS.c` | Replaced all `Spi_DataBufferType` / `Spi_NumberOfDataType` references | UT type consistency |
| `APPCFG/appDsnIs.h` | Added `DESIGN_ISSUE(ADXL318_CDD_SPI_COMM_FAILURE)` and `DESIGN_ISSUE(ADXL318_CDD_ACCEL_OUT_OF_RANGE)` | Registered diagnostic issue IDs in global `enum DESIGN_ISSUES` |

---

## Warnings

No warnings produced for `APP/ADXL318_CDD/` files. Warnings in `DID_GetSets.c` are pre-existing unrelated to this feature.

---

## Files Compiled (this feature)

- `APP/ADXL318_CDD/ADXL318_CDD.c` — step 2/93 in incremental build ✅
- `APP/ADXL318_CDD/ADXL318_CDD_cfg.c` — step 18/93 in incremental build ✅

---

## Build Artifacts

- `TinyOs_Win32.elf`: yes (pre-existing full build — incremental link skipped as not all objects changed)
- `TinyOs_Win32_CRC.hex`: yes (post-build step completed)
- `BaseEOL.hex`: yes
- `TinyOs_Win32.a2l`: yes

---

## Open Items

1. SPI channel/sequence IDs in `ADXL318_CDD_cfg.h` are placeholder values (0 and 1). Must be assigned to actual `QSPI_CHANNEL` and `QSPI_SEQUENCE` enum values from `SpiConfig.h` before ECU integration — see OQ-001.
2. ADXL318 device ID (`0xE5`) and sensitivity constants must be verified against ADXL318.pdf datasheet — see OQ-003.
