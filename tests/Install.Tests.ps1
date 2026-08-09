# Installer integrity gate and a dry-run install into a temp module path. Builds a minimal package
# in-test so it does not depend on a prior Build-GleanPackage run.

BeforeAll {
    $script:Root = Split-Path -Parent $PSScriptRoot
    $script:Work = Join-Path ([System.IO.Path]::GetTempPath()) ("glean-install-test-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $script:Work | Out-Null

    # Stage a minimal package: just the Glean module (enough to import).
    $stage = Join-Path $script:Work 'stage'
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    Copy-Item -LiteralPath (Join-Path $Root 'Glean') -Destination (Join-Path $stage 'Glean') -Recurse -Force
    $script:Zip = Join-Path $script:Work 'Glean-test.zip'
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $script:Zip
    $hash = (Get-FileHash -LiteralPath $script:Zip -Algorithm SHA256).Hash.ToLowerInvariant()
    Set-Content -LiteralPath (Join-Path $script:Work 'SHA256SUMS') -Value "$hash  Glean-test.zip" -Encoding ascii
    $script:Install = Join-Path $Root 'install.ps1'
}
AfterAll {
    Get-Module Glean | Remove-Module -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $script:Work -Recurse -Force -ErrorAction SilentlyContinue
}

Describe 'Integrity gate' {
    It 'rejects a tampered package (SHA256 mismatch)' {
        $bad = Join-Path $script:Work 'tampered.zip'
        Copy-Item -LiteralPath $script:Zip -Destination $bad -Force
        Add-Content -LiteralPath $bad -Value 'corruption'
        { & $script:Install -PackagePath $bad -ExpectedHash (Get-FileHash $script:Zip -Algorithm SHA256).Hash -DestinationModulePath (Join-Path $script:Work 'm1') } |
            Should -Throw -ExpectedMessage '*Integrity check FAILED*'
    }

    It 'refuses when no hash and no SHA256SUMS are available' {
        $lonely = Join-Path $script:Work 'lonely'
        New-Item -ItemType Directory -Force -Path $lonely | Out-Null
        $z = Join-Path $lonely 'Glean-test.zip'
        Copy-Item -LiteralPath $script:Zip -Destination $z -Force
        { & $script:Install -PackagePath $z -DestinationModulePath (Join-Path $script:Work 'm2') } |
            Should -Throw -ExpectedMessage '*refusing*'
    }
}

Describe 'Dry-run install' {
    It 'verifies, installs, and imports the module from the package' {
        $dest = Join-Path $script:Work 'modules'
        & $script:Install -PackagePath $script:Zip -DestinationModulePath $dest -NoMcp
        Test-Path (Join-Path $dest 'Glean/Glean.psd1') | Should -BeTrue
        Get-Module Glean | Remove-Module -Force -ErrorAction SilentlyContinue
        Import-Module (Join-Path $dest 'Glean/Glean.psd1') -Force
        (Get-Command -Module Glean -CommandType Function).Count | Should -BeGreaterThan 100
    }
}
