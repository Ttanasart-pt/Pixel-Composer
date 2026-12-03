varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform sampler2D surface0;
uniform sampler2D surface1;

void main() {
	vec4 s0 = v_vColour * texture2D(surface0, v_vTexcoord);
	vec4 s1 = v_vColour * texture2D(surface1, v_vTexcoord);
	
	gl_FragColor = vec4(1., 1., 1., s0 == s1? 0. : 1.);
}