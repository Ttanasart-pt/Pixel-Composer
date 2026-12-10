#region global
	#macro FILE_SEL_IMAGE "Image (.png, .jpg, .bmp, .webp)|*.png;*.jpg;*.bmp;*.webp"
	#macro FILE_EXT_IMAGE ".png;.jpg;.jpeg;.bmp;.webp"
	
	#macro TEMPDIR filepath_resolve(PREFERENCES.temp_path)
#endregion

	////- Verify

function file_allowed(_pth) {
	_pth = string_replace_all(_pth, "\\", "/");
	
	for( var i = 0, n = array_length(PREFERENCES.whitelist_directory); i < n; i++ ) {
		var _dir = PREFERENCES.whitelist_directory[i];
		    _dir = string_replace_all(_dir, "\\", "/");
		if(string_starts_with(_pth, _dir)) return true;
	}
	
	return false;
}

function file_exists_empty(path) { return is_string(path) && path != "" && file_exists(path); }

function file_is_graphic(path) {
	var ext  = string_lower(filename_ext(path));
		
	switch(ext) {
		case ".png"  :
		case ".jpg"  :
		case ".jpeg" :
		case ".bmp"  :
		case ".webp" :
		case ".gif"  :
			return true;
	}
	
	return false;
}

function file_is_image(path) {
	var ext  = string_lower(filename_ext(path));
		
	switch(ext) {
		case ".png"  :
		case ".jpg"  :
		case ".jpeg" :
		case ".bmp"  :
		case ".webp" :
			return true;
	}
	
	return false;
}
	
	////- Get
	
function file_get_modify_string(path) {
	return $"{file_datetime_modified_year(path)} {file_datetime_modified_month(path)} {file_datetime_modified_day(path)} {file_datetime_modified_hour(path)} {file_datetime_modified_minute(path)} {file_datetime_modified_second(path)}";
}

function file_get_modify_s(path) {
	INLINE
	
	if(!file_exists_empty(path)) return 0;
	
	var _y = file_datetime_modified_year(path);
	var _m = file_datetime_modified_month(path);
	var _d = file_datetime_modified_day(path);
	var _h = file_datetime_modified_hour(path);
	var _n = file_datetime_modified_minute(path);
	var _s = file_datetime_modified_second(path);
	
	return ((((_y * 12 + _m) * 31 + _d) * 24 + _h) * 60 + _n) * 60 + _s;
}

function file_get_create_s(path) {
	INLINE
	
	if(!file_exists_empty(path)) return 0;
	
	var _y = file_datetime_created_year(path) - 2000;
	var _m = file_datetime_created_month(path);
	var _d = file_datetime_created_day(path);
	var _h = file_datetime_created_hour(path);
	var _n = file_datetime_created_minute(path);
	var _s = file_datetime_created_second(path);
	
	return ((((_y * 12 + _m) * 31 + _d) * 24 + _h) * 60 + _n) * 60 + _s;
}


	////- Open Dialog

// function __file_selector(_mode = "save", _dir = PREFERENCES.dialog_path, _fname = "", _ftype = "", _multi = false) {
// 	var dia = dialogCall(o_file_selector);
// 	return "";
// }

function __file_selector(_mode = "save", _dir = PREFERENCES.dialog_path, _fname = "", _ftype = "", _multi = false) {
	var _resPath = filepath_resolve(PREFERENCES.temp_path) + "fs_selected.txt"
	file_delete_safe(_resPath);
	
	_ftype = string_replace(_ftype, "All Files|*", ""); // Remove All files because file selector already have all files selection.
	
	var _arg = {};
	_arg[$ "--out"]   = _resPath;
	_arg[$ "--pref"]  = $"{DIRECTORY}Preferences\\fs.json";
	_arg[$ "--mode"]  = _mode;
	_arg[$ "--multi"] = _multi? "true" : "false";
	_arg[$ "--dir"]   = _dir;
	_arg[$ "--file"]  = _fname;
	_arg[$ "--ftype"] = _ftype;
	_arg[$ "--project"] = PROJECT.path;
	// _arg[$ "--preview"] = RUN_IDE? "true" : "false";
	_arg[$ "-x"]      = WIN_X + WIN_W / 2;
	_arg[$ "-y"]      = WIN_Y + WIN_H / 2;
	
	var rep  = $"{APP_LOCATION}fs/fs.exe";
	if(OS == os_linux) rep = FS_PATH;
	
	print("###file_start###");
	var _out = shell_execute(rep, shellCommandBuilder(_arg), noone, true, false);
	var _res = undefined;
	
	var _lines = string_split(_out, "\n");
	for( var i = 0, n = array_length(_lines); i < n; i++ ) {
		var _l = _lines[i];
		if(!string_starts_with(_l, "result:")) continue;
		
		var _ll = string_split(_l, "|");
		var _rs = array_safe_get(_ll, 1);
		
		_res = json_try_parse(_rs, undefined);
	}
	
	return _res;
}

function get_open_filenames_compat(ext, fname, caption = "Open", _dir = PREFERENCES.dialog_path) {
	var _native = true;
	switch(OS) {
		case os_windows : _native = PREFERENCES.use_native_file_browser; break;
		case os_macosx  : _native = true;  break;
		
		case os_linux   : return GetOpenFileNames(ext, fname, _dir, caption);
	}
	
	if(_native) {
		var pat, w = OS == os_windows;
		
		if(w) pat = get_open_filenames_ext(ext, fname, _dir, caption);
		else  pat = get_open_filename_compat(ext, fname, caption);
		
		key_release();
		
		return pat;
	} 
	
	var _res = __file_selector("load", PREFERENCES.dialog_path, fname, ext, true);
	if(!is_struct(_res)) return "";
	
	var path = _res.path;
	if(path != "") PREFERENCES.dialog_path = filename_dir(path);
	
	var _pth   = _res.selected;
	var _paths = [];
	for( var i = 0, n = array_length(_pth); i < n; i++ )
		_paths[i] = _pth[i].path;
	return _paths;
}

function get_open_filename_compat(ext, fname, caption = "Open", _dir = PREFERENCES.dialog_path) {
	var _native = true;
	switch(OS) {
		case os_windows : _native = PREFERENCES.use_native_file_browser; break;
		case os_macosx  : _native = true;  break;
		
		case os_linux   : return GetOpenFileNames(ext, fname, _dir, caption);
	}
	
	if(_native) {
		var path = get_open_filename_ext(ext, fname, _dir, caption);
		    path = string(path);
		if(path != "") PREFERENCES.dialog_path = filename_dir(path);
		
		return path;
	}
	
	var _res = __file_selector("load", _dir, fname, ext, false);
	if(!is_struct(_res)) return "";
	
	var path = array_empty(_res.selected)? "" : _res.selected[0].path;
	if(path != "") PREFERENCES.dialog_path = filename_dir(path);
	return path;
}

function get_open_directory_compat(fname, _dir = PREFERENCES.dialog_path) {
	var _native = true;
	switch(OS) {
		case os_windows : _native = PREFERENCES.use_native_file_browser; break;
		case os_macosx  : _native = true;  break;
		
		case os_linux   : return GetDirectory("Select Directory", filename_combine(_dir, fname)); 
	}
	
	if(_native) return get_directory(filename_combine(_dir, fname));
	
	var _res = __file_selector("load", _dir, fname, "folder", false);
	if(!is_struct(_res)) return "";
	
	var path = _res.path;
	if(!array_empty(_res.selected))
		path = _res.selected[0].path;
	
	if(path != "") PREFERENCES.dialog_path = filename_dir(path);
	return path;
}

function get_save_filename_compat(ext, fname, caption = "Save as", _dir = PREFERENCES.dialog_path) {
	var _native = true;
	switch(OS) {
		case os_windows : _native = PREFERENCES.use_native_file_browser; break;
		case os_macosx  : _native = true;  break;
		
		case os_linux   : return GetSaveFileName(ext, fname, _dir, caption);
	}
	
	if(_native) {
		var path = get_save_filename_ext(ext, fname, _dir, caption);
		    path = string(path);
		    
		if(path != "") PREFERENCES.dialog_path = filename_dir(path);
		return path;
	}
	
	var _res = __file_selector("save", _dir, fname, ext, false);
	if(!is_struct(_res)) return "";
	
	var path = _res.path;
	if(path != "") PREFERENCES.dialog_path = filename_dir(path);
	
	return path;
}

	////- File name
	
function filepath_resolve(path, refPath = PROJECT? PROJECT.path : "") {
	var _path = path;
	path = string_replace_all(path, "%DIR%/", DIRECTORY);
	path = string_replace_all(path, "%APP%/", APP_LOCATION);
	path = string_replace_all(path, "\\", "/");
	
	if(refPath != "") {
		var pth = path;
		var dir = filename_dir(refPath);

		if(string_starts_with(pth, "./")) {
			path = string_replace(path, "./", dir + "/");
			
		} else if(string_starts_with(pth, "../")) {
			while(string_starts_with(pth, "../")) {
				dir = filename_dir(dir);
				pth = string_replace(pth, "../", ""); 
			}
			
			path = filename_combine(dir, pth);
		}
	}
	
	return path;
}

function filename_verify_dir(_path) {
	var _sp = string_splice(_path, "/");
	var _pa = "";
	
	for( var i = 0, n = array_length(_sp) - 1; i < n; i++ ) {
		_pa += _sp[i] + "/";
		directory_verify(_pa);
	}
}

function filename_name_validate(name) {
	static reserved = [ "/", "\\", ".", "<", ">", ":", "\"", "|", "?", "*" ];
	static no = [ "CON", "PRN", "AUX", "NUL", "COM0", "COM1", "COM2", "COM3", "COM4", "COM5", "COM6", "COM7", "COM8", "COM9", "LPT0", "LPT1", "LPT2", "LPT3", "LPT4", "LPT5", "LPT6", "LPT7", "LPT8", "LPT9" ];
	
	for (var i = 0, n = array_length(reserved); i < n; i++)
		name = string_replace_all(name, reserved[i], "");
	
	for (var i = 0, n = array_length(no); i < n; i++)
		if(string_lower(name) == string_lower(no[i]))
			return "";
	
	return name;
}

function filename_name_only(name)   { name = filename_name(name); return string_replace(name, filename_ext(name), ""); }
function filename_strip_order(name) { 
	var _sname = string_split(name, " ", true, 1);
	return isNumber(_sname[0])? _sname[1] : name;
}

function filename_ext_verify(_path, _ext)     { return filename_ext(_path) == _ext? _path : $"{filename_dir(_path)}/{filename_name_only(_path)}{_ext}"; }
function filename_ext_verify_add(_path, _ext) { return filename_ext(_path) == _ext? _path : $"{_path}{_ext}"; }

function filename_combine(_p1, _p2) {
	_p1 = string_replace_all( _p1, "\\", "/" );
	_p2 = string_replace_all( _p2, "\\", "/" );
	
	_p1 = string_trim_end(   _p1, ["/"] );
	_p2 = string_trim_start( _p2, ["/"] );
	
	return _p1 + "/" + _p2;
}

function filenames_combine(_p1) {
	var pp = "";
	var _p;
	
	for(var i = 0; i < argument_count; i++) {
		_p = argument[i];
		_p = string_replace_all( _p, "\\", "/" );
		
		if(i > 0) 
			_p = string_trim_start( _p, ["/"] );
		if(i < argument_count - 1) 
			_p = string_trim_end( _p, ["/"] );
			
		pp = pp + _p;
		if(i < argument_count - 1)
			pp += "/";
	}
	
	return pp;
}

	////- Actions

function file_copy_override(src, dest) {
	if(!file_exists(src)) return;
	
	if(file_exists_empty(dest)) file_delete(dest);
	file_copy(src, dest);
}

function file_delete_safe(path) { if(!file_exists_empty(path)) return; file_delete(path); }

	////- Overrides

function filename_os(_p) {
    if(os_type == os_windows) return _p;
    // _p = string_lower(_p);
    _p = string_replace_all(_p, "\\", "/");
    return _p;
}

#macro __file_delete file_delete
#macro file_delete file_delete_os
function file_delete_os(_p) { return __file_delete(filename_os(_p)); }

#macro __file_exists file_exists
#macro file_exists file_exists_os
function file_exists_os(_p) { return __file_exists(filename_os(_p)); }

#macro __file_copy file_copy
#macro file_copy file_copy_os
function file_copy_os(_p0, _p1) { return __file_copy(filename_os(_p0), filename_os(_p1)); }

#macro __file_find_first file_find_first
#macro file_find_first file_find_first_os
function file_find_first_os(_p, attr) { return __file_find_first(filename_os(_p), attr); }

 // TEXT

#macro __file_text_open_read file_text_open_read
#macro file_text_open_read file_text_open_read_os
function file_text_open_read_os(_p) { return __file_text_open_read(filename_os(_p)); }

#macro __file_text_open_write file_text_open_write
#macro file_text_open_write file_text_open_write_os
function file_text_open_write_os(_p) { return __file_text_open_write(filename_os(_p)); }

 // DIR

#macro __directory_exists directory_exists
#macro directory_exists directory_exists_os
function directory_exists_os(_p) { return __directory_exists(filename_os(_p)); }

#macro __directory_create directory_create
#macro directory_create directory_create_os
function directory_create_os(_p) { 
	_p = filename_os(_p);
	print($"Creating dir: {_p}")
	
	if(OS == os_linux) return shell_execute("", $"mkdir \"{_p}\"");
	return __directory_create(_p); 
}

 // ZIP
 
#macro __zip_unzip zip_unzip
#macro zip_unzip zip_unzip_os
function zip_unzip_os(p0, p1) { 
	p0 = filename_os(p0);
	p1 = filename_os(p1);
	
	printDebug($" - Unzipping {p0} [{file_exists_empty(p0)}] to {p1} [{file_exists_empty(p1)}].")
	
	if(OS != os_macosx) return __zip_unzip(p0, p1); 
	
	// show_debug_message($"{p0}, {file_exists_empty(p0)}")
	
	if(file_exists_empty(p0))
		return __zip_unzip(p0, p1);
	
	// sometime mac double folder in the resource folder.
	var fname = filename_name(p0);
	var fdir  = filename_dir(p0);
	var fdirn = filename_name(fdir);
	var fdirr = filename_dir(fdir);
	
	// show_debug_message($"fname: {fname}");
	// show_debug_message($"fdir: {fdir}");
	
	// show_debug_message($"fdirn: {fdirn}");
	// show_debug_message($"fdirr: {fdirr}");
	
	var newf  = filenames_combine(fdirr, fdirn, fdirn, fname);
	
	// show_debug_message($"{newf}: {file_exists_empty(newf)}");
	
	return __zip_unzip(newf, p1);
}

function zip_add_folder(_zip, _zipDir, _dir) {
	var _list = directory_listdir(_dir, fa_none);
	
	for( var i = 0, n = array_length(_list); i < n; i++ ) {
		var _f = _list[i];
		var _z = string_replace(_f, _dir, _zipDir)
		
		zip_add_file(_zip, string_trim_start(_z, ["/"]), _f);
	}
		
	var _dirs = directory_listdir(_dir, fa_directory);
	for( var i = 0, n = array_length(_dirs); i < n; i++ )
		zip_add_folder(_zip, string_replace(_dirs[i], _dir, _zipDir), _dirs[i]);
}
