# Security model

This module handles API tokens and, in cookie mode, captured single-sign-on session cookies.
This document describes how that material is obtained, stored, and protected, and the tradeoffs
of each option.

## Auth modes

- **Token mode.** A bearer API token is supplied by the caller (parameter or the GLEAN_API_TOKEN
  environment variable) and held only as a SecureString in memory for the session, or in the
  secret store if persisted. No browser is involved.

- **Cookie mode.** When the endpoint is protected by an identity provider that does not issue API
  tokens, the module captures the browser session after you sign in. This is automation of your
  own authenticated session. Use it only against systems you are authorized to access.

## Browser capture and the DevTools channel

Cookie capture drives a browser through the Chrome DevTools Protocol (CDP). The CDP control
channel is unauthenticated: anything that can reach it can read cookies and drive the browser.
The module treats it as a trust boundary.

- **Pipe transport is the default and is preferred.** With `--remote-debugging-pipe` the browser
  speaks CDP over an inherited stdio pipe. No network port is opened, so no other local process
  can reach the channel.
- **The loopback TCP transport is opt-in only.** It is used only when you pass
  `-AllowUnsafeDebugPort`. It binds a random ephemeral port to 127.0.0.1, but any local process
  that finds that port during the capture window can read the session cookies. The module prints
  a warning and refuses this transport in non-interactive or headless contexts.
- The capture browser runs in an **isolated profile** under the config directory, not your main
  browser profile, and is **terminated immediately after capture**.

If the secure pipe transport is not available on a given host and you choose the TCP transport,
understand that local processes could read the captured session during the brief capture window.

## Secrets at rest

Captured cookies and any persisted token are stored under a per-user config directory
(`GLEAN_CONFIG_DIR`, otherwise the platform user config path), never in the repository or module
directory.

- **Windows:** DPAPI (current user and machine scope).
- **Linux and macOS:** AES, with a 256-bit key file held in the config directory. This is bound to
  that key file, not an operating-system keychain.
- **SecretManagement:** used only when `Microsoft.PowerShell.SecretManagement` is installed and a
  default vault is registered and unlocked. A locked or interactive vault is skipped (with a
  warning) so headless startup is not blocked, and the file store is used instead.

Secret files are created with owner-only permissions (mode 600 on Unix, owner-only ACL on
Windows). Reads reject a secret file that has become group- or world-readable, and can repair it.
Secret values are never written to verbose output, logs, or `Get-GleanConnection`, which returns a
redacted view.

## Session lifecycle

Cookie sessions expire. `Test-GleanConnection` probes the session, and `Update-GleanAuth` re-runs
the browser sign-in to refresh it. The MCP server validates the stored session at startup in
cookie mode and exits with a clear re-sync instruction rather than serving broken tools. A 401 or
403 at runtime surfaces the same guidance.

## Distribution integrity

Packages are distributed with a `SHA256SUMS` file. The recommended install flow is to download
the package and its checksum, verify, then run `install.ps1`, which itself verifies the package
SHA256 before copying any files and refuses on a mismatch. The convenience remote one-liner is a
lower-assurance path; prefer download-then-verify.
