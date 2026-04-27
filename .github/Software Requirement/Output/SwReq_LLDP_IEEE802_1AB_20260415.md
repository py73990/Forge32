# LLDP Protocol — Software Requirements Specification

Document Title: LLDP Protocol — Software Requirements Specification  
Version: 1.0  
Date: 2026-04-15  
State: Draft  
FeatureID: LLDP_IEEE802_1AB  
System Requirement Reference: `.github/System Requirement/Output/SysReq_LLDP_IEEE802_1AB_20260415.md`

---

## Section 1: Interpreted Scope

The LLDP software module is an embedded C implementation of IEEE 802.1AB LLDP for the EMB32 ECU platform. It integrates with the existing lwIP-based Ethernet stack at the raw Ethernet layer, using EtherType 0x88CC and the LLDP multicast destination address. The module provides a periodic transmission function, a reception callback for raw frame delivery, a static neighbor table with TTL-based aging, and a callback notification mechanism for neighbor events. All system requirements SR-COM-001 through SR-FUN-007 are decomposed into these software requirements.

No dynamic memory allocation is used. The module follows EMB32 coding standards, MISRA-C guidelines, and the existing Ethernet integration patterns visible in the repository.

---

## 1. System of Interest

### 1.1 Introduction

#### 1.1.1 Purpose
Define software-level requirements for the `LLDP` module, decomposing system requirements into implementable units for embedded C development.

#### 1.1.2 Scope
The scope covers initialization, periodic transmission, Rx indication handling, neighbor table management, TTL aging, shutdown, and event notification. Configuration parameters are isolated in `LLDP_cfg.h` and `LLDP_cfg.c`. Core logic resides in `LLDP.c` and `LLDP.h`.

#### 1.1.3 Product Overview

##### 1.1.3.1 Product Perspective
The LLDP module is a self-contained Layer 2 protocol handler. It calls a raw Ethernet transmit API to send frames and is invoked by the Ethernet driver via a registered callback on reception of EtherType 0x88CC frames. It is scheduled periodically by the OS task scheduler, consistent with the task model used by other periodic modules in the repository.

##### 1.1.3.2 Product Functions
- Initialization and configuration of the LLDP module
- Construction and transmission of IEEE 802.1AB-compliant LLDPDUs
- Reception and parsing of LLDPDUs from the Ethernet driver
- Neighbor table management with TTL-based aging
- Shutdown LLDPDU transmission on de-initialization
- Application notification via neighbor event callbacks

##### 1.1.3.3 User Characteristics
The LLDP module is used by the ECU software platform. Application code may query the neighbor table or register an event callback. No direct human interaction occurs at runtime.

##### 1.1.3.4 Limitations
- Single Ethernet port support in this implementation scope.
- Neighbor table capacity limited to `LLDP_CFG_MAX_NEIGHBORS` (compile-time configurable).
- Optional TLVs (System Name, System Description, Port Description, System Capabilities, Management Address) are not included in this initial scope.
- Safety classification: QM. No ASIL decomposition required.

##### 1.1.3.5 Software Interface Diagram
```mermaid
flowchart LR
   subgraph Inputs["Inputs"]
      CFG["LLDP_ConfigType* config"]
      RX_FRAME["uint8_t* frameBuffer\nuint16_t frameLength"]
      TICK["OS periodic tick"]
   end

   subgraph LLDP_Module["LLDP Module (LLDP.c)"]
      INIT["LLDP_Init()"]
      MAIN["LLDP_MainFunction()"]
      RX_IND["LLDP_RxIndication()"]
      DEINIT["LLDP_DeInit()"]
      BUILD["BuildLldpdu() [internal]"]
      PARSE["ParseLldpdu() [internal]"]
      AGE["AgingTick() [internal]"]
      TBL["Neighbor Table\n(static array)"]
   end

   subgraph Outputs["Outputs"]
      TX_FRAME["EthDrv_Transmit()\n(raw Ethernet frame)"]
      CB["LLDP_NeighborEventCb\n(app callback)"]
      STATUS["Std_ReturnType (E_OK / E_NOT_OK)"]
   end

   CFG -->|"init config"| INIT
   TICK -->|"periodic call"| MAIN
   RX_FRAME -->|"received frame"| RX_IND
   INIT -->|"register EtherType"| TX_FRAME
   MAIN --> BUILD
   BUILD --> TX_FRAME
   MAIN --> AGE
   AGE --> TBL
   AGE --> CB
   RX_IND --> PARSE
   PARSE --> TBL
   PARSE --> CB
   DEINIT --> BUILD
   BUILD --> TX_FRAME
   INIT --> STATUS
```

---

### 1.2 References

| Document / Reference | Version |
|---|---|
| IEEE 802.1AB-2016 Link Layer Discovery Protocol | 2016 |
| ISO 29148 Systems and Software Engineering — Requirements Engineering | V2 |
| SysReq_LLDP_IEEE802_1AB_20260415.md | 1.0 |
| EMB32 Platform Coding Standard | Internal |
| lwIP Stack Integration Guide | Internal |

---

### 1.3 Requirements

#### 1.3.1 Common Requirements

- **ID:** CR-001  
- **Statement:** The LLDP software module shall use only fixed-width integer types (`uint8_t`, `uint16_t`, `uint32_t`) for all hardware-facing data fields and interface parameters.  
- **Rationale:** Consistency with EMB32 coding standards and MISRA-C type safety requirements.  
- **Requirement Type:** Non-Functional  
- **Safety Type:** QM  
- **Verification Method:** Inspection  
- **Acceptance Criteria:** Code inspection confirms no native C numeric types (int, long, unsigned) used in module interface or TLV field declarations.  
- **State:** Draft  

---

- **ID:** CR-002  
- **Statement:** The LLDP software module shall validate all pointer input parameters against NULL before dereferencing them, and shall return `E_NOT_OK` or silently return without side effect when a NULL pointer is detected.  
- **Rationale:** Pointer safety is mandatory on embedded ECUs to prevent undefined behavior.  
- **Requirement Type:** Non-Functional  
- **Safety Type:** QM  
- **Verification Method:** Inspection / Test  
- **Acceptance Criteria:** All public API functions with pointer parameters have NULL guards visible in source code; unit tests confirm graceful handling of NULL inputs.  
- **State:** Draft  

---

- **ID:** CR-003  
- **Statement:** The LLDP software module shall not allocate or free heap memory. All buffers and data structures shall be statically allocated.  
- **Rationale:** Deterministic memory use is required for embedded ECU reliability (derives from SR-COM-002).  
- **Requirement Type:** Non-Functional  
- **Safety Type:** QM  
- **Verification Method:** Inspection  
- **Acceptance Criteria:** No calls to malloc, free, calloc, or realloc in any LLDP source file.  
- **State:** Draft  

---

#### 1.3.2 Function Requirements

##### 1.3.2.1 Functional Requirements

- **ID:** FR-001  
- **Statement:** The `LLDP_Init()` function shall initialize the LLDP module state, configure the transmit interval and hold multiplier from the provided configuration, register the LLDP Rx indication callback with the Ethernet driver for EtherType 0x88CC, and return `E_OK` when initialization succeeds.  
- **Rationale:** Module must be placed in a known state before any LLDP operations. Derives from SR-IF-001.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** LLDP module state is ACTIVE, EtherType 0x88CC registered, and `E_OK` returned on valid config; `E_NOT_OK` returned on NULL config pointer.  
- **State:** Draft  

---

- **ID:** FR-002  
- **Statement:** The `LLDP_MainFunction()` function shall increment an internal transmission timer on each call and shall invoke the LLDPDU build and transmit sequence when the timer value equals or exceeds the configured TxInterval.  
- **Rationale:** Periodic LLDPDU transmission is required by IEEE 802.1AB (SR-FUN-001).  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** LLDPDU is transmitted after TxInterval calls to `LLDP_MainFunction()` from initialization; timer resets after transmission.  
- **State:** Draft  

---

- **ID:** FR-003  
- **Statement:** The `LLDP_MainFunction()` function shall decrement the TTL residual counter of each occupied neighbor table entry by one on each call and shall mark the entry as empty and invoke the neighbor event callback with event type LLDP_NEIGHBOR_EXPIRED when the TTL residual counter reaches zero.  
- **Rationale:** Neighbor TTL aging is required by IEEE 802.1AB (SR-FUN-005).  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** Neighbor entry is cleared and EXPIRED callback fires when TTL residual counter reaches zero.  
- **State:** Draft  

---

- **ID:** FR-004  
- **Statement:** The internal `BuildLldpdu()` function shall construct an LLDPDU containing a Chassis ID TLV (type 1, subtype MAC address), a Port ID TLV (type 2, subtype interface name), a TTL TLV (type 3, value = TxInterval × HoldMultiplier), and an End of LLDPDU TLV (type 0, length 0), in this exact order, into a static transmit buffer.  
- **Rationale:** IEEE 802.1AB mandates all four TLVs in a specific order (SR-FUN-002, SR-FUN-003).  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** Unit test decoding of the constructed buffer confirms correct TLV type, subtype, length, and value for all four mandatory TLVs.  
- **State:** Draft  

---

- **ID:** FR-005  
- **Statement:** The `LLDP_RxIndication()` function shall parse all TLVs from the received frame buffer, extract the Chassis ID, Port ID, and TTL values, and store them in the neighbor table. If a matching Chassis ID entry already exists, the entry shall be updated; otherwise a new entry shall be inserted.  
- **Rationale:** Neighbor discovery requires accurate parsing and storage of received LLDPDUs (SR-FUN-004).  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** Neighbor table entry matches parsed Chassis ID, Port ID, and TTL after `LLDP_RxIndication()` is called with a valid LLDPDU buffer; existing entry is updated (not duplicated) on refresh.  
- **State:** Draft  

---

- **ID:** FR-006  
- **Statement:** The `LLDP_RxIndication()` function shall invoke the neighbor event callback with event type `LLDP_NEIGHBOR_ADDED` when a new entry is inserted into the neighbor table, and with `LLDP_NEIGHBOR_UPDATED` when an existing entry is refreshed.  
- **Rationale:** Application layer requires neighbor change notification (SR-FUN-007).  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** Callback is invoked with ADDED on first reception from a new neighbor; UPDATED on subsequent reception from the same Chassis ID.  
- **State:** Draft  

---

- **ID:** FR-007  
- **Statement:** When the neighbor table is full and a new LLDPDU is received from an unknown Chassis ID, the `LLDP_RxIndication()` function shall discard the frame without modifying any existing entry.  
- **Rationale:** Static table capacity limit must not cause undefined behavior or overwrite valid entries.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** All existing table entries remain unchanged when reception occurs with a full table and an unknown Chassis ID.  
- **State:** Draft  

---

- **ID:** FR-008  
- **Statement:** The `LLDP_DeInit()` function shall build a shutdown LLDPDU with TTL TLV value set to 0x0000, transmit it via the Ethernet driver, and set the LLDP module state to INACTIVE.  
- **Rationale:** Graceful shutdown notification to neighbors is required (SR-FUN-006).  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** A single LLDPDU with TTL = 0 is transmitted and module state is INACTIVE after `LLDP_DeInit()`.  
- **State:** Draft  

---

##### 1.3.2.2 Function Interface Requirements

- **ID:** IF-001  
- **Brief:** LLDP_Init — Module initialization  
- **Input Parameters:** `const LLDP_ConfigType* config`  
- **Output Parameters:** None  
- **Return Value:** `Std_ReturnType` (E_OK / E_NOT_OK)  
- **Preconditions:** Ethernet driver initialized  
- **Postconditions:** Module state = ACTIVE, EtherType 0x88CC registered  
- **Verification Method:** Test  
- **Acceptance Criteria:** E_OK on valid config; E_NOT_OK on NULL.  
- **State:** Draft  

---

- **ID:** IF-002  
- **Brief:** LLDP_MainFunction — Periodic execution entry point  
- **Input Parameters:** None  
- **Output Parameters:** None  
- **Return Value:** void  
- **Preconditions:** LLDP_Init() returned E_OK  
- **Postconditions:** Tx timer advanced; LLDPDU transmitted if interval elapsed; neighbor TTLs decremented  
- **Verification Method:** Test  
- **Acceptance Criteria:** No operation performed when module state is INACTIVE.  
- **State:** Draft  

---

- **ID:** IF-003  
- **Brief:** LLDP_RxIndication — Frame reception handler  
- **Input Parameters:** `const uint8_t* frameBuffer`, `uint16_t frameLength`  
- **Output Parameters:** None  
- **Return Value:** void  
- **Preconditions:** Module state = ACTIVE  
- **Postconditions:** Neighbor table updated  
- **Verification Method:** Test  
- **Acceptance Criteria:** Silently returns on NULL frameBuffer or zero frameLength.  
- **State:** Draft  

---

- **ID:** IF-004  
- **Brief:** LLDP_DeInit — Module shutdown  
- **Input Parameters:** None  
- **Output Parameters:** None  
- **Return Value:** void  
- **Preconditions:** Module state = ACTIVE  
- **Postconditions:** Shutdown LLDPDU transmitted; module state = INACTIVE  
- **Verification Method:** Test  
- **Acceptance Criteria:** No frame transmitted if module is already INACTIVE.  
- **State:** Draft  

---

- **ID:** IF-005  
- **Brief:** LLDP_RegisterNeighborEventCb — Register neighbor event callback  
- **Input Parameters:** `LLDP_NeighborEventCbType callback`  
- **Output Parameters:** None  
- **Return Value:** void  
- **Preconditions:** Must be called before LLDP_Init() to receive all events  
- **Postconditions:** Callback pointer stored in module state  
- **Verification Method:** Test  
- **Acceptance Criteria:** NULL callback pointer accepted without error; events not reported when no callback registered.  
- **State:** Draft  

---

### 1.4 Interface Prototypes Draft

#### 1.4.1 Public Interface Prototypes
```c
/* LLDP.h */
typedef void (*LLDP_NeighborEventCbType)(LLDP_NeighborEventType event,
                                          const LLDP_NeighborInfoType* info);

Std_ReturnType LLDP_Init(const LLDP_ConfigType* config);
void           LLDP_DeInit(void);
void           LLDP_MainFunction(void);
void           LLDP_RxIndication(const uint8_t* frameBuffer, uint16_t frameLength);
void           LLDP_RegisterNeighborEventCb(LLDP_NeighborEventCbType callback);
```

#### 1.4.2 Prototype Mapping and Ownership

| Prototype | Header File | Source File | Influenced Requirement IDs | Notes |
|---|---|---|---|---|
| `LLDP_Init()` | LLDP.h | LLDP.c | FR-001, IF-001, CR-002 | Returns Std_ReturnType |
| `LLDP_DeInit()` | LLDP.h | LLDP.c | FR-008, IF-004 | Transmits TTL=0 shutdown |
| `LLDP_MainFunction()` | LLDP.h | LLDP.c | FR-002, FR-003, IF-002 | Called periodically by OS |
| `LLDP_RxIndication()` | LLDP.h | LLDP.c | FR-005, FR-006, FR-007, IF-003 | Registered with Eth driver |
| `LLDP_RegisterNeighborEventCb()` | LLDP.h | LLDP.c | FR-006, IF-005 | Optional; NULL safe |
| `BuildLldpdu()` | — (static) | LLDP.c | FR-004 | Internal only |
| `ParseLldpdu()` | — (static) | LLDP.c | FR-005 | Internal only |

---

### 1.5 Timing Requirements

#### 1.5.1 Scheduling and Periodicity

| Item | Requirement ID | Expected Value | Unit | Notes |
|---|---|---|---|---|
| LLDP_MainFunction periodicity | FR-002, FR-003 | 10 | ms | Configured in AppTasks; TxInterval in seconds resolved internally |
| LLDPDU transmission interval | FR-002 | 30 (default) | s | Configurable via LLDP_CFG_TX_INTERVAL_S |
| Neighbor TTL decrement period | FR-003 | 10 | ms | One unit per MainFunction call |

#### 1.5.2 Response, Timeout, and Jitter Expectations

| Timing Aspect | Requirement ID | Target | Unit | Acceptance Criteria |
|---|---|---|---|---|
| LLDPDU transmission jitter | FR-002 | ±10% of TxInterval | % | TxInterval ± 3 s at default 30 s |
| Neighbor expiry latency | FR-003 | TTL + 1 main cycle | ms | Entry removed within one extra cycle past TTL expiry |
| RxIndication parse latency | FR-005 | < 1 | ms | Complete within one main function context call |

---

### 1.6 User Allowed Configurations

#### 1.6.1 Configuration Parameters

| Parameter | Type | Allowed Values / Range | Default | Runtime Change Allowed | Influenced Requirement IDs |
|---|---|---|---|---|---|
| LLDP_CFG_TX_INTERVAL_S | uint16_t | 5–65534 | 30 | No | FR-002, FR-004 |
| LLDP_CFG_HOLD_MULTIPLIER | uint8_t | 2–10 | 4 | No | FR-004 |
| LLDP_CFG_MAX_NEIGHBORS | uint8_t | 1–16 | 8 | No | FR-007 |
| LLDP_CFG_MAIN_FUNC_PERIOD_MS | uint16_t | 1–100 | 10 | No | FR-002, FR-003 |
| LLDP_CFG_CHASSIS_ID_SUBTYPE | uint8_t | 4 (MAC addr) | 4 | No | FR-004 |
| LLDP_CFG_PORT_ID_SUBTYPE | uint8_t | 5 (interface name) | 5 | No | FR-004 |

#### 1.6.2 Configuration File Separation
- Configuration declarations shall be placed in `LLDP_cfg.h`.
- Configuration definitions/defaults shall be placed in `LLDP_cfg.c`.
- Core behavior and algorithm logic shall remain in `LLDP.c` / `LLDP.h`.

---

### 1.7 Design Decisions

#### 1.7.1 Architecture Decisions
- **Decision ID:** DD-001  
- **Decision:** LLDP operates as a standalone C module (LLDP.c / LLDP.h) placed under `APP/LLDP/`. It does not subclass or extend any existing module.  
- **Rationale:** Isolation from other features; consistent with existing test app modules in `APP/` directory.  
- **Influenced Requirement IDs:** FR-001 through FR-008  

#### 1.7.2 Interface and Data Decisions
- **Decision ID:** DD-002  
- **Decision:** Neighbor table is a static array of `LLDP_NeighborEntryType` structs with a fixed compile-time size. Linear search is used for Chassis ID matching.  
- **Rationale:** No dynamic memory; deterministic access; suitable for small neighbor table sizes typical in automotive Ethernet.  
- **Influenced Requirement IDs:** FR-005, FR-007, CR-003  

#### 1.7.3 Error Handling and Diagnostics Decisions
- **Decision ID:** DD-003  
- **Decision:** NULL pointer inputs result in early return without state change. Table overflow on reception results in silent discard. No diagnostic DTC generated in QM classification.  
- **Rationale:** Minimal error reporting consistent with QM safety classification.  
- **Influenced Requirement IDs:** CR-002, FR-007  

---

### 1.8 Software Implementation and Expectations

#### 1.8.1 Implementation Intent
- **Module Responsibilities:** Construct and send LLDPDUs periodically; parse and store received LLDPDUs; age-out expired neighbors; notify application via callback.
- **Execution Model:** Periodic — `LLDP_MainFunction()` is called every 10 ms from the AppTasks scheduler. `LLDP_RxIndication()` is called asynchronously from the Ethernet driver context.
- **Boundary Conditions:** Neighbor table full → discard incoming unknown frame. TTL=0 on reception → treat as explicit neighbor removal.

#### 1.8.2 Runtime and Quality Expectations
- **Performance:** `LLDP_MainFunction()` must complete within the 10 ms scheduling period.
- **Resource:** Neighbor table RAM = `LLDP_CFG_MAX_NEIGHBORS × sizeof(LLDP_NeighborEntryType)`. Tx buffer: one static buffer of ≤ 256 bytes.
- **Robustness:** Malformed TLV streams (length exceeds frame boundary) are silently discarded; no buffer overrun permitted.

#### 1.8.3 Testability Expectations
- **Observability:** Neighbor table contents accessible via a read-only accessor function for test purposes.
- **Controllability:** Internal transmit timer manipulable via test wrapper or UT injection point.
- **Verification Readiness:** Unit tests expected in `UnitTest/Tests/LLDP_UT/`.

---

### 1.9 Reference Usage Matrix

| Reference Title | Reference Path / Identifier | Influenced Requirement IDs | Influence Summary |
|---|---|---|---|
| SysReq_LLDP_IEEE802_1AB_20260415.md | .github/System Requirement/Output/ | All FR, CR, IF | Direct decomposition of SR-COM and SR-FUN requirements |
| IEEE 802.1AB-2016 | Standard | FR-001 to FR-008, CR-001 | TLV encoding rules, state machine, TTL semantics |
| EMB32 Coding Standard | Internal | CR-001, CR-002, CR-003 | Typing, naming, NULL guard rules |

---

### 1.10 Verification

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| CR-001 | Inspection | Code inspection checklist |
| CR-002 | Inspection / Test | Unit test — NULL input test cases |
| CR-003 | Inspection | Code inspection — no malloc/free |
| FR-001 | Test | UT: TC_LLDP_001 — Init success and failure |
| FR-002 | Test | UT: TC_LLDP_002 — Tx after TxInterval calls |
| FR-003 | Test | UT: TC_LLDP_003 — Neighbor TTL expiry |
| FR-004 | Test | UT: TC_LLDP_004 — LLDPDU TLV content |
| FR-005 | Test | UT: TC_LLDP_005 — Rx parse and table insert |
| FR-006 | Test | UT: TC_LLDP_006 — Callback ADDED/UPDATED |
| FR-007 | Test | UT: TC_LLDP_007 — Full table discard |
| FR-008 | Test | UT: TC_LLDP_008 — Shutdown LLDPDU |
| IF-001 through IF-005 | Test | Unit tests per above |

---

### 1.11 Appendices

#### 1.11.1 Assumptions and Dependencies
- Assumption: A raw Ethernet transmit function `EthDrv_Transmit(destMac, etherType, data, len)` exists in the project.
- Assumption: An EtherType registration API `EthDrv_RegisterRxCallback(etherType, cb)` exists.
- Assumption: `Std_ReturnType`, `E_OK`, and `E_NOT_OK` are already defined in the project.
- Dependency: `LLDP_MainFunction()` must be registered in `AppTasks` task list.

#### 1.11.2 Definitions, Acronyms, and Abbreviations
- **LLDPDU**: Link Layer Discovery Protocol Data Unit
- **TLV**: Type-Length-Value
- **TTL**: Time To Live
- **FR**: Functional Requirement
- **CR**: Common Requirement
- **IF**: Interface Requirement
- **SW-SRS**: Software System Requirements Specification

---

## Section 4: Verification Mapping
(See § 1.10 above)

## Section 5: Open Questions / Assumptions

| # | Item | Type |
|---|---|---|
| OQ-001 | Exact API signatures for `EthDrv_Transmit` and `EthDrv_RegisterRxCallback` must be confirmed. | Open Question |
| OQ-002 | `LLDP_CFG_MAX_NEIGHBORS` value for the target ECU variant must be set by the platform team. | Open Question |
| OQ-003 | Whether `LLDP_RxIndication` is called in the same or a different task context from `LLDP_MainFunction` must be confirmed to determine if a critical section is needed for the neighbor table. | Open Question |
| OQ-004 | Optional TLVs (system name, capabilities) — out of scope per system requirement; include in future iteration if needed. | Assumption |
