# PUNCHCARD '66 v1.4.0 — The Phosphor Update

Unit 06 has found the monitor store. Play all twenty challenges, design a bay or run a circuit through a screen of your choice. The original **Classic** picture remains the default.

## Try it

* Press **F3** or choose **Visual Effects** in F2 Settings. Try Soft Bloom, Colour CRT, Green or Amber Phosphor, Vintage Monochrome LCD, Early Colour LCD, Plasma, Vacuum Fluorescent or Modern LCD. Adjust a dial to create your own mix.
* Press **P** for a calibration chart. Drag the divider across the jumping robot or press **S** for a split view. **C** compares with Classic.
* Press **L** to separate Menus, Game, Designer and Workbench. Each remembers its own choice and Custom mix. **Enter** keeps the changes. **Esc** cancels. **F12** immediately restores all four profiles to Classic and resets their custom settings.
* In monochrome Engineering view, drag from a solid output to a hollow input. Look for an X on blocked placements, corner dots on the map’s camera frame and lightning bolts on relays.
* Watch the beam light up Interlock or follow the counter traces on an amber Workbench. Phosphors fade with elapsed display time. The passive LCD cells darken and clear at different rates. All effects are optional.

## Upgrading and comfort

Back up your whole profile. Use the same storage mode as before. Replace the Mac application or portable game files, keeping `portable.flag` and `userdata/` where applicable. Run Windows Setup as the same user or upgrade the Debian package in place. Existing saves, decks, circuits, recordings and resolution preferences remain compatible. Only the local `phosphor.cfg` stores monitor choices. No new data travels with a shared level.

For sharp text or fast motion, try Soft Bloom or Classic. There is no refresh flicker. Reduce trails with Afterglow, LCD Darken and LCD Lighten. Use Economy detail on slower machines. Fine patterns depend on output size and some colours merge on the passive LCD. See docs/PHOSPHOR.md for the full guide and gallery.

## Choose your download

- **Windows x86-64** — Run the per-user Setup executable or extract the Windows ZIP and open `punchcard66.exe` alongside its DLLs.
- **macOS Apple Silicon** — Extract the ARM64 ZIP and open **PUNCHCARD '66.app**.
- **Linux x86-64 or ARM64** — Choose `amd64` or `arm64`. Install the Debian package or extract the matching tarball and run `punchcard66` with its adjacent `lib` folder.

Check downloads against `SHA256SUMS`. The Windows files are unsigned and may trigger SmartScreen. The Mac application is ad hoc signed and has no Developer ID or notarisation. Gatekeeper may block it. Linux requires a glibc 2.36+ desktop.

## About this release

All game code is Fortran, from the fixed-step simulation to the pixel renderer and original score. Alex (aljoni) directed and playtested the project. ChatGPT supported planning and review. OpenAI Codex using GPT-6.3 Astra (Extra High reasoning) generated the original implementation, art and audio routines, levels, tests, packaging and documentation. Codex implemented Deck Designer, the solver and Logic Works, including the Workbench, display changes and tests. Codex implemented Extended Address Space and its verification tools, followed by the Fortran display pipeline, Display Lab, visual captures and tests in this update. See DEVELOPMENT.md in the source for the full account.

The project source archive contains build instructions, the original brief, test methods and platform guides. The separate runtime source tar provides corresponding third-party materials. Neither source download is needed to play.

This is a source-available release under the PUNCHCARD '66 Non-Commercial Licence 1.0. Free non-commercial forks and monetised gameplay videos, streams and editorial coverage are welcome. Commercial distribution of the game requires prior written permission. Read LICENSE, in particular section 3A, and the separate third-party notices.
