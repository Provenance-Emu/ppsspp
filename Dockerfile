# Use the SDL2 and compiler versions exercised by the Linux build matrix.
FROM ubuntu:22.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake git libsdl2-dev libgl1-mesa-dev libglu1-mesa-dev python3 zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY . .
RUN cd ffmpeg && ./linux_x86-64.sh
RUN ./b.sh --headless PPSSPPHeadless

FROM ubuntu:22.04
RUN apt-get update && apt-get install -y --no-install-recommends \
    libsdl2-2.0-0 libglu1-mesa libglx0 libpng16-16 libstdc++6 zlib1g \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/build/PPSSPPHeadless /usr/local/bin/
# The headless CLI prints its usage and exits with status 1 for --help.
RUN PPSSPPHeadless --help > /tmp/ppsspp-help 2>&1; cat /tmp/ppsspp-help; \
    grep -F 'Usage:' /tmp/ppsspp-help && rm /tmp/ppsspp-help
