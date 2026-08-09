# Friendly convenience cmdlets: they build the nested request body internally, work the same in
# token and cookie mode, and return clean output. HTTP seam mocked.

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
}

Describe 'Invoke-GleanChat' {
    Context 'token mode' {
        BeforeAll {
            Connect-Glean -BaseUrl 'https://host.example' -Token 'tok'
            Mock -ModuleName Glean Invoke-GleanHttp {
                [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{
                        messages = @([pscustomobject]@{ fragments = @([pscustomobject]@{ text = 'The roadmap covers X and Y.' }) }) } }
            }
        }
        It 'sends the message in the Glean chat shape to /chat and returns the answer text' {
            $answer = Invoke-GleanChat 'Summarize the roadmap'
            $answer | Should -Be 'The roadmap covers X and Y.'
            Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
                $Uri -match '/rest/api/v1/chat$' -and
                ($Body | ConvertFrom-Json).messages[0].fragments[0].text -eq 'Summarize the roadmap'
            }
        }
        It '-Raw returns the full object' {
            (Invoke-GleanChat 'hi' -Raw).messages | Should -Not -BeNullOrEmpty
        }
    }

    Context 'cookie mode' {
        BeforeAll {
            InModuleScope Glean {
                $s = [Microsoft.PowerShell.Commands.WebRequestSession]::new()
                New-GleanConnection -AuthMode 'Cookie' -BaseUrl 'https://api.example' -ApiPrefix @{ client = '/api/v1' } `
                    -WebSession $s -WebOrigin 'https://app.example' -WebReferer 'https://app.example/' | Out-Null
            }
            Mock -ModuleName Glean Invoke-GleanHttp {
                [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{
                        messages = @([pscustomobject]@{ fragments = @([pscustomobject]@{ text = 'cookie answer' }) }) } }
            }
        }
        It 'routes the same friendly call through the web-client API' {
            Invoke-GleanChat 'hello' | Should -Be 'cookie answer'
            Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter { $Uri -match '/api/v1/chat' -and $null -ne $WebSession }
        }
    }
}

Describe 'Search-Glean' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://host.example' -Token 'tok'
        Mock -ModuleName Glean Invoke-GleanHttp {
            [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ results = @(
                        [pscustomobject]@{ title = 'Onboarding'; url = 'https://g/1'; snippets = @([pscustomobject]@{ text = 'how to onboard' }) }
                        [pscustomobject]@{ document = [pscustomobject]@{ title = 'Policy'; url = 'https://g/2' }; snippets = @([pscustomobject]@{ snippet = 'the policy' }) }
                    ) } }
        }
    }
    It 'returns shaped Title/Url/Snippet objects' {
        $hits = Search-Glean 'onboarding'
        @($hits).Count | Should -Be 2
        $hits[0].Title | Should -Be 'Onboarding'
        $hits[0].Url | Should -Be 'https://g/1'
        $hits[0].Snippet | Should -Be 'how to onboard'
    }
    It 'falls back to the nested document fields and the .snippet variant' {
        $hits = Search-Glean 'x'
        $hits[1].Title | Should -Be 'Policy'
        $hits[1].Snippet | Should -Be 'the policy'
    }
    It 'sends query and pageSize to /search' {
        Search-Glean -Query 'q' -PageSize 25 | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $Uri -match '/rest/api/v1/search$' -and ($Body | ConvertFrom-Json).pageSize -eq 25
        }
    }
    It '-Raw returns the underlying response' {
        (Search-Glean 'q' -Raw).results | Should -Not -BeNullOrEmpty
    }
}
