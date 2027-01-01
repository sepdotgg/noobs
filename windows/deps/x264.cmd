call "%VCVARS%" ^
    && bash -c "cd x264 && CC=cl ./configure --prefix=C:/local %X264_OPTIONS% && make -j$(nproc) install" ^
    && ren C:\local\lib\libx264.dll.lib libx264.lib
