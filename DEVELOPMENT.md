# How PUNCHCARD '66 came to be

Why did old Fortran programs say so much with so few characters? A conversation about fixed columns, punched cards and terse names led Alex to ask whether Fortran could draw graphics. Then came a more interesting test. Could someone enjoy an entire game before finding out what language it was written in?

The result is Unit 06's night shift. The machine is fictional. The compiler is real.

## Who did what

This project used substantial AI generation from the outset. Alex identifies the development configuration as **OpenAI Codex using GPT-6.3 Astra with Extra High reasoning**. This is the project's account of its development, rather than an inference from the source or a claim that the model setting can be reproduced from Git history.

**Alex (aljoni)** originated the idea and motivation, specified the requirements, set the creative direction, chose the architectural constraints and made the technical and release decisions. Alex provided development infrastructure, reviewed results, gave feedback and personally playtested the game. Alex owns and maintains the project. The scope of rights in individual materials is a separate question.

**ChatGPT** collaborated on ideas and technical discussions, helped turn the requirements into prompts and supported development guidance and review.

**OpenAI Codex** generated and implemented the Fortran game, levels, mechanics, procedural artwork and synthesised sound. Codex also wrote the tests, ran builds, investigated failures and implemented fixes, assembled the cross-platform packages and Windows installer, and prepared documentation and release automation. The initial public commit collects that work. The author identity on the commit records responsibility for the repository. It does not mean Alex hand-wrote the generated code.

The project is independent of OpenAI. The [edited original brief](PROMPT.md) describes the starting point. Later requirements added Linux and Windows releases, the themed installer, migration and portable saves. The [test record](docs/TESTING.md) separates automation from human checks.

## Three decisions that shaped the game

### A tape of inputs

Recording the robot's coordinates would have produced a convincing demonstration even if the physics later changed. Instead a small Fortran pilot plays the rooms at build time. The game feeds the resulting button states back through the same simulation. A change that makes the twelfth tube unreachable can fail the build before anyone has to play the first eleven rooms again.

Rewind has a different job. It restores a thirty-word snapshot, including which core is moving and what the shuttle clock says. The best-time clock stays outside that snapshot, so winding back a bad jump still costs time. Watching a solution saves an extra snapshot and suspends the attempt.

### A screen in memory

The first subscript of a Fortran array varies fastest. With `pic(x,y)`, a horizontal span is contiguous. A few clipped drawing routines, glyph masks and palette values are enough to make the cabinet, indicators and robot. The software renderer also paints the README images, game icon and Setup artwork. The same font routines that label a relay stamp the title into a punched card.

An 800-sample block at 48 kHz lasts exactly one simulation interval. The audio device drains a small queue independently of drawing, so a slow frame does not change the pitch of the tune.

### One shared source tree

SDL3 and operating-system functions sit behind Fortran interoperability declarations. Windows needs UTF-16 known-folder paths. Linux separates XDG data and preferences. A signed Mac application must leave portable files outside the bundle. All three use the same campaign encoding and validation.

Public packaging adds a different test. A binary can pass its simulation tests and still fail on a player's computer if it finds a compiler DLL only through a developer's search path. The Windows verifier launches the extracted game with a system-only path, checks the loaded DLLs and runs an isolated installer lifecycle.

See [Architecture](docs/ARCHITECTURE.md) for the fixed-form and modern Fortran split, and [User data](docs/USER-DATA.md) for migration and recovery.

## v1.1.0 · Letting operators build the machine

Alex specified the editor workflow, sharing rules, optional solver and separation of creator, computer and revalidated recordings. Codex implemented the integrated workbench, examples, search and tests, prepared the documentation and exercised the local packaging tools. The model description above records Alex's account of the original project. Alex personally playtested Deck Designer, confirmed that it worked and authorised preparation of the v1.1.0 draft. The platform and installer regression results are recorded separately in [Testing](docs/TESTING.md).

The first question was whether an edited copy of Master Clock would still play like Master Clock. A template reads the actual room wiring. The tests then save, reload and replay each original layout, comparing every register at each tick. That made the existing game a precise test of the new representation.

A second question came from creators. Why ask someone to beat the same puzzle again after moving a lamp? The desk compares the parts that drive the simulation. A change to those parts suspends the proof and queues the previous buttons for replay. A separate, optional best-first search can try new routes. It has no campaign solutions to consult. [The benchmark](docs/SOLVER.md) includes two sealed rooms to check the words shown when a search runs out of options.

The editor uses modern derived types for owned recordings and undo snapshots. The thirty-word fixed-form machine still decides whether the jump lands.

## v1.2.0 · The Logic Works Update

Alex proposed a programmable mainframe, set the synchronous rules and asked for both beginner puzzles and room for large engineering projects. Two later requests changed the design. The first questioned a prototype's 384-component and 1,024-wire ceiling. The second asked for more usable screen space while keeping Classic. Codex implemented these changes, the circuit engine, Workbench controls and instruments, eight campaign bays, ten sample circuits, fixtures, tests and packaging changes. The original ChatGPT and Codex disclosure above describes the origins of the project. The v1.2 measurements come from automated testing and inspection of renderer output.

A single inverter connected to itself was an early design test. A recursive evaluator might never return. Sampling the old state and committing all new states together gives a square wave with a period of two ticks. The same rule makes the two NOR gates in the memory example instructive. You can follow a pulse across the loop one tick at a time.

The early fixed rack gave way to allocatable chip and lead records, a compiled terminal map and per-device bit fields in a separate rewind tape. A long shared wire exposed a second problem. A drawing pass could repaint the same trunk many thousands of times. Visible span batching reduced that cost while leaving the evaluator alone. [Benchmarks](docs/PERFORMANCE.md) separate tick time from drawing, file conversion and history memory.

The largest useful display change was to give the editor its own drawing surface. The camera in a recorded run still covers the same 512 × 288 view. That lets a wide engineering desk show additional components and traces without changing a jump or sensor sample. Comparing the full state after every input in Night Dispatch checks the separation. Pixel tests also check the seven-segment readout for all hexadecimal values.

Alex (aljoni) personally tested Workbench in v1.2.0, including component placement, wiring and workspace zooming.

The original campaign and earlier saves remain separate. The new reader accepts old text records and only writes the newer format for circuitry and Workbench. A future world-size change will have to address physical collision storage and format limits explicitly. This version keeps finite rooms and sheets.

## v1.3.0 · The Extended Address Space Update

Alex set the goal of building a machine whose far end might be a million cells away. A key constraint was that an unseen clock must keep time. Codex implemented the signed addressing, navigation, examples, checkpoints, compatibility tests, measurement tools and packaging updates in this development branch. The gameplay and editor changes are Fortran.

The original machine has a deliberately small register file. Replacing it wholesale would have complicated comparison with the old controller recordings. Instead, physical contacts now query signed cells, each occupied cell has a 64-bit address and the three fall counters use a parallel tape. A checkpoint captures the current state once. The renderer can skip drawing a distant machine while the simulation continues to clock it.

Two practical tests shaped the result. A mouse release after a map jump could move the editing cursor a second time. The window test now clicks near the plotted machine, where a two-pixel error could otherwise mean thousands of cells. Also, a rewind input has to mean the same thing on two computers. Expanded playable circuits therefore use the same tape allowance on every host. The engineering bench still honours the operator's larger configurable budget.

The [field manual](docs/ADDRESS-SPACE.md) uses frames from the software renderer. The [distance experiment](docs/PERFORMANCE.md) moves two banks without changing their circuit and compares every device word after every tick. During v1.3 playtesting, Alex found that reaching for E could wipe out a long run with an accidental tap of R. Codex added a 0.75-second hold with a segmented orange bar below the playing field. The robot can still move and swap rails during the hold. A separate input clock keeps the gesture independent of the circuit rate and recorded routes.

## v1.4.0 · The Phosphor Update

Alex asked what the same computer would look like connected to a museum's worth of displays. Two constraints shaped this update. Existing players should see the original picture until they opt in, and a different monitor must never change a jump, a circuit or a saved solution. Alex set the brief and the Fortran constraint. Codex implemented the Fortran processing passes, interface, instruments, checks, capture tools, packaging changes and documentation. The development captures come from the running renderer. FFmpeg handles encoding.

The first useful comparison was a jump. A terminal leaves light behind the robot. An LCD has to move its cells towards both a darker and a lighter target. The first slow-panel treatment made the robot difficult to follow. Mixing in some immediate response brought the outline back. Keeping that fast contribution out of the stored history kept the slow part consistent at different refresh intervals. The split chart shows both the grey steps and a moving bar.

Full-size colour processing was expensive on the CPU. The final version diffuses highlights on a small grid, looks up static glass geometry and spreads independent rows over a small pool of SDL threads. The same Fortran routines drive the test rig, the player view and the offline gallery. The tests compare single-threaded and parallel output and run expanded-world recordings with and without the optical stages.

Alex playtested v1.4.0 and asked to keep the full adjustment ranges alongside immediate Classic recovery. Final review found a few instructions that relied on colour alone. Monochrome screens now distinguish solid output pins from hollow inputs and describe the timing of Clock Skew by the beam going out. The display changes preserve the original level text in recordings and exports.

A separate native Mac session exercised the selector, calibration view, mouse Apply, LCD playback and F12 recovery. The [test account](docs/TESTING.md) distinguishes local automation from personal playtesting. [Display Lab](docs/PHOSPHOR.md) includes the matching Interlock frames and the settings used to recreate the custom example.

## v1.5.0 · The Paper Programming Update

Alex's brief asked what it would mean to carry a programme across a factory, put it in a machine and see the machine respond. The distinction between the original Key Card and ordinary paper mattered. The Key Card still has one particular job. All 960 positions on another card belong to the player.

OpenAI Codex implemented the Fortran media, keypunch, programmable devices, inventory, campaign, example machines, sounds, editor integration, interchange, recording, tests and capture routines under Alex's direction. ChatGPT contributed to the wider design and specification process described above. The local playtest candidate and measurements are engineering evidence. They do not represent an independent player assessment of puzzle balance.

The first design question was ownership. A card moving from an input hopper into the head must have exactly one home. A copy in Deck Designer, by contrast, must be independent. A circular queue handles the common feed operation. Bulk duplication allocates the tray list once. This reduced a measured 2,048-reader duplication from about 50 ms to less than 1 ms on the development Mac. The [measurements](docs/PERFORMANCE.md) include the test conditions.

The next question was time. With the bag open, a player should be able to read a card at leisure. Successful hand operations therefore take their own recorded step while transport clocks stand still. On a machine tick a punch sees the reader's old column. Both heads can advance together. A physical chute can cross the entire address space without changing the sampling order. Individual steps rewind through an inverse journal. A test on both Linux targets exposed a lost high bit on restoration of a full-width field. Whole 64-bit registers now bypass variable-width extraction.

The final review caught another timing problem. If the rewind journal filled, a punch could fail to write a hole and still advance the paper. The head now holds its position and signals a blockage. Tests exercise simultaneous firing and stepping, automatic retry at column 80, delivery and reversal.

A [comparison with v1.4.0](docs/LANDINGS.md) isolated a half-pixel crossing. Testing a more general collision rule showed that *Bus Arbiter* relied on the lift moving before the robot's fall. The final repair keeps that ordering and the one-way rails. Pre-existing lift recordings preserve the old contact rule. The original controller scripts and recordings used for comparison remain unchanged.

## Let the game print its own cover

Alex asked whether the game could make its own box art. Codex built three scenes in Fortran, reviewed the results at three sizes and adjusted the staging, lighting and typography. No generated image model, imported illustration, external typeface or image editor contributes pixels. This is a developer tool in the game executable. There is no new menu item or version number.

```sh
make social-preview
make social-preview-gallery
make test-social-preview
```

The first target writes **`build/social-preview.png`**, a 1280 × 640 opaque, lossless PNG. The gallery writes the three compositions with eleven treatments under `build/social-preview/{1280,640,320}/`. Keep the prints out of Git. Choose the full-size file for an upload. The two smaller sizes are proofs of how it reads in a feed.

Use the executable directly for a single print. On Windows use `build/punchcard66.exe`.

```sh
./build/punchcard66 --social-preview --help
./build/punchcard66 --social-preview --output "my cover.png"
./build/punchcard66 --social-preview --scene programmer --preset colour-crt --output punch.png
./build/punchcard66 --social-preview --scene living-computer --preset vfd --width 320 --output small.png
./build/punchcard66 --social-preview --preset amber-phosphor --dial 7=9 --dial 22=8 --output amber.png
```

The default file is `social-preview.png` in the working directory. Supply an existing parent directory and a PNG name. The command refuses to overwrite an existing file unless you specify `--replace`. The Make targets replace their own outputs. An invalid argument or failed write returns a non-zero status. PNG encoding finishes in memory before the game's checked temporary write and atomic rename.

| `--scene` | What to look for |
| --- | --- |
| `machine-room` (default) | Unit 06 catches a gold Key Card under two turning reels. The card stock carries the original title and the console credits Fortran. |
| `programmer` | A close-up at the keypunch. All eighty columns of the card come from the actual *Night Traffic* example. |
| `living-computer` | A service aisle between banks of hot triodes, with Unit 06 framed by active traces. |

The default `--preset box-art` starts from Soft Bloom and adjusts brightness, bloom, scanlines, edge shading, curvature and corners. The ten original settings are `classic`, `soft-bloom`, `colour-crt`, `green-phosphor`, `amber-phosphor`, `vintage-lcd`, `early-colour-lcd`, `plasma`, `vfd` and `modern-lcd`. Use repeated `--dial N=V` options for custom exposures. Numbers follow the one-based controls in [monitors.f90](src/monitors.f90), with their usual [Display Lab](docs/PHOSPHOR.md) ranges. For example, 7 controls bloom and 22 controls curvature. Print resolution replaces the detail selector, so only dials 1–23 apply. A dial override uses the custom optical path even when starting from Classic.

[The scene routines](src/cover.f90) call the game's title plate, type, sprite, reels, lamps, oscilloscopes and cabinet routines on a 640 × 320 surface. [The print command](src/social.f90) runs before profile discovery, window creation, audio and simulation. Classic doubles each dot exactly. Other treatments use the live phosphor pipeline at 1280 × 640. Persistent displays see twelve fixed exposures spaced 16,666,667 ns apart. Each proof averages the final colour channels in 2 × 2 or 4 × 4 blocks. SDL 3.4 or newer provides the PNG encoder through direct bindings. No additional image library is required.

Repeated exposures with the same build and arguments produced identical PNGs. On the tested builds, all 33 full-size files matched within each architecture pair (Mac and Linux ARM64, Windows and Linux x86-64). Across the pairs, 19 matched byte for byte, including all Classic scenes. The other 14 differed in at most 13 of 819,200 pixels by at most two levels per channel. Rebuilding on Apple Silicon with `-ffp-contract=off` reproduced all 33 x86-64 files. Normal compiler flags are unchanged. Use the same build for archival comparisons.

## v1.6.0 · The Operator Update

Alex asked for a complete evening at the machine with an ordinary gamepad, from a platform jump to the twelfth pin of a card reader. Codex implemented the Fortran input layer, engineering controls, keyboard, calibration instruments and virtual-device tests. The cover generator above remains part of the executable.

The interesting design question was where to stop treating everything as a pointer. A menu has neighbours. A bay has cells. A reader has terminals, even if several of them fall under one screen pixel. The operator can move the focus frame, step a cell, select an exact terminal or use the right stick for fine positioning. These all lead into the existing editor transactions. A small command bank gives the pad access to editing operations that usually take a keyboard chord.

The virtual operator feeds SDL buttons and axes, follows the controls drawn by the game and checks the results. It types a title and a distant address, connects a reader to a lamp, stocks it, traces the signal, exports a named copy and imports it again. The test also caught places where a prompt could obscure a paper puzzle clue. The camera, control preferences and device identity stay outside the recordings.

The [controller field guide](docs/CONTROLLER.md) includes a physical testing checklist. The development runs were automated. No physical controller or personal v1.6 playthrough is claimed.

## v1.7.0 · The Music Hall Update

Alex proposed that the game should be able to play its own soundtrack with machines an operator could build. Alex also supplied a redistributable edition of the Canon and suggested Softmiga as the internal codename of the synthesiser. The player sees a Synthesiser Rack. Names are presentation text. The interchange format stores numbers.

Codex implemented the two circuit contexts, sound engine, import press, editable examples, controls, artwork routines, tests and documentation. The old Tape Organ showed that a musical source already existed. Its buzzer responds to a bit. A new rack interprets up to twelve of those same bits. This kept paper, rewiring, transfer order and rewind in the existing simulation. The old fixed-form effects voice remains in the mix. The earlier fixed backing sequence has given way to the active room.

[Practical bowed-string synthesis](https://www.soundonsound.com/techniques/practical-bowed-string-synthesis) informed the choice of delayed vibrato and a shaped attack. The Canon uses paired ramp oscillators with softened edges, a sine component and a simple low-pass stage. The violins differ in attack, colour, stereo placement, spread and vibrato. The cello sits close to centre with a darker filter and firmer sustain. These are editable electronic interpretations. There are no instrument samples.

The [Mutopia source and press instructions](music/canon/README.md) explain the CC BY 4.0 material. The five files matched the catalogue ZIP byte for byte. The cut tool and the interactive importer share the parser and the lane allocator. A fresh press is compared with the factory columns in every test build. Satie's *Gymnopédie No. 1* is a short interpretation of the opening material with an original conclusion. The historical composition is documented in the [IMSLP catalogue](https://imslp.org/wiki/3_Gymnop%C3%A9dies_(Satie,_Erik)).

Alex playtested Music Hall on macOS and completed a perfect restoration of the original campaign. The separate automated tests compared exported machines with the running factory equipment on all four platforms. In the Windows verification run the shortest test finished before the original DLL inspection. Polling the live process fixed that timing error while retaining all runtime path and module checks.

### Capture a performance

Run these from a clean source checkout on a development machine. The final command writes large raw review files under a new build directory.

```sh
make test-music test-canon build/concert
mkdir build/recital
(cd build/recital && ../concert ../../music/canon/canon_per_3_violini_e_basso.mid)
```

The capture tool writes signed 16-bit little-endian stereo at 48 kHz, 512 × 288 BGR0 stills and 30 fps video. Pair garden.video with room8.pcm, presets.video with presets.pcm and changes.video with changes.pcm. For example, in build/recital run `ffmpeg -f s16le -ar 48000 -ac 2 -i room2.pcm canon.wav`. These files are review material. Keep them out of game builds. The developer tool uses a synthetic profile and calls the game's paint and mix routines.

## v1.8.0 · The Mixing Desk Update

Alex's experience importing complex arrangements prompted a new question. Can a player hear exactly what the readers will play before committing hundreds of cards? Codex implemented the studio, transport, desk, second synthesis character and tests in Fortran. The existing press already knew how to allocate harmony across several readers. It now sends the same contact words to a temporary rehearsal sheet or to real stock. A test builds a machine, exports it, opens it again and compares both stereo channels at every tick with the rehearsal. The test covers both the low gate between tape notes and a card's extra strike bit.

The first rehearsal comparison stopped at the synthesiser. A playtest exposed a regular beat that continued with all the parts muted. On a five-tick reader clock the three-tick mechanical sound gate let one click through every fifteen ticks. Comparing the final packets read back from SDL also exposed the previous room's echo and the autosave chime. Reader FX now lets an operator choose the paper sounds separately, while the physical reader and rewind state stay the same.

A second playtest raised a question about tempo. A fixed five-tick grid can put a note on either side of a beat without changing the average rate. The studio now checks 119 paper clocks against the tempo map. Increasing paper feed speed also increases the number of columns for the same passage. Timing accuracy takes priority in Automatic, with stock cost breaking ties. Economy explicitly opts into a different trade-off. The existing simulation still steps the readers.

One design choice was to give **Hear One** and **Solo** different jobs. The former is a temporary listening aid. The latter is a decision about the arrangement and stays with the physical rack. That also makes a mixed machine portable without a MIDI file or separate mixer document. Existing instruments start in Vintage. The new character is an option for comparison. Alex playtested the Mac build and heard a substantial improvement in the rhythm of several imports with Automatic. The automated controller tests use virtual devices. They cannot establish how the controls feel on a physical pad.

### Capture the studio

Run `make build/console`. From a separate empty directory per take, invoke the resulting executable by absolute path with the absolute path of the licensed Canon MIDI as its first argument. Use `--movie` as the second argument for the import and rehearsal tour, `--hall` for the title machine and faders or `--compare` for the two built-in Clear performances. The last two modes ignore the first argument. A movie writes session.video (BGR0, 512 × 288, 30 frames/s) and session.pcm (48 kHz stereo signed 16-bit little-endian). Stills use the same frame format. These are scripted sessions through the real renderer and mixer. See [verification](docs/TESTING.md) for the separate playback comparisons.
