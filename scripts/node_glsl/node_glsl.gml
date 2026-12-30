#region global
	globalvar GLSL_INIT; GLSL_INIT = false;
#endregion

function Node_GLSL(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "GLSL";
	
	vertex_prep = @"attribute vec3 in_Position; // (x, y, z)
attribute vec2 in_TextureCoord; // (u, v)

varying vec2 v_vTexcoord;";

	fragment_prep = @"varying vec2 v_vTexcoord;";
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput( 3, nodeValue_Bool( "Animated",  false ));
	
	////- =Uniform
	newInput( 4, nodeValue_Bool( "u_dimension",  false ));
	newInput( 5, nodeValue_Bool( "u_frame",      false ));
	newInput( 6, nodeValue_Bool( "u_frameRatio", false ));
	
	////- =Shader
	newInput( 1, nodeValue_Text( "Vertex Shader" , @"void main() {
    vec4 _pos = vec4(in_Position.x, in_Position.y, in_Position.z, 1.0);
    gl_Position = _pos;
    v_vTexcoord = in_TextureCoord;
}"  )).setDisplay(VALUE_DISPLAY.codeGLSL);
	
	newInput( 2, nodeValue_Text( "Fragment Shader", @"void main() {
    gl_FragColor = vec4(v_vTexcoord,0.,1.);
}" )).setDisplay(VALUE_DISPLAY.codeGLSL);
	// 7
	
	newOutput(0, nodeValue_Output( "Output", VALUE_TYPE.surface, noone ));
	
	argumentRenderer([
		{ input: 3, display: "short", x: 0,  y: 0, w: .5, padl: ui(2), padr: 0 },
		{ input: 4, display: "short", x: .5, y: 0, w: .5, padl: 0, padr: ui(2) },
	]);
	
	var cc = COLORS._main_value_negative;
	vs_warning = new Inspector_Label("Warning", f_code).setColor(COLORS._main_text).setBoxColor(cc).setBorder(cc).setVisible(false);
	fs_warning = new Inspector_Label("Warning", f_code).setColor(COLORS._main_text).setBoxColor(cc).setBorder(cc).setVisible(false);
	
	vs_prep = new Inspector_Label(vertex_prep,  f_code).setColor(COLORS._main_text_sub);
	fs_prep = new Inspector_Label(fragment_prep,f_code).setColor(COLORS._main_text_sub);
	
	inspector_label_values = ["Values", true];
	input_display_list = [ 
		[ "Output",          false ],  0,  3, 
		[ "Uniforms",	     false, noone, b_argAdd ], 4, 5, 6, -2, argument_renderer,
		[ "Vertex Shader",    true ], vs_prep, 1, vs_warning, 
		[ "Fragment Shader", false ], fs_prep, 2, fs_warning, 
		inspector_label_values,
	];
	
	shader_vartype = [ "Float", "Int", "Vec2", "Vec3", "Vec4", "Sampler2D", "Color", "Mat2", "Mat3", "Mat4" ];
	shader_varcode = [ "float", "int", "vec2", "vec3", "vec4", "sampler2D", "vec4",  "mat2", "mat3", "mat4" ];
	
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		
		newInput(index + 0, nodeValue_Text(    "Uniform Name"     )).setDisplay(VALUE_DISPLAY.text_box);
		newInput(index + 1, nodeValue_EScroll( "Uniform Type",  0, {data: shader_vartype, update_hover: false} ));
		newInput(index + 2, nodeValue_Any(     "Uniform Value", 0 )).setVisible(true, true);
		newInput(index + 3, nodeValue_EScroll( "Wrap",          0, {data: ["None", "Repeat", "Clamp", "Mirror"], tooltip: __txt("Oversample")} ));
		newInput(index + 4, nodeValue_EScroll( "Interpolation", 0, {data: ["Pixel", "Bilinear"], tooltip: __txt("Interpolation")} ));
		// 5
		
		array_push(input_display_list, inAmo, inAmo + 1, inAmo + 2);
		postCreateNewInput(index);
	}
	
	setDynamicInput(5, false, VALUE_TYPE.any, DYNA_INPUT_COND.all);
	if(!LOADING && !APPENDING) createNewInput();
	
	insp1button = button(function() /*=>*/ { curr_vs = ""; curr_fs = ""; triggerRender(); }).setTooltip(__txt("Compile"))
		.setIcon(THEME.refresh_icon, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	////- Shader
	
	if(!GLSL_INIT) {
		GLSL_init(window_handle());
		GLSL_INIT = true;
	}
	
	obuff    = undefined;
	shaderID = -1;
	
	vs_lines = 0;
	fs_lines = 0;
	
	curr_vs  = "";
	curr_fs  = "";
	
	static setF = function(_uName, _uVal) /*=>*/ { if(!is_numeric(_uVal)) return; GLSL_setUniF( shaderID, _uName, _uVal ); }
	static setI = function(_uName, _uVal) /*=>*/ { if(!is_numeric(_uVal)) return; GLSL_setUniI( shaderID, _uName, _uVal ); }
	
	static setArr = function(_uName, _uVal, _len) /*=>*/ { 
		if(array_safe_length(_uVal) != _len) return;
		
		var _abuf = buffer_create(_len * 8, buffer_grow, 1);
		buffer_to_start(_abuf);
		for( var i = 0; i < _len; i++ ) 
			buffer_write(_abuf, buffer_f64, _uVal[i]);
		GLSL_setUniFArray(  shaderID, _uName, buffer_get_address(_abuf), _len ); 
		buffer_delete(_abuf);
	}
	
	static setMat = function(_uName, _uVal, _siz) /*=>*/ { 
		if(!is(_uVal, Matrix)) return;
		
		var _raw = _uVal.raw;
		var _len = _siz * _siz;
		if(array_safe_length(_raw) != _len) return;
		
		var _abuf = buffer_create(_len * 8, buffer_grow, 1);
		buffer_to_start(_abuf);
		for( var i = 0; i < _len; i++ ) 
			buffer_write(_abuf, buffer_f64, _raw[i]);
		GLSL_setUniMat(  shaderID, _uName, buffer_get_address(_abuf), _siz ); 
		buffer_delete(_abuf);
	}
	
	////- Nodes
	
	temp_surface = [noone, noone];
	
	static step = function() { argument_renderer.showValue = inspector_label_values[1]; }
	
	function setWarning(msg) {
		value_validation[VALIDATION.error] = 1;
		log_warning("GLSL compile", msg);
		logNode(msg);
		
		var _head = string_split(msg, "\n");
		if(array_empty(_head)) return;
		
		var _cont = string_split(_head[0], ":");
		
		var _shader = array_safe_get_fast(_cont, 0, "");
		var _line   = array_safe_get_fast(_cont, 1, "");
		var _code   = array_safe_get_fast(_cont, 2, "");
		var _warn   = array_safe_get_fast(_cont, 3, "");
		if(_line == "") return;
		
		var _lineSpl = string_split(_line, "(");
		if(array_length(_lineSpl) < 2) return;
		
		_line = toNumber(string_digits(_lineSpl[1]));
		var _msg = $"[{_code}] Line {_line}: {_warn}";
		
		if(string_starts_with(_shader, "Fragment")) {
			fs_warning.setVisible(true);
			fs_warning.setText(_msg);
			// print(_line, fs_lines);
			_line -= fs_lines;
			
			inputs[2].getEditWidget();
			inputs[2].display_data.line_decorations[$ _line] = { type: "warning", text: _warn };
				
		} else if(string_starts_with(_shader, "Vertex")) {
			vs_warning.setVisible(true);
			vs_warning.setText(_msg);
			_line -= vs_lines;
			
			inputs[1].getEditWidget();
			inputs[1].display_data.line_decorations[$ _line] = { type: "warning", text: _warn };
		}
		
	}
	
	static preUpdate = function() {
		var _uniAmo = getInputAmount();
		for( var i = 0; i < _uniAmo; i++ ) {
			var _ind   = input_fix_len + i * data_length;
			var _vInp  = inputs[_ind + 2];
			
			var _uName = inputs[_ind + 0].getValue();
			var _uType = inputs[_ind + 1].getValue();
			var _uVal  = inputs[_ind + 2].getValue();
			var _vType = shader_vartype[_uType];
			
			inputs[_ind + 3].setVisible(_vType == "Sampler2D");
			inputs[_ind + 4].setVisible(_vType == "Sampler2D");
			
			var vFrom = inputs[_ind + 2].value_from;
			
			switch(_vType) {
				case "Float"     : 
					if(!is(_vInp, __NodeValue_Float)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Float("Value", 0));
						refreshNodeDisplay();
					}
					
					if(is_array(_uVal)) _vInp.overrideValue(0);
					break;
					
				case "Int"       : 
					if(!is(_vInp, __NodeValue_Int)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Int("Value", 0));
						refreshNodeDisplay();
					}
					
					if(is_array(_uVal)) _vInp.overrideValue(0);
					break;
					
				case "Vec2"      : 
					if(!is(_vInp, __NodeValue_Vec2)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Vec2("Value", [0,0]));
						refreshNodeDisplay();
					}
					
					if(array_safe_length(_uVal) != 2) _vInp.overrideValue([0,0]);
					break;
					
				case "Vec3"      : 
					if(!is(_vInp, __NodeValue_Vec3)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Vec3("Value", [0,0,0]));
						refreshNodeDisplay();
					}
					
					if(array_safe_length(_uVal) != 3) _vInp.overrideValue([0,0,0]);
					break;
					
				case "Vec4"      : 
					if(!is(_vInp, __NodeValue_Vec4)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Vec4("Value", [0,0,0,0]));
						refreshNodeDisplay();
					}
					
					if(array_safe_length(_uVal) != 4) _vInp.overrideValue([0,0,0,0]);
					break;
					
				case "Sampler2D" : 
					if(!is(_vInp, __NodeValue_Surface)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Surface("Value"));
						refreshNodeDisplay();
					}
					
					if(!is_handle(_uVal)) _vInp.overrideValue(noone);
					break;
					
				case "Color"     : 
					if(!is(_vInp, __NodeValue_Color)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Color("Value", ca_black));
						refreshNodeDisplay();
					}
					
					if(!is_numeric(_uVal)) _vInp.overrideValue(ca_black);
					break;
					
				case "Mat2"      :
					if(!is(_vInp, __NodeValue_Matrix)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Matrix("Value", new Matrix(2), {size:2, resizeable:false}));
						refreshNodeDisplay();
					}
					_vInp.setDisplay(VALUE_DISPLAY.matrix, {size:2, resizeable:false});
					
					if(!is(_uVal, Matrix)) 
						_vInp.overrideValue(new Matrix(2));
					else if(_uVal.size[0] != 2 || _uVal.size[1] != 2)
						_vInp.overrideValue(new Matrix(2));
					break;
					
				case "Mat3"      : 
					if(!is(_vInp, __NodeValue_Matrix))  {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Matrix("Value", new Matrix(3), {size:3, resizeable:false}));
						refreshNodeDisplay();
					}
					_vInp.setDisplay(VALUE_DISPLAY.matrix, {size:3, resizeable:false});
					
					if(!is(_uVal, Matrix)) 
						_vInp.overrideValue(new Matrix(3));
					else if(_uVal.size[0] != 3 || _uVal.size[1] != 3)
						_vInp.overrideValue(new Matrix(2));
					break;
					
				case "Mat4"      : 
					if(!is(_vInp, __NodeValue_Matrix)) {
						inputs[_ind + 2].setFrom(noone);
						newInput(_ind+2, nodeValue_Matrix("Value", new Matrix(4), {size:4, resizeable:false}));
						refreshNodeDisplay();
					}
					_vInp.setDisplay(VALUE_DISPLAY.matrix, {size:4, resizeable:false});
					
					if(!is(_uVal, Matrix)) 
						_vInp.overrideValue(new Matrix(4));
					else if(_uVal.size[0] != 4 || _uVal.size[1] != 4)
						_vInp.overrideValue(new Matrix(4));
					break;
					
			}
		
			inputs[_ind + 2].setVisible(true, true);
		}
		
	}
	
	static update = function(_frame = CURRENT_FRAME) {
		#region data
			var _dim  = getInputData( 0);
			var _anim = getInputData( 3);
			
			var _vs   = getInputData( 1);
			var _fs   = getInputData( 2);
			
			var _uDim   = getInputData( 4);
			var _uFrame = getInputData( 5);
			var _uFrmRt = getInputData( 6);
			
			var _outSurf = outputs[0].getValue();
			
			update_on_frame = _anim;
		#endregion
		
		_outSurf        = surface_verify(_outSurf, _dim[0], _dim[1]);
		temp_surface[0] = surface_verify(temp_surface[0], _dim[0], _dim[1]);
		
		surface_clear(_outSurf);
		outputs[0].setValue(_outSurf);
		
		obuff = buffer_verify(obuff, _dim[0] * _dim[1] * 4, buffer_fixed, 1);
		
		#region shader
			var vert = vertex_prep + "\n";
			var frag = fragment_prep;
			
			var _uniAmo = getInputAmount();
			var _hasUni = false;
			
			for( var i = 4; i < input_fix_len; i++ )
				_hasUni |= getInputData(i);
				
			for( var i = 0; i < _uniAmo; i++ ) {
				var _ind   = input_fix_len + i * data_length;
				var _uName = getInputData(_ind + 0);
				if(_uName != "") _hasUni = true;
			}
			
			if(_hasUni) frag += "\n\n";
			
			if(_uDim)   frag += $"uniform vec2 u_dimension;\n";
			if(_uFrame) frag += $"uniform float u_frame;\n";
			if(_uFrmRt) frag += $"uniform float u_frameRatio;\n";
			
			for( var i = 0; i < _uniAmo; i++ ) {
				var _ind   = input_fix_len + i * data_length;
				var _uName = getInputData(_ind + 0);
				var _uType = getInputData(_ind + 1);
				if(_uName == "") continue;
				
				var _code = shader_varcode[_uType];
				frag += $"uniform {_code} {_uName};\n";
			}
			
			fs_prep.text = frag;
			_vs = vert + _vs;
			_fs = frag + _fs;
			
			vs_lines = array_length(string_split(vert, "\n")) - 1;
			fs_lines = array_length(string_split(frag, "\n")) - 1;
			
			if(curr_vs != _vs || curr_fs != _fs) {
				curr_vs  = _vs;
				curr_fs  = _fs;
				shaderID = GLSL_compile(shaderID, _vs, _fs);
				
				value_validation[VALIDATION.error] = 0;
				inputs[1].display_data.line_decorations = {};
				inputs[2].display_data.line_decorations = {};
				fs_warning.setVisible(false);
				vs_warning.setVisible(false);
				
				var _err = GLSL_getLastCompileError();
				if(_err != "") setWarning(_err);
				GLSL_clearCompileError();
			}
		#endregion
		
		if(shaderID == -1) return;
		
		#region uniform
			var _uniAmo = getInputAmount();
			var _texId  = 0;
			
			if(_uDim)   setArr( "u_dimension", _dim, 2 );
			if(_uFrame) setF( "u_frame",       _frame  );
			if(_uFrmRt) setF( "u_frameRatio",  _frame / (TOTAL_FRAMES - 1) );
			
			for( var i = 0; i < _uniAmo; i++ ) {
				var _ind = input_fix_len + i * data_length;
				
				var _uName = getInputData(_ind + 0);
				var _uType = getInputData(_ind + 1);
				var _uVal  = getInputData(_ind + 2);
				
				var _uWrp  = getInputData(_ind + 3);
				var _uInt  = getInputData(_ind + 4);
				
				if(_uName == "") continue;
				
				inputs[_ind + 1].setName($"{_uName} type");
				inputs[_ind + 2].setName($"{_uName} value");
				
				switch(shader_vartype[_uType]) {
					case "Float" : setF(   _uName, _uVal    ); break;
					case "Int"   : setI(   _uName, _uVal    ); break;
					
					case "Vec2"  : setArr( _uName, _uVal, 2 ); break;
					case "Vec3"  : setArr( _uName, _uVal, 3 ); break;
					case "Vec4"  : setArr( _uName, _uVal, 4 ); break;
					case "Color" : setArr( _uName, colorToArray(_uVal, true), 4 ); break;
					
					case "Mat2"  : setMat( _uName, _uVal, 2 ); break;
					case "Mat3"  : setMat( _uName, _uVal, 3 ); break;
					case "Mat4"  : setMat( _uName, _uVal, 4 ); break;
					
					case "Sampler2D" : 
						if(!is_surface(_uVal)) break;
						
						var sw = surface_get_width(_uVal);
						var sh = surface_get_height(_uVal);
						
						temp_surface[1] = surface_verify(temp_surface[1], sw, sh);
						surface_set_shader(temp_surface[1], sh_sample, true, BLEND.over);
							draw_surface_ext(_uVal, 0, sh, 1, -1, 0, c_white, 1);
						surface_reset_shader();
						
						var _abuf = buffer_create(4*sw*sh, buffer_grow, 1);
						buffer_get_surface(_abuf, temp_surface[1], 0);
						GLSL_setUniSurfaceData( shaderID, _texId ); 
						GLSL_setUniSurface( buffer_get_address(_abuf), sw, sh ); 
						GLSL_setUniTexture( _uName ); 
						GLSL_setUniTextureSetting(_uWrp, _uInt);
						buffer_delete(_abuf); 
						_texId++;
						break;
				}
			}
		#endregion
		
		GLSL_setDimension(_dim[0], _dim[1]);
		GLSL_render(shaderID, buffer_get_address(obuff));
		
		buffer_set_surface(obuff, temp_surface[0], 0);
		surface_set_shader(_outSurf, sh_sample, true, BLEND.over);
			draw_surface_ext(temp_surface[0], 0, _dim[1], 1, -1, 0, c_white, 1);
		surface_reset_shader();
		
		outputs[0].setValue(_outSurf);
	}
	
	////- Serialize
	
	static postDeserialize = function() {
		if(LOADING_VERSION >= 1_22_05_1) return;
		
		var _inps = load_map.inputs;
		
		_inps[1].r.d = string_trim(string_replace(_inps[1].r.d, vertex_prep,   ""));
		_inps[2].r.d = string_trim(string_replace(_inps[2].r.d, fragment_prep, ""));
		
	}
}