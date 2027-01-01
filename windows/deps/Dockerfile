# escape=`
ARG NASM_VERSION=2.16.03
ARG MESON_VERSION=1.12.1
ARG MSYS2_VERSION=20261216
ARG MAKE_VERSION=4.4.1-3
ARG PKGCONF_VERSION=3.0.12-1
ARG X264_OPTIONS="--enable-shared --enable-pic --disable-cli"
ARG FFMPEG_OPTIONS="--toolchain=msvc --arch=x86_64 --target-os=win64 `
    --enable-gpl --enable-version3 --enable-shared --disable-static `
    --enable-w32threads --enable-zlib --enable-schannel --enable-nvenc `
    --enable-libx264 --enable-libdav1d --pkg-config-flags=--static `
    --disable-libjack --disable-indev=jack --disable-sdl2 --disable-doc --disable-debug `
    --extra-cflags=-D_WINDLL --extra-cflags=-MD --extra-cflags=-D_WIN32_WINNT=0x0A00 `
    --extra-cxxflags=-MD --extra-cxxflags=-D_WIN32_WINNT=0x0A00 `
    --extra-cflags=-IC:/local/include --extra-ldflags=-LIBPATH:C:/local/lib `
    --extra-ldflags=-APPCONTAINER:NO --extra-ldflags=-MACHINE:x64"


FROM mcr.microsoft.com/windows/servercore:ltsc2022 AS windows
WORKDIR C:\src

FROM windows AS x264-src
ADD https://github.com/sepdotgg/x264/archive/e32105208c43cfe447748eabe87c2810c83228c8.tar.gz x264.tar.gz
RUN mkdir x264 && tar -xf x264.tar.gz -C x264 --strip-components=1

FROM windows AS dav1d-src
ADD https://github.com/videolan/dav1d/archive/refs/tags/1.5.5.tar.gz dav1d.tar.gz
RUN mkdir dav1d && tar -xf dav1d.tar.gz -C dav1d --strip-components=1

FROM windows AS zlib-src
ADD https://github.com/obsproject/obs-deps/releases/download/2025-08-23/windows-deps-2025-08-23-x64.zip obs-deps.zip
RUN mkdir zlib && tar -xf obs-deps.zip -C zlib bin/zlib.dll lib/zlib.lib include/zlib.h include/zconf.h

FROM windows AS nv-codec-headers-src
ADD https://github.com/FFmpeg/nv-codec-headers/archive/refs/tags/n13.0.19.0.tar.gz nv-codec-headers.tar.gz
RUN mkdir nv-codec-headers && tar -xf nv-codec-headers.tar.gz -C nv-codec-headers --strip-components=1

FROM windows AS ffmpeg-src
ADD https://github.com/sepdotgg/FFmpeg/archive/ec742e7e12bf657b08a73be2593eff975ca0833f.tar.gz ffmpeg.tar.gz
RUN mkdir ffmpeg && tar -xf ffmpeg.tar.gz -C ffmpeg --strip-components=1


FROM windows AS base
WORKDIR C:\tools

COPY buildtools.vsconfig .
ADD https://aka.ms/vs/17/release/vs_buildtools.exe vs_buildtools.exe
RUN powershell -Command "$p = Start-Process -Wait -PassThru .\vs_buildtools.exe '--quiet --wait --norestart --nocache --config C:\tools\buildtools.vsconfig'; `
    if ($p.ExitCode -notin 0, 3010) { exit $p.ExitCode }"

ARG NASM_VERSION
ADD https://www.nasm.us/pub/nasm/releasebuilds/${NASM_VERSION}/win64/nasm-${NASM_VERSION}-win64.zip nasm.zip
RUN mkdir nasm && tar -xf nasm.zip -C nasm --strip-components=1 && setx /M PATH "%PATH%;C:\tools\nasm"

ARG MESON_VERSION
ADD https://github.com/mesonbuild/meson/releases/download/${MESON_VERSION}/meson-${MESON_VERSION}-64.msi meson.msi
RUN start /w msiexec /i meson.msi /qn /norestart

WORKDIR C:\src


FROM base AS dav1d
COPY --from=dav1d-src C:/src/dav1d dav1d
COPY dav1d.ini .
RUN cd dav1d && meson setup build --vsenv --native-file ..\dav1d.ini && meson install -C build
RUN ren C:\local\lib\libdav1d.a dav1d.lib


FROM base AS msys2
WORKDIR C:\tools

ARG MSYS2_VERSION
ADD https://repo.msys2.org/distrib/x86_64/msys2-base-x86_64-${MSYS2_VERSION}.sfx.exe msys2.exe
RUN msys2.exe -y -oC:\tools && setx /M PATH "C:\tools\msys64\usr\bin;%PATH%"

ARG MAKE_VERSION
ADD https://repo.msys2.org/msys/x86_64/make-${MAKE_VERSION}-x86_64.pkg.tar.zst make.pkg.tar.zst
RUN tar -xf make.pkg.tar.zst -C msys64 usr

ARG PKGCONF_VERSION
ADD https://repo.msys2.org/msys/x86_64/pkgconf-${PKGCONF_VERSION}-x86_64.pkg.tar.zst pkgconf.pkg.tar.zst
RUN tar -xf pkgconf.pkg.tar.zst -C msys64 usr

WORKDIR C:\src


FROM msys2 AS x264
ARG X264_OPTIONS
COPY --from=x264-src C:/src/x264 x264
RUN cd x264 `
    && call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" `
    && bash -c "CC=cl ./configure --prefix=C:/local %X264_OPTIONS% && make -j$(nproc) install"
RUN ren C:\local\lib\libx264.dll.lib libx264.lib


FROM msys2 AS ffmpeg
COPY --from=zlib-src C:/src/zlib C:/local
COPY --from=dav1d C:/local C:/local
COPY --from=x264 C:/local C:/local

COPY --from=nv-codec-headers-src C:/src/nv-codec-headers nv-codec-headers
RUN make -C nv-codec-headers install PREFIX=C:/local

ARG FFMPEG_OPTIONS
COPY --from=ffmpeg-src C:/src/ffmpeg ffmpeg
RUN cd ffmpeg `
    && call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" `
    && bash -c "PKG_CONFIG_LIBDIR=/c/local/lib/pkgconfig ./configure --prefix=C:/local %FFMPEG_OPTIONS% && make -j$(nproc) install"
