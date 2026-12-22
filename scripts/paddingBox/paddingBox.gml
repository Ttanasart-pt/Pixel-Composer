enum PADDING { right, top, left, bottom }

function paddingBox(_onModify, _unit = noone) : widget() constructor {
	#region data
		attributes = { linked : false };
		onModify  = _onModify;
		unit	  = _unit;
		b_link    = button(function() /*=>*/ { attributes.linked = !attributes.linked; }).setIcon(THEME.value_link).iconPad();
		
		current_value = [1,1,1,1];
		
		onModifyIndex = function(val, index) { 
			if(attributes.linked) {
				var modi = false;
				var cval = current_value[index];
				
				for( var i = 0; i < 4; i++ ) {
					var v = cval == 0? val : current_value[i] * val / cval;
					modi  = onModify(v, i) || modi;
				}
				
				return modi;
			}
			
			return onModify(val, index); 
		}
		
		onModifySingle[0] = function(val) /*=>*/ { onModifyIndex(val, 0); }
		onModifySingle[1] = function(val) /*=>*/ { onModifyIndex(val, 1); }
		onModifySingle[2] = function(val) /*=>*/ { onModifyIndex(val, 2); }
		onModifySingle[3] = function(val) /*=>*/ { onModifyIndex(val, 3); }
		
		for(var i = 0; i < 4; i++) {
			tb[i] = textBox_Number(onModifySingle[i]);
			tb[i].slidable = true;
			tb[i].hide     = true;
		}
		
		tb[2].label = "l";
		tb[0].label = "r";
						  
		tb[1].label = "t";
		tb[3].label = "b";
	#endregion
	
	#region menu
		context_menu = [];
		array_push(context_menu, menuItem(__txt("Link Axis"), function() /*=>*/ {return function() /*=>*/ { attributes.linked = !attributes.linked }}).setToggle(function() /*=>*/ {return attributes.linked}));
	#endregion
	
	////- Setters
	
	static setInteract = function(interactable = noone) { 
		self.interactable   = interactable;
		b_link.interactable = interactable;
		
		for( var i = 0; i < 4; i++ ) 
			tb[i].interactable = interactable;
	} 
	
	static register = function(parent = noone) { 
		b_link.register();
		
		if(unit != noone && unit.reference != noone)
			unit.triggerButton.register(parent);
		
		tb[1].register(parent);
		tb[2].register(parent);
		tb[0].register(parent);
		tb[3].register(parent);
	} 
	
	static isHovering = function() { 
		for( var i = 0, n = array_length(tb); i < n; i++ ) if(tb[i].isHovering()) return true;
		return false;
	}
	
	////- Draw
	
	static fetchHeight = function(params) { return params.h * 3; }
	static drawParam   = function(params) { 
		setParam(params);
		for(var i = 0; i < 4; i++) tb[i].setParam(params);
		return draw(params.x, params.y, params.w, params.h, params.data, params.m); 
	}
	
	static draw = function(_x, _y, _w, _h, _data, _m) {
		x = _x;
		y = _y;
		w = _w;
		h = _h * 3;
		
		var _bs = min(_h, ui(32));
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, x, y, w, h, boxColor, 1);
		for( var i = 0, n = array_length(tb); i < n; i++ ) tb[i].junction = junction; 
		
		current_value = _data;
		
		b_link.setFocusHover(active, hover);
		b_link.icon_index = attributes.linked;
		b_link.icon_blend = attributes.linked? COLORS._main_accent : COLORS._main_icon;
		b_link.tooltip = attributes.linked? __txt("Unlink values") : __txt("Link values");
	
		var _bx = _x;
		var _by = _y + _h / 2 - _bs / 2;
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, _bx, _y, _bs, h, CDEF.main_mdwhite, 1);
		b_link.draw(_bx, _by, _bs, _bs, _m, THEME.button_hide_fill);
		
		_w -= _bs;
		_x += _bs;
		
		if(unit != noone && unit.reference != noone) {
			unit.triggerButton.setFocusHover(iactive, ihover);			
			unit.draw(_bx, _by + _h, _bs, _bs, _m);
		}
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 0, x, y, w, h, boxColor, 0.5 + 0.5 * interactable);	
		
		var tb_w = _w / 2;
		var tb_h = _h;
		
		var tb_lx = _x;
		var tb_ly = _y + _h;
			
		var tb_rx = _x + tb_w;
		var tb_ry = _y + _h;
			
		var tb_tx = _x + tb_w / 2;
		var tb_ty = _y;
			
		var tb_bx = _x + tb_w / 2;
		var tb_by = _y + _h + _h;
		
		var tbHover = hover;
		
		tb[2].setFocusHover(active, tbHover);
		tb[2].draw(tb_lx, tb_ly, tb_w, tb_h, array_safe_get_fast(_data, 2), _m);
		tbHover &= !tb[2].isHovering();
		
		tb[0].setFocusHover(active, tbHover);
		tb[0].draw(tb_rx, tb_ry, tb_w, tb_h, array_safe_get_fast(_data, 0), _m);
		tbHover &= !tb[0].isHovering();
		
		tb[1].setFocusHover(active, tbHover);
		tb[1].draw(tb_tx, tb_ty, tb_w, tb_h, array_safe_get_fast(_data, 1), _m);
		tbHover &= !tb[1].isHovering();
		
		tb[3].setFocusHover(active, tbHover);
		tb[3].draw(tb_bx, tb_by, tb_w, tb_h, array_safe_get_fast(_data, 3), _m);
		tbHover &= !tb[3].isHovering();
			
		resetFocus();
		
		return h;
	}
	
	////- Action
	
	static free = function() {
		for( var i = 0, n = array_length(tb); i < n; i++ ) tb[i].free();
	}
}