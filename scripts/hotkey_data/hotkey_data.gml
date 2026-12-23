globalvar HOTKEYS_DATA, HOTKEYS_CUSTOM, HOTKEY_MAP;
globalvar HOTKEY_POOL; HOTKEY_POOL = {};

#macro FN_NODE_TOOL_INVOKE if(!variable_global_exists("__FN_NODE_TOOL") || variable_global_get("__FN_NODE_TOOL") == undefined) variable_global_set("__FN_NODE_TOOL", []); \
array_push(global.__FN_NODE_TOOL, function()
	
function __initHotKey() {
	HOTKEYS_CUSTOM = {};
	
	try {
	    for( var i = 0, n = array_length(global.__FN_NODE_TOOL); i < n; i++ ) 
	    	global.__FN_NODE_TOOL[i]();
	    	
	} catch(e) {
		print($"Loading hotkey failed: {e}")
	}
}

	////- Classes

function Key(_key = "", _modi = MOD_KEY.none) { 
	var _kk = key_get_name(key_get_index(_key), _modi);
	if(has(HOTKEY_POOL, _kk)) return HOTKEY_POOL[$ _kk];
	
	var _kc = new KeyCombination(_key, _modi); 
	HOTKEY_POOL[$ _kk] = _kc;
	return _kc; 
}

function KeyCombination(_key = "", _modi = MOD_KEY.none) constructor {
	_K  = key_get_index(_key);
	_M  = _modi;
	pressing = 0;
	
	static isPressing = function(hold = false) /*=>*/ {return hasKey()? key_press(_K, _M, hold) : false};
	static toString   = function() /*=>*/ {return key_get_name(_K, _M)};
	static getKeyName = function() /*=>*/ {return key_get_name(_K, _M)};
	
	static set     = function(k,m) /*=>*/ { _K = k;    _M = m;    return self; }
	static setKey  = function(k)   /*=>*/ { _K = k._K; _M = k._M; return self; }
	static hasKey  = function()    /*=>*/ {return _K > 0 || _M != MOD_KEY.none};
	static isEqual = function(k)   /*=>*/ {return _K == k._K && _M == k._M};
	
	static modify = function()     /*=>*/ { keyboard_lastchar = _K; return self; }
	
	////- Serialize
	
	static serialize   = function( ) /*=>*/ { return { key: _K, modi: _M } }
	static deserialize = function(m) /*=>*/ { _K = m.key; _M = m.modi; return self; }
}

function Hotkey(_context, _name, _key = "", _mod = MOD_KEY.none, _action = noone, _param = noone) constructor {
	tooltipContext = undefined;
	context        = _context;
	name           = _name;
	
	holdable       = false;
	hold_speed     = 1;
	holding        = 0;
	hold_timer     = 0;
	
	dkey = new KeyCombination(_key, _mod);
	key  = new KeyCombination(_key, _mod);
	keys = undefined; // alternative keys?
	
	rawAction = _action;
	param     = _param;
	
	interrupt = false;
	fnObject  = undefined;
	
	static set          = function(k,m) /*=>*/ {return key.set(k,m)};
	static setParam     = function(p)   /*=>*/ { param = p;        return self; }
	static setAction    = function(a)   /*=>*/ { rawAction = a;    return self; }
	static setInterrupt = function( )   /*=>*/ { interrupt = true; return self; }
	static setFn        = function(f)   /*=>*/ { fnObject  = f;    return self; }
	static setHold      = function(s=1) /*=>*/ { holdable  = true; hold_speed = s; return self; }
	
	static hasKey = function() /*=>*/ {return key.hasKey()};
	static modify = function() /*=>*/ { key.modify(); return self; }
	
	static refresh = function() /*=>*/ {
		if(keys == undefined) return self;
		
		keys = array_filter(keys, function(k,i) /*=>*/ {return is(k, KeyCombination) && k.hasKey()});
		
		if(array_empty(keys)) {
			keys = undefined;
			return self;
		}
		
		if(!key.hasKey())
			key = array_shift(keys);
			
		if(array_empty(keys))
			keys = undefined;
			
		return self;
	}
	
	static action = function() {
		if(param == noone) rawAction();
		else rawAction(param);
		
		if(key.hasKey())
		switch(tooltipContext ?? context) {
			case "Graph":     PANEL_GRAPH.setActionTooltip(name);     break;
			case "Preview":   PANEL_PREVIEW.setActionTooltip(name);   break;
			case "Animation": PANEL_ANIMATION.setActionTooltip(name); break;
		}
	}
	
	static getKeyName  = function() /*=>*/ {return key.toString()};
	static getNameFull = function() /*=>*/ {return string_to_var(context == 0? $"global.{name}" : $"{context}.{name}")};
	
	static isPressing  = function(h=0) /*=>*/ { 
		__h = h || holdable;
		
		var _press = false;
		var _prkey = undefined;
		
		if(key.isPressing(__h)) {
			_press = true;
			_prkey = key;
		}
		
		if(keys != undefined) {
			var ind = array_find_index(keys, function(k,i) /*=>*/ {return k.isPressing(__h)});
			if(ind != -1) {
				_press = true;
				_prkey = keys[ind];
			}
		}
		
		if(holdable) {
			if(_press) {
				var _fr = hold_speed == 0? 1 / PROJECT.animator.framerate : PREFERENCES.keyboard_repeat_speed / hold_speed;
				_press  = false;
				
				if(holding == 0 && hold_timer == 0) 
					_press = true;
					
				if(holding == 0 && hold_timer >= PREFERENCES.keyboard_repeat_start) {
					hold_timer -= PREFERENCES.keyboard_repeat_start;
					holding     = 1;
					_press      = true; 
				}
				
				if(holding == 1 && hold_timer >= _fr) {
					hold_timer -= _fr;
					_press      = true;
				}
				
				hold_timer += DELTA_TIME;
				
			} else {
				holding    = 0;
				hold_timer = 0;
			}
		}
		
		return _press? _prkey : undefined;
	}
	static isModified  = function() /*=>*/ {return !key.isEqual(dkey) || keys != undefined};
	static isEqual     = function(k) /*=>*/ {return key.isEqual(k.key)};
	
	static reset  = function(r=0) /*=>*/ { 
		key.setKey(dkey); 
		keys = undefined;
		if(r) PREF_SAVE(); 
	}
	
	static toString = function() /*=>*/ {return $"{getNameFull()}: {getKeyName()}"};
	
	////- Serialize
	
	static serialize = function() /*=>*/ { 
		var m = { context, name };
		m.key   = key._K;
		m.modi  = key._M;
		
		m.fname = getNameFull();
		m.keyd  = key.serialize();
		
		if(keys != undefined) {
			m.keys = array_map(keys, function(k,i) /*=>*/ {return k.serialize()});
			refresh();
		}
		
		return m;
	}
	
	static deserialize = function(l) /*=>*/ { 
		if(!is_struct(l)) return self; 
		
		if(has(l, "keyd"))
			 key.deserialize(l.keyd);
		else key.set(l.key, l.modi)
		
		if(has(l, "keys"))
			keys = array_map(l.keys, function(k,i) /*=>*/ {return new KeyCombination().deserialize(k)});
		
		return self; 
	}
	
	if(VERSION >= 1_18_10_1) deserialize(HOTKEYS_DATA[$ getNameFull()]);
}

function hotkeyCustom(_context, _name, _key = "", _mod = MOD_KEY.none) { 
	var _hk = new Hotkey(_context, _name, _key, _mod);
	
	if(!struct_has(HOTKEYS_CUSTOM, _context)) HOTKEYS_CUSTOM[$ _context] = {};
	HOTKEYS_CUSTOM[$ _context][$ _name] = _hk;
	
	return _hk;
}

	////- Actions

function addHotkey(_context, _name, _key, _mod, _action, _param = noone) {
	var hotkey = new Hotkey(_context, _name, _key, _mod, _action, _param);
	HOTKEYS_ALL[$ string_to_var2(_context, _name)] = hotkey;
	
	if(!has(HOTKEYS, _context)) {
		HOTKEYS[$ _context] = [];
		array_push_unique(HOTKEY_CONTEXT, _context);
	}
	
	for(var i = 0; i < array_length(HOTKEYS[$ _context]); i++) {
		var _hotkey = HOTKEYS[$ _context][i];
		if(_hotkey.name == hotkey.name) {
			delete HOTKEYS[$ _context][i];
			HOTKEYS[$ _context][i] = hotkey;
			return hotkey;
		}
	}
	
	if(_context == "") array_insert(HOTKEYS[$ _context], 0, hotkey);
	else			   array_push(HOTKEYS[$ _context], hotkey);
	
	return hotkey;
}

function find_hotkey(_context, _name) {
	if(_context == "") _context = 0;
	if(!struct_has(HOTKEYS, _context)) return getToolHotkey(_context, _name);
	
	__name = string_lower(_name);
	var hk = HOTKEYS[$ _context];
	var i  = array_find_index(hk, function(h) /*=>*/ {return string_lower(h.name) == __name});
	return i == -1? noone : hk[i];
}

function find_hotkey_ext(_key) { return HOTKEYS_ALL[$ _key] ?? -1; }

function getToolHotkey(_group, _key) {
	INLINE
	if(!struct_has(HOTKEYS_CUSTOM, _group)) return noone;
	
	var _grp = HOTKEYS_CUSTOM[$ _group];
	if(!struct_has(_grp, _key)) return noone;
	
	return _grp[$ _key];
}

function hotkey_editing(hotkey, key = undefined) {
	static vk_list = [ 
		vk_left, vk_right, vk_up, vk_down, vk_space, vk_backspace, vk_tab, vk_home, vk_end, vk_delete, vk_insert, 
		vk_pageup, vk_pagedown, vk_pause, vk_printscreen, 
		vk_f1, vk_f2, vk_f3, vk_f4, vk_f5, vk_f6, vk_f7, vk_f8, vk_f9, vk_f10, vk_f11, vk_f12,
	];
	
	HOTKEY_BLOCK = true;
	var _mod_prs = 0;
	
	if(keyboard_check(vk_control))	_mod_prs |= MOD_KEY.ctrl;
	if(keyboard_check(vk_shift))	_mod_prs |= MOD_KEY.shift;
	if(keyboard_check(vk_alt))		_mod_prs |= MOD_KEY.alt;
	
	var k = key ?? hotkey.key;
	
	if(keyboard_check_pressed(vk_escape)) {
		k.set(0,0);
		PREF_SAVE();
		
	} else if(keyboard_check_pressed(vk_anykey)) {
		k.set(keyboard_lastkey, _mod_prs);
		PREF_SAVE();
	}
}

function hotkey_draw(keyStr, _x, _y, _status = 0) {
	if(keyStr == "") return;
	
	var bc = c_white;
	var tc = c_white;
	
	switch(_status) {
		case 0 : bc = CDEF.main_dkgrey;    tc = COLORS._main_text_sub;    break;
		case 1 : bc = CDEF.main_ltgrey;    tc = CDEF.main_ltgrey;         break;
		case 2 : bc = COLORS._main_accent; tc = COLORS._main_text_accent; break;
	}
	
	draw_set_text(f_hotkey, fa_right, fa_center, tc);
	draw_text(_x, _y - ui(2), keyStr);
}

function hotkey_serialize() {
	var _context = [];
	for(var i = 0, n = array_length(HOTKEY_CONTEXT); i < n; i++) {
		var cn = HOTKEY_CONTEXT[i];
		var ll = HOTKEYS[$ cn];
		
		for(var j = 0, m = array_length(ll); j < m; j++) {
			var _hk = ll[j];
			if(!_hk.isModified()) continue;
			
			array_push(_context, _hk.serialize());
		}
	}
	
	var _node = [];
	var _cust = variable_struct_get_names(HOTKEYS_CUSTOM);
	for(var i = 0, n = array_length(_cust); i < n; i++) {
		var nd = _cust[i];
		var nl = HOTKEYS_CUSTOM[$ nd];
		var kk = variable_struct_get_names(nl);
		
		for (var j = 0, m = array_length(kk); j < m; j++) {
			var _nm = kk[j];
			var _hk = nl[$ _nm];
			if(_hk.isModified()) continue;
			
			array_push(_node, _hk.serialize());
		}
	}
	
	var _graph = {};
	for( var i = 0, n = array_length(GRAPH_ADD_NODE_KEYS); i < n; i++ ) {
		var _ky = GRAPH_ADD_NODE_KEYS[i];
		_graph[$ _ky.name] = _ky.serialize();
	}
	
	json_save_struct(PREFERENCES_DIR + "hotkeys.json", { context: _context, node: _node, graph: _graph }, true);
}

function hotkey_deserialize() {
	HOTKEYS_DATA = {};
	
	var path = PREFERENCES_DIR + "hotkeys.json";
	print($"Loading hotkey data from {path}")
	
	if(!file_exists(path)) return;
	
	var map = json_load_struct(path);
	if(!is_struct(map)) return;
	
	var fn = function(n) /*=>*/ { HOTKEYS_DATA[$ string_to_var(n.context == 0? $"global.{n.name}" : $"{n.context}.{n.name}")] = n; };
	
	if(struct_has(map, "context")) array_foreach(map.context, fn);
	if(struct_has(map, "node"))    array_foreach(map.node,    fn);
	if(struct_has(map, "graph"))   HOTKEYS_DATA.graph = map.graph;
}

	////- ACTION-BASED SYSTEM

function hotkey_refresh() {
	HOTKEY_MAP = {};
	
	var conts = struct_get_names(HOTKEYS);
	
	for( var i = 0, n = array_length(conts); i < n; i++ ) {
		var _ctx = conts[i];
		var list = HOTKEYS[$ _ctx];
		
		for( var i = 0, n = array_length(list); i < n; i++ ) {
			var h = list[i];
			if(!h.hasKey()) continue;
			
			var kname = h.getKeyName();
			if(!has(HOTKEY_MAP, kname))
				HOTKEY_MAP[$ kname] = [];
				
			array_push(HOTKEY_MAP[$ kname], h);
		}
	}
}

function hotkey_check(_str) {
	if(!has(HOTKEY_MAP, _str)) return;
	
	var _toAct   = [];
	var _toActIn = undefined;
	
	var _list = HOTKEY_MAP[$ _str];
	for( var i = 0, n = array_length(_list); i < n; i++ ) {
		var h = _list[i];
		
		if(h.isPressing()) {
			if(h.key == noone) h.action(); // Modifier action trigger immediately
			else if(h.interrupt) _toActIn = h;
			else array_push(_toAct, h);
		}
	}
}