call "%VCVARS%" ^
    && meson setup dav1d/build dav1d --native-file dav1d.ini ^
    && meson install -C dav1d/build ^
    && ren C:\local\lib\libdav1d.a dav1d.lib
