# Carrega Classes
Get-ChildItem "$PSScriptRoot\Classes\*.ps1" -ErrorAction SilentlyContinue |
    Sort-Object Name |
    ForEach-Object {
        . $_.FullName
    }

# Carrega módulos privados
Get-ChildItem "$PSScriptRoot\Private\*.ps1" -ErrorAction SilentlyContinue |
    Sort-Object Name |
    ForEach-Object {
        . $_.FullName
    }

# Carrega módulos públicos
Get-ChildItem "$PSScriptRoot\Public\*.ps1" -ErrorAction SilentlyContinue |
    Sort-Object Name |
    ForEach-Object {
        . $_.FullName
    }

Export-ModuleMember -Function *