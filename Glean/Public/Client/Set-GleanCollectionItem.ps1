<#
.SYNOPSIS
Update Collection item
.DESCRIPTION
Update the URL, Glean Document ID, description of an item within a Collection given its ID.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER CollectionId
The ID of the Collection to edit CollectionItems in. (maps to body 'collectionId') Required.
.PARAMETER ItemId
The ID of the CollectionItem to edit. (maps to body 'itemId') Required.
.PARAMETER Name
The optional name of the Collection item. (maps to body 'name')
.PARAMETER Description
A helpful description of why this CollectionItem is in the Collection that it's in. (maps to body 'description')
.PARAMETER Icon
The emoji icon for this CollectionItem. Only used for Text type items. (maps to body 'icon')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/updateItem
.EXAMPLE
Set-GleanCollectionItem -CollectionId <CollectionId> -ItemId <ItemId>
#>
function Set-GleanCollectionItem {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The ID of the Collection to edit CollectionItems in.')]
        [int]
        ${CollectionId},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The ID of the CollectionItem to edit.')]
        [string]
        ${ItemId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The optional name of the Collection item.')]
        [string]
        ${Name},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A helpful description of why this CollectionItem is in the Collection that it''s in.')]
        [string]
        ${Description},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The emoji icon for this CollectionItem. Only used for Text type items.')]
        [string]
        ${Icon},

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
            if ($PSBoundParameters.ContainsKey('Name')) { $__body['name'] = ${Name} }
            if ($PSBoundParameters.ContainsKey('Description')) { $__body['description'] = ${Description} }
            if ($PSBoundParameters.ContainsKey('Icon')) { $__body['icon'] = ${Icon} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/editcollectionitem'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/editcollectionitem', 'Set-GleanCollectionItem')) {
            & $__caller @__invoke
        }
    }
}
