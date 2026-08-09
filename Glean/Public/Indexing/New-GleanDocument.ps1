<#
.SYNOPSIS
Bulk index documents
.DESCRIPTION
Replaces the documents in a datasource using paginated batch API calls. Please refer to the [bulk indexing](https://developers.glean.com/indexing/documents/bulk-upload-model) documentation for an explanation of how to use bulk endpoints.
.PARAMETER UploadId
Unique id that must be used for this bulk upload instance (maps to body 'uploadId') Required.
.PARAMETER IsFirstPage
true if this is the first page of the upload. Defaults to false (maps to body 'isFirstPage')
.PARAMETER IsLastPage
true if this is the last page of the upload. Defaults to false (maps to body 'isLastPage')
.PARAMETER ForceRestartUpload
Flag to discard previous upload attempts and start from scratch. Must be specified with isFirstPage=true (maps to body 'forceRestartUpload')
.PARAMETER Datasource
Datasource of the documents (maps to body 'datasource') Required.
.PARAMETER Documents
Batch of documents for the datasource (maps to body 'documents') Required.
.PARAMETER DisableStaleDocumentDeletionCheck
True if older documents need to be force deleted after the upload completes. Defaults to older documents being deleted asynchronously. This must only be set whe (maps to body 'disableStaleDocumentDeletionCheck')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/bulkIndex
.EXAMPLE
New-GleanDocument -UploadId <UploadId> -Datasource <Datasource>
#>
function New-GleanDocument {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Unique id that must be used for this bulk upload instance')]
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Datasource of the documents')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Batch of documents for the datasource')]
        [hashtable[]]
        ${Documents},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'True if older documents need to be force deleted after the upload completes. Defaults to older documents being deleted asynchronously. This must only be set whe')]
        [bool]
        ${DisableStaleDocumentDeletionCheck},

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
            if ($PSBoundParameters.ContainsKey('Documents')) { $__body['documents'] = ${Documents} }
            if ($PSBoundParameters.ContainsKey('DisableStaleDocumentDeletionCheck')) { $__body['disableStaleDocumentDeletionCheck'] = ${DisableStaleDocumentDeletionCheck} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/bulkindexdocuments'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/bulkindexdocuments', 'New-GleanDocument')) {
            & $__caller @__invoke
        }
    }
}
