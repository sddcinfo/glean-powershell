<#
.SYNOPSIS
Report client activity
.DESCRIPTION
Report events that happen to results within a Glean client UI, such as search result views and clicks.  This signal improves search quality.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Feedback
A URL encoded versions of Feedback. This is useful for requests. (maps to query 'feedback')
.PARAMETER Id
Universally unique identifier of the event. To allow for reliable retransmission, only the earliest received event of a given UUID is considered valid by the se (maps to body 'id')
.PARAMETER Category
The feature category to which the feedback applies. These should be broad product areas such as Announcements, Answers, Search, etc. rather than specific compon (maps to body 'category')
.PARAMETER TrackingTokens
A list of server-generated trackingTokens to which this event applies. (maps to body 'trackingTokens') Required.
.PARAMETER Event
The action the user took within a Glean client with respect to the object referred to by the given `trackingToken`. (maps to body 'event') Required.
.PARAMETER Position
Position of the element in the case that the client controls order (such as feed and autocomplete). (maps to body 'position')
.PARAMETER Payload
For type MANUAL_FEEDBACK, contains string of user feedback. For autocomplete, partial query string. For feed, string of user feedback in addition to manual feed (maps to body 'payload')
.PARAMETER SessionInfo
sessionInfo (maps to body 'sessionInfo')
.PARAMETER Timestamp
The ISO 8601 timestamp when the event occured. (maps to body 'timestamp')
.PARAMETER User
user (maps to body 'user')
.PARAMETER Pathname
The path the client was at when the feedback event triggered. (maps to body 'pathname')
.PARAMETER Channels
Where the feedback will be sent, e.g. to Glean, the user's company, or both. If no channels are specified, feedback will go only to Glean. (maps to body 'channels')
.PARAMETER Url
The URL the client was at when the feedback event triggered. (maps to body 'url')
.PARAMETER UiTree
The UI element tree associated with the event, if any. (maps to body 'uiTree')
.PARAMETER UiElement
The UI element associated with the event, if any. (maps to body 'uiElement')
.PARAMETER ManualFeedbackInfo
manualFeedbackInfo (maps to body 'manualFeedbackInfo')
.PARAMETER ManualFeedbackSideBySideInfo
manualFeedbackSideBySideInfo (maps to body 'manualFeedbackSideBySideInfo')
.PARAMETER SeenFeedbackInfo
seenFeedbackInfo (maps to body 'seenFeedbackInfo')
.PARAMETER UserViewInfo
userViewInfo (maps to body 'userViewInfo')
.PARAMETER WorkflowFeedbackInfo
workflowFeedbackInfo (maps to body 'workflowFeedbackInfo')
.PARAMETER ApplicationId
The application ID of the client that sent the feedback event. (maps to body 'applicationId')
.PARAMETER AgentId
The agent ID of the client that sent the feedback event. (maps to body 'agentId')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/feedback
.EXAMPLE
Submit-GleanActivityFeedback -TrackingTokens <TrackingTokens> -Event <Event>
#>
function Submit-GleanActivityFeedback {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(HelpMessage = 'Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens).')]
        [string]
        ${XGleanActAs},

        [Parameter(HelpMessage = 'Auth type being used to access the endpoint (should be non-empty only for global tokens).')]
        [string]
        ${XGleanAuthType},

        [Parameter(HelpMessage = 'A URL encoded versions of Feedback. This is useful for requests.')]
        [string]
        ${Feedback},

        [Parameter(ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'Universally unique identifier of the event. To allow for reliable retransmission, only the earliest received event of a given UUID is considered valid by the se')]
        [string]
        ${Id},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The feature category to which the feedback applies. These should be broad product areas such as Announcements, Answers, Search, etc. rather than specific compon')]
        [string]
        ${Category},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'A list of server-generated trackingTokens to which this event applies.')]
        [string[]]
        ${TrackingTokens},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The action the user took within a Glean client with respect to the object referred to by the given `trackingToken`.')]
        [string]
        ${Event},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Position of the element in the case that the client controls order (such as feed and autocomplete).')]
        [int]
        ${Position},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'For type MANUAL_FEEDBACK, contains string of user feedback. For autocomplete, partial query string. For feed, string of user feedback in addition to manual feed')]
        [string]
        ${Payload},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sessionInfo')]
        [hashtable]
        ${SessionInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The ISO 8601 timestamp when the event occured.')]
        [string]
        ${Timestamp},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'user')]
        [hashtable]
        ${User},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The path the client was at when the feedback event triggered.')]
        [string]
        ${Pathname},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Where the feedback will be sent, e.g. to Glean, the user''s company, or both. If no channels are specified, feedback will go only to Glean.')]
        [string[]]
        ${Channels},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The URL the client was at when the feedback event triggered.')]
        [string]
        ${Url},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The UI element tree associated with the event, if any.')]
        [string[]]
        ${UiTree},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The UI element associated with the event, if any.')]
        [string]
        ${UiElement},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'manualFeedbackInfo')]
        [hashtable]
        ${ManualFeedbackInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'manualFeedbackSideBySideInfo')]
        [hashtable]
        ${ManualFeedbackSideBySideInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'seenFeedbackInfo')]
        [hashtable]
        ${SeenFeedbackInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'userViewInfo')]
        [hashtable]
        ${UserViewInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'workflowFeedbackInfo')]
        [hashtable]
        ${WorkflowFeedbackInfo},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The application ID of the client that sent the feedback event.')]
        [string]
        ${ApplicationId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The agent ID of the client that sent the feedback event.')]
        [string]
        ${AgentId},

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
        if ($PSBoundParameters.ContainsKey('Feedback')) {
            $__query['feedback'] = ${Feedback}
            $__queryMeta['feedback'] = @{ style = $null; explode = $null }
        }
        if ($PSBoundParameters.ContainsKey('XGleanActAs')) { $__headers['X-Glean-ActAs'] = ${XGleanActAs} }
        if ($PSBoundParameters.ContainsKey('XGleanAuthType')) { $__headers['X-Glean-Auth-Type'] = ${XGleanAuthType} }
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('Id')) { $__body['id'] = ${Id} }
            if ($PSBoundParameters.ContainsKey('Category')) { $__body['category'] = ${Category} }
            if ($PSBoundParameters.ContainsKey('TrackingTokens')) { $__body['trackingTokens'] = ${TrackingTokens} }
            if ($PSBoundParameters.ContainsKey('Event')) { $__body['event'] = ${Event} }
            if ($PSBoundParameters.ContainsKey('Position')) { $__body['position'] = ${Position} }
            if ($PSBoundParameters.ContainsKey('Payload')) { $__body['payload'] = ${Payload} }
            if ($PSBoundParameters.ContainsKey('SessionInfo')) { $__body['sessionInfo'] = ${SessionInfo} }
            if ($PSBoundParameters.ContainsKey('Timestamp')) { $__body['timestamp'] = ${Timestamp} }
            if ($PSBoundParameters.ContainsKey('User')) { $__body['user'] = ${User} }
            if ($PSBoundParameters.ContainsKey('Pathname')) { $__body['pathname'] = ${Pathname} }
            if ($PSBoundParameters.ContainsKey('Channels')) { $__body['channels'] = ${Channels} }
            if ($PSBoundParameters.ContainsKey('Url')) { $__body['url'] = ${Url} }
            if ($PSBoundParameters.ContainsKey('UiTree')) { $__body['uiTree'] = ${UiTree} }
            if ($PSBoundParameters.ContainsKey('UiElement')) { $__body['uiElement'] = ${UiElement} }
            if ($PSBoundParameters.ContainsKey('ManualFeedbackInfo')) { $__body['manualFeedbackInfo'] = ${ManualFeedbackInfo} }
            if ($PSBoundParameters.ContainsKey('ManualFeedbackSideBySideInfo')) { $__body['manualFeedbackSideBySideInfo'] = ${ManualFeedbackSideBySideInfo} }
            if ($PSBoundParameters.ContainsKey('SeenFeedbackInfo')) { $__body['seenFeedbackInfo'] = ${SeenFeedbackInfo} }
            if ($PSBoundParameters.ContainsKey('UserViewInfo')) { $__body['userViewInfo'] = ${UserViewInfo} }
            if ($PSBoundParameters.ContainsKey('WorkflowFeedbackInfo')) { $__body['workflowFeedbackInfo'] = ${WorkflowFeedbackInfo} }
            if ($PSBoundParameters.ContainsKey('ApplicationId')) { $__body['applicationId'] = ${ApplicationId} }
            if ($PSBoundParameters.ContainsKey('AgentId')) { $__body['agentId'] = ${AgentId} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/feedback'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/feedback', 'Submit-GleanActivityFeedback')) {
            & $__caller @__invoke
        }
    }
}
