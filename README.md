# Rogue PoP Native

**Play *The Rogue Prince of Persia* (Switch `1.1.0`) natively on Android.**

Rogue PoP Native is a dedicated standalone Android app built on [Peanuts Native](https://github.com/igawa6/peanuts-native) with the *The Rogue Prince of Persia* (`01008D9022462000`) profile and shader tables from [peanuts-kits](https://github.com/davdxpx/peanuts-kits/tree/main/kits/01008D9022462000) bundled directly in. It rewrites the game's ARM64 code on your phone, replays its graphics on Vulkan, and builds everything on-device—no PC required.

Tuned for **Realme GT 6T** (**Snapdragon 7+ Gen 3**, **Adreno 732**, **8 GB RAM**, **120 Hz LTPO AMOLED**, **Android 17**) and **GameSir G8** controllers.

> **No game files, firmware, `prod.keys`, or cheat files are included.** You need your own legally dumped base game, update `1.1.0`, firmware, and `prod.keys`.

## Features

- **Standalone RPoP app (`dev.nxnative.android.roguepop`):** Bundles the `01008D9022462000` profile and verified shader tables (`41,640` shaders) for offline on-device building.
- **Multiple frame rate caps (`30 / 40 / 45 / 60 fps`):** Default `60 fps`. On a 120 Hz LTPO screen, `30`, `40`, and `60 fps` all divide evenly into 120 Hz for smooth pacing. *(Present-paced: verify game speed against a clock at `40` and `45` fps on your device.)*
- **Cooling & 8 GB RAM presets** (*Game Settings › Cooling preset*):
  - **Cool · 30 fps** — lowest heat & battery drain, Handheld mode (720p), **RAM saver** on, **Use fast cores** off, **Thermal auto-cap** on.
  - **Balanced · 40 fps** — even 120 Hz pacing, Handheld mode (720p), **RAM saver** on, **Use fast cores** off, **Thermal auto-cap** on.
  - **Performance · 60 fps** — full smoothness with **Thermal auto-cap** on.
- **Thermal auto-cap** (`DM_THERMAL_CAP=1` by default): Automatically holds `30 fps` when Android reports serious thermal load, then restores your selected cap 30 s after cooling. Toggleable per game.
- **Xbox button labels** (*Game Settings › Controls › Button labels* & live in-game panel):
  - **Switch** — native `A/B`, `X/Y`, `L/R`, `ZL/ZR`.
  - **Xbox (position)** *(default)* — swaps on-screen labels (`A↔B`, `X↔Y`, `LB/RB`, `LT/RT`, `View/Menu`) and passes `DM_XBOX_LABELS=1`.
  - **Xbox (by label)** — swaps `X↔Y`, `LB/RB`, `LT/RT`, `View/Menu` and passes `DM_XBOX_LABELS=1` + `DM_PAD_LABELLED=2` (for controllers mapped with Xbox A/B by label).
  - *Note:* `DM_XBOX_LABELS` patches Nintendo `NinDev-HardKey` `.bfarc.zs` font archives in memory. Because Unity 6 games may also ship button sprites inside `Data/` bundles, you can load a RomFS Xbox glyph mod via **Mods & Cheats** if any in-game prompt still shows Switch icons.
- **GameSir G8 support:** Wired USB Xbox-mode GameSir controllers (vendor `0x3537`) are read directly (`UsbPad` + `Xbox360Report`) with sticks, buttons, and rumble.
- **Cheats & Mods menu:** Built-in **Mods & Cheats** page supporting Atmosphère/EdiZon cheat files (`292cbdeb9e2b141bec2ddd8504c747b1.txt`) and `.zip` import/export, plus a live **Cheats** tab inside the in-game quick menu.
- **8 GB RAM friendly:** Enables `mem_fileback on` in the profile and exposes **RAM saver** (`DM_MEM_FILEBACK=1`, `DM_MEM_FILEBACK_KINDS=shader,texture`) so texture pools stay file-backed instead of squeezing compressed RAM.
- **Android 17 & 16 KB page support:** `compileSdk 36`, `targetSdk 35`, `extractNativeLibs="false"`, and 16 KB-aligned native libraries (`-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON`).
- **Extras:** Turnip Vulkan driver picker, live performance overlay (FPS, frame time, battery temp, throttle dot, GPU/CPU clocks), ZeroFG / LSFG frame generation, shader learning while playing, touch layout editor/skins/macros, and save backup/export/restore.

## Supported Game Build

| Module | Build ID (`1.1.0` / `v262144`) |
|---|---|
| `main` | `292cbdeb9e2b141bec2ddd8504c747b1` |
| `subsdk0` | `1e59dde5383b9cfb60f3e67e92add78b` |
| `sdk` | `a5813da32d12ef17099152ca79c9b24d` |

Engine: Unity `6000.0.64f1` (IL2CPP) + FMOD + `NintendoSDK_movie` + `Plugins/ubiservices.nro`, Nintendo SDK `20.5.29`.

> **Tested baseline (from `peanuts-kits`):** Full on-device build + 13.8 min play on AYN Thor Max (Adreno 740, 16 GB RAM, Android 13, Turnip `T31v2`) at **59.8 fps median** (`p50 16.73 ms`, `p95 16.78 ms`, 0 failed pipelines, peak 2,843 MiB footprint / 908 MiB GPU memory). Not yet tested on Realme GT 6T (Adreno 732 / Android 17 / 8 GB RAM).

## What You Need

- **Android 13+** (64-bit arm64; Snapdragon + Vulkan 1.3 + Turnip driver recommended)
- Free storage for the game files plus a few GB for the build
- Your own **`prod.keys`**
- Your own **firmware dump** (folder or `.zip`)
- Your own **base game file** + **update `1.1.0` (`v262144`) file** (`NSP`, `XCI`, `NSZ`, `XCZ`, or dump folder)

## Setup on Your Phone (Base + Update File)

1. Install the **Rogue PoP Native** APK and allow **All files access** when prompted.
2. Put **both** your *The Rogue Prince of Persia* **base file** and **update `1.1.0` file** together in the same folder on your phone.
3. On first launch, select:
   - **Keys:** your `prod.keys`
   - **Game folder:** the folder containing both the base file and update `1.1.0` file
   - **Firmware:** your firmware folder or `.zip`
4. Open *The Rogue Prince of Persia* from the library and tap **Build**. The app automatically imports and applies the `1.1.0` update over the base game, rewrites the ARM64 code, and translates shaders on-device.
5. Before playing on **Realme GT 6T**:
   - Install a recent **Turnip** driver for Adreno 732 (under GPU driver settings) or test the system driver.
   - Pick **Cool · 30 fps** or **Balanced · 40 fps** under **Cooling preset** for lower heat and battery drain.
   - Keep **Thermal auto-cap** enabled.
   - Plug in your **GameSir G8** (if prompted for USB access, check **Always open Rogue PoP Native** so buttons, sticks, and rumble work automatically).

## Building the APK

Use the **Build Rogue PoP Native APK** GitHub Actions workflow (`.github/workflows/build-roguepop-apk.yml`) to build `RoguePoP-Native-arm64-apk` on `ubuntu-24.04`.

For local Linux builds and more device-specific notes, see [ROGUEPOP.md](ROGUEPOP.md) and [`games/01008D9022462000/README.md`](games/01008D9022462000/README.md).

## License & Credits

Licensed **GPL-3.0-only** as a whole.
- Built on [`igawa6/peanuts-native`](https://github.com/igawa6/peanuts-native) (GPL-3.0).
- Game profile & shader tables from [`davdxpx/peanuts-kits`](https://github.com/davdxpx/peanuts-kits/tree/main/kits/01008D9022462000) by `marcinsz89` (GPL-3.0-only).
- Bundled third-party components retain their own licenses (see `app/NOTICE.md` and `third_party/README.md`).
