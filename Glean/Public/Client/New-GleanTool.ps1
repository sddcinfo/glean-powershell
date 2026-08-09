<#
.SYNOPSIS
Start the OAuth authorization flow for an action pack.
.DESCRIPTION
Starts the third-party OAuth flow for the specified action pack and returns the
redirect URL that the client should navigate the end user to. After the OAuth
callback completes, the user's browser is redirected back to `returnUrl` with a
status query parameter (`?glean_action_auth=success|error&actionPackId=...`).

`returnUrl` must match the tenant's configured return URL allowlist; otherwise the
request is rejected with 400.
.PARAMETER ActionPackId
ID of the action pack to query or authorize. (maps to path 'actionPackId') Required.
.PARAMETER ReturnUrl
URL on the customer's domain to redirect the end user's browser back to after the third-party OAuth (maps to body 'returnUrl') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/authorizeActionPack
.EXAMPLE
New-GleanTool -ActionPackId <ActionPackId> -ReturnUrl <ReturnUrl>
#>
function New-GleanTool {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'ID of the action pack to query or authorize.')]
        [string]
        ${ActionPackId},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'URL on the customer''s domain to redirect the end user''s browser back to after the third-party OAuth')]
        [string]
        ${ReturnUrl},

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
        $__pathParams['actionPackId'] = ${ActionPackId}
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('ReturnUrl')) { $__body['returnUrl'] = ${ReturnUrl} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/actions/actionpack/{actionPackId}/auth'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/actions/actionpack/{actionPackId}/auth', 'New-GleanTool')) {
            & $__caller @__invoke
        }
    }
}
