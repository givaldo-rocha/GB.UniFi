function Build-GBProfiles {

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute(
        'PSReviewUnusedParameter',
        '',
        Justification = 'Parameters reserved for the future profile builder implementation.'
    )]
    param (

        [Parameter(Mandatory)]
        [string]$SourceRoot,

        [Parameter(Mandatory)]
        [string]$OutputRoot,

        [Parameter()]
        [switch]$PassThru
    )

    $Result = [PSCustomObject]@{
        Resource = 'Profiles'
        Created  = 0
        Updated  = 0
        Skipped  = 0
        Errors   = 0
        Success  = $true
    }

    if ($PassThru) {
        $Result
    }
}