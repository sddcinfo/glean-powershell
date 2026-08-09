# Turn a non-success HTTP response into a structured, terminating PowerShell error.

function Resolve-GleanError {
    [CmdletBinding()]
    param(
        [int]    $StatusCode,
        [object] $ResponseBody,
        [string] $Method,
        [string] $Uri
    )

    $code = $null
    $message = $null
    $body = $ResponseBody

    if ($ResponseBody -is [string] -and $ResponseBody.Trim().StartsWith('{')) {
        try { $body = $ResponseBody | ConvertFrom-Json -ErrorAction Stop } catch { $body = $ResponseBody }
    }
    if ($body -is [psobject]) {
        foreach ($p in 'errorMessage', 'message', 'error', 'detail') {
            if ($body.PSObject.Properties.Name -contains $p -and $body.$p) { $message = [string]$body.$p; break }
        }
        foreach ($p in 'errorCode', 'code', 'status') {
            if ($body.PSObject.Properties.Name -contains $p -and $body.$p) { $code = [string]$body.$p; break }
        }
    }
    if (-not $message) { $message = "Glean API request failed with HTTP $StatusCode." }

    $detail = "Glean API error (HTTP $StatusCode$(if ($code) { " / $code" })): $message [$Method $Uri]"
    $err = [System.Management.Automation.ErrorRecord]::new(
        [System.Net.Http.HttpRequestException]::new($detail),
        "GleanApiError.$StatusCode",
        [System.Management.Automation.ErrorCategory]::InvalidOperation,
        $Uri)
    $err.ErrorDetails = [System.Management.Automation.ErrorDetails]::new($detail)
    throw $err
}
