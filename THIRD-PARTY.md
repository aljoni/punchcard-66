# Third-party software in PUNCHCARD '66

Third-party material keeps its own terms. The game synthesises its audio and draws its own glyphs, sprites and backgrounds. Setup and native title bars use system fonts.

## Musical material

Johann Pachelbel, **Canon per 3 Violini e Basso**, edition maintained by Michael Fischer v. Mollard for [The Mutopia Project, Mutopia-2015/09/02-2047](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2047), is available under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Supplied as-is, without warranty. The five MIDI files in `music/canon` are unmodified. The card transcription in `src/canon.inc` and the corresponding musical arrangement are also provided under CC BY 4.0. The game licence's non-commercial restriction does not apply to this material. You may reuse it commercially with appropriate credit, a link to the licence and a statement of changes. Retain this attribution when sharing the music separately.

The adaptation maps all four parts to electrical instruments, quantises timing to sixteen columns per crotchet, changes 55 BPM to 56.25 and encodes dynamics in eight steps. Each part occupies 45 cards. The game plays the hole patterns through its own machinery. No endorsement is implied.

Erik Satie, [Gymnopédie No. 1](https://imslp.org/wiki/3_Gymnop%C3%A9dies_(Satie,_Erik)), 1888. New shortened interpretation of the public-domain composition, with electronic voicing and a new ending. No third-party transcription, MIDI or performance of this piece is included.

## Name acknowledgement

Softmiga is an original software synthesiser developed for PUNCHCARD '66.

Its name is a playful homage to the era of vintage home computer music.

Amiga is a trademark of its respective owner. PUNCHCARD '66 is an independent project and is not affiliated with, sponsored by or endorsed by Amiga Corporation.

## Software

| Component | Distribution and terms |
| --- | --- |
| [SDL3](https://github.com/libsdl-org/SDL) | Shared on every platform. The zlib licence requires accurate attribution of origin and marking of altered source. Retain the notice. |
| [GNU Fortran and libgcc](https://gcc.gnu.org/) | Shared GNU runtimes on Linux and macOS. The Windows build links libgfortran statically and also ships libgcc for transitive imports. GPLv3 with the GCC Runtime Library Exception 3.1 for covered files. Keep the licence and exception. |
| libquadmath | GNU LGPL 2.1 or later. Shared on targets where the compiler requires it. The Mac bundle adjusts loader paths and applies an ad hoc signature. The Linux recipe strips debugging symbols. |
| [GNU libiconv](https://www.gnu.org/software/libiconv/) | Windows SDL dependency, dynamically linked under LGPL 2.1 or later. |
| [MinGW-w64](https://www.mingw-w64.org/) and winpthreads | Windows CRT objects and threading DLL. Component terms include ZPL 2.1, public domain, MIT and BSD-style notices. Retain all the supplied notices. |
| [NSIS](https://nsis.sourceforge.io/) | Windows installer and uninstaller. NSIS and the selected zlib compressor use permissive zlib/libpng terms. The full NSIS notice also describes other compressors. |
| Build and capture tools | GNU Make, Homebrew, Docker, MSYS2, FFmpeg, Xvfb, Openbox and the CI actions are tools. Their executables are not part of the game download. |

The repository includes the GCC runtime GPL text and component texts in the licences directory. The Windows package keeps upstream notices in Licenses, Linux in licenses and macOS in Contents/Resources/Licenses. Linux includes the Debian GCC copyright file. Keep the game licence, credit and applicable notices with copies. Users may replace the shared libraries with compatible modified versions and debug those changes. Re-sign a locally modified Mac bundle ad hoc before running it.

## Obtaining and redistributing source

Use the source archive for the same version of PUNCHCARD '66. The release also supplies PUNCHCARD-66-runtime-sources.tar with the dependency sources, vendor patches and build recipes. Download both alongside the executable packages. For redistribution, keep the complete matching source available with equivalent access and preserve the corresponding licences. A link to a rolling package mirror alone may stop matching the build.

The Debian source set contains the GCC source descriptor and both archives it references. The Windows MSYS2 source packages include their PKGBUILDs. For the Apple Silicon build, use the upstream GCC archive within the MSYS2 GCC source package with the separate Homebrew Darwin patch and formula, without applying the Windows patches. Linux uses the upstream SDL release archive. For macOS use the SDL archive matching macos.txt, taken from the MSYS2 source package if necessary. See the source inventory in the companion tar for the origins and digests.
