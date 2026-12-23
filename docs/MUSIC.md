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
| ![Unit 06 between a clock, reader, instrument and two signal lamps](music/walk.png) | ![Stereo meters and the Reader FX switch below the three volume controls](music/meters.png) |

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

![Four parts of the Mutopia Canon, with note counts, pitch ranges and live activity bars](music/studio.png)

### Pick the players

1. In **Parts**, press **None**, then turn on a single row with **Include**. Try **Play**. Bring the other instruments in one at a time. **All** restores every row and clears the track and channel filters. The single arrows select a part, the double arrows turn four rows at a time.
2. A part is a track, channel and programme, with drum groups on channel 10. One format 0 track can supply several rows. The programme number is one-based. The label is an abbreviated [General MIDI](https://midi.org/general-midi-level-1) suggestion. Track names may be shortened. A tempo-only track has no sounding row. The note count and range refer to the source, and the small bars show sounding activity.
3. Choose a row, then **Edit Part**. Include or drop the entire track or channel here. Choose the rack preset before fine-tuning **Level**, **Pan** and **Shift** in semitones. **Voice Settings** gives access to the full synthesiser and audition keys. Back keeps your settings for every harmony lane of that part. **Machine** can narrow the included rows to one track and one channel and shift them all together.

### Rehearse a difficult passage

**Space** toggles play and pause. **Home** restarts. Click or drag the time strip, use **−1s** and **+1s**, or hold Shift with those buttons to move one tick. Activating the strip with a controller or Enter steps forward by a sixteenth of the programme. The bars show attacks, so a long sustained note can cross an empty patch. The two clocks show elapsed and remaining time on the punched grid.

Set **In**, move forward, set **Out** and turn on **Loop**. Out is the first tick omitted. Turn Loop off before seeking outside the marked passage. **Stop** returns to the beginning of the active region and cancels the single-part preview. **Hear One** restarts with only the selected part, ignoring mute and solo. **Hear All** returns to the mix. Neither the marked loop nor Hear One is punched into the machine.

A first jump far into a score can take time. **Seek** shows the position reached while the engine silently reconstructs the notes, releases and echoes. Try a shorter passage while arranging. The studio and the built machine both use **Local Machines**. Check the Mixer if the meters move but you hear silence.

When you press **F5** in Workbench, the readers still step and exchange cards, even with every part muted. By default you hear the instruments without those feed clicks. If you enjoy the mechanical rhythm, turn on **Music Hall → Mixer → Reader FX**. This is a personal listening choice. Sharing the board leaves it up to the next operator. The switch affects card and tape readers wired to instruments. Other machinery, jams and normal gameplay keep their effects.

### Balance the mix

| Mixing the title machine | Soloing the cello on an imported score |
| --- | --- |
| ![Changing the piano fader and switching character in the Music Hall](music/console.gif) | ![The leftmost strip soloed on the Clear setting](music/solo.png) |

Choose **Mixing Desk** in the studio, or **Music Hall → Mixer → Open Mixing Desk** for a running room. The arrows beside the strip numbers move by four. The studio groups a part's harmony lanes. A finished machine gives every physical rack its own strip. In an idle Workbench, select a rack and choose **Sound → Mixing Desk** to edit the board offline. Return to the board and press F5 to hear it.

* Drag the fader or use **−** and **+** for levels 0–31. The arrows beside **P** move the sound across the stereo field. P0 is central. The upper arrows recall a new instrument and its preset level. A strip meter follows the strongest individual voice. The master shows the stereo peak after rack effects and before the game's volume controls. **Clip** stays lit for half a second after an overload at the input to the peak guard.
* **Mute** leaves the rack and paper in place. **Solo** isolates one or more racks. Mute takes precedence. For a temporary check, use Hear One or the original On Air controls. Turn a row **Off** in Parts to leave it out of the build altogether.
* **Reset** recalls the strip's preset gain, restores its starting pan in the studio or centres it in the Hall, and clears mute and solo. **Reset Mix** does that across the desk and restores the master. Neither discards your instrument choices.
* **Vintage 1.7** keeps the original sound. Change to **Clear 1.8** to soften high partials, give busy releases more space and limit large peaks. Try both with the same passage. Switching character or instrument can sound a fresh attack on held notes.
* In the Hall, **Save Mix** asks before replacing the personal copy assigned to this room. Save before restarting or changing the programme. **Edit a Copy** lets you export the complete machine. Studio settings travel with **Build Machine**. Bare paper carries only holes.

### Read the machine bill

![Automatic clock selection for a four-part Canon, with timing errors and the stock estimate](music/bill.png)

Choose **Machine** before building. Start with **Automatic** and leave **Speed** at **100%** to keep the source tempo. The studio calculates the timing again when you change parts, filters, medium or speed. A faster feed uses more columns for the same passage. Both the preview and the board read those new holes.

| Mode | How the studio chooses a clock |
| --- | --- |
| **Automatic** | Finds the most accurate feasible timing. If several grids sound the same in time, it takes the one using the least stock. |
| **Economy** | Minimises stock, even if separate starts coincide or short gates stretch. Check the error figures and listen before committing. |
| **Precision** | Uses the same accuracy priorities as Automatic. On a tie, picks the finest grid for later editing. |
| **Manual** | Recalls your chosen period for this import. Starts at the original five ticks. The arrows beside **Ticks** switch to Manual and move one step from the displayed value. |

**Try it with the illustrated score.** The imported Canon above uses 372 cards across four readers. Each last card has 76 blank columns. At two ticks per column, all four readers spend the same 2.53 seconds crossing those blanks together. Switch to **Tape** and compare the end of the loop. The factory Canon in Rooms uses its own fixed grid and 180 cards.

**Grid** shows milliseconds per column. **Start error** estimates average and largest absolute shifts against the tempo map. **Release avg** measures the ends of the punched gates, before the instrument envelope. **Merged times** counts distinct start times sharing a column. The attacks still get separate contacts. **Stretched** counts gates lengthened to the one-column minimum. **Pad cols** are the extra columns on each reader's last card. Select **Details** for the original tempo, routing, dimensions and conversion warnings. Select **Timing** to return.

**Ticks** sets the time per column. Smaller numbers give finer timing and use more paper. **Speed** changes the length in columns. **Cycle** repeats the whole machine. **Stop** ends the feed. Card scores fill complete cards, which can leave trailing silence. Tape loses velocity and may need extra readers for consecutive attacks. One tick is 1/60 second.

An accurate grid need not be the fastest grid. At 100 BPM a quarter note lasts 36 simulation ticks. Sixteenths fall every nine ticks, so a three-tick reader lands on every one. A five-tick reader has to move some attacks earlier or later.

Preview and construction round each position on the same grid. Rounding one attack does not push all later attacks along. A repeated deck can still lose sync with the original because the cycle includes the blank end of the last card. Try **Tape** for a loop without whole-card padding. It still rounds to whole columns. To change the grid, re-import and build a separate copy. Turning a clock on a board that is already punched changes the speed of all its notes.

**Peak** counts simultaneous punched gates before mute and solo. Each bank admits 128 held voices, plus up to 48 release tails. Stock bytes count the punched material. Board dimensions bound the occupied cells including the clock, lamps and racks. Extra memory is needed for preview, wiring, history and the editable board.

**Rounded** counts notes with an adjusted start or end. Every short note gets at least one column. **Clamped** counts pitches limited to 0–127 after shifting. End fixes include dangling notes and unmatched releases. Pitch bends, unrecognised controllers and system-exclusive data do not drive the machine. Volume and pan are sampled on attack. The sustain pedal extends pitched gates. Tempo changes are folded into the grid.

**Build Machine** constructs the wiring and stock. Large jobs require a second press. From an existing board, paste the assembly into free space. From the title you get an editable Workbench. Save the result there. Build and cancellation discard the temporary MIDI data. Removing the original file has no effect.

The studio compares periods from 2 to 120 ticks. At the fastest setting the machinery advances 30 columns per second. Notes closer together may still overlap on the grid. The stock allowance is shared across the readers. A grid that exceeds a resource limit is excluded. If none fit, reduce the selection. A Manual request that cannot fit reports an error and leaves the period alone.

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
