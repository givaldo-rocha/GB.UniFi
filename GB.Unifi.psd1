@{

    # Script module
    RootModule = 'GB.Unifi.psm1'

    # Version
    ModuleVersion = '0.1.0'

    # DO NOT CHANGE THE EXISTING GUID
    GUID = 'A9D3B4B2-5F5E-4D3D-8D17-9A6B5B84A001'

    Author = 'Grupo Brandão'

    CompanyName = 'Grupo Brandão'

    Copyright = '(c) Grupo Brandão. All rights reserved.'

    Description = 'Enterprise PowerShell Module for UniFi Infrastructure Management'

    # Requires PowerShell 7 or later
    PowerShellVersion = '7.0'

    CompatiblePSEditions = @(
        'Core'
    )

    ProcessorArchitecture = 'None'

    FunctionsToExport = @(
        'Backup-GBConfiguration'
        'Connect-GBUniFi'
        'Disconnect-GBUniFi'
        'Get-GBAddressGroup'
        'Get-GBDevice'
        'Get-GBFirewall'
        'Get-GBNetwork'
        'Get-GBPortGroup'
        'Get-GBSite'
        'Get-GBSystem'
        'Get-GBUser'
        'Get-GBVPN'
        'Restore-GBConfiguration'
        'Start-GBDiscovery'
        'Test-GBFirewallPolicy'
    )
    CmdletsToExport = @()

    VariablesToExport = @()

    AliasesToExport = @()

    PrivateData = @{

        PSData = @{

            Tags = @(
                'UniFi'
                'PowerShell'
                'Enterprise'
                'Firewall'
                'Network'
            )

            ProjectUri = ''

            LicenseUri = ''

            ReleaseNotes = 'Initial architecture'
        }
    }
}