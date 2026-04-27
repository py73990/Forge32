# System Requirements Example Template (ISO 29148 Aligned)

This is the baseline structure for system requirement generation output.

Document Title: <System Name> - System Requirements Specification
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
| [1.1.3 System Overview](#113-system-overview) | System perspective, functions, and constraints |
| [1.1.3.1 System Perspective](#1131-system-perspective) | Context and external entities |
| [1.1.3.2 System Functions](#1132-system-functions) | High-level system functions |
| [1.1.3.3 User/Operational Characteristics](#1133-useroperational-characteristics) | User profiles and environment |
| [1.1.3.4 Constraints and Limitations](#1134-constraints-and-limitations) | Regulatory and environmental constraints |
| [1.1.3.5 System-Level Diagram](#1135-system-level-diagram) | System context diagram |
| [1.1.3.6 ConOps Diagram](#1136-conops-diagram) | Concept of operations sequence diagram |
| [1.1.3.7 System Boundaries](#1137-system-boundaries) | Inside/outside boundary definition |
| [1.1.3.8 System Level Use Cases](#1138-system-level-use-cases) | High-level actor-system interactions |
| [1.2 References](#12-references) | Referenced documents and standards |
| [1.3 Requirements](#13-requirements) | System requirements |
| [1.3.1 Common System Requirements](#131-common-system-requirements) | General system-wide requirements |
| [1.3.2 System Functional Requirements](#132-system-functional-requirements) | Functional behavior requirements |
| [1.3.3 Interface Requirements](#133-interface-requirements) | Interface-level requirements |
| [1.3.3.1 External System Interfaces](#1331-external-system-interfaces) | Interfaces to external systems and actors |
| [1.3.3.2 Subsystem Interfaces](#1332-subsystem-interfaces) | Connections between internal subsystems |
| [1.3.4 Performance Requirements](#134-performance-requirements) | Performance and timing requirements |
| [1.3.5 Diagnostic Requirements](#135-diagnostic-requirements) | Diagnostic and fault detection requirements |
| [1.3.6 Functional Safety Requirements](#136-functional-safety-requirements) | ISO 26262 functional safety requirements |
| [1.3.7 Security Requirements](#137-security-requirements) | Cybersecurity and information security requirements |
| [1.4 Verification](#14-verification) | Verification traceability table |
| [1.5 Appendices](#15-appendices) | Supporting information |
| [1.5.1 Assumptions and Dependencies](#151-assumptions-and-dependencies) | Assumptions and dependencies |
| [1.5.2 Definitions, Acronyms, and Abbreviations](#152-definitions-acronyms-and-abbreviations) | Glossary |

---

## Revision Table

| Version | Date | Author | Description of Change |
|---|---|---|---|
| 0.1 | <YYYY-MM-DD> | <Author> | Initial Draft |
| <Version> | <YYYY-MM-DD> | <Author> | <Description> |

## 1. System of Interest

### 1.1 Introduction `[Mandatory]`

#### 1.1.1 Purpose `[Mandatory]`
<Describe the purpose of the system>

#### 1.1.2 Scope `[Mandatory]`
<Describe system scope, boundaries, and intended outcomes>

#### 1.1.3 System Overview

##### 1.1.3.1 System Perspective `[Mandatory]`
<Describe system context, external entities, and interfaces>

##### 1.1.3.2 System Functions
- <System Function 1>
- <System Function 2>

##### 1.1.3.3 User/Operational Characteristics
<Describe user profiles, operators, and environment>

##### 1.1.3.4 Constraints and Limitations 
<List regulatory, platform, environmental, safety, and security constraints>

##### 1.1.3.5 System-Level Diagram `[Mandatory]`
```mermaid
flowchart LR
	ExternalActor[External Actor / User]
	ExternalSystem[External System]
	SystemOfInterest[System of Interest]

	ExternalActor -->|Uses / Triggers| SystemOfInterest
	ExternalSystem -->|Interface / Data| SystemOfInterest
```

##### 1.1.3.6 ConOps Diagram `[Mandatory]`
```mermaid
sequenceDiagram
	actor User
	participant System as System of Interest
	participant External as External Interface

	User->>System: Trigger feature
	System->>External: Exchange required data
	External-->>System: Return response
	System-->>User: Provide feature result
```

##### 1.1.3.7 System Boundaries `[Mandatory]`
<Define what is inside and outside the system boundary. Identify the system under development, the external actors, and the interfaces at the boundary.>

| Element | Inside Boundary | Outside Boundary |
|---|---|---|
| <Component / Actor> | <Yes/No> | <Yes/No> |

##### 1.1.3.8 System Level Use Cases `[Mandatory]`
<Describe the high-level interactions between actors and the system. Each use case represents a discrete unit of system behavior visible to an actor.>

| Use Case ID | Use Case Name | Primary Actor | Brief Description |
|---|---|---|---|
| UC-001 | <Use Case Name> | <Actor> | <Brief description of the interaction and goal> |
| UC-002 | <Use Case Name> | <Actor> | <Brief description of the interaction and goal> |

## 1.2 References

| Document / Reference | Version |
|---|---|
| ISO 29148 | V2 |
| <Reference> | <Version> |

## 1.3 Requirements

### 1.3.1 Common System Requirements `[Mandatory]`

- ID: SR-COM-001
- Statement: <System> shall <action> when <condition>.
- Rationale: <Reason>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable criteria>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

### 1.3.2 System Functional Requirements `[Mandatory]`

- ID: SR-FUN-001
- Statement: <System> shall <action> when <condition>.
- Rationale: <Reason>
- Verification Method: <Method>
- Acceptance Criteria: <Criteria>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

### 1.3.3 Interface Requirements `[Mandatory]`

<Define the system-level interfaces: how the system connects to and communicates with external systems, and how subsystems are interconnected within the system boundary. Each interface requirement should specify the interface type, protocol, data exchanged, and the systems or subsystems involved.>

#### 1.3.3.1 External System Interfaces
<Interfaces between the System of Interest and external systems or actors outside the system boundary.>

- ID: SR-IF-EXT-001
- Interface Name: <Name of the external interface>
- Connected Systems: <System of Interest> ↔ <External System / Actor>
- Interface Type: <Communication bus / Network / Electrical / Mechanical / API>
- Protocol / Standard: <e.g., CAN, SPI, UART, Ethernet, REST, MQTT>
- Data Exchanged: <Signals, messages, or data items exchanged>
- Direction: <Input / Output / Bidirectional>
- Timing / Rate: <Update rate, latency, or periodicity constraints>
- Rationale: <Reason for this interface>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable criteria for interface compliance>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

#### 1.3.3.2 Subsystem Interfaces
<Interfaces and connections between subsystems within the system boundary.>

- ID: SR-IF-SUB-001
- Interface Name: <Name of the subsystem interface>
- Connected Subsystems: <Subsystem A> ↔ <Subsystem B>
- Interface Type: <Communication bus / Shared memory / Internal API / Electrical>
- Protocol / Standard: <e.g., CAN, SPI, I2C, shared variable, IPC>
- Data Exchanged: <Signals, messages, or data items exchanged>
- Direction: <Input / Output / Bidirectional>
- Timing / Rate: <Update rate, latency, or periodicity constraints>
- Rationale: <Reason for this interface>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable criteria for interface compliance>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

### 1.3.4 Performance Requirements `[Mandatory]`

- ID: SR-PERF-001
- Statement: <System> shall <action> within <measurable threshold> under <condition>.
- Rationale: <Reason>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable performance threshold, e.g., response time, throughput, latency>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

### 1.3.5 Diagnostic Requirements `[Optional]`

- ID: SR-DIAG-001
- Statement: <System> shall <detect/report/isolate> <fault or condition> within <time/threshold>.
- Rationale: <Reason>
- DTC Reference: <DTC ID or OBD/UDS service reference>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable diagnostic criteria>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

### 1.3.6 Functional Safety Requirements `[Optional]`

- ID: SR-SAF-001
- Statement: <System> shall <action> to ensure <safety goal> in the event of <hazardous condition>.
- Rationale: <Reason>
- FMEA / Hazard Reference: <HARA or FMEA item ID>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable safety criteria>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

### 1.3.7 Security Requirements `[Optional]`

- ID: SR-SEC-001
- Statement: <System> shall <action> to protect against <threat> in <context>.
- Rationale: <Reason>
- Threat Reference: <TARA or threat model item ID>
- Verification Method: <Test/Analysis/Inspection/Demonstration>
- Acceptance Criteria: <Measurable security criteria>
- Assumption : Add requirement relevant assumption (Optional)
- State: Draft

## 1.4 Verification

| Requirement ID | Verification Method | Verification Artifact |
|---|---|---|
| SR-FUN-001 | Test | <Test case ID> |

## 1.5 Appendices

### 1.5.1 Assumptions and Dependencies
- <Assumption>
- <Dependency>

### 1.5.2 Definitions, Acronyms, and Abbreviations
- <Term>: <Definition>
