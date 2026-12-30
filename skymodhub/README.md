# SkyModHub

Zero-config native desktop mod & config manager for Hypixel Skyblock (built in **Blood**).

Automatically scans **Modrinth**, **Prism Launcher**, **MultiMC**, **ATLauncher**, **Lunar Client**, and **Vanilla** instances on macOS, Linux (native & Flatpak), and Windows — filtering out rendering/FPS/library mods (like Sodium, Lithium, Iris, Fabric API), extracting real JSON/JSONC/module-array toggles, auto-categorizing them (**Dungeons**, **Mining**, **Farming**, **Slayer & Combat**, **Economy & Items**, **Fishing**, **HUD & QoL**), detecting live cross-mod conflicts, and writing edits atomically with one-time `.skymodhub.bak` backups.

## Packaging

### macOS (`arm64` / `x86_64`)
Builds a release binary, assembles `SkyModHub.app` with `AppIcon.icns` and `Info.plist`, ad-hoc signs it, and creates both `.dmg` and `.zip`:
```sh
sh packaging/package-macos.sh 0.2.0
```
Outputs:
- `dist/SkyModHub.app`
- `dist/SkyModHub-0.2.0-macos-arm64.dmg`
- `dist/SkyModHub-0.2.0-macos-arm64.zip`

### Linux (`x86_64` / `arm64`)
Run on Linux (requires Clang 16+ and GTK/X11/Wayland dev headers):
```sh
sh packaging/package-linux.sh 0.2.0
```
Output: `dist/SkyModHub-0.2.0-linux-<arch>.tar.gz` (includes `skymodhub`, `skymodhub.png`, `skymodhub.desktop`, and `install.sh`).

### Windows (`x86_64`)
Run on Windows in PowerShell (requires Blood, Clang 16+, `lld-link`, MSVC Build Tools, Windows SDK). The `windows:` block in `package.blood` automatically embeds `packaging/icon.ico` and PE `VERSIONINFO` metadata:
```powershell
.\packaging\package-windows.ps1 -Version 0.2.0
```
Output: `dist/SkyModHub-0.2.0-windows-x86_64.zip`

### Automated All-Platform Releases (GitHub Actions)
Push a tag like `v0.2.0` (or run **Release Packages** manually in the Actions tab). The workflow in [release.yml](../.github/workflows/release.yml) builds native artifacts for **macOS (`arm64`)**, **Linux (`x86_64` & `arm64`)**, and **Windows (`x86_64`)** plus `SHA256SUMS.txt`.

## Development
```sh
blood check
blood test
blood lint
blood run
```
