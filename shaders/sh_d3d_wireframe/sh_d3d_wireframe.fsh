varying vec4 v_vColour;
varying vec4 v_vViewPos;

uniform vec4 blend;
uniform vec4 obj_color;

void main() {
    float fDepth = v_vViewPos.z;
    
    gl_FragData[0] = v_vColour * blend * obj_color;
    gl_FragData[1] = vec4(0.);
    gl_FragData[2] = vec4(vec3(fDepth), 1.);
}
