#!/bin/bash
# 脚本：设置依赖到 Gradle 缓存目录
# 用法: ./setup-deps.sh

echo "=== Setting up pre-downloaded dependencies ==="

# 创建目标目录（如果不存在）
mkdir -p ~/.gradle/caches/modules-2/files-2.1/

# 复制依赖到正确位置
if [ -d "dependencies" ]; then
    cp -r dependencies/* ~/.gradle/caches/modules-2/files-2.1/
    echo "✓ Dependencies copied to ~/.gradle/caches/modules-2/files-2.1/"
else
    echo "✗ dependencies/ directory not found"
    echo "  请确保已克隆包含依赖的仓库"
    exit 1
fi

echo "=== Dependencies set up successfully! ==="
echo "现在可以运行: ./gradlew --offline build"