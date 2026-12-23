# PUNCHCARD '66 v1.8.0 — The Mixing Desk Update

Drop a MIDI file onto the title screen, find the bass line and loop a few bars. Bring in the other players one at a time. When you like the mix, **Build Machine** turns the rehearsal into working paper readers, instruments and wiring. Share the board and it plays on its own, even without the original file.

![Picking parts, checking timing and rehearsing a loop in the MIDI Import Studio](https://raw.githubusercontent.com/aljoni/punchcard-66/v1.8.0/docs/music/rehearsal.gif)

## Try the desk

* **No MIDI file handy?** Press **H** or the right shoulder button at the title. Choose **Mixer → Open Mixing Desk**. Turn down the piano, find the flute on the next page and try **Solo**. **Save Mix** keeps a personal copy for the room.
* **Arrange a score.** In **Import MIDI**, choose parts by track, channel and programme. Exclude a part to save paper. Use **Hear One** to audition it, or **Mute** and **Solo** to keep a choice on the finished machine. Mark **In** and **Out** to rehearse a loop.
* **Shape the sound.** Change voices, pitch, level and stereo position. **Vintage** preserves the original sound and remains the default. **Clear** softens high harmonics and gives busy passages more room.
* **Listen in Workbench.** Press **F5** to run the machine. The readers use the same punched events and mixer settings as the preview. Feed clicks are off by default for musical readers. Turn on **Music Hall → Mixer → Reader FX** to hear the paper move. Other machines and gameplay retain their sounds.

## A clock for the score

**Automatic** checks 119 reader periods against the tempo map. A faster feed punches more columns for the same passage. The studio puts timing first, spending less paper only when accuracy ties. **Precision** takes the finest equally accurate grid. **Economy** favours smaller stacks and can change the rhythm. **Manual** lets you choose a period, starting at the familiar five ticks.

Check **Machine** for timing errors, note starts that coincide, stretched gates, voice demand and stock before building. Full cards can leave a pause at the end of a loop. Tape avoids whole-card padding and uses a fixed velocity. The press accepts metrical Standard MIDI Files of type 0 and 1. Pitch bends and some controllers are unsupported. A first seek far into a performance can take time.

[Illustrated Studio guide](https://github.com/aljoni/punchcard-66/blob/v1.8.0/docs/MUSIC.md#bring-a-midi-score) · [Timing and resource limits](https://github.com/aljoni/punchcard-66/blob/v1.8.0/docs/MUSIC.md#read-the-machine-bill)

## Download and upgrade

Choose one of the seven player downloads below. Compare it with `SHA256SUMS` before opening it.

* **Windows x86-64** · Run Setup for a per-user upgrade or extract the entire portable ZIP and open `punchcard66.exe`. The binaries are unsigned and SmartScreen may warn.
* **macOS Apple Silicon** · Extract the ZIP and replace the closed application. The app is ad hoc signed and has no Apple notarisation.
* **Linux x86-64 or ARM64** · Install the matching Debian package or extract the portable archive and run `punchcard66` from its folder.

Keep your existing saves and creations. For a portable installation, back up `portable.flag` and `userdata` together before replacing the application. Saved machines keep their clocks and paper. Re-import a score to try Automatic on a separate copy. Boards with Clear, mute, solo or reduced master settings need a [format 6 reader](https://github.com/aljoni/punchcard-66/blob/v1.8.0/docs/FORMAT.md#format-6--mixing-desk).

[Installation](https://github.com/aljoni/punchcard-66/blob/v1.8.0/README.md#download-and-play) · [Backups and portable mode](https://github.com/aljoni/punchcard-66/blob/v1.8.0/docs/USER-DATA.md)

The demonstration uses Johann Pachelbel's *Canon per 3 Violini e Basso*, [Mutopia edition maintained by Michael Fischer v. Mollard](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2047), converted to electronic voices and punched timing. The edition and musical adaptation retain [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [game licence](https://github.com/aljoni/punchcard-66/blob/v1.8.0/LICENSE) continues to permit monetised recordings and coverage under section 3A.
