# ============================================================================
# GB.Unifi
# Enterprise UniFi Management Module
# ----------------------------------------------------------------------------
#
# Cmdlet......: Connect-GBUniFi
# Version.....: 1.0.0
#
# Descrição
# ----------
# Ponto de entrada do módulo.
#
# Responsável por:
#
#   • Inicializar o Core
#   • Criar a sessão
#   • Configurar Gateway
#   • Configurar Credenciais
#   • Iniciar a autenticação
#
# Este cmdlet NÃO realiza chamadas REST diretamente.
#
# Toda comunicação HTTP é delegada ao Authentication Engine e,
# posteriormente, ao REST Engine.
#
# ============================================================================

function Connect-GBUniFi {

    [CmdletBinding()]
    param(

        # --------------------------------------------------------------------
        # Gateway UniFi (IP ou FQDN)
        # --------------------------------------------------------------------

        [Parameter(Mandatory)]
        [string]$Server,


        # --------------------------------------------------------------------
        # Credencial utilizada na autenticação
        # --------------------------------------------------------------------

        [Parameter(Mandatory)]
        [PSCredential]$Credential

    )

    # ========================================================================
    # Inicialização do Core
    # ========================================================================

    Initialize-GBConfiguration

    Initialize-GBLogger

    $session = Initialize-GBSession


    # ========================================================================
    # Configuração da sessão
    # ========================================================================

    $session.SetGateway($Server)

    $session.SetCredential($Credential)


    # ========================================================================
    # Log
    # ========================================================================

    Write-GBLog `
        -Level INFO `
        -Message "Connecting to UniFi Gateway [$Server]"


    # ========================================================================
    # Autenticação
    # ========================================================================

    Connect-GBAuthentication


    # ========================================================================
    # Retorna sessão ativa
    # ========================================================================

    return Get-GBSession

}