<#
.SYNOPSIS
Probe whether the active connection can authenticate, without throwing.
.DESCRIPTION
Issues a cheap authenticated request and returns $true on success, $false otherwise. In cookie
mode this detects an expired or invalidated SSO session so callers (including the MCP server at
startup) can prompt for a re-sync rather than failing later with an opaque error. On success the
connection's LastValidatedAt is updated.
.PARAMETER Endpoint
Cookie mode: the endpoint to probe. Default 'checkauth'.
.EXAMPLE
if (-not (Test-GleanConnection)) { Connect-Glean -CookieAuth -WebAppUrl https://<your-glean-host> }
#>
function Test-GleanConnection {
    [CmdletBinding()]
    [OutputType([bool])]
    param([string] $Endpoint = 'checkauth')

    $conn = $script:GleanConnection
    if ($null -eq $conn) { return $false }

    try {
        if ($conn.AuthMode -eq 'Cookie') {
            Invoke-GleanWebRequest -Endpoint $Endpoint -Method POST -Body @{} -ErrorAction Stop | Out-Null
        }
        else {
            # Token mode: a minimal authenticated call. Any non-auth error still proves the token works.
            Invoke-GleanRequest -Api client -Method POST -Path '/search' -Body @{ query = '' } -ErrorAction Stop | Out-Null
        }
        $conn.LastValidatedAt = [datetime]::UtcNow
        return $true
    }
    catch {
        $msg = $_.Exception.Message
        if ($msg -match 'HTTP 4(01|03)' -or $_.Exception -is [System.UnauthorizedAccessException]) {
            return $false
        }
        # A non-auth error (for example a 400 on the probe body) still means auth succeeded.
        $conn.LastValidatedAt = [datetime]::UtcNow
        return $true
    }
}
