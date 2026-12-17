varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int    useMask;
uniform sampler2D mask;

uniform sampler2D textureMap;
uniform vec2  rotationRandom;
uniform float seed;

float pfract(in float f) { return fract(fract(f) + 1.); }
vec2  pfract(in vec2  f) { return vec2(pfract(f.x), pfract(f.y)); }

float random (in vec2 st, float seed) { return fract(sin(dot(st.xy + mod(seed, 100000.) / 10., vec2(1892.9898, 78.23453))) * 437.54123); }

void main() {
    vec4 c = texture2D( gm_BaseTexture, v_vTexcoord );
    vec2 p = (pfract(c.xy) + pfract(c.zw)) / 2.;
    
	if(c.rgb == vec3(0.)) {
		gl_FragColor = vec4(0.);
		return;
	}
	
	if(useMask == 1) {
		vec4  m   = texture2D( mask, p );
		float sel = (m.r + m.g + m.b) / 3. * m.a;
		if(sel == 0.) { gl_FragColor = vec4(0.); return; }
	}
	
	vec2 tl = c.xy;
	vec2 br = c.zw;
	
	vec2  t = (v_vTexcoord - tl) / (br - tl);
	float r = mix(rotationRandom.x, rotationRandom.y, random(fract(c.xy), seed));
	t = (t - .5) * mat2(cos(r), -sin(r), sin(r), cos(r)) + .5;
	
	gl_FragColor = texture2D( textureMap, t ) * v_vColour;
}
