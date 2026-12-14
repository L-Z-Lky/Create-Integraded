# Pre-downloaded Dependencies

This directory contains pre-downloaded dependency JAR files for offline builds.

## How to use these dependencies:

1. Clone this repository
2. Extract/copy the contents of `dependencies/` to `~/.gradle/caches/modules-2/files-2.1/`
3. Run: `./gradlew --offline build`

## Notes:

- Only JAR files are included (Gradle wrapper itself is in `gradle/wrapper/`)
- Directory structure matches Gradle cache structure
- You can use these dependencies for offline builds
- NeoForge plugin JARs are included for offline mod development
