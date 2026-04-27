# LLDP Protocol — Functional Test Plan

**FeatureID:** LLDP_IEEE802_1AB  
**Date:** 2026-04-15  
**Module:** LLDP (IEEE 802.1AB Link Layer Discovery Protocol)  
**Safety Classification:** QM  
**Generator Agent:** functional-test-plan-generator  

---

## Section 1: Overview

| Item | Value |
|---|---|
| Module | LLDP |
| Feature Name | LLDP Protocol Development per IEEE 802.1AB |
| System Requirement Ref | `.github/System Requirement/Output/SysReq_LLDP_IEEE802_1AB_20260415.md` |
| Software Requirement Ref | `.github/Software Requirement/Output/SwReq_LLDP_IEEE802_1AB_20260415.md` |
| ASIL Classification | QM |
| Test Environment | HIL (Hardware-In-the-Loop) |
| Target ECU Variant | EMB32 ECU |
| Ethernet Stack | lwIP-based (raw Ethernet frame layer) |
| Implemented Source Files | `APP/LLDP/LLDP.c`, `APP/LLDP/LLDP.h`, `APP/LLDP/LLDP_cfg.c`, `APP/LLDP/LLDP_cfg.h` |

---

## Section 2: Test Objectives and Coverage Targets

| Objective | Target |
|---|---|
| Verify LLDPDU transmission at configured interval | 100% of SR-FUN-001 |
| Verify all four mandatory TLVs in every LLDPDU | 100% of SR-FUN-002 |
| Verify TTL field = TxInterval × HoldMultiplier | 100% of SR-FUN-003 |
| Verify neighbor table population on Rx | 100% of SR-FUN-004 |
| Verify TTL-based neighbor aging and expiry | 100% of SR-FUN-005 |
| Verify shutdown LLDPDU (TTL=0) on DeInit | 100% of SR-FUN-006 |
| Verify neighbor event notification | 100% of SR-FUN-007 |
| Verify no dynamic memory allocation | 100% of SR-COM-002 |
| Verify EtherType and destination MAC address | 100% of SR-COM-001 |

**Overall requirement coverage target:** 100% of SR-FUN-001 through SR-FUN-007 and SR-COM-001 through SR-COM-003.

---

## Section 3: Test Environment and Dependencies

### 3.1 Test Platform
- HIL bench with EMB32 ECU under test
- Network tap / protocol analyzer on the Ethernet port under test (e.g., Wireshark or equivalent HIL capture tool capable of decoding EtherType 0x88CC frames)
- LLDP traffic generator (HIL tool or adjacent ECU with LLDP enabled, capable of sending IEEE 802.1AB frames)

### 3.2 Software Configuration
- ECU firmware with `LLDP_CFG_TX_INTERVAL_S = 30`, `LLDP_CFG_HOLD_MULTIPLIER = 4`, `LLDP_CFG_MAX_NEIGHBORS = 8`, `LLDP_CFG_MAIN_FUNC_PERIOD_MS = 10`
- `LLDP_MainFunction()` registered in AppTasks periodic scheduler at 10 ms

### 3.3 Measurement Points
| Signal / DID | Interface | Direction | Purpose |
|---|---|---|---|
| LLDPDU frames | Ethernet tap | Observe | Verify Tx/Rx frame content |
| EtherType 0x88CC | Network analyzer filter | Observe | Isolate LLDP traffic |
| Destination MAC 01:80:C2:00:00:0E | Frame header | Observe | Verify multicast address |
| Neighbor event callback telemetry | UDS DID / debug output | Observe | Confirm event type and timing |

---

## Section 4: Requirements Traceability Matrix

| Req ID | Requirement Statement (summary) | Test Case IDs | Coverage |
|---|---|---|---|
| SR-COM-001 | LLDP shall comply with IEEE 802.1AB-2016 frame/TLV format | FTP-003, FTP-004 | Full |
| SR-COM-002 | No dynamic memory allocation | FTP-011 | Full |
| SR-COM-003 | Compatible with lwIP stack; operates below IP layer | FTP-001 | Full |
| SR-FUN-001 | Periodic LLDPDU Tx at configured interval | FTP-001, FTP-002 | Full |
| SR-FUN-002 | All four mandatory TLVs present in every LLDPDU | FTP-003 | Full |
| SR-FUN-003 | TTL = TxInterval × HoldMultiplier | FTP-004 | Full |
| SR-FUN-004 | Rx LLDPDU stored in neighbor table | FTP-005, FTP-006 | Full |
| SR-FUN-005 | Neighbor TTL aging and expiry | FTP-007, FTP-008 | Full |
| SR-FUN-006 | Shutdown LLDPDU (TTL=0) on DeInit | FTP-009 | Full |
| SR-FUN-007 | Neighbor event callback (ADD/UPDATE/EXPIRE) | FTP-005, FTP-006, FTP-007 | Full |
| SR-IF-001 | Init interface return values | FTP-010 | Full |
| FR-007 | Full table discards unknown neighbor | FTP-012 | Full |

---

## Section 5: Detailed Test Cases

---

### FTP-001 — LLDP Module Initialization and Periodic Transmission Start

**Suite:** Smoke_Test  
**Requirement IDs:** SR-FUN-001, SR-COM-003  
**Preconditions:** ECU powered on; Ethernet link up; LLDP not yet initialized  

**Steps:**
1. Call `LLDP_Init(&LLDP_DefaultConfig)` with valid config.
2. Start capturing Ethernet frames on the port under test (filter: EtherType = 0x88CC).
3. Wait for 35 seconds.

**Expected Result:**
- At least one LLDPDU frame captured within 35 seconds.
- Frame destination MAC = 01:80:C2:00:00:0E.
- EtherType = 0x88CC.

**Pass Criteria:** LLDPDU received by capture tool within (TxInterval + 10%) = 33 s.  
**Fail Criteria:** No LLDPDU observed within 35 s.

---

### FTP-002 — LLDP Transmission Periodicity

**Suite:** Complete_Test  
**Requirement IDs:** SR-FUN-001  
**Preconditions:** LLDP active after FTP-001  

**Steps:**
1. Capture LLDPDU frames for 5 minutes (300 s).
2. Record timestamp of each LLDPDU.
3. Calculate inter-frame interval.

**Expected Result:**
- 9–10 LLDPDUs captured in 5 minutes (one every ~30 s).
- Inter-frame interval = 30 s ± 10% (27–33 s).

**Pass Criteria:** All inter-frame intervals within ±10% of TxInterval.  
**Fail Criteria:** Any interval deviates more than ±10% from 30 s.

---

### FTP-003 — Mandatory TLV Presence and Order

**Suite:** Smoke_Test, Complete_Test  
**Requirement IDs:** SR-FUN-002, SR-COM-001  
**Preconditions:** LLDP active, one LLDPDU captured  

**Steps:**
1. Capture one LLDPDU from the ECU.
2. Decode the LLDPDU payload using a protocol analyzer.
3. Check TLV order: Chassis ID (type 1) → Port ID (type 2) → TTL (type 3) → End (type 0).

**Expected Result:**
- All four mandatory TLVs present.
- TLVs appear in the required order.
- No mandatory TLV is missing.
- Chassis ID subtype = 4 (MAC address).
- Port ID subtype = 5 (interface name).

**Pass Criteria:** Protocol analyzer confirms all four TLVs in correct order with correct subtypes.  
**Fail Criteria:** Any mandatory TLV absent or incorrectly ordered.

---

### FTP-004 — TTL Field Value

**Suite:** Smoke_Test, Complete_Test  
**Requirement IDs:** SR-FUN-003  
**Preconditions:** LLDP_CFG_TX_INTERVAL_S = 30, LLDP_CFG_HOLD_MULTIPLIER = 4  

**Steps:**
1. Capture one LLDPDU.
2. Decode TTL TLV value from the LLDPDU payload.

**Expected Result:**
- TTL value = 30 × 4 = 120 seconds.

**Pass Criteria:** Decoded TTL = 120 s.  
**Fail Criteria:** Decoded TTL ≠ 120 s.

---

### FTP-005 — Neighbor Table Population on Reception (ADDED Event)

**Suite:** Smoke_Test, Complete_Test  
**Requirement IDs:** SR-FUN-004, SR-FUN-007  
**Preconditions:** LLDP active; HIL LLDP generator connected with unique Chassis ID A  

**Steps:**
1. Configure HIL LLDP generator with Chassis ID = AA:BB:CC:DD:EE:01, TTL = 120 s.
2. Inject one LLDPDU from the HIL generator.
3. Read neighbor event telemetry or UDS DID exposing neighbor table.

**Expected Result:**
- Neighbor event ADDED fired with Chassis ID = AA:BB:CC:DD:EE:01.
- Neighbor table contains one entry with TTL = 120 s.

**Pass Criteria:** ADDED event observed; neighbor entry present with correct Chassis ID and TTL.  
**Fail Criteria:** No ADDED event; neighbor table empty.

---

### FTP-006 — Neighbor Table Update on Refresh (UPDATED Event)

**Suite:** Complete_Test  
**Requirement IDs:** SR-FUN-004, SR-FUN-007  
**Preconditions:** FTP-005 passed; neighbor A is in the table  

**Steps:**
1. Inject a second LLDPDU from HIL generator with same Chassis ID (refresh).
2. Read neighbor event telemetry.

**Expected Result:**
- Neighbor event UPDATED fired (not ADDED again).
- Only one entry in the table for Chassis ID A (no duplicate).

**Pass Criteria:** UPDATED event observed; table count unchanged.  
**Fail Criteria:** ADDED event fired again; or duplicate entry created.

---

### FTP-007 — Neighbor TTL Aging and Expiry (EXPIRED Event)

**Suite:** Complete_Test  
**Requirement IDs:** SR-FUN-005, SR-FUN-007  
**Preconditions:** Neighbor A present with TTL = 10 s (use HIL generator with TTL=10)  

**Steps:**
1. Inject LLDPDU from HIL generator with TTL = 10 s.
2. Stop HIL generator from sending further LLDPDUs.
3. Wait 15 seconds.
4. Read neighbor event telemetry.

**Expected Result:**
- Neighbor event EXPIRED fired within (10 s + one scheduling cycle).
- Neighbor table no longer contains Chassis ID A after expiry.

**Pass Criteria:** EXPIRED event observed; table entry removed within ≤11 s.  
**Fail Criteria:** Entry persists > 11 s after last LLDPDU from that neighbor.

---

### FTP-008 — Periodic TTL Decrement Without Interference

**Suite:** Complete_Test  
**Requirement IDs:** SR-FUN-005  
**Preconditions:** Two distinct neighbors injected (Chassis ID A, Chassis ID B), both with TTL=30 s  

**Steps:**
1. Inject one LLDPDU per neighbor.
2. After 20 s, refresh neighbor A (send LLDPDU again).
3. Wait 35 s more.
4. Observe events.

**Expected Result:**
- Neighbor B expires ~30 s after initial reception (before the 35 s wait completes).
- Neighbor A does NOT expire (refreshed at 20 s).

**Pass Criteria:** Only EXPIRED event for B; A remains active.  
**Fail Criteria:** A expires when it should not; or B does not expire.

---

### FTP-009 — Shutdown LLDPDU on LLDP_DeInit

**Suite:** Smoke_Test, Complete_Test  
**Requirement IDs:** SR-FUN-006  
**Preconditions:** LLDP active  

**Steps:**
1. Start Ethernet frame capture.
2. Call `LLDP_DeInit()`.
3. Inspect captured frames immediately after DeInit.

**Expected Result:**
- Exactly one LLDPDU transmitted with TTL field = 0.
- No further LLDPDUs transmitted after DeInit.

**Pass Criteria:** One LLDPDU with TTL=0 captured; no subsequent LLDPDU within 60 s.  
**Fail Criteria:** No shutdown LLDPDU; or TTL ≠ 0; or subsequent LLDPDUs observed.

---

### FTP-010 — LLDP_Init Return Value (Boundary)

**Suite:** Complete_Test  
**Requirement IDs:** SR-IF-001, FR-001  
**Preconditions:** ECU in test mode (debug DID or test harness to call Init directly)  

**Steps:**
1. Call `LLDP_Init(NULL)` — expect E_NOT_OK.
2. Call `LLDP_Init(&LLDP_DefaultConfig)` — expect E_OK.
3. Call `LLDP_Init(&LLDP_DefaultConfig)` again (re-init) — observe behavior.

**Expected Result:**
- NULL → E_NOT_OK returned; no EtherType registration on Ethernet driver.
- Valid config → E_OK; EtherType 0x88CC registered.
- Re-init — module re-enters Active state without issue.

**Pass Criteria:** Return values match expected; no crash on NULL.  
**Fail Criteria:** E_OK returned on NULL; crash; EtherType not registered on valid init.

---

### FTP-011 — No Dynamic Memory Allocation (Static Analysis)

**Suite:** Complete_Test  
**Requirement IDs:** SR-COM-002, CR-003  
**Preconditions:** Source files `LLDP.c`, `LLDP_cfg.c` available for analysis  

**Steps:**
1. Run a static analysis tool (e.g., PC-lint, PRQA QAC, or equivalent) on `APP/LLDP/LLDP.c` and `APP/LLDP/LLDP_cfg.c`.
2. Search for any calls to `malloc`, `calloc`, `realloc`, or `free`.

**Expected Result:**
- No dynamic memory calls detected.

**Pass Criteria:** Static analysis reports zero dynamic memory allocation calls.  
**Fail Criteria:** Any dynamic memory call found in LLDP module files.

---

### FTP-012 — Full Neighbor Table: Overflow Discard

**Suite:** Complete_Test  
**Requirement IDs:** FR-007  
**Preconditions:** LLDP_CFG_MAX_NEIGHBORS = 8  

**Steps:**
1. Inject 8 LLDPDUs with unique Chassis IDs (fill the table).
2. Observe that 8 ADDED events are fired.
3. Inject a 9th LLDPDU with a new unique Chassis ID.
4. Observe events and existing table.

**Expected Result:**
- 8 ADDED events for the first 8 neighbors.
- No event fired for the 9th neighbor.
- Existing 8 table entries unchanged.

**Pass Criteria:** No ADDED event for 9th; table still holds 8 valid entries.  
**Fail Criteria:** ADDED for 9th; existing entry overwritten; crash.

---

## Section 6: Coverage Summary

| Requirement Category | Total Requirements | Test Cases Covering | Coverage % |
|---|---|---|---|
| System Functional (SR-FUN) | 7 | FTP-001 to FTP-009 | 100% |
| Common System (SR-COM) | 3 | FTP-001, FTP-011, FTP-003 | 100% |
| Interface (SR-IF) | 3 | FTP-010 | 100% |
| Software Functional (FR) | 8 | FTP-001 to FTP-012 | 100% |

---

## Section 7: Risks and Mitigations

| # | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R-001 | Ethernet driver API names differ from assumed (OQ-001) | Medium | Build failure | Confirm with Ethernet driver owner before HIL run |
| R-002 | HIL LLDP traffic injector unavailable | Low | FTP-005 to FTP-009 blocked | Use software loopback or adjacent LLDP-capable node |
| R-003 | Protocol analyzer lacks IEEE 802.1AB decode support | Low | Test visibility reduced | Use Wireshark with LLDP dissector |
| R-004 | `LLDP_CFG_MAX_NEIGHBORS` may differ per variant | Medium | FTP-012 table count wrong | Parameterize test to read config value dynamically |

---

## Section 8: Execution Schedule and Recommended Order

| Priority | Test Case | Suite | Estimated Duration |
|---|---|---|---|
| 1 | FTP-001 | Smoke_Test | 5 min |
| 2 | FTP-010 | Smoke_Test | 2 min |
| 3 | FTP-003 | Smoke_Test | 2 min |
| 4 | FTP-004 | Smoke_Test | 2 min |
| 5 | FTP-009 | Smoke_Test | 3 min |
| 6 | FTP-002 | Complete_Test | 10 min |
| 7 | FTP-005 | Complete_Test | 3 min |
| 8 | FTP-006 | Complete_Test | 3 min |
| 9 | FTP-007 | Complete_Test | 15 min |
| 10 | FTP-008 | Complete_Test | 10 min |
| 11 | FTP-011 | Complete_Test | 30 min (static analysis) |
| 12 | FTP-012 | Complete_Test | 5 min |

---

## Section 9: Entry and Exit Criteria

### Entry Criteria
- LLDP module compiled and flashed to ECU under test.
- Ethernet port link up and confirmed functional.
- Protocol analyzer configured and capturing on port under test.
- HIL LLDP traffic injector configured with test Chassis IDs.

### Exit Criteria
- All Smoke_Test cases passed.
- All Complete_Test cases executed with documented results.
- Zero open Critical or Major failures against sorted requirement items.
- Open risks (R-001 through R-004) resolved or accepted with justification.

---

## Section 10: Open Items and Input Gaps

| # | Item | Type | Impact |
|---|---|---|---|
| OI-001 | Ethernet driver API names (`EthDrv_Transmit`, `EthDrv_RegisterRxCallback`) unconfirmed (OQ-001 from SwReq) | Open Question | FTP-001 and FTP-009 cannot run until confirmed |
| OI-002 | HIL LLDP traffic injector tool selection not finalized | Open Question | FTP-005 through FTP-008 require this tool |
| OI-003 | `LLDP_CFG_MAX_NEIGHBORS` may vary by ECU variant | Assumption | FTP-012 parametrized to `LLDP_CFG_MAX_NEIGHBORS` constant |
| OI-004 | Optional TLVs (System Name, Capabilities) out of scope for this test plan iteration | Assumption | No test cases cover optional TLVs |
