cmake -P obs-deps.cmake ^
    && cmake --preset noobs ^
    && cmake --build --preset noobs --parallel
