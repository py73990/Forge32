# EMB32 Embedded C Code Review Report

**FeatureID:** LLDP_IEEE802_1AB  
**Review Date:** 2026-04-15  
**Reviewer Agent:** embedded-c-code-reviewer  
**Safety Classification:** QM  

---

## Files Reviewed

| # | File Path | Lines (approx.) |
|---|---|---|
| 1 | APP/LLDP/LLDP_cfg.h | 70 |
| 2 | APP/LLDP/LLDP_cfg.c | 60 |
| 3 | APP/LLDP/LLDP.h | 100 |
| 4 | APP/LLDP/LLDP.c | ~440 |

---

## Review Gate Decision

| Gate | Status |
|---|---|
| Coding Gate | Passed — source edits present in .c/.h files |
| Code Review Gate | Findings Reported — see detail below; pipeline advances to Stage 6 |

---

## Findings Summary

| # | Severity | File | Area | Rule / Standard |
|---|---|---|---|---|
| F-001 | MAJOR | LLDP.c | Naming and Types | EMB32 Coding Standard §Types |
| F-002 | MAJOR | LLDP.c | Control Flow | MISRA C Rule 15.5 |
| F-003 | MINOR | LLDP.c | Coding Style | EMB32 Coding Standard §Style |
| F-004 | MINOR | LLDP_cfg.c | File and Module Structure | EMB32 §Structure |
| F-005 | OBSERVATION | LLDP.h | Function Quality | EMB32 §API Rules |
| F-006 | OBSERVATION | LLDP.c | Integration Stability | EMB32 §Integration |

---

## Detailed Findings

---

### F-001 — MAJOR

**File:** `APP/LLDP/LLDP.c`  
**Location:** `ParseLldpdu()` — TTL tick calculation (~line 310)  
**Rule:** EMB32 Coding Standard — use project typedefs; no native unsigned/int for computed intermediate values  
**Description:**  
The intermediate variable `ttlTicks` is declared inside `ParseLldpdu()` using native `uint32_t` but is declared inline mid-function (after the `if/else` block for explicit TTL=0 removal) without being declared at the top of the function scope. MISRA C:2012 Rule 8.1 and the EMB32 standard require all variables to be declared at the start of a scope block.

```c
/* Current (non-compliant): variable declared mid-function */
uint32_t ttlTicks = ((uint32_t)neighbor.Ttl_u16 * LLDP_MS_PER_SECOND)
                   / (uint32_t)LLDP_CFG_MAIN_FUNC_PERIOD_MS;
```

**Required Action:** Move `ttlTicks` declaration to the top of `ParseLldpdu()` alongside other local variable declarations. Assign the value at the point of use.

---

### F-002 — MAJOR

**File:** `APP/LLDP/LLDP.c`  
**Location:** `ParseLldpdu()` — inner compound literal `uint8_t portIdLen` declared inside `BuildLldpdu()` nested block  
**Rule:** MISRA C:2012 Rule 8.1 — implicit declaration of block-scoped variables; variables shall be declared before use  
**Description:**  
In `BuildLldpdu()`, the Port ID TLV block uses `uint8_t portPayloadLen` declared inside a compound statement block `{...}`. While syntactically valid in C99, the EMB32 standard and MISRA C:2012 require declarations at the start of scope blocks only, not inside sub-blocks of a function.

```c
/* Current (partly non-compliant block-scoped declaration): */
{
   uint8_t portPayloadLen = 1U + portIdLen;
   ...
}
```

**Required Action:** Declare `chassisPayloadLen` and `portPayloadLen` at the top of `BuildLldpdu()` alongside other local declarations.

---

### F-003 — MINOR

**File:** `APP/LLDP/LLDP.c`  
**Location:** `ParseLldpdu()` — zero-initialization loop (~lines 250–259)  
**Rule:** EMB32Coding Standard — prefer `(void)` memset or element-wise initialization; avoid index loops for trivial zero-init  
**Description:**  
Two manual loops initialise `neighbor.ChassisId_au8` and `neighbor.PortId_au8` to zero. This is functionally correct but verbose. A direct struct initializer `LLDP_NeighborInfoType neighbor = {0};` would be more concise and less error-prone while still being MISRA-compliant.

```c
/* Current: verbose loop */
for (k = 0U; k < LLDP_CFG_CHASSIS_ID_MAX_LEN; k++) { neighbor.ChassisId_au8[k] = 0U; }
```

**Required Action:** Replace loop-based zero-initialization with `LLDP_NeighborInfoType neighbor = {0};` at the point of declaration (as a complete zero-initializer). Note: `k` loop variable declaration can then be removed.

---

### F-004 — MINOR

**File:** `APP/LLDP/LLDP_cfg.c`  
**Location:** `LLDP_DefaultConfig` initializer — `PortId_au8` field  
**Rule:** EMB32 Coding Standard — no magic string literals in configuration objects without a comment rationale  
**Description:**  
The port ID value `{'E', 't', 'h', '0', '\0'}` is a character-literal array. This is functional but the rationale (interface name of the Ethernet port) should be documented with a comment or `#define` for maintainability. The current configuration comment only partially clarifies this.

**Required Action:** Add inline comment or define a named constant `LLDP_CFG_PORT_ID_STRING` in `LLDP_cfg.h` so the string value has a single point of definition. Minor priority — does not affect runtime behavior.

---

### F-005 — OBSERVATION

**File:** `APP/LLDP/LLDP.h`  
**Location:** `LLDP_NeighborEventCbType` typedef  
**Rule:** EMB32 §API Rules — typedef function pointers should carry a `_t` suffix for clarity  
**Description:**  
`LLDP_NeighborEventCbType` uses a `Type` suffix which is used for struct typedefs. The project convention for function pointer typedefs in similar modules uses a `_Fn_t` or `_Cb_t` suffix pattern. This is a naming consistency observation only.

**Required Action:** Confirm team convention for callback typedef naming. If a different suffix is required by the project, rename consistently in `.h` and `.c`. No behavioral impact.

---

### F-006 — OBSERVATION

**File:** `APP/LLDP/LLDP.c`  
**Location:** `LLDP_Init()` — `EthDrv_RegisterRxCallback` call  
**Rule:** EMB32 §Integration Stability — ETH driver API names not yet confirmed  
**Description:**  
`EthDrv_RegisterRxCallback()` and `EthDrv_Transmit()` are assumed platform APIs. If these names differ from the actual Ethernet driver integration layer in the project, a build error will occur. This is flagged as a residual integration risk documented as OQ-001 in the software requirements.

**Required Action:** Confirm API names with the Ethernet driver owner before integration build. No code change required unless names differ.

---

## Checklist Compliance Summary

| Section | Status |
|---|---|
| 1. File and Module Structure | PASS — headers present, include guards in LLDP.h and LLDP_cfg.h, English-only, line length compliant |
| 2. Naming and Types | PASS with F-001 — fixed-width types used; mid-function variable declaration to be corrected |
| 3. Pointer and Memory Safety | PASS — all pointer inputs validated against NULL; no dynamic memory allocation |
| 4. Control Flow | PASS with F-002 — no goto, switch unused (not applicable), all if/else bodies braced |
| 5. Type Safety and Arithmetic | PASS — explicit casts present; shift operations use uint16_t; division guarded by non-zero denominator assumption (OQ-002 noted) |
| 6. Function Quality | PASS — functions prototyped, single-responsibility, ANSI style |
| 7. MISRA C Compliance | PASS with F-001, F-002 — declaration scope violations noted; no undefined behavior introduced |
| 8. Coding Style | PASS with F-003 — 3-space indentation used; BSD brace placement; operators at line end on wraps |
| 9. Functional Safety | N/A — QM classification; traceability comments (Req: tags) present |
| 10. Integration Stability | PASS with F-006 — existing APIs not changed; Ethernet driver API names TBC |

---

## Required Pre-Integration Actions

| Priority | Finding | Action |
|---|---|---|
| HIGH | F-001 | Move `ttlTicks` declaration to top of `ParseLldpdu()` |
| HIGH | F-002 | Move `chassisPayloadLen`, `portPayloadLen` to top of `BuildLldpdu()` |
| MEDIUM | F-003 | Use struct zero-initializer for `neighbor` in `ParseLldpdu()` |
| LOW | F-004 | Add named constant for Port ID string in `LLDP_cfg.h` |
| INFO | F-005 | Confirm callback typedef naming convention |
| INFO | F-006 | Confirm `EthDrv_RegisterRxCallback` / `EthDrv_Transmit` API names |

---

**REVIEW COMPLETE PLEASE REFER OUTPUT FILE — pipeline advances to Stage 6**
