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
	#endregion
	
	#region preview
		preview_x = 0;
		preview_y = 0;
		preview_s = 1;
		
		preview_panning = false;
		preview_pan_mx  = 0;
		preview_pan_my  = 0;
		preview_pan_sx  = 0;
		preview_pan_sy  = 0;
		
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
			[-1, "Nodes", false, 0 ],
			[ "Nodes", new scrollBox(nodes_select, 
				function(val) /*=>*/ { 
					nodeList = val? targetPanel.nodes_selecting : targetPanel.nodes_list; 
					sel = val; refresh(true); 
				}, false), function() /*=>*/ {return nodes_select[sel]}  
			],
			[ "Decoration", new checkBox(function() /*=>*/ { settings.nodeDeco = !settings.nodeDeco; refresh(); }), function() /*=>*/ {return settings.nodeDeco} ],
			
			[-1, "Dimension", false, 0 ],
			[ "Scale",   textBox_Number(function(v) /*=>*/ { settings.scale   = v; refresh(); }), function() /*=>*/ {return settings.scale}   ],
			[ "Padding", textBox_Number(function(v) /*=>*/ { settings.padding = v; refresh(); }), function() /*=>*/ {return settings.padding} ],
			
			[-1, "Background", true, 0, "bgEnable" ],
			[ "Background Color", new buttonColor(function(v) /*=>*/ { settings.bgColor = v; refresh(); }), function() /*=>*/ {return settings.bgColor} ],
			
			[-1, "Connection", true, 0, "wireEnable" ],
			[ "", button(function() /*=>*/ { 
				var _pan = new Panel_Graph_Connection_Setting(settings.wireParam); 
				_pan.onRefresh = function() /*=>*/ {return refresh()};
				dialogPanelCall(_pan); 
			}).setText("Connection Settings..."), function() /*=>*/ {return settings.bgColor} ],
			
			[-1, "Junction", true, 0, "juncEnable" ],
			[ "Draw Unconnected",   new checkBox(function() /*=>*/ { settings.juncEmpty = !settings.juncEmpty; refresh(); }), function() /*=>*/ {return settings.juncEmpty} ],
			
			[-1, "Grid", true, 0, "gridEnable" ],
			[ "Grid Color",   new buttonColor(function(v) /*=>*/ { settings.gridColor = v; refresh(); }), function() /*=>*/ {return settings.gridColor} ],
			[ "Grid Opacity", textBox_Number( function(v) /*=>*/ { settings.gridAlpha = v; refresh(); }), function() /*=>*/ {return settings.gridAlpha} ],
			
			[-1, "Border", true, 0, "borderEnable" ],
			[ "Border Pad",       textBox_Number( function(v) /*=>*/ { settings.borderPad   = v; refresh(); }), function() /*=>*/ {return settings.borderPad}   ],
			[ "Border Thickness", textBox_Number( function(v) /*=>*/ { settings.borderThick = v; refresh(); }), function() /*=>*/ {return settings.borderThick} ],
			[ "Border Color",     new buttonColor(function(v) /*=>*/ { settings.borderColor = v; refresh(); }), function() /*=>*/ {return settings.borderColor} ],
			[ "Border Opacity",   textBox_Number( function(v) /*=>*/ { settings.borderAlpha = v; refresh(); }), function() /*=>*/ {return settings.borderAlpha} ],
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
		var _hh = ui(22);
		var _lh = ui(24);
		
		var _ty = _y;
		var _tx = sw - ui(8);
		
		var  wh = _hh + ui(8);
		
		var _h = 0;
		
		var curr_section = undefined;
		var wamo = array_length(widgets);
		
		for( var i = 0; i < wamo; i++ ) {
			var _wdgt = widgets[i];
			var _labl = _wdgt[0];
			
			if(_wdgt[0] == -1) { // section
				if(curr_section != undefined) {
					_ty += ui(6);
					_h  += ui(6);
				}
				
				var _name  = _wdgt[1];
				var _coll  = _wdgt[2];
				var _maxh  = _wdgt[3];
				var hasTog = array_length(_wdgt) > 4;
				
				var lbh = max(_lh, _maxh - _h);
				_wdgt[3] = _h;
				
            	var secBgc = COLORS.section_bg;
            	var secExc = COLORS.section_selected;
            	var secHvc = COLORS.section_hover;
            	
            	var sgh = _coll? _lh : lbh;
            	
            	var hovSeg = hover && point_in_rectangle(_m[0], _m[1], 0, _ty, sw, _ty + _lh);
        		var hovCnt = hover && point_in_rectangle(_m[0], _m[1], 0, _ty, sw, _ty + lbh);
            	
        		if(_coll) draw_sprite_stretched_ext(THEME.section_separator, 0, 0, _ty, sw, sgh, secBgc);
        		else      draw_sprite_stretched_add(THEME.box_r5, 0, 0, _ty, sw, sgh, COLORS.panel_bg_clear, .2);
        		
        		if(hovCnt) draw_sprite_stretched_add(THEME.section_separator, 1, 0, _ty, sw, sgh, secHvc, .4);
        		
            	if(hovSeg) {
                	draw_sprite_stretched_ext(THEME.section_separator, 3, 0, _ty, sw, _lh, secHvc, .2);
                	draw_sprite_stretched_ext(THEME.section_separator, 1, 0, _ty, sw, sgh, secHvc);
                }
                
				var tx = ui(4);
				var ty = _ty + _lh / 2;
				
				if(hasTog) {
					var _togg = _wdgt[4];
					var _tval = settings[$ _togg];
					
					var tgx = tx;
					var tgy = _ty + ui(4);
					var tgs = _lh - ui(8);
					var tgHov = hover && point_in_rectangle(_m[0], _m[1], 0, _ty, _lh, _ty + _lh);
					
					var cc = _tval? COLORS._main_accent : COLORS._main_icon;
					if(_tval) draw_sprite_stretched_ext(THEME.box_r2, 0, tgx, tgy, tgs, tgs, cc, 1);
					draw_sprite_stretched_add(THEME.box_r2, 1, tgx, tgy, tgs, tgs, cc, .5 + tgHov * .5);
					
					if(tgHov) {
						hovSeg = false;
						if(mouse_lpress(focus)) {
							settings[$ _togg] = !settings[$ _togg];
							refresh();
						}
					}
					
					tx += tgs + ui(4);
				}
				
				draw_sprite_ui(THEME.arrow, (!_coll) * 3, tx + ui(12), ty, 1, 1, 0, COLORS._main_icon);
				tx += ui(24 + 4);
				
				draw_set_text(f_p3, fa_left, fa_center, hovSeg? COLORS._main_text : COLORS._main_text_sub);
				draw_text_add(tx, ty, __txt(_wdgt[1]));
				
				if(hovSeg && mouse_lpress(focus))
					_wdgt[2] = !_wdgt[2];
				
				curr_section = _wdgt;
				_ty += _lh;
				_h  += _lh;
				
				if(_coll) {
					if(i + 1 < wamo && widgets[i+1][0] != -1)
					while(++i < wamo - 1) {
						if(widgets[i+1][0] == -1) break;
					}
					
				} else {
					_ty += ui(4);
					_h  += ui(4);
				
				}
				
				continue;
			}
			
			var tx = ui(16);
			if(_labl != "") {
				draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
				draw_text_add(tx, _ty + _hh / 2, __txt("graph_export_" + _labl, _labl));
			}
			
			var _wid = _wdgt[1];
			var _dat = _wdgt[2]();
			
			var wdgw = _labl == ""? sw - ui(16) : _ww;
			var _param = new widgetParam(_tx - wdgw, _ty, wdgw, _hh, _dat, _m, sc_settings.x + x, sc_settings.y + y).setFont(f_p3);
			
			_wid.setFocusHover(hover, focus);
			_wid.drawParam(_param);
			if(_wid.inBBOX(_m)) sc_settings.hover_content = true;
			
			_ty += wh;
			_h  += wh;
			
			if(curr_section != undefined) curr_section[3] = _h;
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
	
	function refresh(_view = false) {
		surface_free_safe(surface);
		surface = noone;
		if(nodeList == noone) return;
		
		surface = graph_export_image(targetPanel.nodes_list, nodeList, settings);
		if(_view) refreshView();
		
	} refresh(true);
	
	function refreshView() {
		var _sw = surface_get_width_safe(surface);
		var _sh = surface_get_height_safe(surface);
		
		var _sx0 = padding;
		var _sy0 = h / 2 - surf_h / 2;
		
		preview_s = min(surf_w / _sw, surf_h / _sh);
		preview_x = 0;
		preview_y = 0;
	}
	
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
		
		#region view manipulation
			var _sw = surface_get_width_safe(surface);
			var _sh = surface_get_height_safe(surface);
			
			var px = _sx0 + surf_w / 2 - _sw * preview_s / 2 + preview_x;
			var py = _sy0 + surf_h / 2 - _sh * preview_s / 2 + preview_y;
			
			var pmx = (mx - px) / preview_s;
			var pmy = (my - py) / preview_s;
			
			if(preview_panning) {
				preview_x = preview_pan_sx + (mx - preview_pan_mx);
				preview_y = preview_pan_sy + (my - preview_pan_my);
				
				if(mouse_release(mb_middle))
					preview_panning = false;
			}
						
			var _conHover = pHOVER && point_in_rectangle(mx, my, 0, 0, _sx1, h);
			if(_conHover) {
				if(mouse_press(mb_middle)) {
					preview_panning = true;
					preview_pan_mx  = mx;
					preview_pan_my  = my;
					preview_pan_sx  = preview_x;
					preview_pan_sy  = preview_y;
					
				}
				
				if(MOUSE_WHEEL != 0) {
					var os  = preview_s;
					
					preview_s *= 1 + MOUSE_WHEEL * .2;
					
					var dx = pmx / _sw - .5;
					var dy = pmy / _sh - .5;
					
					preview_x -= dx * _sw * (preview_s - os);
					preview_y -= dy * _sh * (preview_s - os);
					
				}
			}
			
			px = _sx0 + surf_w / 2 - _sw * preview_s / 2 + preview_x;
			py = _sy0 + surf_h / 2 - _sh * preview_s / 2 + preview_y;
			
		#endregion
		
		if(is_surface(surface)) {
			draw_sprite_tiled_ext(s_transparent, 0, px, py, preview_s * 2, preview_s * 2, COLORS.panel_preview_transparent, 1);
			draw_surface_ext_safe(surface, px, py, preview_s, preview_s, 0, c_white, 1);
			
			draw_set_text(f_p2, fa_center, fa_bottom, COLORS._main_text_sub);
			draw_text_add((_sx0 + _sx1) / 2, h - padding - ui(2), $"{_sw} x {_sh} px");
			
			draw_set_color(COLORS._main_icon);
			draw_set_alpha(.5);
			draw_rectangle(px, py, px + _sw * preview_s, py + _sh * preview_s, 1);
			draw_set_alpha(1);
			
		} else {
			draw_set_color(COLORS._main_icon);
			draw_set_alpha(.5);
			draw_rectangle(_sx0, _sy0, _sx1, _sy1, 1);
			draw_set_alpha(1);
		}
		
		var bs = ui(28);
		var bx = _sx1 - ui(8 + 8) - bs;
		var by = _sy0;
		
		if(buttonInstant_Pad(THEME.button_hide_fill, bx, by, bs, bs, _m, pHOVER, pFOCUS, "", THEME.refresh_16, 0, COLORS._main_icon, 1, ui(10)) == 2)
			refresh(true);
		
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