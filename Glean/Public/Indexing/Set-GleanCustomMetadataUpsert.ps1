<#
.SYNOPSIS
Add or update custom metadata
.DESCRIPTION
Associates custom metadata with a specific document. Custom metadata enables you to enrich documents with additional structured information that can be used for search, filtering, and faceting.
.PARAMETER DocId
Unique Glean identifier of the document (maps to path 'docId') Required.
.PARAMETER GroupName
Name of the metadata group as specified while adding schema (maps to path 'groupName') Required.
.PARAMETER CustomMetadata
Array of custom metadata key-value pairs (maps to body 'customMetadata') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/indexing-api/upsert
.EXAMPLE
Set-GleanCustomMetadataUpsert -DocId <DocId> -GroupName <GroupName>
#>
function Set-GleanCustomMetadataUpsert {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'Unique Glean identifier of the document')]
        [string]
        ${DocId},

        [Parameter(Mandatory = $true, HelpMessage = 'Name of the metadata group as specified while adding schema')]
        [string]
        ${GroupName},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Array of custom metadata key-value pairs')]
        [hashtable[]]
        ${CustomMetadata},

        [Parameter(ParameterSetName = 'Body', HelpMessage = 'The full request body, sent verbatim.')]
        [hashtable]
        ${Body},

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
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('CustomMetadata')) { $__body['customMetadata'] = ${CustomMetadata} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'PUT'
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
        if ($PSCmdlet.ShouldProcess('/document/{docId}/custom-metadata/{groupName}', 'Set-GleanCustomMetadataUpsert')) {
            & $__caller @__invoke
        }
    }
}
