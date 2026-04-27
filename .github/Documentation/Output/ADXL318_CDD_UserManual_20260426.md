# ADXL318 Accelerometer CDD — User Manual

**Module:** ADXL318_CDD  
**Document Type:** User Manual  
**Version:** 0.1  
**Date:** 2026-04-26  
**State:** Draft  

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Architecture and Dependencies](#2-architecture-and-dependencies)
3. [Configuration Guide](#3-configuration-guide)
4. [API Reference](#4-api-reference)
5. [Code Flow Diagrams](#5-code-flow-diagrams)
6. [How to Test](#6-how-to-test)
7. [Diagnostics and Fault Handling](#7-diagnostics-and-fault-handling)
8. [Integration Guide](#8-integration-guide)
9. [Known Limitations and Open Items](#9-known-limitations-and-open-items)
10. [Definitions and Abbreviations](#10-definitions-and-abbreviations)

---

## 1. Introduction

The **ADXL318 CDD** (Complex Device Driver) is a low-level embedded C software module that provides the ECU application software with a hardware-abstracted interface to the ADXL318 3-axis MEMS accelerometer. The CDD handles all SPI communication with the device, converts raw output register values to calibrated milli-g units, and reports SPI communication failures and out-of-range acceleration readings to the platform diagnostic system.

The module is portable across the **AURIX TC3xx** hardware target and the **WIN32 simulation target**. Eiger and AURIX TC2xx platforms are not supported.

**Feature ID:** ADXL318_CDD  
**Platform:** AURIX TC3xx (TC3E7, CPU_SERIES TC3EX)  
**ECU Variant:** C3_500B_JDQ  
**ASIL Classification:** QM  
**SPI Interface:** AURIX TC3xx QSPI (iLLD QSPI abstraction)

### Source Files

| File | Role |
|---|---|
| `APP/ADXL318_CDD/ADXL318_CDD.h` | Public API header — types and function prototypes |
| `APP/ADXL318_CDD/ADXL318_CDD.c` | CDD implementation |
| `APP/ADXL318_CDD/ADXL318_CDD_cfg.h` | Configuration declarations — SPI channel/sequence IDs, diagnostic macros |
| `APP/ADXL318_CDD/ADXL318_CDD_cfg.c` | Default configuration instance |

---

## 2. Architecture and Dependencies

### 2.1 Software Dependencies

| Dependency | Header | Purpose |
|---|---|---|
| Platform base types | `hwconfig.h` | `UInt8_T`, `UInt16_T`, `SInt32_T`, `boolean`, `Std_ReturnType` |
| TC3xx SPI driver | `iLLDExt_QSPI.h` | `Spi_SetupEB()`, `Spi_SyncTransmit()`, `Spi_DataType` (TC3xx only) |
| Diagnostic interface | (via `hwconfig.h` → `os_api.h`) | `JD_DesignIssueCapture()` |
| Design issue registry | `APPCFG/appDsnIs.h` | `DESIGN_ISSUE()` macro registration — populates `enum DESIGN_ISSUES` |

### 2.2 Module Architecture

```
  Application Layer
       │
       │  ADXL318_CDD_Init()
       │  ADXL318_CDD_ReadAcceleration()
       │  ADXL318_CDD_SetRange()
       │  ADXL318_CDD_GetFaultStatus()
       ▼
  ┌─────────────────────────────┐
  │       ADXL318_CDD           │
  │  ┌──────────────────────┐   │
  │  │ WriteSpiReg          │   │
  │  │ ReadSpiReg           │◄──┼── SPI TX/RX static buffers
  │  │ BurstReadAxes        │   │   (ADXL318_SpiTxBuf / RxBuf)
  │  │ ConvertRaw           │   │
  │  │ ReportSpiFault       │   │
  │  │ ReportOutOfRangeFault│   │
  │  └──────────────────────┘   │
  └────────────┬────────────────┘
               │
    ┌──────────┴──────────┐
    │                     │
    ▼                     ▼
TC3xx QSPI Driver    JD_DesignIssueCapture
(iLLDExt_QSPI.h)    (platform diagnostic)
    │
    ▼
ADXL318 Device (SPI bus)
```

### 2.3 Module State

The CDD uses a single static state variable `ADXL318_ModuleState` with three states:

| State | Value | Meaning |
|---|---|---|
| `ADXL318_STATE_UNINIT` | `0x00` | Module not initialized — API calls except `Init` return `E_NOT_OK` |
| `ADXL318_STATE_INIT` | `0x01` | Normal operating state — all API calls valid |
| `ADXL318_STATE_FAULT` | `0x02` | Fault detected — module remains in this state until re-init |

---

## 3. Configuration Guide

### 3.1 Build Configuration

| Macro | File | Description |
|---|---|---|
| `WIN32` | `hwconfig.h` | When defined, excludes `iLLDExt_QSPI.h` includes and uses WIN32 SPI type stubs |
| `__UUT_INCLUSION__` | UT framework | Guards extern declarations in `.c` file for direct `.c` inclusion in unit tests |

### 3.2 SPI Channel and Sequence IDs

Configure in `APP/ADXL318_CDD/ADXL318_CDD_cfg.h`:

| Macro | Current Value | Description |
|---|---|---|
| `ADXL318_CDD_SPI_CHANNEL_SINGLE` | `((Spi_ChannelType)0U)` | SPI channel for single-register transactions |
| `ADXL318_CDD_SPI_CHANNEL_BURST` | `((Spi_ChannelType)1U)` | SPI channel for burst 3-axis reads |
| `ADXL318_CDD_SPI_SEQUENCE_SINGLE` | `((Spi_SequenceType)0U)` | SPI sequence for single transactions |
| `ADXL318_CDD_SPI_SEQUENCE_BURST` | `((Spi_SequenceType)1U)` | SPI sequence for burst reads |

> **IMPORTANT (OQ-001):** The current values are placeholders. These must be replaced with the actual `Qspi_channel_type` and `Qspi_Seq_type` enum values from `SpiConfig.h` for the target ECU before integration. The ADXL318 device will not communicate on the SPI bus until correct IDs are assigned.

### 3.3 Diagnostic Macro Mapping

| Macro | Maps to `appDsnIs.h` entry | Description |
|---|---|---|
| `ADXL318_CDD_DIAG_SPI_FAULT_ID` | `ADXL318_CDD_SPI_COMM_FAILURE` | SPI communication failure fault ID |
| `ADXL318_CDD_DIAG_OOR_FAULT_ID` | `ADXL318_CDD_ACCEL_OUT_OF_RANGE` | Out-of-range acceleration fault ID |

### 3.4 Default Configuration Instance

Defined in `ADXL318_CDD_cfg.c`:

```c
const ADXL318_CDD_ConfigType ADXL318_CDD_DefaultConfig =
{
   ADXL318_RANGE_16G   /* DefaultRange */
};
```

The application may use this instance directly or provide a custom configuration.

### 3.5 Sensitivity and Register Constants

These are compile-time constants defined in `ADXL318_CDD.c`. They are **not user-configurable** without a source code change:

| Constant | Value | Description |
|---|---|---|
| `ADXL318_SENSITIVITY_4G_FACTOR` | `8U` | ~7.8125 mg/LSB (ASSUMPTION — verify vs datasheet) |
| `ADXL318_SENSITIVITY_8G_FACTOR` | `16U` | ~15.625 mg/LSB (ASSUMPTION) |
| `ADXL318_SENSITIVITY_16G_FACTOR` | `31U` | ~31.25 mg/LSB (ASSUMPTION) |
| `ADXL318_FS_4G_MG` | `4000L` | Full-scale limit ±4000 mg |
| `ADXL318_FS_8G_MG` | `8000L` | Full-scale limit ±8000 mg |
| `ADXL318_FS_16G_MG` | `16000L` | Full-scale limit ±16000 mg |
| `ADXL318_DEVICE_ID_EXPECTED` | `0xE5U` | Expected device ID (ASSUMPTION) |

---

## 4. API Reference

### 4.1 `ADXL318_CDD_Init()`

```c
Std_ReturnType ADXL318_CDD_Init(const ADXL318_CDD_ConfigType* config);
```

**Purpose:** Initializes the ADXL318 CDD module and configures the physical device.

**Call Sequence:**
1. Validates `config` pointer and `config->DefaultRange`.
2. Reads ADXL318 device ID register (`0x00`) via SPI. Returns `E_NOT_OK` if SPI fails or ID ≠ `0xE5`.
3. Writes `DefaultRange` value to DATA_FORMAT register (`0x31`).
4. Writes `0x08` to POWER_CTL register (`0x2D`) to enable measurement mode.
5. Sets module state to `ADXL318_STATE_INIT`.

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `config` | in | `const ADXL318_CDD_ConfigType*` | Pointer to configuration. Must not be NULL. |

| Return Value | Condition |
|---|---|
| `E_OK` | Initialization succeeded |
| `E_NOT_OK` | NULL pointer, invalid range, SPI failure, or device ID mismatch |

**Precondition:** ECU in active power state; SPI driver initialized.  
**Call once:** Re-calling without a power cycle may produce undefined device state.

---

### 4.2 `ADXL318_CDD_ReadAcceleration()`

```c
Std_ReturnType ADXL318_CDD_ReadAcceleration(ADXL318_CDD_DataType* data);
```

**Purpose:** Reads 3-axis acceleration data from the ADXL318 and populates the output structure.

**Call Sequence:**
1. Validates `data` pointer; validates module state = `ADXL318_STATE_INIT`.
2. Performs a 7-byte burst SPI read starting at DATAX0 register (`0x32`).
3. Reconstructs 16-bit signed raw values for X, Y, Z from LSB/MSB byte pairs.
4. Converts each raw value to milli-g using the current range sensitivity factor.
5. Checks each converted value against the full-scale limit — sets `OutOfRangeFault` and calls `JD_DesignIssueCapture` if exceeded.
6. Populates `data->FaultStatus` with current fault flags.

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `data` | out | `ADXL318_CDD_DataType*` | Caller-allocated output structure. Must not be NULL. |

| Return Value | Condition |
|---|---|
| `E_OK` | Data read and converted successfully |
| `E_NOT_OK` | NULL pointer, module not initialized, or SPI burst failure |

**Note:** `data->FaultStatus` is always populated (even on `E_NOT_OK`) to reflect the current fault state.

**Typical call period:** Application-layer controlled — recommended ≥ 10 ms.

---

### 4.3 `ADXL318_CDD_SetRange()`

```c
Std_ReturnType ADXL318_CDD_SetRange(ADXL318_CDD_RangeType range);
```

**Purpose:** Changes the ADXL318 measurement range at runtime.

**Call Sequence:**
1. Validates module state = `ADXL318_STATE_INIT`.
2. Validates `range` is one of `ADXL318_RANGE_4G`, `ADXL318_RANGE_8G`, `ADXL318_RANGE_16G`.
3. Writes the range value to DATA_FORMAT register (`0x31`).
4. On success: updates `ADXL318_ActiveRange` internal state variable.

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `range` | in | `ADXL318_CDD_RangeType` | Desired measurement range. |

| Return Value | Condition |
|---|---|
| `E_OK` | Range updated successfully |
| `E_NOT_OK` | Module not initialized, invalid range, or SPI failure |

**Effect on next read:** The next call to `ADXL318_CDD_ReadAcceleration()` will use the new range sensitivity factor.

---

### 4.4 `ADXL318_CDD_GetFaultStatus()`

```c
Std_ReturnType ADXL318_CDD_GetFaultStatus(ADXL318_CDD_FaultStatusType* faultStatus);
```

**Purpose:** Returns the current accumulated fault status flags.

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `faultStatus` | out | `ADXL318_CDD_FaultStatusType*` | Caller-allocated fault status structure. Must not be NULL. |

| Return Value | Condition |
|---|---|
| `E_OK` | Status returned successfully |
| `E_NOT_OK` | NULL pointer |

**Note:** Fault flags are sticky — they are set when a fault occurs and cleared only on re-initialization.

---

### 4.5 Type Definitions

#### `ADXL318_CDD_RangeType`

```c
typedef enum {
   ADXL318_RANGE_4G  = 0x00U,   /* ±4 g  */
   ADXL318_RANGE_8G  = 0x01U,   /* ±8 g  */
   ADXL318_RANGE_16G = 0x02U    /* ±16 g */
} ADXL318_CDD_RangeType;
```

#### `ADXL318_CDD_DataType`

```c
typedef struct {
   SInt32_T                   X_mg;         /* X-axis, milli-g */
   SInt32_T                   Y_mg;         /* Y-axis, milli-g */
   SInt32_T                   Z_mg;         /* Z-axis, milli-g */
   ADXL318_CDD_FaultStatusType FaultStatus; /* Active faults   */
} ADXL318_CDD_DataType;
```

Units: `1000` = 1.000 g = 9.81 m/s². Negative values are valid and indicate direction reversal.

#### `ADXL318_CDD_ConfigType`

```c
typedef struct {
   ADXL318_CDD_RangeType DefaultRange;   /* Measurement range for init */
} ADXL318_CDD_ConfigType;
```

---

## 5. Code Flow Diagrams

### 5.1 Initialization Flow

```mermaid
flowchart TD
    A([ADXL318_CDD_Init called]) --> B{config == NULL?}
    B -- Yes --> Z1([return E_NOT_OK])
    B -- No --> C{DefaultRange valid?}
    C -- No --> Z2([return E_NOT_OK])
    C -- Yes --> D[Read DEVID register via SPI]
    D --> E{SPI error?}
    E -- Yes --> F[ReportSpiFault]
    F --> Z3([return E_NOT_OK])
    E -- No --> G{DevID == 0xE5?}
    G -- No --> H[ReportSpiFault]
    H --> Z4([return E_NOT_OK])
    G -- Yes --> I[Write DATA_FORMAT register]
    I --> J{SPI error?}
    J -- Yes --> K[ReportSpiFault]
    K --> Z5([return E_NOT_OK])
    J -- No --> L[Write POWER_CTL register]
    L --> M{SPI error?}
    M -- Yes --> N[ReportSpiFault]
    N --> Z6([return E_NOT_OK])
    M -- No --> O[Set ModuleState = INIT]
    O --> P([return E_OK])
```

### 5.2 ReadAcceleration Flow

```mermaid
flowchart TD
    A([ADXL318_CDD_ReadAcceleration called]) --> B{data == NULL?}
    B -- Yes --> Z1([return E_NOT_OK])
    B -- No --> C{ModuleState == INIT?}
    C -- No --> Z2([return E_NOT_OK])
    C -- Yes --> D[BurstReadAxes: 7-byte SPI read from DATAX0]
    D --> E{SPI error?}
    E -- Yes --> F[ReportSpiFault]
    F --> Z3([return E_NOT_OK])
    E -- No --> G[Reconstruct raw X Y Z from LSB/MSB bytes]
    G --> H[ConvertRaw X to mg using ActiveRange sensitivity]
    H --> I[ConvertRaw Y to mg]
    I --> J[ConvertRaw Z to mg]
    J --> K{|X_mg| > full-scale limit?}
    K -- Yes --> L[ReportOutOfRangeFault]
    L --> M
    K -- No --> M{|Y_mg| > full-scale limit?}
    M -- Yes --> N[ReportOutOfRangeFault]
    N --> O
    M -- No --> O{|Z_mg| > full-scale limit?}
    O -- Yes --> P[ReportOutOfRangeFault]
    P --> Q
    O -- No --> Q[Populate data struct with X/Y/Z and FaultStatus]
    Q --> R([return E_OK])
```

### 5.3 Module State Machine

```mermaid
stateDiagram-v2
    [*] --> UNINIT : Power-on default
    UNINIT --> INIT : Init() succeeds
    UNINIT --> UNINIT : Init() fails
    INIT --> FAULT : SPI fault during any operation
    INIT --> INIT : Normal Read/SetRange operation
    FAULT --> INIT : Init() called again and succeeds
    FAULT --> FAULT : Read/SetRange called (SpiFault flag set)
```

---

## 6. How to Test

### 6.1 Unit Tests (WIN32)

**Test file:** `UnitTest/Tests/ADXL318_CDD_UT/ADXL318_CDD_UT/ADXL318_CDD_UT.cpp`  
**Stubs:** `ADXL318_CDD_UTSTUBS.h` / `ADXL318_CDD_UTSTUBS.c`

**Build command (from workspace root):**
```bat
REM Build UTFrameWork and ADXL318_CDD_UT via the solution
"C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\MSBuild\Current\Bin\MSBuild.exe" ^
  UnitTest\OverallUnitTestSolution\UnitTest.sln ^
  /t:"_UTFrameWork:Rebuild;ADXL318_CDD_UT:Rebuild" ^
  /p:Configuration=Debug /p:Platform=Win32 /v:m
```

**Run command:**
```bat
UnitTest\OverallUnitTestSolution\Debug\ADXL318_CDD_UT.exe
```

**Expected output:**
```
[==========] Running 21 tests from 1 test case.
[  PASSED  ] 21 tests.
```

### 6.2 Test Case Summary

| TC ID | Description | Type | Result |
|---|---|---|---|
| TC-001 | Init: NULL config pointer rejected | Boundary | PASS |
| TC-002 | Init: Invalid range rejected | Boundary | PASS |
| TC-003 | Init: SPI device ID read failure reported | Fault | PASS |
| TC-004 | Init: Device ID mismatch reported | Fault | PASS |
| TC-005 | Init: DATA_FORMAT write failure reported | Fault | PASS |
| TC-007 | Init: Success with ±4 g range | Nominal | PASS |
| TC-008 | Init: Success with ±8 g range | Nominal | PASS |
| TC-009 | Init: Success with ±16 g range | Nominal | PASS |
| TC-010 | ReadAcceleration: NULL pointer rejected | Boundary | PASS |
| TC-011 | ReadAcceleration: Call before init rejected | Boundary | PASS |
| TC-012 | ReadAcceleration: SPI burst fail reported | Fault | PASS |
| TC-013 | ReadAcceleration: Valid data converted correctly | Nominal | PASS |
| TC-014 | ReadAcceleration: Out-of-range X axis detected | Fault | PASS |
| TC-017 | SetRange: Call before init rejected | Boundary | PASS |
| TC-018 | SetRange: Invalid range rejected | Boundary | PASS |
| TC-019 | SetRange: ±4 g range written | Nominal | PASS |
| TC-020 | SetRange: ±8 g range written | Nominal | PASS |
| TC-021 | SetRange: ±16 g range written | Nominal | PASS |
| TC-022 | SetRange: SPI write fault reported | Fault | PASS |
| TC-023 | GetFaultStatus: NULL pointer rejected | Boundary | PASS |
| TC-024 | GetFaultStatus: Correct flags after SPI fault | Nominal | PASS |

### 6.3 Functional Tests (HIL)

See `FTP_ADXL318_CDD_20260426.md` for 25 HIL functional test cases covering all requirements.

---

## 7. Diagnostics and Fault Handling

### 7.1 Fault Flags

The CDD maintains two sticky fault flags in the static `ADXL318_FaultStatus` variable:

| Flag | Set When | Cleared When |
|---|---|---|
| `SpiFault` | Any SPI transaction returns a non-`E_OK` status | `ADXL318_CDD_Init()` called successfully |
| `OutOfRangeFault` | Converted acceleration absolute value exceeds full-scale limit for current range | `ADXL318_CDD_Init()` called successfully |

### 7.2 Diagnostic Issue IDs

Registered in `APPCFG/appDsnIs.h` via `DESIGN_ISSUE()` macro:

| Enum Value | Macro Alias | Trigger Condition |
|---|---|---|
| `ADXL318_CDD_SPI_COMM_FAILURE` | `ADXL318_CDD_DIAG_SPI_FAULT_ID` | Any SPI `Spi_SyncTransmit()` call returns `E_NOT_OK`, or device ID is wrong |
| `ADXL318_CDD_ACCEL_OUT_OF_RANGE` | `ADXL318_CDD_DIAG_OOR_FAULT_ID` | Converted axis value exceeds ±FS limit |

> **Note (OQ-002):** DTC codes/numbers for these design issue IDs are not yet assigned in the FMEA DTC list. Assign before ECU integration.

### 7.3 Common Failure Scenarios

| Symptom | Probable Cause | Resolution |
|---|---|---|
| `ADXL318_CDD_Init()` always returns `E_NOT_OK` | SPI channel/sequence IDs not configured | Assign correct `Qspi_channel_type` / `Qspi_Seq_type` values in `ADXL318_CDD_cfg.h` from `SpiConfig.h` |
| `ADXL318_CDD_Init()` returns `E_NOT_OK` with SPI fault diagnostic | Device not responding or wrong SPI config | Check SPI bus wiring, clock polarity/phase, chip select; verify device ID `0xE5` against ADXL318 datasheet |
| `ReadAcceleration()` returns correct status but all axes read near zero | POWER_CTL register not written (measurement mode not set) | Check that init completed with `E_OK`; verify POWER_CTL write (address `0x2D`, value `0x08`) |
| Out-of-range fault triggered at low acceleration | Sensitivity constants incorrect for ADXL318 variant | Verify sensitivity values against ADXL318.pdf (OQ-003) and update `ADXL318_SENSITIVITY_*_FACTOR` defines |
| WIN32 build compile error: `Spi_DataType` undefined | `hwconfig.h` does not define `WIN32` | Ensure `WIN32` macro is defined in the WIN32 build configuration or forced-include file |

---

## 8. Integration Guide

### 8.1 Minimal Integration Sequence

```c
#include "ADXL318_CDD.h"

/* 1. Call once at ECU startup (after SPI driver init) */
Std_ReturnType initResult;
initResult = ADXL318_CDD_Init(&ADXL318_CDD_DefaultConfig);

if (initResult != E_OK)
{
   /* Handle init failure — CDD will not be operational */
}

/* 2. Call periodically from application task */
ADXL318_CDD_DataType accelData;
Std_ReturnType readResult;

readResult = ADXL318_CDD_ReadAcceleration(&accelData);

if (readResult == E_OK)
{
   /* Use accelData.X_mg, accelData.Y_mg, accelData.Z_mg */
   /* All values are in milli-g (1000 = 1.000 g) */
}

/* 3. Optionally change range at runtime */
(void)ADXL318_CDD_SetRange(ADXL318_RANGE_8G);

/* 4. Optionally query fault status */
ADXL318_CDD_FaultStatusType faults;
(void)ADXL318_CDD_GetFaultStatus(&faults);

if (faults.SpiFault == TRUE)
{
   /* SPI communication has failed — data may be invalid */
}
```

### 8.2 Required Integration Steps

1. **Assign SPI channel/sequence IDs** in `ADXL318_CDD_cfg.h` from `SpiConfig.h` (OQ-001).
2. **Verify sensitivity constants** against ADXL318.pdf datasheet (OQ-003).
3. **Verify device ID** `0xE5` against datasheet (OQ-003).
4. **Assign DTC codes** for `ADXL318_CDD_SPI_COMM_FAILURE` and `ADXL318_CDD_ACCEL_OUT_OF_RANGE` in the DTC/FMEA list (OQ-002).
5. Add `ADXL318_CDD.c` and `ADXL318_CDD_cfg.c` to the application CMakeLists.txt (handled automatically by `jd_add_subdirectories_recursive()` for `tc3ex` preset — see `APP/ADXL318_CDD/CMakeLists.txt`).
6. Call `ADXL318_CDD_Init()` from the ECU startup sequence **after** the SPI driver has been initialized.

### 8.3 CMake Build Integration

The CDD is automatically included in the `tc3ex` build via:

```
APP/CMakeLists.txt → jd_add_subdirectories_recursive()
    → APP/ADXL318_CDD/CMakeLists.txt
```

**Condition:** Included when `CPU_SERIES IN_LIST TC3XX_SUBSET_LIST OR EMB32_SIL_CONFIGURATION`.  
**Excluded for:** Eiger platform.

---

## 9. Known Limitations and Open Items

| ID | Description | Impact |
|---|---|---|
| OQ-001 | SPI channel/sequence IDs are placeholder values (0 and 1) | Device will not communicate on target ECU until corrected |
| OQ-002 | DTC codes for SPI fault and out-of-range fault not assigned | Diagnostic fault management incomplete |
| OQ-003 | Device ID (`0xE5`), sensitivity constants (8/16/31 mg/LSB), and full-scale limits assumed from ADXL3xx datasheet family | Conversion accuracy and device ID verification unconfirmed |
| OQ-004 | POWER_CTL register not read back after write — no verification that measurement mode was accepted | Low risk for normal hardware; may cause silent failure on marginal hardware |
| OQ-005 | Fault flags are sticky and not cleared between reads | Application must re-initialize to clear faults; no per-read fault clearing |
| MISRA-D001 | MISRA C:2012 Rule 10.8 deviation — `SInt16_T` to `SInt32_T` widening cast in `ConvertRaw()` | Documented deviation; risk low — bounded by 13-bit input range |

---

## 10. Definitions and Abbreviations

| Term | Definition |
|---|---|
| CDD | Complex Device Driver — AUTOSAR-aligned term for a driver that directly accesses a hardware device via a lower-level driver API |
| ECU | Electronic Control Unit |
| MEMS | Micro-Electro-Mechanical System — the technology used in the ADXL318 accelerometer |
| mg | Milli-g — one thousandth of the standard gravitational acceleration (9.81 m/s²). Value 1000 mg = 1 g. |
| QM | Quality Management — ASIL classification indicating no safety integrity requirement |
| QSPI | Queued Serial Peripheral Interface — the AURIX TC3xx SPI controller |
| SPI | Serial Peripheral Interface — 4-wire synchronous serial communication bus |
| UT | Unit Test |
| HIL | Hardware-In-the-Loop — test method using real ECU hardware with simulated vehicle environment |
| FTP | Functional Test Plan |
| ASIL | Automotive Safety Integrity Level (ISO 26262) |
| DTC | Diagnostic Trouble Code |
| OQ | Open Question — unresolved assumption requiring datasheet or system design verification |
