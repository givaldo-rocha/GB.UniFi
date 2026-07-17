Import-Module "$PSScriptRoot\..\GB.Unifi.psd1" -Force

Initialize-GBLogger

Write-GBLog -Level INFO -Message "Logger initialized"

Write-GBLog -Level WARN -Message "Firewall discovery started"

Write-GBLog -Level ERROR -Message "This is a test error"

Get-GBLogFile