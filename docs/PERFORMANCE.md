# Circuit scale and display measurements

## Mixing Desk · v1.8.0

Three-run medians on an M2 Max with GNU Fortran at `-O3`, while other builds were active. The table shows milliseconds per combined simulation and stereo block using the bank test described below. Run `make soundcheck` at v1.7.0 and on the development branch, then `build/soundcheck --clear`.

| Readers | v1.7.0 | Vintage | Clear |
| ---: | ---: | ---: | ---: |
| 1 | 0.125 | 0.138 | 0.147 |
| 4 | 0.488 | 0.535 | 0.570 |
| 32 | 1.147 | 1.249 | 1.313 |
| 64 | 1.211 | 1.278 | 1.343 |
| 128 | 1.262 | 1.274 | 1.355 |
| 256 | 1.268 | 1.285 | 1.369 |

A tick lasts 16.67 ms in real time. These costs exclude the display and SDL. The slowest sampled Clear block took 10.417 ms. The plateau reflects bounded voice allocation. At 256 simultaneous gated notes only the first 128 sound. Peak resident sizes across three runs were 21.2, 21.0 and 22.0 MiB respectively. Vintage also pays for live gain targets, meters and detecting instrument changes.

`make studio-probe` measured a median 5.85 ms for parsing the Canon and assessing 119 periods across three optimised Mac runs. Automatic selected two ticks per column and a 59,520-byte contact sheet. The probe then reinstated the original five-tick Manual grid for seek comparisons. That sheet took 23,680 bytes and the 49 audio snapshots totalled 8,232,196 bytes. Peak process residency reached 18.3 MiB. The first silent Clear pass to tick 14,799 took a median 1.88 seconds. A jump back near the middle using populated cues took 10 ms. The probe runs batches back to back. The interactive studio yields between batches, so a long first seek can take appreciably longer.

Run `make build/studio-probe` and then `./build/studio-probe --stock` from the repository root for a synthetic stock test. It assigns 32,768 electrical pulses to 32 lanes over an hour and checks the actual paper byte count and a complete in-memory write, read and second write. It neither renders sound nor writes a player file.

| Medium | Stock | Plan and punch | Serialise | Parse |
| --- | ---: | ---: | ---: | ---: |
| Cards | 43,200 cards | 41.2 ms | 134.7 ms | 166.9 ms |
| Tape | 32 reels of 108,000 columns | 38.1 ms | 67.2 ms | 79.9 ms |

These are medians from three optimised M2 Max runs of the synthetic workload. Both grids used two ticks. Peak process residency across both cases reached 83.2 MiB, including the comparison copies. These figures describe this sparse pulse pattern. Dense simultaneous notes and sustained releases impose different costs on the audio engine.

For a sustained drawbar note at MIDI pitch 122 the probe measures the left channel at the folded frequency of the third partial over the final second. It fell from −50.5 dBFS in Vintage to −117.5 in Clear. This is a narrow test of high-frequency suppression. Other patches and pitches can still alias. A separate 144-gate overload produced a pre-output peak of 2.542 in Vintage and 0.880 in Clear. Both then go through the ordinary output curve. Listening preferences remain personal.

## Music Hall · v1.7.0

`make soundcheck` times a release-optimised Fortran build without an audio device. Each bank uses a four-tick clock, ten cards per reader, one string rack and one lamp per reader. The notes change on every column. The logic pass advances 3,200 ticks. The combined pass measures 240 stereo blocks. The peak includes scheduling delays. The build and reload columns include serialisation and parsing respectively.

One local Apple Silicon M2 Max run, with other builds active, measured the following milliseconds.

| Readers | Build | Reload | Logic per tick | Logic and mix per tick | Slowest tick |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0.12 | 0.48 | 0.0001 | 0.128 | 0.327 |
| 4 | 0.34 | 0.30 | 0.0003 | 0.505 | 1.332 |
| 32 | 1.97 | 2.04 | 0.0022 | 1.207 | 2.244 |
| 64 | 3.95 | 6.11 | 0.0048 | 1.230 | 1.888 |
| 128 | 7.34 | 7.85 | 0.0086 | 1.307 | 2.143 |
| 256 | 14.84 | 16.25 | 0.0159 | 1.270 | 1.735 |

The last two rows both played 7,808 attacks. The final row deliberately exceeds the 128-gate allocation limit. All 256 transports still run. Repeated retriggers also consume the 48 release slots. The largest board occupied 933,048 bytes on disk. Its Classic editor paint averaged 0.61 ms for 120 frames. The benchmark process peaked at 20.41 MiB resident. The title mix averaged 0.058 ms per tick across a minute. This measures CPU work, excluding window presentation, driver delays and hardware output. It is not a frame-rate guarantee.

## Operator input · v1.6.0

Apple Silicon M2 Max, gfortran -O3, Classic software surface. Median of nine batch averages across three processes per version, alternating the two builds. One warm-up batch per scene and process. Each sample covers the simulation or interface tick and drawing. It excludes audio, optical processing, presentation and frame pacing. No gamepad was attached for this comparison.

| Workload | Frames per batch | v1.5.0 µs per frame | v1.6.0 µs per frame |
| --- | ---: | ---: | ---: |
| First bay | 500 | 704.29 | 704.86 |
| Clock District in Workbench | 220 | 346.17 | 349.35 |
| Paper desk | 450 | 618.95 | 615.25 |
| Display Lab | 280 | 337.09 | 336.11 |

Each difference is below 1% in these runs. Treat small movements in either direction as noise. The no-device path measured 0.003 µs and one idle virtual controller 2.46 µs per poll in the Mac test build, averaged over 10,000 polls. The no-device case returns almost immediately. These figures exclude event pumping and cannot predict physical input latency.

A separate Mac runtime-checking exercise attached and removed a virtual controller 64 times, averaging 24.39 ms per cycle **including three rendered frames**. Alternating up/down for 600 ticks averaged 8.09 ms per tick including drawing. Steering the fine cursor for 600 ticks averaged 6.88 ms including drawing. These diagnostic totals use a slower checking build and a synthetic device.

To repeat the paired rendering test, use [input_cost.f90](../tests/input_cost.f90) in each checkout. Set `measure` to the absolute path to that file. Run the following from a fresh checkout. Omit `-DOPERATOR` for v1.5.0.

```sh
make build/demo.inc
make -f Makefile -f - measure MEASURE="$measure" <<'EOF'
measure:
	$(FC) $(FFLAGS) $(MOD) -DOPERATOR $(GAME) $(MEASURE) -o build/measure $(SDL_LIBS)
EOF
./build/measure
```

## Paper Programming · v1.5.0

Build with `make build/feedrate`. Run `./build/feedrate` and `./build/feedrate --edit`. These are elapsed times with the optimised Fortran build. Each row times encoding and parsing in memory, then 160 live ticks including rewind bookkeeping, then 30 software redraws of the last state after a warm-up. The harness rewinds all 160 ticks. Disk I/O, SDL presentation and physical display latency are outside the measurement. Short runs are sensitive to scheduling and other work on the machine.

### Final verification

After the blocked-punch correction we repeated the measurements on the same M2 Max. Building the same edit harness with the pre-batching implementation and the final implementation gave means of 49.96, 49.71 and 50.05 ms versus 0.80, 0.69 and 0.73 ms for 2,048 stocked readers. Each mean covers five copies. The medians were **49.96 and 0.73 ms**. The original development sample below is retained for comparison.

The final 2,048-lane nearby copier averaged 187 µs per tick (413 µs maximum), with 856 µs per redraw and 43 / 29 ms to encode / parse. At two million cells the mean was 188 µs. Both spans retained the same media and history byte counts as the development sample. A separate whole-process run peaked at 173.5 MiB resident.

Three fresh alternating passes gave the following medians in µs. The 31–50 µs increase on the large boards is consistent with the earlier measurements. No media transfer runs on these boards. Wider terminal support and full-word rewind for drives are needed for correct playback. The sign of the rendering difference changed between samples. We draw no general conclusion about rendering speed.

| Reference workload | v1.4.0 | Final v1.5.0 |
| --- | ---: | ---: |
| 65,536 idle | 461 | 496 |
| 65,536 dense | 626 | 676 |
| 65,536 memory | 637 | 667 |
| Interlock CRT | 1,822 | 1,888 |
| Clock District CRT | 5,268 | 5,404 |

### A bank of twelve-channel copiers · development measurements

One reader and one punch per lane, with a card at each head. All twelve row signals travel to the punch. On an M2 Max, mean tick time for 1, 32, 256, 1,024 and 2,048 lanes was 0.19, 3.28, 24.64, 98.92 and 199.68 µs. The table uses 2,048 lanes. The ordinary separation is 16 cells.

| Local environment | Mean / worst tick µs | Draw µs | Encode / parse ms |
| --- | ---: | ---: | ---: |
| Apple Silicon native | 200 / 434 | 941 | 47 / 32 |
| Windows x86-64 guest, native instructions | 763 / 3,413 | 1,544 | 196 / 79 |
| Debian ARM64 in ARM64 VM | 194 / 352 | 957 | 39 / 27 |
| Debian x86-64 emulated | 275 / 584 | 1,379 | 54 / 31 |
| Apple Silicon, two million cells apart | 195 / 393 | 1,029 | 47 / 32 |

Both spans had 655,360 bytes of raw media, 29,491,200 bytes of packed signal history and 8,060,928 bytes charged to the paper journal after the sample. This accounting excludes container and allocator overhead. Text grew from 2,089,838 to 2,100,078 bytes because the addresses have more digits. The Mac run with 2,048 sorters and two destinations each averaged 235 µs per tick, peaking at 1,484 µs. Its packed history used 44,236,800 bytes and the journal charged 98,304 bytes. Some machines finish their programme during the sample.

The 32,768-card stack occupied 5,242,880 bytes of hole data and 10,485,964 bytes as a complete text bay. Encoding and parsing took 111 and 132 ms on the Mac. For a loop of 1,048,575 frames the corresponding figures were 1,048,575 bytes, 2,097,355 bytes and 22 and 26 ms. Peak resident memory across the whole Mac feedrate process was 174 MiB. It includes the editor, codec temporaries and history.

Duplicating a selection of 2,048 stocked readers used to resize the tray list once per reader during development. Reserving the batch and filling the remapped entries took the mean from 49.74 to 0.78 ms over five copies on this Mac. Undo took 0.22 ms in both samples. This compares two builds of v1.5.

### Repeating existing workloads

`make scale display-bench` on the released v1.4.0 and the candidate, on the same Mac. Values are medians of the means from three alternating runs, in µs. The last two rows measure CPU redraws with Colour CRT.

| Workload | v1.4.0 | v1.5.0 |
| --- | ---: | ---: |
| 65,536 idle devices | 479 | 526 |
| 65,536 dense, 262,144 leads | 628 | 680 |
| 65,536 memory | 657 | 678 |
| Interlock at 1024 × 576 | 1,896 | 1,814 |
| Clock District at 1920 × 1080 | 5,663 | 5,486 |

The large board samples cost an extra 21–52 µs per tick. Inspection found the paper pass is gated on the presence of stations. Existing boards retain the narrow pin bank. Pin addressing now uses the board's stride and packing handles full transport words. These timings do not isolate the cost of either change. The dense sample still uses about 4% of a 60 Hz tick for the circuit test alone. Peak resident memory for a separate full scale pass measured 323 and 314 MiB respectively. These short local samples cannot predict sustained frame rates or establish a general rendering speed-up.

## Display Lab · v1.4.0

Run `make display-bench`. The Fortran photometer paints Interlock at 512 × 288 and repeats the test with the Clock District Workbench at 1024 × 576, 959 devices and two probes. The latter is a live panel held at the same state after 150 steps. Each measurement times 18 redraws after three warm-ups. It includes the base renderer and CPU processing. It excludes simulation, texture upload, presentation, worker launch and recalculating the glass when changing size or settings. A 60 Hz frame has about 16.67 ms for **all** work.

These figures come from the v1.4.0 playtest build, before the final monochrome captions and pin shapes. Measurements are in milliseconds, **mean / slowest**. Mac figures are a repeat on an M2 Max. Windows ran natively in an x86-64 VM. Debian ARM64 used a same-architecture Linux VM and Debian x86-64 ran under emulation. Scheduling and concurrent builds can affect these short samples. They measure drawing time, not physical monitor latency or sustained refresh rate.

### Colour CRT by output size

| Scene and effect raster | Mac | Windows VM | Linux ARM64 | Linux x86-64 emulated | Effect MiB |
| --- | ---: | ---: | ---: | ---: | ---: |
| Bay 512 × 288 | 1.66 / 1.74 | 5.12 / 5.61 | 1.81 / 2.10 | 3.53 / 3.83 | 4.83 |
| Bay 1024 × 576 | 1.95 / 2.20 | 5.49 / 5.84 | 1.96 / 2.04 | 3.72 / 3.92 | 9.90 |
| Bay 1280 × 720 | 2.39 / 2.81 | 6.90 / 8.20 | 2.09 / 2.22 | 3.83 / 3.94 | 13.69 |
| Bay 1920 × 1080 | 2.59 / 3.12 | 7.26 / 9.37 | 2.57 / 3.25 | 4.31 / 4.52 | 26.88 |
| Bay 2560 × 1440 | 3.14 / 3.20 | 8.94 / 9.64 | 3.57 / 6.70 | 5.00 / 5.12 | 45.33 |
| Bay 3840 × 2160 | 5.11 / 5.25 | 13.68 / 14.77 | 5.93 / 12.01 | 6.78 / 6.88 | 98.07 |
| Desk 1920 × 1080 | 5.37 / 5.53 | 18.59 / 21.54 | 7.28 / 10.08 | 12.38 / 14.67 | 36.06 |

The initial Mac run during other builds had a 4K mean of 10.02 ms and a 24.25 ms outlier. The repeat shows why this is a budget estimate. On the Windows VM the large CRT desk alone exceeded the 60 Hz budget. Choose Soft Bloom or Classic for busy panels. Economy reduces the cost of the output pass. A smaller editor surface also reduces the cost of the response pass.

### Interlock · 1920 × 1080 output

| Screen | Mac | Windows VM | Linux ARM64 | Linux x86-64 emulated | History MiB | Total effect MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Classic | 1.03 / 1.16 | 1.67 / 1.84 | 1.01 / 1.05 | 1.19 / 1.40 | 0.00 | 0.00 |
| Soft Bloom | 2.08 / 2.13 | 5.69 / 5.94 | 2.17 / 2.42 | 3.16 / 3.27 | 0.00 | 24.63 |
| Colour CRT | 2.59 / 3.12 | 7.26 / 9.37 | 2.57 / 3.25 | 4.31 / 4.52 | 1.69 | 26.88 |
| Green Phosphor | 2.58 / 2.64 | 7.76 / 8.83 | 2.60 / 2.69 | 4.51 / 4.61 | 1.69 | 26.88 |
| Amber Phosphor | 2.63 / 2.93 | 7.61 / 8.11 | 2.58 / 2.65 | 4.56 / 4.71 | 1.69 | 26.88 |
| Vintage Monochrome LCD | 1.85 / 1.91 | 4.83 / 5.19 | 2.39 / 6.02 | 2.67 / 2.88 | 1.69 | 25.98 |
| Early Colour LCD | 1.82 / 2.02 | 4.74 / 5.50 | 2.28 / 5.97 | 2.62 / 2.77 | 1.69 | 25.98 |
| Plasma Display | 2.51 / 3.14 | 6.90 / 7.12 | 2.42 / 2.54 | 4.07 / 4.18 | 1.69 | 26.31 |
| Vacuum Fluorescent Display | 2.66 / 3.41 | 7.68 / 8.88 | 3.08 / 5.00 | 4.53 / 4.67 | 1.69 | 26.88 |
| Modern LCD | 1.66 / 1.71 | 3.73 / 3.96 | 2.52 / 5.78 | 1.87 / 2.01 | 0.00 | 24.29 |
| Custom | 3.49 / 3.69 | 9.23 / 10.04 | 4.48 / 7.57 | 5.45 / 5.83 | 1.69 | 26.88 |

Custom here uses Colour CRT with Grain 3. The [gallery](PHOSPHOR.md) shows a different custom recipe. Classic uses the original magnification pass and no optical arrays. Its upload width in the six game tests is 512, 1024, 1280, 1920, 1920 and 1920 respectively. On the desk Classic uploads 1024 × 576. The benchmark reports actual upload dimensions separately from the source.

### Stage breakdown on Apple Silicon

Mean CPU milliseconds at 1920 × 1080 output. Response includes palette, history and beam work. Glass includes the final gather, gain and optional grain. Totals include timer overhead.

| Case | Artwork | Diffusion | Response | Glass | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| Soft Bloom | 0.700 | 0.233 | 0.242 | 0.906 | 2.081 |
| Colour CRT | 0.729 | 0.237 | 0.701 | 0.922 | 2.589 |
| Vintage Monochrome LCD | 0.727 | 0.000 | 0.199 | 0.919 | 1.845 |
| Custom | 0.717 | 0.235 | 0.640 | 1.897 | 3.490 |
| Colour CRT desk | 1.175 | 0.837 | 2.464 | 0.894 | 5.370 |

The history uses 12 bytes per source pixel when active, about 1.69 MiB for a bay and 6.75 MiB for this desk. Total effect storage includes history, working colour buffers, a padded low-resolution light field when needed, the output image and cached sampling maps. It excludes the existing game surfaces, small fixed tables, thread stacks and SDL or driver allocations. The array budget is 384 MiB. The Full landscape raster fits 3840 × 2160 and Economy fits 1280 × 720. Fewer physical samples can reduce the appearance of a fine mask. An allocation failure falls back to Classic for the session.

## Choosing a budget

The editor starts with a small allocation. It grows the active parts and leads as needed. A large project warning appears above 16,384 components. This is a reminder to save and check **Stats**. It never alters the circuit. Actual speed depends on fan-out, device mix, drawing scale, history depth and the computer.

| Constraint | v1.3 and v1.4 behaviour |
| --- | --- |
| Geometry | Expanded worlds use signed X and Y from −4,000,000 to +4,000,000. Bounded legacy rooms retain 32–64 columns and 14 working rows, with engineering sheets up to 4,096 × 4,096. |
| File safety | Format 3 allows 32,000,000 bytes per file, up to 262,144 physical records, 131,072 devices, 524,288 leads and 4,096 named locations per expanded sheet. These maxima cannot always fit together. See [the format](FORMAT.md). |
| Local capacity | Default 65,536 physical records. Set `PC66_TILES_K` from 1 to 256 in units of 1,024 records. Default 65,536 devices and 262,144 leads. Set `PC66_LOGIC_K` before starting the program to a number from 1 to 128, in units of 1,024 devices. Wire capacity follows at four times this value. This limits total leads, independent of the number on any pin. |
| History | Up to 900 ticks or 15 seconds at 60 Hz. `PC66_REWIND_MB` controls circuit tape allocation in MiB, default 64, range 8–256. A sheet with large state fields may retain fewer ticks. The run reports this. For expanded playable bays a fixed 8 MiB allowance ensures identical rewind commands across configurations. Depth is the smaller of 900 ticks and the number of complete packed states that fit. A checkpoint also starts a fresh history. |
| Editing | Up to 128 undo transactions. A separate 96 MiB layout-history policy prunes older transactions for large sheets. Live circuit state and analyser samples are independent of undo. |
| Search | A [separate node budget](SOLVER.md) applies only to puzzle search. Running a sheet never invokes a solver. |

Environment variables are machine-local. For example, in a POSIX shell run `PC66_LOGIC_K=128 PC66_REWIND_MB=128 ./build/punchcard66`. PowerShell users can set `$env:PC66_LOGIC_K = '128'` before launching the executable from that shell. A file cannot request a higher budget. If import fails, check the error and the budget before retrying. Keep an exported copy before experimenting with large sheets. The memory figures below are estimates for particular buffers. Leave headroom for the UI, undo, import validation, operating system and allocator. Very low system memory can still cause the OS to terminate an application.

## Empty distance

Run `make distance` to compare two banks of 2,048 devices each, one bank of clocks and one of counters, with 2,048 leads and 4,096 steel tiles. The left bank stays put and the right one moves. Each row measures 2,400 real calls to the simulation including history capture. The driver compares **all 4,096 component words after every tick** with the adjacent case and checks rewind by 60 steps. Timings exclude those comparisons. Drawing measures 40 stationary Classic editor frames after a warm-up. Save and load are in-memory.

| Empty cells | Ticks/s | Mean µs | Worst µs | Terrain and flag index bytes | Circuit tape bytes | File bytes | Save ms | Load ms | Draw ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 24310.937 | 41.134 | 93.000 | 196704 | 4917600 | 215600 | 16.994 | 4.737 | 3.608 |
| 1000 | 25724.851 | 38.873 | 53.000 | 196704 | 4917600 | 222000 | 9.715 | 3.256 | 3.569 |
| 1000000 | 25055.592 | 39.911 | 71.000 | 196704 | 4917600 | 234287 | 9.767 | 3.394 | 3.568 |
| 3000000 | 25488.259 | 39.234 | 67.000 | 196704 | 4917600 | 234287 | 10.139 | 3.468 | 3.596 |

The terrain and flag maps used **196,704 bytes** and the circuit ring used **4,917,600 bytes** at every separation. Longer decimal addresses increased text length. The largest gap took 39.234 µs per tick, compared with 41.134 µs for adjacent banks in this run. Small timing differences vary with scheduling and cache effects. There is no additional simulation step per cell of wire. The process peaked at 98,680,832 resident bytes, including a 78,643,200-byte reference history retained solely by this test. This is a measurement on one Apple Silicon Mac with optimised GNU Fortran, not a memory requirement for players.

## Large sheets

Measurements from one Apple Silicon run of the optimised GNU Fortran driver. Run `make build/scale`, then `PC66_LOGIC_K=128 ./build/scale`. The 42 rows below include the experimental tier. The complete process peaked at **397,410,304 bytes resident** on macOS, including test copies and serialisation buffers.

* Idle uses LOW sources. Oscillator feeds each inverter back to itself. Dense connects four-input XORs with four leads per device. Memory mixes clocks, counters and sixty-tick delays. Chain links inverters end to end. Fanout drives every buffer from one clock. Independent uses separate clock and rising-edge pairs.
* Each sample measures a real logical step including snapshot work, without drawing. Each workload rewinds 90 steps and reproduces the final words and tick number. The time columns report mean and worst observed ticks. Rates are throughput with no pacing.
* State estimates use 128 bytes per device plus 32 per lead for the active working set. Tape is the reserved packed words and 108,000 bytes of base registers. It excludes the separate 16 × 900 integer probe buffer. Editor time averages ten stationary Classic drawing passes after warm-up, with the view and validation caches populated. Panning, moving parts or opening the overview can cost more. Save and load are in-memory text encoding and validated decoding, excluding disk latency. Serialisation is synchronous and can pause the UI briefly.
* On this machine the **65,536-device dense** sample averaged 0.635 ms per tick and 1.220 ms per Classic editor draw. The experimental **131,072-device dense** sample averaged 1.230 ms and 1.125 ms respectively. Both are within a 16.67 ms frame interval in this isolated test. This is no guarantee on another machine or an arbitrary wiring layout. Deep memory has a separate cost. At 65,536 mixed memory devices the default tape held 255 ticks, compared with 900 for the same number of simple gates.
* Evaluation remains a full, synchronous traversal of cached terminal nets. Oscillators, counters, delays and off-screen devices advance normally. The loop limits how much wall-clock debt it tries to recover. It can slow down without skipping a logical state. No timing measurement controls simulation decisions.

| Chips | Load | Leads | Samples | Ticks/s | Mean µs | Worst µs | State KiB | Tape KiB | Ticks held | Edit ms | Save ms | Load ms |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 384 | idle | 0 | 1200 | 306278.714 | 3.265 | 14.000 | 48 | 147 | 900 | 0.332 | 0.553 | 0.163 |
| 384 | oscillator | 384 | 1200 | 335852.225 | 2.978 | 10.000 | 60 | 147 | 900 | 0.276 | 0.881 | 0.280 |
| 384 | dense | 1536 | 1200 | 240867.122 | 4.152 | 6.000 | 96 | 147 | 900 | 0.334 | 1.711 | 0.501 |
| 384 | memory | 288 | 1200 | 240000.000 | 4.167 | 17.000 | 57 | 1462 | 900 | 0.285 | 0.709 | 0.250 |
| 384 | chain | 383 | 1200 | 315291.645 | 3.172 | 10.000 | 59 | 147 | 900 | 0.268 | 0.769 | 0.245 |
| 384 | fanout | 383 | 1200 | 312500.000 | 3.200 | 9.000 | 59 | 154 | 900 | 0.959 | 0.709 | 0.220 |
| 384 | independent | 192 | 1200 | 327600.328 | 3.053 | 10.000 | 54 | 555 | 900 | 0.252 | 0.547 | 0.184 |
| 1024 | idle | 0 | 1200 | 122900.451 | 8.137 | 652.000 | 128 | 217 | 900 | 0.276 | 1.032 | 0.363 |
| 1024 | oscillator | 1024 | 1200 | 115696.105 | 8.643 | 94.000 | 160 | 217 | 900 | 0.272 | 1.916 | 0.603 |
| 1024 | dense | 4096 | 1200 | 101497.082 | 9.852 | 45.000 | 256 | 217 | 900 | 0.353 | 4.324 | 1.261 |
| 1024 | memory | 768 | 1200 | 98159.509 | 10.188 | 34.000 | 152 | 3712 | 900 | 0.280 | 1.719 | 0.536 |
| 1024 | chain | 1023 | 1200 | 124442.601 | 8.036 | 25.000 | 159 | 217 | 900 | 0.258 | 1.900 | 0.614 |
| 1024 | fanout | 1023 | 1200 | 115986.855 | 8.622 | 19.000 | 159 | 225 | 900 | 2.182 | 1.801 | 0.546 |
| 1024 | independent | 512 | 1200 | 123064.301 | 8.126 | 82.000 | 144 | 1307 | 900 | 0.287 | 1.490 | 0.499 |
| 4096 | idle | 0 | 1200 | 33589.923 | 29.771 | 119.000 | 512 | 555 | 900 | 0.331 | 4.047 | 1.386 |
| 4096 | oscillator | 4096 | 1200 | 31603.065 | 31.642 | 79.000 | 640 | 555 | 900 | 0.391 | 7.668 | 2.612 |
| 4096 | dense | 16384 | 1200 | 26144.360 | 38.249 | 204.000 | 1024 | 555 | 900 | 0.867 | 18.201 | 5.678 |
| 4096 | memory | 3072 | 1200 | 25040.169 | 39.936 | 328.000 | 608 | 14512 | 900 | 0.358 | 6.585 | 2.229 |
| 4096 | chain | 4095 | 1200 | 31179.359 | 32.072 | 70.000 | 639 | 555 | 900 | 0.349 | 8.248 | 2.401 |
| 4096 | fanout | 4095 | 1200 | 30287.733 | 33.017 | 122.000 | 639 | 562 | 900 | 8.021 | 7.549 | 2.228 |
| 4096 | independent | 2048 | 1200 | 31137.289 | 32.116 | 120.000 | 576 | 4907 | 900 | 0.310 | 5.722 | 2.039 |
| 16384 | idle | 0 | 366 | 8767.307 | 114.060 | 142.000 | 2048 | 1905 | 900 | 0.449 | 16.309 | 6.019 |
| 16384 | oscillator | 16384 | 366 | 7884.533 | 126.831 | 179.000 | 2560 | 1905 | 900 | 0.936 | 30.443 | 10.369 |
| 16384 | dense | 65536 | 366 | 6470.547 | 154.546 | 196.000 | 4096 | 1905 | 900 | 1.197 | 73.074 | 24.048 |
| 16384 | memory | 12288 | 366 | 5914.291 | 169.082 | 236.000 | 2432 | 57712 | 900 | 0.951 | 27.556 | 9.947 |
| 16384 | chain | 16383 | 366 | 7714.521 | 129.626 | 158.000 | 2559 | 1905 | 900 | 0.904 | 55.964 | 19.067 |
| 16384 | fanout | 16383 | 366 | 7413.109 | 134.896 | 195.000 | 2559 | 1912 | 900 | 1.282 | 29.867 | 9.933 |
| 16384 | independent | 8192 | 366 | 7878.931 | 126.921 | 187.000 | 2304 | 19307 | 900 | 0.904 | 23.300 | 8.496 |
| 65536 | idle | 0 | 120 | 2128.263 | 469.867 | 532.000 | 8192 | 7305 | 900 | 0.440 | 66.642 | 25.463 |
| 65536 | oscillator | 65536 | 120 | 1867.617 | 535.442 | 669.000 | 10240 | 7305 | 900 | 0.961 | 123.020 | 44.813 |
| 65536 | dense | 262144 | 120 | 1574.927 | 634.950 | 819.000 | 16384 | 7305 | 900 | 1.220 | 297.384 | 103.565 |
| 65536 | memory | 49152 | 120 | 1574.390 | 635.167 | 757.000 | 9728 | 65387 | 255 | 0.916 | 113.987 | 40.135 |
| 65536 | chain | 65535 | 120 | 1939.990 | 515.467 | 631.000 | 10239 | 7305 | 900 | 0.900 | 128.604 | 45.903 |
| 65536 | fanout | 65535 | 120 | 1885.014 | 530.500 | 710.000 | 10239 | 7312 | 900 | 2.323 | 120.193 | 38.904 |
| 65536 | independent | 32768 | 120 | 1956.788 | 511.042 | 605.000 | 9216 | 65558 | 767 | 0.854 | 97.303 | 35.884 |
| 131072 | idle | 0 | 120 | 1093.026 | 914.892 | 1038.000 | 16384 | 14505 | 900 | 0.443 | 134.122 | 49.796 |
| 131072 | oscillator | 131072 | 120 | 943.990 | 1059.333 | 1313.000 | 20480 | 14505 | 900 | 0.938 | 244.570 | 87.148 |
| 131072 | dense | 524288 | 120 | 813.124 | 1229.825 | 1381.000 | 32768 | 14505 | 900 | 1.125 | 594.897 | 206.677 |
| 131072 | memory | 98304 | 120 | 794.434 | 1258.758 | 1428.000 | 19456 | 65130 | 127 | 0.939 | 218.041 | 82.748 |
| 131072 | chain | 131071 | 120 | 991.621 | 1008.450 | 1077.000 | 20479 | 14505 | 900 | 0.973 | 251.035 | 86.952 |
| 131072 | fanout | 131071 | 120 | 926.355 | 1079.500 | 1336.000 | 20479 | 14512 | 900 | 3.643 | 239.065 | 79.220 |
| 131072 | independent | 65536 | 120 | 999.892 | 1000.108 | 1255.000 | 18432 | 65472 | 383 | 0.843 | 190.105 | 71.874 |

## Display presets

The packaged executable's `--logic-smoke` test measures twelve CPU draws and any software expansion per scene after one warm-up draw. Each entry gives the mean in **microseconds**. Tests use the title panel, Cold Start and a live Binary Count scope at 100% editor UI. They exclude GPU upload, presentation, input latency and monitor synchronisation. Hardware, VM scheduling and cache effects can dominate these short samples. Windows uses the SDL dummy driver. The Debian containers use Xvfb, with x86-64 emulated. macOS uses Apple Silicon.

| Target | Upload | Menu µs | Game µs | Workbench µs |
| --- | --- | ---: | ---: | ---: |
| macOS ARM64 | 512 × 288 | 1095 | 695 | 247 |
| macOS ARM64 | 768 × 432 | 1217 | 804 | 573 |
| macOS ARM64 | 1024 × 576 | 1218 | 824 | 1000 |
| macOS ARM64 | 1280 × 720 | 1326 | 900 | 1567 |
| macOS ARM64 | 1920 × 1080 | 1486 | 1043 | 3132 |
| Windows x86-64 | 512 × 288 | 1589 | 1041 | 369 |
| Windows x86-64 | 768 × 432 | 1597 | 1053 | 638 |
| Windows x86-64 | 1024 × 576 | 1640 | 1149 | 1136 |
| Windows x86-64 | 1280 × 720 | 1861 | 1210 | 1650 |
| Windows x86-64 | 1920 × 1080 | 2274 | 1648 | 3367 |
| Linux ARM64 | 512 × 288 | 1125 | 699 | 270 |
| Linux ARM64 | 768 × 432 | 1249 | 815 | 554 |
| Linux ARM64 | 1024 × 576 | 1316 | 859 | 981 |
| Linux ARM64 | 1280 × 720 | 1332 | 897 | 1452 |
| Linux ARM64 | 1920 × 1080 | 1468 | 1047 | 2993 |
| Linux x86-64 | 512 × 288 | 1705 | 1002 | 350 |
| Linux x86-64 | 768 × 432 | 1483 | 927 | 579 |
| Linux x86-64 | 1024 × 576 | 1342 | 912 | 958 |
| Linux x86-64 | 1280 × 720 | 1361 | 977 | 1430 |
| Linux x86-64 | 1920 × 1080 | 1546 | 1119 | 2971 |

See the [display controls](LOGIC.md) for scaling and recovery. A full-resolution menu still uses the Classic field of view. Only the design desk expands its logical space.
