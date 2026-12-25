function buttonAnchor(_input = noone, _onModify = noone) : widget() constructor {
	onModify = _onModify;
	input    = _input;
	index    = 4;
	click    = true;
	
	center   = true;
	context  = noone;
	
	alpha    = 1;
	
	static drawParam = function(params) { return draw(params.x, params.y, params.w, params.h, params.m); }
	
	static setIndex = function(anc) {
		index = round(anc[1] * 2 * 3) + round(anc[0] * 2);
		return self;
	}
	
	static trigger = function(_index) {
		var val = [0,0];
		switch(_index) {
			case 0 : val = [ 0.0, 0.0 ]; break; case 1 : val = [ 0.5, 0.0 ]; break; case 2 : val = [ 1.0, 0.0 ]; break;
			case 3 : val = [ 0.0, 0.5 ]; break; case 4 : val = [ 0.5, 0.5 ]; break; case 5 : val = [ 1.0, 0.5 ]; break;
			case 6 : val = [ 0.0, 1.0 ]; break; case 7 : val = [ 0.5, 1.0 ]; break; case 8 : val = [ 1.0, 1.0 ]; break;
		}
		
		if(input == noone) { 
			onModify(_index, val);
			return;
		}
		
		input.setValue(val);
	}
	
	static draw = function(_x, _y, _w, _h, _m, spr = THEME.button_def, blend = c_white) {
		x = _x;
		y = _y;
		w = _w;
		h = _h;
		
		var cx = x + w / 2;
		var cy = y + h / 2;
		hovering = false;
		
		var spac = floor((min(_w, _h) - ui(4)) / 3);
		var size = spac / 2;
		
		var hovInd = -1;
		
		for( var i = -1; i <= 1; i++ ) 
		for( var j = -1; j <= 1; j++ ) {
			if(!center && i == 0 && j == 0) continue;
			
			var _bx  = cx + j * spac;
			var _by  = cy + i * spac;
			var _in  = (i + 1) * 3 + (j + 1);
			var hov = hover && point_in_rectangle(_m[0], _m[1], _bx - size, _by - size, _bx + size, _by + size);
			
			if(hov) {
				hovering = true;
				hovInd   = _in;
			}
		}
		
		for( var i = -1; i <= 1; i++ ) 
		for( var j = -1; j <= 1; j++ ) {
			if(!center && i == 0 && j == 0) continue;
			
			var _bx  = cx + j * spac;
			var _by  = cy + i * spac;
			var _in  = (i + 1) * 3 + (j + 1);
			var _fil = is_array(index)? index[_in] : _in == index;
			
			var hov = hovInd == _in;
			var cc  = hov? COLORS._main_accent : COLORS._main_icon_light;
			var aa  = (_fil || hov)? 1 : .5 * alpha;
			
			draw_sprite_ext(THEME.prop_anchor, _fil, _bx - size, _by - size, spac / 10, spac / 10, 0, cc, aa);
			if(hov && mouse_lclick(active)) trigger(_in);
		}
		
		resetFocus();
		
		return _h;
	}
}