<#
.SYNOPSIS
Summarize documents
.DESCRIPTION
Generate an AI summary of the requested documents.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Timestamp
The ISO 8601 timestamp associated with the client request. (maps to body 'timestamp')
.PARAMETER Query
Optional query that the summary should be about (maps to body 'query')
.PARAMETER PreferredSummaryLength
Optional length of summary output. If not given, defaults to 500 chars. (maps to body 'preferredSummaryLength')
.PARAMETER DocumentSpecs
Specifications of documents to summarize (maps to body 'documentSpecs') Required.
.PARAMETER TrackingToken
An opaque token that represents this particular result. To be used for /feedback reporting. (maps to body 'trackingToken')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/summarize
.EXAMPLE
Get-GleanDocumentSummarize -DocumentSpecs <DocumentSpecs>
#>
function Get-GleanDocumentSummarize {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Optional query that the summary should be about')]
        [string]
        ${Query},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Optional length of summary output. If not given, defaults to 500 chars.')]
        [int]
        ${PreferredSummaryLength},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Specifications of documents to summarize')]
        [object[]]
        ${DocumentSpecs},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'An opaque token that represents this particular result. To be used for /feedback reporting.')]
        [string]
        ${TrackingToken},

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
            if ($PSBoundParameters.ContainsKey('Query')) { $__body['query'] = ${Query} }
            if ($PSBoundParameters.ContainsKey('PreferredSummaryLength')) { $__body['preferredSummaryLength'] = ${PreferredSummaryLength} }
            if ($PSBoundParameters.ContainsKey('DocumentSpecs')) { $__body['documentSpecs'] = ${DocumentSpecs} }
            if ($PSBoundParameters.ContainsKey('TrackingToken')) { $__body['trackingToken'] = ${TrackingToken} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/summarize'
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
