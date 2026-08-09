<#
.SYNOPSIS
Clear the active Glean connection and its stored token.
.DESCRIPTION
Removes the module-scoped connection state established by Connect-Glean.
.EXAMPLE
Disconnect-Glean
#>
function Disconnect-Glean {
    [CmdletBinding()]
    [OutputType([void])]
    param()
    $script:GleanConnection = $null
    Write-Verbose 'Disconnected from Glean.'
}
