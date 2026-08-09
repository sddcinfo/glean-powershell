# Module-scoped connection state, set by Connect-Glean and consumed by Invoke-GleanRequest.
# The connection abstracts the auth provider: Token (Bearer over the REST API) or Cookie
# (a browser SSO WebRequestSession over a web-client API). The HTTP layer branches on AuthMode.

$script:GleanConnection = $null

# Default REST API path prefixes for token mode.
$script:GleanDefaultApiPrefix = @{ client = '/rest/api/v1'; indexing = '/api/index/v1' }

function Get-GleanConnectionOrThrow {
    [CmdletBinding()]
    param()
    if ($null -eq $script:GleanConnection) {
        throw [System.InvalidOperationException]::new(
            'Not connected to Glean. Call Connect-Glean first (-Token or -CookieAuth).')
    }
    return $script:GleanConnection
}

function New-GleanConnection {
    # Build and store the module connection object. Centralized so both auth modes share shape.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidateSet('Token', 'Cookie')][string] $AuthMode,
        [Parameter(Mandatory)][string] $BaseUrl,
        [hashtable] $ApiPrefix,
        [securestring] $Token,
        [Microsoft.PowerShell.Commands.WebRequestSession] $WebSession,
        [string] $ClientVersion,
        [string] $WebOrigin,
        [string] $WebReferer,
        [hashtable] $DefaultHeaders,
        [datetime] $SyncedAt
    )
    $prefix = if ($ApiPrefix) { $ApiPrefix } else { $script:GleanDefaultApiPrefix }
    $script:GleanConnection = [pscustomobject]@{
        AuthMode        = $AuthMode
        BaseUrl         = $BaseUrl.TrimEnd('/')
        ApiPrefix       = $prefix
        Token           = $Token
        WebSession      = $WebSession
        ClientVersion   = $ClientVersion
        WebOrigin       = $WebOrigin
        WebReferer      = $WebReferer
        DefaultHeaders  = if ($DefaultHeaders) { $DefaultHeaders } else { @{} }
        SyncedAt        = $SyncedAt
        LastValidatedAt = $null
        ConnectedAt     = [datetime]::UtcNow
    }
    return $script:GleanConnection
}

function Get-GleanConnectionView {
    # A redacted, safe-to-display projection of the connection. Never exposes secret material.
    [CmdletBinding()]
    param($Connection)
    if ($null -eq $Connection) { return $null }
    return [pscustomobject]@{
        AuthMode        = $Connection.AuthMode
        BaseUrl         = $Connection.BaseUrl
        ApiPrefix       = $Connection.ApiPrefix
        ClientVersion   = $Connection.ClientVersion
        HasToken        = $null -ne $Connection.Token
        HasCookies      = $null -ne $Connection.WebSession
        DefaultHeaders  = $Connection.DefaultHeaders
        SyncedAt        = $Connection.SyncedAt
        LastValidatedAt = $Connection.LastValidatedAt
        ConnectedAt     = $Connection.ConnectedAt
    }
}

function Convert-GleanSecureStringToPlain {
    [CmdletBinding()]
    [OutputType([string])]
    param([securestring] $Secure)
    if ($null -eq $Secure) { return $null }
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secure)
    try {
        return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    }
    finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}
