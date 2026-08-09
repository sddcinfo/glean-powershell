<#
.SYNOPSIS
Re-sync an expired cookie/SSO session by reopening the browser sign-in.
.DESCRIPTION
The recovery path when a stored SSO session has expired or been invalidated. Reuses the stored
cookie-mode configuration (web app URL, API base, domain) and runs the browser capture again.
Token connections do not need this.
.PARAMETER AllowUnsafeDebugPort
Permit the loopback debug-port transport when the secure pipe transport is unavailable. See SECURITY.md.
.PARAMETER WaitSeconds
How long to wait for sign-in. Default 300.
.EXAMPLE
Update-GleanAuth
#>
function Update-GleanAuth {
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [switch] $AllowUnsafeDebugPort,
        [int] $WaitSeconds = 300
    )

    $state = Read-GleanCookieState
    if (-not $state) {
        throw 'No stored cookie session to refresh. Run Connect-Glean -CookieAuth -WebAppUrl <url> first.'
    }
    $c = $state.Config
    Connect-Glean -CookieAuth -WebAppUrl $c.WebAppUrl -ApiBaseUrl $c.ApiBaseUrl -ApiPathPrefix $c.ApiPathPrefix `
        -ClientVersion $c.ClientVersion -CookieDomain $c.CookieDomain `
        -AllowUnsafeDebugPort:$AllowUnsafeDebugPort -WaitSeconds $WaitSeconds
    Write-Verbose 'Cookie session refreshed.'
}
