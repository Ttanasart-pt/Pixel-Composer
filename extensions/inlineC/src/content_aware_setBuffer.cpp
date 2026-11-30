
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#include <cmath>
#include <cstdint>

struct pixel {
uint8_t r;
uint8_t g;
uint8_t b;
uint8_t a;
};

struct contentAwareArgs {
pixel* pixelArrayBuffer;
pixel* outputBuffer;

double surfaceWidth;
double surfaceHeight;

double xscale;
double yscale;

double seamType;
};

contentAwareArgs currArgs;

float grey(pixel p) { return (p.r + p.g + p.b) / 3 * (p.a / 255); }

cfunction double content_aware_setBuffer(void* pixelBuff, void* outputBuff) {
currArgs.pixelArrayBuffer = (pixel*)pixelBuff;
currArgs.outputBuffer     = (pixel*)outputBuff;
return 0.;
}

cfunction double content_aware_setDimension(double w, double h) {
currArgs.surfaceWidth  = w;
currArgs.surfaceHeight = h;
return 0.;
}

cfunction double content_aware_setScale(double xs, double ys) {
currArgs.xscale = xs;
currArgs.yscale = ys;
return 0.;
}

cfunction double content_aware_setSeamType(double st) {
currArgs.seamType = st;
return 0.;
}

cfunction double content_aware_scale() {
pixel* pixels = currArgs.pixelArrayBuffer;
pixel* output = currArgs.outputBuffer;

double width  = currArgs.surfaceWidth;
double height = currArgs.surfaceHeight;

double xscale = currArgs.xscale;
double yscale = currArgs.yscale;

double seamType = currArgs.seamType;

int iwidth  = (int)width;  // input dim
int iheight = (int)height;

int swidth  = iwidth;
int sheight = iheight;

int fwidth  = (int)ceil(width  * xscale); // final dim
int fheight = (int)ceil(height * yscale);

bool widthDown   = fwidth < iwidth;
int  widthOff    = widthDown? iwidth - fwidth : fwidth - iwidth;
int  xwidth      = widthDown? iwidth : fwidth; // max, data dim

bool heightDown  = fheight < iheight;
int  heightOff   = heightDown? iheight - fheight : fheight - iheight;
int  xheight     = heightDown? iheight : fheight;

pixel *surface   = new pixel[xwidth * xheight];
float *energy    = new float[xwidth * xheight];
float *accEnergy = new float[xwidth * xheight];
float *prevpx    = new float[xwidth * xheight];
float *seam      = new float[xwidth + xheight];

int swap = 0;

for(int y = 0; y < iheight; y++)
for(int x = 0; x < iwidth; x++)
surface[y * xwidth + x] = pixels[y * iwidth + x];

for(int i = 0; i < widthOff; i++) {
// Energy map
for (int y = 0; y < sheight; y++)
for (int x = 0; x < swidth; x++) {
float pxl = x > 0?          grey(surface[y * xwidth + (x - 1)]) : 0;
float pxc =                 grey(surface[y * xwidth +  x     ]);
float pxr = x < swidth - 1? grey(surface[y * xwidth + (x + 1)]) : 0;

energy[y * xwidth + x] = fabs(pxl - pxc) + fabs(pxr - pxc);
}

// Search
for(int x = 0; x < swidth; x++)
accEnergy[x] = energy[x];
float lastX = -1;

if(seamType == 0) {
for(int y = 1; y < sheight; y++)
for(int x = 0; x < swidth; x++) {
float minEnergy = 9999999;
float minPrevX  = x;

for(int px = x - 1; px <= x + 1; px++) {
if(px < 0 || px >= swidth) continue;
if(accEnergy[(y - 1) * xwidth + px] < minEnergy) {
minEnergy = accEnergy[(y - 1) * xwidth + px];
minPrevX  = px;
}
}

accEnergy[y * xwidth + x] = energy[y * xwidth + x] + minEnergy;
prevpx[y * xwidth + x]    = minPrevX;
}

float minEnergy = 9999999;
for(int x = 0; x < swidth; x++) {
float an = accEnergy[(sheight - 1) * xwidth + x];
if((swap == 0 && an < minEnergy) || (swap == 1 && an <= minEnergy)) {
minEnergy = an;
lastX     = x;
}
}

} else {
for(int y = 1; y < sheight; y++)
for(int x = 0; x < swidth; x++) {
float maxEnergy = 0;
float maxPrevX  = x;

for(int px = x - 1; px <= x + 1; px++) {
if(px < 0 || px >= swidth) continue;
if(accEnergy[(y - 1) * xwidth + px] > maxEnergy) {
maxEnergy = accEnergy[(y - 1) * xwidth + px];
maxPrevX  = px;
}
}

accEnergy[y * xwidth + x] = energy[y * xwidth + x] + maxEnergy;
prevpx[y * xwidth + x]    = maxPrevX;
}

float maxEnergy = 0;
for(int x = 0; x < swidth; x++) {
float an = accEnergy[(sheight - 1) * xwidth + x];
if((swap == 0 && an > maxEnergy) || (swap == 1 && an >= maxEnergy)) {
maxEnergy = an;
lastX     = x;
}
}

}

swap = swap == 1? 0 : 1;

if(lastX < 0) break;
for(int y = sheight - 1; y >= 0; y--) {
seam[y] = lastX;
lastX   = prevpx[y * xwidth + (int)lastX];
}

// Copy data
if(widthDown) {
for(int y = 0; y < sheight; y++) {
int seamX = (int)seam[y];
for(int x = 0; x < swidth - 1; x++) {
if(x < seamX) surface[y * xwidth + x] = surface[y * xwidth + x    ];
else          surface[y * xwidth + x] = surface[y * xwidth + x + 1];
}
}
swidth--;

} else {
for(int y = 0; y < sheight; y++) {
int seamX = (int)seam[y];
for(int x = swidth; x >= 0; x--) {
if(x <= seamX) surface[y * xwidth + x] = surface[y * xwidth + x    ];
else           surface[y * xwidth + x] = surface[y * xwidth + x - 1];
}
}
swidth++;
}

}

swap = 0;
for(int i = 0; i < heightOff; i++) {
// Energy map
for (int y = 0; y < sheight; y++)
for (int x = 0; x < swidth; x++) {
float pxl = y > 0?           grey(surface[(y - 1) * xwidth + x]) : 0;
float pxc =                  grey(surface[ y      * xwidth + x]);
float pxr = y < sheight - 1? grey(surface[(y + 1) * xwidth + x]) : 0;

energy[y * xwidth + x] = fabs(pxl - pxc) + fabs(pxr - pxc);
}

// Search
for(int y = 0; y < sheight; y++)
accEnergy[y * xwidth] = energy[y * xwidth];
float lastY = -1;

if(seamType == 0) {
for(int x = 1; x < swidth; x++)
for(int y = 0; y < sheight; y++) {
float minEnergy = 9999999;
float minPrevY  = y;

for(int py = y - 1; py <= y + 1; py++) {
if(py < 0 || py >= sheight) continue;
if(accEnergy[py * xwidth + x - 1] < minEnergy) {
minEnergy = accEnergy[py * xwidth + x - 1];
minPrevY  = py;
}
}

accEnergy[y * xwidth + x] = energy[y * xwidth + x] + minEnergy;
prevpx[y * xwidth + x]    = minPrevY;
}

float minEnergy = 9999999;
for(int y = 0; y < sheight; y++) {
float an = accEnergy[y * xwidth + (swidth - 1)];
if((swap == 0 && an < minEnergy) || (swap == 1 && an <= minEnergy)) {
minEnergy = an;
lastY     = y;
}
}

} else {
for(int x = 1; x < swidth; x++)
for(int y = 0; y < sheight; y++) {
float maxEnergy = 0;
float maxPrevY  = y;

for(int py = y - 1; py <= y + 1; py++) {
if(py < 0 || py >= sheight) continue;
if(accEnergy[py * xwidth + x - 1] > maxEnergy) {
maxEnergy = accEnergy[py * xwidth + x - 1];
maxPrevY  = py;
}
}

accEnergy[y * xwidth + x] = energy[y * xwidth + x] + maxEnergy;
prevpx[y * xwidth + x]    = maxPrevY;
}

float maxEnergy = 0;
for(int y = 0; y < sheight; y++) {
float an = accEnergy[y * xwidth + (swidth - 1)];
if((swap == 0 && an > maxEnergy) || (swap == 1 && an >= maxEnergy)) {
maxEnergy = an;
lastY     = y;
}
}

}

swap = swap == 1? 0 : 1;

if(lastY < 0) break;
for(int x = swidth - 1; x >= 0; x--) {
seam[x] = lastY;
lastY   = prevpx[(int)lastY * xwidth + x];
}

// Copy data
if(heightDown) {
for(int x = 0; x < swidth; x++) {
int seamY = (int)seam[x];
for(int y = 0; y < sheight - 1; y++) {
if(y < seamY) surface[y * xwidth + x] = surface[ y      * xwidth + x];
else          surface[y * xwidth + x] = surface[(y + 1) * xwidth + x];
}
}
sheight--;

} else {
for(int x = 0; x < swidth; x++) {
int seamY = (int)seam[x];
for(int y = sheight; y >= 0; y--) {
if(y <= seamY) surface[y * xwidth + x] = surface[ y      * xwidth + x];
else           surface[y * xwidth + x] = surface[(y - 1) * xwidth + x];
}
}
sheight++;

}

}

// Copy to output
for(int y = 0; y < fheight; y++)
for(int x = 0; x < fwidth;  x++)
output[y * fwidth + x] = surface[y * xwidth + x];

delete surface;
delete energy;
delete accEnergy;
delete prevpx;
delete seam;

return 0;
}
