# Logic Works · Field manual

[Using a gamepad? See the illustrated operator controls.](CONTROLLER.md#design-a-bay-then-wire-a-machine)

## Your first machine

Choose **Deck Designer → Workbench → New Workbench**. You can also get here from **Custom Decks**. The keyboard shortcut **L** on the title screen opens a separate eight-bay campaign. Select **Edit Copy** beside a challenge to see how it works.

![An editable four-bit counter with its clock, reset button, four lamps and binary readout](design.png)

1. Open **Logic** and hover over the parts. Select **NOT** (the third chip in the first row). Click once in the middle of the grid.
2. Choose **Wire** or press **W**. In Engineering view, drag from the output on the right (gold or solid) back to the input on the left (blue or hollow) of **the same chip**. Two separate clicks also work. The wire loops around the case. Zoom in with the wheel if necessary.
3. Press **F5**. Press **P** to pause, then **I** for the analyser. Click the output contact. Press **.** repeatedly. With no signal a NOT gate makes a signal. With a signal it turns off again. The readout alternates between 0 and 1.
4. Press **Z** to step backwards. Hold **R** for 0.75 seconds to restore the starting state. Release early to cancel, or click **Reset** to reset immediately. Try the Rate control at 1 Hz and resume with **P**. The same circuit runs at one logical step per second.
5. **F5** returns to editing. In **Memory**, take a counter and place it to the right. Wire the inverter output to the counter's first input. Leave its reset input free. Add four lamps from **Outputs**, one per output. The top output on an east-facing counter is the low bit. Use another wire channel for each lamp to see their routes.
6. Run again. Only a change from 0 to 1 advances the count. Sixteen rises take the four-bit counter back to zero. Try **Binary Count** from the examples for a slower clock with a push-button reset.
7. Return to editing, choose **Title**, then **Save**. Use **Export** to send a `.p66bay`. Your friend can use **Import**, then open the project and press **F5**. Everyone starts from the same configured state.

No robot, goal, account or solution is required. **Parts** adds scenery, platforms and optionally Unit 06. **P** switches layers while editing. Workbench saves the design. Probe choices, current counter values, momentary inputs and undo history belong to the session. Workbench has no completion tape or score.

![Counter running in Workbench](count.gif)

## Following long connections

Choose **Coast to Coast** to follow one switch across two million cells. Try **Clock District** to compare twelve running banks. Use F9 for the [Address Map](ADDRESS-SPACE.md), click an occupied dot to travel and use **Source** or **Output** to trace a connection. The analyser keeps sampling across the jump. Use **Name** for a device and **Bookmark** for a selection. The map can also expand earlier bounded designs.

## Operating the panel

* Choose a drawer and hover for a description. **V** selects. Drag a box, hold Shift to add to a selection, then drag a selected chip to move the assembly. Use **R** to turn the selected part. Orientation also sets the direction of beams. The bottom dials change the selected device's inputs, width, period, high time, pitch, length and initial value as applicable.
* Use the usual Ctrl or Command shortcuts to copy, paste, duplicate, undo and redo. Copies keep only internal leads. Right-click a part to erase it. In **Wire**, right-click a connected contact to pull one lead. The two elbow styles change routing. Use a junction to branch around equipment, or draw several leads from one output.
* **1–4** on the toolbar choose separate colour and dash patterns. Crossing or overlapping lines never make contact. Different channels can travel across a single tile. Attaching them to the same terminal or junction deliberately ties them together. A connected network is HIGH if **any** driver is HIGH. Unconnected inputs read LOW. There is no extra wire or junction delay.
* Middle-drag or use the arrows to pan. Shift increases the button step. Zoom with the wheel or + and −. In Workbench, **X** and **Y** double the sheet size. Shift halves it. A resize which would lose a part is rejected. The physical bay has its own width control. Use **Stats** to inspect component and wire counts, coordinates, rate target, tape allocation and undo depth. [Large circuits and memory](PERFORMANCE.md)
* During a run, click a switch once or hold a button. **P** pauses, **.** advances a tick, **Z** goes back, holding **R** for 0.75 seconds resets the run and **M** controls sound. Pausing cancels a pending hold. While editing, tapping **R** still rotates a device. Rate cycles through 1, 10, 60, 120 and 240 ticks per second. Use the lower rates to inspect feedback.
* **L** cycles Hidden, Active and Engineering. Click a terminal to highlight the network and read its state and driver counts. With **Analyser** enabled, select terminals to add traces. The number before I or Q is the part identifier. I means input and Q output. The right edge is now. A raised trace is HIGH. The left side of a newly added trace has no recorded samples yet. After the last channel, the next choice replaces the oldest slot. **Clear Traces** starts again. The scope draws from the same tape positions as rewind.
* In a playable bay, stand near a switch or button and press **E**. This also exchanges powered rails if you have the card. **H** watches a checked solution where available. **L** changes the wiring overlay. Keep an eye on the lamps before jumping.

## Component reference

Inputs A through D follow the terminal order, top to bottom when facing east. Rotation turns the whole pin layout. The numbers in the first column are also the [file identifiers](FORMAT.md). A HIGH reset wins over other inputs on that tick.

| ID | Device | Rule |
| --- | --- | --- |
| 1, 2 | AND, OR | All or any of 2–4 inputs are HIGH. |
| 3, 8 | NOT, Buffer | Invert or copy A. Both take one tick. |
| 4, 5 | NAND, NOR | Invert the AND or OR result. |
| 6, 7 | XOR, XNOR | Odd or even count of HIGH inputs, including zero for even. |
| 9 | Toggle | Flip on the rising edge of A. B resets. |
| 10 | SR latch | A sets, B resets, both low hold, both high reset. |
| 11 | D flip-flop | Capture A on a rising B. C resets. |
| 12 | Delay | Shift A through 1–60 bit positions. B clears all positions. |
| 13 | Clock | Period 2–3,600 ticks. HIGH while phase is below high time. A resets phase to zero. |
| 14 | Timer | A must stay HIGH for 1–3,600 ticks. LOW or B clears it. |
| 15 | Pulse | Rising A starts or restarts a 1–3,600 tick pulse. B clears it. |
| 16, 17 | Rising, falling | Assert for one tick on the specified transition of A. |
| 18 | Counter | Rising A increments modulo 2 to the power of the selected width (1–4 bits). B clears. |
| 19, 20 | HIGH, LOW | Permanent Boolean sources. |
| 21, 22 | Switch, button | Toggle a stored bit, or assert while pressed. A tap on a button in a puzzle lasts one tick. |
| 23 | Plate | Place immediately above a support. Detect a standing robot or a core resting at the bottom of this tile. |
| 24, 25 | Unit, core sensors | Detect overlap with the tile. |
| 26 | Socket sensor | Place over a socket to detect a seated core. |
| 27, 28 | Tube, card sensors | The corresponding item has been collected. |
| 29, 30 | Light curtain, proximity | Detect robot or core along a 1–64 tile strip, or the robot within a 1–64 tile radius. |
| 31–33 | Door, bridge, platform | HIGH opens a door or makes a bridge or platform solid. Use several tiles for a longer span. Solidification waits for a clear tile. |
| 34 | Shuttle drive | Place at the shuttle's origin. HIGH advances its private clock. LOW holds its position. |
| 35 | Tape drive | A runs the belt. B selects reverse. A stopped belt still supports weight. |
| 36, 37 | Laser, hot tile | HIGH activates a directional 1–64 tile strip or a lethal tile. |
| 38, 39 | Lamp, colour lamp | A lights a lamp. The colour lamp combines A red, B green and C blue. |
| 40, 41 | Hex digit, bit panel | Seven segments or four indicators read A–D with A worth one and D eight. |
| 42 | Buzzer | HIGH requests a synthesised tone from 80 to 1,600 Hz. Up to three voices sound together. Mute applies. |
| 43 | OUT lock | Every such input must be HIGH in addition to normal exit requirements. |
| 44 | Junction | Joins all connected wires without a stored state or delay. |
| 45–46 | Card reader and punch | Read or perforate twelve rows at once. |
| 47–48 | Tape reader and punch | Eight tracks on a finite reel or loop. |
| 49–50 | Store and keypunch | Queue paper or make holes by hand. |
| 51–52 | Card and tape supplies | Supply stock to the next machine. |
| 53 | Synth Rack | Twelve inputs. Decode contact pitches, scales or binary notes. Select the rack and choose Sound to audition or customise the instrument. See [Music Hall](MUSIC.md). |

For **Paper Machines** use the [terminal and timing reference](PAPER.md#contacts-and-timing). The four signal channels stay electrical. The two chute outlets carry physical paper. A signal can be shared with many gates. A card travels to one destination.

For an active-low sensor, put NOT after it and allow one extra tick. Sixty ticks equal one second at normal speed. Counters, flip-flops and pulse devices remember the previous edge input even during reset. For a latch built from ordinary gates, try **Cross Coupled Memory**. Simultaneous changes in a feedback network can oscillate. Single-step to see why.

## Tick order

At reset, initialise each device, resolve nets and apply outputs without advancing the clock. Each tick reads the previous resolved terminals and current world contacts, samples external controls, then writes a separate set of results. All producers commit together. The new nets drive machinery and indicators immediately. Motion, pickups, hazard tests and exit checks follow. A contact made during motion is sampled on the next tick. A clock starts at its initial phase, advances before testing its next duty interval and wraps at the period. Gate order cannot speed up a chain. There is no recursive settling pass.

In the miniature campaign, start with **Patch Tuesday**. Then try inversion, simultaneous conditions, either input, exactly one input, stored state, timing and finally **Night Dispatch**. Each bay has a tube and a recorded route. Its scores are independent of the original twelve.

## Display settings

For the appearance of a screen press **F3**. Choose **Separate** with L to change Workbench without changing the other three screens. Amber Phosphor highlights active traces. Use a colour screen to distinguish leads most easily. **F12** immediately restores Classic everywhere and resets the four custom mixes. [Display Lab field manual](PHOSPHOR.md)

![Display controls](settings.png)

Press **F2**, or choose **Settings** on the title screen. Click arrows or move between rows with Up and Down. Change a value with Left or Right. Choose **Apply and Preview**, then **Keep** within 15 seconds. Esc or timeout reverts the trial. **F11** (or **F** outside the editor) previews a switch between windowed and borderless.

* Choose Windowed, Borderless (desktop) or Fullscreen (closest supported mode). The OS can limit exclusive mode. Oversized windows are fitted to the desktop. **Auto Setup** uses a fitted window, automatic resolutions and automatic UI scaling.
* Game and editor independently offer Classic 512 × 288, 768 × 432, 1,024 × 576, 1,280 × 720, 1,920 × 1,080, Native and Auto. Native fits a 16:9 rectangle in the display pixels up to 3,840 × 2,160. Auto selects the largest fitting preset. The camera always covers the original game area.
* For a larger desk try 1,024 × 576 and 100% editor UI. Increase UI size if text is small. The scale stops at the Classic layout. A wider desk can show quick parts, **Fit**, more grid cells and up to 16 traces. Zoom is independent. Classic shows four traces with up to 104 previous samples.
* Keep Aspect adds bars when necessary. Integer Fit uses whole multiples whenever the output is large enough and proportional fitting otherwise. Stretch fills any window. Nearest sampling preserves the pixel edges. Delete only `display.cfg` while the game is closed to restore the defaults.

![Wide Workbench with the clock and all four counter outputs](wide.png)
