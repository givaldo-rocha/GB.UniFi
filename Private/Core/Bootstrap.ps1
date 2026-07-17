# PARTE 01
#
# ============================================================================
# GB.Unifi Framework
# ============================================================================
#
# File.............: Bootstrap.ps1
# Description......: Framework Bootstrap Engine
# Author...........: Grupo Brandão - Tecnologia da Informação
# Module...........: GB.Unifi
# Version..........: 1.0.0
#
# ----------------------------------------------------------------------------
#
# This file contains the Bootstrap Engine responsible for initializing the
# entire GB.Unifi Framework.
#
# IMPORTANT
#
# This component MUST NEVER be executed directly.
#
# It is loaded exclusively by:
#
#     GB.Unifi.psm1
#
# ============================================================================
# Copyright (c) Grupo Brandão
# ============================================================================

# ============================================================================
# Bootstrap Protection
# ============================================================================

if (-not $script:GBBootstrap) {

    throw @"

Bootstrap.ps1 cannot be executed directly.

This component must be loaded by:

    GB.Unifi.psm1

"@

}

# ============================================================================
#region Private Helper Functions
# ============================================================================

<#
.SYNOPSIS
    Writes standardized Bootstrap messages.

.DESCRIPTION
    Centralizes all verbose output generated during Framework
    initialization.

.PARAMETER Message
    Text to be written.

.PARAMETER BlankLine
    Inserts an empty line before the message.

.NOTES
    Internal Framework Function.

#>

function Write-GBBootstrapMessage {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [string]
        $Message,

        [switch]
        $BlankLine

    )

    if ($BlankLine) {

        Write-Verbose ""

    }

    Write-Verbose $Message

}

#endregion Private Helper Functions

# ============================================================================
#region Bootstrap Banner
# ============================================================================

<#
.SYNOPSIS
    Displays the Framework banner.

.DESCRIPTION
    Writes general Framework information before initialization begins.

.NOTES
    Internal Framework Function.

#>

function Show-GBBootstrapBanner {

    [CmdletBinding()]
    param()

    Write-GBBootstrapMessage -BlankLine `
        -Message "==============================================================="

    Write-GBBootstrapMessage `
        -Message " GB.Unifi Enterprise Framework"

    Write-GBBootstrapMessage `
        -Message "==============================================================="

    Write-GBBootstrapMessage -BlankLine `
        -Message ("Framework...........: {0}" -f $script:GBBootstrap.Framework)

    Write-GBBootstrapMessage `
        -Message ("Version.............: {0}" -f $script:GBBootstrap.Version)

    Write-GBBootstrapMessage `
        -Message ("PowerShell..........: {0}" -f $script:GBBootstrap.PowerShellVersion)

    Write-GBBootstrapMessage `
        -Message ("Module Root.........: {0}" -f $script:GBBootstrap.ModuleRoot)

    Write-GBBootstrapMessage `
        -Message ("Execution Started...: {0}" -f $script:GBBootstrap.StartTime)

    Write-GBBootstrapMessage -BlankLine `
        -Message "Starting Framework Bootstrap..."

}

#endregion Bootstrap Banner

# PARTE 02
# ============================================================================
#region Import Framework Layer
# ============================================================================

<#
.SYNOPSIS
    Imports a Framework layer.

.DESCRIPTION
    Loads every PowerShell script (*.ps1) found in the specified
    Framework layer.

    Files are imported alphabetically to guarantee deterministic
    execution order.

.PARAMETER RelativePath
    Relative path from the Framework root.

.EXAMPLE

    Import-GBFolder "Private\Services"

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Import-GBFolder {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        $RelativePath

    )

    $Folder = Join-Path `
        -Path $script:GBBootstrap.ModuleRoot `
        -ChildPath $RelativePath

    if (-not (Test-Path -LiteralPath $Folder)) {

        throw "Framework layer not found: $RelativePath"

    }

    Write-GBBootstrapMessage -BlankLine `
        -Message ("Loading Layer........: {0}" -f $RelativePath)

    $Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

    $Files = @(

        Get-ChildItem `
            -LiteralPath $Folder `
            -Filter "*.ps1" `
            -File `
            -ErrorAction Stop |

        Sort-Object Name

    )

    foreach ($File in $Files) {

        Write-GBBootstrapMessage `
            -Message ("   -> {0}" -f $File.Name)

        try {

            . $File.FullName

            $script:GBBootstrap.LoadedFiles++

        }
        catch {

            throw @"

Framework bootstrap failed.

Layer

    $RelativePath

File

    $($File.Name)

Reason

    $($_.Exception.Message)

"@

        }

    }

    $Stopwatch.Stop()

    $script:GBBootstrap.LoadedFolders++

    return [PSCustomObject]@{

        LayerName = Split-Path $RelativePath -Leaf

        Layer = $RelativePath

        Folder = $Folder

        FileCount = $Files.Count

        Files = $Files

        Imported = $true

        ElapsedMilliseconds = [Math]::Round(
            $Stopwatch.Elapsed.TotalMilliseconds,
            2
        )

    }

}

#endregion Import Framework Layer

# PARTE 03
# ============================================================================
#region Public API Export
# ============================================================================

<#
.SYNOPSIS
    Exports the Framework Public API.

.DESCRIPTION
    Exports every cmdlet loaded from the Public layer.

    The list of cmdlets is obtained from the result returned by
    Import-GBFolder(), ensuring that only successfully loaded files
    are exported.

.PARAMETER PublicLayer
    Object returned by Import-GBFolder() for the Public layer.

.NOTES

    Internal Framework Function.

#>

function Export-GBPublicApi {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [ValidateNotNull()]
        [PSCustomObject]
        $PublicLayer

    )

    Write-GBBootstrapMessage -BlankLine `
        -Message "Exporting Public API..."

    $PublicCmdlets = @(
        $PublicLayer.Files |
        Select-Object -ExpandProperty BaseName
    )

    if ($PublicCmdlets.Count -eq 0) {

        throw @"

Framework bootstrap failed.

No public cmdlets were found for export.

"@

    }

    Export-ModuleMember -Function $PublicCmdlets

    $script:GBBootstrap.ExportedCmdlets = $PublicCmdlets

    Write-GBBootstrapMessage `
        -Message ("Exported Cmdlets....: {0}" -f $PublicCmdlets.Count)

    foreach ($Cmdlet in $PublicCmdlets) {

        Write-GBBootstrapMessage `
            -Message ("   -> {0}" -f $Cmdlet)

    }

}

#endregion region Public API Export

# ============================================================================
#region Runtime Validation
# ============================================================================

<#
.SYNOPSIS
    Validates Framework initialization.

.DESCRIPTION
    Executes a series of consistency checks after all Framework
    layers have been successfully loaded.

.NOTES

    Internal Framework Function.

#>

function Test-GBBootstrap {

    [CmdletBinding()]
    param()

    Write-GBBootstrapMessage -BlankLine `
        -Message "Performing Runtime Validation..."

    if ($script:GBBootstrap.LoadedFolders -eq 0) {

        throw "No Framework layers were loaded."

    }

    if ($script:GBBootstrap.LoadedFiles -eq 0) {

        throw "No Framework files were loaded."

    }

    if ($script:GBBootstrap.LoadedLayers.Count -eq 0) {

        throw "No Framework layers were initialized."

    }

    if ($script:GBBootstrap.ExportedCmdlets.Count -eq 0) {

        throw "No public cmdlets were exported."

    }

    Write-GBBootstrapMessage `
        -Message "Runtime validation completed successfully."

}

#endregion Runtime Validation

# PARTE 04
# ============================================================================
#region Bootstrap Diagnostics
# ============================================================================

<#
.SYNOPSIS
    Returns Bootstrap information.

.DESCRIPTION
    Creates a snapshot containing all Framework bootstrap information.

.NOTES

    Internal Framework Function.

#>

function Get-GBBootstrapInformation {

    [CmdletBinding()]
    param()

    return [PSCustomObject]@{

        Framework          = $script:GBBootstrap.Framework

        Version            = $script:GBBootstrap.Version

        Status             = $script:GBBootstrap.Status

        PowerShellVersion  = $script:GBBootstrap.PowerShellVersion

        ModuleRoot         = $script:GBBootstrap.ModuleRoot

        StartTime          = $script:GBBootstrap.StartTime

        EndTime            = $script:GBBootstrap.EndTime

        DurationMs         = $script:GBBootstrap.DurationMs

        LoadedFolders      = $script:GBBootstrap.LoadedFolders

        LoadedFiles        = $script:GBBootstrap.LoadedFiles

        LoadedLayers       = $script:GBBootstrap.LoadedLayers

        LastLoadedLayer    = $script:GBBootstrap.LastLoadedLayer

        LastError          = $script:GBBootstrap.LastError

        ExportedCmdlets    = $script:GBBootstrap.ExportedCmdlets

        FrameworkUptime    = if ($script:GBBootstrap.EndTime) {

                                $script:GBBootstrap.EndTime -
                                $script:GBBootstrap.StartTime

                            }
                            else {

                                $null

                                }
                            }

}

#endregion Bootstrap Diagnostics

# ============================================================================
#region Bootstrap Statistics
# ============================================================================

<#
.SYNOPSIS
    Generates Bootstrap statistics.

.DESCRIPTION
    Writes a summary of the Framework initialization process.

.PARAMETER LayerResults

    Collection returned by Import-GBFolder().

.NOTES

    Internal Framework Function.

#>

function Write-GBBootstrapStatistics {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [System.Collections.Generic.List[object]]
        $LayerResults

    )

    $script:GBBootstrap.EndTime = Get-Date

    $script:GBBootstrap.DurationMs = [Math]::Round(

        (
            $script:GBBootstrap.EndTime -
            $script:GBBootstrap.StartTime
        ).TotalMilliseconds,

        2

    )

    Write-GBBootstrapMessage -BlankLine `
        -Message "==============================================================="

    Write-GBBootstrapMessage `
        -Message " Bootstrap Statistics"

    Write-GBBootstrapMessage `
        -Message "==============================================================="

    Write-GBBootstrapMessage `
        -Message ("Framework...........: {0}" -f $script:GBBootstrap.Framework)

    Write-GBBootstrapMessage `
        -Message ("Version.............: {0}" -f $script:GBBootstrap.Version)

    Write-GBBootstrapMessage `
        -Message ("Status..............: {0}" -f $script:GBBootstrap.Status)

    Write-GBBootstrapMessage `
        -Message ("Loaded Layers.......: {0}" -f $script:GBBootstrap.LoadedLayers.Count)

    Write-GBBootstrapMessage `
        -Message ("Loaded Folders......: {0}" -f $script:GBBootstrap.LoadedFolders)

    Write-GBBootstrapMessage `
        -Message ("Loaded Files........: {0}" -f $script:GBBootstrap.LoadedFiles)

    Write-GBBootstrapMessage `
        -Message ("Exported Cmdlets....: {0}" -f $script:GBBootstrap.ExportedCmdlets.Count)

    Write-GBBootstrapMessage `
        -Message ("Bootstrap Time......: {0} ms" -f $script:GBBootstrap.DurationMs)

    Write-GBBootstrapMessage `
        -Message ("Last Loaded Layer...: {0}" -f $script:GBBootstrap.LastLoadedLayer)

    Write-GBBootstrapMessage -BlankLine `
        -Message "Layer Performance"

    Write-GBBootstrapMessage `
        -Message "------------------------------"

    foreach ($Layer in $LayerResults) {

        Write-GBBootstrapMessage `
            -Message (
                "{0,-18} {1,3} file(s) {2,8} ms" -f `
                $Layer.LayerName,
                $Layer.FileCount,
                $Layer.ElapsedMilliseconds
            )

    }

}
#endregion Bootstrap Statistics

# PARTE 05
# ============================================================================
#region Framework Bootstrap Orchestrator
# ============================================================================

<#
.SYNOPSIS
    Initializes the GB.Unifi Framework.

.DESCRIPTION

    Executes the complete bootstrap process.

    Bootstrap order:

        1. Banner
        2. Classes
        3. Core
        4. Internal
        5. Services
        6. Providers
        7. Export
        8. Public
        9. Export API
       10. Runtime Validation
       11. Statistics
       12. Framework Ready

.NOTES

    This is the single entry point of the Bootstrap Engine.

#>

function Initialize-GBBootstrap {

    [CmdletBinding()]
    param()

    $LayerResults = [System.Collections.Generic.List[object]]::new()

    try {

        # =====================================================================
        # Banner
        # =====================================================================

        $script:GBBootstrap.Status = "Initializing"
        Show-GBBootstrapBanner

        # =====================================================================
        # Classes
        # =====================================================================

        foreach ($Layer in @(
            "Classes\Enums",
            "Classes\Exceptions",
            "Classes\Session",
            "Classes\Configuration"
            "Classes\Models",
            "Classes\DTO"
        )) {

            $Result = Import-GBFolder $Layer

            $LayerResults.Add($Result)

            $script:GBBootstrap.LastLoadedLayer = $Result.LayerName

            $script:GBBootstrap.LoadedLayers += $Result.LayerName

        }

        # =====================================================================
        # Framework Layers
        # =====================================================================

        foreach ($Layer in @(
            "Private\Core",
            "Private\Internal",
            "Private\Services",
            "Private\Providers",
            "Private\Export"
        )) {

            $Result = Import-GBFolder $Layer

            $LayerResults.Add($Result)

            $script:GBBootstrap.LastLoadedLayer = $Result.LayerName

            $script:GBBootstrap.LoadedLayers += $Result.LayerName

        }

        # =====================================================================
        # Public API
        # =====================================================================

        $PublicLayer = Import-GBFolder "Public"

        $LayerResults.Add($PublicLayer)

        $script:GBBootstrap.LastLoadedLayer = $PublicLayer.LayerName

        $script:GBBootstrap.LoadedLayers += $PublicLayer.LayerName

        Export-GBPublicApi `
            -PublicLayer $PublicLayer

        # =====================================================================
        # Validation
        # =====================================================================

        Test-GBBootstrap

        # =====================================================================
        # Framework Ready
        # =====================================================================

        $script:GBBootstrap.Status = "Ready"

        # =====================================================================
        # Statistics
        # =====================================================================

        Write-GBBootstrapStatistics `
            -LayerResults $LayerResults

        Write-GBBootstrapMessage `
            -BlankLine `
            -Message "GB.Unifi Enterprise Framework initialized successfully."

    }
    catch {

        $script:GBBootstrap.Status = "Failed"

        $script:GBBootstrap.LastError = $_

        $script:GBBootstrap.EndTime = Get-Date

        $script:GBBootstrap.DurationMs = [Math]::Round(

            (
                $script:GBBootstrap.EndTime -
                $script:GBBootstrap.StartTime
            ).TotalMilliseconds,

            2

        )


        throw

    }

}

#endregion Framework Bootstrap Orchestrator

# ============================================================================
# End of File
# ============================================================================