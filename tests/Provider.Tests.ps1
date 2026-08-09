# Auth-provider branching: token mode sends Bearer over the REST path; cookie mode sends the
# WebRequestSession + Origin/Referer + clientVersion over the web-client path; typed cmdlets are
# gated off in cookie mode. The HTTP seam (Invoke-GleanHttp) is mocked.

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
}

Describe 'Token provider' {
    BeforeAll {
        Connect-Glean -BaseUrl 'https://host.example' -Token 'tok'
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } } }
    }
    It 'sends a Bearer header to the REST path' {
        Search-GleanSearch -Query 'hi' | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            $Headers.Authorization -eq 'Bearer tok' -and $Uri -eq 'https://host.example/rest/api/v1/search'
        }
    }
}

Describe 'Cookie provider' {
    BeforeAll {
        InModuleScope Glean {
            $session = [Microsoft.PowerShell.Commands.WebRequestSession]::new()
            New-GleanConnection -AuthMode 'Cookie' -BaseUrl 'https://api.example' -ApiPrefix @{ client = '/api/v1' } `
                -WebSession $session -ClientVersion 'v123' -WebOrigin 'https://app.example' -WebReferer 'https://app.example/' | Out-Null
        }
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } } }
    }

    It 'sends no Bearer, sets Origin/Referer, the web-client path, clientVersion, and the session' {
        Invoke-GleanWebRequest -Endpoint search -Body @{ query = 'hi' } | Out-Null
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -ParameterFilter {
            -not $Headers.ContainsKey('Authorization') -and
            $Headers['Origin'] -eq 'https://app.example' -and
            $Headers['Referer'] -eq 'https://app.example/' -and
            $Uri -eq 'https://api.example/api/v1/search?clientVersion=v123' -and
            $null -ne $WebSession
        }
    }

    It 'gates the typed REST cmdlets off in cookie mode with an actionable error' {
        { Search-GleanSearch -Query 'hi' } | Should -Throw -ExpectedMessage '*Invoke-GleanWebRequest*'
    }

    It 'surfaces resync guidance on 401' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 401; Body = '{}' } }
        { Invoke-GleanWebRequest -Endpoint search -Body @{} } | Should -Throw -ExpectedMessage '*Update-GleanAuth*'
    }
}

Describe 'Connection redaction' {
    It 'never exposes the token or cookies in Get-GleanConnection' {
        Connect-Glean -BaseUrl 'https://host.example' -Token 'super-secret-token'
        $view = Get-GleanConnection
        $view.AuthMode | Should -Be 'Token'
        $view.HasToken | Should -BeTrue
        ($view | Format-List | Out-String) | Should -Not -Match 'super-secret-token'
        $view.PSObject.Properties.Name | Should -Not -Contain 'Token'
        $view.PSObject.Properties.Name | Should -Not -Contain 'WebSession'
    }
}
