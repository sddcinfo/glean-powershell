<#
.SYNOPSIS
Search the index (admin)
.DESCRIPTION
Retrieves results for search query without respect for permissions. This is available only to privileged users.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Timestamp
The ISO 8601 timestamp associated with the client request. (maps to body 'timestamp')
.PARAMETER TrackingToken
A previously received trackingToken for a search associated with the same query. Useful for more requests and requests for other tabs. (maps to body 'trackingToken')
.PARAMETER SessionInfo
sessionInfo (maps to body 'sessionInfo')
.PARAMETER SourceDocument
sourceDocument (maps to body 'sourceDocument')
.PARAMETER PageSize
Hint to the server about how many results to send back. Server may return less or more. Structured results and clustered results don't count towards pageSize. (maps to body 'pageSize')
.PARAMETER MaxSnippetSize
Hint to the server about how many characters long a snippet may be. Server may return less or more. (maps to body 'maxSnippetSize')
.PARAMETER Query
The search terms. (maps to body 'query') Required.
.PARAMETER Cursor
Pagination cursor. A previously received opaque token representing the position in the overall results at which to start. (maps to body 'cursor')
.PARAMETER ResultTabIds
The unique IDs of the result tabs for which to fetch results. This will have precedence over datasource filters if both are specified and in conflict. (maps to body 'resultTabIds')
.PARAMETER InputDetails
inputDetails (maps to body 'inputDetails')
.PARAMETER RequestOptions
requestOptions (maps to body 'requestOptions')
.PARAMETER TimeoutMillis
Timeout in milliseconds for the request. A `408` error will be returned if handling the request takes longer. (maps to body 'timeoutMillis')
.PARAMETER DisableSpellcheck
Whether or not to disable spellcheck. (maps to body 'disableSpellcheck')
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
https://developers.glean.com/api/client-api/queryAsAdmin
.EXAMPLE
Search-GleanSearchAsAdmin -Query <Query>
#>
function Search-GleanSearchAsAdmin {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The ISO 8601 timestamp associated with the client request.')]
        [string]
        ${Timestamp},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A previously received trackingToken for a search associated with the same query. Useful for more requests and requests for other tabs.')]
        [string]
        ${TrackingToken},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sessionInfo')]
        [hashtable]
        ${SessionInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sourceDocument')]
        [hashtable]
        ${SourceDocument},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Hint to the server about how many results to send back. Server may return less or more. Structured results and clustered results don''t count towards pageSize.')]
        [int]
        ${PageSize},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Hint to the server about how many characters long a snippet may be. Server may return less or more.')]
        [int]
        ${MaxSnippetSize},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The search terms.')]
        [string]
        ${Query},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Pagination cursor. A previously received opaque token representing the position in the overall results at which to start.')]
        [string]
        ${Cursor},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The unique IDs of the result tabs for which to fetch results. This will have precedence over datasource filters if both are specified and in conflict.')]
        [string[]]
        ${ResultTabIds},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'inputDetails')]
        [hashtable]
        ${InputDetails},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'requestOptions')]
        [hashtable]
        ${RequestOptions},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Timeout in milliseconds for the request. A `408` error will be returned if handling the request takes longer.')]
        [int]
        ${TimeoutMillis},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether or not to disable spellcheck.')]
        [bool]
        ${DisableSpellcheck},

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
            if ($PSBoundParameters.ContainsKey('Timestamp')) { $__body['timestamp'] = ${Timestamp} }
            if ($PSBoundParameters.ContainsKey('TrackingToken')) { $__body['trackingToken'] = ${TrackingToken} }
            if ($PSBoundParameters.ContainsKey('SessionInfo')) { $__body['sessionInfo'] = ${SessionInfo} }
            if ($PSBoundParameters.ContainsKey('SourceDocument')) { $__body['sourceDocument'] = ${SourceDocument} }
            if ($PSBoundParameters.ContainsKey('PageSize')) { $__body['pageSize'] = ${PageSize} }
            if ($PSBoundParameters.ContainsKey('MaxSnippetSize')) { $__body['maxSnippetSize'] = ${MaxSnippetSize} }
            if ($PSBoundParameters.ContainsKey('Query')) { $__body['query'] = ${Query} }
            if ($PSBoundParameters.ContainsKey('Cursor')) { $__body['cursor'] = ${Cursor} }
            if ($PSBoundParameters.ContainsKey('ResultTabIds')) { $__body['resultTabIds'] = ${ResultTabIds} }
            if ($PSBoundParameters.ContainsKey('InputDetails')) { $__body['inputDetails'] = ${InputDetails} }
            if ($PSBoundParameters.ContainsKey('RequestOptions')) { $__body['requestOptions'] = ${RequestOptions} }
            if ($PSBoundParameters.ContainsKey('TimeoutMillis')) { $__body['timeoutMillis'] = ${TimeoutMillis} }
            if ($PSBoundParameters.ContainsKey('DisableSpellcheck')) { $__body['disableSpellcheck'] = ${DisableSpellcheck} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/adminsearch'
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
                ItemField      = 'results'
            }
        }
        $__caller = 'Invoke-GleanRequest'
        & $__caller @__invoke
    }
}
