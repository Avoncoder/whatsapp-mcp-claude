# Kondaas - WhatsApp bridge setup for Claude (run once)
# Right-click > Run with PowerShell
$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
function Step($m){ Write-Host "`n=== $m ===" -ForegroundColor Cyan }
function RefreshPath { $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User") }

Step "1/5 Installing Go and uv (winget)"
foreach ($id in @("GoLang.Go","astral-sh.uv")) {
  winget install --id $id -e --accept-source-agreements --accept-package-agreements --silent
}
RefreshPath
foreach ($t in @("go","uv")) { if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { Write-Host "$t not found on PATH. Close this window, open a new PowerShell and double-click SETUP.bat again." -ForegroundColor Yellow; Read-Host "Press Enter to exit"; exit 1 } }

Step "2/5 Building the WhatsApp bridge (latest whatsmeow)"
Set-Location "$Root\whatsapp-bridge"
$env:CGO_ENABLED = "0"
go get go.mau.fi/whatsmeow@latest modernc.org/sqlite@latest
go mod tidy
go build -o whatsapp-bridge.exe .
if (-not (Test-Path ".\whatsapp-bridge.exe")) { Write-Host "Build failed - copy the red error text above and send it to Claude." -ForegroundColor Red; Read-Host "Press Enter to exit"; exit 1 }

Step "3/5 Preparing the Python MCP server"
Set-Location "$Root\whatsapp-mcp-server"
uv sync

Step "4/5 Adding WhatsApp to the Claude desktop app"
$uv = (Get-Command uv).Source
$server = [ordered]@{ command = $uv; args = @("--directory", "$Root\whatsapp-mcp-server", "run", "main.py") }
$snippet = @{ mcpServers = @{ whatsapp = $server } } | ConvertTo-Json -Depth 6
$utf8 = New-Object System.Text.UTF8Encoding $false
[IO.File]::WriteAllText("$Root\claude-config-snippet.json", $snippet, $utf8)

function Add-WhatsAppServer($cfg) {
  New-Item -ItemType Directory -Force -Path (Split-Path $cfg -Parent) | Out-Null
  if (Test-Path $cfg) {
    Copy-Item $cfg "$cfg.backup-$(Get-Date -Format yyyyMMddHHmmss)"
    $json = Get-Content $cfg -Raw | ConvertFrom-Json
  } else { $json = [pscustomobject]@{} }
  if (-not $json.PSObject.Properties["mcpServers"]) { $json | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) }
  $json.mcpServers | Add-Member -NotePropertyName whatsapp -NotePropertyValue ([pscustomobject]$server) -Force
  [IO.File]::WriteAllText($cfg, ($json | ConvertTo-Json -Depth 10), $utf8)
  Write-Host "Claude config updated: $cfg (backup saved next to it)"
}

# Most Claude Desktop installs keep their config here.
$standardCfg = Join-Path $env:APPDATA "Claude\claude_desktop_config.json"
Add-WhatsAppServer $standardCfg

# Some Claude Desktop builds instead keep a separate config under a
# per-install folder here. Patch every one found too, so this works
# either way without anyone having to hand-edit a config file.
$altConfigs = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA "Claude-Data") -Filter "claude_desktop_config.json" -Recurse -ErrorAction SilentlyContinue
foreach ($altCfg in $altConfigs) { Add-WhatsAppServer $altCfg.FullName }

if (-not $altConfigs) {
  Write-Host "Note: if WhatsApp still doesn't show up in Claude after you restart it, open Claude > Settings > Desktop app > Extensions > 'Edit config' to see which file it actually reads, and compare it to the path(s) above. If it's a different file, paste the contents of claude-config-snippet.json (next to this script) into it." -ForegroundColor Yellow
}

Step "5/5 Setting the bridge to start automatically at login"
$startupDir = [Environment]::GetFolderPath("Startup")
$shortcutPath = Join-Path $startupDir "WhatsApp Bridge.lnk"
$wsh = New-Object -ComObject WScript.Shell
$shortcut = $wsh.CreateShortcut($shortcutPath)
$shortcut.TargetPath = "$Root\run-bridge-hidden.vbs"
$shortcut.WorkingDirectory = $Root
$shortcut.WindowStyle = 7
$shortcut.Save()
Write-Host "From your next login onward, the bridge will start automatically in the background - no need to double-click anything."

Write-Host "`nDONE. Next: double-click start-bridge.bat ONE TIME, scan the QR code with WhatsApp, then close that window and fully quit and reopen the Claude app." -ForegroundColor Green
Write-Host "After that first scan, you can just restart your PC (or log off/on) and the bridge will keep running in the background on its own - you never need to open start-bridge.bat again unless you unlink your phone." -ForegroundColor Green
Read-Host "Press Enter to close"
