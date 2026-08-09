<#
.SYNOPSIS
List available tools
.DESCRIPTION
Returns a filtered set of available tools based on optional tool name parameters. If no filters are provided, all available tools are returned.
.PARAMETER ToolNames
Optional array of tool names to filter by (maps to query 'toolNames')
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/client-api/list
.EXAMPLE
Get-GleanTool
#>
function Get-GleanTool {
    [CmdletBinding(DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(HelpMessage = 'Optional array of tool names to filter by')]
        [string[]]
        ${ToolNames},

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
        if ($PSBoundParameters.ContainsKey('ToolNames')) {
            $__query['toolNames'] = ${ToolNames}
            $__queryMeta['toolNames'] = @{ style = 'form'; explode = $false }
        }
        $__body = $null

        $__invoke = @{
            Api        = 'client'
            Method     = 'GET'
            Path       = '/tools/list'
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
