#region global
	globalvar GLSL_INIT; GLSL_INIT = false;
#endregion

function Node_GLSL(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "GLSL";
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	
	////- =Shader
	newInput( 1, nodeValue_Text( "Vertex Shader" , @"attribute vec3 in_Position; // (x, y, z)
attribute vec2 in_TextureCoord; // (u, v)

varying vec2 v_vTexcoord;

void main() {
    vec4 _pos = vec4(in_Position.x, in_Position.y, in_Position.z, 1.0);
    gl_Position = _pos;
    v_vTexcoord = in_TextureCoord;
}"  )).setDisplay(VALUE_DISPLAY.codeGLSL);
	
	newInput( 2, nodeValue_Text( "Fragment Shader", @"varying vec2 v_vTexcoord;

void main() {
    gl_FragColor = vec4(v_vTexcoord,0.,1.);
}" )).setDisplay(VALUE_DISPLAY.codeGLSL);
	// 3
	
	newOutput(0, nodeValue_Output( "Output", VALUE_TYPE.surface, noone ));
	
	argumentRenderer();
	
	var cc = COLORS._main_value_negative;
	fs_warning = new Inspector_Label("Warning", f_code).setColor(COLORS._main_text).setBoxColor(cc).setBorder(cc).setVisible(false);
	vs_warning = new Inspector_Label("Warning", f_code).setColor(COLORS._main_text).setBoxColor(cc).setBorder(cc).setVisible(false);
	
	inspector_label_values = ["Values", true];
	input_display_list = [ 
		[ "Output",          false ],  0, 
		[ "Uniforms",	     false, noone, b_argAdd ], argument_renderer,
		[ "Vertex Shader",    true ],  1, vs_warning, 
		[ "Fragment Shader", false ],  2, fs_warning, 
		inspector_label_values,
	];
	
	shader_vartype = [ "Float", "Int", "Vec2", "Vec3", "Vec4", "Sampler2D", "Color" ];
	
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		
		newInput(index + 0, nodeValue_Text(    "Uniform Name" )).setDisplay(VALUE_DISPLAY.text_box);
		newInput(index + 1, nodeValue_EScroll( "Uniform Type",  0, shader_vartype ));
		newInput(index + 2, nodeValue_Any(     "Uniform Value", 0 )).setVisible(true, true);
		
		array_push(input_display_list, inAmo, inAmo + 1, inAmo + 2);
		postCreateNewInput(index);
	}
	
	setDynamicInput(3, false, VALUE_TYPE.any, DYNA_INPUT_COND.all);
	if(!LOADING && !APPENDING) createNewInput();
	
	insp1button = button(function() /*=>*/ { curr_vs = ""; curr_fs = ""; triggerRender(); }).setTooltip(__txt("Compile"))
		.setIcon(THEME.refresh_icon, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	////- Nodes
	
	// attribute_surface_depth();
	temp_surface = [noone,noone];
	
	if(!GLSL_INIT) {
		GLSL_init(window_handle());
		GLSL_INIT = true;
	}
	
	obuff    = undefined;
	shaderID = -1;
	
	curr_vs  = "";
	curr_fs  = "";
	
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
			
			inputs[2].getEditWidget();
			inputs[2].display_data.line_decorations[$ _line] = { type: "warning", text: _warn };
				
		} else if(string_starts_with(_shader, "Vertex")) {
			vs_warning.setVisible(true);
			vs_warning.setText(_msg);
			
			inputs[1].getEditWidget();
			inputs[1].display_data.line_decorations[$ _line] = { type: "warning", text: _warn };
		}
		
	}
	
	static update = function() {
		#region data
			var _dim = getInputData( 0);
			
			var _vs  = getInputData( 1);
			var _fs  = getInputData( 2);
			
			var _uniAmo = getInputAmount();
			for( var i = 0; i < _uniAmo; i++ ) {
				var _ind   = input_fix_len + i * data_length;
				var _vInp  = inputs[_ind+2];
				
				var _uType = getInputData(_ind + 1);
				var _uVal  = getInputData(_ind + 2);
				
				switch(shader_vartype[_uType]) {
					case "Float"     : 
						if(is_array(_uVal)) _vInp.overrideValue(0);
						
						_vInp.setType(VALUE_TYPE.float);
						_vInp.setDisplay(VALUE_DISPLAY._default);
						break;
						
					case "Int"       : 
						if(is_array(_uVal)) _vInp.overrideValue(0);
						
						_vInp.setType(VALUE_TYPE.integer);
						_vInp.setDisplay(VALUE_DISPLAY._default);
						break;
						
					case "Vec2"      : 
						if(array_safe_length(_uVal) != 2) _vInp.overrideValue([0,0]);
						
						_vInp.setType(VALUE_TYPE.float);
						_vInp.setDisplay(VALUE_DISPLAY.vector, {length: 2});
						break;
						
					case "Vec3"      : 
						if(array_safe_length(_uVal) != 3) _vInp.overrideValue([0,0,0]);
						
						_vInp.setType(VALUE_TYPE.float);
						_vInp.setDisplay(VALUE_DISPLAY.vector, {length: 3});
						break;
						
					case "Vec4"      : 
						if(array_safe_length(_uVal) != 4) _vInp.overrideValue([0,0,0,0]);
						
						_vInp.setType(VALUE_TYPE.float);
						_vInp.setDisplay(VALUE_DISPLAY.vector, {length: 4});
						break;
						
					case "Sampler2D" : 
						if(is_array(_uVal)) _vInp.overrideValue(noone);
						
						_vInp.setType(VALUE_TYPE.surface);
						_vInp.setDisplay(VALUE_DISPLAY._default);
						break;
						
					case "Color"     : 
						if(is_array(_uVal)) _vInp.overrideValue(ca_black);
						
						_vInp.setType(VALUE_TYPE.color);
						_vInp.setDisplay(VALUE_DISPLAY._default);
						break;
						
				}
			}
			
			var _outSurf = outputs[0].getValue();
		#endregion
		
		_outSurf        = surface_verify(_outSurf, _dim[0], _dim[1]);
		temp_surface[0] = surface_verify(temp_surface[0], _dim[0], _dim[1]);
		
		surface_clear(_outSurf);
		outputs[0].setValue(_outSurf);
		
		obuff = buffer_verify(obuff, _dim[0] * _dim[1] * 4, buffer_fixed, 1);
		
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
		
		if(shaderID == -1) return;
		
		#region uniform
			var _uniAmo = getInputAmount();
			var _texId  = 0;
			
			for( var i = 0; i < _uniAmo; i++ ) {
				var _ind = input_fix_len + i * data_length;
				
				var _uName = getInputData(_ind + 0);
				var _uType = getInputData(_ind + 1);
				var _uVal  = getInputData(_ind + 2);
				
				if(_uName == "") continue;
				
				inputs[_ind + 1].setName($"{_uName} type");
				inputs[_ind + 2].setName($"{_uName} value");
				
				switch(shader_vartype[_uType]) {
					case "Float"     : 
						if(!is_numeric(_uVal)) break; 
						GLSL_setUniF( shaderID, _uName, _uVal ); break;
						
					case "Int"       : 
						if(!is_numeric(_uVal)) break;
						GLSL_setUniI( shaderID, _uName, _uVal ); break;
					
					case "Vec2"      : 
						if(array_safe_length(_uVal) != 2) break;
						var _abuf = buffer_create(2*8, buffer_grow, 1);
						buffer_to_start(_abuf);
						buffer_write(_abuf, buffer_f64, _uVal[0]);
						buffer_write(_abuf, buffer_f64, _uVal[1]);
						GLSL_setUniFArray(  shaderID, _uName, buffer_get_address(_abuf), 2 ); 
						buffer_delete(_abuf);
						break;
						
					case "Vec3"      : 
						if(array_safe_length(_uVal) != 3) break;
						var _abuf = buffer_create(3*8, buffer_grow, 1);
						buffer_to_start(_abuf);
						buffer_write(_abuf, buffer_f64, _uVal[0]);
						buffer_write(_abuf, buffer_f64, _uVal[1]);
						buffer_write(_abuf, buffer_f64, _uVal[2]);
						GLSL_setUniFArray(  shaderID, _uName, buffer_get_address(_abuf), 3 ); 
						buffer_delete(_abuf);
						break;
						
					case "Vec4"      : 
						if(array_safe_length(_uVal) != 4) break;
						var _abuf = buffer_create(4*8, buffer_grow, 1);
						buffer_to_start(_abuf);
						buffer_write(_abuf, buffer_f64, _uVal[0]);
						buffer_write(_abuf, buffer_f64, _uVal[1]);
						buffer_write(_abuf, buffer_f64, _uVal[2]);
						buffer_write(_abuf, buffer_f64, _uVal[3]);
						GLSL_setUniFArray(  shaderID, _uName, buffer_get_address(_abuf), 4 ); 
						buffer_delete(_abuf);
						break;
						
					case "Color"     : 
						if(!is_numeric(_uVal)) break;
						var _abuf = buffer_create(4*8, buffer_grow, 1);
						buffer_to_start(_abuf);
						buffer_write(_abuf, buffer_f64, _color_get_r(_uVal));
						buffer_write(_abuf, buffer_f64, _color_get_g(_uVal));
						buffer_write(_abuf, buffer_f64, _color_get_b(_uVal));
						buffer_write(_abuf, buffer_f64, _color_get_a(_uVal));
						GLSL_setUniFArray(  shaderID, _uName, buffer_get_address(_abuf), 4 ); 
						buffer_delete(_abuf); 
						break;
						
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
}