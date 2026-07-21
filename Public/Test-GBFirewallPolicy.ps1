function Test-GBFirewallPolicy {
    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$Path = (
            Join-Path `
                -Path $PSScriptRoot `
                -ChildPath '..\Resources\Firewall\Source\FirewallPolicy.csv'
        )
    )

    $ResolvedPath = [System.IO.Path]::GetFullPath($Path)

    if (-not (Test-Path -LiteralPath $ResolvedPath -PathType Leaf)) {
        throw "Firewall policy file not found: $ResolvedPath"
    }

    $Policy = Import-Csv -LiteralPath $ResolvedPath

    if (-not $Policy -or $Policy.Count -eq 0) {
        throw "Firewall policy file is empty: $ResolvedPath"
    }

    $ExpectedHeaders = @(
        'Service'
        'Function'
        'Category'
        'Protocol'
        'PortOrType'
        'TargetRole'
        'AllowedSource'
        'DestinationGroup'
        'Requirement'
        'Notes'
    )

    $ActualHeaders = @(
        $Policy[0].PSObject.Properties.Name
    )

    $ValidProtocols = @(
        'TCP'
        'UDP'
        'ICMP'
    )

    $ValidRequirements = @(
        'Mandatory'
        'Recommended'
        'Optional'
        'Conditional'
        'Deprecated'
    )

    $ValidTargetRoles = @(
        'DomainController'
        'RDSServer'
        'FileServer'
        'PrintServer'
        'ApplicationServer'
    )

    $ValidationErrors = [System.Collections.Generic.List[string]]::new()

    $HeaderDifferences = Compare-Object `
        -ReferenceObject $ExpectedHeaders `
        -DifferenceObject $ActualHeaders

    foreach ($Difference in $HeaderDifferences) {
        $ValidationErrors.Add(
            "Header difference detected: '$($Difference.InputObject)' [$($Difference.SideIndicator)]"
        )
    }

    for ($Index = 0; $Index -lt $Policy.Count; $Index++) {

        $Row = $Policy[$Index]
        $LineNumber = $Index + 2

        foreach ($RequiredField in @(
            'Service'
            'Function'
            'Category'
            'Protocol'
            'PortOrType'
            'TargetRole'
            'AllowedSource'
            'DestinationGroup'
            'Requirement'
        )) {
            if ([string]::IsNullOrWhiteSpace($Row.$RequiredField)) {
                $ValidationErrors.Add(
                    "Line ${LineNumber}: field '$RequiredField' is empty."
                )
            }
        }

        if ($Row.Protocol -notin $ValidProtocols) {
            $ValidationErrors.Add(
                "Line ${LineNumber}: invalid protocol '$($Row.Protocol)'."
            )
        }

        if ($Row.Requirement -notin $ValidRequirements) {
            $ValidationErrors.Add(
                "Line ${LineNumber}: invalid requirement '$($Row.Requirement)'."
            )
        }

        if ($Row.TargetRole -notin $ValidTargetRoles) {
            $ValidationErrors.Add(
                "Line ${LineNumber}: invalid target role '$($Row.TargetRole)'."
            )
        }

        if ($Row.Protocol -in @('TCP', 'UDP')) {

            if (
                $Row.PortOrType -notmatch
                '^(?:[1-9][0-9]{0,4})(?:-(?:[1-9][0-9]{0,4}))?$'
            ) {
                $ValidationErrors.Add(
                    "Line ${LineNumber}: invalid port or range '$($Row.PortOrType)'."
                )
            }
            else {
                $Parts = $Row.PortOrType -split '-'

                foreach ($Part in $Parts) {
                    if ([int]$Part -gt 65535) {
                        $ValidationErrors.Add(
                            "Line ${LineNumber}: port '$Part' exceeds 65535."
                        )
                    }
                }

                if (
                    $Parts.Count -eq 2 -and
                    [int]$Parts[0] -gt [int]$Parts[1]
                ) {
                    $ValidationErrors.Add(
                        "Line ${LineNumber}: invalid range '$($Row.PortOrType)'."
                    )
                }
            }
        }

        if (
            $Row.Protocol -eq 'ICMP' -and
            $Row.PortOrType -notin @(
                'EchoRequest'
                'EchoReply'
            )
        ) {
            $ValidationErrors.Add(
                "Line ${LineNumber}: unsupported ICMP type '$($Row.PortOrType)'."
            )
        }
    }

    $DuplicateRows = $Policy |
        Group-Object `
            Service,
            Protocol,
            PortOrType,
            TargetRole,
            AllowedSource,
            DestinationGroup |
        Where-Object {
            $_.Count -gt 1
        }

    foreach ($Duplicate in $DuplicateRows) {
        $ValidationErrors.Add(
            "Duplicate policy entry detected: $($Duplicate.Name)"
        )
    }

    [pscustomobject]@{
        Path            = $ResolvedPath
        RowCount        = $Policy.Count
        IsValid         = ($ValidationErrors.Count -eq 0)
        ErrorCount      = $ValidationErrors.Count
        ValidationErrors = @($ValidationErrors)
    }
}