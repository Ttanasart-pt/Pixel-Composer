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
	
	_=new cmd_fn("flag", [ARG("flag")], function(_args) /*=>*/ {
		var flg = _args[0];
		global.FLAG[$ flg] = !global.FLAG[$ flg];
			
		var _txt = $"Toggled debug flag: {flg} = {global.FLAG[$ flg]? "True" : "False"}";
		array_push(CMD, cmdLine(_txt, COLORS._main_value_positive) );
		log_console(_txt, true);
		return _txt;
	}).setDesc("Toggle software flags.");
	
	_=new cmd_fn("get", [ARG("variable")], function(_args) /*=>*/ {
		var key = string_trim(_args[0]);
		var spl = string_split(key, ".");
		var par = undefined;
		
		for( var i = 0, n = array_length(spl); i < n; i++ ) {
			if(par == undefined)    par = variable_global_get(spl[i]);
			else if(is_struct(par)) par = variable_struct_get(par, spl[i])
		}
		return par;
	}).setDesc("Get software variable.");
	
	_=new cmd_fn("set", [ARG("variable"), ARG("value")], function(_args) /*=>*/ {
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
	}).setDesc("Set software variable.");
	
	_=new cmd_fn("render", [], function(_args) /*=>*/ { RenderAll(); }).setDesc("Render current project.");
	_=new cmd_fn("exit",   [], function(_args) /*=>*/ { game_end();  }).setDesc("Close the software.");
	
	_=new cmd_fn("print", [ARG("txt")], function(_args) /*=>*/ {
		print(_args[0]);
		return _args[0];
	}).setDesc("Print text to notification.");
	
	_=new cmd_fn("netlog", [ARG("key","all")], function(_args) /*=>*/ {
		var res = "";
		var key = _args[0];
		
		if(key == "all") {
			for( var i = 0, n = array_length(NETWORK_LOG); i < n; i++ ) {
				var _log = NETWORK_LOG[i];
				res += $"{_log.time} - {_log.txt}\n";
			}
			
		} else {
			if(!has(NETWORK_LOG_DATA, key)) {
				array_push(CMD, cmdLine($"[Error] netdat `{key}` not found", COLORS._main_value_negative) );
				return;
			}
			
			res += NETWORK_LOG_DATA[$ key] + "\n"; 
		}
		
		res = string_trim_end(res);
		print(res);
		return res;
		
	}).setDesc("Log network activity.");
	
	_=new cmd_fn("help", [ARG("cmd","all")], function(_args) /*=>*/ {
		var _outp = "";
		var key = _args[0];
		
		if(key == "all") {
			_outp = "Command List:\n";
			
			var _keys = struct_get_names(CMD_COMMANDS);
			array_sort(_keys, true);
			for( var i = 0, n = array_length(_keys); i < n; i++ ) 
				_outp += $"{_keys[i]}\n";
			
			var _keys = struct_get_names(CMD_FUNCTIONS);
			array_sort(_keys, true);
			for( var i = 0, n = array_length(_keys); i < n; i++ )  {
				var _key   = _keys[i];
				var _fnObj = CMD_FUNCTIONS[$ _key];
				if(_fnObj.context != "") continue;
				
				if(!string_starts_with(_key, "_")) _outp += $"{_key}\n";
			}
			
			for( var i = 0, n = array_length(_keys); i < n; i++ )  {
				var _key   = _keys[i];
				var _fnObj = CMD_FUNCTIONS[$ _key];
				if(_fnObj.context == "") continue;
				
				if(!string_starts_with(_key, "_")) _outp += $"{_key}\n";
			}
				
		} else {
			var _cmd = _args[0];
			
			var _hasc = true;
			var _name = _cmd;
			var _description = "";
			var _arguments   = [];
			
			if(has(CMD_COMMANDS, _cmd)) {
				var cmd = CMD_COMMANDS[$ _cmd];
				_description = cmd.desc;
				_arguments   = cmd.args;
				
			} else if(has(CMD_FUNCTIONS, _cmd)) {
				var cmd = CMD_FUNCTIONS[$ _cmd];
				_description = cmd.desc;
				_arguments   = cmd.args;
				
			} else
				_hasc = false;
			
			if(_hasc) {
				var args = "";
				for( var i = 0, n = array_length(_arguments); i < n; i++ ) {
					var _a = _arguments[i];
					args += $"    {_a.name}";
					if(_a.def != undefined) {
						args += " = "
						
						if(_a.fn) args += "[internal function]";
						else {
							if(is_string(_a.def)) args += $"\"{_a.def}\"";
							else args += $"{_a.def}";
						}
					}
					args += "\n";
				}
				
				_outp += $"NAME\n    {_name}\n\n";
				if(_description != "")
					_outp += $"DESCRIPTION\n    {_description}\n\n";
				_outp += $"ARGUMENTS\n{args}\n\n";
				
			} else
				_outp += $"Command {_cmd} not existed.";
		}
		
		print(_outp);
		return _outp;
		
	}).setDesc("Display help message.");
	
#endregion

function cmd_fn(_cmd, _args, _fn) constructor {
	CMD_COMMANDS[$ _cmd] = self;
	cmd  = _cmd;
	args = _args;
	fn   = _fn;
	desc = "";
	
	argcount = 0;
	for( var i = 0, n = array_length(args); i < n; i++ ) {
		if(args[i].def != undefined) continue;
		argcount++;
	}
	
	static setDesc = function(_desc) /*=>*/ { desc = _desc; return self; }
}

function cmd_program() constructor {
	title   = "cmd";
	color   = CDEF.main_dkgrey;
	
	static close = function() { CMDPRG = noone; }
	static submit = function(arg) { return 0; }
}

	////- Commands
	
function cmd_error_param(command, amo) {
	var _txt = $"[Error] `{command}` not enough argument [{amo}]."; 
	array_push(CMD, cmdLine(_txt, COLORS._main_value_negative) ); 
	log_console(_txt, true); 
	return _txt;
}

function cmd_submit(command) {
	if(command == "") return undefined;
	array_push(CMD, cmdLineIn(command));
	array_push(CMDIN, command);
	
	var raw = string_split(command, " ", false, 1);
	
	var cmd_type = string_trim(array_safe_get_fast(raw, 0, ""));
	var cmd_args = string_trim(array_safe_get_fast(raw, 1, ""));
	
	var _vars = string_split(cmd_args, ",", false);
	var _vamo = array_length(_vars);
	var _args = [];
	
	var _fn = undefined;
	if(has(CMD_COMMANDS, cmd_type))  _fn = CMD_COMMANDS[$ cmd_type];
	if(has(CMD_FUNCTIONS, cmd_type)) _fn = CMD_FUNCTIONS[$ cmd_type];
	
	if(_fn != undefined) {
		for( var i = 0, n = array_length(_fn.args); i < n; i++ ) {
			var _arg = _fn.args[i];
			var _def = _arg.fn? _arg.def() : _arg.def;
			_args[i] = _def;
			
			if(i < _vamo && _vars[i] != "") {
				if(is_real(_def)) _args[i] = toNumber(_vars[i]);
				else              _args[i] = _vars[i];
			}
			
		}
		
		if(has(CMD_COMMANDS,  cmd_type)) return _fn.fn(_args);
		if(has(CMD_FUNCTIONS, cmd_type)) return call(_fn.fn, _args);
	}
	
	var _scr = asset_get_index(cmd_type);
	if(_scr) {
		var ret = call(_scr, _args);
		print($"Calling {cmd_type} with arguments {_args}");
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
