# PUNCHCARD '66 v1.0.0

The night shift has gone home. Unit 06 still has twelve bays to fix.

Restore the mainframe one punched card at a time. Switch rails in midair, park magnetic cores, ride the shuttles and shut down live beams. Collect a vacuum tube in every bay for a perfect restoration.

* **Play** with the arrow keys and Space. Use **E** to swap rails after collecting the card.
* **Rewind** with **Z** for up to 15 seconds. Press **H** to see a solution and return to your own run.
* **Keep your progress** across computers. The same campaign format stores unlocked progress, tubes and personal bests on every platform. Valid earlier saves migrate automatically. Portable profiles are opt-in with an empty `portable.flag`.

## Choose your download

- **Windows x86-64** — Run the per-user Setup executable or extract the Windows ZIP and open `punchcard66.exe` alongside its DLLs.
- **macOS Apple Silicon** — Extract the ARM64 ZIP and open **PUNCHCARD '66.app**.
- **Linux x86-64 or ARM64** — Choose `amd64` or `arm64`. Install the Debian package or extract the matching tarball and run `punchcard66` with its adjacent `lib` folder.

Check downloads against `SHA256SUMS`. The Windows files are unsigned and may trigger SmartScreen. The Mac application is ad hoc signed and has no Developer ID or notarisation. Gatekeeper may block it. Linux requires a glibc 2.36+ desktop.

## About this release

All game code is Fortran, from the fixed-step simulation to the pixel renderer and original score. Alex (aljoni) directed and playtested the project. ChatGPT supported planning and review. OpenAI Codex using GPT-6.3 Astra (Extra High) generated the implementation, art and audio routines, levels, tests, packaging and documentation. See DEVELOPMENT.md in the source for the full account.

The project source archive contains build instructions, the original brief, test methods and platform guides. The separate runtime source tar provides corresponding third-party materials. Neither source download is needed to play.

This is a source-available release under the PUNCHCARD '66 Non-Commercial Licence 1.0. Free non-commercial forks and monetised gameplay videos, streams and editorial coverage are welcome. Commercial distribution of the game requires prior written permission. Read LICENSE, in particular section 3A, and the separate third-party notices.
