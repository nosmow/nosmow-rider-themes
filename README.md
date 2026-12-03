# Nosmow Themes

Six calm, low-contrast themes for JetBrains IDEs (Rider, IntelliJ IDEA, WebStorm, CLion…),
tuned for C# / .NET, Unity, shaders and web development. Free and open source (MIT).

| Theme | Mode | Mood |
|---|---|---|
| Nosmow Dusk | Dark | Slate gray, soft desaturated colors |
| Nosmow Abyss | Dark | Deep navy, cool cyan & lavender |
| Nosmow Ember | Dark | Warm charcoal & amber, low blue light |
| Nosmow Aurora | Dark | Vibrant violet, teal & rose |
| Nosmow Dawn | Light | Warm paper tones |
| Nosmow Frost | Light | Cool, clean gray-blue |

## Glass mode

While a Nosmow theme is active, IDE windows are 90% opaque; any other theme makes them opaque again.

| OS | Support |
|---|---|
| Windows | ✅ |
| macOS | ✅ |
| Linux X11 | ✅ (requires a compositor: KDE, GNOME on X11, picom…) |
| Linux Wayland | ❌ (no API for window opacity) |

Change the level in **Help → Edit Custom VM Options**: `-Dnosmow.opacity=85` (10–100, `100` disables it).

## Requirements

IDE build 263+ (2026.3 or newer) — the glass mode uses the Java Foreign Function API (JBR 25).

## Building

Windows + PowerShell 7 and a JetBrains Rider installation (its bundled JBR provides `javac`):

```powershell
./build.ps1
```

Output: `dist/nosmow-rider-themes-<version>.jar` → install with **Settings → Plugins → ⚙ → Install Plugin from Disk**.

## Project layout

| Path | Content |
|---|---|
| `palettes/*.json` | One file per theme: UI colors (`ui`) and editor roles (`editor`) |
| `mappings/*.map` | Which role each IDE color key uses (`KEY role [italic\|bold] [bg:role] [fx:role:type]`) |
| `templates/ui.theme.json` | Shared UI layout of every theme |
| `java/` | Glass mode (theme listener + per-OS window opacity) |
| `metadata/` | Plugin id, version, description and change notes for JetBrains Marketplace |
| `resources/META-INF/` | Plugin icons |

To add a theme, copy a palette, change `name`, `id` and colors, and run `./build.ps1`.

## Publishing (JetBrains Marketplace)

1. Bump `version` in `metadata/plugin-info.json` and add an entry to `metadata/change-notes.html`.
2. `./build.ps1`
3. First release: plugins.jetbrains.com → *Upload plugin* → `dist/nosmow-rider-themes-<version>.jar`, license **MIT**, category **Theme**.
   Updates: plugin page → *Upload Update*.
