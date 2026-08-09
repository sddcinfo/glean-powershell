<#
.SYNOPSIS
Delete Collection item
.DESCRIPTION
Delete a single item from a Collection.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER CollectionId
The ID of the Collection to remove an item in. (maps to body 'collectionId') Required.
.PARAMETER ItemId
The item ID of the CollectionItem to remove from this Collection. (maps to body 'itemId') Required.
.PARAMETER DocumentId
The (optional) Glean Document ID of the CollectionItem to remove from this Collection if this is an indexed document. (maps to body 'documentId')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/deleteItem
.EXAMPLE
Remove-GleanCollectionItem -CollectionId <CollectionId> -ItemId <ItemId>
#>
function Remove-GleanCollectionItem {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(HelpMessage = 'Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens).')]
        [string]
        ${XGleanActAs},

        [Parameter(HelpMessage = 'Auth type being used to access the endpoint (should be non-empty only for global tokens).')]
        [string]
        ${XGleanAuthType},

        [Parameter(HelpMessage = 'The client''s preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def')]
        [string]
        ${Locale},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The ID of the Collection to remove an item in.')]
        [double]
        ${CollectionId},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The item ID of the CollectionItem to remove from this Collection.')]
        [string]
        ${ItemId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The (optional) Glean Document ID of the CollectionItem to remove from this Collection if this is an indexed document.')]
        [string]
        ${DocumentId},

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
        if ($PSBoundParameters.ContainsKey('Locale')) {
            $__query['locale'] = ${Locale}
            $__queryMeta['locale'] = @{ style = $null; explode = $null }
        }
        if ($PSBoundParameters.ContainsKey('XGleanActAs')) { $__headers['X-Glean-ActAs'] = ${XGleanActAs} }
        if ($PSBoundParameters.ContainsKey('XGleanAuthType')) { $__headers['X-Glean-Auth-Type'] = ${XGleanAuthType} }
        if ($PSCmdlet.ParameterSetName -eq 'Body') {
            $__body = $Body
        }
        else {
            $__body = @{}
            if ($PSBoundParameters.ContainsKey('CollectionId')) { $__body['collectionId'] = ${CollectionId} }
            if ($PSBoundParameters.ContainsKey('ItemId')) { $__body['itemId'] = ${ItemId} }
            if ($PSBoundParameters.ContainsKey('DocumentId')) { $__body['documentId'] = ${DocumentId} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/deletecollectionitem'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/deletecollectionitem', 'Remove-GleanCollectionItem')) {
            & $__caller @__invoke
        }
    }
}
