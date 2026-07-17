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

D:\PROJECT\GB.Unifi\
│   .gitattributes
│   CHANGELOG.md
│   GB.Unifi - Copia.psm1
│   GB.Unifi.psd1
│   GB.UniFi.psm1
│   README.md
│
├───Classes
│   ├───DTO
│   │       DeviceResponse.ps1
│   │       FirewallRuleResponse.ps1
│   │       LoginRequest.ps1
│   │       LoginResponse.ps1
│   │
│   ├───Enums
│   │       GBDeviceType.ps1
│   │       GBFirewallAction.ps1
│   │       GBHttpMethod.ps1
│   │       GBLogLevel.ps1
│   │       GBProtocol.ps1
│   │
│   ├───Exceptions
│   │       GBApiException.ps1
│   │       GBAuthenticationException.ps1
│   │       GBConfigurationException.ps1
│   │       GBConnectionException.ps1
│   │       GBInvalidParameterException.ps1
│   │       GBNotConnectedException.ps1
│   │       GBTimeoutException.ps1
│   │       GBUnauthorizedException.ps1
│   │
│   ├───Models
│   │       GBAddressGroup.ps1
│   │       GBDevice.ps1
│   │       GBFirewallRule.ps1
│   │       GBNetwork.ps1
│   │       GBPortGroup.ps1
│   │       GBVPNPeer.ps1
│   │
│   └───Session
│           GBSession.ps1
│
├───Config
│       Settings.Development.json
│       Settings.json
│       Settings.Production.json
│       Settings.Test.json
│
├───Docs
│       API.md
│       ARCHITECTURE.md
│       CodingStandard.md
│       NamingConvention.md
│       Roadmap_Versao_1.0.md
│
├───Examples
│       Backup.ps1
│       Connect.ps1
│       Discovery.ps1
│       Firewall.ps1
│       VPN.ps1
│
├───Logs
│       2026-07-15.log
│
├───Private
│   ├───Cache
│   │       README.md
│   │
│   ├───Core
│   │       Authentication.ps1
│   │       Bootstrap.ps1
│   │       Configuration.ps1
│   │       ConvertFrom-GBResponse.ps1
│   │       ConvertTo-GBRequestBody.ps1
│   │       Diagnostics.ps1
│   │       Get-GBApiEndpoint.ps1
│   │       Get-GBRequestHeaders.ps1
│   │       Helpers.ps1
│   │       Invoke-GBApi.ps1
│   │       Logger.ps1
│   │       Session.ps1
│   │       Test-GBApiResponse.ps1
│   │
│   ├───Export
│   ├───Internal
│   │       BuildUri.ps1
│   │       MergeHeaders.ps1
│   │       NewWebSession.ps1
│   │       NormalizeResponse.ps1
│   │
│   ├───Providers
│   │       Discovery.ps1
│   │       Firewall.ps1
│   │       Network.ps1
│   │       System.ps1
│   │       VPN.ps1
│   │
│   └───Services
│           AuthenticationService.ps1
│           DiscoveryService.ps1
│           FirewallService.ps1
│           NetworkService.ps1
│           SystemService.ps1
│           VPNService.ps1
│
├───Public
│       Backup-GBConfiguration.ps1
│       Connect-GBUniFi.ps1
│       Disconnect-GBUniFi.ps1
│       Get-GBAddressGroup.ps1
│       Get-GBDevice.ps1
│       Get-GBFirewall.ps1
│       Get-GBNetwork.ps1
│       Get-GBPortGroup.ps1
│       Get-GBSite.ps1
│       Get-GBSystem.ps1
│       Get-GBUser.ps1
│       Get-GBVPN.ps1
│       Restore-GBConfiguration.ps1
│       Start-GBDiscovery.ps1
│
├───Reports
├───Resources
│   ├───Api
│   │       ApiMap.10.json
│   │       ApiMap.9.json
│   │       ApiMap.Legacy.json
│   │       Profiles.json
│   │
│   ├───Defaults
│   │       Headers.json
│   │
│   ├───Errors
│   │       HttpErrors.json
│   │       UniFiErrors.json
│   │
│   ├───Localization
│   │       README.md
│   │
│   ├───Messages
│   │       README.md
│   │
│   ├───Samples
│   │       DeviceResponse.json
│   │       FirewallResponse.json
│   │       LoginResponse.json
│   │       SystemResponse.json
│   │
│   └───Schemas
│           README.md
│
└───Tests
    │   Test-Logger.ps1
    │
    ├───Core
    │       Test-Configuration.ps1
    │
    ├───Integration
    ├───Performance
    ├───Providers
    └───Regression