# Place dependency jar/pom files into the real Gradle cache with correct layout:
# <group>/<artifact>/<version>/<sha1-of-file>/<filename>

$ErrorActionPreference = "Stop"

$projectRoot = "D:\minecraft\Deving\Create Integraded Su Generator"
$deps = Join-Path $projectRoot "dependencies"
$cache = "$env:USERPROFILE\.gradle\caches\modules-2\files-2.1"

function Put-ModuleFile {
    param(
        [string]$Source,
        [string]$Group,
        [string]$Artifact,
        [string]$Version,
        [string]$FileName
    )
    if (-not (Test-Path $Source)) { Write-Host ("  [skip] missing: " + $Source); return }
    $sha1 = (Get-FileHash $Source -Algorithm SHA1).Hash.ToLower()
    $dir = Join-Path $cache (($Group -replace '\.','\') + "\" + $Artifact + "\" + $Version + "\" + $sha1)
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item $Source (Join-Path $dir $FileName) -Force
    Write-Host ("  [ok] " + $FileName + " -> " + ($Group -replace '\.','\') + "\" + $Artifact + "\" + $Version + "\" + $sha1)
}

Write-Host "=== 1. Remove previously mis-named files ==="
$ud = Join-Path $cache "net\neoforged\gradle\userdev\7.1.38"
if (Test-Path $ud) {
    Get-ChildItem $ud -File | Where-Object {
        $_.Name -notmatch '^userdev-7\.1\.38\.(jar|pom|module)$' -and $_.Name -notmatch '^[0-9a-f]{40}\.(jar|pom)$'
    } | ForEach-Object {
        Write-Host ("  [del] " + $_.Name)
        Remove-Item $_.FullName -Force
    }
}

Write-Host ""
Write-Host "=== 2. Copy jar and pom from dependencies/ ==="

Put-ModuleFile -Source (Join-Path $deps "userdev-7.1.38.jar") -Group "net.neoforged.gradle" -Artifact "userdev" -Version "7.1.38" -FileName "userdev-7.1.38.jar"

Put-ModuleFile -Source (Join-Path $deps "net\neoforged\gradle\userdev\7.1.38.pom") -Group "net.neoforged.gradle" -Artifact "userdev" -Version "7.1.38" -FileName "userdev-7.1.38.pom"

Put-ModuleFile -Source (Join-Path $deps "gradle\wrapper\gradle-wrapper.jar") -Group "org.gradle" -Artifact "gradle-wrapper" -Version "8.14" -FileName "gradle-wrapper-8.14.jar"

Write-Host ""
Write-Host "=== 3. Remove bogus entries created from gradle-temp (Gradle runtime libs are not modules) ==="
$bogus = @(
    "org.gradle.internal",
    "org.reusables",
    "junit\ant-junit",
    "com.github.javaparser",
    "it.unimi.dsi",
    "com.h2database",
    "com.zaxxer",
    "org.fusesource",
    "javax.inject",
    "org.hamcrest",
    "commons-io",
    "commons-lang",
    "org.apache.ant",
    "org.apache.commons",
    "org.antlr",
    "org.jdom",
    "org.jline",
    "org.vafer"
)
foreach ($b in $bogus) {
    $p = Join-Path $cache $b
    if (Test-Path $p) {
        Write-Host ("  [del] " + $b)
        Remove-Item $p -Recurse -Force
    }
}

Write-Host ""
Write-Host "Done."
