<#
.SYNOPSIS
Search agents
.DESCRIPTION
Search for [agents](https://developers.glean.com/agents/agents-api) by agent name.
.PARAMETER Name
Filters on the name of the agent. The keyword search is case-insensitive. If search string is ommited or empty, acts as no filter. (maps to body 'name')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/list
.EXAMPLE
Get-GleanAgentList
#>
function Get-GleanAgentList {
    [CmdletBinding(DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filters on the name of the agent. The keyword search is case-insensitive. If search string is ommited or empty, acts as no filter.')]
        [string]
        ${Name},

        [Parameter(ParameterSetName = 'Body', HelpMessage = 'The full request body, sent verbatim.')]
        [hashtable]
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
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('Name')) { $__body['name'] = ${Name} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/agents/search'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        & $__caller @__invoke
    }
}
