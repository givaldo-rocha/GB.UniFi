# ============================================================================
# GB.Unifi
# Enterprise UniFi Management Module
# ----------------------------------------------------------------------------
#
# Class.......: GBSession
# Version.....: 1.0.0
#
# Descrição
# ----------
# Representa a sessão ativa com um Gateway UniFi.
#
# Toda informação referente à conexão, autenticação, sessão HTTP,
# versões do equipamento e auditoria deve permanecer nesta classe.
#
# Nenhum componente do projeto deve armazenar estado de conexão em
# variáveis globais.
#
# Todos os módulos (Authentication, REST, Discovery, Firewall,
# Analyzer, Optimizer etc.) deverão utilizar exclusivamente esta classe.
#
# ============================================================================

class GBSession {

    # ========================================================================
    # CONNECTION
    # ========================================================================

    # Identificador único da sessão
    [Guid]$SessionId

    # Estado da conexão
    [bool]$Connected = $false


    # ========================================================================
    # GATEWAY INFORMATION
    # ========================================================================

    # IP ou FQDN informado pelo usuário
    [string]$Gateway

    # URI Base utilizada pelo REST Engine
    [string]$BaseUri

    # Hostname do Gateway
    [string]$Hostname

    # Modelo do equipamento
    [string]$GatewayModel

    # Número de série
    [string]$GatewaySerial

    # Endereço MAC
    [string]$GatewayMac


    # ============================================================================
    # AUTHENTICATION
    # ============================================================================

    # Usuário autenticado
    [string]$Username

    # Credencial utilizada
    [System.Management.Automation.PSCredential]$Credential

    # Cookie TOKEN retornado pelo login
    [string]$SessionCookie

    # Bearer Token (JWT)
    [string]$AccessToken

    # Token CSRF
    [string]$CsrfToken

    # ========================================================================
    # HTTP SESSION
    # ========================================================================

    # Sessão HTTP reutilizada durante toda a conexão
    [Microsoft.PowerShell.Commands.WebRequestSession]$WebSession

    # Cabeçalhos HTTP
    [hashtable]$Headers

    # Timeout das requisições
    [int]$TimeoutSec = 30

    # Ignorar erros de certificado SSL
    [bool]$IgnoreCertificate = $true


    # ========================================================================
    # VERSION INFORMATION
    # ========================================================================

    # Versão da API utilizada
    [string]$ApiVersion

    # Versão do UniFi OS
    [string]$UniFiOSVersion

    # Versão do UniFi Network
    [string]$NetworkVersion


    # ========================================================================
    # AUDIT
    # ========================================================================

    # Momento em que a sessão foi criada
    [datetime]$LoginTime

    # Última atividade registrada
    [datetime]$LastActivity


    # ========================================================================
    # CONSTRUCTOR
    # ========================================================================

    GBSession() {

        # Gera um identificador único para a sessão
        $this.SessionId = [Guid]::NewGuid()

        # Inicializa a sessão HTTP
        $this.WebSession =
            [Microsoft.PowerShell.Commands.WebRequestSession]::new()

        # Inicializa coleção de cabeçalhos
        $this.Headers = @{}

        # Datas de auditoria
        $this.LoginTime = Get-Date
        $this.LastActivity = Get-Date

    }


    # ========================================================================
    # Atualiza data/hora da última atividade
    # ========================================================================

    [void] UpdateActivity() {

        $this.LastActivity = Get-Date

    }


    # ========================================================================
    # Define Gateway e URI Base
    # ========================================================================

    [void] SetGateway(
        [string]$Gateway
    ) {

        $this.Gateway = $Gateway

        $this.BaseUri = "https://$Gateway"

        $this.UpdateActivity()

    }


    # ========================================================================
    # Define credenciais utilizadas na autenticação
    # ========================================================================

    [void] SetCredential(
        [System.Management.Automation.PSCredential]$Credential
    ) {

        $this.Credential = $Credential

        $this.Username = $Credential.UserName

        $this.UpdateActivity()

    }


    # ========================================================================
    # Define Tokens utilizados pela API
    # ========================================================================

    [void] SetTokens(
        [string]$AccessToken,
        [string]$CsrfToken
    ) {

        $this.AccessToken = $AccessToken

        $this.CsrfToken = $CsrfToken

        $this.UpdateActivity()

    }


    # ========================================================================
    # Marca sessão como conectada
    # ========================================================================

    [void] Connect() {

        $this.Connected = $true

        $this.UpdateActivity()

    }


    # ========================================================================
    # Marca sessão como desconectada
    # ========================================================================

    [void] Disconnect() {

        $this.Connected = $false

        $this.UpdateActivity()

    }


    # ========================================================================
    # Limpa informações de autenticação
    # ========================================================================

    [void] ClearAuthentication() {

    $this.SessionCookie = $null

    $this.AccessToken = $null

    $this.CsrfToken = $null

    $this.Headers.Clear()

    $this.WebSession =
        [Microsoft.PowerShell.Commands.WebRequestSession]::new()

    $this.Disconnect()
    
    }


    # ========================================================================
    # Reinicializa completamente a sessão
    # ========================================================================

    [void] Reset() {

        $this.ClearAuthentication()

        $this.Gateway = $null
        $this.BaseUri = $null
        $this.Hostname = $null

        $this.GatewayModel = $null
        $this.GatewaySerial = $null
        $this.GatewayMac = $null

        $this.Username = $null
        $this.Credential = $null

        $this.ApiVersion = $null
        $this.UniFiOSVersion = $null
        $this.NetworkVersion = $null

        $this.LoginTime = Get-Date

        $this.UpdateActivity()

    }

}