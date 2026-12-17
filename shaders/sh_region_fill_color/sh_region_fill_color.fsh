#pragma use(gradient)
#region -- gradient -- [1789802993.4377005]
	#ifdef _YY_HLSL11_ 
        #define GRADIENT_LIMIT 128
    #else 
        #define GRADIENT_LIMIT 64
    #endif
	
	uniform int		  gradient_blend;
	uniform vec4	  gradient_color[GRADIENT_LIMIT];
	uniform float	  gradient_time[GRADIENT_LIMIT];
	uniform int		  gradient_keys;
	uniform int       gradient_use_map;
	uniform vec4      gradient_map_range;
	uniform sampler2D gradient_map;

	vec3 linearToGamma(vec3 c) { return pow(c, vec3(     2.2)); }
	vec3 gammaToLinear(vec3 c) { return pow(c, vec3(1. / 2.2)); }
	
	vec3 rgbMix(vec3 c1, vec3 c2, float t) {
		vec3 k1 = linearToGamma(c1);
		vec3 k2 = linearToGamma(c2);
		
		return gammaToLinear(mix(k1, k2, t));
	} 
	
	vec3 rgb2oklab(vec3 c) {
		const mat3 kCONEtoLMS = mat3(                
	         0.4121656120,  0.2118591070,  0.0883097947,
	         0.5362752080,  0.6807189584,  0.2818474174,
	         0.0514575653,  0.1074065790,  0.6302613616);
	    
		c = pow(c, vec3(2.2));
		c = pow( max(vec3(0.), kCONEtoLMS * c), vec3(1.0 / 3.0) );
		
		return c;
	}
	
	vec3 oklab2rgb(vec3 c) {
		const mat3 kLMStoCONE = mat3(
	         4.0767245293, -1.2681437731, -0.0041119885,
	        -3.3072168827,  2.6093323231, -0.7034763098,
	         0.2307590544, -0.3411344290,  1.7068625689);
        
		c = kLMStoCONE * (c * c * c);
		c = pow( max(vec3(0.), c), vec3(1. / 2.2));
		
	    return c;
	}

	vec3 oklabMax(vec3 c1, vec3 c2, float t) {
		vec3 k1 = rgb2oklab(c1);
		vec3 k2 = rgb2oklab(c2);
		
		return oklab2rgb(mix(k1, k2, t));
	} 
	
	vec3 rgb2hsv(vec3 c) {
		vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));

	    float d = q.x - min(q.w, q.y);
	    float e = 0.0000000001;
	    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
	}

	vec3 hsv2rgb(vec3 c) {
	    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
	}

	float hueLerp(float a0, float a1, float t) {
		float da = fract(a1 - a0);
	    float ds = fract(2. * da) - da;
	    return a0 + ds * t;
	}

	float hueLerpInv(float a0, float a1, float t) {
		float da = fract(a1 - a0);
	    float ds = fract(2. * da) - da;
	    ds -= sign(ds);
		return a0 + ds * t;
	}

	vec3 hsvMix(vec3 c1, vec3 c2, float t, bool inv) {
		vec3 h1 = rgb2hsv(c1);
		vec3 h2 = rgb2hsv(c2);
	
		vec3 h = vec3(0.);
		h.x = inv ? hueLerpInv(h1.x, h2.x, t) : hueLerp(h1.x, h2.x, t);
		h.y = mix(h1.y, h2.y, t);
		h.z = mix(h1.z, h2.z, t);
	
		return hsv2rgb(h);
	}

	vec4 rgb2cmyk(vec3 c) {
		float k = 1.0 - max(max(c.r, c.g), c.b);
		float cmyk_c = (1.0 - c.r - k) / (1.0 - k);
		float cmyk_m = (1.0 - c.g - k) / (1.0 - k);
		float cmyk_y = (1.0 - c.b - k) / (1.0 - k);
		return vec4(cmyk_c, cmyk_m, cmyk_y, k);
	}

	vec3 cmyk2rgb(vec4 c) {
		float k = c.w;
		float r = (1.0 - c.x) * (1.0 - k);
		float g = (1.0 - c.y) * (1.0 - k);
		float b = (1.0 - c.z) * (1.0 - k);
		return vec3(r, g, b);
	}

	vec3 cmykMix(vec3 c0, vec3 c1, float t) {
		vec4 cmyk0 = rgb2cmyk(c0);
		vec4 cmyk1 = rgb2cmyk(c1);
		vec4 cmyk = mix(cmyk0, cmyk1, t);
		return cmyk2rgb(cmyk);
	}

	vec4 gradientEval(in float prog) {
		if(gradient_use_map == 1) {
			vec2 samplePos = mix(gradient_map_range.xy, gradient_map_range.zw, prog);
			return texture2D( gradient_map, samplePos );
		}
		
		for(int i = 0; i < GRADIENT_LIMIT; i++) {
			if(gradient_time[i] == prog) {
				return gradient_color[i];
				
			} else if(gradient_time[i] > prog) {
				if(i == 0) 
					return gradient_color[i];
				else {
					float t  = (prog - gradient_time[i - 1]) / (gradient_time[i] - gradient_time[i - 1]);
					vec3  c0 = gradient_color[i - 1].rgb;
					vec3  c1 = gradient_color[i].rgb;
					float a  = mix(gradient_color[i - 1].a, gradient_color[i].a, t);
					
					if(gradient_blend == 0)
						return vec4(mix(c0, c1, t), a);
						
					else if(gradient_blend == 1)
						return gradient_color[i - 1];
						
					else if(gradient_blend == 2)
						return vec4(hsvMix(c0, c1, t, false), a);
						
					else if(gradient_blend == 5)
						return vec4(hsvMix(c0, c1, t, true), a);
						
					else if(gradient_blend == 3)
						return vec4(oklabMax(c0, c1, t), a);
					
					else if(gradient_blend == 4)
						return vec4(rgbMix(c0, c1, t), a);

					else if(gradient_blend == 6)
						return vec4(cmykMix(c0, c1, t), a);
				}
				break;
			}
			
			if(i >= gradient_keys - 1)
				return gradient_color[gradient_keys - 1];
		}
	
		return gradient_color[gradient_keys - 1];
	}
	
#endregion -- gradient --

varying vec2 v_vTexcoord;
varying vec4 v_vColour;

#ifdef _YY_HLSL11_ 
	#define PALETTE_LIMIT 1024 
#else 
	#define PALETTE_LIMIT 256 
#endif

uniform int    useMask;
uniform sampler2D mask;

uniform int   type;
uniform float seed;

uniform vec4  colors[PALETTE_LIMIT];
uniform int   colorAmount;
uniform float gradient_shift;

float pfract(in float f) { return fract(fract(f) + 1.); }
vec2  pfract(in vec2  f) { return vec2(pfract(f.x), pfract(f.y)); }

float random (in vec2 st) { return fract(sin(dot(st.xy + mod(seed, 100000.) / 10., vec2(12.9898, 78.233))) * 43758.5453123); }

void main() {
    vec4 c = texture2D( gm_BaseTexture, v_vTexcoord );
    
    vec2 regSiz = c.zw - c.xy;
    if(regSiz.x > 1.) c.xz = vec2(0.,1.);
    if(regSiz.y > 1.) c.yw = vec2(0.,1.);
    
    vec2 reg0 = pfract(c.xy);
    vec2 reg1 = pfract(c.zw);
    vec2 p  = (reg0 + reg1) / 2.;
    
	gl_FragColor = c;
	
	if(c.rgb == vec3(0.)) return;
	
	if(useMask == 1) {
		vec4  m   = texture2D( mask, p );
		float sel = (m.r + m.g + m.b) / 3. * m.a;
		if(sel == 0.) { gl_FragColor = vec4(0.); return; }
	}
	
	if(type == 0) {
		int ind = int(floor(random(reg0) * float(colorAmount)));
		gl_FragColor = colors[ind];
		
	} else if(type == 1) {
		vec4 colr = gradientEval(pfract(random(reg0) + gradient_shift));
		gl_FragColor = colr * v_vColour;
		
	}
	
}
