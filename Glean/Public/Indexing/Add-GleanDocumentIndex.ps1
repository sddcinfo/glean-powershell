<#
.SYNOPSIS
Index documents
.DESCRIPTION
Adds or updates multiple documents in the index. Please refer to the [bulk indexing](https://developers.glean.com/indexing/documents/bulk-indexing/choosing-indexdocuments-vs-bulkindexdocuments) documentation for an explanation of when to use this endpoint.
.PARAMETER UploadId
Optional id parameter to identify and track a batch of documents. (maps to body 'uploadId')
.PARAMETER Datasource
Datasource of the documents (maps to body 'datasource') Required.
.PARAMETER Documents
Batch of documents being added/updated (maps to body 'documents') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/index
.EXAMPLE
Add-GleanDocumentIndex -Datasource <Datasource> -Documents <Documents>
#>
function Add-GleanDocumentIndex {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Optional id parameter to identify and track a batch of documents.')]
        [string]
        ${UploadId},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Datasource of the documents')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Batch of documents being added/updated')]
        [hashtable[]]
        ${Documents},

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
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('Documents')) { $__body['documents'] = ${Documents} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/indexdocuments'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/indexdocuments', 'Add-GleanDocumentIndex')) {
            & $__caller @__invoke
        }
    }
}
