globalvar FILEMAP; FILEMAP = {};

function FileObject(_path) constructor {
	static loadThumbnailAsync = true;
	FILEMAP[$ _path] = self;
	
	path = _path;
	name = filename_name_only(path);
	ext  = filename_ext_raw(path);
	type = FILE_TYPE.others;
	size = file_size(path);
	edit = undefined;
	content = undefined;
	
	spr        = -1;
	spr_data   = undefined;
	sprFetchID = noone;
	
	meta_path  = filename_ext_verify(path, ".meta");
	meta	   = noone;
	
	retrive_data	= false;
	thumbnail_data	= -1;
	thumbnail		= noone;
	
	fav = false;
	
	switch(ext) {
		case "png" :
		case "jpg" :
		case "gif" :
			type = FILE_TYPE.assets;
			break;
			
		case "pxc"  : 
		case "cpxc" : 
			type = FILE_TYPE.project;
			break;
			
		case "pxcc" : 
			type = FILE_TYPE.collection;
			break;
			
		case "pxz"  : 
			type    = FILE_TYPE.collection;
			pxz_dir = $"{TEMPDIR}{name}_{seed_random(5)}_unzip";
			break;
	}
	
	if(ext == "png") {
		var amo = 1;
		var spl = string_pos("strip", path);
		if(spl) {
			var _amo = string_copy(path, spl, string_length(path) - spl + 1);
				_amo = string_digits(_amo);
			     amo = toNumber(_amo);
		}
		
		spr_data = [ path, amo, false ];
		
	} else {
		var spr_path   = filename_ext_verify(path, ".png");
		
		if(file_exists_empty(spr_path))
			spr_data = [ spr_path, sprite_get_splices(spr_path), true ];
	}
	
	static getName = function() /*=>*/ {return name};
	static getEdit = function() /*=>*/ { if(edit == undefined) edit = file_get_modify_s(path); return edit; };
	
	static getThumbnail = function() {
		if(!retrive_data) getMetadata();									// Metadata not loaded
		if(thumbnail != noone && is_surface(thumbnail)) return thumbnail;	// Thumbnail loaded
		if(thumbnail == undefined) return thumbnail;
		
		if(type == FILE_TYPE.project) {
			thumbnail = project_get_thumbnail_surface(path);
			return thumbnail;
		}
		
		if(thumbnail_data == -1) return noone;								// Metadata does not contains thumbnail
		if(!is_struct(thumbnail_data)) return noone;
		
		thumbnail = surface_decode(thumbnail_data);
		return thumbnail;
	}
	
	static getSpr = function(async = true) {
		if(!retrive_data) getMetadata();									// Metadata not loaded
		if(spr != -1 && sprite_exists(spr))	return spr;
		if(sprFetchID != noone) return -1;
		
		if(spr_data != undefined) {
			spr_path = array_safe_get_fast(spr_data, 0);
			var _amo = array_safe_get_fast(spr_data, 1);
			
			if(async && loadThumbnailAsync) {
				sprFetchID = sprite_add_ext(spr_path, _amo, 0, 0, true);
				IMAGE_FETCH_MAP[? sprFetchID] = function(load_result) {
					spr = load_result[? "id"];
					if(spr && array_safe_get_fast(spr_data, 2))
						sprite_set_center(spr);
				}
			} else {
				spr = sprite_add(spr_path, _amo, 0, 0, 0, 0);
				if(spr && array_safe_get_fast(spr_data, 2))
					sprite_set_center(spr);
			}
			
			return spr;
		}
		
		if(type == FILE_TYPE.project) {
			var s = project_get_thumbnail(path);
			if(sprite_exists(s)) { spr = s; return spr; }
		}
		
		return spr;
	}
	
	static getMetadata = function(_createnew = false) {
		retrive_data = true;
		
		if(meta != noone)			 return meta;  
		if(meta == undefined)		 return noone; 
		if(!file_exists_empty(path)) return noone;
		
		meta = new MetaDataManager();
		
		if(ext == "pxz") {
			directory_verify(pxz_dir);
			directory_clear(pxz_dir);
			zip_unzip(path, pxz_dir);
			
			meta_path  = filename_combine(pxz_dir, $"{name}.meta");
			var _spath = filename_combine(pxz_dir, $"{name}.png");
			if(file_exists_empty(_spath)) 
				spr_data = [ _spath, sprite_get_splices(_spath), true ];
		}
		
		if(file_exists_empty(meta_path)) {
			meta.deserialize(json_load_struct(meta_path));
			
		} else {
			var m  = json_load_struct(path);
			
			if(struct_has(m, "metadata")) meta.deserialize(m.metadata);
			if(struct_has(m, "preview"))  thumbnail_data = json_try_parse(m.preview, -1);
			
			if(_createnew) json_save_struct(meta_path, meta);
		}
		
		meta.name = name;
		
		switch(filename_ext_raw(path)) {
			case "pxc"  : 
			case "cpxc" : meta.type = FILE_TYPE.project;	break;
			case "pxcc" : meta.type = FILE_TYPE.collection;	break;
			default :	  meta.type = FILE_TYPE.assets;		break;
		}
		
		return meta;
	}
	
	////- Actions
	
	static free = function() {
		sprite_delete_safe(spr);
		surface_free_safe(thumbnail);
	}
	
	static deleteFile = function() {
		file_delete_os(path);
		return self;
	}
}

function DirectoryObject(_path) constructor {
	name = filename_name(_path);
	path = _path;
	edit = undefined;
	
	icon = undefined;
	icon_custom = false;
	icon_blend  = undefined;
	icon_scale  = 1;
	
	subDir    = [];
	content   = [];
	open      = false;
	triggered = false;
	scanned   = false;
	scanType  = [];
	
	static getName = function() /*=>*/ {return name};
	static getEdit = function() /*=>*/ { if(edit == undefined) edit = file_get_modify_s(path); return edit; };
	
	static getSpr = function() { return THEME.folder; }
	static getContentThumbnail = function() { 
		if(!scanned) scan([".pxc", ".png", ".jpg"], false);
		for( var i = 0, n = array_length(content); i < n; i++ ) {
			var _spr = content[i].getSpr();
			if(sprite_exists(_spr)) return _spr;
		}
		return -1; 
	}
	
	static scanDir = function(_node = false) {
		if(path == "") return;
		
		subDir = [];
		
		var _file = directory_listdir(path);
		array_sort(_file, true);
		
		for( var i = 0, n = array_length(_file); i < n; i++ ) {
			var _f = _file[i];
			if(__Node_IsFileObject(_f)) continue;
			// if(_node && __Node_IsFileObject(_f)) continue;
			array_push(subDir, new DirectoryObject(_f).scanDir(_node));
		}
		
		return self;
	}
	
	static scan = function(file_type = scanType, _subDir = true) {
		if(path == "") return;
		
		scanned  = true;
		scanType = file_type;
		
		if(_subDir) 
			subDir = [];
		content = [];
		
		var _temp_name = [];
		var _file      = file_find_first(path + "/*", fa_directory);
		while(_file != "") {
			array_push(_temp_name, _file);
			_file = file_find_next();
		}
		file_find_close();
		
		array_sort(_temp_name, true);
		for( var i = 0; i < array_length(_temp_name); i++ ) {
			var file  = _temp_name[i];
			var _path = path + "/" + file;
			
			if(array_exists(file_type, "NodeObject") && __Node_IsFileObject(_path)) {
				var _ndir = new NodeFileObject(_path);
				array_push(content, _ndir);
				
			} else if(directory_exists(_path)) {
				if(_subDir) {
					var fol = new DirectoryObject(_path);
					array_push(subDir, fol);
				}
				
			} else if(array_exists(file_type, filename_ext(file))) {
				var f = new FileObject(_path);
				array_push(content, f);
			}
		}
		
		for( var i = 0, n = array_length(subDir); i < n; i++ ) 
			subDir[i].scan(file_type, _subDir);
		
		return self;
	}
	
	static draw = function(parent, _x, _y, _m, _w, _hover, _focus, _homedir, _params = {}) {
		var font = _params[$ "font"]    ?? f_p2;
		var padd = _params[$ "padding"] ?? ui(3);
		var empt = array_empty(subDir);
		var hg   = line_get_height(font, padd);
		var hh   = 0;
		var bs   = ui(28);
		
		var hold = _params[$ "hold"] ?? false;
		
		var ctx  = _params[$ "context"] ?? parent.context;
		var sett = _params[$ "ctxSetter"];
		
		if(!empt && _hover && point_in_rectangle(_m[0], _m[1], _x, _y, _x + bs, _y + hg - 1)) {
			draw_sprite_stretched_ext(THEME.box_r5_clr, 0, _x + ui(4), _y, bs, hg, CDEF.main_ltgrey, 1);
			
			if(mouse_lpress(_focus)) {
				open = !open;
				MOUSE_BLOCK = true;
			}
		}
		
		var _bx = _x + bs;
		var _bw = _w - bs;
		
		if(_hover && point_in_rectangle(_m[0], _m[1], _bx, _y, _bx + _bw, _y + hg - 1)) {
			draw_sprite_stretched_ext(THEME.box_r5_clr, 0, _bx - ui(4), _y, _bw + ui(4), hg, CDEF.main_ltgrey, 1);
			
			if(!triggered) {
				if(mouse_lpress(_focus)) {
					if(!empt && !open) {
						open = true;
						MOUSE_BLOCK = true;
					}
					
					if(sett != undefined) sett(ctx == self? _homedir : self);
					else     parent.setContext(ctx == self? _homedir : self);
					triggered = true;
				}
				
				if(mouse_rpress(_focus)) {
					menuCall("directory_context", [
						new MenuItem("Open in Explorer", function(p) /*=>*/ {return shellOpenExplorer(p)}).setParam(path),
						new MenuItem("Delete", function(p) /*=>*/ { directory_destroy(p); PANEL_COLLECTION.refreshContext() }, THEME.cross).setParam(path),
					]);
					
					triggered = true;
				}
			}
			
			if(hold && mouse_lclick(_focus)) {
				if(sett != undefined) sett(self);
				else     parent.setContext(self);
			}
			
		} else if(_hover)
			triggered = false;
			
		if(triggered && mouse_release(mb_any)) triggered = false;
		
		gpu_set_texfilter(true);
		var _curr    = ctx == self;
		var _spr_ind = empt? _curr : open;
		var _spr_bld = COLORS.collection_folder_nonempty;
		var _spr_aa  = 1;
		
		if(_curr)  {
			_spr_bld = COLORS._main_accent;
			_spr_aa  = 1;
		}
		
		if(icon_blend != undefined) _spr_bld = icon_blend;
		var icn = icon;
		
		if(icon_custom == false && path != "") {
			icon_custom = true;
			var _icon_path = filename_combine(path, "__icon.png");
			if(file_exists(_icon_path)) 
				icon = sprite_add_center(_icon_path);
			
		} 
		
		if(!sprite_exists(icn))
			icn = empt? THEME.folder : THEME.folder_content;
		
		var _spr_sca = (hg - ui(5)) / sprite_get_height(icn) * icon_scale;
		
		draw_sprite_ext(icn, _spr_ind, _x + ui(16), _y + hg / 2 - 1, _spr_sca, _spr_sca, 0, _spr_bld, _spr_aa);
		gpu_set_texfilter(false);
		
		draw_set_text(font, fa_left, fa_center, path == ctx.path? COLORS._main_text_accent : COLORS._main_text_inner);
		draw_text_add(_x + ui(32), _y + hg / 2, name);
		hh += hg;
		_y += hg;
		
		if(open && !empt) {
			var l_y = _y;
			for( var i = 0, n = array_length(subDir); i < n; i++ ) {
				var _hg = subDir[i].draw(parent, _x + ui(16), _y, _m, _w - ui(16), _hover, _focus, _homedir, _params);
				hh += _hg;
				_y += _hg;
			}
				
			draw_set_color(COLORS.collection_tree_line);
			draw_line(_x + ui(12), l_y, _x + ui(12), _y - ui(4));
		}
		
		return hh;
	}
	
	////- Actions
	
	static refresh = function() {
		scanned = false;
		scan(scanType, true);
	}
	
	static search = function(_keyArr, _resPri) {
		for( var i = 0, n = array_length(content); i < n; i++ ) {
			var _file = content[i];
			var _namA = string_to_array(string_lower(_file.name));
			
			var _match     = string_partial_match_array(_namA, _keyArr);
			var _matchNode = _match[0] > -1000;
			
			if(_matchNode) ds_priority_add(_resPri, _file, _match[0]);
		}
		
		for( var i = 0, n = array_length(subDir); i < n; i++ )
			subDir[i].search(_keyArr, _resPri);
	}
	
	static forEach = function(fn) {
		for( var i = 0, n = array_length(content); i < n; i++ )
			fn(content[i]);
		
		for( var i = 0, n = array_length(subDir); i < n; i++ ) 
			subDir[i].forEach(fn);
	}
	
	static sort = function(fn, _sub = false, _recur = false) {
		array_sort(content, fn);
		if(_sub) array_sort(subDir,  fn);
		
		if(_recur) for( var i = 0, n = array_length(subDir); i < n; i++ ) subDir[i].sort(fn, true);
	}
	
	static openAll  = function() /*=>*/ { open =  true; array_foreach(subDir, function(s,i) /*=>*/ {return s.openAll()});  }
	static closeAll = function() /*=>*/ { open = false; array_foreach(subDir, function(s,i) /*=>*/ {return s.closeAll()}); }
	
	static destroy = function() { }
	
	static free = function() {
		for( var i = 0, n = array_length(subDir); i < n; i++ ) 
			subDir[i].free();
			
		for( var i = 0, n = array_length(content); i < n; i++ ) 
			content[i].free();
	}
}

function readFolder(path, arr = []) {
	var _fil = file_find_first(path + "/*", 0);
	while(_fil != "") {
		array_push(arr, path + "/" + _fil);
		_fil = file_find_next();
	}
	file_find_close();
	
	var _dir  = file_find_first(path + "/*", fa_directory);
	var _dirs = [];
	while(_dir != "") {
		array_push(_dirs, path + "/" + _dir);
		_dir = file_find_next();
	}
	file_find_close();
	
	for( var i = 0, n = array_length(_dirs); i < n; i++ ) readFolder(_dirs[i], arr);
	
	return arr;
}