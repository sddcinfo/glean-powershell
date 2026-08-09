<#
.SYNOPSIS
Update Answer
.DESCRIPTION
Update an existing user-generated Answer.
.PARAMETER XGleanActAs
Email address of a user on whose behalf the request is intended to be made (should be non-empty only for global tokens). (maps to header 'X-Glean-ActAs')
.PARAMETER XGleanAuthType
Auth type being used to access the endpoint (should be non-empty only for global tokens). (maps to header 'X-Glean-Auth-Type')
.PARAMETER Locale
The client's preferred locale in rfc5646 format (e.g. `en`, `ja`, `pt-BR`). If omitted, the `Accept-Language` will be used. If not present or not supported, def (maps to query 'locale')
.PARAMETER Id
The opaque ID of the Answer. (maps to body 'id') Required.
.PARAMETER DocId
Glean Document ID of the Answer. The Glean Document ID is supported for cases where the Answer ID isn't available. If both are available, using the Answer ID is (maps to body 'docId')
.PARAMETER Question
question (maps to body 'question')
.PARAMETER QuestionVariations
Additional ways of phrasing this question. (maps to body 'questionVariations')
.PARAMETER BodyText
The plain text answer to the question. (maps to body 'bodyText')
.PARAMETER BoardId
The parent board ID of this Answer, or 0 if it's a floating Answer. Adding Answers to Answer Boards is no longer permitted. (maps to body 'boardId')
.PARAMETER AudienceFilters
Filters which restrict who should see the answer. Values are taken from the corresponding filters in people search. (maps to body 'audienceFilters')
.PARAMETER AddedRoles
A list of user roles for the answer added by the owner. (maps to body 'addedRoles')
.PARAMETER RemovedRoles
A list of user roles for the answer removed by the owner. (maps to body 'removedRoles')
.PARAMETER Roles
A list of roles for this answer explicitly granted by an owner, editor, or admin. (maps to body 'roles')
.PARAMETER SourceDocumentSpec
sourceDocumentSpec (maps to body 'sourceDocumentSpec')
.PARAMETER SourceType
sourceType (maps to body 'sourceType')
.PARAMETER AddedCollections
IDs of Collections to which a document is added. (maps to body 'addedCollections')
.PARAMETER RemovedCollections
IDs of Collections from which a document is removed. (maps to body 'removedCollections')
.PARAMETER CombinedAnswerText
combinedAnswerText (maps to body 'combinedAnswerText')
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
Set-GleanAnswer -Id <Id>
#>
function Set-GleanAnswer {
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

        [Parameter(Mandatory = $true, ParameterSetName = 'Fields', ValueFromPipelineByPropertyName = $true, HelpMessage = 'The opaque ID of the Answer.')]
        [int]
        ${Id},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Glean Document ID of the Answer. The Glean Document ID is supported for cases where the Answer ID isn''t available. If both are available, using the Answer ID is')]
        [string]
        ${DocId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'question')]
        [string]
        ${Question},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Additional ways of phrasing this question.')]
        [string[]]
        ${QuestionVariations},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The plain text answer to the question.')]
        [string]
        ${BodyText},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'The parent board ID of this Answer, or 0 if it''s a floating Answer. Adding Answers to Answer Boards is no longer permitted.')]
        [int]
        ${BoardId},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'Filters which restrict who should see the answer. Values are taken from the corresponding filters in people search.')]
        [hashtable[]]
        ${AudienceFilters},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of user roles for the answer added by the owner.')]
        [hashtable[]]
        ${AddedRoles},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of user roles for the answer removed by the owner.')]
        [hashtable[]]
        ${RemovedRoles},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'A list of roles for this answer explicitly granted by an owner, editor, or admin.')]
        [hashtable[]]
        ${Roles},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sourceDocumentSpec')]
        [object]
        ${SourceDocumentSpec},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'sourceType')]
        [string]
        ${SourceType},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'IDs of Collections to which a document is added.')]
        [int[]]
        ${AddedCollections},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'IDs of Collections from which a document is removed.')]
        [int[]]
        ${RemovedCollections},

        [Parameter(ParameterSetName = 'Fields', HelpMessage = 'combinedAnswerText')]
        [hashtable]
        ${CombinedAnswerText},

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
            if ($PSBoundParameters.ContainsKey('DocId')) { $__body['docId'] = ${DocId} }
            if ($PSBoundParameters.ContainsKey('Question')) { $__body['question'] = ${Question} }
            if ($PSBoundParameters.ContainsKey('QuestionVariations')) { $__body['questionVariations'] = ${QuestionVariations} }
            if ($PSBoundParameters.ContainsKey('BodyText')) { $__body['bodyText'] = ${BodyText} }
            if ($PSBoundParameters.ContainsKey('BoardId')) { $__body['boardId'] = ${BoardId} }
            if ($PSBoundParameters.ContainsKey('AudienceFilters')) { $__body['audienceFilters'] = ${AudienceFilters} }
            if ($PSBoundParameters.ContainsKey('AddedRoles')) { $__body['addedRoles'] = ${AddedRoles} }
            if ($PSBoundParameters.ContainsKey('RemovedRoles')) { $__body['removedRoles'] = ${RemovedRoles} }
            if ($PSBoundParameters.ContainsKey('Roles')) { $__body['roles'] = ${Roles} }
            if ($PSBoundParameters.ContainsKey('SourceDocumentSpec')) { $__body['sourceDocumentSpec'] = ${SourceDocumentSpec} }
            if ($PSBoundParameters.ContainsKey('SourceType')) { $__body['sourceType'] = ${SourceType} }
            if ($PSBoundParameters.ContainsKey('AddedCollections')) { $__body['addedCollections'] = ${AddedCollections} }
            if ($PSBoundParameters.ContainsKey('RemovedCollections')) { $__body['removedCollections'] = ${RemovedCollections} }
            if ($PSBoundParameters.ContainsKey('CombinedAnswerText')) { $__body['combinedAnswerText'] = ${CombinedAnswerText} }
        }

        $__invoke = @{
            Api        = 'client'
            Method     = 'POST'
            Path       = '/editanswer'
            PathParam  = $__pathParams
            Query      = $__query
            QueryMeta  = $__queryMeta
            Header     = $__headers
        }
        if ($null -ne $__body) { $__invoke['Body'] = $__body }
        if ($RetryUnsafe) { $__invoke['Idempotent'] = $true }
        if ($Raw) { $__invoke['Raw'] = $true }
        $__caller = 'Invoke-GleanRequest'
        if ($PSCmdlet.ShouldProcess('/editanswer', 'Set-GleanAnswer')) {
            & $__caller @__invoke
        }
    }
}
