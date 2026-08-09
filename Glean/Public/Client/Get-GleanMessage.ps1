<#
.SYNOPSIS
Read messages
.DESCRIPTION
Retrieves list of messages from messaging/chat datasources (e.g. Slack, Teams).
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER IdType
Type of the id in the incoming request. (maps to body 'idType') Required.
.PARAMETER Id
ID corresponding to the requested idType. Note that channel and threads are represented by the underlying datasource's ID and conversations are represented by t (maps to body 'id') Required.
.PARAMETER WorkspaceId
Id for the for the workspace in case of multiple workspaces. (maps to body 'workspaceId')
.PARAMETER Direction
The direction of the results asked with respect to the reference timestamp. Missing field defaults to OLDER. Only applicable when using a message_id. (maps to body 'direction')
.PARAMETER TimestampMillis
Timestamp in millis of the reference message. Only applicable when using a message_id. (maps to body 'timestampMillis')
.PARAMETER IncludeRootMessage
Whether to include root message in response. (maps to body 'includeRootMessage')
.PARAMETER Datasource
The type of the data source. (maps to body 'datasource') Required.
.PARAMETER DatasourceInstanceDisplayName
The datasource instance display name from which the document was extracted. This is used for appinstance facet filter for datasources that support multiple inst (maps to body 'datasourceInstanceDisplayName')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/retrieve
.EXAMPLE
Get-GleanMessage -IdType <IdType> -Id <Id>
#>
function Get-GleanMessage {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Type of the id in the incoming request.')]
        [string]
        ${IdType},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'ID corresponding to the requested idType. Note that channel and threads are represented by the underlying datasource''s ID and conversations are represented by t')]
        [string]
        ${Id},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Id for the for the workspace in case of multiple workspaces.')]
        [string]
        ${WorkspaceId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The direction of the results asked with respect to the reference timestamp. Missing field defaults to OLDER. Only applicable when using a message_id.')]
        [string]
        ${Direction},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Timestamp in millis of the reference message. Only applicable when using a message_id.')]
        [long]
        ${TimestampMillis},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether to include root message in response.')]
        [bool]
        ${IncludeRootMessage},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The type of the data source.')]
        [string]
        ${Datasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The datasource instance display name from which the document was extracted. This is used for appinstance facet filter for datasources that support multiple inst')]
        [string]
        ${DatasourceInstanceDisplayName},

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
            if ($PSBoundParameters.ContainsKey('IdType')) { $__body['idType'] = ${IdType} }
            if ($PSBoundParameters.ContainsKey('Id')) { $__body['id'] = ${Id} }
            if ($PSBoundParameters.ContainsKey('WorkspaceId')) { $__body['workspaceId'] = ${WorkspaceId} }
            if ($PSBoundParameters.ContainsKey('Direction')) { $__body['direction'] = ${Direction} }
            if ($PSBoundParameters.ContainsKey('TimestampMillis')) { $__body['timestampMillis'] = ${TimestampMillis} }
            if ($PSBoundParameters.ContainsKey('IncludeRootMessage')) { $__body['includeRootMessage'] = ${IncludeRootMessage} }
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('DatasourceInstanceDisplayName')) { $__body['datasourceInstanceDisplayName'] = ${DatasourceInstanceDisplayName} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/messages'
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
