# Circuit scale and display measurements

## Choosing a budget

The editor starts with a small allocation. It grows the active parts and leads as needed. A large project warning appears above 16,384 components. This is a reminder to save and check **Stats**. It never alters the circuit. Actual speed depends on fan-out, device mix, drawing scale, history depth and the computer.

| Constraint | v1.2 behaviour |
| --- | --- |
| Geometry | Playable rooms have 32–64 columns and 14 working rows. A standalone engineering sheet can reach 4,096 × 4,096 cells. A coordinate costs no circuit memory until a device is placed. |
| File safety | Format 2 allows up to 32,000,000 bytes, 131,072 chips and 524,288 leads per sheet. Rooms use one device per cell, at most 896 devices and 4,096 leads. See [the format](FORMAT.md). |
| Local capacity | Default 65,536 devices and 262,144 leads. Set `PC66_LOGIC_K` before starting the program to a number from 1 to 128, in units of 1,024 devices. Wire capacity follows at four times this value. This limits total leads, independent of the number on any pin. |
| History | Up to 900 ticks or 15 seconds at 60 Hz. `PC66_REWIND_MB` controls circuit tape allocation in MiB, default 64, range 8–256. A sheet with large state fields may retain fewer ticks. The run reports this. Even the minimum covers a full puzzle tape. |
| Editing | Up to 128 undo transactions. A separate 96 MiB circuit-history policy prunes older transactions for large sheets. Live circuit state and analyser samples are independent of undo. |
| Search | A [separate node budget](SOLVER.md) applies only to puzzle search. Running a sheet never invokes a solver. |

Environment variables are machine-local. For example, in a POSIX shell run `PC66_LOGIC_K=128 PC66_REWIND_MB=128 ./build/punchcard66`. PowerShell users can set `$env:PC66_LOGIC_K = '128'` before launching the executable from that shell. A file cannot request a higher budget. If import fails, check the error and the budget before retrying. Keep an exported copy before experimenting with large sheets. The memory figures below are estimates for particular buffers. Leave headroom for the UI, undo, import validation, operating system and allocator. Very low system memory can still cause the OS to terminate an application.

## Large sheets

Measurements from one Apple Silicon run of the optimised GNU Fortran driver. Run `make build/scale`, then `PC66_LOGIC_K=128 ./build/scale`. The 42 rows below include the experimental tier. The complete process peaked at **388,841,472 bytes resident** on macOS, including test copies and serialisation buffers.

* Idle uses LOW sources. Oscillator feeds each inverter back to itself. Dense connects four-input XORs with four leads per device. Memory mixes clocks, counters and sixty-tick delays. Chain links inverters end to end. Fanout drives every buffer from one clock. Independent uses separate clock and rising-edge pairs.
* Each sample measures a real logical step including snapshot work, without drawing. Each workload rewinds 90 steps and reproduces the final words and tick number. The time columns report mean and worst observed ticks. Rates are throughput with no pacing.
* State estimates use 128 bytes per device plus 32 per lead for the active working set. Tape is the reserved packed words and 108,000 bytes of base registers. It excludes the separate 16 × 900 integer probe buffer. Editor time averages ten Classic drawing passes after warm-up. Save and load are in-memory text encoding and validated decoding, excluding disk latency. Serialisation is synchronous and can pause the UI briefly.
* On this machine the **65,536-device dense** sample averaged 0.599 ms per tick and 6.276 ms per Classic editor draw. The experimental **131,072-device dense** sample averaged 1.210 ms and 11.888 ms respectively. Both are within a 16.67 ms frame interval in this isolated test. This is no guarantee on another machine or an arbitrary wiring layout. Deep memory has a separate cost. At 65,536 mixed memory devices the default tape held 255 ticks, compared with 900 for the same number of simple gates.
* Evaluation remains a full, synchronous traversal of cached terminal nets. Oscillators, counters, delays and off-screen devices advance normally. The loop limits how much wall-clock debt it tries to recover. It can slow down without skipping a logical state. No timing measurement controls simulation decisions.

| Chips | Load | Leads | Samples | Ticks/s | Mean µs | Worst µs | State KiB | Tape KiB | Ticks held | Edit ms | Save ms | Load ms |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 384 | idle | 0 | 1200 | 372439.479 | 2.685 | 9.000 | 48 | 147 | 900 | 0.272 | 0.416 | 0.402 |
| 384 | oscillator | 384 | 1200 | 337837.838 | 2.960 | 8.000 | 60 | 147 | 900 | 0.281 | 0.709 | 0.233 |
| 384 | dense | 1536 | 1200 | 282352.941 | 3.542 | 13.000 | 96 | 147 | 900 | 0.323 | 1.680 | 0.611 |
| 384 | memory | 288 | 1200 | 264084.507 | 3.787 | 11.000 | 57 | 1462 | 900 | 0.277 | 0.718 | 0.225 |
| 384 | chain | 383 | 1200 | 334448.161 | 2.990 | 9.000 | 59 | 147 | 900 | 0.276 | 0.696 | 0.233 |
| 384 | fanout | 383 | 1200 | 324149.109 | 3.085 | 5.000 | 59 | 154 | 900 | 1.005 | 0.686 | 0.222 |
| 384 | independent | 192 | 1200 | 331217.223 | 3.019 | 17.000 | 54 | 555 | 900 | 0.280 | 0.550 | 0.207 |
| 1024 | idle | 0 | 1200 | 145684.108 | 6.864 | 21.000 | 128 | 217 | 900 | 0.302 | 1.154 | 0.366 |
| 1024 | oscillator | 1024 | 1200 | 125614.990 | 7.961 | 33.000 | 160 | 217 | 900 | 0.327 | 2.016 | 0.606 |
| 1024 | dense | 4096 | 1200 | 103824.191 | 9.632 | 52.000 | 256 | 217 | 900 | 0.422 | 4.486 | 1.293 |
| 1024 | memory | 768 | 1200 | 99058.940 | 10.095 | 18.000 | 152 | 3712 | 900 | 0.318 | 1.693 | 0.554 |
| 1024 | chain | 1023 | 1200 | 117739.403 | 8.493 | 48.000 | 159 | 217 | 900 | 0.306 | 1.902 | 0.579 |
| 1024 | fanout | 1023 | 1200 | 119260.584 | 8.385 | 11.000 | 159 | 225 | 900 | 2.224 | 1.803 | 0.572 |
| 1024 | independent | 512 | 1200 | 126675.815 | 7.894 | 101.000 | 144 | 1307 | 900 | 0.288 | 1.475 | 0.519 |
| 4096 | idle | 0 | 1200 | 35328.407 | 28.306 | 44.000 | 512 | 555 | 900 | 0.454 | 4.132 | 1.377 |
| 4096 | oscillator | 4096 | 1200 | 31460.556 | 31.786 | 56.000 | 640 | 555 | 900 | 0.549 | 7.596 | 2.288 |
| 4096 | dense | 16384 | 1200 | 26321.562 | 37.992 | 73.000 | 1024 | 555 | 900 | 1.174 | 18.600 | 5.654 |
| 4096 | memory | 3072 | 1200 | 25111.957 | 39.822 | 55.000 | 608 | 14512 | 900 | 0.504 | 6.601 | 2.133 |
| 4096 | chain | 4095 | 1200 | 31558.185 | 31.688 | 95.000 | 639 | 555 | 900 | 0.511 | 7.584 | 2.402 |
| 4096 | fanout | 4095 | 1200 | 30782.649 | 32.486 | 54.000 | 639 | 562 | 900 | 8.706 | 7.554 | 2.102 |
| 4096 | independent | 2048 | 1200 | 30959.752 | 32.300 | 50.000 | 576 | 4907 | 900 | 0.464 | 6.134 | 2.033 |
| 16384 | idle | 0 | 366 | 8901.644 | 112.339 | 141.000 | 2048 | 1905 | 900 | 0.932 | 16.844 | 5.660 |
| 16384 | oscillator | 16384 | 366 | 7997.028 | 125.046 | 138.000 | 2560 | 1905 | 900 | 1.587 | 30.482 | 9.803 |
| 16384 | dense | 65536 | 366 | 6622.517 | 151.000 | 230.000 | 4096 | 1905 | 900 | 2.318 | 73.803 | 23.635 |
| 16384 | memory | 12288 | 366 | 6426.803 | 155.598 | 201.000 | 2432 | 57712 | 900 | 1.579 | 27.894 | 9.320 |
| 16384 | chain | 16383 | 366 | 7973.509 | 125.415 | 203.000 | 2559 | 1905 | 900 | 1.572 | 31.279 | 10.229 |
| 16384 | fanout | 16383 | 366 | 7817.339 | 127.921 | 233.000 | 2559 | 1912 | 900 | 1.784 | 30.707 | 9.119 |
| 16384 | independent | 8192 | 366 | 8043.779 | 124.320 | 155.000 | 2304 | 19307 | 900 | 1.444 | 24.012 | 8.211 |
| 65536 | idle | 0 | 120 | 2187.825 | 457.075 | 651.000 | 8192 | 7305 | 900 | 2.906 | 68.691 | 24.812 |
| 65536 | oscillator | 65536 | 120 | 1968.988 | 507.875 | 798.000 | 10240 | 7305 | 900 | 4.173 | 128.830 | 42.258 |
| 65536 | dense | 262144 | 120 | 1668.428 | 599.367 | 640.000 | 16384 | 7305 | 900 | 6.276 | 301.922 | 101.686 |
| 65536 | memory | 49152 | 120 | 1568.176 | 637.683 | 726.000 | 9728 | 65387 | 255 | 3.974 | 109.890 | 38.423 |
| 65536 | chain | 65535 | 120 | 1965.892 | 508.675 | 798.000 | 10239 | 7305 | 900 | 4.097 | 123.375 | 40.851 |
| 65536 | fanout | 65535 | 120 | 1859.773 | 537.700 | 573.000 | 10239 | 7312 | 900 | 5.431 | 122.569 | 37.578 |
| 65536 | independent | 32768 | 120 | 1985.834 | 503.567 | 837.000 | 9216 | 65558 | 767 | 3.726 | 97.237 | 34.145 |
| 131072 | idle | 0 | 120 | 954.965 | 1047.158 | 10187.000 | 16384 | 14505 | 900 | 5.856 | 138.782 | 48.474 |
| 131072 | oscillator | 131072 | 120 | 980.128 | 1020.275 | 1410.000 | 20480 | 14505 | 900 | 7.399 | 288.325 | 88.484 |
| 131072 | dense | 524288 | 120 | 826.281 | 1210.242 | 1463.000 | 32768 | 14505 | 900 | 11.888 | 604.051 | 230.587 |
| 131072 | memory | 98304 | 120 | 792.849 | 1261.275 | 2662.000 | 19456 | 65130 | 127 | 7.445 | 228.649 | 81.692 |
| 131072 | chain | 131071 | 120 | 983.679 | 1016.592 | 1846.000 | 20479 | 14505 | 900 | 7.144 | 257.352 | 86.348 |
| 131072 | fanout | 131071 | 120 | 973.110 | 1027.633 | 1099.000 | 20479 | 14512 | 900 | 9.268 | 241.958 | 79.066 |
| 131072 | independent | 65536 | 120 | 987.549 | 1012.608 | 1450.000 | 18432 | 65472 | 383 | 6.647 | 195.213 | 70.379 |

## Display presets

The packaged executable's `--logic-smoke` test measures twelve CPU draws and any software expansion per scene after one warm-up draw. Each entry gives the mean in **microseconds**. Tests use the title panel, Cold Start and a live Binary Count scope at 100% editor UI. They exclude GPU upload, presentation, input latency and monitor synchronisation. Hardware, VM scheduling and cache effects can dominate these short samples. Windows uses the SDL dummy driver. The Debian containers use Xvfb, with x86-64 emulated. macOS uses Apple Silicon.

| Target | Upload | Menu µs | Game µs | Workbench µs |
| --- | --- | ---: | ---: | ---: |
| macOS ARM64 | 512 × 288 | 1293 | 674 | 262 |
| macOS ARM64 | 768 × 432 | 1204 | 762 | 569 |
| macOS ARM64 | 1024 × 576 | 1282 | 823 | 989 |
| macOS ARM64 | 1280 × 720 | 1295 | 890 | 1509 |
| macOS ARM64 | 1920 × 1080 | 1486 | 1043 | 3181 |
| Windows x86-64 | 512 × 288 | 4987 | 1925 | 554 |
| Windows x86-64 | 768 × 432 | 2119 | 1363 | 800 |
| Windows x86-64 | 1024 × 576 | 2248 | 1502 | 1369 |
| Windows x86-64 | 1280 × 720 | 2307 | 1557 | 1962 |
| Windows x86-64 | 1920 × 1080 | 2790 | 2009 | 4077 |
| Linux ARM64 | 512 × 288 | 1117 | 681 | 267 |
| Linux ARM64 | 768 × 432 | 1215 | 801 | 541 |
| Linux ARM64 | 1024 × 576 | 1231 | 837 | 968 |
| Linux ARM64 | 1280 × 720 | 1290 | 886 | 1417 |
| Linux ARM64 | 1920 × 1080 | 1439 | 1030 | 2869 |
| Linux x86-64 | 512 × 288 | 1876 | 979 | 335 |
| Linux x86-64 | 768 × 432 | 1442 | 891 | 584 |
| Linux x86-64 | 1024 × 576 | 1314 | 940 | 1004 |
| Linux x86-64 | 1280 × 720 | 1372 | 922 | 1442 |
| Linux x86-64 | 1920 × 1080 | 1485 | 1074 | 3005 |

See the [display controls](LOGIC.md) for scaling and recovery. A full-resolution menu still uses the Classic field of view. Only the design desk expands its logical space.
