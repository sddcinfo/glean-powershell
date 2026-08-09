#!/usr/bin/env pwsh
<#
.SYNOPSIS
Install the Glean PowerShell module from a verified package.
.DESCRIPTION
Verifies the package SHA256 before copying anything, then installs the module to the user module
path and optionally registers the MCP server. The recommended flow is download-then-verify:
download the zip and its SHA256SUMS, then run this script with -PackagePath. A convenience remote
one-liner exists but is lower assurance; see README.

Refuses to proceed on a hash mismatch.
.PARAMETER PackagePath
Path to the Glean-<version>.zip package.
.PARAMETER ExpectedHash
The expected SHA256 of the package. If omitted, a SHA256SUMS file next to the package is used.
.PARAMETER DestinationModulePath
Override the install directory (defaults to the per-user PowerShell module path). Mainly for testing.
.PARAMETER RegisterMcp
Register the MCP server with the Claude Code CLI when it is available.
.PARAMETER NoMcp
Skip MCP registration even if the CLI is present.
.EXAMPLE
./install.ps1 -PackagePath ./Glean-1.1.0.zip
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string] $PackagePath,
    [string] $ExpectedHash,
    [string] $DestinationModulePath,
    [switch] $RegisterMcp,
    [switch] $NoMcp
)
$ErrorActionPreference = 'Stop'

function Resolve-ExpectedHash {
    param([string] $Package, [string] $Provided)
    if ($Provided) { return $Provided.Trim().ToLowerInvariant() }
    $sums = Join-Path (Split-Path -Parent $Package) 'SHA256SUMS'
    if (-not (Test-Path -LiteralPath $sums)) {
        throw "No -ExpectedHash and no SHA256SUMS beside the package. Cannot verify integrity; refusing."
    }
    $name = Split-Path -Leaf $Package
    foreach ($line in Get-Content -LiteralPath $sums) {
        $parts = $line -split '\s+', 2
        if ($parts.Count -eq 2 -and ($parts[1].Trim() -replace '^\*', '') -eq $name) {
            return $parts[0].Trim().ToLowerInvariant()
        }
    }
    throw "SHA256SUMS has no entry for '$name'; refusing."
}

if (-not (Test-Path -LiteralPath $PackagePath)) { throw "Package not found: $PackagePath" }
$expected = Resolve-ExpectedHash -Package $PackagePath -Provided $ExpectedHash
$actual = (Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $expected) {
    throw "Integrity check FAILED. Expected $expected, got $actual. Refusing to install a tampered package."
}
Write-Host "Package integrity verified (SHA256 $actual)." -ForegroundColor Green

if (-not $DestinationModulePath) {
    $DestinationModulePath = if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell/Modules'
    }
    else {
        Join-Path $HOME '.local/share/powershell/Modules'
    }
}
New-Item -ItemType Directory -Force -Path $DestinationModulePath | Out-Null

$staging = Join-Path ([System.IO.Path]::GetTempPath()) ("glean-install-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $staging | Out-Null
try {
    Expand-Archive -LiteralPath $PackagePath -DestinationPath $staging -Force
    $moduleSrc = Join-Path $staging 'Glean'
    if (-not (Test-Path -LiteralPath (Join-Path $moduleSrc 'Glean.psd1'))) {
        throw "Package does not contain a Glean module."
    }

    $dest = Join-Path $DestinationModulePath 'Glean'
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    Copy-Item -LiteralPath $moduleSrc -Destination $dest -Recurse -Force

    $mcpSrc = Join-Path $staging 'mcp'
    $mcpDest = $null
    if (Test-Path -LiteralPath $mcpSrc) {
        $mcpDest = Join-Path $dest 'mcp'
        Copy-Item -LiteralPath $mcpSrc -Destination $mcpDest -Recurse -Force
    }

    Import-Module (Join-Path $dest 'Glean.psd1') -Force
    $count = (Get-Command -Module Glean -CommandType Function).Count
    Write-Host "Installed Glean module ($count cmdlets) to $dest." -ForegroundColor Green

    if ($RegisterMcp -and -not $NoMcp -and $mcpDest -and (Get-Command claude -ErrorAction SilentlyContinue)) {
        $entry = Join-Path $mcpDest 'Start-GleanMcpServer.ps1'
        & claude mcp add glean -- pwsh -NoProfile -File $entry
        Write-Host "Registered the Glean MCP server with Claude Code." -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "Next: Connect-Glean -Instance <name> -Token <token>   (or)   Connect-Glean -CookieAuth -WebAppUrl <url>"
}
finally {
    Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
}
