<#
.SYNOPSIS
    Run an external command with a watchdog that kills it if it hangs.

.DESCRIPTION
    PowerShell can get stuck on network I/O, dead pipes or child processes that
    never exit. This wrapper starts the target process, waits with a hard
    timeout, and terminates it (plus its process tree) when the deadline is
    hit, so the calling session never blocks forever.

.EXAMPLE
    .\run-safe.ps1 -FilePath ".\gradlew.bat" -Arguments @("build") -TimeoutSec 900
#>
param(
    [string]$FilePath = "",
    [string]$Arguments = "",
    [string]$Command = "",
    [int]$TimeoutSec = 300,
    [int]$PollSec = 5,
    [string]$WorkDir = "",
    [switch]$Quiet
)

$ErrorActionPreference = "Continue"
if ($WorkDir) { Set-Location $WorkDir }

if ($Command) {
    # Run the given PowerShell command line under the watchdog
    $FilePath = (Get-Process -Id $PID).Path
    $Arguments = "-NoProfile -ExecutionPolicy Bypass -Command `"$Command`""
} elseif (-not $FilePath) {
    Write-Host "[watchdog] nothing to run"
    exit 2
}

$outFile = [System.IO.Path]::GetTempFileName()
$errFile = [System.IO.Path]::GetTempFileName()
$start = Get-Date

Write-Host ("[watchdog] start: {0} {1}" -f $FilePath, $Arguments)
Write-Host ("[watchdog] timeout: {0}s" -f $TimeoutSec)

$p = Start-Process -FilePath $FilePath -ArgumentList $Arguments -NoNewWindow -PassThru `
        -RedirectStandardOutput $outFile -RedirectStandardError $errFile

$exited = $p.WaitForExit($TimeoutSec * 1000)
$elapsed = [int]((Get-Date) - $start).TotalSeconds

if (-not $exited) {
    Write-Host ("[watchdog] TIMEOUT after {0}s - killing PID {1}" -f $elapsed, $p.Id)
    try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {}
    # also kill anything spawned under the same job
    try {
        Get-CimInstance Win32_Process -Filter ("ParentProcessId=" + $p.Id) -ErrorAction SilentlyContinue |
            ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    } catch {}
    Start-Sleep -Seconds 1
}

if (-not $Quiet) {
    Write-Host "----- stdout -----"
    Get-Content $outFile -ErrorAction SilentlyContinue | ForEach-Object { Write-Host $_ }
    Write-Host "----- stderr -----"
    Get-Content $errFile -ErrorAction SilentlyContinue | ForEach-Object { Write-Host $_ }
}

$code = if ($exited) { $p.ExitCode } else { 124 }
Write-Host ("[watchdog] done in {0}s, exit={1}" -f $elapsed, $code)
Remove-Item $outFile, $errFile -Force -ErrorAction SilentlyContinue
exit $code
