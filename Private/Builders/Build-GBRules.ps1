function Build-GBRules {
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute(
        'PSReviewUnusedParameter',
        '',
        Justification = 'Parameters reserved for the future rule builder implementation.'
    )]
    param (
        [Parameter(Mandatory)]
        [string]$SourceRoot,

        [Parameter(Mandatory)]
        [string]$OutputRoot,

        [Parameter()]
        [switch]$PassThru
    )

    $result = [PSCustomObject]@{
        Resource = 'Rules'
        Created  = 0
        Updated  = 0
        Skipped  = 0
        Errors   = 0
        Success  = $true
    }

    if ($PassThru) {
        $result
    }
}