# Contributing to PUNCHCARD '66

A good bug report names the bay, operating system, CPU architecture, version and the shortest sequence of inputs that shows the problem. A screenshot of the game window helps. Please crop personal information and omit your profile, save files and machine paths.

## Keep the experiment intact

All game implementation stays in Fortran, including physics, rendering, procedural graphics, audio synthesis, menus, simulations and any future editors. Keep historical forms where practical. Modern Fortran is welcome when it improves portability, reliability, functionality or readability. Avoid changing languages simply to make a feature easier.

SDL and other libraries can provide platform services through direct Fortran bindings. Build and packaging scripts, CI, metadata, installer definitions and installer tests can use platform-specific tooling. Keep the game itself shared across macOS, Linux and Windows.

## Before opening a pull request

1. Start from `main`. Keep the change focused and include a regression case for a fix.
2. Keep the 60 Hz simulation deterministic. A room change must preserve a valid controller route, including the optional tube. Edit `tests/routes.txt` and let the build generate the playback data.
3. Preserve existing saves where possible. Supply migration and recovery tests for any format change. Never use a real player profile for automated tests.
4. Run `make test test-storage`, then `make smoke` on a graphical desktop. See [Testing](docs/TESTING.md) for package checks. Identify the platforms you actually tested and disclose substantial use of code generation.
5. Keep generated executables and archives out of the change. Check `git diff --check` and inspect any media for personal details. Use British English in documentation.

## Contribution terms

Read [the licence](LICENSE) before contributing. Submit only material you have authority to share under its terms. Identify third-party sources, compatible licences and any required credit. State that you agree to the contribution terms in your pull request. Please flag any uncertainty about provenance before submitting generated material.

Under section 4 of the PUNCHCARD '66 Non-Commercial Licence 1.0 you retain your rights and grant the same terms for accepted project contributions, including section 3A for recordings and coverage. You grant no extra commercial rights to the maintainer. Any broader licence for a contribution would need separate permission from its rights holder.
