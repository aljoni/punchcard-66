# Third-party software in PUNCHCARD '66

The following components keep their own terms. The game generates its own glyphs, sprites, backgrounds, score and effects. System fonts in Setup and native title bars come from the OS. No external font, music, sample or sprite collection is bundled.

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
