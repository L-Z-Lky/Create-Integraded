<#
.SYNOPSIS
    从 GitHub Actions Artifact 恢复 Gradle 缓存到本地
.DESCRIPTION
    1. 先在 GitHub Actions 页面下载 "gradle-cache" artifact (解压到任意目录)
    2. 运行此脚本，指定解压后的缓存目录
    3. 脚本会将缓存合并到 ~/.gradle/caches/
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$CacheSourceDir,  # 解压后的 gradle-cache 文件夹路径

    [string]$TargetCacheDir = "$env:USERPROFILE\.gradle\caches"
)

Write-Host "=== Gradle 缓存恢复工具 ===" -ForegroundColor Cyan
Write-Host "源目录: $CacheSourceDir" -ForegroundColor Gray
Write-Host "目标目录: $TargetCacheDir" -ForegroundColor Gray

if (-not (Test-Path $CacheSourceDir)) {
    Write-Error "源目录不存在: $CacheSourceDir"
    exit 1
}

if (-not (Test-Path $TargetCacheDir)) {
    New-Item -ItemType Directory -Path $TargetCacheDir -Force | Out-Null
    Write-Host "创建目标目录: $TargetCacheDir" -ForegroundColor Yellow
}

# 要恢复的缓存子目录
$cacheDirs = @(
    "modules-2/files-2.1",
    "modules-2/metadata-2.16",
    "jars-9",
    "build-cache-*"
)

foreach ($pattern in $cacheDirs) {
    $sourcePaths = Get-ChildItem -Path $CacheSourceDir -Recurse -Filter $pattern -Directory -ErrorAction SilentlyContinue
    foreach ($src in $sourcePaths) {
        $relPath = $src.FullName.Substring($CacheSourceDir.Length + 1)
        $dest = Join-Path $TargetCacheDir $relPath
        
        if (-not (Test-Path $dest)) {
            $parent = Split-Path $dest -Parent
            if (-not (Test-Path $parent)) {
                New-Item -ItemType Directory -Path $parent -Force | Out-Null
            }
            Copy-Item -Path $src.FullName -Destination $dest -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "✓ 已恢复: $relPath" -ForegroundColor Green
        } else {
            Write-Host "⊙ 已存在跳过: $relPath" -ForegroundColor Gray
        }
    }
}

Write-Host "`n=== 恢复完成 ===" -ForegroundColor Cyan
Write-Host "现在可以在本地离线运行: ./gradlew build --offline" -ForegroundColor Cyan