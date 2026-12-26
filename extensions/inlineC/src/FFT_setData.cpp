
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#define _USE_MATH_DEFINES

#include <cmath>
#include <cstdint>
#include <complex>
#include <vector>

using namespace std;

double* currData;
double* output;

uint32_t currSize;
uint32_t windowFn;

cfunction double FFT_setData(void* _data, double _size) {
currData = (double*)_data;
currSize = static_cast<uint32_t>(_size);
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

static void transform(vector<complex<double>>& values, bool inverse) {
const size_t n = values.size();

// Bit-reversal permutation.
for (size_t i = 1, j = 0; i < n; ++i) {
size_t bit = n >> 1;
while (j & bit) {
j ^= bit;
bit >>= 1;
}
j ^= bit;

if (i < j) {
complex<double> temp = values[i];
values[i] = values[j];
values[j] = temp;
}
}

const double pi = acos(-1.0);

for (size_t len = 2; len <= n; len <<= 1) {
const double angle = (inverse ? 2.0 : -2.0) * pi / len;
const complex<double> step(cos(angle), sin(angle));

for (size_t start = 0; start < n; start += len) {
complex<double> factor(1.0, 0.0);

for (size_t k = 0; k < len / 2; ++k) {
const complex<double> even = values[start + k];
const complex<double> odd =
values[start + k + len / 2] * factor;

values[start + k] = even + odd;
values[start + k + len / 2] = even - odd;
factor *= step;
}
}

if (len == n) break;
}

if (inverse) {
for (size_t i = 0; i < n; ++i) {
values[i] /= static_cast<double>(n);
}
}
}

cfunction double cfunc_FFT() {
if (!currData || !output || currSize == 0 || windowFn > 2) return -1;

size_t paddedSize = 1;
while (paddedSize < currSize) {
paddedSize <<= 1;
}

// The inverse receives its input length through the uint32_t size field.
if (2.0 * paddedSize + 1.0 > 4294967295.0) return -1;

vector<complex<double>> spectrum(paddedSize);
const double tau = 2.0 * acos(-1.0);

for (size_t i = 0; i < currSize; ++i) {
double window = 1.0;
const double phase = tau * static_cast<double>(i) / currSize;

if (windowFn == 1) {
// Hann
window = 0.5 * (1.0 - cos(phase));
} else if (windowFn == 2) {
// Blackman
window = 0.42 - 0.5 * cos(phase)
+ 0.08 * cos(2.0 * phase);
}

spectrum[i] = complex<double>(currData[i] * window, 0.0);
}

transform(spectrum, false);

output[0] = static_cast<double>(currSize);
for (size_t i = 0; i < paddedSize; ++i) {
output[1 + 2 * i] = spectrum[i].real();
output[2 + 2 * i] = spectrum[i].imag();
}

return static_cast<double>(1 + 2 * paddedSize);
}

cfunction double cfunc_IFFT() {
if (!currData || !output || currSize < 3 || currSize % 2 == 0) return -1;

const size_t spectrumSize = (currSize - 1) / 2;

if ((spectrumSize & (spectrumSize - 1)) != 0) return -1;

const double originalSizeValue = currData[0];
if (!isfinite(originalSizeValue) ||
originalSizeValue < 1 ||
originalSizeValue > spectrumSize ||
floor(originalSizeValue) != originalSizeValue) {
return -1;
}

const size_t originalSize = static_cast<size_t>(originalSizeValue);
vector<complex<double>> spectrum(spectrumSize);

for (size_t i = 0; i < spectrumSize; ++i) {
spectrum[i] = complex<double>(
currData[1 + 2 * i],
currData[2 + 2 * i]
);
}

transform(spectrum, true);

for (size_t i = 0; i < originalSize; ++i) {
output[i] = spectrum[i].real();
}

return static_cast<double>(originalSize);
}
