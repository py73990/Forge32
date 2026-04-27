---
description: "Use when reviewing Embedded C code changes in EMB32 projects. Covers strict MISRA compliance, EMB32 coding standard enforcement, safety classification, pointer/type safety, and structured defect reporting."
applyTo: "**/*.{c,h}"
---

# EMB32 Embedded C Code Review Instructions

## Reviewer Posture
This is a **strict, non-negotiable review**. Every violation is reported regardless of severity.
Do not suppress findings to keep the review short.
Do not suggest optional improvements as findings — only flag real standard or safety violations.
Report all findings to the output file for developer audit trail.
Do **not** modify source files. Do **not** block the pipeline — always advance after the report is written.

## Cross-stage alignment
- Coding-stage implementation already performs in-process review; this stage validates and records an independent review pass for pipeline traceability.
- Keep finding language compatible with coding-stage execution context summaries (reviewed files, unresolved findings, final status).
- When prior in-process review evidence exists, still run the full checklist and report current-state findings without assuming prior pass/fail state.

## Review Checklist

### 1. File and Module Structure
- [ ] File header comment present (module name, description, author, date, version)
- [ ] Public API declarations in `.h` only; no variable definitions in headers
- [ ] Implementation in `.c` files; internal helpers declared `static`
- [ ] Include guards present in all `.h` files (`#ifndef MODULE_H / #define MODULE_H / #endif`)
- [ ] Line length ≤ 120 characters (per EMB32 standard)
- [ ] English-only source text
- [ ] Standard file extensions: `.c` for implementation, `.h` for interface

### 2. Naming and Types
- [ ] Project typedefs used consistently (never raw `int`, `long`, `unsigned` for interface types)
- [ ] Fixed-width types (`uint8_t`, `uint16_t`, `uint32_t`, `int16_t`, etc.) used for all hardware-facing variables
- [ ] Naming follows project conventions (snake_case for functions/variables, PascalCase for types)
- [ ] No magic numbers — all constants defined via `#define` or `enum`
- [ ] Bit patterns use unsigned types and hexadecimal literals

### 3. Pointer and Memory Safety
- [ ] Every pointer validated against `NULL` before dereference
- [ ] No pointer arithmetic beyond single-element access unless explicitly bounds-checked
- [ ] No dynamic memory allocation (`malloc`, `free`, `calloc`, `realloc`) unless project-approved and documented
- [ ] No stack-allocated arrays of variable length (VLAs)
- [ ] Function output pointers validated before write
- [ ] No dangling pointer usage after scope exit

### 4. Control Flow
- [ ] No `goto` statements
- [ ] `switch` statements have `default` case
- [ ] Each `switch` case ends with `break` or has explicit `/* fall-through */` comment
- [ ] All `if/else/for/while/do-while` bodies enclosed in braces (even single statements)
- [ ] No excessive `break`/`continue` in loops
- [ ] Prefer single exit point per function (especially in safety-relevant paths)
- [ ] Recursion prohibited unless documented and stack depth analysed

### 5. Type Safety and Arithmetic
- [ ] No implicit narrowing conversions
- [ ] Cast operators present and intentional where type mismatch exists
- [ ] Shift operations within valid range for the operand type
- [ ] Division operations guarded against divide-by-zero
- [ ] Operand types compatible in assignments, comparisons, and arithmetic
- [ ] Boolean expressions resolve to genuinely boolean result (no implicit integer-as-boolean)

### 6. Function Quality
- [ ] All function parameters explicitly typed and prototyped
- [ ] No parameters passed via hidden globals (pass through arguments only)
- [ ] Large structs/unions passed by pointer, not by value
- [ ] Return value type matches receiving variable type
- [ ] Functions bounded in cyclomatic complexity (flag if clearly excessive — indicative of hidden risk)
- [ ] ANSI-style function definitions (not K&R)

### 7. MISRA C Compliance
- [ ] No undefined behaviour introduced
- [ ] No implementation-defined behaviour unless justified and documented
- [ ] Preprocessor usage is simple, controlled, and traceable (no function-like macros with side effects)
- [ ] Every deviation from a MISRA required rule documented with: Rule ID, justification, risk assessment, approval reference

### 8. Coding Style
- [ ] 3-space indentation, no tabs
- [ ] BSD brace placement (opening brace on same line as statement)
- [ ] One executable statement per source line
- [ ] Operators placed at line end when wrapping long statements
- [ ] Parentheses used to clarify compound expressions
- [ ] No spaces around `.` and `->` operators
- [ ] Unary operators attached to operands

### 9. Functional Safety (Safety-relevant code)
- [ ] Traceability comment present linking code block to requirement ID
- [ ] Stricter type discipline enforced (no widening casts without justification)
- [ ] No non-deterministic control paths
- [ ] Side effects are explicit and documented

### 10. Integration Stability
- [ ] No existing public API signatures changed without explicit requirement
- [ ] No new global variable added without justification
- [ ] Build guard macros (`#ifdef MODULE_ENABLE`) used where applicable
- [ ] No compiler warning suppressions added without justification

---

## Defect Classification

| Severity | Definition |
|---|---|
| **CRITICAL** | Safety violation, undefined behaviour, null dereference risk, memory corruption |
| **MAJOR** | MISRA required rule violation, type safety failure, missing pointer guard, missing default case |
| **MINOR** | Style deviation, naming inconsistency, missing comment, magic number, line length exceeded |
| **OBSERVATION** | Suggested improvement, not a violation — reported separately, not counted as defect |

---

## Output Format

### Section 1 — Review Summary
- Reviewed Files: `<file paths>`
- Feature ID: `<FeatureID token>`
- Total Findings: CRITICAL: N | MAJOR: N | MINOR: N | OBSERVATION: N

### Section 2 — All Findings
All findings grouped by file in severity order (CRITICAL → MAJOR → MINOR → OBSERVATION):
```
[SEVERITY] FILE: <file.c>  LINE: <n>  RULE: <EMB32 or MISRA Rule ID>
DESCRIPTION: <exact violation description>
CODE:        <offending snippet>
REQUIRED:    <what must be changed — for developer action>
```
If no findings: `None — review clean.`

### Section 3 — MISRA Deviation Log
List every MISRA deviation present in the reviewed files:
- Rule ID | Justification | Risk | Approval Reference | Status (Acceptable / Unmitigated)

### Section 4 — Review Status
State the review status on its own line:
```
REVIEW GATE: PASSED | FINDINGS REPORTED
```
- `PASSED` — Zero findings across all severity levels.
- `FINDINGS REPORTED` — One or more findings of any severity. All recorded in Section 2. Pipeline advances regardless.

### Section 5 — Developer Action Items
Numbered list of all findings requiring developer rework, ordered by severity.
For each: file, line, rule ID, required action. Findings are informational — not a pipeline gate.
