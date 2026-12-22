# PUNCHCARD '66 v1.3.0 — The Extended Address Space Update

Build across multiple floors, put a counter a million cells away and follow its wire home. The original twelve bays and the eight Logic Works challenges are still here.

## Try it

* **Deck Designer → Create New Bay → Night Shift** takes you down eight floors of gates and tape transports. **Ascent** climbs 72 rows. Both have a checked computer run with the tube.
* **Workbench → Coast to Coast** links two banks two million cells apart. Try **Clock District** to explore twelve banks and 959 devices. Probe a signal and use F9 to travel while the circuit runs.
* Empty creations now expand in every direction. Use the wheel, middle-drag, F to fit, Shift+F for a selection or Home to get back. Use **Map** to jump by coordinates, label a device, name a region or follow a wire.
* Place a **Flag** above steel or tape to bank the current world. On a loss the game restores the last flag. Rewind goes back as far as the flag or the end of the tape. Use **Fence** and **Fall Limit** to set the safe area.

## A safer restart

Hold **R** for **0.75 seconds** in a bay, playtest or live Workbench. Release before the orange bar fills to keep playing. The hold resets once, even if you keep the key down. Pausing, switching screens or losing focus cancels it. E still swaps immediately. **Restart Bay** in the pause menu, **Retry** after a clear, playback restart and editor rotation stay immediate.

## Compatibility and limits

Back up the whole profile before upgrading. Keep the same storage mode. Replace the Mac application or portable game files without removing userdata or portable.flag. On Windows run the newer installer under the same user. Debian packages upgrade in place. Existing bounded worlds keep their behaviour. Save a copy before expanding one. A deck with an expanded member needs v1.3 or later. Sharing unverified creations is still allowed.

Each axis supports −4,000,000 through +4,000,000 cells. Local memory budgets and the 32 MB file limit still apply. Very large circuits can shorten rewind or run more slowly. Search has separate limits. See the field manual, resource measurements and interchange specification under docs in the source.

## Choose your download

- **Windows x86-64** — Run the per-user Setup executable or extract the Windows ZIP and open `punchcard66.exe` alongside its DLLs.
- **macOS Apple Silicon** — Extract the ARM64 ZIP and open **PUNCHCARD '66.app**.
- **Linux x86-64 or ARM64** — Choose `amd64` or `arm64`. Install the Debian package or extract the matching tarball and run `punchcard66` with its adjacent `lib` folder.

Check downloads against `SHA256SUMS`. The Windows files are unsigned and may trigger SmartScreen. The Mac application is ad hoc signed and has no Developer ID or notarisation. Gatekeeper may block it. Linux requires a glibc 2.36+ desktop.

## About this release

All game code is Fortran, from the fixed-step simulation to the pixel renderer and original score. Alex (aljoni) directed and playtested the project. ChatGPT supported planning and review. OpenAI Codex using GPT-6.3 Astra (Extra High reasoning) generated the original implementation, art and audio routines, levels, tests, packaging and documentation. Codex implemented Deck Designer, the solver and Logic Works, including the Workbench, display changes and tests. Codex implemented Extended Address Space and its verification tools. See DEVELOPMENT.md in the source for the full account.

The project source archive contains build instructions, the original brief, test methods and platform guides. The separate runtime source tar provides corresponding third-party materials. Neither source download is needed to play.

This is a source-available release under the PUNCHCARD '66 Non-Commercial Licence 1.0. Free non-commercial forks and monetised gameplay videos, streams and editorial coverage are welcome. Commercial distribution of the game requires prior written permission. Read LICENSE, in particular section 3A, and the separate third-party notices.
