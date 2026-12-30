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
        ├── skymodhub.iss           # Inno Setup script for Windows Setup.exe
        ├── package-macos.sh        # Builds SkyModHub.app + .dmg installer
        ├── package-linux.sh        # Builds .deb installer
        └── package-windows.ps1     # Builds -Setup.exe installer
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

## Installers

Every release publishes native single-file installers (no zips):

| Platform | Installer |
|---|---|
| **macOS** (`arm64`) | `SkyModHub-<ver>-macos-arm64.dmg` (drag `SkyModHub.app` to Applications) |
| **Windows** (`x86_64`) | `SkyModHub-<ver>-windows-x86_64-Setup.exe` (Inno Setup wizard with Start Menu, Desktop option & uninstaller) |
| **Linux** (`x86_64` / `arm64`) | `SkyModHub-<ver>-linux-<arch>.deb` (double-click or `sudo apt install ./SkyModHub-*.deb`) |

### Build locally

**macOS (`arm64` / `x86_64`):**
```sh
cd skymodhub
sh packaging/package-macos.sh 0.2.1
```

**Linux (`x86_64` / `arm64`):** requires Clang 16+, `dpkg-dev`, and GTK/X11/Wayland dev headers:
```sh
cd skymodhub
sh packaging/package-linux.sh 0.2.1
```

**Windows (`x86_64`):** requires Blood, Clang 16+, `lld-link`, MSVC C++ Build Tools, Windows SDK, and Inno Setup 6:
```powershell
cd skymodhub
.\packaging\package-windows.ps1 -Version 0.2.1
```

### Automated Releases (GitHub Actions)
Tag a commit with `vX.Y.Z` and push it (or trigger **Release Packages** manually in the Actions tab):
```sh
git tag v0.2.1
git push origin v0.2.1
```
The workflow publishes `.dmg`, `.deb` (`x86_64` & `arm64`), `-Setup.exe`, and `SHA256SUMS.txt`.

### First-Launch OS Warnings (Unsigned Builds)

Because SkyModHub is an open-source project without paid Apple Developer ID / Windows EV certificates yet, macOS Gatekeeper and Windows SmartScreen may show an "unverified developer" prompt on first launch:

- **macOS:** After dragging `SkyModHub.app` to Applications, open **System Settings → Privacy & Security** and click **Open Anyway** (or run `xattr -dr com.apple.quarantine /Applications/SkyModHub.app`).
- **Windows:** Click **More info** → **Run anyway**.
- **Linux:** Install with `sudo apt install ./SkyModHub-*.deb` (no blocking warning).

### Enabling Signed & Notarized Releases

The packaging scripts and workflow already include optional code-signing hooks:

- **Windows (free for open source):** Apply for a free certificate through [**SignPath Foundation**](https://signpath.org/) (or use any OV/EV cert via GitHub Secrets `WINDOWS_CERT_PFX_B64` and `WINDOWS_CERT_PASSWORD`).
- **macOS:** Apple requires an Apple Developer Program account for notarization. Add GitHub Secrets `APPLE_CERT_P12` (base64), `APPLE_CERT_PASSWORD`, `APPLE_SIGNING_IDENTITY`, `APPLE_ID`, `APPLE_TEAM_ID`, and `APPLE_APP_PASSWORD` to automatically sign, notarize, and staple the `.dmg`.

## License

Released under the [MIT License](LICENSE).
