# escape=`
ARG NASM_VERSION=2.16.03
ARG MESON_VERSION=1.12.1
ARG MSYS2_VERSION=20261216
ARG MAKE_VERSION=4.4.1-3
ARG DAV1D_VERSION=1.5.5
ARG X264_COMMIT=e32105208c43cfe447748eabe87c2810c83228c8
ARG X264_OPTIONS="--enable-shared --enable-pic --disable-cli"


FROM mcr.microsoft.com/windows/servercore:ltsc2022 AS base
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
ARG DAV1D_VERSION
ADD https://github.com/videolan/dav1d/archive/refs/tags/${DAV1D_VERSION}.tar.gz dav1d.tar.gz
RUN mkdir dav1d && tar -xf dav1d.tar.gz -C dav1d --strip-components=1
COPY dav1d.ini .
RUN cd dav1d && meson setup build --vsenv --native-file ..\dav1d.ini && meson install -C build


FROM base AS msys2
WORKDIR C:\tools

ARG MSYS2_VERSION
ADD https://repo.msys2.org/distrib/x86_64/msys2-base-x86_64-${MSYS2_VERSION}.sfx.exe msys2.exe
RUN msys2.exe -y -oC:\tools && setx /M PATH "C:\tools\msys64\usr\bin;%PATH%"

ARG MAKE_VERSION
ADD https://repo.msys2.org/msys/x86_64/make-${MAKE_VERSION}-x86_64.pkg.tar.zst make.pkg.tar.zst
RUN tar -xf make.pkg.tar.zst -C msys64 usr

WORKDIR C:\src


FROM msys2 AS x264
ARG X264_COMMIT
ARG X264_OPTIONS
ADD https://github.com/sepdotgg/x264/archive/${X264_COMMIT}.tar.gz x264.tar.gz
RUN mkdir x264 && tar -xf x264.tar.gz -C x264 --strip-components=1
RUN cd x264 `
    && call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" `
    && bash -c "CC=cl ./configure --prefix=C:/local %X264_OPTIONS% && make -j$(nproc) install"
