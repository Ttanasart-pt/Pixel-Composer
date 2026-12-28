varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2 dimension;
uniform int tile_type;

uniform int useMask;
uniform int maskAlpha;
uniform sampler2D mask;

float sampleMask() {
	if(useMask == 0) return 1.;
	vec4 m = texture2D( mask, v_vTexcoord );
	return maskAlpha == 1? m.a : (m.r + m.g + m.b) / 3. * m.a;
}

uniform int preserveAlpha;
uniform sampler2D fore;
uniform float opacity;

void main() {
	vec4 _cBg = texture2D( gm_BaseTexture, v_vTexcoord );
	
	vec2 fore_tex = v_vTexcoord;
	     if(tile_type == 0) fore_tex = v_vTexcoord;
	else if(tile_type == 1) fore_tex = fract(v_vTexcoord * dimension);
	
	vec4 _cFg = texture2D( fore, fore_tex );
	float fa  = _cFg.a * opacity * sampleMask();
	
	float al = fa + _cBg.a * (1. - fa);
	if(al == 0.) { gl_FragColor = vec4(0.); return; }
	
	vec4 res = ((_cFg * fa) + (_cBg * _cBg.a * (1. - fa))) / al;
	
	     if(preserveAlpha == 0) res.a = al;
	else if(preserveAlpha == 1) res.a = _cBg.a;
	else if(preserveAlpha == 2) res.a = _cFg.a;
	
    gl_FragColor = res * v_vColour;
}
