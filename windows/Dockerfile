# escape=`
ARG NASM_VERSION=2.16.03
ARG MESON_VERSION=1.12.1
ARG DAV1D_VERSION=1.5.5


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
