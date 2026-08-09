<#
.SYNOPSIS
Get document upload and indexing status
.DESCRIPTION
Intended for debugging/validation. Fetches the current upload and indexing status of documents.

Tip: Use [/debug/{datasource}/document](https://developers.glean.com/indexing/debugging/datasource-document) for richer information.
.PARAMETER Datasource
Datasource to get fetch document status for (maps to body 'datasource') Required.
.PARAMETER ObjectType
Object type of the document to get the status for (maps to body 'objectType') Required.
.PARAMETER DocId
Glean Document ID within the datasource to get the status for. (maps to body 'docId') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/status
.EXAMPLE
New-GleanDocumentStatus -Datasource <Datasource> -ObjectType <ObjectType>
#>
function New-GleanDocumentStatus {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Datasource to get fetch document status for')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Object type of the document to get the status for')]
        [string]
        ${ObjectType},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Glean Document ID within the datasource to get the status for.')]
        [string]
        ${DocId},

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
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('ObjectType')) { $__body['objectType'] = ${ObjectType} }
            if ($PSBoundParameters.ContainsKey('DocId')) { $__body['docId'] = ${DocId} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/getdocumentstatus'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/getdocumentstatus', 'New-GleanDocumentStatus')) {
            & $__caller @__invoke
        }
    }
}
