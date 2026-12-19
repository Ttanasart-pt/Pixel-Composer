/// @description init
if(winMan_isMinimized()) exit;
winManStep();

if(!LOADING && PROJECT.active && !PROJECT.safeMode) { //node step
	LIVE_UPDATE = false;
	PROJECT.step();
	
	try {
		if(PANEL_MAIN != 0) PANEL_MAIN.step();
	} catch(e) {
		noti_warning("Step error: " + exception_print(e));
	}
	
	PROJECT.postStep();
	IS_SAVING   = false;
}

#region Hotkey
	if(!HOTKEY_BLOCK && (keyboard_check(vk_anykey) || keyboard_check_released(vk_anykey))) {
		var hotkey_use = !HOTKEY_ACT;
		HOTKEY_ACT = false;
		
		if(hotkey_use) {
			var _toAct   = [];
			var _toActIn = undefined;
			
			repeat(ds_stack_size(FOCUS_STACK)) {
				var _focus_ctx = ds_stack_pop(FOCUS_STACK);
				
				if(has(HOTKEYS, _focus_ctx)) {
					var list = HOTKEYS[$ _focus_ctx];
					
					for( var i = 0, n = array_length(list); i < n; i++ ) {
						var h = list[i];
						var p = h.isPressing();
						if(p == undefined) continue;
						
						if(p._K == noone) h.action(); // Modifier action trigger immediately
						else if(h.interrupt) _toActIn = h;
						else array_push(_toAct, h);
					}
				}
				
				if(_focus_ctx == "Graph" || _focus_ctx == "Nodes")
				for( var i = 0, n = array_length(GRAPH_ADD_NODE_KEYS); i < n; i++ ) {
	        		var h = GRAPH_ADD_NODE_KEYS[i];
	        		if(h.isPressing() != undefined) array_push(_toAct, h);
	        	}
			}
			
			if(_toActIn) {
				_toActIn.action();
				
			} else {
				var _l = array_length(_toAct);
				if(_l == 1) {
					global.FUNCTION_CALL_EVENT.type = "hotkey";
					_toAct[0].action();
					HOTKEY_ACT = true;
					
				} else if(_l > 1) {
					var currK = key_get_name(KEYBOARD_PRESSED, HOTKEY_MOD);
					var menus = array_map(_toAct, function(act,i) /*=>*/ {
						return new MenuItem(act.name, function(h) /*=>*/ {return h.params.action()} ).setParam(act);
					});
					
					if(PREFERENCES.hotkey_use_pie) {
						var pie = pieMenuCall($"hotkey.multi_{currK}", menus);
						if(pie) {
							pie.onEdit = function(hk) /*=>*/ {return prefOpenHotkey(hk)};
							pie.onEditParam = currK;
							pie.activate_key_release = true;
						}
						
					} else {
						array_push(menus, menuItem(__txt("Edit Hotkey") + "...", function(hk) /*=>*/ {return prefOpenHotkey(hk)}).setParam(currK))
						var _menu = menuCall($"hotkey.multi_{currK}", menus);
						_menu.editable = false;
					}
					
					HOTKEY_ACT = true;
				}
			}
		}
	}
	
	ds_stack_clear(FOCUS_STACK);
	ds_stack_push(FOCUS_STACK, 0, FOCUS_STR);
	
	HOTKEY_BLOCK = false;
#endregion

#region File Drop
	if(OS == os_macosx) {		
		file_dnd_set_files(file_dnd_pattern, file_dnd_allowfiles, file_dnd_allowdirs, file_dnd_allowmulti);
		file_dnd_filelist = file_dnd_get_files();
		
		if(file_dnd_filelist != "" && _file_dnd_filelist != file_dnd_filelist) {
			var path  = string_trim(file_dnd_filelist);
			load_file_path(string_splice(path, "\n"));
		}
		
		_file_dnd_filelist = file_dnd_filelist;
	}
#endregion

#region Window
	var _name = filename_name_only(PROJECT.path);
	var _proj = _name == ""? "Untitled" : _name;
	
	var cap = "";
	if(PROJECT.safeMode) cap += "[SAFE MODE] ";
	if(PROJECT.readonly) cap += "[READ ONLY] ";
	cap += _proj + (PROJECT.modified? "*" : "") + " - Pixel Composer";
	
	if(cap != WINDOW_CAPTION) {
		WINDOW_CAPTION = cap;
		window_set_caption(cap);
	}
#endregion

#region Notification
	for( var i = ds_list_size(WARNING) - 1; i >= 0; i-- )
		if(--WARNING[| i].life <= 0) ds_list_delete(WARNING, i);	
#endregion

#region Steam
	if(STEAM_ENABLED) {
		steam_update();
		
		if (steam_is_screenshot_requested()) {
		    var file = $"PixelComposer_{seed_random(6)}.png";
		    screen_save(file);
		    steam_send_screenshot(file, window_get_width(), window_get_height());
		}
		
		if (steam_avatar_id > 0 && STEAM_AVATAR == 0) {
		    var _l_dims    = steam_image_get_size(steam_avatar_id);
		    var _buff_size = _l_dims[0] * _l_dims[1] * 4;
		    var _l_cols    = buffer_create(_buff_size, buffer_fixed, 1);
			var _l_ok      = steam_image_get_rgba(steam_avatar_id, _l_cols, _buff_size);
		
		    if(_l_ok) {
			    var _l_surf = surface_create(_l_dims[0], _l_dims[1]);
			    buffer_set_surface(_l_cols, _l_surf, 0);
			    
				STEAM_AVATAR = sprite_create_from_surface(_l_surf, 0, 0, _l_dims[0], _l_dims[1], false, false, 0, 0);
				surface_free(_l_surf);
		    }
		    
		    buffer_delete(_l_cols);
		}
	}
#endregion

// if(key_press(ord("T"))) print(TriggerAsyncEvent(101));