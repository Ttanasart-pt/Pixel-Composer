function Node_Pack_Sprites(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Pack Sprites";
	
	////- =Packing
	newInput( 1, nodeValue_EScroll( "Algorithm",  0, { data: [ "Skyline", "Shelf", "Top left", "Best fit" ], update_hover: false }));
	newInput( 4, nodeValue_Int(     "Spacing",    0   ));
	newInput( 2, nodeValue_Int(     "Max Width",  128 ));
	newInput( 3, nodeValue_Int(     "Max Height", 128 ));
	
	////- =Sprties
	newInput( 0, nodeValue_Surface( "Sprites" ));
	// 5
	
	newOutput( 0, nodeValue_Output( "Packed Image", VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "Atlas Data",   VALUE_TYPE.atlas,   []    ));
	
	input_display_list = [ 
		[ "Packing", false ],  1,  4,  2,  3,  
		[ "Sprties", false ],  0, 
	];
	
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		newInput(index, nodeValue_Surface("Sprites")).setVisible(true, true);
		
		array_push(input_display_list, index);
		postCreateNewInput(index);
		refreshDynamicDisplay();
		return inputs[index];
	} 
	
	setDynamicInput(1);
	
	////- Nodes
	
	temp_surface = [noone, noone, noone];
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var rect = outputs[1].getValue();
		var spac = getInputData(4);
		
		draw_set_color(COLORS._main_accent);
		
		for( var i = 0, n = array_length(rect); i < n; i++ ) {
			var r = rect[i];
			
			var _surf = r.getSurface();
			var _sx   = r.x;
			var _sy   = r.y;
			
			if(!is_surface(_surf)) continue;
			
			var _sw = surface_get_width_safe(_surf);
			var _sh = surface_get_height_safe(_surf);
			
			draw_rectangle(
				_x + _s * (_sx), 
				_y + _s * (_sy), 
				_x + _s * (_sx + _sw), 
				_y + _s * (_sy + _sh), true);
		}
	}
	
	static update = function() {
		#region data
			var _algo = getInputData( 1);
			var _spac = getInputData( 4);
			
			var _inpt = getInputData( 0);
			var _iamo = getInputAmount();
			
			inputs[2].setVisible(_algo <= 2);
			inputs[3].setVisible(_algo == 0);
		#endregion
		
		var _surfaces = [];
		if(is_array(_inpt)) array_append(_surfaces, _inpt);
		else array_push(_surfaces, _inpt);
		
		for( var i = 0; i < _iamo; i++ ) {
			var _surf = getInputData(input_fix_len + i * data_length);
			if(is_array(_surf)) array_append(_surfaces, _surf);
			else array_push(_surfaces, _surf);
		}
		
		if(array_empty(_surfaces)) return;
		
		var _rects = [];
		var _ind   = 0;
		
		for( var i = 0, n = array_length(_surfaces); i < n; i++ ) {
			var s = _surfaces[i];
			if(!is_surface(s)) continue;
			
			_rects[_ind] = new SurfaceAtlas(s);
			_rects[_ind].w = surface_get_width_safe(s)  + _spac * 2;
			_rects[_ind].h = surface_get_height_safe(s) + _spac * 2;
			
			_ind++;
		}
		
		array_resize(_rects, _ind);
		
		#region packing
			var pack;
			
			switch(_algo) {
				case 0 : 
					var _wid = getInputData(2);
					var _hei = getInputData(3);
					pack = sprite_pack_skyline(_rects, _wid, _hei); 
					break;
					
				case 1 : 
					var _wid = getInputData(2);
					pack = sprite_pack_shelf(_rects, _wid); 
					break;
					
				case 2 : 
					var _wid = getInputData(2);
					pack = sprite_pack_bottom_left(_rects, _wid); 
					break;
					
				case 3 : 
					pack = sprite_pack_best_fit(_rects); 
					break;
			}
			
			var area  = pack[0];
			var rect  = pack[1];
			var atlas = [];
			
			if(array_length(rect) < array_length(_rects))
				log_warning("Pack Sprite", $"Not enought space, packed {array_length(rect)} out of {array_length(_rects)} images.", noone, self);
		#endregion
		
		var sw  = area.w;
		var sh  = area.h;
		var fmt = surface_get_format(_surfaces[0]);
		
		var _outSurf = outputs[0].getValue();
		    _outSurf = surface_verify(_outSurf, sw, sh, fmt);
		    outputs[0].setValue(_outSurf);
		
		for( var i = 0, n = array_length(temp_surface); i < n; i++ ) {
	    	temp_surface[i] = surface_verify(temp_surface[i], sw, sh, fmt);
	    	surface_clear(temp_surface[i]);
		}
		blend_temp_surface = temp_surface[2];
		
		var bg = 0;
		for( var i = 0, n = array_length(rect); i < n; i++ ) {
			var r = rect[i];
			var s = r.surface.surface;
			
			var dx = r.x + _spac; 
			var dy = r.y + _spac;
			
			array_push(atlas, new SurfaceAtlas(s, dx, dy));
			
			surface_set_shader(temp_surface[bg], noone, true, BLEND.over);
				draw_surface_blend_ext(temp_surface[!bg], s, dx, dy);
			surface_reset_shader();
			bg = !bg;
		}
		
		surface_set_shader(_outSurf, noone, true, BLEND.over);
			draw_surface(temp_surface[!bg], 0, 0);
		surface_reset_shader();
		
		outputs[1].setValue(atlas);
	}
}