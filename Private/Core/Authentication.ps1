# ============================================================================
# GB.Unifi
# Enterprise UniFi Management Module
# ----------------------------------------------------------------------------
#
# File.......: Authentication.ps1
# Layer......: Core
# Version....: 2.0.0
#
# Descrição
# ----------
#
# Implements the Framework authentication workflow, coordinating the
# authentication lifecycle through the Communication layer.
#
# Esta camada NÃO executa chamadas HTTP diretamente.
#
# Toda comunicação REST é realizada exclusivamente pelo
# Invoke-GBApi.
#
# Responsabilidades:
#
#   • Preparar credenciais
#   • Executar Login
#   • Capturar Cookie TOKEN
#   • Capturar X-Csrf-Token
#   • Atualizar GBSession
#   • Registrar Logs
#
# ============================================================================

#region Authentication

# ============================================================================
# Connect-GBAuthentication
#
# Realiza autenticação utilizando a sessão atual.
# ============================================================================
function Connect-GBAuthentication {

    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # ------------------------------------------------------------------------
    # Obtém sessão atual
    # ------------------------------------------------------------------------

    $session = Get-GBSession

    Write-GBLog `
        -Level INFO `
        -Message "Authenticating on [$($session.Gateway)]"

    # ------------------------------------------------------------------------
    # Corpo da autenticação
    # ------------------------------------------------------------------------

    $body = @{

        username = $session.Credential.UserName

        password = $session.Credential.GetNetworkCredential().Password

    }

    try {

        # --------------------------------------------------------------------
        # Login
        # --------------------------------------------------------------------

        $endpoint = Get-GBApiEndpoint `
                        -Category Authentication `
                        -Name Login

        $response = Invoke-GBApi `
            -Method POST `
            -Endpoint $endpoint `
            -Body $body `
            -RawResponse

        # --------------------------------------------------------------------
        # Captura CSRF
        # --------------------------------------------------------------------

        if ($response.Headers.ContainsKey("X-Csrf-Token")) {

            $session.CsrfToken =
                $response.Headers["X-Csrf-Token"]

            $session.Headers["X-Csrf-Token"] =
                $session.CsrfToken

        }

        # --------------------------------------------------------------------
        # Captura Cookies
        # --------------------------------------------------------------------

        $cookies =
            $session.WebSession.Cookies.GetCookies($session.BaseUri)

        foreach ($cookie in $cookies) {

            switch ($cookie.Name) {

                "TOKEN" {

                    $session.SessionCookie = $cookie.Value

                    Write-GBLog `
                        -Level DEBUG `
                        -Message "TOKEN cookie captured."

                }

                default {

                    Write-GBLog `
                        -Level TRACE `
                        -Message "Cookie [$($cookie.Name)] ignored."

                }

            }

        }

        # --------------------------------------------------------------------
        # Validação da autenticação
        # --------------------------------------------------------------------

        if ([string]::IsNullOrWhiteSpace($session.SessionCookie)) {

            throw "Authentication succeeded but TOKEN cookie was not returned."

        }

        # --------------------------------------------------------------------
        # Marca sessão como conectada
        # --------------------------------------------------------------------

        $session.Connect()

        Write-GBLog `
            -Level INFO `
            -Message "Authentication completed successfully."

        return $true

    }
    catch {

        Write-GBLog `
            -Level ERROR `
            -Message $_.Exception.Message

        throw

    }

}

# ============================================================================
# Disconnect-GBAuthentication
#
# Encerra a sessão atual.
# ============================================================================
function Disconnect-GBAuthentication {

    [CmdletBinding()]
    param()

    $session = Get-GBSession

    if ($null -ne $session) {

        $session.Reset()

    }

    Write-GBLog `
        -Level INFO `
        -Message "Session closed."

}

#endregion