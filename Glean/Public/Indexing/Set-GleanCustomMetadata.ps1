<#
.SYNOPSIS
Create or update metadata schema
.DESCRIPTION
Defines or updates the schema for a metadata group. Schemas should be defined before indexing metadata.
.PARAMETER GroupName
Name of the metadata group schema (maps to path 'groupName') Required.
.PARAMETER MetadataKeys
Array of metadata key definitions (maps to body 'metadataKeys') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/indexing-api/upsertSchema
.EXAMPLE
Set-GleanCustomMetadata -GroupName <GroupName> -MetadataKeys <MetadataKeys>
#>
function Set-GleanCustomMetadata {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'Name of the metadata group schema')]
        [string]
        ${GroupName},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Array of metadata key definitions')]
        [hashtable[]]
        ${MetadataKeys},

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
        $__pathParams['groupName'] = ${GroupName}
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('MetadataKeys')) { $__body['metadataKeys'] = ${MetadataKeys} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'PUT'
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
        if ($PSCmdlet.ShouldProcess('/custom-metadata/schema/{groupName}', 'Set-GleanCustomMetadata')) {
            & $__caller @__invoke
        }
    }
}
