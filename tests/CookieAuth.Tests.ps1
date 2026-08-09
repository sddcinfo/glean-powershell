# Cookie/SSO capture, with the browser and CDP boundary mocked. Covers domain-anchored cookie
# filtering, WebRequestSession construction, the secure transport policy (pipe by default, no TCP;
# unsafe port refused headless), the capture lifecycle (browser terminated after capture), and the
# cookie-state save/read round-trip.

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    $script:TempConfig = Join-Path ([System.IO.Path]::GetTempPath()) ("glean-cookie-" + [guid]::NewGuid().ToString('N'))
    $env:GLEAN_CONFIG_DIR = $script:TempConfig
    $env:GLEAN_NO_SECRETMANAGEMENT = '1'
}
AfterAll {
    Remove-Item -LiteralPath $script:TempConfig -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item Env:\GLEAN_CONFIG_DIR, Env:\GLEAN_NO_SECRETMANAGEMENT -ErrorAction SilentlyContinue
}

Describe 'Domain filtering' {
    It 'anchors the cookie domain pattern (no suffix false-positives)' {
        InModuleScope Glean {
            $p = Get-GleanCookieDomainPattern -Domain 'example.com'
            'app.example.com' | Should -Match $p
            'example.com' | Should -Match $p
            'notexample.com' | Should -Not -Match $p
            'example.com.evil.com' | Should -Not -Match $p
        }
    }

    It 'returns only cookies on the configured domain' {
        InModuleScope Glean {
            Mock Invoke-GleanCdp {
                [pscustomobject]@{ result = [pscustomobject]@{ cookies = @(
                            [pscustomobject]@{ name = 'a'; value = '1'; domain = 'app.example.com'; path = '/' }
                            [pscustomobject]@{ name = 'b'; value = '2'; domain = 'evil.com'; path = '/' }
                        ) } }
            }
            $got = Get-GleanBrowserCookies -Transport @{ Kind = 'pipe' } -Domain 'example.com'
            @($got).Count | Should -Be 1
            $got[0].name | Should -Be 'a'
        }
    }
}

Describe 'WebSession construction' {
    It 'adds each captured cookie to the session' {
        InModuleScope Glean {
            $cookies = @(
                [pscustomobject]@{ name = 'sid'; value = 'x'; domain = '.example.com'; path = '/' }
                [pscustomobject]@{ name = 'csrf'; value = 'y'; domain = 'app.example.com'; path = '/' }
            )
            $s = New-GleanWebSession -Cookies $cookies
            $s.Cookies.Count | Should -Be 2
        }
    }
}

Describe 'Transport security policy' {
    It 'uses pipe transport by default and opens no TCP port' {
        InModuleScope Glean {
            Mock Start-GleanPipeTransport { @{ Kind = 'pipe' } }
            Mock Get-GleanFreeLoopbackPort { throw 'TCP port must not be requested in default mode' }
            $t = Start-GleanBrowserDebug -BrowserExe '/bin/true' -Url 'https://app.example'
            $t.Kind | Should -Be 'pipe'
            Should -Invoke Start-GleanPipeTransport -Times 1
            Should -Invoke Get-GleanFreeLoopbackPort -Times 0
        }
    }

    It 'refuses the unsafe debug port in a non-interactive context' {
        InModuleScope Glean {
            Mock Test-GleanInteractive { $false }
            { Start-GleanBrowserDebug -BrowserExe '/bin/true' -Url 'https://app.example' -AllowUnsafeDebugPort } |
                Should -Throw -ExpectedMessage '*non-interactive*'
        }
    }
}

Describe 'Capture lifecycle' {
    It 'terminates the debug browser after capture (finally), even with cookies found' {
        InModuleScope Glean {
            $script:stopped = $false
            Mock Find-GleanBrowser { '/bin/true' }
            Mock Start-GleanBrowserDebug { @{ Kind = 'pipe'; Process = $null } }
            Mock Wait-GleanCookieCapture { @([pscustomobject]@{ name = 'sid'; value = 'x'; domain = 'app.example.com'; path = '/' }) }
            Mock Stop-GleanBrowserDebug { $script:stopped = $true }

            Connect-GleanCookie -WebAppUrl 'https://app.example.com' -ApiPathPrefix '/rest/api/v1' -Browser 'Auto' `
                -WaitSeconds 1 -DefaultHeaders @{}
            $script:stopped | Should -BeTrue
            (Get-GleanConnection).AuthMode | Should -Be 'Cookie'
        }
    }
}

Describe 'Cookie state persistence' {
    It 'round-trips config + cookies through the store' {
        InModuleScope Glean {
            $cfg = @{ WebAppUrl = 'https://app.example'; ApiBaseUrl = 'https://api.example'; ApiPathPrefix = '/api/v1'
                ClientVersion = 'v1'; CookieDomain = 'example.com'; WebOrigin = 'https://app.example'
                WebReferer = 'https://app.example/'; SyncedAt = ([datetime]::UtcNow.ToString('o')) }
            $cookies = @([pscustomobject]@{ name = 'sid'; value = 'x'; domain = 'app.example'; path = '/' })
            Save-GleanCookieState -Config $cfg -Cookies $cookies
            $state = Read-GleanCookieState
            $state.Config.ApiBaseUrl | Should -Be 'https://api.example'
            @($state.Cookies).Count | Should -Be 1
            $state.Cookies[0].name | Should -Be 'sid'
        }
    }
}
