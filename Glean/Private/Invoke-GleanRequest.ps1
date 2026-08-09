# The single HTTP chokepoint for every generated cmdlet. Resolves the connection, builds the
# URI (base + api segment + path with encoded path params + query), attaches auth + headers,
# invokes the API, applies an idempotent-only retry policy for 429/503, and converts failures
# into structured terminating errors. Paging is delegated to Invoke-GleanPage when -All is set.

function Invoke-GleanRequest {
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)][ValidateSet('client', 'indexing')][string] $Api,
        [Parameter(Mandatory)][string] $Method,
        [Parameter(Mandatory)][string] $Path,
        [hashtable] $PathParam,
        [hashtable] $Query,
        [hashtable] $QueryMeta,
        [hashtable] $Header,
        [object]    $Body,
        [switch]    $Idempotent,
        [switch]    $Raw,
        [switch]    $All,
        [hashtable] $Paginate,
        [int]       $MaxRetries = 3
    )

    $conn = Get-GleanConnectionOrThrow

    if ($conn.AuthMode -eq 'Cookie') {
        throw [System.InvalidOperationException]::new(
            "The typed REST cmdlets are not verified against the web-client API used by cookie/SSO auth. " +
            "Use Invoke-GleanWebRequest for cookie mode, or connect with -Token to use the typed cmdlets.")
    }

    if ($All -and $Paginate) {
        return Invoke-GleanPage -Api $Api -Method $Method -Path $Path -PathParam $PathParam `
            -Query $Query -QueryMeta $QueryMeta -Header $Header -Body $Body -Paginate $Paginate -Raw:$Raw
    }

    $uri = Get-GleanUri -Connection $conn -Api $Api -Path $Path -PathParam $PathParam -Query $Query -QueryMeta $QueryMeta
    $headers = Get-GleanHeaders -Connection $conn -Header $Header

    $http = @{ Uri = $uri; Method = $Method; Headers = $headers }
    if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body -and $Method -ne 'GET') {
        $http['Body'] = ($Body | ConvertTo-Json -Depth 64 -Compress)
        $http['ContentType'] = 'application/json'
    }

    $attempt = 0
    while ($true) {
        $attempt++
        $result = Invoke-GleanHttp @http

        if ($result.StatusCode -ge 200 -and $result.StatusCode -lt 300) {
            return $result.Body
        }

        if (($result.StatusCode -eq 429 -or $result.StatusCode -eq 503) -and $Idempotent -and $attempt -le $MaxRetries) {
            $delay = [math]::Min([math]::Pow(2, $attempt), 30)
            Write-Verbose "Glean: HTTP $($result.StatusCode) on idempotent $Method $Path; retry $attempt/$MaxRetries after ${delay}s."
            Start-Sleep -Seconds $delay
            continue
        }

        Resolve-GleanError -StatusCode $result.StatusCode -ResponseBody $result.Body -Method $Method -Uri $uri
    }
}

function Get-GleanUri {
    [CmdletBinding()]
    [OutputType([string])]
    param($Connection, [string] $Api, [string] $Path, [hashtable] $PathParam, [hashtable] $Query, [hashtable] $QueryMeta)

    $segment = $Connection.ApiPrefix[$Api]
    if (-not $segment) { $segment = if ($Api -eq 'indexing') { '/api/index/v1' } else { '/rest/api/v1' } }
    $resolvedPath = $Path
    if ($PathParam) {
        foreach ($key in $PathParam.Keys) {
            $enc = [uri]::EscapeDataString([string]$PathParam[$key])
            $resolvedPath = $resolvedPath.Replace("{$key}", $enc)
        }
    }
    $qs = ConvertTo-GleanQueryString -Query $Query -QueryMeta $QueryMeta
    if ($Connection.ClientVersion) {
        $cv = 'clientVersion=' + [uri]::EscapeDataString($Connection.ClientVersion)
        $qs = if ($qs) { "$qs&$cv" } else { "?$cv" }
    }
    return "$($Connection.BaseUrl)$segment$resolvedPath$qs"
}

function Get-GleanHeaders {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param($Connection, [hashtable] $Header)

    $headers = @{}
    if ($Connection.AuthMode -eq 'Cookie') {
        # Cookie mode authenticates via the WebRequestSession; emulate the web app's headers.
        if ($Connection.WebOrigin) { $headers['Origin'] = $Connection.WebOrigin }
        if ($Connection.WebReferer) { $headers['Referer'] = $Connection.WebReferer }
    }
    else {
        $token = Convert-GleanSecureStringToPlain $Connection.Token
        $headers['Authorization'] = "Bearer $token"
    }
    foreach ($d in $Connection.DefaultHeaders.Keys) { $headers[$d] = $Connection.DefaultHeaders[$d] }
    if ($Header) {
        foreach ($k in $Header.Keys) {
            if ($null -ne $Header[$k] -and $Header[$k] -ne '') { $headers[$k] = $Header[$k] }
        }
    }
    return $headers
}
