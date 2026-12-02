varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float minTemp;
uniform float maxTemp;

float ln(float x) { return log(x) / log(2.71828); }

vec3 temp_to_rgb(float _temp) {
	float temp = _temp / 100.;
	float red = temp > 66.? 329.698727446  * pow(temp - 60., -0.1332047592) : 255.;
	float grn = temp > 66.? 288.1221695283 * pow(temp - 60., -0.0755148492) : 99.4708025861 * ln(temp) - 161.1195681661;
	float blu = temp >= 66.? 255. : (temp > 19.? 138.5177312231 * ln(temp - 10.) - 305.0447927307 : 0.);
	
	vec3 lightColor = vec3(red, grn, blu) / 255.;
	return lightColor;
}

void main() {
	float temp = mix(minTemp, maxTemp, v_vTexcoord.x);
	vec4  base = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	gl_FragColor = vec4(temp_to_rgb(temp), base.a);
}