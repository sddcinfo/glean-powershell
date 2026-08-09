# Browser single-sign-on cookie capture over the Chrome DevTools Protocol (CDP).
#
# Security model (see SECURITY.md): the CDP control channel is unauthenticated, so the default
# and preferred transport is the inherited stdio pipe (--remote-debugging-pipe), which opens no
# network port. The loopback-TCP transport is unauthenticated to any local process and is used
# only when the caller passes -AllowUnsafeDebugPort; it is refused in non-interactive/headless
# contexts and always uses a random ephemeral port bound to 127.0.0.1. The debug browser runs in
# an isolated profile and is terminated immediately after capture.
#
# Everything is parameter-driven: the web app URL, cookie domain, browser, and browser path are
# all supplied by the caller. No endpoints or domains are embedded here.

function Find-GleanBrowser {
    [CmdletBinding()]
    [OutputType([string])]
    param([string] $BrowserPath, [ValidateSet('Auto', 'Edge', 'Chrome')][string] $Browser = 'Auto')

    if ($BrowserPath) {
        if (Test-Path -LiteralPath $BrowserPath) { return $BrowserPath }
        throw "Browser not found at -BrowserPath '$BrowserPath'."
    }

    $candidates = [System.Collections.Generic.List[string]]::new()
    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        $pf = ${env:ProgramFiles}; $pfx86 = ${env:ProgramFiles(x86)}
        if ($Browser -in 'Auto', 'Edge') {
            $candidates.Add("$pf\Microsoft\Edge\Application\msedge.exe")
            $candidates.Add("$pfx86\Microsoft\Edge\Application\msedge.exe")
        }
        if ($Browser -in 'Auto', 'Chrome') {
            $candidates.Add("$pf\Google\Chrome\Application\chrome.exe")
            $candidates.Add("$pfx86\Google\Chrome\Application\chrome.exe")
        }
    }
    elseif ($IsMacOS) {
        if ($Browser -in 'Auto', 'Edge') { $candidates.Add('/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge') }
        if ($Browser -in 'Auto', 'Chrome') { $candidates.Add('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome') }
    }
    else {
        foreach ($n in 'microsoft-edge', 'microsoft-edge-stable', 'google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser') {
            $cmd = Get-Command $n -ErrorAction SilentlyContinue
            if ($cmd) { $candidates.Add($cmd.Source) }
        }
    }

    foreach ($c in $candidates) { if ($c -and (Test-Path -LiteralPath $c)) { return $c } }
    throw "No Edge or Chrome browser found. Pass -BrowserPath to specify one."
}

function Test-GleanInteractive {
    # False when running headless / under MCP / a redirected console (where launching a visible
    # browser for SSO makes no sense and the unsafe TCP transport must be refused).
    [CmdletBinding()]
    [OutputType([bool])]
    param()
    if ($env:GLEAN_NONINTERACTIVE -eq '1') { return $false }
    if ($env:GLEAN_AUTH_MODE) { return $false }   # set by the MCP host; always non-interactive
    try { if ([Console]::IsInputRedirected) { return $false } } catch { }
    return [Environment]::UserInteractive
}

function Get-GleanCookieDomainPattern {
    # Anchored regex matching exactly <host> or *.<host>, built from the supplied domain.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Domain)
    $bare = $Domain.TrimStart('.')
    return '(^|\.)' + [regex]::Escape($bare) + '$'
}

function Get-GleanFreeLoopbackPort {
    [CmdletBinding()]
    [OutputType([int])]
    param()
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
    try { $listener.Start(); return ([System.Net.IPEndPoint]$listener.LocalEndpoint).Port }
    finally { $listener.Stop() }
}

function Start-GleanBrowserDebug {
    # Launch the browser against the SSO URL in an isolated profile and return a transport handle.
    # Default transport is the stdio pipe; TCP requires -AllowUnsafeDebugPort and an interactive host.
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory)][string] $BrowserExe,
        [Parameter(Mandatory)][string] $Url,
        [switch] $AllowUnsafeDebugPort
    )

    $profileDir = Get-GleanConfigPath -ChildPath 'browser-profile'
    if (-not (Test-Path -LiteralPath $profileDir)) { New-Item -ItemType Directory -Force -Path $profileDir | Out-Null }
    Protect-GleanFile -Path $profileDir -Directory

    $common = @(
        "--user-data-dir=$profileDir"
        '--no-first-run'
        '--no-default-browser-check'
        '--new-window'
    )

    if (-not $AllowUnsafeDebugPort) {
        if ($IsWindows -or $env:OS -eq 'Windows_NT') {
            throw ('Secure pipe-transport cookie capture is not available on this Windows host. ' +
                'Re-run with -AllowUnsafeDebugPort to use a loopback debug port instead (any local ' +
                'process could read the captured session during the brief capture window).')
        }
        return Start-GleanPipeTransport -BrowserExe $BrowserExe -BrowserArgs ($common + $Url)
    }

    if (-not (Test-GleanInteractive)) {
        throw '-AllowUnsafeDebugPort cannot be used in a non-interactive/headless context (cookie exposure risk).'
    }
    Write-Warning ('Using an unauthenticated loopback debug port. Any local process can read the captured ' +
        'SSO session during the capture window. Prefer pipe transport on a POSIX host.')
    $port = Get-GleanFreeLoopbackPort
    $allArgs = @("--remote-debugging-port=$port", '--remote-debugging-address=127.0.0.1') + $common + $Url
    $proc = Start-Process -FilePath $BrowserExe -ArgumentList $allArgs -PassThru
    return @{ Kind = 'tcp'; Port = $port; Process = $proc }
}

function Start-GleanPipeTransport {
    # POSIX: wire FD 3/4 of the browser to FIFOs so CDP travels over a pipe with no open port.
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][string] $BrowserExe, [Parameter(Mandatory)][string[]] $BrowserArgs)

    $dir = Get-GleanConfigPath -ChildPath ("cdp-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Protect-GleanFile -Path $dir -Directory
    $toBrowser = Join-Path $dir 'in'    # browser reads CDP commands here (its FD 3)
    $fromBrowser = Join-Path $dir 'out' # browser writes CDP output here (its FD 4)
    & mkfifo -m 600 $toBrowser $fromBrowser
    if ($LASTEXITCODE -ne 0) { throw 'Failed to create CDP pipes (mkfifo).' }

    $quotedArgs = ($BrowserArgs | ForEach-Object { "'" + ($_ -replace "'", "'\''") + "'" }) -join ' '
    $sh = "exec '$BrowserExe' --remote-debugging-pipe $quotedArgs 3<'$toBrowser' 4>'$fromBrowser'"
    $proc = Start-Process -FilePath '/bin/sh' -ArgumentList @('-c', $sh) -PassThru

    # Open our ends. Writer (toBrowser) and reader (fromBrowser) block until the browser opens its ends.
    $writer = [System.IO.StreamWriter]::new([System.IO.File]::OpenWrite($toBrowser))
    $reader = [System.IO.StreamReader]::new([System.IO.File]::OpenRead($fromBrowser))
    return @{ Kind = 'pipe'; Process = $proc; Writer = $writer; Reader = $reader; Dir = $dir }
}

function Stop-GleanBrowserDebug {
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Transport)
    try { if ($Transport.Writer) { $Transport.Writer.Dispose() } } catch { }
    try { if ($Transport.Reader) { $Transport.Reader.Dispose() } } catch { }
    try { if ($Transport.Process -and -not $Transport.Process.HasExited) { $Transport.Process.Kill($true) } } catch { }
    try { if ($Transport.Dir -and (Test-Path -LiteralPath $Transport.Dir)) { Remove-Item -LiteralPath $Transport.Dir -Recurse -Force } } catch { }
}

function Invoke-GleanCdp {
    # Issue one CDP method over the active transport and return the parsed result object.
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)][hashtable] $Transport,
        [Parameter(Mandatory)][string] $Method,
        [int] $TimeoutSec = 20
    )
    $payload = @{ id = 1; method = $Method } | ConvertTo-Json -Compress

    if ($Transport.Kind -eq 'pipe') {
        $Transport.Writer.Write($payload + "`0")   # CDP pipe frames are NUL-delimited
        $Transport.Writer.Flush()
        $sb = [System.Text.StringBuilder]::new()
        $deadline = [datetime]::UtcNow.AddSeconds($TimeoutSec)
        while ([datetime]::UtcNow -lt $deadline) {
            $ch = $Transport.Reader.Read()
            if ($ch -lt 0) { Start-Sleep -Milliseconds 50; continue }
            if ($ch -eq 0) {
                $msg = $sb.ToString(); [void]$sb.Clear()
                $obj = $null; try { $obj = $msg | ConvertFrom-Json } catch { continue }
                if ($obj.PSObject.Properties.Name -contains 'id' -and $obj.id -eq 1) { return $obj }
                continue
            }
            [void]$sb.Append([char]$ch)
        }
        throw "CDP '$Method' timed out (pipe)."
    }

    return Invoke-GleanCdpTcp -Port $Transport.Port -Method $Method -Payload $payload -TimeoutSec $TimeoutSec
}

function Invoke-GleanCdpTcp {
    [CmdletBinding()]
    param([int] $Port, [string] $Method, [string] $Payload, [int] $TimeoutSec)

    $wsUrl = $null
    $deadline = [datetime]::UtcNow.AddSeconds($TimeoutSec)
    while ([datetime]::UtcNow -lt $deadline -and -not $wsUrl) {
        try {
            $targets = Invoke-RestMethod "http://127.0.0.1:$Port/json" -TimeoutSec 3
            $page = $targets | Where-Object { $_.type -eq 'page' -and $_.webSocketDebuggerUrl } | Select-Object -First 1
            if ($page) { $wsUrl = $page.webSocketDebuggerUrl }
        }
        catch { Start-Sleep -Milliseconds 400 }
    }
    if (-not $wsUrl) { throw "No CDP page target on loopback port $Port." }

    $cts = [System.Threading.CancellationTokenSource]::new()
    $ws = [System.Net.WebSockets.ClientWebSocket]::new()
    try {
        $ws.ConnectAsync([Uri]$wsUrl, $cts.Token).Wait()
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Payload)
        $ws.SendAsync([System.ArraySegment[byte]]::new($bytes), 'Text', $true, $cts.Token).Wait()
        $buf = [byte[]]::new(131072)
        $end = [datetime]::UtcNow.AddSeconds($TimeoutSec)
        while ([datetime]::UtcNow -lt $end) {
            $sb = [System.Text.StringBuilder]::new()
            do {
                $res = $ws.ReceiveAsync([System.ArraySegment[byte]]::new($buf), $cts.Token)
                $res.Wait()
                [void]$sb.Append([System.Text.Encoding]::UTF8.GetString($buf, 0, $res.Result.Count))
            } while (-not $res.Result.EndOfMessage)
            $obj = $null; try { $obj = $sb.ToString() | ConvertFrom-Json } catch { continue }
            if ($obj.PSObject.Properties.Name -contains 'id' -and $obj.id -eq 1) { return $obj }
        }
        throw "CDP '$Method' timed out (tcp)."
    }
    finally {
        try { [void]$ws.CloseAsync('NormalClosure', 'done', $cts.Token).Wait(2000) } catch { }
        $ws.Dispose()
    }
}

function Get-GleanBrowserCookies {
    # Capture cookies for the supplied domain via CDP, then return name/value/domain/path records.
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory)][hashtable] $Transport, [Parameter(Mandatory)][string] $Domain)

    $resp = Invoke-GleanCdp -Transport $Transport -Method 'Network.getAllCookies'
    if (-not ($resp.PSObject.Properties.Name -contains 'result') -or
        -not ($resp.result.PSObject.Properties.Name -contains 'cookies')) {
        throw 'CDP returned no cookies.'
    }
    $pattern = Get-GleanCookieDomainPattern -Domain $Domain
    return @($resp.result.cookies |
            Where-Object { $_.domain -match $pattern } |
            ForEach-Object { [pscustomobject]@{ name = $_.name; value = $_.value; domain = $_.domain; path = $_.path } })
}

function New-GleanWebSession {
    # Builds a WebRequestSession from captured cookie records.
    [CmdletBinding()]
    [OutputType([Microsoft.PowerShell.Commands.WebRequestSession])]
    param([Parameter(Mandatory)][object[]] $Cookies)
    $session = [Microsoft.PowerShell.Commands.WebRequestSession]::new()
    foreach ($c in $Cookies) {
        $path = if ($c.path) { $c.path } else { '/' }
        $cookieHost = ([string]$c.domain).TrimStart('.')
        $cookie = [System.Net.Cookie]::new($c.name, $c.value, $path, $cookieHost)
        try { $session.Cookies.Add([Uri]"https://$cookieHost", $cookie) } catch { }
    }
    return $session
}

function Wait-GleanCookieCapture {
    # Poll for cookies on the configured domain (the user completes SSO during this window), then
    # return the captured records. Returns $null if none appear before the timeout.
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory)][hashtable] $Transport, [Parameter(Mandatory)][string] $Domain, [int] $TimeoutSec = 300)
    $deadline = [datetime]::UtcNow.AddSeconds($TimeoutSec)
    while ([datetime]::UtcNow -lt $deadline) {
        $cookies = $null
        try { $cookies = Get-GleanBrowserCookies -Transport $Transport -Domain $Domain } catch { }
        if ($cookies -and @($cookies).Count -gt 0) { return $cookies }
        Start-Sleep -Seconds 2
    }
    return $null
}

function Save-GleanCookieState {
    # Persist non-secret cookie-mode config (plain JSON) and the cookies (encrypted secret).
    # Justification: the captured cookie set is serialized to JSON then wrapped in a SecureString
    # before encryption at rest; -AsPlainText is the conversion for that in-memory JSON.
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingConvertToSecureStringWithPlainText', '',
        Justification = 'Wraps the captured cookie JSON in a SecureString for encrypted storage.')]
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Config, [Parameter(Mandatory)][object[]] $Cookies)
    $configPath = Get-GleanConfigPath -ChildPath 'cookie-config.json'
    $Config | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $configPath -Encoding UTF8
    Protect-GleanFile -Path $configPath
    $json = $Cookies | ConvertTo-Json -Depth 6 -Compress
    Save-GleanSecret -Name 'cookies' -Secret (ConvertTo-SecureString $json -AsPlainText -Force) | Out-Null
}

function Read-GleanCookieState {
    # Loads stored cookie-mode config + cookies, or $null when absent.
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()
    $configPath = Get-GleanConfigPath -ChildPath 'cookie-config.json'
    if (-not (Test-Path -LiteralPath $configPath)) { return $null }
    $secure = Read-GleanSecret -Name 'cookies'
    if (-not $secure) { return $null }
    $json = [System.Net.NetworkCredential]::new('', $secure).Password
    $config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
    return @{ Config = $config; Cookies = @($json | ConvertFrom-Json) }
}
