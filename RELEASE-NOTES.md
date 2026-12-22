# PUNCHCARD '66 v1.1.0 — The Deck Designer Update

Unit 06 has a new workbench. Choose **Deck Designer → Start Guided Build** for your first repair. Drag out a bridge, place a card and press **F5** to play. Press it again to return with your selection, view and undo history intact.

* **Create** from a blank grid, three examples or a copy of any of the twelve original bays. Paint, select and move parts, adjust shuttles and beams, inspect connections and undo up to 128 changes. Wider bays scroll during play.
* **Share offline** from Custom Decks. Export bays, campaigns of up to twelve bays and self-contained runs. Import through the file picker or drop a file on Custom Decks. Use a new filename for each export.
* **Test at your own pace.** The optional solver tries real inputs. Watch, step through or export a computer route. Full playtests can earn Creator Verified. Computer routes earn Machine Verified and never award player records. After a gameplay change, the desk retries earlier inputs and marks a successful recheck Replay Verified. It tracks the tube separately. Open Solve to inspect a failed recording.
* **No proof required.** Keep drafts, share unverified levels and skip a custom campaign bay with **K** while paused. Skipping awards nothing. A search limit cannot establish impossibility.
* **Upgrade safely.** Existing campaign progress and preferences use the same format. Close the game and back up the profile, including the new `decks` folder. Keep portable data beside the replacement application. Custom files require v1.1.0.

**Save** keeps a bay or deck in Custom Decks. The editor also makes periodic recovery copies. Play a custom campaign to resume later with its own best times and tubes. In a custom replay, press Space to pause, the arrow keys to change speed or the full stop key to step one tick.

The solver uses bounded heuristics. Recordings last up to ten minutes. The panel font shows a fallback for unsupported characters. Full Details uses system fonts.

## Original campaign

* **Play** with the arrow keys and Space. Use **E** to swap rails after collecting the card.
* **Rewind** with **Z** for up to 15 seconds. Press **H** to see a solution and return to your own run.
* **Keep your progress** across computers. The same campaign format stores unlocked progress, tubes and personal bests on every platform. Valid earlier saves migrate automatically. Portable profiles are opt-in with an empty `portable.flag`.

## Choose your download

- **Windows x86-64** — Run the per-user Setup executable or extract the Windows ZIP and open `punchcard66.exe` alongside its DLLs.
- **macOS Apple Silicon** — Extract the ARM64 ZIP and open **PUNCHCARD '66.app**.
- **Linux x86-64 or ARM64** — Choose `amd64` or `arm64`. Install the Debian package or extract the matching tarball and run `punchcard66` with its adjacent `lib` folder.

Check downloads against `SHA256SUMS`. The Windows files are unsigned and may trigger SmartScreen. The Mac application is ad hoc signed and has no Developer ID or notarisation. Gatekeeper may block it. Linux requires a glibc 2.36+ desktop.

## About this release

All game code is Fortran, from the fixed-step simulation to the pixel renderer and original score. Alex (aljoni) directed and playtested the project. ChatGPT supported planning and review. OpenAI Codex using GPT-6.3 Astra (Extra High) generated the original implementation, art and audio routines, levels, tests, packaging and documentation. Codex implemented the editor and solver. See DEVELOPMENT.md in the source for the full account.

The project source archive contains build instructions, the original brief, test methods and platform guides. The separate runtime source tar provides corresponding third-party materials. Neither source download is needed to play.

This is a source-available release under the PUNCHCARD '66 Non-Commercial Licence 1.0. Free non-commercial forks and monetised gameplay videos, streams and editorial coverage are welcome. Commercial distribution of the game requires prior written permission. Read LICENSE, in particular section 3A, and the separate third-party notices.
