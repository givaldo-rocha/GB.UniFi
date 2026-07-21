# PARTE 01
# ============================================================================
# GB.Unifi Framework
# ============================================================================
#
# File.............: Configuration.ps1
# Description......: Framework Configuration Engine
# Layer............: Core
# Version..........: 1.0.0
#
# ----------------------------------------------------------------------------
#
# Centralized Configuration Manager.
#
# This component is responsible for loading, validating and providing
# access to every Framework configuration and resource.
#
# IMPORTANT
#
# No Framework component should read JSON files directly.
#
# All configuration access must be performed through this component.
#
# ============================================================================

# ============================================================================
#region Configuration Cache
# ============================================================================

# Global Framework configuration cache.
#
# This object is created only once during Framework initialization.

[GBConfiguration]$script:GBConfiguration = $null

#endregion Configuration Cache

# ============================================================================
#region Private Helper Functions
# ============================================================================

<#
.SYNOPSIS
    Returns the Framework root directory.

.DESCRIPTION
    Retrieves the Framework root using the Bootstrap context whenever
    available. If the Bootstrap context has not yet been initialized,
    the path is resolved relative to the current file.

.NOTES
    Internal Framework Function.

#>

function Get-GBFrameworkRoot {

    [CmdletBinding()]
    [OutputType([string])]
    param()

    if ($script:GBBootstrap -and $script:GBBootstrap.ModuleRoot) {

        return $script:GBBootstrap.ModuleRoot

    }

    $Root = Split-Path $PSScriptRoot -Parent
    $Root = Split-Path $Root -Parent

    return $Root

}

<#
.SYNOPSIS
    Determines the active Framework environment.

.DESCRIPTION
    Resolves the execution environment.

    Supported environments:

        Development
        Test
        Production

.NOTES
    Internal Framework Function.

#>

function Get-GBEnvironment {

    [CmdletBinding()]
    [OutputType([string])]
    param()

    # Future implementation:
    #
    # 1. Environment Variable
    # 2. Settings.json
    # 3. Production (default)

    return "Production"

}

#endregion Private Helper Functions

# PARTE 02
# ============================================================================
#region Settings Loader
# ============================================================================

<#
.SYNOPSIS
    Loads a JSON configuration file.

.DESCRIPTION

    Reads a JSON file from disk and converts it into a PowerShell object.

    This function centralizes all JSON loading performed by the
    Configuration Engine.

.PARAMETER Path

    Full path to the JSON file.

.PARAMETER Required

    Indicates whether the file is mandatory.

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Import-GBJsonFile {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        $Path,

        [switch]
        $Required

    )

    # ------------------------------------------------------------------------
    # File existence validation
    # ------------------------------------------------------------------------

    if (-not (Test-Path -LiteralPath $Path)) {

        if ($Required) {

            throw @"

Required configuration file not found.

File

    $Path

"@

        }

        return $null

    }

    # ------------------------------------------------------------------------
    # JSON conversion
    # ------------------------------------------------------------------------

    try {

        return (
            Get-Content `
                -LiteralPath $Path `
                -Raw `
                -ErrorAction Stop |
            ConvertFrom-Json -ErrorAction Stop
        )

    }
    catch {

        throw @"

Invalid JSON configuration.

File

    $Path

Reason

    $($_.Exception.Message)

"@

    }

}

<#
.SYNOPSIS
    Loads Framework settings.

.DESCRIPTION

    Loads the base Settings.json and the environment-specific settings
    file (Development, Test or Production).

    Environment settings override the base configuration.

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Import-GBSettings {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    $Root = Get-GBFrameworkRoot

    $Environment = Get-GBEnvironment

    $ConfigFolder = Join-Path `
        -Path $Root `
        -ChildPath "Config"

    # ------------------------------------------------------------------------
    # Base configuration
    # ------------------------------------------------------------------------

    $BaseSettingsFile = Join-Path `
        -Path $ConfigFolder `
        -ChildPath "Settings.json"

    $BaseSettings = Import-GBJsonFile `
        -Path $BaseSettingsFile `
        -Required

    # ------------------------------------------------------------------------
    # Environment configuration
    # ------------------------------------------------------------------------

    $EnvironmentSettingsFile = Join-Path `
        -Path $ConfigFolder `
        -ChildPath ("Settings.{0}.json" -f $Environment)

    $EnvironmentSettings = Import-GBJsonFile `
        -Path $EnvironmentSettingsFile

    return [PSCustomObject]@{

        Environment = $Environment

        BaseSettings = $BaseSettings

        EnvironmentSettings = $EnvironmentSettings

        BaseFile = $BaseSettingsFile

        EnvironmentFile = $EnvironmentSettingsFile

    }

}

#endregion Settings Loader

# PARTE 03
# ============================================================================
#region Resource Loader
# ============================================================================

<#
.SYNOPSIS
    Imports a Framework resource.

.DESCRIPTION

    Loads a JSON resource from the Resources directory.

    Supported resource categories include:

        Api
        Defaults
        Errors
        Localization
        Messages
        Schemas

.PARAMETER Category

    Resource category.

.PARAMETER FileName

    Resource file name.

.PARAMETER Required

    Indicates whether the resource is mandatory.

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Import-GBResource {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(

        [Parameter(Mandatory)]
        [GBResourceCategory]
        $Category,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        $FileName,

        [switch]
        $Required

    )

    $Root = Get-GBFrameworkRoot

    $ResourcePath = Join-Path `
        -Path $Root `
        -ChildPath ("Resources\{0}" -f $Category)

    $File = Join-Path `
        -Path $ResourcePath `
        -ChildPath $FileName

    return Import-GBJsonFile `
        -Path $File `
        -Required:$Required

}
<#
.SYNOPSIS
    Imports Framework Profiles.

.DESCRIPTION

    Loads the Profiles.json file used by the API
    version selection engine.

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Import-GBProfiles {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    return Import-GBResource `
        -Category Api `
        -FileName "Profiles.json" `
        -Required

}

<#
.SYNOPSIS
    Imports the API Map.

.DESCRIPTION

    Loads the API endpoint map according to the
    selected Framework profile.

.PARAMETER Profile

    Selected API profile.

.OUTPUTS

Api Map Object

.NOTES

    Internal Framework Function.

#>

function Import-GBApiMap {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(

        [Parameter(Mandatory)]
        [ValidateNotNull()]
        $ApiProfile

    )

    return Import-GBResource `
        -Category Api `
        -FileName $ApiProfile.File `
        -Required

}
<#
.SYNOPSIS
    Imports common Framework resources.

.DESCRIPTION

    Loads every common resource required by the
    Framework.

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Import-GBResources {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    return [PSCustomObject]@{

    Headers = Import-GBResource `
        -Category Defaults `
        -FileName "Headers.json" `
        -Required

    HttpErrors = Import-GBResource `
        -Category Errors `
        -FileName "HttpErrors.json" `
        -Required

    UniFiErrors = Import-GBResource `
        -Category Errors `
        -FileName "UniFiErrors.json" `
        -Required

    }

}

#endregion Resource Loader

# PARTE 04
# ============================================================================
#region Configuration Builder
# ============================================================================

<#
.SYNOPSIS
    Builds the Framework configuration object.

.DESCRIPTION

    Creates a strongly typed GBConfiguration instance from the
    configuration objects previously loaded by the Configuration Engine.

.PARAMETER Settings

    Imported settings.

.PARAMETER Profiles

    Imported API profiles.

.PARAMETER SelectedApiProfile

    Selected API profile.

.PARAMETER ApiMap

    Imported API map.

.PARAMETER Resources

    Imported Framework resources.

.OUTPUTS

    GBConfiguration

.NOTES

    Internal Framework Function.

#>

function Merge-GBConfiguration {

    [CmdletBinding()]
    [OutputType([GBConfiguration])]
        param(

            [Parameter(Mandatory)]
            $ImportedSettings,

            [Parameter(Mandatory)]
            [GBSettings]
            $EffectiveSettings,

            [Parameter(Mandatory)]
            $Profiles,

            [Parameter(Mandatory)]
            $SelectedApiProfile,

            [Parameter(Mandatory)]
            $ApiMap,

            [Parameter(Mandatory)]
            $Resources

        )

    $Configuration = [GBConfiguration]::new()

    # ------------------------------------------------------------------------
    # Metadata
    # ------------------------------------------------------------------------

    $Configuration.LoadedAt =
        Get-Date

    $Configuration.Environment =
        $ImportedSettings.Environment

    $Configuration.BaseSettingsFile =
        $ImportedSettings.BaseFile

    $Configuration.EnvironmentSettingsFile =
        $ImportedSettings.EnvironmentFile

    # ------------------------------------------------------------------------
    # Framework Settings
    # ------------------------------------------------------------------------

    $Configuration.Settings =
        $EffectiveSettings

    # ------------------------------------------------------------------------
    # API
    # ------------------------------------------------------------------------

    $Configuration.Profiles =
        $Profiles

    $Configuration.ApiProfile =
        $SelectedApiProfile

    $Configuration.ApiMap =
        $ApiMap

    # ------------------------------------------------------------------------
    # Resources
    # ------------------------------------------------------------------------

    $Configuration.Headers =
        $Resources.Headers

    $Configuration.HttpErrors =
        $Resources.HttpErrors

    $Configuration.UniFiErrors =
        $Resources.UniFiErrors

    return $Configuration

}

#endregion Configuration Builder

# PARTE 05
# ============================================================================
#region Configuration Merge Engine
# ============================================================================

<#
.SYNOPSIS
    Merges two configuration objects recursively.

.DESCRIPTION

    Performs a deep merge between a base configuration object and an
    override configuration object.

    Primitive values are replaced.

    Nested objects are merged recursively.

.PARAMETER BaseObject

    Base configuration.

.PARAMETER OverrideObject

    Override configuration.

.OUTPUTS

    Hashtable

.NOTES

    Internal Framework Function.

#>

function Merge-GBHashtable {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(

        [Parameter(Mandatory)]
        $BaseObject,

        [Parameter(Mandatory)]
        $OverrideObject

    )

    if ($null -eq $BaseObject) {

        return $OverrideObject

    }

    if ($null -eq $OverrideObject) {

        return $BaseObject

    }

    $Result = [ordered]@{}

    foreach ($Property in $BaseObject.PSObject.Properties) {

        $Result[$Property.Name] = $Property.Value

    }

    foreach ($Property in $OverrideObject.PSObject.Properties) {

        $Name = $Property.Name

        if (-not $Result.ContainsKey($Name)) {

            $Result[$Name] = $Property.Value

            continue

        }

        $BaseValue = $Result[$Name]

        $OverrideValue = $Property.Value

        #
        # Arrays are always replaced, never merged.
        #

        if ($BaseValue -is [System.Array] -or
            $OverrideValue -is [System.Array]) {

            $Result[$Name] = $OverrideValue
            continue

        }

        $IsBaseObject =
            $BaseValue -is [psobject] -and
            $BaseValue.PSObject.Properties.Count -gt 0

        $IsOverrideObject =
            $OverrideValue -is [psobject] -and
            $OverrideValue.PSObject.Properties.Count -gt 0

        if ($IsBaseObject -and $IsOverrideObject) {

            $Result[$Name] = Merge-GBHashtable `
                -BaseObject $BaseValue `
                -OverrideObject $OverrideValue

        }
        else {

            $Result[$Name] = $OverrideValue

        }

    }

    return [PSCustomObject]$Result

}

<#
.SYNOPSIS
    Creates the effective Framework settings.

.DESCRIPTION

    Merges the base configuration with the selected
    environment configuration.

.PARAMETER ImportedSettings

    Object returned by Import-GBSettings.

.OUTPUTS

    GBSettings

.NOTES

    Internal Framework Function.

#>

function Merge-GBSettings {

    [CmdletBinding()]
    [OutputType([GBSettings])]
    param(

        [Parameter(Mandatory)]
        $ImportedSettings

    )

    $MergedSettings = if ($null -eq $ImportedSettings.EnvironmentSettings) {

        $ImportedSettings.BaseSettings

    }

    else {

        Merge-GBHashtable `
            -BaseObject $ImportedSettings.BaseSettings `
            -OverrideObject $ImportedSettings.EnvironmentSettings

    }

    $Settings = [GBSettings]::new()

    $Settings.Application = $MergedSettings.Application
    $Settings.Logging     = $MergedSettings.Logging
    $Settings.Api         = $MergedSettings.Api
    $Settings.Discovery   = $MergedSettings.Discovery
    $Settings.Reports     = $MergedSettings.Reports

    return $Settings
}

#endregion Configuration Merge Engine

# PARTE 06
# ============================================================================
#region Configuration Initialization
# ============================================================================

<#
.SYNOPSIS
    Initializes the Framework Configuration Engine.

.DESCRIPTION

    Loads, validates and builds the complete Framework configuration.

    This function executes only once during the Framework lifetime.

.NOTES

    Internal Framework Function.

#>

function Initialize-GBConfiguration {

    [CmdletBinding()]
    [OutputType([GBConfiguration])]
    param()

    # ------------------------------------------------------------------------
    # Already initialized
    # ------------------------------------------------------------------------

    if ($null -ne $script:GBConfiguration) {

        return $script:GBConfiguration

    }

    # ------------------------------------------------------------------------
    # Import Settings
    # ------------------------------------------------------------------------

    $ImportedSettings =
        Import-GBSettings

    # ------------------------------------------------------------------------
    # Effective Settings
    # ------------------------------------------------------------------------

    $EffectiveSettings =
        Merge-GBSettings `
            -ImportedSettings $ImportedSettings

    # ------------------------------------------------------------------------
    # Import Profiles
    # ------------------------------------------------------------------------

    $Profiles =
        Import-GBProfiles

    # ------------------------------------------------------------------------
    # Resolve Default API Profile
    # ------------------------------------------------------------------------

    $DefaultProfileName =
        $EffectiveSettings.Api.DefaultProfile

    $SelectedApiProfile =
        $Profiles.Profiles |
        Where-Object Name -EQ $DefaultProfileName

    if ($null -eq $SelectedApiProfile) {

        throw @"

Default API Profile not found.

Profile

    $DefaultProfileName

"@

    }

    # ------------------------------------------------------------------------
    # Import Api Map
    # ------------------------------------------------------------------------

    $ApiMap =
        Import-GBApiMap `
            -ApiProfile $SelectedApiProfile

    # ------------------------------------------------------------------------
    # Import Framework Resources
    # ------------------------------------------------------------------------

    $Resources =
        Import-GBResources

    # ------------------------------------------------------------------------
    # Build Configuration
    # ------------------------------------------------------------------------

    $Configuration =
        Merge-GBConfiguration `
            -ImportedSettings $ImportedSettings `
            -EffectiveSettings $EffectiveSettings `
            -Profiles $Profiles `
            -SelectedApiProfile $SelectedApiProfile `
            -ApiMap $ApiMap `
            -Resources $Resources

        Test-GBConfiguration `
            -Configuration $Configuration

        $script:GBConfiguration =
            $Configuration

        return $script:GBConfiguration

}

#endregion Configuration Initialization

# PARTE 07
# ============================================================================
#region Configuration Accessors
# ============================================================================

<#
.SYNOPSIS
    Returns the Framework configuration.

.DESCRIPTION

    Returns the cached GBConfiguration instance.

    If the Configuration Engine has not yet been initialized,
    it will be initialized automatically.

.OUTPUTS

    GBConfiguration

.NOTES

    Internal Framework Function.

#>

function Get-GBConfiguration {

    [CmdletBinding()]
    [OutputType([GBConfiguration])]
    param()

    if ($null -eq $script:GBConfiguration) {

        Initialize-GBConfiguration

    }

    return $script:GBConfiguration

}

<#
.SYNOPSIS
    Returns a Framework setting.

.DESCRIPTION

    Retrieves a configuration value using a dot-separated path.

.EXAMPLE

    Get-GBSetting -Path "Api.Timeout"

.EXAMPLE

    Get-GBSetting -Path "Logging.Level"

.PARAMETER Path

    Configuration path.

.NOTES

    Internal Framework Function.

#>

function Get-GBSetting {

    [CmdletBinding()]
    [OutputType([object])]
    param(

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        $Path

    )

    $Configuration =
        Get-GBConfiguration

    $Current =
        $Configuration.Settings

    foreach ($Segment in ($Path -split '\.')) {

        if ($null -eq $Current) {

            return $null

        }

        $Property =
            $Current.GetType().GetProperty(
            $Segment,
            [System.Reflection.BindingFlags]'Public, Instance, IgnoreCase'
)
        if ($null -ne $Property) {

            $Current = $Property.GetValue($Current)
            continue

        }

        if ($Current -is [pscustomobject]) {

            $Property =
                $Current.PSObject.Properties[$Segment]

            if ($null -ne $Property) {

                $Current = $Property.Value
                continue

            }

        }

        return $null

    }

    return $Current

}
<#
.SYNOPSIS
    Returns the selected API profile.

.DESCRIPTION

    Returns the active API profile currently loaded
    by the Configuration Engine.

.OUTPUTS

    PSCustomObject

.NOTES

    Internal Framework Function.

#>

function Get-GBApiProfile {

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    return (
        Get-GBConfiguration
    ).ApiProfile

}

<#
.SYNOPSIS
    Clears the Framework configuration cache.

.DESCRIPTION

    Removes the cached configuration.

    The next call to Get-GBConfiguration()
    will rebuild the configuration.

.NOTES

    Internal Framework Function.

#>

function Reset-GBConfiguration {

    <#
        .SYNOPSIS
            Resets the current configuration instance.
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true,
        ConfirmImpact = 'Medium'
    )]
    param()

    if ($PSCmdlet.ShouldProcess('GBConfiguration', 'Reset')) {

        $script:GBConfiguration = $null

    }

}

#endregion Configuration Accessors

# PARTE 08
# ============================================================================
#region Configuration Validation
# ============================================================================

<#
.SYNOPSIS

    Validates the Framework configuration.

.DESCRIPTION

    Performs validation of all mandatory Framework
    configuration before allowing initialization
    to complete.

.NOTES

    Internal Framework Function.

#>

function Test-GBConfiguration {

    [CmdletBinding()]
    [OutputType([bool])]
    param(

        [Parameter(Mandatory)]
        [GBConfiguration]
        $Configuration

    )

    #
    # Settings
    #

    if ($null -eq $Configuration.Settings) {

        throw "Framework Settings were not loaded."

    }

    #
    # API
    #

    if ($null -eq $Configuration.Settings.Api) {

        throw "API settings are missing."

    }

    if ($null -eq $Configuration.ApiProfile) {

        throw "API Profile is not defined."

    }

    if ($null -eq $Configuration.Profiles) {

        throw "API Profiles were not loaded."

    }

    if ($null -eq $Configuration.ApiMap) {

        throw "API Map was not loaded."

    }

    #
    # Resources
    #

    if ($null -eq $Configuration.Headers) {

        throw "Default Headers were not loaded."

    }

    if ($null -eq $Configuration.HttpErrors) {

        throw "HTTP Errors resource was not loaded."

    }

    if ($null -eq $Configuration.UniFiErrors) {

        throw "UniFi Errors resource was not loaded."

    }

    return $true

}

#endregion Configuration Validation