<#
.SYNOPSIS
Read documents by facets
.DESCRIPTION
Read the documents including metadata (does not include enhanced metadata via `/documentmetadata`) macthing the given facet conditions.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER DatasourcesFilter
Filter results to one or more datasources (e.g. gmail, slack). All results are returned if missing. (maps to body 'datasourcesFilter')
.PARAMETER FilterSets
A list of facet filter sets that will be OR'ed together. An AND is assumed between different filters in each set. (maps to body 'filterSets') Required.
.PARAMETER Cursor
Pagination cursor. A previously received opaque token representing the position in the overall results at which to start. (maps to body 'cursor')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER All
Automatically follow the response cursor and return every page of results.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/retrieveByFacets
.EXAMPLE
Get-GleanDocumentByFacets -FilterSets <FilterSets>
#>
function Get-GleanDocumentByFacets {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filter results to one or more datasources (e.g. gmail, slack). All results are returned if missing.')]
        [string[]]
        ${DatasourcesFilter},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'A list of facet filter sets that will be OR''ed together. An AND is assumed between different filters in each set.')]
        [hashtable[]]
        ${FilterSets},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Pagination cursor. A previously received opaque token representing the position in the overall results at which to start.')]
        [string]
        ${Cursor},

        [Parameter(ParameterSetName = 'Body', HelpMessage = 'The full request body, sent verbatim.')]
        [hashtable]
        ${Body},

        [Parameter(HelpMessage = 'Follow the cursor and return all pages.')]
        [switch]
        ${All},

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
            if ($PSBoundParameters.ContainsKey('DatasourcesFilter')) { $__body['datasourcesFilter'] = ${DatasourcesFilter} }
            if ($PSBoundParameters.ContainsKey('FilterSets')) { $__body['filterSets'] = ${FilterSets} }
            if ($PSBoundParameters.ContainsKey('Cursor')) { $__body['cursor'] = ${Cursor} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/getdocumentsbyfacets'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        if ($All) {
            $__invoke['All'] = $true
            $__invoke['Paginate'] = @{
                RequestCursor  = 'cursor'
                ResponseCursor = 'cursor'
                MoreField      = 'hasMoreResults'
                ItemField      = 'documents'
            }
        }
        $__caller = 'Invoke-GleanRequest'
        & $__caller @__invoke
    }
}
