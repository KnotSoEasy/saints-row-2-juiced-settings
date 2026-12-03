# Saints Row 2 – Juiced Patch with my settings

My setup for **Saints Row 2 on PC (Steam)**: the community **Juiced Patch** plus my `juiced.ini` tuned for max quality at 2560×1440.

This repo contains **only my settings file and instructions**. It does **not** contain the Juiced Patch itself or any game files. You download Juiced from its official page and patch your own copy of the game.

## What you need

- **Saints Row 2** on Steam (or GOG)
- **Juiced Patch v9.3.2**: download `SR2_JUICED.zip` from the official release
  <https://github.com/kobraworksmodding/Saints-Row-2-Juiced-Patch/releases/tag/v9.3.2>
  - SHA-256 of that zip: `d5b3436122cf7fd602be7719ddc79bdcd24655a0e4f0e2ad630b196b31d1bc7f`
- **`settings/juiced.ini`** from this repo
- **Optional: the PC DLC 1.0.1** (Ultor Exposed, Corporate Warfare and The Unkut Pack, which were console-only), a free fan port by Tervel1337 / KobraWorks.
  Download `DLC 1.0.1.zip` from the official thread <https://www.saintsrowmods.com/forum/threads/sr2-pc-dlc.24993/>
  - SHA-256 of that zip: `a0b7363cac5fe816b53c11062c64e07e1a8cf26a06713bebcea3a88c51086bff`
  - Needs Juiced 9.2.0 or newer.

**Bonus:** [`extras/Saints Row 2 Unlockables and Cheats.html`](extras/) is a searchable list of every unlockable and cheat code. Download it and open it in your browser.

## Easy install (recommended)

1. Close the game. Download this repo: green **Code** button → **Download ZIP**, then extract it.
2. Double-click **`Install.bat`**. It:
   - finds your Saints Row 2 folder (Steam or GOG, or asks you for the path)
   - downloads `SR2_JUICED.zip` straight from the **official Kobraworks release** and checks its SHA-256, stopping if it doesn't match
   - backs up your `DFEngine.dll` and `juiced.ini` to `Juiced_install_backup` in the game folder
   - extracts Juiced (including `patches\` and `JuicedSteamXDel.bat`) and copies in my `juiced.ini`
   - downloads the **PC DLC** (about 310 MB) from its official link, checks its SHA-256 and extracts its `DLC` folder.
     To skip the DLC, run `Install.bat -NoDLC`. If you already downloaded it, use `Install.bat -DlcZipPath "<path to DLC 1.0.1.zip>"`.
3. **Steam only:** the game folder opens when it finishes. Double-click **`JuicedSteamXDel.bat`** and click **Yes** on the admin prompt (see step 3 below for what it does). The installer doesn't run it for you.
4. Set the in-game options from step 7 below.

If Windows SmartScreen warns about `Install.bat`, click **More info → Run anyway**. It's a one-line launcher for `Install.ps1`, which is plain text you can read first.

## Manual install (about 5 minutes)

1. **Close the game.** Open the game folder: Steam → right-click Saints Row 2 → Manage → Browse local files.
   Usually `...\steamapps\common\Saints Row 2`.
2. **Copy everything from `SR2_JUICED.zip`** into that folder. That's `DFEngine.dll`, `SDL3.dll`, `Mods`, `Juiced`, `patches`, `JuicedSteamXDel.bat`, and the rest. Say **Yes** to replacing `DFEngine.dll`.
3. **Steam version only: run `JuicedSteamXDel.bat`** (double-click it in the game folder).
   - Click **Yes** when Windows asks for admin rights.
   - It renames your original `SR2_pc.exe` to `sr2_pc_unpatched.exe` and builds a patched `SR2_pc.exe` from it with `patches\xdelta3.exe`. Then it starts the game.
   - **Why:** the Steam exe is wrapped in Steam's DRM (SteamStub). With that wrapper Juiced hangs on a blank console window and the game never opens. The patch only works on the exe *you* already own, which is why nobody can just send you a patched exe.
   - **GOG version:** skip this step, the GOG exe has no wrapper.
   - **Error "xdelta3.exe not found":** the `patches` folder didn't get copied. Copy it from the zip into the game folder.
4. **Copy my `settings/juiced.ini`** over the `juiced.ini` in the game folder.
5. **Optional DLC:** extract the `DLC` folder from `DLC 1.0.1.zip` into the game folder (next to `SR2_pc.exe`).
   My `juiced.ini` already has `EnableDLC=1`. Start a **new save** for it; the DLC's makers warn that old or modded saves can cause issues.
   It doesn't work alongside Gentlemen of the Row (GotR). Co-op works.
6. **Start the game from Steam.** A Juiced console window opens next to the game. That's normal.
7. **In game, Options → Display:**
   - Resolution **2560 × 1440** (or your monitor's native resolution)
   - Display mode **Windowed** (Juiced turns this into borderless fullscreen)
   - Anti-aliasing **MSAA 8x**
   - Every other quality option on **highest**
   - **V-sync off** if you have G-SYNC/FreeSync

## What my juiced.ini changes

Juiced's defaults already include its performance fixes, UHQ screen effects, VanillaFX+, better ambient occlusion, borderless and the audio fixes. On top of that:

| Setting | Value | Effect |
|---|---|---|
| `ShadowMapRes` | 4096 | Sharp shadows (vanilla is 960) |
| `ShadowFiltering` | 1 | Smooth shadow edges |
| `ShaderOverride` | 1 | Always use the highest-detail models |
| `UncapFPS` | 1 | Removes the ~100 FPS cap (uses more CPU) |
| `FOVMultiplier` | 1.3 | Wider field of view |

**If the game crashes or stutters,** lower `ShadowMapRes` to `2048` first, then set `ShaderOverride=2`. On a weaker CPU, set `UncapFPS=0`.

## Fixing problems (from the Juiced readme)

- **No audio, or a crash at the legal screens:** turn off `UseFixedXAudio` in `juiced.ini`.
- **Crash when making or loading a save:** set `ForceDisableVibration=1`, or try `DisableXInput=1`.
- **Controller not working:** turn off Steam Input, or set `SDL=0`.
- **Read/write error on first launch:** start the game as administrator once.

## Undo

- **Juiced:** delete the files you copied and put back the original `DFEngine.dll`.
- **DLC:** delete the `DLC` folder from the game folder.
- **Exe and DFEngine.dll:** Steam → Saints Row 2 → Properties → Installed Files → **Verify integrity of game files**. This restores the original `SR2_pc.exe` and `DFEngine.dll`.

## Credits and licenses

- **Juiced Patch:** © Kobraworks Modding Group and contributors, under GPL-3.0 with an added exception. See `LICENSES/`.
  `settings/juiced.ini` is Juiced's own config file with my values changed, shared under the same license.
- **PC DLC port:** by Tervel1337 (lead), Dropoff (models, textures) and Clippy95 (code), KobraWorks, with testers and helpers credited in the [official thread](https://www.saintsrowmods.com/forum/threads/sr2-pc-dlc.24993/). It isn't included here; the installer downloads it from that official link.
- **Saints Row 2:** owned by its rights holders. No game files are included here.
- **For AI assistants** helping someone install this, see [ClaudeInstaller.md](ClaudeInstaller.md).
