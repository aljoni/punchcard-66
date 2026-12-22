# Music Hall · field manual

Press **H** at the title or choose **Music Hall**. The title music keeps playing. Watch the orange stripe move across a card. At column 80, the reader takes the next card from its queue. Follow a row of holes across that change and you can hear a note held through a card exchange.

![Live contacts, reader queue and waveform for Gymnopédie No. 1](music/room1.png)

## Find the sound

* **On Air** shows the active machine. The left and right arrows below the gate lamps step through its instruments. **Solo** lets you hear one rack. **Mute** removes one rack. Each replaces the previous selection. **Pause** holds the clock and lets notes die away. **Restart** reloads the starting stock.
* **Walk Floor** places Unit 06 beside the actual devices, arranged in an aisle in component order. Walk with **A** and **D** or the two walk buttons. **E** operates a switch or button, isolates an instrument or follows the first outgoing lead. The coordinates locate the device on the full circuit board.
* **Rooms** has two sets of arrows. The upper pair selects when to play the music. The lower pair tries another machine. **Use Here** keeps it. Leave without choosing Use Here to abandon a preview.
* **Mixer** adjusts background music, game effects and local instruments separately. Music Off turns the background down to zero. Sound Off mutes everything. The level bars at the bottom follow the mixed samples.
* **Guide** includes a short lesson and music credits.

| Follow a clock to its reader | Listen to the mix |
| --- | --- |
| ![Unit 06 between a clock, reader, instrument and two signal lamps](music/walk.png) | ![Four sounding voices with independent faders](music/meters.png) |

Use a mouse, Tab and Shift+Tab, arrow keys and Enter, or the [controller](CONTROLLER.md). With default bindings, **RB** enters the Hall from the title. D-pad moves focus, south selects, east goes back and the triggers cycle through controls. From Workbench use the panel controls to reach Music Hall or Sound. The controller filename keyboard reads from `decks/exchange` in your data folder. Include the extension. In live gameplay **H** still shows a solution.

## First circuit · ring a bell

1. Find **Call Bell** with the lower arrows in Rooms. Choose **Edit a Copy** and press **F5**. Click the switch, then switch it off. On the controller use the same live cursor and operate action as any other switch.
2. Return to editing. Select the Synth Rack and choose **Sound**. Try **Glass Bell**, **Felt Piano** and **Silk Strings**. Touch a keyboard key to audition the timbre. The keys audition chromatic pitches even when the rack reads a binary code.
3. To make this from scratch, start a new Workbench. Place a **Switch** from Inputs and **Synth Rack** from Outputs. Wire the switch output to rack input 1 and run. A button gives a short gate instead. A sensor in a playable bay works too.
4. Try **Octave Keys**. Eight buttons feed one instrument. Set **Read As** to Scale, root 60. The keys now run from C to the C above it. A manual switch held high sustains a note on a sustaining patch. A bell fades on its own.

![The rack's sixteen controls and audition keyboard](music/sound.png)

**Instrument** recalls a complete preset. Set it first, then customise it. **Wave** chooses the source, from smooth sine to pulse, saw, drawbars, phase modulation, strings or percussion. **Pulse Width** also colours phase modulation. **Filter** opens a low-pass filter as you turn it up. **Detune** separates the paired oscillators on patches that use them. **Vibrato** varies pitch. **Gain**, **Pan**, **Echo** and **Room** control level, stereo placement, repeats and space.

The envelope starts at the leading edge of a gate. **Attack** sets the rise time, **Decay** the approach to **Sustain**, and **Release** the fade after the gate falls. A long attack can hide a short pulse. Start with small changes and audition frequently. Keep a copy before trying another preset.

## Punch a melody and light the lamps

Open **Card Carousel**. Its clock, reader, rack and lamps are ordinary [circuit devices](LOGIC.md). The [paper desk](PAPER.md) works exactly as in a puzzle.

1. Choose Edit a Copy. Select the reader, then **B Stock**. Select the head and open the keypunch. In the editor you can erase a hole as well as punch it. For a fresh card, start with blank card stock in the head.
2. Count contacts from the top, starting at 1. On a Scale rack with root 60, punch contact 1 in column 1, contact 3 in column 3, contact 5 in column 5 and contacts 1, 3 and 5 together in column 7. Leave even columns clear. That gives C, E, G and a C major chord.
3. Return to the board and run. Check the corresponding lamps. Remove a lead to a rack input and the lamp can still light while the note vanishes. Undo restores the connection.
4. Change clock period from 10 ticks to 5 to double the speed. Leave the high time at 1. To start several readers together, use one clock for all their **Step** inputs. Disable each reader's internal motor by setting its drive to **Edge**. For a full first column set the clock's starting phase to 1.
5. **Signal Garden** adds a counter and panels. **Night Platform** uses three tape loops. **The Drum Line** uses three readers to trigger kick, snare and hat. The original **Tape Organ** in Workbench → Paper Machines uses the older Buzzer and is still playable.

![Real holes feeding a music box, its contacts and the same lamps in the aisle](music/garden.gif)

### What a column means

| Rack setting | Wire each numbered reader output to the same input | How to articulate a note |
| --- | --- | --- |
| Chromatic | Pins 1–12 add 0 through 11 semitones to Root MIDI | Raise several pins for a chord. Lower a pin before striking it again. |
| Scale | Pins 1–12 add 0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19 | An eight-track tape covers one major octave. |
| Card Code | Pins 1–7 give a pitch in binary, least significant bit first. Pin 8 gates it. Pins 9–11 give intensity 0–7. Pin 12 is the strike bit. | Keep gate and pitch constant to sustain. Toggle the strike bit to repeat the same pitch. Intensity is (code + 1) / 8 at the attack. |
| Tape Code | Pins 1–7 and gate as above, at full intensity | Leave a gate-low interval between repeated notes. |

Each binary reader drives one note at a time. Add another rack and reader for harmony. Pitch 60 is middle C and 69 is concert A at 440 Hz. Binary pitch is shifted by Root MIDI minus 60. Pitches outside 0–127 are silent. A column with gate low is a rest even if the pitch bits are set. A blank card is silent. The binary signal lamps are bits, not twelve separate notes.

**Timing.** One tick is 1/60 second. A 10-tick period with four columns per crotchet gives 90 beats per minute. The general rule is 3,600 divided by period in ticks and then by columns per beat. Sequence faster or slower pulses with normal logic. Clocks and paper run anywhere on a board, even off screen.

### Longer programmes

Load the first card into the head and the remainder in order in the input tray. Give each part the same length, padding with blank columns or cards where necessary. Select the reader in editing mode to change its response to an external Step at the end.

* **Manual** retains the old end stop. Use Load, Home and Eject to build a custom transport.
* **Next** sends the finished card to the output and loads the next on that edge. The last one leaves an empty head.
* **Cycle** puts the completed card at the back of its own queue and reads the next. A single card returns home. A physical tape loop already wraps. Use the paper desk to cut or splice a reel.

A sustained binary note crosses a seam if the gate, pitch and strike bit match. A change on any of those can start a new note. Keep the periodic reader drive off when using this method. A blocked tray or exhausted journal can prevent a physical transfer. Inspect the machine's status contacts.

## Bring a MIDI score

Choose **Import MIDI** in the Hall. In Deck Designer, open the Hall from the circuit board or drop a .mid or .midi file onto the idle editor. You can also drop it at the title. With a gamepad copy the file into the exchange directory beforehand. Use music you have permission to adapt and share.

![MIDI press estimating the combined Mutopia edition with default settings](music/midi.png)

1. Inspect the source tempo, pulse resolution, duration, note range, peak, lanes and paper estimate. The default is all tracks and channels. Track names are shown as you select them. The control track may contain no notes.
2. Cycle **Edit Part** to see each track, channel and programme combination. The bottom line suggests a preset. **Voice Settings** opens this part's rack. Change the preset or any of its sound controls, audition it and return with Back. These edits apply to every harmony lane of that part. The reader code follows the medium. Different programmes on one channel can have different voices. Percussion on channel 10 is grouped by kit sound.
3. **Transpose** shifts pitches in semitones. **Ticks / Step** sets the grid. Smaller numbers give finer timing and consume more paper. **Speed %** changes the length in columns. Choose cards or tape and a loop or stop. Short notes get at least one column. A card score fills complete cards so the loop can have trailing silence.
4. Read the conversion report. **Rounded** counts notes with an adjusted start or end. **Clamped** counts transposed pitches limited to 0–127. End fixes include dangling notes and unmatched releases. Pitch bends, unrecognised controllers and system-exclusive data do not drive the machine. Volume and pan are sampled on attack, sustain extends gates, and tempo changes are folded into grid positions. Programme mappings approximate the original instruments. Tape sacrifices velocity. The imported score will sound different.
5. **Build Machine** constructs the wiring and stock. Large jobs require a second press. From an existing board, **Paste** the new assembly into free space. From the title you get an editable Workbench. Run it, follow signals and save. The MIDI data is discarded on build or cancellation. Removing the original file has no effect.

Standard MIDI 0 and 1 with positive PPQ are supported. Limits are 4 MiB, 128 tracks, 131,072 stored events, 32,768 notes, one hour, 256 reader lanes and an 11,000,000-byte column budget. Dense or very long works may need separate imports or a coarser grid. Format 2 and SMPTE time division are unsupported. See [the file reference](FORMAT.md) for interchange.

## Adopt, share and recover

| Choose the job and machine | Open a copy and run it |
| --- | --- |
| ![The Canon assigned to a room during a preview](music/assign.png) | ![Signal lamps and the music box running on an ordinary board](music/live.png) |

The factory choices are Gymnopédie for Title and Workbench, Canon for Campaign, Night Platform for Logic Works and Card Carousel for Paper. A change of context normally restarts the chosen machine. Visiting the current room keeps it running. Pausing a puzzle ducks the score. Rewinding restores local contacts and paper, while background time is independent. Running a Workbench with instruments quietens the soundtrack so you can hear your own rack.

Use **Save As** for a named library copy. Use **Export** for a complete .p66bay, or share just the stack or tape as .p66paper. To bring a factory machine into a level, visit the Hall from that level's circuit board, choose **Copy to Clipboard** and paste the assembly. To make a board the soundtrack, open it, visit **Music Hall → Rooms**, choose a context and confirm **Use Current Board**. This takes a snapshot of the design and starting stock. Subsequent edits need another assignment.

**Restore Room** and **Restore All** ask before returning to factory programmes. They leave personal files alone. **Personal Copy** previews the last board stored for a context. Use Here selects it again. Keep your named library creations as separate masters. A damaged or absent room falls back to the factory machine. See [data locations and backups](USER-DATA.md).

One background board runs at a time, with up to 4,096 components, 16,384 connections, 512 paper stations and 11 MB of stock including overhead. Unlimited supplies are excluded. No player body or platform drives the background board. Use clocks and ordinary logic. Limit each mix to 128 simultaneous gated notes. The engine keeps up to 48 additional release tails. Under overload the earliest instrument IDs and inputs have priority. There is no four-channel historical restriction.

## Music credits

Erik Satie's **Gymnopédie No. 1** is a new minute-long interpretation with a shortened form and new ending. Johann Pachelbel's **Canon per 3 Violini e Basso** is the complete [Mutopia edition maintained by Michael Fischer v. Mollard](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2047), adapted to electronic instruments and 180 cards under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Keep the [attribution and changes](../music/canon/README.md) with shared versions. The freely reusable edition and its card adaptation have separate terms from the game. No recorded audio is required.
