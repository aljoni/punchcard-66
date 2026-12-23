# Inside PUNCHCARD '66

## Where the Fortran runs

A native GNU Fortran main program owns the window loop. It pumps SDL3 events, advances a 60 Hz simulation, draws a frame into ordinary integer memory, fills an audio queue, and presents. All authored game logic, including the pixel and waveform generators, lives in Fortran. The supplied executable contains machine code produced directly by gfortran.

| Source | Responsibility |
| --- | --- |
| `src/gamepads.f90`, `src/bindings.f90` | SDL3 discovery and ownership, device labels, response settings, action map and profile codec |
| `src/operator.f90`, `src/routing.inc` | Input transitions, focus movement, held actions, precise pin selection and haptic cues |
| `src/console.inc`, `src/typewriter.inc` | Settings, binding capture, calibration, editor commands and text entry |
| `tests/seat.f90`, `tests/input_cost.f90` | Virtual pads and [timing comparisons](PERFORMANCE.md) |
| `src/cover.f90`, `src/social.f90` | Headless [cover artwork](../DEVELOPMENT.md#let-the-game-print-its-own-cover) and PNG output |
| `src/paper.f90`, `src/transport.inc` | Packed holes, queues, feeder arbitration, clock edges and inverse operations |
| `src/handling.inc`, `src/paper_format.inc` | Reach and access rules, recorded transactions and the media codec |
| `src/stock_controls.inc`, `src/stock_screen.inc`, `src/cabinets.inc` | Keypunch, inventory, terminal selection and live machinery |
| `src/printshop.inc`, `tools/pressroom.f90` | Paper campaign, example machines and capture operator |
| `tests/paper.f90`, `tests/feedrate.f90`, `tests/landings.f90` | Paper operations, transport costs and [platform experiments](LANDINGS.md) |
| `src/address.f90` | Signed cell conversion, packed cell keys, sparse terrain and flags |
| `src/navigation.f90`, `src/survey.inc` | Coordinate entry, labelled regions, device search, live map and wire tracing |
| `src/facilities.inc`, `tests/world.f90`, `tests/distance.f90` | Four tours, independent playback, screenshot driver and gap benchmark |
| `tests/parity.f90` | Differential replay of the complete machine, including checkpoint state and rewind writes |
| `src/monitors.f90`, `src/monitor.inc` | Four profiles, 24 controls, local settings record, animated rig and test chart |
| `src/phosphor.f90`, `src/scanlines.f90` | Emission, screen response, optical sampling, inverse pointer mapping and band workers |
| `tests/optics.f90`, `tests/photometer.f90`, `tools/museum.f90` | Optical regressions, CPU timings and matching scene captures |
| `src/glass.f90` | Resizable software surface, camera aperture, output scale and settings codec |
| `src/logic.f90` | Device parameters, net compiler, two-phase tick, actuator state and packed snapshots |
| `src/projects.f90` | Engineering examples, Logic Works layouts and input demonstrations |
| `src/patching.f90`, `src/schematic.f90`, `src/lab.f90` | Circuit transactions, visible wiring, live controls and analyser |
| `tests/logic.f90`, `tests/scale.f90` | Independent Boolean model, replay and display checks, circuit benchmarks |
| `src/main.f90`, `src/sdl3.f90` | Process lifetime, direct C ABI declarations, event decoding, frame pacing, texture upload, audio queue |
| `src/controller.f90`, `src/panel.f90` | Menu transitions, input edges, timekeeping, save records, rewind, solution playback |
| `src/filesystem.f90`, `src/storage.f90` | UTF-8 filesystem bindings, profile selection, save validation, migration and atomic publication |
| `src/decks.f`, `src/machine.inc` | Twelve room programs, physical constants and register layout |
| `src/engine.f` | Motion, support detection, card phases, switches, sockets, hazards, completion |
| `src/raster.f`, `src/paint.inc` | Clipped primitive drawing, colour interpolation, font masks, video memory |
| `src/sprites.f` | Layered robot, animated reels, cards and valves |
| `src/cabinet.f90`, `src/playfield.f90`, `src/display.f90` | Back wall, live mechanisms, HUD, menus, pause and ending |
| `src/layout.f90`, `src/format.f90` | Versioned bay records, conversion to and from wiring, validation and interchange |
| `src/recordings.f90`, `src/proofs.f90`, `src/search.f90` | Tick driver, personal tapes, revision checks and incremental search |
| `src/editor.f90`, `src/library.f90`, `src/studio.f90` | Transactions, selection, independent slots, previews, campaigns and test sessions |
| `src/workstation.f90`, `src/controls.f90`, `src/dialogs.f90` | Pixel panels, shared hit regions, key commands and SDL3 file, pointer and text input |
| `tests/interchange.f90`, `tests/designer.f90`, `tests/solver.f90` | Tick parity, editing and sharing workflows, blind search benchmarks |
| `src/synth.f`, `src/voices.f90` | Fixed-form effects, gate decoding, envelopes, oscillators and acoustic sends |
| `src/bandstand.f90`, `src/hall_keys.inc`, `src/hall_screen.inc` | Second circuit context, room selection, mixer, inspection and configuration |
| `src/press.f90`, `src/midi.f90`, `tools/canon.f90` | Compile paper, stock and wiring for the same editor and simulation as a handmade patch |
| `tests/pilot.f90`, `tests/check.f90` | Produce controller recordings and independently play them back under runtime checks |
| `tests/storage.f90`, `tests/storage.sh` | Isolated profiles, platform paths, portable mode and failure tests |
| `tools/windows_art.f90` | Windows wizard bitmaps and multi-resolution application icon |
| `tools/prints.f90`, `tools/icon.f90`, `tools/reel.f90` | Draw the icon and screenshots, write macOS ICNS chunks and export the gameplay reel |

## From a thumb to a tick

The event loop passes SDL connection and mapping events to a device list, plus short button presses that might otherwise disappear between polls. A selected pad supplies one set of contacts. Each stick direction and trigger has separate press and release thresholds. A new selection waits for neutral. Device enumeration happens at startup and when SDL signals a change.

`station_tick` picks the active group. Each of the 104 action rows owns two desktop and two controller bindings. Ordinary gameplay maps to the original key edges, with a count of sources holding each logical control. Releasing one source cannot release another. Changing screen clears held actions, repeat ages and the reset timer, and blocks carried contacts until release. Losing the pad pauses the operator, ends feedback and cancels an outstanding controller drag. Fixed controls protect recovery, text editing and the command bank.

Panels use the same hit regions as pointer events. Directional navigation favours neighbours whose edges overlap. The triggers traverse the full list. The editor can supply a cell centre, a fine pointer or an exact pin number to the existing wiring transaction. Neither focus nor rumble is part of a rewind frame. The game still records the same logical movement, exchange and paper operations.

## A machine cycle

The fixed-form entry point is `cycle(dir,jump,swap)`. A direction of −1, 0 or 1, a jump level, and a one-tick phase pulse specify the entire input. Event polling keeps held keys separate from fresh presses. This lets a quick tap survive until the next tick. A late presentation can catch up by several ticks. The driver caps the backlog at four intervals so a stall cannot cause a long burst of unseen play. Losing keyboard focus pauses a live game.

The window supplies monotonic nanosecond timestamps to the controller. Only a fresh reset press (R or the right stick button by default) in a playable bay or live Workbench arms the reset. Key release checks the interval even between ticks. At 750 ms the controller consumes one request and ignores repeats until the next press. A pause, change of screen or focus loss clears it. The meter belongs to the interface. It never enters the simulation registers, solver, rewind or recording format. `tests/reset.f90` drives the same path with controlled timestamps.

On wired boards `clock_board` samples pre-motion contacts and the E pulse, evaluates a full synchronous step and applies driven tiles before movement. Unit-free sheets still run the circuit and loose cores. The fixed-step driver can fall behind wall time. It never advances a logical counter to compensate for a missed frame.

1. Move the shuttle under a standing robot by the difference between two samples of its triangle wave. Each end has a short dwell.
2. Move loose cores with tape and gravity. Search for a free socket within magnetic reach. A captured core keeps its socket index.
3. Update acceleration, the jump buffer and the grace period after walking off a ledge. Resolve horizontal motion, including a grounded push, before resolving the vertical sweep.
4. Collect the punch card and optional tube, latch relays, test hazards, then evaluate the OUT condition. The door requires a card, a socket for every core and all relays, plus every configured OUT lock. A tube contributes only to the collection.
5. Draw the current state and let the audio mixer start the corresponding event voice.

The classic board spans 32 columns by 16 rows of 16 pixels. Bounded custom boards can extend to 64 columns. Two rows are reserved above the working area. Coordinates count sixteenths of a pixel. Positive Y points down. Positions refer to the centre of an object's feet. The robot's collision box is 12 × 16 pixels. Its antenna and decorative edges extend beyond the box. A full jump covers 840 fixed-point units, or 52.5 pixels, just over three tiles. A grounded push caps the robot at one pixel per tick.

Steel and belts reject penetrating rectangles using half-open edges. The vertical sweep picks the first crossed support. A/B rails and shuttles are one-way. A rising top crossing non-rising feet also counts as a landing. The [lift regression](LANDINGS.md) explains the tick ordering and older movies. A rail swap can happen during a jump, and a core falls when its rail switches off. The simulation uses integers throughout, so the recordings have the same contact timing on the two CPU architectures.

## Addressing and views

The fixed-form engine retains default integer registers so that earlier replays still see the same values. A tile contains 256 simulation units. The ±4,000,000-cell range leaves space for differences between opposite ends, contact offsets and maximum actuator travel inside signed 32-bit arithmetic. Floor division uses positive modulo to map −1 to cell −1. Keys, squared distances, long line interpolation and overview products use signed 64-bit intermediates. Camera translation precedes pixel work. The renderer visits a window of tiles or a series of Classic-sized patches on a larger desk.

An expanded layout retains ordered, growable physical and circuit records. Position keys combine two biased coordinates with a 24-bit shift. A power-of-two table with an odd probe stride indexes occupied cells. A separate map indexes checkpoint IDs. Rebuilding sizes each table from record counts. Removing parts allows the next mount to shrink it. Nothing is allocated for the area between records. Region counts group anchors into 32 × 32 buckets for Stats. They have no scheduling role.

The desk caches the mounted layout and validation between changes. Picking uses device addresses. Physical group moves and paste build temporary occupancy indexes. Drawing caches candidate devices and wire bounds until topology or view changes. It still reads current signals. Movement, gates, beams, clocks, cores and actuators always operate on the global world. Fitting an enormous range switches to an overview whose resolution is the current UI size. Searching, fitting, rebuilding an index, rectangular selection, undo snapshots and the overview can still visit all populated records.

## The rewind tape

The original deck occupies `/wiring/`. The base simulation uses thirty default integers in `/cpu/`. An EQUIVALENCE declaration exposes the same storage as `regs(30)`. Capturing one step copies all thirty words. With the supplied compiler settings, 900 snapshots consume 108,000 bytes. Rewinding restores the local clock, platform positions derived from that clock, switches, core velocities, collectibles and jump state together.

Wired boards store a separate packed tape. Ordinary fields occupy 1–60 consecutive bits within a 64-bit word. Each paper drive takes one complete word, copied directly to preserve bit 63 across compilers. Fields include clock phase, delay history, actuator clocks and previous inputs. Restoring fields rebuilds nets, motors, locks and driven tiles. The wiring map, component configuration and renderer stay outside snapshots. The [resource measurements](PERFORMANCE.md) give tape depth for each workload.

An expanded board adds three fall accumulators per frame in a separate 10,800-byte ring. A flag holds one copy of the registers, fall counters and current device words. Activating a different flag resets the ring origin. Watching a run saves and restores the active flag as well. Expanded playable circuits and playable paper bays use a uniform 8 MiB packed tape allowance for cross-machine replay. Workbench retains its configurable allowance. The board geometry, view, labels and connection graph never enter the ring.

The score clock, campaign progress and audio stream remain outside the tape. H saves one extra snapshot, resets the current room and consumes the compressed input stream from the build. The observer can leave playback early. Either way the prior snapshot and history survive. Tests verify that a demonstration cannot improve a stored score.

## Physical paper

A starting consignment belongs to a stable component ID and lane or a bag pocket. Installation creates separate live stock. A card stores 120 bytes of holes and 40 bytes of name and label. FIFO queues use circular indexing and grow geometrically. Reading a column, moving a head and feeding one card do not require a copy of the stack. A tape position directly indexes one byte. Whole-stack transformations, splices and snapshots of edited designs can copy data.

The net compiler keeps physical chutes out of electrical union-find. It orders stations by stable ID. On a tick all devices see the previous nets. Head operations precede deliveries, so a newly delivered card cannot make a second hop during that tick. See the [pin reference](PAPER.md#contacts-and-timing). The live 64-bit word carries outputs, remembered edges, transport state, offset and drive phase. Wire length and camera visibility have no timing effect.

The circuit tape saves head state. A second journal, indexed by the same rewind slot, stores inverse moves, old hole masks or changed bundles for larger edits. Restoring first undoes physical transactions and then restores the board. Flags and suspended sessions retain independent stock. The editor counts stock towards its undo budget. A hand action is a recorded input. The bay clock charges one step but the mechanics wait while the desk is open. Replaying validates the same access rules, starting state and exact event order.

## From punched card to running machine

A layout stores a width, a visual style, metadata and an ordered sequence of parts with stable serials. A page adds separate creator, computer and personal recordings, best time and tube progress. A volume contains a standalone page or up to twelve campaign pages. The immutable built-in room programs still load directly. The template importer reads their actual wiring into a fresh layout. `install_layout` projects the same device types back into the fixed-form arrays. All boards enter the same movement and collision routines. Optional machinery drives the shared world before its collision pass.

The graphical editor checkpoints both sides of a gesture. A history of up to 128 operations, with a separate circuit memory budget, holds the layout, selection, recordings and records. The camera, tool and history stay outside gameplay. Previews render the actual level in strips through the existing rasteriser. Controls register their painted rectangles. SDL converts pointer coordinates through the renderer's letterbox. A native file callback posts an owned copy of the path to the event loop. Only the main loop applies changes.

Custom play and replay checking call `advance` to implement input, death recovery and rewind around `cycle`. Watching a custom tape saves the live registers, rewind buffer and clock state first. No custom clear invokes the official progression writer. Structural validation and independent replay checks run separately. A gameplay edit queues old recordings for [revision-specific revalidation](SOLVER.md). A comparison of ordered simulation inputs protects proofs across cosmetic edits without relying on a checksum.

The [file format](FORMAT.md) separates schema and simulation versions. A patch owns allocatable components and leads. Stable identifiers resolve to dense indices. A radix pass checks identifiers and occupied cells. A union-find pass combines terminals and junctions, then flattens the result. Each tick drives nets, reads pins and evaluates every device against the previous values. Double buffering makes feedback predictable. No device is switched off by the camera. Crossing an invisible chip or wire costs no pixel work. For crowded drawings the rasteriser batches long overlapping wire spans in screen space. Rendering never supplies values to the simulation.

The physical room grid and the circuit sheet have separate bounds. Coordinates in files are world positions. Camera offsets, clip extents and UI size remain outside the network and solver. Any future expansion must address world storage and physical collision bounds independently from addressing visible cells.

## Video and audio

The rasteriser addresses `pic(x,y)` with X as the contiguous Fortran subscript. A row spans four bytes per pixel, or 2,048 bytes in Classic. Colours occupy the low 24 bits of a 32-bit pixel. Texture blending is disabled. The base game and menu use a 512 × 288 aperture at every preset. The desk rasterises a genuinely larger grid. A separate nearest-neighbour pass is allocated only when drawing and upload sizes differ. SDL3 presents a streaming ARGB8888 texture using proportional, integer or stretch mapping. The input path converts window coordinates to renderer pixels, then to UI units before applying zoom and pan. A monotonic timer guards trial display changes. The game has no image, shader, font or sound files to load.

The background uses restrained colours for tape reels, ferrite grids, oscilloscopes and triodes. Interactive rails also carry letters and distinct solid or dotted patterns. The robot's silhouette is drawn before its colours. The same parts animate on the title screen, in play and at the ending.

### Music Hall and local audio

Each game tick supplies one 800-frame, two-channel block at 48 kHz. A foreground instrument listens to the current 12-bit mask on device 53. A separate rack runs the selected soundtrack room once per tick when powered. Its component, network, stock and mutable arrays are parked separately. The single main thread switches references and moves array descriptors while it calls the same power, gate, transfer and sampling routines. It restores the puzzle's rewind budget and interlocks before returning. No display operation advances the music. The background has no player sensors, geometry updates or undo journal. Switches can still operate there.

Reader Step can make both moves at a seam. The same journal records both moves on a live board. Reversing their order restores the old heads and trays. A local rewind restores contact masks and clock, gate, note and stock state. Audio phase, envelopes and effect tails are presentation state. They release during rewind and respond to the restored gates when play resumes. The soundtrack follows its own transport throughout.

The mixer services effects, local machines, one room and a short audition bus. Each instrument bank admits 128 gated voices in stable component ID and pin order. There are 48 extra slots for decaying releases. A full bank can recycle a quiet unused tail. Clock and paper still advance under overload. A gate selects pitch and velocity at attack. Continuous gates retain oscillators and envelopes across packet boundaries. The sine table has 4,096 intervals. Pulse and saw edges use polynomial correction. Two independent feedback paths provide echo and a short stereo room. The final mix ramps gains, applies a soft amplitude curve and clamps before signed 16-bit conversion. SDL drains a bounded queue. An overfull queue can lose presentation audio, never simulation steps. No callback reads a mutable game structure.

The press emits ordinary devices, links, paper and labels. A transient note table is discarded on build or cancel. The packaged application needs neither a MIDI file nor a file lookup for its factory music. [Encoding and controls](MUSIC.md) and [numeric fields](FORMAT.md#format-5--music-hall) document the boundary.

At mount time the Workbench marks card and tape readers whose data outputs share a net with instrument inputs. Passive junctions count. The circuit still records the mechanical event and the same state for rewind. The presentation layer can substitute a concurrent ordinary head or fault when Reader FX is off. Room release buffers advance silently during a performance and successful autosaves keep writing without a chime. Both Studio and Workbench take the same ramped local volume before limiting. The [SDL loopback test](../tests/output.f90) checks the final stereo stream.

### Rehearsing before construction

The [MIDI compiler](../src/midi.f90) groups attacks by track, channel, programme and suggested voice. A first pass schedules non-overlapping reader lanes and reserves a low gate between tape notes. A second pass produces the holes once per lane. Construction packs them into stock. Rehearsal keeps the same columns in a temporary 16-bit matrix. Both paths use the same lane-to-rack conversion. Selection changes rebuild the matrix. A level or pan gesture changes only the rack settings and invalidates old audio cues.

For metrical MIDI the parser integrates each delta using the tempo in effect over that interval. A tempo change applies to the following interval. The parser keeps a 64-bit numerator in microseconds times PPQ, including pedal releases and the final rest. Automatic, Precision and Economy use the exact fraction. Manual preserves the previous millisecond rounding. At 100% speed the compiler chooses the nearest column at 60 simulation ticks per second. The attack error bound is half a column, plus up to half a millisecond in Manual. A short gate can stretch to one column. A complete card stack rounds up to a multiple of 80 columns. Looping repeats any end padding, so loop phase can slip even when the attacks within a single pass have no cumulative timing error.

The planner sizes each candidate period from 2 to 120 ticks without materialising its paper. The nearest column is the rounded quotient of six times the time numerator by 1,000 times PPQ, speed percentage and period. One shared lane allocator groups notes by instrument and pan and reserves an extra low column on tape. It counts the actual reader stock and rejects out-of-budget grids. The rank first minimises peak demand beyond the voice limit. Economy considers stock next. The accuracy criteria in order are total and maximum absolute attack error, merged onset times, total and maximum gate-end error, and absolute cycle duration error when cycling. All ranking uses integers. For equal accuracy Automatic uses the least stock and Precision uses the shortest period. The winner alone needs a full contact matrix. The saved result contains a standard clock, wire nets, paper and instrument parameters. There is no saved timing policy or MIDI dependency.

The [transport](../src/mix_transport.inc) indexes those columns at the reader clock period and calls the production contact decoder and stereo bus in lane order. This shortcut applies to the straight leads emitted by the importer. Hand-wired machines still run their full circuit. The timeline counts simulation ticks. Up to 48 evenly spaced snapshots plus one at the loop entrance retain voice phases, releases and both feedback buffers. A seek begins at the nearest usable state and runs the intervening blocks silently in batches of at most 128. Each batch checks for elapsed time after a block, yielding at roughly 5.6 ms. Timing affects the wait, never the destination sample. Allocation failure leaves a slower replay from the start. The cache is discarded on leaving the press.

Gain and pan targets ramp over a block. A timbre edit releases an old voice and reopens the gate. Clear adds a DC blocker, reduces the upper partials of high notes and the modulation depth of high phase-modulated voices, and corrects the second strings oscillator at its own frequency. In dense chords, released Clear voices fade faster. Card velocity v becomes v × (0.70 + 0.30v). A stereo-linked guard attenuates both channels together above 0.88 and recovers at most 0.016 gain per block. The warning lamp sees the peak before this reduction. Old machines start with the original Vintage character. These choices never feed signals back into the simulation.

## A second life for a pixel

Classic takes the original magnify and upload path. Selecting it releases the optical buffers and workers. A monitor reads the finished picture and writes a separate upload texture. The fitted physical pixel area sets the sampling pitch. SDL retains the logical rectangle, window mapping and nearest-neighbour presentation. This keeps a larger desk, the fixed game camera and an optional higher-density mask independent.

1. **Light.** The playfield adds explicit contributions at doors, beams, valves, flags and the robot, including sources up to 32 pixels beyond the edge. A brightness threshold and saturation test also pick up coloured leads, lamps and digits. Pale type and platforms contribute little. Two separable sliding box passes soften this quarter-width, quarter-height RGB grid. Bilinear sampling and a bounded highlight curve add light back at the artwork pitch.
2. **Material.** The palette lookup works in the game's display-referred RGB values. Monochrome weights green most strongly, lifts alarms and assigns deliberate levels to cable inks. The passive panel quantises drive to eight shades. A table applies brightness, black lift, warmth and gamma. These curves aim to preserve legibility rather than provide calibrated radiometry.
3. **Time.** A three-channel real array at source resolution holds the slow response. With elapsed display seconds Δt, LCD cells approach the target with residual fraction exp(−Δt/τ), choosing τ independently for darker and lighter transitions. An enabled phosphor also retains the brighter of the current response and decaying previous emission. The visible mix takes 59% slow output and 41% immediate drive. Only the slow output feeds the next frame. Stopping the simulation clock leaves the optical clock independent.
4. **Beam and glass.** An optional horizontal kernel softens or sharpens edges, spreads chroma and offsets red and blue. A cached address and packed three-channel gain per output sample apply the radial transform, scanlines, mask, cell boundaries, corner shading and edge falloff. Optional grain uses a time and row seed outside gameplay. Pointer events use the same output-to-art transform. In the Lab the optics cover only the demonstration rectangle. Moving the split does not discard the demonstration's history.

The first exposure seeds history from the new picture. The renderer reseeds for screen and technology changes, resizes, discontinuous camera moves, rewind, restored flags, playback transitions and long gaps. No monitor state enters simulation registers, tape, files shared with players or solver nodes. An integer event counter marks discontinuities even if several game updates happen between frames.

Configuration changes rebuild the lookup tables and arrays. Steady frames reuse them. Up to three SDL worker threads plus the caller handle disjoint rows, with a semaphore barrier before dependent passes. No worker calls the video API, advances a machine tick or mutates the scene. Fewer workers are used if creation fails. Classic needs none. The optional arrays are checked against a 384 MiB budget with wide arithmetic before allocation. If an effect cannot obtain its buffers or texture, the game tries Classic for the session. See [measurements and limitations](PERFORMANCE.md).

SDL handles final presentation. A programmable GPU pass could reduce the CPU work per output pixel, but it would need a portable shader toolchain and additional program formats. The shipped stages and workers use native Fortran with SDL bindings. There are no shader binaries, external textures or extra runtime dependencies.

## Historical choices

The fixed-form files deliberately mix eras. GNU Fortran's `-std=legacy` accepts this combination. The project does not claim strict conformance to a 1966 compiler.

* The FORTRAN 66 idiom is clearest in the numbered DO loops, subroutines with scalar arguments, COMMON storage, EQUIVALENCE, DATA initialisation and computed GO TO dispatch. See `loadrm`, `reset`, `floor1`, `stamp` and the sound-event table in `synth`. Fixed columns and continuation marks keep those parts recognisable as card-era code.
* FORTRAN 77 features include CHARACTER data, PARAMETER constants, lower bounds of zero, block IF and SAVE. They make room titles, glyph masks, channel state and tile coordinates easier to read. The 16-bit INTEGER*2 audio buffer is a compiler extension.
* Later Fortran supplies IMPLICIT NONE, portable bit intrinsics, module interfaces, free-form code, array assignment, named kinds and stream file output. They reduce manual bookkeeping in the menu, replay and export code. INCLUDE statements share the declarations used by both source forms.
* Fortran 2003 C interoperability supplies BIND(C), C_PTR, C_FUNPTR, C_LOC and C_BOOL. The interface maps SDL3's 128-byte event storage, pointers and audio specification directly. Fortran 2008 ERROR STOP reports failed checks. Explicit Makefile target symbols select native filesystem interfaces. The gameplay source is shared.

## Persistence

The path resolver checks the executable directory reported by SDL before requesting any user directories. The macOS bundle declares its base as the enclosing directory. Windows calls SHGetKnownFolderPath for Saved Games and converts native UTF-16 paths to UTF-8. Linux applies the absolute-path rule to XDG data and configuration independently. The profile carries the active roots, applicable migration candidates and the session's write status.

SDL3 opens Unicode paths and creates nested directories. The writer verifies a temporary sibling byte for byte, publishes it with MoveFileExW, renameat2, renamex_np or rename as appropriate, and verifies the committed record. Initial import uses exclusive publication. The campaign and sound files are separate transactions. The settings record is created first, then the campaign, then the normal-mode migration marker. A startup warning inhibits further writes when data needs attention. See [User data](USER-DATA.md) for recovery and transfer.

## Source inventory

All game implementation is Fortran. Run `make count` for physical lines, including blank lines and comments. Generated includes and external libraries are excluded.

| Source category | Files | Lines |
| --- | ---: | ---: |
| Fixed-form game and includes | 7 | 1,102 |
| Free-form game and includes, with bindings | 61 | 19,504 |
| Fortran tests and route generator | 23 | 5,161 |
| Fortran artwork and capture tools | 10 | 949 |
| **All Fortran** | **101** | **26,716** |
| Shell scripts | 10 | 780 |
| Makefile | 1 | 266 |
| PowerShell | 1 | 255 |
| NSIS | 1 | 235 |
| Windows resources | 1 | 36 |
| Dockerfile | 1 | 20 |
| Workflow YAML | 3 | 210 |
| XML plist and desktop entry | 2 | 25 |
