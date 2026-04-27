# ADXL318 Accelerometer Complex Device Driver — Software Requirements Specification

**Document Title:** ADXL318 Accelerometer Complex Device Driver — Software Requirements Specification  
**Version:** 0.1  
**Date:** 2026-04-26  
**State:** Draft  
**FeatureID:** ADXL318_CDD

---

## Table of Contents

| Section | Description |
|---|---|
| [Revision Table](#revision-table) | Document change history |
| [1. System of Interest](#1-system-of-interest) | System overview and context |
| [1.1 Introduction](#11-introduction) | Purpose, scope, and system overview |
| [1.1.1 Purpose](#111-purpose) | Purpose of the software |
| [1.1.2 Scope](#112-scope) | Software scope and boundaries |
| [1.1.3 Product Overview](#113-product-overview) | Product perspective, functions, users, and limitations |
| [1.1.3.1 Product Perspective](#1131-product-perspective) | Product context, interfaces, and constraints |
| [1.1.3.2 Product Functions](#1132-product-functions) | High-level software functions |
| [1.1.3.3 User Characteristics](#1133-user-characteristics) | User profiles and operational context |
| [1.1.3.4 Limitations](#1134-limitations) | Governing limitations and constraints |
| [1.1.4 Use Cases](#114-use-cases) | Representative software use cases |
| [1.2 References](#12-references) | Referenced documents and standards |
| [1.3 Requirements](#13-requirements) | Software requirements |
| [1.3.1 Common Requirements](#131-common-requirements) | General software-wide requirements |
| [1.3.2 Functional Requirements](#132-functional-requirements) | Functional behavior requirements |
| [1.3.3 Interface Requirements](#133-interface-requirements) | Interface-level requirements |
| [1.3.3.1 Function Interface Requirements](#1331-function-interface-requirements) | Interface requirement entries |
| [1.3.3.2 Interface Prototypes Draft](#1332-interface-prototypes-draft) | Draft public API prototypes |
| [1.3.4 Performance Requirements](#134-performance-requirements) | Timing and scheduling requirements |
| [1.3.4.1 Scheduling and Periodicity](#1341-scheduling-and-periodicity) | Periodic scheduling requirements |
| [1.3.4.2 Response, Timeout, and Jitter Expectations](#1342-response-timeout-and-jitter-expectations) | Response and timing tolerances |
| [1.3.5 User Allowed Configurations](#135-user-allowed-configurations) | User-configurable parameters |
| [1.4 Design Decisions](#14-design-decisions) | Architecture and design rationale |
| [1.4.1 Architecture Decisions](#141-architecture-decisions) | Architectural decision records |
| [1.4.2 Interface and Data Decisions](#142-interface-and-data-decisions) | Interface and data model rationale |
| [1.4.3 Error Handling and Diagnostics Decisions](#143-error-handling-and-diagnostics-decisions) | Error and diagnostics strategy |
| [1.5 Software Implementation and Expectations](#15-software-implementation-and-expectations) | Implementation intent and runtime expectations |
| [1.5.1 Implementation Intent](#151-implementation-intent) | Module responsibilities and execution model |
| [1.5.2 Runtime and Quality Expectations](#152-runtime-and-quality-expectations) | Performance, resources, and robustness |
| [1.5.3 Testability Expectations](#153-testability-expectations) | Observability and controllability |
| [1.6 Reference Usage Matrix](#16-reference-usage-matrix) | Traceability of references to requirements |
| [1.7 Verification](#17-verification) | Verification traceability table |
| [1.8 Appendices](#18-appendices) | Supporting assumptions and glossary |
| [1.8.1 Assumptions and Dependencies](#181-assumptions-and-dependencies) | Assumptions and dependencies |
| [1.8.2 Definitions, Acronyms, and Abbreviations](#182-definitions-acronyms-and-abbreviations) | Glossary |

---

## Revision Table

| Version | Date | Author | Description of Change |
|---|---|---|---|
| 0.1 | 2026-04-26 | SDLC Orchestrator | Initial Draft — derived from SysReq_ADXL318_CDD_20260426.md and ADXL318 datasheet reference |

---

## 1. System of Interest

### 1.1 Introduction

#### 1.1.1 Purpose

This document defines the software-level requirements for the ADXL318 Accelerometer Complex Device Driver (CDD) for product program C3-500A/B. The CDD provides the ECU application software with a hardware-abstracted, portable C software interface to initialize, configure, and read acceleration data from the ADXL318 3-axis accelerometer device via the AURIX TC3xx SPI peripheral. The CDD additionally detects and reports SPI communication faults and out-of-range acceleration readings via the platform diagnostic interface.

#### 1.1.2 Scope

The ADXL318 CDD software module is scoped to:
- Initialization and configuration of the ADXL318 device over SPI.
- Periodic acquisition of 3-axis (X, Y, Z) raw acceleration data.
- Conversion of raw device output to calibrated engineering units (g).
- Runtime measurement range reconfiguration (±4 g, ±8 g, ±16 g).
- Fault detection (SPI communication failure, out-of-range readings) and diagnostic reporting.
- Portability across real AURIX TC3xx hardware and WIN32 simulation target.

**In Scope:**
- ADXL318 CDD source files: `ADXL318_CDD.c`, `ADXL318_CDD.h`, `ADXL318_CDD_cfg.h`, `ADXL318_CDD_cfg.c`
- SPI communication via AURIX TC3xx SPI driver API
- WIN32 target build support via hardware abstraction layer stubs

**Out of Scope:**
- Eiger platform support
- AURIX TC2xx platform support
- Application-layer signal processing beyond g-unit conversion
- Multi-instance CDD operation

#### 1.1.3 Product Overview

##### 1.1.3.1 Product Perspective

The ADXL318 CDD is a low-level software component in the ECU software stack. It is invoked by the application layer via a well-defined C API. The CDD delegates all physical SPI transactions to the AURIX TC3xx SPI driver abstraction layer. On the WIN32 simulation target, SPI driver calls are fulfilled by a platform-provided HAL stub. The CDD is not aware of application-level data interpretation; it delivers calibrated acceleration data and fault status to the calling application.

##### 1.1.3.2 Product Functions

- Initialize the ADXL318 device by writing configuration registers over SPI.
- Configure the ADXL318 measurement range (±4 g, ±8 g, ±16 g) during initialization and at runtime.
- Read 3-axis raw acceleration data (XOUT, YOUT, ZOUT registers) from the ADXL318 via SPI.
- Convert raw digital output to calibrated acceleration values in engineering units (g).
- Detect SPI communication failures and report diagnostic faults via the platform diagnostic API.
- Detect out-of-range acceleration readings and report diagnostic faults via the platform diagnostic API.
- Provide a hardware-abstracted API compatible with both AURIX TC3xx and WIN32 simulation build targets.

##### 1.1.3.3 User Characteristics

| Actor | Role | Interaction |
|---|---|---|
| ECU Software (Application Layer) | Primary CDD consumer — calls init, read, and range configure APIs | Calls `ADXL318_CDD_Init()`, `ADXL318_CDD_ReadAcceleration()`, `ADXL318_CDD_SetRange()` |
| Platform Diagnostic Interface | Receives fault reports from the CDD | Receives `ADXL318_CDD` fault codes |
| AURIX TC3xx SPI Driver | Executes physical SPI transactions on behalf of CDD | Called by CDD via SPI abstraction API |
| WIN32 SPI HAL Stub | Simulates SPI transactions on WIN32 target | Replaces SPI driver on WIN32 build |

The CDD operates as a callable API module with no autonomous periodic task of its own; all invocations are driven by the application layer task scheduler.

##### 1.1.3.4 Limitations

- The CDD shall support only AURIX TC3xx hardware and WIN32 simulation targets. Eiger and AURIX TC2xx are excluded.
- The CDD shall not directly access SPI hardware registers; all SPI transactions shall go through the platform SPI driver API.
- Only ADXL318-supported measurement ranges (±4 g, ±8 g, ±16 g) shall be accepted as valid configuration values.
- The CDD does not manage ECU power state transitions; it shall only be called while the ECU is in the active power state.
- Memory allocation shall be static; dynamic memory allocation (heap) is prohibited in the CDD.

#### 1.1.4 Use Cases

| Use Case ID | Use Case Name | Primary Actor | Brief Description |
|---|---|---|---|
| UC-001 | Initialize Accelerometer | ECU Software | Application calls `ADXL318_CDD_Init()` with a range parameter; the CDD writes SPI configuration registers, validates device ID, and enters active measurement mode. Returns success or failure status. |
| UC-002 | Read Acceleration Data | ECU Software | Application calls `ADXL318_CDD_ReadAcceleration()`; the CDD reads X, Y, Z output registers via SPI, converts raw values to calibrated g-units, and populates the output data structure. |
| UC-003 | Configure Measurement Range | ECU Software | Application calls `ADXL318_CDD_SetRange()` with a range value; the CDD writes the ADXL318 range selection register over SPI and updates the internal active range state. |
| UC-004 | Detect Communication Fault | CDD (internally triggered) | During any SPI transaction, if the transaction fails or returns an invalid response, the CDD invokes the platform diagnostic API to report the SPI communication fault DTC. |

---

## 1.2 References

| Document / Reference | Version |
|---|---|
| ISO 29148 — Systems and Software Engineering — Requirements Engineering | V2 |
| ADXL318 Product Datasheet | As provided in `.github/UserInputs/F1_ADXL/ADXL318.pdf` |
| SysReq_ADXL318_CDD_20260426.md — ADXL318 System Requirements Specification | 0.1 |
| AURIX TC3xx SPI Driver Interface Specification | As applicable |
| C3-500A/B Product Program Technical Specification | As applicable |

---

## 1.3 Requirements

### 1.3.1 Common Requirements

- **ID:** SW-CR-001
- **Statement:** The ADXL318 CDD software module shall compile and execute without modification on both the AURIX TC3xx real hardware build target and the WIN32 simulation build target.
- **Rationale:** Portability across hardware and simulation targets is required to support software-in-the-loop (SiL) development and test workflows.
- **Requirement Type:** Non-Functional
- **Safety Type:** QM
- **Verification Method:** Test / Inspection
- **Acceptance Criteria:** The CDD source files build without errors in both AURIX TC3xx and WIN32 build configurations; functional API calls return expected results in both environments.
- **State:** Draft

---

- **ID:** SW-CR-002
- **Statement:** The ADXL318 CDD shall use static memory allocation exclusively; dynamic memory allocation (heap) shall not be used anywhere within the CDD module.
- **Rationale:** Embedded automotive software requires deterministic memory usage; dynamic allocation is prohibited by platform coding guidelines to prevent heap fragmentation and non-deterministic timing.
- **Requirement Type:** Non-Functional
- **Safety Type:** QM
- **Verification Method:** Inspection
- **Acceptance Criteria:** Source code review confirms no calls to `malloc`, `calloc`, `realloc`, `free`, or any equivalent dynamic allocator within the CDD module files.
- **State:** Draft

---

- **ID:** SW-CR-003
- **Statement:** The ADXL318 CDD shall not directly access AURIX TC3xx SPI hardware registers; all SPI transactions shall be performed through the platform SPI driver API.
- **Rationale:** Direct register access violates the ECU software architecture layering model and prevents portability to the WIN32 simulation target.
- **Requirement Type:** Non-Functional
- **Safety Type:** QM
- **Verification Method:** Inspection
- **Acceptance Criteria:** Code review confirms no SPI hardware register addresses or direct memory-mapped peripheral accesses are present in the CDD source files; all SPI operations invoke the SPI driver API.
- **State:** Draft

---

- **ID:** SW-CR-004
- **Statement:** The ADXL318 CDD shall be operational exclusively while the ECU controller is in the active (awake) power state; behavior during sleep, standby, or reset transitions is undefined and shall not be invoked by the application.
- **Rationale:** The CDD has no power state management and relies on the SPI driver and ADXL318 hardware being active; calling CDD functions outside the active state may produce undefined results.
- **Requirement Type:** Non-Functional
- **Safety Type:** QM
- **Verification Method:** Inspection / Test
- **Acceptance Criteria:** CDD API contracts document that calls are valid only during the ECU active state; test confirms correct operation during active state and that power-state guard preconditions are documented.
- **State:** Draft

---

### 1.3.2 Functional Requirements

#### 1.3.2.1 Functional Requirements

- **ID:** SW-FR-001
- **Statement:** The ADXL318 CDD shall initialize the ADXL318 device by performing a SPI device ID register read and returning `E_NOT_OK` if the received device ID does not match the expected ADXL318 device identifier.
- **Rationale:** Device ID validation at initialization ensures the correct device is connected on the SPI bus and prevents configuration of an unintended peripheral.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test
- **Acceptance Criteria:** When `ADXL318_CDD_Init()` is called with a valid configuration and the device ID SPI read returns the correct ADXL318 identifier, the function returns `E_OK`; when the device ID read returns an incorrect value or a SPI error occurs, the function returns `E_NOT_OK`.
- **State:** Draft

---

- **ID:** SW-FR-002
- **Statement:** The ADXL318 CDD shall write the ADXL318 range selection register via SPI during initialization to configure the measurement range specified in the input configuration parameter.
- **Rationale:** The measurement range must be set before any acceleration data is read to ensure the ADXL318 provides output data calibrated to the correct full-scale range.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test
- **Acceptance Criteria:** After `ADXL318_CDD_Init()` completes with `E_OK`, a SPI readback of the ADXL318 range selection register returns the value corresponding to the range specified in the initialization configuration; test covers all three valid range values (±4 g, ±8 g, ±16 g).
- **State:** Draft

---

- **ID:** SW-FR-003
- **Statement:** The ADXL318 CDD shall read the ADXL318 XOUT, YOUT, and ZOUT registers in a single SPI transaction sequence and store the raw 16-bit signed integer values for each axis in the output data structure when `ADXL318_CDD_ReadAcceleration()` is called.
- **Rationale:** Reading all three axis registers in a single burst transaction minimizes SPI bus latency and ensures temporal consistency of the 3-axis data set.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test
- **Acceptance Criteria:** A call to `ADXL318_CDD_ReadAcceleration()` results in exactly one SPI burst transaction covering all three axis output registers; the populated output data structure contains non-zero values for all three axes when the ADXL318 is stimulated with a known acceleration.
- **State:** Draft

---

- **ID:** SW-FR-004
- **Statement:** The ADXL318 CDD shall convert each raw axis output value to a calibrated acceleration value in units of g by applying the sensitivity conversion factor defined in the ADXL318 datasheet for the currently configured measurement range.
- **Rationale:** The application layer requires acceleration data in engineering units (g) to compute controller positional information; raw ADC output codes are not interpretable without sensitivity-based conversion.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test / Analysis
- **Acceptance Criteria:** Given a raw output value corresponding to a known physical acceleration, the CDD conversion returns a floating-point value (or fixed-point scaled integer) within ±2% of the expected value as calculated from the ADXL318 datasheet sensitivity specification; accuracy is verified for all three supported ranges.
- **State:** Draft

---

- **ID:** SW-FR-005
- **Statement:** The ADXL318 CDD shall update the ADXL318 range selection register via SPI and update the internally tracked active range state when `ADXL318_CDD_SetRange()` is called with a valid range parameter.
- **Rationale:** Runtime range reconfiguration is required to allow the application to adjust accelerometer sensitivity without an ECU reset.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test
- **Acceptance Criteria:** After a call to `ADXL318_CDD_SetRange()` with a valid range parameter, a SPI readback of the ADXL318 range register confirms the updated value; subsequent calls to `ADXL318_CDD_ReadAcceleration()` return data scaled according to the new range sensitivity.
- **State:** Draft

---

- **ID:** SW-FR-006
- **Statement:** The ADXL318 CDD shall return `E_NOT_OK` from `ADXL318_CDD_SetRange()` and shall not modify the ADXL318 range register when called with a range parameter value that is not one of the three valid ADXL318 ranges (±4 g, ±8 g, ±16 g).
- **Rationale:** Invalid range values must be rejected to prevent the ADXL318 from entering an undefined configuration state.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test
- **Acceptance Criteria:** Calling `ADXL318_CDD_SetRange()` with an invalid range value returns `E_NOT_OK`; a SPI readback confirms the ADXL318 range register is unchanged from its prior value.
- **State:** Draft

---

- **ID:** SW-FR-007
- **Statement:** The ADXL318 CDD shall detect a SPI communication failure during any SPI transaction and shall invoke the platform diagnostic fault reporting API with the designated SPI communication fault identifier.
- **Rationale:** SPI communication failures must be reported to the diagnostic system for fault management and service response.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test
- **Acceptance Criteria:** When a SPI driver API call returns an error status during any CDD operation, the CDD calls the platform diagnostic API to report the SPI fault within the same function execution; the diagnostic API call includes the correct fault identifier; no diagnostic call is made during normal operation.
- **State:** Draft

---

- **ID:** SW-FR-008
- **Statement:** The ADXL318 CDD shall detect out-of-range axis readings where the absolute calibrated value for any axis exceeds the full-scale limit of the currently configured measurement range and shall invoke the platform diagnostic fault reporting API with the designated out-of-range fault identifier.
- **Rationale:** Out-of-range readings indicate sensor saturation and must be flagged to prevent the application from acting on invalid acceleration data.
- **Requirement Type:** Functional
- **Safety Type:** QM
- **Verification Method:** Test / Analysis
- **Acceptance Criteria:** When any axis calibrated value exceeds the full-scale boundary of the active range (±4 g, ±8 g, or ±16 g), the CDD calls the platform diagnostic API with the out-of-range fault identifier within the same read cycle; no spurious fault is reported for in-range readings.
- **State:** Draft

---

### 1.3.3 Interface Requirements

```mermaid
flowchart LR
    subgraph Inputs["Inputs"]
        CfgParam["ADXL318_CDD_ConfigType* config\n(range selection, SPI channel)"]
        RangeParam["ADXL318_CDD_RangeType range\n(±4g / ±8g / ±16g)"]
        DataPtr["ADXL318_CDD_DataType* data\n(output buffer pointer)"]
    end

    subgraph ADXL318_CDD["ADXL318 CDD Module"]
        Init["ADXL318_CDD_Init()"]
        Read["ADXL318_CDD_ReadAcceleration()"]
        SetRange["ADXL318_CDD_SetRange()"]
    end

    subgraph Dependencies["Lower Layer Dependencies"]
        SpiDrv["SPI Driver API\n(Spi_WriteIB / Spi_ReadIB / Spi_SyncTransmit)"]
        DiagApi["Platform Diagnostic API\n(Dem_ReportErrorStatus)"]
    end

    subgraph Outputs["Outputs"]
        DataOut["Calibrated X, Y, Z (g)\nvia ADXL318_CDD_DataType*"]
        RetVal["Std_ReturnType\n(E_OK / E_NOT_OK)"]
    end

    CfgParam -->|"init config"| Init
    RangeParam -->|"range value"| SetRange
    DataPtr -->|"output buffer"| Read
    Init -->|"SPI Write/Read"| SpiDrv
    Read -->|"SPI Read Burst"| SpiDrv
    SetRange -->|"SPI Write"| SpiDrv
    Init -->|"fault report"| DiagApi
    Read -->|"fault report"| DiagApi
    SetRange -->|"fault report"| DiagApi
    Read -->|"calibrated data"| DataOut
    Init & Read & SetRange -->|"return status"| RetVal
```

#### 1.3.3.1 Function Interface Requirements

- **ID:** SW-IF-001
- **Brief:** ADXL318 CDD initialization interface — initializes the device, validates device ID, and configures measurement range.
- **Input Parameters:** `const ADXL318_CDD_ConfigType* config` — pointer to configuration structure containing: SPI channel identifier, measurement range enum value.
- **Output Parameters:** None (device state configured internally; diagnostic fault reported via diagnostic API on error).
- **Return Value:** `Std_ReturnType` — `E_OK` if initialization succeeded; `E_NOT_OK` if device ID validation failed or SPI error occurred.
- **Preconditions:** ECU is in active power state; SPI driver is initialized; ADXL318 device is powered and accessible on the SPI bus.
- **Postconditions:** ADXL318 is in active measurement mode with the specified range configured; CDD internal state reflects initialized status.
- **Verification Method:** Test
- **Acceptance Criteria:** `ADXL318_CDD_Init()` returns `E_OK` on successful device detection and configuration; returns `E_NOT_OK` when device ID is invalid or SPI error is injected; diagnostic fault is reported only on error conditions.
- **State:** Draft

---

- **ID:** SW-IF-002
- **Brief:** ADXL318 CDD acceleration data read interface — reads 3-axis data via SPI and converts to engineering units.
- **Input Parameters:** `ADXL318_CDD_DataType* data` — pointer to caller-allocated output structure to receive calibrated X, Y, Z values.
- **Output Parameters:** `ADXL318_CDD_DataType* data` — populated with calibrated float/fixed-point X, Y, Z acceleration values in g-units and a fault status field.
- **Return Value:** `Std_ReturnType` — `E_OK` if data was successfully read and converted; `E_NOT_OK` if SPI error occurred.
- **Preconditions:** `ADXL318_CDD_Init()` has been called successfully; `data` pointer is not NULL; ECU is in active power state.
- **Postconditions:** Output structure populated with latest calibrated 3-axis acceleration values or fault flag set if an error occurred.
- **Verification Method:** Test
- **Acceptance Criteria:** Output structure contains valid non-zero calibrated values for all three axes when the device is stimulated; `E_NOT_OK` returned and fault reported when SPI error is injected; NULL pointer input returns `E_NOT_OK` without dereferencing.
- **State:** Draft

---

- **ID:** SW-IF-003
- **Brief:** ADXL318 CDD measurement range configuration interface — sets ADXL318 measurement range at runtime.
- **Input Parameters:** `ADXL318_CDD_RangeType range` — enum value specifying the desired measurement range: `ADXL318_RANGE_4G`, `ADXL318_RANGE_8G`, `ADXL318_RANGE_16G`.
- **Output Parameters:** None.
- **Return Value:** `Std_ReturnType` — `E_OK` if range was successfully written to the ADXL318; `E_NOT_OK` if range value is invalid or SPI error occurred.
- **Preconditions:** `ADXL318_CDD_Init()` has been called successfully; ECU is in active power state.
- **Postconditions:** ADXL318 range register updated to the requested value; CDD internal active range state updated; subsequent data reads use the new range sensitivity.
- **Verification Method:** Test
- **Acceptance Criteria:** SPI readback of range register matches the requested range after a successful call; invalid range input returns `E_NOT_OK` without modifying the device register.
- **State:** Draft

---

#### 1.3.3.2 Interface Prototypes Draft

##### 1.3.3.2.1 Public Interface Prototypes

```c
/**
 * @brief  Initialize the ADXL318 CDD module.
 * @param  config  Pointer to CDD configuration structure (range, SPI channel).
 * @return E_OK on success; E_NOT_OK if device ID invalid or SPI error.
 */
Std_ReturnType ADXL318_CDD_Init(const ADXL318_CDD_ConfigType* config);

/**
 * @brief  Read calibrated 3-axis acceleration data from ADXL318.
 * @param  data  Pointer to output data structure (X_g, Y_g, Z_g, FaultStatus).
 * @return E_OK on success; E_NOT_OK on SPI error or NULL pointer.
 */
Std_ReturnType ADXL318_CDD_ReadAcceleration(ADXL318_CDD_DataType* data);

/**
 * @brief  Set the ADXL318 measurement range at runtime.
 * @param  range  Desired range: ADXL318_RANGE_4G, ADXL318_RANGE_8G, ADXL318_RANGE_16G.
 * @return E_OK on success; E_NOT_OK if range invalid or SPI error.
 */
Std_ReturnType ADXL318_CDD_SetRange(ADXL318_CDD_RangeType range);

/**
 * @brief  Retrieve the current CDD fault status.
 * @param  faultStatus  Pointer to fault status output structure.
 * @return E_OK on success; E_NOT_OK on NULL pointer.
 */
Std_ReturnType ADXL318_CDD_GetFaultStatus(ADXL318_CDD_FaultStatusType* faultStatus);
```

##### 1.3.3.2.2 Prototype Mapping and Ownership

| Prototype | Header File | Source File | Influenced Requirement IDs | Notes |
|---|---|---|---|---|
| `ADXL318_CDD_Init()` | `ADXL318_CDD.h` | `ADXL318_CDD.c` | SW-FR-001, SW-FR-002, SW-IF-001 | Validates device ID, writes range register; reports SPI fault via diagnostic API |
| `ADXL318_CDD_ReadAcceleration()` | `ADXL318_CDD.h` | `ADXL318_CDD.c` | SW-FR-003, SW-FR-004, SW-FR-007, SW-FR-008, SW-IF-002 | Reads XOUT/YOUT/ZOUT; converts to g-units; detects SPI and out-of-range faults |
| `ADXL318_CDD_SetRange()` | `ADXL318_CDD.h` | `ADXL318_CDD.c` | SW-FR-005, SW-FR-006, SW-IF-003 | Validates range input; writes range register; updates internal active range |
| `ADXL318_CDD_GetFaultStatus()` | `ADXL318_CDD.h` | `ADXL318_CDD.c` | SW-FR-007, SW-FR-008 | Returns current fault accumulation status |
| Configuration declarations | `ADXL318_CDD_cfg.h` | `ADXL318_CDD_cfg.c` | SW-CR-001, SW-CR-004 | SPI channel, default range, platform-specific build switches |

---

### 1.3.4 Performance Requirements

#### 1.3.4.1 Scheduling and Periodicity

| Item | Requirement ID | Expected Value | Unit | Notes |
|---|---|---|---|---|
| `ADXL318_CDD_ReadAcceleration()` call periodicity | SW-FR-003 | TBD — to be specified by application team | ms | Must be ≤ ADXL318 output data rate; assume 10 ms pending confirmation |
| `ADXL318_CDD_Init()` execution (one-shot at startup) | SW-FR-001, SW-FR-002 | Single call during ECU initialization phase | — | Must complete before first data read request |
| `ADXL318_CDD_SetRange()` maximum call frequency | SW-FR-005 | ≤ once per application request event | — | Not intended for high-frequency periodic invocation |

#### 1.3.4.2 Response, Timeout, and Jitter Expectations

| Timing Aspect | Requirement ID | Target | Unit | Acceptance Criteria |
|---|---|---|---|---|
| SPI 3-axis read cycle duration | SW-FR-003 | ≤ application sampling period | ms | Measured on AURIX TC3xx hardware; must not cause deadline overrun in application task |
| SPI initialization duration | SW-FR-001 | ≤ 5 | ms | `ADXL318_CDD_Init()` completes within 5 ms from call; measured at ECU startup |
| Diagnostic fault report latency | SW-FR-007, SW-FR-008 | ≤ 1 CDD call cycle | — | Fault reported in the same function call that detected the fault condition |
| SPI transaction timeout | SW-FR-007 | ≤ SPI driver timeout | ms | CDD does not implement its own timeout; relies on SPI driver timeout mechanism |
| Jitter tolerance for periodic data read | SW-FR-003 | TBD | ms | Acceptable jitter budget defined by application task scheduler |

---

### 1.3.5 User Allowed Configurations

#### 1.3.5.1 Configuration Parameters

| Parameter | Type | Allowed Values / Range | Default | Runtime Change Allowed | Influenced Requirement IDs |
|---|---|---|---|---|---|
| `ADXL318_CDD_DEFAULT_RANGE` | `ADXL318_CDD_RangeType` | `ADXL318_RANGE_4G`, `ADXL318_RANGE_8G`, `ADXL318_RANGE_16G` | `ADXL318_RANGE_16G` | No (init-time only; runtime via `SetRange()` API) | SW-FR-001, SW-FR-002 |
| `ADXL318_CDD_SPI_CHANNEL` | `uint8` | Platform-defined SPI channel IDs | Platform-specific | No | SW-IF-001, SW-CR-003 |
| `ADXL318_CDD_DIAG_SPI_FAULT_ID` | `Dem_EventIdType` | Platform-assigned DTC identifier | TBD — pending diagnostics team assignment | No | SW-FR-007 |
| `ADXL318_CDD_DIAG_OOR_FAULT_ID` | `Dem_EventIdType` | Platform-assigned DTC identifier | TBD — pending diagnostics team assignment | No | SW-FR-008 |
| `ADXL318_CDD_WIN32_BUILD_ENABLE` | `boolean` | `STD_ON` / `STD_OFF` | `STD_OFF` (real target) | No | SW-CR-001 |

#### 1.3.5.2 Configuration File Separation

- Configuration declarations (parameter names, types, and enumerations) shall be placed in `ADXL318_CDD_cfg.h`.
- Configuration definitions and default values shall be placed in `ADXL318_CDD_cfg.c`.
- Core CDD algorithm logic, SPI transactions, and conversion routines shall remain in `ADXL318_CDD.c` and `ADXL318_CDD.h`.
- WIN32 build target HAL stubs shall be encapsulated in `ADXL318_CDD_hw_stub.c` (WIN32-specific source file, excluded from real hardware build).

---

## 1.4 Design Decisions

### 1.4.1 Architecture Decisions

- **Decision ID:** DD-001
- **Decision:** The ADXL318 CDD shall be implemented as a single software module with a HAL abstraction shim that redirects SPI calls to either the AURIX TC3xx SPI driver (real target) or a WIN32 stub (simulation target), controlled by the `ADXL318_CDD_WIN32_BUILD_ENABLE` compile-time flag.
- **Rationale:** A single-source-tree implementation with a thin platform shim achieves WIN32 portability without code duplication, reducing maintenance overhead and ensuring the same CDD logic is tested in both environments.
- **Influenced Requirement IDs:** SW-CR-001, SW-CR-003, SW-IF-001, SW-IF-002, SW-IF-003

---

- **Decision ID:** DD-002
- **Decision:** The ADXL318 CDD shall be implemented as a callable (non-autonomous) API module without its own periodic task; all invocations are driven by the application layer task.
- **Rationale:** A callable API design allows the application layer to control the measurement cadence and simplifies integration into ECU scheduler frameworks. The CDD does not need OS task registration.
- **Influenced Requirement IDs:** SW-CR-004, SW-IF-001, SW-IF-002, SW-IF-003

---

### 1.4.2 Interface and Data Decisions

- **Decision ID:** DD-003
- **Decision:** Raw ADXL318 axis output values shall be stored as `int16_t` internally and converted to calibrated float (or Q-format fixed-point integer) values using the ADXL318 sensitivity specification from the datasheet. The output data type `ADXL318_CDD_DataType` shall expose calibrated values.
- **Rationale:** Exposing calibrated values in the API eliminates the need for application-layer knowledge of ADXL318 register formats and sensitivity factors, reducing the coupling between the CDD and its consumers.
- **Influenced Requirement IDs:** SW-FR-003, SW-FR-004, SW-IF-002

---

- **Decision ID:** DD-004
- **Decision:** The measurement range enum `ADXL318_CDD_RangeType` shall define exactly three valid values (`ADXL318_RANGE_4G`, `ADXL318_RANGE_8G`, `ADXL318_RANGE_16G`) corresponding directly to the ADXL318 hardware register values. Range validation in `ADXL318_CDD_SetRange()` shall compare against this enum.
- **Rationale:** Direct mapping between the enum and the hardware register write values avoids an additional lookup table and reduces the risk of misconfiguration.
- **Influenced Requirement IDs:** SW-FR-002, SW-FR-005, SW-FR-006, SW-IF-003

---

### 1.4.3 Error Handling and Diagnostics Decisions

- **Decision ID:** DD-005
- **Decision:** All SPI communication errors shall be detected through the return status of the SPI driver API calls. The CDD shall not implement a retry mechanism; a single failed transaction shall be treated as a fault and reported immediately via the platform diagnostic API.
- **Rationale:** A no-retry policy ensures deterministic timing behavior and avoids masking intermittent SPI bus faults that could indicate hardware degradation. Retry logic is the responsibility of the application layer if required.
- **Influenced Requirement IDs:** SW-FR-007, SW-IF-001, SW-IF-002

---

- **Decision ID:** DD-006
- **Decision:** Out-of-range detection shall be performed on the calibrated g-unit values after conversion, comparing absolute values against the active measurement range full-scale boundary. The fault shall be reported via the platform Dem (Diagnostic Event Manager) API.
- **Rationale:** Post-conversion comparison ensures the detection logic is range-aware and does not require per-range threshold lookup tables for raw ADC values.
- **Influenced Requirement IDs:** SW-FR-008

---

- **Decision ID:** DD-007
- **Decision:** The CDD shall maintain an internal module state variable (`ADXL318_CDD_StateType`) that tracks whether the module is uninitialized, initialized, or faulted. API calls to `ReadAcceleration()` and `SetRange()` shall return `E_NOT_OK` without performing SPI transactions if the module is in the uninitialized state.
- **Rationale:** Guarding API calls with a state check prevents undefined behavior from calls made before initialization or after a fatal fault condition.
- **Influenced Requirement IDs:** SW-FR-001, SW-IF-001, SW-IF-002, SW-IF-003, SW-CR-004

---

## 1.5 Software Implementation and Expectations

### 1.5.1 Implementation Intent

- **Module Responsibilities:** The ADXL318 CDD is responsible for all ADXL318 device interactions: initialization via SPI register configuration, periodic data acquisition, engineering unit conversion, runtime range reconfiguration, and fault detection and reporting.
- **Execution Model:** Callable API module. No autonomous periodic task. `ADXL318_CDD_Init()` is called once during ECU initialization. `ADXL318_CDD_ReadAcceleration()` is called periodically from the application task. `ADXL318_CDD_SetRange()` is called on application demand.
- **Boundary Conditions:** All API functions shall handle NULL pointer input parameters by returning `E_NOT_OK` without dereferencing. All API functions shall check the internal module state and return `E_NOT_OK` if the module is not initialized. Range enum values outside the three valid values shall be rejected in `ADXL318_CDD_SetRange()`.

### 1.5.2 Runtime and Quality Expectations

- **Performance Expectations:** The complete 3-axis SPI read and conversion sequence (`ADXL318_CDD_ReadAcceleration()`) shall execute within the application sampling period, measured on AURIX TC3xx hardware. Initialization (`ADXL318_CDD_Init()`) shall complete within 5 ms.
- **Resource Expectations:** Static RAM consumption shall be limited to internal state variables and configuration data (estimated < 64 bytes). No heap usage. Stack depth shall be characterized during unit test and integration.
- **Robustness Expectations:** The CDD shall handle SPI driver error returns gracefully (report fault, return `E_NOT_OK`, maintain safe internal state). Invalid input parameters shall be rejected without side effects. The module shall remain in a defined state after any single API error.

### 1.5.3 Testability Expectations

- **Observability:** The internal module state, active range setting, and last diagnostic fault status shall be accessible via the `ADXL318_CDD_GetFaultStatus()` API for test and diagnostic purposes.
- **Controllability:** For unit testing on WIN32 target, the SPI HAL stub shall be configurable to return success, error, or specific data payloads to enable white-box fault injection testing.
- **Verification Readiness:** Unit test scaffolding shall be created for all public API functions. Tests shall cover: normal operation, SPI error injection, NULL pointer input, invalid range input, and out-of-range data detection.

---

## 1.6 Reference Usage Matrix

| Reference Title | Reference Path / Identifier | Influenced Requirement IDs | Influence Summary |
|---|---|---|---|
| ADXL318 Product Datasheet | `.github/UserInputs/F1_ADXL/ADXL318.pdf` | SW-FR-001, SW-FR-002, SW-FR-003, SW-FR-004, SW-FR-005, SW-FR-006 | Defines device ID register value, output register map (XOUT/YOUT/ZOUT), range selection register bit encoding, sensitivity (LSB/g) per range — all used to define functional requirements and conversion logic |
| SysReq_ADXL318_CDD_20260426.md | `.github/System Requirement/Output/SysReq_ADXL318_CDD_20260426.md` | SW-CR-001, SW-CR-002, SW-CR-003, SW-CR-004, SW-FR-001 through SW-FR-008, SW-IF-001 through SW-IF-003 | Parent system requirements document; all SW-level requirements trace to system requirements SR-COM-001 through SR-DIAG-002 |
| ISO 29148 | V2 | All | Governs requirement structure, field definitions, and traceability rules used throughout this document |
| AURIX TC3xx SPI Driver Interface Specification | As applicable | SW-CR-003, SW-IF-001, SW-IF-002, SW-IF-003 | Defines the SPI driver API (Spi_WriteIB, Spi_ReadIB, Spi_SyncTransmit) used by the CDD |
| C3-500A/B Product Program Technical Specification | As applicable | SW-CR-001, SW-CR-004 | Defines platform constraints, power state model, and diagnostic interface requirements applicable to the CDD |

---

## 1.7 Verification

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| SW-CR-001 | Test / Inspection | Build verification on AURIX TC3xx and WIN32 build configurations; functional smoke test on each |
| SW-CR-002 | Inspection | Source code review: no malloc/calloc/free usage in CDD source files |
| SW-CR-003 | Inspection | Code review: no direct SPI hardware register accesses in CDD; only SPI driver API calls present |
| SW-CR-004 | Inspection / Test | API contract documentation review; test confirms correct behavior when called during active ECU state |
| SW-FR-001 | Test | Unit test: mock SPI driver returns valid device ID → `E_OK`; mock returns invalid ID → `E_NOT_OK` |
| SW-FR-002 | Test | Unit test: SPI readback confirms range register written correctly for ±4 g, ±8 g, ±16 g |
| SW-FR-003 | Test | Unit test: verify SPI read covers all three axis registers in one burst; output data structure populated |
| SW-FR-004 | Test / Analysis | Unit test with known raw input values; compare output against ADXL318 sensitivity spec; ≤ 2% error |
| SW-FR-005 | Test | Unit test: call `SetRange()` with each valid range; SPI mock confirms register write; internal state updated |
| SW-FR-006 | Test | Unit test: call `SetRange()` with invalid range → `E_NOT_OK`; SPI mock confirms no register write |
| SW-FR-007 | Test | Unit test: inject SPI error via mock; confirm diagnostic API called with SPI fault ID |
| SW-FR-008 | Test / Analysis | Unit test: inject out-of-range calibrated value; confirm diagnostic API called with OOR fault ID |
| SW-IF-001 | Test | Integration test: `ADXL318_CDD_Init()` on hardware; functional test on WIN32 |
| SW-IF-002 | Test | Integration test: `ADXL318_CDD_ReadAcceleration()` returns valid data; NULL pointer returns E_NOT_OK |
| SW-IF-003 | Test | Unit test and integration test: `ADXL318_CDD_SetRange()` all valid and invalid inputs |

---

## 1.8 Appendices

### 1.8.1 Assumptions and Dependencies

| # | Assumption / Dependency |
|---|---|
| A-001 | The AURIX TC3xx SPI driver provides synchronous SPI transaction APIs (`Spi_WriteIB`, `Spi_ReadIB`, `Spi_SyncTransmit`) and returns a standard status code upon completion. The CDD depends on this API being available and initialized prior to `ADXL318_CDD_Init()`. |
| A-002 | A WIN32 SPI HAL stub is available or will be developed to replace SPI driver calls on the simulation target. If it does not exist, a separate implementation work item is required. |
| A-003 | DTC identifiers for SPI communication failure (`ADXL318_CDD_DIAG_SPI_FAULT_ID`) and out-of-range acceleration (`ADXL318_CDD_DIAG_OOR_FAULT_ID`) will be assigned by the diagnostics team and provided before the configuration file is finalized. |
| A-004 | The application data sampling period (for SW-PERF-001 and scheduling table) will be confirmed by the application team. Current placeholder assumption: 10 ms. |
| A-005 | The ADXL318 sensitivity (LSB/g) and output register format (two's complement, MSB/LSB byte order) are as specified in the ADXL318 datasheet provided at `.github/UserInputs/F1_ADXL/ADXL318.pdf`. The exact conversion factor must be extracted from the datasheet before implementation. |
| A-006 | Only one ADXL318 device is connected to the ECU SPI bus for this application. Multi-device configurations are not supported by this CDD. |
| A-007 | The `Std_ReturnType`, `Dem_ReportErrorStatus()`, and related AUTOSAR-compatible type definitions are available in the ECU software stack standard header files. |

### 1.8.2 Definitions, Acronyms, and Abbreviations

| Term | Definition |
|---|---|
| CDD | Complex Device Driver — a software module providing a hardware-specific device communication interface |
| ECU | Electronic Control Unit |
| SPI | Serial Peripheral Interface — 4-wire synchronous serial communication protocol (MOSI, MISO, SCK, CS) |
| XOUT / YOUT / ZOUT | ADXL318 hardware output registers for X, Y, and Z axis acceleration data |
| g | Acceleration unit equal to standard gravitational acceleration (9.81 m/s²) |
| ±4 g / ±8 g / ±16 g | ADXL318 selectable full-scale measurement range options |
| HAL | Hardware Abstraction Layer — platform-specific shim enabling portability between real hardware and simulation |
| WIN32 | Windows 32-bit simulation target used for SiL development and testing |
| TC3xx | AURIX TC3xx family of microcontrollers (Infineon) |
| E_OK / E_NOT_OK | AUTOSAR standard return type values: success (0) / failure (1) |
| Std_ReturnType | AUTOSAR standard return type (`uint8`, value E_OK or E_NOT_OK) |
| DTC | Diagnostic Trouble Code — standardized automotive fault identifier |
| Dem | Diagnostic Event Manager — AUTOSAR module managing diagnostic fault events |
| SiL | Software-in-the-Loop — PC-based simulation testing methodology |
| ASIL | Automotive Safety Integrity Level (ISO 26262) |
| QM | Quality Management — lowest safety classification in ISO 26262 |
| SW-CR | Software Common Requirement — ID prefix for section 1.3.1 requirements |
| SW-FR | Software Functional Requirement — ID prefix for section 1.3.2 requirements |
| SW-IF | Software Interface Requirement — ID prefix for section 1.3.3 requirements |
| DD | Design Decision — ID prefix for section 1.4 design decision records |

---

## Open Questions / Assumptions

| # | Item | Type | Owner |
|---|---|---|---|
| OQ-001 | Application data sampling period (in ms) is not specified in user input. This value is required to finalize the scheduling table (1.3.4.1) and the SPI read cycle performance acceptance criteria (SR-PERF-001). Current assumption: 10 ms. | OPEN | Application Team |
| OQ-002 | DTC identifiers for SPI communication fault (SW-FR-007) and out-of-range fault (SW-FR-008) are not yet assigned. Configuration parameters `ADXL318_CDD_DIAG_SPI_FAULT_ID` and `ADXL318_CDD_DIAG_OOR_FAULT_ID` are TBD. | OPEN | Diagnostics Team |
| OQ-003 | ADXL318 sensitivity (LSB/g) per measurement range and output register byte order (MSB-first vs LSB-first) must be confirmed from the ADXL318 datasheet before SW-FR-004 conversion logic can be implemented. | ASSUMPTION | Developer / System Architect |
| OQ-004 | WIN32 SPI HAL stub existence and interface compatibility is assumed (A-002). If not available, a development task for the stub must be raised separately. | ASSUMPTION | BSW / Platform Team |
| OQ-005 | The software requirements input JSON contains empty `useCases`, `constraints`, and `diagnostics` fields. Use cases were derived from the system requirements document; constraint and diagnostic details were inherited from the system requirements and ADXL318 datasheet reference. If additional software-level constraints or diagnostics exist, they must be added in a subsequent revision. | OPEN | System Architect |
