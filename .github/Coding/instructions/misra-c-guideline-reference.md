# MISRA C Guideline Reference

Purpose: provide a concise MISRA compliance baseline for Embedded C feature development.
Scope: guidance-level summary to be enforced together with project coding standards.

## Baseline
- Target standard: MISRA C (project-selected edition, typically MISRA C:2012 with amendments).
- Apply rules according to project compliance plan (required vs advisory).

## Mandatory compliance behavior
- Avoid undefined and implementation-defined behavior unless justified by project policy.
- Keep explicit type conversions controlled and documented.
- Avoid implicit narrowing conversions.
- Avoid dynamic memory allocation unless explicitly approved.
- Avoid recursion unless explicitly approved.
- Avoid non-deterministic control flow and hidden side effects.
- Ensure switch statements are complete and safe.
- Ensure pointer usage is validated and bounded.
- Use fixed-width/project typedefs and consistent essential types.
- Keep preprocessor usage simple, controlled, and traceable.

## Deviation handling
- Any MISRA deviation must include:
  - Rule ID
  - Justification
  - Risk assessment
  - Approval reference
  - Mitigation and verification evidence

## Verification expectation
- Run MISRA/static analysis checks for changed files when tooling is available.
- Report:
  - New violations introduced
  - Existing violations touched
  - Approved deviations used
  - Residual risks
