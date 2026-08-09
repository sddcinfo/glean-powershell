<#
.SYNOPSIS
Establish a connection to a Glean deployment using an API token or browser SSO cookies.
.DESCRIPTION
Two auth modes:

  Token  - a Bearer API token against the REST API. Use -Instance or -BaseUrl plus -Token
           (or set the token environment variable). Enables the full typed cmdlet surface.

  Cookie - capture a single-sign-on session from a browser for an endpoint protected by an
           identity provider that does not issue API tokens. Use -CookieAuth with -WebAppUrl.
           A browser window opens for you to sign in; the session is captured and stored
           encrypted, then reused (including headless, for example by the MCP server). Cookie
           mode targets the web-client API via Invoke-GleanWebRequest.

All endpoints, domains, versions, ports, and browser paths are parameters. Nothing is hardcoded.
.PARAMETER Instance
Token mode: the deployment name. Expands to https://<instance>-be.glean.com.
.PARAMETER BaseUrl
Token mode: an explicit REST API base URL.
.PARAMETER Token
Token mode: the API bearer token (SecureString or string). Falls back to the GLEAN_API_TOKEN
environment variable.
.PARAMETER CookieAuth
Select cookie/SSO auth mode.
.PARAMETER WebAppUrl
Cookie mode: the sign-in URL of the protected web app. Required.
.PARAMETER ApiBaseUrl
Cookie mode: the API base URL. Defaults to the WebAppUrl origin.
.PARAMETER ApiPathPrefix
Cookie mode: the API path prefix used by Invoke-GleanWebRequest. Default '/rest/api/v1'.
.PARAMETER ClientVersion
Cookie mode: an optional clientVersion query value some deployments require.
.PARAMETER CookieDomain
Cookie mode: the cookie domain to capture. Defaults to the WebAppUrl host.
.PARAMETER Browser
Cookie mode: Auto (default), Edge, or Chrome.
.PARAMETER BrowserPath
Cookie mode: explicit path to the browser executable.
.PARAMETER AllowUnsafeDebugPort
Cookie mode: permit the unauthenticated loopback debug-port transport when the secure pipe
transport is unavailable. Any local process could read the captured session during the brief
capture window. Refused in non-interactive contexts. See SECURITY.md.
.PARAMETER WaitSeconds
Cookie mode: how long to wait for sign-in before giving up. Default 300.
.PARAMETER ActAs
Optional default ActAs header (email) applied to every request.
.PARAMETER AuthType
Optional default auth-type header applied to every request.
.PARAMETER FromStore
Cookie mode: rebuild the connection from a previously stored session without opening a browser.
.EXAMPLE
Connect-Glean -Instance acme -Token (Read-Host -AsSecureString)
.EXAMPLE
Connect-Glean -CookieAuth -WebAppUrl https://<your-glean-host>
#>
function Connect-Glean {
    # Justification: a caller-supplied plaintext token or the GLEAN_API_TOKEN env var must be
    # promoted to a SecureString; -AsPlainText is the supported conversion for that source.
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingConvertToSecureStringWithPlainText', '',
        Justification = 'Promotes a caller-provided plaintext token into a SecureString.')]
    [CmdletBinding(DefaultParameterSetName = 'Instance')]
    [OutputType([void])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Instance')]
        [string] $Instance,

        [Parameter(Mandatory, ParameterSetName = 'BaseUrl')]
        [string] $BaseUrl,

        [Parameter(ParameterSetName = 'Instance')]
        [Parameter(ParameterSetName = 'BaseUrl')]
        [object] $Token,

        [Parameter(Mandatory, ParameterSetName = 'Cookie')]
        [switch] $CookieAuth,

        [Parameter(ParameterSetName = 'Cookie')]
        [string] $WebAppUrl,

        [Parameter(ParameterSetName = 'Cookie')]
        [string] $ApiBaseUrl,

        [Parameter(ParameterSetName = 'Cookie')]
        [string] $ApiPathPrefix = '/rest/api/v1',

        [Parameter(ParameterSetName = 'Cookie')]
        [string] $ClientVersion,

        [Parameter(ParameterSetName = 'Cookie')]
        [string] $CookieDomain,

        [Parameter(ParameterSetName = 'Cookie')]
        [ValidateSet('Auto', 'Edge', 'Chrome')]
        [string] $Browser = 'Auto',

        [Parameter(ParameterSetName = 'Cookie')]
        [string] $BrowserPath,

        [Parameter(ParameterSetName = 'Cookie')]
        [switch] $AllowUnsafeDebugPort,

        [Parameter(ParameterSetName = 'Cookie')]
        [int] $WaitSeconds = 300,

        [Parameter(ParameterSetName = 'Cookie')]
        [switch] $FromStore,

        [Parameter()]
        [string] $ActAs,

        [Parameter()]
        [string] $AuthType
    )

    $defaultHeaders = @{}
    if ($ActAs) { $defaultHeaders['X-Glean-ActAs'] = $ActAs }
    if ($AuthType) { $defaultHeaders['X-Glean-Auth-Type'] = $AuthType }

    if ($PSCmdlet.ParameterSetName -eq 'Cookie') {
        Connect-GleanCookie -WebAppUrl $WebAppUrl -ApiBaseUrl $ApiBaseUrl -ApiPathPrefix $ApiPathPrefix `
            -ClientVersion $ClientVersion -CookieDomain $CookieDomain -Browser $Browser -BrowserPath $BrowserPath `
            -AllowUnsafeDebugPort:$AllowUnsafeDebugPort -WaitSeconds $WaitSeconds -FromStore:$FromStore `
            -DefaultHeaders $defaultHeaders
        return
    }

    if ($PSCmdlet.ParameterSetName -eq 'Instance') {
        $BaseUrl = "https://$Instance-be.glean.com"
    }

    $secure = $null
    if ($null -eq $Token) {
        if ($env:GLEAN_API_TOKEN) {
            $secure = ConvertTo-SecureString $env:GLEAN_API_TOKEN -AsPlainText -Force
        }
        else {
            throw [System.ArgumentException]::new(
                'No token supplied and the GLEAN_API_TOKEN environment variable is not set.', 'Token')
        }
    }
    elseif ($Token -is [securestring]) {
        $secure = $Token
    }
    else {
        $secure = ConvertTo-SecureString ([string]$Token) -AsPlainText -Force
    }

    New-GleanConnection -AuthMode 'Token' -BaseUrl $BaseUrl -Token $secure -DefaultHeaders $defaultHeaders | Out-Null
    Write-Verbose "Connected to Glean (token) at $($BaseUrl.TrimEnd('/'))."
}

function Connect-GleanCookie {
    # Cookie-mode worker: either rebuild from store, or run an interactive browser SSO capture.
    [CmdletBinding()]
    param(
        [string] $WebAppUrl, [string] $ApiBaseUrl, [string] $ApiPathPrefix, [string] $ClientVersion,
        [string] $CookieDomain, [string] $Browser, [string] $BrowserPath,
        [switch] $AllowUnsafeDebugPort, [int] $WaitSeconds, [switch] $FromStore, [hashtable] $DefaultHeaders
    )

    if ($FromStore) {
        $state = Read-GleanCookieState
        if (-not $state) { throw 'No stored cookie session. Run Connect-Glean -CookieAuth -WebAppUrl <url> first.' }
        $c = $state.Config
        $session = New-GleanWebSession -Cookies $state.Cookies
        New-GleanConnection -AuthMode 'Cookie' -BaseUrl $c.ApiBaseUrl -ApiPrefix @{ client = $c.ApiPathPrefix } `
            -WebSession $session -ClientVersion $c.ClientVersion -WebOrigin $c.WebOrigin -WebReferer $c.WebReferer `
            -DefaultHeaders $DefaultHeaders -SyncedAt ([datetime]$c.SyncedAt) | Out-Null
        Write-Verbose "Connected to Glean (cookie, from store) at $($c.ApiBaseUrl)."
        return
    }

    if (-not $WebAppUrl) { throw [System.ArgumentException]::new('-WebAppUrl is required for cookie auth.', 'WebAppUrl') }
    $webUri = [Uri]$WebAppUrl
    $origin = "$($webUri.Scheme)://$($webUri.Authority)"
    $domain = if ($CookieDomain) { $CookieDomain } else { $webUri.Host }
    $apiBase = if ($ApiBaseUrl) { $ApiBaseUrl } else { $origin }

    $browserExe = Find-GleanBrowser -BrowserPath $BrowserPath -Browser $Browser
    $transport = Start-GleanBrowserDebug -BrowserExe $browserExe -Url $WebAppUrl -AllowUnsafeDebugPort:$AllowUnsafeDebugPort
    try {
        Write-Host "Sign in to $WebAppUrl in the browser window. Waiting for the session..." -ForegroundColor Cyan
        $cookies = Wait-GleanCookieCapture -Transport $transport -Domain $domain -TimeoutSec $WaitSeconds
    }
    finally {
        Stop-GleanBrowserDebug -Transport $transport
    }
    if (-not $cookies) {
        throw "No cookies captured for '$domain'. Complete sign-in in the browser window, then re-run Connect-Glean -CookieAuth."
    }

    $config = @{
        WebAppUrl     = $WebAppUrl
        ApiBaseUrl    = $apiBase
        ApiPathPrefix = $ApiPathPrefix
        ClientVersion = $ClientVersion
        CookieDomain  = $domain
        WebOrigin     = $origin
        WebReferer    = "$origin/"
        SyncedAt      = [datetime]::UtcNow.ToString('o')
    }
    Save-GleanCookieState -Config $config -Cookies $cookies

    $session = New-GleanWebSession -Cookies $cookies
    New-GleanConnection -AuthMode 'Cookie' -BaseUrl $apiBase -ApiPrefix @{ client = $ApiPathPrefix } `
        -WebSession $session -ClientVersion $ClientVersion -WebOrigin $origin -WebReferer "$origin/" `
        -DefaultHeaders $DefaultHeaders -SyncedAt ([datetime]::UtcNow) | Out-Null
    Write-Host "Captured $(@($cookies).Count) cookies for $domain." -ForegroundColor Green
}
