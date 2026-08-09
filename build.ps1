#!/usr/bin/env pwsh
# Regenerate the module from the vendored specs and run the full test suite.
# Fails fast with guidance if a prerequisite is missing.
[CmdletBinding()]
param(
    [switch] $SkipGenerate,
    [switch] $SkipTests
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

function Assert-Tool {
    param([string] $Name, [scriptblock] $Check, [string] $Hint)
    if (-not (& $Check)) { throw "Prerequisite missing: $Name. $Hint" }
}

Write-Host '==> Checking prerequisites' -ForegroundColor Cyan
Assert-Tool 'PowerShell >= 7.2' { $PSVersionTable.PSVersion -ge [version]'7.2' } 'Install PowerShell 7 (see bootstrap.sh).'
Assert-Tool 'Pester >= 5.5' { (Get-Module Pester -ListAvailable | Where-Object Version -ge ([version]'5.5.0')) } 'Install-Module Pester -MinimumVersion 5.5.0 -Scope CurrentUser'
Assert-Tool 'PSScriptAnalyzer' { (Get-Module PSScriptAnalyzer -ListAvailable) } 'Install-Module PSScriptAnalyzer -Scope CurrentUser'
$python = (Get-Command python3 -ErrorAction SilentlyContinue) ?? (Get-Command python -ErrorAction SilentlyContinue)
Assert-Tool 'Python 3' { $null -ne $python } 'Install Python 3 and `pip install -r generator/requirements.txt`.'

if (-not $SkipGenerate) {
    Write-Host '==> Generating module from specs' -ForegroundColor Cyan
    & $python.Source (Join-Path $root 'generator' 'generate.py')
    if ($LASTEXITCODE -ne 0) { throw 'Generation failed.' }
}

Write-Host '==> Importing module' -ForegroundColor Cyan
Import-Module (Join-Path $root 'Glean' 'Glean.psd1') -Force
$count = (Get-Command -Module Glean -CommandType Function).Count
Write-Host "    Imported $count functions."

if (-not $SkipTests) {
    Write-Host '==> Running Pester' -ForegroundColor Cyan
    Import-Module Pester -MinimumVersion 5.5.0
    $cfg = New-PesterConfiguration
    $cfg.Run.Path = Join-Path $root 'tests'
    $cfg.Run.PassThru = $true
    $cfg.Output.Verbosity = 'Normal'
    $r = Invoke-Pester -Configuration $cfg
    if ($r.FailedCount -gt 0) { throw "$($r.FailedCount) test(s) failed." }
    Write-Host "==> All $($r.PassedCount) tests passed." -ForegroundColor Green
}
