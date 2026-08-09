<#
.SYNOPSIS
List shortcuts
.DESCRIPTION
List shortcuts editable/owned by the currently authenticated user.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER IncludeFields
Array of fields/data to be included in response that are not included by default (maps to body 'includeFields')
.PARAMETER PageSize
pageSize (maps to body 'pageSize') Required.
.PARAMETER Cursor
A token specifying the position in the overall results to start at. Received from the endpoint and iterated back. Currently being used as page no (as we impleme (maps to body 'cursor')
.PARAMETER Filters
A list of filters for the query. An AND is assumed between different filters. We support filters on Go Link name, author, department and type. (maps to body 'filters')
.PARAMETER Sort
sort (maps to body 'sort')
.PARAMETER Query
Search query that should be a substring in atleast one of the fields (alias , inputAlias, destinationUrl, description). Empty query does not filter shortcuts. (maps to body 'query')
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
Get-GleanShortcutList -PageSize <PageSize>
#>
function Get-GleanShortcutList {
    [CmdletBinding(DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(HelpMessage = 'Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens).')]
        [string]
        ${XGleanActAs},

        [Parameter(HelpMessage = 'Auth type being used to access the endpoint (should be non-empty only for global tokens).')]
        [string]
        ${XGleanAuthType},

        [Parameter(HelpMessage = 'The client''s preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def')]
        [string]
        ${Locale},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Array of fields/data to be included in response that are not included by default')]
        [string[]]
        ${IncludeFields},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'pageSize')]
        [int]
        ${PageSize},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A token specifying the position in the overall results to start at. Received from the endpoint and iterated back. Currently being used as page no (as we impleme')]
        [string]
        ${Cursor},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of filters for the query. An AND is assumed between different filters. We support filters on Go Link name, author, department and type.')]
        [hashtable[]]
        ${Filters},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sort')]
        [hashtable]
        ${Sort},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Search query that should be a substring in atleast one of the fields (alias , inputAlias, destinationUrl, description). Empty query does not filter shortcuts.')]
        [string]
        ${Query},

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
        if ($PSBoundParameters.ContainsKey('Locale')) {
            $__query['locale'] = ${Locale}
            $__queryMeta['locale'] = @{ style = $null; explode = $null }
        }
        if ($PSBoundParameters.ContainsKey('XGleanActAs')) { $__headers['X-Glean-ActAs'] = ${XGleanActAs} }
        if ($PSBoundParameters.ContainsKey('XGleanAuthType')) { $__headers['X-Glean-Auth-Type'] = ${XGleanAuthType} }
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('IncludeFields')) { $__body['includeFields'] = ${IncludeFields} }
            if ($PSBoundParameters.ContainsKey('PageSize')) { $__body['pageSize'] = ${PageSize} }
            if ($PSBoundParameters.ContainsKey('Cursor')) { $__body['cursor'] = ${Cursor} }
            if ($PSBoundParameters.ContainsKey('Filters')) { $__body['filters'] = ${Filters} }
            if ($PSBoundParameters.ContainsKey('Sort')) { $__body['sort'] = ${Sort} }
            if ($PSBoundParameters.ContainsKey('Query')) { $__body['query'] = ${Query} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/listshortcuts'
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
