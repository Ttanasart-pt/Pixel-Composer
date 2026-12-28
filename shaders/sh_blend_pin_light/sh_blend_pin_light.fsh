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

vec4 maxx(vec4 a, vec4 b) { return vec4(max(a.r, b.r), max(a.g, b.g), max(a.b, b.b), max(a.a, b.a)); }
vec4 minn(vec4 a, vec4 b) { return vec4(min(a.r, b.r), min(a.g, b.g), min(a.b, b.b), min(a.a, b.a)); }

void main() {
	vec4 _col0 = texture2D( gm_BaseTexture, v_vTexcoord );
	vec2 _frtx = tile_type == 1? fract(v_vTexcoord * dimension) : v_vTexcoord;
	vec4 _col1 = texture2D( fore, _frtx );
	
	vec4 base  = _col0 * (1. - opacity);
	
	//////////////////////////////////////////////////////////////////////////////////////////////////////////////
		
		float lum   = dot(_col1.rgb, vec3(0.2126, 0.7152, 0.0722));
		vec4  blend = lum > .5? maxx(_col0, 2. * (_col1 - .5)) : minn(_col0, 2. * _col1);
	
	//////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	vec4  mx  = base + blend * opacity;
	float po  = _col1.a * opacity * sampleMask();
	float al  = _col1.a + _col0.a * (1. - _col1.a);
	vec4  res = mix(_col0, mx, po);
	
	res.rgb /= al;
	
	     if(preserveAlpha == 0) res.a = res.a;
	else if(preserveAlpha == 1) res.a = _col0.a;
	else if(preserveAlpha == 2) res.a = _col1.a;
	
    gl_FragColor = res * v_vColour;
}
