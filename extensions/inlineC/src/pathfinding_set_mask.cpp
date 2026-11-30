
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#include <iostream>
#include <cstdint>
#include <vector>
#include <cmath>

struct pixel {
uint8_t r;
uint8_t g;
uint8_t b;
uint8_t a;
};

struct vec2 {
int32_t x;
int32_t y;
};

float* mask;
vec2*  output;

double surface_w, surface_h;

cfunction double pathfinding_set_mask(   void* _p) { mask   = (float*)_p; return 0.; }
cfunction double pathfinding_set_output( void* _o) { output = (vec2*)_o;  return 0.; }

cfunction double pathfinding_set_dimension(double sw, double sh) {
surface_w = sw;
surface_h = sh;
return 0.;
}

cfunction double pathfinding(double startx, double starty, double endx, double endy) {
return 0.;
}

