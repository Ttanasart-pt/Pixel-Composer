function rotator(_onModify, _step = -1) : widget() constructor {
	#region data
		onModify    = _onModify;
		valStep	    = _step;
		side_button = noone;
		
		scale    = 1;
		hoverRot = false;
		dragging = noone;
		drag_sv  = 0;
		halign   = fa_center;
		
		tb_value = textBox_Number(function(v) /*=>*/ {return onModify(v)}).setSlideSpeed(1/50);
		tb_value.quickedit = 1;
	#endregion
	
	////- Setters
	
	static setInteract = function(i=noone) /*=>*/ { interactable = i; tb_value.interactable = i; }
	static register    = function(p=noone) /*=>*/ { tb_value.register(p); }
	static isHovering  = function() /*=>*/ {return hoverRot || tb_value.hovering};
	
	////- Draw
	
	static drawParam  = function(params) /*=>*/ { 
		setParam(params);
		tb_value.setParam(params);
		return draw(params.x, params.y, params.w, params.h, params.data, params.m); 
	}
	
	static draw = function(_x, _y, _w, _h, _data, _m, draw_tb = true) {
		x = _x;
		y = _y;
		w = _w;
		h = _h;
		
		tb_value.setHide(1);
		
		if(!is_real(_data)) {
			tb_value.setFocusHover(active, hover);
			
			tb_value.junction = junction;
			tb_value.draw(_x, _y, _w, _h, _data, _m);
			return h;
		}
		
		var _r  = _h;
		var _bs = min(_h, ui(32));
		var _drawRot = _w - _r > ui(64);
		
		if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, x, y, w, h, boxColor, 1);
		
		var sb1 = _drawRot && side_button;
		var sb2 = _drawRot && side_button2;
		var sbw = _bs * (sb1 + sb2);
		var bx  = _x + _w - _bs;
		
		if(sbw && hide <= 0) draw_sprite_stretched_ext(THEME.textbox, 3, _x + _w - sbw, _y, sbw, _h, CDEF.main_mdwhite, 1);
		
		if(sb1) {
			side_button.setFocusHover(active, hover);
			side_button.draw(bx, _y + _h / 2 - _bs / 2, _bs, _bs, _m, THEME.button_hide_fill);
			bx -= _bs;
			_w -= _bs;
		}
		
		if(sb2) {
			side_button2.setFocusHover(active, hover);
			side_button2.draw(bx, _y + _h / 2 - _bs / 2, _bs, _bs, _m, THEME.button_hide_fill);
			bx -= _bs;
			_w -= _bs;
		}
		
		var _tx = _drawRot? _x + _r : _x;
		var _tw = _drawRot? _w - _r : _w;
		
		if(_drawRot) {
			var _kx = _x + _r / 2;
			var _ky = _y + _r / 2;
			var _kr = (_r - ui(12)) / 2;
			var _kc = COLORS._main_icon;
			hoverRot = point_in_rectangle(_m[0], _m[1], _x, _y, _x + _r, _y + _r);
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, _x, _y, _r, _h, CDEF.main_mdwhite, 1);
			if(dragging) {
				_kc = COLORS._main_icon_light;
				addCurrentHotkey("Rotator", [[key_get_name(0, MOD_KEY.shift), "Snap Angle"]]);
			
				var real_val = dragging.delta_acc + drag_sv;
				var val      = key_mod_press(SHIFT)? value_snap(real_val, 15) : real_val;
			
				if(valStep != -1) val = value_snap(real_val, valStep);
				val = round(val);
				
				if(onModify(val))
					UNDO_HOLDING = true;
			
				MOUSE_BLOCK = true;
			
				if(mouse_rpress(true, true)) {
					onModify(drag_sv);
					instance_destroy(dragging);
					dragging     = noone;
					UNDO_HOLDING = false;
				
				} else if(mouse_lrelease()) {
					instance_destroy(dragging);
					dragging     = noone;
					UNDO_HOLDING = false;
				}
			
			} else if(hover && hoverRot) {
				_kc = COLORS._main_icon_light;
			
				if(mouse_lpress(active)) {
					drag_sv  = _data;
					dragging = instance_create(0, 0, rotator_Rotator).init(_m, _kx, _ky);
				}
				
				addCurrentHotkey("Rotator", [[key_get_name(0, MOD_KEY.shift)+"+Wheel",              "Scroll Value"     ]]);
				addCurrentHotkey("Rotator", [[key_get_name(0, MOD_KEY.shift|MOD_KEY.ctrl)+"+Wheel", "Scroll Value * 10"]]);
				addCurrentHotkey("Rotator", [[key_get_name(0, MOD_KEY.shift|MOD_KEY.alt)+"+Wheel",  "Scroll Value / 10"]]);
				
				if(key_mod_press(SHIFT)) {
					var amo = 1;
					if(key_mod_press(KCONTROL)) amo *= 10;
					if(key_mod_press(ALT))      amo /= 10;
			
					if(MOUSE_WHEEL != 0) onModify(_data + amo * MOUSE_WHEEL);
				}
			}
		
			shader_set(sh_widget_rotator);
				shader_set_c("color", _kc );
				shader_set_f("side",  _r  );
				shader_set_f("angle", degtorad(_data));
			
				draw_sprite_stretched(s_fx_pixel, 0, _x, _y, _r, _r);
			shader_reset();
		}
		
		tb_value.junction = junction;
		tb_value.setFocusHover(active, hover);
		tb_value.draw(_tx, _y, _tw, _h, _data, _m);
		
		if(!tb_value.hovering && !tb_value.selecting && hide == 0) 
			draw_sprite_stretched_ext(THEME.textbox, 0, x, y, w, h, boxColor, .5 + .5 * interactable);	
		
		resetFocus();
		
		return h;
	}
	
	////- Actions
	
	static free  = function() /*=>*/ { tb_value.free(); }
}