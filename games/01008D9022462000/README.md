# The Rogue Prince of Persia (`01008D9022462000`)

Update `1.1.0` (`v262144`), Unity `6000.0.64f1` (IL2CPP) + FMOD + `NintendoSDK_movie` + `Plugins/ubiservices.nro`, Nintendo SDK `20.5.29`.

Profile and shader tables originate from [`davdxpx/peanuts-kits/kits/01008D9022462000`](https://github.com/davdxpx/peanuts-kits/tree/main/kits/01008D9022462000) (GPL-3.0-only, by `marcinsz89`), bundled directly into **Rogue PoP Native** with cooling, multi-FPS, 8 GB RAM, Xbox button label, and GameSir G8 defaults tuned for the **Realme GT 6T**.

## Supported build

| Module | Build ID |
|---|---|
| `main` | `292cbdeb9e2b141bec2ddd8504c747b1` |
| `subsdk0` | `1e59dde5383b9cfb60f3e67e92add78b` |
| `sdk` | `a5813da32d12ef17099152ca79c9b24d` |

## Realme GT 6T defaults & tuning

- **Target hardware:** Snapdragon 7+ Gen 3, Adreno 732, **8 GB RAM**, 120 Hz LTPO AMOLED, Android 17.
- **Frame rate options:** `30 / 40 / 45 / 60 fps` (default `60`). On a 120 Hz LTPO screen, `30`, `40`, and `60` fps divide 120 Hz evenly. Note that `fps_limit_present 1` paces presents only—verify game speed against a real clock at `40` and `45` fps on your device.
- **Thermal protection:** `thermal_cap 1` enables `DM_THERMAL_CAP=1` by default, holding 30 fps automatically when Android reports serious thermal load and restoring your chosen cap 30 s after cooling.
- **8 GB RAM tuning:** Upstream measured a peak footprint of 2,843 MiB and 908 MiB GPU memory (alias mapped up to +4.01 GB) on an AYN Thor Max (Adreno 740, 16 GB). `mem_fileback on` is enabled, and the **Cool** / **Balanced** presets turn on **RAM saver** (`DM_MEM_FILEBACK=1`, `DM_MEM_FILEBACK_KINDS=shader,texture`) and leave **Use fast cores** off.
- **GameSir G8:** Wired USB Xbox-mode GameSir controllers (vendor `0x3537`) are supported directly by `UsbPad` + `Xbox360Report`, including sticks, buttons, and rumble.
- **Xbox button labels:** Configurable per game under **Controls › Button labels** (`Switch`, `Xbox (position)`, `Xbox (by label)`). Updates on-screen touch button labels and passes `DM_XBOX_LABELS=1` (with `DM_PAD_LABELLED=2` in by-label mode) to patch Nintendo `NinDev-HardKey` `.bfarc.zs` font archives in memory. Because Unity 6 games may also ship their own button prompt sprites inside `Data/` bundles, you can load a RomFS glyph mod in **Mods & Cheats** if any in-game prompt still shows Switch icons.
- **Cheats:** Enabled through **Mods & Cheats** (supports Atmosphère/EdiZon `292cbdeb9e2b141bec2ddd8504c747b1.txt` and `.zip` import/export) and toggled live from the in-game **Cheats** tab. No game files, keys, firmware, or cheat files are included.

## Reference test (from `davdxpx/peanuts-kits`)

- **Device:** AYN Thor Max (Adreno 740, 16 GB RAM, Android 13), Turnip `Turnip_Adreno_Driver_T31v2_Mr_Purple_666_` (Vulkan 1.4.368)
- **Result:** Full on-device build + 13.8 min play at **59.8 fps median** (p50 16.73 ms, p95 16.78 ms, 60 fps cap), 0 failed pipelines.
- **Not yet tested on device:** Realme GT 6T (Adreno 732 / Android 17 / 8 GB RAM), Qualcomm system driver, and game speed at 30 / 40 / 45 fps caps.
