@echo off
REM ============================================================
REM  Install the pre-downloaded dependencies from dependencies\
REM  into the real Gradle module cache:
REM    %USERPROFILE%\.gradle\caches\modules-2\files-2.1\
REM
REM  Gradle stores every artifact as:
REM    <group>\<artifact>\<version>\<sha1-of-file>\<file-name>
REM  so each file is hashed and copied into a folder named after
REM  its SHA-1 checksum.
REM ============================================================

setlocal
set CACHE=%USERPROFILE%\.gradle\caches\modules-2\files-2.1
set DEPS=%~dp0dependencies

if not exist "%DEPS%" (
    echo [ERROR] dependencies\ directory not found: %DEPS%
    exit /b 1
)

if not exist "%CACHE%" mkdir "%CACHE%" 2>nul

echo === Installing dependencies into %CACHE% ===

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$deps='%DEPS%'; $cache='%CACHE%'; $n=0; Get-ChildItem $deps -Recurse -File | Where-Object { $_.Extension -in '.jar','.pom','.module' } | ForEach-Object { $rel=$_.FullName.Substring($deps.Length+1); $parts=$rel -split '\\'; if($parts.Length -lt 4){ Write-Output ('  [skip] ' + $rel); return }; $file=$parts[-1]; $ver=$parts[-2]; $art=$parts[-3]; $grp=($parts[0..($parts.Length-4)] -join '\'); $sha=(Get-FileHash $_.FullName -Algorithm SHA1).Hash.ToLower(); $dst=Join-Path $cache (Join-Path $grp (Join-Path $art (Join-Path $ver $sha))); New-Item -ItemType Directory -Force -Path $dst | Out-Null; Copy-Item $_.FullName (Join-Path $dst $file) -Force; Write-Output ('  [ok] ' + $grp + '\' + $art + '\' + $ver + '\' + $sha + '\' + $file); $n++ }; Write-Output ('Installed ' + $n + ' file(s).')"

if errorlevel 1 (
    echo [ERROR] Failed to install dependencies.
    exit /b 1
)

echo.
echo === Dependencies installed successfully ===
echo You can now run: gradlew.bat --offline build
endlocal
