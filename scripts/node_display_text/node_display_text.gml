function Node_Display_Text(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Display Text";
	setDimension(16, 16);
	attributes.show_preview = false;
	
	newInput( 1, nodeValue_Text("Text", "Text"));
	
	////- =Styling
	newInput( 2, nodeValue_EScroll( "Style", 2, [ "Header", "Sub header", "Normal" ]));
	newInput( 0, nodeValue_Color(       "Color", ca_white ));
	newInput( 3, nodeValue_Slider(      "Alpha", 0.75));
	newInput( 4, nodeValue_Float(       "Line width", -1));
	newInput( 6, nodeValue_Float(       "Line height", 0));
	
	////- =Display
	newInput( 5, nodeValue_Vec2( "Position", [ x, y ]   ));
	// inputs 8
	
	array_foreach(inputs, function(i) /*=>*/ {return i.rejectArray()});
		
	input_display_list = [ 1, 
		[ "Styling", false ], 2, 0, 4, 6, 
		[ "Display", false ], 5, 
	];
	
	size_dragging    = false;
	size_dragging_w  = w;
	size_dragging_h  = h;
	size_dragging_mx = w;
	size_dragging_my = h;
	
	auto_height = false;
	name_hover  = false;
	draw_scale  = 1;
	init_size   = true;
	
	ta_editor   = textArea_Text(function(v) /*=>*/ { inputs[1].setValue(v); });
	
	prev_text  = "";
	font        = f_sdf_medium;
	fsize       = 1;
	line_h      = 0;
	lines       = [];
	draw_simple = false;
	
	pos_x       = x;
	pos_y       = y;
	
	ml_press    = 0;
	ml_release  = 0;
	ml_double   = 0;
	mr_press    = 0;
	mr_release  = 0;
	mm_press    = 0;
	mm_release  = 0;
	
	static move = function(_x, _y, _s) {
		if(x == _x && y == _y) return;
		if(!LOADING) PROJECT.setModified();
		
		x = _x;
		y = _y;
		
		if(inputs[5].setValue([ _x, _y ]))
			UNDO_HOLDING = true;
	}
	
	////- Update
	
	static onValueUpdate = function(index = 0) {
		if(index == 1 || index == 4) line_update(inputs[1].getValue(), inputs[4].getValue());
	}
	
	static isRenderable = function() /*=>*/ {return false};
	static doUpdate = function() {}
	static update   = function() {}
	
	////- Draw
	
	static draw_text_style = function(_x, _y, txt, _s, _mx, _my) {
		var _ss   = _s * fsize;
		var _tx   = _x;
		var index = 1;
		var _len  = string_length(txt);
		var _ch   = "";
		var _ch_h = string_height("l") * _ss;
		var _mode = 0;
		
		var _cmd  = "";
		var _str  = "";
		var width = 0;
		
		var _tw, _th;
		
		var _ff = draw_get_font();
		var _cc = draw_get_color();
		var _aa = draw_get_alpha();
		var  pd = 4 * _s;
		
		repeat(_len) {
			_ch = string_char_at(txt, index);
			index++;
			
			switch(_ch) {
				case "<" : _mode = 1; continue;
					
				case ">" : if(_mode != 1) break;
					var _c = string_split(_cmd, " ", false, 1);
					_mode  = 0; 
					_cmd   = "";
					if(array_length(_c) <= 1) continue;
					
					var _type = _c[0];
					var _data = _c[1];
					
					switch(_type) {
						case "bt" :
							var _bw = string_width(_data);
							var _bh = string_height(_data);
							
							_tw  = _bw * _ss;
							_th  = _bh * _ss;
							
							var _tx0 = _tx - pd;
							var _ty0 = _y  - pd;
							var _tx1 = _tx + _tw + pd;
							var _ty1 = _y  + _th + pd;
							
							draw_sprite_stretched_points(THEME.box_r5_clr, 0, _tx0, _ty0, _tx1, _ty1, COLORS._main_icon);
							draw_sprite_stretched_points(THEME.box_r5,     1, _tx0, _ty0, _tx1, _ty1, CDEF.main_dkgrey);
								
							draw_set_color(COLORS._main_icon_light);
							draw_text_add_float(_tx, _y, _data, _ss);
							
							var _reac = button_reactive(string_to_var(_data));
							if(_reac > 0) {
								draw_sprite_stretched_points(THEME.box_r5, 0, _tx0, _ty0, _tx1, _ty1, COLORS._main_accent, _reac);
								
								draw_set_color(merge_color(0, COLORS.panel_bg_clear_inner, 0.5));
								draw_set_alpha(_reac);
								draw_text_transformed(_tx, _y, _data, _ss, _ss, 0);
								draw_set_alpha(_aa);
							} 
							draw_set_color(_cc);
							
							_tx   += _tw;
							width += _bw * fsize + 8;
							break;
						
						case "node" :
							var _bw = string_width(_data);
							var _bh = string_height(_data);
							
							_tw  = _bw * _ss;
							_th  = _bh * _ss;
							
							var _tx0 = _tx - pd;
							var _ty0 = _y  - pd;
							var _tx1 = _tx + _tw + pd;
							var _ty1 = _y  + _th + pd;
							
							draw_sprite_stretched_points(THEME.node_bg, 0, _tx0, _ty0, _tx1, _ty1,        COLORS.node_base_bg, .75);
							draw_sprite_stretched_points(THEME.node_bg, 0, _tx0, _ty0, _tx1, _ty0 + 6*_s, COLORS.node_base_bg, 1);
							BLEND_ADD
							draw_sprite_stretched_points(THEME.node_bg, 1, _tx0, _ty0, _tx1, _ty1, COLORS.node_base_bg, .4);
							
							if(PANEL_GRAPH.node_hovering == self && point_in_rectangle(_mx, _my, _tx0, _ty0, _tx1, _ty1)) {
								draw_sprite_stretched_points(THEME.node_bg, 1, _tx0, _ty0, _tx1, _ty1, COLORS.node_base_bg, 1);
								PANEL_GRAPH.node_highlighting = _data;
							}
							
							BLEND_NORMAL
							draw_set_color(_cc);
							draw_text_add_float(_tx, _y, _data, _ss);
							
							_tx   += _tw;
							width += _bw * fsize + 8;
							break;
						
						case "junc" :
							var _bw = string_width(_data);
							var _bh = string_height(_data);
							
							_tw  = _bw * _ss;
							_th  = _bh * _ss;
							
							var _tx0 = _tx - pd;
							var _ty0 = _y  - pd/2;
							var _tx1 = _tx + _tw + pd;
							var _ty1 = _y  + _th + pd/2;
							
							draw_sprite_stretched_points(THEME.box_r2_clr, 1, _tx0, _ty0, _tx1, _ty1, c_white, 1);
							
							if(PANEL_GRAPH.node_hovering == self && point_in_rectangle(_mx, _my, _tx0, _ty0, _tx1, _ty1)) {
								draw_sprite_stretched_points(THEME.box_r2_clr, 0, _tx0, _ty0, _tx1, _ty1, c_white, 1);
							}
							
							draw_set_color(COLORS._main_icon_light);
							draw_text_add_float(_tx, _y, _data, _ss);
							draw_set_color(_cc);
							
							_tx   += _tw;
							width += _bw * fsize + 8;
							break;
						
						case "dialog" :
						case "panel"  :
							var _key = $"{string_title(_data)} {string_title(_type)}";
							var _bw  = string_width(_key);
							var _bh  = string_height(_key);
							
							_tw  = _bw * _ss;
							_th  = _bh * _ss;
							
							var _tx0 = _tx - pd;
							var _ty0 = _y  - pd;
							var _tx1 = _tx + _tw + pd;
							var _ty1 = _y  + _th + pd;
							
							draw_sprite_stretched_points(THEME.box_r5_clr, 0, _tx0, _ty0, _tx1, _ty1, COLORS._main_icon);
							
							if(PANEL_GRAPH.node_hovering == self && point_in_rectangle(_mx, _my, _tx0, _ty0, _tx1, _ty1)) {
								draw_sprite_stretched_points(THEME.box_r5, 1, _tx0, _ty0, _tx1, _ty1, COLORS._main_accent, 1);
								
								switch(string_lower(_data)) {
									case "graph" :      FOCUSING_PANEL = PANEL_GRAPH;      break;
									case "preview" :    FOCUSING_PANEL = PANEL_PREVIEW;    break;
									case "inspector" :  FOCUSING_PANEL = PANEL_INSPECTOR;  break;
									case "animation" :  FOCUSING_PANEL = PANEL_ANIMATION;  break;
									case "collection" : FOCUSING_PANEL = PANEL_COLLECTION; break;
									
									case "add node" :   setTOOLTIP("Right click on an empty area in the Graph Panel."); break;
								}
							}
							
							draw_set_color(COLORS._main_accent);
							draw_text_add_float(_tx, _y, _key, _ss);
							
							_tx   += _tw;
							width += _bw * fsize + 8;
							
							draw_set_font(_ff);
							draw_set_color_alpha(_cc, _aa);
							break;
							
						case "action" :
							var _datas = string_split(_data, " ");
							var _key = array_safe_get_fast(_datas, 0, "");
							var _txt = array_safe_get_fast(_datas, 1, "");
							var _bw  = string_width(_txt);
							var _bh  = string_height(_txt);
							
							_tw  = _bw * _ss;
							_th  = _bh * _ss;
							
							var _tx0 = _tx - pd;
							var _ty0 = _y  - pd;
							var _tx1 = _tx + _tw + pd;
							var _ty1 = _y  + _th + pd;
							
							draw_sprite_stretched_points(THEME.box_r2_clr, 0, _tx0, _ty0, _tx1, _ty1);
							
							if(PANEL_GRAPH.node_hovering == self && point_in_rectangle(_mx, _my, _tx0, _ty0, _tx1, _ty1)) {
								draw_sprite_stretched_points(THEME.box_r2, 1, _tx0, _ty0, _tx1, _ty1, COLORS._main_icon);
								setTOOLTIP(new tooltipHotkey(_txt, _key));
							}
							
							draw_set_color(_cc);
							draw_text_add_float(_tx, _y, _txt, _ss);
							
							_tx   += _tw;
							width += _bw * fsize + 8;
							
							draw_set_font(_ff);
							draw_set_alpha(_aa);
							break;
							
						case "url" :
							var _bw = string_width(_data);
							var _bh = string_height(_data);
							
							_tw  = _bw * _ss;
							_th  = _bh * _ss;
							
							var _tx0 = _tx - pd;
							var _ty0 = _y  - pd;
							var _tx1 = _tx + _tw + pd;
							var _ty1 = _y  + _th + pd;
							var tc = COLORS._main_accent;
							
							if(PANEL_GRAPH.node_hovering == self && point_in_rectangle(_mx, _my, _tx0, _ty0, _tx1, _ty1)) {
								CURSOR = cr_handpoint;
								tc = COLORS._main_text;
								if(mouse_lpress()) URL_open(_data);
							}
							
							draw_set_color(tc);
							draw_text_add_float(_tx, _y, _data, _ss);
							draw_set_color(_cc);
							
							_tx   += _tw;
							width += _bw * fsize + 8;
							break;
							
						case "spr" :
							var _datas = string_split(_data, " ");
							var _spr_t = _datas[0];
							if(!variable_struct_exists(THEME, _spr_t)) break;
							var _spr = variable_struct_get(THEME, _spr_t);
							
							var _spr_i = real(array_safe_get_fast(_datas, 1, "0"));
							var _spr_s = real(array_safe_get_fast(_datas, 2, "1")) * _s;
							    _spr_s /= THEME_SCALE;
							
							_tw = sprite_get_width(_spr);
							_th = sprite_get_height(_spr) * _spr_s;
							var _ow = sprite_get_xoffset(_spr) * _spr_s;
							var _oh = sprite_get_yoffset(_spr) * _spr_s;
							
							gpu_set_tex_filter(true);
							draw_sprite_ext(_spr, _spr_i, _tx + _ow, _y + _ch_h / 2 - _th / 2 + _oh, _spr_s, _spr_s, 0, c_white, 1);
							gpu_set_tex_filter(false);
							
							_tx   += _tw * _spr_s;
							width += _tw;
							break;
					}
					continue;
			}
			
			switch(_mode) {
				case 0 : _str += _ch; break;
					
				case 1 : 
					if(_str != "") {
						draw_text_add_float(_tx, _y, _str, _ss);
						_tw = string_width(_str);
						
						_tx   += _tw * _ss;
						width += _tw * fsize;
						_str = "";
					}
						
					_cmd += _ch; 
					break;
			}
		}
		
		if(_str != "") {
			draw_text_add_float(_tx, _y, _str, _ss);
			_tw = string_width(_str);
			
			_tx   += _tw * _ss;
			width += _tw * fsize;
			_str = "";
		}
		
		return width;
	}
	
	static string_raw = function(txt) {
		var index  = 1;
		var _len   = string_length(txt);
		var _ch    = "";
		var _mode  = 0;
		var ch_str = "";
		
		var b = buffer_create(1, buffer_grow, 1);
		
		while(index <= _len) {
			_ch = string_char_at(txt, index);
			index++;
			
			switch(_ch) {
				case "<" : _mode = 1; continue;
				
				case ">" : if(_mode != 1) break;
					var _c = string_split(ch_str, " ", false, 1);
					ch_str = "";
					_mode  = 0; 
					
					if(array_length(_c) <= 1)
						continue;
					
					switch(_c[0]) {
						case "spr" : break;
						default    : buffer_write(b, buffer_text, _c[1]); break;
					}
					continue;
			}
			
			switch(_mode) {
				case 0 : buffer_write(b, buffer_text, _ch); break;
				case 1 : ch_str += _ch; break;
			}
		}
		
		buffer_to_start(b);
		var ss = buffer_read(b, buffer_text);
		buffer_delete(b);
		
		return ss;
	}
	
	static button_reactive_update = function() {
		ml_press   = lerp_float(ml_press  , 0, 5);
		ml_release = lerp_float(ml_release, 0, 5);
		ml_double  = lerp_float(ml_double,  0, 5);
		mr_press   = lerp_float(mr_press  , 0, 5);
		mr_release = lerp_float(mr_release, 0, 5);
		mm_press   = lerp_float(mm_press  , 0, 5);
		mm_release = lerp_float(mm_release, 0, 5);
		
		if(mouse_lpress())           ml_press   = 2;
		if(mouse_lrelease())         ml_release = 2;
		if(DOUBLE_CLICK)             ml_double  = 2;
		if(mouse_rpress())           mr_press   = 2;
		if(mouse_rrelease())         mr_release = 2;
		if(mouse_press(mb_middle))   mm_press   = 2;
		if(mouse_release(mb_middle)) mm_release = 2;
	}
	
	static button_reactive = function(key) {
		switch(key) {
			case "left_mouse_click" :       return clamp(ml_press, 0, 1);
			case "left_mouse_double_click" :return clamp(ml_double, 0, 1);
			case "left_mouse_release" :     return clamp(ml_release, 0, 1);
			case "left_mouse_drag" :        return mouse_lclick();
			
			case "right_mouse_click" :      return clamp(mr_press, 0, 1);
			case "right_mouse_release" :    return clamp(mr_release, 0, 1);
			case "right_mouse_drag" :       return mouse_rclick();
			
			case "middle_mouse_click" :     return clamp(mm_press, 0, 1);
			case "middle_mouse_release" :   return clamp(mm_release, 0, 1);
			case "middle_mouse_drag" :      return mouse_click(mb_middle);
			
			case "mouse_wheel" :            return MOUSE_WHEEL != 0;
			
			case "ctrl" :                   return key_mod_press(KCONTROL);
			case "alt" :                    return key_mod_press(ALT);
			case "shift" :                  return key_mod_press(SHIFT);
			
			case "space" :                  return keyboard_check(vk_space);
			case "f1" :                     return keyboard_check(vk_f1);
			case "f2" :                     return keyboard_check(vk_f2);
			case "f3" :                     return keyboard_check(vk_f3);
			case "f4" :                     return keyboard_check(vk_f4);
			case "f5" :                     return keyboard_check(vk_f5);
			case "f6" :                     return keyboard_check(vk_f6);
			case "f7" :                     return keyboard_check(vk_f7);
			case "f8" :                     return keyboard_check(vk_f8);
			case "f9" :                     return keyboard_check(vk_f9);
			case "f10" :                    return keyboard_check(vk_f10);
			case "f11" :                    return keyboard_check(vk_f11);
			case "f12" :                    return keyboard_check(vk_f12);
			
			case "num0" :                    return keyboard_check(vk_numpad0);
			case "num1" :                    return keyboard_check(vk_numpad1);
			case "num2" :                    return keyboard_check(vk_numpad2);
			case "num3" :                    return keyboard_check(vk_numpad3);
			case "num4" :                    return keyboard_check(vk_numpad4);
			case "num5" :                    return keyboard_check(vk_numpad5);
			case "num6" :                    return keyboard_check(vk_numpad6);
			case "num7" :                    return keyboard_check(vk_numpad7);
			case "num8" :                    return keyboard_check(vk_numpad8);
			case "num9" :                    return keyboard_check(vk_numpad9);
		}
		
		if(string_length(key) == 1) return keyboard_check(ord(string_upper(key)));
		
		return 0;
	}
	
	static line_update = function(txt, line_width = -1) {
		prev_text = txt;
		lines     = [];
		
		var ch, ss = "";
		var _txt   = prev_text;
		var _lines = string_splice(_txt, "\n");
		
		draw_set_font(font);
		for( var i = 0, n = array_length(_lines); i < n; i++ ) {
			var _tx = _lines[i];
			
			while(string_length(_tx) > 0) {
				var sp     = string_pos(" ", _tx);
				var bOpen  = string_pos("<", _tx);
				var bClose = string_pos(">", _tx);
				
				if(sp == 0) sp = string_length(_tx);
				else if(bOpen && sp > bOpen && sp < bClose) sp = bClose;
			
				var _ps = string_copy(_tx, 1, sp);
				_tx = string_copy(_tx, sp + 1, string_length(_tx) - sp);
				
				var fullStr = ss + _ps;
				
				if(line_width > 0 && string_width(string_raw(fullStr)) * fsize >= line_width) {
					array_push(lines, string_trim(ss));
					ss = _ps;
					
				} else if(string_length(_tx) <= 0) {
					array_push(lines, string_trim(fullStr));
					ss = "";
					
				} else 
					ss += _ps;	
			}
			
			if(ss != "") array_push(lines, string_trim(ss));
			array_push(lines, "/");
		}
	}
	
	static preDraw = function(_x, _y, _mx, _my, _s) {
		var xx = (x - 3) * _s + _x;
		var yy = y * _s + _y;
		var jun;
		
		if(in_cache_len != array_length(inputDisplayList) || out_cache_len != array_length(outputs)) {
			refreshNodeDisplay();
			
			in_cache_len  = array_length(inputDisplayList);
			out_cache_len = array_length(outputs);
		}
			
		var _iny = yy + (junction_draw_hei_y * 0.5) * _s;
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) { 
			inputs[i].x = xx; 
			inputs[i].y = _iny; 
		}
		
		for(var i = 0; i < in_cache_len; i++) {
			jun = inputDisplayList[i];
			
			jun.x = xx;
			jun.y = _iny;
			_iny += junction_draw_hei_y * _s;
		}
	}
	
	static drawNodeBase = function(xx, yy, mx, my, _s) {
		if(draw_graph_culled) return;
		GraphRefresh(2);
		
		var color  = inputs[0].getValue();
		var txt    = inputs[1].getValue();
		if(txt == "") txt = "..."
		draw_simple = string_pos("<", txt) == 0;
		
		var sty  = inputs[2].getValue();
		var alp  = _color_get_alpha(color);
		var wid  = inputs[4].getValue();
		var posi = inputs[5].getValue();
		line_h   = inputs[6].getValue();
		
		pos_x = posi[0];
		pos_y = posi[1];
		
		font = f_p1;
		switch(sty) {
			case 0 : font = f_sdf;        fsize  = 20 / 32; break;
			case 1 : font = f_sdf;        fsize  = 0.5;     break;
			case 2 : font = f_sdf_medium; fsize  = 0.5;     break;
		}
		
		fsize /= UI_SCALE * PREFERENCES.text_scaling;
		
		var ww = 0;
		var hh = 0;
			
		var tx = xx + 4 * _s;
		var ty = yy + 4 * _s;
			
		if(WIDGET_CURRENT == ta_editor) {
			switch(sty) {
				case 0 : ta_editor.font = f_h3; break;
				case 1 : ta_editor.font = f_h5; break;
				case 2 : ta_editor.font = f_p1; break;
			}
			ta_editor.draw(tx, ty, wid * _s, 0, txt, [ mx, my ] );
			
		} else {
			if(prev_text != txt) line_update(txt, wid);
			
			draw_set_alpha(alp);
			draw_set_text(font, fa_left, fa_top, color);
			var _lh = line_get_height(font) * fsize + line_h;
			
			for( var i = 0, n = array_length(lines); i < n; i++ ) {
				var _line = lines[i];
				if(_line == "/") { hh += 8; ty += 8 * _s; continue; }
				
				var _w;
				if(draw_simple) {
					draw_text_add_float(tx, ty, _line, _s * fsize);
					_w = string_width(_line) * fsize;
					
				} else
					_w = draw_text_style(tx, ty, _line, _s, mx, my);
				
				ww = max(ww, _w);
				hh += _lh;
				ty += _lh * _s;
			}
			
			hh -= line_h;
			draw_set_alpha(1);
			
			if(inputs[1].value_from == noone && PANEL_GRAPH.node_hovering == self && PANEL_GRAPH.getFocusingNode() == self) {
				if(point_in_rectangle(mx, my, xx, yy, xx + ww * _s, yy + hh * _s) && DOUBLE_CLICK) {
					ta_editor._current_text = txt;
					ta_editor.activate();
				}
			}
		}
		
		draw_scale = _s;
		w = ww + 8;
		h = hh + 8;
	}
	
	static checkJunctions = function(_x, _y, _mx, _my, _s, _fast = false) {
		var hover = noone;
		var _dy = junction_draw_hei_y * _s / 2;
		var _dx = _fast? 6  * _s : _dy;
		
		junction_hover = inputs[1].isHovering(_s, _dx, _dy, _mx, _my);
		
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++) {
			var jun = inputDisplayList[i];
			if(jun.isHovering(_s, _dx, _dy, _mx, _my, true))
				hover = jun;
		}
		
		return hover;
	}
	
	static drawJunctions = function(_x, _y, _mx, _my, _s) {
		gpu_set_tex_filter(true);
		draw_set_circle_precision(16);
		
		if(inputs[1].isVisible()) inputs[1].drawJunction(_s, _mx, _my, true);
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++)
			inputDisplayList[i].drawJunction(_s, _mx, _my, true);
		
		gpu_set_tex_filter(false);
	}
	
	static drawNode = function(_draw, _x, _y, _mx, _my, _s) {
		var xx = x * _s + _x;
		var yy = y * _s + _y;
		
		button_reactive_update();
		drawNodeBase(xx, yy, _mx, _my, _s);
		
		if(active_draw_index > -1) {
			draw_sprite_stretched_ext(bg_spr, 1, xx, yy, w * _s, h * _s, COLORS._main_accent, 1);
			active_draw_index = -1;
		}
	}

	static drawNodeBG = function(_x, _y, _mx, _my, _s, _panel = noone) {}
	static drawNodeFG = function(_x, _y, _mx, _my, _s, _panel = noone) {}
	
	static drawDimension = undefined
	
}