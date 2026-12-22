# Inside PUNCHCARD '66

## Where the Fortran runs

A native GNU Fortran main program owns the window loop. It pumps SDL3 events, advances a 60 Hz simulation, draws a frame into ordinary integer memory, fills an audio queue, and presents. All authored game logic, including the pixel and waveform generators, lives in Fortran. The supplied executable contains machine code produced directly by gfortran.

| Source | Responsibility |
| --- | --- |
| `src/main.f90`, `src/sdl3.f90` | Process lifetime, direct C ABI declarations, event decoding, frame pacing, texture upload, audio queue |
| `src/controller.f90`, `src/panel.f90` | Menu transitions, input edges, timekeeping, save records, rewind, solution playback |
| `src/filesystem.f90`, `src/storage.f90` | UTF-8 filesystem bindings, profile selection, save validation, migration and atomic publication |
| `src/decks.f`, `src/machine.inc` | Twelve room programs, physical constants and register layout |
| `src/engine.f` | Motion, support detection, card phases, switches, sockets, hazards, completion |
| `src/raster.f`, `src/paint.inc` | Clipped primitive drawing, colour interpolation, font masks, video memory |
| `src/sprites.f` | Layered robot, animated reels, cards and valves |
| `src/cabinet.f90`, `src/playfield.f90`, `src/display.f90` | Back wall, live mechanisms, HUD, menus, pause and ending |
| `src/layout.f90`, `src/format.f90` | Bounded bay records, conversion to and from wiring, validation and interchange |
| `src/recordings.f90`, `src/proofs.f90`, `src/search.f90` | Tick driver, personal tapes, revision checks and incremental search |
| `src/editor.f90`, `src/library.f90`, `src/studio.f90` | Transactions, selection, independent slots, previews, campaigns and test sessions |
| `src/workstation.f90`, `src/controls.f90`, `src/dialogs.f90` | Pixel panels, shared hit regions, key commands and SDL3 file, pointer and text input |
| `tests/interchange.f90`, `tests/designer.f90`, `tests/solver.f90` | Tick parity, editing and sharing workflows, blind search benchmarks |
| `src/synth.f` | Original score, envelopes, effects and PCM mixing |
| `tests/pilot.f90`, `tests/check.f90` | Produce controller recordings and independently play them back under runtime checks |
| `tests/storage.f90`, `tests/storage.sh` | Isolated profiles, platform paths, portable mode and failure tests |
| `tools/windows_art.f90` | Windows wizard bitmaps and multi-resolution application icon |
| `tools/prints.f90`, `tools/icon.f90`, `tools/reel.f90` | Draw the icon and screenshots, write macOS ICNS chunks and export the gameplay reel |

## A machine cycle

The fixed-form entry point is `cycle(dir,jump,swap)`. A direction of −1, 0 or 1, a jump level, and a one-tick phase pulse specify the entire input. Event polling keeps held keys separate from fresh presses. This lets a quick tap survive until the next tick. A late presentation can catch up by several ticks. The driver caps the backlog at four intervals so a stall cannot cause a long burst of unseen play. Losing keyboard focus pauses a live game.

1. Move the shuttle under a standing robot by the difference between two samples of its triangle wave. Each end has a short dwell.
2. Move loose cores with tape and gravity. Search for a free socket within magnetic reach. A captured core keeps its socket index.
3. Update acceleration, the jump buffer and the grace period after walking off a ledge. Resolve horizontal motion, including a grounded push, before resolving the vertical sweep.
4. Collect the punch card and optional tube, latch relays, test hazards, then evaluate the OUT condition. The door requires a card, a socket for every core and all relays. A tube contributes only to the collection.
5. Draw the current state and let the audio mixer start the corresponding event voice.

The classic board spans 32 columns by 16 rows of 16 pixels. Custom boards can extend to 64 columns. Two rows are reserved above the working area. Coordinates count sixteenths of a pixel. Positive Y points down. Positions refer to the centre of an object's feet. The robot's collision box is 12 × 16 pixels. Its antenna and decorative edges extend beyond the box. A full jump covers 840 fixed-point units, or 52.5 pixels, just over three tiles. A grounded push caps the robot at one pixel per tick.

Steel and belts reject penetrating rectangles using half-open edges. The vertical sweep picks the first crossed support. A/B rails and shuttles only catch downward motion. A rail swap can happen during a jump, and a core falls when its rail switches off. The simulation uses integers throughout, so the recordings have the same contact timing on the two CPU architectures.

## The rewind tape

The immutable deck occupies `/wiring/`. The mutable simulation uses thirty default integers in `/cpu/`. An EQUIVALENCE declaration exposes the same storage as `regs(30)`. Capturing one step copies all thirty words. With the supplied compiler settings, 900 snapshots consume 108,000 bytes. Rewinding restores the local clock, platform positions derived from that clock, switches, core velocities, collectibles and jump state together.

The score clock, campaign progress and audio stream remain outside the tape. H saves one extra snapshot, resets the current room and consumes the compressed input stream from the build. The observer can leave playback early. Either way the prior snapshot and history survive. Tests verify that a demonstration cannot improve a stored score.

## From punched card to running machine

A layout stores a width, a visual style, metadata and an ordered sequence of parts with stable serials. A page adds separate creator, computer and personal recordings, best time and tube progress. A volume contains a standalone page or up to twelve campaign pages. The immutable built-in room programs still load directly. The template importer reads their actual wiring into a fresh layout. `install_layout` projects the same device types back into the fixed-form arrays. The original movement and collision routines then run unchanged apart from horizontal bounds.

The graphical editor checkpoints both sides of a gesture. A bounded 128-operation history holds the layout, selection, recordings and records. The camera, tool and history stay outside gameplay. Previews render the actual level in strips through the existing rasteriser. Controls register their painted rectangles. SDL converts pointer coordinates through the renderer's letterbox. A native file callback posts an owned copy of the path to the event loop. Only the main loop applies changes.

Custom play and replay checking call `advance` to implement input, death recovery and rewind around `cycle`. Watching a custom tape saves the live registers, rewind buffer and clock state first. No custom clear invokes the official progression writer. Structural validation and independent replay checks run separately. A gameplay edit queues old recordings for [revision-specific revalidation](SOLVER.md). A comparison of ordered simulation inputs protects proofs across cosmetic edits without relying on a checksum.

The [file format](FORMAT.md) separates its schema and simulation versions. For future devices, keep per-object identifiers stable and encode connections explicitly in a new schema. Extend mutable registers, rewind, search state, replay compatibility and tests together. Current implicit rail, socket and relay controls require no programmable logic.

## Video and audio

The rasteriser addresses `pic(x,y)` with X as the contiguous Fortran subscript. Each row spans 2,048 bytes. Colours occupy the low 24 bits of a 32-bit pixel. Texture blending is disabled. SDL3 receives one complete streaming ARGB8888 texture per presentation and handles nearest-neighbour scaling with a 16:9 letterbox. The game has no image, shader, font or sound files to load.

The background uses restrained colours for tape reels, ferrite grids, oscilloscopes and triodes. Interactive rails also carry letters and distinct solid or dotted patterns. The robot's silhouette is drawn before its colours. The same parts animate on the title screen, in play and at the ending.

The score **Night Shift** uses 16 bars at 100 BPM. A sixteenth note spans 7,200 samples at 48 kHz. Bass, syncopated chords, a struck melody, percussion and the event voice are mixed into signed 16-bit mono PCM. The queue receives 800 samples per block. An envelope smooths mute transitions. The driver continues silently when an audio device cannot be opened.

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

The game has 6,583 physical lines in 27 Fortran source and include files. All game implementation is Fortran. The fixed-form files are a mixture of historical idioms, later language features and compiler extensions. Counts include comments, licence identifiers, preprocessing and blank lines. Run `make count` to reproduce them.

| Source category | Files | Lines |
| --- | ---: | ---: |
| Fixed-form game Fortran and shared includes | 7 | 1,058 |
| Free-form game Fortran, including bindings | 20 | 5,525 |
| Fortran tests and route generator | 6 | 1,141 |
| Fortran artwork and capture tools | 4 | 282 |
| **All Fortran** | **37** | **8,006** |
| Shell scripts | 7 | 416 |
| Makefile | 1 | 147 |
| PowerShell | 1 | 151 |
| NSIS | 1 | 235 |
| Windows resource definitions | 1 | 36 |
| Dockerfile | 1 | 20 |
| Workflow YAML | 3 | 193 |
| XML plist and desktop entry | 2 | 25 |

The remaining files are documentation, notices, configuration, checksums, media and route data. Generated include files and third-party libraries are excluded. The build generates the `--version` report from `VERSION`. The packaging harness also exercises isolated smoke and upgrade entry points.
