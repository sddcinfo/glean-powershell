<#
.SYNOPSIS
Retrieve metadata schema
.DESCRIPTION
Retrieves the current schema definition for a metadata group.
.PARAMETER GroupName
Name of the metadata group schema (maps to path 'groupName') Required.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/indexing-api/getSchema
.EXAMPLE
Get-GleanCustomMetadata -GroupName <GroupName>
#>
function Get-GleanCustomMetadata {
    [CmdletBinding(DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'Name of the metadata group schema')]
        [string]
        ${GroupName},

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
        $__pathParams['groupName'] = ${GroupName}
        $__body = $null

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'GET'
            Path       = '/custom-metadata/schema/{groupName}'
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
