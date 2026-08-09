<#
.SYNOPSIS
Update shortcut
.DESCRIPTION
Updates the shortcut with the given ID.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Id
The opaque id of the user generated content. (maps to body 'id') Required.
.PARAMETER InputAlias
Link text following go/ prefix as entered by the user. (maps to body 'inputAlias')
.PARAMETER DestinationUrl
Destination URL for the shortcut. (maps to body 'destinationUrl')
.PARAMETER DestinationDocumentId
Glean Document ID for the URL, if known. (maps to body 'destinationDocumentId')
.PARAMETER Description
A short, plain text blurb to help people understand the intent of the shortcut. (maps to body 'description')
.PARAMETER Unlisted
Whether this shortcut is unlisted or not. Unlisted shortcuts are visible to author + admins only. (maps to body 'unlisted')
.PARAMETER UrlTemplate
For variable shortcuts, contains the URL template; note, `destinationUrl` contains default URL. (maps to body 'urlTemplate')
.PARAMETER AddedRoles
A list of user roles added for the Shortcut. (maps to body 'addedRoles')
.PARAMETER RemovedRoles
A list of user roles removed for the Shortcut. (maps to body 'removedRoles')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/update
.EXAMPLE
Set-GleanShortcut -Id <Id>
#>
function Set-GleanShortcut {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The opaque id of the user generated content.')]
        [int]
        ${Id},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Link text following go/ prefix as entered by the user.')]
        [string]
        ${InputAlias},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Destination URL for the shortcut.')]
        [string]
        ${DestinationUrl},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Glean Document ID for the URL, if known.')]
        [string]
        ${DestinationDocumentId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A short, plain text blurb to help people understand the intent of the shortcut.')]
        [string]
        ${Description},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether this shortcut is unlisted or not. Unlisted shortcuts are visible to author + admins only.')]
        [bool]
        ${Unlisted},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'For variable shortcuts, contains the URL template; note, `destinationUrl` contains default URL.')]
        [string]
        ${UrlTemplate},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of user roles added for the Shortcut.')]
        [hashtable[]]
        ${AddedRoles},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of user roles removed for the Shortcut.')]
        [hashtable[]]
        ${RemovedRoles},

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
            if ($PSBoundParameters.ContainsKey('InputAlias')) { $__body['inputAlias'] = ${InputAlias} }
            if ($PSBoundParameters.ContainsKey('DestinationUrl')) { $__body['destinationUrl'] = ${DestinationUrl} }
            if ($PSBoundParameters.ContainsKey('DestinationDocumentId')) { $__body['destinationDocumentId'] = ${DestinationDocumentId} }
            if ($PSBoundParameters.ContainsKey('Description')) { $__body['description'] = ${Description} }
            if ($PSBoundParameters.ContainsKey('Unlisted')) { $__body['unlisted'] = ${Unlisted} }
            if ($PSBoundParameters.ContainsKey('UrlTemplate')) { $__body['urlTemplate'] = ${UrlTemplate} }
            if ($PSBoundParameters.ContainsKey('AddedRoles')) { $__body['addedRoles'] = ${AddedRoles} }
            if ($PSBoundParameters.ContainsKey('RemovedRoles')) { $__body['removedRoles'] = ${RemovedRoles} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/updateshortcut'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/updateshortcut', 'Set-GleanShortcut')) {
            & $__caller @__invoke
        }
    }
}
