<#
.SYNOPSIS
Delete membership
.DESCRIPTION
Delete membership to a group in the specified datasource. Silently succeeds if membership is not present.
.PARAMETER Version
Version number for document for optimistic concurrency control. If absent or 0 then no version checks are done. (maps to body 'version')
.PARAMETER Datasource
The datasource for which the membership is removed (maps to body 'datasource') Required.
.PARAMETER Membership
describes the membership row of a group. Only one of memberUserId and memberGroupName can be specified. (maps to body 'membership') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/deleteMembership
.EXAMPLE
Remove-GleanPermissionMembership -Datasource <Datasource> -Membership <Membership>
#>
function Remove-GleanPermissionMembership {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Version number for document for optimistic concurrency control. If absent or 0 then no version checks are done.')]
        [long]
        ${Version},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The datasource for which the membership is removed')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'describes the membership row of a group. Only one of memberUserId and memberGroupName can be specified.')]
        [hashtable]
        ${Membership},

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
            if ($PSBoundParameters.ContainsKey('Version')) { $__body['version'] = ${Version} }
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('Membership')) { $__body['membership'] = ${Membership} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/deletemembership'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/deletemembership', 'Remove-GleanPermissionMembership')) {
            & $__caller @__invoke
        }
    }
}
