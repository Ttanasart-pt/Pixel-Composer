function Node_Histogram(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Surface Histogram";
	dimension_index = 1;
	
	////- =Surface
	newInput( 0, nodeValue_Surface(  "Surface In"   )).setRequired();
	newInput(10, nodeValue_SliRange( "Level", [0,1] ));
	
	////- =Output
	newInput( 1, nodeValue_Dimension( "Output Dimension"  ));
	
	////- =Histogram
	newInput( 2, nodeValue_EButton( "Axis",     0, ["X", "Y"] ));
	newInput( 3, nodeValue_Float(   "Sampling", 1             ));
	
	newInput( 7, nodeValue_Slider(  "Scale",    1             ));
	newInput( 8, nodeValue_Bool(    "Invert",   false         ));
	
	////- =Rendering
	newInput(11, nodeValue_EButton(  "Type",     0, ["Bar", "Curve"] ));
	
	newInput( 4, nodeValue_Bool(     "BG",               true        ));
	newInput( 5, nodeValue_Color(    "BG Color",         ca_black    ));
	
	newInput( 6, nodeValue_Color(    "Color",            ca_white    ));
	newInput( 9, nodeValue_Gradient( "Color over Value", gra_white   ));
	// 12
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 
		[ "Surface",   false ],  0, 10, 
		[ "Output",    false ],  1, 
		[ "Histogram", false ],  2,  3, -2,  7,  8, 
		[ "Rendering", false ], 11, -2,  4,  5, -2,  6,  9, 
	];
	
	////- Nodes
	
	temp_surface = [ noone ];
	surfBuffer   = undefined;
	outpBuffer   = undefined;
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _surf = _data[ 0];
			var _levl = _data[10];
			
			var _dim  = _data[ 1];
			
			var _axis = _data[ 2];
			var _step = _data[ 3];
			var _scal = _data[ 7];
			var _invt = _data[ 8];
			
			var _type = _data[11];
			
			var _bg   = _data[ 4];
			var _bgC  = _data[ 5];
			
			var _colr = _data[ 6];
			var _gval = _data[ 9]; _gval.cache();
			
			inputs[ 5].setVisible(_bg);
		#endregion
		
		surface_clear(_outSurf);
		if(!is_surface(_surf)) return _outSurf;
		
		var sw = surface_get_width(_surf);
		var sh = surface_get_height(_surf);
		
		temp_surface[0] = surface_verify(temp_surface[0], sw, sh, surface_r32float);
		surface_set_shader(temp_surface[0], sh_histogram_cvt);
			shader_set_2( "level", _levl );
			draw_surface(_surf, 0, 0);
		surface_reset_shader();
		
		var outRes = max(1, (_axis? sh : sw) / _step);
		
		surfBuffer = buffer_verify(surfBuffer, sw * sh * 4);
		buffer_get_surface(surfBuffer, temp_surface[0], 0);
		histogram_setSurface(buffer_get_address(surfBuffer), sw * sh);
		
		outpBuffer = buffer_verify(outpBuffer, outRes * 8);
		buffer_to_start(outpBuffer);
		repeat(outRes) buffer_write(outpBuffer, buffer_f64, 0);
		histogram_sample(buffer_get_address(outpBuffer), outRes);
		
		var _max = 0.;
		buffer_to_start(outpBuffer);
		repeat(outRes) _max = max(_max, buffer_read(outpBuffer, buffer_f64));
		if(_max <= 0) return _outSurf;
		
		surface_set_target(_outSurf);
			DRAW_CLEAR
			if(_bg) draw_clear_alpha(_bgC, _color_get_a(_bgC));
			
			buffer_to_start(outpBuffer);
			var i  = 0;
			var ir = _axis? sw : sh;
			var ov;
			
			if(_type == 1) draw_primitive_begin(pr_trianglestrip);
			
			repeat(outRes) {
				var _amo = buffer_read(outpBuffer, buffer_f64);
				var _val = _amo / _max;
				var _len = _val * ir * _scal;
				
				var cc = _colr;
				    cc = colorMultiply(cc, _gval.evalFast(_val));
				
				if(_type == 0) {
					draw_set_color(cc);
					var t0 =  i * _step;
					var t1 = t0 + _step - 1;
					
					if(_axis) { // Y
						if(_invt) draw_rectangle(ir-_len, t0,   ir, t1, false);
						else      draw_rectangle(      0, t0, _len, t1, false);
						
					} else { // X
						if(_invt) draw_rectangle(t0,       0, t1, _len, false);
						else      draw_rectangle(t0, ir-_len, t1,   ir, false);
					}
					
				} else if(_type == 1) {
					var aa = _color_get_a(cc);
					var tt = lerp(0, ir, i / (outRes - 1))
					
					if(_axis) { // Y
						if(_invt) { draw_vertex_color(ir-_len, tt, cc, aa); draw_vertex_color(  ir, tt, cc, aa); }
						else      { draw_vertex_color(      0, tt, cc, aa); draw_vertex_color(_len, tt, cc, aa); }
						
					} else { // X
						if(_invt) { draw_vertex_color(tt,       0, cc, aa); draw_vertex_color(tt, _len, cc, aa); }
						else      { draw_vertex_color(tt, ir-_len, cc, aa); draw_vertex_color(tt,   ir, cc, aa); }
					}
					
					if(i && i % 32 == 0) {
						draw_primitive_end();
						draw_primitive_begin(pr_trianglestrip);
					}
				}
				
				i++;
			}
			
			if(_type == 1) draw_primitive_end();
			
		surface_reset_target();
		
		return _outSurf; 
	}
}

/*[cpp] histogram

#include <cstdint>
#include <cmath>
#include <algorithm>

float* currSurface; // 32 bit?
int    currCount;

cfunction double histogram_setSurface(void* buff, double pxCount) {
	currSurface = (float*)buff;
	currCount   = (int)pxCount;
	return 0.;
}

cfunction double histogram_sample(void* buff, double resolution) {
	double* outputBuff = (double*)buff;
	double  maxx = 0.;
	
	for(int i = 0; i < currCount; i++) {
		float br = currSurface[i];
		if(br < 0) continue;
		
		int bk = (int)floor(br * resolution);
		outputBuff[bk]++;
		maxx = std::max(maxx, outputBuff[bk]);
	}
	
	return maxx;
}

*/