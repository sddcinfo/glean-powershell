<#
.SYNOPSIS
Call a web-client API endpoint using the active cookie/SSO session.
.DESCRIPTION
The supported way to reach the web-client API in cookie auth mode. Builds the URL from the
connection base URL, the configured API path prefix, the endpoint name, and the optional
clientVersion, attaches the SSO session and the web-app Origin/Referer headers, and returns the
parsed response. The typed REST cmdlets are not used in cookie mode (their request shapes are
verified only against the REST API).
.PARAMETER Endpoint
The endpoint name or relative path under the configured API path prefix, for example 'search'.
.PARAMETER Body
The request body as a hashtable (sent as JSON) or a pre-serialized JSON string.
.PARAMETER Method
HTTP method. Default POST.
.PARAMETER Raw
Return the raw response text instead of a parsed object.
.EXAMPLE
Invoke-GleanWebRequest -Endpoint search -Body @{ query = 'onboarding'; pageSize = 10 }
#>
function Invoke-GleanWebRequest {
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)][string] $Endpoint,
        [object] $Body,
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')][string] $Method = 'POST',
        [switch] $Raw
    )

    $conn = Get-GleanConnectionOrThrow
    if ($conn.AuthMode -ne 'Cookie') {
        throw [System.InvalidOperationException]::new(
            'Invoke-GleanWebRequest requires a cookie/SSO connection. Connect with -CookieAuth.')
    }

    $prefix = $conn.ApiPrefix['client']
    $uri = "$($conn.BaseUrl)$prefix/$($Endpoint.TrimStart('/'))"
    if ($conn.ClientVersion) {
        $uri += "?clientVersion=" + [uri]::EscapeDataString($conn.ClientVersion)
    }

    $headers = Get-GleanHeaders -Connection $conn -Header $null

    $http = @{ Uri = $uri; Method = $Method; Headers = $headers; WebSession = $conn.WebSession }
    if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body -and $Method -ne 'GET') {
        $http['Body'] = if ($Body -is [string]) { $Body } else { $Body | ConvertTo-Json -Depth 64 -Compress }
        $http['ContentType'] = 'application/json'
    }

    $result = Invoke-GleanHttp @http
    if ($result.StatusCode -ge 200 -and $result.StatusCode -lt 300) {
        return $result.Body
    }
    if ($result.StatusCode -eq 401 -or $result.StatusCode -eq 403) {
        throw [System.UnauthorizedAccessException]::new(
            "Glean web request returned HTTP $($result.StatusCode). The SSO session may have expired; " +
            "run Update-GleanAuth to re-sync.")
    }
    Resolve-GleanError -StatusCode $result.StatusCode -ResponseBody $result.Body -Method $Method -Uri $uri
}
