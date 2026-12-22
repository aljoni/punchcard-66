# Catching a moving platform

## A repeatable miss

In the released v1.4.0 simulation a rising shuttle could pass right through Unit 06's feet. In **Transfer Test** hold jump from the first tick without steering. This uses ordinary movement, gravity and a standard Deck Designer lift. Positive Y points down. World positions below count sixteenths of a pixel.

| Tick | Lift top | v1.4.0 feet | v1.5.0 feet |
| ---: | ---: | ---: | ---: |
| 27 | 2,880 | 2,828 | 2,828 |
| 28 | 2,864 | 2,856 | 2,856 |
| 29 | 2,848 | 2,888 | 2,848 |
| 30 | 2,832 | 2,924 | 2,832 |
| 31 | 2,816 | 2,964 | 2,816 |

At tick 28 the feet were half a pixel above the top. The shuttle rose one pixel. The old downward sweep began **below** the new top. It could only find supports between the old feet and their proposed destination, so the robot fell straight through.

The additional test compares two consecutive integer shuttle samples when the top is now above the old feet. To catch the robot, the previous top must have been at or below the feet, the resolved horizontal footprint must overlap, vertical motion must be non-upward and there must be space for the robot at the new top. A passenger already carried by the shuttle does not receive its displacement twice. The test uses the saved phase of a powered motor. No hitbox growth, grace interval or rounding to screen pixels is involved.

We kept the existing order of movement. The lift moves before the unassisted vertical fall. A trial using only simultaneous relative motion lost the descending-lift contact at tick 327 in *Bus Arbiter*. The released route depends on that contact. The final change adds the missing rising contact and retains the downward sweep against the newly arrived surface.

### What is visible

The robot occupies a 12 × 16 pixel rectangle centred on the feet. The helmet, aerial and extended limbs protrude. The reference for the top of the moving platform is the upper bright edge across its full width. The dark outline, underside and wheels do not support the robot. Both sprites use the same world-to-pixel conversion and camera offset. A footprint that only touches an end exactly is outside. One sixteenth of a pixel of overlap is inside. Grounding, collision and rewind use the unrounded coordinates.

## Rails are one-way

A striped A or B rail and a shuttle can be crossed from below. Descend onto a powered top to stand on it. Dotted rails cannot support a landing. Activating a rail while the feet are already below it does not push the robot up. Swap while standing on one and support disappears unless another surface is present. Adjacent steel and belts remain solid. Circuit-controlled solid bridges have their own occupancy interlock.

This behaviour is deliberate. The original *Return Address* route crosses an active rail upwards at ticks 338 and 507. *Flip Flop* does so six times. Solid undersides would obstruct existing puzzles. The Operator Guide and the in-bay hint now explain how to approach the rails.

## Try it

Run `make test` and import `build/transfer-test.p66bay` through Custom Decks. **H** repeats the exact timing from spawn. Press H again to try it yourself. Walk left under A, take the Key Card, hold jump and come down on A. Press E to drop, then Z to restore support. Steel at the left end of A provides a comparison. The tall lift to the right travels in the opposite direction at startup.

The [old fixture](../tests/v140/transfer-test.p66bay.txt) was recorded by compiling the same trial against v1.4.0. Copy it with the final `.txt` removed and import it separately. Watch H for the old miss. Play either copy directly for the new landing. The two demonstration runs finish in 286 and 289 ticks respectively, both with a tube. The [format](FORMAT.md#format-4--paper-programming) preserves both in a mixed deck. A change to the layout is rechecked under current rules.

### Developer checks

* `./build/landings --film` writes 68 uncompressed 512 × 288 BGR0 frames to `build/contact.bgr0`. Use ten frames per second to inspect the crossing. The developer overlay marks previous bounds in grey, the body in yellow and the current top in turquoise. The readout gives precise coordinates.
* `./build/landings --trace` writes `build/older.bin`. It includes all thirty registers, three fall accumulators, device count and live circuit words at each of 13,134 ticks across the twelve originals and the archived Logic Works and facility recordings. This native little-endian diagnostic is outside the interchange format. Compare it and `build/demo.inc` byte for byte against a v1.4.0 tree built with the same trial source. The old run uses the original generator, routes and fixtures.
* `./build/landings --bay` exports the specimen from the build being tested. The ordinary test also checks every phase of the fastest allowed lift across 167 starting offsets, both horizontal edges, a low ceiling, motor and checkpoint recovery, rail changes, rewind and playback.

These cases reproduce a concrete defect matching the report. To identify a different edge case, record the bay name, which lift, whether it is rising or falling, the direction of travel and the seconds before contact. A saved custom bay or a short clip showing the feet is particularly useful.
