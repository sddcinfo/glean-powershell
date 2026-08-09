<#
.SYNOPSIS
Remove custom metadata
.DESCRIPTION
Removes all custom metadata for the specified metadata group from a document.
.PARAMETER DocId
Unique Glean identifier of the document (maps to path 'docId') Required.
.PARAMETER GroupName
Name of the metadata group as specified while adding schema (maps to path 'groupName') Required.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/indexing-api/delete
.EXAMPLE
Remove-GleanCustomMetadata -DocId <DocId> -GroupName <GroupName>
#>
function Remove-GleanCustomMetadata {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'Unique Glean identifier of the document')]
        [string]
        ${DocId},

        [Parameter(Mandatory = $true, HelpMessage = 'Name of the metadata group as specified while adding schema')]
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
        $__pathParams['docId'] = ${DocId}
        $__pathParams['groupName'] = ${GroupName}
        $__body = $null

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'DELETE'
            Path       = '/document/{docId}/custom-metadata/{groupName}'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        $__invoke['Idempotent'] = $true
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/document/{docId}/custom-metadata/{groupName}', 'Remove-GleanCustomMetadata')) {
            & $__caller @__invoke
        }
    }
}
