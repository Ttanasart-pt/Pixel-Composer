/// @description init
if !ready exit;
if palette == 0 exit;
draggable = true;

#region dropper
	if(is_winwin(window)) winwin_set_visible(window, !selector.dropper_active);
	
	selector.interactable = interactable;
	if(selector.dropper_active) { 
		DIALOG_WINDOW_END
		selector.drawDropper(self); 
		exit;
	}
#endregion

DIALOG_WINDOW_START

#region hotkeys
	if(sFOCUS) {
		if(key_press(vk_left)) {
			var _kamo = array_length(palette);
			index_selecting[0] = (index_selecting[0] - 1 + _kamo) % _kamo;
			index_selecting[1] = 1;
			selector.setColor(palette[index_selecting[0]]);
		}
		
		if(key_press(vk_right)) {
			var _kamo = array_length(palette);
			index_selecting[0] = (index_selecting[0] + 1) % _kamo;
			index_selecting[1] = 1;
			selector.setColor(palette[index_selecting[0]]);
		}
		
	}
#endregion
	
#region base UI
	var presets_x = _dialog_x;
	var content_x = _dialog_x + presets_w;
	var palette_x = content_x + content_w;
	
	var foc = sFOCUS || (FOCUS && FOCUS[$ "preFocus"] == id);
	
	if(!is_winwin(window))
		draw_sprite_stretched(THEME.dialog_shadow, 0, _dialog_x-DIALOG_PAD, _dialog_y-DIALOG_PAD, dialog_w+DIALOG_PAD*2, dialog_h+DIALOG_PAD*2);
	draw_sprite_stretched(THEME.dialog, 0, _dialog_x, _dialog_y, dialog_w, dialog_h);
	
	draw_set_color(COLORS.panel_separator);
	draw_line(content_x, _dialog_y, content_x, _dialog_y + dialog_h);
	draw_line(palette_x, _dialog_y, palette_x, _dialog_y + dialog_h);
	if(foc) draw_sprite_stretched_ext(THEME.dialog, 1, _dialog_x, _dialog_y, dialog_w, dialog_h, COLORS._main_accent, 1);
	
	draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text);
	draw_text(presets_x + ui(24), _dialog_y + ui(16), __txt("Presets"));
	draw_text(content_x + (!interactable * ui(32)) + ui(24), _dialog_y + ui(16), name + (edited? "*" : ""));
	if(!interactable)
		draw_sprite_ui(THEME.lock, 0, content_x + ui(24 + 12), _dialog_y + ui(16 + 12),,,, COLORS._main_icon);
	draw_text(palette_x + ui(24), _dialog_y + ui(16), __txt("Sub-Palettes"));
	
	if(!point_in_rectangle(mouse_mx, mouse_my, content_x, _dialog_y, content_x + content_w, _dialog_y + _dialog_h))
		draggable = false;
#endregion

#region presets
	var dgx = presets_x + pal_padding;
	var dgy = _dialog_y + ui(48);
	var dgw = presets_w - pal_padding * 2;
	var dgh =  dialog_h - ui(48) - pal_padding;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 1, dgx, dgy, dgw, dgh);
	
	var _px = dgx + ui(4);
	var _py = dgy + ui(4);
	var _th = ui(24);
	
	var _pw = dgw - ui(8);
	var _ph = dgh - ui(8) - _th - ui(6);
	
	draw_sprite_stretched_ext(THEME.textbox, 1, _px, _py, _pw, _th, COLORS._main_icon);
	tb_search.setFocusHover(sFOCUS, sHOVER);
	tb_search.draw(_px, _py, _pw, _th, search_string);
	
	sp_presets.setFocusHover(sFOCUS, sHOVER);
	sp_presets.verify(_pw, _ph);
	sp_presets.draw(_px, _py + _th + ui(8));
	
	var bs = ui(24);
	var bx = presets_x + presets_w - bs - ui(12);
	var by = _dialog_y + ui(14);
	var bb  = THEME.button_hide_fill;
	var hov = sHOVER, foc = sFOCUS;
	var m   = mouse_ui;
	var bc  = COLORS._main_icon;
	
	var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, foc, __txt("Add preset") + "...", THEME.add);
	if(b == 2) {
		menu_add_target = "";
		menuCall("", menu_add, bx + bs, by + bs);
	}
	draggable = draggable && !b;
	bx -= bs + ui(2);
	
	var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, foc, __txt("View settings") + "...", THEME.sort_v);
	if(b == 2) with menuCall("", menu_preset_sort, bx + bs, by + bs) close_on_trigger = false;
	draggable = draggable && !b;
	bx -= bs + ui(2);
	
	var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, foc, __txt("Refresh"), THEME.refresh_icon);
	if(b == 2) __refreshPalette();
	draggable = draggable && !b;
	bx -= bs + ui(2);
	
	var bt = __txt("color_selector_open_palette", "Open palette folder") + "...";
	var b  = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, foc, bt, THEME.dPath_open_20, 0, bc);
	if(b == 2) shellOpenExplorer(DIRECTORY + "Palettes")
	draggable = draggable && !b;
	bx -= bs + ui(2);
#endregion

#region sub-palette
	var dgx = palette_x   + pal_padding;
	var dgy = _dialog_y   + ui(48);
	var dgw = subpreset_w - pal_padding * 2;
	var dgh = dialog_h    - ui(48) - pal_padding;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 1, dgx, dgy, dgw, dgh);
	
	var _px = dgx + ui(4);
	var _py = dgy + ui(4);
	
	var _pw = dgw - ui(8);
	var _ph = dgh - ui(8);
	
	sp_subpresets.setFocusHover(sFOCUS, sHOVER);
	sp_subpresets.verify(_pw, _ph);
	sp_subpresets.draw(_px, _py);
#endregion

#region palette
	#region tools
		var bx = content_x + content_w - ui(10);
		var by = _dialog_y + ui(14);
		
		bx -= bs + ui(2);
		var _txt = index_selecting[1] < 2? __txt("palette_editor_sort", "Sort palette") + "..." : __txt("palette_editor_sort_selected", "Sort selected") + "...";
		var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, interactable && foc, _txt, THEME.sort);
		if(b) { mouse_draggable = false; draggable = false; }
		if(b == 2) {
			var _menu = menuCall("palette_window_sort_menu", menu_palette_sort, bx + ui(32), by);
			_menu.close_on_trigger = false;
		}
		
		bx -= bs + ui(2);
		var _txt = index_selecting[1] < 2? __txt("palette_editor_reverse", "Reverse palette") : __txt("palette_editor_reverse_selected", "Reverse selected");
		var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, interactable && foc, _txt, THEME.reverse);
		if(b) { mouse_draggable = false; draggable = false; }
		if(b == 2) {
			if(index_selecting[1] < 2)
				paletteObject = array_reverse(paletteObject);
				
			else {
				var _arr = array_create(index_selecting[1]);
				for(var i = 0; i < index_selecting[1]; i++)
					_arr[i] = paletteObject[index_selecting[0] + i];
				_arr = array_reverse(_arr);
				
				for(var i = 0; i < index_selecting[1]; i++)
					paletteObject[index_selecting[0] + i] = _arr[i];
			}
			
			refreshPalette();
		}
		
		bx -= bs + ui(2);
		var cc = mixer == noone? COLORS._main_icon : COLORS._main_accent;
		var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, foc, __txt("Palette Mixer"), THEME.icon_canvas_24, 0, cc);
		if(b) { mouse_draggable = false; draggable = false; }
		if(b == 2) {
			if(mixer) {
				mixer = noone;
				
			} else {
				mixer = new Panel_Palette_Mixer(self);
				
				var _pal = index_selecting[1]? array_get_sub(palette, index_selecting[0], index_selecting[1]) : palette;
				mixer.setPalette(_pal);
			}
		}
		draggable = draggable && !b;
		
		bx -= ui(4);
		draw_set_color(COLORS._main_icon_dark);
		draw_line_round(bx, by, bx, by+bs, ui(2));
		bx -= ui(2);
		
		bx -= bs + ui(2);
		var _txt = __txt("palette_editor_load", "Load Palette File") + " (.hex)";
		var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, interactable && foc, _txt, THEME.dFile_load);
		if(b) { mouse_draggable = false; draggable = false; }
		if(b == 2) {
			get_open_filename_compat("HEX Palette (.hex)|*.hex", "", undefined, undefined, function(_path) /*=>*/ {
				if(!isPaletteFile(_path)) return;
				palette = loadPalette(_path);
				refreshPaletteObject();
				
				applyPalette(palette);
			});
		}
		
		bx -= bs + ui(2);
		var _txt = __txt("palette_editor_save", "Save Palette File") + " (.hex)";
		var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, interactable && foc, _txt, THEME.dFile_save);
		if(b) { mouse_draggable = false; draggable = false; }
		if(b == 2) {
			get_save_filename_compat("HEX palette|*.hex", "", undefined, undefined, function(_path) /*=>*/ {
				if(_path == "") return;
				
				_path = filename_ext_verify(_path, ".hex");
				var file = file_text_open_write(_path);
				for(var i = 0; i < array_length(palette); i++)
					file_text_write_string(file,  $"{colorToHex(palette[i])}\n");
				file_text_close(file);
			
			});
		}
		
		bx -= ui(4);
		draw_set_color(COLORS._main_icon_dark);
		draw_line_round(bx, by, bx, by+bs, ui(2));
		bx -= ui(2);
		
		bx -= bs + ui(2);
		var _txt = __txt("palette_editor_delete_other", "Delete Unselected");
		var b = buttonInstant_Pad(bb, bx, by, bs, bs, m, hov, interactable && foc, _txt, THEME.icon_tile_view, 1);
		if(b) { mouse_draggable = false; draggable = false; }
		if(b == 2 && index_selecting[1]) {
			var pal = [];
			array_copy(pal, 0, palette, index_selecting[0], index_selecting[1]);
			index_selecting = [0,0];
			
			array_push(undo_event_frame, { type: "palette", select: array_clone(index_selecting), value: array_clone(palette) });
			palette = pal;
			refreshPaletteObject();
			applyPalette(palette);
		}
		
	#endregion
	
	var pl_x = content_x + ui(26);
	var pl_y = _dialog_y + ui(54);
	var pl_w = content_w - ui(26 + 94);
	var hh   = ui(24);
	
	var pd   = ui(0);
	var _len = array_length(palette);
	
	var maxCol = 16;
	var col  = min(_len, maxCol);
	var row  = ceil(_len / col);
	if(row > 8) {
		col = maxCol * 2;
		row = ceil(_len / col);
	}
	
	var ww   = pl_w / col;
	var pl_h = hh * row;
	
	dialog_h = ui(408) + pl_h;
	
	var pdd = ui(6);
	var pl_sx = pl_x - pdd;
	var pl_sy = pl_y - pdd;
	var pl_sw = pl_w + pdd * 2;
	var pl_sh = pl_h + pdd * 2;
	
	draw_sprite_stretched(THEME.textbox, 3, pl_sx, pl_sy, pl_sw, pl_sh);
	draw_sprite_stretched(THEME.textbox, 0, pl_sx, pl_sy, pl_sw, pl_sh);
	
	selection_surface = surface_verify(selection_surface, pl_sw, pl_sh);
	
	var hover = -1, hvx, hvy;
	
	var _pw = ceil(ww - pd * 2);
	var _ph = ceil(hh - pd * 2);
	
	var _spx = pl_x - pdd;
	var _spy = pl_y - pdd;
	
	var _hedge  = false;
	var _palInd = [];
	
	for(var i = 0; i < row; i++)
	for(var j = 0; j < col; j++) {
		var index = i * col + j;
		if(index >= _len) break;
		
		var _p = paletteObject[index];
		
		var _kx = pl_x + j * ww;
		var _ky = pl_y + i * hh;
		
		var _px = floor(_kx + pd) - _dialog_x;
		var _py = floor(_ky + pd) - _dialog_y;
		
		_p.x = _p.x == 0? _px : lerp_float(_p.x, _px, 4);
		_p.y = _p.y == 0? _py : lerp_float(_p.y, _py, 4);
		
		var _selecting = index >= index_selecting[0] && index < index_selecting[0] + index_selecting[1];
		var _pdx = _dialog_x + _p.x;
		var _pdy = _dialog_y + _p.y;
		
		var _ind = 0;
		
		if(row == 1) {
				 if(j == 0)                                   _ind = 2;
			else if(j == col - 1)                             _ind = 3;
			
		} else {
				 if(index == 0)     	                      _ind = 6;
			else if(i == 0 && j == col - 1)                   _ind = 7;
			else if(i == row - 2) {
			     if(j == col - 1 && _len - 1 < index + col)   _ind = 9;
			     
			} else if(i == row - 1) {
				 if(j == 0)                                   _ind = 8;
				 if(j == col - 1)                             _ind = 7;
				 if(index == _len - 1)                        _ind = 9;
			}
		}
		
		_palInd[index] = _ind;
		drawColor(_p.color, _pdx, _pdy, _pw, _ph, true, _ind);
		
		if(sHOVER && point_in_rectangle(mouse_mx, mouse_my, _kx, _ky, _kx + ww, _ky + hh)) {
			hover = index;
			hvx = _kx;
			hvy = _ky;
			
			if(_selecting && !point_in_rectangle(mouse_mx, mouse_my, _kx + 4, _ky + 4, _kx + ww - 8, _ky + hh - 8))
				_hedge = true;
		}
	}
	
	surface_set_target(selection_surface);
		DRAW_CLEAR
		for(var i = 0; i < row; i++)
		for(var j = 0; j < col; j++) {
			var index = i * col + j;
			if(index >= _len) break;
			
			if(index >= index_selecting[0] && index < index_selecting[0] + index_selecting[1]) {
				var _p  = paletteObject[index];
				var _px = _dialog_x + _p.x - pl_sx;
				var _py = _dialog_y + _p.y - pl_sy;
				
				drawColor(_p.color, _px, _py, _pw, _ph, true, _palInd[index]);
			}
		}
	surface_reset_target();
	
	shader_set(sh_dialog_palette_selector);
		shader_set_f("dimension", pl_sw, pl_sh);
		shader_set_i("edge",      (_hedge && !mouse_lclick()) || index_dragging != noone);
		shader_set_c("edgeColor", COLORS._main_accent);
		
		draw_surface(selection_surface, pl_sx, pl_sy);
	shader_reset();
	
	if(mixer == noone) {
		if(index_dragging != noone) {
			if(hover > -1 && hover != index_dragging) {
				
				var prea = [];
				var cont = [];
				var posa = [];
				
				var _0 = index_selecting[0];
				var _1 = index_selecting[0] + index_selecting[1];
				var _2 = array_length(paletteObject);
				
				for(var i = 0; i < _2; i++) {
						 if(i < _0) array_push(prea, paletteObject[i]);
					else if(i < _1) array_push(cont, paletteObject[i]);
					else            array_push(posa, paletteObject[i]);
				}
				
				var _shf = clamp(hover - index_dragging, -index_selecting[0], _2 - (index_selecting[0] + index_selecting[1]));
				var _pal = [];
				
				if(_shf < 0) {
					for (var i = 0, n = array_length(prea) + _shf; i < n; i++)              		array_push(_pal, prea[i]);
					for (var i = 0, n = array_length(cont); i < n; i++)                     		array_push(_pal, cont[i]);
					for (var i = array_length(prea) + _shf, n = array_length(prea); i < n; i++)		array_push(_pal, prea[i]);
					for (var i = 0, n = array_length(posa); i < n; i++)                     		array_push(_pal, posa[i]);
					
					paletteObject = _pal;
					
				} else if(_shf > 0) {
					for (var i = 0, n = array_length(prea); i < n; i++)                     		array_push(_pal, prea[i]);
					for (var i = 0, n = _shf; i < n; i++)                                   		array_push(_pal, posa[i]);
					for (var i = 0, n = array_length(cont); i < n; i++)                     		array_push(_pal, cont[i]);
					for (var i = _shf, n = array_length(posa); i < n; i++)                  		array_push(_pal, posa[i]);
					
					paletteObject = _pal;
					
				}
				
				index_selecting[0] += _shf;
				index_dragging      = hover;
				refreshPalette();
			}
			
			if(mouse_lrelease()) {
				index_selecting = [ 0, 0 ];
				index_dragging  = noone;
			}
				
		} else {
			index_drag_x = 0;
			index_drag_y = 0;
			index_drag_w = 0;
			index_drag_h = 0;
		
			if(hover > -1) {
				if(mouse_lpress(sFOCUS)) {
					if(interactable) {
						if(_hedge) index_dragging = hover;
						else {
							index_selecting = [ hover, 1 ];
							selector.setColor(palette[hover]);
						}
						
					} else if(!interactable) {
						index_selecting = [ hover, 1 ];
						selector.setColor(palette[hover]);
					}
					
					mouse_interact  = true;
					index_sel_start = hover;
					
				} else if(mouse_lclick(sFOCUS) && mouse_interact) {
					if(hover > index_sel_start) {
						index_selecting[0] = index_sel_start;
						index_selecting[1] = hover - index_sel_start + 1;
						
					} else if(hover < index_sel_start) {
						index_selecting[0] = hover;
						index_selecting[1] = index_sel_start - hover + 1;
						
					} else {
						index_selecting[0] = hover;
						index_selecting[1] = 1;
					}
				}
				
			}
		}
	}
	
	if(mouse_lrelease()) mouse_interact = false;
	
	selector.current_colors = noone;
	if(index_selecting[1] > 1) {
		colors_selecting = array_verify(colors_selecting, index_selecting[1]);
		for(var i = 0; i < index_selecting[1]; i++)
			colors_selecting[i] = palette[index_selecting[0] + i];
		selector.current_colors = colors_selecting;
	}
	
	var bx   = content_x + content_w - ui(50);
	var by   = pl_y - ui(2);
	var bs   = ui(28);
	var mm   = mouse_ui;
	var _foc = interactable && sFOCUS;
	
	if(array_length(palette) > 1) {
		if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, mm, sHOVER, _foc, "", THEME.minus_16) == 2) {
			array_push(undo_event_frame, { type: "palette", select: array_clone(index_selecting), value: array_clone(palette) });
			array_delete(palette, index_selecting[0], index_selecting[1]);
			if(array_empty(palette)) palette = [ ca_black ];
			index_selecting = [ 0, 0 ];
			
			refreshPaletteObject();
			applyPalette(palette);
		}
	} else
		draw_sprite_ui_uniform(THEME.minus, 0, bx + ui(14), by + ui(14), 1, COLORS._main_icon, 0.5);
	
	bx -= ui(32);
	if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, mm, sHOVER, _foc, "", THEME.add_16) == 2) {
		array_push(undo_event_frame, { type: "palette", select: array_clone(index_selecting), value: array_clone(palette) });
		index_selecting = [ array_length(palette), 1 ];
		palette[array_length(palette)] = selector.current_color;
		
		refreshPaletteObject();
		applyPalette(palette);
	}
	
#endregion

#region selector
	var con_x = content_x + ui(20);
	var con_y = _dialog_y + ui(70) + pl_h;
		
	var con_w = content_w - ui(40);
	var con_h = dialog_h  - (ui(70) + pl_h + ui(64));
		
	if(mixer != noone) {
		mixer_surface = surface_verify(mixer_surface, con_w, con_h);
		mixer.w = con_w;
		mixer.h = con_h;
		
		mixer.mx = mouse_mx - con_x;
		mixer.my = mouse_my - con_y;
		
		mixer.pHOVER = sHOVER;
		mixer.pFOCUS = sFOCUS;
		
		surface_set_target(mixer_surface);
			mixer.drawContent();
		surface_reset_target();
		
		draw_surface(mixer_surface, con_x, con_y);
		
	} else {
		selector.draw(con_x, con_y, [mouse_mx, mouse_my], sFOCUS, sHOVER);
		
	}
#endregion

#region controls
	var bx = content_x + content_w - ui(36);
	var by = _dialog_y + dialog_h - ui(36);
	
	b_apply.register();
	b_apply.setFocusHover(sFOCUS, sHOVER);
	b_apply.draw(bx - ui(18), by - ui(18), ui(36), ui(36), mouse_ui, THEME.button_lime);
	
	bx -= ui(48);
	b_cancel.register();
	b_cancel.setFocusHover(sFOCUS, sHOVER);
	b_cancel.draw(bx - ui(18), by - ui(18), ui(36), ui(36), mouse_ui, THEME.button_hide_fill);
#endregion

#region undo event
	if(mouse_lrelease()) undo_holding = false;
	if(!array_empty(undo_event_frame)) {
		ds_stack_push(undoStack, undo_event_frame);
		ds_stack_clear(redoStack);
		undo_event_frame = [];
	}
#endregion

DIALOG_WINDOW_END