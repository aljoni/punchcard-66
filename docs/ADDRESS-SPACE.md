# Extended Address Space · Operator's field manual

## Take the lift down

On the title screen choose **Deck Designer → Create New Bay → Night Shift**. Press **F5**. Pick up the card, press **E** beside the switch and follow the tape to the gap at the right. Drop to the next floor. Change direction at each end of the building. Look out for the tube before you reach dispatch.

![Unit 06 at the entrance to Night Shift](floor.png)

F5 takes you back to your desk. Choose **Map** and click a floor. The orange dots include the exit and checkpoint flags. The cream rectangle is the camera. On a monochrome monitor look for corner dots on the camera frame, a single outline around a region and a double outline on the device found by a search. **Entry**, **Tape Library** and **Dispatch** are clickable bookmarks. **Watch** shows a computer completion including the tube.

![Eight floors, their switches, checkpoints and three named stops](atlas.png)

For the uphill route, choose **Ascent**. Find the card to power the rails and climb 72 rows. Release Jump between steps and hold it through the next ascent. **Watch** demonstrates the rhythm.

![Carrier Ascent at the foot of the stairs](ascent.png)

## Start small

Pick **Empty Bay** or **New Workbench**. Build as usual. The displayed pair is **X / Y**, in cells. Right increases X and down increases Y. Move left of zero or above zero to use negative addresses. Zoom changes the grid size. It never changes a jump, clock period or wire delay.

An old bay still has its original walls. To open it up, use **Save As**, then **Map → Expand this bay**. Existing parts keep their addresses. Selecting **Flag** on a bounded copy also expands it. Undo immediately to restore the former sheet. A new expanded file needs v1.3 or later.

| To do this | At the desk |
| --- | --- |
| Pan | Middle-drag or hold Ctrl or Command with the arrows. The small arrow buttons move by cells. |
| Zoom | Scroll over the point of interest or use + and −. |
| See everything | **F** or **Fit All**. **Shift+F** fits the selection. When the parts are too far apart, click a dot in the overview to return at editing scale. |
| Get home | **Home** goes to zero. **Shift+Home** finds Unit 06. On compact Mac keyboards use Fn+Left for Home. |
| Open the Address Map | **M** while editing, **F9** while editing or running a Workbench. **Esc** returns without moving. |
| Jump | **Map → Go To**, or Ctrl/Command+G. Enter a pair such as `-1000000,8`. |
| Inspect | **Find** or Ctrl/Command+F. Try `CLOCK`, a device ID or a name. Repeat a type search to cycle through matching devices. |
| Label a circuit | Select one device and choose **Map → Name**. Moving it moves the label. Deleting it leaves a bookmark at its last position. |
| Label a region | Select a rectangle of parts and choose **Map → Bookmark**. With no selection this marks the current cell. Give it a short description. |
| Visit or remove a label | Click the name, page with the arrows, or choose **Remove** and type the entry number. Undo can recover it. |
| Trace a wire | Select a chip or probe it while running. Use **Map → Source** for an incoming wire or **Output** for a recipient. Revisit the device and repeat to follow another connection. |

Names can use letters, digits, spaces and simple punctuation. They are stored with the creation. Clipboard copies get new identifiers and internal connections. Named locations stay with the original sheet. A region records its corners at the time of marking. On dense maps individual wires are omitted above 3,000 leads. The circuit remains active.

## Checkpoints and edges

* Place **Flag** in the walking cell immediately above steel or tape. Touching a different flag while grounded stores Unit 06, the card and tube, core positions, motion, switches, machine timing and circuit memory together. The latest flag replaces the previous one and starts a fresh rewind history.
* After a loss, recovery takes 27 ticks. Time spent and deaths still count. Moving back to a flag cannot multiply collectibles. **Z** rewinds within the current section. Hold **R** for 0.75 seconds to start again from the entrance and clear the flag. Release before the orange bar fills to keep the checkpoint. **Esc → Restart Bay** works immediately. Test At never earns a verification.
* Before a flag, normal rewind recovery applies. Exhausting the history in a very long drop returns Unit 06 to the entrance. Checkpoints are for the current attempt. They do not replace a saved campaign or editor recovery file.
* **Map → Fence** takes inclusive left, top, right and bottom edges, for example `-3,-20,34,52`. The sides and ceiling block movement. Dropping beyond the bottom causes a loss. Type **Clear** to remove this smaller fence. Circuitry outside it still ticks.
* **Fall Limit** sets a separate downward travel allowance between landings. It defaults to 64 cells and also protects loose cores. Use 4 to 4,000,000. A short limit is helpful for tall platforms. Set it above the longest intended drop.

## Send a pulse across the building

Choose **Deck Designer → Workbench → Coast to Coast**. Run with **F5**, click the switch at West 1, then choose **Map → East 1**. The distant counter is now enabled. The switch gates the clock through an AND gate, so a signal still needs the ordinary gate ticks. Follow a wire by clicking a device and opening Map. You can start a two-click wire, travel with the map and finish it on another bank.

![One bank of Clock District at Classic resolution](district.png)

**Clock District** has twelve named banks. Run, zoom in, select an output and press **I**. Open Map without pausing, travel and compare another pin with the earlier trace. Gold contacts send, blue contacts receive. Wire colours mark channels. A bright trace is high. H–V–H runs horizontally, then vertically, then horizontally. V–H–V reverses those axes. Crossings alone do not connect. Use a junction or a shared pin.

![Twelve distant banks and their connections in the live overview](index.png)

![Live signals on three probes in the wider workspace](bank.png)

[Open the full-size map](large.png) · [Circuit reference](LOGIC.md) · [Build and share a deck](DESIGNER.md)

## Reading Stats

**Stats** shows device and lead counts, target rate, the most recent controller step and software draw in microseconds, part and terrain index estimates, undo depth, recorded and available tape slots and occupied regions. A region here is a 32 × 32 group of cells containing at least one part or device anchor. Crossing wires alone add no regions. The step time includes input handling and may cover multiple circuit ticks at high speed. Memory readouts cover the named buffers. They exclude other allocations and OS overhead.

Each axis runs from −4,000,000 to +4,000,000 inclusive. Empty distance is inexpensive. Busy circuits, physical tiles, validation, snapshots, drawing, edits and file size still have costs. See [budgets and measurements](PERFORMANCE.md) and [the interchange specification](FORMAT.md). A slower machine can fall behind wall time. It still evaluates every logical step. An unverified creation can be saved and shared even if the [solver](SOLVER.md) reaches its limit.
