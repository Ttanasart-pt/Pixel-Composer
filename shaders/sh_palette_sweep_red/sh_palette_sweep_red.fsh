varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int   index;
uniform int   channel;

uniform vec2  range;
uniform float shift;

#define PI 3.14159265358979323846

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

vec3 oklch2oklab(vec3 lch) {
    float l = lch.x;
    float c = lch.y;
    float h = lch.z;
    
    return vec3(
        l,
        c * cos(radians(h)),
        c * sin(radians(h))
    );
}

vec3 oklabToLinearSrgb(vec3 lab) {
    float l = lab.x;
    float a = lab.y;
    float b = lab.z;
    
    float L = pow(l * 0.99999999845051981432 + 0.39633779217376785678  * a + 0.21580375806075880339  * b, 3.);
    float M = pow(l * 1.0000000088817607767  - 0.1055613423236563494   * a - 0.063854174771705903402 * b, 3.);
    float S = pow(l * 1.0000000546724109177  - 0.089484182094965759684 * a - 1.2914855378640917399   * b, 3.);

    return vec3(
         4.076741661347994    * L - 3.307711590408193  * M + 0.230969928729428  * S,
        -1.2684380040921763   * L + 2.6097574006633715 * M - 0.3413193963102197 * S,
        -0.004196086541837188 * L - 0.7034186147       * M + 1.7076147009309444 * S
    );
}

vec3 linearSrgbToOklab(vec3 rgb) {
    float L = pow(0.41222147079999993 * rgb.x + 0.5363325363       * rgb.y + 0.0514459929       * rgb.z, 1. / 3.);
    float M = pow(0.2119034981999999  * rgb.x + 0.6806995450999999 * rgb.y + 0.1073969566       * rgb.z, 1. / 3.);
    float S = pow(0.08830246189999998 * rgb.x + 0.2817188376       * rgb.y + 0.6299787005000002 * rgb.z, 1. / 3.);
    
    return vec3(
        0.2104542553 * L + 0.793617785  * M - 0.0040720468 * S,
        1.9779984951 * L - 2.428592205  * M + 0.4505937099 * S,
        0.0259040371 * L + 0.7827717662 * M - 0.808675766  * S
    );
}

vec3 srgbLinear2rgb(vec3 rgb) {
    return vec3(
        abs(rgb.x) > 0.0031308 ? (rgb.x < 0.0 ? -1.0 : 1.0) * (1.055 * pow(abs(rgb.x), 1.0 / 2.4) - 0.055) : 12.92 * rgb.x,
        abs(rgb.y) > 0.0031308 ? (rgb.y < 0.0 ? -1.0 : 1.0) * (1.055 * pow(abs(rgb.y), 1.0 / 2.4) - 0.055) : 12.92 * rgb.y,
        abs(rgb.z) > 0.0031308 ? (rgb.z < 0.0 ? -1.0 : 1.0) * (1.055 * pow(abs(rgb.z), 1.0 / 2.4) - 0.055) : 12.92 * rgb.z
    );
}

vec3 rgb2srgbLinear(vec3 rgb) {
    return vec3(
        abs(rgb.x) <= 0.04045 ? rgb.x / 12.92 : (rgb.x < 0.0 ? -1.0 : 1.0) * pow((abs(rgb.x) + 0.055) / 1.055, 2.4),
        abs(rgb.y) <= 0.04045 ? rgb.y / 12.92 : (rgb.y < 0.0 ? -1.0 : 1.0) * pow((abs(rgb.y) + 0.055) / 1.055, 2.4),
        abs(rgb.z) <= 0.04045 ? rgb.z / 12.92 : (rgb.z < 0.0 ? -1.0 : 1.0) * pow((abs(rgb.z) + 0.055) / 1.055, 2.4)
    );
}

float computeMaxSaturation(float a, float b) {
    float k0, k1, k2, k3, k4;
    
         if (-1.88170328 * a - 0.80936493 * b > 1.0) { k0 = 1.19086277; k1 =  1.76576728; k2 =  0.59662641; k3 =  0.75515197; k4 = 0.56771245; }
    else if ( 1.81444104 * a - 1.19445276 * b > 1.0) { k0 = 0.73956515; k1 = -0.45954404; k2 =  0.08285427; k3 =  0.12541070; k4 = 0.14503204; }
    else                                             { k0 = 1.35733652; k1 = -0.00915799; k2 = -1.15130210; k3 = -0.50559606; k4 = 0.00692167; }
    float S = k0 + k1 * a + k2 * b + k3 * a * a + k4 * a * b;
    
    // Halley's method
    float k_l =  0.3963377774 * a + 0.2158037573 * b;
    float k_m = -0.1055613458 * a - 0.0638541728 * b;
    float k_s = -0.0894841775 * a - 1.2914855480 * b;
    
    float l_ = 1.0 + S * k_l;
    float m_ = 1.0 + S * k_m;
    float s_ = 1.0 + S * k_s;
    
    float l = l_ * l_ * l_;
    float m = m_ * m_ * m_;
    float s = s_ * s_ * s_;
    
    float l_dS = 3.0 * k_l * l_ * l_;
    float m_dS = 3.0 * k_m * m_ * m_;
    float s_dS = 3.0 * k_s * s_ * s_;
    
    float l_dS2 = 6.0 * k_l * k_l * l_;
    float m_dS2 = 6.0 * k_m * k_m * m_;
    float s_dS2 = 6.0 * k_s * k_s * s_;
    
    float wl = 4.0767416621, wm = -3.3077115913, ws = 0.2309699292;
    
    float f = wl * l + wm * m + ws * s;
    float f1 = wl * l_dS + wm * m_dS + ws * s_dS;
    float f2 = wl * l_dS2 + wm * m_dS2 + ws * s_dS2;
    
    S = S - f * f1 / (f1 * f1 - 0.5 * f * f2);
    
    return S;
}

vec2 findCusp(float a, float b) {
    float S_cusp = computeMaxSaturation(a, b);
    vec3 rgb_at_max = oklabToLinearSrgb(vec3(1.0, S_cusp * a, S_cusp * b));
    float L_cusp = pow(1.0 / max(max(rgb_at_max.x, rgb_at_max.y), rgb_at_max.z), 1.0 / 3.0);
    float C_cusp = L_cusp * S_cusp;
    
    return vec2(L_cusp, C_cusp);
}

float findGamutIntersection(float a, float b, float L1, float C1, float L0) {
    vec2 cusp = findCusp(a, b);
    
    float t;
    if (((L1 - L0) * cusp.y - (cusp.x - L0) * C1) <= 0.0) {
        t = cusp.y * L0 / (C1 * cusp.x + cusp.y * (L0 - L1));
    } else {
        t = cusp.y * (L0 - 1.0) / (C1 * (cusp.x - 1.0) + cusp.y * (L0 - L1));
        
        float dL = L1 - L0;
        float dC = C1;
        
        float k_l =  0.3963377774 * a + 0.2158037573 * b;
        float k_m = -0.1055613458 * a - 0.0638541728 * b;
        float k_s = -0.0894841775 * a - 1.2914855480 * b;
        
        float l_dt = dL + dC * k_l;
        float m_dt = dL + dC * k_m;
        float s_dt = dL + dC * k_s;
        
        float L = L0 * (1.0 - t) + t * L1;
        float C = t * C1;
        
        float l_ = L + C * k_l;
        float m_ = L + C * k_m;
        float s_ = L + C * k_s;
        
        float l = l_ * l_ * l_;
        float m = m_ * m_ * m_;
        float s = s_ * s_ * s_;
        
        float ldt = 3.0 * l_dt * l_ * l_;
        float mdt = 3.0 * m_dt * m_ * m_;
        float sdt = 3.0 * s_dt * s_ * s_;
        
        float ldt2 = 6.0 * l_dt * l_dt * l_;
        float mdt2 = 6.0 * m_dt * m_dt * m_;
        float sdt2 = 6.0 * s_dt * s_dt * s_;
        
        float r  = 4.0767416621 * l    - 3.3077115913 * m    + 0.2309699292 * s - 1.0;
        float r1 = 4.0767416621 * ldt  - 3.3077115913 * mdt  + 0.2309699292 * sdt;
        float r2 = 4.0767416621 * ldt2 - 3.3077115913 * mdt2 + 0.2309699292 * sdt2;
        
        float u_r = r1 / (r1 * r1 - 0.5 * r * r2);
        float t_r = -r * u_r;
        
        float g  = -1.2684380046 * l    + 2.6097574011 * m    - 0.3413193965 * s - 1.0;
        float g1 = -1.2684380046 * ldt  + 2.6097574011 * mdt  - 0.3413193965 * sdt;
        float g2 = -1.2684380046 * ldt2 + 2.6097574011 * mdt2 - 0.3413193965 * sdt2;
        
        float u_g = g1 / (g1 * g1 - 0.5 * g * g2);
        float t_g = -g * u_g;
        
        float b0 = -0.0041960863 * l    - 0.7034186147 * m    + 1.7076147010 * s - 1.0;
        float b1 = -0.0041960863 * ldt  - 0.7034186147 * mdt  + 1.7076147010 * sdt;
        float b2 = -0.0041960863 * ldt2 - 0.7034186147 * mdt2 + 1.7076147010 * sdt2;
        
        float u_b = b1 / (b1 * b1 - .5 * b0 * b2);
        float t_b = -b0 * u_b;
        
        t_r = u_r >= 0.0 ? t_r : 99999.0;
        t_g = u_g >= 0.0 ? t_g : 99999.0;
        t_b = u_b >= 0.0 ? t_b : 99999.0;
        
        t += min(min(t_r, t_g), t_b);
    }
    
    return t;
}

vec3 gamutClipPreserveChroma(vec3 rgb) {
    if (rgb.x >= 0.0 && rgb.x <= 1.0 && rgb.y >= 0.0 && rgb.y <= 1.0 && rgb.z >= 0.0 && rgb.z <= 1.0)
        return rgb;
    
    vec3 lab = linearSrgbToOklab(rgb2srgbLinear(rgb));
    
    float L   = lab.x;
    float eps = 0.00001;
    float d   = sqrt(lab.y * lab.y + lab.z * lab.z);
    float C   = max(eps, d);
    float a_  = lab.y / C;
    float b_  = lab.z / C;
    
    float L0 = clamp(L, 0.0, 1.0);
    
    float t = findGamutIntersection(a_, b_, L, C, L0);
    float L_clipped = L0 * (1.0 - t) + t * L;
    float C_clipped = t * C;
    
    vec3 clipped = oklabToLinearSrgb(vec3(L_clipped, C_clipped * a_, C_clipped * b_));
    return srgbLinear2rgb(clipped);
}

vec3 oklch2rgb(vec3 c) {
    vec3 rgb = srgbLinear2rgb(oklabToLinearSrgb(oklch2oklab(c)));
         rgb = gamutClipPreserveChroma(rgb);
    return rgb;
}

void main() {
	float minv = min(range.x, range.y);
	float maxv = max(range.x, range.y);
	float rval = v_vTexcoord.x;
	float yy   = v_vTexcoord.y;
	float val  = fract(fract(rval + shift) + 1.);
	
	vec4  base = v_vColour * texture2D(gm_BaseTexture, v_vTexcoord);
	
	vec3 clr = vec3(0.);
         
    if(channel == 0) {
			 if(index == 0) clr[0] = val;
		else if(index == 1) clr[1] = val;
		else if(index == 2) clr[2] = val;
		
    } else if(channel == 1) {
    		 if(index == 0) clr = vec3(val, 1., 1.);
		else if(index == 1) clr = vec3(0., val, 1.);
		else if(index == 2) clr = vec3(0., 0., val);
		clr = hsv2rgb(clr);
		
    } else if(channel == 2) {
			 if(index == 0) clr = vec3(val, 0., 0.);
		else if(index == 1) clr = vec3(.6, rval * .23, 0.);
		else if(index == 2) clr = vec3(.7, .12, val * 360.);
		clr = oklch2rgb(clr);
    } 
	
	if(rval < minv || rval > maxv) clr *= .75;
	gl_FragColor = vec4(clr, base.a);
}