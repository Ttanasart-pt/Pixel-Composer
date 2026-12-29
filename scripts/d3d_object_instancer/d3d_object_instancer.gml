#region shader
	globalvar INSTANCE_SHADER_VS;   INSTANCE_SHADER_VS   = undefined;
	globalvar INSTANCE_SHADER_PS;   INSTANCE_SHADER_PS   = undefined;
	globalvar INSTANCE_GEOMETRY_PS; INSTANCE_GEOMETRY_PS = undefined;
	globalvar INSTANCE_BATCH_SIZE;  INSTANCE_BATCH_SIZE  = os_type == os_windows? 1024 : 500; 
	// INSTANCE_BATCH_SIZE = 500;
	
	function __initInstanceRenderer() {
		if(INSTANCE_SHADER_VS != undefined && INSTANCE_SHADER_PS != undefined) return;
		if(!GMD3D11_IS_SUPPORTED) return;
		
		var _vp = $"{WORKING_DIRECTORY}Shaders/3dInstance/3dInstanceVS.hlsl";
		var _fp = $"{WORKING_DIRECTORY}Shaders/3dInstance/3dInstancePS.hlsl";
		var _gp = $"{WORKING_DIRECTORY}Shaders/3dInstance/3dInstanceGeometryPS.hlsl";
		
		INSTANCE_SHADER_VS   = d3d11_shader_compile_vs(_vp, "main", "vs_4_0");
		if (!d3d11_shader_exists(INSTANCE_SHADER_PS))   log_warning("3D Instancer", d3d11_get_error_string());
		
		INSTANCE_SHADER_PS   = d3d11_shader_compile_ps(_fp, "main", "ps_4_0");
		if (!d3d11_shader_exists(INSTANCE_SHADER_VS))   log_warning("3D Instancer", d3d11_get_error_string());
		
		INSTANCE_GEOMETRY_PS = d3d11_shader_compile_ps(_gp, "main", "ps_4_0");
		if (!d3d11_shader_exists(INSTANCE_GEOMETRY_PS)) log_warning("3D Instancer", d3d11_get_error_string());
	}
	
#endregion

function __3dObjectInstancer() : __3dObject() constructor {
	instance_data   = [];
	instance_amount = 128;
	batch_count     = 0;
	batch_amount    = [];
	
	VB = undefined;
	VF = global.VF_POS_NORM_TEX_COL;
	render_type = pr_trianglelist;
	
	objectTransform = new __transform();
	transform = new __transform();
	size      = new __vec3(1);
	
	__initInstanceRenderer();
	
	vs = INSTANCE_SHADER_VS;
	ps = INSTANCE_SHADER_PS;
	gs = INSTANCE_GEOMETRY_PS;
	
	glsl_shader_default  = sh_d3d_default_instanced;
	glsl_shader_geometry = sh_d3d_geometry_instanced;
	
	static setBuffer = function(_buffer, _index, _amount) {
		batch_amount[_index] = _amount;
		if(_amount <= 0) return;
		
		if(OS == os_windows) {
			d3d11_cbuffer_begin();
			d3d11_cbuffer_add_float(16 * _amount);
			instance_data[_index] = d3d11_cbuffer_end();
			d3d11_cbuffer_update(instance_data[_index], _buffer);
			
		} else {
			_buffer = buffer_clone(_buffer);
			buffer_resize(_buffer, INSTANCE_BATCH_SIZE * 4 * 4 * 4);
			instance_data[_index] = _buffer;
		}
		
	}
	
	static generateNormal = function(_s = normal_draw_size) {}
	
	////- Submit
	
	static submitShadow = function(_sc = {}, object = noone) /*=>*/ {}
	static submitSel	= function(_sc = noone, _sh = noone) /*=>*/ { submit(_sc, _sh); }
	static submitShader = function(_sc = noone, _sh = noone) /*=>*/ { submit(_sc, _sh); }
	static submit		= function(_sc = noone, _sh = noone) /*=>*/ { 
		if(VB == undefined) return;
		
		if(OS == os_windows) submitVertex_HLSL(_sc, _sh); 
		else submitVertex_OpenGL(_sc, _sh); 
	}
	
	static submitCbuffer = function(b = 0) {
		if(OS == os_windows) {
			d3d11_shader_set_cbuffer_vs(10, instance_data[b]);
			
		} else {
			var _uniId = shader_get_uniform(shader_current(), "InstanceTransforms");
			shader_set_uniform_f_buffer(_uniId, instance_data[b], 0, INSTANCE_BATCH_SIZE * 4 * 4);
		}
	}
	
	pcBuffer = undefined;
	vcBuffer = undefined;
	
	static submitVertex_HLSL = function(_sc = noone, _sh = noone) {
		if(!is(_sc, __3dScene)) return;
			
		d3d11_shader_override_vs(vs);
		var acBuffer = [];
		
		if(_sh == sh_d3d_geometry) {
			d3d11_shader_override_ps(gs);
			
		} else {
			d3d11_shader_override_ps(ps);
			
			var pcBuffer_new = pcBuffer == undefined;
			if(pcBuffer_new) d3d11_cbuffer_begin();
			
			var _buffer = buffer_create(1, buffer_grow, 1); buffer_to_start(_buffer);
			var _cbSize = 0;
			_sc.fixArray();
			
			_cbSize += cbuffer_write_fs( _buffer, _sc.camera.position.toArray(), pcBuffer_new );
			_cbSize += cbuffer_write_i(  _buffer, _sc.gammaCorrection,           pcBuffer_new );
			
			_cbSize += cbuffer_write_c(  _buffer, _sc.lightAmbient,              pcBuffer_new );
			
			_cbSize += cbuffer_write_i(  _buffer, _sc.lightDir_count,            pcBuffer_new );
			_cbSize += cbuffer_write_i(  _buffer, _sc.lightPnt_count,            pcBuffer_new );
			_cbSize += cbuffer_write_i(  _buffer, 0,                             pcBuffer_new );
			_cbSize += cbuffer_write_i(  _buffer, 0,                             pcBuffer_new );
			
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightDir_direction,       pcBuffer_new );
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightDir_color,           pcBuffer_new );
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightDir_intensity,       pcBuffer_new );
			
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightPnt_position,        pcBuffer_new );
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightPnt_color,           pcBuffer_new );
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightPnt_intensity,       pcBuffer_new );
			_cbSize += cbuffer_write_fs( _buffer, _sc._lightPnt_radius,          pcBuffer_new );
				
			if(pcBuffer_new) {
				if(_cbSize % 4) d3d11_cbuffer_add_float(4 - _cbSize % 4);
				pcBuffer = d3d11_cbuffer_end();
			}
			
			buffer_resize(_buffer, d3d11_cbuffer_get_size(pcBuffer));
			d3d11_cbuffer_update(pcBuffer, _buffer);
			buffer_delete(_buffer);
			
			d3d11_shader_set_cbuffer_ps(10, pcBuffer);
		}
		
		//////////////////////////////////////////////////////////////////////////////////////////////
		
		var vcBuffer_new = vcBuffer == undefined;
		if(vcBuffer_new) d3d11_cbuffer_begin();
		
		var _buffer = buffer_create(1, buffer_grow, 1); buffer_to_start(_buffer);
		var _cbSize = 0;
		
		_cbSize += cbuffer_write_fs( _buffer, objectTransform.matTran,       vcBuffer_new );
		_cbSize += cbuffer_write_fs( _buffer, _sc.camera.position.toArray(), vcBuffer_new );
		_cbSize += cbuffer_write_f(  _buffer, _sc.camera.view_near,          vcBuffer_new );
		_cbSize += cbuffer_write_f(  _buffer, _sc.camera.view_far,           vcBuffer_new );
		
		if(vcBuffer_new) {
			if(_cbSize % 4) d3d11_cbuffer_add_float(4 - _cbSize % 4);
			vcBuffer = d3d11_cbuffer_end();
		}
		
		buffer_resize(_buffer, d3d11_cbuffer_get_size(vcBuffer));
		d3d11_cbuffer_update(vcBuffer, _buffer);
		buffer_delete(_buffer);
		
		d3d11_shader_set_cbuffer_vs(11, vcBuffer);
		
		preSubmitVertex(_sc);
		transform.submitMatrix();
		matrix_set(matrix_world, matrix_stack_top());
		
		//////////////////////////////////////////////////////////////////////////////////////////////
		
		gpu_set_zwriteenable(!transparent);
		draw_set_color_alpha(c_white, 1);
		
		for( var b = 0; b < batch_count; b++ ) {
			if(batch_amount[b] <= 0) continue;
			submitCbuffer(b);
			
			for( var i = 0, n = array_length(VB); i < n; i++ ) {
				var _m = materials[i];
				if(!is(_m, __d3d_material_pack)) continue;
				
				var _mat = _m.material;
				
				d3d11_cbuffer_begin();
				var _buffer = buffer_create(1, buffer_grow, 1); buffer_to_start(_buffer);
				var _cbSize = 0;
				
				if(_sh == sh_d3d_geometry) {
					_cbSize += cbuffer_write_fs( _buffer, _mat.texScale   );
					_cbSize += cbuffer_write_fs( _buffer, _mat.texShift   );
					_cbSize += cbuffer_write_i(  _buffer, texture_flip    );
					
				} else {
					_cbSize += cbuffer_write_f(  _buffer, _mat.diffuse    );
					_cbSize += cbuffer_write_f(  _buffer, _mat.specular   );
					_cbSize += cbuffer_write_f(  _buffer, _mat.shine      );
					_cbSize += cbuffer_write_i(  _buffer, _mat.metalic    );
					_cbSize += cbuffer_write_f(  _buffer, _mat.reflective );
					_cbSize += cbuffer_write_fs( _buffer, _mat.texScale   );
					_cbSize += cbuffer_write_fs( _buffer, _mat.texShift   );
					_cbSize += cbuffer_write_i(  _buffer, texture_flip    );
				}
				
				if(_cbSize % 4) d3d11_cbuffer_add_float(4 - _cbSize % 4);
				var cbuff = d3d11_cbuffer_end();
				array_push(acBuffer, cbuff);
				
				buffer_resize(_buffer, d3d11_cbuffer_get_size(cbuff));
				d3d11_cbuffer_update(cbuff, _buffer);
				buffer_delete(_buffer);
				
				d3d11_shader_set_cbuffer_ps(11, cbuff);
				gpu_set_tex_filter(_mat.texFilter);
				
				switch(blend_mode) {
					case BLEND.normal:  BLEND_NORMAL; break;
					case BLEND.alpha:   BLEND_ALPHA;  break;
					case BLEND.add:     BLEND_ADD;    break;
					case BLEND.maximum: BLEND_MAX;    break;
				}
				
				vertex_submit_instanced(VB[i], render_type, _m.texture, batch_amount[b]);
				
				BLEND_NORMAL
			}
		}
		
		gpu_set_tex_filter(false);
		gpu_set_zwriteenable(true);
		
		d3d11_shader_override_vs(-1);
		d3d11_shader_override_ps(-1);
		
		transform.clearMatrix();
		matrix_set(matrix_world, matrix_build_identity());
		
		for( var i = 0, n = array_length(acBuffer); i < n; i++ ) 
			d3d11_cbuffer_destroy(acBuffer[i]);
		
		postSubmitVertex(_sc);
	}

	static submitVertex_OpenGL = function(_sc = noone, _sh = noone) {
		
		_sc.reApply(glsl_shader_default);
		var sh = _sh == sh_d3d_geometry? glsl_shader_geometry : glsl_shader_default;
		shader_set(sh);
		preSubmitVertex(_sc);
		
		shader_set_uniform_matrix_array(shader_get_uniform(sh, "objectTransform"), objectTransform.matTran);
		shader_set_3("cameraPosition", _sc.camera.position.toArray());
		
		transform.submitMatrix();
		matrix_set(matrix_world, matrix_stack_top());
		draw_set_color_alpha(c_white, 1);
		
		gpu_set_tex_repeat(true);
		var vbcount = array_length(VB);
		
		var uInstanceID      = shader_get_uniform(sh, "InstanceID"       );
		var umat_flip        = shader_get_uniform(sh, "mat_flip"         );
		
		var uuse_normal      = shader_get_uniform(sh, "use_normal"       );
		var unormal_strength = shader_get_uniform(sh, "normal_strength"  );
		
		var umat_diffuse     = shader_get_uniform(sh, "mat_diffuse"      );
		var umat_specular    = shader_get_uniform(sh, "mat_specular"     );
		var umat_shine       = shader_get_uniform(sh, "mat_shine"        );
		var umat_metalic     = shader_get_uniform(sh, "mat_metalic"      );
		var umat_reflective  = shader_get_uniform(sh, "mat_reflective"   );
		
		var umat_texDim      = shader_get_uniform(sh, "mat_texDimension" );
		var umat_texScale    = shader_get_uniform(sh, "mat_texScale"     );
		var umat_texShift    = shader_get_uniform(sh, "mat_texShift"     );
		var umat_texIntp     = shader_get_uniform(sh, "mat_texInterpolate");
		
		var tnormal_map      = shader_get_sampler_index(sh, "normal_map" );
		
		var mat_pbr_metalic           = shader_get_uniform(sh, "mat_pbr_metalic"              );
		var mat_pbr_roughness         = shader_get_uniform(sh, "mat_pbr_roughness"            );
		
		var mat_pbr_metalic_use_map   = shader_get_uniform(sh, "mat_pbr_metalic_use_map"      );
		var mat_pbr_roughness_use_map = shader_get_uniform(sh, "mat_pbr_roughness_use_map"    );
		
		var mat_pbr_properties_map    = shader_get_sampler_index(sh, "mat_pbr_properties_map" );
		
		shader_set_c("obj_color", color );
		
		for( var b = 0; b < batch_count; b++ ) {
			submitCbuffer(b);
			var _bamo = batch_amount[b];
			var _bind = 0;
			
			repeat(_bamo) {
				shader_set_uniform_i(uInstanceID, _bind++);
				shader_set_uniform_i(umat_flip,   texture_flip);
				
				var i = 0;
				repeat(vbcount) {
					var _m = materials[i];
					if(!is(_m, __d3d_material_pack)) { i++; continue; }
					
					var _tex = _m.texture;
					var _mat = _m.material;
					
					shader_set_uniform_i( uuse_normal,       _m.use_normal     );
					
					texture_set_stage(    tnormal_map,       _m.normal_map     );
					shader_set_uniform_f( unormal_strength,  _mat.normalStr    );
					
					shader_set_uniform_f( umat_diffuse,      _mat.diffuse      );
					shader_set_uniform_f( umat_specular,     _mat.specular     );
					shader_set_uniform_f( umat_shine,        _mat.shine        );
					shader_set_uniform_i( umat_metalic,      _mat.metalic      );
					shader_set_uniform_f( umat_reflective,   _mat.reflective   );
					
					shader_set_uniform_f_array( umat_texDim,   _m.textureDim   ); 
					shader_set_uniform_f_array( umat_texScale, _mat.texScale   ); 
					shader_set_uniform_f_array( umat_texShift, _mat.texShift   ); 
					shader_set_uniform_i(       umat_texIntp,  _mat.texFilter  ); 
					
					shader_set_uniform_f_array( mat_pbr_metalic,     _mat.pbr_metalic        );
					shader_set_uniform_f_array( mat_pbr_roughness,   _mat.pbr_roughness      );
					
					shader_set_uniform_i( mat_pbr_metalic_use_map,   _mat.pbr_metalic_map    );
					shader_set_uniform_i( mat_pbr_roughness_use_map, _mat.pbr_roughness_map  );
					texture_set_stage(    mat_pbr_properties_map,    _m.pbr_map              );
				
					gpu_set_tex_filter(_mat.texFilter); 
					vertex_submit(VB[i], render_type, _tex);
					
					i++;
				}
				
			}
		}
		
		gpu_set_tex_filter(false);
		gpu_set_tex_repeat(false);
		
		shader_reset();
		
		transform.clearMatrix();
		matrix_set(matrix_world, matrix_build_identity());
		postSubmitVertex(_sc);
		
	}
	
	////- Action
	
	static clone = function(_vertex = true) {}
	
	static destroy = function() {}
	
	static onDestroy = function() {} 
	
	static toString = function() { return $"[D3D Instanced Object]\n\t({instance_amount} instances\n\tPosition: {transform.position}\n\tRotation: {transform.rotation}\n\tScale: {transform.scale})" }
}