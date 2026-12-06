function rangeBox(_onModify) : widget() constructor {
	#region data
		attributes = {
			linked : false,
		};
		
		onModify = _onModify;
		disp_w   = 0;
		extras   = -1;
		
		rangeDrag = false;
		rangeDrag_mx = 0;
		rangeDrag_my = 0;
		rangeDrag_ss = 0;
		
		tooltip	 = new tooltipSelector("Value Type", [
			__txt("widget_range_random",   "Range"),
			__txt("widget_range_constant", "Constant"),
		]);
		
		onModifyIndex = function(val, _i) /*=>*/ { 
			var modi = false;
			
			if(attributes.linked) {
				modi = onModify(toNumber(val), 0) || modi;
				modi = onModify(toNumber(val), 1) || modi;
				return modi;
			}
			
			return onModify(toNumber(val), _i); 
		}
		
		labels = [ "min", "max" ];
		onModifySingle[0] = function(v) /*=>*/ {return onModifyIndex(toNumber(v), 0)};
		onModifySingle[1] = function(v) /*=>*/ {return onModifyIndex(toNumber(v), 1)};
		
		tb[0] = textBox_Number(onModifySingle[0]).setHide(true).setLabel(labels[0]);
		tb[1] = textBox_Number(onModifySingle[1]).setHide(true).setLabel(labels[1]);
	#endregion
	
	#region menu
		context_menu = [];
		array_push(context_menu, menuItem(__txt("Link Axis"), function() /*=>*/ {return function() /*=>*/ { attributes.linked = !attributes.linked }})
			.setToggle(function() /*=>*/ {return attributes.linked}));
	#endregion
	
	////- Set
	
	static setSuffix   = function(_v) /*=>*/ { 
		tb[0].setSuffix(_v); 
		tb[1].setSuffix(_v); 
		return self; 
	}
	
	static setBoxColor = function(_v) /*=>*/ { 
		tb[0].setBoxColor(_v); 
		tb[1].setBoxColor(_v); 
		return self; 
	}
	
	static setFont = function(_f = noone) /*=>*/ { 
		font = _f;
		tb[0].setFont(_f);
		tb[1].setFont(_f);
		return self; 
	}

	static setInteract = function(_inter = noone) /*=>*/ { 
		interactable = _inter;
		
		tb[0].interactable = _inter;
		if(!attributes.linked) tb[1].interactable = _inter;
	} 
	
	static register = function(_parent = noone) /*=>*/ { 
		tb[0].register(_parent);
		if(!attributes.linked) tb[1].register(_parent);
	} 
	
	static isHovering = function() /*=>*/ {return tb[0].isHovering() || tb[1].isHovering()};
	
	////- Draw
	
	static onSetParam  = function(params) {
		tb[0].setParam(params);
		tb[1].setParam(params);
	}
	
	static drawParam = function(params) { 
		setParam(params);
		return draw(params.x, params.y, params.w, params.h, params.data, params.m);
	} 
	
	static draw = function(_x, _y, _w, _h, _data, _m) { 
		x = _x;
		y = _y;
		w = _w;
		h = _h;
		
		if(array_invalid(_data)) return h;
		
		for( var i = 0, n = array_length(tb); i < n; i++ ) tb[i].junction = junction;
		tooltip.index = attributes.linked;
		
		var _icon_blend = attributes.linked? COLORS._main_accent : COLORS._main_icon;
		var bs = min(_h, ui(32));
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, x, y, w, h, boxColor,  1);
		
		if(side_button) {
			var bx = _x + _w - bs;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, _h, CDEF.main_mdwhite, 1);
			side_button.setFocusHover(active, hover);
			side_button.draw(bx, _y + _h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			_w -= bs;
		}
		
		if(side_button2) {
			var bx = _x + _w - bs;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, _h, CDEF.main_mdwhite, 1);
			side_button2.setFocusHover(active, hover);
			side_button2.draw(bx, _y + _h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			_w -= bs;
		}
		
		var bx = _x;
		var by = _y + _h / 2 - bs / 2;
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, _h, CDEF.main_mdwhite, 1);
		var b  = buttonInstant_Pad(THEME.button_hide_fill, bx, by, bs, bs, _m, hover, active, tooltip, THEME.value_link, attributes.linked, _icon_blend);
		var tg = false;
		
		if(b == 1 && key_mod_press(SHIFT) && MOUSE_WHEEL != 0) tg = true;
		if(b == 2) tg = true;
		
		if(tg) {
			attributes.linked = !attributes.linked;
			if(attributes.linked) {
				onModify(_data[0], 0);
				onModify(_data[0], 1);
			}
		}
	
		_x += bs;
		_w -= bs;
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 0, x, y, w, h, boxColor, .5 + .5 * interactable);
		
		var ps = h / 2;
		var px = _x + _w / 2;
		var py =  y +  h / 2;
		
		if(rangeDrag) {
			hover = false;
			
			var _dt = (_m[0] - rangeDrag_mx) / w;
			var _sc = power(2, _dt);
			
			var _vx = rangeDrag_ss[0] * _sc;
			var _vy = rangeDrag_ss[1] * _sc;
			
			addCurrentHotkey("Range", [[key_get_name(0, MOD_KEY.ctrl), "Round Value"]]);
			if(key_mod_press(KCONTROL)) {
				_vx = round(_vx);
				_vy = round(_vy);
			}
			
			var u0 = onModify(_vx, 0); 
			var u1 = onModify(_vy, 1); 
			if(u0 || u1) UNDO_HOLDING = true;
			
			if(mouse_lrelease()) {
				UNDO_HOLDING = false;
				rangeDrag    = false;
			}
		}
		
		if(attributes.linked) {
			disp_w = _w;
			tb[0].setFocusHover(active, hover);
			tb[0].draw(_x, _y, disp_w, _h, _data[0], _m);
			tb[0].setLabel("");
			
		} else if(array_safe_length(_data) >= 2) {
			disp_w = _w / 2;
			
			var bxHover = hover && point_in_rectangle(_m[0], _m[1], x, y, x + w, y + h);
			var tbHover = bxHover;
			
			if(bxHover && w > ui(80)) {
				var pHover = hover && point_in_rectangle(_m[0], _m[1], px-ps, py-ps, px+ps, py+ps);
				if(pHover) tbHover = false;
			}
			
			for(var i = 0; i < 2; i++) {
				tb[i].setFocusHover(active, tbHover);
				tb[i].setLabel(labels[i]);
				
				var bx  = _x + disp_w * i;
				tb[i].draw(bx, _y, disp_w - 1, _h, _data[i], _m);
				tbHover &= !tb[i].isHovering();
			}
			
			if(rangeDrag) {
				draw_sprite_ui(THEME.window_pan_icon, 0, px, py, 1, 1, 0, COLORS._main_accent, 1);
				
			} else if(bxHover && w > ui(80)) {
				draw_sprite_ui(THEME.window_pan_icon, 0, px, py, 1, 1, 0, pHover? COLORS._main_icon_light : COLORS._main_icon, 1);
				if(pHover && mouse_lpress(active)) {
					rangeDrag = true;
					rangeDrag_mx = _m[0];
					rangeDrag_my = _m[1];
					rangeDrag_ss = [_data[0], _data[1]];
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