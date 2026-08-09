# Behavioral tests for the hand-written runtime core, exercised through real generated
# cmdlets with the single HTTP seam (Invoke-GleanHttp) mocked.

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
}

Describe 'Connection' {
    It 'requires a connection before issuing requests' {
        Disconnect-Glean
        { Search-GleanSearch -Query 'x' } | Should -Throw -ExpectedMessage '*Not connected*'
    }

    It 'expands -Instance into the be.glean.com base URL' {
        Connect-Glean -Instance 'acme' -Token 'tok'
        (Get-GleanConnection).BaseUrl | Should -Be 'https://acme-be.glean.com'
    }

    It 'never returns the token in plain text' {
        Connect-Glean -Instance 'acme' -Token 'super-secret'
        $view = Get-GleanConnection
        $view.HasToken | Should -BeTrue
        ($view | Format-List | Out-String) | Should -Not -Match 'super-secret'
    }
}

Describe 'Request construction' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok' -ActAs 'boss@acme.com'
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } } }
    }

    It 'sends a Bearer Authorization header' {
        Search-GleanSearch -Query 'hello' | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $Headers.Authorization -eq 'Bearer tok'
        }
    }

    It 'applies the connection default ActAs header' {
        Search-GleanSearch -Query 'hello' | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $Headers['X-Glean-ActAs'] -eq 'boss@acme.com'
        }
    }

    It 'targets the client api segment and path' {
        Search-GleanSearch -Query 'hello' | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $Uri -eq 'https://test-be.glean.com/rest/api/v1/search' -and $Method -eq 'POST'
        }
    }

    It 'serializes the request body as JSON containing the bound fields' {
        Search-GleanSearch -Query 'hello' -PageSize 5 | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            ($Body | ConvertFrom-Json).query -eq 'hello' -and ($Body | ConvertFrom-Json).pageSize -eq 5
        }
    }

    It 'passes a -Body hashtable through verbatim (Body parameter set)' {
        Search-GleanSearch -Body @{ query = 'verbatim'; custom = @{ nested = $true } } | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $parsed = $Body | ConvertFrom-Json
            $parsed.query -eq 'verbatim' -and $parsed.custom.nested -eq $true
        }
    }
}

Describe 'Path parameter encoding' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = $null } }
    }
    It 'substitutes and URL-encodes path parameters' {
        Get-GleanAgent -AgentId 'a b/c' | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $Uri -eq 'https://test-be.glean.com/rest/api/v1/agents/a%20b%2Fc'
        }
    }
}

Describe 'Query serialization (style/explode)' {
    BeforeAll {
        Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    }
    It 'explodes array query params by default (explode=true)' {
        InModuleScope Glean {
            ConvertTo-GleanQueryString -Query @{ tag = @('a', 'b') } -QueryMeta @{} |
                Should -Be '?tag=a&tag=b'
        }
    }
    It 'comma-joins array query params when explode=false (comma is the delimiter, not encoded)' {
        InModuleScope Glean {
            ConvertTo-GleanQueryString -Query @{ tag = @('a', 'b') } -QueryMeta @{ tag = @{ style = 'form'; explode = $false } } |
                Should -Be '?tag=a,b'
        }
    }
}

Describe 'Retry policy' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
        Mock -ModuleName Glean Start-Sleep {}
    }

    It 'retries an idempotent GET on HTTP 429 then succeeds' {
        $script:calls = 0
        Mock -ModuleName Glean Invoke-GleanHttp {
            $script:calls++
            if ($script:calls -lt 3) { return [pscustomobject]@{ StatusCode = 429; Body = '{}' } }
            return [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } }
        }
        Get-GleanAgent -AgentId 'x' | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -Times 3
    }

    It 'does NOT retry a non-idempotent POST on HTTP 429' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 429; Body = '{"errorMessage":"rate limited"}' } }
        { Search-GleanSearch -Query 'hi' } | Should -Throw
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -Times 1
    }

    It 'retries a non-idempotent POST when -RetryUnsafe is set' {
        $script:calls2 = 0
        Mock -ModuleName Glean Invoke-GleanHttp {
            $script:calls2++
            if ($script:calls2 -lt 2) { return [pscustomobject]@{ StatusCode = 503; Body = '{}' } }
            return [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } }
        }
        Search-GleanSearch -Query 'hi' -RetryUnsafe | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -Times 2
    }
}

Describe 'Error handling' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
    }
    It 'throws a structured error carrying the status and server message' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 400; Body = '{"errorMessage":"bad query"}' } }
        { Search-GleanSearch -Query 'x' } | Should -Throw -ExpectedMessage '*HTTP 400*bad query*'
    }
}

Describe 'ShouldProcess' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = $null } }
    }
    It '-WhatIf on a mutating cmdlet does not reach the HTTP layer' {
        Remove-GleanAnnouncement -Body @{ id = '1' } -WhatIf
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -Times 0
    }
}

Describe 'Pagination' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
    }
    It '-All follows the cursor and accumulates the item collection' {
        $script:page = 0
        Mock -ModuleName Glean Invoke-GleanHttp {
            $script:page++
            if ($script:page -eq 1) {
                return [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ results = @('a', 'b'); cursor = 'next'; hasMoreResults = $true } }
            }
            return [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ results = @('c'); cursor = $null; hasMoreResults = $false } }
        }
        $all = Search-GleanSearch -Query 'x' -All
        $all | Should -Be @('a', 'b', 'c')
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -Times 2
    }
}
