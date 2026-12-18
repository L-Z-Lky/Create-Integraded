# 依赖缓存说明 / Dependency Cache Notes

## 当前状态

### ✅ 已就绪

| 项目 | 位置 |
|---|---|
| Gradle 8.14 本体 | `~/.gradle/wrapper/dists/gradle-8.14-bin/2yc9rdobpnrnzfbln4rtd27yw/gradle-8.14/` |
| Gradle Wrapper | `gradle/wrapper/gradle-wrapper.jar` (43KB，有效) + `gradlew` / `gradlew.bat` |
| NeoForge UserDev 插件 | `~/.gradle/caches/modules-2/files-2.1/net/neoforged/gradle/userdev/7.1.38/` |
| 本地 Maven 仓库 | `local-maven-repo/`（已在 `settings.gradle` / `build.gradle` 首位引用） |
| Gradle 发行版镜像 | `https://mirrors.cloud.tencent.com/gradle/` |

`local-maven-repo/` 当前内容（**全部已就绪**，jar + pom 成对）：
```
net/neoforged/gradle/userdev/7.1.38/userdev-7.1.38.jar + .pom
org/jetbrains/annotations/23.0.0/annotations-23.0.0.jar + .pom
com/simibubi/create/create-1.21.1/6.0.11-346/create-1.21.1-6.0.11-346.jar + .pom
net/createmod/ponder/ponder-neoforge/1.0.92+mc1.21.1/ponder-neoforge-1.0.92+mc1.21.1.jar + .pom
dev/engine-room/flywheel/flywheel-neoforge-api-1.21.1/1.0.7/flywheel-neoforge-api-1.21.1-1.0.7.jar + .pom
dev/engine-room/flywheel/flywheel-neoforge-1.21.1/1.0.7/flywheel-neoforge-1.21.1-1.0.7.jar + .pom
com/tterrag/registrate/Registrate/MC1.21-1.3.0+67/Registrate-MC1.21-1.3.0+67.jar + .pom
```

以上文件同时已按 Gradle 缓存格式
（`<group>/<artifact>/<version>/<sha1>/<filename>`）
写入 `~/.gradle/caches/modules-2/files-2.1/`。

### ❌ 仍缺失（只有 `maven.neoforged.net` 提供，当前网络无法访问）

`maven.neoforged.net` 的 DNS 被污染并触发连接超时（DoH 查到的真实 IP 也全部不可达），
Maven Central / 腾讯云 / 华为云 / 南大 / Plugin Portal 均未代理 `net.neoforged.gradle` 这个 group。

需要补齐以下 **5 个模块**（每个都要 jar + pom）：

| group | artifact | version |
|---|---|---|
| net.neoforged.gradle | common | 7.1.38 |
| net.neoforged.gradle | neoform | 7.1.38 |
| net.neoforged.gradle | dsl-userdev | 7.1.38 |
| net.neoforged | groovydslimprover | 2.0.0 |
| net.neoforged | neoforge | 21.1.265 |

前 4 个是 userdev 插件的传递依赖（缺失会导致插件加载失败），
最后一个是项目本体依赖。

### 补齐方式

**方式 A：开启代理后自动补齐**（推荐）

在 `~/.gradle/gradle.properties` 中加入：
```properties
systemProp.http.proxyHost=127.0.0.1
systemProp.http.proxyPort=<你的代理端口>
systemProp.https.proxyHost=127.0.0.1
systemProp.https.proxyPort=<你的代理端口>
```
然后运行：
```powershell
.\gradlew.bat build
```
Gradle 会自动下载所有缺失依赖并写入 `~/.gradle/caches/modules-2/files-2.1/`。

**方式 B：手动下载后放进本地仓库**

把下载到的文件按 Maven 布局放进 `local-maven-repo/`：
```
local-maven-repo/net/neoforged/gradle/common/7.1.38/common-7.1.38.jar
local-maven-repo/net/neoforged/gradle/common/7.1.38/common-7.1.38.pom
local-maven-repo/net/neoforged/gradle/neoform/7.1.38/neoform-7.1.38.jar
local-maven-repo/net/neoforged/gradle/neoform/7.1.38/neoform-7.1.38.pom
local-maven-repo/net/neoforged/gradle/dsl-userdev/7.1.38/dsl-userdev-7.1.38.jar
local-maven-repo/net/neoforged/gradle/dsl-userdev/7.1.38/dsl-userdev-7.1.38.pom
local-maven-repo/net/neoforged/groovydslimprover/2.0.0/groovydslimprover-2.0.0.jar
local-maven-repo/net/neoforged/groovydslimprover/2.0.0/groovydslimprover-2.0.0.pom
local-maven-repo/net/neoforged/neoforge/21.1.265/neoforge-21.1.265.jar
local-maven-repo/net/neoforged/neoforge/21.1.265/neoforge-21.1.265.pom
```

然后运行 `.\gradlew.bat build` 即可。

**方式 C：直接写入 Gradle 缓存**

用 `setup-cache.ps1` 中的 `Put-ModuleFile` 函数，把文件按
`<group>/<artifact>/<version>/<sha1>/<filename>` 放入
`~/.gradle/caches/modules-2/files-2.1/`。
注意：Gradle 还需要 `metadata-2.107/descriptors/` 下的模块描述符，
纯手工放文件只在已有描述符的情况下生效，**优先使用方式 A/B**。

## 已修正的依赖坐标

原 `gradle.properties` 里的版本号在仓库中并不存在，已按 `maven.createmod.net` / `maven.ithundxr.dev` 实际可用版本更新：

| 依赖 | 原值（不存在） | 新值 |
|---|---|---|
| Create | `1.21.1-0.6.0` | `6.0.11-346`（6.x 起取消 `:slim` classifier） |
| Ponder | `1.0.1` | `1.0.92+mc1.21.1` |
| Flywheel | `1.0.0` | `1.0.7` |
| Registrate | `1.3.0.6` | `MC1.21-1.3.0+67` |

## 镜像配置

| 用途 | 地址 |
|---|---|
| Gradle 发行版 | `https://mirrors.cloud.tencent.com/gradle/` |
| MavenCentral | `https://mirrors.tencent.com/maven/`（备选：华为云、中科大） |
| Create / Flywheel / Ponder | `https://maven.createmod.net` |
| Registrate | `https://maven.ithundxr.dev/snapshots` |
| NeoForge | `https://maven.neoforged.net/releases`（当前不可达） |
