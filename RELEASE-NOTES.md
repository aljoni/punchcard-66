# PUNCHCARD '66 v1.2.0 — The Logic Works Update

Press **L** on the title screen for eight new bays. Try the switch in **Patch Tuesday**, keep the bridge powered, then look for a way to reach the tube. **H** plays a recorded route and returns you to your own run. All eight challenges are available to play and copy independently of the original campaign.

## Workbench

Choose **Deck Designer → Workbench** or open Workbench from **Custom Decks**. Build on an empty sheet or take apart one of ten examples, including a self-connected inverter, a latch made from NOR gates, a full adder, a clocked counter and a music box.

* Place 44 kinds of components, rotate them and connect gold outputs to blue inputs. Four wire channels, explicit junctions and network highlighting help with larger machines.
* Run with **F5**. Click switches, press **P** to pause, **.** to step and **Z** to rewind. Turn on the analyser with **I** and click terminals. Open **Stats** to check sheet coordinates, parts and tape memory.
* Add controlled platforms, doors, sensors and hazards to ordinary bays. The solver and replay verifier use the same synchronous logic as the player. A search can reach its budget on a solvable level. Sharing an unverified puzzle remains possible.
* Share a Workbench as a **.p66bay** with no required objective. Wired puzzles, decks and replays use format 2. Keep the whole user-data folder when upgrading. Older unwired creations, campaign saves and settings are supported. The Logic Works campaign has separate records.

## Display settings

Press **F2**. Keep Classic or select independent game and editor resolutions. A larger editor shows more of a circuit and more scope history. Change the UI size, choose aspect-preserving, integer or stretched output and preview a windowed, borderless or fullscreen mode. Confirm within 15 seconds or the previous display returns.

For the controls, component table, file format, benchmark results and known limits see docs/LOGIC.md, docs/FORMAT.md and docs/PERFORMANCE.md in the source archive.

## Choose your download

- **Windows x86-64** — Run the per-user Setup executable or extract the Windows ZIP and open `punchcard66.exe` alongside its DLLs.
- **macOS Apple Silicon** — Extract the ARM64 ZIP and open **PUNCHCARD '66.app**.
- **Linux x86-64 or ARM64** — Choose `amd64` or `arm64`. Install the Debian package or extract the matching tarball and run `punchcard66` with its adjacent `lib` folder.

Check downloads against `SHA256SUMS`. The Windows files are unsigned and may trigger SmartScreen. The Mac application is ad hoc signed and has no Developer ID or notarisation. Gatekeeper may block it. Linux requires a glibc 2.36+ desktop.

## About this release

All game code is Fortran, from the fixed-step simulation to the pixel renderer and original score. Alex (aljoni) directed and playtested the project. ChatGPT supported planning and review. OpenAI Codex using GPT-6.3 Astra (Extra High reasoning) generated the original implementation, art and audio routines, levels, tests, packaging and documentation. Codex implemented Deck Designer, the solver and Logic Works, including the Workbench, display changes and tests. See DEVELOPMENT.md in the source for the full account.

The project source archive contains build instructions, the original brief, test methods and platform guides. The separate runtime source tar provides corresponding third-party materials. Neither source download is needed to play.

This is a source-available release under the PUNCHCARD '66 Non-Commercial Licence 1.0. Free non-commercial forks and monetised gameplay videos, streams and editorial coverage are welcome. Commercial distribution of the game requires prior written permission. Read LICENSE, in particular section 3A, and the separate third-party notices.
