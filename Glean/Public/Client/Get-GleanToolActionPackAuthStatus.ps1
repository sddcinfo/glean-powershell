<#
.SYNOPSIS
Get end-user authentication status for an action pack.
.DESCRIPTION
Reports whether the calling user is already authenticated against the third-party
tool backing the specified action pack. Intended for headless / server-driven clients
that render an "Authorize" prompt when the user has not yet consented to the tool.
.PARAMETER ActionPackId
ID of the action pack to query or authorize. (maps to path 'actionPackId') Required.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/client-api/getActionPackAuthStatus
.EXAMPLE
Get-GleanToolActionPackAuthStatus -ActionPackId <ActionPackId>
#>
function Get-GleanToolActionPackAuthStatus {
    [CmdletBinding(DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'ID of the action pack to query or authorize.')]
        [string]
        ${ActionPackId},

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
        $__body = $null

        $__invoke = @{
            Api        = 'client'
            Method     = 'GET'
            Path       = '/actions/actionpack/{actionPackId}/auth'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        $__invoke['Idempotent'] = $true
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        & $__caller @__invoke
    }
}
