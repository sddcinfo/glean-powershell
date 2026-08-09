# Cursor pager for the handful of cursor-paginated client operations. Driven entirely by the
# per-operation metadata the generator baked into each cmdlet (request/response cursor field,
# stop signal, and item-collection field) -- never a generic guess.

function Invoke-GleanPage {
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [string] $Api, [string] $Method, [string] $Path,
        [hashtable] $PathParam, [hashtable] $Query, [hashtable] $QueryMeta, [hashtable] $Header,
        [object] $Body, [hashtable] $Paginate, [switch] $Raw
    )

    $reqCursor = $Paginate.RequestCursor
    $respCursor = $Paginate.ResponseCursor
    $moreField = $Paginate.MoreField
    $itemField = $Paginate.ItemField

    # Work on a copy of the body so the caller's hashtable is not mutated across pages.
    $body = @{}
    if ($Body) { foreach ($k in $Body.Keys) { $body[$k] = $Body[$k] } }

    $collected = [System.Collections.Generic.List[object]]::new()
    $pages = [System.Collections.Generic.List[object]]::new()
    $cursor = $null

    while ($true) {
        if ($cursor) { $body[$reqCursor] = $cursor }

        $page = Invoke-GleanRequest -Api $Api -Method $Method -Path $Path -PathParam $PathParam `
            -Query $Query -QueryMeta $QueryMeta -Header $Header -Body $body -Idempotent

        $pages.Add($page)
        if ($itemField -and $null -ne $page.$itemField) {
            foreach ($item in @($page.$itemField)) { $collected.Add($item) }
        }

        $cursor = $page.$respCursor
        $hasMore = if ($moreField) { [bool]$page.$moreField } else { [bool]$cursor }
        if (-not $hasMore -or -not $cursor) { break }
    }

    if ($Raw) { return $pages.ToArray() }
    if ($itemField) { return $collected.ToArray() }
    return $pages.ToArray()
}
