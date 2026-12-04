#pragma use(uv)
#region -- uv -- [1779523757.7465837]
    uniform sampler2D uvMap;
    uniform int   useUvMap;
    uniform float uvMapMix;

    vec2 getUV(in vec2 uv) {
        if(useUvMap == 0) return uv;

        vec2 vuv   = texture2D( uvMap, uv ).xy;
             vuv.y = 1.0 - vuv.y;

        vec2 vtx = mix(uv, vuv, uvMapMix);
        return vtx;
    }
    
    vec2 getUVA(in vec2 uv, out float alpha) {
        if(useUvMap == 0) {
            alpha = 1.0;
            return uv;
        }

        vec4 samUV = texture2D( uvMap, uv );
        vec2 vuv = vec2(samUV.x, 1. - samUV.y);
        alpha    = samUV.a;

        vec2 vtx = mix(uv, vuv, uvMapMix);
        return vtx;
    }
#endregion -- uv --

// Gabor noise
// By shader god Inigo Quilez (https://iquilezles.org)
// MIT License

varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float seed;
uniform int   pattern;

uniform vec2      alignment;
uniform int       alignmentUseSurf;
uniform sampler2D alignmentSurf;

uniform vec2      sharpness;
uniform int       sharpnessUseSurf;
uniform sampler2D sharpnessSurf;

uniform vec2      rotation;
uniform int       rotationUseSurf;
uniform sampler2D rotationSurf;

uniform vec2      pScale;
uniform int       pScaleUseSurf;
uniform sampler2D pScaleSurf;

uniform vec2  dimension;
uniform vec2  pPosition;
uniform float trRotation;

uniform float randomCell;
uniform float randomAng;

uniform vec2  augment;
uniform vec2  levelIn, levelOut; float applyLevel(float v) { return mix(levelOut.x, levelOut.y, (v - levelIn.x) / (levelIn.y - levelIn.x)); }

vec2 hash(vec2 p) { return fract(sin(vec2(
	dot(p, vec2(127.1324, 311.7874)) * (152.6178612 + mod(seed, 10000.) / 100.), 
	dot(p, vec2(269.8355, 183.3961)) * (437.5453123 + mod(seed, 10000.) / 100.)
)) * 43758.5453); }

float gabor_wave(in vec2 p, in float _align, in float _sharp, in float _rot) {
    vec2  ip = floor(p);
    vec2  fp = fract(p);
    
    float fa = _sharp;
	float fr = _align * 6.283185;
    float rt = _rot;
	
    float av = 0.;
    float at = 0.;
	
	for( int j = -2; j <= 2; j++ )
    for( int i = -2; i <= 2; i++ ) {		
        vec2  o = vec2( i, j );
        vec2  h = hash(ip + o) * randomCell;
        vec2  r = fp - (o + h);

		vec2 hs = hash(ip + o + augment) * randomAng;
        vec2  k = normalize(-1.0 + 2.0 * hs);
		
        float d  = dot(r, r);
        float l  = dot(r, k) + rt;
        float w  = exp(-fa * d);
        
		if(pattern == 0) {
	        float rr = fr * l + rt;
	        
	        av += w * cos(rr);
	        at += w;
	        
		} else if(pattern == 1) {
			float ds = length(r);
			float sn = sin(ds * fr + rt + k.x * 6.283185);
			
			av += w * sn;
			at += w;
		}
	}
  
    return av / max(.001, at);
}

void main() {
	#region params
		vec2 sca = pScale;
		if(pScaleUseSurf == 1) {
			vec4 _vMap = texture2D( pScaleSurf, v_vTexcoord );
			sca = vec2(mix(pScale.x, pScale.y, (_vMap.r + _vMap.g + _vMap.b) / 3.));
		}
		
		float rot = rotation.x;
		if(rotationUseSurf == 1) {
			vec4 _vMap = texture2D( rotationSurf, v_vTexcoord );
			rot = mix(rotation.x, rotation.y, (_vMap.r + _vMap.g + _vMap.b) / 3.);
		}
		rot = radians(rot);
		
		float align = alignment.x;
		if(alignmentUseSurf == 1) {
			vec4 _vMap = texture2D( alignmentSurf, v_vTexcoord );
			align = mix(alignment.x, alignment.y, (_vMap.r + _vMap.g + _vMap.b) / 3.);
		}
		
		float sharp = sharpness.x;
		if(sharpnessUseSurf == 1) {
			vec4 _vMap = texture2D( sharpnessSurf, v_vTexcoord );
			sharp = mix(sharpness.x, sharpness.y, (_vMap.r + _vMap.g + _vMap.b) / 3.);
		}
	#endregion
	
	float r      = radians(trRotation);
	float uva    = 1.;
	vec2  vtx    = getUVA(v_vTexcoord, uva);
	vec2  pos    = vtx;
	      pos.x *= (dimension.x / dimension.y);
          pos    = (pos - pPosition / dimension) * mat2(cos(r), -sin(r), sin(r), cos(r)) * sca;
    
	float f = gabor_wave(pos, align, sharp, rot);
	      f = applyLevel(.5 + .5 * f);
	
    gl_FragColor = vec4( f,f,f, 1. ) * v_vColour;
    gl_FragColor.a *= uva;
}