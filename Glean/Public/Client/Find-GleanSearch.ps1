<#
.SYNOPSIS
Autocomplete
.DESCRIPTION
Retrieve query suggestions, operators and documents for the given partially typed query.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER TrackingToken
trackingToken (maps to body 'trackingToken')
.PARAMETER SessionInfo
sessionInfo (maps to body 'sessionInfo')
.PARAMETER Query
Partially typed query. (maps to body 'query')
.PARAMETER DatasourcesFilter
Filter results to only those relevant to one or more datasources (e.g. jira, gdrive). Results are unfiltered if missing. (maps to body 'datasourcesFilter')
.PARAMETER Datasource
Filter to only return results relevant to the given datasource. (maps to body 'datasource')
.PARAMETER ResultTypes
Filter to only return results of the given type(s). All types may be returned if omitted. (maps to body 'resultTypes')
.PARAMETER ResultSize
Maximum number of results to be returned. If no value is provided, the backend will cap at 200. (maps to body 'resultSize')
.PARAMETER AuthTokens
Auth tokens which may be used for federated results. (maps to body 'authTokens')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/autocomplete
.EXAMPLE
Find-GleanSearch
#>
function Find-GleanSearch {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'trackingToken')]
        [string]
        ${TrackingToken},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sessionInfo')]
        [hashtable]
        ${SessionInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Partially typed query.')]
        [string]
        ${Query},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filter results to only those relevant to one or more datasources (e.g. jira, gdrive). Results are unfiltered if missing.')]
        [string[]]
        ${DatasourcesFilter},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filter to only return results relevant to the given datasource.')]
        [string]
        ${Datasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filter to only return results of the given type(s). All types may be returned if omitted.')]
        [string[]]
        ${ResultTypes},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Maximum number of results to be returned. If no value is provided, the backend will cap at 200.')]
        [int]
        ${ResultSize},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Auth tokens which may be used for federated results.')]
        [hashtable[]]
        ${AuthTokens},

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
            if ($PSBoundParameters.ContainsKey('TrackingToken')) { $__body['trackingToken'] = ${TrackingToken} }
            if ($PSBoundParameters.ContainsKey('SessionInfo')) { $__body['sessionInfo'] = ${SessionInfo} }
            if ($PSBoundParameters.ContainsKey('Query')) { $__body['query'] = ${Query} }
            if ($PSBoundParameters.ContainsKey('DatasourcesFilter')) { $__body['datasourcesFilter'] = ${DatasourcesFilter} }
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('ResultTypes')) { $__body['resultTypes'] = ${ResultTypes} }
            if ($PSBoundParameters.ContainsKey('ResultSize')) { $__body['resultSize'] = ${ResultSize} }
            if ($PSBoundParameters.ContainsKey('AuthTokens')) { $__body['authTokens'] = ${AuthTokens} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/autocomplete'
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
