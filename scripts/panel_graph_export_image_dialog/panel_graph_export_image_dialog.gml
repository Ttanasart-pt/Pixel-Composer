function Panel_Graph_Export_Image(_panel) : PanelContent() constructor {
	title   = __txt("panel_export_graph", "Export Graph");
	
	#region panel dimension
		padding = ui(6);
		w       = min(WIN_W - ui(80), ui(1000));
		h       = ui(432);
		
		min_w   = ui(640);
		min_h   = ui(320);
		
		set_w   = min(w / 2, ui(320));
		set_h   = h - padding * 2 - ui(32) - padding;
		
		surf_w  = w - set_w - padding * 2 - ui(16);
		surf_h  = h - padding * 2;
		
		preview_x = 0;
		preview_y = 0;
		preview_s = 1;
	#endregion
	
	#region graph
		targetPanel = _panel;
		nodeList    = targetPanel.nodes_list;
		surface     = noone;
		bg_surface  = noone;
		
		settings = new graph_export_settings();
		settings.gridColor = cola(targetPanel.project.graphGrid.color);
		settings.gridAlpha = targetPanel.project.graphGrid.opacity;
	#endregion
	
	#region settings
		sel          = 0;
		nodes_select = [ "All nodes", "Selected" ];
		widgets      = [
			[ "Nodes", new scrollBox(nodes_select, 
				function(val) /*=>*/ { 
					nodeList = val? targetPanel.nodes_selecting : targetPanel.nodes_list; 
					sel = val; refresh(); 
				}, false), function() /*=>*/ {return nodes_select[sel]}  
			],
			
			[-1, "Dimension"],
			[ "Scale",   textBox_Number(function(v) /*=>*/ { settings.scale   = v; refresh(); }), function() /*=>*/ {return settings.scale}   ],
			[ "Padding", textBox_Number(function(v) /*=>*/ { settings.padding = v; refresh(); }), function() /*=>*/ {return settings.padding} ],
			
			[-1, "Background"],
			[ "Solid Background", new checkBox(function() /*=>*/ { settings.bgEnable    = !settings.bgEnable; refresh(); }), function() /*=>*/ {return settings.bgEnable} ],
			[ "Background Color", new buttonColor(function(v) /*=>*/ { settings.bgColor = v; refresh(); }), function() /*=>*/ {return settings.bgColor} ],
			
			[-1, "Grid"],
			[ "Render Grid",  new checkBox(function() /*=>*/ { settings.gridEnable = !settings.gridEnable; refresh(); }), function() /*=>*/ {return settings.gridEnable} ],
			[ "Grid Color",   new buttonColor(function(v) /*=>*/ { settings.gridColor = v; refresh(); }), function() /*=>*/ {return settings.gridColor} ],
			[ "Grid Opacity", textBox_Number( function(v) /*=>*/ { settings.gridAlpha = v; refresh(); }), function() /*=>*/ {return settings.gridAlpha} ],
			
			[-1, "Border"],
			[ "Border",         textBox_Number( function(v) /*=>*/ { settings.borderPad   = v; refresh(); }), function() /*=>*/ {return settings.borderPad}   ],
			[ "Border Color",   new buttonColor(function(v) /*=>*/ { settings.borderColor = v; refresh(); }), function() /*=>*/ {return settings.borderColor} ],
			[ "Border Opacity", textBox_Number( function(v) /*=>*/ { settings.borderAlpha = v; refresh(); }), function() /*=>*/ {return settings.borderAlpha} ],
		];
	#endregion
	
	b_export = button(function() /*=>*/ {
		if(!is_surface(surface)) return;
		
		get_save_filename_compat("image|*.png;*.jpg", "Screenshot", undefined, undefined, function(_path) /*=>*/ {
			if(!is_string(_path) || _path == "") return;
			
			_path = filename_ext_verify(_path, ".png");
			surface_save(surface, _path);
			noti_status($"Graph image exported at {_path}");
		});
		
	}).setText(__txt("Export") + "...").setFont(f_p2);
	
	sc_settings = new scrollPane(set_w, set_h, function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
		
		var sw = sc_settings.surface_w;
		var hover = sc_settings.hover;
		var focus = sc_settings.active;
		
		var _ww = max(set_w * 0.5, ui(160));
		var _hh = ui(24);
		var _ss = ui(28);
		var _lh = ui(20);
		
		var _ty = _y + _hh / 2;
		var _tx = sw - ui(8);
		
		var  wh = _hh + ui(8);
		var _tyy = _ty;
		
		var _h = 0;
		
		for( var i = 0, n = array_length(widgets); i < n; i++ ) {
			var _wdgt = widgets[i];
			
			if(_wdgt[0] == -1) {
				draw_sprite_stretched_ext(THEME.box_r5_clr, 0, 0, _tyy - ui(4) - _lh/2, sw, _lh, COLORS.section_bg, 1);
				
				draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
				draw_text_add(ui(16), _tyy - ui(4), __txt(_wdgt[1]));
				
				_tyy += _lh + ui(4);
				_h   += _lh + ui(4);
				continue;
			}
			
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(ui(8), _tyy, __txt("graph_export_" + _wdgt[0], _wdgt[0]));
			
			var _wid = _wdgt[1];
			var _dat = _wdgt[2]();
			
			var _param = new widgetParam(_tx - _ww, _tyy - _hh / 2, _ww, _hh, _dat, _m, sc_settings.x + x, sc_settings.y + y).setFont(f_p3);
			
			_wid.setFocusHover(hover, focus);
			_wid.drawParam(_param);
			if(_wid.inBBOX(_m)) sc_settings.hover_content = true;
			
			_tyy += wh;
			_h   += wh;
		}
		
		return _h;
	});
	
	////- View
	
	function onResize() {
		set_w  = min(w / 2, ui(320));
		set_h  = h - padding * 2 - ui(32) - padding;
		
		surf_w = w - set_w - padding * 2 - ui(16);
		surf_h = h - padding * 2;
	}
	
	function refresh() {
		surface_free_safe(surface);
		surface = noone;
		if(nodeList == noone) return;
		
		surface = graph_export_image(targetPanel.nodes_list, nodeList, settings);
	} refresh();
	
	////- Draw
	
	function drawContent(panel) {
		draw_clear(COLORS.panel_bg_clear);
		
		set_w = min(w / 2, ui(320));
		set_h = h - padding * 2 - ui(24) - padding;
	
		var tx = padding;
		var ty = padding;
		
		var _sx0 = tx;
		var _sx1 = w - padding - set_w;
		var _sy0 = h / 2 - surf_h / 2;
		var _sy1 = h / 2 + surf_h / 2;
		
		var _m = [mx,my];
		
		if(is_surface(surface)) {
			var _sw = surface_get_width_safe(surface);
			var _sh = surface_get_height_safe(surface);
			
			preview_s = min(surf_w / _sw, surf_h / _sh);
			preview_x = _sx0 + surf_w / 2 - _sw * preview_s / 2;
			preview_y = _sy0 + surf_h / 2 - _sh * preview_s / 2;
			
			bg_surface = surface_verify(bg_surface, _sw * preview_s, _sh * preview_s);
			surface_set_target(bg_surface);
				draw_sprite_tiled_ext(s_transparent, 0, 0, 0, 1, 1, COLORS.panel_preview_transparent, 1);
			surface_reset_target();
			
			draw_surface(bg_surface, preview_x, preview_y);
			draw_surface_ext_safe(surface, preview_x, preview_y, preview_s, preview_s, 0, c_white, 1);
			
			draw_set_text(f_p2, fa_center, fa_bottom, COLORS._main_text_sub);
			draw_text_add((_sx0 + _sx1) / 2, h - padding - ui(2), $"{_sw} x {_sh} px");
			
			draw_set_color(COLORS._main_icon);
			draw_set_alpha(.5);
			draw_rectangle(preview_x, preview_y, preview_x + _sw * preview_s, preview_y + _sh * preview_s, 1);
			draw_set_alpha(1);
			
		} else {
			draw_set_color(COLORS._main_icon);
			draw_set_alpha(.5);
			draw_rectangle(_sx0, _sy0, _sx1, _sy1, 1);
			draw_set_alpha(1);
		}
		
		var bs = ui(24);
		var bx = _sx1 - ui(8 + 8) - bs;
		var by = _sy0;
		
		if(buttonInstant_Pad(THEME.button_hide_fill, bx, by, bs, bs, _m, pHOVER, pFOCUS, "", THEME.refresh_16) == 2)
			refresh();
		
		var sx = _sx1;
		var sy = ty;
		
		draw_sprite_stretched(THEME.ui_panel_bg, 1, sx - ui(8), sy, set_w + ui(8), h - padding * 2);
		
		settHover = point_in_rectangle(mx, my, sx, sy + ui(8), sx + set_w - ui(8), sy + ui(8) + set_h - ui(16));
		sc_settings.verify(set_w - ui(8), set_h - ui(16));
		sc_settings.setFocusHover(pFOCUS, settHover);
		sc_settings.drawOffset(sx, sy + ui(8), mx, my);
		
		draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text);
		var _bw = ui(96);
		var _bh = ui(24);
		var  bx = w - padding - ui(8) - _bw;
		var  by = h - padding - ui(8) - _bh;
		
		b_export.setInteract(is_surface(surface));
		b_export.setFocusHover(pFOCUS, pHOVER);
		b_export.draw(bx, by, _bw, _bh, _m);
	}
}