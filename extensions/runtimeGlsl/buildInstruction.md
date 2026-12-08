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
cmake -S . -B build-xcode \                                 
  -DCMAKE_OSX_SYSROOT="$(xcode-select -p)/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk" \
  -DGLEW_INCLUDE_DIR="$(brew --prefix glew)/include" \
  -DGLEW_LIBRARY="$(brew --prefix glew)/lib/libGLEW.dylib"
cmake --build build-xcode
```