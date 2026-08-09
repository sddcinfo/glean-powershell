# Cross-platform secret-at-rest for connection state (tokens, captured cookies).
#
# Storage backends, in preference order:
#   1. Microsoft.PowerShell.SecretManagement, but only when a usable, unlocked default vault exists.
#   2. Windows: DPAPI (ConvertFrom-SecureString, current user + machine scope).
#   3. Unix: AES via ConvertFrom-SecureString -Key, with a per-user 256-bit key file.
#
# All files live under a per-user config directory, never the module or repo. Directories and
# secret files are created with least privilege, and reads reject group/world-readable secrets.

function Get-GleanConfigPath {
    # Returns the per-user config directory, creating it with restrictive permissions.
    [CmdletBinding()]
    [OutputType([string])]
    param([string] $ChildPath)

    $base = if ($env:GLEAN_CONFIG_DIR) {
        $env:GLEAN_CONFIG_DIR
    }
    elseif ($IsWindows -or $env:OS -eq 'Windows_NT') {
        Join-Path $env:APPDATA 'glean'
    }
    elseif ($env:XDG_CONFIG_HOME) {
        Join-Path $env:XDG_CONFIG_HOME 'glean'
    }
    else {
        Join-Path $HOME '.config/glean'
    }

    if (-not (Test-Path -LiteralPath $base)) {
        New-Item -ItemType Directory -Force -Path $base | Out-Null
    }
    Protect-GleanFile -Path $base -Directory

    if ($ChildPath) { return (Join-Path $base $ChildPath) }
    return $base
}

function Protect-GleanFile {
    # Restrict a file or directory to the current user (chmod 600/700 on Unix; owner-only ACL on Windows).
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string] $Path,
        [switch] $Directory
    )
    if (-not (Test-Path -LiteralPath $Path)) { return }

    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        try {
            $acl = Get-Acl -LiteralPath $Path
            $acl.SetAccessRuleProtection($true, $false)   # disable inheritance, drop inherited rules
            foreach ($rule in @($acl.Access)) { [void]$acl.RemoveAccessRule($rule) }
            $me = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
            $rights = if ($Directory) { 'FullControl' } else { 'Read,Write' }
            $inherit = if ($Directory) { 'ContainerInherit,ObjectInherit' } else { 'None' }
            $acl.AddAccessRule([System.Security.AccessControl.FileSystemAccessRule]::new(
                    $me, $rights, $inherit, 'None', 'Allow'))
            Set-Acl -LiteralPath $Path -AclObject $acl
        }
        catch { Write-Verbose "Glean: could not tighten ACL on $Path : $($_.Exception.Message)" }
    }
    else {
        $mode = if ($Directory) { '700' } else { '600' }
        & chmod $mode $Path 2>$null
    }
}

function Assert-GleanFilePrivate {
    # On Unix, refuse to read a secret file that is group- or world-accessible.
    [CmdletBinding()]
    param([Parameter(Mandatory)][string] $Path, [switch] $Repair)
    if ($IsWindows -or $env:OS -eq 'Windows_NT') { return }

    $perm = (& stat -c '%a' $Path 2>$null)
    if (-not $perm) { return }
    $groupOther = [int]($perm.Substring($perm.Length - 2))
    if ($groupOther -ne 0) {
        if ($Repair) {
            Protect-GleanFile -Path $Path
            Write-Warning "Glean: repaired permissions on $Path (was $perm)."
        }
        else {
            throw "Glean: refusing to read $Path; it is group/world-accessible (mode $perm). Run with -Repair or fix to 600."
        }
    }
}

function Get-GleanVault {
    # The usable default SecretManagement vault name, or $null when none is registered/unlocked.
    [CmdletBinding()]
    [OutputType([string])]
    param()
    if ($env:GLEAN_NO_SECRETMANAGEMENT -eq '1') { return $null }
    if (-not (Get-Module -ListAvailable -Name Microsoft.PowerShell.SecretManagement)) { return $null }
    try {
        Import-Module Microsoft.PowerShell.SecretManagement -ErrorAction Stop
        $default = Get-SecretVault -ErrorAction Stop | Where-Object IsDefault | Select-Object -First 1
        if (-not $default) { return $null }
        # Probe: a usable vault answers Get-SecretInfo without prompting.
        Get-SecretInfo -Vault $default.Name -ErrorAction Stop | Out-Null
        return $default.Name
    }
    catch {
        Write-Warning "Glean: SecretManagement present but no usable unlocked vault; using file store. ($($_.Exception.Message))"
        return $null
    }
}

function Get-GleanKeyBytes {
    # 256-bit key for Unix AES storage, persisted once under the config dir with 600 perms.
    [CmdletBinding()]
    [OutputType([byte[]])]
    param()
    $keyPath = Get-GleanConfigPath -ChildPath 'store.key'
    if (Test-Path -LiteralPath $keyPath) {
        Assert-GleanFilePrivate -Path $keyPath -Repair
        return [Convert]::FromBase64String((Get-Content -LiteralPath $keyPath -Raw).Trim())
    }
    $bytes = [byte[]]::new(32)
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    Set-Content -LiteralPath $keyPath -Value ([Convert]::ToBase64String($bytes)) -NoNewline
    Protect-GleanFile -Path $keyPath
    return $bytes
}

function Save-GleanSecret {
    # Persist a SecureString under $Name. Returns the backend used.
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][securestring] $Secret
    )
    $vault = Get-GleanVault
    if ($vault) {
        Set-Secret -Name "glean.$Name" -SecureStringSecret $Secret -Vault $vault
        return 'SecretManagement'
    }

    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        $blob = ConvertFrom-SecureString -SecureString $Secret
        $backend = 'DPAPI'
    }
    else {
        $blob = ConvertFrom-SecureString -SecureString $Secret -Key (Get-GleanKeyBytes)
        $backend = 'AES'
    }
    $path = Get-GleanConfigPath -ChildPath "$Name.secret"
    Set-Content -LiteralPath $path -Value $blob -NoNewline
    Protect-GleanFile -Path $path
    return $backend
}

function Read-GleanSecret {
    # Retrieve a SecureString stored under $Name, or $null when absent.
    # Justification: when a SecretManagement vault returns a plain string secret, it is promoted
    # back to a SecureString; -AsPlainText is the supported conversion for that path.
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingConvertToSecureStringWithPlainText', '',
        Justification = 'Promotes a string secret returned by a SecretManagement vault into a SecureString.')]
    [CmdletBinding()]
    [OutputType([securestring])]
    param([Parameter(Mandatory)][string] $Name)

    $vault = Get-GleanVault
    if ($vault) {
        $s = Get-Secret -Name "glean.$Name" -Vault $vault -ErrorAction SilentlyContinue
        if ($s -is [securestring]) { return $s }
        if ($s) { return (ConvertTo-SecureString ([string]$s) -AsPlainText -Force) }
        return $null
    }

    $path = Get-GleanConfigPath -ChildPath "$Name.secret"
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    Assert-GleanFilePrivate -Path $path -Repair
    $blob = (Get-Content -LiteralPath $path -Raw).Trim()
    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        return ConvertTo-SecureString -String $blob
    }
    return ConvertTo-SecureString -String $blob -Key (Get-GleanKeyBytes)
}

function Remove-GleanSecret {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string] $Name)
    $vault = Get-GleanVault
    if ($vault) { Remove-Secret -Name "glean.$Name" -Vault $vault -ErrorAction SilentlyContinue; return }
    $path = Get-GleanConfigPath -ChildPath "$Name.secret"
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
}
