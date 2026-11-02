# start-ngrok.ps1
# Starts NihonCloud in IIS Express (if it isn't already running) and opens an
# ngrok tunnel to it. The public URL is printed, copied to the clipboard and
# opened in the browser.
#
# Run:  right-click > Run with PowerShell, double-click start-ngrok.bat,
#       or:  powershell -ExecutionPolicy Bypass -File .\start-ngrok.ps1

$ErrorActionPreference = 'Stop'

$port       = 44302                      # IIS Express HTTPS port (NihonCloud.csproj)
$siteName   = 'NihonCloud'
$root       = $PSScriptRoot
$iisConfig  = Join-Path $root '.vs\NihonCloud.slnx\config\applicationhost.config'
$iisExpress = Join-Path $env:ProgramFiles 'IIS Express\iisexpress.exe'

function Test-Port($p) {
    [bool](Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue)
}

# 1. Make sure ngrok is installed
if (-not (Get-Command ngrok -ErrorAction SilentlyContinue)) {
    Write-Host 'ngrok was not found. Install it from https://ngrok.com/download' -ForegroundColor Red
    Read-Host 'Press Enter to exit'; exit 1
}

# 2. Start the site in IIS Express unless something is already on the port
#    (e.g. you already pressed F5 in Visual Studio)
if (Test-Port $port) {
    Write-Host "Site already running on https://localhost:$port" -ForegroundColor Green
} else {
    if (-not (Test-Path $iisExpress)) { throw "IIS Express not found at $iisExpress" }
    if (-not (Test-Path $iisConfig))  { throw "Open the solution in Visual Studio once so it creates $iisConfig" }

    Write-Host "Starting IIS Express ($siteName)..." -ForegroundColor Cyan
    Start-Process $iisExpress -ArgumentList "/config:`"$iisConfig`"", "/site:$siteName"

    $deadline = (Get-Date).AddSeconds(30)
    while (-not (Test-Port $port)) {
        if ((Get-Date) -gt $deadline) { throw "IIS Express didn't start listening on port $port" }
        Start-Sleep -Milliseconds 500
    }
    Write-Host "Site running on https://localhost:$port" -ForegroundColor Green
}

# 3. Start ngrok in its own window. --host-header is required: IIS Express
#    answers "Bad Request - Invalid Hostname" to any Host other than localhost.
Get-Process ngrok -ErrorAction SilentlyContinue | Stop-Process -Force   # free-plan: one tunnel at a time
Write-Host 'Starting ngrok...' -ForegroundColor Cyan
Start-Process ngrok -ArgumentList 'http', "https://localhost:$port", "--host-header=localhost:$port"

# 4. Ask ngrok's local API for the public URL
$url = $null
$deadline = (Get-Date).AddSeconds(20)
while (-not $url -and (Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 500
    try {
        $url = (Invoke-RestMethod 'http://127.0.0.1:4040/api/tunnels').tunnels |
               Where-Object { $_.public_url -like 'https://*' } |
               Select-Object -First 1 -ExpandProperty public_url
    } catch { }
}

if (-not $url) {
    Write-Host 'Could not read the tunnel URL. Check the ngrok window for errors (e.g. missing authtoken:' -ForegroundColor Red
    Write-Host '  ngrok config add-authtoken <your-token>)' -ForegroundColor Red
    Read-Host 'Press Enter to exit'; exit 1
}

Set-Clipboard $url
Write-Host ''
Write-Host "Public URL: $url  (copied to clipboard)" -ForegroundColor Green
Write-Host 'Traffic inspector: http://127.0.0.1:4040'
Write-Host 'Close the ngrok window to stop the tunnel.'
Start-Process $url
