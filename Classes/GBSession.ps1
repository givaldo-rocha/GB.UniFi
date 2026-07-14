class GBSession {

    [bool]$Connected = $false

    [string]$Gateway

    [string]$BaseUri

    [string]$Username

    [string]$Token

    [string]$CsrfToken

    [Microsoft.PowerShell.Commands.WebRequestSession]$WebSession

    [string]$UniFiOSVersion

    [string]$NetworkVersion

    [datetime]$LoginTime

    [int]$TimeoutSec = 30

    [bool]$IgnoreCertificate = $true

    GBSession() {
    }
}