#region functions
	global.GLSL_FUNCTIONS    = ds_map_create();
	global.GLSL_FUNCTIONS[? "abs"]		= ["x"];
	global.GLSL_FUNCTIONS[? "acos"]		= ["x"];
	global.GLSL_FUNCTIONS[? "asfloat"]	= ["x"];
	global.GLSL_FUNCTIONS[? "asin"]		= ["x"];
	global.GLSL_FUNCTIONS[? "asint"]	= ["x"];
	global.GLSL_FUNCTIONS[? "atan"]		= ["x"];
	global.GLSL_FUNCTIONS[? "atan2"]	= ["y", "x"];
	global.GLSL_FUNCTIONS[? "ceil"]		= ["x"];
	global.GLSL_FUNCTIONS[? "clamp"]	= ["x", "min", "max"];
	global.GLSL_FUNCTIONS[? "clip"]		= ["x"];
	global.GLSL_FUNCTIONS[? "cos"]		= ["x"];
	global.GLSL_FUNCTIONS[? "cosh"]		= ["x"];
	global.GLSL_FUNCTIONS[? "cross"]	= ["x", "y"];
	global.GLSL_FUNCTIONS[? "ddx"]		= ["x"];
	global.GLSL_FUNCTIONS[? "ddy"]		= ["x"];
	global.GLSL_FUNCTIONS[? "degrees"]	= ["x"];
	global.GLSL_FUNCTIONS[? "determinant"]	= ["x"];
	global.GLSL_FUNCTIONS[? "distance"]	= ["x", "y"];
	global.GLSL_FUNCTIONS[? "dot"]		= ["x", "y"];
	global.GLSL_FUNCTIONS[? "exp"]		= ["x"];
	global.GLSL_FUNCTIONS[? "exp2"]		= ["x"];
	global.GLSL_FUNCTIONS[? "faceforward"]	= ["n", "i", "ng"];
	global.GLSL_FUNCTIONS[? "floor"]	= ["x"];
	global.GLSL_FUNCTIONS[? "fma"]		= ["a", "b", "c"];
	global.GLSL_FUNCTIONS[? "fmod"]		= ["x", "y"];
	global.GLSL_FUNCTIONS[? "frac"]		= ["x"];
	global.GLSL_FUNCTIONS[? "frexp"]	= ["x", "exp"];
	global.GLSL_FUNCTIONS[? "fwidth"]	= ["x"];
	global.GLSL_FUNCTIONS[? "isfinite"]	= ["x"];
	global.GLSL_FUNCTIONS[? "isinf"]	= ["x"];
	global.GLSL_FUNCTIONS[? "isnan"]	= ["x"];
	global.GLSL_FUNCTIONS[? "ldexp"]	= ["x", "exp"];
	global.GLSL_FUNCTIONS[? "length"]	= ["x"];
	global.GLSL_FUNCTIONS[? "lerp"]		= ["x", "y", "s"];
	global.GLSL_FUNCTIONS[? "lit"]		= ["n_dot_l", "n_dot_h", "m"];
	global.GLSL_FUNCTIONS[? "log"]		= ["x"];
	global.GLSL_FUNCTIONS[? "log10"]	= ["x"];
	global.GLSL_FUNCTIONS[? "log2"]		= ["x"];
	global.GLSL_FUNCTIONS[? "max"]		= ["x", "y"];
	global.GLSL_FUNCTIONS[? "min"]		= ["x", "y"];
	global.GLSL_FUNCTIONS[? "modf"]		= ["x", "out ip"];
	global.GLSL_FUNCTIONS[? "mul"]		= ["x", "y"];
	global.GLSL_FUNCTIONS[? "noise"]	= ["x"];
	global.GLSL_FUNCTIONS[? "normalize"]= ["x"];
	global.GLSL_FUNCTIONS[? "pow"]		= ["x", "y"];
	global.GLSL_FUNCTIONS[? "radians"]	= ["x"];
	global.GLSL_FUNCTIONS[? "rcp"]		= ["x"];
	global.GLSL_FUNCTIONS[? "reflect"]	= ["i", "n"];
	global.GLSL_FUNCTIONS[? "refract"]	= ["i", "n", "?"];
	global.GLSL_FUNCTIONS[? "round"]	= ["x"];
	global.GLSL_FUNCTIONS[? "rsqrt"]	= ["x"];
	global.GLSL_FUNCTIONS[? "saturate"]	= ["x"];
	global.GLSL_FUNCTIONS[? "sign"]		= ["x"];
	global.GLSL_FUNCTIONS[? "sin"]		= ["x"];
	global.GLSL_FUNCTIONS[? "sincos"]	= ["x", "out s", "out c"];
	global.GLSL_FUNCTIONS[? "sinh"]		= ["x"];
	global.GLSL_FUNCTIONS[? "smoothstep"]= ["min", "max", "x"];
	global.GLSL_FUNCTIONS[? "sqrt"]		= ["x"];
	global.GLSL_FUNCTIONS[? "step"]		= ["y", "x"];
	global.GLSL_FUNCTIONS[? "tan"]		= ["x"];
	global.GLSL_FUNCTIONS[? "tanh"]		= ["x"];
	global.GLSL_FUNCTIONS[? "transpose"]= ["x"];
	global.GLSL_FUNCTIONS[? "trunc"]	= ["x"];
#endregion

global.GLSL_VAR_ARR = [ 
	"bool", "float", "int", "uint", 
	"bvec2", "bvec3", "bvec4", 
	"ivec2", "ivec3", "ivec4", 
	"vec2", "vec3", "vec4", 
	"dvec2", "dvec3", "dvec4", 
	"mat2", "mat3", "mat4", 
	"sampler2D",
];
global.GLSL_VAR = {};
for( var i = 0, n = array_length(global.GLSL_VAR_ARR); i < n; i++ ) global.GLSL_VAR[$ global.GLSL_VAR_ARR[i]] = 1;

function glsl_document_parser(prompt, node = noone) {
	var params = [];
	var lines = string_split(prompt, "\n");
	
	if(node != noone)
	for( var i = node.input_fix_len, n = array_length(node.inputs); i < n; i += node.data_length ) {
		var _arg_name = node.getInputData(i + 0);
		var _arg_type = node.getInputData(i + 1);
		
		array_push(params, [ _arg_name, array_safe_get_fast(global.GLSL_VAR_ARR, _arg_type) ]);
	}
	
	for( var i = 0, n = array_length(lines); i < n; i++ ) {
		var line   = string_trim(lines[i], [ "\n", "\t", "\r", " ", ";", "{", "}" ]);
		    line   = string_replace_all(line, "(", " (");
		    line   = string_replace_all(line, ")", ") ");
		    
		var _token = string_split(line, " ");
		if(!struct_has(global.GLSL_VAR, _token[0])) continue;
		
		var _vart  = _token[0];
		var _vars  = "";
		var _eld   = 0;
		
		for( var j = 1, m = array_length(_token); j < m; j++ ) {
			var _t = string_trim(_token[j]);
			
			if(struct_has(global.GLSL_VAR, _t)) continue;
			
			if(string_char_at(_t, 1) == "(")                 { _eld++; continue; }
			if(string_char_at(_t, string_length(_t)) == ")") { _eld--; continue; }
			
			if(_eld == 0) _vars += _t;
		}
		
		_vars = string_splice(_vars, ",");
		
		var _varType = [];
		
		for( var j = 0, m = array_length(_vars); j < m; j++ ) {
			var _eq = string_splice(_vars[j], "=");
			_varType[j] = [ _eq[0], _vart ];
		}
		
		params = array_append(params, _varType);
	}
	
	return params;
}

function glsl_autocomplete_server(prompt, params = []) { 
	var res = [];
	if(string_trim(prompt) == "") return res;
	
	var pr_list = ds_priority_create();
	
	//////////////////////////////////
	ds_priority_clear(pr_list);
	
	for( var i = 0, n = array_length(params); i < n; i++ ) {
		var gl = params[i];
		
		var match = string_partial_match(string_lower(gl[0]), string_lower(prompt));
		if(match == -9999) continue;
		
		ds_priority_add(pr_list, [[THEME.ac_constant, 2], gl[0], gl[1], gl[0]], match);
	}
	
	repeat(ds_priority_size(pr_list))
		array_push(res, ds_priority_delete_max(pr_list));
	
	//////////////////////////////////
	ds_priority_clear(pr_list);
	
	for( var i = 0, n = array_length(global.GLSL_VAR_ARR); i < n; i++ ) {
		var gl = global.GLSL_VAR_ARR[i];
		
		var match = string_partial_match(string_lower(gl), string_lower(prompt));
		if(match == -9999) continue;
		
		ds_priority_add(pr_list, [[THEME.ac_constant, 3], gl, "var type", gl], match);
	}
	
	repeat(ds_priority_size(pr_list))
		array_push(res, ds_priority_delete_max(pr_list));
	
	//////////////////////////////////
	ds_priority_clear(pr_list);
	
	var F = global.GLSL_FUNCTIONS;
	var _keys = ds_map_keys_to_array(F);
	
	for( var i = 0, n = array_length(_keys); i < n; i++ ) {
		var _key  = _keys[i];
		var match = string_partial_match(string_lower(_key), string_lower(prompt));
		if(match == -9999)
			continue;
		
		ds_priority_add(pr_list, [[THEME.ac_function, 0], _key, "function", _key], match);
	}
	
	repeat(ds_priority_size(pr_list))
		array_push(res, ds_priority_delete_max(pr_list));
		
	ds_priority_destroy(pr_list);
	
	return res;
}

function glsl_function_guide_server(prompt) { 
	if(!ds_map_exists(global.GLSL_FUNCTIONS, prompt)) return "";
	
	var fn = global.GLSL_FUNCTIONS[? prompt];
	var guide = prompt + "(";
	for( var i = 0, n = array_length(fn); i < n; i++ ) 
		guide += (i? ", " : "") + string(fn[i]);
	guide += ")";
	
	return guide;
}