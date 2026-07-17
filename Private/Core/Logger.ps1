#region Logger

# ============================================================================
# Logger
# ============================================================================

$script:GBLogFile = $null

function Initialize-GBLogger {

    [CmdletBinding()]
    param()

    $config = Get-GBConfiguration
    $logging = $config.Logging

    $logPath = Join-Path $PSScriptRoot "..\..\$($logging.Path)"
    $logPath = [System.IO.Path]::GetFullPath($logPath)

    if (-not (Test-Path $logPath)) {

        New-Item `
            -ItemType Directory `
            -Path $logPath `
            -Force | Out-Null

    }

    $script:GBLogFile = Join-Path `
        $logPath `
        "$(Get-Date -Format 'yyyy-MM-dd').log"

}

function Write-GBLog {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [ValidateSet(
            'TRACE',
            'DEBUG',
            'INFO',
            'WARN',
            'ERROR',
            'FATAL'
        )]
        [string]$Level,

        [Parameter(Mandatory)]
        [string]$Message,

        [switch]$NoConsole

    )

    if ($null -eq $script:GBLogFile) {

        Initialize-GBLogger

    }

    $config = Get-GBConfiguration
    $logging = $config.Logging

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss.fff"

    $line = "{0} [{1,-5}] {2}" -f `
        $timestamp,
        $Level,
        $Message

    Add-Content `
        -Path $script:GBLogFile `
        -Value $line

    if ($logging.Console -and (-not $NoConsole)) {

        switch ($Level) {

            'TRACE' { $color = 'DarkGray' }

            'DEBUG' { $color = 'Gray' }

            'INFO'  { $color = 'Green' }

            'WARN'  { $color = 'Yellow' }

            'ERROR' { $color = 'Red' }

            'FATAL' { $color = 'Magenta' }

            default { $color = 'White' }

        }

        Write-Host `
            $line `
            -ForegroundColor $color

    }

}

function Get-GBLogFile {

    [CmdletBinding()]
    param()

    return $script:GBLogFile

}

function Close-GBLogger {

    [CmdletBinding()]
    param()

    $script:GBLogFile = $null

}

#endregion