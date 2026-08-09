<#
.SYNOPSIS
Bulk index groups
.DESCRIPTION
Replaces the groups in a datasource using paginated batch API calls. Please refer to the [bulk indexing](https://developers.glean.com/indexing/documents/bulk-upload-model) documentation for an explanation of how to use bulk endpoints.
Note: Any groups deleted from the existing set will have their associated memberships deleted as well.
.PARAMETER UploadId
Unique id that must be used for this instance of datasource groups upload (maps to body 'uploadId') Required.
.PARAMETER IsFirstPage
true if this is the first page of the upload. Defaults to false (maps to body 'isFirstPage')
.PARAMETER IsLastPage
true if this is the last page of the upload. Defaults to false (maps to body 'isLastPage')
.PARAMETER ForceRestartUpload
Flag to discard previous upload attempts and start from scratch. Must be specified with isFirstPage=true (maps to body 'forceRestartUpload')
.PARAMETER Datasource
datasource of the groups (maps to body 'datasource') Required.
.PARAMETER Groups
batch of groups for the datasource (maps to body 'groups') Required.
.PARAMETER DisableStaleDataDeletionCheck
True if older group data needs to be force deleted after the upload completes. Defaults to older data being deleted only if the percentage of data being deleted (maps to body 'disableStaleDataDeletionCheck')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/bulkIndexGroups
.EXAMPLE
New-GleanPermissionIndexGroups -UploadId <UploadId> -Datasource <Datasource>
#>
function New-GleanPermissionIndexGroups {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Unique id that must be used for this instance of datasource groups upload')]
        [string]
        ${UploadId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'true if this is the first page of the upload. Defaults to false')]
        [bool]
        ${IsFirstPage},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'true if this is the last page of the upload. Defaults to false')]
        [bool]
        ${IsLastPage},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Flag to discard previous upload attempts and start from scratch. Must be specified with isFirstPage=true')]
        [bool]
        ${ForceRestartUpload},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'datasource of the groups')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'batch of groups for the datasource')]
        [hashtable[]]
        ${Groups},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'True if older group data needs to be force deleted after the upload completes. Defaults to older data being deleted only if the percentage of data being deleted')]
        [bool]
        ${DisableStaleDataDeletionCheck},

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
            if ($PSBoundParameters.ContainsKey('UploadId')) { $__body['uploadId'] = ${UploadId} }
            if ($PSBoundParameters.ContainsKey('IsFirstPage')) { $__body['isFirstPage'] = ${IsFirstPage} }
            if ($PSBoundParameters.ContainsKey('IsLastPage')) { $__body['isLastPage'] = ${IsLastPage} }
            if ($PSBoundParameters.ContainsKey('ForceRestartUpload')) { $__body['forceRestartUpload'] = ${ForceRestartUpload} }
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('Groups')) { $__body['groups'] = ${Groups} }
            if ($PSBoundParameters.ContainsKey('DisableStaleDataDeletionCheck')) { $__body['disableStaleDataDeletionCheck'] = ${DisableStaleDataDeletionCheck} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/bulkindexgroups'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/bulkindexgroups', 'New-GleanPermissionIndexGroups')) {
            & $__caller @__invoke
        }
    }
}
