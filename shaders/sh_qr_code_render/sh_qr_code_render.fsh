varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec4 bg;
uniform vec4 fg;

void main() {
	vec4 col = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	gl_FragColor = col.r == 0.? fg : vec4(0.);
}