varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int    useMask;
uniform sampler2D mask;
uniform sampler2D colorMap;

uniform vec2   anchor;

float pfract(in float f) { return fract(fract(f) + 1.); }
vec2  pfract(in vec2  f) { return vec2(pfract(f.x), pfract(f.y)); }

void main() {
    vec4 c = texture2D( gm_BaseTexture, v_vTexcoord );
    
    vec2 regSiz = c.zw - c.xy;
    if(regSiz.x > 1.) c.xz = vec2(0.,1.);
    if(regSiz.y > 1.) c.yw = vec2(0.,1.);
    
    vec2 reg0 = pfract(c.xy);
    vec2 reg1 = pfract(c.zw);
    vec2 p = mix(reg0, reg1, anchor);
    
	gl_FragColor = c;
	
	if(c.rgb == vec3(0.)) return;

	if(useMask == 1) {
		vec4  m   = texture2D( mask, p );
		float sel = (m.r + m.g + m.b) / 3. * m.a;
		if(sel == 0.) { gl_FragColor = vec4(0.); return; }
	}
	
	gl_FragColor = texture2D( colorMap, p ) * v_vColour;
}
