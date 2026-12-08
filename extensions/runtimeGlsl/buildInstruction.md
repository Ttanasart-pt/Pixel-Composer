cmake command

# Windows

in \build folder
```
cmake -G "Visual Studio 17 2022" -A x64 ..
cmake --build . --config Release
```

# Linux

```
cmake -S . -B build   -DGLEW_INCLUDE_DIR=/usr/include   -DGLEW_LIBRARY="/usr/lib/$(gcc -print-multiarch)/libGLEW.so"
cmake --build build --parallel
```

# MacOS 

```
```