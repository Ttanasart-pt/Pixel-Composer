#region vb
	vertex_format_begin();
	vertex_format_add_position();
	vertex_format_add_color();
	vertex_format_add_texcoord();
	global.HLSL_VB_FORMAT = vertex_format_end();

	global.HLSL_VB_PLANE = vertex_create_buffer();
	vertex_begin(global.HLSL_VB_PLANE, global.HLSL_VB_FORMAT);
		
		vertex_add_2pct(global.HLSL_VB_PLANE, 0, 0, 0, 0, c_white);
		vertex_add_2pct(global.HLSL_VB_PLANE, 0, 1, 0, 1, c_white);
		vertex_add_2pct(global.HLSL_VB_PLANE, 1, 0, 1, 0, c_white);
		vertex_add_2pct(global.HLSL_VB_PLANE, 1, 1, 1, 1, c_white);
		
	vertex_end(global.HLSL_VB_PLANE);
#endregion

#region libraries
	globalvar HLSL_LIBRARIES, HLSL_LIBRARIES_ARR;
	
	function __initHLSL() {
		HLSL_LIBRARIES     = {};
		HLSL_LIBRARIES_ARR = [];
		
		var _dir = $"{DIRECTORY}Nodes/HLSL";
		directory_verify(_dir);
		var _files = readFolder(_dir);
		
		for( var i = 0, n = array_length(_files); i < n; i++ ) {
			var _f = _files[i];
			var _n = string_replace(_f, _dir + "/", "");
			    _n = string_replace(_n, filename_ext(_n), "");
			
			HLSL_LIBRARIES[$ _n] = _f;
			array_push(HLSL_LIBRARIES_ARR, _n);
		}
	}
#endregion

function Node_HLSL(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name   = "HLSL";
	shader = { vs: -1, fs: -1 };
	create_surface = false;
	
	defHLSL = @"float4 surfaceColor = gm_BaseTextureObject.Sample(gm_BaseTexture, input.uv);
output.color = surfaceColor;"
	
	newInput( 2, nodeValue_Surface( "Base Texture" ));
	
	////- =Preprocess
	newInput( 3, nodeValue_Text( "Libraries"       ));
	
	////- =Shader
	newInput( 0, nodeValue_Text( "Vertex"          ));
	newInput( 4, nodeValue_Text( "Global"          ));
	newInput( 1, nodeValue_Text( "Main", defHLSL   ));
	// 5
	
	newOutput(0, nodeValue_Output( "Surface", VALUE_TYPE.surface, noone ));
	array_foreach(inputs, function(n) /*=>*/ { n.rejectArray(); if(n.type == VALUE_TYPE.text) n.setDisplay(VALUE_DISPLAY.codeHLSL); });
	
	function createNewInput(index = array_length(inputs)) {
		static shader_vartype = [ "Float", "Int", "Vec2", "Vec3", "Vec4", "Mat3", "Mat4", "Sampler2D", "Color" ];
		var inAmo = array_length(inputs);
		
		newInput(index + 0, nodeValue_Text(    "Argument name" )).setDisplay(VALUE_DISPLAY.text_box);
		newInput(index + 1, nodeValue_EScroll( "Argument type",  0, { data: shader_vartype, update_hover: false }));
		newInput(index + 2, nodeValue(         "Argument value", self, CONNECT_TYPE.input, VALUE_TYPE.float, 0 )).setVisible(true, true);
		
		inputs[index + 1].getEditWidget().interactable = false;
		inputs[index + 2].getEditWidget().interactable = false;
							
		array_push(input_display_list, inAmo, inAmo + 1, inAmo + 2);
		postCreateNewInput(index);
	}
	
	argumentRenderer();
	
	#region Template
		vs_string  = "#define MATRIX_WORLD                 0\n#define MATRIX_WORLD_VIEW            1\n#define MATRIX_WORLD_VIEW_PROJECTION 2";
		vs_string += @"

cbuffer Matrices : register(b0) {
    float4x4 gm_Matrices[3];
};

struct VertexShaderInput {
    float3 pos      : POSITION;
    float3 color    : COLOR0;
    float2 uv       : TEXCOORD0;
};

struct VertexShaderOutput {
    float4 pos      : SV_POSITION;
    float2 uv       : TEXCOORD0;
};

void main(in VertexShaderInput input, out VertexShaderOutput output) {
    output.pos  = mul(gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION], float4(input.pos, 1.0f));
    output.uv   = input.uv;   
}";
	
		fs_preMain  = @"Texture2D gm_BaseTextureObject : register(t0);
SamplerState gm_BaseTexture    : register(s0);

struct VertexShaderOutput {
    float4 pos      : SV_POSITION;
    float2 uv       : TEXCOORD0;
};

struct PixelShaderOutput {
    float4 color : SV_TARGET0;
};

";
		fs_postMain   = @"void main(in VertexShaderOutput _input, out PixelShaderOutput output) {
    VertexShaderOutput input = _input;
";

		fs_postString = "}";
	#endregion
	
	libraries     = [];
	libraryParams = [];
	preMainLabel  = new Inspector_Label(fs_preMain,  _f_code_s);
	postMainLabel = new Inspector_Label(fs_postMain, _f_code_s);
	
	inspector_label_values = ["Values", true];
	input_display_list = [ 2, 
		[ "Preprocessor",     true ], 3, 
		[ "Arguments",	     false, noone, b_argAdd ], argument_renderer,
		[ "Vertex Shader",    true ], new Inspector_Label(vs_string, _f_code_s),
		[ "Fragment Shader", false ], preMainLabel, 4, postMainLabel, 1, new Inspector_Label(fs_postString, _f_code_s), 
		inspector_label_values, 
	];

	setDynamicInput(3, false);
	if(!LOADING && !APPENDING) createNewInput();
	
	////- Node
	
	insp1button = button(function() /*=>*/ { curr_fs = ""; curr_fs_full = ""; triggerRender(); }).setTooltip(__txt("Compile"))
		.setIcon(THEME.sequence_control, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	insp2button = button(function() /*=>*/ { dialogPanelCall(new Panel_HLSL_Libraries()); }).setTooltip(__txt("Libraries"))
		.setIcon(THEME.libraries, 1, COLORS._main_icon).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	static step = function() { argument_renderer.showValue = inspector_label_values[1]; }
	
	////- Shader
	
	curr_fs      = "";
	curr_fs_full = "";
	
	static refreshShader = function() {
		if(OS != os_windows) return;
		
		var  fs  = inputs[1].getValue();
		var _lib = inputs[3].getValue();
		var _glo = inputs[4].getValue();
		
		var _dir = TEMPDIR;
		directory_verify(_dir);
		
		var fs_param  = "cbuffer Data : register(b10) {\n";
		var fs_sample = "";
		var sampler_slot = 1;
		
		for( var i = input_fix_len, n = array_length(inputs); i < n; i += data_length ) {
			var _arg_name = getInputData(i + 0);
			if(_arg_name == "") continue;
			
			var _arg_type = getInputData(i + 1);
			
			switch(_arg_type) {
				case 0 : fs_param += $"    float    {_arg_name};\n"; break;							// u_float
				case 1 : fs_param += $"    int      {_arg_name};\n"; break;							// u_int
				case 2 : fs_param += $"    float2   {_arg_name};\n"; break;							// u_vec2
				case 3 : fs_param += $"    float3   {_arg_name};\n"; break;							// u_vec3
				case 4 : fs_param += $"    float4   {_arg_name};\n"; break;							// u_vec4
				case 5 : fs_param += $"    float3x3 {_arg_name};\n"; break;							// u_mat3
				case 6 : fs_param += $"    float4x4 {_arg_name};\n"; break;							// u_mat4
				case 7 :																			// u_sampler2D
					fs_sample += $"Texture2D {_arg_name}Object : register(t{sampler_slot});\n";
					fs_sample += $"SamplerState {_arg_name} : register(s{sampler_slot});\n";
					sampler_slot++;
					break;
					
				case 8 : fs_param += $"    float4   {_arg_name};\n";   break;							// u_vec4 color
			}
		}
		
		fs_param += "};\n";
		fs_param += fs_sample;
		
	        _lib  = string_replace(_lib, "\n", "");
		var _libs = string_splice(_lib, ";");
		
		if(project.data[$ "hlsl"] == undefined)
			project.data[$ "hlsl"] = {};
		
		libraries     = [];
		libraryParams = [];
		var fs_lib    = "\n";
		
		for( var i = 0, n = array_length(_libs); i < n; i++ ) {
			var _l  = _libs[i];
			var _ll = _l;
			    _ll = string_replace(_ll, "using", "");
			    _ll = string_replace(_ll, ";",     "");
			    _ll = string_replace(_ll, "\"",    "");
			    _ll = string_trim(_ll);
			
			if(_ll == "") continue;
			
			if(!has(project.data.hlsl, _ll)) {
				if(!has(HLSL_LIBRARIES, _ll)) { log_warning("HLSL", $"library '{_ll}' not found.", noone, self); continue; }
				project.data.hlsl[$ _ll] = file_read_all(HLSL_LIBRARIES[$ _ll])
			}
			
			array_push(libraries, _ll);
			array_append(libraryParams, hlsl_document_parser(project.data.hlsl[$ _ll]));
			
			fs_lib += $"{project.data.hlsl[$ _ll]}\n";
		}
		fs_lib += "\n";
		
		var _fs_preString = fs_param + fs_preMain;
		var _fs = fs_lib + _fs_preString + _glo + "\n" + fs_postMain + fs + fs_postString;
		file_text_write_all(_dir + "fout.shader", _fs);
		
		preMainLabel.text = _fs_preString;
		var t = get_timer();
		
		file_text_write_all(_dir + "vout.shader", vs_string);
		shader.vs = d3d11_shader_compile_vs(_dir + "vout.shader", "main", "vs_4_0");
		if (!d3d11_shader_exists(shader.vs)) 
			log_warning("HLSL", d3d11_get_error_string(), noone, self);
			
		shader.fs = d3d11_shader_compile_ps(_dir + "fout.shader", "main", "ps_4_0");
		if (!d3d11_shader_exists(shader.fs))
			log_warning("HLSL", d3d11_get_error_string(), noone, self);
			
		print($"Compile HLSL completed in {(get_timer()-t)/1000}ms")
	}
	
	static processData = function(_output, _data, _array_index = 0, _frame = CURRENT_FRAME) {
		if(OS != os_windows) return;
		
		#region lib
			var _global_edit = inputs[ 4].getEditWidget();
			var _fsmain_edit = inputs[ 1].getEditWidget();
			var _globalParams = array_clone(_global_edit.localParams);
			array_append(_globalParams, libraryParams);
			
			_global_edit.globalParams = libraryParams;
			_fsmain_edit.globalParams = _globalParams;
		#endregion
		
		var _surf = _data[ 2];
		var  fs   = _data[ 1];
		if(fs != curr_fs) {
			curr_fs = fs;
			refreshShader();
		}
		
		if(!is_surface(_surf)) return noone;
		if(shader.vs < 0 || !d3d11_shader_exists(shader.vs)) return noone;
		if(shader.fs < 0 || !d3d11_shader_exists(shader.fs)) return noone;
		
		var sw = surface_get_width_safe(_surf);
		var sh = surface_get_height_safe(_surf);
		_output = surface_verify(_output, sw, sh);
		
		surface_set_target(_output);
			DRAW_CLEAR
			BLEND_OVERRIDE
			
			// ############################ SET SHADER ############################
			d3d11_shader_override_vs(shader.vs);
			d3d11_shader_override_ps(shader.fs);
			
			#region uniforms 
				var uTypes = array_create(8, 0);
				var sampler_slot = 1;
		
				d3d11_cbuffer_begin();
				var _buffer = buffer_create(1, buffer_grow, 1);
				var _cbSize = 0;
		
				for( var i = input_fix_len, n = array_length(_data); i < n; i += data_length ) {
					var _arg_name = _data[i + 0];
					var _arg_type = _data[i + 1];
					var _arg_valu = _data[i + 2];
			
					if(_arg_name == "") continue;
					
					switch(_arg_type) {
						case 0 : _cbSize += cbuffer_write_f(_buffer, _arg_valu); break; // u_float
						case 1 : _cbSize += cbuffer_write_i(_buffer, _arg_valu); break; // u_int
							
						case 2 :														// u_vec2
						case 3 :														// u_vec3
						case 4 :														// u_vec4
						case 5 :														// u_mat3
						case 6 :														// u_mat4
							_cbSize += cbuffer_write_fs(_buffer, _arg_valu); break;
							
						case 7 :														// u_sampler2D
							if(is_surface(_arg_valu)) 
								d3d11_texture_set_stage_ps(sampler_slot, surface_get_texture(_arg_valu));
							sampler_slot++;
							break;
							
						case 8 : _cbSize += cbuffer_write_c(_buffer, _arg_valu); break; // u_vec4 color
					}
				}
				
				d3d11_cbuffer_add_float(4 - _cbSize % 4);
				var cbuff = d3d11_cbuffer_end();
				d3d11_cbuffer_update(cbuff, _buffer);
				buffer_delete(_buffer);
				
				d3d11_shader_set_cbuffer_ps(10, cbuff);
			#endregion

			matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, surface_get_width_safe(_surf), surface_get_height_safe(_surf), 1));
			vertex_submit(global.HLSL_VB_PLANE, pr_trianglestrip, surface_get_texture(_surf));
			matrix_set(matrix_world, matrix_build_identity());
			
			d3d11_shader_override_vs(-1);
			d3d11_shader_override_ps(-1);
			
			BLEND_NORMAL
		surface_reset_target();
		
		return _output;
	}
	
}
