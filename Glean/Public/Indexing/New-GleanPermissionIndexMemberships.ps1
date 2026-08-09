<#
.SYNOPSIS
Bulk index memberships for a group
.DESCRIPTION
Replaces the memberships for a group in a datasource using paginated batch API calls. Please refer to the [bulk indexing](https://developers.glean.com/indexing/documents/bulk-upload-model) documentation for an explanation of how to use bulk endpoints.
.PARAMETER UploadId
Unique id that must be used for this instance of datasource group memberships upload (maps to body 'uploadId') Required.
.PARAMETER IsFirstPage
true if this is the first page of the upload. Defaults to false (maps to body 'isFirstPage')
.PARAMETER IsLastPage
true if this is the last page of the upload. Defaults to false (maps to body 'isLastPage')
.PARAMETER ForceRestartUpload
Flag to discard previous upload attempts and start from scratch. Must be specified with isFirstPage=true (maps to body 'forceRestartUpload')
.PARAMETER Datasource
datasource of the memberships (maps to body 'datasource') Required.
.PARAMETER Group
group who's memberships are specified (maps to body 'group')
.PARAMETER Memberships
batch of memberships for the group (maps to body 'memberships') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/bulkIndexMemberships
.EXAMPLE
New-GleanPermissionIndexMemberships -UploadId <UploadId> -Datasource <Datasource>
#>
function New-GleanPermissionIndexMemberships {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Unique id that must be used for this instance of datasource group memberships upload')]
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'datasource of the memberships')]
        [string]
        ${Datasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'group who''s memberships are specified')]
        [string]
        ${Group},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'batch of memberships for the group')]
        [hashtable[]]
        ${Memberships},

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
            if ($PSBoundParameters.ContainsKey('Group')) { $__body['group'] = ${Group} }
            if ($PSBoundParameters.ContainsKey('Memberships')) { $__body['memberships'] = ${Memberships} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/bulkindexmemberships'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/bulkindexmemberships', 'New-GleanPermissionIndexMemberships')) {
            & $__caller @__invoke
        }
    }
}
