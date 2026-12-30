#region global
	global.glsl_reserved = {};
	global.glsl_constant = {};

	var glsl_reserved = [
		"int", "float", "vec2", "vec3", "vec4", "mat2", "mat3", "mat4", "sampler2D", "void", 
		"attribute", "uniform", "varying", 
		"and", "break", "do", "else", "end", "false", 
		"for", "function", "if", "in", "local", "nil", "not", 
		"or", "repeat", "return", "then", "true", "until", "while",
		"using"
	];
	struct_populate(global.glsl_reserved, glsl_reserved);
	
	var constant = [
		"MATRIX_VIEW", "MATRIX_PROJECTION", "MATRIX_WORLD", "MATRIX_WORLD_VIEW", "MATRIX_WORLD_VIEW_PROJECTION",
		"gl_position", "gm_Matrices", "gl_FragColor", "gm_BaseTexture", 
	];
	struct_populate(global.glsl_constant, constant);

	global.GLSL_BREAK_TOKEN = [" ", "(", ")", "[", "]", "{", "}", ".", ",", ";", "+", "-", "*", "/", "^", "=", "//"];
#endregion

function glsl_token_splice(str) {
	var st = [];
	var ss = str;
	var sp, cc, del;
	
	do {
		sp  = 999999;
		del = "";
		
		for( var i = 0, n = array_length(global.GLSL_BREAK_TOKEN); i < n; i++ ) {
			var _del = global.GLSL_BREAK_TOKEN[i];
			var _pos = string_pos(_del, ss);
			
			if(_pos != 0 && _pos < sp || (_pos == sp && string_length(del) < string_length(_del))) {
				sp  = _pos;
				del = _del;
			}
		}
		
		if(del == "") { //no delim left
			if(ss != "") array_push(st, ss);
			break;
		}
		
		var _ss = string_copy(ss, 1, sp - 1);
		if(_ss != "") array_push(st, _ss);
		if(del != "") array_push(st, del);
		
		var dl = string_length(del);
		ss = string_copy(ss, sp + dl, string_length(ss) - sp - dl + 1);
	} until(sp == 0);
	
	return st;
}

function draw_code_glsl(_x, _y, str) {
	var tx = _x;
	var ty = _y;
	var words = glsl_token_splice(str);
	
	for( var j = 0; j < array_length(words); j++ ) {
		var word = words[j];
		var wordNoS = string_trim(word);
		
		if(wordNoS == "//") __code_draw_comment = true;
		
		if(__code_draw_comment)
			draw_set_color(COLORS.lua_highlight_comment);
		
		else if(word == "(" || word == ")" || word == "[" || word == "]" || word == "{" || word == "}")
			draw_set_color(COLORS.lua_highlight_bracklet);
		
		else if(has(global.glsl_reserved, word))
			draw_set_color(COLORS.lua_highlight_keyword);
		
		else if(wordNoS == string_decimal(wordNoS) || has(global.glsl_constant, word))
			draw_set_color(COLORS.lua_highlight_number);
		
		else if(j < array_length(words) - 1)
			if(words[j + 1] == "(") draw_set_color(COLORS.lua_highlight_function);
		
		else 
			draw_set_color(COLORS._main_text);
		
		draw_text_add(tx, ty, word);
		tx += string_width(word);
	}
}