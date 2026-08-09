<#
.SYNOPSIS
Get person photo
.DESCRIPTION
Returns the profile photo bytes for a person whose photo is stored in Glean (crawled from an identity source or user-uploaded via admin console). Photos hosted externally (e.g. Slack CDN) are not served by this endpoint; callers should follow the photoUrl from /people or /listentities directly. Responses include a Cache-Control header (max-age=3600) to reduce redundant fetches.
.PARAMETER PersonId
The obfuscated ID of the person whose photo to retrieve. (maps to path 'person_id') Required.
.PARAMETER Ds
Optional datasource override for crawled photos (e.g. AZURE, GDRIVE, OKTA). When omitted, the datasource is derived from the person's stored photo URL or the de (maps to query 'ds')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/client-api/getPersonPhoto
.EXAMPLE
Get-GleanEntityPersonPhoto -PersonId <PersonId>
#>
function Get-GleanEntityPersonPhoto {
    [CmdletBinding(DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true, HelpMessage = 'The obfuscated ID of the person whose photo to retrieve.')]
        [string]
        ${PersonId},

        [Parameter(HelpMessage = 'Optional datasource override for crawled photos (e.g. AZURE, GDRIVE, OKTA). When omitted, the datasource is derived from the person''s stored photo URL or the de')]
        [string]
        ${Ds},

        [Parameter(HelpMessage = 'Auth type being used to access the endpoint (should be non-empty only for global tokens).')]
        [string]
        ${XGleanAuthType},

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
        if ($PSBoundParameters.ContainsKey('Ds')) {
            $__query['ds'] = ${Ds}
            $__queryMeta['ds'] = @{ style = $null; explode = $null }
        }
        if ($PSBoundParameters.ContainsKey('XGleanAuthType')) { $__headers['X-Glean-Auth-Type'] = ${XGleanAuthType} }
        $__pathParams['person_id'] = ${PersonId}
        $__body = $null

        $__invoke = @{
            Api        = 'client'
            Method     = 'GET'
            Path       = '/people/{person_id}/photo'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        $__invoke['Idempotent'] = $true
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        & $__caller @__invoke
    }
}
