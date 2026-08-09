<#
.SYNOPSIS
Ask Glean Assistant a question and get the answer text back.
.DESCRIPTION
The friendly way to chat. Takes a plain message, builds the request shape internally, works the
same whether you connected with a token or with browser SSO, and returns the answer as text. Use
New-GleanChat (token mode) if you need full control over the request body.
.PARAMETER Message
The question or instruction for Glean Assistant.
.PARAMETER ChatId
Continue an existing chat session by id. Omit to start a new one.
.PARAMETER Raw
Return the full response object instead of just the answer text.
.EXAMPLE
Invoke-GleanChat 'Summarize the Q3 roadmap'
.EXAMPLE
$answer = Invoke-GleanChat -Message 'What changed in the onboarding policy?'
#>
function Invoke-GleanChat {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [string] $Message,

        [Parameter()]
        [string] $ChatId,

        [Parameter()]
        [switch] $Raw
    )
    process {
        $body = @{ messages = @(@{ author = 'USER'; fragments = @(@{ text = $Message }) }) }
        if ($ChatId) { $body['chatId'] = $ChatId }

        $conn = Get-GleanConnectionOrThrow
        $resp = if ($conn.AuthMode -eq 'Cookie') {
            Invoke-GleanWebRequest -Endpoint 'chat' -Body $body
        }
        else {
            New-GleanChat -Body $body
        }

        if ($Raw) { return $resp }
        $text = (@($resp.messages) | ForEach-Object { @($_.fragments) | ForEach-Object { $_.text } }) -join ''
        if ($text) { return $text }
        return $resp
    }
}
