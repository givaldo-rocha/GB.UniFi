# ============================================================================
# GB.Unifi Framework
# ============================================================================
#
# File.............: GB.Unifi.psm1
# Description......: Enterprise Module Loader
# Author...........: Grupo Brandão - Tecnologia da Informação
# Module...........: GB.Unifi
# Version..........: 0.1.0
# PowerShell.......: 7.0+
#
# ----------------------------------------------------------------------------
#
# RESPONSIBILITIES
#
#   - Establish the module runtime context
#   - Load the bootstrap engine
#   - Load framework classes
#   - Load private framework components
#   - Load public commands
#   - Export the public API
#   - Initialize framework runtime diagnostics
#
# ----------------------------------------------------------------------------
#
# IMPORTANT
#
# Files are dot-sourced directly from module script scope.
#
# Do not move file loading into a function. Scripts dot-sourced inside a
# function are loaded into that function scope and may disappear when the
# function returns.
#
# ============================================================================

Set-StrictMode -Version Latest

$ErrorActionPreference = 'Stop'

# ============================================================================
#region Module Runtime Context
# ============================================================================

$script:GBModuleRoot = $PSScriptRoot

$script:GBBootstrap = [ordered]@{

    Framework         = 'GB.Unifi'
    Version           = '0.1.0'
    PowerShellVersion = $PSVersionTable.PSVersion.ToString()
    ModuleRoot        = $script:GBModuleRoot

    StartTime         = Get-Date
    EndTime           = $null
    DurationMs        = 0

    LoadedFolders     = 0
    LoadedFiles       = 0
    LoadedLayers      = @()
    LastLoadedLayer   = $null

    ExportedCmdlets   = @()

    Status            = 'Initializing'
    LastError         = $null
}

#endregion Module Runtime Context

# ============================================================================
#region Internal Loader Helpers
# ============================================================================

function Write-GBModuleLoaderVerbose {

    param (
        [Parameter(Mandatory)]
        [string]$Message
    )

    Write-Verbose "[GB.Unifi Loader] $Message"
}

#endregion Internal Loader Helpers

try {

    # ========================================================================
    # Bootstrap Engine
    #
    # Bootstrap.ps1 defines diagnostic and runtime initialization functions.
    # It does not load framework layers.
    # ========================================================================

    $BootstrapFile = Join-Path `
        -Path $script:GBModuleRoot `
        -ChildPath 'Private\Core\Bootstrap.ps1'

    if (-not (Test-Path -LiteralPath $BootstrapFile -PathType Leaf)) {
        throw "Bootstrap engine not found: $BootstrapFile"
    }

    Write-GBModuleLoaderVerbose `
        -Message "Loading bootstrap engine: $BootstrapFile"

    . $BootstrapFile

    $script:GBBootstrap.LoadedFiles++

    # ========================================================================
    # Class Layers
    #
    # Classes must be loaded before private scripts that declare parameters,
    # properties, return values, or variables using framework types.
    # ========================================================================

    $ClassLayers = @(
        'Classes\Enums'
        'Classes\Exceptions'
        'Classes\Models'
        'Classes\DTO'
        'Classes\Configuration'
        'Classes\Session'
        'Classes\Tools'
    )

    foreach ($RelativeLayer in $ClassLayers) {

        $LayerPath = Join-Path `
            -Path $script:GBModuleRoot `
            -ChildPath $RelativeLayer

        if (-not (Test-Path -LiteralPath $LayerPath -PathType Container)) {
            Write-GBModuleLoaderVerbose `
                -Message "Optional class layer not found: $RelativeLayer"

            continue
        }

        $Files = @(
            Get-ChildItem `
                -LiteralPath $LayerPath `
                -Filter '*.ps1' `
                -File `
                -ErrorAction Stop |
            Sort-Object Name
        )

        Write-GBModuleLoaderVerbose `
            -Message "Loading class layer: $RelativeLayer [$($Files.Count) file(s)]"

        foreach ($File in $Files) {

            Write-GBModuleLoaderVerbose `
                -Message "Loading class file: $($File.Name)"

            . $File.FullName

            $script:GBBootstrap.LoadedFiles++
        }

        $script:GBBootstrap.LoadedFolders++
        $script:GBBootstrap.LoadedLayers += $RelativeLayer
        $script:GBBootstrap.LastLoadedLayer = $RelativeLayer
    }

    # ========================================================================
    # Required Class Validation
    #
    # Runtime type resolution avoids parsing problems caused by literal class
    # references inside this module loader.
    # ========================================================================

    $RequiredClassNames = @(
        'GBConfiguration'
    )

    foreach ($ClassName in $RequiredClassNames) {

        $ResolvedType = $ClassName -as [type]

        if ($null -eq $ResolvedType) {
            throw "Required framework class was not loaded: $ClassName"
        }
    }

    # ========================================================================
    # Private Framework Layers
    #
    # Bootstrap.ps1 is excluded because it was loaded explicitly above.
    # ========================================================================

    $PrivateLayers = @(
        'Private\Core'
        'Private\Internal'
        'Private\Providers'
        'Private\Builders'
        'Private\Services'
        'Private\Export'
    )

    foreach ($RelativeLayer in $PrivateLayers) {

        $LayerPath = Join-Path `
            -Path $script:GBModuleRoot `
            -ChildPath $RelativeLayer

        if (-not (Test-Path -LiteralPath $LayerPath -PathType Container)) {
            throw "Required framework layer not found: $RelativeLayer"
        }

        $Files = @(
            Get-ChildItem `
                -LiteralPath $LayerPath `
                -Filter '*.ps1' `
                -File `
                -ErrorAction Stop |
            Where-Object {
                -not (
                    $RelativeLayer -eq 'Private\Core' -and
                    $_.Name -eq 'Bootstrap.ps1'
                )
            } |
            Sort-Object Name
        )

        Write-GBModuleLoaderVerbose `
            -Message "Loading private layer: $RelativeLayer [$($Files.Count) file(s)]"

        foreach ($File in $Files) {

            Write-GBModuleLoaderVerbose `
                -Message "Loading private file: $($File.Name)"

            . $File.FullName

            $script:GBBootstrap.LoadedFiles++
        }

        $script:GBBootstrap.LoadedFolders++
        $script:GBBootstrap.LoadedLayers += $RelativeLayer
        $script:GBBootstrap.LastLoadedLayer = $RelativeLayer
    }

    # ========================================================================
    # Public API
    # ========================================================================

    $PublicPath = Join-Path `
        -Path $script:GBModuleRoot `
        -ChildPath 'Public'

    if (-not (Test-Path -LiteralPath $PublicPath -PathType Container)) {
        throw "Public framework layer not found: $PublicPath"
    }

    $PublicFiles = @(
        Get-ChildItem `
            -LiteralPath $PublicPath `
            -Filter '*.ps1' `
            -File `
            -ErrorAction Stop |
        Sort-Object Name
    )

    if ($PublicFiles.Count -eq 0) {
        throw "No public PowerShell files were found: $PublicPath"
    }

    $PublicFunctions = [System.Collections.Generic.List[string]]::new()

    Write-GBModuleLoaderVerbose `
        -Message "Loading public API [$($PublicFiles.Count) file(s)]"

    foreach ($File in $PublicFiles) {

        Write-GBModuleLoaderVerbose `
            -Message "Loading public file: $($File.Name)"

        . $File.FullName

        $script:GBBootstrap.LoadedFiles++

        $ExpectedFunctionName = $File.BaseName

        $LoadedCommand = Get-Command `
            -Name $ExpectedFunctionName `
            -CommandType Function `
            -ErrorAction SilentlyContinue

        if ($null -eq $LoadedCommand) {
            throw @"
Public function was not found after loading its file.

File

    $($File.FullName)

Expected function

    $ExpectedFunctionName
"@
        }

        if ($ExpectedFunctionName -notin $PublicFunctions) {
            $PublicFunctions.Add($ExpectedFunctionName)
        }
    }

    $script:GBBootstrap.LoadedFolders++
    $script:GBBootstrap.LoadedLayers += 'Public'
    $script:GBBootstrap.LastLoadedLayer = 'Public'

    # ========================================================================
    # Public API Export
    # ========================================================================

    $FunctionsToExport = @(
        $PublicFunctions |
            Sort-Object -Unique
    )

    if ($FunctionsToExport.Count -eq 0) {
        throw 'No public functions were identified for export.'
    }

    Export-ModuleMember `
        -Function $FunctionsToExport

    $script:GBBootstrap.ExportedCmdlets = $FunctionsToExport

    # ========================================================================
    # Runtime Initialization
    # ========================================================================

    $InitializeCommand = Get-Command `
        -Name 'Initialize-GBBootstrap' `
        -CommandType Function `
        -ErrorAction SilentlyContinue

    if ($null -eq $InitializeCommand) {
        throw 'Initialize-GBBootstrap was not loaded by Bootstrap.ps1.'
    }

    Initialize-GBBootstrap

    $script:GBBootstrap.EndTime = Get-Date

    $script:GBBootstrap.DurationMs = [Math]::Round(
        (
            $script:GBBootstrap.EndTime -
            $script:GBBootstrap.StartTime
        ).TotalMilliseconds,
        2
    )

    $script:GBBootstrap.Status = 'Initialized'
}
catch {

    $script:GBBootstrap.EndTime = Get-Date

    $script:GBBootstrap.DurationMs = [Math]::Round(
        (
            $script:GBBootstrap.EndTime -
            $script:GBBootstrap.StartTime
        ).TotalMilliseconds,
        2
    )

    $script:GBBootstrap.Status = 'Failed'
    $script:GBBootstrap.LastError = $_

    throw
}