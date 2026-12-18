# Build a local Maven repository from dependencies/ and fetch what is reachable.
# Layout: <group as path>/<artifact>/<version>/<file>

$ErrorActionPreference = "Stop"

$proj = "D:\minecraft\Deving\Create Integraded Su Generator"
$deps = Join-Path $proj "dependencies"
$repo = Join-Path $proj "local-maven-repo"

New-Item -ItemType Directory -Force -Path $repo | Out-Null

function Put-Repo {
    param([string]$Source, [string]$GroupPath, [string]$Artifact, [string]$Version, [string]$FileName)
    if (-not (Test-Path $Source)) { Write-Host ("  [skip] " + $Source); return }
    $dir = Join-Path $repo ($GroupPath + "\" + $Artifact + "\" + $Version)
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item $Source (Join-Path $dir $FileName) -Force
    Write-Host ("  [ok] " + $GroupPath + "\" + $Artifact + "\" + $Version + "\" + $FileName)
}

function Get-Remote {
    param([string]$Url, [string]$Dest)
    try {
        Invoke-WebRequest -Uri $Url -OutFile $Dest -UseBasicParsing -TimeoutSec 60
        Write-Host ("  [dl] " + (Split-Path $Dest -Leaf))
        return $true
    } catch {
        Write-Host ("  [fail] " + $Url)
        return $false
    }
}

Write-Host "=== 1. userdev plugin (from dependencies/) ==="
Put-Repo -Source (Join-Path $deps "userdev-7.1.38.jar") -GroupPath "net\neoforged\gradle" -Artifact "userdev" -Version "7.1.38" -FileName "userdev-7.1.38.jar"
Put-Repo -Source (Join-Path $deps "net\neoforged\gradle\userdev\7.1.38.pom") -GroupPath "net\neoforged\gradle" -Artifact "userdev" -Version "7.1.38" -FileName "userdev-7.1.38.pom"

Write-Host ""
Write-Host "=== 2. fetch reachable deps from Maven Central ==="
$central = "https://repo1.maven.org/maven2"

# org.jetbrains:annotations:23.0.0  (transitive dep of userdev)
$annDir = Join-Path $repo "org\jetbrains\annotations\23.0.0"
New-Item -ItemType Directory -Force -Path $annDir | Out-Null
Get-Remote -Url "$central/org/jetbrains/annotations/23.0.0/annotations-23.0.0.jar" -Dest (Join-Path $annDir "annotations-23.0.0.jar")
Get-Remote -Url "$central/org/jetbrains/annotations/23.0.0/annotations-23.0.0.pom" -Dest (Join-Path $annDir "annotations-23.0.0.pom")

Write-Host ""
Write-Host "=== 3. local repo tree ==="
Get-ChildItem $repo -Recurse -File | ForEach-Object { Write-Output ("  " + $_.FullName.Replace($repo + "\","")) }

Write-Host ""
Write-Host "Done."
