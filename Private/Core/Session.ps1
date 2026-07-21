#region Session State

$script:GBSession = $null

#endregion Session State

#region Initialize Session

function Initialize-GBSession {

    <#
        .SYNOPSIS
            Initializes the GB.Unifi session.

        .DESCRIPTION
            Creates the singleton GBSession instance if it does
            not already exist.

            If a session already exists, the existing instance
            is returned.

        .OUTPUTS
            GBSession
    #>

    [CmdletBinding()]
    [OutputType([GBSession])]
    param()

    #region Validation

    if ($null -ne $script:GBSession) {

        return $script:GBSession

    }

    #endregion Validation

    #region Preparation

    $session = [GBSession]::new()

    #endregion Preparation

    #region Execution

    $script:GBSession = $session

    #endregion Execution

    #region Logging

    return $script:GBSession

    #endregion Logging

}

#endregion Initialize Session

#region Get Session

function Get-GBSession {

    <#
        .SYNOPSIS
            Returns the current GB.Unifi session.

        .DESCRIPTION
            Retrieves the current session instance.

            Throws an exception if the session has not been
            initialized.

        .OUTPUTS
            GBSession
    #>

    [CmdletBinding()]
    [OutputType([GBSession])]
    param()

    #region Validation

    if ($null -eq $script:GBSession) {

        throw (
            'No active GBSession exists. ' +
            'Call Initialize-GBSession first.'
        )

    }

    #endregion Validation

    #region Logging

    return $script:GBSession

    #endregion Logging

}

#endregion Get Session

#region Test Session

function Test-GBSession {

    <#
        .SYNOPSIS
            Tests whether a session is available.

        .DESCRIPTION
            Returns True when a valid GB.Unifi session exists
            and is currently connected.

        .OUTPUTS
            Boolean
    #>

    [CmdletBinding()]
    [OutputType([bool])]
    param()

    #region Logging

    return (
        $null -ne $script:GBSession -and
        $script:GBSession.Connected
    )

    #endregion Logging

}

#endregion Test Session

#region Reset Session

function Reset-GBSession {

    <#
        .SYNOPSIS
            Resets the current GB.Unifi session.

        .DESCRIPTION
            Disposes of the current session reference and creates
            a brand-new GBSession instance.

        .OUTPUTS
            GBSession
    #>

    [CmdletBinding(
        SupportsShouldProcess = $true,
        ConfirmImpact = 'Medium'
    )]
    [OutputType([GBSession])]
    param()

    #region Validation

    if (-not $PSCmdlet.ShouldProcess(
        'GBSession',
        'Reset session'
    )) {

        return

    }

    #endregion Validation

    #region Execution

    $script:GBSession = $null

    $session = Initialize-GBSession

    #endregion Execution

    #region Logging

    return $session

    #endregion Logging

}

#endregion Reset Session