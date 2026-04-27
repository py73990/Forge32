---
name: embedded-c-unit-testing
description: "Use when generating or updating embedded C unit tests with GoogleTest and FFF, including fixture design, mock/stub setup, direct cpp generation, and safety-oriented coverage from test plans."
---

# Embedded C Unit Testing Skill

## Intent
Execute a repeatable CreateUnitTest workflow for automotive ECU embedded C unit testing using repository-native patterns.

## Input expectation
Read user input from:
.github/UserInputs/<FeatureFolder>/embedded-c-unit-testing-input.json

## Capability focus
- Unit test suite generation for embedded C modules
- FFF mock/fake generation for dependencies
- Fixture setup and teardown design
- Requirement and test-plan driven test case implementation
- Coverage-aware test design for safety review contexts

## Workflow
1. Parse the UT input form and determine mode:
   - Edit existing test file
   - Create UT from scratch

2. Identify target module and dependencies:
   - APIs under test
   - external calls requiring fakes
   - required UT wrappers or test hooks

3. Analyze the UUT:
   - Function signatures and return types
   - Input/output ranges and boundary conditions
   - Error and NULL handling paths
   - State behavior and transition logic

4. For "from scratch" mode, generate cpp file directly:
   - Create UnitTest/Tests/<ModuleName>_UT/<ModuleName>_UT.cpp
   - Include GTest headers, FFF globals (DEFINE_FFF_GLOBALS), test constants, and UUT inclusion
   - Create fixture class with SetUp/TearDown
   - Populate with test cases implementing Arrange-Act-Assert

5. For edit mode, update existing file:
   - Preserve existing fixture and test style
   - Add new test cases only
   - Maintain consistency with existing fakes

6. Prepare support files as needed:
   - <ModuleName>STUBS.h for fake declarations and test constants
   - <ModuleName>STUBS.c only when stub logic is required beyond FFF

7. Implement or update mocks/fakes:
- Add DEFINE_FFF_GLOBALS and FAKE_* macros as needed
- Reset fakes and state between tests
- Add typedefs for complex fake signatures when required

8. Add/modify tests using Arrange-Act-Assert:
- nominal behavior
- boundary or invalid input behavior
- fault or recovery behavior
- verify call counts and fake arguments for critical interactions

9. Validate test quality:
- deterministic assertions
- call_count and arg history checks for critical interactions
- no hidden dependency between test cases
- no magic numbers in assertions
- clear test names in TC_<Module>_<NNN>_<Scenario> form

10. Coverage and completeness check:
- Ensure all targeted decision paths are exercised
- Ensure error paths are explicitly validated
- Capture statement/branch (and MC/DC when applicable) expectation

11. Summarize results:
- file generated or edited (path and location)
- test cases added/updated with IDs
- behaviors covered
- assumptions and gaps

## Output contract
Return:
1. Interpreted scope and chosen mode (edit existing or from scratch)
2. Generated or edited file path and location
3. Test implementation summary (test cases, Arrange-Act-Assert flow)
4. Dependency mock/fake summary
5. Test case matrix (ID, scenario, type, expected coverage)
6. Verification/run notes and build command
7. Expected coverage statement
8. Known assumptions and residual risks
