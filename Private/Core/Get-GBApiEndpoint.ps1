#region ApiMap

$script:GBApiMap = $null

function Initialize-GBApiMap {

    [CmdletBinding()]
    param()

    if ($null -ne $script:GBApiMap) {
        return
    }

    $file = Join-Path $PSScriptRoot "..\..\Resources\ApiMap.json"
    $file = [System.IO.Path]::GetFullPath($file)

    if (-not (Test-Path $file)) {
        throw "API map not found: $file"
    }

    $script:GBApiMap = Get-Content $file -Raw |
                       ConvertFrom-Json

}

function Get-GBApiEndpoint {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [string]$Category,

        [Parameter(Mandatory)]
        [string]$Name

    )

    Initialize-GBApiMap

    $group = $script:GBApiMap.$Category

    if ($null -eq $group) {
        throw "API category '$Category' not found."
    }

    $endpoint = $group.$Name

    if ([string]::IsNullOrWhiteSpace($endpoint)) {
        throw "Endpoint '$Category/$Name' not found."
    }

    return $endpoint

}

#endregion