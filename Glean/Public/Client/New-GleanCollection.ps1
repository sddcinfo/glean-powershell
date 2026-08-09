<#
.SYNOPSIS
Create Collection
.DESCRIPTION
Create a publicly visible (empty) Collection of documents.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Name
The unique name of the Collection. (maps to body 'name') Required.
.PARAMETER Description
A brief summary of the Collection's contents. (maps to body 'description')
.PARAMETER AddedRoles
A list of added user roles for the Collection. (maps to body 'addedRoles')
.PARAMETER RemovedRoles
A list of removed user roles for the Collection. (maps to body 'removedRoles')
.PARAMETER AudienceFilters
Filters which restrict who should see this Collection. Values are taken from the corresponding filters in people search. (maps to body 'audienceFilters')
.PARAMETER Icon
The emoji icon of this Collection. (maps to body 'icon')
.PARAMETER AdminLocked
Indicates whether edits are allowed for everyone or only admins. (maps to body 'adminLocked')
.PARAMETER ParentId
The parent of this Collection, or 0 if it's a top-level Collection. (maps to body 'parentId')
.PARAMETER Thumbnail
thumbnail (maps to body 'thumbnail')
.PARAMETER AllowedDatasource
The datasource type this Collection can hold. (maps to body 'allowedDatasource')
.PARAMETER NewNextItemId
The (optional) ItemId of the next CollectionItem in sequence. If omitted, will be added to the end of the Collection. Only used if parentId is specified. (maps to body 'newNextItemId')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/create
.EXAMPLE
New-GleanCollection -Name <Name>
#>
function New-GleanCollection {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The unique name of the Collection.')]
        [string]
        ${Name},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A brief summary of the Collection''s contents.')]
        [string]
        ${Description},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of added user roles for the Collection.')]
        [hashtable[]]
        ${AddedRoles},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of removed user roles for the Collection.')]
        [hashtable[]]
        ${RemovedRoles},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filters which restrict who should see this Collection. Values are taken from the corresponding filters in people search.')]
        [hashtable[]]
        ${AudienceFilters},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The emoji icon of this Collection.')]
        [string]
        ${Icon},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Indicates whether edits are allowed for everyone or only admins.')]
        [bool]
        ${AdminLocked},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The parent of this Collection, or 0 if it''s a top-level Collection.')]
        [int]
        ${ParentId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'thumbnail')]
        [hashtable]
        ${Thumbnail},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The datasource type this Collection can hold.')]
        [string]
        ${AllowedDatasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The (optional) ItemId of the next CollectionItem in sequence. If omitted, will be added to the end of the Collection. Only used if parentId is specified.')]
        [string]
        ${NewNextItemId},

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
            if ($PSBoundParameters.ContainsKey('Name')) { $__body['name'] = ${Name} }
            if ($PSBoundParameters.ContainsKey('Description')) { $__body['description'] = ${Description} }
            if ($PSBoundParameters.ContainsKey('AddedRoles')) { $__body['addedRoles'] = ${AddedRoles} }
            if ($PSBoundParameters.ContainsKey('RemovedRoles')) { $__body['removedRoles'] = ${RemovedRoles} }
            if ($PSBoundParameters.ContainsKey('AudienceFilters')) { $__body['audienceFilters'] = ${AudienceFilters} }
            if ($PSBoundParameters.ContainsKey('Icon')) { $__body['icon'] = ${Icon} }
            if ($PSBoundParameters.ContainsKey('AdminLocked')) { $__body['adminLocked'] = ${AdminLocked} }
            if ($PSBoundParameters.ContainsKey('ParentId')) { $__body['parentId'] = ${ParentId} }
            if ($PSBoundParameters.ContainsKey('Thumbnail')) { $__body['thumbnail'] = ${Thumbnail} }
            if ($PSBoundParameters.ContainsKey('AllowedDatasource')) { $__body['allowedDatasource'] = ${AllowedDatasource} }
            if ($PSBoundParameters.ContainsKey('NewNextItemId')) { $__body['newNextItemId'] = ${NewNextItemId} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/createcollection'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/createcollection', 'New-GleanCollection')) {
            & $__caller @__invoke
        }
    }
}
