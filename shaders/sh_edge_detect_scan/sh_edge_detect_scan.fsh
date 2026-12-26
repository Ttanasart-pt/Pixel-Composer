#pragma use(sampler_simple)
#region -- sampler_simple -- [1794912035.362913]
    uniform int  sampleMode;
    
    uniform sampler2D uvMap;
    uniform int   useUvMap;
    uniform float uvMapMix;

    vec2 getUV(vec2 tx) {
        if(useUvMap == 1) {
            vec2 map = texture2D(uvMap, tx).xy;
            map.y    = 1.0 - map.y;
            tx       = mix(tx, map, uvMapMix);
        }
        return tx;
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

    vec2 getSamplePos(vec2 pos, float mapBlend) {
        if(useUvMap == 1) {
            vec2 map = texture2D(uvMap, pos).xy;
            map.y    = 1.0 - map.y;
            pos      = mix(pos, map, mapBlend * uvMapMix);
        }

        if(pos.x >= 0. && pos.y >= 0. && pos.x <= 1. && pos.y <= 1.)
            return pos;
        
		     if(sampleMode == 3) return clamp(pos, 0., 1.);
		else if(sampleMode == 4) return fract(pos);
        // 5
		else if(sampleMode == 6) { vec2 sp = vec2(fract(pos.x), pos.y); return sp; } 
		else if(sampleMode == 7) { vec2 sp = vec2(fract(pos.x), pos.y); return sp; } 
		else if(sampleMode == 8) return vec2(fract(pos.x), clamp(pos.y, 0., 1.));
		// 9
		else if(sampleMode == 10) { vec2 sp = vec2(pos.x, fract(pos.y)); return sp; } 
		else if(sampleMode == 11) { vec2 sp = vec2(pos.x, fract(pos.y)); return sp; } 
		else if(sampleMode == 12) return vec2(clamp(pos.x, 0., 1.), fract(pos.y));
		
        return pos;
    }
    vec2 getSamplePos(vec2 pos) { return getSamplePos(pos, 0.); }
    
    vec4 sampleTexture( sampler2D texture, vec2 pos, float mapBlend) {
        if(useUvMap == 1) {
            vec2 map = texture2D(uvMap, pos).xy;
            map.y    = 1.0 - map.y;
            pos      = mix(pos, map, mapBlend * uvMapMix);
        }

        if(pos.x >= 0. && pos.y >= 0. && pos.x <= 1. && pos.y <= 1.)
            return texture2D(texture, pos);
        
			 if(sampleMode <= 1) return vec4(0.);
		else if(sampleMode == 2) return vec4(0.,0.,0., 1.);
		else if(sampleMode == 3) return texture2D(texture, clamp(pos, 0., 1.));
		else if(sampleMode == 4) return texture2D(texture, fract(pos));
        // 5
		else if(sampleMode == 6) { vec2 sp = vec2(fract(pos.x), pos.y); return (sp.y < 0. || sp.y > 1.) ? vec4(0.) : texture2D(texture, sp); } 
		else if(sampleMode == 7) { vec2 sp = vec2(fract(pos.x), pos.y); return (sp.y < 0. || sp.y > 1.) ? vec4(0.,0.,0.,1.) : texture2D(texture, sp); } 
		else if(sampleMode == 8) return texture2D(texture, vec2(fract(pos.x), clamp(pos.y, 0., 1.)));
		// 9
		else if(sampleMode == 10) { vec2 sp = vec2(pos.x, fract(pos.y)); return (sp.x < 0. || sp.x > 1.) ? vec4(0.) : texture2D(texture, sp); } 
		else if(sampleMode == 11) { vec2 sp = vec2(pos.x, fract(pos.y)); return (sp.x < 0. || sp.x > 1.) ? vec4(0.,0.,0.,1.) : texture2D(texture, sp); } 
		else if(sampleMode == 12) return texture2D(texture, vec2(clamp(pos.x, 0., 1.), fract(pos.y)));
		
        return vec4(0.);
    }
    vec4 sampleTexture( sampler2D texture, vec2 pos) { return sampleTexture(texture, pos, 0.); }
#endregion -- sampler_simple --

varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2  dimension;
uniform float radius;
uniform float threshold;
uniform float resolution;
uniform int   rendDist;

uniform int   colorMode;
uniform vec2  levelIn, levelOut; float applyLevel(float v) { return mix(levelOut.x, levelOut.y, (v - levelIn.x) / (levelIn.y - levelIn.x)); }

#define TAU 6.283185307179586

void main() {
	vec2 tx    = 1. / dimension;
	vec2 px    = v_vTexcoord * dimension;
	vec4 baseC = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	
	float angular_sample = resolution * TAU * 2.;
	baseC.rgb *= baseC.a;
	
	bool  isEdge = false;
	float edgeDist = 0.;
	float edgeInts = 1.;
	
	float radMax = ceil(radius);
	
	if(radMax <= 1.) {
		vec4  sam;
		float delt;

		sam  = sampleTexture( gm_BaseTexture, v_vTexcoord + vec2(tx.x, 0.) );
		delt = distance(baseC.rgb, sam.rgb * sam.a);
		if(delt > threshold) { isEdge = true; edgeDist = 0.; }
		
		sam  = sampleTexture( gm_BaseTexture, v_vTexcoord - vec2(tx.x, 0.) );
		delt = distance(baseC.rgb, sam.rgb * sam.a);
		if(delt > threshold) { isEdge = true; edgeDist = 0.; }
		
		sam  = sampleTexture( gm_BaseTexture, v_vTexcoord + vec2(0., tx.y) );
		delt = distance(baseC.rgb, sam.rgb * sam.a);
		if(delt > threshold) { isEdge = true; edgeDist = 0.; }
		
		sam  = sampleTexture( gm_BaseTexture, v_vTexcoord - vec2(0., tx.y) );
		delt = distance(baseC.rgb, sam.rgb * sam.a);
		if(delt > threshold) { isEdge = true; edgeDist = 0.; }
		
	} else {
		for(float i = 1.; i <= radMax; i++) {
			float base = 1.;
			float top  = 0.;
			float ints = min(1., radius - i);
			
			for(float j = 0.; j <= angular_sample; j++) {
				float ang = top / base * TAU;
				top += 2.;
				if(top >= base) {
					top   = 1.;
					base *= 2.;
				}
				
				vec2  pxs = px + vec2( cos(ang),  sin(ang)) * i;
				vec2  txs = pxs * tx;
				vec4  sam = sampleTexture( gm_BaseTexture, txs );
				
				float delt  = distance(baseC.rgb, sam.rgb * sam.a);
				if(delt > threshold) { // is edge
					isEdge = true;
					edgeDist = distance(v_vTexcoord, txs) * ints;
					edgeInts = ints;
					break;
				}
			}
			
			if(isEdge) break;
		}
	}
	
	float vv = isEdge? (rendDist == 1? 1. - edgeDist / (radius / dimension.x) : edgeInts) : 0.;
	vv = applyLevel(vv);
	
	gl_FragColor = vec4(vec3(vv), 1.);
	
}