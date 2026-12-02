varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int   useWhite;
uniform float whiteIntens;
uniform vec4  whitePoint;

uniform int   useTemp;
uniform float tempIntens;
uniform float tempBase;
uniform float tempTarg;

float ln(float x) { return log(x) / log(2.71828); }

vec3 temp_to_rgb(float temp) {
	float red = temp > 66.? 329.698727446  * pow(temp - 60., -0.1332047592) : 255.;
	float grn = temp > 66.? 288.1221695283 * pow(temp - 60., -0.0755148492) : 99.4708025861 * ln(temp) - 161.1195681661;
	float blu = temp >= 66.? 255. : (temp > 19.? 138.5177312231 * ln(temp - 10.) - 305.0447927307 : 0.);
	
	vec3 lightColor = vec3(red, grn, blu) / 255.;
	return lightColor;
}

void main() {
	vec4  base = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	
	if(useWhite == 1) {
		base.rgb = mix(base.rgb, base.rgb / whitePoint.rgb, whiteIntens);
	}
	
	if(useTemp == 1) {
		vec4  wbas = vec4(temp_to_rgb(tempBase / 100.), 1.);
		vec4  wtrg = vec4(temp_to_rgb(tempTarg / 100.), 1.);
		
		base = mix(base, base * (wtrg / wbas), tempIntens);
	}
	
	gl_FragColor = base;
}