
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#include <cstdint>
#include <cstdlib>
#include <stdlib.h>

struct pixel {
uint8_t r;
uint8_t g;
uint8_t b;
uint8_t a;
};

struct mk_grass_pixel{
double x;
double y;

double gx;
double gy;

double r;
double g;
double b;
};

pixel* pixelArray;
mk_grass_pixel* outputArray;

size_t width;
size_t height;

double seed;
double size_min;
double size_max;
double sway_min;
double sway_max;

double tile;
double tile_w;
double tile_h;

double random_range(double min, double max) {
return min + (static_cast<double>(rand()) / RAND_MAX) * (max - min);
}

cfunction double mk_grass_set_buffer(void* pixelArrayBuffer, void* outputBuffer) {
pixelArray  = (pixel*)pixelArrayBuffer;
outputArray = (mk_grass_pixel*)outputBuffer;
return 0.;
}

cfunction double mk_grass_set_dimension(double _width, double _height) {
width  = (size_t)_width;
height = (size_t)_height;
return 0.;
}

cfunction double mk_grass_set_seed(double _seed) { seed = _seed; return 0.; }
cfunction double mk_grass_set_size(double _min, double _max) {
size_min = _min;
size_max = _max;
return 0.;
}

cfunction double mk_grass_set_sway(double _min, double _max) {
sway_min = _min;
sway_max = _max;
return 0.;
}

cfunction double mk_grass_set_tile(double _tile, double _tile_w, double _tile_h) {
tile   = _tile;
tile_w = _tile_w;
tile_h = _tile_h;
return 0.;
}

cfunction double mk_grass_get_data() {
int amount = 0;

size_t size = width * height;
for (size_t i = 0; i < size; ++i) {
if (pixelArray[i].a == 0) continue;

double g = (double)pixelArray[i].g / 255.0;

uint16_t x = (uint16_t)(i % width);
uint16_t y = (uint16_t)(i / width);

srand((uint32_t)(seed + i * 100));

double gx = random_range(sway_min, sway_max) * g;
double gy = random_range(size_min, size_max) * g;

double rr = (double)pixelArray[i].r / 255.0;
double gg = (double)pixelArray[i].g / 255.0;
double bb = (double)pixelArray[i].b / 255.0;

outputArray[amount].x  = x;  outputArray[amount].y  = y;
outputArray[amount].gx = gx; outputArray[amount].gy = gy;
outputArray[amount].r  = rr; outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;

if(tile == 0) continue;

if(x - std::abs(gx) < 0) {
outputArray[amount].x  = x + tile_w; outputArray[amount].y  = y;
outputArray[amount].gx = gx;         outputArray[amount].gy = gy;
outputArray[amount].r  = rr;         outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

if(x + std::abs(gx) > tile_w) {
outputArray[amount].x  = x - tile_w; outputArray[amount].y  = y;
outputArray[amount].gx = gx;         outputArray[amount].gy = gy;
outputArray[amount].r  = rr;         outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

if(y - std::abs(gy) < 0) {
outputArray[amount].x  = x;  outputArray[amount].y  = y + tile_h;
outputArray[amount].gx = gx; outputArray[amount].gy = gy;
outputArray[amount].r  = rr; outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

if(y + std::abs(gy) > tile_h) {
outputArray[amount].x  = x;  outputArray[amount].y  = y - tile_h;
outputArray[amount].gx = gx; outputArray[amount].gy = gy;
outputArray[amount].r  = rr; outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}
}

if(tile > 0) {
for (uint16_t x = 0; x < width; ++x) {
uint16_t i = (uint16_t)((height - 1) * width) + x;
if (pixelArray[i].a == 0) continue;

for (uint16_t j = 0; j < size_max; ++j) {
uint16_t y = height;

double g = (double)pixelArray[i].g / 255.0;

srand((uint32_t)(seed + i * 100));

double gx = random_range(sway_min, sway_max) * g;
double gy = random_range(size_min, size_max) * g;

double rr = (double)pixelArray[i].r / 255.0;
double gg = (double)pixelArray[i].g / 255.0;
double bb = (double)pixelArray[i].b / 255.0;

outputArray[amount].x  = x;  outputArray[amount].y  = y;
outputArray[amount].gx = gx; outputArray[amount].gy = gy;
outputArray[amount].r  = rr; outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;

if(tile == 0) continue;

if(x - std::abs(gx) < 0) {
outputArray[amount].x  = x + tile_w; outputArray[amount].y  = y;
outputArray[amount].gx = gx;         outputArray[amount].gy = gy;
outputArray[amount].r  = rr;         outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

if(x + std::abs(gx) > tile_w) {
outputArray[amount].x  = x - tile_w; outputArray[amount].y  = y;
outputArray[amount].gx = gx;         outputArray[amount].gy = gy;
outputArray[amount].r  = rr;         outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

if(y - std::abs(gy) < 0) {
outputArray[amount].x  = x;  outputArray[amount].y  = y + tile_h;
outputArray[amount].gx = gx; outputArray[amount].gy = gy;
outputArray[amount].r  = rr; outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

if(y + std::abs(gy) > tile_h) {
outputArray[amount].x  = x;  outputArray[amount].y  = y - tile_h;
outputArray[amount].gx = gx; outputArray[amount].gy = gy;
outputArray[amount].r  = rr; outputArray[amount].g  = gg; outputArray[amount].b = bb;
amount++;
}

}
}
}

return amount;
}

