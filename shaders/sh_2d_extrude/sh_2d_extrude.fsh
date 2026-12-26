#pragma use(curve)
#region -- curve -- [1795578670.3667924]

    #ifdef _YY_HLSL11_ 
        #define CURVE_MAX  512
    #else 
        #define CURVE_MAX  64
    #endif

    uniform int   curve_offset;

    float eval_curve_segment_t(in float _y0, in float ax0, in float ay0, in float bx1, in float by1, in float _y1, in float prog) {
        float p = prog;
        float i = 1. - p;
        
        return _y0 *      i*i*i + 
               ay0 * 3. * i*i*p + 
               by1 * 3. * i*p*p + 
               _y1 *      p*p*p;
    }

    float eval_curve_segment_x(in float _y0, in float ax0, in float ay0, in float bx1, in float by1, in float _y1, in float _x) {
        int _binRep = 8;
        float _prec = 0.0001;

        if(_x <= 0.) return _y0;
        if(_x >= 1.) return _y1;
        if(_y0 == ay0 && _y0 == by1 && _y0 == _y1) return _y0;

        float t = _x;
                
        for(int i = 0; i < _binRep; i++) {
            float _t = 1. - t;
            float ft =   3. * _t * _t * t * ax0 
                       + 3. * _t *  t * t * bx1
                       +       t *  t * t;
            
            if(abs(ft - _x) < _prec)
                return eval_curve_segment_t(_y0, ax0, ay0, bx1, by1, _y1, t);
            
            float dfdt =  3. * _t * _t *  ax0
				        + 6. * _t *  t * (bx1 - ax0)
				        + 3. *  t *  t * (1. - bx1);
            
            t = t - (ft - _x) / dfdt;
        }
        
        return eval_curve_segment_t(_y0, ax0, ay0, bx1, by1, _y1, t);
    }

    float _curveEval(in float[CURVE_MAX] curve, in int amo, in float _x) {
        
        int   _segs  = (amo - curve_offset) / 6 - 1;
        float _shift = curve[0];
        float _scale = curve[1];
        float _type  = curve[2];
        
        _x = _x / _scale - _shift;
        if(_scale < 1.) _x = fract(fract(_x) + 1.);
        _x = clamp(_x, 0., 1.);
        
        if(_x <= curve[curve_offset + 2]) return curve[curve_offset + 3];
        if(_x >= curve[curve_offset + _segs * 6 + 2]) return curve[curve_offset + _segs * 6 + 3];

        if(_type == 0.) { // interpolated
            for( int i = 0; i < _segs; i++ ) {
                int ind    = curve_offset + i * 6;
                float _x0  = curve[ind + 2];
                float _y0  = curve[ind + 3];
                float _x1  = curve[ind + 6 + 2];
                float _y1  = curve[ind + 6 + 3];

                if(_x < _x0) continue;
                if(_x > _x1) continue;

                float _dx0 = curve[ind + 4];
                float _dy0 = curve[ind + 5];
                float _dx1 = curve[ind + 6 + 0];
                float _dy1 = curve[ind + 6 + 1];
                
				if(abs(_dx0) + abs(_dx1) > abs(_x0 - _x1) * 2.) {
					float _rdx = (abs(_x0 - _x1) * 2.) / (abs(_dx0) + abs(_dx1));
					_dx0 *= _rdx;
					_dx1 *= _rdx;
				}
				
                float _rx  = _x1 - _x0;
                float t = (_x - _x0) / _rx;

                if(_dx0 == 0. && _dy0 == 0. && _dx1 == 0. && _dy1 == 0.)
                    return mix(_y0, _y1, t);
                
                float ax0  = 0. + _dx0 / _rx;
                float ay0  = _y0 + _dy0;

                float bx1  = 1. + _dx1 / _rx;
                float by1  = _y1 + _dy1;
                
                return eval_curve_segment_x(_y0, ax0, ay0, bx1, by1, _y1, t);
            }

        } else if(_type == 1.) { // step
            float y0 = curve[curve_offset + 3];

            for( int i = 0; i < _segs; i++ ) {
                int ind   = curve_offset + i * 6;
                float _x0 = curve[ind + 2];

                if(_x < _x0) return y0;
                y0 = curve[ind + 3];
            }

            return y0;
        }

        return curve[amo - 3];
    }
    
    float curveEval(in float[CURVE_MAX] curve, in int amo, in float _x) {
        float _min   = curve[3];
        float _max   = curve[4];
        if(_min == 0. && _max == 0.) {
            _min = 0.;
            _max = 1.;
        }

        float _y = _curveEval(curve, amo, _x);
        return mix(_min, _max, _y);
    }

#endregion -- curve --

#ifdef _YY_HLSL11_ 
    #define PATH_MAX  1024
#else 
    #define PATH_MAX  256
#endif

varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform sampler2D mask;
uniform int    useMask;

uniform int   heightmap;
uniform vec2  heightRange;

uniform vec2  dimension;
uniform float angle;
uniform float extDistance;
uniform float shift;
uniform int   wrap;

uniform vec2  position;
uniform vec2  anchor;
uniform vec2  rotations;
uniform float scale_curve[CURVE_MAX];
uniform int   scale_amount;

uniform int   useExpath;
uniform float expathData[PATH_MAX];
uniform int   expathSample;

uniform int   depthOrder;

void main() {
	vec2 tx  = 1. / dimension;
	vec2 shf = vec2(cos(angle), -sin(angle)) * tx;
	vec2 pos = position * tx;
	
	float dist = extDistance;
	if(useMask == 1) {
		vec4  mm = texture2D(mask, v_vTexcoord);	
		float ms = (mm.x + mm.y + mm.z) / 3. * mm.a;
		dist = floor(dist * ms + .5);
	}
	
	vec4 res = vec4(0.);
	gl_FragColor = vec4(0.);
	
	if(useExpath == 0) {
		vec2 vt  = v_vTexcoord - shift * shf * dist - pos;
		vec4 cc  = texture2D(gm_BaseTexture, vt);
		
		if(heightmap == 0 && cc.a != 0. && depthOrder == 0) {
			gl_FragColor = vec4(-1.); 
			return;
		}
		
		for(float i = 1.; i <= dist; i += .5) {
			vec2 px = vt - shf * i;
			if(wrap == 1) px = fract(fract(px) + 1.);
			
			float pg   = i / dist;
	        float scal = curveEval(scale_curve, scale_amount, pg);
	        float ang  = radians(mix(rotations.x, rotations.y, pg));
	        mat2  rot  = mat2(cos(ang), - sin(ang), sin(ang), cos(ang));
	        px = anchor + (px - anchor) / scal * rot;
	        
			vec4  sp = texture2D(gm_BaseTexture, px);
			float hg = heightmap == 1? mix(heightRange[0], heightRange[1], (sp.r + sp.g + sp.b) / 3. * sp.a) : 1.;
			
			if(sp.a != 0. && pg >= 1. - hg) { 
				res = vec4(i, px, 1.); 
				if(depthOrder == 0)
					break; 
			}
		}
		
	} else {
		vec2 vt  = v_vTexcoord - shift * shf * dist - pos;
		vec4 cc  = texture2D(gm_BaseTexture, vt);
		
		if(heightmap == 0 && cc.a != 0. && depthOrder == 0) {
			gl_FragColor = vec4(-1.); 
			return;
		}
		
		for(int i = 0; i < expathSample; i++) {
			vec2 px = vt - vec2(expathData[i * 2 + 0], expathData[i * 2 + 1]);
			
			float pg   = float(i) / float(expathSample);
	        float scal = curveEval(scale_curve, scale_amount, pg);
	        float ang  = radians(mix(rotations.x, rotations.y, pg));
	        mat2  rot  = mat2(cos(ang), - sin(ang), sin(ang), cos(ang));
	        px = anchor + (px - anchor) / scal * rot;
	        
			vec4  sp = texture2D(gm_BaseTexture, px);
			float hg = heightmap == 1? mix(heightRange[0], heightRange[1], (sp.r + sp.g + sp.b) / 3. * sp.a) : 1.;
			
			if(sp.a != 0. && pg >= 1. - hg) { 
				res = vec4(i, px, 1.); 
				if(depthOrder == 0)
					break; 
			}
			
		}
		
	}
	
	gl_FragColor = res * v_vColour;
}