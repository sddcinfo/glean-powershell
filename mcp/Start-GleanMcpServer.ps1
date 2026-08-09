#!/usr/bin/env pwsh
# Entry point for the Glean PowerShell MCP server. Register this with Claude Code:
#
#   claude mcp add glean -- pwsh -NoProfile -File /path/to/mcp/Start-GleanMcpServer.ps1
#
# with env GLEAN_INSTANCE (or GLEAN_BASE_URL) and GLEAN_API_TOKEN set. Set
# GLEAN_MCP_ALLOW_INVOKE=1 to expose the generic glean_invoke tool (full 112-op surface).
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'

# stdout must carry only JSON-RPC; import with non-output streams redirected to stderr.
Import-Module (Join-Path $PSScriptRoot '..' 'Glean' 'Glean.psd1') -Force 3>$null 4>$null 5>$null 6>$null
Import-Module (Join-Path $PSScriptRoot 'GleanMcp.psm1') -Force 3>$null 4>$null 5>$null 6>$null

Start-GleanMcpServer
