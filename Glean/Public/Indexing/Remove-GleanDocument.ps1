<#
.SYNOPSIS
Delete document
.DESCRIPTION
Deletes the specified document from the index. Succeeds if document is not present.
.PARAMETER Version
Version number for document for optimistic concurrency control. If absent or 0 then no version checks are done. (maps to body 'version')
.PARAMETER Datasource
datasource of the document (maps to body 'datasource') Required.
.PARAMETER ObjectType
object type of the document (maps to body 'objectType') Required.
.PARAMETER Id
The id of the document (maps to body 'id') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/delete
.EXAMPLE
Remove-GleanDocument -Datasource <Datasource> -ObjectType <ObjectType>
#>
function Remove-GleanDocument {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Version number for document for optimistic concurrency control. If absent or 0 then no version checks are done.')]
        [long]
        ${Version},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'datasource of the document')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'object type of the document')]
        [string]
        ${ObjectType},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The id of the document')]
        [string]
        ${Id},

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
            if ($PSBoundParameters.ContainsKey('Version')) { $__body['version'] = ${Version} }
            if ($PSBoundParameters.ContainsKey('Datasource')) { $__body['datasource'] = ${Datasource} }
            if ($PSBoundParameters.ContainsKey('ObjectType')) { $__body['objectType'] = ${ObjectType} }
            if ($PSBoundParameters.ContainsKey('Id')) { $__body['id'] = ${Id} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/deletedocument'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/deletedocument', 'Remove-GleanDocument')) {
            & $__caller @__invoke
        }
    }
}
