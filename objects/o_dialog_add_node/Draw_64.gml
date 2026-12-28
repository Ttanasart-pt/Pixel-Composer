/// @description init
if !ready exit;

DIALOG_DRAW_BG

#region content
	tb_search.activate();
	if(is_winwin(window)) winwin_set_focus(window);
	ds_stack_push(FOCUS_STACK, context_str);
	
	category_width = mode == 0? node_category_width : ui(160);
	
	var pd = ui(10);
	
	var tx = _dialog_x + ui(14);
	var ty = _dialog_y + ui(14);
	var tw =  dialog_w - ui(28);
	var th = ui(28);
	
	content_x = _dialog_x;
	content_y = ty + th + pd;
	
	content_w = dialog_w - category_width - ui(20) - pd; 
	content_h = dialog_h - ui(14) - th - pd - pd; 
	
	if(mode == 0) {
		if(search_string == "") {
			catagory_pane.setFocusHover(sFOCUS, sHOVER);
			catagory_pane.verify(category_width, content_h);
			catagory_pane.draw(_dialog_x + ui(12), content_y);
			
			content_x = _dialog_x + category_width + ui(20);
			draw_sprite_stretched(THEME.ui_panel_bg, 1, content_x, content_y, content_w, content_h);
			
			var _content_x = content_x;
			var _content_y = content_y;
			
			var _content_w = content_w;
			var _content_h = content_h;
			
			if(array_length(recent_nodes)) {
				var _scis = gpu_get_scissor();
				var _rcs  = ui(20);
				var _rcx  = _content_x + ui(4);
				var _rcy  = _content_y + ui(4);
				var hv = sHOVER && point_in_rectangle(mouse_mx, mouse_my, _content_x, _content_y, _content_x + _content_w, _content_y + _rcs);
				
				gpu_set_tex_filter(true);
				gpu_set_scissor(_content_x, _content_y, _content_w, _rcs + ui(8));
				for( var i = 0, n = array_length(recent_nodes); i < n; i++ ) {
					var _rec = recent_nodes[i];
					var _nam = _rec.name;
					var _spr = _rec.getSpr();
					
					var _hov = hv && point_in_rectangle(mouse_mx, mouse_my, _rcx, _rcy, _rcx + _rcs, _rcy + _rcs);
					
					if(sprite_exists(_spr)) {
						var _cc  = _hov? COLORS._main_icon_light : COLORS._main_icon;
						var _ss  = (_rcs - ui(4)) / sprite_get_height(_spr);
						
						draw_sprite_ext(_spr, 0, _rcx + _rcs / 2, _rcy + _rcs / 2, _ss, _ss, 0, _cc);
					}
					
					if(_hov) {
						setTOOLTIP(_nam);
						if(mouse_lpress(sFOCUS) || (init_rclick && mouse_rrelease()))
							buildNode(_rec);
					}
					
					_rcx += _rcs + ui(2);
				}
				
				_content_y += _rcs + ui(4);
				_content_h -= _rcs + ui(4);
				
				gpu_set_scissor(_scis);
				gpu_set_tex_filter(false);
				
				draw_set_color(COLORS._main_icon);
				draw_set_alpha(.3);
				draw_line(_content_x + 1, _content_y + ui(2), _content_x + _content_w - 2, _content_y + ui(2))
				draw_set_alpha(1);
				
				_content_y += ui(4);
				_content_h -= ui(4);
			}
			
			if(PREFERENCES.dialog_add_node_grouping == 2 && !array_empty(subgroups)) {
				var _subw = subcatagory_w;
				
				subcatagory_x = -1;
				subcatagory_y = content_y - _content_y;
				
				subcatagory_pane.setFocusHover(sFOCUS, sHOVER);
				subcatagory_pane.verify(_subw, _content_h);
				subcatagory_pane.draw(_content_x + 1, _content_y);
				
				_content_w -= _subw;
				_content_x += _subw;
			}
			
			content_pane.setFocusHover(sFOCUS, sHOVER);
			content_pane.verify(_content_w - ui(6), _content_h);
			content_pane.draw(_content_x, _content_y);
			
			node_selecting = 0;
			
		} else {
			draw_sprite_stretched(THEME.ui_panel_bg, 1, tx, content_y, dialog_w - ui(28), content_h - ui(2));
			
			search_pane.setFocusHover(sFOCUS, sHOVER);
			search_pane.verify(dialog_w - ui(36), content_h - ui(2));
			search_pane.draw(_dialog_x + ui(16), content_y);
		}
		
		// buttons
		var bb = THEME.button_hide_fill;
		var bc = COLORS._main_icon;
		var bs = ui(28);
		var sp = ui(2);
		
		var bx = _dialog_x + dialog_w - ui(14);
		var by = ty;
		var mm = mouse_ui;
		
		bx -= bs + sp;
		var bi = PREFERENCES.dialog_add_node_icon;
		var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, __txt("Show Icon"), THEME.image_20, bi, bc, 1, ui(8));
		if(b == 2) PREFERENCES.dialog_add_node_icon = !PREFERENCES.dialog_add_node_icon;
		tw -= bs + sp;
		
		bx -= bs + sp;
		view_tooltip.index  = PREFERENCES.dialog_add_node_view;
		var bi = PREFERENCES.dialog_add_node_view;
		var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, view_tooltip, THEME.view_mode, bi, bc, 1, ui(6));
		if(b == 1) {
			if(key_mod_press(SHIFT) && MOUSE_WHEEL > 0) mod_dec_mf0 PREFERENCES.dialog_add_node_view mod_dec_mf1 PREFERENCES.dialog_add_node_view mod_dec_mf2  2 mod_dec_mf3  2 mod_dec_mf4;
			if(key_mod_press(SHIFT) && MOUSE_WHEEL < 0) mod_inc_mf0 PREFERENCES.dialog_add_node_view mod_inc_mf1 PREFERENCES.dialog_add_node_view mod_inc_mf2  2 mod_inc_mf3;
		}
		if(b == 2) mod_inc_mf0 PREFERENCES.dialog_add_node_view mod_inc_mf1 PREFERENCES.dialog_add_node_view mod_inc_mf2  2 mod_inc_mf3;
		tw -= bs + sp;
		
		bx -= bs + sp;
		group_tooltip.index = PREFERENCES.dialog_add_node_grouping;
		var bi = PREFERENCES.dialog_add_node_grouping;
		var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, group_tooltip, THEME.view_group, bi, bc, 1, ui(6));
		if(b == 1) {
			if(key_mod_press(SHIFT) && MOUSE_WHEEL > 0) mod_dec_mf0 PREFERENCES.dialog_add_node_grouping mod_dec_mf1 PREFERENCES.dialog_add_node_grouping mod_dec_mf2  3 mod_dec_mf3  3 mod_dec_mf4;
			if(key_mod_press(SHIFT) && MOUSE_WHEEL < 0) mod_inc_mf0 PREFERENCES.dialog_add_node_grouping mod_inc_mf1 PREFERENCES.dialog_add_node_grouping mod_inc_mf2  3 mod_inc_mf3;
		}
		if(b == 2) mod_inc_mf0 PREFERENCES.dialog_add_node_grouping mod_inc_mf1 PREFERENCES.dialog_add_node_grouping mod_inc_mf2  3 mod_inc_mf3;
		tw -= bs + sp;
		
		if(buildCallback != undefined) {
			bx -= bs + sp;
			var bi = doCallback;
			var bc = doCallback? COLORS._main_accent : COLORS._main_icon;
			var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, __txt("Composite"), THEME.shader_alpha, 0, bc, 1, ui(12));
			if(b == 2) doCallback = !doCallback;
			tw -= bs + sp;
		}
		
		if(search_string != "") {
			bx -= ui(2);
			draw_set_color(COLORS.panel_separator);
			draw_line_round(bx, by + ui(2), bx, by + bs - ui(2), ui(2));
			bx -= ui(2);
			tw -= ui(4);
			
			bx -= bs + sp;
			var bt = __txt("Prioritize Favourite");
			var bi = PREFERENCES.dialog_add_node_search_fav;
			var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, bt, THEME.favorite, bi, bc, 1, ui(12));
			if(b == 2) { PREFERENCES.dialog_add_node_search_fav = !PREFERENCES.dialog_add_node_search_fav; searchNodes(true); }
			tw -= bs + sp;
			
			if(junction_called != noone) {
				var txt = __txt("Prioritize Connection");
				var bi  = PREFERENCES.dialog_add_node_search_typ;
				var cc  = bi? COLORS._main_accent : COLORS._main_icon;
				
				bx -= bs + sp;
				var b = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, txt, THEME.filter_type, bi, cc, 1, ui(8));
				if(b == 2) { PREFERENCES.dialog_add_node_search_typ = !PREFERENCES.dialog_add_node_search_typ; searchNodes(true); }
				tw -= bs + sp;
			}
			
			bx -= bs + sp;
			var bt = __txt("Include Collection");
			var bi = PREFERENCES.dialog_add_node_collection;
			var cc = bi? COLORS._main_accent : COLORS._main_icon;
			var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, bt, THEME.group, bi, cc, 1, ui(10));
			if(b == 2) { PREFERENCES.dialog_add_node_collection = !PREFERENCES.dialog_add_node_collection; searchNodes(true); }
			tw -= bs + sp;
			
			if(PREFERENCES.dialog_add_node_collection && STEAM_ENABLED) {
				bx -= bs + sp;
				var bt = __txt("Include Steam");
				var cc = search_steam? COLORS._main_accent : COLORS._main_icon;
				var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, bt, THEME.steam, 0, cc, 1, ui(12));
				if(b == 2) { search_steam = !search_steam; searchNodes(true); }
				tw -= bs + sp;
			}
		}
		
	} else if(mode == 1) {
		asset_folderPane.setFocusHover(sFOCUS, sHOVER);
		asset_folderPane.verify(category_width, content_h);
		asset_folderPane.draw(_dialog_x + ui(12), content_y);
	
		content_x = _dialog_x + category_width + ui(20);
		draw_sprite_stretched(THEME.ui_panel_bg, 1, content_x, content_y, content_w, content_h);
			
		asset_contentPane.setFocusHover(sFOCUS, sHOVER);
		asset_contentPane.verify(content_w - ui(6), content_h);
		asset_contentPane.draw(content_x, content_y);
		
		// buttons
		var bb = THEME.button_hide_fill;
		var bc = COLORS._main_icon;
		var bs = ui(28);
		var sp = ui(2);
		
		var bx = _dialog_x + dialog_w - ui(14);
		var by = ty;
		var mm = mouse_ui;
		
		bx -= bs + sp;
		var b  = buttonInstant_Pad(bb, bx, by, bs, bs, mm, sHOVER, sFOCUS, __txt("Open in Explorer"), THEME.dPath_open, 0, bc, 1, ui(8));
		if(b == 2) shellOpenExplorer(global.ASSET_CURRENT.path);
		tw -= bs + sp;
		
	}
	
	tw -= ui(4);
	
	#region mode
		var ttx = tx;
		var tty = ty;
		var ttw = tw;
		var tth = th;
		
		var bgx = ttx;
		var bgy = tty;
		var bgw = ui(160);
		var bgh = tth;
		
		btg_mode.setFocusHover(sFOCUS, sHOVER);
		btg_mode.drawParam(new widgetParam(bgx, bgy, bgw, bgh, mode).setFont(f_p2));
		
		ttx += bgw + ui(8);
		ttw -= bgw + ui(8);
		
		if(keyboard_check_pressed(vk_tab))
			setMode(!mode);
	#endregion
	
	if(hk_editing == noone) {
		draw_sprite_stretched_ext(THEME.textbox, 3, ttx, tty, ttw, tth, COLORS._main_icon_light);
		tb_search.setFocusHover(sFOCUS, sHOVER);
		tb_search.draw(ttx, tty, ttw, tth, search_string, mouse_ui);
		draw_sprite_stretched_ext(THEME.textbox, 2, ttx, tty, ttw, tth, COLORS._main_icon, .5);
		
		if(NODE_SEARCH_INDEXED == 1) {
			var ix = ttx + tth / 2 + ui(8);
			var iy = tty + tth / 2;
			
			draw_sprite_ui_uniform(THEME.loading, 0, ix, iy, .35, COLORS._main_icon, 1, current_time / 3);
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
			draw_text_add(ix + tth / 2, iy, __txt("Indexing..."));
		}
		
		if(searching) {
			var ix = ttx + ttw - tth / 2;
			var iy = tty + tth / 2;
			
			draw_sprite_ui_uniform(THEME.loading, 0, ix, iy, .35, COLORS._main_icon, 1, current_time / 3);
		}
		
		if(NODE_SEARCH_INDEXED != search_index_stat) searchNodes(true);
		
	} else {
		draw_sprite_stretched_ext(THEME.textbox, 5, ttx, tty, ttw, tth);
		draw_sprite_stretched_ext(THEME.textbox, 2, ttx, tty, ttw, tth, COLORS._main_accent);
		
		var _name = hk_edit_node.name;
		var _txt  = $"Edit key for {_name} :  ";
		var _txx  = ttx + ui(8);
		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text_sub);
		draw_text(_txx, tty + th / 2, _txt);
		_txx += string_width(_txt);
		
		var _key  = hk_editing.getKeyName();
		draw_set_text(f_hotkey, fa_left, fa_center, COLORS._main_text);
		draw_text(_txx, tty + tth / 2, _key);
	}
#endregion

if(DIALOG_SHOW_FOCUS) {
	var dpd = THEME_VALUE.dialog_padding;
	var cc  = node_replace == noone? COLORS._main_accent : COLORS.dialog_add_node_replace_mode;
	draw_sprite_stretched_ext(THEME.dialog, 1, _dialog_x, _dialog_y, dialog_w, dialog_h, cc, 1);
	drawResize();
}

#region tooltip
	if(surface_exists(node_surface)) {
		var _sx = node_icon_x - ui(24);
		var _sy = node_icon_y;
		
		var _sw = ui(64);
		var _sh = ui(64);
		
		var _ssw = surface_get_width(node_surface);
		var _ssh = surface_get_height(node_surface);
		var _ss  = _sw / max(_ssw, _ssh);
				
		var _bgx = _sx - _sw / 2;
		var _bgy = _sy - _sh / 2;
		
		draw_sprite_stretched(THEME.node_junction_name_bg, 0, _bgx - ui(10), _bgy - ui(10), _sw + ui(20), _sh + ui(20));
		gpu_set_tex_filter(true);
		draw_surface_ext(node_surface, _bgx, _bgy, _ss, _ss, 0, c_white, 1);
		gpu_set_tex_filter(false);
		
	} else if(sprite_exists(node_icon)) {
		var _sx = node_icon_x - ui(24);
		var _sy = node_icon_y;
		var _si = current_time * PREFERENCES.collection_preview_speed / 3000;
		
		var _sw = ui(64);
		var _sh = ui(64);
		
		var _bgx = _sx - _sw / 2;
		var _bgy = _sy - _sh / 2;
		
		draw_sprite_stretched(THEME.node_junction_name_bg, 0, _bgx - ui(10), _bgy - ui(10), _sw + ui(20), _sh + ui(20));
		gpu_set_tex_filter(node_icon_fil);
		draw_sprite_stretched(node_icon, _si, _bgx, _bgy, _sw, _sh);
		gpu_set_tex_filter(false);
	}
	
	node_icon    = noone;
	node_surface = noone;
	
	if(node_tooltip != noone) {
		var ww = ui(300 + 8);
		var hh = ui(16);
		var tw = ww - ui(16);
		
		var txt = node_tooltip.getTooltip();
		var spr = node_tooltip.getTooltipSpr();
		var hk  = is(node_tooltip, NodeObject)? struct_try_get(GRAPH_ADD_NODE_MAPS, node_tooltip.nodeName, noone) : noone;
		
		draw_set_font(f_p1);
		var _th = string_height_ext(txt, -1, tw);
		
		if(spr) {
			ww = ui(sprite_get_width(spr));
			hh = ui(sprite_get_height(spr));
			
		} else {
			hh = ui(16) + _th;
			
			if(hk != noone) {
				draw_set_font(f_hotkey);
				ww += string_width(hk.getKeyName()) + ui(8);
			}
		}
		
		tooltip_surface = surface_verify(tooltip_surface, ww, hh);
		surface_set_shader(tooltip_surface, noone);
			draw_clear_alpha(c_white, 0);
			
			if(spr) {
				DRAW_CLEAR
				gpu_set_texfilter(true);
				draw_sprite_uniform(spr, 0, 0, 0, UI_SCALE);
				gpu_set_texfilter(false);
				BLEND_NORMAL
			} 
			
			if(hk != noone) {
				draw_set_text(f_hotkey, fa_right, fa_top, COLORS._main_text_sub);
				draw_text_add(ww - ui(8), ui(8), hk.getKeyName());
			}
			
			var fh = hh / 2;
			
			var fx0 = 0;
			var fy0 = hh - fh;
			
			var fx1 = ww;
			var fy1 = hh;
			
			BLEND_SUBTRACT
			gpu_set_colorwriteenable(0,0,0,1);
			draw_primitive_begin(pr_trianglelist);
			draw_vertex_color(fx0, fy0, c_white, 0);
			draw_vertex_color(fx1, fy0, c_white, 0);
			draw_vertex_color(fx0, fy1, c_white, 1);
			
			draw_vertex_color(fx1, fy0, c_white, 0);
			draw_vertex_color(fx0, fy1, c_white, 1);
			draw_vertex_color(fx1, fy1, c_white, 1);
			draw_primitive_end();
			gpu_set_colorwriteenable(1,1,1,1);
			BLEND_NORMAL
			
			draw_set_text(f_p1, fa_left, fa_bottom, COLORS._main_text)
			draw_text_ext_add(ui(8), hh - ui(8), txt, -1, tw);
			
			BLEND_MULTIPLY
			draw_sprite_stretched(THEME.ui_panel_bg, 4, 0, 0, ww, hh);
			BLEND_NORMAL
			
			var _aut = node_tooltip[$ "author"] ?? "";
			var _lic = node_tooltip[$ "license"] ?? "";
			
			draw_set_text(f_p2b, fa_right, fa_top, COLORS._main_text);
			draw_text_add(ww - ui(8), ui(8), _aut);
			
			draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text, 0.75);
			draw_text_ext_add(ww - ui(8), ui(8 + 20), _lic, -1, tw);
			
			draw_set_alpha(1);
		surface_reset_shader();
		
		var x0 = min(node_tooltip_x, WIN_W - ww - ui(8));
		var y0 = node_tooltip_y - hh - ui(8);
		
		draw_sprite_stretched(THEME.textbox, 3, x0, y0, ww, hh);
		draw_surface(tooltip_surface, x0, y0);
		draw_sprite_stretched(THEME.textbox, 0, x0, y0, ww, hh);
		node_tooltip = noone;
	}
	
	ADD_NODE_SCROLL = content_pane.scroll_y_to;
	if(mouse_rrelease()) right_free = true;
#endregion

#region hotkey
	destroy_on_escape = hk_editing == noone;
	
	if(hk_editing != noone) {
		if(KEYBOARD_ENTER)  { hk_editing = noone; keyboard_string = ""; search_string = ""; KEYBOARD_PRESSED_STRING = ""; }
		else hotkey_editing(hk_editing);
			
		if(keyboard_check_pressed(vk_escape)) { 
			hk_editing              = noone; 
			keyboard_string         = ""; 
			search_string           = ""; 
			KEYBOARD_PRESSED_STRING = ""; 
		}
	}
	
	if(mouse_rrelease()) init_rclick = false;
#endregion

DIALOG_WINDOW_END