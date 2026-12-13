#region globals
	enum CANVAS_SIZE {
		individual,
		minimum,
		maximum
	}
	
	enum CANVAS_SIZING {
		padding,
		scale
	}

#endregion

function Node_create_Image_Sequence(_x, _y, _group = noone) {
	var path = "";
	if(NODE_NEW_MANUAL) {
		path = get_open_filenames_compat(FILE_SEL_IMAGE, "");
		key_release();
		if(path == "") return noone;
	}
	
	var node  = new Node_Image_Sequence(_x, _y, _group);
	node.skipDefault();
	
	var paths = string_splice(path, "\n");
	node.inputs[0].setValue(paths);
	
	if(NODE_NEW_MANUAL) node.doUpdate();
	
	return node;
}

function Node_create_Image_Sequence_path(_x, _y, _path) {
	var node = new Node_Image_Sequence(_x, _y, PANEL_GRAPH.getCurrentContext());
	node.skipDefault();
    node.inputs[0].setValue(_path);
    node.doUpdate();

	return node;
}

function Node_Image_Sequence(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Image Array";
	spr   = [];
	color = COLORS.node_blend_input;
	requirePermission(PERM_TYPE.file_read);
	
	////- =Image
	newInput( 0, nodeValue_FPath(   "Paths",        []        )).setDisplay(VALUE_DISPLAY.path_array, { filter: [FILE_SEL_IMAGE, ""] });
	newInput( 1, nodeValue_IPadding("Padding",      [0,0,0,0] )).rejectArray();
	newInput( 2, nodeValue_EScroll( "Canvas Size",   0, [ "Individual", "Minimum", "Maximum" ] )).rejectArray();
	newInput( 3, nodeValue_EScroll( "Sizing Method", 0, [ "Padding/Crop", "Scale" ]            )).rejectArray();
	// 4
	
	newOutput( 0, nodeValue_Output( "Surfaces Out", VALUE_TYPE.surface, []      ));
	newOutput( 1, nodeValue_Output( "Paths",        VALUE_TYPE.path,    []      )).setVisible(true, true);
	newOutput( 2, nodeValue_Output( "Dimensions",   VALUE_TYPE.integer, [[1,1]] )).setDisplay(VALUE_DISPLAY.vector);
	
	input_display_list = [ trust_label, 
		[ "Image", false ],  0,  1,  2,  3
	];
	
	////- Nodes
	
	attribute_surface_depth();
	
	path_current = [];
	edit_time    = 0;
	
	attributes.file_checker = true;
	file_check_timer = 0;
	file_check_index = 0;
	array_push(attributeEditors, Node_Attribute("File Watcher", function() /*=>*/ {return attributes.file_checker}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("file_checker")})}));
	
	on_drop_file = function(path) {
		if(directory_exists(path)) {
			with(dialogCall(o_dialog_drag_folder, WIN_W / 2, WIN_H / 2)) {
				dir_paths = path;
				target    = other;
			}
			return true;
		}
		
		var paths = paths_to_array_ext(path);
		
		inputs[0].setValue(path);
		if(updatePaths()) {
			doUpdate();
			return true;
		}
		
		return false;
	}
	
	insp1button = button(function() /*=>*/ { updatePaths(); triggerRender(); }).setTooltip(__txt("Refresh"))
		.setIcon(THEME.refresh_icon, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	static onPermissionAccepted = function() { 
		updatePaths();
		triggerRender(); 
	}
	
	function updatePaths() {
		var _paths   = getInputData(0);
		var paths    = path_get(_paths);
		
		path_current = array_clone(paths);
		
		array_foreach(spr, function(s,_) /*=>*/ { if(sprite_exists(s)) sprite_delete(s); return false; });
		spr = [];
		
		for( var i = 0, n = array_length(paths); i < n; i++ )  {
			var path = paths[i];
			if(path == -1) continue;
			if(!permissionCheck(path)) return noone;
			
			var ext = string_lower(filename_ext(path));
			if(!renamedManual && file_exists_empty(path)) setDisplayName(filename_name_only(path), false, false);
			edit_time = max(edit_time, file_get_modify_s(path));
			
			var _spr = sprite_add_map(path);
			if(_spr == -1) { 
				noti_warning($"Image node: {path} is not a valid image.", noone, self); 
				continue;
			}
			
			array_push(spr, _spr);
			logNode($"Loaded file: {path}", false);
		}
		
		outputs[1].setValue(paths);
		
		return true;
	}
	
	static step = function() {
		if(attributes.file_checker && !array_empty(path_current)) {
			file_check_timer += DELTA_TIME;
			
			if(file_check_timer > .1) {
				file_check_timer = 0;
				
				var _ed = file_get_modify_s(path_current[(file_check_index++) % array_length(path_current)]);
				if(_ed > edit_time) {
					updatePaths();
					triggerRender();
				}
			}
		}
	}
	
	static update = function(frame = CURRENT_FRAME) {
		#region data
			insp2button.tooltip = attributes.cache_use? __txt("Remove Cache") : __txt("Cache");
			insp2button.icon = attributes.cache_use? THEME.dCache_clear : THEME.cache_group;
			insp2button.icon_blend = attributes.cache_use? c_white : COLORS._main_icon;
			
			var path = inputs[0].getValue();
			var pad  = getInputData(1);
			var can  = getInputData(2);
			var siz  = getInputData(3);
			inputs[3].setVisible(can != CANVAS_SIZE.individual);
			
			if(!array_equals(path_current, path)) updatePaths();
		#endregion
		
		var  ww = -1,  hh = -1;
		var _ww = -1, _hh = -1;
		
		var surfs = outputs[0].getValue();
		var dims  = outputs[2].getValue();
		
		var _sprs = attributes.cache_use? cache_spr : spr;
		var amo   = array_length(_sprs);
		for(var i = amo; i < array_length(surfs); i++)
			surface_free(surfs[i]);
		
		array_resize(surfs, amo);
		dims = array_verify(dims, amo);
		
		if(can != CANVAS_SIZE.individual) {
			for(var i = 0; i < amo; i++) {
				var _spr = _sprs[i];
				if(!sprite_exists(_spr)) continue;
				
				var _w = sprite_get_width(_spr);
				var _h = sprite_get_height(_spr);
				
				switch(can) {
					case CANVAS_SIZE.minimum :
						ww = ww == -1? _w : min(ww, _w);
						hh = hh == -1? _h : min(hh, _h);
						break;
						
					case CANVAS_SIZE.maximum :
						ww = ww == -1? _w : max(ww, _w);
						hh = hh == -1? _h : max(hh, _h);
						break;
				}
			}
			
			if(ww == -1) return;
		
			_ww = ww;
			_hh = hh;
			ww += pad[0] + pad[2];
			hh += pad[1] + pad[3];
		}
		
		for(var i = 0; i < amo; i++) {
			var _spr = _sprs[i];
			if(!sprite_exists(_spr)) continue;
			
			switch(can) {
				case CANVAS_SIZE.individual :
					ww = sprite_get_width(_spr)  + pad[0] + pad[2];
					hh = sprite_get_height(_spr) + pad[1] + pad[3];
					
					surfs[i] = surface_verify(surfs[i], ww, hh, attrDepth());
					dims[i]  = [ww, hh];
					
					surface_set_target(surfs[i]);
						DRAW_CLEAR
						BLEND_OVERRIDE
						draw_sprite(_spr, 0, pad[2], pad[1]);
						BLEND_NORMAL
					surface_reset_target();
					break;
					
				case CANVAS_SIZE.maximum :
				case CANVAS_SIZE.minimum :
					surfs[i] = surface_verify(surfs[i], ww, hh, attrDepth());
					dims[i]  = [ww, hh];
					
					var _w = sprite_get_width(_spr);
					var _h = sprite_get_height(_spr);
						
					if(siz == CANVAS_SIZING.scale) {
						var ss = min(_ww / _w, _hh / _h);
						var sw = (ww - _w * ss) / 2;
						var sh = (hh - _h * ss) / 2;
						
						surface_set_target(surfs[i]);
							DRAW_CLEAR
							BLEND_OVERRIDE
							draw_sprite_ext(_spr, 0, sw, sh, ss, ss, 0, c_white, 1);
							BLEND_NORMAL
						surface_reset_target();
						
					} else {
						var xx = (ww - _w) / 2;
						var yy = (hh - _h) / 2;
						
						surface_set_target(surfs[i]);
							DRAW_CLEAR
							BLEND_OVERRIDE
							draw_sprite(_spr, 0, xx, yy);
							BLEND_NORMAL
						surface_reset_target();
					}
					break;
			}
			
		}
		
		outputs[0].setValue(surfs);
		outputs[2].setValue(dims);
	}
	
	static dropPath = function(path) { 
		if(!is_array(path)) path = [ path ];
		inputs[0].setValue(path); 
	}
	
	////- Cache
	
	attributes.cache_use  = false;
	attributes.cache_data = "";
	cache_spr = [];
	
	static cacheData = function() {
		attributes.cache_use  = true;
		cache_spr = spr;
		attributes.cache_data = sprite_array_serialize(spr);
		triggerRender();
	}
	
	static uncacheData = function() {
		attributes.cache_use  = false;
		triggerRender();
	}
	
	insp2button = button(function() /*=>*/ { if(attributes.cache_use) uncacheData() else cacheData(); }).setTooltip(__txt("Cache"))
		.setIcon(THEME.cache_group, 0, COLORS._main_icon).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	////- Serialize

	static postDeserialize = function() {
		if(!attributes[$ "cache_use"] ?? 0) return;
		cache_spr = sprite_array_deserialize(attributes[$ "cache_data"] ?? "");
	}
}