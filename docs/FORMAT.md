# P66 interchange format 1 · simulation 1

These are self-contained UTF-8 text files. No BOM, CR, tabs, trailing spaces, comments, embedded scripts, resource names or external links are interpreted. Each record ends in a single LF, including the last. File size is at most 2,000,000 bytes. Decimal integers are unsigned, one to eight digits with no leading zeroes except the single digit 0. Use one ASCII space between fields. Names below in lower case are placeholders.

| Suffix | Kind | Contents |
| --- | --- | --- |
| .p66bay | BAY | One bay |
| .p66deck | DECK | One ordered collection of 1–12 bays |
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

The version fields are file format and simulation respectively. Readers reject unknown versions and kinds. Use resume 1 for interchange. LOCAL uses a one-based resume entry from 1 through count. Only DECK and local campaigns have collection 1. A single bay uses count 1 and collection 0.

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
width wall next_serial part_count
[serial kind x y span direction travel duration repeated part_count times]
[creator route]
[computer route]
[only LOCAL: best_ticks tube_banked]
[only LOCAL: player route]
```

**Width** is 32–64 tiles. The editor steps by four. Wall is 1–4. Next serial is 1–99,999,999. Each part has a distinct positive serial below next_serial, local to this bay. Retain record order, which resolves simulation ties. At most 944 parts fit. Coordinates start at zero with x increasing right, y increasing down. The visible working rows are 2 through 15. X ranges from zero through width minus one. These coordinates are tile positions, including the tile occupied by a character's feet. The game places the bottom of the character at the lower edge of that tile.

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

Each route occupies a single line. Use the literal `UNVERIFIED` for an absent recording. Otherwise write the following.

```text
DIRECT CREATOR layout_check inputs
REPLAY COMPUTER layout_check inputs
```

The first field is DIRECT for an original run or REPLAY for an earlier run checked after revision. The second field is CREATOR in the first slot, COMPUTER in the second and PLAYER in the private third slot. A RUN carrying the player's own recording uses DIRECT PLAYER in the first slot with UNVERIFIED in the second. Import treats this as a rechecked human recording. No imported record awards a personal best. LOCAL adds best_ticks from 0 to 99,999,999 (zero means no clear) and tube_banked 0 or 1. Export discards these fields and campaign resume position.

Each of the 1–36,000 uppercase hexadecimal input digits advances one 60 Hz tick. In bits 0–1, 0 is left, 1 neutral and 2 right. Add 4 for jump and 8 for a rail exchange pulse. F alone means rewind three saved frames. 3, 7 and B are invalid. Example `22661` walks right for two ticks, jumps right for two and releases movement. Automatic recovery and the elapsed clock use ordinary gameplay rules. The first win must be on the final tick. Each included route is replayed from reset and must succeed. The reader recomputes tube collection. An invalid route rejects that file, leaving existing slots untouched.

For either check word start with h = 66. For each unsigned byte b in order compute `h = (257 * h + b) mod 2147483647` using a wide accumulator. Store the result in decimal. layout_check covers the width line and all part lines including their LFs. whole_check covers everything through the LF immediately before END. A check word detects accidental damage. It cannot certify authorship. The independent simulation is the test of completion.

## Compatibility

The writer and bounded reader live in [format.f90](../src/format.f90). Run `make test` to generate a working `build/interchange.p66bay`. Use `./build/designer --receive path.p66bay` to check that test fixture on another computer.

Format 1 has no explicit programmable wiring, creation category or extra properties. A future reader can assign the existing puzzle completion rule to format 1. A new schema can refer to stable bay-local serials and typed endpoints and version its properties. Retain the format 1 decoder. Change simulation version when input semantics or deterministic state change. New mutable state must join snapshot, rewind, replay and search tests before use.
