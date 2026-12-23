# Windows x86-64 • v1.8.0

## Install or extract

Run **PUNCHCARD-66-Setup-x86_64.exe** to install for the current account. Setup suggests `%LOCALAPPDATA%\Programs\Punchcard66`, creates a Start menu shortcut and offers a desktop shortcut. Browse can choose a different empty, writable folder. For updates, close the game and keep the existing location. Reinstalling repairs the packaged files. To move the installation, uninstall and then choose another folder.

Alternatively, extract **PUNCHCARD-66-Windows-x86_64.zip** and double-click `Punchcard66\punchcard66.exe`. Keep the DLLs and Licenses folder beside it. Both editions use the Windows Saved Games known folder by default. See [user data](USER-DATA.md) for the optional zero-byte flag, backups and migration.

The game and installer are **unsigned**. Windows may show an unknown publisher or SmartScreen warning. No code-signing certificate is included. Check the file against the supplied checksum before deciding to run it. In PowerShell, `Get-FileHash .\PUNCHCARD-66-Setup-x86_64.exe -Algorithm SHA256` prints the installer digest. The ZIP has a separate digest in `dist/PUNCHCARD-66-Windows-SHA256SUMS.txt`.

## Build on Windows

The development build was compiled locally on Windows 11 x64 with MSYS2 UCRT64, GNU Fortran 16.2.0, SDL3 3.4.22 and NSIS 3.13. The Win32 resources provide the icon and version. The executable uses the Windows GUI subsystem and needs no accompanying console. NSIS uses its conventional 32-bit Unicode bootstrap to install the 64-bit payload. It requests the current user's privileges and uses the 64-bit view of HKCU.

Install the toolchain from a Windows command prompt.

```bat
winget install -e --id MSYS2.MSYS2 --source winget
winget install -e --id NSIS.NSIS --source winget
```

Open **MSYS2 UCRT64**, let first-run initialisation finish and update with `pacman -Syu`. Reopen UCRT64 if requested. In a fresh source tree run the following.

```sh
pacman -S --needed make zip unzip mingw-w64-ucrt-x86_64-gcc-fortran mingw-w64-ucrt-x86_64-sdl3
make windows
```

If NSIS is installed elsewhere, set `NSIS_DIR` to its MSYS-style directory. To build only the executable and test it inside UCRT64, run `make test test-storage all`. Use a separate build folder per platform by starting from a fresh extraction or running `make clean` when changing target.

`packaging/windows/release.sh` walks imported DLLs recursively using objdump. It includes SDL3, libquadmath, libwinpthread, libiconv and libgcc_s_seh. The GNU Fortran runtime is statically linked. Windows supplies the OS libraries and UCRT API sets. Third-party notices and package versions accompany the binaries. [Import report](windows/imports.txt)

The NSIS source is [installer.nsi](../packaging/windows/installer.nsi). The Fortran artwork tool draws the wizard bitmaps and icon using the title screen's own cabinet, tape reels, type and robot. These are the generated assets.

![Welcome artwork](windows/welcome.png) ![Header artwork](windows/header.png)

## Maintenance and tests

The installer accepts `/S` for silent mode. Add `/DESKTOP=1` to create a desktop shortcut or `/DESKTOP=0` to omit it. Without that option, upgrades retain the previous choice. Windows Installed Apps invokes the registered uninstaller. Its silent command is `"%LOCALAPPDATA%\Programs\Punchcard66\Uninstall.exe" /S` for the default location. The uninstall manifest lists individual files. Directory removal is nonrecursive. Personal saves, the portable flag, portable data and unrelated files are outside the manifest.

To reproduce the automated installer tests on a disposable Windows test profile, run `bash packaging/windows/release.sh --with-tests` in UCRT64. In Command Prompt from the same directory run the following.

```bat
powershell.exe -NoProfile -NonInteractive -Command "Invoke-Command -ScriptBlock ([scriptblock]::Create((Get-Content -Raw -LiteralPath packaging\windows\verify.ps1)))"
```

Look for **PASS all Windows release checks**. The test installers use a distinct PC66 Verification registration, separate shortcuts and a worktree test location. The lower version is a generated 0.9.0 fixture. With `PC66_V100_ZIP` set, Setup also installs the hash-checked v1.0.0 portable payload under the test identity before upgrading. The test checks a saved bay with a verified run after reinstallation and after removal. The test extracts the real ZIP into a fresh folder and checks the GUI executable with a system-only PATH, an empty working directory, SDL dummy drivers and loaded-module inspection. It verifies a version upgrade, downgrade refusal, reinstall, both shortcut options, silent uninstall, untouched synthetic portable saves and unrelated files. The release installer is built without this test registration.

## Verification and licensing

Setup labels the required component **Game (required)**. Its description explains that the Start menu shortcut is included. The desktop shortcut is optional. The uninstaller removes only application-owned files. The [verification record](TESTING.md) distinguishes automated results from Alex's interactive checks.

Both Windows editions include LICENSE, NOTICE and THIRD-PARTY.md. The original game uses the PUNCHCARD '66 Non-Commercial Licence 1.0. The runtime licences remain separate.

## Phosphor verification

For the v1.5.0 upgrade check, also supply `PC66_V140_ZIP` pointing to the verified v1.4.0 Windows ZIP. The test instance retains a synthetic monitor profile along with campaigns and creations.

Use `PC66_V130_ZIP` with the released v1.3.0 portable ZIP alongside the earlier versions before building with `--with-tests`. Run the isolated verifier to test the new Lab and check that the old display configuration and extended deck including recordings survive Setup, reinstall and removal. The default is Classic. Press F3 to experiment or F12 to reset the four local profiles.

## Logic Works verification

Set `PC66_V120_ZIP` to the released v1.2.0 portable ZIP to exercise a Logic Works upgrade in the same isolated setup. The verification installs that payload, opens a synthetic portable profile and compares its circuit and deck fixtures after reinstall and uninstall.

For a v1.1.0 upgrade, set `PC66_V110_ZIP` to the verified Windows portable ZIP before building with `--with-tests`. The isolated installer harness checks a saved bay, campaign, recording and grid setting after removal. It also runs `--logic-smoke` with a clean PATH. Use F2 to test borderless and fullscreen on an interactive desktop. The dummy display cannot test the monitor or exclusive mode.

For v1.6.0 you can supply `PC66_V150_ZIP` as well. The packaging script
checks its SHA-256 before building an isolated test installer. The virtual
gamepad route runs in `make test`. See the [controller guide](CONTROLLER.md)
for the physical checks. The game uses the existing SDL3 runtime.

For v1.8.0, add `PC66_V170_ZIP` for the verified v1.7.0 Windows ZIP. The isolated installer test exercises the released game payload and checks portable data. Use a disposable test profile. Keep the player installation closed during a real upgrade.

For the v1.7.0 checks, add `PC66_V160_ZIP` pointing to the verified v1.6.0 portable release. The build checks its digest before wrapping its payload in the isolated test installer. Keep the earlier ZIP variables in place. The installed executable runs `--music-smoke` on a clean PATH. The press tool writes explicit LF bytes and compares the regenerated cards in Fortran, including when no separate comparison utility is installed.
