<#
.SYNOPSIS
Download a chat file
.DESCRIPTION
Download the raw content of a file generated or uploaded during a chat session (for example, an image produced by the assistant). Returns the file bytes with a Content-Type header matching the file's MIME type.
.PARAMETER FileId
Identifier of the chat file to download. (maps to path 'fileId') Required.
.PARAMETER Preview
When true and the file is a PDF, the response is served inline (Content-Disposition: inline) instead of as an attachment. (maps to query 'preview')
.PARAMETER Raw
Return the raw, undeserialized HTTP response instead of the parsed object.
.LINK
https://developers.glean.com/api/client-api/getChatFile
.EXAMPLE
Get-GleanChatFile -FileId <FileId>
#>
function Get-GleanChatFile {
    [CmdletBinding(DefaultParameterSetName = '__AllParameterSets')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true, HelpMessage = 'Identifier of the chat file to download.')]
        [string]
        ${FileId},

        [Parameter(HelpMessage = 'When true and the file is a PDF, the response is served inline (Content-Disposition: inline) instead of as an attachment.')]
        [bool]
        ${Preview},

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
        if ($PSBoundParameters.ContainsKey('Preview')) {
            $__query['preview'] = ${Preview}
            $__queryMeta['preview'] = @{ style = $null; explode = $null }
        }
        $__pathParams['fileId'] = ${FileId}
        $__body = $null

        $__invoke = @{
            Api        = 'client'
            Method     = 'GET'
            Path       = '/chat-files/{fileId}'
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
