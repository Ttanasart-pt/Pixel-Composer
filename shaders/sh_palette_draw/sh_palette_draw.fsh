varying vec2 v_vTexcoord;
varying vec4 v_vColour;

#define PI 3.14159265358979323846

#ifdef _YY_HLSL11_ 
	#define PALETTE_LIMIT 1024 
#else 
	#define PALETTE_LIMIT 256 
#endif

uniform vec4  palette[PALETTE_LIMIT];
uniform int   paletteAmount;

uniform vec2  dimension;

uniform int   pattern;
uniform float pShift;
uniform float pScale;
uniform int   overflow;

uniform vec2  position;
uniform float rotation;
uniform vec2  scale;

float pmod(float _t, float _n) { return mod(mod(_t, _n) + _n, _n); }

void main() {
	vec2  uv   = v_vTexcoord;
	vec2  pos  = position / dimension;
	float ang  = radians(rotation);
	float pamo = float(paletteAmount);
	gl_FragColor = vec4(0.);
	
	uv -= .5;
	uv *= mat2(cos(ang), -sin(ang), sin(ang), cos(ang));
	uv /= scale;
	uv += .5;
	uv -= pos - .5;
	
	float pval = 0.;
	
	if(pattern == 0) {
		pval = uv.x;
		
	} else if(pattern == 1) {
		float dist = distance(uv, pos) * 2.;
		pval = dist;
		
	} else if(pattern == 2) {
		float angl = atan(uv.x - .5, uv.y - .5) + PI;
		      angl /= PI * 2.;
		      angl *= scale.x;
		pval = angl;
		
	} else if(pattern == 3) {
		float dist = (abs(uv.x - pos.x) + abs(uv.y - pos.y)) * 1.;
		pval = dist;
		
	} 
	
	pval = (pval - pShift) * pScale;
	
	float find = 0.;
	     if(overflow == 0) find = pmod(pval * pamo, pamo);
	else if(overflow == 1) find = pamo - abs(pmod(pval * pamo, pamo * 2. - 1.) - pamo);
	else if(overflow == 2) find = clamp(pval * pamo, 0., pamo - 1.);
	
	gl_FragColor = palette[int(find)];
		
} 