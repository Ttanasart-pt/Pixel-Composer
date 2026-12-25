varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int    useMask;
uniform sampler2D mask;
uniform vec2   sizeRange;

float pfract(in float f) { return fract(fract(f) + 1.); }
vec2  pfract(in vec2  f) { return vec2(pfract(f.x), pfract(f.y)); }

void main() {
    vec4 c = texture2D( gm_BaseTexture, v_vTexcoord );
    
    vec2 regSiz = c.zw - c.xy;
    if(regSiz.x > 1.) c.xz = vec2(0.,1.);
    if(regSiz.y > 1.) c.yw = vec2(0.,1.);
    
    vec2 reg0 = pfract(c.xy);
    vec2 reg1 = pfract(c.zw);
    vec2 p  = (reg0 + reg1) / 2.;
    
	if(c.rgb == vec3(0.)) { gl_FragColor = vec4(0.); return; }
	
	if(useMask == 1) {
		vec4  m   = texture2D( mask, p );
		float sel = (m.r + m.g + m.b) / 3. * m.a;
		if(sel == 0.) { gl_FragColor = vec4(0.); return; }
	}
	
	if(reg1.x < reg0.x) reg1.x += 1.;
	if(reg1.y < reg0.y) reg1.y += 1.;
	
	float s = abs(reg1.x - reg0.x) * abs(reg1.y - reg0.y);
	      s = (s - sizeRange[0]) / (sizeRange[1] - sizeRange[0]);
	
	gl_FragColor = vec4( s,s,s,1. ) * v_vColour;
}
