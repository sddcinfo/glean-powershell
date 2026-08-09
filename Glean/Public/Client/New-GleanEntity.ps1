<#
.SYNOPSIS
Read people
.DESCRIPTION
Read people details for the given IDs.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER TimezoneOffset
The offset of the client's timezone in minutes from UTC. e.g. PDT is -420 because it's 7 hours behind UTC. (maps to body 'timezoneOffset')
.PARAMETER ObfuscatedIds
The Person IDs to retrieve. If no IDs are requested, the current user's details are returned. (maps to body 'obfuscatedIds')
.PARAMETER EmailIds
The email IDs to retrieve. The result is the deduplicated union of emailIds and obfuscatedIds. (maps to body 'emailIds')
.PARAMETER IncludeFields
List of PersonMetadata fields to return (that aren't returned by default) (maps to body 'includeFields')
.PARAMETER IncludeTypes
The types of people entities to include in the response in addition to those returned by default. (maps to body 'includeTypes')
.PARAMETER Source
A string denoting the search surface from which the endpoint is called. (maps to body 'source')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/client-api/readPeople
.EXAMPLE
New-GleanEntity
#>
function New-GleanEntity {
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

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The offset of the client''s timezone in minutes from UTC. e.g. PDT is -420 because it''s 7 hours behind UTC.')]
        [int]
        ${TimezoneOffset},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The Person IDs to retrieve. If no IDs are requested, the current user''s details are returned.')]
        [string[]]
        ${ObfuscatedIds},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The email IDs to retrieve. The result is the deduplicated union of emailIds and obfuscatedIds.')]
        [string[]]
        ${EmailIds},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'List of PersonMetadata fields to return (that aren''t returned by default)')]
        [string[]]
        ${IncludeFields},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The types of people entities to include in the response in addition to those returned by default.')]
        [string[]]
        ${IncludeTypes},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A string denoting the search surface from which the endpoint is called.')]
        [string]
        ${Source},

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
            if ($PSBoundParameters.ContainsKey('TimezoneOffset')) { $__body['timezoneOffset'] = ${TimezoneOffset} }
            if ($PSBoundParameters.ContainsKey('ObfuscatedIds')) { $__body['obfuscatedIds'] = ${ObfuscatedIds} }
            if ($PSBoundParameters.ContainsKey('EmailIds')) { $__body['emailIds'] = ${EmailIds} }
            if ($PSBoundParameters.ContainsKey('IncludeFields')) { $__body['includeFields'] = ${IncludeFields} }
            if ($PSBoundParameters.ContainsKey('IncludeTypes')) { $__body['includeTypes'] = ${IncludeTypes} }
            if ($PSBoundParameters.ContainsKey('Source')) { $__body['source'] = ${Source} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/people'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/people', 'New-GleanEntity')) {
            & $__caller @__invoke
        }
    }
}
