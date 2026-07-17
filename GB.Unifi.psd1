@{

    # Script module
    RootModule = 'GB.Unifi.psm1'

    # Version
    ModuleVersion = '0.1.0'

    # NÃO ALTERE O GUID EXISTENTE
    GUID = 'A9D3B4B2-5F5E-4D3D-8D17-9A6B5B84A001'

    Author = 'Grupo Brandão'

    CompanyName = 'Grupo Brandão'

    Copyright = '(c) Grupo Brandão. Todos os direitos reservados.'

    Description = 'Enterprise PowerShell Module for UniFi Infrastructure Management'

    # Requer PowerShell 7 ou superior
    PowerShellVersion = '7.0'

    CompatiblePSEditions = @(
        'Core'
    )

    ProcessorArchitecture = 'None'

    FunctionsToExport = @(
        'Connect-GBUniFi'
        'Get-GBSystem'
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