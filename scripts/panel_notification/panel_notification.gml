#region funtion calls
	function __fnInit_Notification() {
		registerFunction("Notifications", "Clear log messages",      "", MOD_KEY.none, notification_clear_all     ).setMenu("noti_clear_all");
		registerFunction("Notifications", "Clear warning messages",  "", MOD_KEY.none, notification_clear_log     ).setMenu("noti_clear_log");
		registerFunction("Notifications", "Clear all notifications", "", MOD_KEY.none, notification_clear_warning ).setMenu("noti_clear_warning");
		
		registerFunction("Notifications", "Open log folder...",      "", MOD_KEY.none, notification_open_log      ).setMenu("noti_open_log");
		
	}
	
	function notification_clear_all()		{ CALL("notification_clear_all");     ds_list_clear(STATUSES); }
	function notification_clear_log()		{ CALL("notification_clear_log");     for( var i = ds_list_size(STATUSES) - 1; i >= 0; i-- ) if(STATUSES[| i].type == NOTI_TYPE.log) ds_list_delete(STATUSES, i);     }
	function notification_clear_warning()	{ CALL("notification_clear_warning"); for( var i = ds_list_size(STATUSES) - 1; i >= 0; i-- ) if(STATUSES[| i].type == NOTI_TYPE.warning) ds_list_delete(STATUSES, i); }
	
	function notification_open_log()  		{ CALL("notification_open_log");	  shellOpenExplorer(DIRECTORY + "log/log.txt"); }
	
#endregion

function Panel_Notification() : PanelContent() constructor {
	title   = __txt("Notifications");
	w       = ui(720);
	h       = ui(480);
	
	current_page   = 0;
	filter         = NOTI_TYPE.log | NOTI_TYPE.warning | NOTI_TYPE.error;
	noti_selecting = noone;
	
	show_time = false;
	
	rightClickMenu = [ 
		MENU_ITEMS.noti_clear_all,
		MENU_ITEMS.noti_clear_log,
		MENU_ITEMS.noti_clear_warning,
		-1,
		menuItem(__txt("Toggle timestamp"), function() /*=>*/ { show_time = !show_time }, noone, noone, function() /*=>*/ {return show_time}),
		-1,
		MENU_ITEMS.noti_open_log,
	];
	
	rightClickMenu_item = [
		menuItem(__txt("noti_copy_message",   "Copy notification message"), function() /*=>*/ { if(noti_selecting == noone) return; clipboard_set_text(noti_selecting.txt); }, THEME.copy), 
		-1, 
	]
	
	array_append(rightClickMenu_item, rightClickMenu);
	
	sp_noti = new scrollPane(0, 0, function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
		
		var hh  = ui(8);
		var yy  = _y;
		var txw = sp_noti.surface_w - ui(48);
		if(show_time) txw -= ui(68);
		
		var amo = ds_list_size(STATUSES);
		var pad = THEME_VALUE.panel_notification_padding;
		var lh  = line_get_height(f_p3, 6);
		
		draw_set_font(f_p3);
		var timeW = string_width("00:00:00");
		
		if(mouse_rpress(pFOCUS))
			noti_selecting = noone;
						
		for( var i = 0; i < amo; i++ ) {
			var index = amo - 1 - i;
			var noti = STATUSES[| index];
			
			if(is_undefined(noti))      continue;
			if(noti.type & filter == 0) continue;
			
			draw_set_font(f_p3);
			var _w = sp_noti.surface_w;
			var _h = ui(12) + string_height_ext(noti.txt, -1, txw);
			_h += pad * 2;
			
			var _draw = yy >= -_h && yy <= sp_noti.h;
			if(!_draw) {
				yy += _h + ui(2);
				hh += _h + ui(2);
				continue;
			}
			
			var _hov = pHOVER && point_in_rectangle(_m[0], _m[1], 0, yy, _w, yy + _h);
			
			if(i) {
				draw_set_color_alpha(COLORS._main_icon, .15);
				draw_line(ui(16), yy - ui(1), _w - ui(16), yy - ui(1));
				draw_set_alpha(1);
			}
			
			if(_hov) {
				sp_noti.hover_content = true;
				draw_sprite_stretched_ext(THEME.box_r2, 0, 0, yy, _w, _h, CDEF.main_dkblack, 1);
				
				if(noti.tooltip != "")
					setTOOLTIP(noti.tooltip);
			
				if(noti.onClick != noone && mouse_lpress(pFOCUS))
					noti.onClick(noti.param);
			
				if(mouse_rpress(pFOCUS))
					noti_selecting = noti;
			}
			
			if(noti.life_max > 0) {
				var _nwx = sp_noti.w - ui(12) - ui(40);
				var _nw  = _nwx * noti.life / noti.life_max;
			
				draw_sprite_stretched_ext(THEME.box_r2, 0, ui(40), yy, _nw, _h, CDEF.main_mdblack, 1);
			}
		
			if(noti.icon_end != noone) {
				var ss = min(1, (lh - ui(6)) / sprite_get_height(noti.icon_end));
				var cc = _hov? COLORS._main_accent : COLORS._main_icon;
				
				draw_sprite_ext(noti.icon_end, 1, _w - ui(24), yy + _h / 2, ss, ss, 0, cc);
			}
		
			var ic = noti.icon;
			if(is_method(noti.icon)) {
				noti.icon = noti.icon();
				ic = noti.icon;
			}
			
			if(noti.icon == noone) {
				switch(noti.type) {
					case NOTI_TYPE.log :	 ic = THEME.noti_icon_log;     break;	
					case NOTI_TYPE.warning : ic = THEME.noti_icon_warning; break;	
					case NOTI_TYPE.error :	 ic = THEME.noti_icon_error;   break;	
				}
			}
			
			if(sprite_exists(ic)) {
				var ss = min(1, (lh - ui(6)) / sprite_get_height(ic));
				draw_sprite_ext(ic, 1, ui(16), yy + _h / 2, ss, ss);
			}
			
			var tx = ui(32);
			
			if(show_time) {
				tx += timeW + ui(8);
			
				draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text_sub_inner);
				draw_text_line(round(tx - ui(4)), round(yy + ui(6)), noti.time, -1, txw);
			}
			
			draw_set_text(f_p3, fa_left, fa_top, COLORS._main_text_inner);
			draw_text_line(round(tx + ui(4)), round(yy + ui(6)), noti.txt, -1, txw);
			
			if(noti.amount > 1) {
				draw_set_text(f_p1, fa_center, fa_center, COLORS._main_text);
				var bw = max( ui(32), string_width(noti.amount) + ui(10) );
				var bh = ui(28);
				
				var bx = _w - ui(0) - bw;
				var by = yy + ui(0) + ui(1);
				
				draw_set_text(f_p1, fa_center, fa_center, COLORS._main_text_accent);
				draw_text(round(bx + bw / 2), round(by + bh / 2), noti.amount);
			}
			
			yy += _h + ui(2);
			hh += _h + ui(2);
		}
		
		return hh;
	});
	
	surf = surface_create(64, 64);
	
	function drawContent(panel) { 
		draw_clear_alpha(COLORS.panel_bg_clear, 0);
		
		var px = padding;
		var py = padding;
		var pw = w - padding * 2;
		var ph = h - padding * 2;
		
		draw_sprite_stretched(THEME.ui_panel_bg, 1, px - ui(8), py - ui(8), pw + ui(16), ph + ui(16));
		
		sp_noti.verify(pw, ph);
		sp_noti.setFocusHover(pFOCUS, pHOVER);
		sp_noti.drawOffset(px, py, mx, my);
		
		if(mouse_rpress(pFOCUS))
			menuCall("notification_log_menu", noti_selecting == noone? rightClickMenu : rightClickMenu_item);
	}
}