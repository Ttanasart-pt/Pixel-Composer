function Node_Palette_Filter(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Palette Filter";
	setDimension(96);
	
	////- =Palette
	newInput( 0, nodeValue_Palette( "Palette In" )).setVisible(true, true);
	
	////- =Range
	newInput( 1, nodeValue_Range(   "H Range",  [0,1] ));
	newInput( 4, nodeValue_Slider(  "H Shift",   0, [-1,1,.01] ));
	newInput( 2, nodeValue_Range(   "S Range",  [0,1] ));
	newInput( 3, nodeValue_Range(   "V Range",  [0,1] ));
	// 5
	
	newOutput(0, nodeValue_Output("Palette", VALUE_TYPE.color, [] )).setDisplay(VALUE_DISPLAY.palette);
	
	function Inspector_Color_Bar(_node, _index) : Inspector_Custom_Renderer(noone, noone) constructor {
		node  = _node;
		index = _index;
		
		bar_surface    = noone;
		dragging_index = noone;
		
		function draw(_x, _y, _w, _m, _hover, _focus) {
			_y += ui(2);
			
			var xx = _x;
			var ww = _w;
			var hh = ui(12);
			
			var ind = 1 + index;
			
			var _rng  = node.getInputData(ind);
			var _shf  = index == 0? node.getInputData(4) : 0;
			var _min  = _rng[0];
			var _max  = _rng[1];
			
			var _const = node.inputs[ind].attributes.linked;
			
			bar_surface = surface_verify(bar_surface, ww, hh);
			surface_set_shader(bar_surface);
				draw_sprite_stretched_ext(THEME.box_r2, 0, 0, 0, ww, hh, c_white, 1);
			surface_reset_shader();
			
			shader_set(sh_palette_sweep_red);
				shader_set_i( "index",   index );
				shader_set_i( "channel", 1     );
				
				shader_set_2( "range",   _rng  );
				shader_set_f( "shift",   _shf  );
				
				draw_surface(bar_surface, xx, _y);
			shader_reset();
			draw_sprite_stretched_add(THEME.box_r2, 1, xx, _y, ww, hh, c_white, 0.3);
			
			var _mval = clamp((_m[0] - xx) / ww, 0, 1);
			
			var _MinX = xx + ww * _min;
			var _hov  = _hover && point_in_rectangle(_m[0], _m[1], _MinX - ui(8), _y - ui(2), _MinX + ui(8), _y + hh + ui(2));
			var _col  = _const? COLORS._main_icon_light : COLORS._main_icon_dark;
			var _spn  = ui(4 + _hov * 4);
			draw_sprite_stretched_ext(THEME.box_r2, 0, _MinX - _spn,   _y - ui(2),   _spn*2,   hh + ui(4),   _col);
			draw_sprite_stretched_add(THEME.box_r2, 1, _MinX - _spn+1, _y - ui(2)+1, _spn*2-2, hh + ui(4)-2, c_white, .4);
			draw_sprite_stretched_ext(THEME.box_r2, 1, _MinX - _spn,   _y - ui(2),   _spn*2,   hh + ui(4),   _hov? COLORS._main_accent : CDEF.main_mdblack);
			
			if(_hov && mouse_lpress(_focus)) dragging_index = 1;
			if(dragging_index == 1) { node.inputs[ind].setValue(_const? [_mval,_mval] : [_mval,_max]); if(mouse_lrelease()) dragging_index = noone; }
			
			if(!_const) {
				var _MaxX = xx + ww * _max;
				var _hov  = _hover && point_in_rectangle(_m[0], _m[1], _MaxX - ui(8), _y - ui(2), _MaxX + ui(8), _y + hh + ui(2));
				var _col  = COLORS._main_icon_light;
				var _spn  = ui(4 + _hov * 4);
				draw_sprite_stretched_ext(THEME.box_r2, 0, _MaxX - _spn,   _y - ui(2),   _spn*2,   hh + ui(4),   _col);
				draw_sprite_stretched_add(THEME.box_r2, 1, _MaxX - _spn+1, _y - ui(2)+1, _spn*2-2, hh + ui(4)-2, c_white, .4);
				draw_sprite_stretched_ext(THEME.box_r2, 1, _MaxX - _spn,   _y - ui(2),   _spn*2,   hh + ui(4),   _hov? COLORS._main_accent : CDEF.main_mdblack);
				
				if(_hov && mouse_lpress(_focus)) dragging_index = 2;
				if(dragging_index == 2) { node.inputs[ind].setValue([_min,_mval]); if(mouse_lrelease()) dragging_index = noone; }
			}
			
			return hh + ui(4);
		}
	}
	
	bar0 = new Inspector_Color_Bar(self, 0);
	bar1 = new Inspector_Color_Bar(self, 1);
	bar2 = new Inspector_Color_Bar(self, 2);
	
	input_display_list = [
        [ "Palette", false ],  0, 
        [ "Range",   false ],  
        	bar0, 1,  4, -2, 
        	bar1, 2, -2, 
        	bar2, 3, 
	];
	
	////- Node
	
	static processData_prebatch = function() {
		setDimension(96, process_length[0] * 32);
	}
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _pal  = _data[ 0];
			
			var _hRng = _data[ 1];
			var _sRng = _data[ 2];
			var _vRng = _data[ 3];
			
			var _hShf = _data[ 4];
		#endregion
		
		var _out = [];
		
		for( var i = 0, n = array_length(_pal); i < n; i++ ) {
			var _p = _pal[i];
			
			var _h = _color_get_h(_p); _h = pfract(_h - _hShf);
			var _s = _color_get_s(_p);
			var _v = _color_get_v(_p);
			
			if(_h < _hRng[0] || _h > _hRng[1]) continue;
			if(_s < _sRng[0] || _s > _sRng[1]) continue;
			if(_v < _vRng[0] || _v > _vRng[1]) continue;
			
			array_push(_out, _p);
		}
		
		return _out;
	}
	
	////- Draw
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		if(bbox.h < 1) return;
		
		var pal = outputs[0].getValue();
		if(array_empty(pal)) return;
		if(!is_array(pal[0])) pal = [ pal ];
		
		var _y = bbox.y0;
		var gh = bbox.h / array_length(pal);
			
		for( var i = 0, n = array_length(pal); i < n; i++ ) {
			drawPalette(pal[i], bbox.x0, _y, bbox.w, gh);
			_y += gh;
		}
	}
}