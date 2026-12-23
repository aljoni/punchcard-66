# Building and reviewing a release

Use a fresh source checkout per platform. Versioned release files are generated, never committed. Use `make clean` when changing compilers. The process is repeatable, but timestamps, compiler versions and signatures can change binary hashes.

## Platform packages

| Environment | Command | Results under `dist/` |
| --- | --- | --- |
| Apple Silicon, Apple command line tools, Homebrew GCC and SDL3 | `bash packaging/macos.sh` | Ad hoc signed ARM64 application ZIP |
| [Windows UCRT64 and NSIS](WINDOWS.md) | `bash packaging/windows/release.sh --with-tests` followed by the PowerShell verification script | GUI ZIP, per-user Setup and local Windows checksums |
| Docker with native or emulated Linux support | `make linux-amd64` or `make linux-arm64` | Debian package and portable tarball for each target |

The Mac script accepts `FC` and `SDL_PREFIX` environment variables. Keep the working folder outside synchronised storage. The packaging script changes the copied library paths and replaces invalidated signatures, then checks the extracted app and portable profile. No paid signing identity is involved.

The Debian 12 container builds the pinned SDL archive with development packages from Debian. The game is compiled and tested offline with a read-only source mount. The script checks local dynamic linkage, compares the extracted package and tarball, installs the package in the disposable container and tests both editions using Xvfb.

## Upgrade rehearsal

For the Mixing Desk, supply `PC66_V170_ZIP` alongside the earlier Windows archives. For each platform check the v1.7.0 room selection and saved machine through upgrade and removal. Run `make test-mixing` as part of the normal suite, compare the mixed board and event traces and check the imported board in a fresh profile. See the [cross-platform procedure](TESTING.md).

Use a disposable checkout. For the Windows v1.5.0 transition also provide `PC66_V150_ZIP`. Test the Mac app replacement and Linux package upgrades in isolated profiles with v1.5 exported decks and paper. Preserve `operator.cfg` on reinstallation. Exercise `make test-operator test-social-preview` before distribution. Supply `PC66_V140_ZIP` for the previous Mac or Windows ZIP, or mount both previous Debian packages read-only at `/v140`. Use `./build/paper --send programmes.p66deck stack.p66paper` and `./build/paper --receive programmes.p66deck stack.p66paper` on different builds. Compare the two exports and `build/transfer-test.p66bay` byte for byte. [Landing trace](LANDINGS.md). For the Extended Address Space upgrade supply `PC66_V130_ZIP` on macOS or Windows, or mount the v1.3.0 Debian packages read-only at `/v130`. Keep the previous archives available too. Inspect the Display Lab smoke test and the retained v1.3.0 display and deck fixtures. For Logic Works upgrades also supply `PC66_V120_ZIP` with the v1.2.0 application ZIP for the platform, or mount both previous v1.2.0 Debian packages at `/v120` read-only. Run `./build/world --receive other-platform.p66deck` against another build’s `build/facilities.p66deck` and compare the two exports byte for byte. Supply `PC66_V110_ZIP` for the published v1.1.0 macOS application ZIP or Windows portable ZIP. For Linux mount the released v1.1.0 Debian packages read-only at `/v110`. The scripts validate the digests, open synthetic v1.1 records and compare the originals after removal. For macOS and Windows, set `PC66_V100_ZIP` to the matching published v1.0.0 application or portable ZIP before running the package command above. On Windows use a UCRT64 path, then run the PowerShell verifier. To test Debian upgrades add a read-only mount at `/previous` containing the original Debian packages when invoking the existing build container. Each script checks the old package digest first. Never run the container install script on a host system.

The three package scripts run the full input suite plus a dedicated controller-only session (`make test-pad-only`) and the headless cover tests (`make test-social-preview`). The shared CI and draft builds follow the same scripts. Look for both operator totals and the PNG verification message in each platform log.

Normal builds run the editor tests and the scaled pointer test without old downloads. The additional upgrade exercise uses synthetic data and a disposable copy of the old executable. Preserve the installed game's profile when updating real systems. Test a copied profile or use portable mode.

## Version and sources

1. Update `VERSION`, the Mac plist, Windows resource and Setup versions, Windows play notes, README, Windows guide and release notes together. The first line of RELEASE-NOTES.md supplies the draft title. Use a level-one heading with the game name, version, an em dash and the update name. Run `bash packaging/check.sh v1.8.0` with the intended tag. The game reports its compiled version through `--version`. Debian adds packaging revision `-1`.
2. Inspect the runtime inventory for each build. The release assembler checks the exact reviewed compiler and library sources against the packaged versions. If a rolling toolchain changes, review its licence, shared-library imports, source availability and patches. Update the checks and `packaging/runtime.sha256` together. A mismatch stops assembly.
3. Gather the seven files listed in `packaging/assets.txt` into `dist/`. From a clean index, run `bash packaging/assemble.sh v1.8.0`. The script archives the Git index, collects the matching vendor sources, verifies hashes and prepares `build/release/`. Supply `PC66_SOURCE_CACHE` for a local directory of the reviewed archives. Cache hits receive the same hash checks. Start with an absent `build/release/` to avoid stale packages.
4. Review the source tarball, runtime sources, notices and executable archives for private information. Run `shasum -a 256 -c SHA256SUMS` from the prepared release. Include the corresponding sources alongside the binaries. See [Third-party terms](../THIRD-PARTY.md).

## Hosted checks and drafts

[CI](../.github/workflows/ci.yml) runs on pull requests into main, pushes to main and manual dispatch. A manual run also retains the seven packages for two days. Ordinary branch pushes have no independent trigger. Superseded checks are cancelled per branch or pull request.

[Build and verify](../.github/workflows/build.yml) shares the same four native runner targets between CI and release builds. Labels follow [GitHub's standard hosted runner list](https://docs.github.com/en/actions/reference/runners/github-hosted-runners). All external actions use immutable upstream commits. Check the upstream version and action inputs when updating one.

[Draft release](../.github/workflows/release.yml) accepts stable three-part version tags. The metadata check must pass before the build matrix. Assembly runs with read-only repository permissions. Only the final job has write access. It verifies the transferred packages and asks the GitHub CLI to create a draft against the existing tag. It checks the draft flag, title and notes, downloads all ten assets again and compares their bytes to the assembled files, GitHub digests, sizes and manifest. The one-day `draft-readback` artefact contains those downloads and a receipt with the draft and asset identifiers. Compare them to `verified-release` and the four platform artefacts before publication. It does not run game code. No publishing job, external signing service, self-hosted runner or extra secret is needed.

The maintainer reviews successful hosted jobs, the tag commit, release notes, all seven platform files, two source archives and SHA-256 checksums. Test downloads on clean machines, including the Windows wizard and Mac Gatekeeper experience. If anything fails, leave the draft unpublished. Check for a partial draft before rerunning a failed upload. Publication is always a separate human decision.

## Music Hall verification

Keep the five attributed MIDI source files in the source archive only. Retain the CC BY 4.0 information in THIRD-PARTY.md in every distribution. The physical card columns are compiled into the engine. Do not add capture files to builds. Run `make test-music test-canon` and the extracted game's `--music-smoke` on each platform. Compare exported machines and the complete event trace. Treat floating-point captures as diagnostic data. For the additional Windows upgrade, supply the v1.6.0 portable ZIP as `PC66_V160_ZIP`. Keep this test instance isolated from the real installation. The Windows module check polls the live process because the Music Hall route finishes in about 1.7 seconds. A missing local DLL, a development DLL or an incomplete smoke test must fail verification.
