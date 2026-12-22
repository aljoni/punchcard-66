# PUNCHCARD '66 v1.5.0 — The Paper Programming Update

Punch two holes in a card and open a bridge. Build a machine that copies the card. Then change one wire and see what it prints.

![Unit 06 punches two holes, loads the reader and crosses the bridge](https://raw.githubusercontent.com/aljoni/punchcard-66/v1.5.0/docs/punching.gif)

## Your first shift

* **Eight new bays** bring the total to 28. Press **B** on the title screen for Paper Programming. Start with *First Impression*, learn to sort and duplicate cards, then bring both floors of *The Programme Room* online. Each bay has a vacuum tube, a personal best and a watchable solution.
* **Carry the programme.** Press **B** in a paper bay to pause and open the bag. Stack, label, split and reorder 80-column cards. Punch eight-track tape, splice reels and make loops. In play, holes are permanent until you rewind or restart. The gold Key Card still unlocks OUT and powers the striped rails.
* **Build a paper machine.** Deck Designer and Workbench gain readers and punches for cards and tape, a store, a keypunch and two supplies. Wire the individual rows and control pins. Route paper down chutes. Inspect the head while a machine runs. Ten editable machines include a traffic controller, a duplicator, a sorter and a tape organ.
* **Read the machine at your own pace.** The desk pauses the action. Press **Z** there to magnify the card or tape, or use Tab and Enter to operate the controls. Each pin has a name and a numeric state. In the running world, hold **Z** to rewind.
* **Rewind the whole operation.** Restoring a frame restores the drives and the paper. Recorded solutions include the operator's actions. Editing and browsing do not advance the machinery. The automatic solver cannot plan physical paper handling. Sharing unverified creations remains available.
* **Share offline.** Export one stack or reel as `.p66paper`. Export a whole creation with its starting stock as a bay or deck. Earlier formats remain readable. Keep backups before editing with this version. Paper creations and new vertical-lift recordings require v1.5 or later.
* **Landing correction.** A rising shuttle could pass a descending robot's feet in a single tick. It now catches the robot during that crossing. Older movies retain their original contact rule. Jump up through active A/B rails and shuttles as before. Land on top. Steel still blocks both ways.

Try the [Paper Programming field manual](https://github.com/aljoni/punchcard-66/blob/v1.5.0/docs/PAPER.md) for five projects, from lighting twelve lamps to programming a platform. Very large edits can fill the rewind journal. A blocked punch holds its column until it can write again.

## Installation and upgrades

Choose the Windows x86-64 installer or standalone ZIP, the Apple Silicon app ZIP, or the Debian package or portable archive for Linux amd64 or arm64. Compare the download to `SHA256SUMS`. Extract a portable archive in full. On Windows, run Setup for the current account or open punchcard66.exe from the extracted ZIP. On an Apple Silicon Mac open the extracted app. On Linux install the matching .deb or run ./punchcard66 from the extracted folder. Windows packages are unsigned. macOS uses an ad hoc signature without notarisation. SmartScreen or Gatekeeper may ask you to review the application.

Close the old copy before upgrading. Keep the same data location and retain any `portable.flag` and `userdata` directory. Paper Programming has a separate campaign record. Display Lab profiles, the original campaign, Logic Works and custom slots remain separate. **F12** restores Classic.

The game and editor remain entirely Fortran. The source is available under the PUNCHCARD '66 Non-Commercial Licence 1.0. Section 3A permits monetised recordings and editorial coverage. Bundled libraries retain their own terms. See the README for development credits, the field manual and platform instructions.
