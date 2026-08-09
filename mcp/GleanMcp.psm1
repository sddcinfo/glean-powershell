# A Glean MCP server implemented entirely in PowerShell, layered on the Glean module.
# Speaks JSON-RPC 2.0 over stdio (newline-delimited) and exposes Glean Search / Chat /
# Read-Document / People / Recommendations as MCP tools, replicating the shape of the
# official @gleanwork MCP server. An optional generic 'glean_invoke' tool (off by default)
# exposes the full 112-operation surface.
#
# The protocol handling (New-GleanMcpResponse) is separated from the stdio pump
# (Start-GleanMcpServer) so it can be unit-tested without process plumbing.

$script:GleanMcpServerInfo = @{ name = 'glean-powershell'; version = '1.0.0' }
$script:GleanMcpProtocol = '2024-11-05'

function Get-GleanMcpTools {
    [CmdletBinding()]
    param([bool] $AllowInvoke)

    $tools = [System.Collections.Generic.List[object]]::new()

    $tools.Add(@{
        name        = 'glean_search'
        description = 'Search the company knowledge base via Glean and return ranked results (title, URL, snippet).'
        inputSchema = @{
            type       = 'object'
            properties = @{
                query    = @{ type = 'string'; description = 'The search query.' }
                pageSize = @{ type = 'integer'; description = 'Maximum results to return (default 10).' }
            }
            required   = @('query')
        }
    })

    $tools.Add(@{
        name        = 'glean_chat'
        description = 'Ask Glean Assistant a question grounded in company knowledge and return its answer.'
        inputSchema = @{
            type       = 'object'
            properties = @{ message = @{ type = 'string'; description = 'The question or instruction for Glean Assistant.' } }
            required   = @('message')
        }
    })

    $tools.Add(@{
        name        = 'glean_read_document'
        description = 'Fetch the contents/metadata of a specific Glean-indexed document by id or url.'
        inputSchema = @{
            type       = 'object'
            properties = @{
                id  = @{ type = 'string'; description = 'Glean document id.' }
                url = @{ type = 'string'; description = 'Document URL (alternative to id).' }
            }
        }
    })

    $tools.Add(@{
        name        = 'glean_people_search'
        description = 'Search the company directory (people/teams) via Glean.'
        inputSchema = @{
            type       = 'object'
            properties = @{ query = @{ type = 'string'; description = 'Name or attribute to search for.' } }
            required   = @('query')
        }
    })

    if ($AllowInvoke) {
        $tools.Add(@{
            name        = 'glean_invoke'
            description = 'Advanced: invoke any Glean cmdlet from the module by name with a JSON body. Use only when a specific tool does not exist.'
            inputSchema = @{
                type       = 'object'
                properties = @{
                    cmdlet = @{ type = 'string'; description = 'Glean cmdlet name, e.g. Search-GleanSearch.' }
                    body   = @{ type = 'object'; description = 'The request body passed verbatim to the cmdlet -Body parameter.' }
                }
                required   = @('cmdlet')
            }
        })
    }

    return $tools.ToArray()
}

function Invoke-GleanMcpTool {
    [CmdletBinding()]
    param([string] $Name, [hashtable] $Arguments, [bool] $AllowInvoke)

    $Arguments = $Arguments ?? @{}
    # Route each tool over the active provider: typed REST cmdlets in token mode, the web-client
    # API via Invoke-GleanWebRequest in cookie mode.
    $cookie = ((Get-GleanConnection).AuthMode -eq 'Cookie')
    switch ($Name) {
        'glean_search' {
            if (-not $Arguments['query']) { throw "Missing required argument 'query'." }
            $pageSize = if ($Arguments.ContainsKey('pageSize') -and $Arguments['pageSize']) { [int]$Arguments['pageSize'] } else { 10 }
            $r = if ($cookie) { Invoke-GleanWebRequest -Endpoint 'search' -Body @{ query = [string]$Arguments['query']; pageSize = $pageSize } }
            else { Search-GleanSearch -Query ([string]$Arguments['query']) -PageSize $pageSize }
            return (Format-GleanSearchText $r)
        }
        'glean_chat' {
            if (-not $Arguments['message']) { throw "Missing required argument 'message'." }
            $body = @{ messages = @(@{ author = 'USER'; fragments = @(@{ text = [string]$Arguments['message'] }) }) }
            $r = if ($cookie) { Invoke-GleanWebRequest -Endpoint 'chat' -Body $body } else { New-GleanChat -Body $body }
            return (Format-GleanChatText $r)
        }
        'glean_read_document' {
            $spec = @{}
            if ($Arguments['id']) { $spec['id'] = [string]$Arguments['id'] }
            if ($Arguments['url']) { $spec['url'] = [string]$Arguments['url'] }
            if ($spec.Count -eq 0) { throw "Provide either 'id' or 'url'." }
            $r = if ($cookie) { Invoke-GleanWebRequest -Endpoint 'getdocuments' -Body @{ documentSpecs = @($spec) } }
            else { Get-GleanDocument -Body @{ documentSpecs = @($spec) } }
            return ($r | ConvertTo-Json -Depth 20)
        }
        'glean_people_search' {
            if (-not $Arguments['query']) { throw "Missing required argument 'query'." }
            $r = if ($cookie) { Invoke-GleanWebRequest -Endpoint 'people' -Body @{ query = [string]$Arguments['query'] } }
            else { New-GleanEntity -Body @{ query = [string]$Arguments['query'] } }
            return ($r | ConvertTo-Json -Depth 12)
        }
        'glean_invoke' {
            if (-not $AllowInvoke) { throw "glean_invoke is disabled. Set GLEAN_MCP_ALLOW_INVOKE=1 to enable." }
            $cmd = [string]$Arguments['cmdlet']
            if (-not $cmd) { throw "Missing required argument 'cmdlet'." }
            $resolved = Get-Command -Module Glean -Name $cmd -ErrorAction SilentlyContinue
            if (-not $resolved) { throw "Unknown or non-Glean cmdlet: $cmd" }
            $params = @{}
            if ($Arguments['body']) { $params['Body'] = ([hashtable]$Arguments['body']) }
            $r = & $resolved @params
            return ($r | ConvertTo-Json -Depth 20)
        }
        default { throw "Unknown tool: $Name" }
    }
}

function Format-GleanSearchText {
    param($Response)
    $results = $Response.results
    if (-not $results) { return ($Response | ConvertTo-Json -Depth 8) }
    $lines = foreach ($r in $results) {
        $title = $r.title ?? $r.document.title
        $url = $r.url ?? $r.document.url
        # -join yields '' (not $null) for a missing field, so ?? would never fall through; choose the
        # non-empty source explicitly so responses carrying snippet text under .snippet still render.
        $snippet = ($r.snippets.text -join ' ')
        if ([string]::IsNullOrWhiteSpace($snippet)) { $snippet = ($r.snippets.snippet -join ' ') }
        "- $title`n  $url`n  $snippet".TrimEnd()
    }
    return ($lines -join "`n")
}

function Format-GleanChatText {
    param($Response)
    $fragments = $Response.messages.fragments.text
    if ($fragments) { return ($fragments -join '') }
    return ($Response | ConvertTo-Json -Depth 12)
}

function New-GleanMcpResponse {
    <#
    .SYNOPSIS
    Handle one parsed JSON-RPC request and return the response object (or $null for
    notifications, which get no reply). Pure function of its inputs -> unit-testable.
    #>
    [CmdletBinding()]
    param([hashtable] $Request, [bool] $AllowInvoke)

    $id = if ($Request.ContainsKey('id')) { $Request['id'] } else { $null }
    $method = [string]$Request['method']
    $params = if ($Request['params'] -is [hashtable]) { $Request['params'] } else { @{} }

    switch ($method) {
        'initialize' {
            $proto = if ($params['protocolVersion']) { [string]$params['protocolVersion'] } else { $script:GleanMcpProtocol }
            return @{ jsonrpc = '2.0'; id = $id; result = @{
                    protocolVersion = $proto
                    capabilities    = @{ tools = @{} }
                    serverInfo      = $script:GleanMcpServerInfo
                } }
        }
        'notifications/initialized' { return $null }
        'notifications/cancelled' { return $null }
        'ping' { return @{ jsonrpc = '2.0'; id = $id; result = @{} } }
        'tools/list' {
            return @{ jsonrpc = '2.0'; id = $id; result = @{ tools = (Get-GleanMcpTools -AllowInvoke $AllowInvoke) } }
        }
        'tools/call' {
            $name = [string]$params['name']
            $arguments = if ($params['arguments'] -is [hashtable]) { $params['arguments'] } else { @{} }
            try {
                $text = Invoke-GleanMcpTool -Name $name -Arguments $arguments -AllowInvoke $AllowInvoke
                return @{ jsonrpc = '2.0'; id = $id; result = @{
                        content = @(@{ type = 'text'; text = [string]$text }); isError = $false } }
            }
            catch {
                return @{ jsonrpc = '2.0'; id = $id; result = @{
                        content = @(@{ type = 'text'; text = "Error: $($_.Exception.Message)" }); isError = $true } }
            }
        }
        default {
            if ($null -ne $id) {
                return @{ jsonrpc = '2.0'; id = $id; error = @{ code = -32601; message = "Method not found: $method" } }
            }
            return $null
        }
    }
}

function Start-GleanMcpServer {
    <#
    .SYNOPSIS
    Run the stdio JSON-RPC loop. stdout carries protocol messages only; all logging goes to
    stderr so it never corrupts the stream.
    #>
    [CmdletBinding()]
    param(
        [string] $Instance = $env:GLEAN_INSTANCE,
        [string] $BaseUrl = $env:GLEAN_BASE_URL,
        [string] $Token = $env:GLEAN_API_TOKEN,
        [string] $ActAs = $env:GLEAN_ACT_AS,
        [string] $AuthMode = $env:GLEAN_AUTH_MODE
    )

    $VerbosePreference = 'SilentlyContinue'
    $InformationPreference = 'SilentlyContinue'
    $allowInvoke = ($env:GLEAN_MCP_ALLOW_INVOKE -eq '1')

    function Write-GleanMcpLog { param([string] $Message) [Console]::Error.WriteLine("[glean-mcp] $Message") }

    if ($AuthMode -eq 'cookie') {
        # Reuse the SSO session captured by a prior interactive Connect-Glean -CookieAuth. Validate it
        # before serving; a dead session must fail closed with a clear re-sync instruction, not later
        # as opaque tool errors.
        try { Connect-Glean -CookieAuth -FromStore }
        catch {
            Write-GleanMcpLog "No stored SSO session. run: Connect-Glean -CookieAuth -WebAppUrl <url>  to sync, then restart."
            exit 1
        }
        if (-not (Test-GleanConnection)) {
            Write-GleanMcpLog "Stored SSO session is expired or invalid. run: Update-GleanAuth  to re-sync, then restart."
            exit 1
        }
        Write-GleanMcpLog 'Connected via stored SSO session.'
    }
    else {
        try {
            if ($BaseUrl) { Connect-Glean -BaseUrl $BaseUrl -Token $Token -ActAs $ActAs }
            elseif ($Instance) { Connect-Glean -Instance $Instance -Token $Token -ActAs $ActAs }
            else { Write-GleanMcpLog 'No GLEAN_INSTANCE or GLEAN_BASE_URL set; tools will fail until connected.' }
        }
        catch { Write-GleanMcpLog "Connect-Glean failed: $($_.Exception.Message)" }
    }

    Write-GleanMcpLog "Ready (authMode=$(if ($AuthMode) { $AuthMode } else { 'token' }), allowInvoke=$allowInvoke). Waiting for JSON-RPC on stdin."

    while ($null -ne ($line = [Console]::In.ReadLine())) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        try { $request = $line | ConvertFrom-Json -Depth 64 -AsHashtable }
        catch { Write-GleanMcpLog "Bad JSON: $($_.Exception.Message)"; continue }

        $response = New-GleanMcpResponse -Request $request -AllowInvoke $allowInvoke
        if ($null -ne $response) {
            [Console]::Out.WriteLine(($response | ConvertTo-Json -Depth 64 -Compress))
            [Console]::Out.Flush()
        }
    }
    Write-GleanMcpLog 'stdin closed; exiting.'
}

Export-ModuleMember -Function Start-GleanMcpServer, New-GleanMcpResponse, Get-GleanMcpTools, Invoke-GleanMcpTool
