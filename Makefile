FC = gfortran
FFLAGS = -O3 -std=legacy
ifeq ($(OS),Windows_NT)
PLATFORM = -DPUNCHCARD_WINDOWS
SDL_LIBS ?= -lSDL3 -lshell32 -lole32
LDFLAGS ?= -mwindows -static-libgcc -static-libgfortran -Wl,--stack,8388608
RES = build/punchcard.res
else ifeq ($(shell uname -s),Linux)
PLATFORM = -DPUNCHCARD_LINUX
SDL_LIBS ?= -lSDL3
else
SDL_PREFIX ?= /opt/homebrew/opt/sdl3
SDL_LIBS ?= -L$(SDL_PREFIX)/lib -lSDL3
endif
MOD = -cpp $(PLATFORM) -Isrc -Ibuild -Jbuild
CORE = src/address.f90 src/paper.f90 src/logic.f90 src/decks.f src/engine.f
INC = src/mix_transport.inc src/mix_panel.inc src/mix_keys.inc src/canon.inc src/hall_keys.inc src/hall_screen.inc src/instrument.inc src/console.inc src/typewriter.inc src/routing.inc src/cabinets.inc src/stock_screen.inc src/stock_controls.inc src/printshop.inc src/paper_format.inc src/handling.inc src/transport.inc src/machine.inc src/paint.inc src/survey.inc src/facilities.inc src/monitor.inc
STORE = src/filesystem.f90 src/storage.f90
GAME = $(CORE) $(STORE) src/glass.f90 src/monitors.f90 src/scanlines.f90 src/phosphor.f90 src/raster.f src/sprites.f src/synth.f src/voices.f90 src/panel.f90 \
       src/layout.f90 src/search.f90 src/recordings.f90 src/projects.f90 src/press.f90 src/midi.f90 src/format.f90 \
       src/library.f90 src/proofs.f90 src/editor.f90 src/patching.f90 src/navigation.f90 src/studio.f90 src/bandstand.f90 src/bindings.f90 src/controls.f90 src/controller.f90 \
       src/cabinet.f90 src/schematic.f90 src/playfield.f90 src/workstation.f90 src/lab.f90 src/display.f90 src/gamepads.f90 src/operator.f90
SRC = $(GAME) src/dialogs.f90 src/sdl3.f90 src/cover.f90 src/social.f90 src/main.f90
BIN = build/punchcard66$(if $(RES),.exe)
DEBUG = -std=legacy -O1 -g -fcheck=all -ftrapv -ffpe-trap=invalid,zero,overflow
.PHONY: all run test smoke clean
all: $(BIN)
build:
	mkdir -p build
build/pilot: $(CORE) src/transport.inc src/machine.inc tests/pilot.f90 | build
	$(FC) $(DEBUG) $(MOD) $(CORE) tests/pilot.f90 -o $@
build/demo.inc: build/pilot tests/routes.txt
	./build/pilot
build/version.inc: VERSION | build
	@grep -Eq '^[0-9]+[.][0-9]+[.][0-9]+$$' VERSION
	@printf "print '(a)', 'PUNCHCARD 66 %s'\n" "$$(cat VERSION)" > $@
$(BIN): $(SRC) $(INC) build/demo.inc build/version.inc $(RES)
	$(FC) $(FFLAGS) $(MOD) $(SRC) $(RES) -o $@ $(SDL_LIBS) $(LDFLAGS)
run: $(BIN)
	./$(BIN)
smoke: $(BIN)
	./$(BIN) --smoke
clean:
	$(RM) -r build

# Compile a single bounds-checked engine for all diagnostic executables.
# Keep its module files separate from the optimised and pilot builds.
CHECKS = check world reset paper landings interchange designer logic parity optics seat music mixing output
build/checked/.ready: Makefile $(GAME) src/sdl3.f90 $(INC) build/demo.inc
	mkdir -p build/checked
	cd build/checked && $(FC) $(DEBUG) -cpp $(PLATFORM) -I../../src -I.. -c $(addprefix ../../,$(GAME) src/sdl3.f90)
	touch $@
$(addprefix build/,$(CHECKS)): build/%: tests/%.f90 build/checked/.ready
	$(FC) $(DEBUG) -cpp $(PLATFORM) -Isrc -Ibuild/checked -Ibuild -Jbuild/checked $< build/checked/*.o -o $@ $(SDL_LIBS)
.PHONY: test-operator test-pad-only
test-pad-only: build/seat
	@d=$$(mktemp -d build/pad-only.XXXXXX) && cd "$$d" && ../seat --pad-only
test-operator: build/seat
	@d=$$(mktemp -d build/operator.XXXXXX) && cd "$$d" && ../seat
build/cut-canon: tools/canon.f90 build/checked/.ready
	$(FC) $(DEBUG) -cpp $(PLATFORM) -Isrc -Ibuild/checked -Ibuild -Jbuild/checked $< build/checked/*.o -o $@ $(SDL_LIBS)
.PHONY: test-canon
test-canon: build/cut-canon
	./build/cut-canon
.PHONY: test-music test-mixing
test-mixing: build/mixing build/seat build/output
	@d=$$(mktemp -d build/mix.XXXXXX) && cd "$$d" && ../mixing
	@d=$$(mktemp -d build/output.XXXXXX) && cd "$$d" && ../output
	@d=$$(mktemp -d build/mix-pad.XXXXXX) && cd "$$d" && ../seat --mixing
test-music: build/music build/seat
	@d=$$(mktemp -d build/hall.XXXXXX) && cd "$$d" && ../seat --hall
	@d=$$(mktemp -d build/music.XXXXXX) && cd "$$d" && ../music --press && ../music
test: test-mixing test-music test-canon test-operator build/landings build/paper build/optics build/check build/interchange build/designer build/solver build/logic build/world build/reset build/parity
	./build/check
	./build/interchange
	./build/designer
	./build/solver 2 2
	./build/logic
	./build/world
	./build/reset
	./build/parity
	./build/optics
	./build/paper
	./build/landings

.PHONY: app art count
build/prints: $(GAME) $(INC) tools/prints.f90 build/demo.inc
	mkdir -p build/print-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/print-modules -Ibuild -Jbuild/print-modules $(GAME) tools/prints.f90 -o $@ $(SDL_LIBS)
build/Punchcard.icns: build/prints tools/icon.f90
	./build/prints
	mkdir -p build/Punchcard.iconset
	sips -s format png build/icon.ppm --out build/icon.png >/dev/null
	@set -e; for n in 16 32 128 256 512; do \
	  sips -z $$n $$n build/icon.png --out build/Punchcard.iconset/icon_$${n}x$${n}.png >/dev/null; \
	  m=$$((n*2)); sips -z $$m $$m build/icon.png --out build/Punchcard.iconset/icon_$${n}x$${n}@2x.png >/dev/null; \
	done
	$(FC) $(FFLAGS) tools/icon.f90 -o build/iconpack
	./build/iconpack
art: build/prints build/reel
	./build/prints
	@set -e; for name in banner title room early solution select guide reset; do \
	  ffmpeg -v error -y -i build/$$name.ppm -compression_level 9 docs/$$name.png; \
	done
	./build/reel
	ffmpeg -v error -y -f rawvideo -pixel_format bgr0 -video_size 512x288 -framerate 60 \
	  -i build/reel.bgr0 -ss 2.8 -t 6.3 -vf "fps=15,split[p][q];[p]palettegen=stats_mode=diff:max_colors=192[pal];[q][pal]paletteuse=dither=none:diff_mode=rectangle" -loop 0 docs/play.gif
	$(RM) build/reel.bgr0 build/reel.raw
app: $(BIN) build/Punchcard.icns
	FC="$(FC)" SDL_PREFIX="$(SDL_PREFIX)" sh packaging/bundle.sh
count:
	wc -l src/*.f src/*.inc src/*.f90 tests/*.f90 tools/*.f90 tools/*.sh Makefile tests/*.sh packaging/*.sh packaging/windows/*.ps1 packaging/windows/*.sh packaging/windows/*.rc packaging/windows/*.nsi packaging/*.Dockerfile packaging/*.plist packaging/*.desktop .github/workflows/*.yml

.PHONY: preview
build/reel: $(GAME) $(INC) tools/reel.f90 build/demo.inc
	mkdir -p build/reel-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/reel-modules -Ibuild -Jbuild/reel-modules $(GAME) tools/reel.f90 -o $@ $(SDL_LIBS)
preview: build/reel
	./build/reel
	ffmpeg -v error -y -f rawvideo -pixel_format bgr0 -video_size 512x288 -framerate 60 \
	  -i build/reel.bgr0 -f s16le -ar 48000 -ac 1 -i build/reel.raw \
	  -vf scale=1536:864:flags=neighbor -af afade=t=out:st=26.5:d=1.1 \
	  -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 15 -c:a aac -b:a 144k \
	  -movflags +faststart build/PUNCHCARD-66.mp4
	$(RM) build/reel.bgr0 build/reel.raw

.PHONY: linux-amd64 linux-arm64 linux-dist
linux-dist: linux-amd64 linux-arm64
linux-amd64 linux-arm64: linux-%:
	mkdir -p dist
	docker build --platform linux/$* -f packaging/linux.Dockerfile -t punchcard66-toolchain:$* packaging
	docker run --rm --network none --platform linux/$* \
	  --mount "type=bind,src=$(CURDIR),dst=/src,readonly" \
	  --mount "type=bind,src=$(CURDIR)/dist,dst=/out" \
	  punchcard66-toolchain:$* sh /src/packaging/linux.sh


# Native MSYS2 UCRT64. Release resources use the game's own drawing code.
build/windows-art.exe: $(GAME) $(INC) tools/windows_art.f90 build/demo.inc
	mkdir -p build/windows-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/windows-modules -Ibuild -Jbuild/windows-modules $(GAME) tools/windows_art.f90 -o $@ $(SDL_LIBS)
build/punchcard.res: build/windows-art.exe packaging/punchcard66.png packaging/windows/game.rc
	./build/windows-art.exe
	windres -I build -i packaging/windows/game.rc -O coff -o $@
.PHONY: windows
windows:
	bash packaging/windows/release.sh

.PHONY: test-storage
test-storage: $(STORE) tests/storage.f90 | build
	mkdir -p build/data-modules
	$(FC) $(DEBUG) -cpp $(PLATFORM) -Jbuild/data-modules $(STORE) tests/storage.f90 -o build/data-test $(SDL_LIBS)
	bash tests/storage.sh

# Keep test modules separate so debug builds never reuse release objects.

.PHONY: designer-art
designer-art: build/designer
	./build/designer --capture
	@set -e; for name in designer desk solver; do \
	  ffmpeg -v error -y -i build/$$name.ppm -vf scale=1024:576:flags=neighbor -compression_level 9 docs/$$name.png; \
	done
	ffmpeg -v error -y -f rawvideo -pixel_format bgr0 -video_size 512x288 -framerate 12 \
	  -i build/edit.bgr0 -vf "split[p][q];[p]palettegen=max_colors=160[pal];[q][pal]paletteuse=dither=none:diff_mode=rectangle" -loop 0 docs/edit.gif
	$(RM) build/edit.bgr0

.PHONY: benchmark
benchmark: build/solver
	./build/solver 2 2
build/solver: $(GAME) $(INC) tests/solver.f90 build/demo.inc
	mkdir -p build/solver-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/solver-modules -Ibuild -Jbuild/solver-modules $(GAME) tests/solver.f90 -o $@ $(SDL_LIBS)

.PHONY: scale logic-art
build/scale: $(GAME) $(INC) tests/scale.f90 build/demo.inc
	mkdir -p build/scale-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/scale-modules -Ibuild -Jbuild/scale-modules $(GAME) tests/scale.f90 -o $@ $(SDL_LIBS)
scale: build/scale
	./build/scale
logic-art: build/logic
	./build/logic --capture
	@set -e; for f in front design run list settings; do \
	  ffmpeg -loglevel error -y -f rawvideo -pixel_format bgr0 -video_size 512x288 -i build/$$f.raw \
	    -vf scale=1024:576:flags=neighbor -frames:v 1 docs/$$f.png; done
	ffmpeg -v error -y -f rawvideo -pixel_format bgr0 -video_size 1024x576 -i build/wide.raw -frames:v 1 docs/wide.png
	@set -e; for f in count logic; do \
	  ffmpeg -v error -y -f rawvideo -pixel_format bgr0 -video_size 512x288 -framerate 15 -i build/$$f.bgr0 \
	    -vf "split[p][q];[p]palettegen=max_colors=192[pal];[q][pal]paletteuse=dither=none:diff_mode=rectangle" -loop 0 docs/$$f.gif; done

.PHONY: distance world-art
build/distance: $(GAME) $(INC) tests/distance.f90 build/demo.inc
	mkdir -p build/distance-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/distance-modules -Ibuild -Jbuild/distance-modules $(GAME) tests/distance.f90 -o $@ $(SDL_LIBS)
distance: build/distance
	./build/distance
world-art: build/world
	./build/world --capture
	@set -e; for f in atlas floor ascent district index bank large; do \
	  z=512x288; case "$$f" in bank|large) z=1024x576;; esac; \
	  ffmpeg -y -v error -f rawvideo -pixel_format bgr0 -video_size $$z -i build/$$f.raw -frames:v 1 docs/$$f.png; done
	ffmpeg -y -v error -f rawvideo -pixel_format bgr0 -video_size 512x288 -framerate 15 -i build/tower.raw \
	  -vf "split[p][q];[p]palettegen=max_colors=192[pal];[q][pal]paletteuse=dither=none:diff_mode=rectangle" -loop 0 docs/tower.gif

.PHONY: parity
parity: build/parity
	./build/parity

.PHONY: display-bench museum

build/photometer: $(GAME) $(INC) tests/photometer.f90 build/demo.inc
	mkdir -p build/light-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/light-modules -Ibuild -Jbuild/light-modules $(GAME) tests/photometer.f90 -o $@ $(SDL_LIBS)

display-bench: build/photometer
	./build/photometer

build/museum: $(GAME) $(INC) tools/museum.f90 build/demo.inc
	mkdir -p build/museum-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/museum-modules -Ibuild -Jbuild/museum-modules $(GAME) tools/museum.f90 -o $@ $(SDL_LIBS)
museum: build/museum
	./build/museum

build/feedrate: $(GAME) $(INC) tests/feedrate.f90 build/demo.inc
	mkdir -p build/feedrate-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/feedrate-modules -Ibuild -Jbuild/feedrate-modules $(GAME) tests/feedrate.f90 -o $@ $(SDL_LIBS)
build/pressroom: $(GAME) $(INC) tools/pressroom.f90 build/demo.inc
	mkdir -p build/pressroom-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/pressroom-modules -Ibuild -Jbuild/pressroom-modules $(GAME) tools/pressroom.f90 -o $@ $(SDL_LIBS)

# Headless print room. Keep proofs and the entire contact sheet out of Git.
.PHONY: social-preview social-preview-gallery test-social-preview
social-preview: $(BIN)
	./$(BIN) --social-preview --replace --output build/social-preview.png

social-preview-gallery: $(BIN)
	@set -e; for w in 1280 640 320; do \
	  dir=build/social-preview/$$w; mkdir -p "$$dir"; \
	  for scene in machine-room programmer living-computer; do \
	    for preset in box-art classic soft-bloom colour-crt green-phosphor amber-phosphor \
	                  vintage-lcd early-colour-lcd plasma vfd modern-lcd; do \
	      ./$(BIN) --social-preview --scene $$scene --preset $$preset --width $$w \
	        --replace --output "$$dir/$$scene-$$preset.png"; \
	    done; \
	  done; \
	done

test-social-preview: $(BIN)
	bash tests/social.sh $(BIN)

# Media review tools produce no runtime assets.
.PHONY: soundcheck
build/soundcheck: $(GAME) $(INC) tools/soundcheck.f90 build/demo.inc
	mkdir -p build/sound-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/sound-modules -Ibuild -Jbuild/sound-modules $(GAME) tools/soundcheck.f90 -o $@ $(SDL_LIBS)
soundcheck: build/soundcheck
	./build/soundcheck
.PHONY: studio-probe
build/studio-probe: $(GAME) $(INC) tests/studio_probe.f90 build/demo.inc
	mkdir -p build/studio-modules
	$(FC) $(FFLAGS) -cpp $(PLATFORM) -Isrc -Ibuild/studio-modules -Ibuild -Jbuild/studio-modules $(GAME) tests/studio_probe.f90 -o $@ $(SDL_LIBS)
studio-probe: build/studio-probe
	./build/studio-probe
build/console: tools/console.f90 build/checked/.ready
	$(FC) $(DEBUG) -cpp $(PLATFORM) -Isrc -Ibuild/checked -Ibuild -Jbuild/checked $< build/checked/*.o -o $@ $(SDL_LIBS)
build/concert: tools/concert.f90 build/checked/.ready
	$(FC) $(DEBUG) -cpp $(PLATFORM) -Isrc -Ibuild/checked -Ibuild -Jbuild/checked $< build/checked/*.o -o $@ $(SDL_LIBS)
