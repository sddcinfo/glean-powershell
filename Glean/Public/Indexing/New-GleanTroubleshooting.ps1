<#
.SYNOPSIS
Beta: Get document lifecycle events
.DESCRIPTION
Retrieves lifecycle events for a specific document including upload time, index times and deletions. Rate limited to 1 request per minute per datasource. Currently in beta, might undergo breaking changes without prior notice.
.PARAMETER Datasource
The datasource to which the document belongs (maps to path 'datasource') Required.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/events
.EXAMPLE
New-GleanTroubleshooting -Datasource <Datasource>
#>
function New-GleanTroubleshooting {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'The datasource to which the document belongs')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, HelpMessage = 'The request body, sent verbatim.')]
        [object]
        ${Body},

        [Parameter(HelpMessage = 'Permit retry of this non-idempotent call on 429/503.')]
        [switch]
        ${RetryUnsafe},

        [Parameter(HelpMessage = 'Return the raw HTTP response.')]
        [switch]
        ${Raw}
    )

    process {
        # Internal locals are '$__'-prefixed so they can never collide (PowerShell variable
        # names are case-insensitive) with a generated parameter such as -Query or -Body.
        $__query = @{}
        $__queryMeta = @{}
        $__headers = @{}
        $__pathParams = @{}
        $__pathParams['datasource'] = ${Datasource}
        $__body = $Body

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/debug/{datasource}/document/events'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/debug/{datasource}/document/events', 'New-GleanTroubleshooting')) {
            & $__caller @__invoke
        }
    }
}
