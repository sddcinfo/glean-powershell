<#
.SYNOPSIS
Create an agent run and stream the response
.DESCRIPTION
Executes an [agent](https://developers.glean.com/agents/agents-api) run and returns the result as a stream of server-sent events (SSE). **Note**: If the agent uses an input form trigger, all form fields (including optional fields) must be included in the `input` object.
.PARAMETER AgentId
The ID of the agent to run. (maps to body 'agent_id') Required.
.PARAMETER InputValue
The input to the agent. Required when the agent uses an input form trigger. (maps to body 'input')
.PARAMETER Messages
The messages to pass an input to the agent. (maps to body 'messages')
.PARAMETER Metadata
The metadata to pass to the agent. (maps to body 'metadata')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/runStream
.EXAMPLE
Invoke-GleanAgent -AgentId <AgentId>
#>
function Invoke-GleanAgent {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The ID of the agent to run.')]
        [string]
        ${AgentId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The input to the agent. Required when the agent uses an input form trigger.')]
        [hashtable]
        ${InputValue},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The messages to pass an input to the agent.')]
        [hashtable[]]
        ${Messages},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The metadata to pass to the agent.')]
        [hashtable]
        ${Metadata},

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
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('AgentId')) { $__body['agent_id'] = ${AgentId} }
            if ($PSBoundParameters.ContainsKey('InputValue')) { $__body['input'] = ${InputValue} }
            if ($PSBoundParameters.ContainsKey('Messages')) { $__body['messages'] = ${Messages} }
            if ($PSBoundParameters.ContainsKey('Metadata')) { $__body['metadata'] = ${Metadata} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/agents/runs/stream'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/agents/runs/stream', 'Invoke-GleanAgent')) {
            & $__caller @__invoke
        }
    }
}
