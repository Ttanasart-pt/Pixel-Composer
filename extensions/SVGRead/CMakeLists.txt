cmake_minimum_required(VERSION 3.10)
project(SVGRead)

set(CMAKE_CXX_STANDARD 11)

if(MSVC)
    list(APPEND CMAKE_PREFIX_PATH "C:/Program Files (x86)/lunasvg/lib/cmake/plutovg")
endif()

find_package(lunasvg REQUIRED)

add_library(SVGRead SHARED main.cpp)

target_link_libraries(SVGRead PRIVATE lunasvg::lunasvg)

if(MSVC)
    target_compile_options(SVGRead PRIVATE /W4)
elseif(APPLE)
    target_compile_options(SVGRead PRIVATE -fPIC)
elseif(UNIX)
    target_compile_options(SVGRead PRIVATE -fPIC)
endif()