#region node preset
	globalvar PRESETS_MAP; PRESETS_MAP = {};
	
	function __initPresets() {
		NODE_SEARCH_INDEXED = 0;
		PRESETS_MAP = {};
		
		var path = $"{working_directory}pack/preset.zip";
		var root = DIRECTORY + "Presets";
		
		directory_verify(root);
		if(check_version($"{root}/version") && file_exists_empty(path))
			zip_unzip(path, root);
		
		global.PRESETS = new DirectoryObject(root);
		global.PRESETS.scan([".json"]);
		
		for( var i = 0, n = array_length(global.PRESETS.subDir); i < n; i++ ) {
			var grp = global.PRESETS.subDir[i];
			var pre = {};
			PRESETS_MAP[$ grp.name] = pre;
			
			for( var j = 0, m = array_length(grp.content); j < m; j++ ) {
				var pth = grp.content[j].path;
				var fil = new FileObject(pth);
				pre[$ fil.name] = fil;
				
				if(fil.name == "_values") fil.content = json_load_struct(pth);
			}
		}
		
		__initPalette();
		__initGradient();
		__initCurve();
	}
#endregion

#region palette
	globalvar PALETTES_FOLDER;
	globalvar PALETTES_FAV_DIR, PALETTES_FAV;
	globalvar PALETTES_REC_DIR;
	
	function __initPalette() {
		var root = DIRECTORY + "Palettes/";
		directory_verify(root);
		
		PALETTES_FOLDER = new DirectoryObject(root).scan([".hex", ".gpl", ".pal", ".png"]);
		__refreshPaletteFav();
	}
	
	function __refreshPalette() {
		PALETTES_FOLDER.refresh();
		__refreshPaletteFav();
	}
	
	function __refreshPaletteFav() {
		var root  = DIRECTORY + "Palettes/";
		var fpath = root + "fav.json";
		var _fav  = json_load_struct(fpath, []);
		
		PALETTES_FAV_DIR = new DirectoryObject("Favorites");
		PALETTES_FAV     = [];
		
		for( var i = 0, n = array_length(_fav); i < n; i++ ) {
			var f = _fav[i];
			var p = root + f;
			if(!has(FILEMAP, p)) continue;
			
			var _file = FILEMAP[$ p];
			_file.fav = true;
			
			array_push(PALETTES_FAV_DIR.content, _file);
		}
		
		PALETTES_FOLDER.sort(function(p0, p1) /*=>*/ {return string_compare(p0.name, p1.name)});
		array_insert(PALETTES_FOLDER.subDir, 0, PALETTES_FAV_DIR);
		
		PALETTES_REC_DIR = new DirectoryObject("Recents");
		array_insert(PALETTES_FOLDER.subDir, 1, PALETTES_REC_DIR);
		
		PALETTES_FAV_DIR.open = true;
	}
	
	function __togglePaletteFav(_file) {
		var root  = DIRECTORY + "Palettes/";
		var fpath = root + "fav.json";
		var path  = string_replace(_file.path, root, "");
		
		_file.fav = !_file.fav;
		
		if(_file.fav) {
			array_push(PALETTES_FAV, path);
			array_push(PALETTES_FAV_DIR.content, _file);
			
		} else {
			array_remove(PALETTES_FAV, path);
			array_remove(PALETTES_FAV_DIR.content, _file);
		}
		
		json_save_struct(fpath, PALETTES_FAV);
	} 
	
	function addPalette_LoSpec(txt, _path = "") {
		if(txt == "") return undefined;
		txt = string_lower(txt);
		txt = string_replace_all(txt, " ", "-");
		
		var _url  = $"https://Lospec.com/palette-list/{txt}.json";
		var path  = _path == ""? DIRECTORY + "Palettes/" : _path;
		var _http = http_get(_url);
		
		asyncCall(_http, function(_param, _data) /*=>*/ {
		    var res     = _data[? "result"];
		    var resJson = json_try_parse(res, -1);
		    
		    if(resJson == -1)                  exit;
		    if(!is_struct(resJson))            exit;
		    if(!struct_has(resJson, "colors")) exit;
		    
		    var _name = resJson.name;
		    var _auth = resJson.author;
		    var _colr = resJson.colors;
		    
		    if(!is_array(_colr)) exit;
		    
		    _name = string_replace_all(_name, "-", " ");
		    
		    var _path = filename_combine(_param.path, $"{_name}.hex");
		    var _f    = file_text_open_write(_path);
		    	for (var i = 0, n = array_length(_colr); i < n; i++)
		    		file_text_write_string(_f, $"{_colr[i]}\n");
		    file_text_close(_f);
		    __initPalette();
		    
		    noti_status($"Loaded palette: {_name} by {_auth} completed.", noone, COLORS._main_value_positive);	
		}, { path });
		
		return _http;
	}
#endregion

#region gradient
	globalvar GRADIENTS_FOLDER;
	globalvar GRADIENTS_FAV, GRADIENTS_FAV_DIR;
	
	function __initGradient() {
		var root = DIRECTORY + "Gradients/"
		directory_verify(root);
		
		GRADIENTS_FOLDER = new DirectoryObject(root).scan([".txt"]);
		__refreshGradientFav();
	}
	
	function __refreshGradient() {
		GRADIENTS_FOLDER.refresh();
		__refreshGradientFav();
	}
	
	function __refreshGradientFav() {
		var root  = DIRECTORY + "Gradients/";
		var fpath = root + "fav.json";
		var _fav  = json_load_struct(fpath, []);
		
		GRADIENTS_FAV_DIR = new DirectoryObject("Favorites");
		GRADIENTS_FAV     = [];
		
		for( var i = 0, n = array_length(_fav); i < n; i++ ) {
			var f = _fav[i];
			var p = root + f;
			if(!has(FILEMAP, p)) continue;
			
			var _file = FILEMAP[$ p];
			_file.fav = true;
			
			array_push(GRADIENTS_FAV_DIR.content, _file);
		}
		
		array_insert(GRADIENTS_FOLDER.subDir, 0, GRADIENTS_FAV_DIR);
		
		GRADIENTS_FAV_DIR.open = true;
	}
	
	function __toggleGradientFav(_file) {
		var root  = DIRECTORY + "Gradients/";
		var fpath = root + "fav.json";
		var path  = string_replace(_file.path, root, "");
		
		_file.fav = !_file.fav;
		
		if(_file.fav) {
			array_push(GRADIENTS_FAV, path);
			array_push(GRADIENTS_FAV_DIR.content, _file);
			
		} else {
			array_remove(GRADIENTS_FAV, path);
			array_remove(GRADIENTS_FAV_DIR.content, _file);
		}
		
		json_save_struct(fpath, GRADIENTS_FAV);
	} 
#endregion

#region curves
	globalvar CURVES_FOLDER;
	globalvar CURVES_FAV, CURVES_FAV_DIR;
	
	function __initCurve() {
		var path = $"{working_directory}pack/curves.zip";
		var root = $"{DIRECTORY}Curves/"
		directory_verify(root);
		
		if(check_version($"{root}version") && file_exists_empty(path))
			zip_unzip(path, root);
			
		CURVES_FOLDER = new DirectoryObject(root).scan([".json"]);
		__refreshCurveFav();
	}
	
	function __refreshCurveFav() {
		var root  = DIRECTORY + "Curves/";
		var fpath = root + "fav.json";
		var _fav  = json_load_struct(fpath, []);
		
		CURVES_FAV_DIR             = new DirectoryObject("Favorites");
		CURVES_FAV_DIR.icon        = THEME.favorite;
		CURVES_FAV_DIR.icon_custom = true;
		CURVES_FAV_DIR.icon_blend  = CDEF.yellow;
		CURVES_FAV_DIR.icon_scale  = .75;
		
		CURVES_FAV     = [];
		
		for( var i = 0, n = array_length(_fav); i < n; i++ ) {
			var f = _fav[i];
			var p = root + f;
			if(!has(FILEMAP, p)) continue;
			
			var _file = FILEMAP[$ p];
			_file.fav = true;
			
			array_push(CURVES_FAV_DIR.content, _file);
		}
		
		array_insert(CURVES_FOLDER.subDir, 0, CURVES_FAV_DIR);
	}
	
	function __toggleCurveFav(_file) {
		var root  = DIRECTORY + "Curves/";
		var fpath = root + "fav.json";
		var path  = string_replace(_file.path, root, "");
		
		_file.fav = !_file.fav;
		
		if(_file.fav) {
			array_push(CURVES_FAV, path);
			array_push(CURVES_FAV_DIR.content, _file);
			
		} else {
			array_remove(CURVES_FAV, path);
			array_remove(CURVES_FAV_DIR.content, _file);
		}
		
		json_save_struct(fpath, CURVES_FAV);
	} 
#endregion