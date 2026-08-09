<#
.SYNOPSIS
Remove metadata schema
.DESCRIPTION
Deletes the schema definition for a metadata group. This does not delete existing metadata values on documents.
.PARAMETER GroupName
Name of the metadata group schema (maps to path 'groupName') Required.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/indexing-api/deleteSchema
.EXAMPLE
Remove-GleanCustomMetadataSchema -GroupName <GroupName>
#>
function Remove-GleanCustomMetadataSchema {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = '__AllParameterSets')]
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
            Method     = 'DELETE'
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
        if ($PSCmdlet.ShouldProcess('/custom-metadata/schema/{groupName}', 'Remove-GleanCustomMetadataSchema')) {
            & $__caller @__invoke
        }
    }
}
