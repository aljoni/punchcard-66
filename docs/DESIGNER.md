# Deck Designer · Operator's handbook

[Using a gamepad? See the illustrated operator controls.](CONTROLLER.md#design-a-bay-then-wire-a-machine)

![The workstation with the guided build button and Unit 06](desk.png)

## First shift

1. On the title screen choose **Deck Designer → Start Guided Build**. The first card already has a starting point and a door. Look for the six missing floor tiles.
2. Choose the cream **Steel** tile at the top left of Parts. Drag across the gap on the bottom row. A whole brush stroke costs one undo. If you overshoot, right-drag to erase.
3. Select the gold **Key Card**. Place it just above your bridge on the robot's walking line.
4. Click **Play** or press **F5**. Walk right through the card and into the open OUT door. Hold **R** for 0.75 seconds to try again. Release early to cancel. F5 returns to the same desk. A successful run from the real start gets checked automatically.
5. Choose **Title** to name the bay. Add a description, difficulty from 1 to 5, tags and an optional creator name. The game never fills these fields from your account. Click **Save**.
6. Try adding a tube somewhere that needs a jump. Pause for a moment. Does the old recording still work? A verified crossing can lose its tube. **Solve → Include Tube** will look for a different route.

![Guided build from tile placement to successful playtest](edit.gif)

## Add a paper puzzle

Choose **B** at the title, select a Paper Programming bay and **Edit Copy**. In a new bay use the Paper drawer on the Logic layer. Select a machine, press **B** and stock the pockets or trays. In **Pins**, connect a reader output to a lamp or bridge. Close the desk and use **F5** to try the puzzle. Each drag across the card is one undo operation in Edit. Save the design before sharing. Test runs leave the original stock alone. See [Paper Programming](PAPER.md) for the complete workflow.

## Building a bay

**Create New Bay** offers a blank card, the twelve campaign templates, three small examples and two [extended tours](ADDRESS-SPACE.md). Try *Night Mail* for conveyors and a beam, *Park and Ride* for magnetic cores and *Ferry Service* for a moving platform. Each opens as a new copy. The original bays are read-only.

![Selected shuttle, travel path and property controls](designer.png)

Hover over a part for its purpose. The ghost follows the grid. A red outline or an X on a monochrome screen warns that placement is blocked. Watch the status line below the canvas for the first repair to make. **Empty Bay** opens a signed grid. Build above or left of zero and the camera follows Unit 06 in both directions. Pick **Flag** and place it just above steel or tape to create a checkpoint. Read [the Address Map guide](ADDRESS-SPACE.md) to set boundaries and jump between floors. Older bays keep 14 working rows above the current. **Width** on a bounded bay works in steps of four from 32 to 64 columns. **Wall** changes the cabinet finish.

| Parts | How they work |
| --- | --- |
| Steel, tape left and right | Form a floor. Tape carries loose cores and Unit 06. Paint adjacent tiles to join a platform. Select one and change its type or extend the strip to the right with Length. |
| A and B rails | Jump through from below. The card powers A. Tap E or X during play to exchange A and B. |
| Unit 06, OUT and card | Place one of each. Placing another moves that part. Start on steel or tape. The door needs the card, every relay lit and every core seated. |
| Vacuum tube | One optional bonus. Finish with it for the extra indicator. |
| Cores and sockets | Up to two pairs. Any core can seat in any free socket. A seated core locks in place. Leave room to get behind it. |
| Purple relays and beams | Up to two relays and three vertical beams. Touch all relays to cut power to every beam. Set beam length with the property buttons. |
| Blue shuttles | Up to two. Select one to adjust width, direction, travel in tiles and one-way time in ticks. The dotted path shows both ends. At 60 ticks a second, 120 ticks takes two seconds plus the dwell at the stop. |
| Pilot lamps and reels | Decorations for the back wall, up to sixteen of each. |

**L** shows the original control relationships on the Parts layer. Choose **Logic** or press **P** to place programmable devices and connect their terminals. Return to Parts with P. Choose **Workbench** from the designer home or Custom Decks to make a circuit without a goal. [Wiring, examples and display settings](LOGIC.md)

Use **F3 → L** to separate monitor profiles. Choose Classic for the Designer and try a different screen in playtests. The Logic panel follows the Workbench choice. [Display Lab](PHOSPHOR.md)

Press **F2** to increase editor resolution independently of the game. Larger layouts add a Fit button and quick access to common parts. The playable area still follows the bay dimensions. A jump rises a little over three tiles. Leave headroom and test the return journey, especially when a rail changes phase.

## Controls at the desk

Use **Command** on Mac and **Ctrl** on Windows or Linux for the shortcuts marked **Mod**. The shortcut keys use physical US key positions. On some keyboards hold Fn to send an F-key.

| Action | Mouse | Keyboard |
| --- | --- | --- |
| Choose a part | Click a Parts icon | 1–0 for the first ten, [ and ] to cycle |
| Paint or place | Click, drag for strips | Arrows or WASD to point, Enter or Space to place |
| Erase | Right-click or right-drag | E selects the eraser |
| Sample a type | Pick, then click a part | I at the grid pointer |
| Select and move | Select, then click or drag. Start in empty space to draw a rectangle. Shift-click toggles membership. Double-click a floor tile in Select to take a strip. | V selects, Shift with arrows nudges the selection, Mod+A selects all |
| Cut, copy, paste | Toolbar. Point to the upper-left destination first. | Mod+X, C or V respectively |
| Duplicate or delete | Dupe or Del | Mod+D or Delete |
| Undo and redo | Toolbar, up to 128 operations within the history budget | Mod+Z and Mod+Shift+Z or Mod+Y |
| Zoom and pan | Wheel or ±, middle-drag or pan buttons | = and − to zoom, move the grid pointer to scroll |
| Travel | Map, Go To, Find or a bookmark | F9, Mod+G or Mod+F. Home goes to zero, Shift+Home to the entrance. |
| Grid and connections | Grid or Links | G or L |
| Test from start or pointer | Play or Test At | F5 or Shift+F5. Hold R for 0.75 seconds to restart. Z rewinds. F5 leaves a test. |
| Save or save a new copy | Save or Save As | Mod+S or Mod+Shift+S |
| Navigate | Click a labelled control | Tab or Shift+Tab, Enter to activate, F1 for the desk guide, Esc to go back |

Title fields start ready to replace their contents. Right arrow switches to appending. Backspace removes one code point. Use **Full Details** for text outside the pixel font. UTF-8 names survive export. A question mark in the panel can stand for a character the font lacks.

## What the lamps mean

| Status | Meaning |
| --- | --- |
| **INVALID** | A structural problem prevents play. Save the draft and fix the message when ready. |
| **UNVERIFIED** | You can play and share it. No current creator or computer proof is available. This includes intentionally impossible puzzles. |
| **MACHINE VERIFIED** | A new computer route survived a separate playthrough. |
| **CREATOR VERIFIED** | A full editor playtest from Unit 06's configured start was recorded and checked. |
| **REPLAY VERIFIED** | An earlier recording worked after an edit, or a shared player recording was independently reproduced. |

**+ TUBE** means at least one checked solution finishes with the tube. Your own collection and best time are separate. A direct creator recording takes precedence over a machine result. Both can be kept. An imported recording proves the inputs work. It cannot authenticate who pressed the keys.

Change the geometry and the desk puts old creator and computer recordings aside. After about half a second of inactivity it tries each one against the current bay. Changing a title, description or wall finish keeps the proof. Undo restores the recorded state. A failed attempt stays available during the editing session under **Solve → Inspect Failed Run**. The indicated tick is the first death, or the end of the tape if it simply ran out. Watch it or start a new search. A general search starts only when you request it.

**Test At** is for practice and cannot verify a bay. A full playtest permits rewind. Tests, watching and computer searches never earn campaign credit. Wait for a recheck to finish and save again to keep its result. Unsuccessful candidates and undo history are session-only.

## Sharing and playing

Use **Export** and choose an unused filename. For an unconfirmed crossing choose **Export Anyway**, **Run Solver**, **Playtest** or **Cancel**. Sharing requires no account. A valid puzzle can remain unverified for its entire life.

* **.p66bay** carries a single puzzle and its available solutions, or a standalone Workbench design. Bounded wired creations require v1.2.0 or later. Expanded creations need v1.3.0 or later.
* **.p66deck** carries a complete ordered campaign with its own copies of the bays.
* **.p66run** includes the layout, so the receiver can watch without another download. **Export Run** favours your latest recorded play. Use **Export Computer Run** in Solve to send just the computer route.

Use **Import** or drop the file on the title, Designer home or Custom Decks. On Linux a working desktop file portal may be needed for the chooser. Imports take a new slot. No file can choose a location for your saves. Never include private information in the fields you share.

In **Custom Decks**, choose a bay or campaign. Click the sort, type and status buttons to cycle through views. Use arrows to browse, left and right to preview campaign bays, and **Play** to begin or resume. **Edit Copy** leaves your records in the original slot. A physical edit to a bay starts new local records. Use Save As before replacing an existing creation when you want both.

## Building a campaign

Save your bays first. Open **Create Campaign**. Select a saved bay on the left and use **Add Bay**. Repeat up to twelve times. Click a row on the right to see its status and preview. Use Up, Down or Remove Bay to change the order. Details names the collection. Preview from a selected row, then save. **Manage Campaigns** reopens the collection list. Changes to the original standalone bay do not silently alter a campaign. Replace its entry to use a later revision.

Play in Custom Decks to record progress. The deck remembers the next bay and tracks each entry's best and tube. Press **Esc**, then **K** to skip a custom campaign bay without scoring. The end panel distinguishes skipped entries. After the last bay you can start again. Official progression never offers this shortcut.

## Watching a run

Choose **Solution**, **Computer Run** or **My Run**. During custom play, H watches an available recording and H or Esc returns to your attempt. Space pauses, left and right select half, normal, double or quadruple speed, a tap of R restarts playback immediately, a full stop advances one tick and I toggles the input display. Recordings include manual rewind and automatic recovery. The desk records up to 36,000 ticks, ten minutes at 60 Hz. A longer play can still finish without producing a tape.

See [storage and recovery](USER-DATA.md), [the route solver](SOLVER.md) and [the interchange specification](FORMAT.md).
