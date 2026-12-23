# Saves, transfers and portable mode

Close all copies of the game before moving, replacing or backing up files. The game reads its profile at startup. Running two copies against one profile can cause the later save to replace the earlier one.

## Default locations

| Platform | Campaign and migration marker | Sound setting |
| --- | --- | --- |
| Windows | Saved Games → Punchcard66 | Same folder |
| macOS | `~/Library/Application Support/Punchcard66/` | Same folder |
| Linux | `$XDG_DATA_HOME/punchcard66/`, otherwise `~/.local/share/punchcard66/` | `$XDG_CONFIG_HOME/punchcard66/`, otherwise `~/.config/punchcard66/` |

On Windows, open **Saved Games** in your profile. Its usual location is `%USERPROFILE%\Saved Games\Punchcard66\`. The game calls SHGetKnownFolderPath with FOLDERID_SavedGames so a relocated folder takes precedence. Linux accepts only absolute XDG paths. Each variable has its own fallback. A missing home with no usable fallback results in a visible saving warning.

The game creates required folders as needed. A fresh profile contains these files.

| File | Contents |
| --- | --- |
| `campaign.sav` | Completed bays, best clear times in 60 Hz ticks, and tube collection. Unlocks follow the completed prefix. |
| `settings.cfg` | Sound on or off. |
| `migration.done` | Records that normal startup has handled legacy data. Leave it in place when resetting the campaign. |

## Operator preferences and exchange

`operator.cfg` lives beside `settings.cfg`, including under `userdata` in portable mode. Changes are saved when leaving Operator Input. A failed write leaves the current session usable. This single local profile follows you across controllers. It contains no names, hardware identifiers or pairing information. A missing, unsupported or invalid record leaves the built-in controls in effect. With the game closed, move this file aside to restore defaults. [Recovery controls and calibration](CONTROLLER.md)

The record is 1,314 ASCII bytes. After `OPR001` come 20 response settings and four slots for each of 104 actions, each number written as three decimal digits. Order and limits are defined in [bindings.f90](../src/bindings.f90). Zero clears a slot. The two desktop slots use SDL scancodes and codes 512–516 for mouse buttons. The other pair uses positions, stick directions and triggers. F4 and F12 are protected. Conflicts are checked within each device group and context before committing the decoded settings.

Gamepad transfers use `decks/exchange/` within the **campaign data** location. You can move .p66bay, .p66deck, .p66run and .p66paper files independently. A friend can play them with any controls. Include the exchange folder when backing up your library.

## Paper Programming

`decks/paper-works.p66` holds the new series, including its own resume point, times, tubes and recordings. Keep this file, any `.bak` and the rest of `decks/` together. Designs and recovery files include the starting pockets and machine contents. An unsaved running experiment lives in memory. Export a changed stack or reel as `.p66paper` from the paper desk to keep it, then import it in Edit. Exports can include typed names and notes. Check them before sharing.

Older games cannot read format 4. Keep an earlier copy if you will need to go back. Loading a pre-v1.5 vertical shuttle movie retains its original contact timing. New play uses the corrected landing rule.

## Logic Works and the display

The eight new challenges have their own `decks/logic-works.p66`. It holds the campaign resume point, bests, tubes and recordings separately from both personal slots and the original campaign. Workbench designs share the normal library and recovery mechanism. Keep a copy of your v1.1 library before upgrading. A v1.1 reader cannot open wired slots. Simple bounded unwired creations without new lift recordings still use the old format.

`display.cfg` sits beside `settings.cfg`, including in portable mode. Only confirmed changes are written. It contains A followed by six digits for display mode, window preset, game preset, editor preset, UI size and presentation. They are one-based choices in menu order. Missing or malformed settings fall back to Classic. If a monitor change makes the game hard to see, close it and move just this file aside. Machine resource budgets are local environment settings and never travel with exports.

## Display Lab

Monitor choices live in `phosphor.cfg` beside `settings.cfg`, or inside portable `userdata/`. The file is optional. F3 → Apply saves it through the normal temporary file and replacement path. F12 writes factory defaults immediately. To reset only effects by hand, close the game and move just this file aside. The original six resolution settings and campaign do not change.

The 104-byte ASCII record begins with `PH1`, followed by `L` for linked or `S` for separate screens. Each of Menus, Game, Designer and Workbench stores the selected slot and 24 custom dial values as single bytes (65 plus the value). The decoder validates length, version, slot, individual dial bounds and agreement between linked screens. Any failure uses Classic. No visual history is saved or included in exports.

## Extended Address Space

Expanded bays use [format 3](FORMAT.md) in the same slots, backups and recovery files. Device names, bookmarks, boundaries and checkpoint positions travel with the creation. The current camera, live circuit state and activated flag are session data. Use Save As before expanding an older creation if you need to keep using it in the old game. Copy the whole profile before switching versions. An older executable cannot read expanded content.

## Deck Designer data

The campaign data directory now also contains `decks/` once needed. Its equivalent under portable mode is `userdata/decks/`. No change to the v1.0.0 campaign or sound format is required. Close all instances before backing up the whole folder. Keep portable data and the flag outside the Mac bundle. Copy both when replacing a portable installation.

* `slot-01.p66` through `slot-64.p66` hold bays and campaigns. Each slot has its own progress, latest recorded player run, creator and computer recordings and any campaign resume point. Identical titles are safe. Save As uses a new slot. Copying individual slot files over another profile can replace records, so use Export and Import to merge libraries.
* `grid.cfg` and `sort.cfg` remember grid visibility and sort order. Filenames come from the game, never the title or creator.
* `recovery.p66` is the periodic checkpoint. After approximately 30 seconds of unsaved work the desk saves a copy, deferring during drags. Unapplied form text, undo history and unsuccessful candidates remain in memory only. After an interruption open Deck Designer and restore the checkpoint. Save to keep the recovered work in a new slot. Confirming discard or saving normally clears recovery.
* Before replacing a slot or recovery record, the writer preserves the prior bytes as a sibling with suffix `.bak`. If a slot fails validation, the reader tries its backup. Save a recovered copy in a new slot and inspect it before removing damaged files. Deleting an item after confirmation removes its backup too.

An unwritable profile leaves the current creation in memory. Export to a new filename in a writable folder before exiting. Shared files omit local records and progress. A shared run explicitly carries the recording. [Sharing instructions](DESIGNER.md) explain the difference. Uninstallation leaves user data in place.

## How to back up, restore or move a campaign

1. Quit the game. Copy the files above to a backup folder. On Linux, include the separate settings directory.
2. On the receiving computer, close the game and back up its own data first. Create the destination folders if needed.
3. Copy `campaign.sav` into the receiving campaign folder. Copy `settings.cfg` to the receiving settings folder if you want the same sound preference. Copy `display.cfg` and `phosphor.cfg` there if you also want to transfer screen preferences. Keep an existing migration marker. If none exists, the first normal start with a valid campaign creates it.
4. Open Bay Select and check your best times and tube count. The same files work across all four targets. Transferring a campaign replaces the destination progress. Records are never merged automatically.

To **reset progress**, first make a backup. In the current campaign folder leave `migration.done` in place, then move only `campaign.sav` out of the folder. If the normal profile has never launched or its marker went missing, create an empty file named exactly `migration.done` first. Start the game to create a new campaign. Move `settings.cfg` aside as well to reset sound. Removing the whole folder including its marker can make an old save eligible again.

## Portable mode

Every release, including an extracted ZIP or tarball, starts in standard mode. To opt in, create a **zero-byte** file named `portable.flag` beside the game executable. On macOS place it beside **PUNCHCARD '66.app**, outside the signed bundle. Use a folder where you have write access. On Linux, extracting the archive in your home folder is usually easiest.

In PowerShell, from the extracted game directory, run `New-Item -ItemType File -Path .\portable.flag`. On macOS or Linux, run `touch portable.flag` in the containing directory when the flag does not already exist. A nonempty file or a file named `portable.flag.txt` has no effect.

The game creates `userdata/campaign.sav` and `userdata/settings.cfg` beside the flag. It never checks standard or legacy saves in portable mode. Copy your backed-up files into that directory if you want to bring existing progress. To switch back, close the game and remove just the flag. The portable data stays intact and the next launch uses your standard profile. Resetting portable progress requires only moving its campaign file.

If the portable directory is read-only, the game displays a warning and continues in memory. No other folder is used. Quit and move the game, flag and data together to writable storage. On macOS moving the app alone leaves the flag and data behind.

## Automatic migration

Normal startup checks legacy files only when both `campaign.sav` and `migration.done` are absent. This includes paths used by earlier builds that inadvertently selected the Mac path on other systems.

| Platform | Legacy candidates |
| --- | --- |
| macOS | `~/Library/Application Support/Punchcard66.sav` |
| Linux | `~/.punchcard66.sav` and `~/Library/Application Support/Punchcard66.sav` |
| Windows | `%LOCALAPPDATA%\Punchcard66\progress.sav` and `Library\Application Support\Punchcard66.sav` under the absolute HOME and USERPROFILE directories when available |

The importer accepts a complete legacy record with the 1966 identifier, one sound flag, 12 time values and 12 tube flags. It checks integer bounds, contiguous completion and whether every collected tube belongs to a completed room. A valid candidate or several identical candidates can be imported. A valid existing settings file keeps its current preference. Every new file is read back and checked. The originals stay untouched.

If different valid candidates conflict, saving stops instead of guessing. Close the game, back up all candidates and move all except the desired one outside the locations listed above. Relaunch with no new campaign or marker present. When all candidates are malformed, move them aside to start fresh. A damaged current campaign or settings file also stops writes. Restore it from a backup or follow the reset instructions. Older unversioned files have no checksum, so plausible but incorrect values in those files cannot always be detected.

## File integrity

Version 1 uses decimal ASCII records with a type tag, version, payload and check word. Campaign tag 6601 carries 24 values. Settings tag 6602 carries one value. Whitespace permits both LF and CRLF. The check word detects accidental corruption. Only bounded data is accepted. Each change is written to a unique temporary sibling, checked, published by a filesystem rename and checked again. Standard imports use a no-replace operation, so a newly appeared file wins. A leftover temporary file is ignored on the next launch.

If a directory cannot be created, a write fails or the filesystem lacks the required rename operation, the game reports the problem and disables saving for the session. Existing files stay in place on a failed replacement. Fix the storage issue and relaunch. Keep separate backups for device failures or accidental deletion.

## Music Hall

The Hall writes only when you change a persistent choice. Its files live under `decks/` in the current data directory, including `userdata/decks/` in portable mode.

* `music.cfg` stores five programme selections and three volume levels. With Reader FX off (the default), the original 28-byte record uses the prefix `H17 ` and eight three-digit decimal fields with no newline. With Reader FX on, `H18 ` precedes the same fields and a final `1` makes 29 bytes. Turn it off to write a v1.7-readable record again. This preference travels with the profile and stays out of shared machines. Selections 1–8 refer to factory boards. Zero uses the corresponding personal file. Levels are 0–100. Invalid records restore defaults. The master mute flag remains in the original settings file.
* `hall-1.p66bay` through `hall-5.p66bay` hold copies for Title, Campaign, Logic Works, Paper Programming and Workbench. Replacing a room preserves its previous file with a .bak suffix. Factory restore changes the selection and leaves these files in place. A bad room falls back to the matching factory machine.
* Save a named master with Save As. The room copy is independent. Export the board to take it elsewhere. Controller imports use `decks/exchange/`. MIDI is read during conversion and its path and bytes are absent from the saved board.

Include the whole decks directory in your backup. The active transport, previews, On Air solos, effects and audio buffers stay in memory. The [Mixing Desk](MUSIC.md#balance-the-mix) stores its mute, solo, character and master on the instrument racks. Build and save a board, export it, or use **Save Mix** to confirm a personal room replacement. Keep the original if you need to open it in an older game. Rack settings requiring [format 6](FORMAT.md#format-6--mixing-desk) need v1.8.0 or later. The MIDI studio itself holds no persistent project or import history.
