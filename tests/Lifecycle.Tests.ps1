# Cookie session lifecycle: Test-GleanConnection distinguishes auth failure from other errors,
# and the MCP server fails closed with a re-sync instruction when the stored session is missing.

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    Import-Module (Join-Path $PSScriptRoot '..' 'mcp' 'GleanMcp.psm1') -Force
    $script:EntryScript = Join-Path $PSScriptRoot '..' 'mcp' 'Start-GleanMcpServer.ps1'
}

Describe 'Test-GleanConnection' {
    BeforeEach {
        InModuleScope Glean {
            $session = [Microsoft.PowerShell.Commands.WebRequestSession]::new()
            New-GleanConnection -AuthMode 'Cookie' -BaseUrl 'https://api.example' -ApiPrefix @{ client = '/api/v1' } `
                -WebSession $session -WebOrigin 'https://app.example' -WebReferer 'https://app.example/' | Out-Null
        }
    }

    It 'returns false when the session is unauthorized (401)' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 401; Body = '{}' } }
        Test-GleanConnection | Should -BeFalse
    }

    It 'returns true when auth succeeds (200)' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } } }
        Test-GleanConnection | Should -BeTrue
        (Get-GleanConnection).LastValidatedAt | Should -Not -BeNullOrEmpty
    }

    It 'treats a non-auth error (400) as authenticated' {
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 400; Body = '{"errorMessage":"bad body"}' } }
        Test-GleanConnection | Should -BeTrue
    }

    It 'returns false when there is no connection' {
        Disconnect-Glean
        Test-GleanConnection | Should -BeFalse
    }
}

Describe 'MCP cookie-mode startup (fail closed)' {
    It 'exits non-zero with a re-sync instruction when no session is stored' {
        $pwsh = (Get-Process -Id $PID).Path
        $emptyConfig = Join-Path ([System.IO.Path]::GetTempPath()) ("glean-mcp-" + [guid]::NewGuid().ToString('N'))
        try {
            $stderr = '' | & $pwsh -NoProfile -Command "
                `$env:GLEAN_AUTH_MODE='cookie'
                `$env:GLEAN_CONFIG_DIR='$emptyConfig'
                `$env:GLEAN_NO_SECRETMANAGEMENT='1'
                & '$EntryScript'
            " 2>&1
            $LASTEXITCODE | Should -Be 1
            ($stderr -join "`n") | Should -Match 'Connect-Glean -CookieAuth'
        }
        finally {
            Remove-Item -LiteralPath $emptyConfig -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
