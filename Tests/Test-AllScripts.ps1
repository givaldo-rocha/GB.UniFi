#Requires -Version 7.0

<#
.SYNOPSIS
    Executa validação completa dos scripts do projeto GB.Unifi.

.DESCRIPTION
    Verifica:

    - Sintaxe de arquivos PowerShell;
    - Manifesto do módulo;
    - Importação do módulo;
    - Funções exportadas;
    - PSScriptAnalyzer;
    - Funções ainda não implementadas;
    - Smoke tests read-only;
    - Integridade básica dos recursos do firewall.

    Este teste não executa alterações em gateways UniFi.

.NOTES
    Projeto: GB.Unifi
    Operação: Read-only
#>

[CmdletBinding()]
param (
    [Parameter()]
    [string]$ProjectRoot = (
        Split-Path -Parent $PSScriptRoot
    ),

    [Parameter()]
    [switch]$SkipScriptAnalyzer
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# -----------------------------------------------------------------------------
# Inicialização
# -----------------------------------------------------------------------------

$ProjectRoot = [System.IO.Path]::GetFullPath($ProjectRoot)

$ManifestPath = Join-Path `
    -Path $ProjectRoot `
    -ChildPath 'GB.Unifi.psd1'

$ReportsRoot = Join-Path `
    -Path $ProjectRoot `
    -ChildPath 'Reports'

if (-not (Test-Path -LiteralPath $ReportsRoot -PathType Container)) {
    New-Item `
        -Path $ReportsRoot `
        -ItemType Directory `
        -Force |
        Out-Null
}

$Timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'

$ReportPath = Join-Path `
    -Path $ReportsRoot `
    -ChildPath "FullScriptValidation-$Timestamp.txt"

$Results = [System.Collections.Generic.List[object]]::new()

function Add-GBTestResult {

    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]$Category,

        [Parameter(Mandatory)]
        [string]$Test,

        [Parameter(Mandatory)]
        [ValidateSet(
            'PASS',
            'FAIL',
            'WARN',
            'SKIP',
            'INFO'
        )]
        [string]$Status,

        [Parameter()]
        [AllowEmptyString()]
        [string]$Message = ''
    )

    $Results.Add(
        [pscustomobject]@{
            Timestamp = Get-Date
            Category  = $Category
            Test      = $Test
            Status    = $Status
            Message   = $Message
        }
    )
}

Write-Host ''
Write-Host '============================================================'
Write-Host ' GB.Unifi - Full Script Validation'
Write-Host '============================================================'
Write-Host "Project root : $ProjectRoot"
Write-Host "PowerShell   : $($PSVersionTable.PSVersion)"
Write-Host ''

# -----------------------------------------------------------------------------
# Teste 1: Estrutura mínima do projeto
# -----------------------------------------------------------------------------

$RequiredPaths = @(
    'GB.Unifi.psd1'
    'GB.Unifi.psm1'
    'Classes'
    'Private'
    'Public'
    'Resources'
    'Tests'
)

foreach ($RelativePath in $RequiredPaths) {

    $RequiredPath = Join-Path `
        -Path $ProjectRoot `
        -ChildPath $RelativePath

    if (Test-Path -LiteralPath $RequiredPath) {

        Add-GBTestResult `
            -Category 'ProjectStructure' `
            -Test $RelativePath `
            -Status PASS `
            -Message 'Path found.'
    }
    else {

        Add-GBTestResult `
            -Category 'ProjectStructure' `
            -Test $RelativePath `
            -Status FAIL `
            -Message "Required path not found: $RequiredPath"
    }
}

# -----------------------------------------------------------------------------
# Teste 2: Descobrir todos os scripts
# -----------------------------------------------------------------------------

$PowerShellFiles = @(
    Get-ChildItem `
        -LiteralPath $ProjectRoot `
        -Recurse `
        -File |
        Where-Object {
            $_.Extension -in @(
                '.ps1',
                '.psm1',
                '.psd1'
            )
        } |
        Where-Object {
            $_.FullName -notmatch '[\\/]\.git[\\/]'
        } |
        Where-Object {
            $_.Name -notlike '*.bak'
        } |
        Sort-Object FullName
)

Add-GBTestResult `
    -Category 'Discovery' `
    -Test 'PowerShell files discovered' `
    -Status INFO `
    -Message "$($PowerShellFiles.Count) files found."

# -----------------------------------------------------------------------------
# Teste 3: Parser de todos os arquivos
# -----------------------------------------------------------------------------

foreach ($File in $PowerShellFiles) {

    $Tokens = $null
    $ParserErrors = $null

    try {

        [void][System.Management.Automation.Language.Parser]::ParseFile(
            $File.FullName,
            [ref]$Tokens,
            [ref]$ParserErrors
        )

        if ($ParserErrors.Count -eq 0) {

            Add-GBTestResult `
                -Category 'Parser' `
                -Test $File.FullName `
                -Status PASS `
                -Message 'No syntax errors.'
        }
        else {

            $ErrorMessage = @(
                $ParserErrors |
                    ForEach-Object {
                        'Line {0}, Column {1}: {2}' -f `
                            $_.Extent.StartLineNumber,
                            $_.Extent.StartColumnNumber,
                            $_.Message
                    }
            ) -join ' | '

            Add-GBTestResult `
                -Category 'Parser' `
                -Test $File.FullName `
                -Status FAIL `
                -Message $ErrorMessage
        }
    }
    catch {

        Add-GBTestResult `
            -Category 'Parser' `
            -Test $File.FullName `
            -Status FAIL `
            -Message $_.Exception.Message
    }
}

# -----------------------------------------------------------------------------
# Teste 4: Manifesto
# -----------------------------------------------------------------------------

try {

    $Manifest = Test-ModuleManifest `
        -Path $ManifestPath `
        -ErrorAction Stop

    Add-GBTestResult `
        -Category 'Manifest' `
        -Test 'Test-ModuleManifest' `
        -Status PASS `
        -Message "Version: $($Manifest.Version)"
}
catch {

    Add-GBTestResult `
        -Category 'Manifest' `
        -Test 'Test-ModuleManifest' `
        -Status FAIL `
        -Message $_.Exception.Message
}

# -----------------------------------------------------------------------------
# Teste 5: Importação do módulo
# -----------------------------------------------------------------------------

try {

    Remove-Module `
        -Name GB.Unifi `
        -Force `
        -ErrorAction SilentlyContinue

    Import-Module `
        -Name $ManifestPath `
        -Force `
        -ErrorAction Stop

    Add-GBTestResult `
        -Category 'Module' `
        -Test 'Import-Module' `
        -Status PASS `
        -Message 'Module imported successfully.'
}
catch {

    Add-GBTestResult `
        -Category 'Module' `
        -Test 'Import-Module' `
        -Status FAIL `
        -Message $_.Exception.Message
}

$LoadedModule = Get-Module -Name GB.Unifi

if ($null -ne $LoadedModule) {

    Add-GBTestResult `
        -Category 'Module' `
        -Test 'Module loaded in session' `
        -Status PASS `
        -Message $LoadedModule.Path
}
else {

    Add-GBTestResult `
        -Category 'Module' `
        -Test 'Module loaded in session' `
        -Status FAIL `
        -Message 'GB.Unifi was not found in the current session.'
}

# -----------------------------------------------------------------------------
# Teste 6: Funções exportadas
# -----------------------------------------------------------------------------

$ExportedCommands = @(
    Get-Command `
        -Module GB.Unifi `
        -CommandType Function `
        -ErrorAction SilentlyContinue |
        Sort-Object Name
)

if ($ExportedCommands.Count -gt 0) {

    Add-GBTestResult `
        -Category 'Exports' `
        -Test 'Exported command count' `
        -Status PASS `
        -Message "$($ExportedCommands.Count) commands exported."

    foreach ($Command in $ExportedCommands) {

        Add-GBTestResult `
            -Category 'Exports' `
            -Test $Command.Name `
            -Status PASS `
            -Message 'Public command exported.'
    }
}
else {

    Add-GBTestResult `
        -Category 'Exports' `
        -Test 'Exported command count' `
        -Status FAIL `
        -Message 'No public functions were exported.'
}

# -----------------------------------------------------------------------------
# Teste 7: Detectar placeholders públicos
# -----------------------------------------------------------------------------

$PublicRoot = Join-Path `
    -Path $ProjectRoot `
    -ChildPath 'Public'

$PublicScripts = @(
    Get-ChildItem `
        -LiteralPath $PublicRoot `
        -Filter '*.ps1' `
        -File |
        Sort-Object Name
)

foreach ($PublicScript in $PublicScripts) {

    $Content = Get-Content `
        -LiteralPath $PublicScript.FullName `
        -Raw

    if (
        $Content -match 'NotImplementedException' -or
        $Content -match 'has not been implemented yet'
    ) {

        Add-GBTestResult `
            -Category 'Implementation' `
            -Test $PublicScript.BaseName `
            -Status SKIP `
            -Message 'Placeholder detected. Function was not executed.'
    }
    else {

        Add-GBTestResult `
            -Category 'Implementation' `
            -Test $PublicScript.BaseName `
            -Status PASS `
            -Message 'No placeholder marker detected.'
    }
}

# -----------------------------------------------------------------------------
# Teste 8: PSScriptAnalyzer
# -----------------------------------------------------------------------------

if ($SkipScriptAnalyzer) {

    Add-GBTestResult `
        -Category 'PSScriptAnalyzer' `
        -Test 'Full project analysis' `
        -Status SKIP `
        -Message 'Skipped by parameter.'
}
else {

    $AnalyzerModule = Get-Module `
        -ListAvailable `
        -Name PSScriptAnalyzer |
        Select-Object -First 1

    if ($null -eq $AnalyzerModule) {

        Add-GBTestResult `
            -Category 'PSScriptAnalyzer' `
            -Test 'Module availability' `
            -Status FAIL `
            -Message 'PSScriptAnalyzer is not installed.'
    }
    else {

        $AnalyzerSettingsPath = Join-Path `
            -Path $ProjectRoot `
            -ChildPath 'PSScriptAnalyzerSettings.psd1'

        try {

            $AnalyzerParameters = @{
                Path        = $ProjectRoot
                Recurse     = $true
                ErrorAction = 'Stop'
            }

            if (
                Test-Path `
                    -LiteralPath $AnalyzerSettingsPath `
                    -PathType Leaf
            ) {
                $AnalyzerParameters.Settings = $AnalyzerSettingsPath
            }

            $AnalyzerResults = @(
                Invoke-ScriptAnalyzer @AnalyzerParameters
            )

            if ($AnalyzerResults.Count -eq 0) {

                Add-GBTestResult `
                    -Category 'PSScriptAnalyzer' `
                    -Test 'Full project analysis' `
                    -Status PASS `
                    -Message 'No findings.'
            }
            else {

                foreach ($Finding in $AnalyzerResults) {

                    $Status = switch ($Finding.Severity.ToString()) {
                        'Error'   { 'FAIL' }
                        'Warning' { 'WARN' }
                        default   { 'INFO' }
                    }

                    $FindingMessage = '{0}:{1} - {2}' -f `
                        $Finding.ScriptName,
                        $Finding.Line,
                        $Finding.Message

                    Add-GBTestResult `
                        -Category 'PSScriptAnalyzer' `
                        -Test $Finding.RuleName `
                        -Status $Status `
                        -Message $FindingMessage
                }
            }
        }
        catch {

            Add-GBTestResult `
                -Category 'PSScriptAnalyzer' `
                -Test 'Full project analysis' `
                -Status FAIL `
                -Message $_.Exception.Message
        }
    }
}

# -----------------------------------------------------------------------------
# Teste 9: FirewallPolicy.csv
# -----------------------------------------------------------------------------

$FirewallPolicyPath = Join-Path `
    -Path $ProjectRoot `
    -ChildPath 'Resources\Firewall\Source\FirewallPolicy.csv'

if (Test-Path -LiteralPath $FirewallPolicyPath -PathType Leaf) {

    try {

        $PolicyValidation = Test-GBFirewallPolicy `
            -Path $FirewallPolicyPath

        if ($PolicyValidation.IsValid) {

            Add-GBTestResult `
                -Category 'FirewallPolicy' `
                -Test 'Test-GBFirewallPolicy' `
                -Status PASS `
                -Message "Rows validated: $($PolicyValidation.TotalRows)"
        }
        else {

            $ValidationErrors = @(
                $PolicyValidation.ValidationErrors |
                    ForEach-Object {
                        "Row $($_.Row): $($_.Message)"
                    }
            ) -join ' | '

            Add-GBTestResult `
                -Category 'FirewallPolicy' `
                -Test 'Test-GBFirewallPolicy' `
                -Status FAIL `
                -Message $ValidationErrors
        }
    }
    catch {

        Add-GBTestResult `
            -Category 'FirewallPolicy' `
            -Test 'Test-GBFirewallPolicy' `
            -Status FAIL `
            -Message $_.Exception.Message
    }
}
else {

    Add-GBTestResult `
        -Category 'FirewallPolicy' `
        -Test 'FirewallPolicy.csv exists' `
        -Status WARN `
        -Message "File not found: $FirewallPolicyPath"
}

# -----------------------------------------------------------------------------
# Teste 10: Get-GBPortGroup
# -----------------------------------------------------------------------------

$GetPortGroupCommand = Get-Command `
    -Name Get-GBPortGroup `
    -Module GB.Unifi `
    -ErrorAction SilentlyContinue

if ($null -ne $GetPortGroupCommand) {

    try {

        $PortGroups = @(
            Get-GBPortGroup `
                -Path $FirewallPolicyPath
        )

        if ($PortGroups.Count -gt 0) {

            $InvalidGroups = @(
                $PortGroups |
                    Where-Object {
                        [string]::IsNullOrWhiteSpace($_.Name) -or
                        [string]::IsNullOrWhiteSpace($_.Protocol) -or
                        $null -eq $_.Ports -or
                        $_.Ports.Count -eq 0
                    }
            )

            if ($InvalidGroups.Count -eq 0) {

                Add-GBTestResult `
                    -Category 'PortGroups' `
                    -Test 'Get-GBPortGroup' `
                    -Status PASS `
                    -Message "$($PortGroups.Count) valid groups generated."
            }
            else {

                Add-GBTestResult `
                    -Category 'PortGroups' `
                    -Test 'Get-GBPortGroup' `
                    -Status FAIL `
                    -Message "$($InvalidGroups.Count) invalid groups found."
            }
        }
        else {

            Add-GBTestResult `
                -Category 'PortGroups' `
                -Test 'Get-GBPortGroup' `
                -Status WARN `
                -Message 'No port groups were generated.'
        }
    }
    catch {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'Get-GBPortGroup' `
            -Status FAIL `
            -Message $_.Exception.Message
    }
}
else {

    Add-GBTestResult `
        -Category 'PortGroups' `
        -Test 'Get-GBPortGroup command' `
        -Status FAIL `
        -Message 'Command is not exported.'
}

# -----------------------------------------------------------------------------
# Teste 11: Testes de filtros do Get-GBPortGroup
# -----------------------------------------------------------------------------

try {

    $TcpGroups = @(
        Get-GBPortGroup `
            -Path $FirewallPolicyPath `
            -Protocol TCP
    )

    $InvalidTcpGroups = @(
        $TcpGroups |
            Where-Object {
                $_.Protocol -ne 'TCP'
            }
    )

    if ($InvalidTcpGroups.Count -eq 0) {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'TCP filter' `
            -Status PASS `
            -Message "$($TcpGroups.Count) TCP groups returned."
    }
    else {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'TCP filter' `
            -Status FAIL `
            -Message "$($InvalidTcpGroups.Count) non-TCP groups returned."
    }
}
catch {

    Add-GBTestResult `
        -Category 'PortGroups' `
        -Test 'TCP filter' `
        -Status FAIL `
        -Message $_.Exception.Message
}

try {

    $UdpGroups = @(
        Get-GBPortGroup `
            -Path $FirewallPolicyPath `
            -Protocol UDP
    )

    $InvalidUdpGroups = @(
        $UdpGroups |
            Where-Object {
                $_.Protocol -ne 'UDP'
            }
    )

    if ($InvalidUdpGroups.Count -eq 0) {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'UDP filter' `
            -Status PASS `
            -Message "$($UdpGroups.Count) UDP groups returned."
    }
    else {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'UDP filter' `
            -Status FAIL `
            -Message "$($InvalidUdpGroups.Count) non-UDP groups returned."
    }
}
catch {

    Add-GBTestResult `
        -Category 'PortGroups' `
        -Test 'UDP filter' `
        -Status FAIL `
        -Message $_.Exception.Message
}

# -----------------------------------------------------------------------------
# Teste 12: Integridade dos grupos
# -----------------------------------------------------------------------------

try {

    $AllPortGroups = @(
        Get-GBPortGroup `
            -Path $FirewallPolicyPath
    )

    $DuplicateNames = @(
        $AllPortGroups |
            Group-Object Name |
            Where-Object {
                $_.Count -gt 1
            }
    )

    if ($DuplicateNames.Count -eq 0) {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'Unique group names' `
            -Status PASS `
            -Message 'No duplicate names found.'
    }
    else {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'Unique group names' `
            -Status FAIL `
            -Message (
                $DuplicateNames.Name -join ', '
            )
    }

    $DuplicatePorts = @(
        foreach ($PortGroup in $AllPortGroups) {

            $Duplicates = @(
                $PortGroup.Ports |
                    Group-Object |
                    Where-Object {
                        $_.Count -gt 1
                    }
            )

            if ($Duplicates.Count -gt 0) {

                [pscustomobject]@{
                    Name       = $PortGroup.Name
                    Duplicates = $Duplicates.Name -join ', '
                }
            }
        }
    )

    if ($DuplicatePorts.Count -eq 0) {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'Unique ports per group' `
            -Status PASS `
            -Message 'No duplicate ports found.'
    }
    else {

        Add-GBTestResult `
            -Category 'PortGroups' `
            -Test 'Unique ports per group' `
            -Status FAIL `
            -Message (
                $DuplicatePorts |
                    ForEach-Object {
                        "$($_.Name): $($_.Duplicates)"
                    } |
                    Out-String
            )
    }
}
catch {

    Add-GBTestResult `
        -Category 'PortGroups' `
        -Test 'Port-group integrity' `
        -Status FAIL `
        -Message $_.Exception.Message
}

# -----------------------------------------------------------------------------
# Resumo
# -----------------------------------------------------------------------------

$Summary = $Results |
    Group-Object Status |
    Sort-Object Name |
    ForEach-Object {
        [pscustomobject]@{
            Status = $_.Name
            Count  = $_.Count
        }
    }

$FailedTests = @(
    $Results |
        Where-Object {
            $_.Status -eq 'FAIL'
        }
)

$WarningTests = @(
    $Results |
        Where-Object {
            $_.Status -eq 'WARN'
        }
)

$ReportContent = & {

    'GB.Unifi - Full Script Validation'
    "Generated at : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    "Project root : $ProjectRoot"
    "PowerShell   : $($PSVersionTable.PSVersion)"
    ''
    '=' * 120
    'SUMMARY'
    '=' * 120

    $Summary |
        Format-Table -AutoSize |
        Out-String

    '=' * 120
    'DETAILED RESULTS'
    '=' * 120

    $Results |
        Sort-Object Category, Test |
        Format-Table `
            -Property Timestamp, Category, Test, Status, Message `
            -Wrap `
            -AutoSize |
        Out-String

    '=' * 120
    'EXPORTED COMMANDS'
    '=' * 120

    $ExportedCommands |
        Select-Object Name, CommandType, Version, Source |
        Format-Table -AutoSize |
        Out-String
}

$ReportContent |
    Set-Content `
        -LiteralPath $ReportPath `
        -Encoding utf8NoBOM

Write-Host ''
Write-Host '============================================================'
Write-Host ' SUMMARY'
Write-Host '============================================================'

$Summary |
    Format-Table -AutoSize

Write-Host "Report: $ReportPath"
Write-Host ''

if ($FailedTests.Count -gt 0) {

    Write-Host 'Validation completed with failures.' `
        -ForegroundColor Red

    exit 1
}

if ($WarningTests.Count -gt 0) {

    Write-Host 'Validation completed with warnings.' `
        -ForegroundColor Yellow

    exit 0
}

Write-Host 'Validation completed successfully.' `
    -ForegroundColor Green

exit 0