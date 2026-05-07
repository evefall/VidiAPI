# Stop ViDi backend + client started by start.ps1.

$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
$pidfile = "$root\.pids.txt"

if (-not (Test-Path $pidfile)) {
    Write-Host "No .pids.txt found. Nothing to stop (or already stopped)."
    exit 0
}

$ids = (Get-Content $pidfile | Select-String -Pattern '=(\d+)' -AllMatches).Matches | ForEach-Object { [int]$_.Groups[1].Value }
foreach ($pidValue in $ids) {
    try {
        Stop-Process -Id $pidValue -Force -ErrorAction Stop
        Write-Host "Stopped PID $pidValue"
    } catch {
        Write-Host "PID $pidValue not running (already stopped)"
    }
}
Remove-Item $pidfile
