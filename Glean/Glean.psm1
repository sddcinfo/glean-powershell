# Root module: dot-source the hand-written runtime (Private) and the generated + hand-written
# cmdlets (Public), then export the public surface and register the Speakeasy-style aliases
# recorded in contract.json so callers can use either Verb-Noun or the dotted SDK name.

$ErrorActionPreference = 'Stop'

$private = @(Get-ChildItem -Path (Join-Path $PSScriptRoot 'Private') -Filter '*.ps1' -Recurse -ErrorAction SilentlyContinue)
$public = @(Get-ChildItem -Path (Join-Path $PSScriptRoot 'Public') -Filter '*.ps1' -Recurse -ErrorAction SilentlyContinue)

foreach ($file in @($private + $public)) {
    . $file.FullName
}

# Register aliases from the generated contract (function -> dotted alias).
$contractPath = Join-Path $PSScriptRoot 'aliases.json'
if (Test-Path -LiteralPath $contractPath) {
    $aliases = Get-Content -LiteralPath $contractPath -Raw | ConvertFrom-Json
    foreach ($entry in $aliases) {
        Set-Alias -Name $entry.alias -Value $entry.function -Scope Script -Force
    }
    Export-ModuleMember -Function $public.BaseName -Alias ($aliases.alias)
}
else {
    Export-ModuleMember -Function $public.BaseName
}
