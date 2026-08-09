# Uniqueness invariants: function names and aliases must each be unique, and no cmdlet's
# parameter names may collide case-insensitively (PowerShell's binder is case-insensitive).

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    $script:Functions = @(Get-Command -Module Glean -CommandType Function)
    $contractPath = Join-Path $PSScriptRoot '..' 'generator' 'contract.json'
    $script:Operations = @((Get-Content -LiteralPath $contractPath -Raw | ConvertFrom-Json).operations)
}

Describe 'Name uniqueness' {
    It 'has no duplicate function names (case-insensitive)' {
        $names = $Functions.Name.ToLowerInvariant()
        ($names | Group-Object | Where-Object Count -gt 1).Count | Should -Be 0
    }

    It 'has no duplicate aliases (case-insensitive)' {
        $aliases = $Operations.alias.ToLowerInvariant()
        ($aliases | Group-Object | Where-Object Count -gt 1).Count | Should -Be 0
    }

    It 'has no case-insensitive parameter collisions within <_.function>' -ForEach $Operations {
        $cmd = Get-Command $_.function
        # exclude the common parameters PowerShell injects
        $common = [System.Management.Automation.PSCmdlet]::CommonParameters +
                  [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
        $own = $cmd.Parameters.Keys | Where-Object { $_ -notin $common }
        $lower = $own.ToLowerInvariant()
        ($lower | Group-Object | Where-Object Count -gt 1).Count | Should -Be 0
    }
}
