# System Requirement Word Handoff — LLDP_IEEE802_1AB

## Word Conversion Sub-Agent Output

**Source File:** `.github/System Requirement/Output/SysReq_LLDP_IEEE802_1AB_20260415.md`  
**Suggested RTF Filename:** `LLDP_SysReq_20260415.rtf`  
**Note:** Open the `.rtf` file in Microsoft Word and save as `.docx` if required.

---

## Word RTF Output

```rtf
{\rtf1\ansi\deff0
{\fonttbl{\f0\froman\fcharset0 Times New Roman;}{\f1\fswiss\fcharset0 Arial;}}
{\colortbl;\red0\green0\blue0;}
{\info{\title LLDP Protocol System Requirements Specification}{\author SDLC Orchestrator}{\creatim\yr2026\mo4\dy15}}

\paperw12240\paperh15840\margl1800\margr1800\margt1440\margb1440

{\f1\fs32\b LLDP Protocol \emdash  System Requirements Specification\par}
{\f1\fs20 Document Title: LLDP Protocol \emdash  System Requirements Specification\par}
{\f1\fs20 Version: 1.0\par}
{\f1\fs20 Date: 2026-04-15\par}
{\f1\fs20 State: Draft\par}
{\f1\fs20 FeatureID: LLDP_IEEE802_1AB\par}
\par

{\f1\fs24\b 1. System of Interest\par}
\par

{\f1\fs22\b 1.1 Introduction\par}
\par

{\f1\fs20\b 1.1.1 Purpose\par}
{\f1\fs20 Define system-level requirements for the LLDP module integrated in an EMB32 ECU. The module shall enable IEEE 802.1AB-compliant device discovery on automotive Ethernet networks by transmitting LLDPDUs and maintaining a neighbor information table.\par}
\par

{\f1\fs20\b 1.1.2 Scope\par}
{\f1\fs20 The LLDP module operates on a single Ethernet port at Layer 2. It generates and transmits LLDPDUs at configured intervals, and receives and parses incoming LLDPDUs from adjacent devices. All neighbor data is stored in a static, fixed-size neighbor table within ECU RAM. Dynamic memory allocation is explicitly excluded.\par}
\par

{\f1\fs24\b 1.2 References\par}
\par
{\f1\fs20\trowd\trgaph100\cellx3600\cellx7200\cellx10800
\pard\intbl IEEE 802.1AB-2016 Link Layer Discovery Protocol\cell 2016\cell\row
\pard\intbl ISO 29148 Systems and Software Engineering\cell V2\cell\row
\pard\intbl EMB32 Platform Coding Standard\cell Internal\cell\row
\pard\intbl lwIP Stack Integration Guide\cell Internal\cell\row
}
\par

{\f1\fs24\b 1.3 Requirements\par}
\par

{\f1\fs22\b 1.3.1 Common System Requirements\par}
\par

{\f1\fs20\b SR-COM-001\par}
{\f1\fs20 Statement: The LLDP module shall comply with the IEEE 802.1AB-2016 standard for frame format, TLV structure, and state machine behavior.\par}
{\f1\fs20 Rationale: Interoperability with IEEE 802.1AB-compliant network devices requires strict standard conformance.\par}
{\f1\fs20 Requirement Type: Non-Functional | Safety Type: QM | Verification Method: Inspection / Analysis | State: Draft\par}
\par

{\f1\fs20\b SR-COM-002\par}
{\f1\fs20 Statement: The LLDP module shall not use dynamic memory allocation for any of its data structures during operation.\par}
{\f1\fs20 Rationale: Embedded ECU reliability and MISRA-C compliance require deterministic memory usage.\par}
{\f1\fs20 Requirement Type: Non-Functional | Safety Type: QM | Verification Method: Inspection | State: Draft\par}
\par

{\f1\fs20\b SR-COM-003\par}
{\f1\fs20 Statement: The LLDP module shall be compatible with the existing EMB32 lwIP-based Ethernet stack and shall operate below the IP layer using raw Ethernet frames.\par}
{\f1\fs20 Rationale: Integration with the existing platform must not require restructuring of the IP stack.\par}
{\f1\fs20 Requirement Type: Non-Functional | Safety Type: QM | Verification Method: Inspection / Test | State: Draft\par}
\par

{\f1\fs22\b 1.3.2 System Functional Requirements\par}
\par

{\f1\fs20\b SR-FUN-001\par}
{\f1\fs20 Statement: The LLDP module shall transmit an LLDPDU to the multicast MAC address 01:80:C2:00:00:0E with EtherType 0x88CC at a configurable interval when in the Active transmission state.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs20\b SR-FUN-002\par}
{\f1\fs20 Statement: The LLDP module shall include a Chassis ID TLV (type 1), Port ID TLV (type 2), TTL TLV (type 3), and End of LLDPDU TLV (type 0) in every transmitted LLDPDU.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs20\b SR-FUN-003\par}
{\f1\fs20 Statement: The LLDP module shall set the TTL field in each transmitted LLDPDU to the value (TxInterval x HoldMultiplier), where defaults are 30 s and 4 respectively.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs20\b SR-FUN-004\par}
{\f1\fs20 Statement: The LLDP module shall receive, parse, and store LLDPDU frames delivered by the Ethernet driver for EtherType 0x88CC in a static neighbor table.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs20\b SR-FUN-005\par}
{\f1\fs20 Statement: The LLDP module shall decrement the TTL counter for each neighbor table entry on every main function cycle and shall remove an entry when its TTL counter reaches zero.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs20\b SR-FUN-006\par}
{\f1\fs20 Statement: The LLDP module shall transmit a shutdown LLDPDU (TTL TLV value = 0) when LLDP_DeInit() is called, before ceasing all LLDP transmission activity.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs20\b SR-FUN-007\par}
{\f1\fs20 Statement: The LLDP module shall notify the application layer when a neighbor entry is added, updated, or removed from the neighbor table, using a registered callback function.\par}
{\f1\fs20 Requirement Type: Functional | Safety Type: QM | Verification Method: Test | State: Draft\par}
\par

{\f1\fs24\b 1.4 Verification\par}
\par
{\f1\fs20\trowd\trgaph100\cellx2400\cellx5400\cellx10800
\pard\intbl SR-COM-001\cell Inspection / Analysis\cell Code inspection + LLDPDU protocol capture\cell\row
\pard\intbl SR-FUN-001\cell Test\cell HIL/network analyzer \emdash  LLDPDU transmission interval\cell\row
\pard\intbl SR-FUN-002\cell Test\cell Protocol analyzer \emdash  mandatory TLV presence\cell\row
\pard\intbl SR-FUN-003\cell Test\cell Protocol analyzer \emdash  TTL field value\cell\row
\pard\intbl SR-FUN-004\cell Test\cell Functional test \emdash  neighbor table population\cell\row
\pard\intbl SR-FUN-005\cell Test\cell Functional test \emdash  neighbor entry expiry\cell\row
\pard\intbl SR-FUN-006\cell Test\cell Network capture \emdash  shutdown LLDPDU\cell\row
\pard\intbl SR-FUN-007\cell Test\cell Unit test \emdash  callback invocation\cell\row
}
\par

}
```

---

**Conversion Status:** Complete  
**Source Markdown:** `.github/System Requirement/Output/SysReq_LLDP_IEEE802_1AB_20260415.md`  
**Generated RTF Path:** `.github/System Requirement/Output/LLDP_SysReq_20260415.rtf`  
