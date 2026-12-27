# Euphoria for Skeet

**Euphoria** is a Lua script suite for Skeet by RazeClub. The project is split into two scripts so the main modules and additional visual modules can be loaded separately:

- `euphoria.lua` — main script.
- `euphoria_dlc.lua` — additional visual and utility modules.

**Build date:** `27.12.2026`

The scripts use controls provided by the native Skeet UI. The former custom GUI and its custom GUI API are no longer part of the project.

---

## Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Scripts and features](#scripts-and-features)
- [Configuration: import and export](#configuration-import-and-export)
- [Controls and UI notes](#controls-and-ui-notes)
- [Troubleshooting](#troubleshooting)
- [Package contents](#package-contents)

---

## Requirements

- Windows x64.
- Skeet by RazeClub with a compatible Lua loader and the public Skeet Lua API used by the scripts.
- `namechanger.dll` for the NameChanger module. The DLL must be compatible with the 64-bit client and have its required Visual C++ runtime available.
- `latency.dll` for the Latency module. The DLL must be compatible with the 64-bit client and have its required Visual C++ runtime available.
- `penetration.dll` for the Crosshair module. The DLL must be compatible with the 64-bit client and have its required Visual C++ runtime available.

The scripts can be loaded without `namechanger.dll`, `latency.dll` and `penetration.dll`, but NameChanger will not work until the DLL is found and initialized.

## Installation

1. Copy the entire `skeet\` folder, then paste it over the already created loader folder in `%LOCALAPPDATA%\` (usually `C:\Users\<user>\AppData\Local\skeet\`)
2. Launch CS2 via your regular Skeet loader
3. Open **PRESETS & LUA** in the native Skeet UI. Find `euphoria.lua` and `euphoria_dlc.lua` in the list of Lua scripts and enable the required scripts. For a full set of features, load both

Expected directory layout:

```text
%LOCALAPPDATA%\skeet\
├── euphoria.lua
├── euphoria_dlc.lua
├── euphoria_cfg\
│   ├── euphoria.txt
│   └── euphoria.dlc.txt
├── native\
│   ├── latency.dll
│   ├── namechanger.dll
│   ├── penetration.dll
│   └── virustotal.txt
└── sounds\
    ├── euphoria_import_sfx.mp3
    └── euphoria_failed_sfx.mp3
```

If your loader uses a custom Lua directory, use that directory instead of the standard path above.

---

## Scripts and features

### `euphoria.lua` — Main script

| Module                 | Description                                                                                                                                                                               |
|------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Home**               | Import and export the script configuration through the clipboard.                                                                                                                         |
| **Anti-Aim Builder**   | Per-state Anti-Aim setup for **Stand**, **Crouch**, **Move**, and **Air**. Includes Yaw/Pitch presets or custom values, additional Jitter/Spin settings, and randomized Yaw/Pitch flicks. |
| **On-shot Anti-Aim**   | Changes Anti-Aim on the tick of your own shot.                                                                                                                                            |
| **Defensive Anti-Aim** | Changes Anti-Aim when an opponent fires at your model. This is separate from On-shot Anti-Aim.                                                                                            |
| **Latency**            | Changing the packet transmission delay to the server (Ping Spike), or visually changing the ping in the Scoreboard/TAB (Local)                                                            |
| **NameChanger**        | Custom nickname mode and nickname stealing, together with Clantag presets and animation settings.                                                                                         |
| **TrashTalk**          | Chat messages on kill/death with language, phrase selection, team-chat-only, and interval options.                                                                                        |
| **Ragebot visual**     | Ragebot work visual information with a visual square marker indicating selected hitbox.                                                                                                   |
| **Menu Background**    | Blur and particle effects displayed while the native Skeet UI is open.                                                                                                                    |



#### Anti-Aim Builder

Anti-Aim is configured through a builder with dynamic controls. Each of the four movement states can have its own Yaw and Pitch setup, including presets or custom values, plus additional Jitter and Spin behavior and random Yaw/Pitch flicks.

Air has two extra movement options:

- **Only Space on hold** — the Air state is active only while Space is held, with a configurable threshold.
- **Air-Duck** — holds the duck input (CTRL) while the Air state is active.

#### NameChanger and Clantags

NameChanger provides two nickname modes:

- **Default** — use a custom nickname.
- **Stealer** — select opponent nicknames automatically. **Certain** selects one nickname; **Few** rotates through a selected set and provides a swap-delay setting.

Clantag configuration includes the `euphoria` script preset and flexible selection of all, specific, or multiple tags. The legacy tag controls retained in this build include:

- Tag modes: **Custom**, **One**, and **Few**.
- Tag wrappers: **Square** (`[]`), **Curly** (`{}`), **Angle** (`<>`), and **Equals** (`= =`).
- Animations: **Typing**, **Jitter**, **Sliding**, and **Selector**. Typing supports cursor styles such as `|`, `/`, `\`, and `_`.
- Tag position: **Before** or **After** the nickname.
- Tag speed and swap delay controls where applicable.

`namechanger.dll` is required for this module. Other Euphoria modules do not require the DLL.

#### TrashTalk

TrashTalk supports kill and death conditions, Russian and English phrases, selection of all/certain/several phrases, an optional team-chat-only mode, and an interval setting.

### `euphoria_dlc.lua` — Additional modules

| Module | Description |
|---|---|
| **Home** | Import and export the DLC configuration through the clipboard. |
| **Autobuy** | Configures primary/secondary weapons, armor, utility, additional equipment (such as defuse kit and Zeus), purchase delay, and None-value selections. |
| **Backtrack** | Visual history of enemy positions with Smooth/Model modes, custom colors, and information about the selected record. |
| **Crosshair** | Custom visual crosshair with outline control, penetration detection, and color changes. Best used with the native CS2 crosshair disabled. |
| **Force scope lines** | Custom scope for sniper rifles and submachine guns with a scope: crosshair across the entire width and height of the screen with color selection |
| **Enemy Arrows** | On-screen/off-screen enemy indicators with neon glow, health-based coloring, and four styles. |
| **DoubleTap Indicator** | Visualizes the native DoubleTap state. Supports Scope- and Screen-based positioning, with controls for type, size, offset, thickness, and color. Screen mode includes additional fine-tuning controls. |
| **HeadWear** | Local head accessory visual with Halo or Holy Cross selection, position, rotation, and color controls. |
| **Watermark** | Displays FPS, velocity, network jitter, and Skeet session time. The watermark includes a `SESSION` label. |
| **Local Trail** | Visual trail behind the local player with rainbow and fade effects. |

The Watermark displays the Skeet work-session time rather than the current system clock. Its sections are fixed; the previous per-section visibility configuration is no longer available. The Map section has been removed.

---

## Configuration: import and export

Each script has its own **Import** and **Export** controls on its Home page. Configurations are transferred through the system clipboard as Base64-encoded JSON with a script-specific prefix.

| Script | Clipboard prefix |
|---|---|
| `euphoria.lua` | `euphoria:` |
| `euphoria_dlc.lua` | `euphoria.dlc:` |

The exported clipboard text has the following structure:

```text
euphoria:<BASE64_ENCODED_JSON>
euphoria.dlc:<BASE64_ENCODED_JSON>
```

Keep the prefix when sharing or importing a configuration. Use the configuration with the matching script; the prefixes distinguish the main script from the DLC.

**Important:** reloading a Lua script resets its settings to their default values. Export the configuration before reloading if you need to preserve the current setup, then import it again after the script has loaded.

---

## Controls and UI notes

- All script controls are displayed in the native Skeet UI; there is no separate Euphoria custom GUI.
- Anti-Aim uses a dynamic Builder, so the controls shown depend on the selected state/component.
- The public Skeet Lua API has a limit of **128 controls created through `ui.create`**. The project is split into two scripts to distribute the available controls across the main and DLC feature sets.
- The former custom GUI API, custom navigation menu, icon pack, and `menu.cfg` synchronization file are not used by this build.

---

## Troubleshooting

| Symptom | Possible cause | What to do |
|---|---|---|
| `NameChanger`/`Latency`/`Crosshair` shows `DLL not found` | The DLL is not in a recognized location. | Place `namechanger.dll`/`latency.dll`/`penetration.dll` in `%LOCALAPPDATA%\skeet\native\`. |
| `NameChanger`/`Latency`/`Crosshair` shows `DLL init failed` | The DLL is incompatible, a required runtime is missing, or initialization failed. | Use the matching x64 DLL and install its required Visual C++ runtime. |
| `NameChanger`/`Latency`/`Crosshair` shows `FFI unavailable` | The loader does not expose the FFI functionality required by the DLL integration. | Check that the loader/API version supports the required FFI functionality. |
| A script does not appear in the Lua list | The file is in the wrong directory or the loader has not refreshed its script list. | Check the configured Lua directory, verify the filename, then refresh/restart the loader. |
| A script does not respond after editing/replacing it | The old script instance may still be loaded. | Open **PRESETS & LUA**, select the relevant `euphoria.lua` or `euphoria_dlc.lua` entry, and click **Reload script**. |
| Settings return to defaults after reloading | This is the current configuration behavior. | Export the configuration before reload and import it again afterward. |
| Import does not accept the copied text | The prefix may be missing, altered, or belong to the other script. | Copy the complete Export output, including `euphoria:` or `euphoria.dlc:`, and import it into the matching script. |

If the NameChanger status remains at `Initializing…`, check the DLL path and compatibility first. Then reload the corresponding Euphoria script from **PRESETS & LUA**.

---

## Package contents

```text
build/
├── skeet/
│   ├── euphoria.lua
│   ├── euphoria_dlc.lua
│   ├── euphoria_cfg\
│   │   ├── euphoria.txt
│   │   └── euphoria.dlc.txt
│   ├── native\
│   │   ├── latency.dll
│   │   ├── namechanger.dll
│   │   ├── penetration.dll
│   │   └── virustotal.txt
│   └── sounds\
│       ├── euphoria_import_sfx.mp3
│       └── euphoria_failed_sfx.mp3
├── LICENSE
├── README.md
└── README_RU.md
```

No separate custom GUI assets, icon directory, `menu.cfg`, or automatically generated `.lua.json` configuration file is required by this build.

---

**Author:** chr1stoss
