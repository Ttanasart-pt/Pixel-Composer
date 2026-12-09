function Node_Palette_Channel_Sweep(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Palette Channel Sweep";
	setDimension(96, 48);
	
	////- =Palette
	newInput( 0, nodeValue_Int( "Amount", 4 ));
	
	////- =Sweeping
	newInput( 1, nodeValue_EButton( "Space", 0, ["RGB", "HSV", "OKLCH"] ));
	newInput( 2, nodeValue_Range(   "A",    [0,1] )).setCurvable(3, CURVE_DEF_01);
	newInput( 8, nodeValue_Slider(  "Shift", 0, [-1,1,.01] ));
	
	newInput( 4, nodeValue_Range(   "B",    [0,1] )).setCurvable(5, CURVE_DEF_01);
	newInput( 9, nodeValue_Slider(  "Shift", 0, [-1,1,.01] ));
	
	newInput( 6, nodeValue_Range(   "C",    [0,1] )).setCurvable(7, CURVE_DEF_01);
	newInput(10, nodeValue_Slider(  "Shift", 0, [-1,1,.01] ));
	// 11
	
	newOutput( 0, nodeValue_Output( "Palette", VALUE_TYPE.color, [] )).setDisplay(VALUE_DISPLAY.palette);
	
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
			
			var ind = 2 + index * 2;
			
			var _cha  = node.getInputData(1);
			var _rng  = node.getInputData(ind);
			var _shf  = node.getInputData(8+index);
			var _min  = _rng[0];
			var _max  = _rng[1];
			
			var _const = node.inputs[ind].attributes.linked;
			
			bar_surface = surface_verify(bar_surface, ww, hh);
			surface_set_shader(bar_surface);
				draw_sprite_stretched_ext(THEME.box_r2, 0, 0, 0, ww, hh, c_white, 1);
			surface_reset_shader();
			
			shader_set(sh_palette_sweep_red);
				shader_set_i( "index",   index );
				shader_set_i( "channel", _cha  );
				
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
		[ "Palette",  false ],  0, 
		[ "Sweeping", false ],  1, -2, 
			bar0,  2,  3,  8, -2, 
			bar1,  4,  5,  9, -2, 
			bar2,  6,  7, 10, 
	];
	
	////- Nodes
	
	curr_chan = undefined;
	
	static processData_prebatch = function() {
		setDimension(96, 16 + process_length[0] * 32);
	}
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _amou = _data[ 0];
			
			var _chan = _data[ 1];
			var _rnga = _data[ 2], _rngaC = inputs[ 2].attributes.curved? new curveMap(_data[ 3]) : undefined;
			var _rngb = _data[ 4], _rngbC = inputs[ 4].attributes.curved? new curveMap(_data[ 5]) : undefined;
			var _rngc = _data[ 6], _rngcC = inputs[ 6].attributes.curved? new curveMap(_data[ 7]) : undefined;
			
			var _shfa = _data[ 8];
			var _shfb = _data[ 9];
			var _shfc = _data[10];

			if(curr_chan != _chan) {
				curr_chan = _chan;
				switch(_chan) {
					case 0 : // rgb
						inputs[2].setName("R Range");
						inputs[4].setName("G Range");
						inputs[6].setName("B Range");
						break;
					
					case 1 : // hsv
						inputs[2].setName("H Range");
						inputs[4].setName("S Range");
						inputs[6].setName("V Range");
						break;
					
					case 2 : // oklch
						inputs[2].setName("L Range");
						inputs[4].setName("C Range");
						inputs[6].setName("H Range");
						break;
						
				}
			}
		#endregion
		
		if(_amou < 0) return [];
		
		var ar = array_create(_amou);
		
		for( var i = 0; i < _amou; i++ ) {
			var _c;
			var _t = _amou <= 1? .5 : i / (_amou - 1);
			
			var _ta = _rngaC? _rngaC.get(_t) : _t;
			var _tb = _rngbC? _rngbC.get(_t) : _t;
			var _tc = _rngcC? _rngcC.get(_t) : _t;
			
			var _va = _shfa + lerp(_rnga[0], _rnga[1], _ta);
			var _vb = _shfb + lerp(_rngb[0], _rngb[1], _tb);
			var _vc = _shfc + lerp(_rngc[0], _rngc[1], _tc);
			
			_va = _chan == 1? pfract(_va) : clamp(_va, 0, 1);
			_vb =                           clamp(_vb, 0, 1);
			_vc = _chan == 2? pfract(_vc) : clamp(_vc, 0, 1);
			
			switch(_chan) {
				case 0 : _c = _make_color_rgba(_va, _vb, _vc, 1); break;
				case 1 : _c = _make_color_hsva(_va, _vb, _vc, 1); break;
				case 2 : _c = make_color_oklch([_va, _vb*.4, _vc*360]);  break;
					
			}
			
			ar[i] = _c;
		}
		
		return ar;
	}
	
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