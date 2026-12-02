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

// 2D Signed Distance equations by InigoQuilez

varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform int shape;
uniform int aa;
uniform int sides;
uniform int tile;

uniform sampler2D maskSurface;
uniform int   useMask;
uniform int   maskAlpha;
uniform int   multiplyAlpha;

uniform int       drawBG;
uniform sampler2D bgSurf;
uniform vec4      bgColor;
uniform int       bgBlend;

uniform int   drawOpacity;
uniform int   drawDF;
uniform vec2  dfLevel;

uniform float w_curve[CURVE_MAX];
uniform int   w_amount;

uniform float rotation;
uniform float angle;
uniform float inner;
uniform float outer;
uniform float corner;
uniform vec4  corner4;

uniform float stRad;
uniform float edRad;
uniform float parall;

uniform vec2 angle_range;

uniform vec2  dimension;
uniform vec2  center;
uniform vec2  scale;
uniform vec2  trep;
uniform float shapeScale;
uniform int   endcap;

uniform int   teeth;
uniform vec2  teethSize;
uniform float teethAngle;
uniform float teethTaper;

uniform float twist;
uniform vec2  shear;
 
uniform float arrow;
uniform float arrow_head;
uniform float squircle_factor;
uniform float super_factor;
uniform float super_sides;

uniform vec2  point1;
uniform vec2  point2;
uniform float thickness;

uniform vec2  triangle_p0;
uniform vec2  triangle_p1;
uniform vec2  triangle_p2;
uniform vec2  triangle_p3;

uniform vec4 baseColor;
uniform int  cornerShape;

#define PI  3.14159265359
#define TAU 6.283185307179586

vec2 ratio;

float dot2(in vec2 v ) { return dot(v,v); }

mat2 rot(in float ang) { return mat2(cos(ang), - sin(ang), sin(ang), cos(ang)); }

float smin( float a, float b, float k ) {
	if(k == 0.) return min(a, b);
    k *= 1.0/(1.0-sqrt(0.5));
    float h = max( k-abs(a-b), 0.0 )/k;
    return min(a,b) - k*0.5*(1.0+h-sqrt(1.0-h*(h-2.0)));
}

float sdRegularPolygon(in vec2 p, in float r, in int n, in float ang ) {
    // these 4 lines can be precomputed for a given shape
    float an  = PI / float(n);
    vec2  acs = vec2(cos(an), sin(an));

    // reduce to first sector
    float bn = mod(atan(p.x, p.y) + PI - ang, 2.0 * an) - an;
    p = length(p) * vec2(cos(bn), abs(sin(bn)));
	
    // line sdf
    p -= r * acs;
    p.y += clamp( -p.y, 0.0, r * acs.y);
    float c = cornerShape == 0? length(p) : abs(p.x) + abs(p.y);
    
    return c * sign(p.x);
}

float sdSegment( in vec2 _p, in vec2 _a, in vec2 _b ) {
	vec2 p = _p * ratio;
	vec2 a = _a * ratio;
	vec2 b = _b * ratio;
	
    vec2  pa  = p - a, ba = b - a;
    float h   = clamp( dot(pa, ba) / dot(ba, ba), 0.0, 1.0 );
    vec2  p2  = pa - ba * h;
          //p2 /= ratio;
    
    if(cornerShape == 0) return length(p2);
    
    float rr = atan(ba.x, ba.y) + PI / 4.;
    p2 *= mat2(cos(rr), -sin(rr), sin(rr), cos(rr));
    
    return abs(p2.x) + abs(p2.y);
}

// signed distance to a n-star polygon with external angle en
float sdStar(in vec2 p, in float r, in int n, in float m, in float ang) { //m=[2,n]
    // these 4 lines can be precomputed for a given shape
    float an = PI / float(n);
    float en = PI / m;
    vec2  acs = vec2(cos(an), sin(an));
    vec2  ecs = vec2(cos(en), sin(en)); // ecs=vec2(0,1) and simplify, for regular polygon,

    // reduce to first sector
    float bn = mod( atan(p.x, p.y) + PI - ang, 2.0 * an) - an;
    p = length(p) * vec2(cos(bn), abs(sin(bn)));

    // line sdf
    p -= r * acs;
    p += ecs * clamp( -dot(p, ecs), 0.0, r * acs.y / ecs.y);
    float c = cornerShape == 0? length(p) : abs(p.x) + abs(p.y);
    
    return c * sign(p.x);
} 

float sdShine(in vec2 p, in float thk, in int side, in float inn, in float ang) { //m=[2,n]
    float d = 9999.;
    for(int i = 0; i < side; i++) {
    	float rr  = ang + TAU / float(side) * float(i);
    	vec2  pp  = p * mat2(cos(rr), -sin(rr), sin(rr), cos(rr));
    	
	    float seg = sdSegment(pp, vec2(inn, 0.), vec2(1.,  0.)) - thk;
	    d = min( d, seg );
    }
    
    return d;
} 

// sca is the sin/cos of the orientation
// scb is the sin/cos of the aperture
float sdArc( in vec2 p, in vec2 sca, in vec2 scb, in float ra, in float rb ) {
	p = -p;
    p *= mat2(sca.x, sca.y, -sca.y, sca.x);
    p.x = abs(p.x);
    
    bool k = scb.y * p.x > scb.x * p.y;
    
    if(endcap == 1) return (k? length(p - scb * ra) : abs(length(p) - ra)) - rb;
	                return (k? 1. : abs(length(p) - ra)) - rb;
}

float sdRoundBox( in vec2 p, in vec2 b, in vec4 r ) {
    r.xy = (p.x > 0.0)? r.xy : r.zw;
    r.x  = (p.y > 0.0)? r.x  : r.y;
    vec2 q = abs(p) - b + r.x;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r.x;
}

float sdCircle(in vec2 p) {
	return length(p) - 1.;
}

float sdSuperEllipse(in vec2 p, float f, float s) {
	float theta = atan(p.y, p.x);
    float rad   = pow(pow(abs(cos(theta * s / 4.)), f) + pow(abs(sin(theta * s / 4.)), f), -1.0 / f);
    return length(p) - rad;
}

float sdBox( in vec2 p, in vec2 s, in vec4 c4 ) {
	float c = 0.;
	
	     if(p.x > .0 && p.y < 0.) c = c4[0];
	else if(p.x < .0 && p.y < 0.) c = c4[1];
	else if(p.x > .0 && p.y > 0.) c = c4[2];
	else if(p.x < .0 && p.y > 0.) c = c4[3];
	
	vec2 b = s - c;
	
    vec2  d  = abs(p) - b;
    float ds = cornerShape == 0? length(max(d, 0.)) : max(d.x, 0.) + max(d.y, 0.);
    
    return ds + min(max(d.x, d.y), 0.) - c;
}

float sdTearDrop( vec2 p, float r1, float r2, float h ) {
    p.x = abs(p.x);
    float b = (r1 - r2) / h;
    float a = sqrt(1.0 - b * b);
    float k = dot(p, vec2(-b, a));
    if( k < 0.0 )   return length(p) - r1;
    if( k > a * h ) return length(p - vec2(0.0, h)) - r2;
    return dot(p, vec2(a, b) ) - r1;
}

float sdCross( in vec2 p, in vec2 b, float r ) {
    p = abs(p); 
    p = (p.y > p.x) ? p.yx : p.xy;
    vec2  q = p - b;
    float k = max(q.y, q.x);
    vec2  w = (k > 0.0) ? q : vec2(b.y - p.x, -k);
    
    float c = cornerShape == 0? length(max(w, 0.)) : max(w.x, 0.) + max(w.y, 0.);
    return sign(k) * c + r;
}

float sdVesica(vec2 p, float r, float d) {
    p = abs(p);

    float b = sqrt(r * r - d * d);  // can delay this sqrt by rewriting the comparison
    return ((p.y - b) * d > p.x * b) ? length(p - vec2(0.0, b)) * sign(d)
                                     : length(p - vec2(-d, 0.0)) - r;
}

float sdCrescent(vec2 p, float s, float c, float a) {
	float o = length(p) - 1.;
	float i = length(p - vec2(cos(a) * (1. - s * c), sin(a) * (1. - s * c))) / s - 1.;
	
	return max(o, -i);
}

float sdDonut(vec2 p, float s) {
	float o = length(p) - 1.;
	float i = length(p) / s - 1.;
	
	return max(o, -i);
}

float ndot(vec2 a, vec2 b ) { return a.x*b.x - a.y*b.y; }
float sdRhombus( in vec2 p, in vec2 b )  {
	// RE: weird behaviour at some dimension with repeated decimal (3, 7, 14, 30, 42, ....)
	// Probably truncation error? when use abs(p) the negative side can be asymmetric to the positive side.
	// Right now the solution is to align with some interger (floor(i)/i)
	// What interger (i)? idk.
	
    vec2 dim = dimension / (scale * 2.);
    // p = floor(p * dim + .5) / dim; // fix weird glitch at some random dimension.
    p = abs(p);
    p = floor(p * 1000000.) / 1000000.; // fix weird glitch at 30x30px
    
    float h = clamp( ndot(b - 2. * p, b) / dot(b, b), -1., 1. );
    float d = length( p - .5 * b * vec2(1. - h, 1. + h));
	
	return d * sign( p.x * b.y + p.y * b.x - b.x * b.y );
}

float sdTrapezoid( in vec2 p, in float r1, float r2, float he ) {
    vec2 k1 = vec2(r2, he);
    vec2 k2 = vec2(r2 - r1, 2.0 * he);
    p.x = abs(p.x);
    
    vec2 ca = vec2(p.x - min(p.x, (p.y < 0.0)? r1 : r2), abs(p.y) - he);
    vec2 cb = p - k1 + k2 * clamp( dot(k1 - p, k2) / dot2(k2), 0.0, 1.0 );
    float s = (cb.x < 0.0 && ca.y < 0.0) ? -1.0 : 1.0;
    return s * sqrt( min(dot2(ca), dot2(cb)) );
}

float sdParallelogram( in vec2 p, float wi, float he, float sk ) {
    vec2 e = vec2(sk, he);
    p = (p.y < 0.0)? -p : p;
    vec2  w = p - e; w.x -= clamp(w.x, -wi, wi);
    vec2  d = vec2(dot(w, w), -w.y);
    float s = p.x * e.y - p.y * e.x;
    p = (s < 0.0)? -p : p;
    vec2  v = p - vec2(wi, 0); v -= e * clamp(dot(v, e) / dot(e, e), -1.0, 1.0);
    d = min( d, vec2(dot(v, v), wi * he - abs(s)));
    return sqrt(d.x) * sign(-d.y);
}

float sdHeart( in vec2 p ) {
    p.x = abs(p.x);
    p.y = -p.y + 0.9;
    p /= 1.65;
	
    if( p.y+p.x>1.0 )
        return sqrt(dot2(p-vec2(0.25,0.75))) - sqrt(2.0)/4.0;
    return sqrt(min(dot2(p-vec2(0.00,1.00)),
                    dot2(p-0.5*max(p.x+p.y,0.0)))) * sign(p.x-p.y);
}

float sdCutDisk( in vec2 p, in float r, in float h ) {
    float w = sqrt(r*r-h*h); // constant for any given shape
    p.x = abs(p.x);
    float s = max( (h-r)*p.x*p.x+w*w*(h+r-2.0*p.y), h*p.x-w*p.y );
    return (s<0.0) ? length(p)-r :
           (p.x<w) ? h - p.y     :
                     length(p-vec2(w,h));
}

float sdPie( in vec2 p, in vec2 sca, in vec2 scb, in float r ) {
	p = -p;
    p *= mat2(sca.x, sca.y, -sca.y, sca.x);
    p.x = abs(p.x);
    
    float l = length(p) - r;
    float m = length(p-scb * clamp(dot(p, scb), 0., r)); // c=sin/cos of aperture
    return max(l, m * sign(scb.y * p.x - scb.x * p.y));
}

float sdRoundedCross( in vec2 p, in float h ) {
    float k = 0.5*(h+1.0/h);               // k should be const/precomputed at modeling time
    
    p = abs(p);
    return ( p.x<1.0 && p.y<p.x*(k-h)+h ) ? 
             k-sqrt(dot2(p-vec2(1,k)))  :  // circular arc
           sqrt(min(dot2(p-vec2(0,h)),     // top corner
                    dot2(p-vec2(1,0))));   // right corner
}

float sdArrow( in vec2 p, vec2 a, vec2 b, float w1, float w2, float k ) { // The arrow goes from a to b. It's thickness is w1. The arrow head's thickness is w2.
    // constant setup
    
	vec2  ba = b - a;
    float l2 = dot(ba,ba);
    float l  = sqrt(l2);

    // pixel setup
    p = p - a;
    p = mat2(ba.x, -ba.y, ba.y, ba.x) * p / l;
    p.y = abs(p.y);
    vec2 pz = p - vec2(l - w2 * k, w2);
	
    // === distance (four segments) === 
	
    vec2 q = p;
    q.x -= clamp( q.x, 0.0, l - w2 * k );
    q.y -= w1;
    float di = dot(q,q);
    //----
    q = pz;
    q.y -= clamp( q.y, w1 - w2, 0.0 );
    di = min( di, dot(q, q) );
    //----
    if( p.x < w1 ) { // conditional is optional
	    q = p;
	    q.y -= clamp( q.y, 0.0, w1 );
	    di = min( di, dot(q, q) );
    }
    //----
    if( pz.x > 0.0 ) { // conditional is optional
	    q = pz;
	    q -= vec2(k, -1.0) * clamp( (q.x * k - q.y) / (k * k + 1.0), 0.0, w2 );
	    di = min( di, dot(q, q) );
    }
    
    // === sign === 
    
    float si = 1.0;
    float z = l - p.x;
    if( min(p.x, z) > 0.0 ) { //if( p.x>0.0 && z>0.0 )
		float h = (pz.x < 0.0) ? w1 : z / k;
		if( p.y < h ) si = -1.0;
    }
    
    return si * sqrt(di);
}

float sdHalf(vec2 p, vec2 point, float angle) {
    p -= point;
    p = mat2(cos(angle), -sin(angle), sin(angle), cos(angle)) * p;
    return -p.y;
}

float sdGear(vec2 p, float s, int teeth, vec2 teethSize, float teethAngle, float teethTaper, float corn) {
	float teeth_w = teethSize.y;
	float teeth_h = teethSize.x;
	float s1;
	vec2  _p;
	
	float rad  = 1. - teeth_w;
	float dist = length(p);
	float outer_ring = dist / rad - 1.;
	float inner_ring = dist / (rad * s) - 1.;
	float d = outer_ring;
	
	float _angSt = TAU / float(teeth);
	float irad   = corn / max(dimension.x, dimension.y) * 16.;
	float tang   = radians(teethAngle);
	
	for(int i = 0; i < teeth; i++) {
		_p  = p * rot(tang + float(i) * _angSt);
		_p -= vec2(1. - teeth_w, .0);
		
		// s1 = sdRoundBox(_p, vec2(teeth_w, teeth_h), vec4(corn / 2., corn / 2., 0., 0.));
		
		_p /= vec2(teeth_w, teeth_h);
		_p  = _p.yx;
		s1  = sdTrapezoid(_p, 1. - corn, 1. - teethTaper - corn, 1. - corn) - corn;
		
		d  = smin(d, s1, irad);
	}
	
	d = max(d, -inner_ring);
	
	return d;
}

float sdTriangle( in vec2 p, in vec2 p0, in vec2 p1, in vec2 p2 ) {
    vec2 e0 = p1-p0, e1 = p2-p1, e2 = p0-p2;
    vec2 v0 = p -p0, v1 = p -p1, v2 = p -p2;
    vec2 pq0 = v0 - e0 * clamp( dot(v0, e0) / dot(e0, e0), 0., 1. );
    vec2 pq1 = v1 - e1 * clamp( dot(v1, e1) / dot(e1, e1), 0., 1. );
    vec2 pq2 = v2 - e2 * clamp( dot(v2, e2) / dot(e2, e2), 0., 1. );
    
    float s = sign( e0.x * e2.y - e0.y * e2.x );
    vec2  d = min(min(vec2(dot(pq0, pq0), s * (v0.x * e0.y - v0.y * e0.x)),
                      vec2(dot(pq1, pq1), s * (v1.x * e1.y - v1.y * e1.x))),
                      vec2(dot(pq2, pq2), s * (v2.x * e2.y - v2.y * e2.x)));
                      
    return -sqrt(d.x) * sign(d.y);
}

float sdQuadrilateral( in vec2 p, in vec2 p0, in vec2 p1, in vec2 p2, in vec2 p3 ) {
    float d = dot(p-p0,p-p0);
    float s = 1.;
    int   N = 4;
    
    vec2 v[4];
    v[0] = p0;
    v[1] = p1;
    v[2] = p2;
    v[3] = p3;
    
    for( int i = 0, j = N-1; i < N; j = i, i++ ) {
        vec2 e = v[j] - v[i];
        vec2 w =    p - v[i];
        vec2 b = w - e * clamp( dot(w, e) / dot(e,e), 0., 1. );
        d = min( d, dot(b, b) );
        
        bvec3 c = bvec3(p.y >= v[i].y, p.y < v[j].y, e.x * w.y > e.y * w.x);
        if( all(c) || all(not(c)) ) s *= -1.0;  
    }
    
    return s * sqrt(d);
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

void main() {
	float uva = 1.;
	vec2  vtx = getUVA(v_vTexcoord, uva);
	
	vec2 coordUni = (vtx - center) * mat2(cos(rotation), -sin(rotation), sin(rotation), cos(rotation));
	vec2 coord    = coordUni / scale;
	float d;
	
	ratio = dimension / dimension.y;
	
	vec2 p1 = point1 / dimension;
	vec2 p2 = point2 / dimension;
	
	if(shape == 0) coord = coordUni * ratio;
	if(tile  == 1) coord = mod(coord + 1., 2.) - 1.;
	
	float dist = length(coord);
	coord   *= rot(twist * dist * TAU);
	coord.x += coord.y * shear.x;
	coord.y += coord.x * shear.y;
	
	float corn  = corner  / dimension.x;
	vec4  corn4 = corner4 / dimension.x;
	vec2 outCoord = coord * .5 + .5;
	
		 if(shape ==  0) { d = sdBox(           coord, scale * ratio, corn4); outCoord = coord / scale * .5 + .5;                        }  
	else if(shape ==  1) { d = sdCircle(        coord);                                                                                  } 
	else if(shape ==  2) { d = sdRegularPolygon(coord, 0.9 - corn, sides, angle ) - corn;                                                } 
	else if(shape ==  3) { d = sdStar(          coord, 0.9 - corn, sides, 2. + inner * (float(sides) - 2.), angle ) - corn;              } 
	else if(shape ==  4) { d = sdArc(           coord, vec2(sin(angle), cos(angle)), angle_range, 1. - inner, inner );	                 }
	else if(shape ==  5) { d = sdTearDrop(      coord + vec2(0., 0.5), stRad, edRad, 1. );                      		                 }
	else if(shape ==  6) { d = sdCross(         coord, vec2(1. + corn, outer), corn );                          	                     }
	else if(shape ==  7) { d = sdVesica(        coord, inner, outer );                                              	                 }
	else if(shape ==  8) { d = sdCrescent(      coord, inner, outer, angle );                                   		                 }
	else if(shape ==  9) { d = sdDonut(         coord, inner );                                                     	                 }
	else if(shape == 10) { d = sdRhombus(       coord, vec2(1. - corn) ) - corn;                                	                     }
	else if(shape == 11) { d = sdTrapezoid(     coord, trep.x - corn, trep.y - corn, 1. - corn ) - corn;		                         }
	else if(shape == 12) { d = sdParallelogram(	coord, 1. - corn - parall, 1. - corn, parall) - corn;   			                     }
	else if(shape == 13) { d = sdHeart(         coord );                                                            	                 }
	else if(shape == 14) { d = sdCutDisk( 		coord, 1., inner );                                             		                 }
	else if(shape == 15) { d = sdPie( 			coord, vec2(sin(angle), cos(angle)), angle_range, 1. );                          	     }
	else if(shape == 16) { d = sdRoundedCross( 	coord, 1. - corn ) - corn;                              			                     }
	else if(shape == 17) { d = sdArrow(  vtx, p1, p2, thickness, arrow, arrow_head);                               	                     }
	else if(shape == 18) { d = sdGear(          coord, inner, teeth, teethSize, teethAngle, teethTaper, corn);                           }
	else if(shape == 19) { d = pow(pow(abs(coord.x), squircle_factor) + pow(abs(coord.y), squircle_factor), 1. / squircle_factor) - 1.;  }
	else if(shape == 20) { d = sdSegment(center + coordUni, p1, p2) - thickness;                                                         }
	else if(shape == 21) { d = sdHalf(vtx, p1, -rotation);                                                                               }
	else if(shape == 22) { d = sdSuperEllipse(coord, super_factor, super_sides) - corn;                                                  }
	else if(shape == 23) { 
		vec2 pt0 = (triangle_p0 / dimension - center) * 2.;
		vec2 pt1 = (triangle_p1 / dimension - center) * 2.;
		vec2 pt2 = (triangle_p2 / dimension - center) * 2.;
		
		d = sdTriangle(coord, pt0, pt1, pt2) - corn;
	}
	else if(shape == 24) { 
		vec2 pt0 = (triangle_p0 / dimension - center) * 2.;
		vec2 pt1 = (triangle_p1 / dimension - center) * 2.;
		vec2 pt2 = (triangle_p2 / dimension - center) * 2.;
		vec2 pt3 = (triangle_p3 / dimension - center) * 2.;
		
		d = sdQuadrilateral(coord, pt0, pt1, pt2, pt3) - corn;
	}
	else if(shape == 25) { d = sdShine(         coord, thickness, sides, 1. - inner, angle );                                            } 
	
	// return;
	
	float ap = 1. / max(dimension.x, dimension.y);
	float cc = d < 0.? 1. : 0.;
	if(shape == 10) cc = d < ap? 1. : 0.;
	
	if(aa == 1) cc = smoothstep(ap, -ap, d);
	
	float intensity = cc;
	intensity  = -d;
	intensity  = clamp((intensity - dfLevel.x) / (dfLevel.y - dfLevel.x), 0., 1.);
	intensity  = curveEval(w_curve, w_amount, intensity);
	intensity *= cc;
	
	if(drawOpacity == 0) gl_FragData[2] = vec4(baseColor.rgb * intensity, baseColor.a * cc);
	else                 gl_FragData[2] = vec4(baseColor.rgb, baseColor.a * intensity);
	
	vec4 bgPixel = drawBG == 2? texture2D(bgSurf, v_vTexcoord) : bgColor;
	vec4 fgPixel = drawDF == 1? gl_FragData[2] : baseColor;
	     
	if(useMask == 1) {
		vec4  msk  = texture2D(maskSurface, v_vTexcoord);
		float alph = maskAlpha == 1? msk.a : (msk.r + msk.g + msk.b) / 3. * msk.a;
		fgPixel *= alph;
	}
	
	if(drawBG == 0) gl_FragData[0] = vec4(fgPixel.rgb, fgPixel.a * cc);
	else {
		     if(bgBlend == 0) gl_FragData[0] = mix(bgPixel, fgPixel,  cc);
		else if(bgBlend == 1) gl_FragData[0] = max(bgPixel, fgPixel * cc);
		else if(bgBlend == 2) gl_FragData[0] = bgPixel + fgPixel * cc;
		else if(bgBlend == 3) gl_FragData[0] = bgPixel * fgPixel * cc;
		else if(bgBlend == 4) gl_FragData[0] = bgPixel - fgPixel * cc * v_vColour;
	}
	
	gl_FragData[0].a *= uva;
	if(multiplyAlpha == 1) gl_FragData[0].rgb *= gl_FragData[0].a;
	
	gl_FragData[1] = vec4(cc, cc, cc, 1.);
	gl_FragData[3] = vec4(outCoord, 0., fgPixel.a * cc);
}
