
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif


#include <cstdint>
#include <cmath>
#include <algorithm>

float* currSurface; // 32 bit?
int    currCount;

cfunction double histogram_setSurface(void* buff, double pxCount) {
currSurface = (float*)buff;
currCount   = (int)pxCount;
return 0.;
}

cfunction double histogram_sample(void* buff, double resolution) {
double* outputBuff = (double*)buff;
double  maxx = 0.;

for(int i = 0; i < currCount; i++) {
float br = currSurface[i];
if(br < 0) continue;

int bk = (int)floor(br * resolution);
outputBuff[bk]++;
maxx = std::max(maxx, outputBuff[bk]);
}

return maxx;
}

