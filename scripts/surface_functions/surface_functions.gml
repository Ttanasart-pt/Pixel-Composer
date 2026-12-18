#region ==================================== STACK ====================================
	#macro SURFACE_PREDRAW  var __preSurf = surface_get_target(); if(__preSurf) surface_reset_target();
	#macro SURFACE_POSTDRAW if(__preSurf) surface_set_target(__preSurf);
	
	#macro surface_set_target surface_set_target_winwin
	#macro __surface_set_target surface_set_target
	function surface_set_target_winwin(_surf) {
		if(ds_stack_size(SURFACE_STACK)) 
			__surface_reset_target();
		
		__surface_set_target(_surf);
		ds_stack_push(SURFACE_STACK, _surf);
	}
	
	#macro surface_set_target_ext surface_set_target_ext_winwin
	#macro __surface_set_target_ext surface_set_target_ext
	function surface_set_target_ext_winwin(_ind, _surf) {
		if(_ind == 0 && ds_stack_size(SURFACE_STACK)) 
			__surface_reset_target();
		
		__surface_set_target_ext(_ind, _surf);
		if(_ind == 0) ds_stack_push(SURFACE_STACK, _surf);
	}
	
	#macro surface_reset_target surface_reset_target_winwin
	#macro __surface_reset_target surface_reset_target
	function surface_reset_target_winwin() {
		__surface_reset_target();
		ds_stack_pop(SURFACE_STACK);
		
		if(WINWIN_CURRENT != undefined) 
			winwin_draw_sync();
			
		if(ds_stack_size(SURFACE_STACK)) 
			__surface_set_target(ds_stack_top(SURFACE_STACK));
	}
#endregion

#region ==================================== DRAW ====================================
	
	function draw_surface_safe(surface, _x = 0, _y = 0) {
		INLINE
	
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.draw(_x, _y);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
	
		__channel_pre(surface);
			draw_surface(surface, _x, _y);
		__channel_pos(surface);
	}

	function draw_surface_stretched_safe(surface, _x, _y, _w, _h, _col = c_white, _alpha = 1) {
		INLINE
	
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.drawStretch(_x, _y, _w, _h);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
	
		__channel_pre(surface);
			draw_surface_stretched_ext(surface, _x, _y, _w, _h, _col, _alpha);
		__channel_pos(surface);
	}

	function draw_surface_ext_fixed(surface, _x = 0, _y = 0, _xs = 1, _ys = 1, _rot = 0, _col = c_white, _alpha = 1) {
		INLINE
		
		if(is(surface, dynaSurf))      surface = surface.getSurface();
		if(is(surface, SurfaceAtlas))  surface = surface.getSurface();
		if(is_array(surface) || !surface_exists(surface)) return;
	
		__channel_pre(surface);
			draw_surface_ext(surface, _x, _y, _xs, _ys, _rot, _col, _alpha);
		__channel_pos(surface);
	}

	function draw_surface_ext_safe(surface, _x = 0, _y = 0, _xs = 1, _ys = 1, _rot = 0, _col = c_white, _alpha = 1) {
		INLINE
		
		if(is_struct(surface)) {
			if(is(surface, dynaSurf))      { surface.draw(_x, _y, _xs, _ys, _rot, _col, _alpha); return; } 
			if(is(surface, SurfaceAtlas))  { surface.draw(_x, _y); return; }
		}
	
		if(is_array(surface) || !surface_exists(surface)) return;
	
		__channel_pre(surface);
			draw_surface_ext(surface, _x, _y, _xs, _ys, _rot, _col, _alpha);
		__channel_pos(surface);
	}

	function draw_surface_tiled_safe(surface, _x = 0, _y = 0) {
		INLINE
	
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.drawTile(_x, _y);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
	
		__channel_pre(surface);
			draw_surface_tiled(surface, _x, _y);
		__channel_pos(surface);
	}

	function draw_surface_tiled_ext_safe(surface, _x = 0, _y = 0, _xs = 1, _ys = 1, _rot = 0, _col = c_white, _alpha = 1) {
		INLINE
	
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.drawTile(_x, _y, _xs, _ys, _col, _alpha);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
	
		var back = surface_get_target();
		var bdim = surface_get_dimension(back);
		var sdim = surface_get_dimension(surface);
	
		shader_set(sh_draw_tile);
			shader_set_2( "backDimension", bdim      );
			shader_set_2( "foreDimension", sdim      );
			
			shader_set_2( "axis",          [1,1]     );
			shader_set_2( "position",      [_x,_y]   );
			shader_set_2( "scale",         [_xs,_ys] );
			shader_set_f( "rotation",      _rot      );
		
			draw_surface_stretched_ext(surface, 0, 0, bdim[0], bdim[1], _col, _alpha);
		shader_reset();
	}

	function draw_surface_tiled_hori(surface, _x = 0, _y = 0, _xs = 1, _ys = 1, _rot = 0, _col = c_white, _alpha = 1) {
		INLINE
	
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.drawTile(_x, _y, _xs, _ys, _col, _alpha);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
	
		var back = surface_get_target();
		var bdim = surface_get_dimension(back);
		var sdim = surface_get_dimension(surface);
	
		shader_set(sh_draw_tile);
			shader_set_2( "backDimension", bdim      );
			shader_set_2( "foreDimension", sdim      );
			
			shader_set_2( "axis",          [1,0]     );
			shader_set_2( "position",      [_x,_y]   );
			shader_set_2( "scale",         [_xs,_ys] );
			shader_set_f( "rotation",      _rot      );
		
			draw_surface_stretched_ext(surface, 0, 0, bdim[0], bdim[1], _col, _alpha);
		shader_reset();
	}

	function draw_surface_tiled_vert(surface, _x = 0, _y = 0, _xs = 1, _ys = 1, _rot = 0, _col = c_white, _alpha = 1) {
		INLINE
	
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.drawTile(_x, _y, _xs, _ys, _col, _alpha);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
	
		var back = surface_get_target();
		var bdim = surface_get_dimension(back);
		var sdim = surface_get_dimension(surface);
	
		shader_set(sh_draw_tile);
			shader_set_2( "backDimension", bdim      );
			shader_set_2( "foreDimension", sdim      );
			
			shader_set_2( "axis",          [0,1]     );
			shader_set_2( "position",      [_x,_y]   );
			shader_set_2( "scale",         [_xs,_ys] );
			shader_set_f( "rotation",      _rot      );
		
			draw_surface_stretched_ext(surface, 0, 0, bdim[0], bdim[1], _col, _alpha);
		shader_reset();
	}

	function draw_surface_part_ext_safe(surface, _l, _t, _w, _h, _x, _y, _xs = 1, _ys = 1, _rot = 0, _col = c_white, _alpha = 1) {
		INLINE
		
		if(is_struct(surface)) {
			if(is(surface, dynaSurf)) {
				surface.drawPart(_l, _t, _w, _h, _x, _y, _xs, _ys, _rot, _col, _alpha);
				return;
			} else if(is(surface, SurfaceAtlas))
				surface = surface.getSurface();
		}
		if(is_array(surface) || !surface_exists(surface)) return;
		
		__channel_pre(surface);
			draw_surface_part_ext(surface, _l, _t, _w, _h, _x, _y, _xs, _ys, _col, _alpha);
		__channel_pos(surface);
	}

#endregion ==================================== DRAW ====================================

#region ==================================== CHECK ===================================
	
	function ref_surface(s) { return typeof(s) == "ref" && string_pos("surface", string(s)); }
	
	function is_surface(s) {
		INLINE
		
		return !is_array(s) && (
			is(s, dynaSurf) || 
			is(s, SurfaceAtlas) || 
			(is_numeric(s) && s > 0 && surface_exists(s))
		);
		
	}

	function is_just_surface(s) { INLINE return is_numeric(s) && s > 0 && surface_exists(s); }
	
	function surface_verify(surf, w, h, format = surface_rgba8unorm) {
		INLINE
		
		if(is(surf, Atlas)) return surf;
		if(!is_surface(surf)) return surface_create_valid(w, h, format);
		return surface_size_to(surf, w, h, format, true);
	}

	function surface_verify_depth(surf, w, h, format = surface_rgba8unorm) {
		var _val = is_just_surface(surf);
		if(_val) {
			_val &= surface_get_width(surf) == w && surface_get_height(surf) == h && surface_get_format(surf) == format;
			_val &= surface_has_depth(surf);
		}
		
		if(_val) return surf;
		
		surface_free_safe(surf);
		
		var _dep = surface_get_depth_disable();
		surface_depth_disable(false);
		var _nsurf = surface_create_valid(w, h, format);
		surface_depth_disable(_dep);
		
		return _nsurf;
	}
	
	function surface_valid(surf, w, h, format = surface_rgba8unorm) {
		INLINE
		
		if(!is_surface(surf)) return false;
		var _sw = surface_get_width(surf);
		var _sh = surface_get_height(surf);
		var _f  = surface_get_format(surf);
	
		return _sw == w && _sh == h && _f == format;
	}
	
	global.__surface_is_empty_buffer  = buffer_create(1, buffer_grow,  1);
	global.__surface_is_color_buffer  = buffer_create(4, buffer_fixed, 1);
	global.__surface_is_equal_surface = undefined;
	
	function surface_is_empty(surf) {
		if(!is_surface(surf)) return true;
		
		var _size = surface_get_byte_size(surf);
		buffer_resize(global.__surface_is_empty_buffer, _size);
		buffer_get_surface(global.__surface_is_empty_buffer, surf, 0);
		
		return surface_is_empty_c(buffer_get_address(global.__surface_is_empty_buffer), _size/4, 0);
	}
	
	function surface_is_color(surf, color) {
		if(!is_surface(surf)) return true;
		
		var _size = surface_get_byte_size(surf);
		buffer_resize(global.__surface_is_empty_buffer, _size);
		buffer_get_surface(global.__surface_is_empty_buffer, surf, 0);
		
		buffer_to_start(global.__surface_is_color_buffer);
		buffer_write(global.__surface_is_color_buffer, buffer_u8, color_get_red(color));
		buffer_write(global.__surface_is_color_buffer, buffer_u8, color_get_green(color));
		buffer_write(global.__surface_is_color_buffer, buffer_u8, color_get_blue(color));
		buffer_write(global.__surface_is_color_buffer, buffer_u8, color_get_alpha(color));
		
		return surface_is_color_c(buffer_get_address(global.__surface_is_empty_buffer), _size/4, buffer_get_address(global.__surface_is_color_buffer));
	}
	
	function surface_is_equal(surf0, surf1) {
		if(!is_surface(surf0) || !is_surface(surf1)) return false;
		
		var sw0 = surface_get_width(surf0);
		var sh0 = surface_get_height(surf0);
		
		var sw1 = surface_get_width(surf1);
		var sh1 = surface_get_height(surf1);
		
		if(sw0 != sw1 || sh0 != sh1) return false;
		
		global.__surface_is_equal_surface = surface_verify(global.__surface_is_equal_surface, sw0, sh0);
		
		surface_set_shader(global.__surface_is_equal_surface, sh_surface_compare_substract, true, BLEND.over);
			shader_set_s( "surface0", surf0 );
			shader_set_s( "surface1", surf1 );
			
			draw_empty();
		surface_reset_shader();
		
		return surface_is_empty(global.__surface_is_equal_surface);
	}
	
#endregion ==================================== CHECK ====================================

#region ==================================== GET =====================================

	function surface_get_width_safe(s, crop = true, check = true) {
		INLINE
	
		if(check && !is_surface(s)) return 1;
		if(is_struct(s)) {
			if(is(s, dynaSurf)) return s.getWidth();
			else if(is(s, SurfaceAtlas)) return crop? surface_get_width(s.getSurface()) : s.oriSurf_w;
			else return 1;
		}
	
		return surface_get_width(s);
	}

	function surface_get_height_safe(s, crop = true, check = true) {
		INLINE
	
		if(check && !is_surface(s)) return 1;
		if(is_struct(s)) {
			if(is(s, dynaSurf)) return s.getHeight();
			else if(is(s, SurfaceAtlas)) return crop? surface_get_height(s.getSurface()) : s.oriSurf_h;
			else return 1;
		}
	
		return surface_get_height(s);
	}

	function surface_get_format_safe(s, crop = true, check = true) {
		INLINE
	
		if(check && !is_surface(s)) return surface_rgba8unorm;
		if(is_struct(s)) {
			if(is(s, dynaSurf)) return s.getFormat();
			else if(is(s, SurfaceAtlas)) return surface_get_format(s.getSurface());
			else return surface_rgba8unorm;
		}
	
		return surface_get_format(s);
	}

	function surface_get_dimension(s) {
		INLINE
	
		if(!is_surface(s)) return [ 1, 1 ];
		return [ surface_get_width_safe(s), surface_get_height_safe(s) ];
	}

	function surface_get_pixel(surface, _x, _y) {
		INLINE
	
		if(!is_surface(surface)) return;
		var f  = surface_get_format(surface);
		var fx = floor(_x);
		var fy = floor(_y);
		var rx = frac(_x);
		var ry = frac(_y);
		var px = surface_getpixel(surface, fx, fy);
	
		if(rx == 0 && ry == 0) {
			if(is_numeric(px)) return px;
			return make_color_rgb(px[0] * 256, px[1] * 256, px[2] * 256);
		}
	
		var p1 = surface_getpixel(surface, fx + 1, fy + 0);
		var p2 = surface_getpixel(surface, fx + 0, fy + 1);
		var p3 = surface_getpixel(surface, fx + 1, fy + 1);
	
		return merge_color(
				   merge_color(px, p1, rx),
				   merge_color(p2, p3, rx),
		       ry);
	
	}

	function surface_get_pixel_ext(surface, _x, _y) {
		INLINE
		
		if(is(surface, SurfaceAtlas)) surface = surface.surface.get();
		if(is_array(surface) || !surface_exists(surface)) return 0;
		var px = surface_getpixel_ext(surface, _x, _y);
	
		if(is_numeric(px)) return int64(px);
		return round(px[0] * (255 * power(256, 0))) + round(px[1] * (255 * power(256, 1))) + round(px[2] * (255 * power(256, 2))) + round(px[3] * (255 * power(256, 3)));
	}

	function surface_get_byte_size(surface) {
		INLINE
	
		var sw = surface_get_width_safe(surface);
		var sh = surface_get_height_safe(surface);
		var sz = sw * sh * surface_format_get_bytes(surface_get_format(surface));
		return sz;
	}
	
	function surface_get_white(surface) {
		if(!is_surface(surface)) return true;
		
		var _sw   = surface_get_width(surface);
		var _sh   = surface_get_height(surface);
		var _size = surface_get_byte_size(surface);
		
		buffer_resize(      global.__surface_is_empty_buffer, _size);
		buffer_get_surface( global.__surface_is_empty_buffer,  surface, 0);
		buffer_to_start(    global.__surface_is_empty_buffer);
		
		var _amo  = surface_get_white_c(buffer_get_address(global.__surface_is_empty_buffer), _sw, _sh);
		return _amo;
	}
	
	function surface_get_nonempty(surface) {
		if(!is_surface(surface)) return true;
		
		var _sw   = surface_get_width(surface);
		var _sh   = surface_get_height(surface);
		var _size = surface_get_byte_size(surface);
		
		buffer_resize(      global.__surface_is_empty_buffer, _size);
		buffer_get_surface( global.__surface_is_empty_buffer,  surface, 0);
		buffer_to_start(    global.__surface_is_empty_buffer);
		
		var _outB = buffer_create(_sw * _sh * 2, buffer_fixed, 2);
		var _amo  = surface_get_nonempty_c(buffer_get_address(global.__surface_is_empty_buffer), buffer_get_address(_outB), _sw, _sh);
		
		buffer_to_start(_outB);
		var _outArr = array_create(_amo * 2), i = 0;
		repeat(_amo) {
			var _x = buffer_read(_outB, buffer_u16);
			var _y = buffer_read(_outB, buffer_u16);
			_outArr[i++] = _x;
			_outArr[i++] = _y;
		}
		
		buffer_delete(_outB);
		return _outArr;
	}
	
	function surface_get_range(surface) {
		static __surface_get_range_buffer = buffer_create(1, buffer_grow,  1);
		if(!is_surface(surface)) return [0,1];
		
		var _sw   = surface_get_width(surface);
		var _sh   = surface_get_height(surface);
		var _size = surface_get_byte_size(surface);
		
		buffer_resize(      __surface_get_range_buffer, _size);
		buffer_get_surface( __surface_get_range_buffer,  surface, 0);
		buffer_to_start(    __surface_get_range_buffer);
		
		var _outB = buffer_create(16, buffer_fixed, 2);
		var _amo  = surface_get_range_c(buffer_get_address(__surface_get_range_buffer), buffer_get_address(_outB), _sw, _sh);
		
		buffer_to_start(_outB);
		var _min = buffer_read(_outB, buffer_f64);
		var _max = buffer_read(_outB, buffer_f64);
		buffer_delete(_outB);
		
		return [ _min / 255, _max / 255 ];
	}
	
	function surface_get_min_max(surface, offset = 0) {
		static __surface_get_range_buffer = buffer_create(1, buffer_grow,  1);
		if(!is_surface(surface)) return [0,1,0,0,1,1];
		
		var _sw   = surface_get_width(surface);
		var _sh   = surface_get_height(surface);
		var _size = surface_get_byte_size(surface);
		
		buffer_resize(      __surface_get_range_buffer, _size);
		buffer_get_surface( __surface_get_range_buffer,  surface, 0);
		buffer_to_start(    __surface_get_range_buffer);
		
		var _outB = buffer_create(24, buffer_fixed, 2);
		buffer_to_start(_outB);
		buffer_write(_outB, buffer_f64, offset);
		
		var _amo  = surface_get_min_max_c(buffer_get_address(__surface_get_range_buffer), buffer_get_address(_outB), _sw, _sh);
		
		buffer_to_start(_outB);
		var _min  = buffer_read(_outB, buffer_f64);
		var _max  = buffer_read(_outB, buffer_f64);
		var _minx = buffer_read(_outB, buffer_u16);
		var _miny = buffer_read(_outB, buffer_u16);
		var _maxx = buffer_read(_outB, buffer_u16);
		var _maxy = buffer_read(_outB, buffer_u16);
		buffer_delete(_outB);
		
		return [ _min / 255, _max / 255, _minx, _miny, _maxx, _maxy ];
	}
	
	function surface_get_bbox(surface) {
		static __surface_get_bbox_buffer = buffer_create(1, buffer_grow,  1);
		if(!is_surface(surface)) return [0,0,1,1];
		
		var _sw   = surface_get_width(surface);
		var _sh   = surface_get_height(surface);
		var _size = surface_get_byte_size(surface);
		
		buffer_resize(      __surface_get_bbox_buffer, _size);
		buffer_get_surface( __surface_get_bbox_buffer,  surface, 0);
		buffer_to_start(    __surface_get_bbox_buffer);
		
		var _outB = buffer_create(32, buffer_fixed, 1);
		var _amo  = surface_get_boundingbox_c(buffer_get_address(__surface_get_bbox_buffer), buffer_get_address(_outB), _sw, _sh);
		
		buffer_to_start(_outB);
		var _minx = buffer_read(_outB, buffer_f64);
		var _miny = buffer_read(_outB, buffer_f64);
		var _maxx = buffer_read(_outB, buffer_f64);
		var _maxy = buffer_read(_outB, buffer_f64);
		buffer_delete(_outB);
		
		return [ _minx, _miny, _maxx, _maxy ];
	}
	
	function surface_get_texture_safe(surface) { return is_surface(surface)? surface_get_texture(surface) : -1; }
	
#endregion ==================================== GET ====================================

#region =================================== CREATE ===================================
	
	// #macro surface_create surface_create_log
	// #macro __surface_create surface_create
	// function surface_create_log(w, h, format = surface_rgba8unorm) {
	// 	show_debug_message($"surface_create: {w},{h}");
	// 	printCallStack();
	// 	return __surface_create(w, h, format);
	// }
	
	// #macro surface_resize surface_resize_log
	// #macro __surface_resize surface_resize
	// function surface_resize_log(s, w, h) {
	// 	show_debug_message($"surface_resize: {w},{h}");
	// 	return __surface_resize(s, w, h);
	// }
	
	function surface_create_empty(w, h, format = surface_rgba8unorm) {
		INLINE
	
		if(!surface_format_is_supported(format)) format = surface_rgba8unorm;
		var s = surface_create(w, h, format);
		surface_clear(s);
		return s;
	}

	function surface_create_size(surface, format = surface_rgba8unorm) {
		INLINE
		if(!surface_format_is_supported(format)) format = surface_rgba8unorm;
		return surface_create_valid(surface_get_width_safe(surface), surface_get_height_safe(surface), format);
	}

	function surface_create_valid(w, h, format = surface_rgba8unorm) {
		INLINE
		if(!surface_format_is_supported(format)) format = surface_rgba8unorm;
		return surface_create_empty(surface_valid_size(w), surface_valid_size(h), format);
	}

	function surface_create_from_buffer(w, h, buff, format = surface_rgba8unorm) {
		INLINE
	
		if(buff < 0) return;
		if(!surface_format_is_supported(format)) format = surface_rgba8unorm;
		var s = surface_create_valid(surface_valid_size(w), surface_valid_size(h), format);
		buffer_set_surface(buff, s, 0);
		return s;
	}

	function surface_from_buffer(buff) {
		static header_length = 24;
		
		if(!buffer_exists(buff))					return noone;
		if(buffer_get_size(buff) < header_length)	return noone;
	
		buffer_seek(buff, buffer_seek_start, 0);
		var text = "";
		repeat(4) text += chr(buffer_read(buff, buffer_u8));
		if(text != "PXCS") return noone;
	
		var w = buffer_read(buff, buffer_u16);
		var h = buffer_read(buff, buffer_u16);
		var format = buffer_read(buff, buffer_u8);
		if(w < 1 || h < 1) return noone;
	
		var s = surface_create(w, h, format);
		buffer_set_surface(buff, s, header_length);
		return s;
	}

	function surface_create_from_sprite(spr) {
		if(!sprite_exists(spr)) return noone;
		
		if(sprite_get_number(spr) == 1)
			return surface_create_from_sprite_ext(spr, 0);
	
		var s = [];
		for( var i = 0; i < sprite_get_number(spr); i++ )
			array_push(s, surface_create_from_sprite_ext(spr, i));
		
		return s;
	}

	function surface_create_from_sprite_ext(spr, ind, format = surface_rgba8unorm) {
		if(!sprite_exists(spr)) return noone;
		var sw = sprite_get_width(spr);
		var sh = sprite_get_height(spr);
		if(!surface_format_is_supported(format)) format = surface_rgba8unorm;
		
		var s = surface_create_valid(sw, sh, format);
		surface_set_target(s);
			BLEND_OVERRIDE
			DRAW_CLEAR
			draw_sprite(spr, ind, sprite_get_xoffset(spr), sprite_get_yoffset(spr));
			BLEND_NORMAL
		surface_reset_target();
	
		return s;
	}

	function surface_size_lim(surface, width, height) {
		var sw = surface_get_width_safe(surface);
		var sh = surface_get_height_safe(surface);
		if(sw <= width && sh <= height) return surface;
	
		var ss = min(width / sw, height / sh);
		var s  = surface_create(max(1, sw * ss), max(1, sh * ss));
		surface_set_target(s);
		DRAW_CLEAR
		draw_surface_ext_safe(surface, 0, 0, ss, ss, 0, c_white, 1);
		surface_reset_target();
		return s;
	}

	function surface_size_to(surface, width, height, format = noone, skipCheck = false) {
		INLINE 
		if(!skipCheck && !is_surface(surface))			return surface;
		if(!is_numeric(width) || !is_numeric(height))	return surface;
		if(width < 1 && height < 1)						return surface;
		if(!surface_format_is_supported(format)) format = surface_rgba8unorm;
		
		if(format != noone && format != surface_get_format(surface)) {
			surface_free(surface);
			return surface_create(width, height, format);
		}
		
		width  = surface_valid_size(width);
		height = surface_valid_size(height);
		
		var ww = surface_get_width(surface);
		var hh = surface_get_height(surface);
		
		if(ww == width && hh == height) return surface;
		
		surface_free(surface);
		surface = surface_create(width, height, format == noone? surface_rgba8unorm : format);
		
		return surface;
	}

	function surface_clear(surface, color = 0, alpha = 0) {
		if(!is_surface(surface)) return surface;
		surface_set_target(surface);
			draw_clear_alpha(color, alpha);
		surface_reset_target();
		return surface;
	}

	function surface_copy_from(dst, src, format = noone) {
		INLINE
	
		surface_set_target(dst);
		DRAW_CLEAR
		BLEND_OVERRIDE
			draw_surface_safe(src);
		BLEND_NORMAL
		surface_reset_target();
	}

	function surface_clone(surface, destination = noone, format = noone) {
		INLINE
	
		if(is(surface, dynaSurf)) return surface;
			// return surface.clone();
		if(!is_surface(surface)) return noone;
		
		if(format != noone && !surface_format_is_supported(format)) format = surface_rgba8unorm;
		destination = surface_verify(destination, surface_get_width_safe(surface), surface_get_height_safe(surface), format == noone? surface_get_format(surface) : format);
	
		surface_set_target(destination);
		DRAW_CLEAR
		BLEND_OVERRIDE
			draw_surface_safe(surface);
		BLEND_NORMAL
		surface_reset_target();
	
		return destination;
	}

#endregion ==================================== CREATE ====================================

#region =================================== MODIFY ===================================

	function surface_stretch(surf, _w, _h) {
		INLINE
	
		if(!is_surface(surf)) return noone;
	
		_w = surface_valid_size(_w);
		_h = surface_valid_size(_h);
	
		var _surf = surface_create(_w, _h);
		surface_set_target(_surf);
			DRAW_CLEAR
			draw_surface_stretched(surf, 0, 0, _w, _h);
		surface_reset_target();
	
		surface_free(surf);
		return _surf;
	}

	function surface_mirror(surf, _h, _v) {
		INLINE
	
		if(!is_surface(surf)) return noone;
		var _surf = surface_create_size(surf);
	
		surface_set_target(_surf);
			DRAW_CLEAR
		
			var x0 = _h * surface_get_width_safe(_surf);
			var y0 = _v * surface_get_height_safe(_surf);
		
			draw_surface_ext_safe(surf, x0, y0, _h * 2 - 1, _v * 2 - 1, 0, c_white, 1);
		surface_reset_target();
		surface_free(surf);
	
		return _surf;
	}

	function surface_project_posterize(surf) {
		INLINE
	
		if(!PROJECT.attributes.palette_fix) return surf;
		if(!is_surface(surf))				return surf;
		
		var _surf = surface_create(surface_get_width(surf), surface_get_height(surf));
	
		surface_set_shader(_surf, sh_posterize_palette);
			shader_set_f("palette", PROJECT.palettes);
			shader_set_i("keys",    array_length(PROJECT.attributes.palette));
			shader_set_i("alpha",   1);
				
			draw_surface_safe(surf);
		surface_reset_shader();
		
		surface_free(surf);
	
		return _surf;
	}

	function surface_cvt_8unorm(target, surface) {
		if(!is_surface(surface)) return target;
		
		target = surface_verify(target, surface_get_width_safe(surface), surface_get_height_safe(surface));
		var _typ = surface_get_format(surface);
		
		switch(_typ) {
			case surface_rgba4unorm  :
			case surface_rgba8unorm	 :
			case surface_rgba16float :
			case surface_rgba32float :
				surface_set_shader(target, sh_draw_normal);
				break;
			case surface_r8unorm	 :	
			case surface_r16float	 :	
			case surface_r32float	 :	
				surface_set_shader(target, sh_draw_single_channel);
				break;
		}
				
		draw_surface_safe(surface);
		surface_reset_shader();
		
		return target;
	}

#endregion ==================================== MODIFY ====================================

#region =================================== OTHERS ===================================

	function surface_valid_size(s) { return !is_numeric(s) || is_infinity(s)? 1 : clamp(round(s), 1, 16384); }
	
	function surface_copy_size(dest, source, format = noone) {
		INLINE
	
		if(!is_surface(dest))   return;
		if(!is_surface(source)) return;
	
		surface_size_to(dest, surface_get_width_safe(source), surface_get_height_safe(source), format);
		surface_set_target(dest);
		DRAW_CLEAR
		surface_reset_target();
	
		surface_copy_from(dest, source);
	}

	function surface_array_verify(arr, length) {
		if(!is_array(arr)) return array_create(length, noone);
		var _len = array_length(arr);
		
		if(length < _len)
		for( var i = length; i < _len; i++ ) 
			surface_free_safe(arr[i]);
		
		array_resize(arr, length);
		return arr;
	}
	
	function surface_array_free(arr) {
		INLINE
		if(!is_array(arr)) { if(is_surface(arr)) surface_free(arr); return; }
	
		for( var i = 0, n = array_length(arr); i < n; i++ ) 
			surface_array_free(arr[i]);
	}

	function surface_array_clone(arr) {
		INLINE
		if(!is_array(arr)) return is_surface(arr)? surface_clone(arr) : arr;
		
		var  amo = array_length(arr);
		var _arr = array_create(amo);
		for( var i = 0; i < amo; i++ ) 
			_arr[i] = surface_array_clone(arr[i]);
	
		return _arr;
	}

	function surface_format_get_buffer_type(format) {
		switch(format) {
			case surface_rgba4unorm :  return buffer_u8;  break;
			case surface_rgba8unorm :  return buffer_u8;  break;
			case surface_rgba16float : return buffer_f16; break;
			case surface_rgba32float : return buffer_f32; break;
		
			case surface_r8unorm  : return buffer_u8;  break;
			case surface_r16float : return buffer_f16; break;
			case surface_r32float : return buffer_f32; break;
		}
		return buffer_u8;
	}

	function surface_format_get_channel(format) {
		switch(format) {
			case surface_rgba4unorm  :  
			case surface_rgba8unorm  :  
			case surface_rgba16float : 
			case surface_rgba32float : return 4; break;
		
			case surface_r8unorm  : 
			case surface_r16float : 
			case surface_r32float : return 1; break;
		}
		return 1;
	}

	function surface_format_get_depth(format) {
		switch(format) {
			case surface_rgba4unorm  : return 4;  break;
			case surface_rgba8unorm  : return 8;  break;
			case surface_rgba16float : return 16; break
			case surface_rgba32float : return 32; break;
		
			case surface_r8unorm  : return 8;  break
			case surface_r16float : return 16; break
			case surface_r32float : return 32; break;
		}
		return 1;
	}

	function surface_format_get_bytes(format) {
		switch(format) {
			case surface_rgba4unorm :  return 4 * 0.5; break;
			case surface_rgba8unorm :  return 4 * 1; break;
			case surface_rgba16float : return 4 * 2; break;
			case surface_rgba32float : return 4 * 4; break;
		
			case surface_r8unorm  : return 1 * 1; break;
			case surface_r16float : return 1 * 2; break;
			case surface_r32float : return 1 * 3; break;
		}
		return 1;
	}

	function surface_format_string(format) {
		switch(format) {
			case surface_rgba8unorm	 : return "8bit RGBA"
			case surface_rgba4unorm	 : return "4bit RGBA"
			case surface_rgba16float : return "16bit RGBA"
			case surface_rgba32float : return "32bit RGBA"
			case surface_r8unorm	 : return "8bit BW"
			case surface_r16float	 : return "16bit BW"
			case surface_r32float	 : return "32bit BW"
		}
		
		return "undefined";
	}

	function surface_texture(surface) {
		INLINE
	
		if(!is_surface(surface)) return -1;
		return surface_get_texture(surface);
	}

	#macro surface_free surface_free_safe
	#macro __surface_free surface_free 

	function surface_free_safe(surface) { INLINE if(surface_exists(surface)) __surface_free(surface); }

#endregion =================================== OTHERS ===================================

#region ================================= SERIALIZE ==================================

	function surface_save_safe(surface, path) {
		if(!is_surface(surface)) return;
		
		     if(is(surface, SurfaceAtlas))     surface = surface.surface.get();
		else if(is(surface, SurfaceAtlasFast)) surface = surface.surface;
		else if(is(surface, dynaSurf))		  surface = array_safe_get(surface.surfaces, 0);
		if(is_array(surface) || !surface_exists(surface)) return;
		
		var f = surface_get_format(surface);
		
		if(f == surface_rgba8unorm) { surface_save(surface, path); return; }
	
		var w = surface_get_width_safe(surface);
		var h = surface_get_height_safe(surface);
		var s = surface_create(w, h, surface_rgba8unorm);
	
		switch(f) {
			case surface_rgba4unorm  :
			case surface_rgba8unorm	 :
			case surface_rgba16float :
			case surface_rgba32float :
				surface_set_shader(s, sh_draw_normal);
					draw_surface_safe(surface);
				surface_reset_shader();
				surface_save(s, path);
				surface_free(s);
				return;
		}
		
		surface_set_shader(s, sh_draw_single_channel);
			draw_surface_safe(surface);
		surface_reset_shader();
		
		surface_save(s, path);
		surface_free(s);
		return;
	}

	function   surface_array_serialize(arr) { return json_stringify(__surface_array_serialize(arr)); }
	function __surface_array_serialize(arr) {
		if(!is_array(arr)) {
			if(!is_surface(arr)) return arr;
			
			var buff = buffer_create(surface_get_width_safe(arr) * surface_get_height_safe(arr) * 4, buffer_fixed, 1);
			buffer_get_surface(buff, arr, 0);
			var comp = buffer_compress(buff, 0, buffer_get_size(buff));
			var enc  = buffer_base64_encode(comp, 0, buffer_get_size(comp));
			buffer_delete(buff);
			
			return { width: surface_get_width_safe(arr), height: surface_get_height_safe(arr), buffer: enc };
		}
	
		var _arr = array_create(array_length(arr));
		for( var i = 0, n = array_length(arr); i < n; i++ ) 
			_arr[i] = __surface_array_serialize(arr[i]);
	
		return _arr;
	}

	function   surface_array_deserialize(dat) { return __surface_array_deserialize(json_try_parse(dat, 0)); }
	function __surface_array_deserialize(arr) {
		if(!is_array(arr)) {
			if(!is_struct(arr) || !struct_has(arr, "buffer")) return noone;
			
			var buff = buffer_base64_decode(arr.buffer);
			    buff = buffer_decompress(buff);
			return surface_create_from_buffer(arr.width, arr.height, buff);
		}
	
		var _arr = array_create(array_length(arr));
		for( var i = 0, n = array_length(arr); i < n; i++ ) 
			_arr[i] = __surface_array_deserialize(arr[i]);
	
		return _arr;
	}

	function surface_encode(surface, stringify = true) {
		if(is(surface, SurfaceAtlas)) surface = surface.surface.get();
		if(is_array(surface) || !surface_exists(surface)) return "";
	
		var _sw  = surface_get_width_safe(surface); 
		var _sh  = surface_get_height_safe(surface); 
		var _sf  = surface_get_format(surface);
		var buff = buffer_create(_sw * _sh * surface_format_get_bytes(_sf), buffer_grow, 1);
		
		buffer_get_surface(buff, surface, 0);
		var comp = buffer_compress(buff, 0, buffer_get_size(buff));
		var enc  = buffer_base64_encode(comp, 0, buffer_get_size(comp));
		var str  = { 
			width: _sw, 
			height: _sh, 
			buffer: enc,
			format: _sf,
		};
		
		buffer_delete(buff);
		
		return stringify? json_stringify(str) : str;
	}

	function surface_decode(_struct) {
		if(is_string(_struct)) _struct = json_try_parse(_struct);
		if(!is_struct(_struct))            return noone;
		if(!struct_has(_struct, "buffer")) return noone;
		
		var buff = buffer_base64_decode(_struct.buffer);
		var buff = buffer_decompress(buff);
		var form = struct_try_get(_struct, "format", surface_rgba8unorm);
		return surface_create_from_buffer(_struct.width, _struct.height, buff, form);
	}

#endregion ================================= SERIALIZE =================================

/*[cpp]
	#include <cstddef>
	#include <cstdint>
	
	struct pixel {
		uint8_t r;
		uint8_t g;
		uint8_t b;
		uint8_t a;
	};
	
	struct range {
	    double min;
		double max;
	};
	
	struct rangePosition {
	    double min;
		double max;
	    uint16_t minx;
	    uint16_t miny;
	    uint16_t maxx;
	    uint16_t maxy;
	};
	
	cfunction double surface_is_empty_c(void* pixelArrayBuffer, double _size, double _emptyMode) {
	    pixel* pixelArray = (pixel*)pixelArrayBuffer;
		size_t size       = (size_t)_size;
		int emptyMode     = (int)_emptyMode;
		
	    size_t i = 0;
	    size_t limit = size & ~3ULL; // Multiple of 4
	
	    switch(emptyMode) {
	        case 0 :
	            for (; i < limit; i += 4) {
	                if (pixelArray[i].a != 0 || pixelArray[i+1].a != 0 ||
	                    pixelArray[i+2].a != 0 || pixelArray[i+3].a != 0)
	                    return 0;
	            }
	            for (; i < size; ++i) {
	                if (pixelArray[i].a != 0) return 0;
	            }
	        break;
	
	        case 1 :
	            for (; i < limit; i += 4) {
	                if (pixelArray[i].r != 0 || pixelArray[i].g != 0 || pixelArray[i].b != 0 ||
	                    pixelArray[i+1].r != 0 || pixelArray[i+1].g != 0 || pixelArray[i+1].b != 0 ||
	                    pixelArray[i+2].r != 0 || pixelArray[i+2].g != 0 || pixelArray[i+2].b != 0 ||
	                    pixelArray[i+3].r != 0 || pixelArray[i+3].g != 0 || pixelArray[i+3].b != 0)
	                    return 0;
	            }
	            for (; i < size; ++i) {
	                if (pixelArray[i].r != 0 || pixelArray[i].g != 0 || pixelArray[i].b != 0)
	                    return 0;
	            }
	        break;
	    }
	
	    return 1;
	}
	
	cfunction double surface_is_color_c(void* pixelArrayBuffer, double _size, void* _color) {
	    pixel* pixelArray = (pixel*)pixelArrayBuffer;
		size_t size       = (size_t)_size;
	    pixel* color      = (pixel*)_color;
		
	    size_t i = 0;
	    size_t limit = size & ~3ULL; // Multiple of 4
        
        uint8_t red   = color->r;
        uint8_t green = color->g;
        uint8_t blue  = color->b;
        uint8_t alpha = color->a;

        for(; i<size; i++) {
            if (pixelArray[i].r != red || pixelArray[i].g != green || pixelArray[i].b != blue || pixelArray[i].a != alpha)
                return 0;
        }
	     
	    return 1;
	}
	
	cfunction double surface_get_nonempty_c(void* pixelArrayBuffer, void* outputBuffer, double width, double height) {
		pixel*    pixelArray  = (pixel*)pixelArrayBuffer;
		uint16_t* outputArray = (uint16_t*)outputBuffer;
	
		size_t widthInt  = (size_t)width;
		size_t heightInt = (size_t)height;
		size_t size      = widthInt * heightInt;
	
	    int amount = 0;
	    int index  = 0;
	
		for (size_t i = 0; i < size; ++i) {
			if (pixelArray[i].a == 0) continue;
	
			outputArray[index++] = (uint16_t)(i % widthInt);
			outputArray[index++] = (uint16_t)(i / widthInt);
		    amount++;
	    }
		
	    return amount;
	}
	
	cfunction double surface_get_white_c(void* pixelArrayBuffer, double width, double height) {
		pixel* pixelArray = (pixel*)pixelArrayBuffer;
		size_t widthInt   = (size_t)width;
		size_t heightInt  = (size_t)height;
		size_t size       = widthInt * heightInt;
		
	    int amount = 0;
	    
		for (size_t i = 0; i < size; ++i) {
			if (pixelArray[i].r == 0) continue;
			amount++;
	    }
		
	    return amount;
	}
	
	cfunction double surface_get_range_c(void* pixelArrayBuffer, void* outputBuffer, double width, double height) {
		pixel*    pixelArray  = (pixel*)pixelArrayBuffer;
		uint16_t* outputArray = (uint16_t*)outputBuffer;
	
		size_t widthInt  = (size_t)width;
		size_t heightInt = (size_t)height;
		size_t size      = widthInt * heightInt;
	
		range* outputRange = (range*)outputArray;
	
		double _min =  999999;
		double _max = -999999;
		
		for (size_t i = 0; i < size; ++i) {
			if (pixelArray[i].a == 0) continue;
	
			double value = (double)(pixelArray[i].r + pixelArray[i].g + pixelArray[i].b) / 3.0;
	
			_min = value < _min ? value : _min;
			_max = value > _max ? value : _max;
	    }
	
		outputRange->min = _min;
		outputRange->max = _max;
		
	    return 0;
	}
	
	cfunction double surface_get_boundingbox_c(void* pixelArrayBuffer, void* outputBuffer, double width, double height) {
		pixel*  pixelArray  = (pixel*)pixelArrayBuffer;
		double* outputArray = (double*)outputBuffer;
	
		size_t widthInt  = (size_t)width;
		size_t heightInt = (size_t)height;
		size_t size      = widthInt * heightInt;
	
		double minX = widthInt;
		double minY = heightInt;
		double maxX = -1;
		double maxY = -1;
	
		for (size_t i = 0; i < size; ++i) {
			if (pixelArray[i].a == 0) continue;
	
			double x = (double)(i % widthInt);
			double y = (double)(i / widthInt);
			
			minX = x < minX? x : minX;
			minY = y < minY? y : minY;
			maxX = x > maxX? x : maxX;
			maxY = y > maxY? y : maxY;
	    }
	
		if (maxX == -1 || maxY == -1) {
			outputArray[0] = 0;
			outputArray[1] = 0;
			outputArray[2] = 0;
			outputArray[3] = 0;
			return 0;
		}
		
		outputArray[0] = (double)minX;
		outputArray[1] = (double)minY;
		outputArray[2] = (double)(maxX - minX + 1);
		outputArray[3] = (double)(maxY - minY + 1);
		
	    return 1;
	}
	
	cfunction double surface_get_min_max_c(void* pixelArrayBuffer, void* outputBuffer, double width, double height) {
		pixel*    pixelArray  = (pixel*)pixelArrayBuffer;
		uint16_t* outputArray = (uint16_t*)outputBuffer;
	
		size_t widthInt  = (size_t)width;
		size_t heightInt = (size_t)height;
		size_t size      = widthInt * heightInt;
		
		rangePosition* outputRange = (rangePosition*)outputArray;
	
		double _min =  999999;
		double _max = -999999;
	
		uint16_t min_x = 0, min_y = 0;
		uint16_t max_x = 0, max_y = 0;
		size_t of = (size_t)outputRange->min;
		
		for (size_t i = 0; i < size; ++i) {
			size_t ix = (i + of) % size;
			double vr = (double)(pixelArray[ix].r);
			double vg = (double)(pixelArray[ix].g);
	
			if(vr < _min) {
				_min = vr;
				min_x = (uint16_t)(ix % widthInt);
				min_y = (uint16_t)(ix / widthInt);
			}
	
			if(vg > _max) {
				_max = vg;
				max_x = (uint16_t)(ix % widthInt);
				max_y = (uint16_t)(ix / widthInt);
			}
		}
	
		outputRange->min = _min;
		outputRange->max = _max;
		outputRange->minx = min_x;
		outputRange->miny = min_y;
		outputRange->maxx = max_x;
		outputRange->maxy = max_y;
		
		return 0;
	}
*/