# What Codex added

The release builds on the existing Aztec Soniq project. The original game, Ensoniq implementation, source art, music, samples and credits predate this release work. The separate Super Hi-Res gameplay conversion is outside this repository.

## Review in Git

| Revision | Contents |
| --- | --- |
| `8ac13e6` | Last existing commit in the 48-commit history |
| `ensoniq-original` | Snapshot of the working files before release work, including previously uncommitted sound and patcher edits. The transfer excludes the presentation folder, temporary files, separate backups and autosaves. |
| `ensoniq-inputs` | Existing ProDOS and game files extracted from the local `aztecgs.po` volume, plus register macros from `common/misc2.s` |
| `ensoniq-p8-source` | Codex release code, documentation and tests |
| `ensoniq-p8` | Tested disk image |

To review the new code alone, run the first command. The second checks whether the release changed any existing file from the working snapshot. It should print nothing.

```sh
git diff ensoniq-inputs..ensoniq-p8-source
git diff --diff-filter=MD ensoniq-original..ensoniq-p8
```

## Where to look

**[compat.patch](compat.patch)** shows every edit applied to the historical assembly during a release build. The build works on temporary copies. Files at the repository root keep their pre-release contents.

| Source | Build-only change |
| --- | --- |
| `patcher.s` | Keep the disk hooks active even if Q is down during loading. Route RWTS and Quit to the resident code, omit two debug writes into unallocated bank $04, and copy the complete keyboard trampoline. Pass Esc to Help. Use local macros and the Merlin include path. |
| `soundfx.s` | Change only the second sample base from $1E0000 to $1F0000. Bank 1 starts at $140000 and spans 662,617 bytes, so the older layout overwrote its last 7,257 bytes. The original sample bytes, mix, panning and effects routines are retained. |
| `credits.s` | Relocate the existing pictures to the allocated region starting at $290000. |
| `textscreen.s` | Make the listed Q commands quit to ProDOS. Show when the save slot is empty and ignore Resume then. Consume R before returning to the movement loop and correct the Help label. |

**[system.s](system.s)** and **[kernel.s](kernel.s)** are the Codex release loader, adapted from the ProDOS support written for the adjacent IIgs project. Both files live here independently. The original `aztecsoniq.s`, `file_loader.s`, `main.s`, and the standalone AZTEC.LOAD and AZTEC chain remain archived. The release does not invoke them.

* The entry checks for an Apple IIgs and relocates the resident code to $A000. It requests banks $0A through $2F and reads the opening picture followed by the game data using ProDOS file calls.
* `boot` copies the original engine into bank zero. The original $0E patcher then installs the Ensoniq hooks. The original Hi-Res drawing and collision routines remain in place.
* `sector` handles the engine’s track and sector accesses in RAM. `saveGame` writes the game’s save sectors to AZTEC.SAVE. `doQuit` stops sound, restores the interrupt vector and system settings, releases memory and returns through the active ProDOS MLI.

**[build.py](build.py)** contains the other runtime changes. See `game_image()` for all edits to the packed copy of AZTEC.1. Each instruction replacement checks the expected bytes first.

| Address | Change |
| --- | --- |
| $1BEB | Persist the save after SAVEONE |
| $5605 | Accept lowercase Help commands |
| $1B4D | Reset the input stack on HOTSTART |
| $91E0 | Keep Quit connected after restoring track $20 |
| File offset $225DF | Clear the old save flag on a fresh disk |

The builder uses both NTP banks in the project. The second bank is 438,784 bytes, compared with 357,474 bytes on the older local disk. The builder checks all 55 sample ranges and packs the unmodified media with the assembled patcher and player.

## Verification

[The headless test](tests/run.sh) drives the game through the [emulated keyboard](tests/play.lua) on a 4 MB IIgs. It checks boot, gameplay, music and effects, distinct DOC channels, saving, a cold resume at the saved position, credits, silence after Quit and relaunch from the ProDOS selector. The disk was also checked with Cadius. Physical hardware and a full game completion have not been tested.
