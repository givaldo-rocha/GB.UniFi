# GB.Unifi

<p align="center">

# Enterprise Automation Platform for Infrastructure of GB Network

PowerShell framework for discovery, inventory, validation and automation of enterprise UniFi environments.

Version **v0.1.0-foundation**

</p>

---

![PowerShell](https://img.shields.io/badge/PowerShell-7.4+-5391FE?logo=powershell)
![Windows](https://img.shields.io/badge/Windows-Server%202019%20%7C%202022%20%7C%202025-0078D4)
![Platform](https://img.shields.io/badge/Platform-UniFi%20OS%205.x-blue)
![Status](https://img.shields.io/badge/Status-Foundation-success)
![Release](https://img.shields.io/github/v/release/givaldo-rocha/GB.Unifi)
![License](https://img.shields.io/badge/License-Proprietary-red)

---

# Overview

GB.Unifi is an enterprise-grade PowerShell automation framework developed to standardize the management of UniFi infrastructures at scale.

The project provides a modular architecture capable of discovering, validating, documenting and automating UniFi deployments through a consistent PowerShell interface.

Although initially focused on UniFi, the architecture has been designed to support additional infrastructure providers while maintaining a common automation model.

---

# Vision

Build a single enterprise automation platform capable of managing every infrastructure component of Grupo Brandão through PowerShell.

Future supported providers include:

- UniFi
- VMware
- Microsoft Active Directory
- Azure
- Oracle Database
- TrueNAS
- OPNsense
- Wazuh
- Windows Server

---

# Current Production Environment

GB.Unifi is being designed for enterprise environments similar to the following:

| Component | Quantity |
|------------|---------:|
| UniFi Gateways | 39+ |
| Enterprise Fortress Gateway | 1 |
| UDM Pro / UDM SE | Multiple |
| UXG / UX7 | Multiple |
| Sites | 40+ |
| VPN Tunnels | Hundreds |
| Firewall Rules | Thousands |

---

# Architecture

```mermaid
flowchart LR

A[GB.Unifi]

A --> B[Core Engine]
A --> C[Providers]
A --> D[Resources]
A --> E[Builders]
A --> F[Public Commands]

B --> B1[Configuration]
B --> B2[Logging]
B --> B3[Session]
B --> B4[HTTP Client]
B --> B5[Validation]

C --> C1[UniFi API]

E --> E1[Firewall Builder]
E --> E2[JSON Builder]

F --> F1[Discovery]
F --> F2[Automation]
F --> F3[Reporting]
```

---

# Project Goals

GB.Unifi aims to provide:

- Enterprise Discovery
- Configuration Backup
- Configuration Restore
- Firewall Automation
- VPN Automation
- Network Automation
- User Management
- Validation Framework
- Compliance Reports
- Inventory
- Health Checks
- Documentation Generation

---

# Current Status

Current Release

```
v0.1.0-foundation
```

Completed:

- Module Architecture
- Configuration Engine
- Session Engine
- Resource Engine
- Firewall Builders
- JSON Schema Validation
- Test Framework
- Documentation Framework
- Build Infrastructure

---

# Roadmap

| Milestone | Description | Status |
|------------|-------------|--------|
| Foundation | Project Architecture | ✅ Completed |
| Repository Governance | GitHub Standards | 🚧 In Progress |
| API Discovery Engine | UniFi API Integration | Planned |
| Resource Engine | Dynamic Resources | Planned |
| Discovery Engine | Infrastructure Discovery | Planned |
| Firewall Automation | Policy Automation | Planned |
| Network Automation | Network Management | Planned |
| VPN Automation | VPN Management | Planned |
| Reporting Engine | HTML / JSON / PDF Reports | Planned |
| Enterprise Release 1.0 | Production Ready | Planned |

---

# Project Structure

```
GB.Unifi
│
├── Classes/
│
├── Config/
│
├── Docs/
│
├── Private/
│   ├── Core/
│   ├── Providers/
│   ├── Builders/
│   └── Export/
│
├── Public/
│
├── Resources/
│
├── Tests/
│
├── Tools/
│
├── CHANGELOG.md
├── README.md
├── GB.Unifi.psd1
└── GB.Unifi.psm1
```

---

# Compatibility

| Component | Status |
|------------|--------|
| PowerShell 7 | ✅ |
| Windows PowerShell 5.1 | ✅ |
| UniFi OS 5.x | ✅ |
| UniFi Network 10.x | ✅ |
| UniFi Network 9.x | Planned |
| Azure | Planned |
| VMware | Planned |
| OPNsense | Planned |
| Active Directory | Planned |
| Oracle Database | Planned |
| TrueNAS | Planned |

---

# Installation

Clone the repository

```powershell
git clone https://github.com/givaldo-rocha/GB.Unifi.git
```

Import the module

```powershell
Import-Module .\GB.Unifi.psd1
```

---

# Example

```powershell
Import-Module GB.Unifi

Connect-GBUniFi

Get-GBSystem

Get-GBFirewall

Get-GBNetwork

Get-GBVPN
```

---

# Development Workflow

```
feature/*
      │
      ▼
Pull Request
      │
      ▼
develop
      │
      ▼
release/*
      │
      ▼
main
```

---

# Documentation

Additional documentation is available inside the **Docs** directory.

| Document | Description |
|-----------|-------------|
| Architecture.md | Overall architecture |
| CodingStandards.md | Coding conventions |
| HTTP-CLIENT-ARCHITECTURE.md | HTTP client design |
| ProjectStructure.md | Repository organization |
| FirewallBuilders.md | Firewall Builder documentation |

---

# Testing

GB.Unifi includes automated validation for:

- Module Manifest
- JSON Schemas
- Resources
- Builders
- Public Functions
- Coding Standards

Future releases will include automated CI/CD execution through GitHub Actions.

---

# Security

GB.Unifi has been designed following enterprise security principles.

Features include:

- Secure credential handling
- PowerShell SecureString support
- API token authentication
- Session isolation
- Input validation
- Schema validation
- Detailed logging

---

# Contributing

Contribution guidelines are available in

```
CONTRIBUTING.md
```

---

# License

Copyright © Grupo Brandão.

All Rights Reserved.

This software is proprietary and confidential.

Unauthorized copying, modification, distribution or commercial use of this software, in whole or in part, is strictly prohibited without prior written authorization from Grupo Brandão.

---

# Author

## Grupo Brandão

Enterprise Infrastructure Team

---

# Acknowledgements

This project makes extensive use of:

- PowerShell
- PowerShell Gallery
- PSScriptAnalyzer
- Git
- GitHub
- UniFi API

Special thanks to the PowerShell community for providing outstanding open-source tooling that inspired many architectural decisions adopted in this project.

---

# Project Status

> **Foundation Release (v0.1.0)**

This release establishes the architectural foundation of GB.Unifi.

Future milestones will progressively implement API integration, infrastructure discovery, automation, reporting and enterprise lifecycle management.
