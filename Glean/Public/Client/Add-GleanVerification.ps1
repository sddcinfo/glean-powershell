<#
.SYNOPSIS
Create verification
.DESCRIPTION
Creates a verification reminder for the document. Users can create verification reminders from different product surfaces.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER DocumentId
The document which the verification is for new reminders and/or update. (maps to body 'documentId') Required.
.PARAMETER Assignee
The obfuscated id of the person this verification is assigned to. (maps to body 'assignee')
.PARAMETER RemindInDays
Reminder for the next verifications in terms of days. For deletion, this will be omitted. (maps to body 'remindInDays')
.PARAMETER Reason
An optional free-text reason for the reminder. This is particularly useful when a reminder is used to ask for verification from another user (for example, "Dupl (maps to body 'reason')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/addReminder
.EXAMPLE
Add-GleanVerification -DocumentId <DocumentId>
#>
function Add-GleanVerification {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The document which the verification is for new reminders and/or update.')]
        [string]
        ${DocumentId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The obfuscated id of the person this verification is assigned to.')]
        [string]
        ${Assignee},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Reminder for the next verifications in terms of days. For deletion, this will be omitted.')]
        [int]
        ${RemindInDays},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'An optional free-text reason for the reminder. This is particularly useful when a reminder is used to ask for verification from another user (for example, "Dupl')]
        [string]
        ${Reason},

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
            if ($PSBoundParameters.ContainsKey('DocumentId')) { $__body['documentId'] = ${DocumentId} }
            if ($PSBoundParameters.ContainsKey('Assignee')) { $__body['assignee'] = ${Assignee} }
            if ($PSBoundParameters.ContainsKey('RemindInDays')) { $__body['remindInDays'] = ${RemindInDays} }
            if ($PSBoundParameters.ContainsKey('Reason')) { $__body['reason'] = ${Reason} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/addverificationreminder'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/addverificationreminder', 'Add-GleanVerification')) {
            & $__caller @__invoke
        }
    }
}
