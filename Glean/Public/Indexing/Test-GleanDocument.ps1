<#
.SYNOPSIS
Check document access
.DESCRIPTION
Check if a given user has access to access a document in a custom datasource

Tip: Refer to the [Troubleshooting tutorial](https://developers.glean.com/indexing/debugging/datasource-config) for more information.
.PARAMETER Datasource
Datasource of document to check access for. (maps to body 'datasource') Required.
.PARAMETER ObjectType
Object type of document to check access for. (maps to body 'objectType') Required.
.PARAMETER DocId
Glean Document ID to check access for. (maps to body 'docId') Required.
.PARAMETER UserEmail
Email of user to check access for. (maps to body 'userEmail') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/checkAccess
.EXAMPLE
Test-GleanDocument -Datasource <Datasource> -ObjectType <ObjectType>
#>
function Test-GleanDocument {
    [CmdletBinding(DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Datasource of document to check access for.')]
        [string]
        ${Datasource},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Object type of document to check access for.')]
        [string]
        ${ObjectType},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Glean Document ID to check access for.')]
        [string]
        ${DocId},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Email of user to check access for.')]
        [string]
        ${UserEmail},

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
            if ($PSBoundParameters.ContainsKey('UserEmail')) { $__body['userEmail'] = ${UserEmail} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/checkdocumentaccess'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        & $__caller @__invoke
    }
}
