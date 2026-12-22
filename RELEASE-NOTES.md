# PUNCHCARD '66 v1.6.0 — The Operator Update

You can run the night shift from the sofa. Connect a gamepad, jump for a lift, punch a card and wire its reader into a circuit. Give the machine a name and save it without getting up.

![Wiring a clock, a reader and a lamp using a virtual controller](https://raw.githubusercontent.com/aljoni/punchcard-66/v1.6.0/docs/operator/wire.gif)

## Start here

* **Press Menu at the title.** The west face button opens Operator Input. Check a stick in Live Test, change a binding or adjust how quickly menus repeat. North opens Display Lab from Settings.
* **Jump with the bottom button.** Swap with the right button and rewind with the left trigger. Holding the right stick button for 0.75 seconds restarts the bay. The top button opens the paper desk where available.
* **Build with precision.** Move one cell with the D-pad or point with the right stick. West opens tools and View opens commands. Click the right stick to wire a device, then use the shoulders to select the exact pin. Follow its signal with the analyser.
* **Type on the machine.** Give a new bay a title, enter a distant address or label a stack. Controller imports and exports use the local `decks/exchange` folder. Desktop file pickers remain available with keyboard and mouse.
* **Make it comfortable.** Choose automatic prompts, button names or positions. Set independent stick dead zones, left-handed shoulders, toggle rewind, larger focus outlines and optional vibration. Only the selected controller operates the machine. If it disconnects during play, release the controls and resume with a replacement or the keyboard.

**Need to recover?** Hold View + Menu for 1.2 seconds for Safe Classic. Hold to 3.5 seconds to open Input, release, then tap Menu twice to restore all controls. Keyboard users can press F12 or open Input with F4 and press F1 twice.

The [illustrated controller guide](https://github.com/aljoni/punchcard-66/blob/v1.6.0/docs/CONTROLLER.md) covers the default layout, wiring and troubleshooting. Controller labels, battery readings and vibration depend on the SDL mapping and driver. Automated checks use virtual controllers. Physical feel and device-specific support need hardware testing. Some existing keyboard legends remain on engineering controls.

For developers, `make social-preview` prints the game's own cover with the Fortran renderer. The new controls reuse the existing simulation. The 28 bays, recording formats, lift contact rules and original keyboard routes are retained.

## Installation and upgrades

Choose the Windows x86-64 installer or standalone ZIP, the Apple Silicon app ZIP, or the Debian package or portable archive for Linux amd64 or arm64. Compare the download to `SHA256SUMS`. Extract a portable archive in full. On Windows, run Setup for the current account or open punchcard66.exe from the extracted ZIP. On an Apple Silicon Mac open the extracted app. On Linux install the matching .deb or run ./punchcard66 from the extracted folder. Windows packages are unsigned. macOS uses an ad hoc signature without notarisation. SmartScreen or Gatekeeper may ask you to review the application.

Close the old copy before upgrading. Keep the same data location and retain any `portable.flag` and `userdata` directory. Back up your profile before upgrading. The input preferences live in a separate local `operator.cfg` alongside the sound setting. Your records, display settings, decks and paper stay in their existing locations.

The game and editor remain entirely Fortran. The source is available under the PUNCHCARD '66 Non-Commercial Licence 1.0. Section 3A permits monetised recordings and editorial coverage. Bundled libraries retain their own terms. See the README for development credits, the field manual and platform instructions.
