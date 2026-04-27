# LLDP Protocol — System Requirements Specification

Document Title: LLDP Protocol — System Requirements Specification  
Version: 1.0  
Date: 2026-04-15  
State: Draft  
FeatureID: LLDP_IEEE802_1AB  

---

## Section 1: Interpreted Scope

The feature under specification is the Link Layer Discovery Protocol (LLDP) as standardized by IEEE 802.1AB. LLDP enables an ECU to periodically advertise its identity, capabilities, and management address to adjacent network devices using Layer 2 Ethernet frames, and to receive and store advertisements from neighboring devices. Requirements are derived from the IEEE 802.1AB standard operational model and adapted to the constraints of the EMB32 embedded ECU platform, which uses a lwIP-based Ethernet stack.

---

## 1. System of Interest

### 1.1 Introduction

#### 1.1.1 Purpose
Define system-level requirements for the LLDP module integrated in an EMB32 ECU. The module shall enable IEEE 802.1AB-compliant device discovery on automotive Ethernet networks by transmitting LLDP Data Units (LLDPDUs) and maintaining a neighbor information table.

#### 1.1.2 Scope
The LLDP module operates on a single Ethernet port at Layer 2. It generates and transmits LLDPDUs at configured intervals, and receives and parses incoming LLDPDUs from adjacent devices. All neighbor data is stored in a static, fixed-size neighbor table within ECU RAM. Dynamic memory allocation is explicitly excluded.

#### 1.1.3 System Overview

##### 1.1.3.1 System Perspective
The EMB32 ECU hosts a lwIP-based Ethernet stack. The LLDP module interfaces directly with the raw Ethernet layer below the IP stack, using EtherType 0x88CC and the LLDP multicast destination MAC address 01:80:C2:00:00:0E. The LLDP module is logically independent of IP addressing.

##### 1.1.3.2 System Functions
- Periodic transmission of LLDPDU frames on the configured Ethernet port
- Reception and parsing of LLDPDU frames from neighboring devices
- Maintenance of a static neighbor information table with TTL-based aging
- Notification of neighbor add, update, and expiry events
- Transmission of a shutdown LLDPDU (TTL = 0) on module de-initialization

##### 1.1.3.3 User / Operational Characteristics
The LLDP module operates autonomously once initialized. Network management software or diagnostic tools may request the current neighbor table for network topology purposes. The module shall not require runtime user interaction.

##### 1.1.3.4 Constraints and Limitations
- No dynamic memory allocation. All data structures are statically allocated.
- The neighbor table capacity is configurable at compile time.
- LLDP operates on Layer 2 only; it does not depend on or interfere with TCP/IP layers.
- The system is a MISRA-C and EMB32 coding standard-compliant embedded environment.
- Safety classification: QM.

##### 1.1.3.5 System-Level Diagram
```mermaid
flowchart LR
   subgraph Network["Ethernet Network"]
      PEER1["Adjacent ECU / Switch\n(LLDP-capable)"]
   end
   subgraph ECU["EMB32 ECU"]
      LLDP_MOD["LLDP Module"]
      ETH_DRV["Raw Ethernet Driver\n(EtherType 0x88CC)"]
      NEIGHBOR_TBL["Neighbor Table\n(Static RAM)"]
      APP_IF["Application / Diagnostic Interface"]
   end

   PEER1 -->|"LLDPDU Rx (multicast)"| ETH_DRV
   ETH_DRV -->|"Raw frame deliver"| LLDP_MOD
   LLDP_MOD -->|"Read / Write"| NEIGHBOR_TBL
   LLDP_MOD -->|"LLDPDU Tx (periodic)"| ETH_DRV
   ETH_DRV -->|"Ethernet frame"| PEER1
   APP_IF -->|"Query neighbor table"| LLDP_MOD
   LLDP_MOD -->|"Neighbor events"| APP_IF
```

##### 1.1.3.6 UML Diagram
```mermaid
sequenceDiagram
   actor OS as OS / Scheduler
   participant LLDP as LLDP Module
   participant ETH as Ethernet Driver
   participant TABLE as Neighbor Table

   OS->>LLDP: LLDP_MainFunction() [periodic]
   LLDP->>ETH: Transmit LLDPDU frame
   ETH-->>LLDP: Tx confirmation

   ETH->>LLDP: LLDP_RxIndication(frame, length)
   LLDP->>LLDP: Parse TLVs
   LLDP->>TABLE: Update or insert neighbor entry
   TABLE-->>LLDP: Entry index

   OS->>LLDP: LLDP_MainFunction() [tick]
   LLDP->>TABLE: Decrement TTL counters
   LLDP->>TABLE: Remove expired entries
```

---

### 1.2 References

| Document / Reference | Version |
|---|---|
| IEEE 802.1AB-2016 Link Layer Discovery Protocol | 2016 |
| ISO 29148 Systems and Software Engineering — Requirements Engineering | V2 |
| EMB32 Platform Coding Standard | Internal |
| lwIP Stack Integration Guide | Internal |

---

### 1.3 Requirements

#### 1.3.1 Common System Requirements

- **ID:** SR-COM-001  
- **Statement:** The LLDP module shall comply with the IEEE 802.1AB-2016 standard for frame format, TLV structure, and state machine behavior.  
- **Rationale:** Interoperability with IEEE 802.1AB-compliant network devices requires strict standard conformance.  
- **Requirement Type:** Non-Functional  
- **Safety Type:** QM  
- **Verification Method:** Inspection / Analysis  
- **Acceptance Criteria:** All mandatory TLVs (Chassis ID, Port ID, TTL, End of LLDPDU) are present and correctly formatted in every transmitted LLDPDU.  
- **State:** Draft  

---

- **ID:** SR-COM-002  
- **Statement:** The LLDP module shall not use dynamic memory allocation (malloc, calloc, realloc, free) for any of its data structures during operation.  
- **Rationale:** Embedded ECU reliability and MISRA-C compliance require deterministic memory usage.  
- **Requirement Type:** Non-Functional  
- **Safety Type:** QM  
- **Verification Method:** Inspection  
- **Acceptance Criteria:** Code inspection confirms no calls to dynamic memory allocation functions in any LLDP source file.  
- **State:** Draft  

---

- **ID:** SR-COM-003  
- **Statement:** The LLDP module shall be compatible with the existing EMB32 lwIP-based Ethernet stack and shall operate below the IP layer using raw Ethernet frames.  
- **Rationale:** Integration with the existing platform must not require restructuring of the IP stack.  
- **Requirement Type:** Non-Functional  
- **Safety Type:** QM  
- **Verification Method:** Inspection / Test  
- **Acceptance Criteria:** LLDP registers as an EtherType 0x88CC handler with the Ethernet driver and does not interfere with lwIP TCP/IP processing.  
- **State:** Draft  

---

#### 1.3.2 System Functional Requirements

- **ID:** SR-FUN-001  
- **Statement:** The LLDP module shall transmit an LLDPDU to the multicast MAC address 01:80:C2:00:00:0E with EtherType 0x88CC at a configurable interval when the module is in the Active transmission state.  
- **Rationale:** IEEE 802.1AB requires periodic LLDPDU transmission for neighbor advertisement.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** LLDPDUs are transmitted at the configured interval (default 30 s ± 10%) as observed by a network analyzer or HIL capture.  
- **State:** Draft  

---

- **ID:** SR-FUN-002  
- **Statement:** The LLDP module shall include a Chassis ID TLV (type 1), Port ID TLV (type 2), TTL TLV (type 3), and End of LLDPDU TLV (type 0) in every transmitted LLDPDU.  
- **Rationale:** IEEE 802.1AB mandates these four TLVs in every LLDPDU.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** Protocol analyzer decoding confirms all four mandatory TLVs are present and correctly ordered in every captured LLDPDU.  
- **State:** Draft  

---

- **ID:** SR-FUN-003  
- **Statement:** The LLDP module shall set the TTL field in each transmitted LLDPDU to the value (TxInterval × HoldMultiplier), where TxInterval and HoldMultiplier are configurable parameters with default values of 30 seconds and 4 respectively.  
- **Rationale:** TTL value governs neighbor aging at the receiving device as specified by IEEE 802.1AB.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** TTL value in captured LLDPDUs equals TxInterval × HoldMultiplier (default 120 s).  
- **State:** Draft  

---

- **ID:** SR-FUN-004  
- **Statement:** The LLDP module shall receive, parse, and store LLDPDU frames delivered by the Ethernet driver for EtherType 0x88CC in a static neighbor table when the module is in the Active reception state.  
- **Rationale:** Neighbor discovery requires the ECU to accept and record advertisements from connected devices.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** After receiving a valid LLDPDU from a simulated neighbor, the neighbor table contains an entry with the correct Chassis ID, Port ID, and TTL.  
- **State:** Draft  

---

- **ID:** SR-FUN-005  
- **Statement:** The LLDP module shall decrement the TTL counter for each neighbor table entry on every main function execution cycle and shall remove an entry when its TTL counter reaches zero.  
- **Rationale:** IEEE 802.1AB requires neighbor entries to age out when no refresh is received within the advertised TTL period.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** A neighbor entry is removed from the table within (TTL + one main cycle period) seconds after the last received LLDPDU from that neighbor.  
- **State:** Draft  

---

- **ID:** SR-FUN-006  
- **Statement:** The LLDP module shall transmit a shutdown LLDPDU (TTL TLV value = 0) when LLDP_DeInit() is called, before ceasing all LLDP transmission activity.  
- **Rationale:** IEEE 802.1AB specifies a shutdown LLDPDU to notify neighbors of immediate removal.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** A single LLDPDU with TTL = 0 is transmitted when LLDP_DeInit() is invoked, as captured on the network.  
- **State:** Draft  

---

- **ID:** SR-FUN-007  
- **Statement:** The LLDP module shall notify the application layer when a neighbor entry is added, updated, or removed from the neighbor table, using a registered callback function.  
- **Rationale:** Application and diagnostic layers require awareness of topology changes.  
- **Requirement Type:** Functional  
- **Safety Type:** QM  
- **Verification Method:** Test  
- **Acceptance Criteria:** Registered callback is invoked with the correct event type (ADD, UPDATE, EXPIRE) and neighbor data for each corresponding table change.  
- **State:** Draft  

---

#### 1.3.3 Interface Requirements

- **ID:** SR-IF-001  
- **Brief:** LLDP module initialization interface  
- **Input Parameters:** Pointer to LLDP_ConfigType configuration structure  
- **Output Parameters:** None  
- **Return Value:** Std_ReturnType (E_OK / E_NOT_OK)  
- **Preconditions:** Ethernet driver initialized  
- **Postconditions:** LLDP in Active state, EtherType 0x88CC registered with Ethernet driver  
- **Verification Method:** Test  
- **Acceptance Criteria:** E_OK returned when valid config is provided; E_NOT_OK when config pointer is NULL.  
- **State:** Draft  

---

- **ID:** SR-IF-002  
- **Brief:** LLDP periodic main function interface  
- **Input Parameters:** None  
- **Output Parameters:** None  
- **Return Value:** void  
- **Preconditions:** LLDP_Init() called with E_OK result  
- **Postconditions:** Transmission timer advanced; LLDPDU transmitted when interval elapsed; neighbor TTL decremented  
- **Verification Method:** Test  
- **Acceptance Criteria:** Calling LLDP_MainFunction() at 10 ms period results in LLDPDU transmission after TxInterval seconds.  
- **State:** Draft  

---

- **ID:** SR-IF-003  
- **Brief:** LLDP reception indication interface — called by Ethernet driver on LLDPDU receipt  
- **Input Parameters:** const uint8_t* frameBuffer, uint16_t frameLength  
- **Output Parameters:** None  
- **Return Value:** void  
- **Preconditions:** LLDP in Active state  
- **Postconditions:** Neighbor table updated  
- **Verification Method:** Test  
- **Acceptance Criteria:** Neighbor table entry created or refreshed on valid frame; frame silently dropped on NULL pointer or zero length.  
- **State:** Draft  

---

## 1.4 Verification

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| SR-COM-001 | Inspection / Analysis | Code inspection checklist + LLDPDU protocol capture |
| SR-COM-002 | Inspection | Code inspection checklist |
| SR-COM-003 | Inspection / Test | Integration test — EtherType registration |
| SR-FUN-001 | Test | HIL/network analyzer — LLDPDU transmission interval |
| SR-FUN-002 | Test | Protocol analyzer — mandatory TLV presence |
| SR-FUN-003 | Test | Protocol analyzer — TTL field value |
| SR-FUN-004 | Test | Functional test — neighbor table population |
| SR-FUN-005 | Test | Functional test — neighbor entry expiry |
| SR-FUN-006 | Test | Network capture — shutdown LLDPDU on DeInit |
| SR-FUN-007 | Test | Unit test — callback invocation per event |
| SR-IF-001 | Test | Unit test — Init return values |
| SR-IF-002 | Test | Unit test / functional test — periodic transmission |
| SR-IF-003 | Test | Unit test — Rx indication parsing |

---

## 1.5 Appendices

### 1.5.1 Assumptions and Dependencies
- Assumption: The EMB32 Ethernet driver supports registration of a frame receive callback per EtherType value.
- Assumption: A raw Ethernet transmit API (EthDrv_Transmit) is available, accepting a destination MAC, EtherType, payload buffer, and length.
- Dependency: Ethernet driver must be initialized before LLDP_Init() is called.
- Dependency: Neighbor table size `LLDP_MAX_NEIGHBORS` is defined in project configuration.

### 1.5.2 Definitions, Acronyms, and Abbreviations
- **LLDP**: Link Layer Discovery Protocol  
- **LLDPDU**: Link Layer Discovery Protocol Data Unit  
- **TLV**: Type-Length-Value  
- **TTL**: Time To Live  
- **ECU**: Electronic Control Unit  
- **QM**: Quality Management (no specific safety integrity level)  
- **lwIP**: Lightweight IP stack  
- **SR**: System Requirement  

---

## Section 4: Verification Mapping
(See § 1.4 above)

## Section 5: Open Questions / Assumptions

| # | Item | Type |
|---|---|---|
| OQ-001 | The specific raw Ethernet transmit and EtherType registration API names for the EMB32 platform must be confirmed with the Ethernet driver team. | Open Question |
| OQ-002 | The maximum number of simultaneous LLDP neighbors (`LLDP_MAX_NEIGHBORS`) must be defined for the target platform and configured accordingly. | Open Question |
| OQ-003 | The Chassis ID subtype and value (e.g., MAC address or chassis component string) shall be agreed upon with the system architect. Default: MAC address subtype used. | Assumption |
| OQ-004 | Optional TLVs (Port Description, System Name, System Description, System Capabilities, Management Address) are out of scope for this initial implementation unless explicitly requested. | Assumption |
