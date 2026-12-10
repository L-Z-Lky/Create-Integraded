# GitHub Actions 自动化构建 & 缓存导出

## 📦 自动产出的 Artifacts

| Artifact 名称 | 内容 | 用途 |
|--------------|------|------|
| `gradle-wrapper-and-build` | `gradle/wrapper/*.jar`, `gradle/wrapper.properties`, `build/libs/*.jar` | **核心**：覆盖本地 `gradle/wrapper/` 即可离线构建 |
| `gradle-cache` | `~/.gradle/caches/modules-2/`, `jars-9/`, `build-cache-*` | **加速**：本地离线构建无需重新下载依赖 |

---

## 🚀 使用流程

### 1. 推送触发构建
```bash
cd "D:\minecraft\Deving\Create Integraded Su Generator"
git add .
git commit -m "Add GitHub Actions workflow"
git push origin main
```

### 2. 等待 Actions 完成
- 进入 GitHub 仓库 → **Actions** 标签页
- 等待 `Build & Generate Wrapper + Cache` 绿色通过
- 点击最新 run → 下载两个 Artifacts：
  - `gradle-wrapper-and-build.zip`
  - `gradle-cache.zip`

### 3. 本地应用 Wrapper（必须）
```powershell
# 解压 gradle-wrapper-and-build.zip
# 将 gradle/wrapper/ 覆盖到项目目录
Expand-Archive gradle-wrapper-and-build.zip -DestinationPath temp_wrapper
Copy-Item temp_wrapper\gradle\wrapper\* gradle\wrapper\ -Force -Recurse
Remove-Item temp_wrapper -Recurse -Force
```

### 4. 本地应用缓存（可选，加速离线构建）
```powershell
# 解压 gradle-cache.zip 到任意目录，例如 D:\gradle-cache-temp
Expand-Archive gradle-cache.zip -DestinationPath D:\gradle-cache-temp

# 运行恢复脚本
.\restore-gradle-cache.ps1 -CacheSourceDir "D:\gradle-cache-temp"

# 现在可以完全离线构建
./gradlew build --offline
```

---

## 🔧 离线构建验证
```powershell
# 完全断网测试
./gradlew clean build --offline --no-daemon
```

---

## 📝 注意事项

1. **Wrapper 优先**：`gradle-wrapper-and-build` 是必须的，包含从官方源下载的 `neoforge-gradle-plugin`
2. **缓存有效期**：Artifacts 保留 7-30 天，建议及时下载备份
2. **缓存体积**：`gradle-cache` 可能 200-500MB，按需下载
3. **Windows 路径**：脚本已处理 `build-cache-*` 通配符，兼容多版本
4. **版本锁定**：Workflow 固定 `--gradle-version 8.5`，本地也用 8.5

---

## 🛠 手动触发
GitHub 仓库 → Actions → `Build & Generate Wrapper + Cache` → **Run workflow**

---

## 📂 生成的文件结构
```
.github/workflows/build.yml          # CI 配置
restore-gradle-cache.ps1             # 缓存恢复脚本
gradle/wrapper/gradle-wrapper.jar    # Actions 生成（覆盖本地即可）
gradle/wrapper/gradle-wrapper.properties
build/libs/Create-Integrated-1.0.0.jar
```