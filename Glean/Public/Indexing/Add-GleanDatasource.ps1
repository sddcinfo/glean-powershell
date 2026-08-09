<#
.SYNOPSIS
Add or update datasource
.DESCRIPTION
Add or update a custom datasource and its schema.
.PARAMETER Name
Unique identifier of datasource instance to which this config applies. (maps to body 'name') Required.
.PARAMETER DisplayName
The user-friendly instance label to display. If omitted, falls back to the title-cased `name`. (maps to body 'displayName')
.PARAMETER DatasourceCategory
The type of this datasource. It is an important signal for relevance and must be specified and cannot be UNCATEGORIZED. Please refer to [this](https://developer (maps to body 'datasourceCategory')
.PARAMETER UrlRegex
Regular expression that matches URLs of documents of the datasource instance. The behavior for multiple matches is non-deterministic. **Note: `urlRegex` is a re (maps to body 'urlRegex')
.PARAMETER IconUrl
The URL to an image to be displayed as an icon for this datasource instance. Must have a transparency mask. SVG are recommended over PNG. Public, scio-authentic (maps to body 'iconUrl')
.PARAMETER ObjectDefinitions
The list of top-level `objectType`s for the datasource. (maps to body 'objectDefinitions')
.PARAMETER SuggestionText
Example text for what to search for in this datasource (maps to body 'suggestionText')
.PARAMETER HomeUrl
The URL of the landing page for this datasource instance. Should point to the most useful page for users, not the company marketing page. (maps to body 'homeUrl')
.PARAMETER CrawlerSeedUrls
This only applies to WEB_CRAWL and BROWSER_CRAWL datasources. Defines the seed URLs for crawling. (maps to body 'crawlerSeedUrls')
.PARAMETER IconDarkUrl
The URL to an image to be displayed as an icon for this datasource instance in dark mode. Must have a transparency mask. SVG are recommended over PNG. Public, s (maps to body 'iconDarkUrl')
.PARAMETER HideBuiltInFacets
List of built-in facet types that should be hidden for the datasource. (maps to body 'hideBuiltInFacets')
.PARAMETER CanonicalizingURLRegex
A list of regular expressions to apply to an arbitrary URL to transform it into a canonical URL for this datasource instance. Regexes are to be applied in the o (maps to body 'canonicalizingURLRegex')
.PARAMETER CanonicalizingTitleRegex
A list of regular expressions to apply to an arbitrary title to transform it into a title that will be displayed in the search results (maps to body 'canonicalizingTitleRegex')
.PARAMETER RedlistTitleRegex
A regex that identifies titles that should not be indexed (maps to body 'redlistTitleRegex')
.PARAMETER ConnectorType
connectorType (maps to body 'connectorType')
.PARAMETER Quicklinks
List of actions for this datasource instance that will show up in autocomplete and app card, e.g. "Create new issue" for jira (maps to body 'quicklinks')
.PARAMETER RenderConfigPreset
The name of a render config to use for displaying results from this datasource. Any well known datasource name may be used to render the same as that source, e. (maps to body 'renderConfigPreset')
.PARAMETER Aliases
Aliases that can be used as `app` operator-values. (maps to body 'aliases')
.PARAMETER IsOnPrem
Whether or not this datasource is hosted on-premise. (maps to body 'isOnPrem')
.PARAMETER TrustUrlRegexForViewActivity
True if browser activity is able to report the correct URL for VIEW events. Set this to true if the URLs reported by Chrome are constant throughout each page lo (maps to body 'trustUrlRegexForViewActivity')
.PARAMETER IncludeUtmSource
If true, a utm_source query param will be added to outbound links to this datasource within Glean. (maps to body 'includeUtmSource')
.PARAMETER StripFragmentInCanonicalUrl
If true, the fragment part of the URL will be stripped when converting to a canonical url. (maps to body 'stripFragmentInCanonicalUrl')
.PARAMETER IdentityDatasourceName
If the datasource uses another datasource for identity info, then the name of the datasource. The identity datasource must exist already and the datasource with (maps to body 'identityDatasourceName')
.PARAMETER ProductAccessGroup
If the datasource uses a specific product access group, then the name of that group. (maps to body 'productAccessGroup')
.PARAMETER IsUserReferencedByEmail
whether email is used to reference users in document ACLs and in group memberships. (maps to body 'isUserReferencedByEmail')
.PARAMETER IsEntityDatasource
True if this datasource is used to push custom entities. (maps to body 'isEntityDatasource')
.PARAMETER IsTestDatasource
True if this datasource will be used for testing purpose only. Documents from such a datasource wouldn't have any effect on search rankings. (maps to body 'isTestDatasource')
.PARAMETER Body
The full request body as a hashtable, sent verbatim. Use this instead of the individual
field parameters when the body uses oneOf/anyOf shapes or deeply nested objects.
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.PARAMETER RetryUnsafe
Allow this non-idempotent operation to be retried on HTTP 429/503. Off by default to avoid
duplicating side effects.
.LINK
https://developers.glean.com/api/indexing-api/add
.EXAMPLE
Add-GleanDatasource -Name <Name>
#>
function Add-GleanDatasource {
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = 'Fields')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'Unique identifier of datasource instance to which this config applies.')]
        [string]
        ${Name},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The user-friendly instance label to display. If omitted, falls back to the title-cased `name`.')]
        [string]
        ${DisplayName},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The type of this datasource. It is an important signal for relevance and must be specified and cannot be UNCATEGORIZED. Please refer to [this](https://developer')]
        [string]
        ${DatasourceCategory},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Regular expression that matches URLs of documents of the datasource instance. The behavior for multiple matches is non-deterministic. **Note: `urlRegex` is a re')]
        [string]
        ${UrlRegex},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The URL to an image to be displayed as an icon for this datasource instance. Must have a transparency mask. SVG are recommended over PNG. Public, scio-authentic')]
        [string]
        ${IconUrl},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The list of top-level `objectType`s for the datasource.')]
        [hashtable[]]
        ${ObjectDefinitions},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Example text for what to search for in this datasource')]
        [string]
        ${SuggestionText},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The URL of the landing page for this datasource instance. Should point to the most useful page for users, not the company marketing page.')]
        [string]
        ${HomeUrl},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'This only applies to WEB_CRAWL and BROWSER_CRAWL datasources. Defines the seed URLs for crawling.')]
        [string[]]
        ${CrawlerSeedUrls},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The URL to an image to be displayed as an icon for this datasource instance in dark mode. Must have a transparency mask. SVG are recommended over PNG. Public, s')]
        [string]
        ${IconDarkUrl},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'List of built-in facet types that should be hidden for the datasource.')]
        [string[]]
        ${HideBuiltInFacets},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of regular expressions to apply to an arbitrary URL to transform it into a canonical URL for this datasource instance. Regexes are to be applied in the o')]
        [hashtable[]]
        ${CanonicalizingURLRegex},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of regular expressions to apply to an arbitrary title to transform it into a title that will be displayed in the search results')]
        [hashtable[]]
        ${CanonicalizingTitleRegex},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A regex that identifies titles that should not be indexed')]
        [string]
        ${RedlistTitleRegex},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'connectorType')]
        [string]
        ${ConnectorType},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'List of actions for this datasource instance that will show up in autocomplete and app card, e.g. "Create new issue" for jira')]
        [hashtable[]]
        ${Quicklinks},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The name of a render config to use for displaying results from this datasource. Any well known datasource name may be used to render the same as that source, e.')]
        [string]
        ${RenderConfigPreset},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Aliases that can be used as `app` operator-values.')]
        [string[]]
        ${Aliases},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether or not this datasource is hosted on-premise.')]
        [bool]
        ${IsOnPrem},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'True if browser activity is able to report the correct URL for VIEW events. Set this to true if the URLs reported by Chrome are constant throughout each page lo')]
        [bool]
        ${TrustUrlRegexForViewActivity},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'If true, a utm_source query param will be added to outbound links to this datasource within Glean.')]
        [bool]
        ${IncludeUtmSource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'If true, the fragment part of the URL will be stripped when converting to a canonical url.')]
        [bool]
        ${StripFragmentInCanonicalUrl},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'If the datasource uses another datasource for identity info, then the name of the datasource. The identity datasource must exist already and the datasource with')]
        [string]
        ${IdentityDatasourceName},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'If the datasource uses a specific product access group, then the name of that group.')]
        [string]
        ${ProductAccessGroup},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'whether email is used to reference users in document ACLs and in group memberships.')]
        [bool]
        ${IsUserReferencedByEmail},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'True if this datasource is used to push custom entities.')]
        [bool]
        ${IsEntityDatasource},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'True if this datasource will be used for testing purpose only. Documents from such a datasource wouldn''t have any effect on search rankings.')]
        [bool]
        ${IsTestDatasource},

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
            if ($PSBoundParameters.ContainsKey('Name')) { $__body['name'] = ${Name} }
            if ($PSBoundParameters.ContainsKey('DisplayName')) { $__body['displayName'] = ${DisplayName} }
            if ($PSBoundParameters.ContainsKey('DatasourceCategory')) { $__body['datasourceCategory'] = ${DatasourceCategory} }
            if ($PSBoundParameters.ContainsKey('UrlRegex')) { $__body['urlRegex'] = ${UrlRegex} }
            if ($PSBoundParameters.ContainsKey('IconUrl')) { $__body['iconUrl'] = ${IconUrl} }
            if ($PSBoundParameters.ContainsKey('ObjectDefinitions')) { $__body['objectDefinitions'] = ${ObjectDefinitions} }
            if ($PSBoundParameters.ContainsKey('SuggestionText')) { $__body['suggestionText'] = ${SuggestionText} }
            if ($PSBoundParameters.ContainsKey('HomeUrl')) { $__body['homeUrl'] = ${HomeUrl} }
            if ($PSBoundParameters.ContainsKey('CrawlerSeedUrls')) { $__body['crawlerSeedUrls'] = ${CrawlerSeedUrls} }
            if ($PSBoundParameters.ContainsKey('IconDarkUrl')) { $__body['iconDarkUrl'] = ${IconDarkUrl} }
            if ($PSBoundParameters.ContainsKey('HideBuiltInFacets')) { $__body['hideBuiltInFacets'] = ${HideBuiltInFacets} }
            if ($PSBoundParameters.ContainsKey('CanonicalizingURLRegex')) { $__body['canonicalizingURLRegex'] = ${CanonicalizingURLRegex} }
            if ($PSBoundParameters.ContainsKey('CanonicalizingTitleRegex')) { $__body['canonicalizingTitleRegex'] = ${CanonicalizingTitleRegex} }
            if ($PSBoundParameters.ContainsKey('RedlistTitleRegex')) { $__body['redlistTitleRegex'] = ${RedlistTitleRegex} }
            if ($PSBoundParameters.ContainsKey('ConnectorType')) { $__body['connectorType'] = ${ConnectorType} }
            if ($PSBoundParameters.ContainsKey('Quicklinks')) { $__body['quicklinks'] = ${Quicklinks} }
            if ($PSBoundParameters.ContainsKey('RenderConfigPreset')) { $__body['renderConfigPreset'] = ${RenderConfigPreset} }
            if ($PSBoundParameters.ContainsKey('Aliases')) { $__body['aliases'] = ${Aliases} }
            if ($PSBoundParameters.ContainsKey('IsOnPrem')) { $__body['isOnPrem'] = ${IsOnPrem} }
            if ($PSBoundParameters.ContainsKey('TrustUrlRegexForViewActivity')) { $__body['trustUrlRegexForViewActivity'] = ${TrustUrlRegexForViewActivity} }
            if ($PSBoundParameters.ContainsKey('IncludeUtmSource')) { $__body['includeUtmSource'] = ${IncludeUtmSource} }
            if ($PSBoundParameters.ContainsKey('StripFragmentInCanonicalUrl')) { $__body['stripFragmentInCanonicalUrl'] = ${StripFragmentInCanonicalUrl} }
            if ($PSBoundParameters.ContainsKey('IdentityDatasourceName')) { $__body['identityDatasourceName'] = ${IdentityDatasourceName} }
            if ($PSBoundParameters.ContainsKey('ProductAccessGroup')) { $__body['productAccessGroup'] = ${ProductAccessGroup} }
            if ($PSBoundParameters.ContainsKey('IsUserReferencedByEmail')) { $__body['isUserReferencedByEmail'] = ${IsUserReferencedByEmail} }
            if ($PSBoundParameters.ContainsKey('IsEntityDatasource')) { $__body['isEntityDatasource'] = ${IsEntityDatasource} }
            if ($PSBoundParameters.ContainsKey('IsTestDatasource')) { $__body['isTestDatasource'] = ${IsTestDatasource} }
        }

        $__invoke = @{
            Api        = 'indexing'
            Method     = 'POST'
            Path       = '/adddatasource'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/adddatasource', 'Add-GleanDatasource')) {
            & $__caller @__invoke
        }
    }
}
