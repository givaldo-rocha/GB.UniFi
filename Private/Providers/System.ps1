function Get-GBSystemInformation {

    [CmdletBinding()]
    param()

    $endpoint = Get-GBApiEndpoint `
                    -Category System `
                    -Name Information

    Invoke-GBApi `
        -Method GET `
        -Endpoint $endpoint

}