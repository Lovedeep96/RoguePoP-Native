# Rogue PoP Native (Standalone Android Port Build)

Dedicated standalone fork of [`igawa6/peanuts-native`](https://github.com/igawa6/peanuts-native) (GPL-3.0) with the [`davdxpx/peanuts-kits`](https://github.com/davdxpx/peanuts-kits/tree/main/kits/01008D9022462000) profile and shader tables for **The Rogue Prince of Persia** (`01008D9022462000`, Switch update **`1.1.0`** / `v262144`) bundled directly in the app.

Tuned for **Realme GT 6T** (**Snapdragon 7+ Gen 3**, **Adreno 732**, **8 GB RAM**, **120 Hz LTPO AMOLED**, **Android 17**) and **GameSir G8** controller.

> **No game files, firmware, `prod.keys`, or cheat files are included.** You must supply your own legally dumped copy of The Rogue Prince of Persia (`1.1.0`), firmware dump, and console keys.

## Features included

- **Standalone app identity:** `dev.nxnative.android.roguepop` (**Rogue PoP Native**), single-game bundled profile & shader tables (on-device building, no PC required).
- **Android 17 & 16 KB page support:** `compileSdk 36`, `targetSdk 35`, `extractNativeLibs="false"`, and `-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON` / `-Wl,-z,max-page-size=16384`.
- **Multi-option Frame Rate Caps:** `30 / 40 / 45 / 60 fps` (default `60`). On Realme GT 6T's 120 Hz LTPO panel, **30**, **40**, and **60 fps** divide evenly into 120 Hz.
- **Cooling & 8 GB RAM Presets** (Game Settings › **Cooling preset**):
  - **Cool · 30 fps:** lowest heat & battery drain, Handheld mode (720p), **RAM saver** on, **Use fast cores** off, **Thermal auto-cap** on.
  - **Balanced · 40 fps:** 120 Hz even pacing, Handheld mode, **RAM saver** on, **Use fast cores** off, **Thermal auto-cap** on.
  - **Performance · 60 fps:** full smoothness, **Thermal auto-cap** on.
- **Thermal Auto-Cap toggle** (`DM_THERMAL_CAP=1` by default): automatically drops frame rate above 30 down to 30 fps when Android reports serious thermal load, restoring 30 s after cooling.
- **Xbox Button Labels** (Game Settings › **Controls › Button labels** & live in-game panel):
  - **Switch** — native A/B, X/Y, L/R, ZL/ZR labels.
  - **Xbox (position)** *(default)* — swaps on-screen touch labels (`A↔B`, `X↔Y`, `LB/RB`, `LT/RT`, `View/Menu`) and passes `DM_XBOX_LABELS=1`.
  - **Xbox (by label)** — swaps `X↔Y`, `LB/RB`, `LT/RT`, `View/Menu` and passes `DM_XBOX_LABELS=1` + `DM_PAD_LABELLED=2` (for controllers mapped with Xbox A/B by label).
  - *Note:* `DM_XBOX_LABELS=1` patches Nintendo `NinDev-HardKey` `.bfarc.zs` font archives in memory. Because Unity 6 games may also ship button prompt sprites inside `Data/` bundles, you can load a RomFS Xbox glyph mod via **Mods & Cheats** if any in-game prompt still shows Switch icons.
- **GameSir G8 support:** Wired USB Xbox-mode GameSir controllers (vendor `0x3537`) are supported directly by `UsbPad` + `Xbox360Report`, including sticks, buttons, and rumble.
- **Cheats & Mods menu:** Built-in **Mods & Cheats** page (supports Atmosphère/EdiZon `292cbdeb9e2b141bec2ddd8504c747b1.txt` and `.zip` import/export) plus a live **Cheats** tab in the in-game quick menu.
- **8 GB RAM defaults:** `mem_fileback on` in the profile, plus **RAM saver** toggle (`DM_MEM_FILEBACK=1`, `DM_MEM_FILEBACK_KINDS=shader,texture`) enabled by Cool/Balanced presets.
- **Performance Overlay & Drivers:** Built-in live overlay (FPS, frame time, battery temp, throttle dot, GPU/CPU clocks), Turnip Vulkan driver picker, ZeroFG / LSFG frame generation, saves backup/export, and shader learning.

## Building the APK

Run the **Build Rogue PoP Native APK** workflow in GitHub Actions (`.github/workflows/build-roguepop-apk.yml`), then download `RoguePoP-Native-arm64-apk`.

Or locally on Linux with Android SDK/NDK `28.2.13676358`, Rust (`aarch64-linux-android`), JDK 21, Python 3.12, cmake, ninja, and .NET 10 SDK:

```bash
bash packer/android/build_linux.sh /tmp/pack-work all
cd app && ./gradlew \
  -PnxGames=01008D9022462000 \
  -PnxGenericHost=true \
  -PnxApp=peanuts \
  -PnxAppId=roguepop \
  -PnxLabel="Rogue PoP Native" \
  -PnxPackEngine=native \
  -PnxKits=bundled \
  -PnxPackStage=/tmp/pack-work/stage \
  apk
```

## First-time setup on your Realme GT 6T

1. Install the built APK and grant **All files access** when prompted.
2. Add your **`prod.keys`**, your **firmware dump** (folder or `.zip`), and your **game dump folder** containing *The Rogue Prince of Persia* with update **`1.1.0`** (`v262144`).
3. Tap the game and hit **Build** to rewrite code and translate shaders directly on the phone.
4. Recommended first-run settings: install a current **Turnip** driver for Adreno 732 (or test Qualcomm system driver), pick **Balanced · 40 fps** or **Cool · 30 fps** in **Cooling preset**, and keep **Thermal auto-cap** on.
5. Check game speed against a real clock at `40` and `45` fps (`fps_limit_present 1` paces presents only).

## Credits & License

- Licensed **GPL-3.0-only** as a whole (matching [`igawa6/peanuts-native`](https://github.com/igawa6/peanuts-native)).
- Game profile & shader tables from [`davdxpx/peanuts-kits`](https://github.com/davdxpx/peanuts-kits/tree/main/kits/01008D9022462000) (`marcinsz89`, GPL-3.0-only).
