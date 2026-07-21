# ============================================================================
# GB.Unifi
# Enterprise UniFi Management Module
# ----------------------------------------------------------------------------
#
# File.......: Invoke-GBApi.ps1
# Layer......: Communication
# Version....: 2.0.0
#
# Descrição
# ----------
#
# REST Engine do módulo.
#
# Todas as chamadas REST do projeto passam obrigatoriamente por esta função.
#
# Responsabilidades:
#
#   • Construção da URI
#   • Reutilização da sessão HTTP
#   • Reutilização dos Cookies
#   • Reutilização dos Headers
#   • Timeout
#   • Logging
#   • Tratamento de erros
#   • Retorno JSON
#   • Retorno RawResponse quando necessário
#
# ============================================================================

#region Invoke-GBApi

function Invoke-GBApi {

    [CmdletBinding()]
    param(

        # --------------------------------------------------------------------
        # Método HTTP
        # --------------------------------------------------------------------

        [Parameter(Mandatory)]
        [ValidateSet(
            'GET',
            'POST',
            'PUT',
            'PATCH',
            'DELETE'
        )]
        [string]$Method,

        # --------------------------------------------------------------------
        # Endpoint relativo
        # --------------------------------------------------------------------

        [Parameter(Mandatory)]
        [string]$Endpoint,

        # --------------------------------------------------------------------
        # Corpo JSON
        # --------------------------------------------------------------------

        [object]$Body,

        # --------------------------------------------------------------------
        # Headers adicionais
        # --------------------------------------------------------------------

        [hashtable]$Headers,

        # --------------------------------------------------------------------
        # Retorna objeto completo do Invoke-WebRequest
        # Utilizado apenas durante Login.
        # --------------------------------------------------------------------

        [switch]$RawResponse

    )

    # ========================================================================
    # Sessão
    # ========================================================================

    $session = Get-GBSession

    if ($null -eq $session) {

        throw "GBSession not initialized."

    }

    if ([string]::IsNullOrWhiteSpace($session.BaseUri)) {

        throw "Gateway not configured."

    }

    $session.UpdateActivity()

    # ========================================================================
    # URI
    # ========================================================================

    $uri = "$($session.BaseUri)$Endpoint"

    # ========================================================================
    # Headers
    # ========================================================================

    $requestHeaders = @{}

    foreach ($item in $session.Headers.GetEnumerator()) {

        $requestHeaders[$item.Key] = $item.Value

    }

    if ($Headers) {

        foreach ($item in $Headers.GetEnumerator()) {

            $requestHeaders[$item.Key] = $item.Value

        }

    }

    # ========================================================================
    # Logging
    # ========================================================================

    Write-GBLog `
        -Level DEBUG `
        -Message "$Method $uri"

    # ========================================================================
    # Parâmetros Base
    # ========================================================================

    $params = @{

        Uri = $uri

        Method = $Method

        Headers = $requestHeaders

        WebSession = $session.WebSession

        SkipCertificateCheck = $session.IgnoreCertificate

        TimeoutSec = $session.TimeoutSec

        ErrorAction = 'Stop'

    }

    if ($null -ne $Body) {

        $params.ContentType = "application/json"

        if ($Body -is [string]) {

            $params.Body = $Body

        }
        else {

            $params.Body = $Body | ConvertTo-Json -Depth 20

        }

    }

    # ========================================================================
    # Execução
    # ========================================================================

    try {

        if ($RawResponse) {

            $response = Invoke-WebRequest @params

        }
        else {

            $response = Invoke-RestMethod @params

        }

        Write-GBLog `
            -Level DEBUG `
            -Message "HTTP $Method OK"

        return $response

    }
    catch {

        Write-GBLog `
            -Level ERROR `
            -Message $_.Exception.Message

        throw

    }

}

#endregion