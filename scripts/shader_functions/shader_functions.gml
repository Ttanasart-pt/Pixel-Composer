#region shader object
	function ShaderUniform(_index) constructor {
		index = _index;
		
		static setF = function(a) /*=>*/ { shader_set_uniform_f(index, a); }
		static setI = function(a) /*=>*/ { shader_set_uniform_f(index, a); }
		
		static setA = function(a)       /*=>*/ { shader_set_uniform_f_array(index, a); }
		static set2 = function(a,b)     /*=>*/ { shader_set_uniform_f(index, a,b);     }
		static set3 = function(a,b,c)   /*=>*/ { shader_set_uniform_f(index, a,b,c);   }
		static set4 = function(a,b,c,d) /*=>*/ { shader_set_uniform_f(index, a,b,c,d); }
	}
	
	function ShaderSampler(_index) constructor {
		index = _index;
		
		static setT = function(surface, _linear = false, _repeat = false) /*=>*/ {
			if(is(surface, dynaSurf)) surface = surface.surfaces[0];
			if(!surface_exists(surface)) return;
			
			texture_set_stage(index, surface_get_texture(surface));
			gpu_set_tex_filter_ext(index, _linear);
			gpu_set_tex_repeat_ext(index, _repeat);
			
		}
	}
	
	function Shader(_shader) constructor {
		shader = _shader;
		
		static getUniforms = function(_uniforms) {
			for( var i = 0, n = array_length(_uniforms); i < n; i++ ) {
				var _u = _uniforms[i];
				self[$ _u] = new ShaderUniform(shader_get_uniform(shader, _u));
			}
		}
		
		static getSamplers = function(_samplers) {
			for( var i = 0, n = array_length(_samplers); i < n; i++ ) {
				var _s = _samplers[i];
				self[$ _s] = new ShaderSampler(shader_get_sampler_index(shader, _s));
			}
		}
		
	}
#endregion

#region shader functions
	globalvar SHADER_UNIFORM_CACHE; SHADER_UNIFORM_CACHE = {};

	function shader_set_i(uniform, value) {
		
		var shader = shader_current();
		if(shader == -1) return;
		
		if(is_array(value)) {
			if(array_length(value) == 0) return;
			shader_set_uniform_i_array(shader_get_uniform(shader, uniform), value);
			return;
		}
		
		switch(argument_count) {
			case 2 : shader_set_uniform_i(shader_get_uniform(shader, uniform), value);								break;
			case 3 : shader_set_uniform_i(shader_get_uniform(shader, uniform), value, argument[2]);					break;
			case 4 : shader_set_uniform_i(shader_get_uniform(shader, uniform), value, argument[2], argument[3]);	break;
			default:
				var array = array_create(argument_count - 1);
				for( var i = 1; i < argument_count; i++ )
					array[i - 1] = argument[i];
					
				shader_set_uniform_i_array(shader_get_uniform(shader, uniform), array);
		}
	}
	
	function shader_u(u) { return shader_get_uniform(shader_current(),u); }
	
	function shader_set_a(u,v) { shader_set_uniform_f_array(shader_u(u), v); } 
	
	function shader_set_2(u,v) { shader_set_uniform_f_array(shader_u(u), array_verify(v,2)); } 
	function shader_set_3(u,v) { shader_set_uniform_f_array(shader_u(u), array_verify(v,3)); } 
	function shader_set_4(u,v) { shader_set_uniform_f_array(shader_u(u), array_verify(v,4)); } 
	
	function shader_set_f_array(uniform, value, max_length = 128) {
		var shader = shader_current();
		if(shader == -1) return;
		
		shader_set_uniform_f_array_safe(shader_get_uniform(shader, uniform), value, max_length);
	}
	
	function shader_set_f(uniform, value) {
		var shader = shader_current();
		if(shader == -1) return;
		
		if(is_array(value)) {
			if(array_length(value) == 0) return;
			shader_set_uniform_f_array(shader_get_uniform(shader, uniform), value);
			return;
		}
		
		switch(argument_count) {
			case 2 : shader_set_uniform_f(shader_get_uniform(shader, uniform), value);											break;
			case 3 : shader_set_uniform_f(shader_get_uniform(shader, uniform), value, argument[2]);								break;
			case 4 : shader_set_uniform_f(shader_get_uniform(shader, uniform), value, argument[2], argument[3]);				break;
			case 5 : shader_set_uniform_f(shader_get_uniform(shader, uniform), value, argument[2], argument[3], argument[4]);	break;
			default:
				var array = array_create(argument_count - 1);
				for( var i = 1; i < argument_count; i++ )
					array[i - 1] = argument[i];
				shader_set_uniform_f_array(shader_get_uniform(shader, uniform), array)
		}
		
		     if(argument_count == 2) shader_set_uniform_f(shader_get_uniform(shader, uniform), value);
		else if(argument_count == 3) shader_set_uniform_f(shader_get_uniform(shader, uniform), value, argument[2]);
		else if(argument_count == 4) shader_set_uniform_f(shader_get_uniform(shader, uniform), value, argument[2], argument[3]);
		else {
			var array = array_create(argument_count - 1);
			for( var i = 1; i < argument_count; i++ )
				array[i - 1] = argument[i];
			shader_set_uniform_f_array(shader_get_uniform(shader, uniform), array);
		}
	}
	
	#macro shader_set_m shader_set_f_map
	function shader_set_f_map(uniform, value, surface = noone, junc = noone, _curve = undefined) {
		shader_set_f(uniform, is_array(value)? value : [ value, value ]); 
		
		if(surface == noone) {
			shader_set_i(      uniform + "UseSurf", false);
		} else {
			shader_set_i(      uniform + "UseSurf", junc.attributes.mapped && is_surface(surface));
			shader_set_surface(uniform + "Surf",    surface);
		}
		
		if(_curve != undefined) shader_set_curve(uniform, _curve, junc);
	}
	
	function shader_set_uniform_f_array_safe(uniform, array, max_length = 4096) {
		if(!is_array(array)) return;
		
		var _len = array_length(array);
		if(_len == 0) return;
		if(_len > max_length) array_resize(array, max_length)
		
		shader_set_uniform_f_array(uniform, array);
	}
	
	#macro shader_set_s shader_set_surface
	function shader_set_surface(sampler, surface, linear = false, _repeat = false) {
		
		var shader = shader_current();
		if(shader == -1) return noone;
		
		var t = shader_get_sampler_index(shader, sampler);
		if(is(surface, dynaSurf)) surface = surface.surfaces[0];
		if(!is_just_surface(surface)) return t;
		
		texture_set_stage(t, surface_get_texture(surface));
		gpu_set_tex_filter_ext(t, linear);
		gpu_set_tex_repeat_ext(t, _repeat);
		
		return t;
	}
	
	function shader_set_mask(_mask, _input = noone) {
		shader_set_i( "useMask",     is_surface(_mask));
    	shader_set_s( "maskSurface", _mask );
    	
    	if(_input != noone)
			shader_set_i( "maskAlpha", _input.attributes.mask_alpha_only);
	}
	
	function shader_set_surface_dimension(uniform, surface) {
		
		var shader = shader_current();
		if(!is_surface(surface)) return;
		if(shader == -1) return;
		
		var texture = surface_get_texture(surface);
		var tw = texture_get_texel_width(texture);
		var th = texture_get_texel_height(texture);
		
		tw = 2048;
		th = 2048;
		
		shader_set_uniform_f(shader_get_uniform(shader, uniform), tw, th);
	}
	
	function shader_set_uv(_surface, _mix = 1) {
		shader_set_i("useUvMap", is_surface(_surface));
		shader_set_s("uvMap",    _surface);
		shader_set_f("uvMapMix", _mix);
	}
	
	function shader_set_dim(uniform = "dimension", surf = noone) {
		
		if(!is_surface(surf)) return;
		shader_set_f(uniform, surface_get_width_safe(surf), surface_get_height_safe(surf));
	}
	
	function shader_set_c(uniform, col, alpha = 1) { shader_set_f(uniform, colToVec4(col, alpha)); }
	function shader_set_color(uniform, col, alpha = 1) { shader_set_f(uniform, colToVec4(col, alpha)); }
	
	#macro shader_set_cr shader_set_curve
	function shader_set_curve(uniform, curve, curveJunc = undefined) { 
		var _isCurv = is_array(curve);
		if(curveJunc) _isCurv = _isCurv && curveJunc.attributes.curved;
		
		shader_set_i($"curve_offset",        CURVE_PADD);
		shader_set_i($"{uniform}_curve_use", _isCurv);
		
		if(!_isCurv) return;
		shader_set_f($"{uniform}_curve",     curve);
		shader_set_i($"{uniform}_amount",    array_length(curve));
	}
	
	function shader_set_palette(pal, pal_uni = "palette", amo_uni = "paletteAmount", max_length = 1024) {
		
		if(MAC) max_length = min(max_length, 256);
		var _amo = min(max_length, array_length(pal));
		if(_amo == 0) return;
		
		var _pal = [];
		for( var i = 0, n = _amo; i < n; i++ )
			array_append(_pal, colToVec4(pal[i]));
		
		shader_set_i(amo_uni, _amo);
		shader_set_f(pal_uni, _pal);
	}
	
	function shader_set_clean(_surf, _rot = 0, _sca = 1) {
		shader_set_f("dimension", surface_get_dimension(_surf));
		shader_set_f("scale",     _sca);
		shader_set_f("rotation",  degtorad(_rot));
		
		shader_set_f("similarThreshold", 0);
	}
#endregion

#region prebuild
	enum BLEND { normal, add, over, alpha, alphamulp, subtract, maximum, minimum }
	
	#macro gpu_set_tex_filter gpu_set_tex_filter_override
	#macro __gpu_set_tex_filter gpu_set_tex_filter
	function gpu_set_tex_filter_override(_filter) {
		switch(OS) {
			case os_linux : 
			case os_macosx :
				return;
				
			case os_windows : 
				__gpu_set_tex_filter(_filter);
				return;
		}
	}

	function shader_preset_interpolation(shader = sh_sample) {
		shader_set_uniform_i(shader_get_uniform(shader, "interpolation"),	getAttribute("interpolate"));
		shader_set_uniform_i(shader_get_uniform(shader, "sampleMode"),		getAttribute("oversample"));
	}

	function shader_postset_interpolation() {
		gpu_set_tex_filter(false);
	}
	
	function shader_set_interpolation_surface(surface) {
		shader_set_f("sampleDimension", surface_get_width_safe(surface), surface_get_height_safe(surface));
	}
	
	function shader_set_interpolation(surface = noone, _dim = noone) {
		if(is(surface, Atlas)) surface = surface.getSurface();
		var intp = getAttribute("interpolate");
		
		gpu_set_tex_filter(intp != 1 && intp != 6);
		shader_set_i( "interpolation",	intp);
		shader_set_f( "sampleDimension", _dim == noone? surface_get_dimension(surface) : _dim);
		shader_set_i( "sampleMode",		getAttribute("oversample"));
	}
	
	function surface_set_shader(surface, shader = sh_sample, clear = true, blend = BLEND.alpha) {
		if(is_array(surface)) {
			for( var i = 0, n = array_length(surface); i < n; i++ )
				surface_set_target_ext(i, surface[i]);
			
		} else {
			if(!is_surface(surface)) { __surface_set = false; return; }
			surface_set_target(surface);
		}
		
		__surface_set = true;
		if(clear) DRAW_CLEAR;
		
		switch(blend) {
			case BLEND.add :      BLEND_ADD        break;
			case BLEND.over:      BLEND_OVERRIDE   break;
			case BLEND.alpha:     BLEND_ALPHA      break;
			case BLEND.alphamulp: BLEND_ALPHA_MULP break;
			case BLEND.subtract:  BLEND_SUBTRACT   break;
			case BLEND.maximum:   BLEND_MAX        break;
		}
		
		if(shader == noone)
			__shader_set = false;
		else {
			__shader_set = true;
			shader_set(shader);
		}
	}
	
	function surface_reset_shader() {
		if(!__surface_set) return;
		
		shader_set_i("interpolation",	0);
		
		BLEND_NORMAL
		surface_reset_target();
		gpu_set_tex_filter(false);
		
		if(__shader_set)
			shader_reset();
	}
#endregion

#region gpu
	#macro gpu_set_scissor gpu_set_scissor_ext
	#macro __gpu_set_scissor gpu_set_scissor
	function gpu_set_scissor_ext(_x, _y=undefined, _w=undefined, _h=undefined) {
		if(is_struct(_x)) {
			if(_x.w <= 0 || _x.h <= 0) return;
			__gpu_set_scissor(_x.x, _x.y, _x.w, _x.h);	
			
		} else {
			if(_w <= 0 || _h <= 0) return;
			__gpu_set_scissor(_x, _y, _w, _h);	
		}
		
	}
#endregion