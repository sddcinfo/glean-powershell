<#
.SYNOPSIS
Get insights
.DESCRIPTION
Gets the aggregate usage insights data displayed in the Insights Dashboards.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER OverviewRequest
overviewRequest (maps to body 'overviewRequest')
.PARAMETER AssistantRequest
assistantRequest (maps to body 'assistantRequest')
.PARAMETER AgentsRequest
agentsRequest (maps to body 'agentsRequest')
.PARAMETER McpRequest
mcpRequest (maps to body 'mcpRequest')
.PARAMETER McpBreakdownRequest
mcpBreakdownRequest (maps to body 'mcpBreakdownRequest')
.PARAMETER DisablePerUserInsights
If true, suppresses the generation of per-user Insights in the response. Default is false. (maps to body 'disablePerUserInsights')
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
Get-GleanInsight
#>
function Get-GleanInsight {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'overviewRequest')]
        [hashtable]
        ${OverviewRequest},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'assistantRequest')]
        [hashtable]
        ${AssistantRequest},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'agentsRequest')]
        [hashtable]
        ${AgentsRequest},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'mcpRequest')]
        [hashtable]
        ${McpRequest},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'mcpBreakdownRequest')]
        [hashtable]
        ${McpBreakdownRequest},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'If true, suppresses the generation of per-user Insights in the response. Default is false.')]
        [bool]
        ${DisablePerUserInsights},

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
            if ($PSBoundParameters.ContainsKey('OverviewRequest')) { $__body['overviewRequest'] = ${OverviewRequest} }
            if ($PSBoundParameters.ContainsKey('AssistantRequest')) { $__body['assistantRequest'] = ${AssistantRequest} }
            if ($PSBoundParameters.ContainsKey('AgentsRequest')) { $__body['agentsRequest'] = ${AgentsRequest} }
            if ($PSBoundParameters.ContainsKey('McpRequest')) { $__body['mcpRequest'] = ${McpRequest} }
            if ($PSBoundParameters.ContainsKey('McpBreakdownRequest')) { $__body['mcpBreakdownRequest'] = ${McpBreakdownRequest} }
            if ($PSBoundParameters.ContainsKey('DisablePerUserInsights')) { $__body['disablePerUserInsights'] = ${DisablePerUserInsights} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/insights'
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
