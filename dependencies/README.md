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
- NeoGradle plugin JARs are included for offline mod development

## About NeoGradle Plugin:

The NeoGradle plugin (`net.neoforged.gradle:userdev:7.1.38`) is required for NeoForge mod development. 

To populate the `dependencies/` directory with the NeoGradle plugin:

### Option 1: Run GitHub Actions workflow
Push a commit to trigger the "Download Dependencies" workflow, which will download all JARs including the NeoGradle plugin.

### Option 2: Manual download
1. Run `./gradlew dependencies` once with internet access
2. Then copy from `~/.gradle/caches/modules-2/files-2.1/` to `dependencies/`

### Option 3: Manual placement
Copy the following to the correct cache locations:
- NeoGradle plugin: `net.neoforged.gradle/userdev/7.1.38/*.jar`
- NeoForge: `net.neoforged/neoforge/21.1.265/*.jar`
- Create: `com.simibubi.create/create-1.21.1-0.6.0.slim/*.jar`
- Other mod dependencies...

## Running Offline Build:

After dependencies are in place, run:
```bash
./gradlew --offline build
```