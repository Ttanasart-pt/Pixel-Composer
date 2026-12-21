globalvar PREFERENCE_FUNCTION_INIT; PREFERENCE_FUNCTION_INIT = false;

#region item
	function Setting_Item_Pref(_name, _key, _editWidget, _data = noone) : Setting_Item(_name, _editWidget, _data) constructor {
		key = _key;
		
		data       = function( ) /*=>*/ {return getPreference(key)};
		onEdit     = function(v) /*=>*/ {return setPreference(key, v)};
		getDefault = function( ) /*=>*/ {return getPreference(key, PREFERENCES_DEF)};
		
		registerLFunction("Preference", name, "", 0, function(k) /*=>*/ {return prefOpenKey(k)}, key);
	}
	
	function Setting_Item_Pref_Lib(_lib, _libExe = undefined) : Setting_Item_Pref("", "", undefined, noone) constructor {
		lib        = _lib;
		libExe     = _libExe;
		name       = __txt($"pref_directory_{lib}", $"{lib} path");
		key        = $"{string_lower(lib)}_path";
		keyDir     = $"{key}_direct";
		hasDirect  = has(PREFERENCES, keyDir);
		libLabel   = undefined;
		
		editWidget = textBox_Text(function(txt) /*=>*/ { 
			PREFERENCES[$ key] = txt; 
			libCheck(lib);
			PREF_SAVE(); 
		}).setSideButton(button(function() /*=>*/ { 
			get_open_directory_compat(PREFERENCES[$ key], undefined, function(_path) /*=>*/ {
				PREFERENCES[$ key] = _path;
				PREF_SAVE();
			});
		}, THEME.button_path_icon))
			.setFont(f_p2)
			.setEmpty();
	}
	
#endregion

function Panel_Preference() : PanelContent() constructor {
	title    = "Preference";
	w        = min(WIN_W - ui(16), ui(1000));
	h        = min(WIN_H - ui(16), ui(700));
	min_w    = ui(640);
	min_h    = ui(480);
	auto_pin = true;
	font     = f_p3;
	
	page_width     = ui(160);
	should_restart = false;
	pref_resetting = false;
	
	panel_width   = w - padding * 2 - page_width;
	panel_height  = h - padding * 2;
	
	hotkey_cont_h = ui(240);
	hotkey_height = panel_height - hotkey_cont_h - ui(32);
	
	libLabel   = undefined;
    
    function prefSet(_key, _val, _restart = false) {
    	struct_set(PREFERENCES, _key, _val);
    	should_restart = should_restart || _restart;
    	PREF_SAVE(); 
    }
    
    function prefToggle(_key, _apply = false, _restart = false) {
    	struct_set(PREFERENCES, _key, !struct_try_get(PREFERENCES, _key));
    	should_restart = should_restart || _restart;
    	if(_apply) PREF_APPLY();
    	PREF_SAVE();
    }
    
    #region preset
    	prefDir    = $"{DIRECTORY}Preferences/";
    	presetList = [];
    	
    	sc_preset = new scrollBoxFn(function() /*=>*/ {
	    	presetList = directory_listdir(prefDir, fa_directory, false);
	    	return presetList;
	    	
    	}, function(p) /*=>*/ {return setPreset(array_safe_get_fast(presetList, p, ""))}, false)
    		.setAddable(__txt("Add Preset..."), function(t) /*=>*/ {return newPreset(t)})
    		.setTooltip(__txt("Preset")).setScrollAnchor(ANCHOR.bottom);
    	
    	function setPreset(pres) {
    		var _dir = $"{DIRECTORY}Preferences/{pres}/";
    		if(!directory_exists(_dir)) return;
    		
    		PREF_VERSION    = pres;
    		PREFERENCES_DIR = $"{DIRECTORY}Preferences/{PREF_VERSION}/";
    		PRESIST_PREF[$ "preset"] = pres;
    		PREF_PERSIST_SAVE();
    		o_main.INIT_PREF();
    		PREF_LOAD();
    		
    		dialogPanelCall(new Panel_Preference());
    		close();
    	}
    	
    	function newPreset(name) {
    		if(name == "") return;
    		
    		var _dir = $"{DIRECTORY}Preferences/{name}/";
    		if(directory_exists(_dir)) return;
    		directory_create(_dir);
    		setPreset(name);
    	}
    #endregion
    
    ////- Preferences
    
    #region Pages
    	page_current = 0;
    	page[0] = __txt("pref_pages_general", "General");
    	page[1] = __txt("pref_pages_interface", "Interface");
    	page[2] = __txt("Nodes");
    	page[3] = __txt("Theme");
    	page[4] = __txt("Hotkeys");
    	
    	section_current = "";
    	sections  = array_create(array_length(page));
    	collapsed = {};
    	
    	sp_page = new scrollPane(page_width - ui(4), panel_height, function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear, 1);
    		var ww = sp_page.surface_w;
    		var hh = 0;
    		
    		var yl = _y;
    		var hg = line_get_height(f_p1, 8);
    		var hs = line_get_height(f_p2, 6);
    		
    		for(var i = 0, n = array_length(page); i < n; i++) {
    			
    			if(pHOVER && point_in_rectangle(_m[0], _m[1], 0, yl, ww, yl + hg - 1)) {
    				sp_page.hover_content = true;
    				draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, 0, yl, ww, hg, CDEF.main_white, 1);
    				
    				if(i != page_current && mouse_lpress(pFOCUS)) {
    					page_current = i;
    					sp_pref.setScroll(0);
    				}
    			}
    			
    			if(i == page_current) draw_set_text(f_p1b, fa_left, fa_center, COLORS._main_text_accent);
    			else                  draw_set_text(f_p1,  fa_left, fa_center, COLORS._main_text_inner);
    			
    			draw_text_add(ui(8), yl + hg / 2, page[i]);
    			yl += hg;
    			hh += hg;
    			
    			var _sect = sections[i];
    			
    			if(i == page_current && _sect != 0)
				for( var j = 0, m = array_length(_sect); j < m; j++ ) {
					var sect = _sect[j]; 
					var name =  sect[0];
					var scrl =  sect[1];
					var scrh =  sect[2];
					
					var sell = section_current == name;
					var colr = sell? COLORS._main_text : COLORS._main_text_sub;
					
					draw_set_text(f_p2, fa_left, fa_center, colr);
					
					if(pHOVER && point_in_rectangle(_m[0], _m[1], 0, yl, ww, yl + hs - 1)) {
						sp_page.hover_content = true;
						if(mouse_lpress(pFOCUS))
							scrl.scroll_y_to = -scrh;
					
						draw_set_color(COLORS._main_text);
					}
				
					var _xx = ui(8 + 16);
					var  sp = string_split(name, " ");
					
					if(sp[0] == "-") {
						_xx += ui(16);
						name = string_replace(name, "- ", "");
					}
					
					draw_text_add(_xx, yl + hs / 2, __txt(name));
				
					yl += hs;
					hh += hs;
				}
			}
    		
    		return hh;
    	});
    	
    	sp_page.show_scroll   = false;
    #endregion
    
    #region General
    	pref_global = ds_list_create();
    	
    	ds_list_add(pref_global, __txt("Inputs"));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref( 
    			__txt("pref_double_click_delay", "Double click delay"), 
    			"double_click_delay",
    			slider(0, 1, 0.01, function(val) /*=>*/ {return prefSet("double_click_delay", val)})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_mouse_wheel_speed", "Scroll speed"),
    			"mouse_wheel_speed",
    			textBox_Number(function(val) /*=>*/ {return prefSet("mouse_wheel_speed", val)})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_keyboard_hold_start", "Keyboard hold start"),
    			"keyboard_repeat_start",
    			slider(0, 1, 0.01, function(val) /*=>*/ {return prefSet("keyboard_repeat_start", val)})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_keyboard_repeat_delay", "Keyboard repeat delay"),
    			"keyboard_repeat_speed",
    			slider(0, 1, 0.01, function(val) /*=>*/ {return prefSet("keyboard_repeat_speed", val)})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_keyboard_check_sweep", "Keyboard check sweep"),
    			"keyboard_check_sweep",
    			new checkBox(function() /*=>*/ {return prefToggle("keyboard_check_sweep")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_keyboard_capture_direct", "Direct Key Capture"),
    			"keyboard_capture_direct",
    			new checkBox(function() /*=>*/ {return prefToggle("keyboard_capture_direct")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_expand_hovering_panel", "Expand hovering panel"),
    			"expand_hover",
    			new checkBox(function() /*=>*/ {return prefToggle("expand_hover")})
    		));
    	
    		if(OS == os_macosx) {
	    		ds_list_add(pref_global, new Setting_Item_Pref(
	    			__txt("pref_gesture_enabled", "Use Gesture for Pan/Zoom"),
	    			"gesture_enabled",
	    			new checkBox(function() /*=>*/ {return prefToggle("gesture_enabled")})
	    		));
	    		
	    		ds_list_add(pref_global, new Setting_Item_Pref(
	    			__txt("pref_gesture_sensitivity", "Pan Sensitivity"),
	    			"gesture_pan_sensitivity",
	    			textBox_Number(function(val) /*=>*/ {return prefSet("gesture_pan_sensitivity", max(0, val))})
	    		));
	    		
	    		ds_list_add(pref_global, new Setting_Item_Pref(
	    			__txt("pref_gesture_sensitivity", "Zoom Sensitivity"),
	    			"gesture_zoom_sensitivity",
	    			textBox_Number(function(val) /*=>*/ {return prefSet("gesture_zoom_sensitivity", max(0, val))})
	    		));
    		}
    		
    		if(OS == os_windows) {
	    		ds_list_add(pref_global, new Setting_Item_Pref(
	    			__txt("pref_expand_lock_mouse_slider", "Lock mouse when sliding"),
	    			"slider_lock_mouse",
	    			new checkBox(function() /*=>*/ {return prefToggle("slider_lock_mouse")})
	    		));
	    		
	    		ds_list_add(pref_global, new Setting_Item_Pref(
	    			__txt("pref_pen_pool_delay", "Pen leave delay"),
	    			"pen_pool_delay",
	    			textBox_Number(function(val) /*=>*/ {return prefSet("pen_pool_delay", max(0, val))})
	    		));
	    		
    		}
    		
    	ds_list_add(pref_global, __txt("Save/Load"));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_auto_save_time", "Autosave delay (in seconds, -1 to disable)"),
    			"auto_save_time",
    			textBox_Number(function(val) /*=>*/ {return prefSet("auto_save_time", val)}).setSideButton(
					button(function() /*=>*/ {return SAVE_AUTO()})
						.setIcon(THEME.save_auto, 0, COLORS._main_icon).iconPad(ui(8))
						.setTooltip(__txt("Autosave now"))
				)
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_directory_autosave", "Autosave Folder") + "*",
    			"auto_save_location",
    			textBox_Text(function(txt) /*=>*/ {return prefSet("auto_save_location", txt)})
    				.setSideButton(button(function() /*=>*/ {return get_open_directory_compat(PREFERENCES.auto_save_location, undefined, function(_path) /*=>*/ {
    					prefSet("auto_save_location", _path);
    				})}, THEME.button_path_icon))
    				.setFont(f_p2).setEmpty(),
    		));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_layout", "Save layout"),
    			"save_layout",
    			new checkBox(function() /*=>*/ {return prefToggle("save_layout")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_preview", "Save preview settings"),
    			"save_preview_settings",
    			new checkBox(function() /*=>*/ {return prefToggle("save_preview_settings")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_graph", "Save graph settings"),
    			"save_graph_settings",
    			new checkBox(function() /*=>*/ {return prefToggle("save_graph_settings")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_file_minify", "Minify save file"),
    			"save_file_minify",
    			new checkBox(function() /*=>*/ {return prefToggle("save_file_minify")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_backups", "Backup save(s) amount"),
    			"save_backup",
    			textBox_Number(function(val) /*=>*/ {return prefSet("save_backup", max(0, val))})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_file_thumbnail", "Save Thumbnail"),
    			"save_thumbnail",
    			new checkBox(function() /*=>*/ {return prefToggle("save_thumbnail")})
    		));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_save_thumbnail_size", "Thumbnail Size"),
    			"save_thumbnail_size",
    			textBox_Number(function(val) /*=>*/ {return prefSet("save_thumbnail_size", max(32, val))})
    		));
    		
    	ds_list_add(pref_global, __txt("Permission"));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_trust_level", "Trust level"),
    			"trust_level",
    			new scrollBox([ "Trust All", "Trust Local", "Trust None" ], function(i) /*=>*/ {return prefSet("trust_level", i)}, false)
    		));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_whitelist_domain", "Trusted Authors"),
    			"whitelist_author",
    			new folderArrayBox(PREFERENCES.whitelist_author, function() /*=>*/ {return PREF_SAVE()}).setFont(f_p2),
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_untrust_safemode", "Open untrusted project in safe mode"),
    			"untrust_safe",
    			new checkBox(function() /*=>*/ {return prefToggle("untrust_safe")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_permission_allow", "Allowed Action"),
    			"allowed_premission",
    			new toggleGroupOrder(function( ) /*=>*/ {return PERMISSION_STRING}, 
    			                     function(i) /*=>*/ {return prefSet("allowed_premission", i)}).setStatic()
    		));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_whitelist_domain", "Whitelisted Directories"),
    			"whitelist_directory",
    			new folderArrayBox(PREFERENCES.whitelist_directory, function() /*=>*/ {return PREF_SAVE()}).setFont(f_p2),
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_whitelist_domain", "Whitelisted Domains"),
    			"whitelist_domain",
    			new folderArrayBox(PREFERENCES.whitelist_domain, function() /*=>*/ {return PREF_SAVE()}).setFont(f_p2),
    		));
    		
		if(OS == os_windows) {
    	ds_list_add(pref_global, __txt("Crash"));
		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_legacy_exception", "Use legacy exception handler"),
    			"use_legacy_exception",
    			new checkBox(function() /*=>*/ {return prefToggle("use_legacy_exception", true)})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_crash_dialog", "Show dialog after crash"),
    			"show_crash_dialog",
    			new checkBox(function() /*=>*/ {return prefToggle("show_crash_dialog", true)})
    		));
		}
    		
    	ds_list_add(pref_global, __txt("Misc"));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_clear_temp", "Clear temp file on close"),
    			"clear_temp_on_close",
    			new checkBox(function() /*=>*/ {return prefToggle("clear_temp_on_close")})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_enable_test_mode", "Developer mode") + "*",
    			"test_mode",
    			new checkBox(function() /*=>*/ {return prefToggle("test_mode", false, true)})
    		));
    		
		if(TESTING) {
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("Video mode"),
    			"video_mode",
    			new checkBox(function() /*=>*/ {return prefToggle("video_mode", false, true)})
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("Video title"),
    			"video_title",
    			textBox_Text(function(txt) /*=>*/ {return prefSet("video_title", txt)}).setEmpty()
    		));
    		
		}
    	
    	if(OS != os_macosx) {
    	ds_list_add(pref_global, __txt("Paths"));
    		
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_directory", "Main directory path") + "*",
    			textBox_Text(function(txt) /*=>*/ { PRESIST_PREF.path = txt; PREF_PERSIST_SAVE(); })
    				.setSideButton(button(function() /*=>*/ { 
    					get_open_directory_compat(struct_try_get(PRESIST_PREF, "path", ""), undefined, function(_path) /*=>*/ {
    						PRESIST_PREF.path = _path;
    						PREF_PERSIST_SAVE();
    					});
    				}, THEME.button_path_icon)).setFont(f_p2).setEmpty(),
    			
    			function(   ) /*=>*/ {return struct_try_get(PRESIST_PREF, "path", "")},
    			function(val) /*=>*/ { PRESIST_PREF.path = val; PREF_PERSIST_SAVE(); },
    			APP_DIRECTORY,
    		).setKey("main_dir_path"));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_directory_temp", "Temp directory path") + "*",
    			"temp_path",
    			textBox_Text(function(txt) /*=>*/ {return prefSet("temp_path", txt)})
    				.setSideButton(button(function() /*=>*/ { 
    					get_open_directory_compat(PREFERENCES.temp_path, undefined, function(_path) /*=>*/ {
	    					PREFERENCES.temp_path = _path; 
	    					PREF_SAVE();
    					}); 
    				}, THEME.button_path_icon))
    				.setFont(f_p2).setEmpty(),
    		));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_directory_assets", "Assets directory paths") + "*",
    			"path_assets",
    			new folderArrayBox(PREFERENCES.path_assets, function() /*=>*/ {return PREF_SAVE()}).setFont(f_p2),
    		));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_directory_font", "Font directory paths") + "*",
    			"path_fonts",
    			new folderArrayBox(PREFERENCES.path_fonts, function() /*=>*/ {return PREF_SAVE()}).setFont(f_p2),
    		));
    		
    		ds_list_add(pref_global, new Setting_Item_Pref(
    			__txt("pref_directory_welcome", "Welcome file directory paths") + "*",
    			"path_welcome",
    			new folderArrayBox(PREFERENCES.path_welcome, function() /*=>*/ {return PREF_SAVE()}).setFont(f_p2),
    		));
    	
    	ds_list_add(pref_global, __txt("Libraries"));
    	
    		ds_list_add(pref_global, new Setting_Item_Pref_Lib( "ImageMagick", "magick"  ));
    		ds_list_add(pref_global, new Setting_Item_Pref_Lib( "Webp",        "webpmux" ));
    		// ds_list_add(pref_global, new Setting_Item_Pref_Lib( "Gifski" ));
    		ds_list_add(pref_global, new Setting_Item_Pref_Lib( "FFmpeg" ));
    		
    	}
	    	
    	ds_list_add(pref_global, __txt("Cleanups"));
    		
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_recents", "Recents"),
    			button(function() /*=>*/ { file_delete_safe(DIRECTORY + "recent.json"); }).setText($"Clear Recent Files"),
    		));
    		
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_temp", "Temp File"),
    			button(function() /*=>*/ { directory_clear(TEMPDIR); }).setText($"Clear Temp Folder"),
    		));
    		
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_theme", "Autosaves"),
    			button(function() /*=>*/ { directory_destroy(DIRECTORY + "Autosave"); }).setText($"Clear Autosaves"),
    		));
    	
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_theme", "Caches"),
    			button(function() /*=>*/ { directory_destroy(DIRECTORY + "Cache"); 
    			               directory_destroy(DIRECTORY + "font_cache"); }).setText($"Clear Caches"),
    		));
    	
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_collection", "Default Collections"),
    			button(function() /*=>*/ { clearDefaultCollection(); }).setText($"Clear Default Collections"),
    		));
    	
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_theme", "Default Theme"),
    			button(function() /*=>*/ { directory_destroy(DIRECTORY + "Themes/default"); file_delete_safe(DIRECTORY + "Themes/version"); })
    				.setText($"Clear Default Theme"),
    		));
    		
    		ds_list_add(pref_global, new Setting_Item(
    			__txt("pref_clear_nodes", "Default Nodes"),
    			button(function() /*=>*/ { directory_destroy(DIRECTORY + "Nodes/Internal"); file_delete_safe(DIRECTORY + "Nodes/version"); })
    				.setText($"Clear Nodes"),
    		));
    		
    #endregion
    
    #region Language
    	locale_manager = "Locale Manager...";
    	
    	var _localLink = "https://gist.githubusercontent.com/Ttanasart-pt/abe375c929fe8eb7e8463a66c3bde389/raw/locale";
    	asyncCall(http_get(_localLink), function(param, data) /*=>*/ {
			var sta = data[? "status"];
			var res = data[? "result"];
    		
    		var _arr = json_try_parse(res, -1);
    		if(!is_array(_arr) || array_empty(_arr)) return;
    		
    		array_delete(locals, array_length(locals) - 2, 2);
    		array_push(locals, -1);
    		
    		for( var i = 0, n = array_length(_arr); i < n; i++ ) {
    			var _lc = _arr[i];
    			var _mt = struct_try_get(_lc, "meta", "");
    			var _sc = new scrollItem(_lc.language, THEME.globe).setTooltip(_lc.link);
    			_sc.data = _lc;
    			
    			array_push(locals, _sc);
    		}
    		
    		array_push(locals, -1, locale_manager);
    	});
    	
    	locals = [];
		var f = file_find_first(DIRECTORY + "Locale/*", fa_directory);
		while(f != "") {
			if(directory_exists(DIRECTORY + "Locale/" + f)) { if(f != "_extend") array_push(locals, f); }
			f = file_find_next();
		}
		file_find_close();
		array_push(locals, -1, locale_manager);
		
		item_locale = new Setting_Item_Pref(
			__txt("pref_interface_language", "Interface Language") + "*",
			"local",
			new scrollBox(locals, function(_idx) /*=>*/ { 
				var _l = array_safe_get(locals, _idx, "en");
				
				if(_l == locale_manager) {
					dialogPanelCall(new Panel_Locale_Manager());
					return;
				}
				
				if(is_string(_l)) {
					prefSet("local", _l, true); 
					return;
				}
				
				if(is_struct(_l)) {
					var _url = struct_try_get(_l.data, "link", "");
					if(_url != "") URL_open(_url);
				}
			}, false)
		);
    #endregion
    
    #region Interface
    	pref_appr = ds_list_create();
    	
    	ds_list_add(pref_appr, __txt("Interface")); // Interface
    	
    		PREFERENCES._display_scaling = PREFERENCES.display_scaling;
    		ds_list_add(pref_appr, new Setting_Item(
    			__txt("pref_gui_scaling", "GUI scaling") + "*",
    			slider(.5, 4, .01, function(val) /*=>*/ { 
    				PREFERENCES._display_scaling = val; 
    				resetScale(PREFERENCES._display_scaling, true);
    				should_restart = true;
    				setPanel(); 
    			}, 
    			function(   ) /*=>*/ { 
    				PREFERENCES._display_scaling = max(PREFERENCES._display_scaling, .5);
    				resetScale(PREFERENCES._display_scaling, true); 
    				should_restart = true;
    				setPanel();
    			}),
    			
    			function(   ) /*=>*/ {return PREFERENCES._display_scaling},
    			function(val) /*=>*/ {
    				PREFERENCES._display_scaling = val;
    				resetScale(PREFERENCES._display_scaling, true); 
    				should_restart = true;
    				setPanel();
    			},
    			1,
    		).setKey("ui_scale"));
    		
    		ds_list_add(pref_appr, new Setting_Item(
    			__txt("pref_ui_text_scaling", "Text scale") + "*",
    			slider(.5,4,.01, function(v) /*=>*/ { PREFERENCES.text_scaling = v;                   should_restart = true; loadFonts(); setPanel(); }, 
    			function( ) /*=>*/ { PREFERENCES.text_scaling = clamp(PREFERENCES.text_scaling,.5,4); should_restart = true; loadFonts(); setPanel(); }),
    			function( ) /*=>*/   {return PREFERENCES.text_scaling},
    			function(v) /*=>*/ { PREFERENCES.text_scaling = clamp(v,.5,4); should_restart = true; loadFonts(); setPanel(); },
    			1,
    		).setKey("text_scaling"));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_frame_rate", "UI frame rate"),
    			"ui_framerate",
    			textBox_Number(function(str) /*=>*/ {return prefSet("ui_framerate", round(real(str)))})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_frame_rate", "UI inactive frame rate"),
    			"ui_framerate_non_focus",
    			textBox_Number(function(str) /*=>*/ {return prefSet("ui_framerate_non_focus", round(real(str)))})
    		));
    		
    		ds_list_add(pref_appr, item_locale);
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_font", "Overwrite UI font") + "*",
    			"font_overwrite",
    			textBox_Text(function(txt) /*=>*/ {return prefSet("font_overwrite", txt, true)})
    				.setSideButton(button(function() /*=>*/ { 
    					var _pext = "Font Files (.ttf, .otf)|*.ttf;*.otf";
    					get_open_filename_compat(_pext, "", undefined, undefined, function(_path) /*=>*/ {
    						PREFERENCES.font_overwrite = _path;
    						PREF_SAVE(); 
    					});
    				}, THEME.button_path_icon))
    				.setFont(f_p2).setEmpty()
    		));
    		
    		if(OS == os_windows) 
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_native_file_selector", "Use native file selector"),
    			"use_native_file_browser",
    			new checkBox(function() /*=>*/ {return prefToggle("use_native_file_browser")})
    		));
    		
    		if(IS_PATREON)
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_supporter_icon", "Show supporter icon"),
    			"show_supporter_icon",
    			new checkBox(function() /*=>*/ {return prefToggle("show_supporter_icon")})
    		));
    	
    	ds_list_add(pref_appr, __txt("Window")); // Window
    	
    		if(OS == os_windows) 
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_multi_window", "Multi windows") + "*",
    			"window_multi",
    			new checkBox(function() /*=>*/ {return prefToggle("window_multi", false, true)})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_fix_window_size", "Fix Window size on start"),
    			"window_fix",
    			new checkBox(function() /*=>*/ {return prefToggle("window_fix")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_fix_width", "Fix Width"),
    			"window_fix_width",
    			textBox_Number(function(str) /*=>*/ {return prefSet("window_fix_width", max(1, round(real(str))))})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_fix_height", "Fix Height"),
    			"window_fix_height",
    			textBox_Number(function(str) /*=>*/ {return prefSet("window_fix_height", max(1, round(real(str))))})
    		));
    	
    	ds_list_add(pref_appr, __txt("Menu")); // Menu
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_use_pie", "Use pie menu"),
    			"menu_use_pie",
    			new checkBox(function() /*=>*/ {return prefToggle("menu_use_pie")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_ui_hotkey_use_pie", "Use pie menu for hotkey conflict."),
    			"hotkey_use_pie",
    			new checkBox(function() /*=>*/ {return prefToggle("hotkey_use_pie")})
    		));
    		
    	ds_list_add(pref_appr, __txt("Menu Bar")); // Menubar
    	
    		if(OS == os_windows) 
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_windows_control", "Right align window controls."),
    			"panel_menu_right_control",
    			new checkBox(function() /*=>*/ {return prefToggle("panel_menu_right_control")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_menu_draw_bg", "Draw Background"),
    			"panel_menu_draw_bg",
    			new checkBox(function() /*=>*/ {return prefToggle("panel_menu_draw_bg")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_menu_profile", "Show online account."),
    			"panel_menu_show_profile",
    			new checkBox(function() /*=>*/ {return prefToggle("panel_menu_show_profile")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_check_update", "Check for update on start."),
    			"check_update",
    			new checkBox(function() /*=>*/ {return prefToggle("check_update")})
    		));
    		
    	ds_list_add(pref_appr, __txt("Graph")); // Graph
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_reset_panel", "Reset view on display refresh."),
    			"panel_reset_view_on_display_refresh",
    			new checkBox(function() /*=>*/ {return prefToggle("panel_reset_view_on_display_refresh")})
    		));
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_add_node_remember", "Remember add node position"),
    			"add_node_remember",
    			new checkBox(function() /*=>*/ {return prefToggle("add_node_remember")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_graph_group_in_tab", "Open group in new tab"),
    			"graph_open_group_in_tab",
    			new checkBox(function() /*=>*/ {return prefToggle("graph_open_group_in_tab")})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_graph_zoom_smoothing", "Graph zoom smoothing"),
    			"graph_zoom_smoooth",
    			textBox_Number(function(str) /*=>*/ {return prefSet("graph_zoom_smoooth", max(1, round(real(str))))})
    		));
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_graph_path_preview_res", "Path preview sampling"),
    			"graph_path_preview_resolution",
    			textBox_Number(function(str) /*=>*/ {return prefSet("graph_path_preview_resolution", max(1, round(real(str))))})
    		));
    		
			ds_list_add(pref_appr, new Setting_Item_Pref(
				__txt("pref_node_add_select", "Select node on add"),
				"node_add_select",
				new checkBox(function() /*=>*/ {return prefToggle("node_add_select")})
			));
		
			ds_list_add(pref_appr, new Setting_Item_Pref(
				__txt("pref_graph_paste_inline", "Paste node directly inside inline group."),
				"panel_graph_paste_inline",
				new checkBox(function() /*=>*/ {return prefToggle("panel_graph_paste_inline")})
			));
		
    	ds_list_add(pref_appr, __txt("Preview")); // Preview
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_preview_show_real_fps", "Show real fps"),
    			"panel_preview_show_real_fps",
    			new checkBox(function() /*=>*/ {return prefToggle("panel_preview_show_real_fps")})
    		));
    		
    	ds_list_add(pref_appr, __txt("Inspector")); // Inspector
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_inspector_focus_on_double_click", "Focus on double click"),
    			"inspector_focus_on_double_click",
    			new checkBox(function() /*=>*/ {return prefToggle("inspector_focus_on_double_click")})
    		));
    		
    	ds_list_add(pref_appr, __txt("Collection")); // Collection
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_collection_preview_speed", "Collection preview speed"),
    			"collection_preview_speed",
    			textBox_Number(function(str) /*=>*/ {return prefSet("collection_preview_speed", max(1, round(real(str))))})
    		));
    		
    	ds_list_add(pref_appr, __txt("Notification")); // Notification
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_warning_notification_time", "Warning notification time"),
    			"notification_time",
    			textBox_Number(function(str) /*=>*/ {return prefSet("notification_time", max(0, round(real(str))))})
    		));
    		
    	ds_list_add(pref_appr, __txt("Text Area")); // Text area
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_incremental", "Increment Buttons"),
    			"textbox_incremental",
    			new checkBox(function() /*=>*/ {return prefToggle("textbox_incremental")})
    		));
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_textbox_slide_speed", "Textbox sliding speed"),
    			"textbox_slide_speed",
    			textBox_Number(function(str) /*=>*/ {return prefSet("textbox_slide_speed", round(real(str)))})
    		));
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_autocomplete_delay", "Code Autocomplete delay"),
    			"widget_autocomplete_delay",
    			textBox_Number(function(str) /*=>*/ {return prefSet("widget_autocomplete_delay", round(real(str)))})
    		));
    	
    	if(IS_PATREON) {
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_textbox_shake", "Textbox shake"),
    			"textbox_shake",
    			textBox_Number(function(str) /*=>*/ {return prefSet("textbox_shake", real(str))})
    		).patreon());
    		
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_textbox_particles", "Textbox particles"),
    			"textbox_particle",
    			textBox_Number(function(str) /*=>*/ {return prefSet("textbox_particle", round(real(str)))})
    		).patreon());
    		
    	}
    	
    	ds_list_add(pref_appr, __txt("Checkbox")); // Checkbox
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_checkbox_label", "Checkbox Label"),
    			"checkbox_label",
    			new checkBox(function() /*=>*/ {return prefToggle("checkbox_label")})
    		));
    	
    	ds_list_add(pref_appr, __txt("Curve Box")); // Curvebox
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_curvebox_full", "Expands to full width"),
    			"curvebox_full_width",
    			new checkBox(function() /*=>*/ {return prefToggle("curvebox_full_width")})
    		));
    	
    		ds_list_add(pref_appr, new Setting_Item_Pref(
    			__txt("pref_widget_curvebox_height", "Default curvebox height"),
    			"curvebox_default_height",
    			textBox_Number(function(str) /*=>*/ {return prefSet("curvebox_default_height", round(real(str)))})
    		));
    	
    #endregion
    
    #region Node
    	pref_node = ds_list_create();
	
		ds_list_add(pref_node, __txt("Rendering"));
			
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_render_max_time", "Max render time per frame"),
				"render_max_time",
				textBox_Number(function(val) /*=>*/ {return prefSet("render_max_time", val)})
			));
			
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_export_max_sped", "Ignore framerate when exporting."),
				"export_max_speed",
				new checkBox(function() /*=>*/ {return prefToggle("export_max_speed")})
			));
				
		ds_list_add(pref_node, __txt("Defaults"));
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_node_height", "Default node height"),
				"node_def_height",
				textBox_Number(function(val) /*=>*/ {return prefSet("node_def_height", val)})
			));
			
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_node_param_width", "Default param width"),
				"node_param_width",
				textBox_Number(function(val) /*=>*/ {return prefSet("node_param_width", val)})
			));
			
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_node_dim_unit", "Default value unit"),
				"node_def_dim_unit",
				new scrollBox([ "Pixel", "Fraction / Global" ], function(val) /*=>*/ {return prefSet("node_def_dim_unit", val)})
			));
				
		ds_list_add(pref_node, __txt("Display"));
		
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_node_param_show", "Show parameter on new node"),
				"node_param_show",
				new checkBox(function() /*=>*/ {return prefToggle("node_param_show")})
			));
			
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_node_3d_preview", "3D Preview resolution"),
				"node_3d_preview_size",
				textBox_Number(function(val) /*=>*/ {return prefSet("node_3d_preview_size", clamp(val, 16, 1024))})
			));
		
		ds_list_add(pref_node, __txt("Files"));
		
			ds_list_add(pref_node, new Setting_Item_Pref(
				__txt("pref_file_watcher_delay", "File watcher delay (s)"),
				"file_watcher_delay",
				textBox_Number(function(val) /*=>*/ {return prefSet("file_watcher_delay", val)})
			));
			
    #endregion
    
    #region Theme
    
    	////- =Themes
    	
    	function overrideParam(k, v) {
    		var dirr  = $"{DIRECTORY}Themes/{PREFERENCES.theme}";
    		var oPath = $"{dirr}/parameters_override.json";
    		var oData = json_load_struct(oPath, {});
    		
    		if(v == undefined)
    			struct_remove_safe(oData, k);
    		else oData[$ k] = v;
    		
    		json_save_struct(oPath, oData);
    		loadColor(PREFERENCES.theme);
    	}
    	
    	themes = [];
    	themeCurrent = noone;
    	
    	var f = file_find_first(DIRECTORY + "Themes/*", fa_directory);
    	while(f != "") {
    		var _file = f;
    		var _path = $"{DIRECTORY}Themes/{f}";
    		f = file_find_next();
    		
    		if(string_starts_with(_file, "__")) continue;
    		if(!directory_exists(_path))        continue;
    		
    		var _metaPath = $"{_path}/meta.json";
    		
    		if(!file_exists_empty(_metaPath)) {
    			var _item = new scrollItem(_file, THEME.circle, 0, COLORS._main_accent)
    							.setTooltip("Theme made for earlier version.")
    			array_push(themes, _item);
    			continue;
    		} 
    		
    		var _meta = json_load_struct(_metaPath);
    		    _meta.file = _file;
    		    
    		var _item = new scrollItem(_meta.name, _meta.version >= VERSION? noone : THEME.circle, 0, COLORS._main_accent);
    		    _item.data = _meta;
    		
    		if(PREFERENCES.theme == _file) themeCurrent = _meta;
    		
    		if(_meta.version < VERSION) _item.setTooltip("Theme made for earlier version.").setSpriteScale();
    		array_push(themes, _item);
    	}
    	file_find_close();
    	
    	sb_theme = new scrollBox(themes, function(index) { 
    		var dat = themes[index].data;
    		var thm = dat.file;
    		if(PREFERENCES.theme == thm) return;
    		
    		themeCurrent      = dat;
    		PREFERENCES.theme = thm;
    		should_restart    = true;
    		PREF_SAVE();
    		
    		__initTheme();
    		loadFonts();
    		setPanel();
    		
    	}, false);
    	sb_theme.font  = f_p2;
    	sb_theme.align = fa_left;
    	
    	tb_override = textBox_Text(function(v) /*=>*/ { PREFERENCES.theme_override = v; loadColor(PREFERENCES.theme); should_restart = true; PREF_SAVE(); })
    	font_override_sb      = new fontScrollBox(function(v) /*=>*/ { PREFERENCES.font_overwrite = v;      should_restart = true; PREF_SAVE(); });
    	font_override_sb_bold = new fontScrollBox(function(v) /*=>*/ { PREFERENCES.font_overwrite_bold = v; should_restart = true; PREF_SAVE(); });
    	font_override_sb_code = new fontScrollBox(function(v) /*=>*/ { PREFERENCES.font_overwrite_code = v; should_restart = true; PREF_SAVE(); });
    	
    	theme_settings  = [
    		[ 
    			"pref", 
				__txt("pref_theme_unpack", "Unpacked"),
	    		new checkBox(function() /*=>*/ {return prefToggle("theme_load_unpack")}),
	    		"theme_load_unpack",
	    		true, 
    		],
    		[
    			"pref", 
				__txt("pref_theme_bool", "Boolean Style"),
	    		new scrollBox([ "Slider", "Checkbox" ], function(i) /*=>*/ {return prefSet("theme_boolean", i)}),
	    		"theme_boolean",
	    		0 
    		],
    		[
    			"pref", 
				__txt("pref_theme_panel_border_accent", "Accent Border"),
	    		new checkBox(function() /*=>*/ {return prefToggle("panel_outline_accent")}),
	    		"panel_outline_accent",
	    		true 
    		],
    		[
    			"pref", 
				__txt("pref_theme_tab_expands", "Expands Tabs"),
	    		new checkBox(function() /*=>*/ {return prefToggle("panel_tab_expands")}),
	    		"panel_tab_expands",
	    		false 
    		],
    		[
    			"pref", 
				__txt("pref_theme_menu_bg", "Draw Menu BG"),
	    		new checkBox(function() /*=>*/ {return prefToggle("panel_menu_draw_bg")}),
	    		"panel_menu_draw_bg",
	    		true 
    		],
    		
    		-1, 
    		
    		[
    			"theme", 
				__txt("Easing"),
	    		textBox_Text(function(t) /*=>*/ {return overrideParam("easing", t)}),
	    		"easing",
    		],
    		
    		[
    			"theme", 
				__txt("Easing Duration"),
	    		textBox_Number(function(t) /*=>*/ {return overrideParam("ease_duration", t)}),
	    		"ease_duration",
    		],
    		
    		[
    			"theme", 
				__txt("Toolbar Padding"),
	    		textBox_Number(function(t) /*=>*/ {return overrideParam("panel_toolbar_padding", t)}),
	    		"panel_toolbar_padding",
    		],
    		
		]
    	
    	sp_theme = new scrollPane(panel_width, panel_height - ui(40), function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		
    		var _hover = sp_theme.hover;
    		var _focus = sp_theme.active;
    		var  ww    = sp_theme.surface_w;
    		var  hh    = sp_theme.surface_h;
    		var _rx    = x + sp_theme.x;
    		var _ry    = y + sp_theme.y;
    		
    		var bb = THEME.button_hide_fill;
    		var br = THEME.refresh_16;
    		
    		var hh  = ui(8);
    		    _y += ui(8);
    		
    		var _h = ui(24);
    		if(buttonInstant(bb, ww - _h, _y, _h, _h, _m, _hover, _focus, __txt("Reset colors"), br) == 2) {
    			var path = $"{DIRECTORY}Themes/{PREFERENCES.theme}/{PREFERENCES.theme_override}.json";
    			if(file_exists_empty(path)) file_delete(path);
    			loadColor(PREFERENCES.theme);
    		}
    		
    		var _wdw  = ui(128);
    		var _wpar = new widgetParam(ww - _h - ui(4) - _wdw, _y, _wdw, _h, 0, _m, _rx, _ry)
    			.setFont(f_p3).setFocusHover(_focus, _hover);
    		
    		var thName = themeCurrent == noone? PREFERENCES.theme : themeCurrent.name;
    		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    		draw_text_add(ui(8), _y + _h / 2, __txt("Theme"));
    		sb_theme.drawParam(_wpar.setData(thName));
    		_y += _h + ui(8);
    		hh += _h + ui(8);
    		
    		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    		draw_text_add(ui(8), _y + _h / 2, __txt("Variant"));
    		tb_override.drawParam(_wpar.setY(_y).setData(PREFERENCES.theme_override));
    		_y += _h + ui(8);
    		hh += _h + ui(8);
    		
    		// Metadata box
    		
    		_y += ui(4);
    		hh += ui(4);
    		
    		var _mh = themeCurrent == noone? ui(16) : ui(8 + 4 + 20 * 4);
    		draw_sprite_stretched_ext(THEME.ui_panel_bg, 1, 0, _y, ww, _mh, COLORS._main_icon_light);
    		
    		if(themeCurrent) {
    			var _yy = _y + ui(8);
    			draw_set_text(f_p3, fa_left, fa_top, COLORS._main_text_sub);
    			draw_text_add(ui(16), _yy, __txt("Name"));
    			
    			draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text);
    			draw_text_add(ww - ui(16), _yy, themeCurrent.name);
    			
    			_yy += ui(20);
    			draw_set_text(f_p3, fa_left, fa_top, COLORS._main_text_sub);
    			draw_text_add(ui(16), _yy, __txt("Author"));
    			
    			draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text);
    			draw_text_add(ww - ui(16), _yy, themeCurrent.author);
    			
    			_yy += ui(20);
    			draw_set_text(f_p3, fa_left, fa_top, COLORS._main_text_sub);
    			draw_text_add(ui(16), _yy, __txt("Version"));
    			
    			draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text);
    			draw_text_add(ww - ui(16), _yy, themeCurrent.version);
    			
    			_yy += ui(20);
    			draw_set_text(f_p3, fa_left, fa_top, COLORS._main_text_sub);
    			draw_text_add(ui(16), _yy, __txt("Dependency"));
    			
    			var _d = struct_try_get(themeCurrent, "dependency", "none");
    			draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text);
    			draw_text_add(ww - ui(16), _yy, _d);
    		}
    		
    		_y += _mh + ui(8+4);
    		hh += _mh + ui(8+4);
    		
    		// Font override
    		
    		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    		draw_text_add(ui(8), _y + _h / 2, __txt("Font Override"));
    		
    		font_override_sb.drawParam(_wpar.setY(_y).setData(PREFERENCES.font_overwrite));
    		if(buttonInstant(bb, ww - _h, _y, _h, _h, _m, _hover, _focus, __txt("Reset"), br) == 2) {
    			PREFERENCES.font_overwrite = "";
    			should_restart = true; 
    			PREF_SAVE();
    		}
    		_y += _h + ui(8);
    		hh += _h + ui(8);
    		
    		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    		draw_text_add(ui(24), _y + _h / 2, __txt("Bold"));
    		
    		font_override_sb_bold.drawParam(_wpar.setY(_y).setData(PREFERENCES.font_overwrite_bold));
    		if(buttonInstant(bb, ww - _h, _y, _h, _h, _m, _hover, _focus, __txt("Reset"), br) == 2) {
    			PREFERENCES.font_overwrite_bold = "";
    			should_restart = true; 
    			PREF_SAVE();
    		}
    		_y += _h + ui(8);
    		hh += _h + ui(8);
    		
    		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    		draw_text_add(ui(24), _y + _h / 2, __txt("Code"));
    		
    		font_override_sb_bold.drawParam(_wpar.setY(_y).setData(PREFERENCES.font_overwrite_code));
    		if(buttonInstant(bb, ww - _h, _y, _h, _h, _m, _hover, _focus, __txt("Reset"), br) == 2) {
    			PREFERENCES.font_overwrite_code = "";
    			should_restart = true; 
    			PREF_SAVE();
    		}
    		_y += _h + ui(8);
    		hh += _h + ui(8);
    		
    		// Settings
    		
    		for( var i = 0, n = array_length(theme_settings); i < n; i++ ) {
    			var _theme = theme_settings[i];
    			if(_theme == -1) {
    				draw_set_color(COLORS.panel_separator);
    				draw_line_width(ui(4), _y, ww - ui(4), _y, ui(1));
    				
		    		_y += ui(8);
		    		hh += ui(8);
    				continue;
    			}
    			
    			var _type  = _theme[0];
    			var _name  = _theme[1];
    			var _widg  = _theme[2];
    			var _pref  = _theme[3];
    			
	    		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
	    		draw_text_add(ui(8), _y + _h / 2, _name);
	    		
	    		if(_type == "pref") {
    				var _defv  = _theme[4];
    				
		    		_widg.drawParam(_wpar.setY(_y).setData(PREFERENCES[$ _pref]));
		    		if(buttonInstant(bb, ww - _h, _y, _h, _h, _m, _hover, _focus, __txt("Reset"), br) == 2)
		    			prefSet(_pref, _defv);
		    			
	    		} else if(_type == "theme") {
	    			_widg.drawParam(_wpar.setY(_y).setData(THEME_VALUE[$ _pref]));
		    		if(buttonInstant(bb, ww - _h, _y, _h, _h, _m, _hover, _focus, __txt("Reset"), br) == 2)
		    			overrideParam(_pref, undefined);
		    			
	    			
	    		}
	    			
	    		_y += _h + ui(8); 
	    		hh += _h + ui(8);
    		}
    		
    		return hh;
    	});
    	
    	////- =Colors
    	
    	color_selector_key = noone;
    	
    	color_selector_edit = noone;
    	tb_color_key_edit   = textBox_Text(function(t) /*=>*/ {
    		if(color_selector_edit == noone) return;
    		
    		var _v = _loadColorStringParse(t);
    		COLORS_KEYS.define[$ color_selector_edit] = _v;
    		COLORS[$ color_selector_edit] = _loadColorString(_v);
    		overrideColor(color_selector_edit, _v);
    		
    		color_selector_edit = noone;
    	}).setFont(f_p3);
    	
    	sp_theme_colors = new scrollPane(panel_width, panel_height - ui(40), function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		var ww   = sp_theme_colors.surface_w;
    		var hh	 = 0;
    		
    		var _hover = sp_theme_colors.hover;
    		var _focus = sp_theme_colors.active;
    		
    		var x1	 = sp_theme_colors.surface_w;
    		var yy	 = _y + ui(8);
    		var padx = ui(0);
    		var pady = ui(6);
    		var th   = line_get_height(font);
    		var ind	 = 0;
    		
    		var cp = ui(0)
    		var cw = ui(100);
    		var ch = th - cp * 2;
    		var cx = x1 - cw - padx - ui(24 + 8);
    		var category = "", cat;
    		
    		var group_labels = [];
    		var sectH = ui(24);
    		var lbh   = sectH + ui(8 + 4);
    		var sect  = [];
    		var psect = "";
    		
    		var _search_text = string_lower(search_text);
    		
    		for( var i = 0, n = array_length(global.palette_keys); i < n; i++ ) {
    			var key = global.palette_keys[i];
    			var val = CDEF[$ key];
    			if(_search_text != "" && string_pos(_search_text, string_lower(key)) == 0) continue;
    			
    			var cat = "global";
    			
    			if(cat != category) {
    				category = cat;
    				
    				var _sect = string_title(category);
    				var _coll = struct_try_get(collapsed, cat, 0);
    				
    				array_push(sect, [ _sect, sp_theme_colors, hh + ui(12), yy ]);
    				array_push(group_labels, { y: yy, text: _sect, key: cat });
    				
    				if(yy >= 0 && section_current == "") section_current = psect;
    				psect = _sect;
    				
    				yy += sectH + ui(!_coll * 4 + 4);
    				hh += sectH + ui(!_coll * 4 + 4);
    				ind = 0;
    			}
    			
    			if(struct_try_get(collapsed, cat, 0)) continue;
    			
    			if(ind % 2) draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, padx, yy - pady, ww - padx * 2, th + pady * 2, COLORS.dialog_preference_prop_bg, .75);
    					
    			var keyStr = string_title(key);
    			
    			draw_set_text(font, fa_left, fa_center, COLORS._main_text);
    			draw_text_add(ui(32), yy + th / 2, keyStr);
    			
    			var b = buttonInstant(THEME.button_def, cx, yy + cp, cw, ch, _m, _hover, _focus);
    			draw_sprite_stretched_ext(THEME.palette_mask, 1, cx + ui(2), yy + ui(2), cw - ui(4), ch - ui(4), val, 1);
    			
    			if(b) sp_theme_colors.hover_content = true;
    			if(b == 2) {
    				color_selector_key = key;
    				
    				colorSelectorCall(val, function(c) /*=>*/ { 
						CDEF[$ color_selector_key] = c; 
						overrideColor(color_selector_key, c); 
						refreshThemePalette(); 
					});
    			}
    			
    			var _bs = ui(24);
    			var _bx = x1 - padx - ui(4) - _bs;
    			var _by = yy + th / 2 - _bs / 2;
    				
    			if(struct_has(COLORS_OVERRIDE, key)) {
    				if(buttonInstant(THEME.button_hide_fill, _bx, _by, _bs, _bs, _m, _hover, _focus, __txt("Reset"), THEME.refresh_16) == 2) {
    					CDEF[$ key] = color_from_rgb(COLORS_DEF.colors[$ key]);
    					overrideColorRemove(key);
    					refreshThemePalette();
    				}
    			} else
    				draw_sprite_ui(THEME.refresh_16, 0, _bx + _bs / 2, _by + _bs / 2, 1, 1, 0, COLORS._main_icon_dark);
    			
    			yy += th + pady * 2;
    			hh += th + pady * 2;
    			ind++;
    		}
    		
    		for( var i = 0, n = array_length(COLOR_KEY_ARRAY); i < n; i++ ) {
    			var key = COLOR_KEY_ARRAY[i];
    			var val = COLORS[$ key];
    			
    			if(_search_text != "" && string_pos(_search_text, string_lower(key)) == 0) continue;
    			if(is_array(val)) continue;
    			
    			var spl = string_splice(key, "_");
    			var cat = spl[0] == ""? spl[1] : spl[0];
    			
    			if(cat != category) {
    				category = cat;
    				var _sect = string_title(category);
    				var _coll = struct_try_get(collapsed, cat, 0);
    				
    				array_push(sect, [ _sect, sp_theme_colors, hh + ui(12) ]);
    				array_push(group_labels, { y: yy, text: _sect, key: cat });
    				
    				if(yy >= 0 && section_current == "") section_current = psect;
    				psect = _sect;
    				
    				yy += sectH + ui(!_coll * 4 + 4);
    				hh += sectH + ui(!_coll * 4 + 4);
    				ind = 0;
    			}
    		
    			if(struct_try_get(collapsed, cat, 0)) continue;
    			
    			if(ind % 2) draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, padx, yy - pady, ww - padx * 2, th + pady * 2, COLORS.dialog_preference_prop_bg, .75);
    					
    			var keyStr = string_replace_all(key, "_", " ");
    			    keyStr = string_replace(keyStr, cat + " ", "");
    			    keyStr = string_title(keyStr);
    			
    			var cy = yy + th / 2;
    			
    			draw_set_text(font, fa_left, fa_center, COLORS._main_text);
    			draw_text_add(ui(32), cy, keyStr);
    			
    			var _dx1 = cx - ui(4);
    			var _dx0 = _dx1 - ui(16);
    			var _dy0 = cy - ui(12);
    			var _dy1 = cy + ui(12);
    			
    			if(struct_has(COLORS_KEYS.define, key)) {
    				var _def_key = COLORS_KEYS.define[$ key];
    				
    				draw_set_text(f_p3, fa_right, fa_center, COLORS._main_text_sub);
    				draw_text_add(cx - ui(8), cy, _def_key);
    				
    				_dx0 = _dx1 - ui(8) - string_width(_def_key);
    			}
    			
    			if(color_selector_edit == key) {
    				var _tbw = ui(128)
    				var _tbh = ui(24)
    				tb_color_key_edit.setFocusHover(_focus, _hover);
    				tb_color_key_edit.draw(_dx1 - _tbw, cy - _tbh / 2, _tbw, _tbh, COLORS_KEYS.define[$ key], _m)
    				
    			} else {
    				if(pHOVER && point_in_rectangle(_m[0], _m[1], _dx0, _dy0, _dx1, _dy1)) {
    					draw_sprite_stretched_ext(THEME.button_hide, 1, _dx0, _dy0, _dx1 - _dx0, _dy1 - _dy0);
    					if(mouse_lpress(_focus)) {
    						color_selector_edit = key;
    						tb_color_key_edit.activate(COLORS_KEYS.define[$ key]);
    					}
    				}
    			}
    			
    			var b = buttonInstant(THEME.button_def, cx, yy + cp, cw, ch, _m, _hover, _focus);
    			draw_sprite_stretched_ext(THEME.palette_mask, 1, cx + ui(2), yy + ui(2), cw - ui(4), ch - ui(4), val, 1);
    			
    			if(b) sp_theme_colors.hover_content = true;
    			if(b == 2) {
    				color_selector_key = key;
    				
    				colorSelectorCall(val, function(c) /*=>*/ { 
						COLORS_KEYS.define[$ color_selector_key] = c;
						COLORS[$ color_selector_key] = c; 
						overrideColor(color_selector_key, c); 
					});
    			}
    			
    			var _bs = ui(24);
    			var _bx = x1 - padx - ui(4) - _bs;
    			var _by = cy - _bs / 2;
    				
    			if(struct_has(COLORS_OVERRIDE, key)) {
    				if(buttonInstant(THEME.button_hide_fill, _bx, _by, _bs, _bs, _m, _hover, _focus, __txt("Reset"), THEME.refresh_16) == 2) {
    					var _v = COLORS_DEF.define[$ key];
    					
    					COLORS_KEYS.define[$ key] = _v;
    					COLORS[$ key] = _loadColorString(_v);
    					overrideColorRemove(key);
    				}
    			} else
    				draw_sprite_ui(THEME.refresh_16, 0, _bx + _bs / 2, _by + _bs / 2, 1, 1, 0, COLORS._main_icon_dark);
    			
    			yy += th + pady * 2;
    			hh += th + pady * 2;
    			ind++;
    		}
    		
    		#region ------------ section label ------------
    			var len = array_length(group_labels);
    			if(len) {
    				draw_set_color(COLORS.panel_bg_clear_inner);
    				draw_rectangle(0, 0, ww, lbh, false);
    			}
    			
    			var _cAll = 0;
    			
    			for( var i = 0; i < len; i++ ) {
    				var lb = group_labels[i];
    				var _name = lb.text;
    				var _key  = lb.key;
    				var _coll = struct_try_get(collapsed, _key, 0);
    				
    				var _yy = max(lb.y, i == len - 1? ui(8) : min(ui(8), group_labels[i + 1].y - ui(32)));
    				var _hv = _hover && point_in_rectangle(_m[0], _m[1], 0, _yy, ww, _yy + sectH);
    				
            		draw_sprite_stretched_ext(THEME.section_separator, 0, padx, _yy, ww - padx * 2, sectH, _hv? COLORS.section_hover : COLORS.section_bg);
                	if(!_coll) draw_sprite_stretched_ext(THEME.section_separator, 2, padx, _yy, ww - padx * 2, sectH, COLORS.section_selected);
                	if(_hv)    draw_sprite_stretched_ext(THEME.section_separator, 1, padx, _yy, ww - padx * 2, sectH, COLORS.section_hover);
                	
    				if(_hv && _focus) {
                    	if(DOUBLE_CLICK) {
                    		_cAll = _coll? -1 : 1;
                    		
                    	} else if(mouse_lpress()) {
                        	if(_coll) struct_set(collapsed, _key, 0);
                        	else      struct_set(collapsed, _key, 1);
                        }
                    }
                        
    				draw_sprite_ui(THEME.arrow, _coll? 0 : 3, padx + ui(16), _yy + sectH / 2, 1, 1, 0, COLORS._main_text_sub, 1);    
    				
    				draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    				draw_text_add(padx + ui(28), _yy + sectH / 2, _name);
    			}
    			
    				 if(_cAll ==  1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 0); } 
    			else if(_cAll == -1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 1); }
    			
    			sections[page_current] = sect;
    		#endregion
    		
    		return hh + ui(16);
    	});
    	
    	function overrideColor(key, val) {
    		var path = $"{DIRECTORY}Themes/{PREFERENCES.theme}/{PREFERENCES.theme_override}.json";
    		var json = file_exists_empty(path)? json_load_struct(path) : {};
    		
    		json[$ key] = val;
    		COLORS_OVERRIDE[$ key] = val;
    		
    		json_save_struct(path, json, true);
    	}
    	
    	function overrideColorRemove(key) {
    		var path = $"{DIRECTORY}Themes/{PREFERENCES.theme}/{PREFERENCES.theme_override}.json";
    		var json = file_exists_empty(path)? json_load_struct(path) : {};
    		
    		struct_remove(json, key);
    		struct_remove(COLORS_OVERRIDE, key);
    		
    		json_save_struct(path, json, true);
    	}
    	
    	////- =Sprites
    	
    	sprKeys = variable_struct_get_names(THEME);
    	array_sort(sprKeys, true);
    		
    	sp_theme_sprites = new scrollPane(panel_width, panel_height - ui(40), function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		
    		sections[page_current] = [];
    		var _hover = sp_theme_sprites.hover;
    		var _focus = sp_theme_sprites.active;
    		var _rx    = sp_theme_sprites.x;
    		var _ry    = sp_theme_sprites.y;
    		
    		var ww     = sp_theme_sprites.surface_w;
    		var hh     = sp_theme_sprites.surface_h;
    		
    		var _h   = ui(8);
    		    _y  += ui(8);
    		var hg   = ui(24);
    		var ind  = 0;
    		var padx = ui(0);
    		var pady = ui(4);
    		
    		var _search_text = string_lower(search_text);
    		
    		for( var i = 0, n = array_length(sprKeys); i < n; i++ ) {
    			var _key = sprKeys[i];
    			var _spr = THEME[$ _key];
    			if(_search_text != "" && string_pos(_search_text, string_lower(_key)) == 0) continue;
    			
    			var yc = _y + hg / 2;
    			if(ind % 2) draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, padx, _y - pady, ww - padx * 2, hg + pady * 2, COLORS.dialog_preference_prop_bg, .75);
    			
    			if(_y > -hg && _y < hh) {
    				draw_set_text(font, fa_left, fa_center, COLORS._main_text);
    				draw_text_add(ui(32), yc, _key);
    				
    				if(sprite_exists(_spr)) {
    					var _sw = sprite_get_width(_spr);
    					var _sh = sprite_get_height(_spr);
    					
    					var _ss = min(hg / _sh, ui(128) / _sw);
    					
    					var _ox = (sprite_get_xoffset(_spr) - _sw / 2) * _ss;
    					var _oy = (sprite_get_yoffset(_spr) - _sh / 2) * _ss;
    					
    					var _sx = ww / 2 + _ox;
    					var _sy = yc     + _oy;
    					
    					draw_sprite_ext(_spr, 0, _sx, _sy, _ss, _ss);
    					
    					draw_set_text(font, fa_left, fa_center, COLORS._main_text_sub);
    					draw_text_add(ww / 2 + ui(96), yc, $"{_sw}x{_sh} [{sprite_get_number(_spr)}]");
    				}
    			}
    			
    			ind++;
    			_y += hg + pady * 2;
    			_h += hg + pady * 2;
    		}
    		
    		return _h;
    	});
    	
    	////- =Fonts
    	
    	fontKeys = variable_struct_get_names(FONT_LIST);
    	array_sort(fontKeys, true);
    	
    	array_push_to_back(fontKeys, "code");
    	array_push_to_back(fontKeys, "f_sdf");
    	array_push_to_back(fontKeys, "f_sdf_medium");
    	
    	sp_theme_fonts = new scrollPane(panel_width, panel_height - ui(40), function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		
    		sections[page_current] = [];
    		var _hover = sp_theme_fonts.hover;
    		var _focus = sp_theme_fonts.active;
    		var _rx    = x + sp_theme_fonts.x;
    		var _ry    = y + sp_theme_fonts.y;
    		
    		var ww     = sp_theme_fonts.surface_w;
    		var hh     = sp_theme_fonts.surface_h;
    		
    		var _h   = ui(8);
    		    _y  += ui(8);
    		var hg   = ui(24);
    		var ind  = 0;
    		var padx = ui(0);
    		var pady = ui(4);
    		
    		var _search_text = string_lower(search_text);
    		
    		for( var i = 0, n = array_length(fontKeys); i < n; i++ ) {
    			var _key = fontKeys[i];
    			var _fnt = FONT_LIST[$ _key];
    			var _font = _fnt.font;
    			if(_search_text != "" && string_pos(_search_text, string_lower(_key)) == 0) continue;
    			
    			var hgg = font_exists(_font)? line_get_height(_font) : hg;
    			
    			var yc = _y + hgg / 2;
    			if(ind % 2) draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, padx, _y - pady, ww - padx * 2, hgg + pady * 2, COLORS.dialog_preference_prop_bg, .75);
    			
    			if(_y > -hgg && _y < hh) {
    				draw_set_text(font, fa_left, fa_center, COLORS._main_text);
    				draw_text_add(ui(32), yc, _key);
    				
    				if(font_exists(_font)) {
    					var _name = font_get_fontname(_font);
    					    _name = filename_name_only(_name);
    					
    					draw_set_text(_font, fa_right, fa_center, COLORS._main_text);
    					draw_text_add(ww - ui(16), yc, _name);
    				}
    			}
    			
    			ind++;
    			_y += hgg + pady * 2;
    			_h += hgg + pady * 2;
    		}
    		
    		return _h;
    	});
    	
    	////- =Resources tab
    	
    	theme_page      = 0;
    	theme_pages     = [
    	    sp_theme_colors,
            sp_theme_sprites,
            sp_theme_fonts,
	    ];
    	theme_page_name = [
    		$"Colors [{array_length(global.palette_keys) + array_length(COLOR_KEY_ARRAY)}]", 
    		$"Sprites [{array_length(sprKeys)}]", 
    		$"Fonts [{array_length(fontKeys)}]", 
    	];
    	tab_resources = new buttonGroup(theme_page_name, function(i) /*=>*/ { theme_page = i })
    						.setButton([ THEME.button_hide_left, THEME.button_hide_middle, THEME.button_hide_right ])
       						.setFont(f_p2, COLORS._main_text_sub);
    #endregion
    
    #region Hotkey
    	hk_init       = false;
    	hk_editing    = noone;
    	hk_edit_key   = noone;
    	hk_modifiers  = MOD_KEY.none;
    	
    	hotkeyContext = [];
    	hotkeyArray   = [];
    	hotkeyNames   = [];
    	
    	hotkey_focus           = noone;
    	hotkey_focus_highlight = noone;
    	hotkey_focus_high_bg   = 0;
    	hotkey_focus_index     = 0;
    	
    	keyboards_display = new KeyboardDisplay();
    	key_node_index    = [];
    	
    	hotkey_play   = find_hotkey("", "Play/Pause");
    	hotkey_resume = find_hotkey("", "Resume");
    	
		hk_general_list = [
			[ __txt("Spacebar Action"), new buttonGroup( [ "Stop", "Resume", "Other" ], 
				function(i) /*=>*/ {
					switch(i) {
						case 0 : hotkey_play.set(vk_space, MOD_KEY.none);
							     hotkey_resume.set(vk_space, MOD_KEY.shift); break;
						
						case 1 : hotkey_play.set(vk_space, MOD_KEY.shift);
							     hotkey_resume.set(vk_space, MOD_KEY.none);  break;
					}
					
					PREF_SAVE();
					
				} ), 
				function( ) /*=>*/ {
					if(hotkey_play.getKeyName()   == "Space") return 0;
					if(hotkey_resume.getKeyName() == "Space") return 1;
					return 2;
				},
				0,
			], 
			
			[ __txt("Force Close on Escape"), 
				new checkBox(function() /*=>*/ {return prefToggle("panel_force_on_escape")}), 
				function() /*=>*/ {return PREFERENCES.panel_force_on_escape},
				false,
			],
			
			[ __txt("panel_graph_group_require_shift", "Hold Shift to enter group"),
				new checkBox(function() /*=>*/ {return prefToggle("panel_graph_group_require_shift")}), 
				function() /*=>*/ {return PREFERENCES.panel_graph_group_require_shift},
				true,
			],
			
			[ __txt("pref_use_alt", "Use ALT for"),
				new buttonGroup(__txts([ "Pan", "Color Picker" ]), function(val) /*=>*/ {return prefSet("alt_picker", val)}),
				function() /*=>*/ {return PREFERENCES.alt_picker},
				1,
			],
			
			[ __txt("pref_pan_key", "Panning key"),
				new scrollBox([ "Middle Mouse", "Mouse 4", "Mouse 5" ], function(val) /*=>*/ {return prefSet("pan_mouse_key", val + 3)}),
    			function() /*=>*/ {return PREFERENCES.pan_mouse_key - 3},
    			0,
			],
			
		];
    	
    	function initHK() {
    		hk_init = true;
    		
    		hotkeyContext = [];
    		hotkeyArray   = [];
    		hotkeyNames   = [];
    		hotkeyKeyName = [];
    		
    		array_push(hotkeyContext, { context: -1, list: hk_general_list } );
    		array_push(hotkeyArray,   "Settings" );
    		
			var _names = [];
    		for( var i = 0, n = array_length(hk_general_list); i < n; i++ ) {
    			var _list = hk_general_list[i];
    			_names[i] = string_lower(_list[0]);
    		}
			array_push(hotkeyNames,   _names);
			array_push(hotkeyKeyName, []);
    		
    		var _graph_list = [];
    		
	    	for( var i = 0, n = array_length(HOTKEY_CONTEXT); i < n; i++ ) {
	    		var ctx  = HOTKEY_CONTEXT[i];
	    		if(ctx == "_") continue;
	    		
	    		var _title = ctx == 0? "Global" : ctx;
	    		    _title = string_replace_all(_title, "_", " ");
	    		    
			    if(string_starts_with(_title, "Node")) {
			    	array_push(key_node_index, ctx);
			    	continue;
			    }
			    
	    		var ll = HOTKEYS[$ ctx];
	    		
	    		if(_title == "GraphNode") {
	    			for( var j = 0, m = array_length(ll); j < m; j++ ) 
		    			array_push(_graph_list, ll[j]);
	    			
	    		} else {
		    		var _lst = [];
		    		for( var j = 0, m = array_length(ll); j < m; j++ ) 
		    			_lst[j] = ll[j];
		    		
		    		if(ctx == "Graph") _graph_list = _lst;
		    		
		    		array_push(hotkeyContext, { context: ctx, list: _lst });
		    		array_push(hotkeyArray, _title);
	    		}
	    		
	    		array_sort(_lst, function(s1, s2) /*=>*/ {return string_compare(s1.name, s2.name)});
	    		
	    		if(_title == "Graph") {
	    			array_push(hotkeyContext, { list: GRAPH_ADD_NODE_KEYS });
	    			array_push(hotkeyArray, "-Add Node");
	    		}
	    	}
	    	
	    	array_push(hotkeyContext, -1);
			array_push(hotkeyArray,   -1);
	    	
	    	for( var i = 0, n = array_length(key_node_index); i < n; i++ ) {
	    		var ctx  = key_node_index[i];
	    		var _lst = [];
	    		
	    		var _title = ctx == 0? "Global" : ctx;
	    		    _title = string_replace_all(_title, "_", " ");
			    
	    		array_push(hotkeyArray, _title);
	    		
	    		var ll = HOTKEYS[$ ctx];
	    		for(var j = 0; j < array_length(ll); j++)
	    			array_push(_lst, ll[j]);
	    		
	    		array_sort(_lst, function(s1, s2) /*=>*/ {return string_compare(s1.name, s2.name)});
	    		array_push(hotkeyContext, { list: _lst });
	    	}
	    	
	    	array_push(hotkeyContext, -1);
			array_push(hotkeyArray,   -1);
	    	
	    	var keys = struct_get_names(HOTKEYS_CUSTOM);
	    	array_sort(keys, true);
	    	
	    	for( var i = 0, n = array_length(keys); i < n; i++ ) {
	    		var ctx = keys[i];
	    		
	    		var hotkey = HOTKEYS_CUSTOM[$ ctx];
	    		var hks    = struct_get_names(hotkey);
	    		var _lst   = [];
	    		
	    		for (var j = 0, m = array_length(hks); j < m; j++) {
	    			var _n = hks[j];
	    			var _k = hotkey[$ _n];
	    			
	    			_k.context = ctx;
	    			_k.name    = _n;
	    			
	    			array_push(_lst, _k);
	    		}
	    		
	    		array_sort(_lst, function(s1, s2) /*=>*/ {return string_compare(s1.name, s2.name)});
	    		array_push(hotkeyContext, { list: _lst });
	    		
	    		var _title = ctx == 0? "Global" : ctx;
	    		    _title = string_replace_all(_title, "_", " ");
	    		array_push(hotkeyArray, _title);
	    	}
	    	
	    	for( var i = 1, n = array_length(hotkeyContext); i < n; i++ ) {
	    		var _ctx = hotkeyContext[i];
	    		if(_ctx == -1) { 
	    			hotkeyNames[i]   = []; 
	    			hotkeyKeyName[i] = []; 
	    			continue; 
	    		}
	    		
	    		var _list  = _ctx.list;
	    		var _names = [];
	    		var _kname = [];
	    		
	    		for (var j = 0, m = array_length(_list); j < m; j++) {
    				var _hk   = _list[j];
    				
    				_names[j] = string_lower(__txt(_hk.name));
    				_kname[j] = string_lower(_hk.getKeyName());
	    		}
	    		
				hotkeyNames[i]   = _names;
				hotkeyKeyName[i] = _kname;
	    	}
	    	
	    	hk_page = 0;
    	}
    	
    	function hotkey_reset_cat(_ctxObj = hotkeyContext[hk_page], _save = true) {
    		var _list = _ctxObj.list;
    		
    		for (var i = 0, n = array_length(_list); i < n; i++) {
    			var hotkey = _list[i];
    			if(!is(hotkey, Hotkey)) continue;
    			
    			if(hotkey.isModified())
    				hotkey.reset();
    		}
    		
    		if(_save) PREF_SAVE();
    	}
    	
    	function hotkey_reset_all() {
    		for( var i = 0, n = array_length(hk_general_list); i < n; i++ ) {
    			var _l = hk_general_list[i];
    			var _wdgt = _l[1];
    			var _deff = _l[3];
    			
    			if(is(_wdgt, widget) && is_callable(_wdgt.onModify))
    				_wdgt.onModify(_deff);
    		}
    		
    		for( var i = 0, n = array_length(hotkeyContext); i < n; i++ ) {
    			var hks = hotkeyContext[i];
    			if(hks == -1) continue;
    			
    			hotkey_reset_cat(hks, false);
    		}
    		
    		PREF_SAVE();
    	}
    	
    	sp_hotkey_menu = new scrollPane(0, 0, function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		
    		var hover  = sp_hotkey_menu.hover;
    		var focus  = sp_hotkey_menu.active;
    		
    		var ww = sp_hotkey_menu.surface_w;
    		var sh = sp_hotkey_menu.surface_h;
    		
    		var yy = _y;
    		var hh = 0;
    		
    		var font = f_p3;
    		var hg = line_get_height(font, 4);
    		
    		var _search    = string_lower(search_text);
    		var _searching = _search != "";
    		
    		for( var i = 0, n = array_length(hotkeyArray); i < n; i++ ) {
    			var _title = hotkeyArray[i];
    			if(_title == -1) {
    				draw_set_color(CDEF.main_dkblack);
    				draw_line_round(ui(8), yy + ui(4), ww - ui(8), yy + ui(4), ui(2));
    				
	    			yy += ui(8);
	    			hh += ui(8);
    				continue;
    			}
    			
    			var _sub = string_starts_with(_title, "-");
    			var _txt = string_trim(_title, ["-"]);
    			
    			var _draw = yy > -hg && yy < sh;
    			if(!_draw) {
	    			yy += hg;
	    			hh += hg;
    				continue;
    			}
    			
    			var cc = hk_page == i? COLORS._main_text : COLORS._main_text_sub;
    			var aa = 1;
    			var hv = hover && point_in_rectangle(_m[0], _m[1], 0, yy, ww, yy + hg - 1);
    			
    			if(hv) {
    				draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, 0, yy, ww, hg, CDEF.main_ltgrey, 1);
    				if(mouse_lpress(focus)) {
    					sp_hotkey.scroll_y_to = 0;
    					hk_page = i; 
    				}
    			}
    			
    			if(_searching) {
    				aa = .25;
    				
    				if(search_type == "key") {
    					var _names = hotkeyKeyName[i];
    					for( var j = 0, m = array_length(_names); j < m; j++ ) {
	    					var _contain = _search == _names[j];
		    			    if(_contain) { aa = 1; break; }
	    				}
	    				
    				} else {
    					var _names = hotkeyNames[i];
    					for( var j = 0, m = array_length(_names); j < m; j++ ) {
	    					var _contain = string_pos(_search, _names[j]);
		    			    if(_contain) { aa = 1; break; }
	    				}
	    				
    				}
    			}
    			
    			draw_set_text(font, fa_left, fa_center, cc, aa);
    			draw_text_add(ui(8 + _sub * 8), yy + hg / 2, _txt);
    			draw_set_alpha(1);
    			
    			yy += hg;
    			hh += hg;
    		}
    		
    		return hh;
    	});
    	
    	sp_hotkey_general = new scrollPane(0, 0, function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		
    		var hover  = sp_hotkey_general.hover;
    		var focus  = sp_hotkey_general.active;
    		var _ww    = sp_hotkey_general.surface_w;
    		
    		var _rx = x + sp_hotkey_general.x;
    		var _ry = y + sp_hotkey_general.y;
    		
    		var pd = ui(6);
    		var yy = _y + ui(8);
    		var hh = 0;
    		var x1 = _ww - ui(32);
    		var hg = line_get_height(f_p2, 6);
    		var bs = ui(24);
    		
    		var _search = string_lower(search_text);
    		
    		for( var i = 0, n = array_length(hk_general_list); i < n; i++ ) {
    			var _l = hk_general_list[i];
    			
    			var _name = _l[0];
    			var _wdgt = _l[1];
    			var _gett = _l[2];
    			var _deff = _l[3];
    			
    			if(_search != "" && search_type == "") {
                 	var _filtered = string_pos(_search, string_lower(_name)) == 0;
    			    if(_filtered) continue;
				}
    			
				if(i % 2 == 0) draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, 0, yy - pd, _ww, hg + pd * 2, COLORS.dialog_preference_prop_bg, 1);
    			draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
    			draw_text_add(ui(24), yy + hg / 2, _name);
    			
    			var wdw = ui(240);
    			var wdh = hg;
    			var wdx = x1 - wdw;
    			var wdy = yy;
    			
    			var val = _gett();
    			var par = new widgetParam(wdx, wdy, wdw, wdh, val, _m, _rx, _ry)
    				.setFont(f_p3).setFocusHover(focus, hover);
    			if(is(_wdgt, checkBox)) par.setHalign(fa_center);
    			_wdgt.drawParam(par);
    			
				var key_x1 = _ww - ui(8);
				key_x1 -= bs;
				
    			if(val != _deff) {
    				var bx = key_x1;
    				var by = yy + hg / 2 - bs / 2;
    				var b  = buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, _m, hover, focus, __txt("Reset"), THEME.refresh_16);
    				if(b == 2) _wdgt.onModify(_deff);
    			}
    			
    			yy += hg + pd;
    			hh += hg + pd;
    		}
    		
    		return hh;
    	});
    	
    	sp_hotkey = new scrollPane(0, 0, function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		draw_set_text(f_p2, fa_left, fa_top);
    		
    		var hover  = sp_hotkey.hover;
    		var focus  = sp_hotkey.active;
    		
    		var pd = ui(6);
    		var yy = _y + ui(8);
    		var hh = 0;
    		
    		var _ww    = sp_hotkey.surface_w;
    		var _hh    = sp_hotkey.surface_h;
    		
    		var ind   = 0;
    		var sect  = [];
    		var psect = "";
    		var th    = line_get_height();
    		var lh    = th + pd * 2;
    		var modified  = false;
    		
    		var _ctxObj   = hotkeyContext[hk_page];
    		var _list     = _ctxObj.list;
    		
    		var currGroup = noone;
    		var _addnode  = _list == GRAPH_ADD_NODE_KEYS;
    		var _hoverAny = false;
    		var _search   = string_lower(search_text);
    		var _ind      = 0;
    		
    		for (var j = 0, m = array_length(_list); j < m; j++) {
    			var hotkey = _list[j];
    			var name   = __txt(hotkey.name);
    			
    			if(_addnode) {
    				var _nodeType = hotkey.name;
			    	var _preset   = "";
			    	
			    	if(string_pos(">", _nodeType)) {
			    		var _sp   = string_split(_nodeType, ">");
			    		_nodeType = string_trim(_sp[0]);
						_preset   = string_trim(_sp[1]);
			    	}
			    	
    				var _nd = ALL_NODES[$ _nodeType];
    				if(_nd) name = _nd.name;
    			}
    			
    			var keyTxt = hotkey.getKeyName();
    			
    			if(_search != "") {
    				var _include = false;
    				
    				if(search_type == "key") {
    					_include |= _search == string_lower(keyTxt);
    					
    				} else {
	                 	_include |= string_pos(_search, string_lower(name))   != 0 
	    			    _include |= _search == string_lower(keyTxt);
    				}
    			    
    			    if(!_include) continue;
				}
    			
    			if(hotkey_focus == hotkey) sp_hotkey.scroll_y_to = -hh;
    			hh += lh;
    			
    			var _yy = yy + _ind * lh;
    			_ind++;
    			
    			if(_yy < -lh * 2 || _yy > _hh + lh * 2) continue;
    			
    			var bgY = _yy - pd;
    			var bgH =  lh;
    			
    			if(ind++ % 2 == 0) {
    				var bgC = COLORS.dialog_preference_prop_bg;
    				draw_sprite_stretched_ext(THEME.ui_panel_bg, 0, 0, bgY, _ww, bgH, bgC);
    			}
    			
    			if(hotkey_focus_highlight == hotkey) {
    				var bgC = COLORS._main_accent;
    				var bgA = min(1, hotkey_focus_high_bg);
    				draw_sprite_stretched_ext(THEME.ui_panel, 2, 0, bgY, _ww, bgH, bgC, bgA);
    			}
    			
    			if(string_pos(">", name)) {
    				var _sp = string_split(name, ">");
    				var _tx = ui(24);
    				
    				draw_set_text(f_p2, fa_left, fa_top, COLORS._main_text_sub);
	    			draw_text_add(_tx, _yy, _sp[0]);
	    			_tx += string_width(_sp[0]) + ui(8);
	    			
	    			draw_set_text(f_p2, fa_left, fa_top, COLORS._main_text);
    				draw_text_add(_tx, _yy, _sp[1]);
    				
    			} else {
	    			draw_set_text(f_p2, fa_left, fa_top, COLORS._main_text);
	    			draw_text_add(ui(24), _yy, name);
    			}
    			
    			var bs = ui(24);
				var key_x1 = _ww - ui(8) - bs;
				
    			if(hotkey.isModified()) {
    				modified = true;
    				
    				var bx = key_x1;
    				var by = _yy + th / 2 - bs / 2;
    				var b  = buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, _m, hover, focus, __txt("Reset"), THEME.refresh_16);
    				
    				if(b) sp_hotkey.hover_content = true;
    				if(b == 2) hotkey.reset(true);
    			}
				
				key_x1 -= ui(8);
    			
    			if(!hotkey.key.hasKey() && hk_editing != hotkey) { // not hotkey assigned
    				var bs = th;
    				var bx = key_x1 - bs;
    				var by = _yy;
    				
    				var bp = THEME.add_16;
    				var bc = CARRAY.button_positive;
    				
    				var b = buttonInstant(noone, bx, by, bs, bs, _m, hover, pFOCUS, "", bp, 0, bc, .75, 1);
    				
    				if(b) _hoverAny = true;
    				if(b == 2) {
    					hotkey.key.modify();
    					if(hk_editing) hk_editing.refresh();
    					hk_editing  = hotkey;
    					hk_edit_key = hotkey.key;
    				}
    				continue;
    			}
    			
				var klen = hotkey.keys == undefined? 0 : array_length(hotkey.keys);
				var editCan = false;
				var editApp = false;
				
				for( var k = -1; k < klen; k++ ) {
					draw_set_font(f_hotkey);
					var _key = k < 0? hotkey.key : hotkey.keys[k];
					
					var keyTxt = _key.toString();
	    			var kw = string_width(keyTxt);
	    			var bw = kw + ui(16);
	    			var bh = th + ui(6);
	    			
	    			var bx = key_x1 - bw;
	    			var by = _yy - ui(3);
	    			var tx = bx + ui(8);
	    			
	    			var cc = hk_editing == hotkey && hk_edit_key == _key? COLORS._main_text_accent : COLORS._main_text;
	    			
	    			var hv = hover && point_in_rectangle(_m[0], _m[1], bx, by, bx + bw, by + bh);
	    			_hoverAny = _hoverAny || hv;
	    			
	    			draw_sprite_stretched_ext(THEME.box_r5, 0, bx, by, bw, bh, CDEF.main_black);
	    			draw_sprite_stretched_add(THEME.box_r5, 1, bx, by, bw, bh, CDEF.main_mdblack);
	    			draw_set_text(f_hotkey, fa_left, fa_top, cc);
	    			draw_text_add(tx, _yy, keyTxt);
	    			
	    			if(hk_editing == hotkey && hk_edit_key == _key) {
	    				draw_sprite_stretched_ext(THEME.box_r5, 1, bx, by, bw, bh, COLORS._main_accent);
	    				if(hv) {
	    					sp_hotkey.hover_content = true;
	    					if(mouse_lpress(pFOCUS))
	    						editCan = true;
	    				} 
	    				
	    			} else if(hv) {
						draw_sprite_stretched_add(THEME.box_r5, 1, bx, by, bw, bh, CDEF.main_dkgrey);
						sp_hotkey.hover_content = true;
						if(mouse_lpress(focus)) {
							_key.modify();
							hk_edit_key = _key;
							editApp = true;
						}
					} 
					
					key_x1 = bx - ui(4);
				}
				
				if(editCan) {
					hk_editing.refresh();
					hk_editing = noone;
				}
				
				if(editApp) {
					if(hk_editing) hk_editing.refresh();
					hk_editing  = hotkey;
				}
				
				// add key
				var bs = th;
				var bx = key_x1 - bs;
				var by = _yy;
				
				var bp = THEME.add_16;
				var bc = CARRAY.button_positive;
				
				var b = buttonInstant(noone, bx, by, bs, bs, _m, hover, pFOCUS, "", bp, 0, bc, .75, 1);
				
				if(b) _hoverAny = true;
				if(b == 2) {
					var _k = new KeyCombination().modify();
					if(hotkey.keys == undefined) hotkey.keys = [];
					array_push(hotkey.keys, _k);
					
					hk_editing  = hotkey;
					hk_edit_key = _k;
				}
    		}
    		
    		if(!_hoverAny && hk_editing && mouse_lpress(focus)) {
    			hk_editing.refresh();
    			hk_editing = noone;
    		}
    		
    		hotkey_focus         = noone;
    		hotkey_focus_high_bg = lerp_linear(hotkey_focus_high_bg, 0, DELTA_TIME);
    		if(hotkey_focus_high_bg == 0) hotkey_focus_highlight = noone;
    		
    		if(hk_editing != noone) {
    			hotkey_editing(hk_editing, hk_edit_key);
    			
    			if(keyboard_check_pressed(vk_escape)) {
    				hk_editing.refresh();
    				hk_editing = noone;
    			}
    		}
    		
    		return hh + ui(32);
    	});
    	
    #endregion
    
    #region Scrollpane
    	current_list = pref_global;
    	section_list = [];
    	
    	prop_selecting_show = undefined;
    	
    	sp_pref = new scrollPane(panel_width, panel_height, function(_y, _m) {
    		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
    		var ww   = sp_pref.surface_w;
    		var sh	 = sp_pref.surface_h;
    		var hh	 = 0;
    		
    		var x1	 = ww;
    		var th	 = line_get_height(font, 4);
    		var yy	 = _y + ui(8);
    		
    		var padx = ui(8);
    		var pady = ui(2);
    		
    		var ind	 = 0;
    		var rx   = x + sp_pref.x;
    		var ry   = y + sp_pref.y;
    		
    		var _search_text = string_lower(search_text);
    		for(var i = 0, n = ds_list_size(current_list); i < n; i++) {
    			var _pref = current_list[| i];
    			if(is_string(_pref)) continue;
    			if(search_text != "" && string_pos(_search_text, string_lower(_pref.name)) == 0) continue;
    			
    			_pref.editWidget.register(sp_pref);
    		}
    		
    		var group_labels = [];
    		var currSec      = undefined;
    		
    		var sectH = ui(24);
    		var lbh   = sectH + ui(8 + 4);
    		
    		var sect  = [];
    		var psect = "";
    		var wdh   = 0;
    		
    		var _focus = sp_pref.active;
    		var _hover = sp_pref.hover && _m[1] > lbh;
    		
    		var _propHover = undefined;
    		
    		#region section bg
    			var len = array_length(section_list);
    			for( var i = 0, n = array_length(section_list); i < n; i++ ) {
    				var lb = section_list[i];
    				var _name = lb.text;
    				var _key  = lb.key;
    				var _lbh  = lb.y1 - lb.y;
    				
    				var _coll = struct_try_get(collapsed, _key, 0);
    				
    				var scx = padx;
    				var scy = lb.y;
    				var scw = ww - padx * 2;
    				var sch = sectH;
    				
    				if(!_coll) draw_sprite_stretched_add(THEME.box_r5, 0, scx, scy, scw, _lbh, COLORS.panel_bg_clear, .2);
    			}
    		#endregion
    		
    		for(var i = 0, n = ds_list_size(current_list); i < n; i++) {
    			var _pref = current_list[| i];
    			
    			if(is_string(_pref)) {
    				if(currSec) { 
    					var _coll = struct_try_get(collapsed, currSec.key, 0);
    					if(!_coll) { yy += ui(6); hh += ui(6); }
    					else       { yy += ui(2); hh += ui(2); }
    				}
    				
    				var _coll = struct_try_get(collapsed, _pref, 0);
    				currSec   = { y: yy, text: _pref, key: _pref, y1: yy };
    				
    				array_push(sect, [ _pref, sp_pref, hh + ui(12), yy ]);
    				array_push(group_labels, currSec);
    				
	    			if(goto_item == _pref) {
	    				if(goto_item_highlight == 1) sp_pref.setScroll(-hh + sh/2);
	    				if(goto_item_highlight == 0) goto_item = noone;
	    			}
	    				
    				if(yy >= 0 && section_current == "") section_current = psect;
    				psect = _pref;
    				
    				yy += sectH + ui(!_coll * 6 + 2);
    				hh += sectH + ui(!_coll * 6 + 2);
    				
    				ind = 0;
    				continue;
    			}
    			
    			if(bool(collapsed[$ psect])) continue;
    			
    			var name = _pref.name;
    			var widg = _pref.editWidget;
    			
    			var _bbx = padx;
				var _bby = yy - pady;
				var _bbw = ww - padx * 2;
				var _bbh = max(widg.h, th) + pady * 2;
				
				if(is(_pref, Setting_Item_Pref_Lib)) 
					_bbh += ui(4) + th;
				
    			if(search_text != "" && string_pos(_search_text, string_lower(name)) == 0) continue;
    			
    			//// bg
    			if(prop_selecting_show == _pref) 
    				draw_sprite_stretched_ext(THEME.box_r2, 0, _bbx + ui(4), _bby, _bbw - ui(8), _bbh, COLORS._main_icon, .1);
    				
    			if(_hover && point_in_rectangle(_m[0], _m[1], _bbx, _bby - ui(3), _bbx + _bbw, _bby + _bbh + ui(3)))
    				_propHover = _pref;
    			
    			if(goto_item == _pref) {
    				if(goto_item_highlight == 1) sp_pref.setScroll(-hh + sh/2);
    				if(goto_item_highlight == 0) goto_item = noone;
    				
    				var _hga = sin(goto_item_highlight * pi * 4) * .5 + .5;
    				draw_sprite_stretched_add( THEME.ui_panel_bg, 0, _bbx, _bby, _bbw, _bbh, COLORS._main_accent, _hga    );
    				draw_sprite_stretched_add( THEME.ui_panel,    1, _bbx, _bby, _bbw, _bbh, COLORS._main_accent, _hga*.5 );
    			}
    				
				//// title
    			draw_set_text(font, fa_left, fa_center, COLORS._main_text);
    			draw_text_add(padx + ui(24), yy + th / 2, name);
    			
    			if(_pref.is_patreon) {
    				var spr_x = padx + ui(20);
    				var spr_y = yy + ui(4);
    				
    				BLEND_SUBTRACT
    				gpu_set_colorwriteenable(0, 0, 0, 1);
    				draw_sprite_ui(THEME.patreon_supporter, 0, spr_x, spr_y, -1, 1, 0, c_white, 1);
    				gpu_set_colorwriteenable(1, 1, 1, 1);
    				BLEND_NORMAL
    			
    				draw_sprite_ui(THEME.patreon_supporter, 1, spr_x, spr_y, -1, 1, 0, COLORS._main_accent, 1);
    			}
    			
    			//// widget
    			widg.setFont(font);
    			widg.setFocusHover(_focus, _hover); 
    			
    			var widget_w = ui(260);
    			var widget_h = th;
    			
    				 if(is(widg, textBox))         widget_w = widg.input == TEXTBOX_INPUT.text?  ww / 2 : widget_w;
    			else if(is(widg, folderArrayBox))  widget_w = ww / 2;
    			else if(is(widg, textArrayBox))    widget_w = ww / 2;
    			else if(is(widg, buttonClass))     widget_w = ww / 2;
    			
    			var widget_x = x1 - padx - ui(4) - widget_w;
    			var widget_y = yy;
    			
    			if(_pref.getDefault != noone)
    				widget_w -= ui(32 + 8);
    			
    			var data    = _pref.data == noone? _pref.data : _pref.data();
    			var params  = new widgetParam(widget_x, widget_y, widget_w, widget_h, data, _m, rx, ry);
    			params.s    = th;
    			params.font = font;
    			
    			if(instanceof(widg) == "checkBox") params.halign = fa_center;
    			var wdh = widg.drawParam(params) ?? 0;
    			if(widg.inBBOX(_m)) sp_pref.hover_content = true;
    			
    			if(_pref.getDefault != noone) {
    				var _defVal = is_method(_pref.getDefault)? _pref.getDefault() : _pref.getDefault;
    				var _bs = ui(32);
    				var _bx = x1 - padx - ui(4) - _bs;
    				var _by = yy + wdh / 2 - _bs / 2;
    					
    				if(isEqual(data, _defVal))
    					draw_sprite_ui(THEME.refresh_16, 0, _bx + _bs / 2, _by + _bs / 2, 1, 1, 0, COLORS._main_icon_dark);
    				else {
    					if(buttonInstant(THEME.button_hide_fill, _bx, _by, _bs, _bs, _m, pHOVER, pFOCUS && sp_pref.hover, __txt("Reset"), THEME.refresh_16) == 2)
    						_pref.onEdit(_defVal);
    				}
    			}
    			
    			//// extra
    			if(is(_pref, Setting_Item_Pref_Lib) && _pref.hasDirect) {
    				var lbs = th;
    				var lbx = widget_x - ui(4) - lbs;
    				var lby = widget_y;
    				var lbt = __txt("Verify Directory")
    				
    				if(buttonInstant_Pad(THEME.button_hide_fill, lbx, lby, lbs, lbs, _m, _hover, _focus, lbt, THEME.libraries_refresh) == 2) {
    					libCheck(_pref.lib, _pref.libExe);
    					PREF_SAVE();
    				}
    				
    				widget_y = yy + wdh + ui(4);
    				widget_h = th;
    				
    				var _ldir   = filepath_resolve(PREFERENCES[$ _pref.key]);
    				var _dirVal = PREFERENCES[$ _pref.keyDir];
    				
    				draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
    				if(_dirVal == "") {
    					draw_set_color(COLORS._main_value_negative);
    					draw_text_add(widget_x + ui(8), widget_y + widget_h / 2, "File not found");
    					
    				} else if(directory_exists(_ldir)) {
    					if(!string_ends_with(_ldir, "/")) _ldir += "/";
    					
    					draw_set_color(file_exists_empty(_dirVal)? COLORS._main_value_positive : COLORS._main_value_negative);
    					var _dirRel = string_replace(string_replace_all(_dirVal, "\\", "/"), _ldir, "./");
    					draw_text_add(widget_x + ui(8), widget_y + widget_h / 2, _dirRel);
    					
    				} else if(file_exists(_ldir)) {
    					draw_set_color(file_exists_empty(_dirVal)? COLORS._main_value_positive : COLORS._main_value_negative);
    					var _dirRel = file_exists(_ldir)? filename_name(_ldir) : "File not found";
    					draw_text_add(widget_x + ui(8), widget_y + widget_h / 2, _dirRel);
    					
    				}
    				
    				wdh += ui(4) + th;
    			}
    			
    			//// section
    			if(currSec) currSec.y1 = max(currSec.y1, yy + wdh + pady + ui(6));
    			
    			yy += wdh + pady + ui(6);
    			hh += wdh + pady + ui(6);
    			ind++;
    		}
    		
    		#region section label
    			var len = array_length(group_labels);
    			if(len) {
    				draw_set_color(COLORS.panel_bg_clear_inner);
    				draw_rectangle(0, 0, ww, lbh, false);
    			}
    			
    			var _cAll = 0;
    			var scs = gpu_get_scissor();
    			
    			for( var i = 0; i < len; i++ ) {
    				var lb = group_labels[i];
    				var _name = lb.text;
    				var _key  = lb.key;
    				
    				var _coll = struct_try_get(collapsed, _key, 0);
    				var _yy   = max(lb.y, i == len - 1? ui(8) : min(ui(8), group_labels[i + 1].y - ui(32)));
    				var _hv   = pHOVER && point_in_rectangle(_m[0], _m[1], 0, _yy, ww, _yy + sectH);
    				var _lbh  = lb.y1 - _yy;
    				
    				var scx = padx;
    				var scy = _yy;
    				var scw = ww - padx * 2;
    				var sch = sectH;
    				
    				if(_coll) {
    					draw_sprite_stretched_ext(THEME.section_separator, 0, scx, scy, scw, _coll? sch : _lbh, COLORS.section_bg);
    				} else {
    					gpu_set_scissor(scx, 0, scw, lbh+1);
    					draw_sprite_stretched_add(THEME.box_r5, 0, scx, scy, scw, _lbh, COLORS.panel_bg_clear, .2);
    					gpu_set_scissor(scs);
	    				
	            		var hovCnt = sp_pref.hover && point_in_rectangle(_m[0], _m[1], scx, scy, scx + scw, scy + _lbh);
	            		if(hovCnt) draw_sprite_stretched_add(THEME.section_separator, 1, scx, scy, scw, _lbh, COLORS.section_hover, .4);
    				}
	            		
    				if(goto_item == _name) {
    					var _hga = sin(goto_item_highlight * pi * 4) * .5 + .5;
    					draw_sprite_stretched_add( THEME.section_separator, 0, scx, scy, scw, sch, COLORS._main_accent, _hga*.5 );
    					draw_sprite_stretched_add( THEME.section_separator, 1, scx, scy, scw, sch, COLORS._main_accent, _hga    );
    					
    				} else {
	                	if(!_coll) draw_sprite_stretched_ext( THEME.section_separator, 2, scx, scy, scw, sch, COLORS.section_selected  );
	                	if(_hv) {
	                		draw_sprite_stretched_ext( THEME.section_separator, 3, scx, scy, scw,  sch, COLORS.section_hover, .2 );
	                		draw_sprite_stretched_ext( THEME.section_separator, 1, scx, scy, scw, _lbh, COLORS.section_hover     );
	                	}
    				}
                	
    				if(_hv && pFOCUS) {
                    	if(DOUBLE_CLICK) {
                    		_cAll = _coll? -1 : 1;
                    		
                    	} else if(mouse_lpress()) {
                        	if(_coll) struct_set(collapsed, _key, 0);
                        	else      struct_set(collapsed, _key, 1);
                        }
                    }
                    
    				draw_sprite_ui(THEME.arrow, _coll? 0 : 3, padx + ui(16), _yy + sectH / 2, 1, 1, 0, COLORS._main_text_sub, 1);    
    				
    				draw_set_text(f_p2, fa_left, fa_center, _hv? COLORS._main_text : COLORS._main_text_sub);
    				draw_text_add(padx + ui(28), _yy + sectH / 2, _name);
    			}
    			
    				 if(_cAll ==  1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 0); } 
    			else if(_cAll == -1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 1); }
    			
    			sections[page_current] = sect;
    		#endregion
    		
    		section_list        = group_labels;
    		prop_selecting_show = _propHover;
    		goto_item_highlight = max(goto_item_highlight - DELTA_TIME, 0);
    		
    		return hh + ui(8);
    	});
    #endregion
    
    #region Search
    	tb_search   = textBox_Text(function(str) /*=>*/ {return setSearch(str)}).setFont(f_p2).setAlign(fa_left).setSearch();
    	search_text = "";
    	search_type = "";
    	contents    = {};
    	goto_item   = noone;
    	goto_item_highlight = 0;
    	
    	function setSearch(txt) {
    		search_text = txt;
			search_type = "";
    		
    		if(string_starts_with(txt, "key:")) {
    			search_text = string_replace(search_text, "key:", "");
    			search_type = "key";
    		}
    	}
    	
    	var _pref_lists = [ pref_global, pref_appr, pref_node ];
    	
    	for (var j = 0, m = array_length(_pref_lists); j < m; j++) 
    	for (var i = 0, n = ds_list_size(_pref_lists[j]); i < n; i++) {
    		var _pr = _pref_lists[j][| i];
    		
    		if(is_string(_pr))
    			contents[$ _pr] = { page: j, item: _pr };
    		
    		if(is(_pr, Setting_Item_Pref))
    			contents[$ _pr.key] = { page: j, item: _pr };
    	}
    
    	function goto(_tag) {
    		if(!has(contents, _tag)) {
    			print($"Can't find preference key: {_tag}");
    			return self;
    		}
    		
    		var _it = contents[$ _tag];
    		
    		if(page_current != _it.page)
    			page_current = _it.page;
    			
    		goto_item = _it.item;
    		goto_item_highlight = 1;
    		
    		return self;
    	}
    #endregion
	
	prefListCommon = [pref_global, pref_appr, pref_node];
	
	////- Dialog
	
	function onResize() {
	    panel_width   = w - padding * 2 - page_width;
		panel_height  = h - padding * 2;
	}
	
	function drawContent(panel) {
	    draw_clear_alpha(COLORS.panel_bg_clear, 1);
	    
	    var tbx = padding;
	    var tby = padding;
	    var tbw = page_width - padding * 2 - ui(4);
	    var tbh = ui(24);
	    
    	tb_search.setFocusHover(pFOCUS, pHOVER);
    	tb_search.labelColor = search_text == ""? COLORS._main_text_sub : COLORS._main_value_positive;
    	tb_search.labelAlpha = search_text == ""? .65 : 1;
    	tb_search.draw(tbx, tby, tbw, tbh, search_text, [ mx, my ]);
    	
    	#region page
	    	var page_y0 = padding + ui(32);
	    	var page_y1 = h - padding;
	    	
	    	var page_w = page_width - padding * 2;
	    	
	    	var bw = page_w / 2 - ui(2);
	    	var bh = ui(24);
	    	var bx = padding;
	    	var by = page_y1 - bh;
	    	var m  = [mx,my];
	    	
	    	draw_set_font(f_p3);
	    	if(pref_resetting) {
	    		var bc = COLORS._main_value_negative;
	    		if(buttonTextInstant(true, THEME.button_def, bx, by, page_w, bh, m, pHOVER, pFOCUS, "", "Confirm Reset", bc) == 2) {
		    		directory_clear($"{DIRECTORY}Preferences");
	    			PREF_LOAD();
	    			should_restart = true;
	    			pref_resetting = false;
		    	}
		    	
		    	if(mouse_lpress())
		    		pref_resetting = false;
		    	
	    	} else {
	    		if(buttonTextInstant(true, THEME.button_def, bx, by, page_w, bh, m, pHOVER, pFOCUS, "", "Reset Default") == 2)
	    			pref_resetting = true;
	    	}
	    	
	    	by -= bh + ui(4);
	    	
	    	if(buttonTextInstant(true, THEME.button_def, bx, by, bw, bh, m, pHOVER, pFOCUS, "", "Save") == 2) {
	    		get_save_filename_compat("zip file|.zip", "Preference-backup", undefined, undefined, function(_path) /*=>*/ {
	    			if(_path == "") return;
	    			
	    			PREF_SAVE();
	    			
	    			var _zip = zip_create();
	    			zip_add_folder(_zip, "", $"{DIRECTORY}Preferences");
	    			zip_save(_zip, _path);
	    		});
	    	}
	    	
	    	if(buttonTextInstant(true, THEME.button_def, bx + bw + ui(4), by, bw, bh, m, pHOVER, pFOCUS, "", "Load") == 2) {
	    		get_open_filename_compat("Zip File (.zip)|.zip", "Preference-backup", undefined, undefined, function(_path) /*=>*/ {
	    			if(_path == "") return;
	    			
	    			directory_clear($"{DIRECTORY}Preferences");
	    			zip_unzip(_path, $"{DIRECTORY}Preferences");
	    			
	    			PREF_LOAD();
	    			should_restart = true;
	    		});
	    	}
	    	
	    	by -= ui(8);
	    	draw_set_color_alpha(COLORS._main_icon, .25);
	    	draw_line_width(bx + ui(8), by, bx + page_w - ui(8), by, ui(1));
	    	draw_set_alpha(1);
	    	by -= bh + ui(6);
	    	
	    	sc_preset.setFocusHover(pFOCUS, pHOVER);
	    	sc_preset.drawParam(new widgetParam(bx, by, page_w - bh - ui(4), bh, PREF_VERSION, m, x, y).setFont(f_p3));
	    	
	    	var bt = __txt("Open in Explorer");
	    	var bc = COLORS._main_icon;
	    	if(buttonInstant_Pad(THEME.button_hide, bx + page_w - bh, by, bh, bh, m, pHOVER, pFOCUS, bt, THEME.dPath_open, 0, bc, 1, ui(6)) == 2)
	    		shellOpenExplorer($"{DIRECTORY}Preferences");
	    	
	    	page_y1 = by - ui(4);
	    	
	    	if(should_restart) {
	    		var _txt = "Restart recommended";
	    		draw_set_text(f_p3, fa_center, fa_center, COLORS._main_text_accent);
	    		
	    		var _rw = page_width - padding * 2;
	    		var _rh = string_height_ext(_txt, -1, _rw - ui(16)) + ui(8);
	    		var _rx = padding;
	    		var _ry = page_y1 - _rh;
	    		
	    		draw_sprite_stretched_ext(THEME.box_r5_clr, 0, _rx, _ry, _rw, _rh, COLORS._main_accent, 1);
	    		draw_text_ext_add(_rx + _rw / 2, _ry + _rh / 2, _txt, -1, _rw - ui(16));
	    		
	    		var _hh = pHOVER && point_in_rectangle(mx, my, _rx, _ry, _rx + _rw, _ry + _rh);
	    		if(_hh) {
	    			draw_sprite_stretched_add(THEME.box_r5, 1, _rx, _ry, _rw, _rh, COLORS._main_accent, .3);
	    			if(mouse_lpress()) Program_Restart();
	    		}
	    		
	    		page_y1 -= _rh + ui(4);
	    	}
	        
	    	sp_page.verify(page_w, page_y1 - page_y0);
	    	sp_page.setFocusHover(pFOCUS, pHOVER);
	    	sp_page.drawOffset(padding, page_y0, mx, my);
        #endregion
        
    	section_current = "";
    	var px = padding + page_width;
    	var py = padding;
    	var pw = w - padding * 2 - page_width;
    	var ph = h - padding * 2;
    	
    	if(!PREF_SAVABLE) {
    		var bw = ui(128);
    		
    		draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
    		var _lt = __txt("startup_error_msg", "Startup error causes preference value to be resetted. Preference is now read-only. Backup the current Preference files and restart.");
    		var _tw = pw - bw - ui(8);
    		var _th = string_height_ext(_lt, -1, _tw);
    		
    		var _lh = _th + ui(8);
    		var  bh = _lh - ui(8);
    		var  bx = px + ui(4) + pw - bw;
    		var  by = py + ui(4);
    		
    		draw_sprite_stretched_ext(THEME.box_r2_clr, 0, px - ui(8), py, pw + ui(16), _lh, COLORS._main_value_negative);
    		draw_sprite_stretched_add(THEME.box_r2,     1, px - ui(8), py, pw + ui(16), _lh, COLORS._main_value_negative, .2);
    		draw_text_ext_add(px, py + _lh / 2, _lt, -1, _tw);
    		
    		if(buttonTextInstant(true, THEME.button_def, bx, by, bw, bh, [mx,my], pFOCUS, pHOVER, "", "Open Directory") == 2)
    			shellOpenExplorer($"{DIRECTORY}Preferences");
    		
    		py += _lh + ui(12);
    		ph -= _lh + ui(12);
    	}
    	
    	draw_sprite_stretched(THEME.ui_panel_bg, 1, px - ui(8), py - ui(8), pw + ui(16), ph + ui(16));
    	
        if(page_current < array_length(prefListCommon)) { // General
    		current_list = prefListCommon[page_current];
    		sp_pref.verify(panel_width, ph);
    		sp_pref.setFocusHover(pFOCUS, pHOVER);
    		sp_pref.drawOffset(px, py, mx, my);
    		
		} else if(page_current == 3) { // Theme
    		var theme_meta_w = ui(320);
    		
    		var x1 = px + theme_meta_w - ui(8);
    		sp_theme.verify(theme_meta_w - ui(8), ph);
    		sp_theme.setFocusHover(pFOCUS, pHOVER);
    		sp_theme.drawOffset(px, py, mx, my);
    		
    		var _res_w = panel_width - theme_meta_w;
    		
    		var _tabh = ui(24);
    		tab_resources.setFocusHover(pFOCUS, pHOVER);
            tab_resources.draw(px + theme_meta_w + ui(32), py, _res_w - ui(64), _tabh, theme_page, [ mx, my ]);
    		_tabh += ui(4);
    		
    		var sp = theme_pages[theme_page];
    		sp.verify(_res_w, ph - _tabh);
    		sp.setFocusHover(pFOCUS, pHOVER);
    		sp.drawOffset(px + theme_meta_w, py + _tabh, mx, my);
    		
		} else if(page_current == 4) { // Hotkeys
	    	if(!hk_init) initHK();
	    	
    		var hk_w = panel_width;
    		var hk_h = hotkey_cont_h - ui(16);
    		var kdsp = keyboards_display;
    		var keys = keyboards_display.keys;
    		
    		var ks   = min(hk_w / kdsp.width, hk_h / kdsp.height);
    		var _kww = ks * kdsp.width;
    		var _khh = ks * kdsp.height;
    		
    		var _ksx = px + hk_w / 2 - _kww / 2;
    		var _ksy = py + hk_h / 2 - _khh / 2;
    		var _kp  = ui(2);
    		
    		var _keyUsing = {};
    		var _ctxObj   = hotkeyContext[hk_page];
    		var _title    = hotkeyArray[hk_page];
    		var _list     = _ctxObj.list;
        		
    		if(hk_page)
    		for (var j = 0, m = array_length(_list); j < m; j++) {
    			var hotkey = _list[j];
    			var klen   = hotkey.keys == undefined? 0 : array_length(hotkey.keys);
    			
				for( var k = -1; k < klen; k++ ) {
					var _key = k < 0? hotkey.key : hotkey.keys[k];
					if(!_key.hasKey()) continue;
					
        			var _kkey = _key._K;
        			var _kmod = _key._M;
        			
        			if(_kkey == KEY_GROUP.numeric) {
        				for( var k = 0; k <= 9; k++ ) {
        					var _numk = ord(k);
        					if(!has(_keyUsing, _numk)) 
        						_keyUsing[$ _numk] = {};
		        			
		        			var _kuse = _keyUsing[$ _numk];
		        			if(!has(_kuse, _kmod))
		        				_kuse[$ _kmod] = [];
		        				
		        			array_append(_kuse[$ _kmod], hotkey);
        				}
        				continue;
        			}
        			
        			if(!has(_keyUsing, _kkey))
        				_keyUsing[$ _kkey] = {};
        			
        			var _kuse = _keyUsing[$ _kkey];
        			if(!has(_kuse, _kmod))
        				_kuse[$ _kmod] = [];
        				
        			array_append(_kuse[$ _kmod], hotkey);
        			
				}
    		}
    		
    		var _mc = MOD_KEY.ctrl;
    		var _ms = MOD_KEY.shift;
    		var _ma = MOD_KEY.alt;
    		
    		var c_control = CDEF.orange, kc_control = colorMultiply(CDEF.main_dkgrey, c_control);
    		var c_comm    = CDEF.yellow, kc_comm    = colorMultiply(CDEF.main_dkgrey, c_comm);
    		var c_shift   = CDEF.blue,   kc_shift   = colorMultiply(CDEF.main_dkgrey, c_shift);
    		var c_alt     = CDEF.lime,   kc_alt     = colorMultiply(CDEF.main_dkgrey, c_alt);
    		var _sel      = true;
    		
    		var _mod_arr = [ _mc, _ms, _ma, _mc | _ms, _mc | _ma, _ms | _ma, _mc | _ms | _ma ];
    		var _mod_clr = [ 
    		    [ [ 0, c_control ]                               ], 
    		    [ [ 0, c_shift   ]                               ], 
    		    [ [ 0, c_alt     ]                               ], 
    		    [ [ 1, c_control ], [ 2, c_shift ]               ], 
    		    [ [ 1, c_control ], [ 2, c_alt   ]               ], 
    		    [ [ 1, c_shift   ], [ 2, c_alt   ]               ], 
    		    [ [ 3, c_control ], [ 4, c_shift ], [ 5, c_alt ] ], 
		    ];
    		
    		var _cur_mod  = MOD_KEY.ctrl  * key_mod_press(CTRL)
    		              + MOD_KEY.shift * key_mod_press(SHIFT)
    		              + MOD_KEY.alt   * key_mod_press(ALT)
    		              + MOD_KEY.comm  * key_mod_press(COMM)
    		
    		var _cmod = _cur_mod == MOD_KEY.none? hk_modifiers : _cur_mod;
    		
    		draw_set_text(f_hotkey, fa_center, fa_center);
			gpu_set_tex_filter(true);
			
    		for (var i = 0, n = array_length(keys); i < n; i++) {
    			var _key = keys[i];
    			var _kx  = _ksx + _key.x * ks;
    			var _ky  = _ksy + _key.y * ks;
    			var _kw  = _key.w * ks;
    			var _kh  = _key.h * ks;
    			var _vk  = _key.vk;
    			
    			_kx += _kw / 2 - (_kw - _kp) / 2;
    			_ky += _kh / 2 - (_kh - _kp) / 2;
    			_kw -= _kp;
    			_kh -= _kp;
    			
    			if(_vk == -1) {
    				draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, CDEF.main_black, 0.3);
    				continue;
    			}
    			
    			var _tc  = COLORS._main_text_sub;
    			var _hov = pHOVER && point_in_rectangle(mx, my, _kx - _kp       + 1, _ky - _kp       + 1, 
    			                                                _kx + _kp + _kw - 1, _ky + _kp + _kh - 1);
    			
    			switch(_vk) {
        			case vk_control: 
        				_sel = bool(MOD_KEY.ctrl & _cmod);
        				
        				draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, _sel? c_control : kc_control);
        				_tc = _sel? kc_control : c_control;
        				
        				if(mouse_lpress(pFOCUS && _hov)) hk_modifiers ^= MOD_KEY.ctrl;
        				break;
        				
        			case vk_shift:
        				_sel = bool(MOD_KEY.shift & _cmod);
        				
        				draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, _sel? c_shift : kc_shift);
        				_tc = _sel? kc_shift : c_shift;
        				
        				if(mouse_lpress(pFOCUS && _hov)) hk_modifiers ^= MOD_KEY.shift;
        				break;
        					
        			case vk_alt:
        				_sel = bool(MOD_KEY.alt & _cmod);
        				
        				draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, _sel? c_alt : kc_alt);
        				_tc = _sel? kc_alt : c_alt;
        				
        				if(mouse_lpress(pFOCUS && _hov)) hk_modifiers ^= MOD_KEY.alt;
        				break;
        					
        			case vk_command:
        				_sel = bool(MOD_KEY.comm & _cmod);
        				
        				draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, _sel? c_comm : kc_comm);
        				_tc = _sel? kc_comm : c_comm;
        				
        				if(mouse_lpress(pFOCUS && _hov)) hk_modifiers ^= MOD_KEY.comm;
        				break;
        					
        			default:
	        			if(has(_keyUsing, _vk)) {
	        				if(_hov) setTOOLTIP(new tooltipHotkey_multiple(_keyUsing[$ _vk], _cmod));
	        				
	        				if(has(_keyUsing[$ _vk], _cmod)) {
	        					draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, CDEF.main_ltgrey);
	        					draw_sprite_stretched_add(THEME.ui_panel, 1, _kx, _ky, _kw, _kh, c_white, 0.1);
	        					_tc = COLORS._main_text_on_accent;
		        				
		        				if(_hov) {
		        					var _act = _keyUsing[$ _vk][$ _cmod];
		        					
		        					if(mouse_lpress(pFOCUS)) {
		        						if(hotkey_focus_index >= array_length(_act))
		        							hotkey_focus_index = 0;
		        							
		        						hotkey_focus           = _act[hotkey_focus_index];
		        						hotkey_focus_highlight = _act[hotkey_focus_index];
		        						hotkey_focus_high_bg   = 1;
		        						
		        						hotkey_focus_index++;
		        					}
		        				}
	        				} else {
	        					draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, CDEF.main_black);
	        					_tc  = COLORS._main_text_sub;
	        				}
	        				
	        			} else {
	        				draw_sprite_stretched_ext(THEME.ui_panel, 0, _kx, _ky, _kw, _kh, CDEF.main_black);
	        				_tc  = COLORS._main_text_sub;
	        				
	        				if(_hov) setTOOLTIP(new tooltipHotkey_assign(noone, key_get_name(_vk, _cmod)));
	        			}
    			}
    			
    			if(has(_keyUsing, _vk)) {
    			    var _mkx = _kx + ui(6);
    			    var _mky = _ky + ui(6);
    			    
    			    var _modKeys = _keyUsing[$ _vk];
    			    for( var j = 0, m = array_length(_mod_arr); j < m; j++ ) {
    			        var _md = _mod_arr[j];
    			        if(!has(_modKeys, _md)) continue;
    			        
    			        var _mspr = _mod_clr[j];
    			        for( var k = 0, p = array_length(_mspr); k < p; k++ )
    			            draw_sprite_ui(THEME.circle_hotkey, _mspr[k][0], _mkx, _mky, 1, 1, 0, _mspr[k][1]);
    			        _mkx += ui(5);
    			    }
    			}
				
    			draw_sprite_stretched_add(THEME.ui_panel, 1, _kx, _ky, _kw, _kh, c_white, 0.1 + _hov * 0.2);
    			
    			if(is_string(_key.key)) {
    				draw_set_text(f_hotkey, fa_center, fa_center, _tc, 1);
    				draw_text_transform_add(_kx + _kw / 2, _ky + _kh / 2, _key.key, .8);
    			}
    		}
    			
			gpu_set_tex_filter(false);
    		
    		var catWidth = ui(200);
    		
    		var _ppx = px;
    		var _ppy = py + hotkey_cont_h;
    		var _ppw = catWidth;
    		var _pph = ph - hotkey_cont_h;
    		
    		hotkey_height = _pph;
    		sp_hotkey_menu.verify(_ppw, _pph);
    		sp_hotkey_menu.setFocusHover(pFOCUS, pHOVER);
    		sp_hotkey_menu.drawOffset(_ppx, _ppy, mx, my);
    		
    		_ppx += catWidth + ui(6);
    		_ppw  = panel_width - (ui(6) + catWidth);
    		
    		if(_title == "-Add Node") {
    			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
    			draw_text_add(_ppx + ui(16), _ppy + ui(12), __txt("Add/Edit node hotkey in the add node dialog."));
    		}
    		
    		var bw = ui(96);
    		var bh = ui(24);
    		var bx = _ppx + _ppw - bw;
    		var by = _ppy;
    		
    		var bt = __txt("Reset All");
    		draw_set_text(f_p4, fa_center, fa_center, COLORS._main_text_sub);
    		if(buttonTextInstant(true, THEME.button_def, bx, by, bw, bh, [mx,my], pHOVER, pFOCUS, "", bt) == 2)
    			hotkey_reset_all();
    		
    		bx -= bw + ui(4);
    		if(hk_page > 0) {
	    		var bt = __txt("Reset Group");
	    		draw_set_text(f_p4, fa_center, fa_center, COLORS._main_text_sub);
	    		if(buttonTextInstant(true, THEME.button_def, bx, by, bw, bh, [mx,my], pHOVER, pFOCUS, "", bt) == 2)
	    			hotkey_reset_cat();
	    		
    		}
    		
    		_ppy += bh + ui(4);
    		_pph -= bh + ui(4);
    		
    		var _sp = hk_page == 0? sp_hotkey_general : sp_hotkey;
    		_sp.verify(_ppw, _pph);
    		_sp.setFocusHover(pFOCUS, pHOVER);
    		_sp.drawOffset(_ppx, _ppy, mx, my);
    	}
    	
    	if(key_press(ord("F"), MOD_KEY.ctrl))
    		tb_search.activate();
	}
	
	static onClose = function() {
	    ds_list_destroy(pref_global);
	}
}

#region command palette
	function prefOpenKey(key) { dialogPanelCall(new Panel_Preference().goto(key)); }
	function prefOpenHotkey(key) {
		var _panel = new Panel_Preference();
		_panel.page_current = 4;
		_panel.setSearch($"key:{key}");
		dialogPanelCall(_panel);
	}
	
	function __regFnPref(name, key) { registerLFunction("Preference", name, "", 0, function(k) /*=>*/ {return prefOpenKey(k)}, key); }
#endregion
