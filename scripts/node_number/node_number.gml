function Node_Number(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name       = "Number";
	color      = COLORS.node_blend_number;
	doUpdate   = doUpdateLite;
	always_pad = true;
	reactive_on_hover  = true;
	dimension_index    = -1;
	setDimension(96, 48);
	
	slider_value    = -1;
	slider_surface  = -1;
	slider_dragging = false;
	slider_mx = 0;
	slider_sx = 0;
	slider_m  = 0;
	
	rotator_surface  = -1;
	rotator_dragging = false;
	rotator_s = 0;
	rotator_p = 0;
	rotator_m = 0;
	rotate_dx = 0;
	
	newInput( 0, nodeValue_Float( "Value",   0     )).setVisible(true, true);
	newInput( 1, nodeValue_Bool(  "Integer", false ));
	
	////- =Display
	newInput( 2, nodeValue_EScroll(  "Display Type",      0, { data: [ "Number", "Slider", "Rotator", "Increment", "Seed" ], update_hover: false } ));
	newInput( 6, nodeValue_EButton(  "Style",             0, { data: [ "Blob", "Flat" ] } ));
	newInput(15, nodeValue_RotRange( "Knob Range",       [0,360] ));
	newInput( 3, nodeValue_Range(    "Range",            [0,1]   ));
	newInput( 5, nodeValue_Bool(     "Clamp to Range",   false   ));
	newInput( 4, nodeValue_Float(    "Step",            .01      ));
	newInput( 7, nodeValue_Float(    "Rotate Speed",     1       ));
	newInput(16, nodeValue_Int(      "Seed Digits",      5       ));
	
	////- =Gizmo
	newInput( 8, nodeValue_Bool(    "Show on Global",    false, "Whether to show overlay gizmo when not selecting any nodes." ));
	newInput(11, nodeValue_EScroll( "Style",       0, [ "Default", "Shapes", "Surface" ]  ));
	newInput(19, nodeValue_EScroll( "Sub-Style",   0, [ "Default", "Small", "Inverted" ]  ));
	newInput(12, nodeValue_EScroll( "Shape",       0, [ "Rectangle", "Ellipse", "Arrow" ] ));
	newInput(13, nodeValue_Surface( "Sprite"               )).setVisible(false, false);
	newInput(14, nodeValue_Vec2(    "Size",       [32,32]  ));
	newInput( 9, nodeValue_Vec2(    "Offset",     [0,0]    )).setUnitSimple();
	newInput(10, nodeValue_Float(   "Scale",       1       )).setUnitSimple(false);
	newInput(17, nodeValue_Bool(    "Show Label",  0       ));
	newInput(18, nodeValue_Text(    "Label",       "Value" ));
	// input 20
	
	array_foreach(inputs, function(i) /*=>*/ {return i.setAnimable()}, 1);
	
	newOutput(0, nodeValue_Output("Number", VALUE_TYPE.float, 0));
	
	b_fast = button(function() /*=>*/ { nodeReplace(self, nodeBuild("Node_Number_Simple", x, y, group), true); })
		.setText("Switch to Fast mode");
		
	input_display_list = [ b_fast, 
		[ "Number",   false ],  0,  1, 
		[ "Display",  false ],  2,  6, 15,  3,  5,  4,  7, 16, 
		[ "Gizmo",    true  ],  8, 11, 19, 12, 13, 14,  9, 10, __inspc(ui(6), true), 17, 18, 
	];
	
	////- Nodes
	
	gz_style  = 0;
	gz_style1 = 0;
	gz_shape  = 0;
	gz_sprite = 0;
	gz_pos    = [ 0, 0 ];
	gz_size   = [ 0, 0 ];
	gz_scale  = 1;
	
	gz_dragging = false;
	gz_drag_sx  = 0;
	gz_drag_mx  = 0;
	
	draw_raw      = 0;
	draw_int      = 0; curr_int = undefined;
	draw_disp     = 0;
	draw_rang     = [ 0, 1 ];
	draw_stp      = 0;
	draw_cmp      = 0;
	draw_sty      = 0;
	draw_spd      = 0;
	draw_seed_dig = 5;
	draw_knob_rng = [ 0, 360 ];
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _val = draw_raw;
		if(is_array(_val)) return false;
		
		var _gx = _x + gz_pos[0] * _s;
		var _gy = _y + gz_pos[1] * _s;
		
		if(gz_style == 0) {
			var h  = w_hoverable;
			var f  = active;
			var gs = gz_scale;
			var gt = gz_style1;
			
			switch(draw_disp) {
				case 0 : 
				case 1 : drawOverlayInput(inputs[0].drawOverlay(h, f, _gx, _gy, _s, _mx, _my, 0,   gs, gt)); break;
				case 2 : drawOverlayInput(inputs[0].drawOverlay(h, f, _gx, _gy, _s, _mx, _my, 64 * gs, gt)); break;
			}
			
		} else {
			if(gz_dragging) {
				var _nv = gz_drag_sx + (_mx - gz_drag_mx) / (_s * gz_scale);
				
				if(inputs[0].setValue(_nv)) 
					UNDO_HOLDING = true;
				
				if(mouse_lrelease()) {
					gz_dragging  = false;
					UNDO_HOLDING = false;
				}
			}
			
			var _rx  = _gx + _val * (_s * gz_scale);
			var _ry  = _gy;
			var _rw  = gz_size[0] * _s;
			var _rh  = gz_size[1] * _s;
			var _rx0 = _rx - _rw / 2;
			var _ry0 = _ry - _rh / 2;
			var _rx1 = _rx + _rw / 2;
			var _ry1 = _ry + _rh / 2;
			
			w_hovering = hover && point_in_rectangle(_mx, _my, _rx0, _ry0, _rx1, _ry1);
			
			if(gz_style == 1) {
				draw_set_color(w_hovering || gz_dragging? COLORS._main_accent : COLORS._main_icon);
				draw_set_circle_precision(32);
				
				switch(gz_shape) {
					case 0 : draw_rectangle(_rx0, _ry0, _rx1, _ry1, true); break;
					case 1 : draw_ellipse(_rx0, _ry0, _rx1, _ry1, true);   break;
					case 2 : 
						var _ah = min(_rw, _rh) / 4;
						var _lt = min(_rw, _rh) / 3;
						
						draw_primitive_begin(pr_linestrip); // arrow shape
							draw_vertex(_rx0,       _ry);
							draw_vertex(_rx0 + _ah, _ry0);
							draw_vertex(_rx0 + _ah, _ry0 + _lt);
							draw_vertex(_rx1 - _ah, _ry0 + _lt);
							draw_vertex(_rx1 - _ah, _ry0);
							draw_vertex(_rx1,       _ry);
							draw_vertex(_rx1 - _ah, _ry1);
							draw_vertex(_rx1 - _ah, _ry1 - _lt);
							draw_vertex(_rx0 + _ah, _ry1 - _lt);
							draw_vertex(_rx0 + _ah, _ry1);
							draw_vertex(_rx0,       _ry);
						draw_primitive_end();
						break;
				}
				
			} else if(gz_style == 2) {
				if(is_surface(gz_sprite)) draw_surface_stretched_ext(gz_sprite, _rx0, _ry0, _rw, _rh, c_white, 0.5 + 0.5 * w_hovering);
			}
			
			if(w_hovering && mouse_lpress(active)) {
				gz_dragging = true;
				
				gz_drag_sx = _val;
				gz_drag_mx = _mx;
			}
		}
		
		return w_hovering;
	}
	
	////- Update
	
	static onValueRefresh = function(index = noone) {
		#region data
			draw_int  = inputs[ 1].getValue();
			draw_disp = inputs[ 2].getValue();
			
			switch(draw_disp) {
				case 1 : 
					draw_sty       = inputs[ 6].getValue();
					draw_rang      = inputs[ 3].getValue();
					draw_cmp       = inputs[ 5].getValue();
					draw_stp       = inputs[ 4].getValue();
					break;
				
				case 2 : 
					draw_sty       = inputs[ 6].getValue();
					draw_knob_rng  = inputs[15].getValue();
					draw_rang      = inputs[ 3].getValue();
					draw_cmp       = inputs[ 5].getValue();
					draw_stp       = inputs[ 4].getValue();
					draw_spd       = inputs[ 7].getValue();
					break;
					
				case 3 : 
					draw_rang      = inputs[ 3].getValue();
					draw_cmp       = inputs[ 5].getValue();
					draw_stp       = inputs[ 4].getValue();
					break;
					
				case 4 : 
					draw_seed_dig  = inputs[16].getValue();
					break;
					
			}
			
			isGizmoGlobal = inputs[ 8].getValue();
			gz_style      = inputs[11].getValue();
			gz_style1     = inputs[19].getValue();
			
			switch(gz_style) {
				case 0 : gz_size   = inputs[14].getValue(); break;
				case 1 : gz_shape  = inputs[12].getValue(); break;
				case 2 : gz_sprite = inputs[13].getValue(); break;
			}
			
			gz_pos        = inputs[ 9].getValue();
			gz_scale      = inputs[10].getValue();
			gz_label_show = inputs[17].getValue();
			gz_label      = inputs[18].getValue();
			
			inputs[ 6].setVisible(draw_disp == 1 || draw_disp == 2);
			inputs[15].setVisible(draw_disp == 2);
			inputs[ 3].setVisible(draw_disp == 1 || draw_disp == 2 || draw_disp == 3);
			inputs[ 5].setVisible(draw_disp == 1 || draw_disp == 2 || draw_disp == 3);
			inputs[ 4].setVisible(draw_disp == 1 || draw_disp == 2 || draw_disp == 3);
			inputs[ 7].setVisible(draw_disp == 2);
			inputs[16].setVisible(draw_disp == 4);
			
			inputs[19].setVisible(gz_style == 0 && (draw_disp == 0 || draw_disp == 1 || draw_disp == 2));
			inputs[12].setVisible(gz_style == 1);
			inputs[13].setVisible(gz_style == 2, gz_style == 2);
			inputs[14].setVisible(gz_style != 0);
			
			inputs[18].setVisible(gz_label_show);
			
			var _pw = min_w;
			var _ph = attributes.preview_size;
			var _ww = 96, _hh = 48;
			
			switch(draw_disp) {
				case 1 : 
					_ww = 160; 
						 if(draw_sty == 0) _hh = 96;
					else if(draw_sty == 1) _hh = 64;
					break;
					
				case 2 : _ww = 128; _hh = 128; break;
				case 3 : 
				case 4 : _ww = 160; _hh =  64; break;
			}
			
			setDimension(_ww, _hh, _pw != _ww || _ph != _hh);
			
			if(curr_int != draw_int) {
				inputs[0].setType( draw_int? VALUE_TYPE.integer : VALUE_TYPE.float);
				outputs[0].setType(draw_int? VALUE_TYPE.integer : VALUE_TYPE.float);
				curr_int = draw_int;
			}
			
			switch(draw_disp) {
				case 0 : 
				case 1 : inputs[0].display_type = VALUE_DISPLAY._default; break;
				case 2 : inputs[0].display_type = VALUE_DISPLAY.rotation; break;
			}
			
			inputs[0].overlay_draw_text = gz_label_show;
			inputs[0].overlay_label     = gz_label;
		#endregion
	}
	
	static update = function() {
		draw_raw = inputs[ 0].getValue();
		draw_int = inputs[ 1].getValue();
		
		var _res = draw_raw;
		if(draw_int) {
			if(is_array(_res))
				_res = array_map(_res, function(r) /*=>*/ {return round(r)});
			else 
				_res = round(_res);
		}
		
		outputs[0].setValue(_res);
	}
	
	////- Draw
	
	__m = [0,0];
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var raw  = draw_raw;
		var _int = draw_int;
		var disp = draw_disp;
		var rang = draw_rang;
		var stp  = draw_stp;
		var cmp  = draw_cmp;
		var sty  = draw_sty;
		var spd  = draw_spd;
		var _col = getColor();
		
		var val = outputs[0].getValue();
		var str = string_real(val);
		
		__m[0] = _mx;
		__m[1] = _my;
		
		if(disp == 0 || inputs[0].value_from != noone) {
			draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
			draw_text_bbox(draw_bbox, str);
			return;
		}
		
		var  bbox = draw_bbox;
		var _minn = rang[0];
		var _maxx = rang[1];
				
		switch(disp) {
			case 1 :
				var _hov = _hover;
				
				if(sty == 0) {
					slider_value = slider_value == -1? raw : lerp_float(slider_value, raw, 2.5);
					var _prog = clamp((slider_value - _minn) / (_maxx - _minn), 0., 1.);
					
					draw_set_text(f_sdf, fa_center, fa_center, _col);
					var tbx = bbox.xc;
					var tby = bbox.y0 + bbox.h / 4;
					var tbs = min((bbox.w - 8*_s) / string_width(str), (bbox.h / 2 - 8*_s) / string_height(str));
					draw_text_transformed(tbx, tby, str, tbs, tbs, 0);
				
					var sl_w = bbox.w - 8 * _s;
					var sl_h = _s * 40;
					
					var sl_x0 = bbox.x0 + 4 * _s;
					var sl_x1 = sl_x0 + sl_w;
					var sl_y0 = (bbox.y0 + (24 * _s) + bbox.y1) / 2 - sl_h / 2;
					var sl_y1 = sl_y0 + sl_h;
					var _hov  = _hover && point_in_rectangle(_mx, _my, sl_x0, sl_y0, sl_x1, sl_y1);
					
					var c0   = (_hov || slider_dragging)? colorMultiply(CDEF.main_white, _col) : colorMultiply(CDEF.main_grey, _col);
					var c1   = colorMultiply(CDEF.main_dkgrey, _col);
					
					slider_surface = surface_verify(slider_surface, sl_w, sl_h);
					
					surface_set_shader(slider_surface, sh_ui_slider);
						shader_set_c(   "c0", c0 );
						shader_set_c(   "c1", c1 );
						shader_set_dim( "dimension", slider_surface);
						shader_set_f(   "mouseProg", animation_curve_eval(ac_ripple, slider_m));
						shader_set_f(   "prog",      clamp(_prog, 0.1, 0.9));
						
						draw_sprite_stretched(s_fx_pixel, 0, 0, 0, sl_w, sl_h);
					surface_reset_shader();
					
					draw_surface(slider_surface, sl_x0, sl_y0);
					
				} else if(sty == 1) {
					slider_value = raw;
					var _prog = clamp((slider_value - _minn) / (_maxx - _minn), 0., 1.);
					
					var sl_w = bbox.w - 8 * _s;
					var sl_h = bbox.h - 8 * _s;
					
					var sl_x0 = bbox.x0 + 4 * _s;
					var sl_x1 = bbox.x1 - 4 * _s;
					var sl_y0 = bbox.y0 + 4 * _s;
					var sl_y1 = bbox.y1 - 4 * _s;
					var _hov  = _hover && point_in_rectangle(_mx, _my, sl_x0, sl_y0, sl_x1, sl_y1);
					
					draw_sprite_stretched_ext(THEME.textbox, 3,    sl_x0, sl_y0, sl_w,         sl_h + 1, _col, 1);
					draw_sprite_stretched_ext(THEME.textbox, 4,    sl_x0, sl_y0, sl_w * _prog, sl_h + 1, _col, 1);
					draw_sprite_stretched_ext(THEME.textbox, _hov || slider_dragging, sl_x0, sl_y0, sl_w, sl_h + 1, _col, 1);
					
					draw_set_text(f_sdf, fa_center, fa_center, _col);
					var tbx = bbox.xc;
					var tby = bbox.yc;
					var tbs = min((bbox.w - 8*_s) / string_width(str), (bbox.h - 8*_s) / string_height(str));
					draw_text_transformed(tbx, tby, str, tbs, tbs, 0);
					
				}
				
				if(slider_dragging) {
					slider_m = lerp_float(slider_m, 1, 4);
					
					var _valM = (_mx - sl_x0) / (sl_x1 - sl_x0);
					var _valL = lerp(_minn, _maxx, _valM);
					    _valL = value_snap(_valL, stp);
					if(cmp) _valL = clamp(_valL, _minn, _maxx);
					
					if(inputs[0].setValue(_valL))
						UNDO_HOLDING = true;
					
					if(mouse_lrelease()) {
						slider_dragging = false;
						UNDO_HOLDING    = false;
					}
				} else 
					slider_m = lerp_float(slider_m, 0, 5);
				
				if(_hov) {
					if(mouse_lpress(_focus) && is_real(raw)) {
						slider_dragging = true;
						slider_mx = _mx;
						slider_sx = raw;
					}
					
					draggable = false;
				}
				
				break;
				
			case 2 :
				var _knb_rng_st = draw_knob_rng[0];
				var _knb_rng_ed = draw_knob_rng[1];
				var _knb_rng    = _knb_rng_ed - _knb_rng_st;
				
				var _ss  = min(bbox.w, bbox.h);
				var _dst = point_distance(_mx, _my, bbox.xc, bbox.yc);
				var _x0  = bbox.xc - _ss / 2;
				var _y0  = bbox.yc - _ss / 2;
				
				var _knb_ang = raw;
				_knb_ang = lerp(_knb_rng_st, _knb_rng_ed, (_knb_ang - _minn) / (_maxx - _minn));
				
				if(sty == 0) {
					var c0   = (draggable && !rotator_dragging)? colorMultiply(CDEF.main_grey, _col) : colorMultiply(CDEF.main_white, _col);
					var c1   = colorMultiply(CDEF.main_dkgrey, _col);
				
					rotator_surface = surface_verify(rotator_surface, _ss, _ss);
					
					surface_set_shader(rotator_surface, sh_ui_rotator);
						shader_set_color("c0", c0);
						shader_set_color("c1", c1);
						shader_set_f("angle", degtorad(_knb_ang));
						shader_set_f("mouse", (_mx - _x0) / _ss, (_my - _y0) / _ss);
						shader_set_f("mouseProg", animation_curve_eval(ac_ripple, rotator_m));
						shader_set_2("radius", [ degtorad(_knb_rng_st), degtorad(_knb_rng_ed) ]);
						
						draw_sprite_stretched(s_fx_pixel, 0, 0, 0, _ss, _ss);
					surface_reset_shader();
					
					draw_surface(rotator_surface, _x0, _y0);
					
				} else if(sty == 1) {
					var c0   = (draggable && !rotator_dragging)? colorMultiply(CDEF.main_grey, _col) : colorMultiply(CDEF.main_white, _col);
					var c1   = colorMultiply(merge_color(CDEF.main_grey, CDEF.main_dkgrey, .5), _col);
				
					var _r = _ss / 2 - 10 * _s;
					draw_circle_arc_ui(bbox.xc, bbox.yc, draw_knob_rng, _r, .04, cola(c1));
					
					var _knx =  bbox.xc + lengthdir_x(_r - 12 * _s, _knb_ang);
					var _kny =  bbox.yc + lengthdir_y(_r - 12 * _s, _knb_ang);
					
					draw_circle_ui(_knx, _kny, 6 * _s, 0, cola(c0));
				}
				
				if(rotator_dragging) {
					rotator_m = lerp_float(rotator_m, 1, 4);
					var dir = point_direction(bbox.xc, bbox.yc, _mx, _my);
					var dx  = angle_difference(dir, rotator_p);
					rotate_dx += dx;
					rotator_p  = dir;
					
					var _val = rotator_s + rotate_dx * spd;
					    _val = lerp(_minn, _maxx, (_val - _knb_rng_st) / _knb_rng)
					
					_val = value_snap(_val, stp);
					if(cmp) _val = clamp(_val, _minn, _maxx);
					
					if(inputs[0].setValue(_val))
						UNDO_HOLDING = true;
					
					if(mouse_lrelease()) {
						rotator_dragging = false;
						UNDO_HOLDING     = false;
					}
				} else 
					rotator_m = lerp_float(rotator_m, 0, 5);
				
				if(_hover && point_in_circle(_mx, _my, bbox.xc, bbox.yc, _ss / 2)) {
					if(mouse_lpress(_focus) && is_real(raw)) {
						rotator_dragging = true;
						rotator_s = _knb_ang;
						rotator_p = point_direction(bbox.xc, bbox.yc, _mx, _my);
						rotate_dx = 0;
					}
					
					draggable = false;
				}
				
				var str = string_real(val, 999, 3);
				draw_set_text(f_sdf, fa_center, fa_center, _col);
				var tbx = bbox.xc;
				var tby = bbox.yc;
				var tbk = min(bbox.w, bbox.h);
				var tbs = min(tbk / string_width(str), tbk / string_height(str)) * .4;
				draw_text_transformed(tbx, tby, str, tbs, tbs, 0);
				break;
				
			case 3 :
				var bw = 32 * _s;
				var bh = bbox.h  - 8 * _s;
				var bx = bbox.x0 + 4 * _s;
				var by = bbox.y0 + 4 * _s;
				var cc = _col;
				
				var bc = COLORS._main_value_negative;
				var b  = buttonInstant(THEME.button_def, bx, by, bw, bh, __m, _hover, _focus, "", THEME.minus_b, 0, bc, 1, .75 * _s, cc);
				if(b) draggable = false;
				if(b == 2) {
					val -= stp;
					if(cmp) val = clamp(val, _minn, _maxx);
					inputs[0].setValue(val);
				}
				
				var bx = bbox.x1 - 4 * _s - bw;
				var bc = COLORS._main_value_positive;
				var b  = buttonInstant(THEME.button_def, bx, by, bw, bh, __m, _hover, _focus, "", THEME.add_b, 0, bc, 1, .75 * _s, cc);
				if(b) draggable = false;
				if(b == 2) {
					val += stp;
					if(cmp) val = clamp(val, _minn, _maxx);
					inputs[0].setValue(val);
				}
				
				draw_set_text(f_sdf, fa_center, fa_center, _col);
				var tbx = bbox.xc;
				var tby = bbox.yc;
				var tbs = min((bbox.w - bw*2 - 16*_s) / string_width(str), (bbox.h - 8*_s) / string_height(str));
				draw_text_transformed(tbx, tby, str, tbs, tbs, 0);
				break;
			
			case 4 :
				var bw = 32 * _s;
				var bh = bbox.h  - 8 * _s;
				var bx = bbox.x0 + 4 * _s;
				var by = bbox.y0 + 4 * _s;
				var cc = _col;
				
				var bx = bbox.x1 - 4 * _s - bw;
				var bc = CDEF.white;
				var b  = buttonInstant(THEME.button_def, bx, by, bw, bh, __m, _hover, _focus, "", THEME.icon_random, 0, bc, 1, .75 * _s, cc);
				if(b) draggable = false;
				if(b == 2) {
					val = seed_random(draw_seed_dig);
					inputs[0].setValue(val);
				}
				
				draw_set_text(f_sdf, fa_center, fa_center, _col);
				var tbx = bbox.xc - bw / 2;
				var tby = bbox.yc;
				var tbs = min((bbox.w - bw - 12*_s) / string_width(str), (bbox.h - 8*_s) / string_height(str));
				draw_text_transformed(tbx, tby, str, tbs, tbs, 0);
				break;
				
		}
	}
	
}