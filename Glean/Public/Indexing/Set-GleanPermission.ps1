<#
.SYNOPSIS
Update document permissions
.DESCRIPTION
Updates the permissions for a given document without modifying document content.
.PARAMETER Datasource
datasource (maps to body 'datasource') Required.
.PARAMETER ObjectType
The type of the document (Case, KnowledgeArticle for Salesforce for example). It cannot have spaces or _ (maps to body 'objectType')
.PARAMETER Id
The datasource specific id for the document. This field is case insensitive and should not be more than 200 characters in length. (maps to body 'id')
.PARAMETER ViewURL
The permalink for viewing the document. **Note: viewURL is a required field if id was not set when uploading the document.**' (maps to body 'viewURL')
.PARAMETER Permissions
describes the access control details of the document (maps to body 'permissions') Required.
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/updatePermissions
.EXAMPLE
Set-GleanPermission -Datasource <Datasource> -Permissions <Permissions>
#>
function Set-GleanPermission {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'datasource')]
        [string]
        ${Datasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The type of the document (Case, KnowledgeArticle for Salesforce for example). It cannot have spaces or _')]
        [string]
        ${ObjectType},

        [Parameter(ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The datasource specific id for the document. This field is case insensitive and should not be more than 200 characters in length.')]
        [string]
        ${Id},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The permalink for viewing the document. **Note: viewURL is a required field if id was not set when uploading the document.**''')]
        [string]
        ${ViewURL},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'describes the access control details of the document')]
        [hashtable]
        ${Permissions},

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
            if ($PSBoundParameters.ContainsKey('Id')) { $__body['id'] = ${Id} }
            if ($PSBoundParameters.ContainsKey('ViewURL')) { $__body['viewURL'] = ${ViewURL} }
            if ($PSBoundParameters.ContainsKey('Permissions')) { $__body['permissions'] = ${Permissions} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/updatepermissions'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/updatepermissions', 'Set-GleanPermission')) {
            & $__caller @__invoke
        }
    }
}
