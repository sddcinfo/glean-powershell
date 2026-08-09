<#
.SYNOPSIS
List entities
.DESCRIPTION
List some set of details for all entities that fit the given criteria and return in the requested order. Does not support negation in filters, assumes relation type EQUALS. There is a limit of 10000 entities that can be retrieved via this endpoint, except when using FULL_DIRECTORY request type for people entities.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Filter
filter (maps to body 'filter')
.PARAMETER Sort
Use EntitiesSortOrder enum for SortOptions.sortBy (maps to body 'sort')
.PARAMETER EntityType
entityType (maps to body 'entityType')
.PARAMETER Datasource
The datasource associated with the entity type, most commonly used with CUSTOM_ENTITIES (maps to body 'datasource')
.PARAMETER Query
A query string to search for entities that each entity in the response must conform to. An empty query does not filter any entities. (maps to body 'query')
.PARAMETER IncludeFields
List of entity fields to return (that aren't returned by default) (maps to body 'includeFields')
.PARAMETER PageSize
Hint to the server about how many results to send back. Server may return less. (maps to body 'pageSize')
.PARAMETER Cursor
Pagination cursor. A previously received opaque token representing the position in the overall results at which to start. (maps to body 'cursor')
.PARAMETER Source
A string denoting the search surface from which the endpoint is called. (maps to body 'source')
.PARAMETER RequestType
The type of request being made. (maps to body 'requestType')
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
https://developers.glean.com/api/client-api/list
.EXAMPLE
Get-GleanEntity
#>
function Get-GleanEntity {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'filter')]
        [hashtable[]]
        ${Filter},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Use EntitiesSortOrder enum for SortOptions.sortBy')]
        [hashtable[]]
        ${Sort},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'entityType')]
        [string]
        ${EntityType},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The datasource associated with the entity type, most commonly used with CUSTOM_ENTITIES')]
        [string]
        ${Datasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A query string to search for entities that each entity in the response must conform to. An empty query does not filter any entities.')]
        [string]
        ${Query},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'List of entity fields to return (that aren''t returned by default)')]
        [string[]]
        ${IncludeFields},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Hint to the server about how many results to send back. Server may return less.')]
        [int]
        ${PageSize},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Pagination cursor. A previously received opaque token representing the position in the overall results at which to start.')]
        [string]
        ${Cursor},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A string denoting the search surface from which the endpoint is called.')]
        [string]
        ${Source},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The type of request being made.')]
        [string]
        ${RequestType},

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
            if ($PSBoundParameters.ContainsKey('Filter')) { $__body['filter'] = ${Filter} }
            if ($PSBoundParameters.ContainsKey('Sort')) { $__body['sort'] = ${Sort} }
            if ($PSBoundParameters.ContainsKey('EntityType')) { $__body['entityType'] = ${EntityType} }
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('Query')) { $__body['query'] = ${Query} }
            if ($PSBoundParameters.ContainsKey('IncludeFields')) { $__body['includeFields'] = ${IncludeFields} }
            if ($PSBoundParameters.ContainsKey('PageSize')) { $__body['pageSize'] = ${PageSize} }
            if ($PSBoundParameters.ContainsKey('Cursor')) { $__body['cursor'] = ${Cursor} }
            if ($PSBoundParameters.ContainsKey('Source')) { $__body['source'] = ${Source} }
            if ($PSBoundParameters.ContainsKey('RequestType')) { $__body['requestType'] = ${RequestType} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/listentities'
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
