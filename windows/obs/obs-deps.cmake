# Downloads obs-deps the way OBS does, then replaces its FFmpeg and x264 with ours.
cmake_minimum_required(VERSION 3.30)
set(CMAKE_VS_PLATFORM_NAME x64)
set(CMAKE_HOST_SYSTEM_PROCESSOR AMD64)
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake/common")
include(cmake/windows/buildspec.cmake)
list(GET CMAKE_PREFIX_PATH 0 deps)

file(GLOB theirs ${deps}/*/av* ${deps}/*/libav* ${deps}/*/sw[rs]* ${deps}/*/libsw* ${deps}/*/*x264*)
file(REMOVE_RECURSE ${theirs})

file(GLOB headers C:/local/include/libav* C:/local/include/libsw* C:/local/include/x264*)
file(GLOB dlls C:/local/bin/av*.dll C:/local/bin/sw*.dll C:/local/bin/libx264*.dll)
file(GLOB libs C:/local/bin/*.lib C:/local/lib/libx264.lib)
file(COPY ${headers} DESTINATION ${deps}/include)
file(COPY ${dlls} DESTINATION ${deps}/bin)
file(COPY ${libs} DESTINATION ${deps}/lib)
