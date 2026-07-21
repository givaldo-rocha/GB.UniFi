# GB.Unifi Framework

# Project Structure

**Version:** 1.0.0

---

# Purpose

This document defines the official directory structure of the GB.Unifi Framework.

Every project component must be stored in its designated location.

The Tools\Initialize-Documentation.ps1 script is responsible for creating and maintaining this structure.

The Tools\Export-ProjectInventory.ps1 tool validates compliance with this document.

---

# Root Structure

```text
GB.Unifi
│
├── Classes
├── Config
├── Docs
├── Examples
├── Logs
├── Private
├── Public
├── Reports
├── Resources
├── Tests
└── Tools
```

---

# Classes

Contains every strongly typed object used by the Framework.

No executable code is allowed inside this directory.

## Structure

```text
Classes
│
├── Configuration
├── DTO
├── Enums
├── Exceptions
├── Models
├── Session
└── Tools
```

## Configuration

Contains configuration classes.

Examples

- GBConfiguration
- GBSettings

---

## DTO

Contains Data Transfer Objects.

These objects represent requests and responses exchanged with UniFi APIs.

Examples

- LoginRequest
- LoginResponse
- DeviceResponse
- FirewallRuleResponse

---

## Enums

Contains every enumeration used by the Framework.

Examples

- GBHttpMethod
- GBLogLevel
- GBDeviceType

---

## Exceptions

Contains custom exception classes.

Every Framework exception must inherit from System.Exception.

Examples

- GBConnectionException
- GBAuthenticationException
- GBTimeoutException

---

## Models

Contains business entities.

Examples

- GBDevice
- GBNetwork
- GBFirewallRule
- GBVPNPeer

---

## Session

Contains Framework session classes.

Examples

- GBSession

---

## Tools

Contains internal helper classes.

These classes are not business entities.

Examples

- GBToolStatistics

---

# Config

Contains Framework configuration files.

Only JSON configuration files are allowed.

Examples

- Settings.json
- Settings.Production.json
- Settings.Test.json
- Settings.Development.json

---

# Docs

Contains Framework documentation.

Examples

- Architecture
- Coding Standards
- API Documentation
- Roadmap
- Project Structure

---

# Examples

Contains usage examples.

Examples must never be referenced internally by the Framework.

---

# Logs

Runtime log files.

This directory is automatically managed.

No source code is allowed.

---

# Private

Contains all internal Framework code.

Nothing inside this directory may be called directly by users.

## Structure

```text
Private
│
├── Cache
├── Core
├── Export
├── Internal
├── Providers
├── Repository
└── Services
```

---

## Cache

Temporary runtime cache.

No permanent data.

---

## Core

Contains the Framework infrastructure.

Examples

- Bootstrap
- Configuration
- Session
- Logger
- Diagnostics

Core components must not contain business logic.

---

## Internal

Low-level helper functions.

These functions support Core and Services.

Examples

- BuildUri
- MergeHeaders
- NormalizeResponse
- NewWebSession

---

## Providers

Providers communicate with UniFi features.

Each Provider is responsible for a single domain.

Examples

- Firewall
- Network
- VPN
- Discovery

Providers should contain little or no business logic.

---

## Repository

Provides cached access to Framework data.

Repositories isolate cache implementation from business logic.

---

## Services

Contains Framework business logic.

Services orchestrate Providers, Core components and Repositories.

Examples

- AuthenticationService
- DiscoveryService
- FirewallService
- NetworkService

---

## Export

Contains report generation engines.

No business logic.

---

# Public

Contains every exported cmdlet.

Every public command must:

- Use approved PowerShell verbs.
- Include XML documentation.
- Include CmdletBinding().
- Delegate processing to Services.

Public cmdlets must never access the API directly.

---

# Reports

Generated reports.

No source code.

---

# Resources

Contains Framework resources.

## Structure

```text
Resources
│
├── Api
├── Defaults
├── Errors
├── Localization
├── Messages
├── Samples
├── Schemas
└── Templates
```

---

## Api

API profiles and endpoint maps.

---

## Defaults

Default Framework resources.

Example

- Headers.json

---

## Errors

HTTP and UniFi error definitions.

---

## Localization

Localized strings.

---

## Messages

Framework messages.

---

## Samples

Sample API payloads.

---

## Schemas

JSON Schemas.

---

## Templates

Document and report templates.

---

# Tests

Contains automated tests.

## Structure

```text
Tests
│
├── Core
├── Integration
├── Performance
├── Providers
└── Regression
```

Every new Framework feature should include corresponding tests.

---

# Tools

Contains project maintenance utilities.

Examples

- Initialize-Documentation.ps1
- Export-ProjectInventory.ps1

Tools are not part of the Framework runtime.

They exist to maintain, audit and document the project.

---

# Architectural Rules

## Public Layer

May call:

- Services

Must never call:

- Internal
- Providers
- Core directly

---

## Services Layer

May call:

- Providers
- Repository
- Core

Must never call:

- Public

---

## Providers Layer

May call:

- Core
- Internal

Must never call:

- Public
- Services

---

## Core Layer

Must remain generic.

No business rules.

---

## Internal Layer

Must never be called directly by Public cmdlets.

---

# Naming Conventions

Directories use PascalCase.

Files use PascalCase.

Functions use approved PowerShell verbs.

Classes begin with GB.

Enums begin with GB.

Exceptions end with Exception.

Services end with Service.

Providers use the managed domain name.

Repositories end with Repository.

---

# Compliance

The following tools are responsible for enforcing this architecture:

- Initialize-Documentation.ps1
- Export-ProjectInventory.ps1
- Invoke-ScriptAnalyzer

Every structural modification must be reflected in this document before implementation.

# ARQUIVOS PARA ANÁLISE:

Envie os arquivos nesta ordem:

Private\Core\Authentication.ps1
Private\Core\Invoke-GBApi.ps1
Private\Core\Get-GBApiEndpoint.ps1
Private\Core\Get-GBRequestHeaders.ps1
Private\Core\ConvertTo-GBRequestBody.ps1
Private\Core\ConvertFrom-GBResponse.ps1
Private\Core\Test-GBApiResponse.ps1