# The original brief

**Edited transcript of the original user specification.** The local destination, hardware administration instructions and private context have been removed. Formatting and spelling have been normalised, and related items grouped. This is the starting brief, before subsequent platform and release requests.

---

Build a complete, playable graphical puzzle platformer called **PUNCHCARD '66**, written as extensively as possible in Fortran.

The primary purpose of this project is to demonstrate what can be achieved using an old programming language on modern hardware.

## Language requirements

- Prefer FORTRAN 66 wherever reasonably practical. FORTRAN 77 is acceptable if necessary.
- Modern Fortran is permitted where it allows more of the game to remain written in Fortran. Prioritise maximising the amount of Fortran over strict adherence to a historical standard.
- Use a genuine Fortran compiler. Do not implement the game in another language with Fortran acting as a scripting layer. Do not transpile Fortran into another language as a workaround.
- Avoid external game engines. External graphics, audio and input libraries are permitted, preferably through direct Fortran bindings. Any unavoidable non-Fortran code must be minimal and justified.

The main game loop, game state management, player movement and physics, collision detection, puzzle mechanics, level management, animation, rendering logic, audio logic, menus and user interface should be implemented in Fortran. Use software rasterisation where practical.

## Game design

Create an original 2D puzzle platformer set inside a gigantic fictional 1960s mainframe computer. The player controls a small maintenance robot attempting to restore the computer's functionality.

Possible mechanics include moving platforms, pressure plates, pushable components, electrical switches, logic gates, punch cards that reconfigure machinery, magnetic tape conveyors, doors controlled by electrical circuits and environmental hazards.

Create at least 10 distinct, thoughtfully designed levels with progressive difficulty and increasingly complex puzzles.

## Graphics and audio

- This must be a proper graphical windowed application. Absolutely no terminal or ASCII-based gameplay.
- Retro pixel-art aesthetic. Graphics do not need to be particularly sophisticated. Prioritise readability, personality and gameplay.
- Target 60 FPS. Support window resizing with appropriate scaling.
- Include sound effects and, if practical, original music. Generate assets procedurally in Fortran where practical.

## Target and deliverables

Target macOS on Apple Silicon with a native ARM64 executable. Deliver complete source code, a reproducible build system, a playable native executable, a README with build instructions and controls, technical documentation explaining the architecture, a breakdown by programming language and an explanation of which historical Fortran features were used and where newer standards became necessary.

## Quality requirements

Actually compile, launch and test the game. Verify every level is solvable. Test collision detection and puzzle mechanics. Include level restart and an appropriate completion screen. Fix issues discovered during testing. Do not settle for a technology demonstration, mock-up or incomplete prototype.

Work autonomously through implementation, testing and refinement until the game is complete. Be ambitious and creative. The more impressive the result is while remaining genuinely Fortran-based, the better.

The ultimate goal is for someone to play this game, enjoy it, and then be genuinely surprised when they discover what language it was written in.
