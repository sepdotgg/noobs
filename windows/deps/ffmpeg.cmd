call "%VCVARS%" ^
    && make -C nv-codec-headers install PREFIX=C:/local ^
    && bash -c "cd ffmpeg && PKG_CONFIG_LIBDIR=/c/local/lib/pkgconfig ./configure --prefix=C:/local %FFMPEG_OPTIONS% && make -j$(nproc) install"
