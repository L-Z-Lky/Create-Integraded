# Download Create-side jars+poms into local-maven-repo and the Gradle cache.

$ErrorActionPreference = "Continue"
$proj = "D:\minecraft\Deving\Create Integraded Su Generator"
$repo = Join-Path $proj "local-maven-repo"
$cache = "$env:USERPROFILE\.gradle\caches\modules-2\files-2.1"

$mods = @(
  @{ g="com.simibubi.create";       gp="com\simibubi\create";        a="create-1.21.1";               v="6.0.11-346";           base="https://maven.createmod.net" },
  @{ g="net.createmod.ponder";      gp="net\createmod\ponder";       a="ponder-neoforge";            v="1.0.92+mc1.21.1";      base="https://maven.createmod.net" },
  @{ g="dev.engine-room.flywheel";  gp="dev\engine-room\flywheel";   a="flywheel-neoforge-api-1.21.1"; v="1.0.7";                base="https://maven.createmod.net" },
  @{ g="dev.engine-room.flywheel";  gp="dev\engine-room\flywheel";   a="flywheel-neoforge-1.21.1";    v="1.0.7";                base="https://maven.createmod.net" },
  @{ g="com.tterrag.registrate";    gp="com\tterrag\registrate";     a="Registrate";                 v="MC1.21-1.3.0+67";     base="https://maven.ithundxr.dev/snapshots" }
)

function Fetch($url, $dest) {
  for ($i=1; $i -le 4; $i++) {
    & curl.exe -sSL --connect-timeout 20 --max-time 900 --retry 2 --retry-delay 3 -o $dest $url 2>$null
    if ((Test-Path $dest) -and (Get-Item $dest).Length -gt 0) { return $true }
    Start-Sleep -Seconds 3
  }
  return $false
}

foreach ($m in $mods) {
  $dir = Join-Path $repo ($m.gp + "\" + $m.a + "\" + $m.v)
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $vEnc = $m.v -replace '\+','%2B'
  foreach ($ext in @("jar","pom")) {
    $fname = $m.a + "-" + $m.v + "." + $ext
    $dest = Join-Path $dir $fname
    if ((Test-Path $dest) -and (Get-Item $dest).Length -gt 1000) {
      Write-Host ("  [have] " + $m.g + ":" + $m.a + ":" + $m.v + " " + $ext)
      continue
    }
    $url = $m.base + "/" + ($m.gp -replace '\\','/') + "/" + $m.a + "/" + $vEnc + "/" + $fname
    Write-Host ("  [get ] " + $url)
    if (Fetch $url $dest) {
      Write-Host ("        -> " + (Get-Item $dest).Length + " bytes")
    } else {
      Write-Host ("        -> FAILED")
      Remove-Item $dest -Force -ErrorAction SilentlyContinue
    }
  }
  # mirror into the Gradle cache
  foreach ($f in Get-ChildItem $dir -File -ErrorAction SilentlyContinue) {
    $sha1 = (Get-FileHash $f.FullName -Algorithm SHA1).Hash.ToLower()
    $cdir = Join-Path $cache ($m.gp + "\" + $m.a + "\" + $m.v + "\" + $sha1)
    New-Item -ItemType Directory -Force -Path $cdir | Out-Null
    Copy-Item $f.FullName (Join-Path $cdir $f.Name) -Force
  }
}

Write-Host ""
Write-Host "=== local-maven-repo ==="
Get-ChildItem $repo -Recurse -File | ForEach-Object { Write-Output ("  " + $_.FullName.Replace($repo + "\","") + "  " + $_.Length) }
