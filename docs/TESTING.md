# Verification

## What the tests prove

`make test` passed on Windows 11 x86-64, macOS ARM64, Debian 12 ARM64 and Debian 12 x86-64. Each run executed 22,149 checks, including 7,916 controller ticks across twelve complete solutions. All twelve routes ended with the card, the bonus vacuum tube, every required core parked, every relay lit, and no deaths. These are reproducible automated completions.

The route generator in `tests/pilot.f90` starts each room at its regular spawn. It chooses ordinary left, right, jump and exchange inputs and calls the production simulation. A command that takes too long, a death, a missing tube or an unpowered exit fails the build. It never writes the robot's position or grants the solution items.

The resulting `build/demo.inc` stores runs of button states. The low bits encode direction plus one, jump and exchange. The remaining bits encode duration in ticks. The tests first play these records through H, check that observing them earns nothing, then check restoration of all thirty registers, the clock and the history pointer. A second pass feeds the recorded buttons into the ordinary player input handler and checks the score, transition and completion screen.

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
* Sampling the entire music loop, each effect, the mute ramp and the peak amplitude. The observed peak in the fixed test mix was 14,254 out of 32,767.
* Runtime bounds checks, integer overflow traps and floating-point exception traps during verification.

## User data regression suite

`make test-storage` passed 58 storage assertions on Windows, 45 on macOS and 59 on each Linux architecture. Each target also passed a separate read-only test with the last known-good campaign intact. The counts vary with platform-specific candidate locations and XDG checks. The test launcher runs a separate copy from an unrelated working directory and uses a fresh directory with spaces and non-ASCII characters. It uses synthetic saves. On Windows it queries the native Saved Games API without reading or writing personal saves. Test inputs simulate a redirected location.

Coverage includes absent or invalid roots, relative and absolute XDG values, first launch, all legacy candidates, migration replay, valid destination precedence, conflicts, corruption, overflow, missing fields, invalid progression, reset protection, interrupted temporary files, an inaccessible destination, flag activation and removal, and standard versus portable isolation. The Windows and Mac controller runs produced byte-identical campaign records. Linux runs the permissions test without root privileges.

## Automated packaging checks

* **Windows 11 x86-64.** The test harness launches the ZIP extraction with a system-only search path, observes loaded modules and checks the installer version. A second registration protects an existing installation. The suite upgrades a 0.9.0 fixture, refuses a downgrade, repairs the installation, switches the optional shortcut on and off, and uninstalls. Synthetic saves, preferences and unrelated files survive. The game uses dummy SDL devices for these tests. A separate local check opens the rebuilt Choose Shortcuts page, counts the two items and checks the native horizontal scrollbar state at the test desktop's scaling.
* **macOS ARM64.** The packaging script verifies the ad hoc signature, checks the CPU and dynamic library paths, runs the extracted application and checks portable data outside the signed bundle. A synchronised folder may introduce Finder metadata that interferes with signature checks.
* **Debian 12 ARM64 and x86-64.** Docker uses a virtual X11 display, software presentation and dummy audio. The tests compare the extracted payloads, check runtime resolution, run the portable copy, install the Debian package in the container and exercise its command. The local x86-64 check uses emulation. These tests do not measure hardware performance or verify Wayland or physical audio.

## Manual checks reported by Alex

On Windows 11 x86-64 Alex personally played the game, used the graphical installer, launched the installed game and checked its registration in Windows Installed Apps. Alex successfully uninstalled and reinstalled it and confirmed that campaign progress survived. The [Windows capture](windows.png) comes from that playtest. The test preceded the shorter component label and final licence packaging. The new label received a separate automated check.

During development a visible Mac session also exercised the title screen, keyboard movement, jumping, solution playback, restart and pause. The native Linux capture uses an automated run under Openbox.

## Reproducing the checks

Run `make test test-storage`, then follow [the packaging guide](RELEASING.md). Fixtures are synthesised from the checked-in test sources and route descriptions. No personal save is needed. A successful local run or workflow lint does not establish a successful hosted CI run.
