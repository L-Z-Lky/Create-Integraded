# Poll the latest GitHub Actions runs and pull the downloaded dependencies back.
param(
    [string]$Repo = "L-Z-Lky/Create-Integraded",
    [string]$Artifact = "gradle-dependencies",
    [int]$WaitMinutes = 40
)

$ErrorActionPreference = "Continue"
$work = Join-Path $env:TEMP "neoforge-artifacts"
New-Item -ItemType Directory -Force -Path $work | Out-Null

$cred = "protocol=https`nhost=github.com`n`n" | git credential fill 2>$null
$tok = ($cred | Select-String "^password=").ToString() -replace "^password=",""
$h = @{ Authorization = "Bearer $tok"; Accept = "application/vnd.github+json"; "User-Agent" = "dsh" }

Write-Host "=== waiting for runs ==="
$target = $null
for ($i=1; $i -le ($WaitMinutes*3); $i++) {
    $runs = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/actions/runs?per_page=15" -Headers $h -TimeoutSec 30
    $target = $runs.workflow_runs | Where-Object { $_.name -eq "Download Dependencies" -and $_.status -ne "completed" } | Select-Object -First 1
    $doneRuns = $runs.workflow_runs | Where-Object { $_.name -eq "Download Dependencies" -and $_.status -eq "completed" } | Select-Object -First 1
    if ($target) {
        Write-Host ("  [{0}] running: id={1} sha={2}" -f (Get-Date -Format "HH:mm:ss"), $target.id, $target.head_sha.Substring(0,7))
    } elseif ($doneRuns) {
        Write-Host ("  [{0}] completed: id={1} conclusion={2}" -f (Get-Date -Format "HH:mm:ss"), $doneRuns.id, $doneRuns.conclusion)
        $target = $doneRuns
        break
    }
    Start-Sleep -Seconds 20
}
if (-not $target) { Write-Host "no run found"; exit 1 }
Write-Host ("run " + $target.id + " -> " + $target.status + "/" + $target.conclusion)

if ($target.status -ne "completed") {
    Write-Host "still running; polling again"
    for ($i=1; $i -le 90; $i++) {
        $r = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/actions/runs/$($target.id)" -Headers $h -TimeoutSec 30
        Write-Host ("  [{0}] status={1}" -f (Get-Date -Format "HH:mm:ss"), $r.status)
        if ($r.status -eq "completed") { $target = $r; break }
        Start-Sleep -Seconds 20
    }
}

Write-Host ""
Write-Host "=== steps ==="
$jobs = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/actions/runs/$($target.id)/jobs" -Headers $h -TimeoutSec 30
foreach ($j in $jobs.jobs) {
    Write-Host ("  job: " + $j.name + "  " + $j.conclusion)
    foreach ($s in $j.steps) { Write-Host ("      [" + $s.conclusion + "] " + $s.name) }
}

Write-Host ""
Write-Host "=== artifacts ==="
$arts = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/actions/runs/$($target.id)/artifacts" -Headers $h -TimeoutSec 30
foreach ($a in $arts.artifacts) { Write-Host ("  " + $a.name + "  " + [math]::Round($a.size_in_bytes/1MB,1) + " MB") }

$proj = "D:\minecraft\Deving\Create Integraded Su Generator"
foreach ($a in $arts.artifacts) {
    Write-Host ""
    Write-Host ("=== downloading " + $a.name + " ===")
    $zip = Join-Path $work "$($a.name).zip"
    Invoke-WebRequest -Uri "https://api.github.com/repos/$Repo/actions/artifacts/$($a.id)/zip" -Headers $h -OutFile $zip -UseBasicParsing -TimeoutSec 3600
    Write-Host ("  " + (Get-Item $zip).Length + " bytes")
    $ext = Join-Path $work $a.name
    Remove-Item $ext -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive -Path $zip -DestinationPath $ext -Force
    Write-Host ("  extracted files: " + (Get-ChildItem $ext -Recurse -File).Count)
    $dest = Join-Path $proj "dependencies"
    Copy-Item (Join-Path $ext "*") $dest -Recurse -Force
    Write-Host ("  merged into " + $dest)
}

Write-Host ""
Write-Host "=== neoforged files now in dependencies/ ==="
Get-ChildItem (Join-Path $proj "dependencies") -Recurse -File -Filter "*neoforged*" -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ("  " + $_.FullName.Replace((Join-Path $proj "dependencies") + "\","")) }
Get-ChildItem (Join-Path $proj "dependencies\net") -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ("  " + $_.FullName.Replace((Join-Path $proj "dependencies") + "\","")) }
