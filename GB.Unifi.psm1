# ============================================================================
# GB.Unifi Framework
# ============================================================================
#
# Enterprise PowerShell Framework for UniFi Infrastructure Management
#
# File.............: GB.Unifi.psm1
# Description......: Module Bootstrapper
# Author...........: Grupo Brandão - Tecnologia da Informação
# Architecture.....: Enterprise Layered Framework
# Module...........: GB.Unifi
# Version..........: 1.0.0
# PowerShell.......: 5.1+
#
# ----------------------------------------------------------------------------
#
# RESPONSIBILITIES
#
#   • Initialize Framework
#   • Load Framework Layers
#   • Validate Dependencies
#   • Bootstrap Runtime
#   • Export Public Cmdlets
#   • Initialize Diagnostics
#   • Collect Bootstrap Statistics
#
# ----------------------------------------------------------------------------
#
# IMPORTANT
#
# This file MUST NOT contain business logic.
#
# All Framework functionality must reside inside:
#
#       Classes\
#       Private\
#       Public\
#
# The bootstrapper is responsible ONLY for loading and initializing
# the Framework.
#
# ============================================================================

Set-StrictMode -Version Latest

# ============================================================================
#region Bootstrap Context
# ============================================================================

<#
    Bootstrap Context

    Stores runtime information about the Framework initialization.

    This information is used later by:

        • Diagnostics
        • Telemetry
        • Logging
        • Performance Metrics
#>

$script:GBBootstrap = [ordered]@{

    Framework         = 'GB.Unifi'

    Version           = '1.0.0'

    PowerShellVersion = $PSVersionTable.PSVersion.ToString()

    ModuleRoot        = $PSScriptRoot

    StartTime         = Get-Date

    EndTime           = $null

    DurationMs        = 0

    LoadedFolders     = 0

    LoadedFiles       = 0

    LoadedLayers      = @()

    LastLoadedLayer   = $null

    ExportedCmdlets   = @()

    Status            = 'Initializing'

    LastError        = $null

}

#endregion Bootstrap Context

# ============================================================================
# Load Bootstrap Engine
# ============================================================================

. "$PSScriptRoot\Private\Core\Bootstrap.ps1"

# ============================================================================
# Initialize Framework
# ============================================================================

Initialize-GBBootstrap