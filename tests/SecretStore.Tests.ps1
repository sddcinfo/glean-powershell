# Secret store: encrypt/decrypt round-trip, SecretManagement fallback rules, and least-privilege
# file permissions with read-time rejection of group/world-readable secrets (Unix).

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    $script:TempConfig = Join-Path ([System.IO.Path]::GetTempPath()) ("glean-test-" + [guid]::NewGuid().ToString('N'))
    $env:GLEAN_CONFIG_DIR = $script:TempConfig
    $env:GLEAN_NO_SECRETMANAGEMENT = '1'   # force the file store for deterministic tests
}
AfterAll {
    Remove-Item -LiteralPath $script:TempConfig -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item Env:\GLEAN_CONFIG_DIR -ErrorAction SilentlyContinue
    Remove-Item Env:\GLEAN_NO_SECRETMANAGEMENT -ErrorAction SilentlyContinue
}

Describe 'Round-trip' {
    It 'stores and retrieves a SecureString value' {
        InModuleScope Glean {
            Save-GleanSecret -Name 'rt' -Secret (ConvertTo-SecureString 'value-123' -AsPlainText -Force) | Out-Null
            $got = Read-GleanSecret -Name 'rt'
            [System.Net.NetworkCredential]::new('', $got).Password | Should -Be 'value-123'
        }
    }

    It 'returns null for an absent secret' {
        InModuleScope Glean { Read-GleanSecret -Name 'does-not-exist' | Should -BeNullOrEmpty }
    }

    It 'removes a secret' {
        InModuleScope Glean {
            Save-GleanSecret -Name 'gone' -Secret (ConvertTo-SecureString 'x' -AsPlainText -Force) | Out-Null
            Remove-GleanSecret -Name 'gone'
            Read-GleanSecret -Name 'gone' | Should -BeNullOrEmpty
        }
    }
}

Describe 'SecretManagement fallback' {
    It 'uses the file store when SecretManagement is disabled/absent' {
        InModuleScope Glean { Get-GleanVault | Should -BeNullOrEmpty }
    }
}

Describe 'File permissions' -Skip:($IsWindows -or $env:OS -eq 'Windows_NT') {
    It 'creates secret files as 600' {
        InModuleScope Glean {
            Save-GleanSecret -Name 'perm' -Secret (ConvertTo-SecureString 'x' -AsPlainText -Force) | Out-Null
            $p = Get-GleanConfigPath -ChildPath 'perm.secret'
            (& stat -c '%a' $p) | Should -Be '600'
        }
    }

    It 'rejects a group/world-readable secret on a strict read' {
        InModuleScope Glean {
            Save-GleanSecret -Name 'lax' -Secret (ConvertTo-SecureString 'x' -AsPlainText -Force) | Out-Null
            $p = Get-GleanConfigPath -ChildPath 'lax.secret'
            & chmod 644 $p
            { Assert-GleanFilePrivate -Path $p } | Should -Throw -ExpectedMessage '*group/world-accessible*'
        }
    }

    It 'repairs a lax secret on read with -Repair' {
        InModuleScope Glean {
            Save-GleanSecret -Name 'fix' -Secret (ConvertTo-SecureString 'x' -AsPlainText -Force) | Out-Null
            $p = Get-GleanConfigPath -ChildPath 'fix.secret'
            & chmod 640 $p
            Assert-GleanFilePrivate -Path $p -Repair
            (& stat -c '%a' $p) | Should -Be '600'
        }
    }
}
