# multipart/form-data uploader for the one client operation (uploadchatfiles) that takes a
# file body. Shares URI/header construction with Invoke-GleanRequest via the same helpers.

function Invoke-GleanMultipart {
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)][ValidateSet('client', 'indexing')][string] $Api,
        [Parameter(Mandatory)][string] $Method,
        [Parameter(Mandatory)][string] $Path,
        [hashtable] $PathParam,
        [hashtable] $Query,
        [hashtable] $QueryMeta,
        [hashtable] $Header,
        [object]    $Body,
        [Parameter(Mandatory)][string] $InputFile,
        [switch]    $Idempotent,
        [switch]    $Raw
    )

    $conn = Get-GleanConnectionOrThrow
    if (-not (Test-Path -LiteralPath $InputFile)) {
        throw [System.IO.FileNotFoundException]::new("Upload file not found: $InputFile", $InputFile)
    }

    $uri = Get-GleanUri -Connection $conn -Api $Api -Path $Path -PathParam $PathParam -Query $Query -QueryMeta $QueryMeta
    $headers = Get-GleanHeaders -Connection $conn -Header $Header

    $form = @{ files = Get-Item -LiteralPath $InputFile }
    if ($Body -is [hashtable]) {
        foreach ($k in $Body.Keys) { $form[$k] = $Body[$k] }
    }

    $result = Invoke-GleanHttp -Uri $uri -Method $Method -Headers $headers -Form $form
    if ($result.StatusCode -ge 200 -and $result.StatusCode -lt 300) { return $result.Body }
    Resolve-GleanError -StatusCode $result.StatusCode -ResponseBody $result.Body -Method $Method -Uri $uri
}
