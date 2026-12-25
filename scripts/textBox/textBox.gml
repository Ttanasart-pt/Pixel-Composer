enum TEXTBOX_INPUT { text, number }

function textBox_Text(_onModify)   { return new textBox(TEXTBOX_INPUT.text,   _onModify).setSlide(false); }
function textBox_Number(_onModify) { return new textBox(TEXTBOX_INPUT.number, _onModify); }

function textBox(_input, _onModify) : textInput(_input, _onModify) constructor {
	onRelease     = noone;
	onDeactivate  = -1;
	
	#region display
		sprite_index = -1;
		base_index   = 3;
		
		align       = _input == TEXTBOX_INPUT.number? fa_center : fa_left;
		yalign      = fa_top;
		
		hide        = false;
		color       = COLORS._main_text;
		postBlend   = c_white;
		postAlpha   = 1;
		format      = TEXT_AREA_FORMAT._default;
		precision   = 5;
		padding     = ui(8);
		increment   = true;
		
		unit        = noone;
		prefix      = "";
		suffix      = "";
		tooltip     = "";
	
		disp_x		= 0;
		disp_x_to	= 0;
		disp_x_min	= 0;
		disp_x_max	= 0;
		
		clearable    = false; 
		onClear      = undefined;
		refresh_text = false;
		
		apply_on_deactivate = true;
	#endregion
	
	#region slide
		slidable       = true;
		sliding        = false;
		slidePen       = false;
		slide_delta    = 0;
		slide_int      = false;
		slide_speed    = 1 / 250;
		slide_snap     = 0;
		
		slider_dx      = 0;
		slider_dy      = 0;
		slider_my      = 0;
		slider_mulp    = 0;
		slider_def_val = 0;
		slider_cur_val = 0;
		slider_cur_del = 0;
		slider_object  = noone;
		
		slide_mx = undefined;
		slide_my = undefined;
		
		use_range      = false;
		range_min      = 0;
		range_max      = 0;
		slide_range    = noone;
		curr_range     = [ 0, 1 ];
	#endregion
	
	#region label
		label           = "";
		labelColor      = COLORS._main_text_sub;
		labelAlpha      = .65;
		labelSpr        = noone;
		labelSprIndex   = 0;
		labelAlign      = fa_left;
		highlight_color = -1; 
		highlight_alpha = 1;
		
		placeHolder     = "";
	#endregion
	
	#region text data
		text_surface  = noone;
		password_show = false;
		
		no_empty      = true;
		
		_current_text = "";
		_input_text   = "";
		_input_value  = 0;
		_last_text    = "";
		current_value = "";
		_disp_text    = "";
	#endregion
	
	#region cursor
		cursor			= 0;
		cursor_pos		= 0;
		cursor_pos_y	= 0;
		cursor_pos_to	= 0;
		cursor_select	= -1;
	#endregion
	
	#region interact
		click_block  = 0;
		mouse_lhold  = false;
		quickedit    = 0;
		
		shake_amount = 0;
	#endregion
	
	#region history
		undoable   = true;
		undo_stack = ds_stack_create();
		redo_stack = ds_stack_create();
	#endregion
	
	#region context menu
		context_menu = [
			menuItem(__txt("Copy Text"),  function() /*=>*/ { 
				clipboard_set_text(_current_text);
			}, THEME.copy),
				
			menuItem(__txt("Paste Text"), function() /*=>*/ { 
				var _text = clipboard_get_text();
				if(input == TEXTBOX_INPUT.number) _text = toNumber(_text);
				modifyValue(_text);
				
			}, THEME.paste),
			
			menuItem(__txt("Text Box Settings..."), function() /*=>*/ {return prefOpenKey("Text Area")}),
		];
		
		context_menu_selecting = [
			menuItem(__txt("Copy Text"),  function() /*=>*/ { 
				var minc = min(cursor, cursor_select);
				var maxc = max(cursor, cursor_select);
				clipboard_set_text(string_copy(cursor_select, minc + 1, maxc - minc));
			}, THEME.copy),
			
			menuItem(__txt("Paste Text"), function() /*=>*/ { 
				var _text = clipboard_get_text();
				if(input == TEXTBOX_INPUT.number) _text = toNumber(_text);
				modifyValue(_text);
			}, THEME.paste),
			
			menuItem(__txt("Text Box settings..."), function() /*=>*/ {return prefOpenKey("Text Area")}),
		];
	#endregion
	
	#region code editor
		draw_decorations = [];
	#endregion
	
	////- Setters
	
	static modifyValue  = function(value) {
		if(input == TEXTBOX_INPUT.number) {
			if(use_range) value = clamp(value, range_min, range_max);
		}
		
		if(onModifyParam == noone) onModify(value);
		else onModify(value, onModifyParam);
	}
	
	static setOnRelease  = function(_v)   /*=>*/ { onRelease   = _v;  return self; }
	static setSlide      = function(_v)   /*=>*/ { slidable    = _v;  return self; }
	static setSlideInt   = function(_v=1) /*=>*/ { slide_int   = _v;  return self; }
	static setSlideStep  = function(_v=0) /*=>*/ { slide_snap  = _v;  return self; }
	static setSlideSpeed = function(_v=0) /*=>*/ { slide_speed = _v;  return self; }
	static setSlideRange = function(_min = 0, _max = 1) /*=>*/ { slide_range = [_min, _max]; return self; }
	static setRange      = function(_rng_min, _rng_max) /*=>*/ { use_range   = true; range_min = _rng_min; range_max = _rng_max; return self; }
	
	static setPrefix     = function(_v) /*=>*/ { refresh_text = prefix != _v; prefix = _v; return self; }
	static setSuffix     = function(_v) /*=>*/ { refresh_text = suffix != _v; suffix = _v; return self; }
	
	static setAlign      = function(_v) /*=>*/ { align       = _v;    return self; }
	static setVAlign     = function(_v) /*=>*/ { yalign      = _v;    return self; }
	static setFont       = function(_v) /*=>*/ { font        = _v;    return self; }
	static setPlaceHold  = function(_v) /*=>*/ { placeHolder = _v;    return self; }
	static setIncrement  = function(_v) /*=>*/ { increment   = _v;    return self; }
	
	static setLabelAlign = function(_v) /*=>*/ { labelAlign  = _v;    return self; }
	static setLabelExt   = function(l,s)/*=>*/ { label = l; labelSpr = s; return self; }
	static setLabel      = function(_v) /*=>*/ { label       = _v;    return self; }
	static setLabelColor = function(_v) /*=>*/ { labelColor  = _v;    return self; }
	static setLabelIcon  = function(_v) /*=>*/ { labelSpr    = _v;    return self; }
	static setTooltip    = function(_t) /*=>*/ { tooltip     = _t;    return self; }
	
	static setPrecision  = function(_v) /*=>*/ { precision   = _v;    return self; }
	static setPadding    = function(_v) /*=>*/ { padding     = _v;    return self; }
	static setEmpty      = function(  ) /*=>*/ { no_empty    = false; return self; }
	static setFormat     = function(_f) /*=>*/ { format      = _f;    return self; }
	static setAutoupdate = function(  ) /*=>*/ { auto_update = true;  return self; }
	static setClearable  = function(_c=undefined) /*=>*/ { clearable   = true; onClear = _c;  return self; } 
	static setDeactivate = function(_d) /*=>*/ { onDeactivate = _d;   return self; }
	static setApplyDeactivate = function(_d) /*=>*/ { apply_on_deactivate = _d;   return self; }
	
	static setSearch = function(pl = __txt("Search") + "...") /*=>*/ {
		no_empty    = false;
		clearable   = true;
		labelSpr    = THEME.search;
		auto_update = true;
		placeHolder = pl;
		return self;
	}
	
	////- Actives
	
	static activate = function(_def_str = _current_text) { 
		if(WIDGET_CURRENT == self) return self;
		
		widget_set(self);
		WIDGET_CURRENT_SCROLL = parent;
		parentFocus();
		
		_input_text	= _def_str;
		_last_text  = _def_str;
		
		if(select_on_click) {
			cursor        = string_length(_def_str);
			cursor_select = 0;
			click_block   = 1;
		}
		
		KEYBOARD_RESET
		
		ds_stack_clear(undo_stack);
		ds_stack_clear(redo_stack);
		ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
		
		if(PEN_USE) keyboard_virtual_show(input == TEXTBOX_INPUT.number? kbv_type_numbers : kbv_type_default, kbv_returnkey_default, kbv_autocapitalize_none, true);
		
		return self;
	}
	
	static deactivate = function(_apply = true) {
		if(WIDGET_CURRENT != self) return;
		
		if(apply_on_deactivate) {
			apply();
			if(is_callable(onRelease))
				apply(true);
		}
		
		WIDGET_CURRENT = undefined;
		UNDO_HOLDING   = false;
		
		if(PEN_USE) keyboard_virtual_hide();
		
		if(onDeactivate != -1) onDeactivate();
	}
	
	static reset = function() {
		_input_text = _last_text;
		deactivate();
	}
	
	////- Edit
	
	static onKey = function(key) {
		if(key == vk_left) {
			if(key_mod_press(SHIFT)) {
				if(cursor_select == -1)
					cursor_select = cursor;
			} else 
				cursor_select = -1;
			
			moveCursor(-1);
			if(key_mod_press(KCONTROL)) {
				while(cursor > 0) {
					var ch = string_char_at(_input_text, cursor);
					if(breakCharacter(ch)) break;
					cursor--;
				}
			}
		}
				
		if(key == vk_right) {
			if(key_mod_press(SHIFT)) {
				if(cursor_select == -1)
					cursor_select = cursor;
			} else 
				cursor_select = -1;
			
			moveCursor(1);
			if(key_mod_press(KCONTROL)) {
				while(cursor < string_length(_input_text)) {
					var ch = string_char_at(_input_text, cursor);
					if(breakCharacter(ch)) break;
					cursor++;
				}
			}
		}
	}
	
	static apply = function(release = false) {
		var _val  = _input_text;
		
		if(input == TEXTBOX_INPUT.number) {
			if(is(junction, NodeValue) && string_starts_with(_input_text, "#")) {
				junction.setExpression(string_trim_start(_input_text, ["#"]));
				return false;
			}
			
			_val = evaluateFunction(_input_text);
			if(is_string(_val)) _val = 0;
		}
		
		if(no_empty && _val == "") 
			_val = _last_text;
		current_value = _val;
		
		if(release) {
			if(is_callable(onRelease)) {
				var _modi = onRelease(_val);
				if(_modi && IS_PATREON) shake_amount = PREFERENCES.textbox_shake / 4;
				return _modi;
			}
			
		} else {
			if(is_callable(onModify)) {
				var _modi = onModifyParam == noone? onModify(_val) : onModify(_val, onModifyParam);
				if(_modi && IS_PATREON) shake_amount = PREFERENCES.textbox_shake / 4;
				return _modi;
			}
		}
		
		if(IS_PATREON) shake_amount = PREFERENCES.textbox_shake / 4;
		return false;
	}
	
	static moveCursor = function(delta) {
		var ll = string_length(_input_text) + 1;
		cursor = safe_mod(cursor + delta + ll, ll);
		typing = 100;
	}
	
	static editText = function() {
		if(KEYBOARD_BLOCK) return;
		
		if(cursor == cursor_select) cursor_select = -1;
		var minc     = min(cursor, cursor_select);
		var maxc     = max(cursor, cursor_select);
		var modified = false;
		var undoing  = false;
		
		var str = KEYBOARD_PRESSED_STRING;
		
		if(is_winwin(WINWIN_CURRENT)) {
			str = winwin_keyboard_get_string(WINWIN_CURRENT);
			winwin_keyboard_set_string(WINWIN_CURRENT, "");
		}
		
		#region text editor
			if(key_mod_press(KCONTROL) && keyboard_check_pressed(ord("A"))) {
				cursor        = string_length(_input_text);
				cursor_select = 0;
			
			} else if(key_mod_press(KCONTROL) && !key_mod_press(SHIFT) && keyboard_check_pressed(ord("Z"))) {			// UNDO
				while(!ds_stack_empty(undo_stack) && _input_text == ds_stack_top(undo_stack)[0])
					ds_stack_pop(undo_stack);
				
				if(!ds_stack_empty(undo_stack)) {
					ds_stack_push(redo_stack, [_input_text, cursor, cursor_select]);
					var _pop = ds_stack_pop(undo_stack);
					_input_text   = _pop[0];
					cursor        = _pop[1];
					cursor_select = _pop[2];
					
					undoing  = true;
					modified = true;
				}
			} else if(key_mod_press(KCONTROL) && key_mod_press(SHIFT) && keyboard_check_pressed(ord("Z"))) {			// REDO
				if(!ds_stack_empty(redo_stack)) {
					ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
					var _pop = ds_stack_pop(redo_stack);
					_input_text   = _pop[0];
					cursor        = _pop[1];
					cursor_select = _pop[2];
					
					undoing  = true;
					modified = true;
				}
			} else if(key_mod_press(KCONTROL) && (keyboard_check_pressed(ord("C")) || keyboard_check_pressed(ord("X")))) {
				if(cursor_select != -1) {
					var _selecting = string_copy(_input_text, minc + 1, maxc - minc);
					clipboard_set_text(_selecting);
				}
			
			} else {
				if(key_mod_press(KCONTROL) && keyboard_check_pressed(ord("V"))) {
					var _ctxt = clipboard_get_text();
					    _ctxt = string_replace_all(_ctxt, "\t", "    ");
					    
					str = _ctxt;
					modified = true;
				}
				
				if(keyboard_check_pressed(vk_escape) || KEYBOARD_ENTER) {
				} else if(KEYBOARD_PRESSED == vk_backspace) {
					if(cursor_select == -1) {
						var str_before, str_after;
						
						if(key_mod_press(KCONTROL)) {
							var _c = cursor - 1;
							while(_c > 0) {
								var ch = string_char_at(_input_text, _c);
								if(breakCharacter(ch)) break;
								_c--;
							}
							
							str_before	= string_copy(_input_text, 1, _c);
							str_after	= string_copy(_input_text, cursor + 1, string_length(_input_text) - cursor);
							cursor      = _c + 1;
							
						} else {
							str_before	= string_copy(_input_text, 1, cursor - 1);
							str_after	= string_copy(_input_text, cursor + 1, string_length(_input_text) - cursor);
						}
						
						_input_text		= str_before + str_after;
					} else {
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						cursor = minc + 1;
						_input_text		= str_before + str_after;
					}
					
					modified      = true;
					cursor_select = -1;
					moveCursor(-1);
					
				} else if(KEYBOARD_PRESSED == vk_delete || (keyboard_check_pressed(ord("X")) && key_mod_press(KCONTROL) && cursor_select != -1)) {
					if(cursor_select == -1) {
						var str_before	= string_copy(_input_text, 1, cursor);
						var str_after	= string_copy(_input_text, cursor + 2, string_length(_input_text) - cursor - 1);
						
						_input_text		= str_before + str_after;
					} else {
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						cursor = minc;
						_input_text		= str_before + str_after;
					}
					
					modified      = true;
					cursor_select = -1;
					
				} else if(str != "") {
					var ch = str;
					
					if(cursor_select == -1) {
						var str_before	= string_copy(_input_text, 1, cursor);
						var str_after	= string_copy(_input_text, cursor + 1, string_length(_input_text) - cursor);
						
						_input_text		= str_before + ch + str_after;
						moveCursor(string_length(ch));
						
					} else {
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						_input_text		= str_before + ch + str_after;
						cursor = minc + string_length(ch);
					}
					
					if(string_pos(" ", ch)) ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
					modified      = true;
					cursor_select = -1;
				}
			}
			
			KEYBOARD_RESET
		#endregion
		
		if(keyboard_check_pressed(vk_left))  onKey(vk_left);
		if(keyboard_check_pressed(vk_right)) onKey(vk_right);
		
		if(input == TEXTBOX_INPUT.number) {
			var _inc = 1;
			if(key_mod_press(KCONTROL)) _inc *= 10;
			if(key_mod_press(ALT))      _inc /= 10;
			
			if(keyboard_check_pressed(vk_up))   { _input_text = string(toNumber(_input_text) + _inc); apply(); }
			if(keyboard_check_pressed(vk_down)) { _input_text = string(toNumber(_input_text) - _inc); apply(); }
		}
		
		if(modified) {
			undoable = !undoing;
			typing   = 100;
			
			if(IS_PATREON) {
				shake_amount = PREFERENCES.textbox_shake;
				repeat(PREFERENCES.textbox_particle) spawn_particle(rx + cursor_pos, ry + cursor_pos_y + random(16), 8);
			}
		}
		
		if(keyboard_check_pressed(vk_home)) {
			if(key_mod_press(SHIFT)) {
				if(cursor_select == -1)
					cursor_select = cursor;
			} else  cursor_select = -1;
			moveCursor(-cursor);
			
		} else if(keyboard_check_pressed(vk_end)) {
			if(key_mod_press(SHIFT)) {
				if(cursor_select == -1)
					cursor_select = cursor;
			} else  cursor_select = -1;
			moveCursor(string_length(_input_text) - cursor);
			
		} else if(keyboard_check_pressed(vk_escape)) {
			reset();
			
		} else if(KEYBOARD_ENTER) {
			deactivate();
			
		} else if(auto_update && (modified || keyboard_check_pressed(vk_anykey))) {
			apply();
		}
		
	}
	
	////- Draw
	
	static display_text = function(_x, _y, _text, _w, _m = -1) {
		var xx = _x + disp_x;
		var sx = xx;
		var cc = sliding == 2? COLORS._main_accent : color;
		
		draw_set_text(font, fa_left, fa_top, cc);
		
		if(input == TEXTBOX_INPUT.number && string_char_at(_text, 1) != "[") {
			var _tx = string_pos(".", _text);
			
			if(_tx != 0) {
				var _wh = string_copy(_text, 1, _tx - 1);
				var _dc = string_copy(_text, _tx + 1, string_length(_text) - _tx);
				
				var _wh_w = string_width(_wh);
				var _dt_w = string_width(".");
				
				var _tx = xx;
				if(sliding == 2) 
					_tx = _w / 2 - _wh_w - padding;
				sx = _tx;
				
				var _inv = _wh == "0" ||_wh == "-0";
				
				draw_set_alpha(.5 + (!_inv) * .5);
				draw_text_add(_tx, _y, _wh); _tx += _wh_w;
				
				draw_set_alpha(.5 + (_inv) * .5);
				draw_text_add(_tx, _y, "."); _tx += _dt_w;
				draw_text_add(_tx, _y, _dc);
				xx = _tx + string_width(_dc); 
				
			} else {
				draw_text_add(sx, _y, _text);
				xx += string_width(_text); 
			}
			
		} else if(format == TEXT_AREA_FORMAT.password && !password_show) {
			var _tx = xx;
			var _ty = _y;
			
			for( var i = 1, n = string_length(_text); i <= n; i++ ) {
				var _ch  = string_char_at(_text, i);
				var _chw = string_width(_ch);
				var _chh = string_height(_ch);
				
				draw_sprite_ui(THEME.circle_16, 0, _tx + _chw / 2, _ty + _chh / 2, .4, .4);
				_tx += _chw;
			}
			
		} else {
			draw_set_color(COLORS._main_text_sub);
			draw_text_add(xx, _y, prefix);
			xx += string_width(prefix);
			
			sx = xx;
			draw_set_color(cc);
			draw_text_add(sx, _y, _text);
			xx += string_width(_text); 
		}
		
		if(suffix != "") {
			draw_set_color(COLORS._main_text_sub);
			draw_text_add(xx, _y, suffix);
		}
		
		draw_set_alpha(1);
		
		_disp_text = _text;
		
		var _mm    = _m;
		var target = -999;
		
		if(!sliding && selecting) {
			for( var i = 1, n = string_length(_text); i <= n; i++ ) {
				var _ch  = string_char_at(_text, i);
				var _chw = string_width(_ch);
						
				if(_mm < sx + _chw / 2) {
					target = i - 1;
					break;
				} 
				
				if(_mm < sx + _chw) {
					target = i;
					break;
				}
				
				if(_mm > sx + _chw)
					target = min(i + 1, n);
				
				sx += _chw;
			}
			
			if(target != -999 && !click_block) {
				if(mouse_lpress(active)) {
					cursor_select = target;
					cursor		  = target;	
					
				} else if(mouse_lclick(active) && cursor != target)
					cursor = target;
			}
		
			if(mouse_lrelease(active))
				click_block	  = false;
		}
	}
	
	static drawParam = function(params) {
		setParam(params);
		return draw(params.x, params.y, params.w, params.h, params.data, params.m, params.halign, params.valign);
	}
	
	static draw = function(_x, _y, _w, _h, _text = "", _m = mouse_ui, halign = fa_left, valign = fa_top) {
		_x = round(_x);
		_y = round(_y);
		_w = round(_w);
		_h = round(_h);

		x = _x;
		y = _y;
		w = _w;
		h = _h;
		
		var lpad = padding;
		var rpad = padding;
		
		hovering = false;
		if(shake_amount != 0) {
			_x += irandom_range(-shake_amount, shake_amount); 
			_y += irandom_range(-shake_amount, shake_amount); 
			if(shake_amount) shake_amount--;
		}
		
		var drawText = selecting || _h >= line_get_height(font);
		var _update  = refresh_text;
		refresh_text = false;
		
		////- Positions
		
		switch(halign) {
			case fa_left:   _x = _x;			break;	
			case fa_center: _x = _x - _w / 2;	break;	
			case fa_right:  _x = _x - _w;		break;	
		}
		
		switch(valign) {
			case fa_top:    _y = _y;			break;	
			case fa_center: _y = _y - _h / 2;	break;	
			case fa_bottom: _y = _y - _h;		break;	
		}
		
		////- Buttons
		
		var _bs = min(h, ui(32));
		var _bx = _x + _w - _bs;
		var _by = _y + _h / 2 - _bs / 2;
		
		var fb1 = (_w - _bs > ui(32) || always_side_button) && front_button;
		var fb2 = (_w - _bs > ui(32) || always_side_button) && front_button2;
		
		var sb1 = (_w - _bs > ui(32) || always_side_button) && side_button;
		var sb2 = (_w - _bs > ui(32) || always_side_button) && side_button2;
		
		var unt = unit != noone && unit.reference != noone;
		var sbw = _bs * (sb1 + sb2 + unt);
		var _drawInc = false;
		
		if(interactable && increment && input == TEXTBOX_INPUT.number)
			_drawInc = PREFERENCES.textbox_incremental && _w - sbw > ui(80) + _bs * 2;
		
		if(hide <= 0) {
			draw_sprite_stretched_ext(THEME.textbox, base_index, x, y, w, h, boxColor, 1);
			if(sbw) draw_sprite_stretched_ext(THEME.textbox, 3, _x + _w - sbw, _y, sbw, _h, CDEF.main_mdwhite, 1);
		}
		
		if(fb1) {
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, _x, _y, _bs, _h, CDEF.main_mdwhite, 1);
			front_button.setFocusHover(iactive, ihover);
			front_button.draw(_x, _by, _bs, _bs, _m, THEME.button_hide_fill);
			
			_x += _bs;
			_w -= _bs;
		}
		
		if(fb2) {
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, _x, _y, _bs, _h, CDEF.main_mdwhite, 1);
			front_button2.setFocusHover(iactive, ihover);
			front_button2.draw(_x, _by, _bs, _bs, _m, THEME.button_hide_fill);
			
			_x += _bs;
			_w -= _bs;
		}
		
		if(sb1) {
			side_button.setFocusHover(active, hover);
			side_button.draw(_bx, _by, _bs, _bs, _m, THEME.button_hide_fill);
			
			_bx -= _bs;
			_w  -= _bs;
		}
		
		if(sb2) {
			side_button2.setFocusHover(active, hover);
			side_button2.draw(_bx, _by, _bs, _bs, _m, THEME.button_hide_fill);
			
			_bx -= _bs;
			_w  -= _bs;
		}
		
		if(unt) {
			unit.triggerButton.setFocusHover(iactive, ihover);
			unit.draw(_bx, _by, _bs, _bs, _m);
			_bx -= _bs;
			_w  -= _bs;
		}
		
		if(input == TEXTBOX_INPUT.number && _drawInc) {
			var bc = [COLORS._main_icon, COLORS._main_icon_light];
			if(buttonInstant(noone, _bx, _by, _bs, _bs, _m, hover, active, "", THEME.add_16, 0, bc, .75, .75) == 2) {
				var dx = slide_range == noone || slide_int? 1 : (slide_range[1] - slide_range[0]) / 10;
				    dx = 1;
				if(key_mod_press(KCONTROL)) dx *= 10;
				if(key_mod_press(ALT))      dx /= 10;
				
				_input_text = string_real(toNumber(_text) + dx);
				apply();
			}
			_bx -= _bs;
			_w  -= _bs;
			
			if(buttonInstant(noone, _bx, _by, _bs, _bs, _m, hover, active, "", THEME.minus_16, 0, bc, .75, .75) == 2) {
				var dx = slide_range == noone || slide_int? 1 : (slide_range[1] - slide_range[0]) / 10;
				    dx = 1;
				if(key_mod_press(KCONTROL)) dx *= 10;
				if(key_mod_press(ALT))      dx /= 10;
				
				_input_text = string_real(toNumber(_text) - dx);
				apply();
			}
			_bx -= _bs;
			_w  -= _bs;
		}
		
		if(labelSpr != noone) {
			var lbx = labelAlign == fa_left? _x : _x + _w;
			var lby = _y + _h / 2;
			
			var lbs = (_h - ui(6)) / sprite_get_height(labelSpr);
			var lbt = labelAlign == fa_left? _h/2 : -_h/2;
			
			lbx += lbt;
			draw_sprite_ext(labelSpr, labelSprIndex, lbx, lby, lbs, lbs, 0, labelColor, labelAlpha);
			lbx += lbt;
			
			_w -= lbt * 2;
			if(labelAlign == fa_left) {
				_x += lbt * 2;
				lpad = 0;
				
			} else 
				rpad = 0;
		}
		
		if(format == TEXT_AREA_FORMAT.password) {
			var hov = hover && point_in_rectangle(_m[0], _m[1], _bx, _by, _bx + _bs, _by + _bs);
			var cc  = hov ? COLORS._main_icon_light : COLORS._main_icon;
			if(password_show) cc = COLORS._main_accent;
			
			draw_sprite_ui(THEME.junc_visible, password_show, _bx+_bs/2, _by+_bs/2, 1, 1, 0, cc, 1);
			
			if(hov && mouse_lpress(active)) {
				password_show = !password_show;
				_update = true;
			}
			
			_w -= _bs;
		}
		
		////- Surface
		
		var _raw_text = _text;
		_text         = string_real(_text);
		_current_text = _text;
		
		var tb_surf_x = _x + lpad;
		var tb_surf_y = _y;
		
		var tx = _x;
		switch(align) {
			case fa_left   : tx = _x + lpad;      break;
			case fa_center : tx = _x + _w / 2;    break;
			case fa_right  : tx = _x + _w - rpad; break;
		}
		
		if(drawText) {
			_update = _update || !surface_valid(text_surface, _w - lpad - rpad, _h);
			if(_update) text_surface = surface_verify(text_surface, _w - lpad - rpad, _h);
		}
		
		////- Draw
		
		var _scis = gpu_get_scissor();
			
		if(slide_range != noone) {
			var _minn    = slide_range[0];
			var _maxx    = slide_range[1];
			var _rang    = abs(_maxx - _minn);
			var _currVal = toNumber(_current_text);
		
			if(sliding != 2) {
				curr_range[0] = (_currVal >= _minn)? _minn : _minn - ceil(abs(_currVal - _minn) / _rang) * _rang; 
				curr_range[1] = (_currVal <= _maxx)? _maxx : _maxx + ceil(abs(_currVal - _maxx) / _rang) * _rang;
			}
		
			var lw = _w * (_currVal - curr_range[0]) / (curr_range[1] - curr_range[0]);
			if(hide <= 0) draw_sprite_stretched_ext(THEME.textbox, 4, _x, _y, lw, _h, boxColor, 1);
		}
	
		if(sliding == 2 && hide < 3) {
			var _ax0 = _x + ui(10);
			var _ax1 = _x + _w - ui(10);
			var _ay  = _y + _h / 2;
		
			draw_sprite_ui_uniform(THEME.arrow, 2, _ax0, _ay, 1, COLORS._main_accent, 1);
			draw_sprite_ui_uniform(THEME.arrow, 0, _ax1, _ay, 1, COLORS._main_accent, 1);
		} 
		
		if(_raw_text == "" && placeHolder != "") {
			var lbx = labelAlign == fa_left? _x : _x + _w;
			var lby = _y + _h / 2;
			
			draw_set_text(font, labelAlign, fa_center, labelColor, .5);
			gpu_set_texfilter(true);
			draw_text_add(lbx, lby, placeHolder);
			gpu_set_texfilter(false);
			draw_set_alpha(1);
			
		} else if(label != "") {
			var lbx = labelAlign == fa_left? _x + ui(4) : _x + _w - ui(4);
			var lby = _y + _h / 2;
			
			draw_set_text(font, labelAlign, fa_center, labelColor, labelAlpha);
			gpu_set_texfilter(true);
			draw_text_add(lbx, lby, label, .8);
			gpu_set_texfilter(false);
			draw_set_alpha(1);
		}
			
		var _dpx = disp_x;	
		disp_x_to = clamp(disp_x_to, disp_x_min, disp_x_max);
		disp_x    = lerp_float(disp_x, disp_x_to, 5);
		if(_dpx != disp_x) _update = true;
		
		////- Slide
		
		var hoverRect = point_in_rectangle(_m[0], _m[1], _x, _y, _x + _w, _y + _h);
		
		if(sliding > 0) { 
			var dx = window_mouse_get_delta_x();
			var dy = window_mouse_get_delta_y();
			
			var mlock = !slidePen && PREFERENCES.slider_lock_mouse && !is_winwin(WINWIN_CURRENT);
					
			if(is_winwin(WINWIN_CURRENT)) {
				var wmx = winwin_mouse_get_x(WINWIN_CURRENT);
				var wmy = winwin_mouse_get_y(WINWIN_CURRENT);
				
				if(slide_mx != undefined) dx = wmx - slide_mx;
				if(slide_my != undefined) dy = wmy - slide_my;
				
				slide_mx = wmx;
				slide_my = wmy;
			}
			
			if(PEN_USE) {
				dx = PEN_X_DELTA;
				dy = PEN_Y_DELTA;
				
			}
			
			slide_delta += dx + dy;
			
			if(sliding == 1 && abs(slide_delta) > 8) {
				deactivate();
				WIDGET_CURRENT = self;
				
				var _defval = toNumber(_current_text);
				slider_def_val = _defval;
				slider_cur_val = _defval;
				slider_cur_del = 0;
				
				slidePen    = PEN_USE;
				slider_dx   = 0;
				slider_dy   = 0;
				slider_mulp = 0;
				
				if(mlock) {
					CURSOR_LOCK_X = mouse_mx;
					CURSOR_LOCK_Y = mouse_my;
				}
				
				sliding = 2;
				if(hide < 3) {
					slider_object      = instance_create_depth(rx + _x, ry + _y, -16000, slider_Slider);
					slider_object.w    = _w;
					slider_object.h    = _h;
					slider_object.text = self;
				}
			}
			
			if(sliding == 2) {
				var xc = _x + _w / 2;
				var yc = _y + _h / 2;
				var dv = slider_cur_val - slider_def_val;
				
				var spac = ui(24);
				var lamo = ceil(_w / spac);
				var scis = gpu_get_scissor();
				
				gpu_set_scissor(_x, _y, _w, _h);
				draw_set_color(COLORS._main_accent);
				for( var i = -lamo; i < lamo; i++ ) {
					var lx = xc + spac * i + (dv % spac);
					var aa = abs(lx - xc) / (_w / 2);
					    aa = 1 - (aa * aa * aa);
					
					draw_set_alpha(lerp(.2, 1, aa));
					draw_line(lx, _y,    lx, _y    + ui(4));
					draw_line(lx, _y+_h, lx, _y+_h - ui(4));
				}
				draw_set_alpha(1);
				gpu_set_scissor(scis);
				
				if(slider_object) {
					slider_object.x = rx + _x;
					slider_object.y = ry + _y;
					slider_object.w = slider_object.w;
					slider_object.h = slider_object.h;
				}
				
				if(mlock) CURSOR_LOCK = true;
				
				if(abs(dy) > abs(dx))
					slider_dy += slidePen? PEN_Y_DELTA : window_mouse_get_delta_y();
				
				var _mulp = slider_mulp;
				var _stpH = slidePen || !PREFERENCES.slider_lock_mouse? 24 : 160;
				
				     if(slider_dy < -_stpH * (1 + abs(slider_mulp) * .5)) { slider_mulp = clamp(slider_mulp + 1, -2, 2); slider_dy = 0; }
				else if(slider_dy >  _stpH * (1 + abs(slider_mulp) * .5)) { slider_mulp = clamp(slider_mulp - 1, -2, 2); slider_dy = 0; }
				
				if(_mulp != slider_mulp) {
					slider_dx      = 0;
					slider_cur_del = 0;
				}
				
				if(mouse_rpress()) { // Cancel
					_input_text = string_real(slider_def_val);
					sliding = 0;
					apply();
					deactivate();
					
					UNDO_HOLDING = false;
					
				} else {
					MOUSE_BLOCK = true;
					var _sc  = power(10, slider_mulp);
					var _sli = slide_speed * _sc * PREFERENCES.textbox_slide_speed;
					var _upd = false;
					
					if(!mlock && is_array(slide_range)) _sli = (slide_range[1] - slide_range[0]) / _w * _sc;
					if(key_mod_press(KCONTROL)) _sli *= 10;
					if(key_mod_press(ALT))      _sli /= 10;
					
					if(abs(dx) > abs(dy)) {
						slider_dx      += dx / w;
						slider_cur_del += dx;
					}
					
					slider_cur_val = slider_def_val + slider_cur_del * _sli;
					if(slide_range != noone) 
						slider_cur_val = clamp(slider_cur_val, curr_range[0], curr_range[1]);
					
					var _val = slider_cur_val;
					if(slide_snap > 0) _val = value_snap(_val, _sc / 100);
					if(slide_int)      _val = round(_val);
					
					_input_text  = string_real(_val);
					if(apply()) UNDO_HOLDING = true;
				}
				
				if(mouse_lrelease()) {
					deactivate();
					if(onRelease != noone) apply(true);
				}
			}
			
			if(mouse_lrelease()) {
				sliding = 0;
				_update = true;
				UNDO_HOLDING = false;
			}
		
		} else {
			if(slider_object && instance_exists(slider_object)) 
				slider_object.anim = 1;
			slider_object = noone;
		}
		
		////- Main Draw
		
		if(hover && hoverRect && tooltip != "")
			setTOOLTIP(tooltip);
				
		if(selecting) { 
			if(hide < 2) {
				if(sprite_index == -1) draw_sprite_stretched_ext(THEME.textbox, 2, x, y, w, h, COLORS._main_accent, 1);
				else                   draw_sprite_stretched(THEME.textbox, sprite_index, x, y, w, h);
			}
			
			var _mx = _m[0];
			var _my = _m[1];
			
			draw_set_text(font, fa_left, fa_top);
			var txt  = _input_text;
			var _display_text = string_real(txt);
			
			var tw   = string_width(txt);
			var th   = string_height(txt == ""? "l" : txt);
			var p_w  = string_width(prefix);
			var cs   = string_copy(txt, 1, cursor);
			var c_w  = string_width(cs);
			var c_y0 = _y + _h / 2 - th / 2;
			var c_y1 = _y + _h / 2 + th / 2;
			
			switch(align) {
				case fa_left   : 
					disp_x_min = -max(0, tw - _w + ui(16 + 8));
					disp_x_max = 0;
					break;
					
				case fa_center : 
					disp_x_min = -max(0, tw - _w + ui(16 + 8)) / 2;
					disp_x_max =  max(0, tw - _w + ui(16 + 8)) / 2;
					tx -= tw / 2;	
					break;
					
				case fa_right  :
					disp_x_min = 0;
					disp_x_max = max(0, tw - _w + ui(16 + 8));
					tx -= tw;		
					break;
					
			}
					
			if(sliding != 2) {
				editText();
			
				if(!typing && undoable && (ds_stack_empty(undo_stack) || ds_stack_top(undo_stack)[0] != _input_text)) {
					ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
					ds_stack_clear(redo_stack);
				}
				
				if(input == TEXTBOX_INPUT.number && _w > ui(64)) { // multiplier
					var  aa  = .5;
					var _inv = key_mod_press(ALT);
					var _lab, _mul = 1, _add = 0;
					
					switch(quickedit) {
						case 0 : 
							_lab = _inv? "/2" : "x2";
							_mul = _inv? .5 : 2;
							break;
						
						case 1 : 
							_lab = _inv? "CW" : "CCW";
							_add = _inv? -90 : 90;
							break;
							
					}
					
					if(hover && point_in_rectangle(_m[0], _m[1], _x + _w - ui(32), _y, _x + _w, _y + _h)) {
						aa = 1;
						
						if(mouse_lpress(active)) {
							_input_text = string_real(toNumber(_input_text) * _mul + _add);
							apply();
							
							if(IS_PATREON) shake_amount = PREFERENCES.textbox_shake;
						}
					}
					
					draw_set_text(font, fa_right, fa_center, COLORS._main_text_sub, aa);
					draw_text_add(_x + _w - ui(6), _y + _h / 2 - ui(1), _lab);
					draw_set_alpha(1);
				}
				
				#region draw
					draw_set_text(font, fa_left, fa_top);
					
					cursor_pos_to = disp_x + tx + c_w + p_w;
					if(cursor_pos_to < _x) 
						disp_x_to += _w - lpad - rpad;
						
					if(cursor_pos_to > _x + _w - lpad - rpad)  
						disp_x_to -= _w - lpad - rpad;
					
					cursor_pos_y = c_y0;
					cursor_pos   = cursor_pos == 0? cursor_pos_to : lerp_float(cursor_pos, cursor_pos_to, 3);
					
					var scis = gpu_get_scissor();
					
					if(cursor_select > -1) { // Draw highlight
						if(highlight_color == -1) highlight_color = COLORS.widget_text_highlight;
						gpu_set_scissor(_x + 1, _y + 1, _w - 2, _h - 2);
						draw_set_color(highlight_color);
						draw_set_alpha(highlight_alpha);
						
						var c_x1 = tx + disp_x + string_width(string_copy(txt, 1, cursor_select)) + p_w;
						var _rx0 = min(cursor_pos, c_x1);
						var _rx1 = max(cursor_pos, c_x1);
						
						draw_roundrect_ext(_rx0, c_y0, _rx1, c_y1, THEME_VALUE.highlight_corner_radius, THEME_VALUE.highlight_corner_radius, 0);
						draw_set_alpha(1);
						gpu_set_scissor(scis);
					}
					
					SURFACE_PREDRAW
					surface_set_shader(text_surface, noone, true, BLEND.add);
					
					var dtx = tx - tb_surf_x;
					var dty = _h / 2 - th / 2;
					display_text(dtx, dty, _display_text, _w - ui(4), _mx - tb_surf_x);
					
					surface_reset_shader();
					gpu_set_scissor(_scis);
					SURFACE_POSTDRAW
					
					BLEND_ALPHA
					draw_surface_ext(text_surface, tb_surf_x, tb_surf_y, 1, 1, 0, postBlend, postAlpha);
					BLEND_NORMAL
					
					gpu_set_scissor(_x + 1, _y + 1, _w - 2, _h - 2);
					draw_set_color(COLORS._main_text_accent);
					draw_set_alpha((typing || current_time % (PREFERENCES.caret_blink * 2000) > PREFERENCES.caret_blink * 1000) * 0.8 + 0.2);
					draw_line_width(cursor_pos, c_y0, cursor_pos, c_y1, ui(1));
					draw_set_alpha(1);
					gpu_set_scissor(scis);
					
					if(typing) typing--;
				#endregion
				
			} else {
				SURFACE_PREDRAW
				surface_set_shader(text_surface, noone, true, BLEND.add);
				
				var dtx = tx - tb_surf_x;
				var dty = _h / 2 - th / 2;
				display_text(dtx, dty, _display_text, _w - ui(4), _mx - tb_surf_x);
				
				surface_reset_shader();
				gpu_set_scissor(_scis);
				SURFACE_POSTDRAW
				
				BLEND_ALPHA
				draw_surface_ext(text_surface, tb_surf_x, tb_surf_y, 1, 1, 0, postBlend, postAlpha);
				BLEND_NORMAL
				
			}
			
			if(!hoverRect && mouse_lpress() && !mouse_lhold) 
				deactivate();
				
			if(mouse_lrelease()) mouse_lhold = false;
			
			if(mouse_rpress(hoverRect, active)) menuCall("textbox_context", context_menu_selecting, 0, 0, fa_left, false);
			
		} else {
			if(hover && hoverRect) {
				hovering = true;
				if(hide < 3) draw_sprite_stretched_ext(THEME.textbox, 1, x, y, w, h, boxColor, .5 + (.5 * interactable));	
				
				if(input == TEXTBOX_INPUT.number && key_mod_press(SHIFT)) {
					var amo = slide_speed;
					if(key_mod_press(KCONTROL)) amo *= 10;
					if(key_mod_press(ALT))      amo /= 10;
					if(MOUSE_WHEEL != 0)    modifyValue(toNumber(_text) + MOUSE_WHEEL);
				}
				
				if(mouse_lpress(active)) {
					activate();
					
					if(slidable) {
						sliding     = 1;
						slide_delta = 0;
						
						slide_mx = undefined;
						slide_my = undefined;
					} 
				}
				
				if(mouse_rpress(active)) menuCall("textbox_context", context_menu, 0, 0, fa_left, false);
			
			} else if(!hide && base_index == 3)
				draw_sprite_stretched_ext(THEME.textbox, 0, x, y, w, h, boxColor, .5 + .5 * interactable);
			
			if(drawText) {
				draw_set_text(font, fa_left, fa_center);
				var _display_text = _raw_text;
				
				if(input == TEXTBOX_INPUT.number) {
					var dig       = floor(_w / ui(8)) - 3;
					_display_text = is_numeric(_display_text)? string_real(_display_text, dig, precision) : string(_display_text);
				}
				
				if(_update || _display_text != _disp_text) {
					var tw = string_width(_display_text);
					var th = string_height(_display_text);
					
					switch(align) {
						case fa_left   :				break;
						case fa_center : tx -= tw / 2;	break;
						case fa_right  : tx -= tw;		break;
					}
					
					SURFACE_PREDRAW
					surface_set_shader(text_surface, noone, true, BLEND.add);
						display_text(tx - tb_surf_x, _h / 2 - th / 2, _display_text, _w - ui(4));
					surface_reset_shader();
					gpu_set_scissor(_scis);
					SURFACE_POSTDRAW
				}
				
				if(interactable) {
					BLEND_ALPHA
					draw_surface_ext(text_surface, tb_surf_x, tb_surf_y, 1, 1, 0, postBlend, postAlpha);
					BLEND_NORMAL
				} else 
					draw_surface_ext(text_surface, tb_surf_x, tb_surf_y, 1, 1, 0, postBlend, postAlpha * .5);
			}
		}
		
		if(clearable && _current_text != "") {
			var bs = min(_h - ui(6), ui(24));
			var bx = _x + _w - ui(4) - bs / 2;
			var by = _y + _h / 2;
			
			var hv = hoverRect && point_in_circle(_m[0], _m[1], bx, by, bs/2);
			var aa = .5 + hv * .5;
			draw_sprite_ui_uniform(THEME.cross_16, 0, bx, by, 1, COLORS._main_icon, aa);
			
			if(hv && mouse_lpress(active)) {
				_input_text = "";
				if(onClear != undefined) onClear();
				apply();
			}
		}
		
		////- Dragging
		
		if(DRAGGING && (DRAGGING.type == "Text" || DRAGGING.type == "Number") && hover && hoverRect) {
			draw_sprite_stretched_ext(THEME.ui_panel, 1, _x, _y, _w, _h, COLORS._main_value_positive, 1);
			if(mouse_lrelease()) {
				if(onModifyParam == noone) onModify(DRAGGING.data);
				else onModify(DRAGGING.data, onModifyParam);
			}
		}
		
		var _rmx = FILE_DROPPING_X;
		var _rmy = FILE_DROPPING_Y;
		var _hov = point_in_rectangle(_rmx, _rmy, rx + _x, ry + _y, rx + _x + _w, ry + _y + _h);
		
		if(_hov) {
			if(FILE_IS_DROPPING)
				draw_sprite_stretched_ext(THEME.ui_panel, 1, _x, _y, _w, _h, COLORS._main_value_positive, 1);
			
			if(FILE_DROPPED && !array_empty(FILE_DROPPING)) {
				var _file = FILE_DROPPING[0];
				onModify(_file)
			}
		}
		
		selecting = self == WIDGET_CURRENT;
		resetFocus();
		sprite_index = -1;
		return _h;
	}
	
	////- Actions
	
	static free = function() {
		surface_free_safe(text_surface);
	}
}

	////- Slider

function slider(_min = 0, _max = 1, _step = .01, _onModify = noone, _onRelease = noone) {
	return textBox_Number( _onModify ).setSlideRange(_min, _max).setSlideStep(_step).setOnRelease(_onRelease);
}