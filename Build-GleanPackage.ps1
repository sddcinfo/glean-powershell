#!/usr/bin/env pwsh
<#
.SYNOPSIS
Regenerate, test, and produce a versioned, checksummed distribution package.
.DESCRIPTION
Stages the module and MCP server into a clean tree, zips it as Glean-<version>.zip, and writes
SHA256SUMS covering the zip and install.ps1 so consumers can verify integrity before installing.
.PARAMETER OutputDirectory
Where to write the package. Default ./dist.
.PARAMETER SkipTests
Skip the Pester run (not recommended).
.EXAMPLE
./Build-GleanPackage.ps1
#>
[CmdletBinding()]
param(
    [string] $OutputDirectory = (Join-Path $PSScriptRoot 'dist'),
    [switch] $SkipTests
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

$python = (Get-Command python3 -ErrorAction SilentlyContinue) ?? (Get-Command python -ErrorAction SilentlyContinue)
if ($python) {
    Write-Host '==> Regenerating module from specs' -ForegroundColor Cyan
    & $python.Source (Join-Path $root 'generator' 'generate.py')
    if ($LASTEXITCODE -ne 0) { throw 'Generation failed.' }
}

$manifest = Import-PowerShellDataFile (Join-Path $root 'Glean' 'Glean.psd1')
$version = $manifest.ModuleVersion
Write-Host "==> Packaging Glean $version" -ForegroundColor Cyan

if (-not $SkipTests) {
    Import-Module Pester -MinimumVersion 5.5.0
    $cfg = New-PesterConfiguration
    $cfg.Run.Path = Join-Path $root 'tests'
    $cfg.Run.PassThru = $true
    $cfg.Output.Verbosity = 'None'
    $r = Invoke-Pester -Configuration $cfg
    if ($r.FailedCount -gt 0) { throw "$($r.FailedCount) test(s) failed; not packaging." }
    Write-Host "    $($r.PassedCount) tests passed." -ForegroundColor Green
}

$staging = Join-Path ([System.IO.Path]::GetTempPath()) ("glean-pkg-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $staging | Out-Null
try {
    Copy-Item -LiteralPath (Join-Path $root 'Glean') -Destination (Join-Path $staging 'Glean') -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $root 'mcp') -Destination (Join-Path $staging 'mcp') -Recurse -Force
    foreach ($doc in 'README.md', 'SECURITY.md', 'LICENSE') {
        $p = Join-Path $root $doc
        if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination $staging -Force }
    }

    New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
    $zipName = "Glean-$version.zip"
    $zipPath = Join-Path $OutputDirectory $zipName
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $zipPath

    Copy-Item -LiteralPath (Join-Path $root 'install.ps1') -Destination $OutputDirectory -Force

    $sums = foreach ($f in $zipName, 'install.ps1') {
        $hash = (Get-FileHash -LiteralPath (Join-Path $OutputDirectory $f) -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash  $f"
    }
    Set-Content -LiteralPath (Join-Path $OutputDirectory 'SHA256SUMS') -Value $sums -Encoding ascii

    Write-Host "==> Wrote $zipPath" -ForegroundColor Green
    Write-Host "    $OutputDirectory/SHA256SUMS, $OutputDirectory/install.ps1"
}
finally {
    Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
}
