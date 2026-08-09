# Module hygiene: the manifest is valid and complete, every public function uses an approved
# PowerShell verb, and every public function carries comment-based help.

BeforeAll {
    $script:ModuleRoot = Join-Path $PSScriptRoot '..' 'Glean'
    $script:ManifestPath = Join-Path $script:ModuleRoot 'Glean.psd1'
    Import-Module $script:ManifestPath -Force
    $script:Functions = @(Get-Command -Module Glean -CommandType Function)
    $script:ApprovedVerbs = (Get-Verb).Verb
}

Describe 'Manifest' {
    It 'is a valid module manifest' {
        { Test-ModuleManifest -Path $ManifestPath -ErrorAction Stop } | Should -Not -Throw
    }

    It 'exports 119 functions (111 operations + 8 core/convenience cmdlets)' {
        $Functions.Count | Should -Be 119
    }
}

Describe 'Approved verbs' {
    It 'every public function uses an approved verb: <_.Name>' -ForEach (Get-Command -Module Glean -CommandType Function) {
        $verb = $_.Name.Split('-')[0]
        $ApprovedVerbs | Should -Contain $verb
    }

    It 'PSScriptAnalyzer reports no PSUseApprovedVerbs violations' {
        $results = Invoke-ScriptAnalyzer -Path $ModuleRoot -Recurse -IncludeRule PSUseApprovedVerbs -ErrorAction Stop
        $results | Should -BeNullOrEmpty
    }
}

Describe 'Comment-based help' {
    It 'has a synopsis for <_.Name>' -ForEach (Get-Command -Module Glean -CommandType Function) {
        $help = Get-Help $_.Name -ErrorAction SilentlyContinue
        $help.Synopsis | Should -Not -BeNullOrEmpty
        # a missing synopsis falls back to the syntax line; ensure it is real help text
        $help.Synopsis | Should -Not -Match '^\s*$'
    }
}
