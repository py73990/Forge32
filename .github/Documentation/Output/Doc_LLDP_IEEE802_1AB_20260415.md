# LLDP Module — Technical Documentation

**Module:** LLDP (Link Layer Discovery Protocol)  
**FeatureID:** LLDP_IEEE802_1AB  
**Documentation Type:** User Manual  
**Date:** 2026-04-15  
**Generator Agent:** documentation-generator  
**Output File:** `.github/Documentation/Output/Doc_LLDP_IEEE802_1AB_20260415.md`  

---

## Section 1: Interpreted Documentation Scope

| Item | Detail |
|---|---|
| Module | LLDP |
| Standard | IEEE 802.1AB-2016 |
| Source Files Analyzed | `APP/LLDP/LLDP.c`, `APP/LLDP/LLDP.h`, `APP/LLDP/LLDP_cfg.c`, `APP/LLDP/LLDP_cfg.h` |
| System Requirements | `SysReq_LLDP_IEEE802_1AB_20260415.md` |
| Software Requirements | `SwReq_LLDP_IEEE802_1AB_20260415.md` |
| Unit Tests | `UnitTest/Tests/LLDP_UT/LLDP_UT/LLDP_UT.cpp` |
| Functional Test Plan | `FTP_LLDP_IEEE802_1AB_20260415.md` |
| Safety Classification | QM |

---

## Section 2: Generated Documentation

### 2.1 Module Overview

The `LLDP` module implements the Link Layer Discovery Protocol as defined by IEEE 802.1AB-2016. It enables the EMB32 ECU to advertise its identity and capabilities to adjacent Ethernet-connected devices, and to discover and track neighbor devices on the same network segment.

LLDP operates exclusively at Layer 2 (Ethernet). It does not require or interact with the IP layer (lwIP). The module registers as a raw Ethernet frame handler for EtherType `0x88CC` and transmits LLDP Data Units (LLDPDUs) to the IEEE 802.1AB multicast MAC address `01:80:C2:00:00:0E`.

All data structures are statically allocated. There is no dynamic memory use. The module is QM-classified with traceability comments linking code blocks to requirement IDs.

---

### 2.2 Architecture and Integration

#### 2.2.1 Module Placement
- Source: `APP/LLDP/LLDP.c`
- Header: `APP/LLDP/LLDP.h`
- Configuration: `APP/LLDP/LLDP_cfg.c`, `APP/LLDP/LLDP_cfg.h`

#### 2.2.2 Integration Dependencies

| Dependency | Type | API Used | Notes |
|---|---|---|---|
| Ethernet Driver | Platform | `EthDrv_Transmit()`, `EthDrv_RegisterRxCallback()` | Names confirmed at integration per OQ-001 |
| OS Scheduler (AppTasks) | Platform | Periodic call to `LLDP_MainFunction()` | 10 ms period |
| `Std_Types.h` | Platform | `Std_ReturnType`, `E_OK`, `E_NOT_OK` | Already available in project |

#### 2.2.3 Module Integration Flow

```mermaid
flowchart TD
   A["ECU Boot / AppTasks_Init()"]
   B["LLDP_RegisterNeighborEventCb(cb) [optional]"]
   C["LLDP_Init(&LLDP_DefaultConfig)"]
   D{E_OK?}
   E["LLDP Active State\nEtherType 0x88CC registered"]
   F["AppTasks periodic 10 ms\nLLDP_MainFunction()"]
   G["ETH Rx event\nLLDP_RxIndication(frame, len)"]
   H["Tx timer elapsed?\nBuildLldpdu() → EthDrv_Transmit()"]
   I["Neighbor TTL decrement\nAgingTick()"]
   J["Neighbor expires → CB(EXPIRED)"]
   K["LLDP_DeInit()"]
   L["Shutdown LLDPDU Tx (TTL=0)"]
   M["LLDP Inactive"]

   A --> B
   B --> C
   C --> D
   D -->|Yes| E
   D -->|No| M
   E --> F
   F --> H
   F --> I
   I --> J
   G --> E
   K --> L
   L --> M
```

---

### 2.3 Public API Reference

#### 2.3.1 `LLDP_Init()`

```c
Std_ReturnType LLDP_Init(const LLDP_ConfigType* pConfig);
```

**Purpose:** Initializes the LLDP module. Registers the Rx indication callback with the Ethernet driver for EtherType 0x88CC. Computes the transmission interval in MainFunction ticks and the advertised TTL value. Clears the neighbor table.

**Parameters:**

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `pConfig` | IN | `const LLDP_ConfigType*` | Pointer to module configuration. Must not be NULL. |

**Return Value:** `E_OK` on success; `E_NOT_OK` if `pConfig` is NULL or driver registration fails.

**Preconditions:** Ethernet driver initialized. `LLDP_RegisterNeighborEventCb()` may be called before or after Init.

**Postconditions:** Module state = ACTIVE. `LLDP_MainFunction()` and `LLDP_RxIndication()` are operational.

**Requirement traceability:** FR-001, IF-001, SR-IF-001

---

#### 2.3.2 `LLDP_DeInit()`

```c
void LLDP_DeInit(void);
```

**Purpose:** Transmits a shutdown LLDPDU with TTL = 0 to notify neighbors of immediate removal, then sets the module to INACTIVE. No further LLDPDUs are transmitted after this call.

**Parameters:** None.

**Return Value:** void.

**Behavior:** No-op if module is already INACTIVE.

**Requirement traceability:** FR-008, IF-004, SR-FUN-006

---

#### 2.3.3 `LLDP_MainFunction()`

```c
void LLDP_MainFunction(void);
```

**Purpose:** Periodic execution entry point. Must be called at a fixed period matching `LLDP_CFG_MAIN_FUNC_PERIOD_MS` (default 10 ms).

**Behavior per call:**
1. Advances transmission timer by one tick.
2. If timer ≥ `TxIntervalTicks`, builds and transmits an LLDPDU, then resets the timer.
3. Decrements TTL residual counters for all active neighbor table entries.
4. Removes any entry whose TTL residual reaches zero and invokes the neighbor event callback with `LLDP_NEIGHBOR_EXPIRED`.

**No operation performed if module is INACTIVE.**

**Requirement traceability:** FR-002, FR-003, IF-002, SR-FUN-001, SR-FUN-005

---

#### 2.3.4 `LLDP_RxIndication()`

```c
void LLDP_RxIndication(const uint8_t* pFrameBuffer, uint16_t frameLength);
```

**Purpose:** Ethernet driver callback for received LLDP frames. Parses the LLDPDU, extracts mandatory TLVs, and updates the static neighbor table.

**Parameters:**

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `pFrameBuffer` | IN | `const uint8_t*` | Pointer to received LLDPDU payload. NULL results in silent return. |
| `frameLength` | IN | `uint16_t` | Length of the LLDPDU in bytes. Zero results in silent return. |

**Return Value:** void.

**Behavior:**
- If `pFrameBuffer` is NULL or `frameLength` is zero: silent return.
- Parses Chassis ID, Port ID, and TTL TLVs.
- If TTL in received frame = 0: immediately removes the matching neighbor (IEEE 802.1AB shutdown receipt).
- If Chassis ID exists: updates TTL and fires `LLDP_NEIGHBOR_UPDATED`.
- If Chassis ID is new and table has free slot: inserts entry and fires `LLDP_NEIGHBOR_ADDED`.
- If table is full: silently discards the frame.

**Requirement traceability:** FR-005, FR-006, FR-007, IF-003, SR-FUN-004

---

#### 2.3.5 `LLDP_RegisterNeighborEventCb()`

```c
void LLDP_RegisterNeighborEventCb(LLDP_NeighborEventCbType callback);
```

**Purpose:** Registers a callback function to receive neighbor discovery events. A NULL callback is accepted; events are silently suppressed when no callback is registered.

**Parameters:**

| Parameter | Direction | Type | Description |
|---|---|---|---|
| `callback` | IN | `LLDP_NeighborEventCbType` | Function pointer. NULL disables event reporting. |

**Requirement traceability:** IF-005, SR-FUN-007

---

### 2.4 Data Types Reference

#### 2.4.1 `LLDP_NeighborEventType`

```c
typedef enum
{
   LLDP_NEIGHBOR_ADDED   = 0U,
   LLDP_NEIGHBOR_UPDATED = 1U,
   LLDP_NEIGHBOR_EXPIRED = 2U
} LLDP_NeighborEventType;
```

Values passed to the neighbor event callback to distinguish the type of table change.

#### 2.4.2 `LLDP_NeighborInfoType`

```c
typedef struct
{
   uint8_t  ChassisId_au8[LLDP_CFG_CHASSIS_ID_MAX_LEN];
   uint8_t  ChassisIdLen_u8;
   uint8_t  PortId_au8[LLDP_CFG_PORT_ID_MAX_LEN];
   uint8_t  PortIdLen_u8;
   uint16_t Ttl_u16;
} LLDP_NeighborInfoType;
```

Read-only neighbor information block passed to the event callback. Contains the discovered Chassis ID, Port ID, and the TTL value as received in the LLDPDU.

#### 2.4.3 `LLDP_ConfigType`

```c
typedef struct
{
   uint16_t TxInterval_u16;
   uint8_t  HoldMultiplier_u8;
   uint16_t MainFuncPeriodMs_u16;
   uint8_t  ChassisIdSubtype_u8;
   uint8_t  ChassisId_au8[LLDP_CFG_CHASSIS_ID_MAX_LEN];
   uint8_t  ChassisIdLen_u8;
   uint8_t  PortIdSubtype_u8;
   uint8_t  PortId_au8[LLDP_CFG_PORT_ID_MAX_LEN];
} LLDP_ConfigType;
```

Module configuration. The `LLDP_DefaultConfig` instance is defined in `LLDP_cfg.c`.

---

### 2.5 Configuration Reference

All configuration constants are declared in `LLDP_cfg.h` and default values are set in `LLDP_cfg.c`.

| Constant | Default | Description |
|---|---|---|
| `LLDP_CFG_TX_INTERVAL_S` | 30 | LLDPDU transmission interval (seconds) |
| `LLDP_CFG_HOLD_MULTIPLIER` | 4 | TTL = TxInterval × HoldMultiplier |
| `LLDP_CFG_MAIN_FUNC_PERIOD_MS` | 10 | MainFunction call period (ms) |
| `LLDP_CFG_MAX_NEIGHBORS` | 8 | Maximum simultaneous neighbor entries |
| `LLDP_CFG_CHASSIS_ID_MAX_LEN` | 8 | Maximum Chassis ID byte count |
| `LLDP_CFG_PORT_ID_MAX_LEN` | 16 | Maximum Port ID byte count |
| `LLDP_CFG_CHASSIS_ID_SUBTYPE` | 4 | Chassis ID subtype (MAC address) |
| `LLDP_CFG_PORT_ID_SUBTYPE` | 5 | Port ID subtype (interface name) |
| `LLDP_ETHERTYPE` | 0x88CC | LLDP EtherType |
| `LLDP_DEST_MAC_0..5` | 01:80:C2:00:00:0E | Multicast destination MAC |
| `LLDP_CFG_MAX_LLDPDU_SIZE` | 256 | Static Tx buffer size (bytes) |

**To adapt for a specific ECU variant:**
1. Update `ChassisId_au8` in `LLDP_DefaultConfig` (in `LLDP_cfg.c`) with the actual Ethernet MAC address of the port under test.
2. Adjust `LLDP_CFG_MAX_NEIGHBORS` if the platform variant requires a different neighbor table size.
3. Confirm Ethernet driver API names and replace the placeholder names in `LLDP.c` if needed.

---

### 2.6 LLDPDU Frame Structure

Each LLDPDU built by `BuildLldpdu()` (internal function in `LLDP.c`) contains:

```
[ Ethernet Header ]
  Destination MAC : 01:80:C2:00:00:0E
  Source MAC      : <ECU MAC address>
  EtherType       : 0x88CC

[ LLDPDU Payload ]
  +--[Chassis ID TLV]-----+
  | Type=1 | Len | Sub | ChassisId_au8 (6 bytes MAC)
  +--[Port ID TLV]--------+
  | Type=2 | Len | Sub | PortId string (null-stripped)
  +--[TTL TLV]------------+
  | Type=3 | Len=2 | TTL (2 bytes, big-endian)
  +--[End of LLDPDU]------+
  | Type=0 | Len=0
  +-----------------------+
```

TLV headers are 16-bit: bits[15:9] = type, bits[8:0] = payload length.

---

### 2.7 Internal State Machine

```mermaid
stateDiagram-v2
   [*] --> INACTIVE : Power-on default
   INACTIVE --> ACTIVE : LLDP_Init() returns E_OK
   ACTIVE --> ACTIVE : LLDP_MainFunction() / LLDP_RxIndication()
   ACTIVE --> INACTIVE : LLDP_DeInit() [shutdown LLDPDU sent]
   INACTIVE --> INACTIVE : LLDP_DeInit() called (no-op)
```

---

### 2.8 Neighbor Table Behavior

The neighbor table (`LLDP_NeighborTable_as[]`) is a static array of `LLDP_NeighborEntry_t` structures:

```mermaid
flowchart TD
   RX["LLDP_RxIndication() called"]
   CHK_NULL{"pFrameBuffer == NULL\nor frameLength == 0?"}
   PARSE["ParseLldpdu() — extract\nChassis ID, Port ID, TTL"]
   TTL_ZERO{"Received TTL == 0?"}
   FIND_EXISTING{"Chassis ID already\nin table?"}
   TABLE_FULL{"Table full?"}
   UPDATE["Update TTL ticks\nin existing slot\n→ CB(UPDATED)"]
   INSERT["Insert new entry\nin free slot\n→ CB(ADDED)"]
   DISCARD["Discard frame\n(no event)"]
   REMOVE_ENTRY["Remove entry\n→ CB(EXPIRED)"]
   RETURN["Return (silent)"]

   RX --> CHK_NULL
   CHK_NULL -->|Yes| RETURN
   CHK_NULL -->|No| PARSE
   PARSE --> TTL_ZERO
   TTL_ZERO -->|Yes| REMOVE_ENTRY
   TTL_ZERO -->|No| FIND_EXISTING
   FIND_EXISTING -->|Yes| UPDATE
   FIND_EXISTING -->|No| TABLE_FULL
   TABLE_FULL -->|Yes| DISCARD
   TABLE_FULL -->|No| INSERT
```

---

### 2.9 Coding Standard Compliance

| Standard | Status | Notes |
|---|---|---|
| EMB32 Coding Standard | Compliant | Fixed-width types used; 3-space indent; BSD braces; line ≤ 120 chars |
| MISRA C:2012 | Compliant with approved deviations | F-001/F-002 resolved post code review; no undefined behavior |
| Pointer safety | Compliant | All public API pointer inputs validated against NULL |
| Dynamic memory | Compliant | No malloc/free/calloc/realloc in any LLDP file |
| Static helpers | Compliant | All internal functions declared `static` |

---

## Section 3: Diagrams Included

| # | Diagram | Type | Purpose |
|---|---|---|---|
| 1 | Module Integration Flow | Mermaid Flowchart | Initialization and runtime flow |
| 2 | Internal State Machine | Mermaid State Diagram | ACTIVE/INACTIVE state transitions |
| 3 | Neighbor Table Behavior | Mermaid Flowchart | Rx indication decision logic |
| 4 | LLDPDU Frame Structure | ASCII diagram | Frame field layout for integration reference |

---

## Section 4: Traceability Summary

| Documentation Section | Requirements Referenced |
|---|---|
| 2.1 Module Overview | SR-COM-001, SR-COM-002, SR-COM-003 |
| 2.2 Architecture | SR-COM-003, FR-001 |
| 2.3.1 LLDP_Init | FR-001, IF-001, SR-IF-001 |
| 2.3.2 LLDP_DeInit | FR-008, IF-004, SR-FUN-006 |
| 2.3.3 LLDP_MainFunction | FR-002, FR-003, IF-002, SR-FUN-001, SR-FUN-005 |
| 2.3.4 LLDP_RxIndication | FR-005, FR-006, FR-007, IF-003, SR-FUN-004 |
| 2.3.5 LLDP_RegisterNeighborEventCb | IF-005, SR-FUN-007 |
| 2.5 Configuration | FR-002, FR-003, FR-004, CR-003 |
| 2.6 LLDPDU Frame Structure | SR-FUN-002, SR-FUN-003, FR-004 |
| 2.7 State Machine | FR-001, FR-008 |
| 2.8 Neighbor Table | FR-005, FR-006, FR-007 |
| 2.9 Coding Standard | CR-001, CR-002, CR-003 |

---

## Section 5: Assumptions and Gaps

| # | Item | Category |
|---|---|---|
| A-001 | `EthDrv_Transmit()` and `EthDrv_RegisterRxCallback()` API names are assumed. Actual names to be confirmed at platform integration (OQ-001). | Assumption |
| A-002 | `LLDP_MainFunction()` call period is assumed as 10 ms. Actual period depends on AppTasks registration. | Assumption |
| A-003 | Optional TLVs (System Name, Port Description, System Capabilities, Management Address) are not implemented in this version. | Gap — by scope |
| A-004 | Multi-port LLDP (more than one Ethernet port) is not addressed. The module handles a single port. | Gap — by scope |
| A-005 | The `ChassisId_au8` in `LLDP_DefaultConfig` is initialized to all zeros. The integrator must overwrite this with the actual ECU MAC address before calling `LLDP_Init()`. | Integration note |

---

## Section 6: Output File Path

`.github/Documentation/Output/Doc_LLDP_IEEE802_1AB_20260415.md`

---

## Section 7: Documentation Status

**Complete**

All source files analyzed. All implemented functions documented. Diagrams validated. Traceability matrix complete covering SR-COM-001 through SR-FUN-007 and FR-001 through FR-008.
