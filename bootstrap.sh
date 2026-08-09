#!/usr/bin/env bash
# One-time setup for building/testing the Glean PowerShell module on a clean Linux box.
# Installs a local (no-sudo) PowerShell 7, the Pester + PSScriptAnalyzer modules, and the
# Python generator dependencies. Idempotent.
set -euo pipefail

PWSH_VERSION="${PWSH_VERSION:-7.4.6}"
PREFIX="${PREFIX:-$HOME/.local}"
BINDIR="$PREFIX/bin"
mkdir -p "$BINDIR"

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) pwsh_arch="x64" ;;
  aarch64|arm64) pwsh_arch="arm64" ;;
  *) echo "Unsupported arch: $arch" >&2; exit 1 ;;
esac

if ! command -v pwsh >/dev/null 2>&1 && [ ! -x "$BINDIR/pwsh" ]; then
  echo "==> Installing PowerShell $PWSH_VERSION ($pwsh_arch) into $PREFIX"
  dest="$PREFIX/powershell-$PWSH_VERSION"
  url="https://github.com/PowerShell/PowerShell/releases/download/v${PWSH_VERSION}/powershell-${PWSH_VERSION}-linux-${pwsh_arch}.tar.gz"
  mkdir -p "$dest"
  curl -fsSL "$url" -o /tmp/powershell.tar.gz
  tar -xzf /tmp/powershell.tar.gz -C "$dest"
  rm -f /tmp/powershell.tar.gz
  chmod +x "$dest/pwsh"
  ln -sf "$dest/pwsh" "$BINDIR/pwsh"
  echo "    pwsh -> $BINDIR/pwsh (ensure $BINDIR is on PATH)"
fi

PWSH="$(command -v pwsh || echo "$BINDIR/pwsh")"
echo "==> Using $($PWSH); $($PWSH --version)"

echo "==> Installing Pester and PSScriptAnalyzer (CurrentUser)"
"$PWSH" -NoProfile -Command '
  Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue
  if (-not (Get-Module Pester -ListAvailable | Where-Object Version -ge ([version]"5.5.0"))) {
    Install-Module Pester -MinimumVersion 5.5.0 -Scope CurrentUser -Force -SkipPublisherCheck
  }
  if (-not (Get-Module PSScriptAnalyzer -ListAvailable)) {
    Install-Module PSScriptAnalyzer -Scope CurrentUser -Force
  }
'

echo "==> Installing Python generator dependencies"
python3 -m pip install --user -r "$(dirname "$0")/generator/requirements.txt"

echo "==> Bootstrap complete. Run: pwsh ./build.ps1"
