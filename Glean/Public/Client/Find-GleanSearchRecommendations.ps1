<#
.SYNOPSIS
Recommend documents
.DESCRIPTION
Retrieve recommended documents for the given URL or Glean Document ID.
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
.PARAMETER RecommendationDocumentSpec
recommendationDocumentSpec (maps to body 'recommendationDocumentSpec')
.PARAMETER RequestOptions
requestOptions (maps to body 'requestOptions')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/recommendations
.EXAMPLE
Find-GleanSearchRecommendations
#>
function Find-GleanSearchRecommendations {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'recommendationDocumentSpec')]
        [object]
        ${RecommendationDocumentSpec},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'requestOptions')]
        [hashtable]
        ${RequestOptions},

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
            if ($PSBoundParameters.ContainsKey('Timestamp')) { $__body['timestamp'] = ${Timestamp} }
            if ($PSBoundParameters.ContainsKey('TrackingToken')) { $__body['trackingToken'] = ${TrackingToken} }
            if ($PSBoundParameters.ContainsKey('SessionInfo')) { $__body['sessionInfo'] = ${SessionInfo} }
            if ($PSBoundParameters.ContainsKey('SourceDocument')) { $__body['sourceDocument'] = ${SourceDocument} }
            if ($PSBoundParameters.ContainsKey('PageSize')) { $__body['pageSize'] = ${PageSize} }
            if ($PSBoundParameters.ContainsKey('MaxSnippetSize')) { $__body['maxSnippetSize'] = ${MaxSnippetSize} }
            if ($PSBoundParameters.ContainsKey('RecommendationDocumentSpec')) { $__body['recommendationDocumentSpec'] = ${RecommendationDocumentSpec} }
            if ($PSBoundParameters.ContainsKey('RequestOptions')) { $__body['requestOptions'] = ${RequestOptions} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/recommendations'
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
