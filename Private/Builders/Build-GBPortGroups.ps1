function Build-GBPortGroups {
    <#
    .SYNOPSIS
        Builds normalized firewall port groups from FirewallPolicy.csv.

    .DESCRIPTION
        Reads the validated enterprise firewall policy and creates deterministic
        TCP and UDP port-group objects.

        This builder performs no API calls and makes no changes to UniFi.

        Groups are generated using:

            Service + Protocol

        Example:

            GB_AD_TCP
            GB_AD_UDP
            GB_DNS_TCP
            GB_DNS_UDP

    .PARAMETER Path
        Path to FirewallPolicy.csv.

    .PARAMETER NamePrefix
        Prefix applied to generated port-group names.

    .PARAMETER IncludeOptional
        Includes policy rows whose Requirement value is Optional.

    .OUTPUTS
        PSCustomObject[]

    .NOTES
        Internal GB.Unifi Builder.
        Read-only operation.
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
        [string]$NamePrefix = 'GB',

        [Parameter()]
        [switch]$IncludeOptional
    )

    $ResolvedPath = [System.IO.Path]::GetFullPath($Path)

    if (-not (Test-Path -LiteralPath $ResolvedPath -PathType Leaf)) {
        throw "Firewall policy file not found: $ResolvedPath"
    }

    # -------------------------------------------------------------------------
    # Validate source policy
    # -------------------------------------------------------------------------

    $Validation = Test-GBFirewallPolicy -Path $ResolvedPath

    if (-not $Validation.IsValid) {

        $ValidationMessage = @(
            $Validation.ValidationErrors |
                ForEach-Object {
                    "Row $($_.Row): $($_.Message)"
                }
        ) -join [Environment]::NewLine

        throw @"
Firewall policy validation failed.

Path:
    $ResolvedPath

Errors:
$ValidationMessage
"@
    }

    $Policy = @(
        Import-Csv -LiteralPath $ResolvedPath
    )

    if ($Policy.Count -eq 0) {
        return @()
    }

    # -------------------------------------------------------------------------
    # Filter supported protocols
    # -------------------------------------------------------------------------

    $SupportedRows = @(
        $Policy |
            Where-Object {
                $_.Protocol -and
                $_.Protocol.Trim().ToUpperInvariant() -in @('TCP', 'UDP')
            }
    )

    if (-not $IncludeOptional) {
        $SupportedRows = @(
            $SupportedRows |
                Where-Object {

                    $Requirement = if ($null -eq $_.Requirement) {
                        ''
                    }
                    else {
                        $_.Requirement.Trim()
                    }

                    $Requirement -notmatch '^(Optional|Opcional)$'
                }
        )
    }

    # -------------------------------------------------------------------------
    # Helper: normalize names for UniFi objects
    # -------------------------------------------------------------------------

    function ConvertTo-GBPortGroupToken {

        [CmdletBinding()]
        [OutputType([string])]
        param (
            [Parameter(Mandatory)]
            [AllowEmptyString()]
            [string]$Value
        )

        $Normalized = $Value.Trim().ToUpperInvariant()

        $Normalized = [System.Text.RegularExpressions.Regex]::Replace(
            $Normalized,
            '[^A-Z0-9]+',
            '_'
        )

        $Normalized = $Normalized.Trim('_')

        if ([string]::IsNullOrWhiteSpace($Normalized)) {
            return 'UNDEFINED'
        }

        return $Normalized
    }

    # -------------------------------------------------------------------------
    # Helper: parse individual ports and ranges
    # -------------------------------------------------------------------------

    function ConvertTo-GBNormalizedPort {

        [CmdletBinding()]
        param (
            [Parameter(Mandatory)]
            [ValidateNotNullOrEmpty()]
            [string]$Value
        )

        $PortValue = $Value.Trim()

        # Single port
        if ($PortValue -match '^\d+$') {

            $Port = [int]$PortValue

            if ($Port -lt 1 -or $Port -gt 65535) {
                throw "Invalid port number: $PortValue"
            }

            return $Port.ToString()
        }

        # Port range: 49152-65535
        if ($PortValue -match '^(?<Start>\d+)\s*-\s*(?<End>\d+)$') {

            $StartPort = [int]$Matches.Start
            $EndPort   = [int]$Matches.End

            if (
                $StartPort -lt 1 -or
                $StartPort -gt 65535 -or
                $EndPort -lt 1 -or
                $EndPort -gt 65535
            ) {
                throw "Invalid port range: $PortValue"
            }

            if ($StartPort -gt $EndPort) {
                throw "Port range start is greater than end: $PortValue"
            }

            return '{0}-{1}' -f $StartPort, $EndPort
        }

        throw "Unsupported port value: $PortValue"
    }

    # -------------------------------------------------------------------------
    # Helper: split cells containing multiple ports
    # -------------------------------------------------------------------------

    function Get-GBPortsFromValue {

        [CmdletBinding()]
        param (
            [Parameter(Mandatory)]
            [ValidateNotNullOrEmpty()]
            [string]$Value
        )

        $Items = @(
            $Value -split '[,;|]' |
                ForEach-Object {
                    $_.Trim()
                } |
                Where-Object {
                    -not [string]::IsNullOrWhiteSpace($_)
                }
        )

        foreach ($Item in $Items) {
            ConvertTo-GBNormalizedPort -Value $Item
        }
    }

    # -------------------------------------------------------------------------
    # Determine whether a service requires role-specific port groups
    #
    # A service is split by TargetRole when the same Service + Protocol pair
    # contains different PortOrType expressions for different target roles.
    #
    # Example:
    #
    #   Dynamic RPC | TCP | DomainController | 5000-5999
    #   Dynamic RPC | TCP | FileServer       | 6000-6499
    #
    # Result:
    #
    #   GB_DYNAMIC_RPC_DOMAINCONTROLLER_TCP
    #   GB_DYNAMIC_RPC_FILESERVER_TCP
    # -------------------------------------------------------------------------

    $ServiceProtocolGroups = @(
        $SupportedRows |
            Group-Object {
                '{0}|{1}' -f (
                    $_.Service.Trim().ToUpperInvariant()
                ), (
                    $_.Protocol.Trim().ToUpperInvariant()
                )
            }
    )

    $GroupingItems = foreach ($ServiceProtocolGroup in $ServiceProtocolGroups) {

        $DistinctPortValues = @(
            $ServiceProtocolGroup.Group.PortOrType |
                Where-Object {
                    -not [string]::IsNullOrWhiteSpace($_)
                } |
                ForEach-Object {
                    $_.Trim()
                } |
                Sort-Object -Unique
        )

        if ($DistinctPortValues.Count -gt 1) {

            $RoleGroups = @(
                $ServiceProtocolGroup.Group |
                    Group-Object {
                        $_.TargetRole.Trim().ToUpperInvariant()
                    }
            )

            foreach ($RoleGroup in $RoleGroups) {

                [pscustomobject]@{
                    Group          = $RoleGroup.Group
                    Count          = $RoleGroup.Count
                    SplitByRole    = $true
                    TargetRoleName = $RoleGroup.Name
                }
            }
        }
        else {

            [pscustomobject]@{
                Group          = $ServiceProtocolGroup.Group
                Count          = $ServiceProtocolGroup.Count
                SplitByRole    = $false
                TargetRoleName = $null
            }
        }
    }

    $GroupedRows = @($GroupingItems)

    $Results = foreach ($Group in $GroupedRows) {

    $FirstRow = $Group.Group[0]

    $ServiceToken = ConvertTo-GBPortGroupToken `
        -Value $FirstRow.Service

    $Protocol = $FirstRow.Protocol.Trim().ToUpperInvariant()

    $PrefixToken = ConvertTo-GBPortGroupToken `
        -Value $NamePrefix

    if ($Group.SplitByRole) {

        $TargetRoleValue = if ($null -eq $FirstRow.TargetRole) {
            ''
        }
        else {
            $FirstRow.TargetRole
        }

        $RoleToken = ConvertTo-GBPortGroupToken `
            -Value $TargetRoleValue

        $GroupName = '{0}_{1}_{2}_{3}' -f `
            $PrefixToken,
            $ServiceToken,
            $RoleToken,
            $Protocol
    }
    else {

    $GroupName = '{0}_{1}_{2}' -f `
        $PrefixToken,
        $ServiceToken,
        $Protocol
    }

        $Ports = @(
            foreach ($Row in $Group.Group) {

                if ([string]::IsNullOrWhiteSpace($Row.PortOrType)) {
                    continue
                }

                Get-GBPortsFromValue -Value $Row.PortOrType
            }
        )

        $Ports = @(
            $Ports |
                Sort-Object -Unique
        )

        if ($Ports.Count -eq 0) {
            continue
        }

        $Functions = @(
            $Group.Group.Function |
                Where-Object {
                    -not [string]::IsNullOrWhiteSpace($_)
                } |
                ForEach-Object {
                    $_.Trim()
                } |
                Sort-Object -Unique
        )

        $Categories = @(
            $Group.Group.Category |
                Where-Object {
                    -not [string]::IsNullOrWhiteSpace($_)
                } |
                ForEach-Object {
                    $_.Trim()
                } |
                Sort-Object -Unique
        )

        $Requirements = @(
            $Group.Group.Requirement |
                Where-Object {
                    -not [string]::IsNullOrWhiteSpace($_)
                } |
                ForEach-Object {
                    $_.Trim()
                } |
                Sort-Object -Unique
        )

        $TargetRoles = @(
            $Group.Group.TargetRole |
                Where-Object {
                    -not [string]::IsNullOrWhiteSpace($_)
                } |
                ForEach-Object {
                    $_.Trim()
                } |
                Sort-Object -Unique
        )

        [pscustomobject]@{
            PSTypeName        = 'GB.Unifi.Firewall.PortGroup'
            Name              = $GroupName
            Description       = "GB.Unifi managed port group for $($FirstRow.Service) over $Protocol"
            Service           = $FirstRow.Service.Trim()
            Protocol          = $Protocol
            Ports             = $Ports
            PortExpression    = $Ports -join ','
            PortCount         = $Ports.Count
            Functions         = $Functions
            Categories        = $Categories
            Requirements      = $Requirements
            TargetRoles       = $TargetRoles
            SplitByTargetRole = [bool]$Group.SplitByRole
            SourceRows        = $Group.Count
            SourcePath        = $ResolvedPath
            ManagedBy         = 'GB.Unifi'
            GeneratedAt       = [datetime]::UtcNow
        }

    }

    return @(
        $Results |
            Sort-Object Name
    )
}