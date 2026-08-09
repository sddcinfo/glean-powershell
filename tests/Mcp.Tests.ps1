# Tests for the PowerShell MCP server: JSON-RPC protocol handling and tool dispatch
# (with the Glean HTTP seam mocked), plus a stdio integration smoke test.

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    Import-Module (Join-Path $PSScriptRoot '..' 'mcp' 'GleanMcp.psm1') -Force
    $script:EntryScript = Join-Path $PSScriptRoot '..' 'mcp' 'Start-GleanMcpServer.ps1'
}

Describe 'JSON-RPC protocol' {
    It 'responds to initialize with protocol version and serverInfo' {
        $r = New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; id = 1; method = 'initialize'; params = @{ protocolVersion = '2024-11-05' } } -AllowInvoke $false
        $r.id | Should -Be 1
        $r.result.protocolVersion | Should -Be '2024-11-05'
        $r.result.serverInfo.name | Should -Be 'glean-powershell'
        $r.result.capabilities.ContainsKey('tools') | Should -BeTrue
    }

    It 'returns no response for the initialized notification' {
        New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; method = 'notifications/initialized' } -AllowInvoke $false |
            Should -BeNullOrEmpty
    }

    It 'answers ping' {
        (New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; id = 9; method = 'ping' } -AllowInvoke $false).id | Should -Be 9
    }

    It 'returns method-not-found for unknown requests' {
        $r = New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; id = 2; method = 'bogus/method' } -AllowInvoke $false
        $r.error.code | Should -Be -32601
    }
}

Describe 'tools/list' {
    It 'lists the core Glean tools' {
        $r = New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; id = 3; method = 'tools/list' } -AllowInvoke $false
        $names = $r.result.tools.name
        $names | Should -Contain 'glean_search'
        $names | Should -Contain 'glean_chat'
        $names | Should -Contain 'glean_read_document'
        $names | Should -Contain 'glean_people_search'
        $names | Should -Not -Contain 'glean_invoke'
    }

    It 'exposes glean_invoke only when allowed' {
        $r = New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; id = 4; method = 'tools/list' } -AllowInvoke $true
        $r.result.tools.name | Should -Contain 'glean_invoke'
    }

    It 'every tool has a valid object inputSchema' {
        $tools = (New-GleanMcpResponse -Request @{ jsonrpc = '2.0'; id = 5; method = 'tools/list' } -AllowInvoke $true).result.tools
        foreach ($t in $tools) {
            $t.name | Should -Not -BeNullOrEmpty
            $t.description | Should -Not -BeNullOrEmpty
            $t.inputSchema.type | Should -Be 'object'
        }
    }
}

Describe 'tools/call' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
        Mock -ModuleName Glean Invoke-GleanHttp {
            [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{
                    results = @(
                        [pscustomobject]@{ title = 'Q3 Roadmap'; url = 'https://glean/doc/1'; snippets = @([pscustomobject]@{ text = 'roadmap details' }) }
                    )
                } }
        }
    }

    It 'glean_search returns formatted results, isError false' {
        $r = New-GleanMcpResponse -AllowInvoke $false -Request @{
            jsonrpc = '2.0'; id = 6; method = 'tools/call'
            params  = @{ name = 'glean_search'; arguments = @{ query = 'roadmap'; pageSize = 5 } }
        }
        $r.result.isError | Should -BeFalse
        $r.result.content[0].type | Should -Be 'text'
        $r.result.content[0].text | Should -Match 'Q3 Roadmap'
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter { $Uri -match '/rest/api/v1/search$' }
    }

    It 'reports a tool error as isError true rather than throwing' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 400; Body = '{"errorMessage":"bad"}' } }
        $r = New-GleanMcpResponse -AllowInvoke $false -Request @{
            jsonrpc = '2.0'; id = 7; method = 'tools/call'
            params  = @{ name = 'glean_search'; arguments = @{ query = 'x' } }
        }
        $r.result.isError | Should -BeTrue
        $r.result.content[0].text | Should -Match 'Error:'
    }

    It 'rejects glean_invoke when not allowed' {
        $r = New-GleanMcpResponse -AllowInvoke $false -Request @{
            jsonrpc = '2.0'; id = 8; method = 'tools/call'
            params  = @{ name = 'glean_invoke'; arguments = @{ cmdlet = 'Search-GleanSearch' } }
        }
        $r.result.isError | Should -BeTrue
        $r.result.content[0].text | Should -Match 'disabled'
    }
}

Describe 'stdio integration' {
    It 'handles a real initialize + tools/list over stdin/stdout' {
        $input = @(
            '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05"}}'
            '{"jsonrpc":"2.0","method":"notifications/initialized"}'
            '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
        ) -join "`n"

        $pwsh = (Get-Process -Id $PID).Path
        $out = $input | & $pwsh -NoProfile -File $EntryScript 2>$null
        $lines = @($out | Where-Object { $_ -match '^\{' })

        $lines.Count | Should -Be 2   # initialize + tools/list (the notification gets no reply)
        $init = $lines[0] | ConvertFrom-Json
        $init.result.serverInfo.name | Should -Be 'glean-powershell'
        $list = $lines[1] | ConvertFrom-Json
        $list.result.tools.name | Should -Contain 'glean_search'
    }
}
