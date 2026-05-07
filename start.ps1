# Start ViDi backend (8042) + client UI (8080) as detached background processes.
# Run from PowerShell:  .\start.ps1
# Logs:  server.log / server.err.log / client.log / client.err.log
# Stop:  .\stop.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition

$env:VIDI_CLIENT_VIDI_SERVER_HOST = "127.0.0.1"
$env:VIDI_CLIENT_VIDI_SERVER_PORT = "8042"
$env:VIDI_CLIENT_UPLOAD_SHARE_PATH = Join-Path $root "uploads"
New-Item -ItemType Directory -Force -Path $env:VIDI_CLIENT_UPLOAD_SHARE_PATH | Out-Null

# Don't double-start
if (Test-Path "$root\.pids.txt") {
    $existing = Get-Content "$root\.pids.txt"
    Write-Host "Found existing PID file: $existing"
    Write-Host "Run .\stop.ps1 first, or delete .pids.txt if processes are already dead."
    exit 1
}

$backend = Start-Process -FilePath "python" `
    -ArgumentList "run.py" `
    -WorkingDirectory (Join-Path $root "VidiImportAnnotation") `
    -WindowStyle Hidden `
    -RedirectStandardOutput "$root\server.log" `
    -RedirectStandardError  "$root\server.err.log" `
    -PassThru

$client = Start-Process -FilePath "python" `
    -ArgumentList "run_client.py" `
    -WorkingDirectory $root `
    -WindowStyle Hidden `
    -RedirectStandardOutput "$root\client.log" `
    -RedirectStandardError  "$root\client.err.log" `
    -PassThru

"BACKEND_PID=$($backend.Id)`nCLIENT_PID=$($client.Id)" | Out-File -Encoding ascii "$root\.pids.txt"

Write-Host "Backend PID: $($backend.Id)  ->  http://127.0.0.1:8042"
Write-Host "Client  PID: $($client.Id)  ->  http://127.0.0.1:8080"
Write-Host "Logs in $root"
