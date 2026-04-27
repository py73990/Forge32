# Software Requirements Example Template (ISO 29148 Aligned)

This is the baseline output structure for the software requirement generation agent.

Document Title: <Product or Module> - Software Requirements Specification
Version: <Version>
Date: <YYYY-MM-DD>
State: Draft


## Table of Contents

| Section | Description |
|---|---|
| [Revision Table](#revision-table) | Document change history |
| [1. System of Interest](#1-system-of-interest) | System overview and context |
| [1.1 Introduction](#11-introduction) | Purpose, scope, and system overview |
| [1.1.1 Purpose](#111-purpose) | Purpose of the system |
| [1.1.2 Scope](#112-scope) | System scope and boundaries |
| [1.1.3 Product Overview](#113-product-overview) | Product perspective, functions, users, and limitations |
| [1.1.3.1 Product Perspective](#1131-product-perspective) | Product context, interfaces, and constraints |
| [1.1.3.2 Product Functions](#1132-product-functions) | High-level product functions |
| [1.1.3.3 User Characteristics](#1133-user-characteristics) | User profiles and operational context |
| [1.1.3.4 Limitations](#1134-limitations) | Governing limitations and constraints |
| [1.1.4 Use Cases](#114-use-cases) | Representative software use cases |
| [1.2 References](#12-references) | Referenced documents and standards |
| [1.3 Requirements](#13-requirements) | System requirements |
| [1.3.1 Common Requirements](#131-common-requirements) | General system-wide requirements |
| [1.3.2 Functional Requirements](#132-functional-requirements) | Functional behavior requirements |
| [1.3.2.1 Functional Requirement](#1321-functional-requirement) | Functional requirement entry template |
| [1.3.3 Interface Requirements](#133-interface-requirements) | Interface-level requirements |
| [1.3.3.1 Function Interface Requirement](#1331-function-interface-requirement) | Interface requirement entry template |
| [1.3.3.2 Interface Prototypes Draft](#1332-interface-prototypes-draft) | Draft API/interface prototypes |
| [1.3.3.2.1 Public Interface Prototypes](#13321-public-interface-prototypes) | Public API prototype list |
| [1.3.3.2.2 Prototype Mapping and Ownership](#13322-prototype-mapping-and-ownership) | Prototype ownership and traceability |
| [1.3.4 Performance Requirements](#134-performance-requirements) | Timing and scheduling expectations |
| [1.3.4.1 Scheduling and Periodicity](#1341-scheduling-and-periodicity) | Periodic scheduling requirements |
| [1.3.4.2 Response, Timeout, and Jitter Expectations](#1342-response-timeout-and-jitter-expectations) | Response and timing tolerances |
| [1.3.5 User Allowed Configurations](#135-user-allowed-configurations) | User-configurable parameters and file separation |
| [1.3.5.1 Configuration Parameters](#1351-configuration-parameters) | Allowed parameter values and defaults |
| [1.3.5.2 Configuration File Separation](#1352-configuration-file-separation) | Configuration ownership and placement |
| [1.4 Design Decisions](#14-design-decisions) | Architecture and design rationale |
| [1.4.1 Architecture Decisions](#141-architecture-decisions) | Architectural decision records |
| [1.4.2 Interface and Data Decisions](#142-interface-and-data-decisions) | Interface and data model rationale |
| [1.4.3 Error Handling and Diagnostics Decisions](#143-error-handling-and-diagnostics-decisions) | Error and diagnostics strategy decisions |
| [1.5 Software Implementation and Expectations](#15-software-implementation-and-expectations) | Implementation intent and runtime expectations |
| [1.5.1 Implementation Intent](#151-implementation-intent) | Module responsibilities and execution model |
| [1.5.2 Runtime and Quality Expectations](#152-runtime-and-quality-expectations) | Performance, resources, and robustness expectations |
| [1.5.3 Testability Expectations](#153-testability-expectations) | Observability and controllability needs |
| [1.6 Reference Usage Matrix](#16-reference-usage-matrix) | Traceability of references to requirements |
| [1.7 Verification](#17-verification) | Verification traceability table |
| [1.8 Appendices](#18-appendices) | Supporting assumptions and glossary |
| [1.8.1 Assumptions and Dependencies](#181-assumptions-and-dependencies) | Assumptions and dependencies |
| [1.8.2 Definitions, Acronyms, and Abbreviations](#182-definitions-acronyms-and-abbreviations) | Definitions and glossary |

---

## Revision Table

| Version | Date | Author | Description of Change |
|---|---|---|---|
| 0.1 | <YYYY-MM-DD> | <Author> | Initial Draft |
| <Version> | <YYYY-MM-DD> | <Author> | <Description> |

## 1. System of Interest

### 1.1 Introduction

#### 1.1.1 Purpose
<Describe purpose of the software>

#### 1.1.2 Scope
<Describe scope, boundaries, and expected functionality>

#### 1.1.3 Product Overview

##### 1.1.3.1 Product Perspective
<Describe system context, interfaces, and constraints>

##### 1.1.3.2 Product Functions
- <Function 1>
- <Function 2>

##### 1.1.3.3 User Characteristics
<Describe users and operational context>

##### 1.1.3.4 Limitations
<List limitations and governing constraints>

#### 1.1.4 Use Cases

| Use Case ID | Use Case Name | Primary Actor | Brief Description |
|---|---|---|---|
| UC-001 | <Name> | <Actor> | <Description> |

## 1.2 References

| Document / Reference | Version |
|---|---|
| ISO 29148 | V2 |
| <Reference> | <Version> |

## 1.3 Requirements

### 1.3.1 Common Requirements

- ID: CR-001
- Statement: <System> shall <action> when <condition>.
- Rationale: <Reason>
- Requirement Type: <Functional/Non-Functional>
- Safety Type: <None/QM/ASIL>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable criteria>
- State: Draft

### 1.3.2 Functional Requirements

#### 1.3.2.1 Functional Requirement

- ID: FR-001
- Statement: <System> shall <action> when <condition>.
- Rationale: <Reason>
- Requirement Type: Functional
- Safety Type: <Type>
- Verification Method: <Method>
- Acceptance Criteria: <Criteria>
- State: Draft

### 1.3.3 Interface Requirements
<Define the software-level interfaces: how the software-level componenets connects to and communicates with external components, and how software components are interconnected within the system boundary. Each interface requirement should specify the interface type, protocol, data exchanged, and the systems or subsystems involved.>

```mermaid
flowchart LR
	subgraph Inputs["Inputs"]
		In1["Input Parameter 1"]
		In2["Input Parameter 2"]
	end

	Module["Target Module / API"]

	subgraph Outputs["Outputs"]
		Out1["Output Parameter 1"]
		Ret["Return Value / Status"]
	end

	In1 -->|"input"| Module
	In2 -->|"input"| Module
	Module -->|"output"| Out1
	Module -->|"status"| Ret
```
#### 1.3.3.1 Function Interface Requirement

- ID: IF-001
- Brief: <Interface purpose>
- Input Parameters: <Inputs>
- Output Parameters: <Outputs>
- Return Value: <Status>
- Preconditions: <Condition>
- Postconditions: <Condition>
- Verification Method: <Method>
- Acceptance Criteria: <Criteria>
- State: Draft

#### 1.3.3.2 Interface Prototypes Draft

##### 1.3.3.2.1 Public Interface Prototypes
```c
/* Example */
Std_ReturnType Module_Init(const Module_ConfigType* config);
Std_ReturnType Module_MainFunction(void);
Std_ReturnType Module_GetStatus(Module_StatusType* status);
```

##### 1.3.3.2.2 Prototype Mapping and Ownership
| Prototype | Header File | Source File | Influenced Requirement IDs | Notes |
|---|---|---|---|---|
| <API signature> | <Module.h> | <Module.c> | <FR-xxx, IF-xxx> | <Design notes> |

### 1.3.4 Performance Requirements

#### 1.3.4.1 Scheduling and Periodicity
| Item | Requirement ID | Expected Value | Unit | Notes |
|---|---|---|---|---|
| Main function periodicity | <FR-xxx> | <value/TBD> | ms | <Assumption/constraint> |

#### 1.3.4.2 Response, Timeout, and Jitter Expectations
| Timing Aspect | Requirement ID | Target | Unit | Acceptance Criteria |
|---|---|---|---|---|
| Response time | <FR-xxx> | <value/TBD> | ms | <criteria> |
| Timeout behavior | <FR-xxx> | <value/TBD> | ms | <criteria> |
| Jitter tolerance | <FR-xxx> | <value/TBD> | ms/% | <criteria> |

### 1.3.5 User Allowed Configurations

#### 1.3.5.1 Configuration Parameters
| Parameter | Type | Allowed Values / Range | Default | Runtime Change Allowed | Influenced Requirement IDs |
|---|---|---|---|---|---|
| <ParamName> | <type> | <range/enum> | <default> | <Yes/No> | <FR-xxx> |

#### 1.3.5.2 Configuration File Separation
- Configuration declarations shall be placed in `<Module>_cfg.h`.
- Configuration definitions/defaults shall be placed in `<Module>_cfg.c`.
- Core behavior and algorithm logic shall remain in `<Module>.c` / `<Module>.h`.

## 1.4 Design Decisions

### 1.4.1 Architecture Decisions
- Decision ID: DD-001
- Decision: <Architecture or decomposition decision>
- Rationale: <Why this choice was made>
- Influenced Requirement IDs: <FR-xxx, IF-xxx>

### 1.4.2 Interface and Data Decisions
- Decision ID: DD-002
- Decision: <API/interface/data-model decision>
- Rationale: <Why this interface contract was chosen>
- Influenced Requirement IDs: <FR-xxx, IF-xxx>

### 1.4.3 Error Handling and Diagnostics Decisions
- Decision ID: DD-003
- Decision: <Status/error/fault-handling approach>
- Rationale: <Why this strategy was chosen>
- Influenced Requirement IDs: <FR-xxx>

## 1.5 Software Implementation and Expectations

### 1.5.1 Implementation Intent
- Module Responsibilities: <What the software module must do>
- Execution Model: <Periodic / event-driven / callable API expectations>
- Boundary Conditions: <Input limits and out-of-scope behavior>

### 1.5.2 Runtime and Quality Expectations
- Performance Expectations: <Latency/periodicity/throughput expectations>
- Resource Expectations: <Memory/CPU constraints when known>
- Robustness Expectations: <Expected behavior on faults and invalid inputs>

### 1.5.3 Testability Expectations
- Observability: <Required states/outputs for verification>
- Controllability: <How tests stimulate behavior>
- Verification Readiness: <What artifacts/tests are expected>

## 1.6 Reference Usage Matrix

| Reference Title | Reference Path / Identifier | Influenced Requirement IDs | Influence Summary |
|---|---|---|---|
| <Reference name> | <Path/ID> | <FR-xxx, IF-xxx or None> | <How this reference influenced generated requirements; if None, explain why> |

## 1.7 Verification

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| FR-001 | Test | <Test case ID> |

## 1.8 Appendices

### 1.8.1 Assumptions and Dependencies
- <Assumption>
- <Dependency>

### 1.8.2 Definitions, Acronyms, and Abbreviations
- <Term>: <Definition>
