/// @description init
DIALOG_WINDOW_START

#region base UI
	draw_sprite_stretched(THEME.textbox, 3, _dialog_x, _dialog_y, dialog_w, dialog_h);
	if(sFOCUS) draw_sprite_stretched_ext(THEME.textbox, 2, _dialog_x, _dialog_y, dialog_w, dialog_h, COLORS._main_accent);
	else       draw_sprite_stretched(THEME.textbox, 1, _dialog_x, _dialog_y, dialog_w, dialog_h);
	
	draw_sprite_stretched(THEME.ui_panel_bg, 1, _dialog_x + ui(4), _dialog_y + ui(4), dialog_w - ui(8), dialog_h - ui(8));
	
	tb_name.interactable  = !STEAM_UGC_UPLOADING; tb_name.setFont(font);
	t_update.interactable = !STEAM_UGC_UPLOADING; t_update.setFont(font);
	
	t_desc.interactable  = !STEAM_UGC_UPLOADING; t_desc.setFont(font);
	t_auth.interactable  = !STEAM_UGC_UPLOADING; t_auth.setFont(font);
	t_cont.interactable  = !STEAM_UGC_UPLOADING; t_cont.setFont(font);
	t_tags.interactable  = !STEAM_UGC_UPLOADING; t_tags.setFont(font);
	t_alias.interactable = !STEAM_UGC_UPLOADING; t_alias.setFont(font);
#endregion

#region draw TB
	var th = ui(24);
	var tx = ui(64);
	var tw = dialog_w - tx - padding - (th + ui(4)) * (3 - meta_expand);
	
	draw_set_text(font, fa_left, fa_center, COLORS._main_icon);
	draw_text_add(_dialog_x + ui(12), _dialog_y + padding + th / 2, __txt("Name"));
	
	tb_name.setFocusHover(sFOCUS, sHOVER);
	tb_name.register();
	tb_name.draw(_dialog_x + tx, _dialog_y + padding, tw, th, meta.name, mouse_ui);
#endregion

#region buttons
	var bs = th;
	var bx = _dialog_x + dialog_w - padding - bs;
	var by = _dialog_y + padding;
	var bb = THEME.button_hide_fill;
	var bc = COLORS._main_value_negative;
	
	if(buttonInstant(bb, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "", THEME.cross_16, 0, bc) == 2)
		instance_destroy();
	bx -= bs + ui(4);
		
	var txt  = __txt("new_collection_create", "Create Collection");
	var icon = THEME.accept_16;
	var clr  = COLORS._main_value_positive;
	
	if(updating != noone)
		txt  = __txt("new_collection_update", "Update Collection");
	
	if(ugc == 1) {
		txt  = __txt("panel_inspector_workshop_upload", "Upload to Steam Workshop");
		icon = THEME.workshop_upload;
		clr  = c_white;
		
	} else if(ugc == 2) {
		txt  = __txt("panel_inspector_workshop_update", "Update Steam Workshop");
		icon = THEME.workshop_update;
		clr  = c_white;
	}
	
	if(ugc_loading) {
		destroy_on_click_out = false;
		draw_sprite_ui(THEME.loading_s, 0, bx + bs/2, by + bs/2, 1, 1, current_time / 5, COLORS._main_icon);
		if(STEAM_UGC_UPLOADING == false) instance_destroy();
			
	} else {
		if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, txt, icon, 0, clr) == 2) {
			if(meta.author_steam_id == 0)
				meta.author_steam_id = STEAM_USER_ID;
			
			if(updating == noone && node != noone) {
				saveCollection(node, filename_combine(data_path, meta.name), true, meta);
				
			} else {
				var _map     = json_load_struct(updating.path);
				var _meta    = meta.serialize();
				_map.metadata = _meta;
				json_save_struct(updating.path,		 _map);
				json_save_struct(updating.meta_path, _meta);
				
				var _newPath = $"{filename_dir(updating.path)}/{meta.name}.pxcc";
				var _newMeta = $"{filename_dir(updating.meta_path)}/{meta.name}.meta";
				var _oldSpr  = $"{filename_dir(updating.path)}/{filename_name_only(updating.path)}.png";
				var _newSpr  = $"{filename_dir(updating.path)}/{meta.name}.png";
				
				if(_newPath != updating.path) {
					file_rename(updating.path,		_newPath);
					file_rename(updating.meta_path, _newMeta);
					if(file_exists_empty(_oldSpr)) file_rename(_oldSpr, _newSpr);
				}
				
				updating.path        = _newPath;
				updating.meta_path   = _newMeta;
				updating.spr_data[0] = _newSpr;
				updating.meta        = meta;
				
				PANEL_COLLECTION.refreshContext();
			}
			
			if(ugc == 1) {
				steam_ugc_create_collection(updating);
				ugc_loading = true;
				
			} else if(ugc == 2) {
				saveCollection(node, updating.path, false, updating.meta);
				steam_ugc_update_collection(updating, false, update_note);
				ugc_loading = true;
				
			} else 
				instance_destroy();
		}
		bx -= bs + ui(4);
	}
	
	if(buttonInstant(bb, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, "Update Thumbnail", THEME.image_20, 0, COLORS._main_icon) == 2) {
		var preview_surface = PANEL_PREVIEW.getNodePreviewSurface();
		
		if(!is_surface(preview_surface))
			noti_warning("Please send any node to preview panel to use as a thumbnail.")
		else {
			var _fpath = filename_combine(data_path, meta.name);
			var _ipath = string_replace(_fpath, filename_ext(_fpath), ".png");
			surface_save_safe(preview_surface, _ipath);
			
			if(PANEL_COLLECTION) PANEL_COLLECTION.refreshContext();
		}
		
	}
	bx -= bs + ui(4);
	
	if(!meta_expand) {
		bx -= bs + ui(4);
		var txt = __txt("new_collection_meta_edit", "Edit Metadata");
		if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, mouse_ui, sHOVER, sFOCUS, txt, THEME.arrow, meta_expand? 3 : 0) == 2)
			doExpand();
	}
#endregion

#region display
	dialog_h = th + padding * 2;
	
	var sh = ui(4);
	var lh = line_get_height(font, 4);
	
	if(meta_expand) {
		var dx = _dialog_x + padding;
		var dw = dialog_w - padding * 2;
		var yy = _dialog_y + th + padding * 2;
		
		if(ugc == 2) {
			draw_set_text(font, fa_left, fa_top, COLORS._main_icon);
			draw_text(dx, yy, __txt("Update note"));
			yy		 += lh;
			dialog_h += lh;
			
			var wd_h = ui(80);
			t_update.setFocusHover(sFOCUS, sHOVER);
			t_update.register();
			t_update.draw(dx, yy, dw, wd_h, update_note, mouse_ui);
			yy		 += wd_h + sh;
			dialog_h += wd_h + sh;
		}
		
		///////////////////////////////////////////////////////////////////////////////////////////////////////////////
		draw_set_text(font, fa_left, fa_top, COLORS._main_icon);
		draw_text(dx, yy, __txt("Description"));
		yy		 += lh;
		dialog_h += lh;
		
		var wd_h = ugc == 2? ui(100) : ui(200);
		t_desc.setFocusHover(sFOCUS, sHOVER);
		t_desc.register();
		t_desc.draw(dx, yy, dw, wd_h, meta.description, mouse_ui);
		yy		 += wd_h + sh + ui(8);
		dialog_h += wd_h + sh + ui(8);
		
		var lw = ui(92);
		for( var i = 0, n = array_length(widgets); i < n; i++ ) {
			var w = widgets[i];
			var _txt = w[0];
			var _wdg = w[1];
			var _val = w[2]();
			
			draw_set_text(font, fa_left, fa_top, COLORS._main_icon);
			draw_text(dx, yy, _txt);
			
			var wx = dx + lw;
			var ww = dw - lw;
			
			_wdg.setFocusHover(sFOCUS, sHOVER);
			_wdg.register();
			
			var wh = _wdg.drawParam(new widgetParam(wx, yy, ww, th, _val));
			yy		 += wh + sh;
			dialog_h += wh + sh;
		}
		
		dialog_h += ui(8);
	}
	
	if(move) {
		dialog_y = clamp(dialog_y, padding * 2, WIN_H - padding - dialog_h);
		move     = false;
	}
#endregion

DIALOG_WINDOW_END