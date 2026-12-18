# Pre-downloaded Dependencies

This directory holds pre-downloaded dependency artifacts used for offline builds.

## Layout

The tree mirrors a Maven repository, which is also the layout Gradle expects
inside `~/.gradle/caches/modules-2/files-2.1/`:

```
dependencies/
  net/neoforged/gradle/userdev/7.1.38/userdev-7.1.38.jar
  net/neoforged/gradle/userdev/7.1.38/userdev-7.1.38.pom
  ...
```

## How to install them into the real Gradle cache

Run the bundled script (it computes the SHA-1 folder Gradle uses):

```bat
setup-deps.bat
```

or manually, for every `jar`/`pom` file:

```
<group as dirs>/<artifact>/<version>/<sha1-of-file>/<filename>
```

under `~/.gradle/caches/modules-2/files-2.1/`.

## Offline build

```bat
gradlew.bat --offline build
```

## Notes

- The Gradle wrapper itself lives in `gradle/wrapper/`.
- `net.neoforged.gradle:userdev:7.1.38` is the NeoGradle plugin. Its own
  transitive dependencies (`common`, `neoform`, `dsl-userdev`,
  `groovydslimprover`) are published **only** on
  `https://maven.neoforged.net/releases` and must be present as well.
