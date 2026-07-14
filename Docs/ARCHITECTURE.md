# GB.Unifi

## Architecture

Version: 0.1.0

---

## Principles

- Single Responsibility
- Read-Only Discovery (v0.1.x)
- One REST Engine
- Enterprise Logging
- Git Versioning
- Test Driven Development
- PowerShell 7+

---

## Rules

### Rule 1

No cmdlet may call Invoke-RestMethod directly.

Only:

Invoke-GBApi

---

### Rule 2

No cmdlet writes files directly.

Only:

Export-GBConfiguration

---

### Rule 3

Every operation must be logged.

---

### Rule 4

Discovery is 100% Read-Only.

No POST

No PUT

No PATCH

No DELETE

---

### Rule 5

Every public cmdlet starts with GB.

Example:

Connect-GBUniFi

Get-GBFirewall

Get-GBSystem

Start-GBDiscovery

---

### Rule 6

All REST endpoints must be centralized.

Never duplicate URLs.

---

### Rule 7

Every feature must be committed separately.