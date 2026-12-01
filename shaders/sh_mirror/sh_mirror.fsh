varying vec2 v_vTexcoord;
varying vec4 v_vColour;

#define TAU 6.283185307179586
#define PI  3.141592653589793

uniform vec2  dimension;
uniform vec2  position;
uniform float angle;

uniform int   invert;
uniform int   bothSide;
uniform int   flip;

uniform vec2  pre_position;

void main() {
	vec2  ps = v_vTexcoord;
	vec2  px = v_vTexcoord * dimension - position;
	float pangle, fangle;
	
	fangle = radians(angle) + float(invert) * PI;
	pangle = atan(px.y, px.x) + fangle;
	pangle = TAU - (pangle - floor(pangle / TAU) * TAU); 
	gl_FragData[1] = vec4(vec3(pangle < PI? 1. : 0.), 1.);
	
	if(bothSide == 1 || pangle < PI) {
		float alph = (fangle + PI) - (pangle + fangle);
		float iang = (fangle + PI) + alph;
		float dist = length(px);
		
		if(flip == 1) {
			float fright = fangle + PI / 2.;
			iang = fright - (iang - fright);
		}
		
		ps  = position;
		ps += vec2(cos(iang), -sin(iang)) * dist;
		ps /= dimension;
	} 
	
	vec2 of = pre_position / dimension;
	vec4 cc = vec4(0.);
	if(bothSide == 1) cc += texture2D( gm_BaseTexture, v_vTexcoord - of );
		
	if(ps.x > 0. && ps.x < 1. && ps.y > 0. && ps.y < 1.)
		cc += texture2D( gm_BaseTexture, ps - of );
		
	gl_FragData[0] = cc * v_vColour;
}
