FROM debian:bookworm
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl cmake ninja-build pkg-config build-essential gfortran file \
    libx11-dev libxext-dev libxrandr-dev libxcursor-dev libxfixes-dev libxi-dev \
    libxss-dev libxtst-dev libxkbcommon-dev libwayland-dev wayland-protocols \
    libdecor-0-dev libgl-dev libegl-dev libgles-dev libasound2-dev libpulse-dev \
    libudev-dev xvfb xauth
# Exact source archive used for the Mac build's SDL version.
ARG SDL_VERSION=3.4.18
ARG SDL_SHA=9c75cf16330322c217dedd2e0609f1124f1b54b8633e763467b4684d0f4334a3
RUN curl -fsSL --retry 3 "https://github.com/libsdl-org/SDL/releases/download/release-${SDL_VERSION}/SDL3-${SDL_VERSION}.tar.gz" -o /tmp/sdl.tar.gz \
    && echo "$SDL_SHA  /tmp/sdl.tar.gz" | sha256sum -c - \
    && mkdir /tmp/sdl && tar xzf /tmp/sdl.tar.gz -C /tmp/sdl --strip-components=1 \
    && cmake -G Ninja -S /tmp/sdl -B /tmp/obj -DCMAKE_BUILD_TYPE=Release \
       -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF -DSDL_SHARED=ON \
       -DSDL_STATIC=OFF -DSDL_X11=ON -DSDL_WAYLAND=ON -DSDL_ALSA=ON -DSDL_PULSEAUDIO=ON \
    && cmake --build /tmp/obj --parallel 5 && cmake --install /tmp/obj \
    && cp /tmp/sdl/LICENSE.txt /usr/local/share/SDL3.txt && ldconfig
WORKDIR /tmp/game
