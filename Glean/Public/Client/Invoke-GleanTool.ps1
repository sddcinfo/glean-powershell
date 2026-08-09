<#
.SYNOPSIS
Execute the specified tool
.DESCRIPTION
Execute the specified tool with provided parameters
.PARAMETER Name
Required name of the tool to execute (maps to body 'name') Required.
.PARAMETER Parameters
The parameters for the tool. Each key is the name of the parameter and the value is the parameter object. (maps to body 'parameters') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/run
.EXAMPLE
Invoke-GleanTool -Name <Name> -Parameters <Parameters>
#>
function Invoke-GleanTool {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Required name of the tool to execute')]
        [string]
        ${Name},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The parameters for the tool. Each key is the name of the parameter and the value is the parameter object.')]
        [hashtable]
        ${Parameters},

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
            if ($PSBoundParameters.ContainsKey('Name')) { $__body['name'] = ${Name} }
            if ($PSBoundParameters.ContainsKey('Parameters')) { $__body['parameters'] = ${Parameters} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/tools/call'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/tools/call', 'Invoke-GleanTool')) {
            & $__caller @__invoke
        }
    }
}
