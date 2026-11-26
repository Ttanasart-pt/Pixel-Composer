varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int   index;
uniform int   channel;

uniform vec2  range;
uniform float shift;

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

vec3 oklab2rgb(vec3 c) {
	const mat3 kLMStoCONE = mat3(
         4.0767245293, -1.2681437731, -0.0041119885,
        -3.3072168827,  2.6093323231, -0.7034763098,
         0.2307590544, -0.3411344290,  1.7068625689);
    
	c = kLMStoCONE * (c * c * c);
	c = pow(c, vec3(1. / 2.2));
	
    return c;
}

void main() {
	float minv = min(range.x, range.y);
	float maxv = max(range.x, range.y);
	float rval = v_vTexcoord.x;
	float val  = fract(fract(rval + shift) + 1.);
	
	vec4  base = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	
	vec3 clr  = vec3(0.);
         
    if(channel == 0) {
			 if(index == 0) clr[0] = val;
		else if(index == 1) clr[1] = val;
		else if(index == 2) clr[2] = val;
		
    } else if(channel == 1) {
    		 if(index == 0) clr = vec3(val, 1., 1.);
		else if(index == 1) clr = vec3(0., val, 1.);
		else if(index == 2) clr = vec3(0., 0., val);
		clr = hsv2rgb(clr);
		
    } else if(channel == 2) {
			 if(index == 0) clr = vec3(val, 0., 0.);
		else if(index == 1) clr = vec3(1., val, 1.);
		else if(index == 2) clr = vec3(.7, .37, val);
		clr = oklab2rgb(clr);
    } 
	
	if(rval < minv || rval > maxv) clr *= .75;
	gl_FragColor = vec4(clr, base.a);
}