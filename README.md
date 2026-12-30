# SkyModHub (Minecraft Mod Configurator)

A fast, native desktop app built in [**Blood**](https://github.com/anomalyco/blood) that automatically scans your Hypixel Skyblock modpack, finds which mods share overlapping features, lets you choose which mod owns each feature from a single place, and safely writes the real config files back to disk.

> **Zero hardcoded mod list.** Drop any new Fabric mod into `mods/` and click **Rescan** — SkyModHub picks it up, reads its config toggles, categorizes them, and detects cross-mod overlaps automatically.

## Features

- **Automatic launcher discovery** — Finds instances from **Modrinth App**, **Prism Launcher**, **MultiMC**, **ATLauncher**, **Lunar Client**, and **Vanilla** across **macOS**, **Linux** (native XDG & Flatpak), and **Windows** (`%APPDATA%` / `%USERPROFILE%`), plus a custom folder scanner.
- **Smart gameplay mod filtering** — Automatically excludes rendering, FPS/optimization, mixin, and library mods (Sodium, Lithium, Iris, FerriteCore, ModernFix, Fabric API, Cloth Config, YACL, Mod Menu, etc.) so only gameplay mods appear in your toggles and conflicts. Skipped mods stay viewable under **Skipped Perf/Lib**.
- **Generic config parsing** — Reads `.json`, `.jsonc` (with `//` and `/* */` comments and trailing commas), and module-array configs (e.g., `[{"name": "...", "enabled": true/false}]`) directly from `config/`.
- **Automatic overlap & conflict detection** — Normalizes feature keys across different mod schemas (camelCase, snake_case, dots, module names) and highlights live conflicts where 2+ mods currently have the same feature turned **ON**.
- **Auto-inferred categories** — Color-coded sidebar filtering across **Dungeons**, **Mining**, **Farming**, **Slayer & Combat**, **Economy & Items**, **Fishing**, and **HUD & QoL**, with live counts on both **Overlaps & Conflicts** and **All Toggles**.
- **Safe config writes** — Patches only the exact `true` / `false` literal bytes (preserving comments, formatting, key order, and unknown fields), creates a one-time `<file>.skymodhub.bak` backup before modifying any file, and writes atomically.

## Project Structure

```text
.
├── .github/workflows/release.yml   # Automated macOS, Linux, and Windows release builds
├── LICENSE                         # MIT License
└── skymodhub/
    ├── package.blood               # Blood manifest (ui, ui.app, zip, Windows metadata)
    ├── catalog.blood               # Dynamic data model, filtering, and category inference
    ├── json_patch.blood            # Comment-preserving JSON/JSONC & module-array reader/patcher
    ├── scanner.blood               # Cross-platform launcher/JAR scanner and atomic config writer
    ├── main.blood                  # Native desktop UI
    ├── catalog_tests.blood         # Unit tests (including MemFs backup/write roundtrip)
    └── packaging/
        ├── icon.icns / icon.ico / icon.png
        ├── package-macos.sh        # Builds .app, .dmg, and .zip
        ├── package-linux.sh        # Builds .tar.gz + .desktop + install.sh
        └── package-windows.ps1     # Builds .zip with embedded icon & VERSIONINFO
```

## Development

Install [Blood](https://github.com/anomalyco/blood), then:

```sh
cd skymodhub
blood check
blood test
blood lint
blood run
```

## Packaging

### macOS (`arm64` / `x86_64`)
```sh
cd skymodhub
sh packaging/package-macos.sh 0.2.0
```
Produces `dist/SkyModHub.app`, `dist/SkyModHub-0.2.0-macos-arm64.dmg`, and `dist/SkyModHub-0.2.0-macos-arm64.zip`.

### Linux (`x86_64` / `arm64`)
Requires Clang 16+ and GTK/X11/Wayland development headers:
```sh
cd skymodhub
sh packaging/package-linux.sh 0.2.0
```
Produces `dist/SkyModHub-0.2.0-linux-<arch>.tar.gz` containing the binary, icon, `.desktop` entry, and `install.sh`.

### Windows (`x86_64`)
Requires Blood, Clang 16+, `lld-link`, MSVC C++ Build Tools, and Windows SDK:
```powershell
cd skymodhub
.\packaging\package-windows.ps1 -Version 0.2.0
```
Produces `dist/SkyModHub-0.2.0-windows-x86_64.zip` with `SkyModHub.exe` (icon and `VERSIONINFO` embedded natively from `package.blood`).

### Automated Releases (GitHub Actions)
Tag a commit with `vX.Y.Z` and push it (or trigger **Release Packages** manually in the Actions tab):
```sh
git tag v0.2.0
git push origin v0.2.0
```
The workflow builds native artifacts for **macOS (`arm64`)**, **Linux (`x86_64` & `arm64`)**, and **Windows (`x86_64`)** along with `SHA256SUMS.txt`.

## License

Released under the [MIT License](LICENSE).
