function Build-GBFirewallResources {
    <#
    .SYNOPSIS
        Gera os recursos declarativos de Firewall do GB.Unifi.

    .DESCRIPTION
        Executa os builders de Port Groups, Address Groups, Rules e Profiles
        a partir dos arquivos-fonte localizados em Resources\Firewall\Source.

        Esta função não altera nenhum Gateway UniFi. Ela atua apenas sobre
        arquivos locais do projeto.

    .PARAMETER SourceRoot
        Diretório contendo os arquivos CSV utilizados como fonte da política.

    .PARAMETER OutputRoot
        Diretório de saída dos recursos JSON gerados.

    .PARAMETER Clean
        Remove arquivos JSON previamente gerados antes de reconstruir os recursos.

    .PARAMETER PassThru
        Retorna um objeto contendo o resumo da execução.

    .EXAMPLE
        Build-GBFirewallResources

    .EXAMPLE
        Build-GBFirewallResources -Clean -PassThru

    .NOTES
        Projeto: GB.Unifi
        Responsável: TI Grupo Brandão
    #>

    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType([PSCustomObject])]
    param (
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$SourceRoot = (
            Join-Path `
                -Path $script:GBModuleRoot `
                -ChildPath 'Resources\Firewall\Source'
        ),

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$OutputRoot = (
            Join-Path `
                -Path $script:GBModuleRoot `
                -ChildPath 'Resources\Firewall'
        ),

        [Parameter()]
        [switch]$Clean,

        [Parameter()]
        [switch]$PassThru
    )

    $startedAt = Get-Date

    $result = [ordered]@{
        StartedAt      = $startedAt
        CompletedAt    = $null
        Duration       = $null
        SourceRoot     = $SourceRoot
        OutputRoot     = $OutputRoot
        CleanRequested = [bool]$Clean
        PortGroups     = $null
        AddressGroups  = $null
        Rules          = $null
        Profiles       = $null
        Success        = $false
        Errors         = [System.Collections.Generic.List[string]]::new()
    }

    try {
        if (-not (Test-Path -LiteralPath $SourceRoot -PathType Container)) {
            throw "Diretório de origem não encontrado: $SourceRoot"
        }

        if (-not (Test-Path -LiteralPath $OutputRoot -PathType Container)) {
            throw "Diretório de saída não encontrado: $OutputRoot"
        }

        if ($Clean) {
            $generatedDirectories = @(
                'AddressGroups'
                'PortGroups'
                'Rules'
                'Profiles'
            )

            foreach ($directoryName in $generatedDirectories) {
                $directoryPath = Join-Path `
                    -Path $OutputRoot `
                    -ChildPath $directoryName

                if (-not (Test-Path -LiteralPath $directoryPath -PathType Container)) {
                    continue
                }

                $target = "arquivos JSON gerados em '$directoryPath'"

                if ($PSCmdlet.ShouldProcess($target, 'Remover')) {
                    Get-ChildItem `
                        -LiteralPath $directoryPath `
                        -Filter '*.json' `
                        -File `
                        -Recurse |
                        Remove-Item -Force -ErrorAction Stop
                }
            }
        }

        $requiredCommands = @(
            'Build-GBPortGroups'
            'Build-GBAddressGroups'
            'Build-GBRules'
            'Build-GBProfiles'
        )

        foreach ($commandName in $requiredCommands) {
            if (-not (Get-Command -Name $commandName -CommandType Function -ErrorAction SilentlyContinue)) {
                throw "Função obrigatória não carregada: $commandName"
            }
        }

        $result.PortGroups = Build-GBPortGroups `
            -SourceRoot $SourceRoot `
            -OutputRoot $OutputRoot `
            -PassThru

        $result.AddressGroups = Build-GBAddressGroups `
            -SourceRoot $SourceRoot `
            -OutputRoot $OutputRoot `
            -PassThru

        $result.Rules = Build-GBRules `
            -SourceRoot $SourceRoot `
            -OutputRoot $OutputRoot `
            -PassThru

        $result.Profiles = Build-GBProfiles `
            -SourceRoot $SourceRoot `
            -OutputRoot $OutputRoot `
            -PassThru

        $result.Success = $true
    }
    catch {
        $message = $_.Exception.Message
        $result.Errors.Add($message)

        if (Get-Command -Name Write-GBLog -ErrorAction SilentlyContinue) {
            Write-GBLog `
                -Level ERROR `
                -Message "Falha ao gerar recursos de Firewall: $message"
        }

        throw
    }
    finally {
        $completedAt = Get-Date

        $result.CompletedAt = $completedAt
        $result.Duration = $completedAt - $startedAt
    }

    if ($PassThru) {
        [PSCustomObject]$result
    }
}