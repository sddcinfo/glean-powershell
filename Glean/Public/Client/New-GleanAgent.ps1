<#
.SYNOPSIS
Create an agent
.DESCRIPTION
Create an agent.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER TimezoneOffset
The offset of the client's timezone in minutes from UTC. e.g. PDT is -420 because it's 7 hours behind UTC. (maps to query 'timezoneOffset')
.PARAMETER Name
The name of the workflow. (maps to body 'name')
.PARAMETER Transient
Used to create a transient workflow. (maps to body 'transient')
.PARAMETER ParentWorkflowId
id of the parent workflow for transient workflows (maps to body 'parentWorkflowId')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/createAgent
.EXAMPLE
New-GleanAgent
#>
function New-GleanAgent {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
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

        [Parameter(HelpMessage = 'The offset of the client''s timezone in minutes from UTC. e.g. PDT is -420 because it''s 7 hours behind UTC.')]
        [int]
        ${TimezoneOffset},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The name of the workflow.')]
        [string]
        ${Name},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Used to create a transient workflow.')]
        [bool]
        ${Transient},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'id of the parent workflow for transient workflows')]
        [string]
        ${ParentWorkflowId},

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
        if ($PSBoundParameters.ContainsKey('TimezoneOffset')) {
            $__query['timezoneOffset'] = ${TimezoneOffset}
            $__queryMeta['timezoneOffset'] = @{ style = $null; explode = $null }
        }
        if ($PSBoundParameters.ContainsKey('XGleanActAs')) { $__headers['X-Glean-ActAs'] = ${XGleanActAs} }
        if ($PSBoundParameters.ContainsKey('XGleanAuthType')) { $__headers['X-Glean-Auth-Type'] = ${XGleanAuthType} }
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('Name')) { $__body['name'] = ${Name} }
            if ($PSBoundParameters.ContainsKey('Transient')) { $__body['transient'] = ${Transient} }
            if ($PSBoundParameters.ContainsKey('ParentWorkflowId')) { $__body['parentWorkflowId'] = ${ParentWorkflowId} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/agents'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/agents', 'New-GleanAgent')) {
            & $__caller @__invoke
        }
    }
}
