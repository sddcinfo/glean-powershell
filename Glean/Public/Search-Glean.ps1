<#
.SYNOPSIS
Search Glean and get back clean result objects (Title, Url, Snippet).
.DESCRIPTION
The friendly way to search. Takes a query string, works the same in token or cookie/SSO mode, and
returns one object per result with the fields you usually want. Use Search-GleanSearch (token
mode) for the full request and response surface.
.PARAMETER Query
The search terms.
.PARAMETER PageSize
Maximum results to request (default 10).
.PARAMETER All
Token mode only: follow the cursor and return every page.
.PARAMETER Raw
Return the full API response instead of shaped result objects.
.EXAMPLE
Search-Glean 'onboarding policy'
.EXAMPLE
Search-Glean -Query 'incident runbook' -PageSize 25 | Format-Table Title, Url
#>
function Search-Glean {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string] $Query,

        [Parameter()]
        [int] $PageSize = 10,

        [Parameter()]
        [switch] $All,

        [Parameter()]
        [switch] $Raw
    )

    $conn = Get-GleanConnectionOrThrow
    if ($conn.AuthMode -eq 'Cookie') {
        if ($All) { Write-Warning 'Search-Glean: -All is supported in token mode only; returning the first page.' }
        $resp = Invoke-GleanWebRequest -Endpoint 'search' -Body @{ query = $Query; pageSize = $PageSize }
        $results = $resp.results
    }
    elseif ($All) {
        # Search-GleanSearch -All returns the accumulated result items directly.
        $results = Search-GleanSearch -Query $Query -PageSize $PageSize -All
        $resp = $results
    }
    else {
        $resp = Search-GleanSearch -Query $Query -PageSize $PageSize
        $results = $resp.results
    }

    if ($Raw) { return $resp }

    foreach ($r in @($results)) {
        if (-not $r) { continue }
        $title = if ($r.title) { $r.title } elseif ($r.document) { $r.document.title } else { $null }
        $url = if ($r.url) { $r.url } elseif ($r.document) { $r.document.url } else { $null }
        $snippet = (@($r.snippets) | ForEach-Object { if ($_.text) { $_.text } else { $_.snippet } }) -join ' '
        [pscustomobject]@{
            Title   = $title
            Url     = $url
            Snippet = $snippet.Trim()
        }
    }
}
