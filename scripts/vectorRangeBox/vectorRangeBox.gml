function vectorRangeBox(_size, _type, _onModify, _unit = noone) : widget() constructor {
	#region data
		attributes = {
			linked : false,
			ranged : false,
		};
		
		current_value = [];
		
		size     = _size;
		dim      = ceil(_size / 2);
		type     = _type;
		onModify = _onModify;
		unit	 = _unit;
		
		disp_h = 0;
		
		rangeDrag = false;
		rangeDrag_mx = 0;
		rangeDrag_my = 0;
		rangeDrag_ss = 0;
		
		tooltip_ranged = new tooltipSelector("Value Type", [ __txt("widget_range_constant", "Constant"), __txt("widget_range_random", "Random Range") ]);
		
		onModifyIndex = function(val, index) { 
			var v = toNumber(val);
			
			if(!attributes.linked && attributes.ranged) return onModify(v, index);
			var modi = false;
			var cval = current_value[index];
			
			if(attributes.linked && !attributes.ranged) {
				for( var i = 0; i < size; i++ ) {
					var v0 = cval == 0? v : current_value[i] * v / cval;
					var m  = onModify(v0, i); modi = modi || m;
				}
				
			} else if(attributes.linked) {
				if(dim >= 1) { 
					var ii = 0 + (index % 2);
					var v0 = cval == 0? v : current_value[ii] * v / cval;
					var  m = onModify(v0, ii); modi = modi || m; 
				}
				
				if(dim >= 2) { 
					var ii = 2 + (index % 2);
					var v0 = cval == 0? v : current_value[ii] * v / cval;
					var  m = onModify(v0, ii); modi = modi || m; 
				}
				
				if(dim >= 3) { 
					var ii = 4 + (index % 2);
					var v0 = cval == 0? v : current_value[ii] * v / cval;
					var  m = onModify(v0, ii); modi = modi || m; 
				}
				
			} else if(!attributes.ranged) {
				var ind = floor(index / 2) * 2;
				
				var v0 = cval == 0? v : current_value[ind + 0] * v / cval;
				var m  = onModify(v0, ind + 0); modi = modi || m;
				
				var v0 = cval == 0? v : current_value[ind + 1] * v / cval;
				var m  = onModify(v0, ind + 1); modi = modi || m;
			}
			
			return modi;
		}
		
		axis = [ "min", "max" ];
		extras = -1;
	#endregion
	
	#region menu
		context_menu = [];
		array_push(context_menu, menuItem(__txt("Link Axis"), function() /*=>*/ {return function() /*=>*/ { attributes.linked = !attributes.linked }}).setToggle(function() /*=>*/ {return attributes.linked}));
		array_push(context_menu, menuItem(__txt("Use Range"), function() /*=>*/ {return function() /*=>*/ { attributes.ranged = !attributes.ranged }}).setToggle(function() /*=>*/ {return attributes.ranged}));
	#endregion
	
	////- Textbox
	
	tb[0] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,0)}).setHide(1);
	tb[1] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,1)}).setHide(1);
	
	if(dim >= 2) {
		tb[2] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,2)}).setHide(1);
		tb[3] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,3)}).setHide(1);
	}
	
	if(dim >= 3) {
		tb[4] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,4)}).setHide(1);
		tb[5] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,5)}).setHide(1);
	}
	
	if(dim >= 4) {
		tb[6] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,6)}).setHide(1);
		tb[7] = new textBox(_type, function(v) /*=>*/ {return onModifyIndex(v,7)}).setHide(1);
	}
	
	////- Set
	
	static setInteract = function(interactable = noone) {
		self.interactable = interactable;
		for( var i = 0; i < size; i++ ) tb[i].interactable = interactable;
	}
	
	static register = function(parent = noone) { for( var i = 0; i < size; i++ ) tb[i].register(parent); }
	
	static isHovering = function() { 
		for( var i = 0, n = array_length(tb); i < n; i++ ) if(tb[i].isHovering()) return true;
		return false;
	}
	
	////- Draw
	
	static fetchHeight = function(params) { return attributes.ranged? params.h * 2 : params.h; }
	static drawParam   = function(params) {
		setParam(params);
		for(var i = 0; i < size; i++) tb[i].setParam(params);
		
		return draw(params.x, params.y, params.w, params.h, params.data, params.m);
	}
	
	static draw = function(_x, _y, _w, _h, _data, _m) {
		x = _x;
		y = _y;
		w = _w;
		
		_data = array_verify(_data, size);
		current_value = _data;
		
		for( var i = 0, n = array_length(tb); i < n; i++ ) tb[i].junction = junction; 
		
		h = attributes.ranged? _h * 2 : _h;
		
		var bs = min(_h, ui(32));
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, x, y, w, h, boxColor, 1);
		
		if(side_button) {
			var bx = _x + _w - bs;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, h, CDEF.main_mdwhite, 1);
			side_button.setFocusHover(active, hover);
			side_button.draw(bx, _y + _h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			_w -= bs;
		}
		
		if(side_button2) {
			var bx = _x + _w - bs;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, h, CDEF.main_mdwhite, 1);
			side_button2.setFocusHover(active, hover);
			side_button2.draw(bx, _y + _h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			_w -= bs;
		}
	
		var bx = _x;
		var by = _y + _h / 2 - bs / 2;
		var bc = attributes.linked? COLORS._main_accent : COLORS._main_icon;
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs * 2, h, CDEF.main_mdwhite, 1);
		if(buttonInstant_Pad(THEME.button_hide_fill, bx, by, bs, bs, _m, hover, active, __txt("Link axis"), THEME.value_link, attributes.linked, bc) == 2)
			attributes.linked = !attributes.linked;
		
		bx += bs;
		
		tooltip_ranged.index = attributes.ranged;
		var b  = buttonInstant_Pad(THEME.button_hide_fill, bx, by, bs, bs, _m, hover, active, tooltip_ranged, THEME.value_range, attributes.ranged);
		var tg = false;
		if(b == 1 && key_mod_press(SHIFT) && MOUSE_WHEEL != 0) tg = true;
		if(b == 2) tg = true;
		
		if(tg) {
			attributes.ranged = !attributes.ranged;
			
			if(!attributes.ranged) {
				if(dim >= 1) { onModifyIndex(_data[0], 1); }
				if(dim >= 2) { onModifyIndex(_data[2], 3); }
				if(dim >= 3) { onModifyIndex(_data[4], 5); }
			}
		}
		
		_x += bs * 2;
		_w -= bs * 2;
	
		var ww = _w / dim;
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 0, x, y, w, h, boxColor, 0.5 + 0.5 * interactable);	
		
		if(attributes.linked)
			draw_sprite_stretched_ext(THEME.ui_scrollbar, 0, _x + ww / 2 - ui(2), _y + _h / 2, _w - ww, ui(4), COLORS._main_accent, .2);
		
		if(rangeDrag) {
			hover = false;
			
			var _dt = (_m[0] - rangeDrag_mx) / w;
			var _sc = power(2, _dt);
			var _ed = false;
			
			setHOTKEY("Vector", [Key(,MOD_KEY.ctrl), "Round Value"]);
			
			if(attributes.ranged) {
				for( var i = 0; i < dim; i++ ) {
					var ind = i * 2 + rangeDrag - 1;
					var _v = rangeDrag_ss[ind] * _sc;
					if(key_mod_press(KCONTROL))
						_v = round(_v);
					
					var u = onModify(_v, ind); _ed |= u;
				}
				
			} else {
				for( var i = 0; i < dim; i++ ) {
					var ind = i * 2;
					var _v = rangeDrag_ss[ind] * _sc;
					if(key_mod_press(KCONTROL))
						_v = round(_v);
					
					var u = onModify(_v, ind); _ed |= u;
				}
			}
			
			if(_ed) UNDO_HOLDING = true;
			
			if(mouse_lrelease()) {
				UNDO_HOLDING = false;
				rangeDrag    = false;
			}
		}
		
		var bxHover = hover && point_in_rectangle(_m[0], _m[1], x, y, x + w, y + h);
		var tbHover = bxHover;
		
		if(attributes.ranged) {
			for( var j = 0; j < 2; j++ ) {
				var by  = _y + _h * j;
				
				for( var i = 1; i < dim; i++ ) {
					var bx  = _x + ww * i;
					
					var ps = _h / 2;
					var px = bx;
					var py = by + _h / 2;
					
					if(bxHover && w > ui(80)) {
						var pHover = hover && point_in_rectangle(_m[0], _m[1], px-ps, py-ps, px+ps, py+ps);
						if(pHover) tbHover = false;
					}
				}
				
				for( var i = 0; i < dim; i++ ) {
					var bx  = _x + ww * i;
					var ind = i * 2 + j;
					
					var ps = _h / 2;
					var px = bx;
					var py = by + _h / 2;
					
					if(i == 0) tb[ind].label = axis[j];
					tb[ind].setFocusHover(active, tbHover);
					tb[ind].draw(bx, by, ww, _h, array_safe_get_fast(_data, ind), _m);
					tbHover &= !tb[ind].isHovering();
					
					if(i == 0) continue;
					if(rangeDrag == 1 + j) {
						draw_sprite_ui(THEME.window_pan_icon, 0, px, py, 1, 1, 0, COLORS._main_accent, 1);
						
					} else if(bxHover && w > ui(80)) {
						draw_sprite_ui(THEME.window_pan_icon, 0, px, py, 1, 1, 0, pHover? COLORS._main_icon_light : COLORS._main_icon, 1);
						if(pHover && mouse_lpress(active)) {
							rangeDrag = 1 + j;
							rangeDrag_mx = _m[0];
							rangeDrag_my = _m[1];
							rangeDrag_ss = array_clone(_data);
						}
					}
				}
			}
			
		} else {
			for( var i = 1; i < dim; i++ ) {
				var bx  = _x + ww * i;
				var by  = _y;
				
				var ps = _h / 2;
				var px = bx;
				var py = by + _h / 2;
				
				if(bxHover && w > ui(80)) {
					var pHover = hover && point_in_rectangle(_m[0], _m[1], px-ps, py-ps, px+ps, py+ps);
					if(pHover) tbHover = false;
				}
			}
			
			for( var i = 0; i < dim; i++ ) {
				var bx  = _x + ww * i;
				var by  = _y;
				var ind = i * 2;
				
				var ps = _h / 2;
				var px = bx;
				var py = by + _h / 2;
				
				tb[ind].label = "";
				tb[ind].setFocusHover(active, tbHover);
				tb[ind].draw(bx, by, ww, _h, array_safe_get_fast(_data, ind), _m);
				tbHover &= !tb[ind].isHovering();
				
				if(i == 0) continue;
				if(rangeDrag) {
					draw_sprite_ui(THEME.window_pan_icon, 0, px, py, 1, 1, 0, COLORS._main_accent, 1);
					
				} else if(bxHover && w > ui(80)) {
					draw_sprite_ui(THEME.window_pan_icon, 0, px, py, 1, 1, 0, pHover? COLORS._main_icon_light : COLORS._main_icon, 1);
					if(pHover && mouse_lpress(active)) {
						rangeDrag = true;
						rangeDrag_mx = _m[0];
						rangeDrag_my = _m[1];
						rangeDrag_ss = array_clone(_data);
					}
				}
			}
		}
		
		resetFocus();
		
		return h;
	}
	
	////- Action
	
	static free = function() {
		for( var i = 0, n = array_length(tb); i < n; i++ ) tb[i].free();
	}
}