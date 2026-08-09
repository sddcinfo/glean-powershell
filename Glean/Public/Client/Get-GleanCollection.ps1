<#
.SYNOPSIS
Read Collection
.DESCRIPTION
Read the details of a Collection given its ID. Does not fetch items in this Collection.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Id
The ID of the Collection to be retrieved. (maps to body 'id') Required.
.PARAMETER WithItems
Whether or not to include the Collection Items in this Collection. Only request if absolutely required, as this is expensive. (maps to body 'withItems')
.PARAMETER WithHierarchy
Whether or not to include the top level Collection in this Collection's hierarchy. (maps to body 'withHierarchy')
.PARAMETER AllowedDatasource
The datasource allowed in the Collection returned. (maps to body 'allowedDatasource')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/retrieve
.EXAMPLE
Get-GleanCollection -Id <Id>
#>
function Get-GleanCollection {
    [CmdletBinding(DefaultParameterSetName = 'Fields')]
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The ID of the Collection to be retrieved.')]
        [int]
        ${Id},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether or not to include the Collection Items in this Collection. Only request if absolutely required, as this is expensive.')]
        [bool]
        ${WithItems},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether or not to include the top level Collection in this Collection''s hierarchy.')]
        [bool]
        ${WithHierarchy},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The datasource allowed in the Collection returned.')]
        [string]
        ${AllowedDatasource},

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
            if ($PSBoundParameters.ContainsKey('Id')) { $__body['id'] = ${Id} }
            if ($PSBoundParameters.ContainsKey('WithItems')) { $__body['withItems'] = ${WithItems} }
            if ($PSBoundParameters.ContainsKey('WithHierarchy')) { $__body['withHierarchy'] = ${WithHierarchy} }
            if ($PSBoundParameters.ContainsKey('AllowedDatasource')) { $__body['allowedDatasource'] = ${AllowedDatasource} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/getcollection'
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
