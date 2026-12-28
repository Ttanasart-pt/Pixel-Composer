#region preference
	globalvar PREFERENCES_DEF, PREFERENCES_DIR;
	
	globalvar PREF_SAVABLE; PREF_SAVABLE = true;
	globalvar PREF_LOADBLE; PREF_LOADBLE = true;
	
	globalvar PREFERENCES; PREFERENCES  = {};
	globalvar HOTKEYS_DATA; HOTKEYS_DATA = {};
	globalvar PREFERENCES_MENUITEMS; PREFERENCES_MENUITEMS = {};
	
	globalvar FILTER_ANIMATION; FILTER_ANIMATION = false;
	globalvar MULTI_WINDOWS; MULTI_WINDOWS    = false; 
	
	function PREF_INIT() {
		#region GENERAL UI
			PREFERENCES.display_scaling					= 1;
			PREFERENCES.text_scaling					= 1;
			
			PREFERENCES.window_x					    = 0;
			PREFERENCES.window_y					    = 0;
			PREFERENCES.window_width					= 1600;
			PREFERENCES.window_height					= 800;
			PREFERENCES.window_maximize					= false;
			PREFERENCES.window_monitor					= "";
			
			PREFERENCES.window_fix					    = false;
			PREFERENCES.window_fix_width				= 1600;
			PREFERENCES.window_fix_height				= 800;
			
			PREFERENCES.window_shadow                   = true;
			PREFERENCES.window_multi                    = true;
			
			PREFERENCES.theme							= "default";
			PREFERENCES.theme_override					= "override";
			PREFERENCES.theme_load_unpack				= true;
			PREFERENCES.theme_boolean                   = 0;
			PREFERENCES.panel_tab_expands               = false;
			
			PREFERENCES.local							= "en";
			PREFERENCES.font_overwrite					= "";
			PREFERENCES.font_overwrite_bold				= "";
			PREFERENCES.font_overwrite_code				= "";
			
			PREFERENCES.ui_framerate					= 120;
			PREFERENCES.ui_framerate_non_focus			= 30;
			PREFERENCES.path_resolution					= 32;
			PREFERENCES.move_directory					= false;
			
			PREFERENCES.notification_time				= 180;
			PREFERENCES.notify_load_version				= true;
			PREFERENCES.show_crash_dialog				= false;
			
			PREFERENCES.test_mode						= false;
			PREFERENCES.use_legacy_exception			= false;
			
			PREFERENCES.auto_save_time					= 300;
			PREFERENCES.auto_save_location              = "%DIR%/Autosave";
		
			PREFERENCES.caret_blink						= 0.75;
		
			PREFERENCES.textbox_shake					= 0;
			PREFERENCES.textbox_particle				= 0;
			
			PREFERENCES.check_update				    = 1;
			
			PREFERENCES.tutorial_mode                   = true;
		#endregion
				
		#region IO
					
			PREFERENCES.double_click_delay              = 0.25;
			PREFERENCES.mouse_wheel_speed               = 1.00;
			PREFERENCES.gesture_enabled                 = true;
			PREFERENCES.gesture_pan_sensitivity         = 1.5;
			PREFERENCES.gesture_zoom_sensitivity        = 1;
			
			PREFERENCES.pen_pool_delay                  = 1;
			PREFERENCES.slider_lock_mouse               = os_type == os_windows;
			
			PREFERENCES.keyboard_repeat_start           = 0.50;
			PREFERENCES.keyboard_repeat_speed           = 0.10;
			PREFERENCES.keyboard_double_delay           = 0.25;
			PREFERENCES.keyboard_check_sweep            = true;
			PREFERENCES.keyboard_capture_raw            = true;
			PREFERENCES.keyboard_capture_direct         = false;
			
			PREFERENCES.file_watcher_delay              = 0.1;
			
		#endregion
		
		#region DIALOG
			PREFERENCES.menu_use_pie                = true;
			PREFERENCES.hotkey_use_pie              = true;
			
			PREFERENCES.node_recents_amount         = 100;
				
			PREFERENCES.show_splash                 = true;
			PREFERENCES.splash_expand_recent        = false;
			PREFERENCES.splash_show_thumbnail       = false;
			PREFERENCES.splash_page                 = 1;
			
			PREFERENCES.dialog_add_node_view        = 1;
			PREFERENCES.dialog_add_node_grouping    = 2;
			PREFERENCES.dialog_add_node_icon        = true;
			
			PREFERENCES.dialog_add_node_width       = 600;
			PREFERENCES.dialog_add_node_height      = 400;
			PREFERENCES.dialog_add_node_search_high = true;
			PREFERENCES.dialog_add_node_search_fav  = false;
			PREFERENCES.dialog_add_node_search_typ  = true;
			PREFERENCES.dialog_add_node_pie         = [ "Node_Shape", "Node_Canvas_S" ];
			PREFERENCES.dialog_add_node_collection  = true;
			
			PREFERENCES.add_node_page               = 0;
			PREFERENCES.add_node_subpage            = 0;
			PREFERENCES.add_node_remember           = true;
			
			PREFERENCES.file_explorer_view          = FILE_EXPLORER_VIEW.list;
			PREFERENCES.use_native_file_browser     = os_type == os_windows;
			
			PREFERENCES.color_selector_slider_type  = 0;
			PREFERENCES.color_selector_range_type   = 0;
		#endregion
		
		#region PANEL
			PREFERENCES.panel_lock        = false;
			PREFERENCES.panel_show_hotkey = true;
			
			PREFERENCES.panel_reset_view_on_display_refresh = true;
			PREFERENCES.panel_layout_file                 = "__default";
			
			PREFERENCES.panel_graph_dragging              = MOD_KEY.alt;
			PREFERENCES.panel_graph_group_require_shift   = true;
			PREFERENCES.panel_graph_paste_inline          = true;
			PREFERENCES.panel_graph_show_control          = false;
		
			PREFERENCES.graph_zoom_smoooth                =  4;
			PREFERENCES.graph_zoom_simplify               = .5;
			PREFERENCES.graph_open_group_in_tab           = false;
			PREFERENCES.graph_path_preview_resolution     = 32;
			
			PREFERENCES.panel_preview_dragging            = MOD_KEY.alt;
			PREFERENCES.panel_preview_show_real_fps       = false;
			PREFERENCES.panel_preview_show_tiles          = false;
			PREFERENCES.panel_preview_toolbar_horizontal  = false;
			
			PREFERENCES.panel_menu_draw_bg                = !MAC;
			PREFERENCES.panel_menu_show_profile           = true;
			PREFERENCES.panel_menu_show_addon             = true;
			PREFERENCES.panel_menu_show_command           = true;
			PREFERENCES.panel_menu_show_workspace         = true;
			
			PREFERENCES.panel_menu_resource_monitor       = false;
			PREFERENCES.panel_menu_right_control          = os_type != os_macosx;
			
			PREFERENCES.panel_menu_palette_node_size      = 20;
			
			PREFERENCES.inspector_draw_key                = false;
			PREFERENCES.inspector_focus_on_double_click   = true;
			PREFERENCES.inspector_view_default            = INSP_VIEW_MODE.compact;
			PREFERENCES.inspector_show_node_chain         = false;
			PREFERENCES.inspector_show_section_toggle     = false;
			PREFERENCES.inspector_expand_section          = true;
			
			PREFERENCES.node_show_render_status           = false;
			PREFERENCES.node_show_time                    = true;
			
			PREFERENCES.expand_hover                      = false;
		
			PREFERENCES.collection_animated               = true;
			PREFERENCES.collection_label                  = true;
			PREFERENCES.collection_name_force_cut         = true;
			PREFERENCES.collection_preview_speed          = 60;
			PREFERENCES.collection_scale                  = 1;
			PREFERENCES.collection_show_dep               = false;
			
			PREFERENCES.palette_stretch                   = false;
			
			PREFERENCES.pan_mouse_key                     = mb_middle;
			PREFERENCES.panel_outline_accent              = true;
			
			PREFERENCES.panel_animation_separate          = 5;
			PREFERENCES.panel_animation_frame             = true;
			PREFERENCES.panel_animation_quan_scale        = false;
			PREFERENCES.panel_animation_key_override      = true;
			PREFERENCES.panel_animation_overflow          = false;
			
			PREFERENCES.panel_force_on_escape             = false;
			
			PREFERENCES.widget_draw_favourite             = true;
			
			PREFERENCES.WIDGET_RIGHT_BUTTONS              = [ "Reset", "Set Default", "Expression", "Bypass", "Favourite" ];
			PREFERENCES.WIDGET_RIGHT_ANIM_BUTTONS         = [ "Loop", "Driver", "Previous Key", "Toggle Key", "Next Key" ];

			PREFERENCES.widget_draw_order                 = [ "Reset", "Set Default" ];
			PREFERENCES.widget_draw_order_anim            = [ "Driver", "Toggle Key" ];
			
			PREFERENCES.widget_exp_draw_order             = [ "Reset", "Set Default" ];
			PREFERENCES.widget_exp_draw_order_anim        = [ "Loop", "Driver", "Previous Key", "Toggle Key", "Next Key" ];
			
			PREFERENCES.widget_draw_reset                 = true;
			PREFERENCES.widget_draw_default               = true;
			
			PREFERENCES.workshop_run_profile_graph        = false;
			
			PREFERENCES.nodes_panel_show_preview          = false;
		#endregion
		
		#region WIDGET
		
			PREFERENCES.textbox_incremental             = true;
			PREFERENCES.textbox_slide_speed             = 1;
			PREFERENCES.widget_autocomplete_delay       = 500;
			PREFERENCES.checkbox_label                  = true;
			PREFERENCES.alt_picker						= true;
			
			PREFERENCES.curvebox_default_height         = 200;
			PREFERENCES.curvebox_full_width             = true;
		
		#endregion
		
		#region NODES
			PREFERENCES.node_add_select        = true;
			
			PREFERENCES.node_param_show        = false;
			PREFERENCES.node_param_width       = 192;
			PREFERENCES.node_3d_preview_size   = 256;
			
			PREFERENCES.node_def_dim_unit      = 1;
			PREFERENCES.node_def_depth         = 1;
			PREFERENCES.node_def_oversample    = 0;
			PREFERENCES.node_def_interpolation = 0;
			
			PREFERENCES.node_def_height        = 128;
		
		#endregion
		
		#region SAVE
			PREFERENCES.save_file_minify				= true;
			PREFERENCES.save_backup						= 1;
			PREFERENCES.save_thumbnail					= false;
			PREFERENCES.save_thumbnail_size             = 256;
			PREFERENCES.save_layout						= false;
			PREFERENCES.save_compress                   = true;
			PREFERENCES.save_auto                       = false;
		
			PREFERENCES.save_preview_settings           = true;
			PREFERENCES.save_graph_settings             = true;
			
			PREFERENCES.export_max_speed                = true;
		#endregion
		
		#region MISC
			
			PREFERENCES.render_all_export				= true;
			PREFERENCES.render_max_time					= 1/50;
			PREFERENCES.clear_temp_on_close				= true;
		
			PREFERENCES.show_supporter_icon				= true;
			PREFERENCES.welcome_file_order				= [ "Getting started", "Sample Projects" ];
			PREFERENCES.welcome_file_closed				= [];
		
			PREFERENCES.process_maker_audio_dir         = "";
		#endregion
		
		#region PATHS
		
			PREFERENCES.temp_path               = "%DIR%/temp/";
			
			PREFERENCES.imagemagick_path        = "%APP%/ImageMagick/";
			PREFERENCES.imagemagick_path_       = "";
			PREFERENCES.imagemagick_path_direct = "";
			
			PREFERENCES.webp_path               = "%APP%/webp/";
			PREFERENCES.webp_path_              = "";
			PREFERENCES.webp_path_direct        = "";
			
			PREFERENCES.gifski_path             = "%APP%/gifski/";
			PREFERENCES.gifski_path_            = "";
			PREFERENCES.gifski_path_direct      = "";
			
			PREFERENCES.ffmpeg_path			    = "%APP%/ffmpeg/";              
			PREFERENCES.ffmpeg_path_            = "";
			PREFERENCES.ffmpeg_path_direct      = "";
				// D:/Project/MakhamDev/LTS-PixelComposer/PixelComposer/datafiles/ffmpeg/win/ffmpeg.exe
			
			PREFERENCES.file_explorer             = "";
			PREFERENCES.dialog_path               = "";
			PREFERENCES.process_maker_export_path = "";
			
			PREFERENCES.test_dir            = "D:/Project/MakhamDev/LTS-PixelComposer/TEST/Others";
			
			PREFERENCES.path_assets         = [];
			PREFERENCES.path_fonts          = [];
			PREFERENCES.path_welcome        = [];
			
			PREFERENCES.versions			= {};
		
		#endregion
		
		#region PROJECT
			PREFERENCES.project_animation_duration  = 30;
			PREFERENCES.project_animation_framerate = 30;
			
			PREFERENCES.project_previewGrid = {
				show	   : false,
				snap	   : false,
				size	   : [ 16, 16 ],
				opacity    : .5,
				color      : cola(#6d6d81),
				
				pixel      : false,
				pixelAlway : false,
				pixelScale : 16,
				pixelAlpha : .5,
				pixelColor : cola(#6d6d81),
				
				d3_show    : true, 
				d3_opacity : .75, 
				d3_scale   : 8, 
				d3_color   : c_white, 
			}
			
			PREFERENCES.project_previewSetting = {
				bg_type     :  1,
				bg_color    : -1,
				bg_color_ch : -1,
				bg_color_3d : -1,
				
				show_info         : true,
				show_view_control : 1,
				status_display    : 2,
				color_format      : 0,
				
				show_ruler    : false, 
				ruler_color   : -1, 
				ruler_spacing :  8, 
				
				d3_tool_snap          : false,
	            d3_tool_snap_position : 1,
	            d3_tool_snap_rotation : 15,
	            
	            tool_always_l : false,
	            tool_always_r : false,
	            
	            quick_nav : false, 
			}
			
			PREFERENCES.project_graphGrid = {
				snap_node   : false,
				snap_dist   : 16,
				
				show	    : true,
				show_origin : false,
				snap	    : true,
				
				size	    : 16,
				color       : ca_white,
				opacity     : 0.05,
				highlight   : 8,
			}
			
			PREFERENCES.project_graphDisplay = {
				show_grid         : true,
				show_view_control : 1,
				
				show_dimension    : true,
				show_compute      : true,
				node_meta_view    : 1, 
				
				avoid_label       : false,
				preview_scale     : 100,
				
				highlight         : false,
				
				show_tooltip      : true,
				show_topbar       : true, 
			}
			
			PREFERENCES.project_graphConnection = {
				type : 0, 
				
				line_width			: 1,
				line_sample			: 1,
				line_corner			: 4,
				line_aa				: 2,
				line_highlight		: 0,
				line_highlight_fade	: 0.75,
				line_highlight_all	: false,
				line_extend			: 16,
				
				connect_on_create   : false, 
			}
			
			PREFERENCES.project_animationDisplay = {
				show_nodes          : true,
				node_name_type      : 0, 
				view_context        : 0, 
				stat_line           : true, 
				
				active_region       : true,
				
				ease_draw_scale     : 2,  
				keyframe_draw_scale : 1, 
				
				default_interpolation : 0, 
			}
		#endregion
		
		#region VIDEO
			PREFERENCES.video_mode   = false;
			PREFERENCES.video_title  = "";
			PREFERENCES.video_topics = [];
			
			PREFERENCES.annotation   = false;
		#endregion
		
		#region PERMISSION
			PREFERENCES.trust_level         = 1;
			PREFERENCES.untrust_safe        = false;
			PREFERENCES.allowed_premission  = [];
			PREFERENCES.whitelist_author    = [];
			PREFERENCES.whitelist_domain    = [];
			PREFERENCES.whitelist_directory = [];
		#endregion
		
		#region FILE SELECTOR
			PREFERENCES.fs_grid_size = 104;
		#endregion
		
		PREFERENCES_DEF = variable_clone(PREFERENCES);
		
		global.menuItems_pie_add_node = [
			"graph_add_Node_Shape", 
			"graph_add_Node_Canvas_S"
		];
	}
	
#endregion

#region recent files
	globalvar RECENT_FILES, RECENT_FILE_DATA;
	RECENT_FILES	 = ds_list_create();
	RECENT_FILE_DATA = ds_list_create();
	
	function RECENT_SAVE() {
		var map = ds_map_create();
		var l   = ds_list_create();
		ds_list_copy(l, RECENT_FILES);
		ds_map_add_list(map, "Recents", l);
		
		var path = DIRECTORY + "recent.json";
		var file = file_text_open_write(path);
		file_text_write_string(file, json_encode_minify(map));
		file_text_close(file);
		ds_map_destroy(map);
	}
	
	function RECENT_LOAD() {
		var path = DIRECTORY + "recent.json";
		if(!file_exists_empty(path)) return;
		
		var file = file_text_open_read(path);
		var load_str = "";
		while(!file_text_eof(file)) {
			load_str += file_text_readln(file);
		}
		file_text_close(file);
		var map = json_decode(load_str);
		
		if(ds_map_exists(map, "Recents")) {
			var l = map[? "Recents"];
			ds_list_clear(RECENT_FILES);
			
			for(var i = 0; i < ds_list_size(l); i++) {
				if(!file_exists_empty(l[| i])) continue;
				ds_list_add(RECENT_FILES, l[| i]);
			}
		}
		
		RECENT_REFRESH();
	}
	
	function RECENT_REFRESH() {
		for( var i = 0; i < ds_list_size(RECENT_FILE_DATA); i++ ) {
			var d = RECENT_FILE_DATA[| i];
			if(sprite_exists(d.spr)) sprite_delete(d.spr);
			if(surface_exists(d.thumbnail)) surface_free(d.thumbnail);
		}
		
		ds_list_clear(RECENT_FILE_DATA);
		
		for( var i = 0; i < ds_list_size(RECENT_FILES); i++ ) {
			var p = RECENT_FILES[| i];
			RECENT_FILE_DATA[| i] = new FileObject(p);
		}
	}
#endregion

#region save load
	globalvar PREF_VERSION, PREF_UPDATES;
	PREF_UPDATES = [
		{
			version: 0,
			exists: function() /*=>*/  {return file_exists(DIRECTORY + "keys.json")},
			update: function() /*=>*/ {
				var _pth_k = DIRECTORY + "keys.json";
				var _pth_h = DIRECTORY + "hotkeys.json";
				var _pth_d = DIRECTORY + "default_project.json";
				
				if(file_exists(_pth_k)) file_copy(_pth_k, PREFERENCES_DIR + "keys.json");
				if(file_exists(_pth_h)) file_copy(_pth_h, PREFERENCES_DIR + "hotkeys.json");
				if(file_exists(_pth_d)) file_copy(_pth_d, PREFERENCES_DIR + "default_project.json");
			}
		},
	];
	
	function PREF_LOAD_INIT() {
		var xdpi = display_get_dpi_x();
		var disp = clamp(xdpi / 72, 1, 2);
		
		PREFERENCES.display_scaling = disp;
		
		PREFERENCES.window_width       = min(display_get_width(),  PREFERENCES.window_width  * disp);
		PREFERENCES.window_height      = min(display_get_height(), PREFERENCES.window_height * disp);
		
		PREFERENCES.window_fix_width   = PREFERENCES.window_width;
		PREFERENCES.window_fix_height  = PREFERENCES.window_height;
		
		if(disp > 1) PREFERENCES.theme = "default HQ";
		
		if(MAC) { // mac default
			PREFERENCES.display_scaling = 2;          PREFERENCES_DEF.display_scaling = PREFERENCES.display_scaling;
			PREFERENCES.theme = "default Mac Retina"; PREFERENCES_DEF.theme = PREFERENCES.theme;
		}
		
		print($"Init with theme {PREFERENCES.theme}")
	}
	
	function PREF_UPDATE() {
		directory_verify(PREFERENCES_DIR);
		var _oldest = -1;
		
		for (var i = 0, n = array_length(PREF_UPDATES); i < n; i++) {
			var _pf = PREF_UPDATES[i];
			if(_pf.exists()) {
				_oldest = i;
				break;
			}
		}
		
		if(_oldest == -1) return;
		for(var i = _oldest; i >= 0; i--) {
			var _pf = PREF_UPDATES[i];
			_pf.update();
		}
	}
	
	function PREF_SAVE() {
		if(DEMO)          return;
		if(!PREF_SAVABLE) return;
		if(IS_CMD)        return;
		
		directory_verify($"{DIRECTORY}Preferences");
		directory_verify($"{DIRECTORY}Preferences/{PREF_VERSION}");
		
		PREFERENCES.window_maximize	 = window_is_maximized;
		PREFERENCES.window_width	 = max(960, window_minimize_size[0]);
		PREFERENCES.window_height	 = max(600, window_minimize_size[1]);
		PREFERENCES.window_monitor   = window_monitor;
		
		PREFERENCES.add_node_page    = ADD_NODE_PAGE;
		PREFERENCES.add_node_subpage = ADD_NODE_SUBPAGE;
		
		json_save_struct( PREFERENCES_DIR + "keys.json",            PREFERENCES,           true );
		json_save_struct( PREFERENCES_DIR + "menu_items.json",      PREFERENCES_MENUITEMS, true );
		json_save_struct( PREFERENCES_DIR + "default_project.json", PROJECT_ATTRIBUTES,    true );
		json_save_struct( DIRECTORY + "commands.json",              RECENT_COMMANDS,       true );
		json_save_struct( DIRECTORY + "Nodes/fav.json",             NODE_FAV,              true );
		json_save_struct( DIRECTORY + "Nodes/recent.json",          global.RECENT_NODES,   true );
		
		hotkey_serialize();
	}
	
	function PREF_LOAD() {
		if(DEMO)          { PREF_LOAD_INIT(); return; }
		if(!PREF_LOADBLE) { PREF_LOAD_INIT(); return; }
		
		try {
			directory_verify($"{DIRECTORY}Preferences");
			
			if(!directory_exists(PREFERENCES_DIR)) PREF_UPDATE();
			
			var path = filename_combine(PREFERENCES_DIR, "keys.json");
			// show_message($"[{file_exists(path)}]: {path}");
			
			if(file_exists(path)) {
				var _map = json_load_struct(path);
				var _prf = struct_has(_map, "preferences")? _map.preferences : _map;
				
				struct_override(PREFERENCES, _prf);
				if(!IS_CMD) print($"Loaded theme: {PREFERENCES.theme}")
				
				if(!directory_exists($"{DIRECTORY}Themes/{PREFERENCES.theme}"))
					PREFERENCES.theme = "default";
				
				PREFERENCES.display_scaling = max(PREFERENCES.display_scaling, .5);
				PREFERENCES.text_scaling    = max(PREFERENCES.text_scaling,    .5);

			} else
				PREF_LOAD_INIT();
			
			useDefaultLocale(PREFERENCES.local == "en");
			
			THEME_DEF  = PREFERENCES.theme == "default";
			FONT_DEF   = THEME_DEF && LOCALE_DEF && 
				PREFERENCES.display_scaling == 1 && 
				PREFERENCES.text_scaling    == 1 && 
				PREFERENCES.font_overwrite  == "";
			
			// FONT_DEF = true;
			
			directory_verify(filepath_resolve(PREFERENCES.temp_path));
			
			if(PREFERENCES.move_directory) directory_set_current_working(DIRECTORY);
			
			__initProjectAttr();
			if(IS_CMD) return;
			
			hotkey_deserialize();
			
			TESTING = PREFERENCES[$ "test_mode"] ?? false;
			
			var path = filename_combine(PREFERENCES_DIR, "menu_items.json");
			if(file_exists(path)) {
				var _map = json_load_struct(path);
				PREFERENCES_MENUITEMS = _map;
			}
			
			var fsPath = filename_combine(PREFERENCES_DIR, "fs.json");
			if(file_exists(fsPath)) {
				var fsPref = json_load_struct(fsPath);
				fsPref.ui_scale = UI_SCALE;
				json_save_struct(fsPath, fsPref);
			}
			
			if(RUN_IDE) {
				ADD_NODE_PAGE    = PREFERENCES.add_node_page;
				ADD_NODE_SUBPAGE = PREFERENCES.add_node_subpage;
			}
			
			RECENT_COMMANDS = json_load_struct(DIRECTORY + "commands.json", []);
			
		} catch(e) {
			var _dir = $"{DIRECTORY}Preferences";
			
			print($"Loading preference failed. Backup and delete {DIRECTORY} folder and re-start the software. [{e}]")
			PREFERENCES = variable_clone(PREFERENCES_DEF);
			useDefaultLocale(true);
			
			THEME_DEF   = true;
			FONT_DEF    = true;
			
			PREF_SAVABLE = false;
		}
		
	}
	
	function PREF_APPLY() {
		if(PREFERENCES.double_click_delay > 1)
			PREFERENCES.double_click_delay /= 60;
		
		TESTING = struct_try_get(PREFERENCES, "test_mode", false);
		if(TESTING && GM_build_type == "run")
			log_message("PREFERENCE", "Dev mode enabled", function() /*=>*/ {return THEME.dev_mode});
		
		if(PREFERENCES.use_legacy_exception) resetException() else setException();
		
		#region window position/size
			var dw = display_get_width();
			var dh = display_get_height();
			
			var cx = dw / 2;
			var cy = dh / 2;
			
			var ww = PREFERENCES.window_fix? PREFERENCES.window_fix_width  : PREFERENCES.window_width;
			var hh = PREFERENCES.window_fix? PREFERENCES.window_fix_height : PREFERENCES.window_height;
			
			if(OS != os_macosx) {
				ww = min(ww, dw);
				hh = min(hh, dh);
			}
			
			window_minimize_size = [ ww, hh ];
			MULTI_WINDOWS        = false;
			
			if(OS == os_windows) {
				DISPLAY_DATA  = display_measure_all();
				MULTI_WINDOWS = PREFERENCES.window_multi;
				// if(!code_is_compiled()) MULTI_WINDOWS = false;
				
				if(is_array(DISPLAY_DATA))
				for( var i = 0, n = array_length(DISPLAY_DATA); i < n; i++ ) {
					var _m = DISPLAY_DATA[i];
					if(!is_array(_m) || array_length(_m) < 10) continue;
					
					if(PREFERENCES.window_monitor == _m[9]) { // put the window in the last active monitor
						cx = _m[0] + _m[2] / 2;
						cy = _m[1] + _m[3] / 2;
					}
				}
				
			} 
			
			if(OS == os_macosx) {
				if(RUN_IDE) {
					if(code_is_compiled()) {
						PREFERENCES.display_scaling = 2;
						PREFERENCES.theme = "default Mac Retina";
						
					} else {
						PREFERENCES.display_scaling = 1;
						PREFERENCES.theme = "default Mac";
					}
				}
				
				window_set_size(ww, hh);
				mac_window_center(window_handle());
				
			} else {
				var wx = cx - ww / 2;
				var wy = cy - hh / 2;
				window_set_rectangle(wx, wy, ww, hh);
			}
			
			if(PREFERENCES.window_maximize) winMan_Maximize();
			window_refresh();
			
			if(OS == os_linux && !IS_CMD) CLICK_REFRESH = true;
		#endregion
		
		if(PREFERENCES.check_update) checkVersion();
	}
	
	function PREF_PERSIST_SAVE() {
		var perstPath = APP_DIRECTORY + "persistPreference.json";
		json_save_struct(perstPath, PRESIST_PREF);
	}
#endregion

#region get set
	function getPreference(_k, _pref = PREFERENCES) {
		var _sep = string_splice(_k, ".");
		var _pnt = _pref;
		
		for( var i = 0, n = array_length(_sep); i < n; i++ ) {
			var _s = _sep[i];
			if(!struct_has(_pnt, _s)) return noone;
			_pnt = _pnt[$ _s];
		}
		
		return _pnt;
	}
	
	function setPreference(_k, _v) {
		var _sep = string_splice(_k, ".");
		var _pnt = PREFERENCES;
		
		for( var i = 0, n = array_length(_sep); i < n; i++ ) {
			var _s = _sep[i];
			if(!has(_pnt, _s)) {
				print($"Setting prefkey {_k} error: key not found.")
				return noone;
			}
			
			if(i == n - 1) _pnt[$ _s] = _v;
			else _pnt = _pnt[$ _s];
		}
		
		PREF_SAVE();
	}
#endregion

#region version check
    function checkVersion() {
        if(!os_is_network_connected()) return;
        NEW_VERSION = false;
        
        asyncCall(http_get(DOWNLOAD_LINKS), function(_param, _data) /*=>*/ {
            var sta  = _data[? "status"];
            var res  = _data[? "result"];
            if(sta < 0) return;
            
			var vers = json_try_parse(res, []);
			if(array_invalid(vers)) return;
			
			var  d = array_safe_get(vers, 0);
			var _v = floor(d[$ "buildNumber"] ?? 0);
			NEW_VERSION = _v > BUILD_NUMBER;
        });
    }
#endregion

#region library
	
	globalvar LIB_DATA; LIB_DATA = {
		"FFmpeg": {
			extension : ".mp4", 
            "Windows" : { link   : "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-full.7z",
				          tfile  : "./bin/ffmpeg.exe", },
				
            "Linux"   : { link   : "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz",
				          tfile  : "./bin/ffmpeg", },
			
            "MacOS"   : { link   : "brew install ffmpeg",
             	          tfile  : "", }
		}, 
		
		"imagemagick" : {
			extension : "", 	
			"Windows" : { link   : "https://imagemagick.org/download/",
				          tfile  : "", },
				
            "Linux"   : { link   : "https://imagemagick.org/download/",
				          tfile  : "", },
			
            "MacOS"  : { link   : "brew install magick",
             	          tfile  : "", }
		},
		
		"webp" : {
			extension : ".webp",	
			"Windows" : { link   : "https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.6.0-windows-x64.zip",
				          tfile  : "webpmux.exe", },
				
            "Linux"   : { link   : "https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.6.0-linux-x86-64.tar.gz",
				          tfile  : "webpmux", },
			
            "MacOS"  : { link   : "brew install webpmux",
             	          tfile  : "",  }
		},
		
		"gifski" : {
			extension : ".gif",	
			"Windows" : { link   : "https://github.com/ImageOptim/gifski/releases/download/1.34.0/gifski-1.34.0.tar.xz",
				          tfile  : "gifski.exe", },
				
            "Linux"   : { link   : "https://github.com/ImageOptim/gifski/releases/download/1.34.0/gifski-1.34.0.tar.xz",
				          tfile  : "gifski", },
			
            "MacOS"  : { link   : "brew install gifski",
             	          tfile  : "",  }
		},
		
	};
	
	function libHeader(lib = "FFmpeg") {
		libName  = lib;
		libLabel = new Inspector_Custom_Renderer(function(_x, _y, _w, _m, _hover, _focus) {
			var hh = ui(32);
			
			var cc  = COLORS._main_value_negative;
			var txt = $"Missing {libName} library.";
			
			draw_sprite_stretched_ext(THEME.box_r2, 0, _x, _y, _w, hh, cc, .1);
			draw_sprite_stretched_ext(THEME.box_r2, 1, _x, _y, _w, hh, cc,  1);
			
			draw_set_text(f_p2, fa_left, fa_center, cc);
			draw_text_add(_x + ui(8), _y + hh / 2, __txt(txt));
			
			var bw = max(ui(48), _w / 3);
			var bh = hh - ui(8);
			var bx = _x + _w - ui(4) - bw;
			var by = _y + ui(4);
			
			if(buttonInstant(THEME.button_def, bx, by, bw, bh, _m, _hover, _focus, "", noone, 0, 0, 1, 1, cc) == 2)
				libCheck(libName);
			
			draw_set_text(f_p2, fa_center, fa_center, COLORS._main_text);
			draw_text_add(bx + bw / 2, by + bh / 2, "More info...");
			
			return hh;
		}).setVisible(false);
	
	}
	
	function libCheck(_lib = "FFmpeg", _exe = undefined) {
		if(libLabel) {
			libName = _lib;
			libLabel.setVisible(false);
		}
		
		var _libLow   = string_lower(_lib);
		var _libNam   = _exe ?? _libLow;
		var _key      = $"{_libLow}_path";
		var _key_prev = $"{_key}_";
		var _key_dirr = $"{_key}_direct";
		
		if(PREFERENCES[$ _key_prev] != PREFERENCES[$ _key])    // changed path, reset direct position
			PREFERENCES[$ _key_dirr] = "";
		else if(file_exists_empty(PREFERENCES[$ _key_dirr]))   // same path, direct position exists
			return PREFERENCES[$ _key_dirr];
		
		var _ldir  = filepath_resolve(PREFERENCES[$ _key]);
		var _lpath = "";
		var _fnam  = $"{_libNam}.exe";
		
		if(OS == os_linux) {
			_ldir = string_lower(_ldir);
			_fnam = _libNam;
		}
		
		switch(OS) {
			case os_windows : 
			case os_linux   : 
				if(file_exists(_ldir) && filename_name(_ldir) == _fnam)
					_lpath = _ldir; 
				
				else if(directory_exists(_ldir)) {
					if(!string_ends_with(_ldir, "/")) _ldir += "/";
					_lpath = directory_search_file(_ldir, _fnam, 2); 
				}
				break;
				
			case os_macosx  : _lpath = $"/opt/homebrew/bin/{_exe ?? _libLow}"; break;
		}
		
		if(file_exists_empty(_lpath)) {
			var upd = PREFERENCES[$ _key_prev] != PREFERENCES[$ _key] || PREFERENCES[$ _key_dirr] != _lpath;
			PREFERENCES[$ _key_prev] = PREFERENCES[$ _key];
			PREFERENCES[$ _key_dirr] = _lpath;
			if(upd) PREF_SAVE();
			
			if(OS == os_linux) shell_execute("", $"chmod +x {_lpath}");
			
			return _lpath;
		}
		
		if(libLabel) libLabel.setVisible(true);
		
		if(!has(LIB_DATA, _lib)) return -1;
		
		var _libdata = LIB_DATA[$ _lib];
		var _ext     = _libdata.extension;
			
		var _link  = _libdata[$ os_type_sting(OS)].link;
		var _tfile = _libdata[$ os_type_sting(OS)].tfile;
		
		var dia = dialogCall(o_dialog_export_library_missing);
		if(dia) dia.setData(self, _lib, _link, _ldir, _ext, _tfile);
		return -1;
	}
#endregion