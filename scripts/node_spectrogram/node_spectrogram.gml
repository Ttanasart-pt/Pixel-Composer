function Node_Spectrogram(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Audio Spectrogram";
	dimension_index = 1;
	
	newInput( 0, nodeValue_AudioBit( "Audio" )).setRequired();
	
	////- =Output
	newInput( 1, nodeValue_Dimension());
	
	////- =Sampling
	newInput( 2, nodeValue_Int( "Window Size", 1000 ));
	
	////- =FFT
	newInput( 4, nodeValue_EScroll( "Preprocess Function", 0, [ "None", "Hann", "Blackman" ] ));
	newInput( 5, nodeValue_EScroll( "Frequency Scaling",   0, [ "Linear", "Logarithmic" ]    ));
	newInput( 6, nodeValue_EScroll( "Amplitude Scaling",   1, [ "Linear", "Logarithmic" ]    ));
	
	////- =Rendering
	newInput( 7, nodeValue_Curve(    "Curve", CURVE_DEF_01    )).setDisplayData({update_edit: false});
	newInput( 3, nodeValue_Gradient( "Color", gra_black_white ));
	// 8
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 0, 
		[ "Output",    false ],  1, 
		[ "Sampling",  false ],  2, 
		[ "FFT",       false ],  4,  5,  6, 
		[ "Rendering", false ],  7,  3, 
	];
	
	////- Nodes
	
	temp_surface = [noone];
	
	static update = function(_frame = CURRENT_FRAME) { 
		#region data
			var _aud  = getInputData( 0);
			
			var _wins = getInputData( 2); _wins = max(4,_wins);
			
			var _prep = getInputData( 4);
			var _freq = getInputData( 5);
			var _ampl = getInputData( 6);
			
			var _dim  = getInputData( 1);
			
			var _crv  = getInputData( 7);
			var _gra  = getInputData( 3);
			
			if(!is(_aud, audioObject)) return;
		#endregion
		
		if(IS_PLAYING && !IS_FIRST_FRAME) return;
		
		var _outData = outputs[0].getValue();
		
		var _chs     = _aud.getChannel();
		var _rawData = _aud.getData();
		
		_outData = array_verify(_outData, _chs);
		outputs[0].setValue(_outData);
		
		temp_surface[0] = surface_verify(temp_surface[0], _dim[0], _dim[1], surface_r32float);
		var temp_buff   = buffer_create(_dim[0] * _dim[1] * 4, buffer_fixed, 1);
		
		spectogram_setWindow(_wins, _prep);
		spectogram_setAxis(_freq, _ampl);
		
		for( var ch = 0; ch < _chs; ch++ ) {
			var _chDat  = _rawData[ch];
			
			var _datAmo = array_length(_chDat);
			var _datBuf = buffer_create(_datAmo * 8, buffer_fixed, 1); buffer_to_start(_datBuf);
			for( var i = 0; i < _datAmo; i++ ) buffer_write(_datBuf, buffer_f64, _chDat[i]);
			
			spectogram_setData(buffer_get_address(_datBuf), _datAmo);
			spectogram_setOutput(buffer_get_address(temp_buff), _dim[0], _dim[1]);
			spectogram_process();
			
			buffer_set_surface(temp_buff, temp_surface[0], 0);
			_outData[ch] = surface_verify(_outData[ch], _dim[0], _dim[1]);
			
			surface_set_shader(_outData[ch], sh_spectrogram_render);
				shader_set_gradient(_gra);
				shader_set_cr( "bright", _crv );
				
				draw_surface(temp_surface[0], 0, 0);
			surface_reset_shader();
			
			buffer_delete(_datBuf);
		}
		
		buffer_delete(temp_buff);
	}
	
}

/*[cpp] spectogram
#define _USE_MATH_DEFINES

#include <cmath>
#include <cstdint>
#include <cstring>
#include <algorithm>

using namespace std;

double* currData;
float* currOutput;

int width;  // time sample amount
int height; // fft output size

int freqScal; // 0: linear, 1: log
int amplScal; // 0: linear, 1: log
int dataSize;

int windowSize;
int windowFn;

struct Complex {
    double re;
    double im;
};

Complex* _fft(Complex* data, int length) {
    int halfLength = length / 2;
    double theta = 2 * M_PI / static_cast<double>(length);

    if (length <= 1)
        return data;

    Complex* even = new Complex[halfLength];
    Complex* odd = new Complex[halfLength];

    for (int i = 0; i < halfLength; i++) {
        even[i] = data[i * 2];
        odd[i]  = data[i * 2 + 1];
    }

    even = _fft(even, halfLength);
    odd  = _fft(odd, halfLength);

    Complex* output = new Complex[length];

    for (int k = 0; k < halfLength; ++k) {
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

double FFT(double* data, float* output, int length) {
    Complex* complexData = new Complex[length];

    double TAU  = 2 * M_PI;
    double iLen = 1. / static_cast<double>(length);

    switch(windowFn) {
        case 1 : // Hann
            for (int i = 0; i < length; i++) {
                double window = .5 * (1 - cos(TAU * i * iLen));
                complexData[i].re = data[i] * window;
                complexData[i].im = 0.;
            }
            break;

        case 2 : // Hamming
            for (int i = 0; i < length; i++) {
                double window = .42 - .5 * cos(TAU * i * iLen) + .08 * cos(2 * TAU * i * iLen);
                complexData[i].re = data[i] * window;
                complexData[i].im = 0.;
            }
            break;

        default : // no window
            for (int i = 0; i < length; i++) {
                complexData[i].re = data[i];
                complexData[i].im = 0.;
            }
            break;

    }

    double logLen = log2(static_cast<double>(length));
    if(logLen == 0) return 0;
    
    int padLen = static_cast<int>(pow(2, ceil(logLen)));

    Complex* paddedData = new Complex[padLen];
    for (int i = 0; i < length; i++) 
        paddedData[i] = complexData[i];
    
    for (int i = length; i < padLen; i++) {
        paddedData[i].re = 0.;
        paddedData[i].im = 0.;
    }

    Complex* rawResult = _fft(paddedData, padLen);
    int resultLength = padLen / 2 + 1;
    
    for (int i = 0; i < resultLength; i++) {
        Complex c = rawResult[resultLength - 1 - i];
        
        float len = sqrt(c.re * c.re + c.im * c.im);
        output[i] = static_cast<float>(len);
    }
    
    delete[] rawResult;
    delete[] paddedData;

    return resultLength;
}

cfunction double spectogram_setData(void* _data, double _size) {
	currData = (double*)_data;
	dataSize = static_cast<int>(_size);
	return 0;
}

cfunction double spectogram_setOutput(void* _output, double _width, double _height) {
	currOutput = (float*)_output;
	width  = static_cast<int>(_width);
	height = static_cast<int>(_height);
	return 0;
}

cfunction double spectogram_setWindow(double _windowSize, double _windowFn) {
	windowSize = static_cast<int>(_windowSize);
	windowFn   = static_cast<int>(_windowFn);
	return 0;
}

cfunction double spectogram_setAxis(double _freqScal, double _amplScal) {
	freqScal = static_cast<int>(_freqScal);
	amplScal = static_cast<int>(_amplScal);
	return 0;
}

cfunction double spectogram_process() {
	float minVal =  999999;
    float maxVal = -999999;
	
    for(int x = 0; x < width; x++) {
        int t = static_cast<int>((static_cast<double>(x) / width) * dataSize);
        int winStart = max(0, t - windowSize / 2);
        int winEnd   = min(dataSize, t + windowSize / 2);

        int len = winEnd - winStart;
        double* audioWin = new double[len];
        float* fftResult = new float[len];

        memcpy(audioWin, currData + winStart, len * sizeof(double));
        
        double flen = FFT(audioWin, fftResult, len);
		
        if(flen > 1.)
        for(int y = 0; y < height; y++) {
            double f = static_cast<double>(y) / height;
            double pp;

            if (freqScal == 1)
                 pp = pow(flen, f) - 1.; // log
            else pp = f * flen; // linear
            
            int   pos = static_cast<int>(pp);
            float val = pos < flen ? fftResult[pos] : 0.;
            
            if(amplScal == 1) 
            	val = log(1.f + val);

            currOutput[y * width + x] = val;
            minVal = min(minVal, val);
            maxVal = max(maxVal, val);
        }

        delete[] audioWin;
        delete[] fftResult;
    }

    for(int x = 0; x < width;  x++)
    for(int y = 0; y < height; y++) 
        currOutput[y * width + x] = (currOutput[y * width + x] - minVal) / (maxVal - minVal);
    
	return 0;
}
*/