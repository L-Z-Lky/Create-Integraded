# Create-Integraded

Integrate Everything For Create Mod, Create: Aeronautics, and Sable

A Create mod addon for Minecraft 1.21.1 (NeoForge) that integrates Create, Create: Aeronautics, and Sable.

## Features

- **Propeller Blade (螺旋桨叶片)**: Item that can be installed on Propeller Shaft
- **Propeller Shaft (螺旋桨轴)**: Block that accepts up to 6 propeller blades
- **Dynamic Rotation**: Blades rotate based on stress input + redstone signal
- **Rotation Modes**: Toggle between "Clockwise = Intake" and "Clockwise = Exhaust" (sneak + right-click)
- **Stress Scaling**: Base 16 SU + 8 SU per installed blade
- **Goggle Support**: Shows blade count, mode, and stress via Create's goggles
- **Full Create Integration**: Uses CreateRegistrate, KineticBlockEntity, ICogWheel

## Development Setup

### Prerequisites

- Java 21 (Microsoft JDK 21 recommended)
- Git
- Minecraft 1.21.1 with NeoForge 21.1.0
- Create mod 1.21.1-0.6.0+
- Create: Aeronautics 1.21.1-0.6.0+ (optional)
- Sable 1.21.1-1.0.0+ (optional)

### Building with GitHub Actions (No Local Proxy Needed)

This project uses GitHub Actions to download the NeoForge Gradle Plugin from the official source and generate the Gradle wrapper with full dependency cache.

1. Push to GitHub → Actions automatically runs
2. Download `gradle-wrapper-and-build` artifact → overwrite local `gradle/wrapper/`
3. (Optional) Download `gradle-cache` artifact → run `restore-gradle-cache.ps1`
4. Build offline: `./gradlew build --offline`

### Local Development (Requires Proxy for Official NeoForge Source)

```powershell
# Set proxy (Clash default ports)
$env:HTTP_PROXY="http://127.0.0.1:7890"
$env:HTTPS_PROXY="http://127.0.0.1:7890"
./gradlew setupDecompWorkspace
```

Or configure in `gradle.properties`:
```properties
systemProp.http.proxyHost=127.0.0.1
systemProp.http.proxyPort=7890
systemProp.https.proxyHost=127.0.0.1
systemProp.https.proxyPort=7890
```

### Local Commands

```bash
# Setup development environment
./gradlew setupDecompWorkspace

# Run client
./gradlew runClient

# Run server
./gradlew runServer

# Build mod jar
./gradlew build

# Offline build (after cache restore)
./gradlew build --offline
```

The built jar will be in `build/libs/`.

## Project Structure

```
src/main/
├── java/com/example/cintegraded/
│   ├── CreatedIntegrated.java              # Main mod class (modid: c:integraded)
│   ├── Config.java                         # Configuration (debug logging)
│   ├── client/PropellerShaftBlockEntityRenderer.java  # BER for rotating blades
│   ├── content/
│   │   ├── ModBlocks.java                  # Block registration
│   │   ├── ModItems.java                   # Item registration
│   │   ├── blocks/PropellerShaftBlock.java # Propeller Shaft block
│   │   ├── blocks/entities/PropellerShaftBlockEntity.java  # Shaft BE with kinetic logic
│   │   └── items/PropellerBladeItem.java   # Propeller Blade item
└── resources/
    ├── META-INF/
    │   ├── mods.toml                       # Mod metadata (modid: c:integraded)
    │   └── accesstransformer.cfg           # Access transformer for Create internals
    └── assets/c_integrated/
        ├── lang/                           # en_us, zh_cn
        ├── blockstates/propeller_shaft.json
        ├── models/block/PropellerShaft.json, propeller_shaft.json
        ├── models/item/PropellerBlade.json, propeller_blade.json, propeller_shaft.json
        └── textures/block/PropellerShaft.png, item/PropellerBlade.png
```

## Gameplay

| Action | Effect |
|--------|--------|
| Hold Propeller Blade + Right-click Propeller Shaft | Install blade (max 6) |
| Empty hand + Right-click Shaft | Remove last blade (drops item) |
| Empty hand + Sneak + Right-click Shaft | Toggle rotation mode (Intake ⇄ Exhaust) |
| Stress from back + Redstone signal + Blades installed | Rotates blades |
| Create Goggles | Shows blade count, mode, stress |

## Configuration

Config file: `config/c_integrated-common.toml`

```toml
[general]
# Enable debug logging
enableDebugLogging = false
```

## Dependencies

| Mod | Required | Version Range |
|-----|----------|---------------|
| Create | ✅ | [1.21.1-0.6.0,) |
| Create: Aeronautics | ❌ | [1.21.1-0.6.0,) |
| Sable | ❌ | [1.21.1-1.0.0,) |

## License

MIT License - Feel free to use as a template for your own Create addons.

## References

- [Create Mod](https://www.curseforge.com/minecraft/mc-mods/create)
- [Create: Aeronautics](https://www.curseforge.com/minecraft/mc-mods/create-aeronautics)
- [Sable](https://github.com/Ladysnake/Sable)
- [NeoForge Documentation](https://docs.neoforged.net/)
- [Create Addon Development Guide](https://github.com/Creators-of-Create/Create/wiki/Addon-Development)