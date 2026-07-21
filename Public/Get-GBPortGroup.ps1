function Get-GBPortGroup {
    <#
    .SYNOPSIS
        Returns firewall port groups generated from the enterprise policy.

    .DESCRIPTION
        Invokes the internal Build-GBPortGroups builder and returns normalized
        port-group objects.

        This command is read-only and performs no UniFi API changes.

    .PARAMETER Path
        Path to FirewallPolicy.csv.

    .PARAMETER Name
        Filters generated groups by name. Wildcards are supported.

    .PARAMETER Protocol
        Filters groups by TCP or UDP.

    .PARAMETER IncludeOptional
        Includes policy rows marked as Optional.

    .EXAMPLE
        Get-GBPortGroup

    .EXAMPLE
        Get-GBPortGroup -Protocol TCP

    .EXAMPLE
        Get-GBPortGroup -Name '*RPC*'
    #>

    [CmdletBinding()]
    [OutputType([object[]])]
    param (
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$Path = (
            Join-Path `
                -Path $script:GBModuleRoot `
                -ChildPath 'Resources\Firewall\Source\FirewallPolicy.csv'
        ),

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter()]
        [ValidateSet('TCP', 'UDP')]
        [string]$Protocol,

        [Parameter()]
        [switch]$IncludeOptional
    )

    $BuilderParameters = @{
        Path = $Path
    }

    if ($IncludeOptional) {
        $BuilderParameters.IncludeOptional = $true
    }

    $PortGroups = @(
        Build-GBPortGroups @BuilderParameters
    )

    if ($PSBoundParameters.ContainsKey('Name')) {
        $PortGroups = @(
            $PortGroups |
                Where-Object {
                    $_.Name -like $Name
                }
        )
    }

    if ($PSBoundParameters.ContainsKey('Protocol')) {
        $PortGroups = @(
            $PortGroups |
                Where-Object {
                    $_.Protocol -eq $Protocol
                }
        )
    }

    return $PortGroups
}