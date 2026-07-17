Import-Module "$PSScriptRoot\..\..\GB.Unifi.psd1" -Force

$config = Get-GBConfiguration

$config

$config.Settings.Framework

$config.ApiProfile

$config.ApiMap.Authentication