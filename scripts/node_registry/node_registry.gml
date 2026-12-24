#region globalvar
	globalvar ALL_NODES; ALL_NODES = {};
	globalvar NODE_PCX_CATEGORY, NODE_CATEGORY, NODE_CATEGORY_MAP;
	
	globalvar NEW_NODES;
	globalvar CUSTOM_NODES, CUSTOM_NODES_POSITION;
	
	globalvar NODE_PAGE_DEFAULT;
	globalvar NODE_PAGE_LAST;
	
	globalvar NODE_ACTION_LIST;
	globalvar NODE_ALIAS; NODE_ALIAS = {};
	
	globalvar NODE_FAV; NODE_FAV     = [];
	globalvar NODE_FAV_MAP; NODE_FAV_MAP = {};
	
	globalvar NODE_COMMONS; NODE_COMMONS = [];
	
	globalvar NODE_ADD_GLOBAL; NODE_ADD_GLOBAL = true;
#endregion

function NodeObject(_name, _node, _tooltip = "") constructor {
	name = _name;
	node = _node;
	icon = noone;
	nodekey = "";
	context = noone;
	allow_outside = false;
	
	supported_os    = [];
	is_supported_os = true;
	
	spr     = undefined;
	sprPath = undefined;
	sprLoad = false;
	
	nodeName     = script_get_name(node);
	usecreateFn  = false;
	createFn     = noone;
	createParam  = noone;

	sourceDir    = "";
	tags         = struct_try_get(NODE_ALIAS, nodeName, []);
	if(variable_global_exists($"{nodeName}_alias")) {
		tags = array_append(tags, variable_global_get($"{nodeName}_alias"));
		tags = array_filter(tags, function(t,i) /*=>*/ {return is_string(t)});
		tags = array_unique(tags);
		
		array_map_ext(tags, function(t,i) /*=>*/ {return string_lower(t)});
	}
	
	tooltip      = _tooltip;
	tooltip_spr  = undefined;
	
	pxc_version  = 0;
	new_node     = false;
	future_node    = false;
	deprecated   = false;
	
	show_in_recent = true;
	show_in_global = true;
	
	testable = true;
	
	ioArray = [];
	input_type_mask  = 0b0;
	output_type_mask = 0b0;
	
	author  = "";
	license = "";
	
	buildFn = undefined;
	if(node != -1) { 
		fnKey   = $"graph_add_{nodeName}";
		buildFn = registerLFunction("_", nodeName, "", 0, function(n) /*=>*/ { 
			var _node = PANEL_GRAPH.doNewNode(n); 
			if(!is(_node, Node)) return;
			
			if(PREFERENCES.node_add_select)
				PANEL_GRAPH.selectDragNode(_node, true);
			
		}, nodeName).setMenuName(fnKey, getName(), function() /*=>*/ {return getSpr()}).setCommandName(getName());
		buildFn.nodeName = nodeName;
	}
	
	static setSpr     = function(_s) /*=>*/ { spr = _s;                                           return self; }
	static setTags    = function(_t) /*=>*/ { array_append(tags, _t);                             return self; }
	static setTooltip = function(_t) /*=>*/ { tooltip     = _t;                                   return self; }
	static setParam   = function(_p) /*=>*/ { createParam = _p;                                   return self; }
	static notTest    = function(  ) /*=>*/ { testable    = false;                                return self; }
    static setBuild   = function(_f) /*=>*/ { createFn    = method(self, _f); usecreateFn = true; return self; }
	
	static setIO = function(t) { 
		for(var i = 0; i < argument_count; i++) { 
			input_type_mask  |= value_bit(argument[i]); 
			output_type_mask |= value_bit(argument[i]); 
			
			array_push(ioArray, value_type_to_string(argument[i]));
		} 
		return self; 
	} 
	
	static setVersion = function(version) {
		INLINE 
		if(IS_CMD) return self;
		
		pxc_version = version;
		new_node    = version >= LATEST_VERSION;
		future_node = version >  VERSION;
		
		return self;
	}
	
	static setIcon = function(_icon) {
		INLINE 
		if(IS_CMD) return self;
		
		icon = _icon;
		return self;
	}
	
	static isDeprecated = function() {
		if(IS_CMD) return self;
		deprecated = true;
		return self;
	}
	
	static hideRecent = function() {
		INLINE 
		if(IS_CMD) return self;
		
		show_in_recent = false;
		testable       = false;
		variable_struct_remove(FUNCTIONS, _fn.fnName);
		return self;
	}
	static hideGlobal = function() {
		INLINE 
		if(IS_CMD) return self;
		
		show_in_global = false;
		return self;
	}
	
	static getName       = function() /*=>*/ {return __txt_node_name(nodeName, name)};
	static getTooltip    = function() /*=>*/ {return __txt_node_tooltip(nodeName, tooltip)};
	static getTooltipSpr = function() /*=>*/ { 
		if(tooltip_spr != undefined) return tooltip_spr;
		
		tooltip_spr = noone;
		var pth = $"{sourceDir}/tooltip_spr.png";
		if(file_exists_empty(pth)) 
			tooltip_spr = sprite_add(pth, 0, false, false, 0, 0);
		
		return tooltip_spr;
	}
	static getSpr        = function() /*=>*/ {
		if(spr != undefined) return spr;
		if(sprPath == undefined) {
			spr = s_node_icon;
			return spr;
		}
		
		if(sprLoad) return THEME.loading;
		
		sprite_add_center_async(sprPath, function(s) /*=>*/ {return setSpr(s)});
		sprLoad = true;
		return THEME.loading;
	}
	
	static isVisible     = function() /*=>*/ {return !deprecated && !future_node};
	
	////- Build
	
	static build = function(_x = 0, _y = 0, _group = PANEL_GRAPH.getCurrentContext(), _param = {}, _skip_context = false) {
		if(!is_supported_os)
			noti_warning($"{name} node not supported on the current operating system.");
			
		if(!allow_outside && !_skip_context && NOT_LOAD && context != noone && !array_exists(context, instanceof(_group))) {
			noti_warning($"Cannot create node outside context.");
			return noone;
		}
		
		if(createParam != noone) {
			struct_append(_param, createParam);
			_param.sourceDir = sourceDir;
			_param.iname     = nodekey;
		}
		
		var _node = noone;
		     if(usecreateFn)       _node = createFn(_x, _y, _group, _param);
		else if(is_callable(node)) _node = new node(_x, _y, _group, _param);
		if(!is(_node, Node))  return _node;
		
		_node.name = name;
		if(_node.postBuild) _node.postBuild();
		recordAction(ACTION_TYPE.node_added, _node).setRef(_node);
		
		return _node;
	}
	
	////- Draw
	
	static drawGrid = function(_x, _y, _mx, _my, grid_width, grid_size, _param = {}) {
		var spr_x = _x + grid_width / 2;
		var spr_y = _y + grid_size  / 2;
		
		var _query = struct_try_get(_param, "query", {});
		var _draw  = true;
		
		if(struct_try_get(_query, "type") == "preset") {
			var _preset = _query.data;
			if(_preset.content == undefined) _preset.content = json_load_struct(_preset.path);
			if(_preset.thumbnail_data == -1) _preset.thumbnail_data = struct_try_get(_preset.content, "thumbnail", -1);
			var _thm = _preset.getThumbnail();
			
			if(is_surface(_thm)) {
				_draw = false;
				var _sw = surface_get_width(_thm);
				var _sh = surface_get_height(_thm);
				
				var _ss = grid_size / max(_sw, _sh);
				var _sx = spr_x - _sw * _ss / 2;
				var _sy = spr_y - _sh * _ss / 2;
				
				gpu_set_tex_filter(true);
				draw_surface_ext(_thm, _sx, _sy, _ss, _ss, 0, c_white, 1);
				gpu_set_tex_filter(false);
			}
		}
		
		if(_draw) {
			var _spr = getSpr();
			var _spw = sprite_get_width(_spr);
			var _sph = sprite_get_height(_spr);
			var _ss  = grid_size / max(_spw, _sph) * 0.85;
			
			gpu_set_tex_filter(true);
			draw_sprite_uniform(_spr, 0, spr_x, spr_y, _ss);
			gpu_set_tex_filter(false);
		}
				
		if(new_node) {
			draw_sprite_ui_uniform(THEME.node_new_badge, 0, _x + grid_width - ui(12), _y + ui(6), 1, COLORS._main_accent);
			draw_sprite_ui_uniform(THEME.node_new_badge, 1, _x + grid_width - ui(12), _y + ui(6));
		}
				
		if(deprecated) {
			draw_sprite_ui_uniform(THEME.node_deprecated_badge, 0, _x + grid_width - ui(12), _y + ui(6), 1, COLORS._main_value_negative);
			draw_sprite_ui_uniform(THEME.node_deprecated_badge, 1, _x + grid_width - ui(12), _y + ui(6));
		}
		
		var fav = struct_exists(NODE_FAV_MAP, nodeName);
		if(fav) draw_sprite_ui_uniform(THEME.favorite, 1, _x + grid_width - ui(10), _y + grid_size - ui(10), .8, CDEF.yellow, 1.);
		
		var spr_x = _x + grid_width - 4;
		var spr_y = _y + 4;
		if(icon) draw_sprite_ext(icon, 0, spr_x, spr_y, 1, 1, 0, c_white, 1);
	}
	
	static drawList = function(_x, _y, _mx, _my, _h, _w, _param = {}) {
		var fav = struct_exists(NODE_FAV_MAP, nodeName);
		if(fav) draw_sprite_ui_uniform(THEME.favorite, 1, _x + ui(16), _y + _h / 2, .8, CDEF.yellow, 1.);
		
		var spr_x  = _x + ui(32) + _h / 2;
		var spr_y  = _y          + _h / 2;
			
		var _query = struct_try_get(_param, "query", {});
		var _weigh = struct_try_get(_param, "weight", 1);
		var _draw  = true;
		
		if(struct_try_get(_query, "type") == "preset") {
			var _preset = _query.data;
			if(_preset.content == undefined) _preset.content = json_load_struct(_preset.path);
			if(_preset.thumbnail_data == -1) _preset.thumbnail_data = struct_try_get(_preset.content, "thumbnail", -1);
			var _thm = _preset.getThumbnail();
			
			if(is_surface(_thm)) {
				_draw = false;
				var _sw = surface_get_width(_thm);
				var _sh = surface_get_height(_thm);
				
				var _ss = (_h - ui(8)) / max(_sw, _sh);
				var _sx = spr_x - _sw * _ss / 2;
				var _sy = spr_y - _sh * _ss / 2;
				
				gpu_set_tex_filter(true);
				draw_surface_ext(_thm, _sx, _sy, _ss, _ss, 0, c_white, 1);
				gpu_set_tex_filter(false);
			}
		}
		
		if(_draw) {
			var _spr = getSpr();
			var ss   = (_h - ui(8)) / max(sprite_get_width(_spr), sprite_get_height(_spr));
			gpu_set_tex_filter(true);
			draw_sprite_ext(_spr, 0, spr_x, spr_y, ss, ss, 0, c_white, 1);
			gpu_set_tex_filter(false);
		}
		
		var tx = spr_x + _h / 2 + ui(4);
		var ty = spr_y;
				
		if(new_node) {
			var _nx = _w - ui(6 + 18);
			draw_sprite_ui_uniform(THEME.node_new_badge, 0, _nx, _y + _h / 2,, COLORS._main_accent);
			draw_sprite_ui_uniform(THEME.node_new_badge, 1, _nx, _y + _h / 2);
		}
				
		if(deprecated) {
			var _nx = _w - ui(6 + 18);
			draw_sprite_ui_uniform(THEME.node_deprecated_badge, 0, _nx, _y + _h / 2,, COLORS._main_value_negative);
			draw_sprite_ui_uniform(THEME.node_deprecated_badge, 1, _nx, _y + _h / 2);
		}	
		
		var _name  = getName();
		var _range = struct_try_get(_param, "range", 0);
		var _pKey  = undefined;
		
		if(struct_try_get(_query, "type") == "preset") {
			var _preset = _query.data;
			if(_preset.content[$ "asNode"]) 
				 _name = _query[$ "value"];
			else _pKey = _query[$ "value"];
			
		} else if(has(_query, "value"))
			_pKey = _query[$ "value"];
		
		if(_pKey != undefined) {
			_pKey = string_trim_start(_pKey, ["-4|"]);
			
			draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text_sub);
			draw_text_add(tx, ty, _name);
			tx += string_width(_name);
			draw_sprite_ui(THEME.arrow, 0, tx + ui(12), ty, 1, 1, 0, COLORS._main_icon, 1);
			tx += ui(24);
			
			_pKey = string_title(_pKey);
			draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
			if(is_array(_range)) 
				 draw_text_match_range(tx, ty, _pKey, _range);
			else draw_text_add(tx, ty, _pKey);
			tx += string_width(_pKey);
			
		} else {
			draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
			if(is_array(_range)) 
				 draw_text_match_range(tx, ty, _name, _range);
			else draw_text_add(tx, ty, _name);
			tx += string_width(_name);
		}
		
		return tx;
	}
	
	////- Serialize
	
	static serialize = function() {
		var _str = {
			name,
			
			spr: sprite_get_name(getSpr()),
			baseNode: nodeName,
			io: ioArray,
		}
		
		if(tooltip != "")      _str.tooltip        = tooltip;
		if(createFn != noone)  _str.build          = script_get_name(createFn);
		if(deprecated)         _str.deprecated     = true;
		if(pxc_version)        _str.pxc_version    = pxc_version;
		if(!show_in_recent)    _str.show_in_recent = show_in_recent;
		if(!array_empty(tags)) _str.alias          = tags;
		
		return _str;
	}
	
	static deserialize = function(_data, _dir) {
		sourceDir = _dir;
		
		if(has(_data, "tooltip")) setTooltip(_data.tooltip);
		
		if(has(_data, "spr")) {
			var _ispr = _data[$ "spr"];
			sprPath   = $"{DIRECTORY}NodeIcons/{_ispr}.png";
			
			_spr = asset_get_index(_ispr);
			if(sprite_exists(_spr)) setSpr(_spr);
			else if(!file_exists(sprPath)) {
				run_in(1, function(s) /*=>*/ {return print(s)}, [ $"Missing_icon|{_ispr}" ]);
				sprPath = undefined;
			}
			
		} else {
			var pth = $"{sourceDir}/icon.png";
			
			if(file_exists_empty(pth)) {
				var _spr = sprite_add(pth, 0, false, false, 0, 0);
				sprite_set_offset(_spr, sprite_get_width(_spr) / 2, sprite_get_height(_spr) / 2);
				setSpr(_spr);
				
			} else {
				var _spr = asset_get_index($"s_{string_lower(nodeName)}");
				if(sprite_exists(_spr)) setSpr(_spr);
			}
		}
			
		if(has(_data, "io")) {
			var _io = _data.io;
			for( var i = 0, n = array_length(_io); i < n; i++ ) 
				setIO(value_type_from_string(_io[i]));
		}
		
		if(has(_data, "build")) {
			var _bfn = asset_get_index(_data.build);
			if(_bfn != -1) setBuild(_bfn);
		}
		
		var _createFn = $"Node_create_{string_trim_start(nodeName, ["Node_"])}";
		_createFn = asset_get_index(_createFn);
		if(_createFn != -1) setBuild(_createFn);
		
		if(_data[$ "deprecated"] == true)
			isDeprecated();
		
		if(has(_data, "alias"))
			setTags(_data.alias);
			
		if(variable_global_exists($"{name}_alias"))
			setTags(variable_global_get($"{name}_alias"));
			
		if(has(_data, "show_in_recent"))
			show_in_recent = _data.show_in_recent;
			
		if(has(_data, "pxc_version"))
			setVersion(_data.pxc_version);
		
		if(has(_data, "params"))
			setParam(_data.params);
		
		if(has(_data, "os") && is_array(_data.os)) {
			supported_os = _data.os;
			switch(OS) {
				case os_windows : is_supported_os = array_exists(_data.os, "Windows"); break;
				case os_linux   : is_supported_os = array_exists(_data.os, "Linux");   break;
				case os_macosx  : is_supported_os = array_exists(_data.os, "MacOS");   break;
			}
		}
		
    	allow_outside = _data[$ "allow_outside"] ?? allow_outside;
		testable      = _data[$ "testable"] ?? testable;
		author        = _data[$ "author"]   ?? author;
		license       = _data[$ "license"]  ?? license;
			
		if(has(_data, "position")) {
			for( var i = 0, n = array_length(_data.position); i < n; i++ ) {
				var pos = _data.position[i];
				if(struct_has(CUSTOM_NODES_POSITION, pos))
					array_push(CUSTOM_NODES_POSITION[$ pos], self);
				else 
					CUSTOM_NODES_POSITION[$ pos] = [ self ];
			}
		}
		
		var ddir = filename_name_only(filename_dir(sourceDir));
		switch(ddir) {
			case "pSystem"   : input_type_mask |= value_bit(VALUE_TYPE.particle); break;
			case "RigidSim"  : input_type_mask |= value_bit(VALUE_TYPE.rigid);    break;
			case "SmokeSim"  : input_type_mask |= value_bit(VALUE_TYPE.sdomain);  break;
			case "StrandSim" : input_type_mask |= value_bit(VALUE_TYPE.strands);  break;
			case "VerletSim" : input_type_mask |= value_bit(VALUE_TYPE.mesh);     break;
		}
		
		return self;
	}
	
	static toString = function() /*=>*/ {return $"NodeObject {name} [{nodeName}]"};
}

	////- Nodes

function __read_node_directory(dir) {
	if(!directory_exists(dir)) return;
	__read_node_folder(dir);
	
	var _dirs = [];
	var _f = file_find_first(dir + "/*", fa_directory);
	var f, p;
	
	while(_f != "") {
		 f = _f;
		 p = $"{dir}/{f}";
		_f = file_find_next();
		
		if(!directory_exists(p)) continue;
		array_push(_dirs, p);
	}
	file_find_close();
	
	array_foreach(_dirs, function(d,i) /*=>*/ {return __read_node_directory(d)});
}

function __read_node_folder(dir) {
	var _info = dir + "/info.json";
	if(!file_exists(_info)) return;
	
	var _data   = json_load_struct(_info);
	var _name   = _data[$ "name"];
	var _base   = _data[$ "baseNode"];
	var _inme   = _data[$ "iname"]  ?? _base;
	var _custom = _data[$ "custom"] ?? false;
	
	if(is_undefined(_base)) {
		if(_name != "Custom") print($"NODE ERROR: baseNode not found for {_name} in {_info}.");
		return;
	}
	
	if(has(ALL_NODES, _inme))
		print($"NODE WARNING: Duplicate node iname {_inme} | {dir}.");
	
	// show_debug_message($"Create new node: {_name}, {_base}, {_info}" );
	
	var _node = asset_get_index(_base);
	var _n = new NodeObject(_name, _node);
	
	_n.nodekey = _inme;
	_n.deserialize(_data, dir);
	
	ALL_NODES[$ _inme] = _n;
	
	if(_custom) array_push(CUSTOM_NODES, _n);
	return _n;
}

function __read_node_display(_list, _dir) {
	var _currLab  = "";
	var _dname    = filename_name_only(_dir);
	var _internal = _dname == "Internal";
	if(_internal) NODE_PAGE_LAST = 0;
	
	for( var i = 0, n = array_length(_list); i < n; i++ ) {
		var _dl     = _list[i];
		var _name   = _dl.name;
		var _iname  = _dl[$ "iname"] ?? _name;
		var _filter = _dl[$ "context"] ?? undefined;
		var _ctx    = _dl[$ "globalContext"] ?? "";
		var _color  = struct_has(_dl, "color")? COLORS[$ _dl.color] : undefined;
		
		var _kname = _iname;
		var _nodes = _dl.nodes;
		var _head  = "";
		var _lab   = "";
		
		if(has(NODE_CATEGORY_MAP, _iname)) {
			_lobj = NODE_CATEGORY_MAP[$ _iname];
			_l = _lobj.list;
			
		} else {
			var _l     = [];
			var _lobj  = { 
				name   : _name, 
				list   : _l, 
				filter : _filter,
				color  : _color,
			};
			NODE_CATEGORY_MAP[$ _iname] = _lobj;
		}
		
		switch(_ctx) {
			case "pcx" : array_push(NODE_PCX_CATEGORY, _lobj); break;
			default    : array_insert(NODE_CATEGORY, NODE_PAGE_LAST++, _lobj); break;
		}
		
		for( var j = 0, m = array_length(_nodes); j < m; j++ ) {
			var _n = _nodes[j];
			
			if(is_string(_n)) {
				if(has(ALL_NODES, _n)) {
					var _node = ALL_NODES[$ _n];
					
					if(_node.new_node) {
						var _h = _filter == undefined? _head : _name;
						if(_currLab != _h)
							array_push(NEW_NODES, _h);
						_currLab = _h;
						array_push(NEW_NODES, _node);
					}
					
					if(_filter != undefined) {
						if(_node.context == noone) _node.context = [];
						array_append_unique(_node.context, _filter);
					}
					
					array_push(_l, _node);
					
				} else {
					var _txt = $"Missing node data [{_n}]: Check if node folder exists in {DIRECTORY}Nodes/Internal";
					noti_warning(_txt);
				}
			}
			
			if(is_struct(_n) && struct_has(_n, "label")) {
				var _k = _kname; 
				if(_head != "") _k += "/" + _head; 
				if(_lab  != "") _k += "/" + _lab;
				
				array_append(_l, CUSTOM_NODES_POSITION[$ _k]);
				
				if(!string_starts_with(_n.label, "/")) _head = _n.label; 
				else _lab = string_trim_start(_n.label, ["/"]);
				
				array_push(_l, _n.label);
			}
		}
		
		var _k = _kname; 
		if(_head != "") _k += "/" + _head; 
		if(_lab  != "") _k += "/" + _lab;
		
		array_append(_l, CUSTOM_NODES_POSITION[$ _k]);
	}
	
}

function __read_node_display_folder(dir) {
	if(!directory_exists(dir)) return;
	
	var _dirs = [];
	var _f = file_find_first(dir + "/*", fa_directory);
	
	while(_f != "") {
		array_push(_dirs, dir + "/" + _f);
		_f = file_find_next();
	}
	file_find_close();
	
	var _f = file_find_first(dir + "/*", 0);
	
	while(_f != "") {
		if(_f == "display_data.json") {
			var _dpth = dir + "/" + _f;
			var _data = json_load_struct(_dpth);
			
			__read_node_display(_data, dir);
		}
		
		_f = file_find_next();
	}
	file_find_close();
	
	array_foreach(_dirs, function(d,i) /*=>*/ {return __read_node_display_folder(d)});
}

function __initNodes(unzip = true) { 
	CUSTOM_NODES_POSITION = {};
	ALL_NODES		      = {};
	ALL_NODES_IDE	      = {};
	NODE_CATEGORY_MAP     = {};
	NODE_CATEGORY	      = [];
	NODE_PCX_CATEGORY     = [];
	NEW_NODES		      = [];
	CUSTOM_NODES	      = [];
	CUSTOM_NODES_POSITION = {};
	
	NODE_FAV     = [];
	NODE_FAV_MAP = {};
	
	NODE_PAGE_DEFAULT = 0;
	NODE_PAGE_LAST    = 0;
	
	////- DATA
	
	var root   = $"{DIRECTORY}Nodes";
	var iroot  = $"{root}/Internal";
	var icache = $"{root}/cache.json";
	
	if(unzip) {
		directory_verify(iroot);
		
		if(check_version($"{root}/version", "internal")) {
			directory_clear(iroot);
			zip_unzip($"{working_directory}pack/nodes.zip", root);
		}
		
	}
	__read_node_directory(root);
	
	if(IS_CMD) return;
	
	////- DISPLAY
	
	var _relOld = $"{DIRECTORY}Nodes/display_data.json";
	file_delete_safe(_relOld);
	
	__read_node_display_folder(root);
	
	__initNodeActions();           array_push(NODE_CATEGORY, { name : "Action", list : NODE_ACTION_LIST });
	if(!array_empty(CUSTOM_NODES)) array_push(NODE_CATEGORY, { name : "Custom", list : CUSTOM_NODES     });
	
	////- FAV
	
	var favPath = $"{DIRECTORY}Nodes/fav.json";
	if(file_exists_empty(favPath)) {
		NODE_FAV = json_load_struct(favPath);
		refreshNodeFavourite();
	}
	
	var recPath = $"{DIRECTORY}Nodes/recent.json";
	global.RECENT_NODES = file_exists_empty(recPath)? json_load_struct(recPath) : [];
	if(!is_array(global.RECENT_NODES)) global.RECENT_NODES = [];
	
	////- COMMON
	
	var comPath  = $"{DIRECTORY}Nodes/common.json";
	NODE_COMMONS = [];
	if(file_exists_empty(comPath)) 
		NODE_COMMONS = json_load_struct(comPath, NODE_COMMONS);
	
	////- HLSL
	
	__initHLSL();
}

	////- Search
	
#region search
	globalvar NODE_SEARCH_INDEXED; NODE_SEARCH_INDEXED = 0;
	globalvar NODE_INDEX; NODE_INDEX          = [];
	
	globalvar NODE_INDEX_I; NODE_INDEX_I        = 0;
	globalvar NODE_INDEX_J; NODE_INDEX_J        = 0;
	
	globalvar NODE_INDEX_curr_cat;
	globalvar NODE_INDEX_curr_group;
	globalvar NODE_INDEX_curr_groupi;
	globalvar NODE_INDEX_curr_subgroup;
	
	globalvar NODE_INDEX_index_map;
#endregion
	
function nodeIndexStart() {
	NODE_SEARCH_INDEXED = 1;
	NODE_INDEX          = [];

	NODE_INDEX_curr_cat        = undefined;
	NODE_INDEX_curr_group      = "";
	NODE_INDEX_curr_groupi     = 0;
	NODE_INDEX_curr_subgroup   = "";
	
	NODE_INDEX_index_map = {};
	
	NODE_INDEX_I = 0;
	NODE_INDEX_J = 0;
}

function nodeIndexStep() {
	var catAmo = array_length(NODE_CATEGORY);
	var cat    = NODE_CATEGORY[NODE_INDEX_I];
	var t      = get_timer();
	
	if(!has(cat, "list")) {
		NODE_INDEX_J = 0;
		NODE_INDEX_I++;
		return;
	}
	
	NODE_INDEX_curr_cat      = cat;
	NODE_INDEX_curr_group    = "";
	NODE_INDEX_curr_groupi   = 0;
	NODE_INDEX_curr_subgroup = "";
	
	var curr_filter = undefined;
	if(has(cat, "filter") && array_safe_length(cat.filter) > 0) {
		var _filter = false;
		curr_filter = {};
		for( var j = 0, m = array_length(cat.filter); j < m; j++ ) {
			if(cat.filter[j] == "") continue;
			curr_filter[$ cat.filter[j]] = 1;
			_filter = true;
		}
		
		if(!_filter) curr_filter = undefined;
	}
	
	var _content = cat.list;
	for( var m = array_length(_content); NODE_INDEX_J < m; NODE_INDEX_J++ ) {
		var _node = _content[NODE_INDEX_J];
		
		if(is_string(_node)) {
			if(string_starts_with(_node, "/")) 
				NODE_INDEX_curr_subgroup = _node;
				
			else {
				NODE_INDEX_curr_group    = _node;
				NODE_INDEX_curr_subgroup = "";
				NODE_INDEX_curr_groupi++;
			}
			continue;
		}
		
		if(has(NODE_INDEX_index_map, _node)) {
			if(curr_filter == undefined)
				NODE_INDEX_index_map[$ _node].path.cateFilter = curr_filter;
			continue;
		}
		
		var indexData = {};
		
		NODE_INDEX_index_map[$ _node] = indexData;
		array_push(NODE_INDEX, indexData);
		
		indexData.node    = _node;
		indexData.visible = is(_node, NodeObject)? _node.isVisible() : true;
		
		var _name    = string_lower(_node.getName());
		
		var _nmeArr  = string_trim_end(_name) + " ";
		var _nameArr = string_to_array(_nmeArr);
		
		indexData.name    = _name;
		indexData.nameArr = _nameArr;
		
		indexData.path = {
			node       : _node,
			
			category   : cat,
			categoryId : NODE_INDEX_I, 
			cateFilter : curr_filter,
			
			group      : NODE_INDEX_curr_group, 
			groupId    : NODE_INDEX_curr_groupi - 1, 
			subgroup   : NODE_INDEX_curr_subgroup, 
		};
		
		indexData.matchRes = [0,[]];
		
		indexData.alias      = [];
		indexData.aliasArray = [];
		
		for( var k = 0, p = array_length(_node.tags); k < p; k++ ) {
			var _tag = _node.tags[k];
			indexData.alias[k]      = _tag;
			
			var _tagArr = string_trim_end(string_lower(_tag)) + " ";
			indexData.aliasArray[k] = string_to_array(_tagArr);
		}
		
		// Preset
		indexData.preset   = [];
		if(is(_node, NodeObject) && has(PRESETS_MAP, _node.nodeName)) {
			var pres = PRESETS_MAP[$ _node.nodeName];
			var keys = struct_get_names(pres);
			
			for( var k = 0, p = array_length(keys); k < p; k++ ) {
				var key = keys[k];
				if(key == "_default" || key == "_values") continue;
				
				var preset = pres[$ key];
				if(preset.content == undefined) 
					preset.content = json_load_struct(preset.path);
				
				var isNode = preset.content[$ "asNode"] ?? false;
				var _fname = isNode? string_lower(key) : $"{indexData.name} {string_lower(key)}";
				
				var _presetData = {
					name   : _fname,
					key    : key, 
					preset : preset, 
					isNode : isNode,
				}
				
				array_push(indexData.preset, _presetData);
			}
		}
		
		if(get_timer() - t > 20_000) { NODE_INDEX_J++; return; }
	}
	
	NODE_INDEX_J = 0;
	NODE_INDEX_I++;
	
	if(NODE_INDEX_I >= catAmo)
		NODE_SEARCH_INDEXED = 2;
}

function nodeIndexComplete() {
	
}

	////- Actions
	
function refreshNodeFavourite() {
	NODE_FAV_MAP = {};
	
	for (var i = 0, n = array_length(NODE_FAV); i < n; i++) {
		var f = NODE_FAV[i];
		if(is_string(f)) NODE_FAV_MAP[$ f] = 1;
	}
}

function nodeBuild(_name, _x, _y, _group = PANEL_GRAPH.getCurrentContext()) {
	if(is_handle(_name)) // ref script Node_ID
		_name = string_replace(string(_name), "ref script ", "");
	
	if(!has(ALL_NODES, _name)) {
		var _afn = asset_get_index(_name);
		if(_afn == -1) {
			log_warning("LOAD", $"Node type {_name} not found");
			return noone;
		}
		
		return new _afn(_x, _y, _group);
	}
	
	var _skipc = is(_group, Node_Collection) || is(_group, Node_Collection_Inline);
	if(is(_group, Node_Collection_Inline)) _group = _group.group;
	
	var _node  = ALL_NODES[$ _name];
	var _bnode = _node.build(_x, _y, _group, {}, _skipc);
	KEYBOARD_RESET
	
	if(!is(_bnode, Node)) return _bnode;
	
	if(!APPENDING && !LOADING && _bnode.set_default) 
		_bnode.resetDefault();
	
	return _bnode;
}

function nodeDestroy(_node, _merge = false) { _node.destroy(_merge); }

function panelFocusNode(_node = noone, _preview = true) {
	PANEL_GRAPH.nodes_selecting = _node == noone? [] : [ _node ];
	GraphRefresh();
	
	if(_preview) 
		PANEL_PREVIEW.setNodePreview(_node);
	PANEL_INSPECTOR.setInspecting(_node);
}

function nodeClone(_nodes, _ctx = PANEL_GRAPH.getCurrentContext()) {
	if(array_empty(_nodes)) return;
	
    var _map  = {};
    var _node = [];
    
    for( var i = 0, n = array_length(_nodes); i < n; i++ ) {
    	var node = _nodes[i];
    	if(node.onClone != undefined) node.onClone();
        SAVE_NODE(_node, node, 0, 0, false, _ctx);
    }
    _map.nodes = _node;
    
    ds_map_clear(APPEND_MAP);
    APPEND_LIST     = [];
    LOADING_VERSION = SAVE_VERSION;
    
    CLONING     = true;
    APPEND_LIST = __APPEND_MAP(_map, _ctx, APPEND_LIST, false);
    var rec = recordAction(ACTION_TYPE.collection_loaded, array_clone(APPEND_LIST, 1));
        rec.setName($"Clone {array_length(APPEND_LIST)} nodes.")
    CLONING     = false;
    
    return APPEND_LIST;
}

function nodeReplace(_old, _new, _select = false) {
	var _inputs  = _new.inputs;
	var _outputs = _new.outputs;
	
	_new.renderActive = _old.renderActive;
	
	var _oil = array_length(_old.inputs);
	var _ool = array_length(_old.outputs);
	
	var _nil = array_length(_new.inputs);
	var _nol = array_length(_new.outputs);
	
	var _ii = 0;
	for( var i = 0; i < _oil; i++ ) {
		var _inp = _old.inputs[i];
		if(_inp.value_from == noone) continue;
		
		for(; _ii < _nil; _ii++) {
			var _newIn = _inputs[_ii];
			
			if(_newIn.type == _inp.type) {
				_newIn.visible_manual = _inp.visible_manual;
				_newIn.setFrom(_inp.value_from);
				break;
			}
		}
	}
	
	var _ii = 0;
	for( var i = 0; i < _oil; i++ ) {
		var _inp = _old.inputs[i];
		
		for(; _ii < _nil; _ii++) {
			var _newIn = _inputs[_ii];
			if(_newIn.value_from != noone) continue;
			
			if(_newIn.type == _inp.type && _newIn.name == _inp.name) {
				_newIn.visible_manual = _inp.visible_manual;
				_newIn.setValue(_inp.getValue(, false));
				break;
			}
		}
	}
	
	var _oo = 0;
	for( var i = 0; i < _ool; i++ ) {
		var _out = _old.outputs[i];
		var _to  = _out.getJunctionTo();
		if(array_empty(_to)) continue;
		
		for(; _oo < _nol; _oo++) {
			var _newOut = _outputs[_oo];
			
			if(_newOut.type == _out.type) {
				_newOut.visible_manual = _out.visible_manual;
				
				for( var j = 0, m = array_length(_to); j < m; j++ )
					if(_to[j].setFrom(_newOut)) break;
			}
		}
	}
	
	_old.destroy(false);
	if(_select) PANEL_GRAPH.setFocusingNode(_new);
}

function nodeSearchGlobal(_key = search_string, _context = noone) { 
	var search_list  = [];
	var pr_list      = ds_priority_create();
	
	var search_lower = string_lower(_key);
	var search_map	 = ds_map_create();
	
	#region Nodes
		for( var i = 0, n = array_length(NODE_CATEGORY); i < n; i++ ) {
			var cat = NODE_CATEGORY[i];
			
			if(!has(cat, "list"))
				continue;
			
			if(cat[$ "filter"] != undefined)
				continue;
			
			var _content = cat.list;
			for( var j = 0, m = array_length(_content); j < m; j++ ) {
				var _node = _content[j];
				
				if(is_string(_node))
					continue;
				
				if(ds_map_exists(search_map, _node)) 
					continue;
				
				var _name  = string_lower(_node.getName());
				var _match = string_partial_match_res(_name, search_lower);
				
				var searchData = { 
					name   : _node.name, 
					node   : _node, 
					weight : _match[0], 
				};
				
				ds_priority_add(pr_list, searchData, _match[0]);
				search_map[? _node] = 1;
			}
		}
		ds_map_destroy(search_map);
	#endregion

	var _curr_weight = undefined;
	var _curr_arr    = [];
	
	repeat(ds_priority_size(pr_list)) {
		var _data = ds_priority_delete_max(pr_list);
		var _wigh = _data.weight;
		
		if(_curr_weight != _wigh) {
			if(!array_empty(_curr_arr)) {
				array_sort(_curr_arr, function(a,b) /*=>*/ {return string_compare(a.name, b.name)});
				array_append(search_list, _curr_arr);
			}
			
			_curr_arr    = [_data.node];
			_curr_weight = _wigh;
			
		} else
			array_push(_curr_arr, _data.node);
			
	}
	
	if(!array_empty(_curr_arr)) {
		array_sort(_curr_arr, function(a,b) /*=>*/ {return string_compare(a.name, b.name)});
		array_append(search_list, _curr_arr);
	}
	
	ds_priority_destroy(pr_list);
	return search_list;
}
