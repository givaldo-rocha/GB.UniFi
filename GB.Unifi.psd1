@{

    # Script module
    RootModule = 'GB.Unifi.psm1'

    # Version
    ModuleVersion = '0.1.0'

    # GUID (gere apenas uma vez e nunca altere)
    GUID = 'A9D3B4B2-5F5E-4D3D-8D17-9A6B5B84A001'

    Author = 'Grupo Brandão'
    CompanyName = 'Grupo Brandão'
    Copyright = '(c) Grupo Brandão. Todos os direitos reservados.'

    Description = 'Enterprise PowerShell Module for UniFi Infrastructure Management'

    PowerShellVersion = '5.1'

    ProcessorArchitecture = 'None'

    FunctionsToExport = @(
        'Connect-GBUniFi',
        'Disconnect-GBUniFi',
        'Get-GBSystem',
        'Start-GBDiscovery'
    )

    CmdletsToExport = @()

    VariablesToExport = @()

    AliasesToExport = @()

    PrivateData = @{
        PSData = @{
            Tags = @(
                'UniFi',
                'Enterprise',
                'Firewall',
                'Network',
                'PowerShell'
            )

            ProjectUri = ''
            LicenseUri = ''
        }
    }

}