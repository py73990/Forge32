# EMB32 Copilot Instructions Reference

Source: imported from open copilot instructions used by the team.
Purpose: coding standard baseline for Embedded C feature development.

## Format and Structure
- Use a common header file for standard definitions and shared declarations.
- Keep global declarations and prototypes in header files; do not place variable definitions in headers.
- Use file header and function header comment blocks.
- One executable statement per source line.
- Use .h for interface files and .c for implementation files.
- Use English in source files.
- Use parentheses in complex expressions.
- Avoid spaces around . and -> operators.
- Keep unary operators attached to operands.
- Limit line length to 120 characters.

## Types and API Rules
- Prototype all functions and explicitly type parameters.
- Use ANSI style function definitions.
- Match actual and formal parameter types.
- Pass values through arguments, avoid hidden global coupling.
- Prefer pointers instead of large struct/union pass-by-value.
- Explicitly define and initialize variables with rationale where required.
- Prefer project typedefs over native C numeric types.
- Match return value type with receiving type; cast intentionally when needed.
- Use compatible operand types in assignments/comparisons/arithmetic.
- Use unsigned types for bit patterns.
- Prefer hexadecimal bit constants for bit patterns.
- Do not dereference null or uninitialized pointers.
- Ensure shift operations are in valid ranges.

## Flow Control
- Avoid goto.
- Avoid excessive break/continue in loops.
- Include default in every switch.
- Use break or explicit fall-through comments in switch cases.
- Use parentheses to clarify compound expressions.
- Prefer single exit point per function where safety policy requires.

## Style
- Use 3 spaces per indentation level; avoid tabs.
- Use BSD left-aligned brace placement.
- Use braces for each if/else/loop body, even for single statements.
- When wrapping long statements, place operators at line end.

## Functional Safety Awareness
- Enforce stricter control-flow and type-discipline in safety-relevant code.
- Minimize type casting in higher safety levels.
- Preserve traceability between requirement, design intent, and code behavior.
