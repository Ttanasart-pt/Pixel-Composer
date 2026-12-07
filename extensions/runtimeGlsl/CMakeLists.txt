# CMakeLists.txt for runtimeGlsl GameMaker Extension
# Cross-platform OpenGL GLSL rendering to surfaces
# Supports: Windows (DLL), Linux (SO), macOS (DYLIB)

cmake_minimum_required(VERSION 3.16)

if(DEFINED ENV{VCPKG_ROOT})
    set(CMAKE_TOOLCHAIN_FILE "$ENV{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake")
    list(APPEND CMAKE_PREFIX_PATH "$ENV{VCPKG_ROOT}/installed/x64-windows/share")
    message(STATUS "Using vcpkg toolchain: $ENV{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake")
else()
    message(STATUS "VCPKG_ROOT is not defined")
endif()

project(runtimeGlsl 
    VERSION 0.0.1
    DESCRIPTION "Cross-platform OpenGL GLSL rendering for GameMaker"
    LANGUAGES CXX
)

if(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    enable_language(OBJCXX)
    set(CMAKE_OBJCXX_STANDARD 17)
    set(CMAKE_OBJCXX_STANDARD_REQUIRED ON)
    set(CMAKE_OBJCXX_EXTENSIONS OFF)
    set_source_files_properties(src/main.cpp PROPERTIES LANGUAGE OBJCXX)
endif()

# C++ Standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Build type
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# Output directories
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib/${CMAKE_SYSTEM_NAME}")
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/${CMAKE_SYSTEM_NAME}")

# ============================================================================
# Find Required Packages FIRST (before creating targets)
# ============================================================================

find_package(OpenGL REQUIRED)

# For GLEW with vcpkg, manually set paths if find_package fails
if(NOT DEFINED GLEW_INCLUDE_DIR)
    set(GLEW_INCLUDE_DIR "$ENV{VCPKG_ROOT}/installed/x64-windows/include" CACHE PATH "GLEW include directory")
endif()

if(NOT DEFINED GLEW_LIBRARY)
    if(MSVC)
        set(GLEW_LIBRARY "$ENV{VCPKG_ROOT}/installed/x64-windows/lib/glew32.lib" CACHE FILEPATH "GLEW library")
        set(GLEW_LIBRARY_DEBUG "$ENV{VCPKG_ROOT}/installed/x64-windows/debug/lib/glew32d.lib" CACHE FILEPATH "GLEW debug library")
    else()
        set(GLEW_LIBRARY "$ENV{VCPKG_ROOT}/installed/x64-windows/lib/glew.lib" CACHE FILEPATH "GLEW library")
        set(GLEW_LIBRARY_DEBUG "$ENV{VCPKG_ROOT}/installed/x64-windows/debug/lib/glewd.lib" CACHE FILEPATH "GLEW debug library")
    endif()
endif()

message(STATUS "GLEW_INCLUDE_DIR: ${GLEW_INCLUDE_DIR}")
message(STATUS "GLEW_LIBRARY: ${GLEW_LIBRARY}")

if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    find_package(X11 REQUIRED)
endif()

# ============================================================================
# Create Main Shared Library
# ============================================================================

add_library(runtimeGlsl SHARED src/main.cpp)

# ============================================================================
# Include Directories
# ============================================================================

target_include_directories(runtimeGlsl PRIVATE 
    ${OPENGL_INCLUDE_DIR}
    ${GLEW_INCLUDE_DIR}
)

# ============================================================================
# Platform-specific Configuration
# ============================================================================

if(MSVC)
    # ========== Windows / MSVC ==========
    target_compile_options(runtimeGlsl PRIVATE
        /W4           # Warning level 4
        /WX-          # Don't treat warnings as errors
        /MP           # Multi-processor compilation
    )
    
    # Link Windows OpenGL and GLEW
    target_link_libraries(runtimeGlsl PRIVATE 
        opengl32
        ${GLEW_LIBRARY}
    )
    
    # Set DLL output properties
    set_target_properties(runtimeGlsl PROPERTIES
        PREFIX ""
        SUFFIX ".dll"
        WINDOWS_EXPORT_ALL_SYMBOLS ON
    )
    
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    # ========== Linux / GCC or Clang ==========
    target_compile_options(runtimeGlsl PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -fPIC
        -Wno-unused-parameter
    )
    
    # Link OpenGL, GLEW, and X11
    target_link_libraries(runtimeGlsl PRIVATE
        OpenGL::GL
        ${GLEW_LIBRARY}
        X11::X11
    )
    
    # Set SO output properties
    set_target_properties(runtimeGlsl PROPERTIES
        PREFIX "lib"
        SUFFIX ".so"
    )
    
elseif(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    # ========== macOS / Clang ==========
    target_compile_options(runtimeGlsl PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -fPIC
        -Wno-unused-parameter
    )
    
    # Link OpenGL, GLEW, and Cocoa framework
    target_link_libraries(runtimeGlsl PRIVATE
        OpenGL::GL
        ${GLEW_LIBRARY}
        "-framework Cocoa"
    )
    
    # Set DYLIB output properties
    set_target_properties(runtimeGlsl PROPERTIES
        PREFIX "lib"
        SUFFIX ".dylib"
        MACOSX_RPATH ON
    )
    
else()
    message(FATAL_ERROR "Unsupported platform: ${CMAKE_SYSTEM_NAME}")
endif()