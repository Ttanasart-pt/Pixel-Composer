#region global
	globalvar CMD_COLOR; CMD_COLOR = {
		HEADER  : "\033[95m",
	    OKBLUE  : "\033[94m",
	    OKCYAN  : "\033[96m",
	    OKGREEN : "\033[92m",
	    WARN    : "\033[93m",
	    FAIL    : "\033[91m",
	    ENDC    : "\033[0m",
	    BOLD    : "\033[1m",
	}
	
	globalvar CMD_COMMANDS; CMD_COMMANDS = {};
	
	_=new cmd_fn("flag", ["flag"], function(_args) /*=>*/ {
		var flg = _args[0];
		global.FLAG[$ flg] = !global.FLAG[$ flg];
			
		var _txt = $"Toggled debug flag: {flg} = {global.FLAG[$ flg]? "True" : "False"}";
		array_push(CMD, cmdLine(_txt, COLORS._main_value_positive) );
		log_console(_txt, true);
		return _txt;
	});
	
	_=new cmd_fn("get", ["variable"], function(_args) /*=>*/ {
		var key = string_trim(_args[0]);
		var spl = string_split(key, ".");
		var par = undefined;
		
		for( var i = 0, n = array_length(spl); i < n; i++ ) {
			if(par == undefined)    par = variable_global_get(spl[i]);
			else if(is_struct(par)) par = variable_struct_get(par, spl[i])
		}
		return par;
	});
	
	_=new cmd_fn("set", ["variable", "value"], function(_args) /*=>*/ {
		var key = string_trim(_args[0]);
		var val = string_trim(_args[1]);
		var glb = PROJECT.globalNode;
		
		if(glb.inputExist(key)) {
			for( var i = 0; i < array_length(glb.inputs); i++ ) {
				var _inp = glb.inputs[i];
				if(_inp.name != key) continue;
				
				if(_inp.type == VALUE_TYPE.text || _inp.type == VALUE_TYPE.path) {
					_inp.setValue(val);
					PROGRAM_ARGUMENTS[$ key] = val;
				} else {
					var v = evaluateFunction(val);
					_inp.setValue(v);
					PROGRAM_ARGUMENTS[$ key] = v;
				}
				break;
			}
		} else 
			PROGRAM_ARGUMENTS[$ key] = val;
		
		var _txt = $"Set global variable: {key} = {val}";
		array_push(CMD, cmdLine(_txt, COLORS._main_value_positive) );
		log_console(_txt, true);
		return _txt;
	});
	
	_=new cmd_fn("render", [], function(_args) /*=>*/ {
		PROGRAM_ARGUMENTS._rendering = 1;
		CLI_EXPORT_AMOUNT            = 0;
	});
	
	_=new cmd_fn("exit", [""], function(_args) /*=>*/ {
		game_end();
	});
	
	_=new cmd_fn("print", ["txt"], function(_args) /*=>*/ {
		print(_args[0]);
		return _args[0];
	});
	
	_=new cmd_fn("netlog", ["key*"], function(_args) /*=>*/ {
		var res = "";
		
		if(array_length(_args) == 0) {
			for( var i = 0, n = array_length(NETWORK_LOG); i < n; i++ ) {
				var _log = NETWORK_LOG[i];
				res += $"{_log.time} - {_log.txt}\n";
			}
			
		} else if(array_length(_args) == 1) {
			var _key = _args[0];
			if(!has(NETWORK_LOG_DATA, _key)) {
				array_push(CMD, cmdLine($"[Error] netdat `{_key}` not found", COLORS._main_value_negative) );
				return;
			}
			
			res += NETWORK_LOG_DATA[$ _key] + "\n"; 
		}
		
		res = string_trim_end(res);
		print(res);
		return res;
	});
	
	_=new cmd_fn("help", [], function(_args) /*=>*/ {
		var _outp = "";
		
		var _keys = struct_get_names(CMD_COMMANDS);
		array_sort(_keys, true);
		for( var i = 0, n = array_length(_keys); i < n; i++ ) 
			_outp += $"{_keys[i]}\n";
		
		var _keys = struct_get_names(CMD_FUNCTIONS);
		array_sort(_keys, true);
		for( var i = 0, n = array_length(_keys); i < n; i++ ) 
			if(!string_starts_with(_keys[i], "_")) _outp += $"{_keys[i]}\n";
			
		print(_outp);
		return _outp;
	});
	
#endregion

function cmd_fn(_cmd, _args, _fn) constructor {
	CMD_COMMANDS[$ _cmd] = self;
	cmd  = _cmd;
	args = _args;
	fn   = _fn;
}

function cmd_program() constructor {
	title   = "cmd";
	color   = CDEF.main_dkgrey;
	
	static close = function() { CMDPRG = noone; }
	static submit = function(arg) { return 0; }
}

	////- Commands
	
function cmd_error_param(command) {
	var _txt = $"[Error] `{command}` not enough argument."; 
	array_push(CMD, cmdLine(_txt, COLORS._main_value_negative) ); 
	log_console(_txt, true); 
}

function cmd_submit(command) {
	if(command == "") return undefined;
	array_push(CMD, cmdLineIn(command));
	array_push(CMDIN, command);
	
	var raw = string_splice(command, " ", false, false);
	var opt = [];	
	var cmd = [];
	
	for( var i = 0, n = array_length(raw); i < n; i++ ) {
		var _c = string_trim(raw[i]);
		array_push(string_starts_with(_c, "-")? opt : cmd, _c);
	}
	
	var cmd_type = cmd[0];
	if(has(CMD_COMMANDS, cmd_type)) {
		array_delete(cmd, 0, 1);
		
		var _cmd = CMD_COMMANDS[$ cmd_type];
		var _arg = _cmd.args;
		var _fn  = _cmd.fn;
		
		if(array_length(cmd) < array_length(_arg)) { 
			cmd_error_param(cmd_type); 
			return undefined;
		}
		
		return _fn(cmd);
	}
    
	if(has(CMD_FUNCTIONS, cmd[0])) {
		var _f    = CMD_FUNCTIONS[$ cmd[0]];
		var _vars = string_splice(array_safe_get_fast(cmd, 1, ""), ",");
		var _args = [];
			
		for( var i = 0, n = array_length(_f.args); i < n; i++ ) {
			var _arg = _f.args[i];
			var _def = _arg.fn? _arg.def() : _arg.def;
				
			if(i < array_length(_vars) && _vars[i] != "") {
				if(is_real(_def)) _args[i] = toNumber(_vars[i]);
				else              _args[i] = _vars[i];
			} else 
				_args[i] = _def;
		}
		
		callFunction(cmd[0], _args);
		cli_wait();
		print($"Calling {cmd[0]} with arguments {_args}");
		return "";
	}
	
	var _scr = asset_get_index(cmd[0]);
	if(_scr) {
		var _args = [];
		for( var i = 1, n = array_length(cmd); i < n; i++ ) {
			var _val = cmd[i];
			if(isNumber(_val)) _val = toNumber(_val);
			array_push(_args, _val);
		}
		
		var ret = call(_scr, _args);
		print($"Calling {cmd[0]} with arguments {_args}");
		return ret;
	} 
	
	var _txt = $"[Error] \"{cmd_type}\" command not found.";
	array_push(CMD, cmdLine(_txt, COLORS._main_value_negative) );
	log_console(_txt, true);
	return _txt;

	return undefined;
}

function getVar(_str) {
	var _strs = string_split(_str, ".");
	var _pnt  = undefined;
	
	for( var i = 0, n = array_length(_strs); i < n; i++ ) {
		var _s = _strs[i];
		
		if(_pnt == undefined) 
			_pnt = variable_global_get(_s);
		else if(is_struct(_pnt))
			_pnt = variable_struct_get(_pnt, _s);
			
		if(_pnt == undefined) 
			return undefined;
	}
	
	return _pnt;
}

function cmp_path_simplematch(key, path) {
	// *.png, thumbnail.png🠂
	var plen   = string_length(path);
	var apos   = string_pos("*", key);
	var keyPre = string_copy(key, 1, apos - 1);
	var keyPos = string_copy(key, apos + 1, plen - apos - 2);
	
	if(keyPre != "" && !string_starts_with( path, keyPre )) return false;
	if(keyPos != "" && !string_ends_with(   path, keyPos )) return false;
	return true;
}

function cmd_listdir(path, filt = "") {
	var files = directory_listdir(path, 0, true);
	if(filt == "" || array_empty(files)) return files;
	
	__filter = filt;
	return array_filter(files, function(f,i) /*=>*/ {return string_ends_with(f, __filter)});
}

function cmd_path(path) {
	var val   = string_split(path, ";");
	var paths = [];
	
	for( var i = 0, n = array_length(val); i < n; i++ ) {
		var v = val[i];
		
		if(!string_pos("*", v)) {
			array_push(paths, v); 
			continue;
		}
		
		var spl = string_split(v, "*", false, 1);
		var dir = spl[0];
		var pth = spl[1];
		array_push(paths, cmd_listdir(dir, pth)); 
	}
	
	return array_length(paths) == 1? paths[0] : paths;
}
