# Working on PUNCHCARD '66

This is a source-available experiment in building a complete modern graphical game in Fortran. Keep the implementation recognisably Fortran.

* Write all game code in Fortran. This includes gameplay, simulation, physics, rendering, UI, procedural assets, audio synthesis, tools embedded in the game and any future editors. Keep shared simulation code in one place across platforms. Never move game behaviour to another language for convenience.
* Retain fixed columns, labelled loops, COMMON storage and historical idioms where practical. Use modern Fortran when it improves correctness, portability, functionality or maintenance. A genuine native compiler is required. There is no historical-standard conformance claim.
* Use external libraries for platform services through narrow Fortran bindings. Build scripts, CI, package metadata, installer definitions and packaging tests may use their native languages. Keep them separate from gameplay.
* Preserve the fixed tick rate, input semantics, register layout and deterministic playback. Check the snapshot size when changing state. Validate all routes with all tubes and check the return from solution playback. Never edit generated replay data by hand.
* Preserve saves across upgrades and architectures wherever possible. Validate legacy formats before importing, keep originals intact and use only synthetic profiles in tests. Portable mode must never touch a standard profile.
* Run `make test test-storage` in a clean build. Exercise package scripts for affected platforms. Record which checks actually ran. Keep personal details, test output, local paths, intermediates, binaries and release packages out of Git.
* Read [CONTRIBUTING.md](CONTRIBUTING.md) for submission terms. Retain third-party notices and the AI development disclosure. Write documentation in British English. Leave external publication and final release review to the maintainer.

The original project uses the PUNCHCARD '66 Non-Commercial Licence 1.0, including section 3A for monetised coverage. Preserve its scope, contribution terms and the rights of library users. The GNU licence texts under licences apply to third-party components.
