# P66 interchange · formats 1–6

These are self-contained UTF-8 text files. No BOM, CR, tabs, trailing spaces, comments, embedded scripts, resource names or external links are interpreted. Each record ends in a single LF, including the last. File size is at most 2,000,000 bytes for format 1 or 32,000,000 bytes for formats 2–6. Except for the signed fields in formats 3–6, decimal integers are unsigned, one to eight digits with no leading zeroes except the single digit 0. Format 6 also permits a nine-digit Initial word on device 53. Use one ASCII space between fields. Names below in lower case are placeholders.

| Suffix | Kind | Contents |
| --- | --- | --- |
| .p66bay | BAY | One bay or standalone Workbench |
| .p66deck | DECK | One ordered collection of 1–12 bays |
| .p66paper | PAPER | One stack or tape. See [stock encoding](#stock-encoding) below. |
| .p66run | RUN | One bay with at least one recorded completion |
| .p66 | LOCAL | Private library record, never accepted as interchange |

## Record order

```text
P66 kind 1 1
count resume collection
[collection caption when collection = 1]
[bay repeated count times]
END whole_check
```

The version fields are file format and simulation respectively. For format 2 substitute `P66 kind 2 2` for the first line. For format 3 use `P66 kind 3 3`. Format 4 uses `P66 kind 4 4`, format 5 uses `P66 kind 5 5` and format 6 uses `P66 kind 6 6`. Standalone PAPER has its own envelope below. Readers reject unknown versions and kinds. Use resume 1 for interchange. LOCAL uses a one-based resume entry from 1 through count. Only DECK and local campaigns have collection 1. A single bay uses count 1 and collection 0.

Each caption contains five separate lines in this order.

1. Title, 1–48 bytes.
2. Creator, 0–48 bytes. Empty means anonymous.
3. Description, 0–120 bytes.
4. Tags, 0–48 bytes, free text.
5. Difficulty as an integer from 1 to 5.

The four text lines allow printable ASCII and valid Unicode from U+00A0 upwards except surrogates, U+2028–U+202E and U+2066–U+2069. Overlong sequences, C0/C1 controls and code points above U+10FFFF are invalid. Empty fields still have their LF. No canonical Unicode normalisation is applied.

Each bay consists of the following records.

```text
[bay caption]
[formats 3–4, address section below]
width wall next_serial part_count
[serial kind x y span direction travel duration repeated part_count times]
[formats 2–6, circuit section below]
[format 4 only, starting stock section below]
[creator route]
[computer route]
[only LOCAL: best_ticks tube_banked]
[only LOCAL: player route]
```

For **bounded bays**, width is 32–64 tiles. The editor steps by four. Wall is 1–4. Next serial is 1–99,999,999. Each part has a distinct positive serial below next_serial, local to this bay. Retain record order, which resolves simulation ties. At most 944 parts fit. Coordinates start at zero with x increasing right, y increasing down. The visible working rows are 2 through 15. X ranges from zero through width minus one. These coordinates are tile positions, including the tile occupied by a character's feet. The game places the bottom of the character at the lower edge of that tile.

| Kind | Component | Maximum | Properties |
| --- | --- | ---: | --- |
| 1–5 | Steel, rail A, rail B, right tape, left tape in that order | 896 each | One record per tile |
| 6, 7, 8, 9 | Unit 06, OUT, card, optional tube | 1 each | y ≤ 14 |
| 10, 11, 12 | Core, socket, relay | 2 each | y ≤ 14 |
| 13 | Vertical beam | 3 | Span 1–14, y + span ≤ 16 |
| 14 | Shuttle | 2 | See below |
| 15, 16 | Pilot lamp, reel | 16 each | Visual only |

Default fields are span 1, direction 1, travel 0 and duration 90. All fields are mandatory. Only beams and shuttles may vary span. Only shuttles may vary the other three. Shuttle span is 1–8 tiles. Directions 1–4 mean right, up, left, down. Travel is 1–40 tiles. Both ends of the entire platform must fit horizontally and both y positions must be 3–15. Duration is 15–600 ticks for a one-way trip and must be at least four times travel.

A draft may be incomplete. The normal play check also requires one start over steel or tape, one door, one card, matching core and socket counts and a relay if there are beams. Physical footprints must be disjoint at placement. A shuttle's far end cannot occupy the start. Decorations do not collide. Existing connections are implicit. The card enables rail switching, all relays jointly control all beams and the exit, and any core fits a free socket. None of these checks establishes a route.

## Routes and integrity

In formats 1–3 each route occupies a single line. Format 4 adds transaction records where required. Use the literal `UNVERIFIED` for an absent recording. Otherwise write the following.

```text
DIRECT CREATOR layout_check inputs
REPLAY COMPUTER layout_check inputs
```

The first field is DIRECT for an original run or REPLAY for an earlier run checked after revision. The second field is CREATOR in the first slot, COMPUTER in the second and PLAYER in the private third slot. A RUN carrying the player's own recording uses DIRECT PLAYER in the first slot with UNVERIFIED in the second. Import treats this as a rechecked human recording. No imported record awards a personal best. LOCAL adds best_ticks from 0 to 99,999,999 (zero means no clear) and tube_banked 0 or 1. Export discards these fields and campaign resume position.

Each of the 1–36,000 uppercase hexadecimal input digits advances one 60 Hz tick. In bits 0–1, 0 is left, 1 neutral and 2 right. Add 4 for jump and 8 for a rail exchange pulse. In simulations 2–4 that same pulse operates in-range switches and buttons before motion. F alone means rewind three saved frames. In versions 1–3, 3, 7 and B are invalid. In version 4, 3 records a hand operation instead of a physics tick. Example `22661` walks right for two ticks, jumps right for two and releases movement. Automatic recovery and the elapsed clock use ordinary gameplay rules. The first win must be on the final tick. Each included route is replayed from reset and must succeed. The reader recomputes tube collection. An invalid route rejects that file, leaving existing slots untouched.

For either check word start with h = 66. For each unsigned byte b in order compute `h = (257 * h + b) mod 2147483647` using a wide accumulator. Store the result in decimal. layout_check covers the address section if present, the width line, all physical part lines and the entire circuit section, including their LFs. whole_check covers everything through the LF immediately before END. A check word detects accidental damage. It cannot certify authorship. The independent simulation is the test of completion.

## Compatibility

The writer and bounded reader live in [format.f90](../src/format.f90). Run `make test` to generate a working `build/interchange.p66bay`. Use `./build/designer --receive path.p66bay` to check that test fixture on another computer.

Check [format 4](#format-4--paper-programming) first. Otherwise the writer uses pair 3 3 if any member is expanded. For entirely bounded volumes it uses version pair 1 1 when there is no circuitry or Workbench. This includes unchanged v1.1 creations. Pair 2 2 applies to every bay in a bounded wired volume, including unwired members. Older readers cannot read pair 2 2. A change to circuit semantics requires an explicit simulation version decision. Unknown records are rejected.

## Circuit section for formats 2 and 3

Insert these lines immediately after the last physical part, before the routes. There are no literal brackets or marker words.

```text
bench next_id components wires columns rows
[id kind x y rotation argument duty initial repeated components times]
[source output destination input channel bend repeated wires times]
```

* **bench** is 0 for a puzzle and 1 for a standalone, scoreless Workbench. A Workbench is allowed only in a single BAY or non-collection LOCAL record. Write UNVERIFIED in route slots and zero for records. The physical start, card, tube and exit are optional. Live state, display settings and probes are never imported.
* **next_id** is 1–99,999,999. Circuit IDs are unique positive integers below it in a separate namespace from physical serials. Exactly one component may occupy a circuit cell. Orientation 0, 1, 2, 3 means east, south, west, north. Only directional strips depend on rotation for sensing or harm.
* **columns** is 0 to inherit physical width or 32–4,096. For bounded boards use the larger of physical width and columns. **rows** is 14–4,096. In bounded mode coordinates obey 0 ≤ x < effective width and 2 ≤ y < 2 + rows. Puzzles require columns 0, rows 14 and at most 896 components and 4,096 wires. Devices 31–35 must lie inside the physical grid. A Workbench can encode up to 131,072 devices and 524,288 wires, subject to the [local safety budget](PERFORMANCE.md). The reader checks size, references, allocations and constraints before accepting a creation.
* **kind** is the integer in the [component table](LOGIC.md). **argument** defaults to 1 for devices without parameters and must be 1 for them. Use 2–4 inputs for 1, 2, 4–7, a 1–4 bit width for 18, 1–60 ticks for 12, 2–3,600 ticks for 13, 1–3,600 ticks for 14–15, 1–64 tiles for 29, 30, 36 and 80–1,600 Hz for 42. **duty** is 1 except for clocks where it ranges from 1 through period minus one. **initial** is 0 or 1 for 1–11 and 21, the initial phase from 0 through period minus one for 13, a representable unsigned value for 18 and zero elsewhere. The constant HIGH source is always energised at reset.
* **source** and **destination** refer to circuit IDs. Output and input are one-based. Ordinary producers have one output. Counters have one per bit, least significant first. Devices 31–43 have none. Sources 19–30 have no inputs. Variable gates take their argument count. Devices 9, 10, 12, 14, 15, 18 and 35 take two inputs. Devices 11 and 39 take three. Devices 40 and 41 take four. Remaining devices take one. A junction short-circuits its single input and output. Multiple sources on a terminal resolve by Boolean OR. Loops are legal.
* **channel** is 1–4. **bend** is 0 for horizontal first and 1 for vertical first. Only explicit terminal connections determine electrical behaviour. Recalculate both check words even for cosmetic routing changes. Reordering the wire list does not change the circuit.
* In formats 1–3 the recording alphabet carries controller inputs only. A Workbench interaction is never a proof. Route replay always resets the simulation from the file's exact configuration. Never infer a valid completion from a checksum or an origin label.

For a complete small interchange fixture run `make test`, then inspect `build/oscillator.p66bay`. The companion `build/logic-works.p66deck` contains all eight wired challenges, including their recorded demonstrations. Use `./build/logic --receive build/oscillator.p66bay` for an independent oscillator and counter check.

## Format 3 · extended coordinates and checkpoints

Use `P66 kind 3 3`. Write this block in **every** bay immediately after its five caption lines and before the width line. Keep the physical and circuit sections in their previous order, even with zero devices.

```text
expanded left top right bottom fall_limit note_count
[x y x2 y2 device_id]
[name]
```

The two bracketed records repeat together for each note. The brackets are explanatory. The layout check begins at the first byte of the expanded line, includes the labels and ends after the last LF of the circuit section. Recompute it when editing labels. The game retains the existing input tape across a label edit because labels do not affect gameplay.

* **expanded** is 0 or 1. For a bounded member use exactly `0 -4000000 -4000000 4000000 4000000 64 0` and retain all legacy constraints. For an expanded member, the old width, columns and rows fields remain valid hints. They do not limit placements.
* **Coordinates** are decimal cells. Signed fields are the four fence coordinates, four note coordinates, and X and Y of both part and circuit records. Only those fields may use a minus sign. No plus sign, leading zeroes or negative zero. Each coordinate must be in [−4000000, 4000000]. Left must precede right and top must precede bottom. The fence is inclusive. The fall allowance is 4–4000000 cells, default 64.
* **Notes** number 0–4096. A name is a non-empty printable text line of at most 24 UTF-8 bytes. Device ID 0 marks the rectangle between the two positions, with equal corners denoting a point. A positive ID must identify an existing device. The device position takes precedence on navigation.
* **Parts** use the existing eight integers. Kind 19 is a checkpoint occupying one cell with span 1, direction 1, travel 0 and duration 90. Kinds 17 and 18 are tools and cannot appear. A playable flag needs steel or tape below it. Physical records can total 262,144 subject to the local budget. Terrain kinds 1–5 and flags share this total. Retain the other per-kind quotas. Shuttle travel and beam endpoints must fit in the address range. Gameplay parts must fit inside a chosen fence. A draft may require repairs.
* Expanded puzzles and Workbenches allow up to 131,072 components and 524,288 wires under the local budget. Components use their old kinds, IDs, terminals, channels, parameters and synchronous semantics. The limit of 32,000,000 bytes applies to the whole volume, including all recordings and labels. See [resource budgets](PERFORMANCE.md).
* Simulation 3 adds signed floor conversion, open edges, fall recovery and banked flags. Entering a different flag cell with Unit 06 grounded, alive and still playing banks the state after that tick and clears the rewind ring. The cell uses the centre of the feet, one fixed-point unit above the bottom edge. Death restores that state after 27 recovery ticks. Elapsed input time keeps advancing. The input alphabet and requirement to independently finish on the last tick are unchanged.

Generate a reference file with `make build/world && ./build/world`. The resulting `build/facilities.p66deck` contains both playable tours and their recordings. On a second build use `./build/world --receive path/to/facilities.p66deck` to replay and compare the canonical encoding.

## Format 4 · Paper Programming

Use `P66 kind 4 4` for the entire volume if a bay has paper machinery, starting stock or a new recording on a vertical lift. Use the same address and circuit sections as format 3, even in bounded bays. After each bay's wires insert the following records **inside** its layout check.

```text
batch_count
owner lane
stock
```

Repeat the last two lines once per occupied location. No empty batches. Owner 0 means a one-based inventory pocket up to 32,768. Other owners are stable machine IDs. Lanes 1, 2 and 3 mean input, head and output. Stores, keypunches and supplies accept only 1. A head holds one card or one tape. Stores and keypunches accept either kind. Match the media type elsewhere. Duplicate locations and dangling references are invalid. Limit the count to three times the circuit device count plus 32,768 and the sum of payload lengths plus 96 per batch to 12,000,000 bytes per bay. The whole file still fits in 32,000,000 bytes.

### Stock encoding

Write one ASCII digit (1 cards, 2 open reel, 3 loop), then upper-case hexadecimal with two digits per byte, most significant digit first. The first 24 decoded bytes are the stack or reel name. All names and labels are space-padded printable UTF-8 fields. The remaining length determines the count.

* Cards are 160 bytes each, in feed order, from 1 to 32,768 cards. Bytes 1–80 hold bits 0–7 of columns 1–80. Bytes 81–120 hold bits 8–11 in pairs. Odd columns occupy the low nibble, even columns the high nibble. Bits 0–11 mean rows 12, 11, 0, 1 through 9. Bytes 121–136 hold the card name and 137–160 its label.
* Tape is 1–1,048,575 bytes in transport order. Bit 0 is the top row and bit 7 the bottom. Sprocket holes are decorative.
* Standalone `.p66paper` uses exactly three LF-terminated lines. Write `P66 PAPER 1`, then one stock record, then `END whole_check`. Use the ordinary check word over the preceding two lines including both LFs. The reader rejects a file over 10,485,860 bytes.

### Machinery

IDs 45–52 use the [machine table and clock rules](PAPER.md#machine-reference). Argument is 1–3,600, duty is 1. The argument sets the drive period (1 for external control) or the blank tape length for a tape supply. Initial bit 0 locks hand access. Bit 1 enables hand punching on a transport or unlimited stock on a supply. For 45–48 the remaining bits encode the zero-based starting head offset, within the medium when loaded. The maximum is 79 for cards and 1,048,574 for tape. Other devices in this group have no offset.

Signal channels 1–4 keep their existing meaning. Channel 5 is a physical chute. Use output 1 for A or 2 for B, input 1, bend 0 or 1. Each outlet permits one chute. Both endpoints must be paper devices. Widths must agree unless one end is a store or keypunch. Normal electrical wires can still use those same pin numbers. Readers expose 12 or 8 data rows followed by eight status outputs. Punches and stores reserve row pins, with status in the same positions. Supplies use their medium's width. The store and keypunch reserve twelve.

### Recordings

Input digit `3` is a hand transaction. Immediately after that route line store two LF-terminated lines for each such digit in order, before the next route or score. The first holds six unsigned integers `op a b row col value`. The second holds up to 24 bytes of printable text and may be empty. A successful operation records a frame and consumes a unit of elapsed time. Machinery and gravity wait. The usual 36,000-input limit, proximity, locks, stock, reachability and completion checks still apply.

For these commands only, use one-based tray slots `3 × (device record index − 1) + lane` and pockets `3 × device count + pocket`. Device index counts all circuit records in file order. Use the primary slot for an unused second slot. Unused numeric payload fields can be zero.

| Op | Meaning |
| --- | --- |
| 1 | Punch mask `value` in item `row` at `col` of A. For tape use item 1. |
| 2 | Transfer A to empty B. |
| 3 | Split A after position `col` into empty B. For cards, value 1 instead extracts card `col` alone. |
| 4 | Insert B after `col` items of A, including 0 for prepend. Empty B. |
| 5, 6 | Reverse a stack, or move card `row` to position `col`. |
| 7, 8 | Toggle loop closure, or discard A. |
| 9, 10, 11 | Rename A, set card `row` label, or set that card's 16-byte name. |
| 12 | Draw a fresh item into pocket A from unlimited supply B. `col` is 1 card or the configured reel length, `value` is the stock form. |
| 13 | Creative eraser only. Invalid in a solution. |
| 14–18 | Home, Load, Eject, Step, Fire on A's transport. |

Formats 1–3 always use pre-v1.5 contact timing **for recorded vertical lift runs only**. In format 4 a preserved route from one of those files has `V14 ` immediately before DIRECT or REPLAY. The prefix is valid only with a vertical lift and without paper machinery or stock. All new runs and live play use the corrected sweep. An old movie can share a deck with a newer one. See [the landing experiment](LANDINGS.md).

The reference codec is in [format.f90](../src/format.f90) and [paper_format.inc](../src/paper_format.inc). Generate test files with `./build/paper --send programmes.p66deck stack.p66paper`.

## Format 5 · Music Hall

Unless the mix needs format 6, use `P66 kind 5 5` when any bay has a Synth Rack or a reader with a non-default feed mode. The body is format 4, including its paper and recorded input rules. Paper-only interchange keeps the existing .p66paper format. Older readers can reject the new heading without misinterpreting the machine. No MIDI block, sample reference or special musical stock exists.

* Readers 45 and 47 accept duty 1 (manual), 2 (next), or 3 (cycle). Only Step edges use the new exchange behaviour. Other transports retain duty 1.
* Device 53 has 12 inputs, no outputs and a 12-bit contact word in snapshots. All coordinates, links, control order and ID rules still apply. The following tables describe unsigned fields, least significant first. Subtract one from argument and duty before extracting bits. Initial is already zero-based.
* The integer codes are stable. Display names and labels play no part in decoding.

| Word | Fields in increasing bit order, with widths |
| --- | --- |
| Argument − 1 | root pitch 7, decoder 2, preset 5, waveform 4, filter 4, detune 4 |
| Duty − 1 | gain 5, pan 5, delay 4, vibrato 4, pulse width 4, room 4 |
| Initial | attack 5, decay 5, sustain 5, release 5 |

Argument and duty each range from 1 to 67,108,864. Initial ranges from 0 to 1,048,575. Presets 0–17 follow the ordering of `voice_name` in [logic.f90](../src/logic.f90). Waveforms 0–9 are sine, triangle, pulse, saw, drawbars, phase modulation, strings, noise, bass drum and snare. The preset is a label for the starting values. Load the stored fields even if they differ from those defaults.

Decoders 0–3 select Chromatic, Scale, Card Code and Tape Code. See [hole patterns and timing](MUSIC.md#what-a-column-means). The pitch and gate bits are interpreted by the receiving device. A lamp connected to the same lead still sees a Boolean signal.

## Format 6 · Mixing Desk

The layout and validation rules follow format 5. Write `P66 kind 6 6` if any rack uses one of the additional bits below. The new maximum rack Initial word is 268,435,455. Readers of formats 1–5 must reject these extra bits. The separate PAPER format is unchanged.

| Initial bits, zero-based | Meaning |
| --- | --- |
| 0–19 | Envelope fields as in format 5 |
| 20 | Mute this rack |
| 21 | Solo this rack within its machine |
| 22 | Clear character |
| 23–27 | Master attenuation, equal to 31 minus the master fader |

Zero high bits mean Vintage and unity master gain. Rack gain and pan retain their existing positions in Duty. Master and character controls write every strip. Copying a rack carries its own settings. In a mixed assembly the first displayed strip supplies the initial master and character readouts. The next global adjustment sets all racks together. Mute and solo change which voices reach the audio bus. The readers, lamps and signal contacts continue to run. The press discards its navigation state, source path, single-part audition and marked rehearsal interval.
