@echo off
REM 脚本：设置依赖到 Gradle 缓存目录
REM 用法: setup-deps.bat

echo === Setting up pre-downloaded dependencies ===

REM 创建目标目录（如果不存在）
if not exist "%USERPROFILE%\.gradle\caches\modules-2\files-2.1\" (
    mkdir "%USERPROFILE%\.gradle\caches\modules-2\files-2.1\"
)

REM 复制依赖到正确位置
if exist "dependencies\" (
    xcopy /E /I /Y dependencies "%USERPROFILE%\.gradle\caches\modules-2\files-2.1\"
    echo ✓ Dependencies copied to %USERPROFILE%\.gradle\caches\modules-2\files-2.1\
) else (
    echo ✗ dependencies\ directory not found
    echo   请确保已克隆包含依赖的仓库
    exit /b 1
)

echo === Dependencies set up successfully! ===
echo 现在可以运行: gradlew.bat --offline build