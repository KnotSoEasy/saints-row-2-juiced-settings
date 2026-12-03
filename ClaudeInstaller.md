# ClaudeInstaller.md – for Claude (or another AI assistant) installing this setup

You are helping a user install the **Saints Row 2 Juiced Patch** with the settings in this repo. Read this whole file before touching anything.

## What this repo is

- `settings/juiced.ini`: the repo owner's Juiced config. It's the only file you install from here. It's plain text, so read it before copying.
- `README.md`: the user-facing steps. Follow them, with the rules below.
- `LICENSES/`: the Juiced Patch license (GPL-3.0 plus a section 7 exception).
- `extras/Saints Row 2 Unlockables and Cheats.html`: a standalone reference page for the user. Nothing to install.
- **Not here:** Juiced binaries, the PC DLC files and Saints Row 2 files. The user gets Juiced from the official release, and the game from their own Steam or GOG copy.

## Rule 1: the user runs `JuicedSteamXDel.bat` themselves, not you

On the **Steam** version, Juiced only boots after `JuicedSteamXDel.bat` patches `SR2_pc.exe`.

- **What it does:** the Steam exe carries Steam's DRM wrapper (SteamStub; the PE has a `.bind` section). The bat renames the exe to `sr2_pc_unpatched.exe` and runs the bundled `patches\xdelta3.exe` with `patches\JuicedSteamXDel.vcdiff` to rebuild an unwrapped `SR2_pc.exe`. It also asks for **administrator rights (UAC)**.
- **Why you don't run it:** that is DRM removal, and it needs a UAC prompt approved, so **do not run the bat, xdelta3, or an equivalent patch yourself**. Explain what it does and let the user double-click it. It's their copy and their decision.
- **Symptom when it hasn't been run:** the game shows a blank console window titled `...\sr2_pc.exe`, no game window, near-zero CPU, and an empty `debug.txt`. That means the patch is needed. It isn't a crash to debug.
- **GOG version:** no wrapper, so skip the bat.

## Rule 2: never share or upload game executables

Never commit, upload or send `SR2_pc.exe`, `sr2_pc_unpatched.exe`, or any other Saints Row 2 file. The patched exe is a copyrighted game file with its DRM removed. Every user patches their own copy.

## Shortcut: `Install.ps1`

`Install.ps1` (launched by `Install.bat`) does steps 1–5 and 7 below:
- finds the game folder via the Steam registry and `libraryfolders.vdf` (or common GOG paths)
- downloads the official zip and checks the hardcoded SHA-256
- backs up `DFEngine.dll` and `juiced.ini` to `<game>\Juiced_install_backup`
- extracts everything and copies in `settings\juiced.ini`

It also installs the PC DLC (step 8 below) unless given `-NoDLC`. It **never runs `JuicedSteamXDel.bat`**. Read it before running it.

- **Parameters:** `-GameDir <path>`, `-ZipPath <already downloaded SR2_JUICED.zip>`, `-DlcZipPath <already downloaded DLC 1.0.1.zip>`, `-NoDLC`.
- **Download size:** the DLC is about 310 MB. Ask the user before downloading it; if they already have the zip, pass `-DlcZipPath`.
- **Testing:** pass `-ZipPath` and a dummy `-GameDir` to exercise it without touching a real install.
- **Interactive prompts:** it ends with `Read-Host`, so pipe input (`'' | powershell -File Install.ps1 ...`) if you run it non-interactively.

## Install steps (what you may do)

1. **Find the game folder.** Usually `<SteamLibrary>\steamapps\common\Saints Row 2`; check that `SR2_pc.exe` is there.
2. **Check the game is closed** (no `SR2_pc` process). Juiced rewrites `juiced.ini` at startup, so edits made while it runs can be lost.
3. **Get the official download.** Have the user download `SR2_JUICED.zip` from
   <https://github.com/kobraworksmodding/Saints-Row-2-Juiced-Patch/releases/tag/v9.3.2>.
   Verify its SHA-256 against the release asset digest from the GitHub API
   (`GET https://api.github.com/repos/kobraworksmodding/Saints-Row-2-Juiced-Patch/releases/tags/v9.3.2`, field `assets[].digest`).
   For v9.3.2 it's `d5b3436122cf7fd602be7719ddc79bdcd24655a0e4f0e2ad630b196b31d1bc7f`.
   Don't use mirrors or re-uploads.
4. **Back up first.** Copy the original `DFEngine.dll`; it's the only game file Juiced overwrites. Record the files you add so you can write an undo script.
5. **Extract the zip into the game folder.** Include `patches\` and `JuicedSteamXDel.bat` so the user can run the bat. Copying files is fine; running the bat is not (Rule 1).
6. **Tell the user to run `JuicedSteamXDel.bat`** (Steam only) and approve the admin prompt. Wait for them to confirm the game opens.
7. **Install the settings.** Copy this repo's `settings/juiced.ini` over the game folder's `juiced.ini`, backing up the old one first.
8. **Optional: the PC DLC 1.0.1** (Ultor Exposed, Corporate Warfare, The Unkut Pack; fan port by Tervel1337 / KobraWorks).
   - **Source:** only the official thread <https://www.saintsrowmods.com/forum/threads/sr2-pc-dlc.24993/>; its direct link is
     `https://www.saintsrowmods.com/files/mods/DLC%201.0.1.zip`. Don't use mirrors or re-uploads, and don't rehost it (no redistribution terms are published).
   - **Verify:** SHA-256 `a0b7363cac5fe816b53c11062c64e07e1a8cf26a06713bebcea3a88c51086bff`. The zip holds only a top-level `DLC/` folder of
     game data (~2,490 files, no executables).
   - **Install:** extract so `DLC\` sits in the game folder next to `SR2_pc.exe`. It replaces nothing, so no backup is needed; undo = delete `DLC\`.
   - **Settings:** needs Juiced 9.2.0+ and `EnableDLC=1` under `[DLC]` (already set in this repo's `juiced.ini`). Without the folder,
     Juiced logs `Unable to find directory DLC` in `debug.txt`.
   - **Tell the user:** start a new save (old/modded saves may have issues), it doesn't work with Gentlemen of the Row (GotR), and co-op works.
9. **In-game settings.** The user sets these in Options → Display; they live in the binary `%LOCALAPPDATA%\THQ\Saints Row 2\settings.dat`, so don't edit that file.
   - Native resolution
   - **Windowed** (Juiced makes it borderless)
   - MSAA 8x
   - Everything else on highest
   - V-sync off with G-SYNC/FreeSync

## How it works (for troubleshooting)

- **Loading:** `SR2_pc.exe` imports `DFEngine.dll`. Juiced replaces that DLL and hooks the game from inside it. `SDL3.dll` handles controllers, and `discord_game_sdk.dll` handles Rich Presence (`RichPresence=0` turns it off).
- **Mod files:** `Mods\JUICED - *` holds loose-file fixes (shaders, chunks, animations, strings, mission and vehicle fixes), loaded by Juiced's mod loader.
- **Logs:** `Juiced\logs\`, `Juiced\CrashDumps\` and `debug.txt` in the game folder. `Console=1` under `[Logger]` opens the console window.
- **Stability knobs, in order:**
  1. Lower `ShadowMapRes` (4096 → 2048 → 960).
  2. Set `ShaderOverride=2`, then `0`.
  3. Set `UncapFPS=0`.

  It's a 32-bit game, so memory exhaustion is the usual crash cause. Don't use `ShadowMapRes=8192`, and leave `ExtendRenderBatches` / `DynamicRenderDistance` alone (undocumented).
- **Known fixes from Juiced's readme:**

  | Problem | Fix |
  |---|---|
  | No audio, or a crash at the legal screens | `UseFixedXAudio=0` |
  | Crash on save or load | `ForceDisableVibration=1` or `DisableXInput=1` |
  | Controller not working | Steam Input off, or `SDL=0` |
  | Read/write error on first launch | Run as admin once (the user approves it) |

## Undo

1. Remove the added Juiced files and folders (`Mods`, `Juiced`, `SDL3.dll`, `discord_game_sdk.dll`, `juiced.ini`, `patches`, the bat, etc.) and the `DLC` folder.
2. Restore the backed-up `DFEngine.dll`.
3. For the exe, have the user run Steam → **Verify integrity of game files**. That also restores the original `SR2_pc.exe`.

## Is this safe? (security notes)

- **This repo:** text only (Markdown, an `.ini`, license texts, plus `Install.ps1` and the one-line `Install.bat` launcher). No executables. The installer only downloads from the official Kobraworks release URL and refuses a zip whose hash doesn't match.
- **The Juiced Patch:**
  - open source (GPL-3.0) from the Kobraworks GitHub org
  - the release asset digest is published by GitHub and can be checked
  - it replaces one game DLL and adds mod files
  - Discord Rich Presence and update checks (`UpdateChecks=1`) make network calls; set both to `0` if the user wants it offline.
- **The PC DLC:** a data-only folder from the mod authors' own site; the installer refuses a zip whose hash doesn't match.
- **`xdelta3.exe`** is the standard open-source delta tool. It only runs when the user runs the bat.
- **Antivirus:** some flag modded game DLLs heuristically. Check the hash against the official digest rather than adding exclusions.
