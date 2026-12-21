if(fsready < 0) { 
	fsready++; 
	exit; 
}

DIALOG_DRAW_BG
draw_sprite_stretched_ext( THEME.ui_panel, 0, _dialog_x, _dialog_y, dialog_w, dialog_h, COLORS.bg );

var pd  = ui(4);

var x0 = _dialog_x;
var y0 = _dialog_y;

var x1 = _dialog_x + dialog_w;
var y1 = _dialog_y + dialog_h;

#region hotkey
	if(WIDGET_CURRENT == undefined) {
		if(key_press(vk_escape)) instance_destroy();
		if(key_press(vk_tab))    tb_fname.activate();
	}
	
	if(WIDGET_CURRENT == undefined || WIDGET_CURRENT == tb_fname)
		if(!enter_pressing && keyboard_check_pressed(vk_enter)) apply();
		
	if(keyboard_check_released(vk_enter)) enter_pressing = false;
#endregion

#region address
	var ax0 = x0;
	var ay0 = y0;
	
	var ax1 = x1;
	var ay1 = y0 + address_h;
	
	ax0 += pd;
	ay0 += pd;
	
	ax1 -= pd;
	ay1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, ax0, ay0, ax1 - ax0, ay1 - ay0);
	
	var wpd = ui(4);
	
	var tbx0 = ax0 + wpd;
	var tby0 = ay0 + wpd;
	
	var tbx1 = ax1 - wpd;
	var tby1 = ay1 - wpd;
	
	var tbyc = (tby0 + tby1) / 2;
	
	var bspr = THEME.button_hide_fill;
	var bs   = ay1 - ay0 - wpd * 2;
	
	if(MAC) tbx0 += bs + ui(2);
	
	draw_sprite_ui_uniform(THEME.icon_24, 0, tbx0 + bs / 2, tbyc, 1);
	tbx0 += bs + ui(2);
	
	tbx0 += ui(4)
	draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
	draw_text_add(tbx0, tbyc, caption);
	tbx0 += string_width(caption) + ui(4);
	
	tbx0 += ui(2);
	draw_set_color_alpha(COLORS._main_icon, .75);
	draw_line_width(tbx0, tby0 + ui(2), tbx0, tby1 - ui(2), ui(1));
	draw_set_alpha(1);
	tbx0 += ui(4);
	
	var bx   = tbx0;
	var by   = tby0;
	if(buttonInstant_Pad(bspr, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "Go up", THEME.folder_goup, 0, COLORS._main_icon, 1, ui(8)) == 2)
		setDir(filename_dir(path_dir));
	tbx0 += bs + ui(2);
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	if(MAC) {
		var bx   = ax0 + wpd;
		var by   = tby0;
		if(buttonInstant_Pad(bspr, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "", THEME.window_exit_icon, 0, c_white, 1, ui(12)) == 2)
			instance_destroy();
		
	} else {
		var bx   = tbx1 - bs;
		var by   = tby0;
		if(buttonInstant_Pad(bspr, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "", THEME.window_exit_icon, 0, c_white, 1, ui(12)) == 2)
			instance_destroy();
		tbx1 -= bs + ui(2);
		
	}
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	if(!MAC) {
		tbx1 -= ui(2); bx -= ui(2);
		draw_set_color_alpha(COLORS._main_icon, .75);
		draw_line_width(tbx1, tby0 + ui(2), tbx1, tby1 - ui(2), ui(1));
		draw_set_alpha(1);
		tbx1 -= ui(4); bx -= ui(4);
	}
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	if(MAC) bx = tbx1;
	
	bx   -= bs/2 + ui(2);
	var si = 1 + FSDATA.sort_ascend * 2;
	if(buttonInstant(bspr, bx, by, bs/2, bs, mouse_ui, sHOVER, sFOCUS, "Sort Ascend", THEME.arrow, si, COLORS._main_icon, 1, .75) == 2) {
		FSDATA.sort_ascend = !FSDATA.sort_ascend;
		sortFiles();
	}
	tbx1 -= bs/2;
	
	bx   -= bs - 1;
	var si = FSDATA.sort_type == "name"? 0 : 1;
	if(buttonInstant_Pad(bspr, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "Sort Type", THEME.file_sort_type, si, COLORS._main_icon, 1, ui(8)) == 2) {
		FSDATA.sort_type = FSDATA.sort_type == "name"? "edit" : "name";
		sortFiles();
	}
	tbx1 -= bs + ui(2);
	
	bx   -= bs + ui(2);
	var si = FSDATA.view_type == "grid"? 0 : 1;
	if(buttonInstant_Pad(bspr, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "View Mode", THEME.view_mode, si, COLORS._main_icon, 1, ui(8)) == 2)
		FSDATA.view_type = FSDATA.view_type == "grid"? "list" : "grid";
	tbx1 -= bs + ui(2);
	
	var tbw = tbx1 - tbx0;
	var tbh = tby1 - tby0;
	
	tb_path_dir.drawParam(new widgetParam(tbx0, tby0, tbw, tbh, path_dir).setFont(f_p2).setFocusHover(sFOCUS, sHOVER));
#endregion

#region bookmark
	var bx0 = x0;
	var by0 = ay1;
	
	var bx1 = x0 + FSDATA.bookmark_bar_w;
	var by1 = y1;
	
	bx0 += pd;
	by0 += pd;
	
	bx1 -= pd;
	by1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, bx0, by0, bx1 - bx0, by1 - by0);
	
	var lbh = ui(24);
	
	var bbpd = ui(4);
	var bbx0 = bx0 + bbpd;
	var bbx1 = bx1 - bbpd;
	var bby0 = by0 + bbpd;
	var bby1 = bby0 + drive_height;
	
	/////////// DRIVES ////////////
	
	draw_sprite_ui(THEME.file_drive, 0, bbx0 + lbh/2, bby0 + lbh/2, .5, .5, 0, COLORS._main_icon);
	draw_set_text(f_p3, fa_left, fa_center, COLORS._main_icon);
	draw_text_add(bbx0 + ui(24), bby0 + lbh/2, __txt("Drives"));
	bby0 += lbh;
	draw_sprite_stretched(THEME.ui_panel_bg, 1, bbx0, bby0, bbx1 - bbx0, bby1 - bby0);
	
	sc_drives.verify(bbx1 - bbx0, bby1 - bby0);
	sc_drives.setFocusHover(sFOCUS, sHOVER);
	sc_drives.drawOffset(bbx0, bby0, mouse_mx, mouse_my);
	
	////////// BOOKMARKS ///////////
	
	var bby0 = bby1 + bbpd;
	var bby1 = bby0 + fav_height * (by1 - by0 - drive_height);
	
	draw_sprite_ui(THEME.bookmark, 0, bbx0 + lbh/2, bby0 + lbh/2, .5, .5, 0, COLORS._main_icon);
	draw_set_text(f_p3, fa_left, fa_center, COLORS._main_icon);
	draw_text_add(bbx0 + ui(24), bby0 + lbh/2, __txt("Bookmarks"));
	bby0 += lbh;
	draw_sprite_stretched(THEME.ui_panel_bg, 1, bbx0, bby0, bbx1 - bbx0, bby1 - bby0);
	
	var bs = lbh - ui(4);
	var bx = bbx1 - bs;
	var by = bby0 - bs - ui(2);
	if(buttonInstant_Pad(noone, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "Add", THEME.add_16, 0, CARRAY.button_positive) == 2) {
		array_remove(favourites, path_dir);
		array_insert(favourites, 0, path_dir);
		fsPrefSave();
	}
	
	sc_fav.verify(bbx1 - bbx0, bby1 - bby0);
	sc_fav.setFocusHover(sFOCUS, sHOVER);
	sc_fav.drawOffset(bbx0, bby0, mouse_mx, mouse_my);
	
	/////////// RECENTS ////////////
	
	var bby0 = bby1 + bbpd;
	var bby1 = by1  - bbpd;
	
	draw_sprite_ui(THEME.recent_24, 0, bbx0 + lbh/2, bby0 + lbh/2, .5, .5, 0, COLORS._main_icon);
	draw_set_text(f_p3, fa_left, fa_center, COLORS._main_icon);
	draw_text_add(bbx0 + ui(24), bby0 + lbh/2, __txt("Recents"));
	bby0 += lbh;
	draw_sprite_stretched(THEME.ui_panel_bg, 1, bbx0, bby0, bbx1 - bbx0, bby1 - bby0);
	
	var bs = lbh - ui(4);
	var bx = bbx1 - bs;
	var by = bby0 - bs - ui(2);
	if(buttonInstant_Pad(noone, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "Clear", THEME.icon_delete, 0, CARRAY.button_negative) == 2) {
		recents = [];
		fsPrefSave();
	}
	
	sc_recent.verify(bbx1 - bbx0, bby1 - bby0);
	sc_recent.setFocusHover(sFOCUS, sHOVER);
	sc_recent.drawOffset(bbx0, bby0, mouse_mx, mouse_my);
	
	if(bookmark_w_drag) {
		FSDATA.bookmark_bar_w = bookmark_drag_sx + (mouse_mx - bookmark_drag_mx);
		FSDATA.bookmark_bar_w = clamp(FSDATA.bookmark_bar_w, 200, dialog_w / 3);
		
		if(mouse_lrelease()) {
			bookmark_w_drag = false;
		}
		
	} else if(point_in_rectangle(mouse_mx, mouse_my, bx1 - ui(2), by0, bx1 + ui(2), by1)) {
		CURSOR = cr_size_we;
		
		if(mouse_lpress(sFOCUS)) {
			bookmark_w_drag  = true;
			bookmark_drag_mx = mouse_mx;
			bookmark_drag_sx = FSDATA.bookmark_bar_w;
		}
	}
#endregion

#region filename action
	var tx0 = bx1;
	var ty0 = y1 - action_h;
	
	var tx1 = x1;
	var ty1 = y1;
	
	tx0 += pd;
	ty0 += pd;
	
	tx1 -= pd;
	ty1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, tx0, ty0, tx1 - tx0, ty1 - ty0);
	
	var tbx0 = tx0 + wpd;
	var tby0 = ty0 + wpd;
	
	var tbx1 = tx1 - wpd;
	var tby1 = ty1 - wpd;
	
	var bs   = ty1 - ty0 - wpd * 2;
	var bx   = tbx1 - bs;
	var by   = tby0;
	
	if(buttonInstant_Pad(bspr, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "", THEME.accept_16, 0, COLORS._main_value_positive, 1, ui(12)) == 2)
		apply();
	tbx1 -= bs + ui(2);
	
	var sbw  = filetype_w;
	var sbx1 = tbx1;
	var sbx0 = tbx1 - sbw;
	sb_type.drawParam(new widgetParam(sbx0, tby0, sbw, tbh, filetype).setFont(f_p2).setFocusHover(sFOCUS, sHOVER));
	tbx1 -= sbw + ui(2);
	
	var tbw = tbx1 - tbx0;
	var tbh = tby1 - tby0;
	
	tb_fname.drawParam(new widgetParam(tbx0, tby0, tbw, tbh, filename).setFont(f_p2).setFocusHover(sFOCUS, sHOVER));
#endregion

#region content
	var cx0 = bx1;
	var cy0 = ay1;
	
	var cx1 = x1;
	var cy1 = ty0;
	
	cx0 += pd;
	cy0 += pd;
	
	cx1 -= pd;
	cy1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, cx0, cy0, cx1 - cx0, cy1 - cy0);
	
	cx0 += ui(4);
	cy0 += ui(4);
	
	cx1 -= ui(4);
	cy1 -= ui(4);
	
	draw_sprite_stretched(THEME.ui_panel_bg, 1, cx0, cy0, cx1 - cx0, cy1 - cy0);
	
	var cnx0 = cx0 + wpd;
	var cny0 = cy0 + wpd;
	
	var cnx1 = cx1 - wpd;
	var cny1 = cy1 - wpd;
	
	var cnw = cnx1 - cnx0;
	var cnh = cny1 - cny0;
		
	var parw = FSDATA.column_w;

	grid_size = grid_size == undefined? ui(PREFERENCES.fs_grid_size) : lerp_float(grid_size, ui(PREFERENCES.fs_grid_size), 4);
	
	sc_parent.verify(parw, cnh);
	sc_parent.setFocusHover(sFOCUS, sHOVER);
	sc_parent.drawOffset(cnx0, cny0, mouse_mx, mouse_my);
	
	sc_content.verify(cnw - parw, cnh);
	sc_content.setFocusHover(sFOCUS, sHOVER);
	sc_content.drawOffset(cnx0 + parw, cny0, mouse_mx, mouse_my);
	
#endregion

#region filename
	if(override != undefined) {
		draw_sprite_stretched_ext(THEME.textbox, 2, tbx0, tby0, tbw, tbh, COLORS._main_value_negative);
		draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
		var txt = $"Override file: {override}";
		var tw  = string_width(txt)  + ui(24);
		var th  = string_height(txt) + ui(12);
		
		draw_sprite_stretched(THEME.tooltip, 0, tbx0, tby0 - ui(4) - th, tw, th);
		draw_text_add(tbx0 + ui(12), tby0 - ui(4) - th / 2, txt);
	}
#endregion

#region hotkey post widget
#endregion

DIALOG_DRAW_FOCUS