# The lowest-level HTTP seam: a thin wrapper over Invoke-RestMethod that always returns a
# { StatusCode, Body } object and never throws on HTTP error status. Isolating the raw call
# here gives the test suite a single, clean mock point for the entire runtime.

function Invoke-GleanHttp {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $Uri,
        [Parameter(Mandatory)][string] $Method,
        [hashtable] $Headers,
        [string]    $Body,
        [string]    $ContentType,
        [hashtable] $Form,
        [Microsoft.PowerShell.Commands.WebRequestSession] $WebSession
    )

    $irmArgs = @{
        Uri                = $Uri
        Method             = $Method
        Headers            = $Headers
        SkipHttpErrorCheck = $true
        StatusCodeVariable = 'statusCode'
        ErrorAction        = 'Stop'
    }
    if ($WebSession) { $irmArgs['WebSession'] = $WebSession }
    if ($PSBoundParameters.ContainsKey('Form')) { $irmArgs['Form'] = $Form }
    elseif ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body) {
        $irmArgs['Body'] = $Body
        if ($ContentType) { $irmArgs['ContentType'] = $ContentType }
    }

    $statusCode = 0
    $response = Invoke-RestMethod @irmArgs
    return [pscustomobject]@{ StatusCode = $statusCode; Body = $response }
}
