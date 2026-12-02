function Node_White_Balance(_x, _y, _group = noone) : Node_Shader_Processor(_x, _y, _group) constructor {
	name   = "White Balance";
	shader = sh_white_balance;
	
	var i = shader_index;
	
	////- =White Point
	newInput(i+2, nodeValue_Bool(   "Use White Point", false )).setShaderProp("useWhite");
	newInput(i+5, nodeValue_Slider( "Intensity",    1        )).setShaderProp("whiteIntens");
	newInput(i+3, nodeValue_Color(  "White Point",  ca_white )).setShaderProp("whitePoint");
	
	////- =Color Temperature
	newInput(i+4, nodeValue_Bool(   "Use Temp",        false )).setShaderProp("useTemp");
	newInput(i+6, nodeValue_Slider( "Intensity",       1     )).setShaderProp("tempIntens");
	newInput(i+0, nodeValue_Float(  "Base Temp (K)",   2700  )).setShaderProp("tempBase");
	newInput(i+1, nodeValue_Float(  "Target Temp (K)", 2700  )).setShaderProp("tempTarg");
	// i+7
	
	function Inspector_Blackbody_Bar(_node, _index) : Inspector_Custom_Renderer(noone, noone) constructor {
		node  = _node;
		index = _index;
		
		bar_surface    = noone;
		dragging_index = noone;
		
		minK = 1000;
		maxK = 15000;
		
		function draw(_x, _y, _w, _m, _hover, _focus) {
			_y += ui(2);
			
			var xx = _x;
			var ww = _w;
			var hh = ui(12);
			
			var ind = index;
			
			bar_surface = surface_verify(bar_surface, ww, hh);
			surface_set_shader(bar_surface);
				draw_sprite_stretched_ext(THEME.box_r2, 0, 0, 0, ww, hh, c_white, 1);
			surface_reset_shader();
			
			shader_set(sh_white_balance_blackbody);
				shader_set_f("minTemp", minK);
				shader_set_f("maxTemp", maxK);
				draw_surface(bar_surface, xx, _y);
			shader_reset();
			draw_sprite_stretched_add(THEME.box_r2, 1, xx, _y, ww, hh, c_white, 0.3);
			
			var _mval = lerp(minK, maxK, clamp((_m[0] - xx) / ww, 0, 1));
			var _val  = node.getInputSingle(ind);
			var _valx = xx + ww * clamp((_val - minK) / (maxK - minK), 0, 1);
			
			var _hov  = _hover && point_in_rectangle(_m[0], _m[1], _valx - ui(8), _y - ui(2), _valx + ui(8), _y + hh + ui(2));
			var _col  = COLORS._main_icon_light;
			var _spn  = ui(4 + _hov * 4);
			draw_sprite_stretched_ext(THEME.box_r2, 0, _valx - _spn,   _y - ui(2),   _spn*2,   hh + ui(4),   _col);
			draw_sprite_stretched_add(THEME.box_r2, 1, _valx - _spn+1, _y - ui(2)+1, _spn*2-2, hh + ui(4)-2, c_white, .4);
			draw_sprite_stretched_ext(THEME.box_r2, 1, _valx - _spn,   _y - ui(2),   _spn*2,   hh + ui(4),   _hov? COLORS._main_accent : CDEF.main_mdblack);
			
			if(_hov && mouse_lpress(_focus)) dragging_index = 1;
			if(dragging_index == 1) { node.inputs[ind].setValue(round(_mval)); if(mouse_lrelease()) dragging_index = noone; }
			
			return hh + ui(4);
		}
	}
	
	bar0 = new Inspector_Blackbody_Bar(self, i+0);
	bar1 = new Inspector_Blackbody_Bar(self, i+1);
	
	array_append(input_display_list, [ 
		[ "White Point",       false, i+2 ], i+5, i+3, 
		[ "Color Temperature", false, i+4 ], i+6, bar0, i+0, -2, bar1, i+1, 
	]);
	
	attribute_surface_depth();
}