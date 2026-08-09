<#
.SYNOPSIS
Chat
.DESCRIPTION
Have a conversation with Glean AI.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER TimezoneOffset
The offset of the client's timezone in minutes from UTC. e.g. PDT is -420 because it's 7 hours behind UTC. (maps to query 'timezoneOffset')
.PARAMETER Messages
A list of chat messages, from most recent to least recent. At least one message must specify a USER author. (maps to body 'messages') Required.
.PARAMETER SessionInfo
sessionInfo (maps to body 'sessionInfo')
.PARAMETER SaveChat
Save the current interaction as a Chat for the user to access and potentially continue later. (maps to body 'saveChat')
.PARAMETER ChatId
The id of the Chat that context should be retrieved from and messages added to. An empty id starts a new Chat, and the Chat is saved if saveChat is true. (maps to body 'chatId')
.PARAMETER AgentConfig
Describes the agent that executes the request. (maps to body 'agentConfig')
.PARAMETER Inclusions
inclusions (maps to body 'inclusions')
.PARAMETER Exclusions
exclusions (maps to body 'exclusions')
.PARAMETER TimeoutMillis
Timeout in milliseconds for the request. A `408` error will be returned if handling the request takes longer. (maps to body 'timeoutMillis')
.PARAMETER ApplicationId
The ID of the application this request originates from, used to determine the configuration of underlying chat processes. This should correspond to the ID set d (maps to body 'applicationId')
.PARAMETER AgentId
The ID of the Agent that should process this chat request. Only Agents with trigger set to 'User chat message' are invokable through this API. If not specified, (maps to body 'agentId')
.PARAMETER Stream
If set, response lines will be streamed one-by-one as they become available. Each will be a ChatResponse, formatted as JSON, and separated by a new line. If fal (maps to body 'stream')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/create
.EXAMPLE
New-GleanChat -Messages <Messages>
#>
function New-GleanChat {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'A list of chat messages, from most recent to least recent. At least one message must specify a USER author.')]
        [hashtable[]]
        ${Messages},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sessionInfo')]
        [hashtable]
        ${SessionInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Save the current interaction as a Chat for the user to access and potentially continue later.')]
        [bool]
        ${SaveChat},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The id of the Chat that context should be retrieved from and messages added to. An empty id starts a new Chat, and the Chat is saved if saveChat is true.')]
        [string]
        ${ChatId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Describes the agent that executes the request.')]
        [hashtable]
        ${AgentConfig},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'inclusions')]
        [object]
        ${Inclusions},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'exclusions')]
        [object]
        ${Exclusions},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Timeout in milliseconds for the request. A `408` error will be returned if handling the request takes longer.')]
        [int]
        ${TimeoutMillis},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The ID of the application this request originates from, used to determine the configuration of underlying chat processes. This should correspond to the ID set d')]
        [string]
        ${ApplicationId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The ID of the Agent that should process this chat request. Only Agents with trigger set to ''User chat message'' are invokable through this API. If not specified,')]
        [string]
        ${AgentId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'If set, response lines will be streamed one-by-one as they become available. Each will be a ChatResponse, formatted as JSON, and separated by a new line. If fal')]
        [bool]
        ${Stream},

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
            if ($PSBoundParameters.ContainsKey('Messages')) { $__body['messages'] = ${Messages} }
            if ($PSBoundParameters.ContainsKey('SessionInfo')) { $__body['sessionInfo'] = ${SessionInfo} }
            if ($PSBoundParameters.ContainsKey('SaveChat')) { $__body['saveChat'] = ${SaveChat} }
            if ($PSBoundParameters.ContainsKey('ChatId')) { $__body['chatId'] = ${ChatId} }
            if ($PSBoundParameters.ContainsKey('AgentConfig')) { $__body['agentConfig'] = ${AgentConfig} }
            if ($PSBoundParameters.ContainsKey('Inclusions')) { $__body['inclusions'] = ${Inclusions} }
            if ($PSBoundParameters.ContainsKey('Exclusions')) { $__body['exclusions'] = ${Exclusions} }
            if ($PSBoundParameters.ContainsKey('TimeoutMillis')) { $__body['timeoutMillis'] = ${TimeoutMillis} }
            if ($PSBoundParameters.ContainsKey('ApplicationId')) { $__body['applicationId'] = ${ApplicationId} }
            if ($PSBoundParameters.ContainsKey('AgentId')) { $__body['agentId'] = ${AgentId} }
            if ($PSBoundParameters.ContainsKey('Stream')) { $__body['stream'] = ${Stream} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/chat'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/chat', 'New-GleanChat')) {
            & $__caller @__invoke
        }
    }
}
