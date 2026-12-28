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
	vec4 _col0 = texture2D( gm_BaseTexture, v_vTexcoord );
	vec2 _frtx = tile_type == 1? fract(v_vTexcoord * dimension) : v_vTexcoord;
	vec4 _col1 = texture2D( fore, _frtx );
	
	//////////////////////////////////////////////////////////////////////////////////////////////////////////////
		
		_col1.rgb *= _col1.a;
		vec4 blend = 1. - (1. - _col0) * (1. - _col1);
	
	//////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	vec4  res = mix(_col0, blend, opacity * sampleMask());
	float al  = _col1.a + _col0.a * (1. - _col1.a);
	res.rgb  /= al;
	
	     if(preserveAlpha == 0) res.a = res.a;
	else if(preserveAlpha == 1) res.a = _col0.a;
	else if(preserveAlpha == 2) res.a = _col1.a;
	
    gl_FragColor = res * v_vColour;
}
