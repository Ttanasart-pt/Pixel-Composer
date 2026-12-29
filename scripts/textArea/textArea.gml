enum TEXT_AREA_FORMAT {
	_default,
	codeLUA,
	codeHLSL,
	codeGLSL,
	delimiter,
	path_template,
	node_title,
	
	password,
}

function textArea_Text(_onModify)   { return new textArea(TEXTBOX_INPUT.text,   _onModify); }
function textArea_Number(_onModify) { return new textArea(TEXTBOX_INPUT.number, _onModify); }

function textArea(_input, _onModify) : textInput(_input, _onModify) constructor {
	#region display
		hide     = false;
		color    = COLORS._main_text;
		always_break_line  = true;
		display_h = 0;
		
		pw = w;
		ph = h;
			
		padding_v        = ui(7);
		code_line_width  = 48;
		
		border_heightlight_color = COLORS._main_accent;
	#endregion
	
	#region text
		format           = TEXT_AREA_FORMAT._default;
		
		_input_text_line       = [];
		_input_text_line_index = [];
		
		_current_text    = "";
		_input_text      = "";
		_prev_text       = "";
		_last_value      = "";
		_prev_width      = 0;
		_stretch_width   = false;
		
		min_lines        = 0;
		max_lines        = infinity;
		max_height       = 1000;
		
		line_wrap        = true;
		line_width       = 1000;
		wrap_width       = line_width;
		
		fix_height       = -1;
		
		mouse_lhold  = false;
		refresh_text = false;
	#endregion
	
	#region cursor
		cursor           = 0;
		cursor_tx        = 0;
		cursor_pos_x     = 0;
		cursor_pos_x_to  = 0;
		cursor_pos_y     = 0;
		cursor_pos_y_to  = 0;
		cursor_line      = 0;
		
		cursor_select    = -1;
		click_block      = 0;
		
		cursor_drag_text = false;
		cursor_drag_init = [0,0];
	#endregion
	
	#region format
		shift_new_line   = true;
		show_line_number = true;
		
		syntax_highlight = true;
	#endregion
	
	#region undo
		undoable   = true;
		undo_stack = ds_stack_create();
		redo_stack = ds_stack_create();
	#endregion
	
	#region surface
		text_surface     = noone;
		text_y           = 0;
		text_y_to        = 0;
		text_y_max       = 0;
		text_scrolling   = false;
		text_scroll_sy   = 0;
		text_scroll_my   = 0;
		text_scroll_vert = 0;
	#endregion
	
	#region resize
		resizable   = true;
		resizing    = false;
		resize_sy   = 0;
		resize_my   = 0;
		
		collapsible  = false;
		collapsed    = false;
	#endregion
	
	_cl = -1;
	
	#region context menu
		context_menu = [
			menuItem(__txt("Copy"),  function() /*=>*/ { clipboard_set_text(_current_text); }, THEME.copy),
			menuItem(__txt("Paste"), function() /*=>*/ { var _text = clipboard_get_text(); if(onModify) onModify(_text); }, THEME.paste),
			-1, 
			menuItem(__txt("Line Wrap"), function() /*=>*/ { line_wrap = !line_wrap; }).setToggle(function() /*=>*/ {return line_wrap}),
			menuItem(__txt("Text Area settings..."), function() /*=>*/ {return prefOpenKey("Text Area")}),
		];
		
		context_menu_selecting = [
			menuItem(__txt("Copy"),  function() /*=>*/ { 
				var minc = min(cursor, cursor_select);
				var maxc = max(cursor, cursor_select);
				clipboard_set_text(string_copy(_input_text, minc + 1, maxc - minc));
			}, THEME.copy),
			menuItem(__txt("Paste"), function() /*=>*/ { var _text = clipboard_get_text(); if(onModify) onModify(_text); }, THEME.paste),
			-1, 
			menuItem(__txt("Line Wrap"), function() /*=>*/ { line_wrap = !line_wrap; }).setToggle(function() /*=>*/ {return line_wrap}),
			menuItem(__txt("Text Area settings..."), function() /*=>*/ {return prefOpenKey("Text Area")}),
		];
	#endregion
	
	////- Get Set
	
	static setVAlign      = function(_v) /*=>*/ { padding_v   = _v;    return self; }
	static setFixHeight   = function(_h) /*=>*/ { fix_height  = _h;    return self; }
	static setResizable   = function(_h) /*=>*/ { resizable   = _h;    return self; }
	static setCollapsible = function(_h) /*=>*/ { collapsible = _h;    return self; }
	static setEmpty       = function(  ) /*=>*/ { no_empty    = false; return self; }
	
	static isCodeFormat = function() { 
		return format == TEXT_AREA_FORMAT.codeLUA  || 
		       format == TEXT_AREA_FORMAT.codeHLSL ||
		       format == TEXT_AREA_FORMAT.codeGLSL
	}
	
	////- Edit
	
	static breakCharacter = function(ch) {
		if(isCodeFormat()) 
			return ch == "\n" || array_exists(global.CODE_BREAK_TOKEN, ch);	
		return ch == " " || ch == "\n";	
	}
	
	static onModified = function() {
		autocomplete_delay = 0;
		o_dialog_textbox_autocomplete.deactivate(self);
		o_dialog_textbox_function_guide.deactivate(self);
		
		if(autocomplete_server == noone) return;
		if(!use_autocomplete) return;
		
		var crop = string_copy(_input_text, 1, cursor);
		var slp  = string_splice(crop, [" ", "(", "[", "{", ",", "\n"]);
		var pmt  = array_safe_get(slp, -1,, ARRAY_OVERFLOW.loop);
		var _vars = [];
		
		if(parser_server != noone) {
			localParams = parser_server(crop, autocomplete_object);
			_vars = array_append(localParams, globalParams);
		}
		
		var data = autocomplete_server(pmt, _vars, autocomplete_context);
		
		o_dialog_textbox_autocomplete.data   = data;
		if(array_length(data) || autocomplete_subt != "") {
			o_dialog_textbox_autocomplete.data   = data;
			o_dialog_textbox_autocomplete.prompt = pmt;
			autocomplete_modi = true;
		}
		
		if(function_guide_server == noone) return;
					
		var _c  = cursor;
		var _v  = false;
		var _fn = "";
		var _el = 0;
		var amo = 0;
		
		while(_c > 1) {
			var cch0 = string_char_at(_input_text, _c - 1);
			var cch1 = string_char_at(_input_text, _c);
						
			if(_el == 0 && cch1 == ",") amo++;
						
			if(_el == 0 && cch1 == "(" && string_variable_valid(cch0))
				_v = true;
			else if(cch1 == ")") _el++;
			else if(cch1 == "(") _el--;
						
			if(_v) {
				if(!string_variable_valid(cch0)) 
					break;
				_fn = cch0 + _fn;
			}
						
			_c--;
		}
		var guide = function_guide_server(_fn);
		
		if(guide != "") {
			o_dialog_textbox_function_guide.activate(self);
			o_dialog_textbox_function_guide.prompt   = guide;
			o_dialog_textbox_function_guide.index    = amo;
		}
	}
	
	static keyboardEnter = function() {
		if(!KEYBOARD_ENTER) return 0;
		
		var aut = o_dialog_textbox_autocomplete;
		if(use_autocomplete && aut.active && aut.textbox == self && array_length(aut.data)) 
			return 0;
		
		return 1 + ((shift_new_line && key_mod_press(SHIFT)) || (!shift_new_line && !key_mod_press(SHIFT)));
	}
	
	static onKey = function(key) {
		var aut     = o_dialog_textbox_autocomplete;
		var autoAct = aut.active && aut.textbox == self && array_length(aut.data);
		draw_set_font(font);
		
		switch(key) {
			case vk_left: 
				if(key_mod_press(SHIFT)) {
					if(cursor_select == -1)
						cursor_select = cursor;
				} else 
					cursor_select	= -1;
				
				moveCursor(-1);
				if(key_mod_press(KCONTROL)) {
					while(cursor > 0) {
						var ch = string_char_at(_input_text, cursor);
						if(breakCharacter(ch)) break;
						cursor--;
					}
				} 
				return;
			
			case vk_right:
				if(key_mod_press(SHIFT)) {
					if(cursor_select == -1)
						cursor_select = cursor;
				} else 
					cursor_select	= -1;
						
				moveCursor(1);
				if(key_mod_press(KCONTROL)) {
					while(cursor < string_length(_input_text)) {
						var ch = string_char_at(_input_text, cursor);
						if(breakCharacter(ch)) break;
						cursor++;
					}
				} 
				return;
				
			case vk_up : 
				if(autoAct) return;
				if(text_scroll_vert == undefined || (KEYBOARD_LASTKEY != vk_up && KEYBOARD_LASTKEY != vk_down))
					text_scroll_vert = cursor_pos_x_to - cursor_tx;
					
				var _target;
				var _targetX = text_scroll_vert;
				
				if(cursor_line == 0) 
					_target = 0;
				else {
					var _l   = cursor_line - 1;
					var _str = array_safe_get_fast(_input_text_line, _l, "");
					var _run = 0;
					var _r0  = _run;
					var _r1  = _run;
					var _chr;
					
					var _char = 0;
					for( var i = 0; i < _l; i++ )
						_char += string_length(array_safe_get_fast(_input_text_line, i, ""));
						
					for( var i = 1; i < string_length(_str); i++ ) {
						_chr  = string_char_at(_str, i);
						_run += string_width(_chr);
						
						if(_run < _targetX) {
							_char++;
							_r0 = _run;
						} else {
							_r1 = _run;
							break;
						}
					}
					
					if(abs(_r1 - _targetX) < abs(_r0 - _targetX))
						_char++;
					
					_target = _char;
				}
					
				if(key_mod_press(SHIFT)) {
					if(cursor_select == -1)
						cursor_select = cursor;
				} else 
					cursor_select	= -1;
				
				typing = 100;
				cursor = _target;
				onModified();
				return;
				
			case vk_down : 
				if(autoAct) return;
				if(text_scroll_vert == undefined || (KEYBOARD_LASTKEY != vk_up && KEYBOARD_LASTKEY != vk_down))
					text_scroll_vert = cursor_pos_x_to - cursor_tx;
				
				var _target;
				var _targetX = text_scroll_vert;
				
				if(cursor_line == array_length(_input_text_line) - 1) // at last line, go to line end
					_target = string_length(_input_text);
				else {
					var _l   = cursor_line + 1;
					var _str = array_safe_get_fast(_input_text_line, _l, "");
					var _run = 0;
					var _r0  = _run;
					var _r1  = _run;
					var _chr;
					
					var _char = 0; // character index upto the targeted line
					for( var i = 0; i < _l; i++ )
						_char += string_length(array_safe_get_fast(_input_text_line, i, "")); 
						
					for( var i = 1, n = string_length(_str); i < n; i++ ) {
						_chr  = string_char_at(_str, i);
						_run += string_width(_chr);
						
						if(_run < _targetX) {
							_char++;
							_r0 = _run;
						} else {
							_r1 = _run;
							break;
						}
					}
					
					if(abs(_r1 - _targetX) < abs(_r0 - _targetX))
						_char++;
						
					_target = _char;
					
				}
					
				if(key_mod_press(SHIFT)) {
					if(cursor_select == -1)
						cursor_select = cursor;
				} else 
					cursor_select	= -1;
					
				typing = 100;
				cursor = _target;
				onModified();
				return;
		}
		
	}
	
	static moveCursor = function(delta) {
		var ll = string_length(_input_text);
		cursor = clamp(cursor + delta, 0, ll);
		typing = 100;
		text_scroll_vert = undefined;
		
		onModified();
	}
	
	static setCursor = function(target) {
		cursor = target;
		typing = 100;
		text_scroll_vert = undefined;
	}
	
	static cutLine = function() {
		_input_text_line       = [];
		_input_text_line_index = [];
		draw_set_font(font);
		
		var _txtLines = string_split(_input_text, "\n");
		var _code = isCodeFormat();
		var words;
		
		for( var i = 0, n = array_length(_txtLines); i < n; i++ ) {
			var _txt = _txtLines[i] + (i < n? "\n" : "");
			
			switch(format) {
				case TEXT_AREA_FORMAT.codeLUA  : words = lua_token_splice(_txt);  break;
				case TEXT_AREA_FORMAT.codeHLSL : words = hlsl_token_splice(_txt); break;
				case TEXT_AREA_FORMAT.codeGLSL : words = glsl_token_splice(_txt); break;
				default : words = string_splice(_txt, " ");
			}
			
			var currW = 0;
			var currL = "";
			var cut   = true;
			var len   = array_length(words);
			var _iIndex = i + 1;
			
			if(!line_wrap) {
				array_push(_input_text_line, _txt);
				array_push(_input_text_line_index, _iIndex); 
				continue;
			}
			
			for( var j = 0; j < len; j++ ) {
				var word = words[j];
				if(!_code && j < len - 1) word = word + " ";
				
				if(string_width(word) > wrap_width) { // the entire word is longer than a line
					for( var k = 1; k <= string_length(word); k++ ) {
						var ch = string_char_at(word, k);
						
						if(currW + string_width(ch) > wrap_width) {
							array_push(_input_text_line, currL);
							array_push(_input_text_line_index, _iIndex); _iIndex = "";
								
							currW = 0;
							currL = "";
						}
						
						currL += ch;
						currW += string_width(ch);
					}
					continue;
				} 
				
				if(currW + string_width(word) > wrap_width) {
					array_push(_input_text_line, currL);
					array_push(_input_text_line_index, _iIndex); _iIndex = "";
								
					currW = 0;
					currL = "";
				}
			
				cut = true;
				currW += string_width(word);
				currL += word;
			}
			
			if(cut) {
				array_push(_input_text_line, currL);
				array_push(_input_text_line_index, _iIndex); 
				_iIndex = "";
			}
		}
	}
	
	static editKey = function() {
		if(keyboard_check_pressed(vk_left))  onKey(vk_left);
		if(keyboard_check_pressed(vk_right)) onKey(vk_right);
		if(keyboard_check_pressed(vk_up))    onKey(vk_up);
		if(keyboard_check_pressed(vk_down))  onKey(vk_down);
		
		if(keyboard_check_pressed(vk_home)) {
			if(key_mod_press(SHIFT)) {
				if(cursor_select == -1)
					cursor_select = cursor;
			} else 
				cursor_select	= -1;
			
			if(cursor_line == 0 || key_mod_press(CTRL)) 
				moveCursor(-cursor);
			else {
				var _str = array_safe_get_fast(_input_text_line, cursor_line, "");
				while(string_char_at(_input_text, cursor) != "\n") {
					if(cursor <= 0) break;
					moveCursor(-1);
				}
			}
			
			typing = 100;
			autocomplete_delay = 0;
			o_dialog_textbox_autocomplete.deactivate(self);
			o_dialog_textbox_function_guide.deactivate(self);
			
		} else if(keyboard_check_pressed(vk_end)) {
			if(key_mod_press(SHIFT)) {
				if(cursor_select == -1)
					cursor_select = cursor;
			} else 
				cursor_select	= -1;
			
			if(key_mod_press(CTRL)) {
				moveCursor(string_length(_input_text) - cursor);
				
			} else {
				var _str = array_safe_get_fast(_input_text_line, cursor_line, "");
				while(string_char_at(_input_text, cursor + 1) != "\n" && cursor < string_length(_input_text))
					moveCursor(1);
			}
			
			typing = 100;
			autocomplete_delay = 0;
			o_dialog_textbox_autocomplete.deactivate(self);
			o_dialog_textbox_function_guide.deactivate(self);
			
		} else if(keyboard_check_pressed(vk_escape) && o_dialog_textbox_autocomplete.textbox != self) {
			_input_text = _last_value;
			cutLine();
			deactivate();
			
		} else if(keyboardEnter() == 1) {
			deactivate();
		}
	}
	
	static editText = function() {
		if(KEYBOARD_BLOCK) return;
		
		var _input_text_pre = _input_text;
		var modified = false;
		var undoing  = false;
		
		#region text editor
			var str = KEYBOARD_PRESSED_STRING;
			if(is_winwin(WINWIN_CURRENT)) {
				str = winwin_keyboard_get_string(WINWIN_CURRENT);
				winwin_keyboard_set_string(WINWIN_CURRENT, "");
			}
			
			if(key_mod_press(KCONTROL) && keyboard_check_pressed(ord("A"))) {
				typing = 100;
				setCursor(string_length(_input_text));
				cursor_select = 0;
				
			} else if(key_mod_press(KCONTROL) && !key_mod_press(SHIFT) && keyboard_check_pressed(ord("Z"))) {			// UNDO
				while(!ds_stack_empty(undo_stack) && _input_text == ds_stack_top(undo_stack)[0])
					ds_stack_pop(undo_stack);
				
				if(!ds_stack_empty(undo_stack)) {
					ds_stack_push(redo_stack, [_input_text, cursor, cursor_select]);
					var _pop = ds_stack_pop(undo_stack);
					typing        = 100;
					_input_text   = _pop[0];
					cursor        = _pop[1];
					cursor_select = _pop[2];
					cutLine();
					
					undoing  = true;
					modified = true;
				}
			} else if(key_mod_press(KCONTROL) && key_mod_press(SHIFT) && keyboard_check_pressed(ord("Z"))) {			// REDO
				if(!ds_stack_empty(redo_stack)) {
					ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
					var _pop = ds_stack_pop(redo_stack);
					typing        = 100;
					_input_text   = _pop[0];
					cursor        = _pop[1];
					cursor_select = _pop[2];
					cutLine();
					
					undoing  = true;
					modified = true;
				}
			} else if(key_mod_press(KCONTROL) && (keyboard_check_pressed(ord("C")) || keyboard_check_pressed(ord("X")))) {
				if(cursor_select != -1) {
					var minc = min(cursor, cursor_select);
					var maxc = max(cursor, cursor_select);
					clipboard_set_text(string_copy(_input_text, minc + 1, maxc - minc));
				}
			} else {
				if(key_mod_press(KCONTROL) && keyboard_check_pressed(ord("V"))) {
					var _ctxt = clipboard_get_text();
					    _ctxt = string_replace_all(_ctxt, "\t", "    ");
					str = _ctxt;
				}
				
				if(keyboard_check_pressed(vk_escape)) {
				} else if(keyboard_check_pressed(vk_tab)) {
				} else if(keyboardEnter() == 2) {
					var ch = "\n";
					
					if(cursor_select == -1) {
						var str_before	= string_copy(_input_text, 1, cursor);
						var str_after	= string_copy(_input_text, cursor + 1, string_length(_input_text) - cursor);
						
						_input_text		= str_before + ch + str_after;
						cutLine();
						moveCursor(string_length(ch));
						
					} else {
						var minc = min(cursor, cursor_select);
						var maxc = max(cursor, cursor_select);
						
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						_input_text		= str_before + ch + str_after;
						cutLine();
						setCursor(minc + string_length(ch));
					}
					modified   = true;
					ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
					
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
							setCursor(_c + 1);
							
						} else {
							str_before	= string_copy(_input_text, 1, cursor - 1);
							str_after	= string_copy(_input_text, cursor + 1, string_length(_input_text) - cursor);
						}
						
						_input_text = str_before + str_after;
						cutLine();
					} else {
						var minc = min(cursor, cursor_select);
						var maxc = max(cursor, cursor_select);
						
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						setCursor(minc + 1);
						_input_text	= str_before + str_after;
						cutLine();
					}
					
					cursor_select = -1;
					moveCursor(-1);
					modified = true;
					
				} else if(KEYBOARD_PRESSED == vk_delete || (keyboard_check_pressed(ord("X")) && key_mod_press(KCONTROL) && cursor_select != -1)) {
					if(cursor_select == -1) {
						var str_before	= string_copy(_input_text, 1, cursor);
						var str_after	= string_copy(_input_text, cursor + 2, string_length(_input_text) - cursor - 1);
						
						_input_text		= str_before + str_after;
						cutLine();
						
					} else {
						var minc = min(cursor, cursor_select);
						var maxc = max(cursor, cursor_select);
						
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						setCursor(minc);
						_input_text	= str_before + str_after;
						cutLine();
					}
					
					cursor_select = -1;
					modified = true;
					
				} else if(str != "" && str != "\b" && str != "\r") {
					var ch = str;
					
					if(cursor_select == -1) {
						var str_before	= string_copy(_input_text, 1, cursor);
						var str_after	= string_copy(_input_text, cursor + 1, string_length(_input_text) - cursor);
						
						_input_text		= str_before + ch + str_after;
						
						cutLine();
						moveCursor(string_length(ch));
						
					} else {
						var minc = min(cursor, cursor_select);
						var maxc = max(cursor, cursor_select);
						
						var str_before	= string_copy(_input_text, 1, minc);
						var str_after	= string_copy(_input_text, maxc + 1, string_length(_input_text) - maxc);
						
						_input_text		= str_before + ch + str_after;
						cutLine();
						setCursor(minc + string_length(ch));
					}
					
					if(string_pos(" ", ch)) ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
					cursor_select = -1;
					modified      = true;
				}
			}
			
			KEYBOARD_RESET
		#endregion
		
		if(modified) {
			undoable = !undoing;
			typing   = 100;
			
			onModified();
			
			if(IS_PATREON) {
				shake_amount = PREFERENCES.textbox_shake;
				repeat(PREFERENCES.textbox_particle) spawn_particle(rx + cursor_pos_x, ry + cursor_pos_y + random(16), 8);
			}
		}
		
		if(auto_update && (keyboard_check_pressed(vk_anykey) || modified))
			apply();
			
		editKey();
	}
	
	////- Draw
	
	static string_is_word_break = function(ch) /*=>*/ {
		switch(ch) {
			case "_": 
				return false;
		}
		
		return string_lettersdigits(ch) == "";
	}
	
	static display_text = function(_x, _y, _text, _mx = -1, _my = -1, _hover = false) {
		_text = string_real(_text);
		
		draw_set_text(font, fa_left, fa_top, color);
		draw_set_alpha(0.5 + 0.5 * interactable);
		_y += ui(1);
		
		var ch_x = _x;
		var ch_y = _y;
		var _str;
		
		text_y_max = 0;
		
		if(_input_text != _text) {
			_input_text = _text;
			cutLine();
		}
		
		__code_draw_comment = false;
		
		for( var i = 0, n = array_length(_input_text_line); i < n; i++ ) {
			_str = _input_text_line[i];
			
			if(_input_text_line_index[i] != "") {
				draw_set_color(color);
				__code_draw_comment = false;
			}
			
			switch(format) {
				case TEXT_AREA_FORMAT._default : 
					draw_text_add(ch_x, ch_y, _str);
					break;
					
				case TEXT_AREA_FORMAT.delimiter :
					draw_text_delimiter(ch_x, ch_y, _str);
					break;
					
				case TEXT_AREA_FORMAT.path_template : 
					draw_text_path(ch_x, ch_y, _str);
					break;
					
				case TEXT_AREA_FORMAT.codeLUA :
					if(syntax_highlight) draw_code_lua(ch_x, ch_y, _str);
					else                 draw_text_add(ch_x, ch_y, _str);
					break;
					
				case TEXT_AREA_FORMAT.codeHLSL :
					if(syntax_highlight) draw_code_hlsl(ch_x, ch_y, _str);
					else                 draw_text_add(ch_x, ch_y, _str);
					break;
					
				case TEXT_AREA_FORMAT.codeGLSL :
					if(syntax_highlight) draw_code_glsl(ch_x, ch_y, _str);
					else                 draw_text_add(ch_x, ch_y, _str);
					break;
			}
			
			ch_y       += line_get_height();
			text_y_max += line_get_height();
		}
		
		draw_set_alpha(1);
		
		var target     = undefined;
		var targetLine = undefined;
		
		var char_run = 0, _l, _ch_w, _ch_h, _str, _chr;
		var sx     = _x;
		var ch_x   = sx;
		var ch_cxo = sx;
		var ch_cxn = sx;
		var ch_y   = _y;
		var _found_char = false;
				
		for( var i = 0, n = array_length(_input_text_line); i < n; i++ ) {
			_str = string_trim_end(_input_text_line[i]);
			_l   = string_length(_str);
			_ch_h  = line_get_height();
			ch_cxo = sx;
			ch_x   = sx;
			
			if((i == 0 || ch_y <= _my) && (i == n - 1 || _my < ch_y + _ch_h)) {
				for( var j = 0; j < _l; j++ ) {
					_chr = string_char_at(_str, j + 1);
					_ch_w = string_width(_chr);
					ch_cxn = ch_x + _ch_w / 2;
					
					if(_mx <= ch_cxn) {
						target      = char_run + j;
						targetLine  = i;
						_found_char = true;
						break;
					}
					
					ch_x  += _ch_w;
					ch_cxo = ch_cxn;
				}
				
				if(!_found_char) {
					target     = char_run + _l;
					targetLine = i;
				}
				
				_found_char = true;
				break;
			}
			
			char_run += string_length(_input_text_line[i]);	
			ch_y += _ch_h;
		}
		
		if(ch_y <= _my && !_found_char) target = char_run - 1;
		
		if(_hover && mouse_rpress(active))
			menuCall("textbox_context", context_menu_selecting);
		
		if(target != undefined && !click_block) {
			var _hovAuto = HOVER == o_dialog_textbox_autocomplete.id;
			
			if(DOUBLE_CLICK) {
				var wordStart = target;
				var wordEnd   = target;
				
				while(wordStart > 0) {
					var _ch = string_char_at(_input_text, wordStart);
					if(string_is_word_break(_ch)) break;
					wordStart--;
				}
				
				while(wordEnd < string_length(_input_text)) {
					var _ch = string_char_at(_input_text, wordEnd+1);
					if(string_is_word_break(_ch)) break;
					wordEnd++;
				}
				
				cursor_drag_text = true;
				cursor_drag_init = [wordStart, wordEnd];
				cursor_select    = wordStart;
				cursor           = wordEnd;
				typing = 100;
				
			} else if(mouse_lpress(active) && !_hovAuto) {
				cursor_select = target;
				setCursor(target);
				
				o_dialog_textbox_autocomplete.deactivate(self);
				
			} else if(mouse_lclick(active)) {
				if(cursor_drag_text) {
					cursor_select    = cursor_drag_init[0];
					cursor           = cursor_drag_init[1];
				
					if(target < cursor_drag_init[0]) {
						var wordStart = target;
						while(wordStart > 0) {
							var _ch = string_char_at(_input_text, wordStart);
							if(string_is_word_break(_ch)) break;
							wordStart--;
						}
						
						cursor_select = wordStart;
						typing = 100;
						
					} else if(target > cursor_drag_init[1]) {
						var wordEnd   = target;
						while(wordEnd < string_length(_input_text)) {
							var _ch = string_char_at(_input_text, wordEnd+1);
							if(string_is_word_break(_ch)) break;
							wordEnd++;
						}
						
						setCursor(wordEnd);
					}
					
				} else {
					setCursor(target);
				}
				
			}
		}
		
		if(mouse_lrelease()) {
			cursor_drag_text = false;
			click_block      = false;
			
			if(cursor_select == cursor)
				cursor_select = -1;
		}
		
	}
	
	static fetchHeight = function(params) { 
		if(fix_height) return fix_height;
		
		var lh = line_get_height();
		var pd = padding_v * 2;
		
		var _h = params.h;
		var _l = clamp(array_length(_input_text_line), min_lines, max_lines);
		
		_h = max(_h, pd + lh * _l);
		_h = min(_h, max_height);
		
		return _h; 
	}
	
	static drawCode = function(_x, _y, c_h, hh, _m) {
		if(!show_line_number) return;
		
		var lw = ui(code_line_width);
		
		draw_sprite_stretched_ext(THEME.textbox_code, 0, _x, _y, lw, hh, boxColor, 1);
		
		var _deco = struct_try_get(display_data, "line_decorations", {});
		
		var lx = _x + lw - ui(8);
		for( var i = 0, n = array_length(_input_text_line_index); i < n; i++ ) {
			var ly  = _y + text_y + padding_v + i * c_h;
			var lin = _input_text_line_index[i];
			
			if(has(_deco, lin)) {
				var _dec = _deco[$ lin];
				
				var _type = _dec.type;
				var _text = _dec.text;
				
				var _lpos = ly;
				var _cc   = COLORS._main_accent;
				
				switch(_type) {
					case "warning" : _cc = COLORS._main_value_negative; break;
				}
				
				var _hov = hover && point_in_rectangle(_m[0], _m[1], _x, _lpos, _x + lw, _lpos + c_h);
				draw_set_color_alpha(_cc, .1);
				draw_rectangle(_x, _lpos, _x + lw, _lpos + c_h, false);
				draw_set_alpha(1);
				draw_rectangle(_x + lw-ui(2), _lpos, _x + lw, _lpos + c_h, false);
				
				if(_hov) setTOOLTIP(_text);
			}
			
			draw_set_text(f_code, fa_right, fa_top, COLORS._main_text_sub);
			draw_text_add(lx, ly, lin);
		}
		
	}
	
	static drawParam   = function(params) {
		setParam(params);
		if(isCodeFormat()) font = f_code;
		
		return draw(params.x, params.y, params.w, params.h, params.data, params.m);
	}
	
	static draw = function(_x, _y, _w, _h, _text, _m) {
		var rh = ui(20);
		_h = fix_height? fix_height : _h;
		
		////- Dimension
		
		x = _x; 
		y = _y;
		w = _w; 
		h = _h;
		hovering = false;
		
		if(collapsible && collapsed) {
			h = rh;
			
			var _exh = h;
			var _hov = ihover && point_in_rectangle(_m[0], _m[1], _x, _y, _x + _w, _y + _exh);
			draw_sprite_stretched_ext(THEME.button_def, _hov? 1 : 0, _x, _y, _w, _exh, boxColor, 1);
			
			draw_sprite_ui_uniform(THEME.arrow, !collapsed, _x + ui(12), _y + _exh / 2, .75, COLORS._main_icon);
			draw_set_text(f_p4, fa_left, fa_center, COLORS._main_text_sub);
			draw_text_add(_x + ui(24), _y + _exh / 2, __txt($"Text [{string_length(_text)}]"))
			
			if(_hov && mouse_lpress(iactive)) collapsed = !collapsed;
			
			return h;
		}
		
		var _update = _current_text != _text;
		if(!interactable && string_length(_text) > 1000)
			_text = string_copy(_text, 1, 1000) + "...";
		
		autocomplete_delay += delta_time / 1000;
		_stretch_width      = _w < 0;
		_text               = string_real(_text);
		_current_text       = _text;
		
		draw_set_font(font);
		if(_stretch_width) _w = string_width(self == WIDGET_CURRENT? _input_text : _text) + ui(16);
		
		var c_h = line_get_height();
		
		w  = _w;
		var bs = min(_h, ui(32));
		var _drawB = is(side_button, buttonClass)  && _w - bs > ui(100);
		var _drawF = is(front_button, buttonClass) && _w - bs > ui(100);
		_w -= bs * (_drawB + _drawF);
		
		_update |= bool(refresh_text);
		if(refresh_text > 0) refresh_text--;
		
		if(pw != w) { _update = true; pw = w; }
		if(ph != h) { _update = true; ph = h; }
	
		var tx = ui(8);
		var hh = _h;
		
		wrap_width = line_wrap? line_width : infinity;
		
		if(isCodeFormat()) 
			tx += ui(code_line_width * show_line_number);
		
		if(line_wrap && !_stretch_width) {
			if(format == TEXT_AREA_FORMAT._default)
				wrap_width = _w - ui(16);
				
			else if(isCodeFormat())
				wrap_width = _w - ui(16 + code_line_width * show_line_number);
			
		} else 
			line_width = infinity;
			
		cursor_tx = tx;
		
		var line_count = clamp(array_length(_input_text_line), min_lines, max_lines);
		var content_h  = fix_height? fix_height : max(_h, padding_v * 2 + c_h * line_count);
		hh = min(content_h, max_height);
		
		var _hw = _w;
		if(fix_height && text_y_max) {
			_hw        -= 16;
			wrap_width -= 16;
		}
		
		if(collapsible) hh += rh;
		
		if(wrap_width != _prev_width) {
			_prev_width = wrap_width;
			cutLine();
		}
		
		draw_sprite_stretched_ext(THEME.textbox, 3, x, y, w, hh, boxColor, 1);
		
		if(_drawB) {
			var bx = _x + w - bs;
			var by = _y + hh / 2 - bs / 2;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, hh, CDEF.main_mdwhite, 1);
			side_button.setFocusHover(active, hover);
			side_button.draw(bx, by, bs, bs, _m, THEME.button_hide_fill);
		}
		
		if(_drawF) {
			var bx = _x;
			var by = _y + hh / 2 - bs / 2;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx, _y, bs, hh, CDEF.main_mdwhite, 1);
			front_button.setFocusHover(active, hover);
			front_button.draw(bx, by, bs, bs, _m, THEME.button_hide_fill);
			
			_x += bs;
		}
		
		////- Draw
		
		if(collapsible) {
			var rss  = ui(32);
			var _exh = rh;
			var ly   = _y + hh - rh;
			
			var _hov = ihover && point_in_rectangle(_m[0], _m[1], _x, ly, _x + _w - resizable * rss, ly + rh);
			draw_sprite_stretched_ext(THEME.button_def, _hov? 1 : 0, _x, ly, _w, _exh, boxColor, 1);
			
			draw_sprite_ui_uniform(THEME.arrow, !collapsed, _x + ui(12), ly + _exh / 2, .75, COLORS._main_icon);
			draw_set_text(f_p4, fa_left, fa_center, COLORS._main_text_sub);
			draw_text_add(_x + ui(24), ly + _exh / 2, __txt($"Collapse"))
			
			if(_hov && mouse_lpress(iactive)) collapsed = !collapsed;
		}
		
		var hoverRect = point_in_rectangle(_m[0], _m[1], _x, _y, _x + _hw, _y + hh);
		var _scis     = gpu_get_scissor();
		var tsw       = _w;
		var tsh       = hh;
		_update      |= !surface_valid(text_surface, tsw, tsh);
		text_surface  = surface_verify(text_surface, tsw, tsh);
		
		////- Resizing
		
		if(resizable) {
			var rss = ui(32);
			var rsx = _x + _hw - ui(4);
			var rsy = _y +  hh - ui(4);
			
			var hov = hover && point_in_rectangle(_m[0], _m[1], rsx - rss, rsy - rss, rsx, rsy);
			
			if(resizing) {
				draw_sprite_ui_uniform(THEME.node_resize, 0, rsx, rsy, .75, COLORS._main_icon_light);
				
				var _adh = resize_sy + (_m[1] - resize_my);
				fix_height = max(round(_adh), ui(32));
				
				if(mouse_lrelease()) {
					resizing = false;
				}
				
			} else {
				if(hov) {
					draw_sprite_ui_uniform(THEME.node_resize, 0, rsx, rsy, .75, COLORS._main_icon);
					
					if(DOUBLE_CLICK) fix_height = -1;
					else if(mouse_lpress(active)) {
						resizing  = true;
						resize_my = _m[1];
						resize_sy = hh;
					}
					
				} else if(hoverRect)
					draw_sprite_ui_uniform(THEME.node_resize, 0, rsx, rsy, .75, COLORS._main_icon, .5);
				
			}
		}
		
		////- Selecting
		
		if(selecting) { 
			WIDGET_TAB_BLOCK = true;
			
			draw_set_text(font, fa_left, fa_top, COLORS._main_text);
			editText();
			
			var _undoTop = ds_stack_top(undo_stack);
			if(!typing && undoable && (is_array(_undoTop) && array_safe_get(_undoTop, 0) != _input_text)) {
				ds_stack_push(undo_stack, [ _input_text, cursor, cursor_select ]);
				ds_stack_clear(redo_stack);
			}
			
			var msx = _m[0] - _x;
			var msy = _m[1] - _y;
			
			SURFACE_PREDRAW
			surface_set_shader(text_surface, noone, true, BLEND.add);
				draw_set_text(font, fa_left, fa_top, COLORS._main_text);
				
				#region draw cursor highlight
					var _l, _str;
				
					var ch_x       = tx;
					var ch_y       = text_y + padding_v;
					var ch_sel_min = -1;
					var ch_sel_max = -1;
					var char_line  = 0;
					var curs_found = false;
				
					var char_run = 0;
				
					if(cursor_select != -1) {
						ch_sel_min = min(cursor_select, cursor);
						ch_sel_max = max(cursor_select, cursor);
					}
				
					for( var i = 0, n = array_length(_input_text_line); i < n; i++ ) {
						_str = _input_text_line[i];
						_l = string_length(_str);
					
						if(cursor_select != -1) {
							draw_set_color(COLORS.widget_text_highlight);
						
							if(char_line <= ch_sel_min && char_line + _l > ch_sel_min) {
								var _hstr1 = string_copy(_str, 1, ch_sel_min - char_line);
								var _hstr2 = string_copy(_str, 1, ch_sel_max - char_line);
							
								if(format == TEXT_AREA_FORMAT.delimiter) {
									_hstr1 = string_replace_all(_hstr1, " ", "<space>");
									_hstr2 = string_replace_all(_hstr2, " ", "<space>");
								}
							
								var x1 = tx + string_width(_hstr1);
								var x2 = tx + string_width(_hstr2);
							
								draw_roundrect_ext(x1, ch_y, x2, ch_y + c_h, THEME_VALUE.highlight_corner_radius, THEME_VALUE.highlight_corner_radius, 0);
								
							} else if(char_line >= ch_sel_min && char_line + _l < ch_sel_max) {
								var _hstr = _str;
							
								if(format == TEXT_AREA_FORMAT.delimiter)
									_hstr = string_replace_all(_hstr, " ", "<space>");
								
								var x2 = tx + string_width(_hstr);
							
								draw_roundrect_ext(tx, ch_y, x2, ch_y + c_h, THEME_VALUE.highlight_corner_radius, THEME_VALUE.highlight_corner_radius, 0);
								
							} else if(char_line > ch_sel_min && char_line <= ch_sel_max && char_line + _l >= ch_sel_max) {
								var _hstr = string_copy(_str, 1, ch_sel_max - char_line);
							
								if(format == TEXT_AREA_FORMAT.delimiter)
									_hstr = string_replace_all(_hstr, " ", "<space>");
								
								var x2 = tx + string_width(_hstr);
							
								draw_roundrect_ext(tx, ch_y, x2, ch_y + c_h, THEME_VALUE.highlight_corner_radius, THEME_VALUE.highlight_corner_radius, 0);
							}
						}
					
						if(!curs_found && char_line <= cursor && cursor < char_line + _l) {
							if(format == TEXT_AREA_FORMAT.delimiter) {
								var str_cur = string_copy(_str, 1, cursor - char_line);
								str_cur = string_replace_all(str_cur, " ", "<space>");
								cursor_pos_x_to = ch_x + string_width(str_cur);
							} else 
								cursor_pos_x_to = ch_x + string_width(string_copy(_str, 1, cursor - char_line));
							cursor_pos_y_to = ch_y;
							cursor_line = i;
							char_run    = char_line;
						
							curs_found = true;
						}
					
						char_line += _l;
						ch_y += line_get_height();
					}
				
					cursor_pos_x = cursor_pos_x == 0? cursor_pos_x_to : lerp_float(cursor_pos_x, cursor_pos_x_to, 1);
					cursor_pos_y = cursor_pos_y == 0? cursor_pos_y_to : lerp_float(cursor_pos_y, cursor_pos_y_to, 1);
				#endregion
				
				display_text(tx, text_y + padding_v, _input_text, msx, msy, hover && hoverRect);
				
				if(cursor_pos_y != 0 && cursor_pos_x != 0) {
					draw_set_color(COLORS._main_text_accent);
					draw_set_alpha((typing || current_time % (PREFERENCES.caret_blink * 2000) > PREFERENCES.caret_blink * 1000) * 0.8 + 0.2);
					draw_line_width(cursor_pos_x, cursor_pos_y, cursor_pos_x, cursor_pos_y + c_h, ui(1));
					draw_set_alpha(1);
				}
				
			surface_reset_shader();
			SURFACE_POSTDRAW
			gpu_set_scissor(_scis);
		
			gpu_set_scissor(_x, _y, tsw, tsh);
			if(isCodeFormat()) drawCode(_x, _y, c_h, hh, _m);
			BLEND_ALPHA
				draw_surface(text_surface, _x, _y);
			BLEND_NORMAL
			gpu_set_scissor(_scis);
		
			if(typing) typing--;
			
			draw_sprite_stretched_ext(THEME.textbox, 2, x, y, w, hh, border_heightlight_color, 1);
			
			if(o_dialog_textbox_autocomplete.textbox == self) {
				o_dialog_textbox_autocomplete.dialog_x = rx + _x + cursor_pos_x + 1;
				o_dialog_textbox_autocomplete.dialog_y = ry + _y + cursor_pos_y + line_get_height() + 1;
			}
			
			if(o_dialog_textbox_function_guide.textbox == self) {
				o_dialog_textbox_function_guide.dialog_x = rx + _x + cursor_pos_x + 1;
				o_dialog_textbox_function_guide.dialog_y = ry + _y + cursor_pos_y - 12;
			}
			
			if(autocomplete_modi && PREFERENCES.widget_autocomplete_delay >= 0 && autocomplete_delay >= PREFERENCES.widget_autocomplete_delay) {
				o_dialog_textbox_autocomplete.activate(self);
				autocomplete_modi = false;
			}
			
			var hoverRect = point_in_rectangle(_m[0], _m[1], _x, _y, _x + _w, _y + hh);
			if(!hoverRect && mouse_lpress() && HOVER != o_dialog_textbox_autocomplete.id && !mouse_lhold)
				deactivate();
			if(mouse_lrelease()) mouse_lhold = false;
				
		} else {
			if(_update) {
				SURFACE_PREDRAW
				surface_set_shader(text_surface, noone, true, BLEND.add);
					display_text(tx, text_y + padding_v, _text);
				surface_reset_shader();
				gpu_set_scissor(_scis);
				SURFACE_POSTDRAW
			}
			
			gpu_set_scissor(_x, _y, tsw, tsh);
			if(isCodeFormat()) drawCode(_x, _y, c_h, hh, _m);
			BLEND_ALPHA
				draw_surface(text_surface, _x, _y);
			BLEND_NORMAL
			gpu_set_scissor(_scis);
			
			if(hover && hoverRect) {
				hovering = true;
				
				draw_sprite_stretched_ext(THEME.textbox, 1, x, y, w, hh, boxColor, 0.5 + 0.5 * (interactable && !hide));
				
				if(mouse_lpress(active))
					activate();
				
				if(mouse_rpress(active))
					menuCall("textbox_context", context_menu);
					
			} else if(!hide)
				draw_sprite_stretched_ext(THEME.textbox, 0, x, y, w, hh, boxColor, 0.5 + 0.5 * interactable);
				
			o_dialog_textbox_autocomplete.deactivate(self);
		}
		
		////- Scrolling
		
		if(fix_height || content_h > hh) { 
			var total_h = text_y_max;
			text_y_max  = max(0, total_h - hh + 16);
			text_y      = lerp_float(text_y, text_y_to, 5);
		
			if(ihover && MOUSE_WHEEL != 0) text_y_to = clamp(text_y_to + ui(64) * MOUSE_WHEEL, -text_y_max, 0);
			
			var pd = ui(12);
			
			var scr_w = sprite_get_width(THEME.ui_scrollbar);
			var scr_h = hh - (pd - scr_w) * 2;
			var scr_x = _x + _w - pd;
			var scr_y = _y + pd - scr_w;
				
			var bar_h = hh / total_h * scr_h;
			var bar_y = scr_y + (scr_h - bar_h) * abs(text_y / text_y_max);
				
			if(text_scrolling) {
				text_y_to = text_scroll_sy - (_m[1] - text_scroll_my) / bar_h * scr_h;
				text_y_to = clamp(text_y_to, -text_y_max, 0);
				
				if(mouse_lrelease())
					text_scrolling = false;
			}
			
			if(text_y_max) {
				var hov = ihover && point_in_rectangle(_m[0], _m[1], scr_x - 3, _y, _x + _w, _y + _h);
				
				scr_h = clamp(scr_h, 0, hh - pd * 2);
				bar_h = clamp(bar_h, 0, hh - pd * 2);
				
				scr_y = clamp(scr_y, y, y + hh - pd - scr_h);
				bar_y = clamp(bar_y, y, y + hh - pd - bar_h);
				
				draw_sprite_stretched_ext(THEME.ui_scrollbar, 0, scr_x, scr_y, scr_w, scr_h, COLORS.scrollbar_bg,   1);
				draw_sprite_stretched_ext(THEME.ui_scrollbar, 0, scr_x, bar_y, scr_w, bar_h, hov || text_scrolling? COLORS.scrollbar_hover : COLORS.scrollbar_idle, 1);
				
				if(hov && mouse_lpress(iactive)) {
					text_scrolling = true;
					text_scroll_sy = text_y;
					text_scroll_my = _m[1];
				}
			}
		}
		
		////- Dragging
		
		if(DRAGGING && (DRAGGING.type == "Text" || DRAGGING.type == "Number") && hover && hoverRect) {
			draw_sprite_stretched_ext(THEME.ui_panel, 1, _x, _y, _w, hh, COLORS._main_value_positive, 1);
			if(mouse_lrelease())
				onModify(DRAGGING.data);
		}
		
		selecting      = self == WIDGET_CURRENT;
		shift_new_line = true;
		resetFocus();
		
		display_h = hh;
		h         = hh;
		
		return hh;
	}
	
	////- Actions
	
	static activate = function() {
		widget_set(self);
		WIDGET_CURRENT_SCROLL = parent;
		parentFocus();
		
		_input_text = _current_text;
		_last_value = _current_text;
		
		cursor_pos_x = 0;
		cursor_pos_y = 0;
		refresh_text = 2;
		
		if(select_on_click) {
			cursor        = string_length(_current_text);
			cursor_select = 0;
			click_block   = 1;
			typing        = 100;
		}
		
		KEYBOARD_RESET
		KEYBOARD_LASTKEY = -1;
		
		cutLine();
		
		ds_stack_clear(undo_stack);
		ds_stack_clear(redo_stack);
		ds_stack_push(undo_stack, [_input_text, cursor, cursor_select]);
				
		if(PEN_USE) keyboard_virtual_show(kbv_type_default, kbv_returnkey_default, kbv_autocapitalize_none, true);
	}
	
	static deactivate = function() { 
		if(WIDGET_CURRENT != self) return;
		
		apply();
		WIDGET_CURRENT = undefined;
		UNDO_HOLDING   = false;
		refresh_text   = 2;
		
		if(PEN_USE) keyboard_virtual_hide();
	}
	
	static apply = function() {
		if(onModify) onModify(_input_text);
		UNDO_HOLDING = true;
	}
	
	static free  = function() { surface_free_safe(text_surface); }
}