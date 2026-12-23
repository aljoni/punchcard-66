![PUNCHCARD '66 on a punched card beside Unit 06 and a reel-to-reel tape drive](docs/banner.png)

# PUNCHCARD '66

A **puzzle platformer and programmable machinery sandbox** inside a 1960s mainframe. Jump through 28 bays, build digital circuits and punch a new soundtrack for the mainframe. Every pixel, jump and note is programmed in Fortran.

> **How this game was made**
>
> Alex (aljoni) conceived and directed the project, set the technical constraints, provided the infrastructure, reviewed the work and playtested the game. ChatGPT helped develop the idea, requirements and prompts. **OpenAI Codex using GPT-6.3 Astra (Extra High reasoning)** generated and implemented the original game, including the Fortran source, level designs, procedural artwork, music, tests, packaging and documentation. Codex also implemented Deck Designer, the solver, Logic Works, extended worlds, Display Lab, paper machinery, controller input and Music Hall. Alex chose the musical direction and sourced the licensed Canon edition. Codex built the synthesiser, electronic arrangements, MIDI Import Studio, Mixing Desk, interface and verification tools. [Read the development account](DEVELOPMENT.md).

[Play](#download-and-play) · [Music Hall](docs/MUSIC.md) · [Controller guide](docs/CONTROLLER.md) · [Paper Programming](docs/PAPER.md) · [Display Lab](docs/PHOSPHOR.md) · [World map](docs/ADDRESS-SPACE.md) · [Logic Works](docs/LOGIC.md) · [Deck Designer](docs/DESIGNER.md) · [Controls](#controls) · [Screenshots](#inside-the-machine) · [Build](#build-from-source) · [Contribute](CONTRIBUTING.md)

The night shift has gone home. The mainframe has stopped. Fortunately, Unit 06 is small enough to climb inside.

![Unit 06 jumps between platforms, collects the card and restores Cold Start](docs/play.gif)

Recover each bay's gold Key Card, rewire its platforms and reach the **OUT** door. Ride tape transports, push magnetic cores into sockets and find a route back past the live beams. Every original bay has an optional vacuum tube to collect and a personal best to beat.

## The Mixing Desk Update · v1.8.0

**How much paper does a bass line need?** Drop a MIDI file onto the title screen and listen to one part in the **MIDI Import Studio**. Bring the other players in, loop a tricky passage and move the faders while the music plays. Choose **Build Machine** to see the whole arrangement laid out in Workbench, right down to the holes that play each note.

| Rehearse a passage in the Studio | Mix the title music live |
| --- | --- |
| ![Selecting parts of the Canon, checking the paper clock and looping a passage](docs/music/rehearsal.gif) | ![Moving a piano fader, changing from Vintage to Clear and finding the flute](docs/music/console.gif) |
| **Check the timing before you punch** | **Hear the cello on its own** |
| ![The Machine page reports timing errors, spare columns and 372 cards for this import](docs/music/bill.png) | ![The Mixing Desk with the first strip soloed and Clear selected](docs/music/solo.png) |

* **Keep the beat.** Automatic tries 119 reader speeds against the tempo map. It spends extra paper whenever that improves timing. On an accuracy tie, Automatic saves paper and Precision keeps the finest grid. Economy favours smaller stacks. Manual puts you in charge of every tick.
* **Choose the sound.** Press **H → Mixer → Open Mixing Desk** at the title. Compare **Vintage** and **Clear**, solo the flute or save a personal mix for the room.
* **Listen on the floor.** Press **F5** on the finished board. The readers play the same punched events you rehearsed. Prefer to hear the paper advance too? Turn on **Reader FX** in the Music Hall mixer.

[Rehearse your first arrangement](docs/MUSIC.md#bring-a-midi-score) · [Read the timing and stock estimates](docs/MUSIC.md#read-the-machine-bill) · [Save and share a mix](docs/MUSIC.md#adopt-share-and-recover)

## The Music Hall Update · v1.7.0

**You can pull a wire out of the title music.** Press **H** or the right shoulder button at the title. Five card readers share a clock to play *Gymnopédie No. 1*. Choose **Walk Floor** to visit the equipment with Unit 06. Solo the flute, follow a wire or take the whole arrangement into Workbench with **Edit a Copy**.

| Follow the card through the reader | Walk down the aisle with Unit 06 |
| --- | --- |
| ![The title machine playing a short interpretation of Satie on five racks](docs/music/room1.png) | ![A music box and its signal lamps share the same holes](docs/music/garden.gif) |
| **Four readers, 180 cards, a complete Canon** | **Shape a voice and try it on the keys** |
| ![The first violin on the Canon in D machine](docs/music/room2.png) | ![Four Synthesiser Rack voices playing the same pattern on the audition keys](docs/music/voices.gif) |
| **The original v1.7 MIDI press** | **Trace a music box in Workbench** |
| ![The MIDI press estimates the score before punching cards](docs/music/midi.png) | ![An editable music box circuit driving eight lamps](docs/music/live.png) |

* **Start small.** In **Rooms**, find **Card Carousel**, choose **Edit a Copy** and press **F5**. The same holes drive notes and lamps. Change the clock period from ten ticks to five and the melody doubles in speed.
* **Bring a score.** Drop a MIDI file on the title screen. Pick from 18 editable voices for each part and build a board of real paper, readers and instruments. Share the `.p66bay` and it plays without the MIDI.
* **Change the soundtrack.** Assign a machine to the title, campaign, Logic Works, Paper Programming or Workbench. Restore the factory music at any time. Personal copies survive.

[Illustrated Music Hall manual](docs/MUSIC.md) · [Paper encodings](docs/MUSIC.md#what-a-column-means) · [How the Canon is pressed](music/canon/README.md)

The title is a new miniature after Erik Satie's *Gymnopédie No. 1*. Johann Pachelbel's *Canon per 3 Violini e Basso* uses the [Mutopia edition maintained by Michael Fischer v. Mollard](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2047), adapted for electronic instruments and punched cards. The MIDI edition and musical adaptation retain [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) rights, including commercial reuse with attribution. See [music credits and terms](THIRD-PARTY.md#musical-material).

## The Operator Update · v1.6.0

**Take the controls from the sofa.** Jump for a moving lift, swap the rails in mid-air and rewind the landing. Then open Workbench and wire all twelve outputs of a card reader, one click at a time.

| Tune the controls | Pick a terminal, wire it and follow its signal |
| --- | --- |
| ![Using the pad to adjust response, rebind an action and check both sticks](docs/operator/operator.gif) | ![Selecting the twelfth output, connecting a lamp and preparing stock](docs/operator/wire.gif) |
| **Check the sticks and triggers** | **Give your creation a name** |
| ![Live Test showing stick travel, triggers and active contacts](docs/operator/diagnostics.png) | ![Typing SHIFT 6 on the built-in operator keyboard](docs/operator/typing.png) |

* Connect an SDL3 gamepad and press **Menu** on the title screen. Choose **Input** with the west face button, or press **F4** on a keyboard. Adjust both sticks, change bindings or try a short vibration test.
* Use the D-pad for one cell at a time, the right stick for fine positioning and **View** for editor commands. Name creations, jump to coordinates and share through the local exchange folder with the built-in keyboard.
* **Lost the picture?** Hold **View + Menu** together for 1.2 seconds or press **F12** for Safe Classic. Keep holding to 3.5 seconds to reach the fixed input controls.

The demonstrations use virtual SDL gamepads and frames drawn by the game. Physical controller testing is pending. Labels, battery status and vibration depend on your device and its driver.

[Illustrated controller guide, troubleshooting and hardware checklist](docs/CONTROLLER.md) · [How the game renders its own promotional artwork in Fortran](DEVELOPMENT.md#let-the-game-print-its-own-cover)

## The Paper Programming Update · v1.5.0

**Try it in two holes.** Press **B** on the title screen, then open *Key Punch*. On the keypunch beside Unit 06, punch rows **12** and **0** in the first column. Put the card into the reader's head. Watch the bridge appear.

![Unit 06 punches two holes, loads a card and crosses the bridge in Key Punch](docs/punching.gif)

Take a shift in **eight new bays**. Feed an ordered stack, sort the mail and make a machine print the very card you need. Hold Z to see the holes close up again. Press H to follow a recorded solution.

| 80 columns · 12 independent signals | A loop of eight-track tape |
| --- | --- |
| ![Card with a diagonal lamp pattern in the keypunch](docs/paper-card.png) | ![Paper loop at four times magnification](docs/paper-tape.png) |

**Deck Designer → Workbench → Paper Machines** opens ten examples you can take apart. Change the lights at a junction, invert a copy one row at a time or write a tune for the tape organ. A punched hole makes a signal. The wiring decides what that signal means.

| The Programme Room · bring two floors online | Tape Organ · punch a tune |
| --- | --- |
| ![Unit 06 at the keypunch between the reader, punch and tape drive](docs/paper-room.png) | ![Looping tape driving eight buzzer circuits in Workbench](docs/paper-organ.png) |

<details>
<summary>Follow a stack from the bag through a duplicator and sorter</summary>

| Carry two orders | Punch the copies | Sort by the final hole |
| --- | --- | --- |
| ![Two lift orders in Unit 06's bag](docs/paper-stack.png) | ![The punch at column 18 with two completed cards](docs/paper-punch.png) | ![A reader selecting between two stores in Sorting Office](docs/paper-sorter.png) |

In *Duplicator*, pause with **P** and step with **.** to see the twelve row signals move across together. In *Sorting Office*, change the last hole on the top row, then watch which store gets the card. The same reader can make either decision.

</details>

[Start with the field manual](docs/PAPER.md) · [Build a duplicator](docs/PAPER.md#2--duplicate-a-card) · [Share a programme](docs/PAPER.md#share-offline)

## The Phosphor Update · v1.4.0

**One computer, a museum of monitors.** Press **F3** and turn the selector to Colour CRT. Watch the tape reels through curved glass, or switch to Vintage Monochrome LCD and follow the trail behind Unit 06. Drag across the preview to see what changed.

![The same Cold Start run on Classic, Colour CRT, Vintage Monochrome LCD and Amber Phosphor](docs/phosphor.gif)

*The top row shows Classic and Colour CRT. Below are the passive LCD and Amber Phosphor.*

| Soft Bloom | Colour CRT | Vintage Monochrome LCD | Early Colour LCD |
| --- | --- | --- | --- |
| [![Light spills from the card and beam](docs/screen02.png)](docs/screen02.png) | [![Interlock on a curved CRT](docs/screen03.png)](docs/screen03.png) | [![Interlock in eight shades of olive](docs/screen06.png)](docs/screen06.png) | [![Interlock with a portable backlight](docs/screen07.png)](docs/screen07.png) |
| **Green Phosphor** | **Amber Phosphor** | **Vacuum Fluorescent** | **Custom** |
| [![Title reels on a green terminal](docs/terminal.png)](docs/terminal.png) | [![Clock District on an amber analyser](docs/scope.png)](docs/scope.png) | [![A cyan instrument display](docs/screen09.png)](docs/screen09.png) | [![Cyan VFD with a stronger RGB mask](docs/screen11.png)](docs/screen11.png) |

Open any still to see the dots and scanlines at their original size. [Compare all eleven settings on the same bay](docs/PHOSPHOR.md#gallery--interlock).

### Try the Display Lab

![Unit 06 on the test rig in Display Lab](docs/monitor.png)

Keep the original screen for precise editing, put green phosphor on the title reels and run a circuit in amber. **L** separates the four profiles. **P** brings up a calibration chart. **Enter** applies your changes and **Esc** cancels. **Classic** is the default. **F12** immediately resets all four screens, including your custom mixes. [Display Lab controls, comfort settings and gallery](docs/PHOSPHOR.md) · [CPU timings and memory](docs/PERFORMANCE.md)

## The Extended Address Space Update · v1.3.0

**How far can you run a wire?** In *Coast to Coast* the switch and its counter sit two million cells apart. Turn it on, open **Map** and jump to **East 1**. The clock keeps ticking while you travel.

| Climb Carrier Ascent | Map the eight floors of Night Shift |
| --- | --- |
| ![Unit 06 jumps along rising rails to a checkpoint](docs/tower.gif) | ![The Address Map with three named stops and a floor plan](docs/atlas.png) |

* Choose **Deck Designer → Create New Bay** for *Night Shift* and *Ascent*. Place flags above steel or tape to save a checkpoint. Set your own walls and maximum drop.
* Choose **Workbench → Clock District** to explore twelve banks of counters. Name devices, mark regions and follow wires across the map. **F9** opens the map during a live run.
* Build in all four directions. Both axes reach ±4,000,000 cells. Storage grows with the parts you place. Older bays keep their boundaries until you choose **Expand**.

![A running bank in Clock District above three live signal traces](docs/bank.png)

[Explore the examples and navigation controls](docs/ADDRESS-SPACE.md) · [See the distance benchmarks](docs/PERFORMANCE.md)

## Logic Works

**Press L on the title screen** and choose *Patch Tuesday*. A switch, a gap and a handful of retractable tiles are all you need for your first circuit. The next seven bays introduce inversion, gates, memory and timing. Each has a tube, a recorded solution and an editable template.

![Unit 06 operates a switch and crosses a powered bridge in Patch Tuesday](docs/logic.gif)

**Deck Designer → Workbench** gives you a blank sheet, ten logic examples and ten paper machines. Connect a NOT gate to itself, pause and advance one tick at a time. Wire the result to a counter. Add lamps or a buzzer. There are 52 components, four electrical channels and separate paper chutes, and you can rewind the entire circuit. Share a creation without a robot, exit or completion test.

| Wire a counter | Watch its outputs |
| --- | --- |
| ![Workbench wiring and component drawer](docs/design.png) | ![Binary Count running with live signal traces](docs/count.gif) |

**Programme machinery in a playable bay.** Connect sensors to gates and clocks to drive doors, bridges and shuttles. Press **I** during a test to open the logic analyser. Probe a terminal, rewind and step through the signals to see exactly when a platform moves.

Press **F2** to choose separate game and editor resolutions. Try 1,024 × 576 in the editor, zoom with the wheel and use **Fit** to find your way back. Classic 512 × 288 remains the default.

[Build your first circuit](docs/LOGIC.md) · [Wide Workbench](docs/wide.png) · [Display controls](docs/settings.png) · [Performance and limits](docs/PERFORMANCE.md)

## Deck Designer

![Unit 06 builds a bridge, places a punched card and tests the crossing](docs/edit.gif)

Choose **Deck Designer → Start Guided Build**. Unit 06 walks you through your first bay. Drag out a bridge, place the gold card and press **F5** to try it. F5 brings you straight back. Start from a blank card, borrow any campaign layout or explore three examples. The original campaign stays intact.

![Master Clock open in Deck Designer, with a shuttle selected and its route shown](docs/designer.png)

**Custom Decks** keeps your creations and records separate from the original bays. Export a single bay, a whole campaign or a recording. A friend can drop the file on Custom Decks and play offline. No account, upload or proven solution required. When paused in a custom campaign, **K** skips a bay without awarding a clear or a tube.

![The optional solver finds a route through Night Mail with its tube](docs/solver.png)

**Solve** tries ordinary controller inputs. Watch the computer's route, try for a faster one or leave the puzzle open. A limit tells you where the search stopped. It cannot prove a bay impossible. Edit a verified bay and the desk quietly tries the last inputs again. Human and computer recordings stay separate.

[Build, play and share](docs/DESIGNER.md) · [Solver and measurements](docs/SOLVER.md) · [File format](docs/FORMAT.md)

## Download and play

Under [Releases](https://github.com/aljoni/punchcard-66/releases), expand **Assets** for the version you want. The Mixing Desk requires v1.8.0 or later. Music Hall starts at v1.7.0. Gamepad support starts at v1.6.0. The source archives are for developers. Players need one of the following downloads.

| System | Download | Start the game |
| --- | --- | --- |
| Windows 11 x86-64 | `PUNCHCARD-66-Setup-x86_64.exe` | Install for your account and open **PUNCHCARD '66** from Start. |
| Windows x86-64, standalone | `PUNCHCARD-66-Windows-x86_64.zip` | Extract everything, open `Punchcard66` and double-click `punchcard66.exe`. Keep the DLLs beside it. |
| macOS on Apple Silicon | `PUNCHCARD-66-macOS-arm64.zip` | Unzip, move **PUNCHCARD '66.app** to Applications and open it. |
| Linux x86-64 | `punchcard-66-linux-amd64.deb` or `punchcard-66-linux-amd64.tar.gz` | Install the Debian package or extract the archive and run `./punchcard66` inside the folder. |
| Linux ARM64 | `punchcard-66-linux-arm64.deb` or `punchcard-66-linux-arm64.tar.gz` | Use the same steps on a 64-bit ARM desktop. |

Linux needs glibc 2.36 or later and a desktop with X11 or Wayland. Keep the extracted `lib/` folder. Debian packages add a Games menu entry and the `punchcard66` command. You can play offline.

**Before opening a download**, compare its SHA-256 digest with `SHA256SUMS` from the release. Use `Get-FileHash` in PowerShell, `shasum -a 256` on macOS or `sha256sum` on Linux. Windows binaries are unsigned, so SmartScreen may warn about an unknown publisher. The Mac app has an ad hoc signature without Developer ID or notarisation. Gatekeeper may block it. If you trust the source, see [Apple's opening guidance](https://support.apple.com/en-gb/102445). You can also build locally.

## Inside the machine

| Title screen | Bay 01 · Cold Start |
| --- | --- |
| ![Title screen with a punch card, tape drive and robot](docs/front.png) | ![First jumps above a live circuit](docs/early.png) |
| **Bay 12 · Master Clock** | **Solution playback · Interlock** |
| ![A core, lift, relay and two sets of rails](docs/room.png) | ![Playback with the current inputs shown below the room](docs/solution.png) |
| **Bay Select** | **Operator Guide** |
| ![Select a bay and review tube collection and best times](docs/select.png) | ![In-game instructions showing movement and puzzle controls](docs/guide.png) |

The six views come directly from the game renderer. The windows below show the original v1.0 applications. Select an image to inspect the full capture.

| macOS · Apple Silicon | Windows 11 · x86-64 | Linux · ARM64 |
| --- | --- | --- |
| [![Cold Start on macOS](docs/macos.png)](docs/macos.png) | [![Return Address on Windows 11](docs/windows.png)](docs/windows.png) | [![Cold Start on Debian with Openbox](docs/linux.png)](docs/linux.png) |

These native window captures show earlier builds with the old R hint. Hold R for 0.75 seconds from v1.3 onwards. Alex captured the Windows window during personal playtesting. The Mac and Linux windows show automated playback. Linux used Openbox on a virtual X11 display.

## Controls

For a gamepad, see the [default layout and controller guide](docs/CONTROLLER.md). Press **F4** for Input, including keyboard and mouse bindings. The tables below use the keyboard defaults.

| Key | Action |
| --- | --- |
| Left / Right or A / D | Move. Walk into a striped core to push it. |
| Space, Up or W | Jump. Tap for a short hop or hold for maximum height. |
| E or X | After picking up the card, exchange the A and B rails. Works in midair. |
| Z | Hold to rewind up to 15 seconds at triple speed. The bar above the instructions shows stored history. |
| Hold R for 0.75 seconds | Restart the current bay from the entrance, clearing its clock and checkpoint. Release early to cancel. |
| H | Watch this bay's solution when available. H or Esc returns to your original position. |
| Esc | Pause or go back. Choose **Title Screen** in the original campaign or **Leave Bay** in a custom run. |
| Arrows, Enter or Space | Navigate menus and confirm. On a clear, Enter goes forward. |
| F2 | Display settings. Preview for 15 seconds, then keep or revert. |
| F3 | Display Lab. Select a screen, try a preset or tune a Custom mix. |
| F12 | Immediately reset the four profiles and their Custom settings to Classic defaults. |
| F9 / Home / Shift+Home | Open the Address Map, return to zero or find the spawn on a creation. |
| F / Shift+F at the desk | Fit the creation or selection. Use Ctrl or Command with G to jump to a cell or F to find a chip. |
| F11, or F outside the editor | Preview borderless fullscreen or windowed mode. Drag the window edge to resize. |
| B | Open Paper Programming from the title screen or the paper desk in a paper creation. |
| L | Open Logic Works from the title screen or change circuit visibility in a wired bay. |
| E | Operate a nearby switch or button. A collected card also changes rail phase. |
| P / F5 | In the designer, change layers or run the creation. In a live Workbench, P pauses and F5 returns to editing. |
| I / . / Z | In a live Workbench, toggle the analyser, advance one tick or rewind. |
| H at the title or in the idle circuit editor | Visit Music Hall. Use its Mixer for separate volume controls. |
| M | Toggle music and effects together. |

The orange bar fills while you hold **R**. You can keep moving and swapping rails. Pausing, opening another screen or switching away cancels the hold. For an immediate restart, choose **Esc → Restart Bay**. A tap still retries a cleared bay, restarts a custom recording or rotates a selected device while editing.

![The segmented orange reset indicator and release instruction below the playing field](docs/reset.png)

## Reading the circuit

The gold card turns on **A**. Solid striped rails support the robot and loose cores. Dotted rails let both fall through. Jump through these rails and the blue shuttles from below. The cream steel platforms block movement on every side.

Push a gold core onto each socket marked with a down arrow. A seated core turns green, stays locked and makes a useful step. Belts move loose cores and the robot. Touch each relay marked with a lightning bolt to switch off the beams. The squares and circles at the top show socket and relay progress. The current below the platforms is always live.

### Rewind and solution playback

Each original bay hides one optional vacuum tube. Custom bays can omit it. Bring it through OUT to bank it. A fall or a live beam triggers a short automatic rewind. You can rewind farther with Z. The personal-best clock keeps running while you rewind. Pausing or watching a solution stops that clock. Press **H** to watch the recorded controller inputs from the beginning of the bay. Press **H** again or **Esc** to return to the exact moment you left. Playback never awards credit.

**Bay Select** shows unlocked rooms, best times and banked tubes. The game saves after a clear or sound change.

## Saves and portable mode

* **Windows** uses the Saved Games known folder, usually `%USERPROFILE%\Saved Games\Punchcard66\`.
* **macOS** uses `~/Library/Application Support/Punchcard66/`.
* **Linux** uses `$XDG_DATA_HOME/punchcard66/` or `~/.local/share/punchcard66/`. Preferences use `$XDG_CONFIG_HOME/punchcard66/` or `~/.config/punchcard66/`.

All editions default to these locations. To use separate portable data, create an empty `portable.flag` next to the executable, or beside the .app on macOS. Saves then live in the adjacent `userdata/` folder. Removing the flag restores standard behaviour and leaves portable files intact.

With the game closed, back up `campaign.sav`, `settings.cfg`, `display.cfg`, `phosphor.cfg` (if present) and the `decks/` folder. The editor saves a recovery copy every 30 seconds of active editing with unsaved changes. Legacy saves migrate automatically on first normal launch and stay intact. To reset progress, leave `migration.done` in place and move only `campaign.sav` aside. [Backup, restore, conflict resolution and safe reset](docs/USER-DATA.md)

## Why Fortran?

It started with a fairly innocent question. Why was old Fortran so terse? A conversation about fitting a program onto punched cards led to another question. Could Fortran draw graphics?

Apparently it could. Somewhere between the first pixel and the twelfth puzzle, the experiment acquired a rewind button, a soundtrack and a maintenance robot with a better understanding of magnetic storage than most of us.

## Build from source

Use a fresh checkout, GNU Fortran and SDL 3.4 or newer for the built-in [PNG exporter](DEVELOPMENT.md#let-the-game-print-its-own-cover). The game calls SDL3 through its C ABI. The compiler builds native code directly. There is no game engine, transpiler or scripting runtime.

**macOS ARM64** needs Apple's command line tools and Homebrew. Use a local folder outside synchronised storage, as Finder metadata can interfere with signing.

```sh
brew install gcc sdl3
make test test-storage
make app
open "PUNCHCARD '66.app"
```

**Windows x86-64** uses [MSYS2 UCRT64, GNU Fortran, SDL3 and NSIS](docs/WINDOWS.md). In the prepared UCRT64 shell, run `make windows` for the installer and ZIP.

**Linux** needs GNU Fortran, Make and the SDL3 development files. On a distribution providing `libsdl3-dev`, run the following.

```sh
sudo apt install gfortran make libsdl3-dev
make test test-storage
make run
```

For distributions without SDL3, `make linux-amd64` or `make linux-arm64` uses Docker and a pinned SDL source archive to build both package formats. Use `make linux-dist` when Docker can run both architectures. [Build and release instructions](docs/RELEASING.md) cover all targets.

## Tests and architecture

* `make test` retains the 22,149 original checks. The controller plays 7,916 ticks of recorded inputs across all 12 bays, collecting all 12 tubes. The tests also check collisions, rewind, solution playback, rendering and audio synthesis.
* The same target runs 8,120 interchange checks and 153 editor checks, plus a blind [19-bay search benchmark](docs/SOLVER.md). It compares all thirty simulation registers on every original campaign tick after a save and reload.
* Logic Works adds 11,281 checks in the measured full run, including gate tables, feedback, the reference evaluator, restored circuit states, legacy creations, all eight challenges and display-independent playback. `make logic-art` regenerates the circuit images and animations. `make scale` measures the circuit engine.
* Extended Address Space adds 6,592 checks covering sparse coordinates, checkpoints, legacy data, the four examples and display-independent replay. The same run includes 28 hold-to-reset checks and 6,468 comparisons of complete machine state. `make distance` compares four separations. `make world-art` captures the new screens and gameplay clip.
* Display Lab adds 952 checks to `make test`. Use `make display-bench` for CPU stage timings. With FFmpeg installed, `bash tools/museum.sh` captures the gallery and comparison animation. Pass a destination directory to keep the extended PNG and MP4 collection too. Allow 3 GB of scratch space.
* Paper Programming adds 9,487 checks. Run `make build/feedrate && ./build/feedrate` to [measure transport and storage costs](docs/PERFORMANCE.md). Run `bash tools/pressroom.sh` with FFmpeg to record the new screens and films.
* A further 17,883 checks exercise [moving lifts, rail exchanges and archived recordings](docs/LANDINGS.md).
* `make test-mixing` compares the rehearsal with actual readers, checks exchange and exercises the studio with a virtual controller.
* `make test-music` checks the racks, paper, file conversion, recovery and virtual gamepad route. `make test-canon` rebuilds and compares all 180 cards. `make soundcheck` benchmarks busy machines.
* `make test-operator` runs 772 checks with SDL virtual controllers, including a trip from the title to the keypunch and on to a working reader. This suite is included in `make test`. `make test-social-preview` checks the cover renderer separately.
* `make test-storage` exercises isolated synthetic profiles, migration, corrupt data, portable mode and failed writes.
* `make smoke` opens a short automated game session, resizes the window and checks playback and pause without loading your campaign. [Test methods and manual checks](docs/TESTING.md)
* `make designer-art` regenerates the editor stills and demonstration.
* `make art` regenerates the banner, six game views and short animation with Fortran and FFmpeg. `make preview` encodes a longer video with the original soundtrack. Allow 1 GB of scratch space.

The 60 Hz simulation combines thirty original registers with a packed circuit tape and a reversible journal of changes to paper. Fortran draws the Classic camera and a resizable editor surface and synthesises stereo sound from live signals at 48 kHz. SDL3 presents frames, reports input and plays the samples.

The fixed-form code borrows numbered loops, `COMMON`, `EQUIVALENCE` and computed `GO TO` from the punched-card era. It also uses FORTRAN 77 and later features. Modern modules, array operations and `ISO_C_BINDING` keep the platform interfaces in Fortran too. [Architecture, standards and source inventory](docs/ARCHITECTURE.md)

## Contributing

Start with [CONTRIBUTING.md](CONTRIBUTING.md). The [original brief](PROMPT.md) and [development account](DEVELOPMENT.md) explain why keeping the implementation in Fortran is central to this project.

## Licence and acknowledgements

Copyright (c) 2026 Alex (aljoni), to the extent of rights held. Contributors retain their own rights.

PUNCHCARD '66 is **source available** under the [PUNCHCARD '66 Non-Commercial Licence 1.0](LICENSE). You can play, study, modify and share the game for free, including non-commercial forks and community levels. Selling the game, charging for access, monetising playable builds or including protected materials in commercial products requires prior written permission. [Third-party licences](THIRD-PARTY.md) still apply.

### For content creators

**Yes, you can monetise your videos and streams.** Gameplay recordings, YouTube videos, livestreams, tutorials, reviews and other editorial coverage are welcome. Include the game's visuals and soundtrack, run adverts, accept sponsorships or offer paid access to your coverage. You don't need to ask first. Selling access to the game or distributing its assets commercially outside that coverage still requires permission. See [Section 3A](LICENSE) for the exact terms. If your coverage includes the Canon, include the [music credit and CC BY 4.0 link](THIRD-PARTY.md#musical-material) and note any changes.

Thanks to the GNU Fortran, SDL, MSYS2, MinGW-w64, Debian, Homebrew and NSIS contributors whose work makes these native builds possible. The project is independent and has no official OpenAI endorsement.
