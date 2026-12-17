varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2 level;

void main() {
	vec4  surf = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	if(surf.a <= 0.) {
		gl_FragColor = vec4(-1., 0., 0., 0.);
		return;
	}
	
	float grey = (surf.r + surf.g + surf.b) / 3. * surf.a;
	      grey = (grey - level.x) / (level.y - level.x);
	if(grey < 0. || grey > 1.) grey = -1.;
	
	gl_FragColor = vec4(grey, 0., 0., 0.);
}