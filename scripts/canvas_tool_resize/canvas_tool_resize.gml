function canvas_tool_resize(_node) : canvas_tool() constructor {
	node = _node;
	
	override  = true;
	points    = [  0,  0, 0, 0 ];
	dimension = [  1,  1 ];
	anchor    = [ .5, .5 ];
	anchor_widget = noone;
	
	drag_points = [ 0, 0, 0, 0 ];
	dragging = -1;
	drag_mx  = 0;
	drag_my  = 0;
	drag_sw  = 0;
	drag_sh  = 0;
	
	__hover_anim = array_create(4);
	overlay_surface = noone;
	
	static init = function() { 
		if(node.attributes.useBGDim) { 
			log_warning("Canvas Resize", $"Canvas: Cannot resize canvas with 'Use Background Dimension' on.")
			cancel();
			return;
		}
		
		var _sw = node.attributes.dimension[0];
		var _sh = node.attributes.dimension[1];
		
		points    = [ 0, 0, _sw, _sh ];
		dimension = [ _sw, _sh ];
	}
	
	static apply = function() { 
		applySize(); 
		disable(); 
		
		var p = PANEL_PREVIEW;
		p.canvas_x += points[0] * p.canvas_s;
		p.canvas_y += points[1] * p.canvas_s;
	}
	
	static cancel = function() { disable(); }
	
	static applySize = function() {
		var x0 = points[0];
		var y0 = points[1];
		var x1 = points[2];
		var y1 = points[3];
		
		var _sw = x1 - x0;
		var _sh = y1 - y0;
		if(_sw <= 0 || _sh <= 0) return;
		
		node.storeAction();
		node.attributes.dimension = [_sw,_sh];
		
		for( var i = 0; i < node.attributes.frames; i++ ) {
			var _canvas_surface = node.getCanvasSurface(i);
			
			var _cbuff = array_safe_get_fast(node.canvas_buffer, i);
			if(buffer_exists(_cbuff)) buffer_delete(_cbuff);

			node.canvas_buffer[i] = buffer_create(_sw * _sh * 4, buffer_fixed, 4);
			
			var _newCanvas = surface_create(_sw, _sh);
			
			surface_set_shader(_newCanvas, noone, true, BLEND.over);
				draw_surface(_canvas_surface, -x0, -y0);
			surface_reset_shader();
			
			node.setCanvasSurface(_newCanvas, i);
			surface_free(_canvas_surface);
		}
		
		node.inputs[0].setValue([_sw, _sh]);
		node.triggerRender();
	}
	
	static setAnchor = function(a) {
		var _r = floor(a / 3);
		var _c =      (a % 3);
		
		anchor[0] = _c / 2;
		anchor[1] = _r / 2;
		
		var x0 = points[0];
		var y0 = points[1];
		var x1 = points[2];
		var y1 = points[3];
		
		var _sw = x1 - x0;
		var _sh = y1 - y0;
		
		var _ow = node.attributes.dimension[0];
		var _oh = node.attributes.dimension[1];
		
		switch(_r) {
			case 0 : 
				var _dy = -y0;
				points[1] += _dy;
				points[3] += _dy;
				break;
			
			case 1 : 
				var _dy = round((_oh / 2) - (y0 + y1) / 2);
				points[1] += _dy;
				points[3] += _dy;
				break;
			
			case 2 : 
				var _dy = _oh - y1;
				points[1] += _dy;
				points[3] += _dy;
				break;
			
		}
		
		switch(_c) {
			case 0 : 
				var _dx = -x0;
				points[0] += _dx;
				points[2] += _dx;
				break;
			
			case 1 : 
				var _dx = round((_ow / 2) - (x0 + x1) / 2);
				points[0] += _dx;
				points[2] += _dx;
				break;
			
			case 2 : 
				var _dx = _ow - x1;
				points[0] += _dx;
				points[2] += _dx;
				break;
			
		}
	}
	
	static setSize = function(_s, i) {
		var ow = dimension[0];
		var oh = dimension[1];
		
		dimension[i] = _s;
		
		var dw = dimension[0] - ow;
		var dh = dimension[1] - oh;
		
		points[0] = points[0] -      anchor[0]  * dw;
		points[1] = points[1] -      anchor[1]  * dh;
		points[2] = points[2] + (1 - anchor[0]) * dw;
		points[3] = points[3] + (1 - anchor[1]) * dh;
	}
	
	static step = function(hover, active, _x, _y, _s, _mx, _my) {
		var _sw = points[2] - points[0];
		var _sh = points[3] - points[1];
		var x0, y0, x1, y1;
		
		x0 = _x + points[0] * _s;
		y0 = _y + points[1] * _s;
		x1 = _x + points[2] * _s;
		y1 = _y + points[3] * _s;
		
		anchor_widget.index = round(anchor[0] * 2 + anchor[1] * 6);
		
		var _r = ui(8);
		var _sr  = surface_get_target();
		var _srw = surface_get_width(_sr);
		var _srh = surface_get_height(_sr);
		
		overlay_surface = surface_verify(overlay_surface, _srw, _srh);
		surface_set_target(overlay_surface);
			draw_clear_alpha(0, 0.3);
			
			BLEND_SUBTRACT
				draw_set_color(c_white);
				draw_rectangle(x0, y0, x1, y1, false);
			BLEND_NORMAL
		surface_reset_target();
		
		draw_surface_safe(overlay_surface);
		
		draw_set_color(c_black);
		draw_rectangle(x0, y0, x1, y1, true);
		
		var _hovering = -1;
		
		     if(point_in_circle(_mx, _my, x0, y0, _r))        _hovering = 0;
		else if(point_in_circle(_mx, _my, x1, y0, _r))        _hovering = 1;
		else if(point_in_circle(_mx, _my, x0, y1, _r))        _hovering = 2;
		else if(point_in_circle(_mx, _my, x1, y1, _r))        _hovering = 3;
		
		else if(distance_to_line(_mx, _my, x0, y0, x1, y0) < ui(4)) _hovering = 4;
		else if(distance_to_line(_mx, _my, x0, y1, x1, y1) < ui(4)) _hovering = 5;
		else if(distance_to_line(_mx, _my, x0, y0, x0, y1) < ui(4)) _hovering = 6;
		else if(distance_to_line(_mx, _my, x1, y0, x1, y1) < ui(4)) _hovering = 7;
		
		else if(point_in_rectangle(_mx, _my, x0, y0, x1, y1)) _hovering = 9;
		
		for( var i = 0; i < 4; i++ ) __hover_anim[i] = lerp_float(__hover_anim[i], i == _hovering, 4);
		
		if(_hovering == 9 || dragging == 9) {
			draw_set_color(COLORS._main_accent);
			draw_rectangle(x0, y0, x1, y1, true);
			
		} else {
			draw_set_color(c_white);
			draw_rectangle_dashed(x0, y0, x1, y1, true, 6, current_time / 100);
		}
		
		draw_set_color(COLORS._main_accent);
		if((dragging == -1 && _hovering == 4) || dragging == 4) draw_line_width(x0, y0, x1, y0, 3);
		if((dragging == -1 && _hovering == 5) || dragging == 5) draw_line_width(x0, y1, x1, y1, 3);
		if((dragging == -1 && _hovering == 6) || dragging == 6) draw_line_width(x0, y0, x0, y1, 3);
		if((dragging == -1 && _hovering == 7) || dragging == 7) draw_line_width(x1, y0, x1, y1, 3);
		
		draw_anchor(__hover_anim[0], x0, y0, _r);
		draw_anchor(__hover_anim[1], x1, y0, _r);
		draw_anchor(__hover_anim[2], x0, y1, _r);
		draw_anchor(__hover_anim[3], x1, y1, _r);
		
		if(dragging >= 0) {
			var _dx = (_mx - drag_mx) / _s;
			var _dy = (_my - drag_my) / _s;
			
			if(key_mod_press(SHIFT)) _dy = _dx * (drag_sh / drag_sw);
			
			_dx = round(_dx);
			_dy = round(_dy);
			
			switch(dragging) {
				case 0 : points[0] = drag_points[0] + _dx;
					     points[1] = drag_points[1] + _dy; break;
					
				case 1 : points[2] = drag_points[2] + _dx;
					     points[1] = drag_points[1] + _dy; break;
					
				case 2 : points[0] = drag_points[0] + _dx;
					     points[3] = drag_points[3] + _dy; break;
					
				case 3 : points[2] = drag_points[2] + _dx;
					     points[3] = drag_points[3] + _dy; break;
					
				case 4 : points[1] = drag_points[1] + _dy; break;
				case 5 : points[3] = drag_points[3] + _dy; break;
				case 6 : points[0] = drag_points[0] + _dx; break;
				case 7 : points[2] = drag_points[2] + _dx; break;
					
				case 9 : points[0] = drag_points[0] + _dx;
					     points[1] = drag_points[1] + _dy;
					     points[2] = drag_points[2] + _dx;
					     points[3] = drag_points[3] + _dy; break;
			}
			
			if(mouse_lrelease())
				dragging = -1;
			
		} else if(_hovering >= 0 && mouse_lclick(active)) {
			drag_points = array_clone(points);
			dragging    = _hovering;
			
			drag_mx = _mx;
			drag_my = _my;
			drag_sw = _sw;
			drag_sh = _sh;
		}
		
		dimension[0] = _sw;
		dimension[1] = _sh;
		
		if(WIDGET_CURRENT == undefined && KEYBOARD_ENTER) apply();
		else if(keyboard_check_pressed(vk_escape))        cancel();
	}
	
}