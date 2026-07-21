# Contributing to GB.Unifi

Thank you for your interest in contributing to GB.Unifi.

This document describes the development workflow, coding standards and contribution process adopted by the project.

---

# Project Philosophy

GB.Unifi follows a modular, enterprise-oriented architecture.

Every contribution must preserve the following principles:

- Simplicity
- Readability
- Predictability
- Testability
- Reusability
- Backward Compatibility

Code quality always takes precedence over implementation speed.

---

# Development Workflow

The project follows a Git Flow-inspired branching strategy.

```
main
   ▲
release/*
   ▲
develop
   ▲
feature/*
```

## Branches

### main

Contains only stable production releases.

---

### develop

Integration branch for upcoming releases.

---

### feature/*

Used for isolated feature development.

Examples:

```
feature/api-discovery
feature/firewall-builder
feature/network-provider
feature/report-engine
```

---

### release/*

Release preparation.

Example:

```
release/1.0.0
```

---

# Commit Guidelines

Use meaningful commit messages.

Preferred format:

```
type(scope): short description
```

Examples

```
feat(core): implement HTTP client

fix(resources): correct schema validation

docs(readme): update roadmap

refactor(builders): simplify firewall builder

test(core): add configuration engine tests
```

Commit types

| Type | Description |
|------|-------------|
| feat | New feature |
| fix | Bug fix |
| docs | Documentation |
| test | Tests |
| refactor | Code improvements |
| build | Build changes |
| ci | GitHub Actions |
| chore | Maintenance |

---

# Pull Requests

Every Pull Request should:

- Build successfully
- Pass all tests
- Include documentation updates
- Preserve backward compatibility whenever possible

Pull Requests should remain focused on a single feature.

---

# Coding Standards

## PowerShell

Use approved PowerShell verbs.

Example

```powershell
Get-GBSystem
Set-GBFirewallRule
New-GBFirewallGroup
Remove-GBVPN
```

Avoid abbreviations.

Bad

```powershell
Get-GBSys
```

Good

```powershell
Get-GBSystem
```

---

## Functions

Every public function must contain:

- Synopsis
- Description
- Parameters
- Examples
- Outputs

Example

```powershell
<#
.SYNOPSIS
Returns gateway information.

.DESCRIPTION
Retrieves system information from a UniFi Gateway.

.EXAMPLE
Get-GBSystem

.OUTPUTS
GBSystem
#>
```

---

## Variables

Use descriptive names.

Good

```powershell
$Gateway
$Session
$FirewallRule
```

Avoid

```powershell
$a
$tmp
$x
```

---

## Error Handling

Always use structured error handling.

```powershell
try {

}
catch {

}
finally {

}
```

Never suppress errors silently.

---

## Logging

Never use

```powershell
Write-Host
```

Core code must use

```powershell
Write-GBLog
```

Public commands may use

```powershell
Write-Information
Write-Verbose
Write-Warning
```

when appropriate.

---

# Testing

Every feature should include tests whenever applicable.

Minimum validation:

- Module imports successfully
- Function executes
- Parameters validate correctly
- Output object is correct

---

# Documentation

Documentation is part of every feature.

If behavior changes:

- Update README
- Update Docs
- Update examples

---

# Versioning

The project follows Semantic Versioning.

```
MAJOR.MINOR.PATCH
```

Example

```
1.0.0
```

---

# Security

Never commit:

- Passwords
- API Keys
- Tokens
- Certificates
- Production credentials

Use configuration files and SecureString whenever possible.

---

# Code Review Checklist

Before submitting a Pull Request verify:

- Code compiles
- Tests pass
- Documentation updated
- No debugging code
- No commented code blocks
- No duplicated logic
- No hardcoded credentials

---

# Questions

If unsure about a design decision:

Open an Issue before implementing large architectural changes.

---

# Thank You

Thank you for helping improve GB.Unifi.

Enterprise software is built through consistency, quality and collaboration.