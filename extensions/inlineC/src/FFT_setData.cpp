
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#define _USE_MATH_DEFINES

#include <cmath>
#include <cstdint>

using namespace std;

struct Complex {
double re;
double im;
};

double* data;
double* output;

uint32_t size;
uint32_t windowFn;

Complex* _fft(Complex* data, uint32_t length) {
uint32_t halfLength = length / 2;
double theta = 2 * M_PI / static_cast<double>(length);

if (length <= 1)
return data;

Complex* even = new Complex[halfLength];
Complex* odd = new Complex[halfLength];

for (uint32_t i = 0; i < halfLength; i++) {
even[i] = data[i * 2];
odd[i]  = data[i * 2 + 1];
}

even = _fft(even, halfLength);
odd  = _fft(odd, halfLength);

Complex* output = new Complex[length];

for (uint32_t k = 0; k < halfLength; ++k) {
Complex t;
t.re = cos(-theta * k) * odd[k].re - sin(-theta * k) * odd[k].im;
t.im = sin(-theta * k) * odd[k].re + cos(-theta * k) * odd[k].im;

output[k].re = even[k].re + t.re;
output[k].im = even[k].im + t.im;
output[k + halfLength].re = even[k].re - t.re;
output[k + halfLength].im = even[k].im - t.im;
}

delete[] even;
delete[] odd;
return output;
}

cfunction double FFT_setData(void* _data, double _size) {
data = (double*)_data;
size = static_cast<uint32_t>(_size);
return 0;
}

cfunction double FFT_setOutput(void* _output) {
output = (double*)_output;
return 0;
}

cfunction double FFT_setWindow(double _windowFn) {
windowFn = static_cast<int>(_windowFn);
return 0;
}

cfunction double cfunc_FFT() {
Complex* complexData = new Complex[size];

double TAU  = 2 * M_PI;
double iLen = 1. / static_cast<double>(size);

switch(windowFn) {
case 1 : // Hann
for (uint32_t i = 0; i < size; i++) {
double window = .5 * (1 - cos(TAU * i * iLen));
complexData[i].re = data[i] * window;
complexData[i].im = 0.;
}
break;

case 2 : // Hamming
for (uint32_t i = 0; i < size; i++) {
double window = .42 - .5 * cos(TAU * i * iLen) + .08 * cos(2 * TAU * i * iLen);
complexData[i].re = data[i] * window;
complexData[i].im = 0.;
}
break;

default : // no window
for (uint32_t i = 0; i < size; i++) {
complexData[i].re = data[i];
complexData[i].im = 0.;
}
break;

}

double logLen = log2(static_cast<double>(size));
if(logLen == 0) return 0;

uint32_t padLen = static_cast<uint32_t>(pow(2, ceil(logLen)));

Complex* paddedData = new Complex[padLen];
for (uint32_t i = 0; i < size; i++)
paddedData[i] = complexData[i];

for (uint32_t i = size; i < padLen; i++) {
paddedData[i].re = 0.;
paddedData[i].im = 0.;
}

Complex* rawResult = _fft(paddedData, padLen);
uint32_t resultLength = padLen / 2 + 1;

for (uint32_t i = 0; i < resultLength; i++) {
Complex c = rawResult[resultLength - 1 - i];

float len = sqrt(c.re * c.re + c.im * c.im);
output[i] = len;
}

delete[] rawResult;
delete[] paddedData;

return resultLength;
}
