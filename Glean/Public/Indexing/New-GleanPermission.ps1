<#
.SYNOPSIS
Beta users
.DESCRIPTION
Allow the datasource be visible to the specified beta users. The default behaviour is datasource being visible to all users if it is enabled and not visible to any user if it is not enabled.
.PARAMETER Datasource
Datasource which needs to be made visible to users specified in the `emails` field. (maps to body 'datasource') Required.
.PARAMETER Emails
The emails of the beta users (maps to body 'emails') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/authorizeBetaUsers
.EXAMPLE
New-GleanPermission -Datasource <Datasource> -Emails <Emails>
#>
function New-GleanPermission {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Datasource which needs to be made visible to users specified in the `emails` field.')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The emails of the beta users')]
        [string[]]
        ${Emails},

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
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('Emails')) { $__body['emails'] = ${Emails} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/betausers'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/betausers', 'New-GleanPermission')) {
            & $__caller @__invoke
        }
    }
}
