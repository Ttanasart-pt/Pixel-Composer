globalvar SAVING, IS_SAVING;
SAVING    = false;
IS_SAVING = false;

function NEW() {
	CALL("new");
	
	PROJECT = new Project().setTrust(PREFERENCES.trust_level <= 1);
	array_push(PROJECTS, PROJECT);
	
	var graph = new Panel_Graph(PROJECT);
	PANEL_GRAPH.panel.setContent(graph, true);
	PANEL_GRAPH = graph;
}

function SET_PATH(project, path) {
	if(ASSERTING) return;
	
	if(path == "") {
		project.readonly = false;
		
	} else if(!project.readonly) {
		ds_list_remove(RECENT_FILES, path);
		ds_list_insert(RECENT_FILES, 0, path);
		while(ds_list_size(RECENT_FILES) > 64)
			ds_list_delete(RECENT_FILES, ds_list_size(RECENT_FILES) - 1);
		RECENT_SAVE();
		RECENT_REFRESH();
	}
	
	project.path = path;
}

function SAVE_ALL() {
	for( var i = 0, n = array_length(PROJECTS); i < n; i++ )
		SAVE(PROJECTS[i]);
}

function SAVE(project = PROJECT) {
	if(DEMO) return false;
	// print("Saving", project)
	
	if(RUN_IDE) PREF_SAVE();
	
	if(!is(project, Project)) project = PROJECT;
	if(!is(project, Project)) { log_warning("Save", $"Invalid save project: {project}"); return false; }
	
	if(project.path == "" || project.freeze || project.readonly || path_is_backup(project.path))
		return SAVE_AS(project);
	
	return SAVE_AT(project, project.path);
}

function SAVE_AS(project = PROJECT) {
	if(DEMO) return false;
	__project = project;
	
	var _pext = "Pixel Composer project (.pxc)|*.pxc|Compressed Pixel Composer project (.cpxc)|*.cpxc";
	get_save_filename_compat(_pext, "", undefined, undefined, function(_path) /*=>*/ {
		if(_path == "") return false;
		
		if(!path_is_project(_path, false))
			_path = filename_ext_verify_add(_path, ".pxc");
		
		if(file_exists_empty(_path))
			log_warning("SAVE", "Overrided file : " + _path);
		
		SAVE_AT(__project, _path);
		SET_PATH(__project, _path);
	});
	
	return true;
}

function save_param(_thumbnail = true, _log_prefix = "Save at", _save_addon = true, _readonly = false, _mark_modified = true) constructor {
	thumbnail     = _thumbnail;
	log_prefix    = _log_prefix;
	save_addon    = _save_addon;
	readonly      = _readonly;
	
	mark_modified = _mark_modified;
}

function SAVE_AT(project = PROJECT, path = "", _param = new save_param()) {
	CALL("save");
	
	if(!is(project, Project)) return false;
	if(DEMO) return false;
	
	IS_SAVING = true;
	SAVING    = true;
	
	if(PREFERENCES.save_backup) {
		for(var i = PREFERENCES.save_backup - 1; i >= 0; i--) {
			var _p = path;
			if(i) _p = $"{path}{i}"
			
			if(file_exists(_p)) file_rename(_p, $"{path}{i + 1}");
		}
	}
	
	var _ext = filename_ext_raw(path);
	
	var _map = project.serialize(_param.save_addon, _param.readonly);
	var _prj = PREFERENCES.save_file_minify? json_stringify_minify(_map) : json_stringify(_map, true);
	var _raw = buffer_compress_string(_prj);
	var _buf = buffer_create(1, buffer_grow, 1);
	
	#region thumbnail
		var _thumbSurf = PANEL_PREVIEW.getNodePreviewSurface();
		if(!is_surface(_thumbSurf) && PANEL_PREVIEW.getNodePreview() != noone) {
			var _pan = PANEL_PREVIEW.panel;
			if(is(_pan, Panel)) _thumbSurf = _pan.content_surface;
		}
		
		var _thumbSize = PREFERENCES.save_thumbnail_size;
		var _thumbLeng = 0;
		var _thumbData = 0;
		var _thumb     = _param.thumbnail && PREFERENCES.save_thumbnail && is_surface(_thumbSurf);
		
		if(_thumb) {
			var _thumbDrawSurf = surface_create(_thumbSize, _thumbSize);
			surface_set_target(_thumbDrawSurf);
				DRAW_CLEAR
				BLEND_OVERRIDE
				var _sw = surface_get_width(_thumbSurf);
				var _sh = surface_get_height(_thumbSurf);
				var _ss = _thumbSize / min(_sw, _sh);
				var h = _thumbSize / 2;
				
				draw_surface_ext(_thumbSurf, h - _sw * _ss / 2, h - _sh * _ss / 2, _ss, _ss, 0, c_white, 1);
				BLEND_NORMAL
			surface_reset_target();
			
			_thumbData = buffer_from_surface(_thumbDrawSurf, false);
			_thumbData = buffer_compress(_thumbData, 0, buffer_get_size(_thumbData));
			_thumbLeng = buffer_get_size(_thumbData);
			
			// print("Thumbnail buffer size", _thumbLeng, _thumbSize, _thumbDrawSurf);
			// printSurface($"Thumbnail_{string_replace_all(filename_name_only(path), " ", "_")}", _thumbDrawSurf)
			
			surface_free(_thumbDrawSurf);
		}
	#endregion
	
	#region write header
		buffer_to_start(_buf);
		buffer_write(_buf, buffer_text, "PXCX");
		buffer_write(_buf, buffer_u32,  0);
		
		if(_param.thumbnail) {
			buffer_write(_buf, buffer_text, "THMB");
			buffer_write(_buf, buffer_u32,  _thumbLeng);
			buffer_copy(_thumbData, 0, _thumbLeng, _buf, buffer_tell(_buf));
			
			buffer_seek(_buf, buffer_seek_relative, _thumbLeng);
		}
		
		buffer_write(_buf, buffer_text,   "META");
		var _metaPos = buffer_tell(_buf);
		buffer_write(_buf, buffer_u32,    0);
		buffer_write(_buf, buffer_u32,    SAVE_VERSION);
		buffer_write(_buf, buffer_string, VERSION_STRING);
		var _metaCon = buffer_tell(_buf);
		buffer_poke(_buf, _metaPos, buffer_u32, _metaCon - _metaPos - 4);
		buffer_seek(_buf, buffer_seek_start, _metaCon);
		
		var _headerSize = buffer_tell(_buf);
		buffer_poke(_buf, 4, buffer_u32, _headerSize);
		
		buffer_copy(_raw, 0, buffer_get_size(_raw), _buf, _headerSize);
		
		// if(file_exists_empty(path)) file_delete(path);
	    buffer_save(_buf, path);
		
		buffer_delete(_raw);
		buffer_delete(_buf);
	#endregion
	
	SAVING = false;
	project.readonly = false;
	if(_param.mark_modified)
		project.modified = false;
	// project.path = path;
	
	log_message("FILE", _param.log_prefix + " " + path, THEME.noti_icon_file_save);
	PANEL_MENU.setNotiIcon(THEME.noti_icon_file_save);
	
	// if(RUN_IDE) generate_patreon_thumbnail(false);
	
	return true;
}

function SAVE_AUTO(_project = PROJECT) {
	var loc = filepath_resolve(PREFERENCES.auto_save_location);
	directory_verify(loc);
	
	var fname = $"{filename_name_only(_project.path)}_autosave"
	    + string(current_year)                + "-" 
		+ string_lead_zero(current_month,  2) + "-"
		+ string_lead_zero(current_day,    2) + "T" 
		+ string_lead_zero(current_hour,   2) 
		+ string_lead_zero(current_minute, 2)
		+ string_lead_zero(current_second, 2) 
		+ ".pxc";
	
	var fpath = filename_combine(loc, fname);
	
	try		 { SAVE_AT(_project, fpath, new save_param(false, "Autosaved", true, true, false)); }
	catch(e) { print(exception_print(e)); }
}

/////////////////////////////////////////////////////// COLLECTION ///////////////////////////////////////////////////////

function SAVE_COLLECTIONS(_list, _path, save_surface = true, metadata = noone, context = PANEL_GRAPH.getCurrentContext()) {
	var _content = {};
	_content.version    = SAVE_VERSION;
	_content.versionStr = VERSION_STRING;
	
	var _nodes = [];
	var cx     = 0;
	var cy     = 0;
	var amo    = array_length(_list);
	
	for(var i = 0; i < amo; i++) {
		cx += _list[i].x;
		cy += _list[i].y;
	}
	
	cx = round((cx / amo) / 32) * 32;
	cy = round((cy / amo) / 32) * 32;
	
	if(save_surface) {
		var preview_surface = PANEL_PREVIEW.getNodePreviewSurface();
		if(is_surface(preview_surface)) {
			var icon_path = string_copy(_path, 1, string_length(_path) - 5) + ".png";
			surface_save_safe(preview_surface, icon_path);
		}
	}
	
	for(var i = 0; i < amo; i++)
		SAVE_NODE(_nodes, _list[i], cx, cy, true, context);
	_content.nodes = _nodes;
	
	json_save_struct(_path, _content, !PREFERENCES.save_file_minify);
	
	if(metadata != noone) {
		var _meta  = metadata.serialize();
		var _dir   = filename_dir(_path);
		var _name  = filename_name_only(_path);
		var _mpath = $"{_dir}/{_name}.meta";
		
		json_save_struct(_mpath, _meta, true);
	}
	
	var pane = findPanel("Panel_Collection");
	if(pane) pane.refreshContext();
	
	log_message("COLLECTION", "save collection at " + _path, THEME.noti_icon_file_save);
	PANEL_MENU.setNotiIcon(THEME.noti_icon_file_save);
}

function SAVE_NODE(_arr, _node, dx = 0, dy = 0, scale = false, context = PANEL_GRAPH.getCurrentContext()) {
	if(is(_node, Node_Collection)) {
		for( var i = 0, n = array_length(_node.nodes); i < n; i++ )
			SAVE_NODE(_arr, _node.nodes[i], dx, dy, scale, context);
	}
	
	var m = _node.serialize(scale);
	if(!is_struct(m)) return;
	
	m.x -= dx;
	m.y -= dy;
	
	if(context != noone && struct_has(m, "group") && m.group == context.node_id) 
		m.group = noone;
	
	array_push(_arr, m);
}

function SAVE_COLLECTION(_node, _path, save_surface = true, metadata = noone, context = PANEL_GRAPH.getCurrentContext()) {
	if(save_surface) {
		var icon_path = string_replace(_path, filename_ext(_path), "") + ".png";
		var prev_surf = PANEL_PREVIEW.getNodePreviewSurface();
		
		if(!surface_exists(prev_surf)) prev_surf = _node.getGraphPreviewSurface();
		if( surface_exists(prev_surf)) surface_save_safe(prev_surf, icon_path);
	}
	
	var _content = {};
	_content.version    = SAVE_VERSION;
	_content.versionStr = VERSION_STRING;
	
	if(metadata != noone) 
		_content.meta  = metadata.serialize();
	
	var _nodes = [];
	SAVE_NODE(_nodes, _node, _node.x, _node.y, true, context);
	_content.nodes = _nodes;
	json_save_struct(_path, _content, !PREFERENCES.save_file_minify);
	
	if(metadata != noone) {
		var _meta  = metadata.serialize();
		var _dir   = filename_dir(_path);
		var _name  = filename_name_only(_path);
		var _mpath = $"{_dir}/{_name}.meta";
		
		_meta.version    = SAVE_VERSION;
		_meta.versionStr = VERSION_STRING;
		json_save_struct(_mpath, _meta, true);
	}
	
	var pane = findPanel("Panel_Collection");
	if(pane) pane.refreshContext();
	
	log_message("COLLECTION", "save collection at " + _path, THEME.noti_icon_file_save);
	PANEL_MENU.setNotiIcon(THEME.noti_icon_file_save);
}

function SAVE_PXZ_COLLECTION(_node, _path, _prev_surface = noone, metadata = noone, context = PANEL_GRAPH.getCurrentContext()) {
	var _name = filename_name_only(_path);
	var _path_icon = "";
	var _path_node = "";
	var _path_meta = "";
	
	if(is_string(_prev_surface)) {
		_path_icon = _prev_surface;
		
	} else if(is_surface(_prev_surface)) {
		_path_icon = $"{TEMPDIR}{_name}.png";
		surface_save_safe(_prev_surface, _path_icon);
	}
	
	var _content = {};
	_content.version    = SAVE_VERSION;
	_content.versionStr = VERSION_STRING;
	
	var _nodes = [];
	SAVE_NODE(_nodes, _node, _node.x, _node.y, true, context);
	_content.nodes = _nodes;
	
	_path_node = $"{TEMPDIR}{_name}.pxcc";
	json_save_struct(_path_node, _content, !PREFERENCES.save_file_minify);
	
	if(metadata != noone) {
		var _meta  = metadata.serialize();
		var _dir   = filename_dir(_path);
		var _name  = filename_name_only(_path);
		_path_meta = $"{TEMPDIR}{_name}.meta";
		
		_meta.version    = SAVE_VERSION;
		_meta.versionStr = VERSION_STRING;
		json_save_struct(_path_meta, _meta, true);
	}
	
	var _z = zip_create();
	if(_path_icon != "") zip_add_file(_z, $"{_name}.png",  _path_icon);
	if(_path_node != "") zip_add_file(_z, $"{_name}.pxcc", _path_node);
	if(_path_meta != "") zip_add_file(_z, $"{_name}.meta", _path_meta);
	zip_save(_z, _path);
	
	var pane = findPanel("Panel_Collection");
	if(pane) pane.refreshContext();
	
	log_message("COLLECTION", "save collection at " + _path, THEME.noti_icon_file_save);
	PANEL_MENU.setNotiIcon(THEME.noti_icon_file_save);
}

