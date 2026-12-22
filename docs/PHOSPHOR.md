# Display Lab · The Phosphor Update

[Using a gamepad? See the illustrated operator controls.](CONTROLLER.md#display-lab)

**Press F3**, or open Settings with F2 and choose **Visual Effects**. Press Right twice for Colour CRT. Watch Unit 06 jump past the valve, then drag a line across the preview. The original picture stays on the left. Press **Enter** to keep the monitor or **Esc** to leave it where you found it.

![Display Lab showing the animated test rig](monitor.png)

## Pick a screen

| Preset | What to look for |
| --- | --- |
| Classic | The original pixels and colours, with the existing scaling options. The default for fresh installations and upgrades. |
| Soft Bloom | Watch the light fall on the floor below the card. A good starting point for everyday play. |
| Colour CRT | Look closely at thin lines. Staggered red, green and blue dots, narrow dark gaps, a soft beam and gently curved corners. |
| Green Phosphor | A bright green trace hangs behind moving parts. Try it on the title reels. |
| Amber Phosphor | Warm traces on brown-black glass. Try the analyser in Clock District. |
| Vintage Monochrome LCD | Eight ink levels on an olive background. A moving dot takes 48 ms to darken and 80 ms to clear by one time constant. Try the moving bar on the chart. |
| Early Colour LCD | A pale, uneven backlight, stepped colours and shorter, asymmetric trails. |
| Plasma Display | Fine orange cells with dark gaps, brief persistence and a tight halo. |
| Vacuum Fluorescent VFD | Cool instrument lighting with a faint inactive pattern. Try the digits in Hex Readout. |
| Modern LCD | Neutral colour, a fine RGB matrix and fast changes without an after-image. |
| Custom | One remembered set of controls per screen. Start with a preset and change any value. |

These are artistic simulations. The apparent dot pitch and curvature depend on the available display pixels. A still image cannot show the difference between an LCD cell changing state and a CRT spot fading.

## Compare and adjust

| Input | Action |
| --- | --- |
| Left / Right on the top row | Select a monitor. Click the name to advance. |
| Up / Down | Select a row. Cycle back to the preset selector above the first control. |
| Page Up / Page Down | Change control page. Use the arrows either side of the page heading with the mouse. |
| Left / Right on a control | Decrease or increase. You can also click − or + and hover for a description. |
| P | Swap between the moving test rig and the calibration chart. |
| S, then `[` or `]` | Split the preview and move the divider. You can also drag directly on the preview. |
| C | Toggle the entire preview to Classic and back. |
| Tab | Move between Menus, Game, Designer and Workbench. |
| L | Link or separate the four screens. Linking copies the current selection **and its Custom settings** to all four. |
| R | Restore the preset used for the current edit. A saved Custom opened in a new session resets to Colour CRT. |
| Classic All | Stage a full reset, including all four Custom settings. Esc still cancels. |
| Enter / Esc | Apply all four screen choices, or leave without keeping this edit. |
| **F12** | **Immediately reset all screens to Classic**, clearing Custom settings and saving the reset. No confirmation needed. |

On keyboards with media keys, use Fn with the function keys if necessary. Adjust window size, desk resolution and UI size separately in **F2**. Confirm those changes before opening the Lab. The Lab always keeps its controls clear and applies the monitor to the preview only.

### Four screens, four jobs

Press L until the panel says **Separate**. Try Green Phosphor for **Menus**, Colour CRT for **Game**, Classic for **Designer** and Amber Phosphor for **Workbench**. Game includes playtests and solution playback. The patch panel uses Workbench even when attached to a playable bay. Leave a mix in Custom and switch to a factory screen to compare. Changing another dial writes a new mix over that screen's previous Custom settings when you apply.

![Title reels on a green terminal](terminal.png)

### Reading the instruments

* **Colour** sets the material, brightness, black level, gamma (the middle tones), warmth and grain. Try lifting Black Level one step if the machinery disappears in shadow.
* **Light** sets bloom, threshold and glow radius. Raise Threshold to keep dimmer features sharp. Bleed spreads colour along the beam, RGB Offset separates red and blue edges and Softness changes edge definition. Two is neutral softness.
* **Glass** adjusts scanlines, line spacing, beam width, RGB mask, cell grid and edge shade. A broader beam closes the gaps between sweeps. The mask gives red, green and blue their own dots. The grid marks the boundaries of a cell.
* **Response** controls afterglow, LCD darkening and lightening, curvature, rounded corners and detail. Afterglow holds on to light. LCD response delays changes in either direction. The times describe the slow part of the response. Full targets the fitted window up to 4K landscape. Economy caps the effect at 720p landscape and lets SDL scale the result.

![Calibration pattern split between Classic and the passive LCD](calibration.png)

The chart has fine bars, a grey ramp, colour samples and a moving block. Check the bars at the size you actually play. Scanlines, grids and curvature soften or disappear as pixel spacing runs out. Economy can make fine patterns less distinct on large displays. Try Full or reduce RGB Mask and Cell Grid if you see repeating bands.

## Comfort and accessibility

No refresh flicker is simulated. Grain is off on every factory screen. For steady motion turn Afterglow, LCD Darken and LCD Lighten off. Reduce Bloom, RGB Offset and Curvature to zero for a flatter view. For precise wiring start with Classic or Soft Bloom. Monochrome uses different light levels for cable inks, labelled channels, signal values, platform letters and relay shapes. In Engineering view, wire a **solid output** to a **hollow input**. In the Designer, an X marks blocked placement. Look for a lightning bolt on relays and a down arrow over an empty socket. In Clock Skew, cross when the beam goes out. On the eight-shade LCD some colours still coincide. Use a colour profile for a busy patch panel if needed.

![Clock District with live traces in amber](scope.png)

Effects stay in [local settings](USER-DATA.md). F12 does not reset your resolution, creations or records. If the Lab cannot save a setting it applies for this session only. See the [rendering measurements](PERFORMANCE.md) and [technical notes](ARCHITECTURE.md).

## Gallery · Interlock

Each view uses the same moment in bay eight at 1024 × 576. Open an image at original size to inspect individual cells. The example Custom starts with Green Phosphor, changes Colour System to Cyan VFD and sets RGB Mask to 7.

**01 · Classic**

![Interlock on Classic](screen01.png)

**02 · Soft Bloom**

![Interlock on Soft Bloom](screen02.png)

**03 · Colour CRT**

![Interlock on Colour CRT](screen03.png)

**04 · Green Phosphor**

![Interlock on Green Phosphor](screen04.png)

**05 · Amber Phosphor**

![Interlock on Amber Phosphor](screen05.png)

**06 · Vintage Monochrome LCD**

![Interlock on Vintage Monochrome LCD](screen06.png)

**07 · Early Colour LCD**

![Interlock on Early Colour LCD](screen07.png)

**08 · Plasma Display**

![Interlock on Plasma Display](screen08.png)

**09 · Vacuum Fluorescent Display**

![Interlock on Vacuum Fluorescent Display](screen09.png)

**10 · Modern LCD**

![Interlock on Modern LCD](screen10.png)

**11 · Custom**

![Interlock on Custom](screen11.png)
