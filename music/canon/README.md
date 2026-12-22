# The Canon press run

**Johann Pachelbel · Canon per 3 Violini e Basso.** Edition maintained by Michael Fischer v. Mollard, [The Mutopia Project, Mutopia-2015/09/02-2047](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2047). Three violins and cello, LilyPond 2.18.2. These five unchanged MIDI files match the contents of the [original MIDI ZIP](https://www.mutopiaproject.org/ftp/PachelbelJ/Canon_per_3_Violini_e_Basso/Canon_per_3_Violini_e_Basso-mids.zip) byte for byte. ZIP SHA-256 is `d05d47d19130688728d43476ee30d7e6c41dfc5369e40f2a1dd50a69d389b29c`.

The MIDI files and their card adaptation are [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). You may also use this musical material commercially. Give credit, retain the licence link, indicate changes and avoid implying endorsement. The project's non-commercial licence covers separate game code. See [third-party notices](../../THIRD-PARTY.md).

Run these from the repository root.

```sh
shasum -a 256 -c music/canon/SHA256SUMS
make test-canon
```

[The press tool](../../tools/canon.f90) uses the game's own importer on the combined file. The other four files let you study or import a single instrument. It maps the edition's 384 pulses per quarter to 16 columns per quarter, rounds each boundary to the nearest column and aligns all four readers with a four-tick clock. The performance lasts 240 seconds at 56.25 BPM, slightly faster than the 55 BPM source. Velocities become three-bit dynamics. Programme selection, panning and voice settings are replaced with four hand-set electronic string patches. No performance audio is included.

The four piles contain 593, 577, 561 and 225 attacks respectively. The generated [columns](../../src/canon.inc) contain only integer hole masks. Fortran repeat notation saves printing the same mask over and over. A standard reader plays each pile of 45 cards. The build compares regenerated columns byte for byte with the checked-in version. Neither the tool nor the MIDI files are needed by players.
