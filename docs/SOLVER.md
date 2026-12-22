# Route solver

![Independent computer solution with a tube in Night Mail](solver.png)

In Deck Designer, choose **Solve**. Pick **Any Completion**, **Include Tube** or **Beat Best Time**. The last option needs a recording to beat. It seeks a strictly shorter crossing and may leave a tube behind. Choose a budget and press **Start Search**. You can stop with Esc. The desk shows elapsed milliseconds, attempted states, the leading objective and the greatest number of objectives reached.

Choose **Watch Computer** for a successful search. Space pauses, a full stop steps, arrows change playback speed, I shows controller inputs, a tap of R restarts the recording and Esc returns. Save the bay to retain that route alongside your creator recording. Use **Export Computer Run** before searching again to keep a separate copy. An unsuccessful or cancelled search leaves the previous checked route alone. A computer run never awards a best time, player tube or creator completion.

## Paper machinery

The search does not model a human choosing, punching and transferring paper. A paper design directs you to playtest. You can still complete and verify it yourself or share it unverified. Ordinary searches use the corrected moving platform collision code. Watching an archived solution preserves its earlier contact timing.

## How it searches

[search.f90](../src/search.f90) keeps a binary heap of simulation snapshots, parent indices and controller segments. It starts at the real reset state. The search calls the same fixed-form `cycle` as the player, exploring left, neutral, right, jump and, when useful, one E pulse on the first tick for rails or nearby switches. Most segments last eight ticks. Standing still to wait for a lift can take 24. A branch stops at death or a win. It never moves an object directly.

The priority rewards new objective combinations, proximity to a useful target, progress towards seating cores, stable landings and short elapsed time. It penalises repeatedly visiting the same coarse region. A more detailed fingerprint includes position and velocity bins, jump state, core motion, rail phase, relays, sockets, tube and shuttle time. The time-improvement mode gives elapsed ticks more weight and prunes at the previous recording length.

The editor yields after 256 heap removals or about 4 ms of work, checking elapsed time every eight removals. Memory is reserved up front and released on termination. Exhausting the node budget, time horizon or queue gives **No solution found within search limits**. The search horizon is 4,800 ticks. It can miss a precise input, a long wait or a branch lost to approximate deduplication. It does not search rewind actions. There is no optimality or impossibility certificate.

Parents reconstruct a string of legal inputs. [recordings.f90](../src/recordings.f90) resets the bay and replays the entire string before [proofs.f90](../src/proofs.f90) accepts it. The search module receives the layout, validator, installer, tick limit and circuit state through Fortran modules. The campaign pilot, embedded demonstrations and previous inputs are unavailable to its expansion routine.

| Budget | Stored nodes | Search buffer capacity, bytes | Tube completions in benchmark |
| --- | ---: | ---: | ---: |
| Quick | 20,000 | 3,586,432 | 16 |
| Standard | 120,000 | 19,945,728 | 17 |
| Extended | 420,000 | 68,237,184 | 17 |

The next revision of a puzzle gets a cheaper check first. After 32 idle ticks the editor retries previous human and machine tapes in slices of at most 360 inputs without drawing the playthrough. Each physical change supersedes the outstanding revision. Only a win in that revision can restore a proof. Reaching OUT early trims the remaining inputs. A failed tape stays available for inspection in the session. Clicking Solve is optional.

## Searching an expanded bay

The search keeps the three additional fall registers for a wide node, includes vertical position in the address key and uses wide intermediate distance arithmetic. The existing node settings are capped by an additional estimate of 80,000,000 bytes for node storage, including per-node circuit words. The solver declines racks above 8,192 devices. This is a **search limit**. Manual play, saving and sharing remain available. A failed branch stops at a death. The search does not plan deliberate deaths or rewinds through flags. Every returned tape still has to succeed under the ordinary replay rules. The world tests independently search for the tube and exit at both signed extremes and near zero.

## Reproduce the measurements

Run `make benchmark` for the standard tube search. The optimised driver also accepts `./build/solver budget goal [case]`, with budgets 1–3 as above and goals 1 for an exit or 2 for an exit with the tube. For example, `./build/solver 1 2 10` restricts Quick to Bus Arbiter. The editor tests exercise the faster-than-recorded goal and cancellation separately.

One Apple Silicon macOS run of `/usr/bin/time -l ./build/solver 2 2` took **0.15 seconds** wall time with **20,381,696 bytes peak resident memory** for the process. Reserved arrays may include untouched pages. Individual times are integer milliseconds in the search loop, excluding rendering and independent replay. The benchmark runs slices back to back. Interactive searches yield between slices. Timings vary with hardware and load.

| Case | Bay | States examined | Peak stored | Search ms | Winning ticks | Tube |
| ---: | --- | ---: | ---: | ---: | ---: | --- |
| 1 | Cold Start | 151 | 144 | <1 | 214 | Yes |
| 2 | Return Address | 2,794 | 1,639 | <1 | 545 | Yes |
| 3 | Flip Flop | 1,819 | 741 | <1 | 301 | Yes |
| 4 | Core Memory | 2,120 | 1,216 | <1 | 564 | Yes |
| 5 | Carry Bit | 29,108 | 7,106 | 7 | 472 | Yes |
| 6 | Tape Transport | 5,404 | 2,690 | 1 | 617 | Yes |
| 7 | Shift Register | 10,813 | 3,301 | 3 | 513 | Yes |
| 8 | Interlock | 2,851 | 1,449 | <1 | 609 | Yes |
| 9 | Exclusive Or | 21,379 | 6,813 | 8 | 662 | Yes |
| 10 | Bus Arbiter | 153,745 | 38,161 | 47 | 1262 | Yes |
| 11 | Buffer Overflow | 2,630 | 1,150 | <1 | 552 | Yes |
| 12 | Master Clock | 45,488 | 15,534 | 15 | 867 | Yes |
| 13 | Night Mail | 121 | 121 | <1 | 167 | Yes |
| 14 | Park and Ride | 517 | 381 | <1 | 288 | Yes |
| 15 | Ferry Service | 9,427 | 2,563 | 2 | 300 | Yes |
| 16 | Walk, 64 columns | 313 | 313 | <1 | 423 | Yes |
| 17 | Vault | 60,108 | 14,471 | 16 | Limit | — |
| 18 | Steps | 6,769 | 1,858 | 1 | 220 | Yes |
| 19 | Sealed Exit | 127,617 | 30,653 | 34 | Limit | — |

Examined counts simulated children before deduplication. The stored count measures retained nodes. Cases 17 and 19 have deliberately impassable walls. Both returned a limit at every budget. Quick also missed Bus Arbiter. Standard with **Any Completion** found 17 crossings and 8 tubes. This difference is why the desk asks which goal matters.


## Wired searches

Each search node carries the actual circuit words. The hash incorporates them, and a matching key requires a full device-state comparison before deduplication. Two positions with different counter bits or clock phases remain distinct. The coarse movement bins still make this a heuristic search. On wired boards the node count is capped at the smaller of the chosen limit and 80,000,000 divided by (172 + 8 × devices), rounded down. Hash tables, visits and other overhead are additional. Workbench has no solver objective.

A separate Standard run in the macOS checked build asked for every tube. Each successful route was replayed independently. The demo column gives the **authored** recording length, excluded from search inputs. Times are examples from one run. All eight demonstration routes finish with a tube and no deaths.

| Bay | Demo ticks | Tube search | Examined | Retained | Buffer bytes | ms |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| Patch Tuesday | 214 | Solved | 2,377 | 899 | 32,425,728 | 9 |
| Negative Space | 214 | Solved | 27,061 | 6,175 | 24,745,728 | 53 |
| Two Man Rule | 242 | Solved | 1,981 | 887 | 30,505,728 | 7 |
| Either Bank | 219 | Solved | 2,455 | 819 | 30,505,728 | 8 |
| Split Decision | 214 | Solved | 2,371 | 925 | 36,265,728 | 11 |
| Hold the Line | 214 | Solved | 1,898 | 728 | 31,465,728 | 7 |
| Clock Skew | 230 | Solved | 2,329 | 823 | 31,465,728 | 8 |
| Night Dispatch | 445 | Limit | 487,826 | 120,000 | 34,345,728 | 2,292 |

Night Dispatch reached the stored-node limit. The checked 445-tick demonstration makes the distinction easy to see. A limited result says what the search managed, leaving play, editing and export available.
