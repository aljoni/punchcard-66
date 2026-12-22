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

There are no empty directories for future features. Screenshots, deck editing and replay export are outside this release.

## How to back up, restore or move a campaign

1. Quit the game. Copy the files above to a backup folder. On Linux, include the separate settings file.
2. On the receiving computer, close the game and back up its own data first. Create the destination folders if needed.
3. Copy `campaign.sav` into the receiving campaign folder. Copy `settings.cfg` to the receiving settings folder if you want the same sound preference. Keep an existing migration marker. If none exists, the first normal start with a valid campaign creates it.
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
