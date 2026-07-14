#region Session

# Instancia a sessão do módulo
$script:GBSession = [GBSession]::new()


function Get-GBSession {

    return $script:GBSession

}

function Test-GBSession {

    return [bool]$script:GBSession.Connected

}

function Reset-GBSession {

    $script:GBSession.Keys | ForEach-Object {

        switch ($_) {

            "Connected"         { $script:GBSession[$_] = $false }

            "TimeoutSec"        { $script:GBSession[$_] = 30 }

            "IgnoreCertificate" { $script:GBSession[$_] = $true }

            default             { $script:GBSession[$_] = $null }

        }

    }

}

#endregion