# Verification

## What the tests prove

`make test` passed on Windows 11 x86-64, macOS ARM64, Debian 12 ARM64 and Debian 12 x86-64. Each run retained the original 22,149 checks, including 7,916 controller ticks across twelve complete solutions. All twelve routes ended with the card, the bonus vacuum tube, every required core parked, every relay lit, and no deaths. These are reproducible automated completions.

The route generator in `tests/pilot.f90` starts each room at its regular spawn. It chooses ordinary left, right, jump and exchange inputs and calls the production simulation. A command that takes too long, a death, a missing tube or an unpowered exit fails the build. It never writes the robot's position or grants the solution items.

The resulting `build/demo.inc` stores runs of button states. The low bits encode direction plus one, jump and exchange. The remaining bits encode duration in ticks. The tests first play these records through H, check that observing them earns nothing, then check restoration of all thirty registers, the clock and the history pointer. A second pass feeds the recorded buttons into the ordinary player input handler and checks the score, transition and completion screen.

## The Mixing Desk Update · v1.8.0

The suite now has 111,933 counted checks. This adds 32,440 mixer checks, 85 final-output checks and 621 virtual controller checks (1,023 frames) to 78,787. Keep the 6,468 expanded comparisons, overlapping 705-check pad session and platform storage suites separate. The clock selection tests ran on Apple Silicon and in Debian containers, native ARM64 and emulated x86-64. Earlier Windows tests predate clock selection. See the [M2 Max measurements](PERFORMANCE.md) for the separate `make studio-probe` and `make soundcheck` workloads.

`make test-mixing` runs as part of `make test`. The [audio test](../tests/mixing.f90) uses a synthetic format 0 score with percussion, a held chord, a programme change and pitch bend, then a real format 1 score from the licensed Canon edition. It exercises filters, assignment, shifts, mouse gestures, time selection, stop, seek, loop reconstruction, master, reset, personal room persistence and board undo. A 144-gate chord tests overload and stereo peaks. These checks include sample comparisons between rehearsal and a reloaded board driven by its readers. The Canon export fixture keeps Manual at five ticks per column and runs 14,800 ticks. Automatic selects two ticks and the card stack takes 14,880 ticks. The factory arrangement has its own timing.

A synthetic two-track timing test switches from 500,000 to 375,000 microseconds per quarter at 480 PPQ. It checks 66 pulse positions against independently calculated absolute times. The 12.5-second trace takes 150 columns on tape and 160 on whole cards. The extra ten columns belong to the end of the deck. All pulse positions agree on both media. The fixture produces no audio. A second regular pulse train checks equally accurate two- and six-tick grids, the stock tie-break, speed conversion and manual rounding. Long rests test four-digit card counts, a resource-limited fallback and over-budget Manual rejection.

The [output check](../tests/output.f90) in `make test-mixing` runs Space in the studio and F5 on the constructed machine. It compares 11,600 pairs across Automatic and Manual of 800-frame stereo packets after effects, gain ramps, limiting and conversion. These comparisons are part of the test, not an extra check total. Both routes write to the game's SDL queue function. A device-free SDL stream at the native format returns the bytes without resampling or asynchronous device reads. The test covers card changes, tape, both characters, one muted part, full silence, a warm background room, autosave, Reader FX preference round trips, a concurrent ordinary reader and a gameplay jump. Speaker playback and hardware underruns need separate listening tests.

The additional `build/seat --mixing` route uses SDL virtual controls, the exchange keyboard, exclusion, rack edits, transport, character, solo, mute, master and construction. A real controller and a human listener are separate playtests. Check that the volume changes are comfortable on headphones and that it is easy to return to the whole arrangement after soloing a part.

For interchange, run the test in a fresh build. Compare `console.p66bay` and `console.events` from the new build/mix.* directory. From another empty working directory run the receiving platform's `build/mixing` with the absolute path of the sender's board. It must reserialise identically and play through actual readers. Compare the resulting event trace byte for byte. Event equality concerns signals, attacks and active counts. Floating-point samples from different compilers can differ.

## The Music Hall Update · v1.7.0

Run `make test test-storage test-pad-only test-social-preview` in a clean checkout. The Music Hall adds **756** music checks and **614** virtual-controller checks to the previous 77,417, giving **78,787 counted checks per platform**. The four local targets below returned the same totals and the same storage counts as in v1.6.0. As before, keep 6,468 expanded comparisons, 7,916 underlying input ticks, the overlapping pad-only route, archive tests, pressure tests and repeat runs separate.

* `make test-music` runs [the controller route](../tests/seat.f90) through room selection, MIDI mapping, voice adjustment and construction. [The music suite](../tests/music.f90) presses a synthetic score, deletes the MIDI and exits. A fresh process opens the saved board. It follows lamps, alters stock through the keypunch, cuts a lead, changes the clock and restores the machine. It also checks register isolation, envelopes, pitch, stereo, overlapping gates, voice limits, controller mappings, broken imports, personal rooms and recovery.
* `make test-canon` regenerates the complete [Mutopia card transcription](../music/canon/README.md) with the real importer and compares every byte. The music test runs all 14,400 ticks through the ordinary readers and checks the 1,956 attacks. To compare fresh builds, retain the four files in the new build/music.* directory. Compare press.p66bay, canon.p66bay and canon.events byte for byte. To test interchange, run build/music from a clean directory containing just the other system's press.p66bay.
* Compare canon.pcm numerically. It holds one stereo tick per second as native single-precision samples before the final mix. It is a diagnostic trace. Use [the capture route](../DEVELOPMENT.md#capture-a-performance) to review a complete performance. Check the audible result on real equipment as well as the simulated route.
* `--music-smoke` runs the staged application with simulated input through title, room selection, Canon, Walk Floor and Workbench playback. Use isolated storage and SDL dummy devices for headless checks. The [performance notes](PERFORMANCE.md) describe the separate synthesis load test.

In local playtest builds, all four targets produced identical board exports and Canon event traces. The eight exported boards also matched their factory counterparts for 42,448 ticks per target. During a continuous second pass of the Canon, the cello holds D through the loop because both columns have the same gate, pitch and strike bit. The first pass gives 1,956 attacks and two passes give 3,911. The Mac and Windows mixer captures for the title and Canon differed by at most one signed 16-bit step across 28.8 million channel samples.

## The Operator Update · v1.6.0

Run `make test test-storage test-social-preview` in a clean checkout. The v1.5.0 suite below contributes 76,645 checks. The additional 772 checks in `make test-operator` bring the counted total to **77,417 per platform**. The 6,468 expanded state comparisons, solver benchmark, storage checks, package tests and social preview tests are separate. Repeating a route or importing a reference file does not increase the total.

| Target | Local environment | Counted checks | Storage |
| --- | --- | ---: | ---: |
| macOS ARM64 | Native, isolated portable profiles | 77,417 | 45 |
| Windows x86-64 | Native Windows VM, UCRT64, SDL dummy drivers | 77,417 | 58 |
| Linux ARM64 | Native architecture, Debian container, Xvfb and dummy drivers | 77,417 | 59 |
| Linux x86-64 | Emulated Debian container, Xvfb and dummy drivers | 77,417 | 59 |

[The virtual controller](../tests/seat.f90) uses SDL joystick attachment and button and axis updates. It polls events, calls the production input tick and draws the UI on every frame. It can read the current focus, robot and tool state for navigation and assertions. It drives the first bay by translating existing recorded commands into button levels. The driver enters the paper bays, punches a card and loads the reader using the on-screen controls. The full test also captures a keyboard key and mouse button, checks prompt switching and focus loss and tests thirty editor size and UI scale combinations. Threshold tests cover one unit below, at and above each integer percentage from 1 to 99.

Run `make test-pad-only` to repeat the dedicated controller-only route that runs in every package build. To run the test binary directly, use a fresh directory each time.

```sh
make build/seat
d=$(mktemp -d build/operator.XXXXXX)
(cd "$d" && ../seat --pad-only)
```

This route passed 705 overlapping checks in 2,726 frames on each target. It adjusts and restores settings, uses the Lab, plays Cold Start and two paper bays, names a new bay, enters an address and bookmark, builds and stocks a clock → reader → lamp circuit using output 12, traces a signal and tests pause, rewind and stepping. It saves and reopens the machine, exports and reimports a named copy, switches pads after a disconnect, recovers Classic and shuts down. The default 772-check mode continues to run all the additional keyboard, pointer, focus and scaling checks.

Use `--capture` in another empty directory for the same controller route with an extra display sweep while paused. It writes BGR0 stills and `route.bgr0` at 512 × 288, plus a 1024 × 576 LCD still. The silent demonstration encodes every second tick at 20 fps and holds key frames briefly for readability. The standard package checks exercise the actual application separately. This route does not test Bluetooth transport, physical buttons, hardware rumble, monitor legibility or end-to-end latency. Use the [manual checklist](CONTROLLER.md#physical-controller-checklist) for those.

Local package checks covered clean installation, portable operation and direct upgrades from v1.0.0 through v1.5.0, six per platform. The Mac test replaced bundles and checked ad hoc signatures. The Debian tests installed and removed packages in disposable containers. Windows used an isolated NSIS test identity with the archived release ZIP payloads, including same-version repair and downgrade refusal. The checks compared synthetic profiles, applicable earlier fixtures and paper data across installation and removal. No personal installation was used.

All four builds read the earlier programme deck and stack, including movie verification. Their exports matched the earlier files byte for byte. The machine exported with the pad and the default operator profile also matched across targets. An input profile is a local preference, separate from the exported machine.

## Paper Programming · v1.5.0

Use a fresh source tree and run `make test test-storage`. The test programmes create their own levels, live inventories and synthetic profiles. A single complete run counts **76,645 checks**, with the 6,468 expanded state comparisons, storage and search exercises reported separately.

| Suite | Checks per target |
| --- | ---: |
| Original controller, rendering and sound | 22,149 |
| Interchange | 8,120 |
| Designer | 153 |
| Logic Works | 11,281 |
| Extended world | 6,592 |
| Hold to reset | 28 |
| Display Lab | 952 |
| Paper Programming | 9,487 |
| Platforms and archived movies | 17,883 |

The negative test for an unknown component now uses the first index beyond the device table. Its former value, 45, is a real card reader. The interchange truncation loop tests three more prefixes because the last template with a solution now uses format 4. The 7,916 original ticks and controller scripts are unchanged.

* `tests/paper.f90` exercises hole packing, ordered queues, full-length tape, splicing, edge controls, blockage, feeds, sorting, copying across two million cells, rewind, checkpoint restoration, previews, UI, save/load, media interchange and corrupted inputs. It paints the Bag, Keypunch and Pins views in ten presets and a custom configuration, checks scaled pointer mapping and verifies independent tray copies, card order, drive settings, locks, internal chutes and redo. A forced full journal checks that failed punches hold their position on a combined step and on automatic ejection. The test then retries the final column and rewinds the delivery. `tests/landings.f90` covers [the lift and one-way rail report](LANDINGS.md).
* The eight recorded paper solutions take 217, 216, 193, 341, 289, 326, 386 and 782 elapsed steps respectively (2,750 in total). Each wins with its tube on independent playback. Verification replays recorded inputs, including 17 hand transactions in all. H restores the interrupted session. No solver completion is claimed for paper.
* For interchange run `./build/paper --send programmes.p66deck stack.p66paper` and transfer both files to another platform. Run `./build/paper --receive programmes.p66deck stack.p66paper`. Compare the re-export with the originals. Include the two-way check for the old facility fixture and the `--trace` comparison described in the landing notes.
* The packaged `--logic-smoke` test exercises scaled input in the application, including the last column, the twelfth terminal and physical punching followed by rewind. The Mac window and Linux virtual displays use automated events. Windows checks use the dummy drivers. Real keyboard feel, manual native file dialogues, hardware audio, readability on different monitors and puzzle difficulty need human review.
* Recreate the silent recordings and PNGs with `bash tools/pressroom.sh`. It uses synthetic sessions, the actual Fortran renderer and timestamps four simulation ticks apart for display decay. Allow 3 GB free for raw frames. See [Performance](PERFORMANCE.md) for the benchmark methods.

## The Phosphor Update · v1.4.0 local verification

The local package runs from clean source retained the six earlier suites (48,320 counted checks) and added 952 optical checks, for **49,272 checks on each target**. The table lists additional comparisons and checks separately. Each platform also passed the read-only storage case, the packaged controller, editor and circuit exercises and the new Display Lab test. The twelve original and eight Logic Works routes and both playable facility recordings still pass. The extended facility export matched the v1.3 fixture byte for byte across all four targets.

| Local target | Playback comparisons | Storage checks | Display Lab ticks | Environment |
| --- | ---: | ---: | ---: | --- |
| macOS ARM64 | 6,468 | 45 | 331 | Native Apple Silicon, headless package checks and separate visible window |
| Windows x86-64 | 6,468 | 58 | 331 | Native UCRT64 in a Windows 11 VM, dummy drivers over SSH |
| Debian ARM64 | 6,468 | 59 | 331 | ARM64 container in an ARM64 Linux VM, Xvfb |
| Debian x86-64 | 6,468 | 59 | 331 | Emulated x86-64 container, Xvfb |

* `tests/optics.f90` checks Classic magnification and zero optical allocation, linked and independent profiles, keyboard and pointer editing, drag and cancel, a real preference file round trip and rejection of invalid fields. It exercises every monitor at fractional scale, serial and parallel agreement, extreme settings, an off-screen emitter, checked allocation refusal, resize and reseeding. It also checks the colour and monochrome pin glyphs, wire prompt and Clock Skew hint across all eleven selections. The allocation test supplies a small budget without exhausting the host.
* Synthetic 30, 60, 75, 120, 144, 165, 200 and 240 Hz timestamps reach the same 200 ms exposure. The tolerance is one code value for the measured response channel. There is no simulation tolerance. The solver route and exported bay are byte-identical across the eleven slots. Night Shift and Carrier Ascent replay under Classic, CRT and the passive LCD. The parity test samples pictures every eleventh tick in the two alternate passes and checks the full observed machine state against the reference on **every** tick.
* Run the executable with `--phosphor-smoke` for the window and texture transitions, curved hit test, Lab controls, separate profiles, fractional resize, borderless preview and revert, monitor cycling and F12. The exercise uses injected SDL input coordinates and synthetic state. It does not write player preferences.
* Prior downloads were checked against pinned hashes. The Mac replacement tests, Windows isolated installation and Debian upgrade and removal tests exercised v1.0 through v1.3 payloads with synthetic records. These include campaign progress, a v1.1 library and recording, v1.2 circuitry and v1.3 display and facility data. Windows also tested a clean runtime PATH, downgrade refusal, shortcut changes, reinstallation and preservation of unrelated files on uninstall.
* A visible Mac session used keyboard controls, clicked Apply, viewed Cold Start playback through the passive LCD and restored Classic with F12. The gallery uses Fortran captures of the actual renderer. `bash tools/museum.sh DESTINATION` encodes stills and recordings with FFmpeg. The four-screen animation uses the same 180-tick input sequence, samples every third tick and reduces the GIF to 12 frames per second. See [CPU benchmarks](PERFORMANCE.md).

The virtual displays and injected timings do not establish physical high-refresh, HDR, panel response or interactive Windows and Linux results. For personal review, try the moving bar at your normal display scale, test a small corner button in Colour CRT, change profiles in a live Workbench, rewind through a flag and relaunch the game to check persistence. Use a separate portable folder for experiments.

## Extended Address Space · v1.3.0 local verification

Run `make test test-storage` with GNU Fortran and SDL3. The main suite includes the hold and playback checks. To repeat them separately, run `make build/reset && ./build/reset` and `make parity`.

| Automated result per platform | macOS ARM64 | Windows x86-64 | Linux ARM64 | Linux x86-64 |
| --- | ---: | ---: | ---: | ---: |
| Original campaign | 22,149 | 22,149 | 22,149 | 22,149 |
| Interchange | 8,117 | 8,117 | 8,117 | 8,117 |
| Designer | 153 | 153 | 153 | 153 |
| Logic Works | 11,281 | 11,281 | 11,281 | 11,281 |
| Expanded worlds | 6,592 | 6,592 | 6,592 | 6,592 |
| Hold to reset | 28 | 28 | 28 | 28 |
| Additional playback state comparisons | 6,468 | 6,468 | 6,468 | 6,468 |
| Storage | 45 | 58 | 59 | 59 |

The six standard counted suites total 48,320 checks per target. Separate checks cover read-only storage, controller generation, blind search, package launch and upgrades. The twenty built-in routes and both new playable examples have independently replayed solutions with their tubes. Search has a finite budget. See [search results](SOLVER.md) for the distinction between finding and checking a solution.

* `tests/reset.f90` checks taps, the exact 750 ms threshold, release between ticks, held-key repeats, separate presses, cancellation, swapping, immediate menu actions, retained checkpoints, live circuits and editor rotation. It samples the bar at Classic and expanded desk sizes. The packaged game's `--smoke` run also holds and releases R before the threshold and checks the attempt clock. The designer test holds R before recording a new solution, then compares every byte of the resulting save with the v1.1 fixture.
* `tests/world.f90` exercises signed addresses, sparse terrain, moving parts, markers, map commands, clipping, distant wires, checkpoint recovery, copy, undo, recording, interchange, legacy layouts and rejected input. All four builds emitted byte-identical facility decks and oscillator bays. Each other build read the Mac deck and replayed its proofs. The Mac also loaded each return pair and checked both recordings and circuit behaviour.
* `tests/parity.f90` plays Night Shift and Ascent three times each, including a rewind. The later passes change display settings, zoom and camera, draw remote and local views periodically and compare against the first pass every tick. This covers the motion registers, fall counters, checkpoint, clock, losses, signals, memory, actuators, driven terrain, analyser samples and history writes. It compares the full packed circuit ring again at completion.
* `make distance` measures separated banks and compares every device word at each step. `make build/scale` followed by `PC66_LOGIC_K=128 ./build/scale` repeats all seven workloads at six sizes. See [measurements and limits](PERFORMANCE.md). Use `make world-art` to capture the actual software renderer.

### Local package and window tests

The Mac ran natively on Apple Silicon. Windows ran natively in a Windows 11 x86-64 guest with SDL dummy drivers. Debian 12 used Xvfb inside ARM64 and emulated x86-64 containers. This table records local runs. GitHub Actions results are available separately in the repository.

Package scripts used disposable profiles, historical payloads and known fixtures from v1.0, v1.1 and v1.2, where applicable. They covered replacement on macOS, Debian upgrade and removal, and a separate Windows installation identity for upgrade, reinstall, downgrade refusal and removal. The Windows tests wrap older released game files in isolated test installers. Data checks cover campaign progress and settings, custom bays, decks, recordings and circuit files. No personal profiles were used.

On macOS, automated native keystrokes moved Unit 06, released R after 310 ms without losing position, held it for 1.97 seconds and used Restart Bay in the pause menu. A renderer capture shows the orange meter in [mid-hold](reset.png). The application smoke tests inject SDL events for scaled placement, wiring, map travel, keyboard return and live bookmarks. A separate Mac desktop check reached Coast to Coast by mouse and used the keyboard to jump a million cells, run and open the map. Later desktop automation clicks were unreliable. Check wheel zoom, middle-drag, live pin selection and sound on real hardware during playtesting. The automated results do not assess how the controls feel or how the mix sounds.

## Logic Works · v1.2.0 local verification

The local build used Apple Silicon, a Windows 11 x86-64 VM, a Debian 12 ARM64 container and a Debian 12 x86-64 container under emulation. Each package build ran the original, interchange, designer, solver, Logic Works and storage suites in isolated locations. Each received the same v1.1 fixtures. These results describe local runs.

| Automated result | macOS ARM64 | Windows x86-64 | Linux ARM64 | Linux x86-64 |
| --- | ---: | ---: | ---: | ---: |
| Original checks | 22,149 | 22,149 | 22,149 | 22,149 |
| Interchange | 8,117 | 8,117 | 8,117 | 8,117 |
| Designer | 151 | 151 | 151 | 151 |
| Logic Works | 11,281 | 11,281 | 11,281 | 11,281 |
| Platform storage checks | 45 | 58 | 59 | 59 |
| Original blind search with tube | 17/19 | 17/19 | 17/19 | 17/19 |
| Recorded Logic Works solutions with tube | 8/8 | 8/8 | 8/8 | 8/8 |
| Rehearsal with released v1.1 payload | Pass | Pass | Pass | Pass |

* `tests/logic.f90` covers gate combinations, an independent seeded Boolean evaluator, reverse ordering, sequential memory, reset and edge rules, physical sensors, feedback, wiring by pointer, copying, history, sample machines, invalid records and revalidation. It reads the synthetic v1.1 files in `tests/v110/`. The seven-segment raster test samples each segment for every hexadecimal digit.
* The full Night Dispatch demonstration compares all 30 physical registers and every device word after each of 445 ticks at seven game resolution choices. Software tests exercise editor presets with all UI scales, including off-screen logic. The executable's `--logic-smoke` uses real SDL coordinate transforms for a pointer-built inverter, clocked feedback, three presentation modes, seven resolution choices and preview confirmation and rollback. It never loads a personal profile.
* Both Linux builds and Windows independently opened the Mac oscillator fixture. macOS opened all three foreign fixtures. The oscillator/counter and eight-bay exports matched byte for byte on all four targets. The [benchmarks](PERFORMANCE.md) cover 42 large configurations on macOS, plus the four platform rendering runs. The [solver report](SOLVER.md) includes the bounded Night Dispatch search.
* Windows tested the extracted ZIP and a separate NSIS registration with the release payload, old releases, clean library search paths, shortcuts, downgrade protection, reinstallation and removal. The harness verified retained progress, settings, bays, recordings, decks, the portable marker and unrelated files. Debian checked installed and portable binaries, library paths and package removal. macOS checked replacement and removal of disposable bundles, external data and ad hoc signatures. The additional storage tests include read-only destinations.
* The macOS window was exercised with automated input. Windows used SDL dummy drivers and Linux used Xvfb. Renderer captures were visually inspected. Please check physical monitors, Retina and mixed-DPI transitions, keyboard feel, sound, long sessions and exclusive fullscreen manually.

**Personal playtesting.** Alex (aljoni) personally tested Workbench in v1.2.0, including component placement, wiring and workspace zooming. The platform counts above describe automated runs.

## Deck Designer regression suite

The same `make test` command includes the following native Fortran executables.

* `build/interchange` performs 8,117 checks. Each original bay becomes a template, is serialised and reloaded and reproduces all thirty registers on each of 7,916 input ticks. The suite also rejects false completions, duplicate IDs, oversized arrays, incompatible versions, truncation and malformed UTF-8.
* `build/designer` performs 153 checks, using the actual controller, painted hit regions and synthetic profiles. It paints a bridge, adds interactive parts and a hazard, removes a required relay, corrects the mistake, tests from a chosen location, finishes with rewind and saves. It exports to a Unicode filename, imports into a clean portable profile, plays, records and watches. It checks grouped editing, clipboard operations, recovery, campaign ordering, resume, skip without credit, cosmetic edits, cancellation, failed tapes, separate human and machine records and deliberately sealed content.
* `build/solver 2 2` runs [19 blind searches](SOLVER.md). The twelve campaign templates, three examples and two additional traversable cases must complete with their tubes. Both sealed fixtures must return the limited result.
* The executable's `--designer-smoke` path exercises scale conversion, selection and returning from a playtest at 512 × 288, 915 × 661 and 1024 × 576. It uses synthetic pointer events. It does not write a profile.

The local v1.1.0 rehearsal used an Apple Silicon Mac, a Windows 11 x86-64 VM and Debian containers on ARM64 and emulated x86-64. The exported `build/interchange.p66bay` bytes matched across targets. The Windows and Debian builds consumed the Mac fixture and the Mac read their output with `./build/designer --receive path.p66bay`. The test requires the included recording to finish with its tube.

## Campaign results

| Bay | Room | Mechanic under test | Ticks | Tube |
| --- | --- | --- | ---: | --- |
| 01 | Cold Start | Jump height and card pickup | 274 | Yes |
| 02 | Return Address | Retrace the room along powered rails | 564 | Yes |
| 03 | Flip Flop | Change rails during leaps | 368 | Yes |
| 04 | Core Memory | Push a core into a magnetic socket | 677 | Yes |
| 05 | Carry Bit | Remove support beneath a core | 369 | Yes |
| 06 | Tape Transport | Ride horizontal and vertical shuttles | 788 | Yes |
| 07 | Shift Register | Account for right and left belts | 567 | Yes |
| 08 | Interlock | Operate two relays before crossing a beam | 544 | Yes |
| 09 | Exclusive Or | Route two cores and use one as a step | 563 | Yes |
| 10 | Bus Arbiter | Visit both branches via a moving lift | 1,329 | Yes |
| 11 | Buffer Overflow | Route a core off a belt and return under a beam | 679 | Yes |
| 12 | Master Clock | Combine cores, a lift, a relay and midair swaps | 1,194 | Yes |

For a detailed trace, run `make build/pilot` followed by `./build/pilot 9` with the desired bay number. Each line of `tests/routes.txt` describes one route. The suffix is a target column for w (walk), j (jump), e (jump and exchange) and t (exchange and walk). A bare s jumps in place. A suffix on d, l, r or x counts ticks spent waiting, moving left, moving right or exchanging once and waiting.

## Additional checks

* Edge contacts, both side walls, ceiling, undersides, short and full jumps, held-jump suppression, buffered landing jumps and post-ledge grace.
* Door rejection without a card, inactive rail drop, core capture, blocked pushing, conveyor direction, shuttle carry, hazard contact and the two-relay gate.
* Automatic recovery, manual rewind through a wrapped 900-frame ring, restart, focus pause, unlocks, save round trip using a test file, and every player-facing screen.
* Checking the original effects, mute ramp and output peak. The v1.7.0 fixed test mix peaks at 10,736 out of 32,767. The separate Music Hall checks cover the programmable backing track.
* Runtime bounds checks, integer overflow traps and floating-point exception traps during verification.

## User data regression suite

`make test-storage` passed 58 storage assertions on Windows, 45 on macOS and 59 on each Linux architecture. Each target also passed a separate read-only test with the last known-good campaign intact. The counts vary with platform-specific candidate locations and XDG checks. The test launcher runs a separate copy from an unrelated working directory and uses a fresh directory with spaces and non-ASCII characters. It uses synthetic saves. On Windows it queries the native Saved Games API without reading or writing personal saves. Test inputs simulate a redirected location.

Coverage includes absent or invalid roots, relative and absolute XDG values, first launch, all legacy candidates, migration replay, valid destination precedence, conflicts, corruption, overflow, missing fields, invalid progression, reset protection, interrupted temporary files, an inaccessible destination, flag activation and removal, and standard versus portable isolation. The Windows and Mac controller runs produced byte-identical campaign records. Linux runs the permissions test without root privileges.

## Automated packaging checks

* **Windows 11 x86-64.** The test harness launches the ZIP extraction with a system-only search path, observes loaded modules and checks the installer version. A second registration protects an existing installation. The suite upgrades a 0.9.0 fixture, refuses a downgrade, repairs the installation, switches the optional shortcut on and off, and uninstalls. Synthetic saves, preferences and unrelated files survive. The game uses dummy SDL devices for these tests. The v1.1.0 rehearsal also used the released v1.0.0 payload under the test registration and checked preservation of a custom bay and recording.
* **macOS ARM64.** The packaging script verifies the ad hoc signature, checks the CPU and dynamic library paths, runs the extracted application and checks portable data outside the signed bundle. A synchronised folder may introduce Finder metadata that interferes with signature checks.
* **Debian 12 ARM64 and x86-64.** Docker uses a virtual X11 display, software presentation and dummy audio. The tests compare the extracted payloads, check runtime resolution, run the portable copy, install the Debian package in the container and exercise its command. The local x86-64 check uses emulation. These tests do not measure hardware performance or verify Wayland or physical audio.

The Mac upgrade rehearsal replaces the old bundle beside an isolated portable profile. Linux installs the new Debian package over v1.0.0 then removes it in a disposable container. Package checks compare the original synthetic progress and settings and a newly created bay after removal. No test requires touching an installed personal copy.

## Manual checks reported by Alex for v1.0.0

On Windows 11 x86-64 Alex personally played the game, used the graphical installer, launched the installed game and checked its registration in Windows Installed Apps. Alex successfully uninstalled and reinstalled it and confirmed that campaign progress survived. The [Windows capture](windows.png) comes from that playtest. The test preceded the shorter component label and final licence packaging. The new label received a separate automated check.

During development a visible Mac session also exercised the title screen, keyboard movement, jumping, solution playback, restart and pause. The native Linux capture uses an automated run under Openbox.

## Graphical checks for v1.1.0

Alex personally tested Deck Designer and confirmed that it worked before authorising the release draft. This report concerns the editor. Platform-specific automation is described separately below.

A separate visible Mac automation session selected Guided Build, placed tiles and a card, requested a computer route, paused playback, edited the title and saved through the toolbar. A window test also ran against the native bundle. The README editor images and GIF use actual frames from the automated controller. These checks do not establish human playability, physical mouse behaviour on every platform, native file chooser behaviour, audio quality or hardware frame rates.

For personal testing try a trackpad drag, modifier shortcuts, free text, the file picker and drag-and-drop, a long shuttle puzzle, a mid-run rewind, an edited route and a mixed campaign with a skipped bay. Check display scaling, sound and a fresh launch with your own desktop environment.

## Reproducing the checks

Run `make test test-storage`, then follow [the packaging guide](RELEASING.md). Fixtures are synthesised from the checked-in test sources and route descriptions. No personal save is needed. A successful local run or workflow lint does not establish a successful hosted CI run.
