# Route solver

![Independent computer solution with a tube in Night Mail](solver.png)

In Deck Designer, choose **Solve**. Pick **Any Completion**, **Include Tube** or **Beat Best Time**. The last option needs a recording to beat. It seeks a strictly shorter crossing and may leave a tube behind. Choose a budget and press **Start Search**. You can stop with Esc. The desk shows elapsed milliseconds, attempted states, the leading objective and the greatest number of objectives reached.

Choose **Watch Computer** for a successful search. Space pauses, a full stop steps, arrows change playback speed, I shows controller inputs, R restarts and Esc returns. Save the bay to retain that route alongside your creator recording. Use **Export Computer Run** before searching again to keep a separate copy. An unsuccessful or cancelled search leaves the previous checked route alone. A computer run never awards a best time, player tube or creator completion.

## How it searches

[search.f90](../src/search.f90) keeps a binary heap of simulation snapshots, parent indices and controller segments. It starts at the real reset state. The search calls the same fixed-form `cycle` as the player, exploring left, neutral, right, jump and, when useful, a single rail exchange on the first tick. Most segments last eight ticks. Standing still to wait for a lift can take 24. A branch stops at death or a win. It never moves an object directly.

The priority rewards new objective combinations, proximity to a useful target, progress towards seating cores, stable landings and short elapsed time. It penalises repeatedly visiting the same coarse region. A more detailed fingerprint includes position and velocity bins, jump state, core motion, rail phase, relays, sockets, tube and shuttle time. The time-improvement mode gives elapsed ticks more weight and prunes at the previous recording length.

The editor yields after 256 heap removals or about 4 ms of work, checking elapsed time every eight removals. Memory is reserved up front and released on termination. Exhausting the node budget, time horizon or queue gives **No solution found within search limits**. The search horizon is 4,800 ticks. It can miss a precise input, a long wait or a branch lost to approximate deduplication. It does not search rewind actions. There is no optimality or impossibility certificate.

Parents reconstruct a string of legal inputs. [recordings.f90](../src/recordings.f90) resets the bay and replays the entire string before [proofs.f90](../src/proofs.f90) accepts it. The search module only imports the layout, its validator, installer and tick limit. The campaign pilot, embedded demonstrations and previous inputs are unavailable to its expansion routine.

| Budget | Stored nodes | Search buffer capacity, bytes | Tube completions in benchmark |
| --- | ---: | ---: | ---: |
| Quick | 20,000 | 3,324,288 | 16 |
| Standard | 120,000 | 18,897,152 | 17 |
| Extended | 420,000 | 64,042,880 | 17 |

The next revision of a puzzle gets a cheaper check first. After 32 idle ticks the editor retries previous human and machine tapes in slices of at most 360 inputs without drawing the playthrough. Each physical change supersedes the outstanding revision. Only a win in that revision can restore a proof. Reaching OUT early trims the remaining inputs. A failed tape stays available for inspection in the session. Clicking Solve is optional.

## Reproduce the measurements

Run `make benchmark` for the standard tube search. The optimised driver also accepts `./build/solver budget goal [case]`, with budgets 1–3 as above and goals 1 for an exit or 2 for an exit with the tube. For example, `./build/solver 1 2 10` restricts Quick to Bus Arbiter. The editor tests exercise the faster-than-recorded goal and cancellation separately.

One Apple Silicon macOS run of `/usr/bin/time -l ./build/solver 2 2` took **0.14 seconds** wall time with **18,350,080 bytes peak resident memory** for the process. Reserved arrays may include untouched pages. Individual times are integer milliseconds in the search loop, excluding rendering and independent replay. The benchmark runs slices back to back. Interactive searches yield between slices. Timings vary with hardware and load.

| Case | Bay | States examined | Peak stored | Search ms | Winning ticks | Tube |
| ---: | --- | ---: | ---: | ---: | ---: | --- |
| 1 | Cold Start | 151 | 144 | <1 | 214 | Yes |
| 2 | Return Address | 2,794 | 1,639 | <1 | 545 | Yes |
| 3 | Flip Flop | 1,819 | 741 | <1 | 301 | Yes |
| 4 | Core Memory | 2,120 | 1,216 | <1 | 564 | Yes |
| 5 | Carry Bit | 29,108 | 7,106 | 7 | 472 | Yes |
| 6 | Tape Transport | 5,404 | 2,690 | 1 | 617 | Yes |
| 7 | Shift Register | 10,813 | 3,301 | 4 | 513 | Yes |
| 8 | Interlock | 2,851 | 1,449 | <1 | 609 | Yes |
| 9 | Exclusive Or | 21,379 | 6,813 | 9 | 662 | Yes |
| 10 | Bus Arbiter | 153,745 | 38,161 | 42 | 1,262 | Yes |
| 11 | Buffer Overflow | 2,630 | 1,150 | <1 | 552 | Yes |
| 12 | Master Clock | 45,488 | 15,534 | 14 | 867 | Yes |
| 13 | Night Mail | 121 | 121 | <1 | 167 | Yes |
| 14 | Park and Ride | 517 | 381 | <1 | 288 | Yes |
| 15 | Ferry Service | 9,427 | 2,563 | 2 | 300 | Yes |
| 16 | Walk, 64 columns | 313 | 313 | <1 | 423 | Yes |
| 17 | Vault | 60,108 | 14,471 | 15 | Limit | — |
| 18 | Steps | 6,769 | 1,858 | 1 | 220 | Yes |
| 19 | Sealed Exit | 127,617 | 30,653 | 32 | Limit | — |

Examined counts simulated children before deduplication. The stored count measures retained nodes. Cases 17 and 19 have deliberately impassable walls. Both returned a limit at every budget. Quick also missed Bus Arbiter. Standard with **Any Completion** found 17 crossings and 8 tubes. This difference is why the desk asks which goal matters.
