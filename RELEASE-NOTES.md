# PUNCHCARD '66 v1.7.0 — The Music Hall Update

**You can take the title music apart.** Press **H** or the right shoulder button at the title screen. Five punched-card readers are playing a miniature arrangement of Erik Satie’s *Gymnopédie No. 1*. Walk the floor with Unit 06, listen to the flute on its own or open the whole machine in Workbench.

![A reader drives a music box and a row of lamps in Signal Garden](https://raw.githubusercontent.com/aljoni/punchcard-66/v1.7.0/docs/music/garden.gif)

### Try this first

Go to **Rooms**, use the lower arrows to find **Card Carousel** and choose **Edit a Copy**. Press **F5** to run it. A single hole can play a note and light a lamp. Disconnect just the instrument lead and the light still comes on. Change the clock period from ten ticks to five and the melody doubles in speed.

### What’s new

* **Eight editable machines.** Start with Call Bell or Octave Keys, follow Signal Garden’s wiring, then explore tape loops in Night Platform and The Drum Line. The complete four-minute Canon in D runs on four synchronised readers and 180 cards.
* **Synthesiser Rack.** Choose from 18 editable presets. Audition the keys and adjust the waveform, filter, envelope, vibrato, stereo position and echoes. Switches, sensors and ordinary logic work as musical inputs.
* **MIDI to paper.** Drop a format 0 or 1 MIDI file on the title screen. Choose instruments for each part, check timing and paper requirements, then build a machine. Share the resulting `.p66bay` offline. It plays without the original MIDI.
* **Your soundtrack.** Assign machines to five contexts. Mix background music, game effects and local instruments separately. Restore one room or all factory music without deleting saved boards.

[Illustrated Music Hall guide](https://github.com/aljoni/punchcard-66/blob/v1.7.0/docs/MUSIC.md) · [Controller guide](https://github.com/aljoni/punchcard-66/blob/v1.7.0/docs/CONTROLLER.md) · [Data and backups](https://github.com/aljoni/punchcard-66/blob/v1.7.0/docs/USER-DATA.md)

### Install or upgrade

Close the game and back up your data before replacing an installation. On Windows x86-64 run Setup for your account or extract the entire ZIP. On Apple Silicon extract the app and move it into place. On Linux choose the matching x86-64 or ARM64 Debian package or extract the portable archive and run `./punchcard66`. Keep `portable.flag` and `userdata` together when replacing a portable copy. Windows builds are unsigned. The Mac app has an ad hoc signature and no Apple notarisation. SmartScreen or Gatekeeper may prompt you.

All 28 campaign bays remain available. Earlier saves and creations remain readable. New racks and Next or Cycle reader modes need v1.7.0. Local paper and signals rewind with the puzzle. The background soundtrack has its own clock. Progress never requires recognising a note by ear.

### Limits and credits

The importer quantises timing, approximates programmes and reports omissions such as pitch bends. Tape uses fixed velocity. Each instrument bank admits up to 128 gated notes plus 48 release tails.

Johann Pachelbel, *Canon per 3 Violini e Basso*, [Mutopia-2015/09/02-2047](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2047), maintained by Michael Fischer v. Mollard. Adapted for four electronic instruments with quantised timing and dynamics at 56.25 BPM. The edition and card adaptation remain available under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), including commercial reuse with attribution. See [credits and changes](https://github.com/aljoni/punchcard-66/blob/v1.7.0/music/canon/README.md). The game retains the PUNCHCARD '66 Non-Commercial Licence 1.0, including Section 3A for monetised coverage.
