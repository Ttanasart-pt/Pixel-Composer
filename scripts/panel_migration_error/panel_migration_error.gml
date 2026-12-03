function Panel_Migration_Error(_project) : PanelContent() constructor {
	title = "Migration Assistance";
	w = ui(600);
	h = ui(240);
	
	auto_pin = true;
	padding  = ui(8);
	project  = _project;
	
	version_conflict = undefined; 
	selecting = undefined;
	switching = false;
	
	static setConflict = function(c) /*=>*/ { version_conflict = c; return self; }
	
	sp_content = new scrollPane(0, 0, function(_y, _m) /*=>*/ {
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
		var ww = sp_content.surface_w;
		var hh = ui(8);
		var yy = _y;
		
		var hover = sp_content.hover;
		var focus = sp_content.active;
		
		var hg  = ui(24);
		var del = undefined;
		var btD = __txt("Done");
		
		var _data = project.migrationError;
		for( var i = 0, n = array_length(_data); i < n; i++ ) {
			var _mig = _data[i];
			var _txt = _mig.txt;
			var _ref = _mig.ref;
			var _spr = _mig.spr;
			var _fix = _mig.fix;
			
			if(is(_ref, NodeValue) && !_ref.node.active) continue;
			
			draw_sprite_stretched_ext(THEME.box_r5_clr, 0, 0, yy, ww, hg, CDEF.main_mdwhite);
			draw_sprite_stretched_ext(THEME.box_r5_clr, 0, 0, yy, ui(32), hg);
			
			if(sprite_exists(_spr)) {
				var sps = min(ui(32 - 4) / sprite_get_width(_spr), (hg - ui(4)) / sprite_get_height(_spr));
				draw_sprite_ext(_spr, 0, ui(16), yy + hg / 2, sps, sps);
			}
			
			if(selecting == _mig) draw_sprite_stretched_ext(THEME.box_r5, 1, 0, yy, ww, hg, COLORS._main_accent);
			var hov = hover && point_in_rectangle(_m[0], _m[1], 0, yy, ww - ui(32), yy + hg);
			if(hov) {
				draw_sprite_stretched_add(THEME.box_r5_clr, 1, 0, yy, ww, hg, c_white, .5);
				if(mouse_lpress(focus)) {
					selecting = _mig;
					if(is(_ref, NodeValue)) 
						inspectorFocusProp(_ref);
				}
			}
			
			var bw = ui(28);
			var bh = hg - ui(4);
			var bx = ww - ui(2) - bw;
			var by = yy + ui(2);
			var cc = COLORS._main_value_positive;
			if(buttonInstant(THEME.button_hide_fill, bx, by, bw, bh, _m, hover, focus, btD, THEME.accept_16, 0, cc) == 2)
				del = i;
			bx -= bw + ui(2);
			
			if(_fix) {
				_fix.setFocusHover(focus, hover);
				_fix.drawParam(new widgetParam(bx, by, bw, bh, undefined, _m));
			}
			
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(ui(32 + 8), yy + hg / 2, _txt);
			
			yy += hg + ui(4);
			hh += hg + ui(4);
		}
		
		if(del != undefined) array_delete(_data, del, 1);
		
		if(mouse_rpress(focus)) {
			menuCall("", [
				menuItem(__txt("Clear All"), function() /*=>*/ { project.migrationError = []; }),
			]);
		}
		
		return hh;
	});
	
	function drawContent(panel) {
		if(!project.active || array_empty(project.migrationError)) { close(); return; }
		draw_clear_alpha(COLORS.panel_bg_clear, 0);
		
		var px = padding;
		var py = padding;
		var pw = w - padding * 2;
		var ph = h - padding * 2;
		
		var vv = project.version;
		var vs = version_conflict ?? project.versions;
		
		if(floor(vv) != floor(SAVE_VERSION)) {
			var _warn = "Project made in older version";
			if(vs != "") _warn += $" ({vs})"
			
			var lx = px;
			var ly = py;
			var lw = pw;
			var lh = ui(32);
			var yc = py + lh / 2;
			
			var bw = ui(160);
			var bh = lh;
			var bx = lx + lw - bw;
			var by = ly;
			
			var lnw = WIN_W;
			
			var vf = PREFERENCES[$ "versions"][$ version_conflict];
			if(vf != undefined) {
				var fname = filename_name_only(vf);
				if(fname != "PixelComposer") {
					if(directory_exists(vf)) {
						switch(OS) {
							case os_windows : vf = filename_combine(vf, "PixelComposer.exe");      break;
							case os_linux   : vf = filename_combine(vf, "PixelComposer.AppImage"); break;
							case os_macosx  : vf = filename_combine(vf, "PixelComposer.app");      break;
						}
					}
				}
				
				if(!file_exists_empty(vf))
					vf = undefined;
			}
				
			draw_set_text(f_p2, fa_center, fa_center);
			if(vf != undefined) {
				if(switching) {
					_warn = $"Before switching to older version of Pixel Composer. It's recommended to rename/backup preference folder first.";
					
					var bt = __txt("Open Folder");
					var bb = buttonInstantGlass(pHOVER, pFOCUS, mx, my, bx, by, bw, bh, bt, .15);
					if(bb == 2) shellOpenExplorer(DIRECTORY);
					by += lh + ui(4);
					
					var bt = __txt("Confirm Switching");
					var bb = buttonInstantGlass(pHOVER, pFOCUS, mx, my, bx, by, bw, bh, bt, .15);
					if(bb == 2) {
						shell_run_exe(vf, $"{project} --nodir --nopref");
						game_end();
					}
					lw -= bw + ui(8);
					lh  = lh * 2 + ui(4)
					
					lnw = lw - ui(16);
					
				} else {
					var bt = __txt("Switch Version");
					var bb = buttonInstantGlass(pHOVER, pFOCUS, mx, my, bx, by, bw, bh, bt, .15);
					if(bb == 2) switching = true;
					lw -= bw + ui(8);
				}
				
			} else {
				var bt = __txt("Go to Download");
				if(buttonInstantGlass(pHOVER, pFOCUS, mx, my, bx, by, bw, bh, bt, .15) == 2)
					dialogPanelCall(new Panel_Release_Note().highlightVersion(vs));
				
				lw -= bw + ui(8);
				
			}
			
			draw_sprite_stretched_ext(THEME.box_r5, 0, lx, ly, lw, lh, COLORS._main_accent, .1);
			draw_sprite_stretched_ext(THEME.box_r5, 1, lx, ly, lw, lh, COLORS._main_accent, .75);
			
			var scis = gpu_get_scissor();
			gpu_set_scissor(lx + ui(4), ly + ui(4), lw - ui(8), lh - ui(8));
			draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
			draw_text_ext_add(round(px + ui(8)), round(ly+lh/2), _warn, -1, lnw);
			gpu_set_scissor(scis);
			
			py += lh + ui(16);
			ph -= lh + ui(16);
		}
		
		draw_sprite_stretched(THEME.ui_panel_bg, 1, px - ui(8), py - ui(8), pw + ui(16), ph + ui(16));
		sp_content.setFocusHover(pFOCUS, pHOVER);
		sp_content.verify(pw, ph);
		sp_content.drawOffset(px, py, mx, my);
		
	}
}