# PUNCHCARD '66 v1.8.0 — The Mixing Desk Update

Open a MIDI score, pick out a bass line and listen to it before you spend a single card. Bring in the drums, loop a phrase and change a voice as it plays. When the arrangement sounds right, **Build Machine** gives you the actual readers, paper, wires, lamps and instruments.

## Try the desk

* Press **H** at the title or use the right shoulder button. In **Music Hall → Mixer**, choose **Open Mixing Desk**. Try the piano faders, then turn the page to solo the flute. **Save Mix** replaces your personal copy for that room after confirmation.
* In **Import MIDI**, use **Parts** to choose tracks, channels and programmes. **Off** saves paper. **Mute** keeps the instrument wired into the board. **Hear One** is temporary. **Solo** and **Mute** travel with your arrangement.
* **Instrument** changes a part's preset, pitch, level and pan. **Voice Settings** opens the full synthesiser. The **Machine** page shows the stock bill, peak demand, dimensions, wiring and conversion losses. The [studio manual](docs/MUSIC.md#bring-a-midi-score) takes you through a complete rehearsal.
* **Automatic** timing checks the tempo map and selects a reader clock for each import. **Precision** favours a finer grid on an accuracy tie. **Economy** saves stock. **Manual** restores direct tick control. See attack and release errors, merged starts and blank columns before construction. Saved machines retain their clocks and stock.
* Built machines now match the studio preview without a rhythmic reader click or the last echoes of the previous room. Turn on **Music Hall → Mixer → Reader FX** to hear the paper moving. Ordinary machinery keeps its sound.
* Switch between **Vintage** and **Clear** to hear the same arrangement with different oscillator, velocity and headroom treatments. Vintage remains the default. Both use procedural voices.

## Playing and upgrading

Use the package for your platform. For a separate playtest, extract a fresh portable copy and place an empty file named `portable.flag` beside the macOS application or the Windows or Linux executable before opening it. Keep the folder writable. Windows Setup normally upgrades the current user's installation. The Windows binaries are unsigned and the macOS app is ad hoc signed without notarisation. See [installation](README.md#download-and-play) and [backups](docs/USER-DATA.md).

Existing saves, instruments and machines remain readable. Use **Save As** to keep an older copy. Racks using Clear, mute, solo or a reduced master require [format 6](docs/FORMAT.md#format-6--mixing-desk). Share the board to include its settings. No MIDI file, samples or online service are required for playback.

The press accepts local Standard MIDI Files of type 0 or 1 with metrical timing. Quantisation, instrument substitution, pitch limits, fixed tape velocity and the 128-voice ceiling affect what you hear. Bends and some controllers are unsupported. Long first seeks can take time while the synthesiser reconstructs earlier notes and effects. Use music you have permission to adapt and share.

The Canon arrangement uses the [Mutopia edition and attribution](music/canon/README.md) under CC BY 4.0. The game's [licence](LICENSE) continues to allow monetised recordings and coverage under section 3A.
