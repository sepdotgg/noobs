# escape=`
ARG CMAKE_VERSION=3.30.9


FROM mcr.microsoft.com/windows/servercore:ltsc2022 AS windows
WORKDIR C:\src

FROM windows AS obs-src
ADD https://github.com/sepdotgg/obs-studio/archive/1ffac713f68b7772067ad216d0d799f6066f59ac.tar.gz obs-studio.tar.gz
RUN mkdir obs-studio && tar -xf obs-studio.tar.gz -C obs-studio --strip-components=1

FROM windows AS libdshowcapture-src
ADD https://github.com/obsproject/libdshowcapture/archive/8878638324393815512f802640b0d5ce940161f1.tar.gz libdshowcapture.tar.gz
ADD https://github.com/elgatosf/capture-device-support/archive/fe9630974d47f51bf54826e72fb8b654e620aa93.tar.gz capture-device-support.tar.gz
RUN mkdir libdshowcapture && tar -xf libdshowcapture.tar.gz -C libdshowcapture --strip-components=1 `
    && tar -xf capture-device-support.tar.gz -C libdshowcapture/external/capture-device-support --strip-components=1


FROM windows AS cmake
WORKDIR C:\tools

ARG CMAKE_VERSION
ADD https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-windows-x86_64.zip cmake.zip
RUN mkdir cmake && tar -xf cmake.zip -C cmake --strip-components=1 && setx /M PATH "%PATH%;C:\tools\cmake\bin"

WORKDIR C:\src


FROM cmake AS source
COPY --from=obs-src C:/src/obs-studio obs-studio
COPY --from=libdshowcapture-src C:/src/libdshowcapture obs-studio/deps/libdshowcapture/src
COPY obs/CMakeUserPresets.json obs/obs-deps.cmake obs/build.cmd obs-studio/
RUN cd obs-studio `
    && type nul > plugins\obs-browser\CMakeLists.txt `
    && type nul > plugins\obs-websocket\CMakeLists.txt


FROM windows-deps AS deps


FROM cmake AS base
WORKDIR C:\tools

COPY buildtools.vsconfig .
ADD https://aka.ms/vs/17/release/vs_buildtools.exe vs_buildtools.exe
RUN powershell -Command "$p = Start-Process -Wait -PassThru .\vs_buildtools.exe '--quiet --wait --norestart --nocache --config C:\tools\buildtools.vsconfig'; `
    if ($p.ExitCode -notin 0, 3010) { exit $p.ExitCode }"

WORKDIR C:\src


FROM base AS obs
COPY --from=deps C:/local C:/local
COPY --from=source C:/src/obs-studio obs-studio
RUN cd obs-studio && build.cmd
