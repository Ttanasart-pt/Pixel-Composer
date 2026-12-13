/// @description init
if !ready exit;
if(!is(node, Node) || !node.active) instance_destroy();

#region dim BG
	var isTop = true;
	with(_p_dialog) {
		if(id == other.id) continue;
		if(depth > other.depth) isTop = false;
	}

	if(isTop) {
		draw_set_color(c_black);
		draw_set_alpha(0.5);
		draw_rectangle(0, 0, WIN_W, WIN_H, false);
		draw_set_alpha(1);
	}
#endregion

DIALOG_DRAW_BG

#region text
	var py  = _dialog_y + ui(20);
	var txt = __txt(title);
	draw_set_text(f_sdf, fa_left, fa_top, COLORS._main_text);
	draw_text_add(_dialog_x + ui(24), py, txt, .5);
	py += line_get_height(noone, 8) * .5;
	
	draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text_sub);
	draw_text_ext(_dialog_x + ui(24), py, subtitle, -1, dialog_w - ui(48));
	py += string_height_ext(subtitle, -1, dialog_w - ui(48)) + ui(16);
	
	if(cmd != "") {
		draw_set_text(f_code, fa_left, fa_top, COLORS._main_text);
		var _hh = string_height_ext_override(cmd, -1, dialog_w - ui(64), true);
		draw_sprite_stretched(THEME.ui_panel_bg, 1, _dialog_x + ui(24), py - ui(8), dialog_w - ui(48), _hh + ui(16));
	
		var bs = ui(28);
		var bx = _dialog_x + dialog_w - ui(24 + 4) - bs;
		var by = py - ui(4);
		if(buttonInstant(THEME.button_hide, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, __txt("Copy"), THEME.copy) == 2)
			clipboard_set_text(cmd);
		
		draw_text_line(_dialog_x + ui(32), py, cmd, -1, dialog_w - ui(64), true);
		py += _hh + ui(16);
	}
	
	draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text_sub);
	draw_text_ext(_dialog_x + ui(24), py, desc, -1, dialog_w - ui(48));
	py += string_height_ext(desc, -1, dialog_w - ui(48));
#endregion

#region buttons	
	var bpad = ui(THEME_VALUE.dialog_modal_button_spacing);
	var bamo = 2;
	
	switch(node.permission_type) {
		case PERM_TYPE.http  : 
		case PERM_TYPE.file_read  : 
		case PERM_TYPE.file_write : 
			bamo++;
	}
	
	var bw = bpad > 0? ui(160) : (dialog_w - DIALOG_PAD - bpad) / bamo;
	var bh = BUTTON_HEIGHT;
	var bx1 = _dialog_x + dialog_w - DIALOG_PAD / 2 - bpad;
	var by1 = _dialog_y + dialog_h - DIALOG_PAD / 2 - bpad;
	var bx0 = bx1 - bw;
	var by0 = by1 - bh;
	
	draw_set_text(f_p2, fa_center, fa_center, COLORS._main_text);
	var b = buttonInstant(THEME.button_def, bx0, by0, bw, bh, mouse_ui, sHOVER, sFOCUS);
	draw_text_add(bx0 + bw / 2, by0 + bh / 2, __txt("Reject"));
	if(b == 2) {
		node.renderActive = false;
		node.onPermissionDenied();
		instance_destroy();
	}
	
	bx0 -= bw + bpad;
	var b = buttonInstant(THEME.button_def, bx0, by0, bw, bh, mouse_ui, sHOVER, sFOCUS);
	draw_text_add(bx0 + bw / 2, by0 + bh / 2, __txt(action));
	if(b == 2) {
		node.trusted_manual = true;
		node.onPermissionAccepted();
		instance_destroy();
	}
	
	switch(node.permission_type) {
		case PERM_TYPE.http  : 
			bx0 -= bw + bpad;
			var _dom = URL_get_domain(cmd);
			var b = buttonInstant(noone, bx0, by0, bw, bh, mouse_ui, sHOVER, sFOCUS);
			
			draw_set_color(b? COLORS._main_text : COLORS._main_text_sub);
			draw_text_add(bx0 + bw / 2, by0 + bh / 2, __txt("Whitelist Domain"));
			
			if(b) setTOOLTIP(_dom);
			if(b == 2) {
				array_push(PREFERENCES.whitelist_domain, _dom);
				PREF_SAVE();
				
				node.triggerRender();
				instance_destroy();
			}
			break;
			
		case PERM_TYPE.file_read  : 
		case PERM_TYPE.file_write : 
			bx0 -= bw + bpad;
			var _dir = filename_dir(cmd);
			var b = buttonInstant(noone, bx0, by0, bw, bh, mouse_ui, sHOVER, sFOCUS);
			
			draw_set_color(b? COLORS._main_text : COLORS._main_text_sub);
			draw_text_add(bx0 + bw / 2, by0 + bh / 2, __txt("Whitelist Folder"));
			
			if(b) setTOOLTIP(_dir);
			if(b == 2) {
				array_push(PREFERENCES.whitelist_directory, _dir);
				PREF_SAVE();
				
				node.triggerRender();
				instance_destroy();
			}
			break;
	}
#endregion

DIALOG_DRAW_FOCUS