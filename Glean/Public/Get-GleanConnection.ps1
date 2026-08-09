<#
.SYNOPSIS
Return the active Glean connection (token redacted).
.DESCRIPTION
Returns a view of the current connection state for inspection. The bearer token is never
returned in plain text; only whether one is set is reported.
.EXAMPLE
Get-GleanConnection
#>
function Get-GleanConnection {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()
    if ($null -eq $script:GleanConnection) {
        Write-Verbose 'No active Glean connection.'
        return $null
    }
    return Get-GleanConnectionView -Connection $script:GleanConnection
}
