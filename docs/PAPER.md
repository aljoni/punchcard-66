# Paper Programming · Field manual

[Using a gamepad? See the illustrated operator controls.](CONTROLLER.md#carry-and-punch-paper)

A hole makes one wire go high. What happens after that is up to you. Run a lamp directly from a reader, let a counter count the holes, or send the result of a circuit into a second sheet of paper.

The original gold **Key Card** still powers the striped rails and unlocks OUT. A cream programme card can have no holes at all and still be a perfectly good programme.

## First shift

Press **B** at the title screen and choose *First Impression*. Unit 06 starts beside a store. The name above the machine tells you when you are close enough.

1. Press **B** to stop the machinery and open your bag. Click **Storage** on the right, then **Take to bag**. The card moves to a free pocket.
2. **Inspect / Punch** shows the actual card. There is a hole in the top row at the left. Leave it alone for now. Press **B** to return.
3. Walk right, collect the Key Card and stop under **RD**. Press **B**, select the pocket, click **Head**, then **Put in tray**. This loads a single card directly at column 1. An input hopper would need **Load** as well.
4. Return with **B**. The top hole extends the bridge. Hold Space on the approach to the steel step to collect the valve and carry it through OUT.

![Selecting the head of a reader in a playable bay](paper-load.png)

**H** shows recorded solutions. The caption identifies recent paper operations. Pause with Space and step with a full stop. H or Esc takes you back to your own run, including its pockets and rewind history.

| Bay | What to look for |
| --- | --- |
| 01 First Impression | Deliver the night shift's card. |
| 02 Key Punch | Use the keypunch beside the start to operate two inputs at once. |
| 03 Column by Column | The buttons near the reader return home and step right. Watch which lamp lights. |
| 04 In Good Order | A latch remembers the first instruction. Present the other card next. Come back on the upper belt. |
| 05 Sorting Office | A switch chooses the destination. The next two buttons eject and load. Both stores must receive mail. |
| 06 Second Generation | A locked master controls a punch. Take the copy across the transport line. |
| 07 Continuous Feed | A timer needs a signal that continues through the splice. |
| 08 The Programme Room | Print a copy, prepare the lift reel, power both readers and look for the relay on the upper floor. |

Every challenge has a tube. **Edit Copy** makes an independent version. You can change the wiring or design a different solution entirely.

## Read a programme

![A real card with a pair of moving diagonal patterns](paper-card.png)

Follow the clipped corner. Column 1 is on the left, 80 on the right. The twelve rows run from top to bottom in the order **12, 11, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9**. The cursor shows a row and column. A solid rectangular opening is a hole. A short mark shows intact paper. The bar above the grid marks the machine's current column. Moving the cursor leaves the machine where it is.

The readout lists the top row first. The decimal aid gives that row weight 1, then 2, 4, 8 and so on down to 2,048. For example, holes in rows 12 and 0 show **101000000000 = 5**. You can ignore the number. All 4,096 combinations work, including a completely blank column. A full card stores 960 bits, or 120 bytes, before labels.

Paper tape uses eight data rows, numbered 1–8 from the top. The small round holes between 3 and 4 are the sprocket track and carry no signal.

![Eight-channel programme on a loop with a sprocket track](paper-tape.png)

| Action | Mouse | Keyboard |
| --- | --- | --- |
| Inspect | Choose a pocket or tray and open Keypunch | Tab or Shift+Tab to any button, Enter to activate |
| Move | Click a column number control to go directly to a position | Arrows, Home, End, Page Up or Page Down |
| Enlarge | Click the magnification control, wheel to change page | Z cycles 1×, 2× and 4× |
| Punch | Click or drag across intact paper | Space punches the selected position |
| Correct in Edit | Right-click or drag with the right button | Backspace clears one hole |
| Select a different pocket or machine | Click a pocket, tray or arrow | Up and Down for pockets, Left and Right for nearby machines in Bag |
| Finish | Bag or Return | Esc backs up, B closes the desk |

**In play**, take stock into your bag and stand beside a keypunch or machine with hand punching enabled. Punching removes material. Punching the same spot twice leaves one hole. Use another blank for a fresh attempt, or close the bag and hold **Z** to reverse time. **Discard** requires a second press and discards the entire selected item.

**In Edit**, you can correct, copy and undo. Pick an empty pocket or tray, choose **+ Cards** or **+ Paper Tape**, enter a quantity or length and press Enter. Press **B** to return to your creation, then **Save**. **F5** runs a separate working copy. During a live Workbench run you can try handling stock, export a result and rewind. Returning to Edit restores your starting stock. Import a saved programme in Edit to keep it.

### Stacks and reels

* Number 1 feeds first. **Input** holds the queue. **Load** moves its first item into the **Head**. **Eject** appends to **Output** or the destination input. The first card out remains first. Neither feeding nor ejecting flips the stack.
* Use the card number or arrows to inspect another card. **Name** and **Label** belong to that card. **Rename** on Bag names the whole stack or reel. **Move To** puts the displayed card at a specified position. **Reverse** reverses card order.
* **Pull One** removes one card. **Split Here** moves everything after the displayed card to a free pocket. Choose **Mark** on the donor pocket, open another stack, select the receiving card and press **Insert Bag**. Hold Shift to prepend. The donor pocket empties.
* For tape, **Cut Here** separates the tail after the cursor. Mark a second reel and insert it at the cursor in the same way. **Make Loop** joins the ends. **Open Loop** before cutting or splicing. In a bay, work at a keypunch.
* **Home** on the machine winds to the first column. It does not undo punches. **Z** in the running world rewinds simulation, including transfers, cuts, hole patterns, motors and logic. Checkpoints bank the full physical state. Hold **R** for 0.75 seconds for a fresh run.

## Build your own

Open **Deck Designer → Workbench → Paper Machines**. Choose an example, press **F5** to run and click a device to follow it. **P** pauses, **.** steps one tick and **Z** rewinds. **B** opens the desk for the selected machine. Use the arrows beside the machine name to visit another, even across an extended world. On the Pins page, each contact shows **1** or **0**. During a live Workbench run, select contacts to send them to the analyser.

In Edit choose **Paper** in the parts drawer. The usual wiring tool works. For precision choose **B → Pins**, click a labelled output, then click an input on the board. To reach a numbered punch input, open **B → Pins** again, use the machine arrows to find the receiver and click the input. The four electrical wire colours can all carry any signal. **Chutes** carry the physical stock. Select A or B on Pins, use the machine arrows and click **Accept Chute**. Use **Cut** beside a chute to disconnect it.

![The labelled terminals of an automatic card punch](paper-pins.png)

### 1 · Light twelve lamps

Open **Twelve Lights**. Run it and watch both diagonals move on the card. Return to Edit and open the head. Clear part of the pattern and punch a vertical line through all twelve rows. **Set Start Here** chooses that column on reset. On a new sheet, place a card reader and twelve lamps. Connect outputs 1–12 in order to their inputs. Set the drive to 12 ticks per column and put your card in the head. Connect chute A back to the reader's own input to circulate the card.

### 2 · Duplicate a card

Open **Duplicator**. The reader outputs 1–12 feed punch inputs 7–18. Both transports have the same period and start with matching input stacks and empty heads. They load together. On the next pulse, the punch samples the current column before both heads move. After column 80, collect the copy in the punch's output. Try **Negative Copy** for the same circuit with one inverter per row. Each inverter takes a tick to settle. Allow at least two ticks per column.

### 3 · Make a sequencer

In **Chase Lights**, open the tape reader and inspect the loop. Put two holes in the same position. Both lamps light together when the sprocket reaches them. Build one from scratch with a tape reader, eight lamps and 16 positions of tape. Set a 12-tick drive and make a loop. Change the speed, then try **Tape Organ**, which uses buzzers as well as lights.

### 4 · Sort the mail

In **Sorting Office**, follow the lead from reader output 1 back to input 5. The value at ejection chooses the destination. A low signal sends the card down A, a high signal down B. Wire each to a separate store. Change the last column of a card and watch which store receives it. To classify by an earlier column, hold its value with a latch and clear it between cards.

### 5 · Programme a platform

Edit a copy of **Key Punch**. The reader drives two inputs on an AND gate. The gate drives the bridge and exit lock. Move the second wire from reader output 3 to output 4. At the keypunch, punch rows 12 and 1 in column 1 and test the result. Try controlling a door instead. Keep the Key Card and exit reachable. You may export an unfinished or unverified puzzle.

### Further experiments

**Night Traffic** drives a bank of signal lights. **Odometer** groups twelve rows into three hexadecimal digits. **Flight Recorder** punches eight clocks onto a reel and sends it to a second transport. **Duplex Mixer** combines a card with a looping tape through eight XOR gates, displays the result and punches a new tape. Try replacing XOR with a different operation.

## Machine reference

| ID | Device | Purpose |
| --- | --- | --- |
| 45 | Card reader | Twelve row outputs, one card in the head, FIFO input and output stacks |
| 46 | Card punch | Twelve data inputs, irreversible parallel punch, same transport as the reader |
| 47 | Tape reader | Eight data outputs, finite reel or continuous loop |
| 48 | Tape punch | Eight data inputs and a recording transport |
| 49 | Store | One ordered card stack or one reel, with controlled feed and diversion |
| 50 | Keypunch | Hand preparation, splicing and storage in reach of Unit 06 |
| 51 | Card supply | Finite stock or blank cards on demand |
| 52 | Tape supply | Finite stock or fresh reels of the selected length |

Use **Public / Locked** to control hand access. A locked master can still run from electrical controls. **Manual Punch** on a transport enables nearby hand preparation. The keypunch already provides it. Supplies in **Unlimited** mode can issue blanks within the local resource budget. Use **Draw Fresh Stock** to collect one. A pulse can supply an empty receiving hopper. A finite supply takes its contents from Storage. Starting pockets, trays, current column and switches are saved with the design. Copying a machine copies its starting stock independently. Copying a group includes its internal chutes.

### Contacts and timing

* A loaded reader continuously exposes the current column. Output 1 is the top row. The next seven or eleven pins follow the printed order. On a punch the row positions are reserved. Read status beginning at output 13 on card equipment and stores, or 9 on tape equipment.
* The eight status contacts in order are **Present**, **Valid**, **End**, **Empty**, **Ready**, **Block**, **First**, **Error**. Present and Valid refer to a loaded head. End and First refer to the current position. Empty refers to the input or storage tray. Ready means the transport has no blocked delivery. Check Error separately for a missing item, end stop or invalid command. A punch which cannot record a new hole in rewind history raises Block and Error. The head holds the column even if Step arrived at the same time. Let time advance to free older history, then retry the command. Automatic drives retry on the next pulse using the then-current inputs.
* Inputs 1–4 are rising edges for **Step**, **Home**, **Load** and **Eject**. Input 5 is a level selecting **B**. On punches input 6 is **Fire** and inputs 7 onward are the rows. Stores, keypunches and supplies feed from Storage on Step or Eject. They have no moving head.
* A tick samples the old nets. Eject takes priority over Load, then Home, then Fire and Step. A simultaneous Fire and Step punches first. Fire adds the current row mask by bitwise OR. Step alone can leave a blank. An operation completes in one logical tick. The newly resolved contacts are available to synchronous logic on its next sample.
* Drive 1 means external edges only. Values 2–3,600 give ticks per automatic pulse at 60 ticks per simulated second. Tape Supply uses this field for length instead. External commands take priority on the same tick without resetting the periodic motor. In automatic mode an empty head loads first. A loaded head reads or punches, then advances. At the last column it ejects, except for a loop, which returns to column 1. A manual Step at the end of finite media stops with Error.
* Deliveries run after head sampling, in ascending device ID order. Received paper waits for a later tick to feed. A defaults to local output on a transport. B requires a chute. Stores and supplies require a chute to feed. One reel fills a tray. An incompatible or full destination retains the source and raises Block. Clear the jam and pulse Eject again, or wait for the next automatic pulse.
* A hand transaction occupies one recorded time step with gravity, gate clocks and automatic transport held. Inspection, moving the cursor and reading help cost no ticks. An accepted physical action can be reversed with the simulation. Watching a solution never awards progress.

### Resource limits

The bag grows as needed. A stack can hold 32,768 cards, a tape 1,048,575 positions and the bag 32,768 pockets. A design may start with up to 12,000,000 bytes of stock including a charge of 96 bytes per bundle. The file limit applies across the whole deck. The editor keeps at most 128 undo operations and prunes large histories. A separate 32 MiB paper history budget accounts for reversible changes. Big cuts or repeated reordering of large stacks cost more than stepping a reader. If the history warning appears, rewind or let earlier transactions age out. See [measurements and limits](PERFORMANCE.md).

## Share offline

Select an item and **Export** to save a self-contained `.p66paper` file. Open a paper machine in Edit and use **Import** to bring a copy into a free pocket. Choose a new name when exporting. The game refuses to overwrite an existing export. Use the normal bay or deck export to share machinery, labels, starting media and verified recordings together.

The automatic solver does not plan hand transactions. Complete your bay from the genuine start to record a creator solution, or share it unverified. A hand recording is replayed independently on import. See [format 4](FORMAT.md#format-4--paper-programming), [save locations](USER-DATA.md) and [measurements](PERFORMANCE.md).

## Playing the holes

From v1.7.0, select a reader in the circuit editor to choose **Manual**, **Next** or **Cycle**. The end stop described above is the default Manual setting. With external Step edges, Next sends the last column's card to the output and loads another from the input. Cycle puts the old card behind the queue instead. A single card returns to the beginning. Loop tape still wraps. The stock, keypunch and contact numbering are unchanged. [Punch a melody](MUSIC.md#punch-a-melody-and-light-the-lamps) and connect the same signals to lamps.
