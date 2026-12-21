event_inherited();
draggable = false;
fsready   = -1;

#region PREF
	FSDATA = { // default
		win_width      : 1000,
		win_height     : 600,
		ui_scale       : 1,
		content_scale  : 1,
		
		view_type      : "grid", // "grid", "list"
		sort_type      : "name", // "name", "edit"
		sort_ascend    : false,
		show_hidden    : false,
		
		column         : 0, 
		column_w       : 200, 
		column_sort    : 0, 
		
		bookmark_bar_w : 240,
		
		fav            : [],
		recents        : [],
	};
	
	FAPATH = $"{DIRECTORY}Preferences\\fs.json";
	struct_override(FSDATA, json_load_struct(FAPATH));
	
	function fsPrefSave() { 
		FSDATA.win_width  = dialog_w;
		FSDATA.win_height = dialog_h;
		
		FSDATA.fav     = favourites;
		FSDATA.recents = recents;
		
		json_save_struct(FAPATH, FSDATA);
		getLocation();
	}
#endregion

#region dimension
	dialog_w = min(FSDATA.win_width,  WIN_W - ui(32));
	dialog_h = min(FSDATA.win_height, WIN_H - ui(32));
	dialog_resizable = true;
	
	address_h  = ui(44);
	action_h   = ui(44);
	
	caption    = "";
	function setCaption(_caption) { caption = _caption; return self; }
	
	bookmark_w_drag  = false;
	bookmark_drag_mx = false;
	bookmark_drag_sx = false;
	
	enter_pressing = keyboard_check(vk_enter);
#endregion

#region directory
	path_dir   = "";
	
	curr_files = [];
	curr_dirs  = [];
	all_files  = [];
	par_dirs   = [];
	
	function setDir(_dir = path_dir) { 
		if(!directory_exists(_dir)) return self;
		
		path_dir   = _dir;
		selectings = [];
		
		var _filetypes = array_safe_get_fast(filetypes_map, filetype, "All");
		
		curr_files = [];
		if(_filetypes != "Directory") {
			var _files = directory_listdir(path_dir, fa_none);
			for( var i = 0, n = array_length(_files); i < n; i++ ) {
				var _file = _files[i];
				var _fext = string_lower(filename_ext(_file));
				if(_filetypes != "All" && !has(_filetypes, _fext))
					continue;
					
				array_push(curr_files, new FileObject(_file));
			}
		}
		
		curr_dirs  = [];
		var _dirs  = directory_listdir(path_dir, fa_directory);
		for( var i = 0, n = array_length(_dirs); i < n; i++ )
			curr_dirs[i] = new DirectoryObject(_dirs[i]);
		
		par_dirs  = [];
		var _dirs  = directory_listdir(filename_dir(path_dir), fa_directory);
		for( var i = 0, n = array_length(_dirs); i < n; i++ )
			par_dirs[i] = new DirectoryObject(_dirs[i]);
			
		var _par = new DirectoryObject(filename_dir(path_dir));
		_par.name = "...";
		array_insert(par_dirs, 0, _par);
		
		sortFiles();
		return self;
	}
	
	function sortFiles() {
		if(FSDATA.sort_type == "name") {
			array_sort(curr_dirs,  function(a,b) /*=>*/ {return string_compare(a.getName(), b.getName()) * (FSDATA.sort_ascend? 1 : -1)})
			array_sort(curr_files, function(a,b) /*=>*/ {return string_compare(a.getName(), b.getName()) * (FSDATA.sort_ascend? 1 : -1)})
		}
			
		if(FSDATA.sort_type == "edit") {
			array_sort(curr_dirs,  function(a,b) /*=>*/ {return string_compare(a.getEdit(), b.getEdit()) * (FSDATA.sort_ascend? 1 : -1)})
			array_sort(curr_files, function(a,b) /*=>*/ {return string_compare(a.getEdit(), b.getEdit()) * (FSDATA.sort_ascend? 1 : -1)})
		}
		
		all_files = array_merge(curr_dirs, curr_files);
	}
	
	tb_path_dir = textBox_Text(function(d) /*=>*/ {return setDir(d)});
#endregion

#region selection
	mode = "";

	filename      = "";
	filetype      = 0;
	override      = undefined;
	
	filetypes     = [];
	filetypes_map = [];
	filetypes_str = [];
	
	filetype_w    = ui(128);
	
	multiSelect   = false;
	selectings    = [];
	selection_idx = 0;
	
	function setMode(_mode)      { mode        = _mode;  return self; }
	function setMulti(_multi)    { multiSelect = _multi; return self; }
	function setFileName(_fname) { 
		filename = _fname; 
		if(mode == "save") {
			var fname = filename_combine(path_dir, filename);
			var ext   = array_safe_get(filetypes, filetype, "");
			if(ext != "") fname = filename_ext_verify(fname, ext);
			
			override = file_exists_empty(fname)? fname : undefined;
		}
		return self; 
	}
	
	function setFileType(_ftype) {
		filetype      = 0;
		filetypes     = [];
		filetypes_map = [];
		
		draw_set_font(f_p2);
		if(_ftype == "folder") {
			filetypes_str = ["Directory"];
			filetypes_map = ["Directory"];
			filetype_w    = string_width(filetypes_str[0]) + ui(48);
			return self;
		}
	
		var splts     = string_split(_ftype, "|");
		filetypes_str = [];
		filetype_w    = ui(128);
		var _ind = 0;
		
		for( var i = 0, n = array_length(splts); i < n; i += 2 ) {
			var _name = splts[i+0];
			var _exts = splts[i+1];
			
			if(_exts == "*") {
				array_push(filetypes_str, _name);
				filetypes[_ind]     = "";
				filetypes_map[_ind] = "All";
				_ind++;
				
			} else if(_exts == "dir") {
				array_push(filetypes_str, _name);
				filetypes[_ind]     = "";
				filetypes_map[_ind] = "Directory";
				_ind++;
				
			} else {
				var _filetypes = {};
				array_push(filetypes_str, _name);
				var _extsp = string_split(_exts, ";");
				for( var j = 0, m = array_length(_extsp); j < m; j++ ) {
					var _ext = _extsp[j];
					    _ext = string_trim_start(_ext, ["*"]);
					    _ext = string_lower(_ext);
				    
				    filetypes[_ind] = _ext;
					_filetypes[$ _ext] = 1;
				}
				
				filetypes_map[_ind] = _filetypes;
				_ind++;
			}
		}
		
		for( var i = 0, n = array_length(filetypes_str); i < n; i++ )
			filetype_w = max(filetype_w, string_width(filetypes_str[i]) + ui(48));
		
		return self;
	}
	
	tb_fname = textBox_Text(function(d) /*=>*/ {return setFileName(d)}).setEmpty().setAutoUpdate();
	tb_fname.activate();
	
	sb_type  = new scrollBox(function() /*=>*/ {return filetypes_str}, function(i) /*=>*/ { filetype = i; setDir(); }).setUpdateHover(false);
#endregion

#region apply 
	onApply = undefined;
	param   = undefined;
	
	function setApply(_onApply, _param = undefined) {
		onApply = _onApply;
		param   = _param;
		return self;
	}
	
	function apply() {
		if(onApply != undefined) {
			if(multiSelect) {
				onApply(selectings, param);
				
			} else {
				var fname = filename_combine(path_dir, filename);
				var ext   = array_safe_get(filetypes, filetype, "");
				if(mode == "save" && ext != "") 
					fname = filename_ext_verify(fname, ext);
				onApply(fname, param);
			}
		}
		
		PREFERENCES.dialog_path = path_dir;
		array_remove(recents, path_dir);
		array_insert(recents, 0, path_dir);
		fsPrefSave();
		
		instance_destroy();
	}
#endregion

#region content
	grid_size = undefined;
	
	folder_hovering  = undefined;
	selecting_box    = 0;
	selecting_box_x0 = 0;
	selecting_box_y0 = 0;
	selecting_box_x1 = 0;
	selecting_box_y1 = 0;
	drawSelectorInit();
	
	sc_content = new scrollPane(0, 0, function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
		var _h = 0;
		
		var ww = sc_content.surface_w;
		var hh = sc_content.surface_h;
		var _hover = sc_content.hover;
		var _focus = sc_content.active;
		
		var _amo  = array_length(all_files);
		var _grid = FSDATA.view_type == "grid";
		
		if(_grid) {
			var _col = max(1, ceil(ww / grid_size));
			var _row = ceil(_amo / _col);
			
			var _grid_width  = ww / _col;
			var _grid_height = grid_size * .75;
			var _grid_pad    = ui(4);
			var row_padding  = ui(4);
			
			var spr_pad      = ui(12);
			
		} else {
			var _col = 1;
			var _row = _amo;
			
			var _grid_width  = ww;
			var _grid_height = max(ui(24), grid_size * .3);
			var _grid_pad    = ui(2);
			var row_padding  = 0;
			
			var spr_pad      = ui(6);
		}
		
		var gy = _y;
		var _row_height      = _grid_height;
		var _folder_hovering = undefined;
		
		if(multiSelect) {
			drawSelectorStep();
			
			if(folder_hovering == undefined) {
				if(selecting_box == 0 && mouse_lpress(_focus)) {
					selecting_box = 1;
					selecting_box_x0 = _m[0];
					selecting_box_y0 = _m[1];
				}
				
				if(mouse_lrelease(_focus)) {
					if(selecting_box == 1) selectings = [];
				}
			}
			
			if(selecting_box) {
				if(selecting_box == 1) {
					if(point_distance(selecting_box_x0, selecting_box_y0, _m[0], _m[1]) > ui(4)) {
						selecting_box = 2;
						selectings    = [];
					}
						
				} else if(selecting_box == 2) {
					drawSelector(selecting_box_x0, selecting_box_y0, _m[0], _m[1]);
				}
				
				if(mouse_lrelease(_focus))
					selecting_box = 0;
			}
			
			drawSelectorFade();
		}
		
		if(selecting_box == 2) {
			var selx0 = min(selecting_box_x0, _m[0]);
			var sely0 = min(selecting_box_y0, _m[1]);
			
			var selx1 = max(selecting_box_x0, _m[0]);
			var sely1 = max(selecting_box_y0, _m[1]);
			
		}
		
		for( var i = 0, n = array_length(all_files); i < n; i++ ) {
			var _file  = all_files[i];
			var _fpath = _file.path;
			var _fname = _file.name;
			var _fnax  = filename_name(_fpath);
			
			var isDir  = is(_file, DirectoryObject);
			
			var _c = i % _col;
			var _r = floor(i / _col);
			
			if(i && _c == 0) {
				gy += _row_height + row_padding;
				_h += _row_height + row_padding;
				_row_height = _grid_height;
			}
			
			var _gx0 = _c * _grid_width  + _grid_pad;
			var _gy0 = gy + _grid_pad;
			
			var _gx1 = _gx0 + _grid_width  - _grid_pad;
			var _gy1 = _gy0 + _grid_height - _grid_pad;
			
			var _gw  = _gx1 - _gx0;
			var _gh  = _gy1 - _gy0;
			
			var _gxc = (_gx0 + _gx1) / 2;
			var _gyc = (_gy0 + _gy1) / 2;
			
			draw_set_font(f_p3);
			var _grd_height = _grid_height;
			if(_grid) _grd_height += string_height_ext(_fnax, -1, _grid_width, true);
			
			var _draw = _gy0 + _grd_height > 0 && _gy0 < hh;
			
			var _sel = array_exists(selectings, _fpath) || _fnax == filename;
			if(_sel) draw_sprite_stretched_ext(THEME.box_r2, 0, _gx0, _gy0, _gw, _grd_height, COLORS._main_icon, .2);
			
			if(_draw) {
				var _spr = isDir? THEME.fs_folder : _file.getSpr();
				var _scc = isDir? COLORS._main_icon : c_white;
				var _saa = isDir? .75 : 1;
					
				if(!sprite_exists(_spr)) {
					var _ext = string_lower(string_replace(filename_ext(_fnax), ".", ""));
					var _ast = $"fs_ext_{_ext}";
					_spr = THEME[$ _ast];
					_scc = COLORS._main_icon;
				}
				
				if(sprite_exists(_spr)) {
					var sw = _gw - spr_pad;
					var sh = _gh - spr_pad;
					var dx, dy;
					
					if(_grid) {
						dx = _gxc;
						dy = _gyc;
						
					} else {
						dx = _gx0 + _grid_height / 2;
						dy = _gy0 + _grid_height / 2;
						
					}
					
					var _spri = folder_hovering == _file? current_time / 1000 : 0;
					draw_sprite_fit_offset(_spr, _spri, dx, dy, sw, sh, _scc, _saa);
				}
				
				if(isDir && _grid && OS == os_windows) {
					var _thm = _file.getContentThumbnail();
					if(sprite_exists(_thm)) {
						sw = (_gw - spr_pad) * .5;
						sh = (_gh - spr_pad) * .5;
						
						dx = _gxc + sw * .75 / 2;
						dy = _gyc + sh * .75 / 2;
						
						draw_sprite_fit_offset(_thm, 0, dx, dy, sw, sh);
					}
				}
				
				if(_grid) {
					draw_set_text(f_p3, fa_center, fa_top, COLORS._main_text);
					draw_text_ext_add(round(_gxc), round(_gy1), _fnax, -1, _grid_width, 1, true);
					
				} else {
					draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
					draw_text_add(round(_gx0 + _grid_height), round(_gyc), _fnax);
					
				}
			}
			
			var _hov = _hover && point_in_rectangle(_m[0], _m[1], _gx0, _gy0, _gx1, _gy0 + _grd_height - _grid_pad);
			if(_hov) {
				draw_sprite_stretched_ext(THEME.box_r2, 1, _gx0, _gy0, _gw, _grd_height, COLORS._main_icon, .5);
				_folder_hovering = _file;
				
				if(DOUBLE_CLICK) {
					if(isDir) { setDir(_fpath); break; } 
					else { setFileName(_fnax); apply();  }
					
				} else if(mouse_lpress(_focus)) {
					if(multiSelect) {
						if(key_mod_press(SHIFT) && selection_idx != i) {
							var _amo = abs(selection_idx - i) + 1;
							var _dir = sign(i - selection_idx);
							var _pnt = selection_idx;
							
							selectings = [];
							repeat(_amo) {
								array_push(selectings, all_files[_pnt].path);
								_pnt += _dir;
							}
						
						} else if(key_mod_press(CTRL)) {
							array_toggle(selectings, _fpath);
							selection_idx = i;
							
						} else {
							selectings = [_fpath];
							selection_idx = i;
						}
						
					} else setFileName(_fnax);
				}
				
			}
			
			if(selecting_box == 2) {
				var _in = rectangle_in_rectangle(selx0, sely0, selx1, sely1, _gx0, _gy0, _gx1, _gy1);
				if(_in && !_sel) array_push_unique(selectings, _fpath);
				if(!_in && _sel) array_remove(selectings, _fpath);
			}
			
			_row_height = max(_row_height, _grd_height);
		}
		
		_h += _row_height + row_padding;
		folder_hovering = _folder_hovering;
		
		if(_focus && key_mod_press(KCONTROL) && MOUSE_WHEEL != 0)
			PREFERENCES.fs_grid_size = clamp(PREFERENCES.fs_grid_size + MOUSE_WHEEL * 8, 64, 256);
		
		if(_hover && folder_hovering == undefined && mouse_rpress(_focus)) {
			menuCall("", [
				menuItem("New Folder", function() /*=>*/ { 
					textboxCall("", function(_txt) /*=>*/ {
						if(_txt == "") return;
						var _fpath = filename_combine(path_dir, _txt);
						directory_create(_fpath);
						setDir();
					})
				}), 
			]);
		}
		
		return _h;
	});
	
	sc_parent = new scrollPane(0, 0, function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 1);
		var _h = 0;
		
		var ww = sc_parent.surface_w;
		var hh = sc_parent.surface_h;
		var _hover = sc_parent.hover;
		var _focus = sc_parent.active;
		
		var hg = line_get_height(f_p3, 8);
		
		for( var i = 0, n = array_length(par_dirs); i < n; i++ ) {
			var _pdir = par_dirs[i];
			var _name = _pdir.name;
			var _path = _pdir.path;
			
			draw_sprite_ui(THEME.folder_16, 0, ui(8 + 8), _y + hg / 2, 1, 1, 0, COLORS._main_icon, .75);
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(ui(8 + 16 + 4), _y + hg / 2, _name);
			
			var _hov = _hover && point_in_rectangle(_m[0], _m[1], 0, _y, ww, _y + hg - 1);
			if(_hov) {
				draw_sprite_stretched_ext(THEME.box_r2, 1, ui(4), _y, ww - ui(4), hg, COLORS._main_icon, .5);
				if(mouse_lpress(_focus)) {
					setDir(_path);
					break;
				}
			}
			
			_y += hg;
			_h += hg;
		}
		
		return _h;
	});
#endregion

#region locations
	var lhg = line_get_height(f_p3, 4);
	
	drives = [];
	if(OS == os_windows) {
		var _driveCmd = shell_execute("C:/Windows/System32/fsutil.exe", "fsinfo drives");
		    _driveCmd = string_trim(string_replace(_driveCmd, "Drives: ", ""));
		var _drives   = string_split(_driveCmd, " ");
		
		for( var i = 0, n = array_length(_drives); i < n; i++ ) {
			var _d = _drives[i];
			    _d = string_trim(_d);
			    
			if(string_ends_with(_d, ":\\"))
				array_push(drives, _d);
		}
		
	} else if(OS == os_linux) {
		drives = [ "/home" ];
	}
	
	function getLocation() {
		favourites     = [];
		recents        = [];
		
		favourites_str = [];
		recents_str    = [];
		
		fav_map = {};
		rec_map = {};
		
		var fav = array_unique(FSDATA.fav);
		var rec = array_unique(FSDATA.recents);
		
		var _ind = 0;
		for( var i = 0, n = array_length(fav); i < n; i++ ) {
			var _fav = string_replace_all(fav[i], "\\", "/");
			var _nam = filename_name(_fav);
			if(!directory_exists(_fav)) continue;
			
			favourites[_ind]     = _fav;
			favourites_str[_ind] = _nam;
			fav_map[$ _nam]      = fav_map[$ _nam] ?? [];
			array_push(fav_map[$ _nam], _ind);
			_ind++;
		}
		
		var _favv = struct_get_names(fav_map);
		for( var i = 0, n = array_length(_favv); i < n; i++ ) {
			var _favName = _favv[i];
			var _favInd  = fav_map[$ _favName];
			if(array_length(_favInd) <= 1) continue;
			
			var _uni = false;
			do {
				var _edit = false;
				for( var j = 0, m = array_length(_favInd); j < m; j++ ) {
					var _ind = _favInd[j];
					
					var _pth = favourites[_ind];
					var _nam = favourites_str[_ind];
					var _dir = filename_name(string_replace(_pth, _nam, ""));
					
					if(_dir != "") {
						favourites_str[_ind] = filename_combine(_dir, favourites_str[_ind]);
						_edit = true;
					}
				}
				
				if(!_edit) break;
				var _arr = array_map(_favInd, function(v,i)/*=>*/{return favourites_str[v]});
				_uni = array_length(array_unique(_arr)) == array_length(_arr);
			} until(_uni);
		}
		
		var _ind = 0;
		for( var i = 0, n = array_length(rec); i < n; i++ ) {
			var _rec = string_replace_all(rec[i], "\\", "/");
			var _nam = filename_name(_rec);
			if(!directory_exists(_rec)) continue;
			
			recents[_ind]     = _rec;
			recents_str[_ind] = _nam;
			rec_map[$ _nam]   = rec_map[$ _nam] ?? [];
			array_push(rec_map[$ _nam], _ind);
			_ind++;
		}
		
		var _recc = struct_get_names(rec_map);
		for( var i = 0, n = array_length(_recc); i < n; i++ ) {
			var _recName = _recc[i];
			var _recInd  = rec_map[$ _recName];
			if(array_length(_recInd) <= 1) continue;
			
			var _uni = false;
			do {
				var _edit = false;
				for( var j = 0, m = array_length(_recInd); j < m; j++ ) {
					var _ind = _recInd[j];
					
					var _pth = recents[_ind];
					var _nam = recents_str[_ind];
					var _dir = filename_name(string_trim_end(string_replace(_pth, _nam, ""), ["/"]));
					
					if(_dir != "") {
						recents_str[_ind] = filename_combine(_dir, recents_str[_ind]);
						_edit = true;
					}
				}
				
				if(!_edit) break;
				var _arr = array_map(_recInd, function(v,i)/*=>*/{return recents_str[v]});
				_uni = array_length(array_unique(_arr)) == array_length(_arr);
			} until(_uni);
		}
		
	}
	
	getLocation();
	
	sc_drives = new scrollPane(0, 0, function(_y, _m) { 
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 0);
		    _y += ui(4);
		var _h  = ui(4);
		
		var ww = sc_drives.surface_w;
		var hh = sc_drives.surface_h;
		var _hover = sc_drives.hover;
		var _focus = sc_drives.active;
		
		var hg = line_get_height(f_p3, 4);
		
		for( var i = 0, n = array_length(drives); i < n; i++ ) {
			var _dirr = drives[i];
			
			draw_sprite_stretched_ext(THEME.box_r2, 0, ui(4), _y, ww - ui(8), hg, COLORS.panel_bg_clear_inner);
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(ui(8), _y + hg / 2, _dirr);
			
			var _hov = _hover && point_in_rectangle(_m[0], _m[1], 0, _y, ww, _y + hg - 1);
			if(_hov) {
				draw_sprite_stretched_ext(THEME.box_r2, 1, ui(4), _y, ww - ui(8), hg, COLORS._main_icon, .75);
				if(mouse_lpress(_focus)) 
					setDir(_dirr);
			}
			
			_y += hg;
			_h += hg;
		}
		
		return _h;
	});
	
	sc_fav    = new scrollPane(0, 0, function(_y, _m) { 
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 0);
		    _y += ui(4);
		var _h  = ui(4);
		
		var ww = sc_fav.surface_w;
		var hh = sc_fav.surface_h;
		var _hover = sc_fav.hover;
		var _focus = sc_fav.active;
		
		var hg = line_get_height(f_p3, 4);
		
		for( var i = 0, n = array_length(favourites); i < n; i++ ) {
			var _dirr = favourites[i];
			var _name = favourites_str[i];
			
			draw_sprite_stretched_ext(THEME.box_r2, 0, ui(4), _y, ww - ui(8), hg, COLORS.panel_bg_clear_inner);
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(ui(8), _y + hg / 2, _name);
			
			var _hov = _hover && point_in_rectangle(_m[0], _m[1], 0, _y, ww, _y + hg - 1);
			if(_hov) {
				setTOOLTIP(_dirr);
				draw_sprite_stretched_ext(THEME.box_r2, 1, ui(4), _y, ww - ui(8), hg, COLORS._main_icon, .75);
				
				if(mouse_lpress(_focus)) {
					setDir(_dirr);
					
				} else if(mouse_rpress(_focus)) {
					var _menu = [ menuItem("Remove", function(f) /*=>*/ { array_remove(favourites, f); fsPrefSave(); }).setParam(_dirr) ];
					menuCall("", _menu);
				}
			}
			
			_y += hg;
			_h += hg;
		}
		
		return _h;
	});
	
	sc_recent = new scrollPane(0, 0, function(_y, _m) { 
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 0);
		    _y += ui(4);
		var _h  = ui(4);
		
		var ww = sc_recent.surface_w;
		var hh = sc_recent.surface_h;
		var _hover = sc_recent.hover;
		var _focus = sc_recent.active;
		
		var hg = line_get_height(f_p3, 4);
		
		for( var i = 0, n = array_length(recents); i < n; i++ ) {
			var _dirr = recents[i];
			var _name = recents_str[i];
			
			draw_sprite_stretched_ext(THEME.box_r2, 0, ui(4), _y, ww - ui(8), hg, COLORS.panel_bg_clear_inner);
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(ui(8), _y + hg / 2, _name);
			
			var _hov = _hover && point_in_rectangle(_m[0], _m[1], 0, _y, ww, _y + hg - 1);
			if(_hov) {
				setTOOLTIP(_dirr);
				draw_sprite_stretched_ext(THEME.box_r2, 1, ui(4), _y, ww - ui(8), hg, COLORS._main_icon, .75);
				if(mouse_lpress(_focus)) {
					setDir(_dirr);
					
				} else if(mouse_rpress(_focus)) {
					var _menu = [ menuItem("Remove", function(f) /*=>*/ { array_remove(recents, f); fsPrefSave(); }).setParam(_dirr) ];
					menuCall("", _menu);
				}
			}
			
			_y += hg;
			_h += hg;
		}
		
		return _h;
	});
	
	drive_height  = min(5, array_length(drives)) * lhg + ui(32);
	fav_height    = array_length(favourites)     * lhg + ui(32);
	recent_height = array_length(recents)        * lhg + ui(32);
	
	total_height  = fav_height + recent_height;
	fav_height    = fav_height    / total_height;
	recent_height = recent_height / total_height;
#endregion