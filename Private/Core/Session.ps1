#region Session

$script:GBSession = $null

function Initialize-GBSession {

    [CmdletBinding()]
    param()

    if ($null -eq $script:GBSession) {
        $script:GBSession = [GBSession]::new()
    }

    return $script:GBSession

}

function Get-GBSession {

    [CmdletBinding()]
    param()

    if ($null -eq $script:GBSession) {
        throw "GBSession has not been initialized."
    }

    return $script:GBSession

}

function Test-GBSession {

    [CmdletBinding()]
    param()

    if ($null -eq $script:GBSession) {
        return $false
    }

    return $script:GBSession.Connected

}

function Reset-GBSession {

    [CmdletBinding()]
    param()

    $script:GBSession = $null

    return Initialize-GBSession

}

#endregion