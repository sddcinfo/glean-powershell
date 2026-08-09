<#
.SYNOPSIS
Update Announcement
.DESCRIPTION
Update a textual announcement visible to some set of users based on department and location.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER StartTime
The date and time at which the announcement becomes active. (maps to body 'startTime') Required.
.PARAMETER EndTime
The date and time at which the announcement expires. (maps to body 'endTime') Required.
.PARAMETER Title
The headline of the announcement. (maps to body 'title') Required.
.PARAMETER BodyValue
body (maps to body 'body')
.PARAMETER Emoji
An emoji used to indicate the nature of the announcement. (maps to body 'emoji')
.PARAMETER Thumbnail
thumbnail (maps to body 'thumbnail')
.PARAMETER Banner
banner (maps to body 'banner')
.PARAMETER AudienceFilters
Filters which restrict who should see the announcement. Values are taken from the corresponding filters in people search. (maps to body 'audienceFilters')
.PARAMETER SourceDocumentId
The Glean Document ID of the source document this Announcement was created from (e.g. Slack thread). (maps to body 'sourceDocumentId')
.PARAMETER HideAttribution
Whether or not to hide an author attribution. (maps to body 'hideAttribution')
.PARAMETER Channel
This determines whether this is a Social Feed post or a regular announcement. (maps to body 'channel')
.PARAMETER PostType
This determines whether this is an external-link post or a regular announcement post. TEXT - Regular announcement that can contain rich text. LINK - Announcemen (maps to body 'postType')
.PARAMETER IsPrioritized
Used by the Social Feed to pin posts to the front of the feed. (maps to body 'isPrioritized')
.PARAMETER ViewUrl
URL for viewing the announcement. It will be set to document URL for announcements from other datasources e.g. simpplr. Can only be written when channel="SOCIAL (maps to body 'viewUrl')
.PARAMETER Id
The opaque id of the announcement. (maps to body 'id') Required.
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
Set-GleanAnnouncement -StartTime <StartTime> -EndTime <EndTime>
#>
function Set-GleanAnnouncement {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The date and time at which the announcement becomes active.')]
        [string]
        ${StartTime},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The date and time at which the announcement expires.')]
        [string]
        ${EndTime},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', HelpMessage = 'The headline of the announcement.')]
        [string]
        ${Title},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'body')]
        [object]
        ${BodyValue},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'An emoji used to indicate the nature of the announcement.')]
        [string]
        ${Emoji},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'thumbnail')]
        [hashtable]
        ${Thumbnail},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'banner')]
        [hashtable]
        ${Banner},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filters which restrict who should see the announcement. Values are taken from the corresponding filters in people search.')]
        [hashtable[]]
        ${AudienceFilters},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The Glean Document ID of the source document this Announcement was created from (e.g. Slack thread).')]
        [string]
        ${SourceDocumentId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Whether or not to hide an author attribution.')]
        [bool]
        ${HideAttribution},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'This determines whether this is a Social Feed post or a regular announcement.')]
        [string]
        ${Channel},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'This determines whether this is an external-link post or a regular announcement post. TEXT - Regular announcement that can contain rich text. LINK - Announcemen')]
        [string]
        ${PostType},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Used by the Social Feed to pin posts to the front of the feed.')]
        [bool]
        ${IsPrioritized},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'URL for viewing the announcement. It will be set to document URL for announcements from other datasources e.g. simpplr. Can only be written when channel="SOCIAL')]
        [string]
        ${ViewUrl},

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The opaque id of the announcement.')]
        [int]
        ${Id},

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
            if ($PSBoundParameters.ContainsKey('StartTime')) { $__body['startTime'] = ${StartTime} }
            if ($PSBoundParameters.ContainsKey('EndTime')) { $__body['endTime'] = ${EndTime} }
            if ($PSBoundParameters.ContainsKey('Title')) { $__body['title'] = ${Title} }
            if ($PSBoundParameters.ContainsKey('BodyValue')) { $__body['body'] = ${BodyValue} }
            if ($PSBoundParameters.ContainsKey('Emoji')) { $__body['emoji'] = ${Emoji} }
            if ($PSBoundParameters.ContainsKey('Thumbnail')) { $__body['thumbnail'] = ${Thumbnail} }
            if ($PSBoundParameters.ContainsKey('Banner')) { $__body['banner'] = ${Banner} }
            if ($PSBoundParameters.ContainsKey('AudienceFilters')) { $__body['audienceFilters'] = ${AudienceFilters} }
            if ($PSBoundParameters.ContainsKey('SourceDocumentId')) { $__body['sourceDocumentId'] = ${SourceDocumentId} }
            if ($PSBoundParameters.ContainsKey('HideAttribution')) { $__body['hideAttribution'] = ${HideAttribution} }
            if ($PSBoundParameters.ContainsKey('Channel')) { $__body['channel'] = ${Channel} }
            if ($PSBoundParameters.ContainsKey('PostType')) { $__body['postType'] = ${PostType} }
            if ($PSBoundParameters.ContainsKey('IsPrioritized')) { $__body['isPrioritized'] = ${IsPrioritized} }
            if ($PSBoundParameters.ContainsKey('ViewUrl')) { $__body['viewUrl'] = ${ViewUrl} }
            if ($PSBoundParameters.ContainsKey('Id')) { $__body['id'] = ${Id} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/updateannouncement'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/updateannouncement', 'Set-GleanAnnouncement')) {
            & $__caller @__invoke
        }
    }
}
