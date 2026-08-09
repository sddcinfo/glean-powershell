# Build an RFC3986-encoded query string from a hashtable of values, honoring per-parameter
# OpenAPI serialization metadata (style/explode). Defaults to style=form, explode=true.

function ConvertTo-GleanQueryString {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [hashtable] $Query,
        [hashtable] $QueryMeta
    )

    if ($null -eq $Query -or $Query.Count -eq 0) { return '' }

    $pairs = [System.Collections.Generic.List[string]]::new()
    foreach ($name in $Query.Keys) {
        $value = $Query[$name]
        if ($null -eq $value) { continue }

        $meta = if ($QueryMeta -and $QueryMeta.ContainsKey($name)) { $QueryMeta[$name] } else { $null }
        $style = if ($meta -and $meta.style) { $meta.style } else { 'form' }
        # explode defaults to $true for form style; honor an explicit $false.
        $explode = $true
        if ($meta -and $meta.ContainsKey('explode') -and $null -ne $meta.explode) { $explode = [bool]$meta.explode }

        $encName = [uri]::EscapeDataString($name)

        if ($value -is [System.Collections.IEnumerable] -and $value -isnot [string]) {
            $items = @($value | ForEach-Object { _ConvertGleanScalar $_ })
            if ($explode) {
                foreach ($item in $items) {
                    $pairs.Add("$encName=$([uri]::EscapeDataString($item))")
                }
            }
            else {
                # style=form, explode=false  ->  name=a,b,c
                $joined = ($items | ForEach-Object { [uri]::EscapeDataString($_) }) -join ','
                $pairs.Add("$encName=$joined")
            }
        }
        else {
            $scalar = _ConvertGleanScalar $value
            $pairs.Add("$encName=$([uri]::EscapeDataString($scalar))")
        }
    }

    if ($pairs.Count -eq 0) { return '' }
    return '?' + ($pairs -join '&')
}

function _ConvertGleanScalar {
    param($Value)
    if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }
    return [string]$Value
}
