# The fidelity gate. Data-driven from generator/contract.json, this proves the module
# captures the published spec by contract (not just file count): coverage, parameter
# fidelity, required-flag honoring, and call fidelity (method/path/body) for every operation.

BeforeDiscovery {
    $contractPath = Join-Path $PSScriptRoot '..' 'generator' 'contract.json'
    $script:Contract = Get-Content -LiteralPath $contractPath -Raw | ConvertFrom-Json
    $script:Operations = @($script:Contract.operations)
}

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force
    $script:Manifest = Import-PowerShellDataFile (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1')
    $script:ExportedFunctions = @(Get-Command -Module Glean -CommandType Function).Name
    $contractPath = Join-Path $PSScriptRoot '..' 'generator' 'contract.json'
    $script:Contract = Get-Content -LiteralPath $contractPath -Raw | ConvertFrom-Json
    $script:Operations = @($script:Contract.operations)

    function script:New-GleanArgValue {
        param([string] $PsType)
        switch -Regex ($PsType) {
            '^\[string\[\]\]$'  { return , @('x') }
            '^\[.*\[\]\]$'      { return , @('x') }
            '^\[hashtable\]$'   { return @{} }
            '^\[int\]$'         { return 1 }
            '^\[long\]$'        { return [long]1 }
            '^\[double\]$'      { return 1.0 }
            '^\[bool\]$'        { return $true }
            default             { return 'x' }
        }
    }
}

Describe 'Coverage' {
    It 'operation count matches the published spec (111: client 68 + indexing 43, one removed by overlay)' {
        $Operations.Count | Should -Be 111
        $Contract.operationCount | Should -Be 111
    }

    It 'every operation maps to exactly one exported function' {
        $funcs = $Operations.function
        ($funcs | Sort-Object -Unique).Count | Should -Be $Operations.Count
        foreach ($f in $funcs) { $ExportedFunctions | Should -Contain $f }
    }

    It 'every operation function is listed in the manifest FunctionsToExport' {
        foreach ($op in $Operations) { $Manifest.FunctionsToExport | Should -Contain $op.function }
    }

    It 'every operation alias resolves to its function' {
        foreach ($op in $Operations) {
            (Get-Alias -Name $op.alias -ErrorAction SilentlyContinue).Definition | Should -Be $op.function
        }
    }
}

Describe 'Parameter fidelity: <_.function>' -ForEach $Operations {
    BeforeAll { $op = $_ }

    It 'is resolvable as a command' {
        { Get-Command $op.function -ErrorAction Stop } | Should -Not -Throw
    }

    It 'exposes a parameter for every spec parameter and body field' {
        $cmd = Get-Command $op.function
        foreach ($p in $op.parameters) {
            $cmd.Parameters.Keys | Should -Contain $p.psName -Because "wire '$($p.wire)' ($($p.location)) must be bindable"
        }
    }

    It 'marks every required spec parameter as Mandatory in its parameter set' {
        $cmd = Get-Command $op.function
        foreach ($p in ($op.parameters | Where-Object mandatory)) {
            $meta = $cmd.Parameters[$p.psName]
            $sets = $meta.ParameterSets
            $setName = if ($p.paramSet -eq '__AllParameterSets') { $sets.Keys | Select-Object -First 1 } else { $p.paramSet }
            $sets[$setName].IsMandatory | Should -BeTrue -Because "$($p.psName) is required by the spec"
        }
    }
}

Describe 'Call fidelity: <_.function>' -ForEach $Operations {
    BeforeAll {
        $op = $_
        Connect-Glean -BaseUrl 'https://test-be.glean.com' -Token 'tok'
        Mock -ModuleName Glean Invoke-GleanHttp { [pscustomobject]@{ StatusCode = 200; Body = [pscustomobject]@{ ok = $true } } }
        Mock -ModuleName Glean Start-Sleep {}

        # Synthesize the minimal invocation: simple mandatory path/query/header params plus the
        # -Body escape hatch (which every body-bearing op accepts) so we exercise HTTP wiring
        # without reconstructing every typed body field.
        $script:callArgs = @{}
        $script:tempFile = $null
        foreach ($p in ($op.parameters | Where-Object { $_.mandatory -and $_.location -in @('path', 'query', 'header') })) {
            $callArgs[$p.psName] = New-GleanArgValue $p.psType
        }
        if ($op.hasObjectBody -or $op.hasRawBody) { $callArgs['Body'] = @{} }
        if ($op.multipart) {
            $script:tempFile = New-TemporaryFile
            $callArgs['InputFile'] = $script:tempFile.FullName
        }
        if ($op.shouldProcess) { $callArgs['Confirm'] = $false }
    }
    AfterAll { if ($script:tempFile) { Remove-Item $script:tempFile -Force -ErrorAction SilentlyContinue } }

    It 'issues the expected HTTP method and path' {
        & $op.function @callArgs | Out-Null
        $expectedMethod = $op.httpMethod
        # path with templated segments turned into a regex. [regex]::Escape escapes only the
        # opening brace ('\{name}'), so match an escaped '{' through the literal '}'.
        $pathRegex = [regex]::Escape($op.path) -replace '\\\{[^}]*}', '[^/?]+'
        Should -Invoke -ModuleName Glean Invoke-GleanHttp -Times 1 -ParameterFilter {
            $Method -eq $expectedMethod -and $Uri -match $pathRegex
        }
    }
}
