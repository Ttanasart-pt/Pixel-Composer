function preview_overlay_puppet(hover, active, _x, _y, _s, _mx, _my) {
	var _val = getValue(NODE_CURRENT_FRAME, false);
	var _dim = node.getDimension(node.preview_index);
    if(unitUse && unit.mode == VALUE_UNIT.reference) _val = unit.convertPixel(_val, _dim);
    
	var _hov = -1;
	if(is_array(_val[0])) return _hov;
	
	var __ax  = _val[PUPPET_CONTROL.cx];
	var __ay  = _val[PUPPET_CONTROL.cy];
	var __ax1 = _val[PUPPET_CONTROL.fx];
	var __ay1 = _val[PUPPET_CONTROL.fy];
	var __wd  = _val[PUPPET_CONTROL.width];
	var _mode = _val[PUPPET_CONTROL.mode];
	
	var _ax = __ax * _s + _x;
	var _ay = __ay * _s + _y;
						
	var _ax1 = (__ax + __ax1) * _s + _x;
	var _ay1 = (__ay + __ay1) * _s + _y;
	
	var _r = ui(PREVIEW_OVERLAY_RAD);
						
	draw_set_color(COLORS._main_accent);
	
	switch(_val[PUPPET_CONTROL.mode]) {
		case PUPPET_FORCE_MODE.move :
			draw_line_width2(_ax, _ay, _ax1, _ay1, 6, ui(1));
			draw_circle_prec(_ax, _ay, __wd * _s, true);
			
			draw_sprite_colored(THEME.anchor_selector, 0, _ax, _ay);
			draw_anchor(0, _ax1, _ay1, _r, 2);
			
			if(point_in_circle(_mx, _my, _ax + __wd * _s, _ay, _r)) {
				_hov = 3;
				draw_sprite_colored(THEME.anchor_scale_hori, 1, _ax + __wd * _s, _ay);
				if(mouse_lpress(active)) {
					drag_type = 3;
					drag_mx   = _mx;
					drag_sx   = __wd;
				}
			} else 
				draw_sprite_colored(THEME.anchor_scale_hori, drag_type == 3, _ax + __wd * _s, _ay);
			break;
			
		case PUPPET_FORCE_MODE.wind :
			var dir  = _val[PUPPET_CONTROL.fy];
			var str  = _val[PUPPET_CONTROL.fx] * _s;
			var rad  = _val[PUPPET_CONTROL.width] * _s;
								
			var _lx  = _ax + lengthdir_x(str, dir);
			var _ly  = _ay + lengthdir_y(str, dir);
								
			var _l0x = _ax + lengthdir_x(rad, dir + 90);
			var _l0y = _ay + lengthdir_y(rad, dir + 90);
			var _l1x = _ax + lengthdir_x(rad, dir - 90);
			var _l1y = _ay + lengthdir_y(rad, dir - 90);
				
			var dx = lengthdir_x(1000, dir);
			var dy = lengthdir_y(1000, dir);
			
			draw_line_dashed(_ax + dx, _ay + dy, _ax - dx, _ay - dy);
			draw_line(_l0x + dx, _l0y + dy, _l0x - dx, _l0y - dy);
			draw_line(_l1x + dx, _l1y + dy, _l1x - dx, _l1y - dy);
			draw_sprite_colored(THEME.anchor_selector, 0, _ax, _ay);
			
			if(point_in_circle(_mx, _my, _l0x, _l0y, _r)) {
				_hov = 4;
				draw_sprite_colored(THEME.anchor_scale_hori, 1, _l0x, _l0y,, dir + 90);
				if(mouse_lpress(active)) {
					drag_type = 4;
					drag_sx   = _ax;
					drag_sy   = _ay;
				}
			} else 
				draw_sprite_colored(THEME.anchor_scale_hori, drag_type == 4, _l0x, _l0y,, dir + 90);
			
			if(point_in_circle(_mx, _my, _lx, _ly, _r)) {
				_hov = 5;
				draw_sprite_colored(THEME.anchor_scale_hori, 1, _lx, _ly,, dir);
				if(mouse_lpress(active)) {
					drag_type = 5;
					drag_sx   = _ax;
					drag_sy   = _ay;
				}
			} else 
				draw_sprite_colored(THEME.anchor_scale_hori, drag_type == 5, _lx, _ly,, dir);
			
			var rx = _ax + lengthdir_x(64, dir + 45);
			var ry = _ay + lengthdir_y(64, dir + 45);
			var ri = drag_type == 6;
			
			if(point_in_circle(_mx, _my, rx, ry, _r)) {
				draw_set_color(COLORS._main_accent);
				draw_circle_prec(_ax, _ay, 64, true);
				
				ri   = 1;
				_hov = 6;
				
				if(mouse_lpress(active)) {
					drag_type = 6;
					drag_sx   = _ax;
					drag_sy   = _ay;
				}
			}
			
			var _r = ui(PREVIEW_OVERLAY_RAD);
			draw_anchor_rotator(ri, rx, ry, _r * 2, dir + 45, 0);
			break;
			
		case PUPPET_FORCE_MODE.puppet :
			draw_line_width2(_ax, _ay, _ax1, _ay1, 6, ui(1));
			
			draw_sprite_colored(THEME.anchor_selector, 0, _ax, _ay);
			draw_anchor(0, _ax1, _ay1, _r, 2);
			break;
	}
		
	if(drag_type) setHOTKEY("Puppet", [Key(,MOD_KEY.ctrl), "Round Position"]);
	var _rnd = key_mod_press(KCONTROL);
	
	switch(drag_type) {
		case 1 : 
			draw_sprite_colored(THEME.anchor_selector, 1, _ax, _ay);
			var _nx = PANEL_PREVIEW.snapX(drag_sx + (_mx - drag_mx) / _s);
			var _ny = PANEL_PREVIEW.snapY(drag_sy + (_my - drag_my) / _s);
			
			drag_value[PUPPET_CONTROL.cx] = _rnd? round(_nx) : _nx;
			drag_value[PUPPET_CONTROL.cy] = _rnd? round(_ny) : _ny;
			break;
			
		case 2 : 
			draw_anchor(0, _ax1, _ay1, ui(10), 2);
			var _nx = PANEL_PREVIEW.snapX(drag_sx + (_mx - drag_mx) / _s);
			var _ny = PANEL_PREVIEW.snapY(drag_sy + (_my - drag_my) / _s);
			
			drag_value[PUPPET_CONTROL.fx] = _rnd? round(_nx) : _nx;
			drag_value[PUPPET_CONTROL.fy] = _rnd? round(_ny) : _ny;
			break;
			
		case 3 : 
			var _nx = PANEL_PREVIEW.snapX(drag_sx + (_mx - drag_mx) / _s);
			drag_value[PUPPET_CONTROL.width] = _rnd? round(_nx) : _nx;
			break;
			
		case 4 : 
			var _nx = PANEL_PREVIEW.snapX(point_distance(_mx, _my, drag_sx, drag_sy) / _s);
			drag_value[PUPPET_CONTROL.width] = _rnd? round(_nx) : _nx;
			break;
			
		case 5 : 
			var _nx = PANEL_PREVIEW.snapX(point_distance(_mx, _my, drag_sx, drag_sy) / _s);
			drag_value[PUPPET_CONTROL.fx] = _rnd? round(_nx) : _nx;
			break;
			
		case 6 : 
			var _nx = point_direction(drag_sx, drag_sy, _mx, _my) - 45;
			drag_value[PUPPET_CONTROL.fy] = _rnd? round(_nx) : _nx;
			break;
				
	}
	
	if(drag_type) {
		if(setValueInspector(drag_value))
			UNDO_HOLDING = true;
		node.triggerRender();
		
		if(mouse_lrelease()) {
			UNDO_HOLDING = false;
			drag_type    = 0;
		}
	}
			
	var rh0 = point_in_circle(_mx, _my, _ax, _ay, _r);
	if(hover && active && rh0) {
		_hov = 1;
		draw_sprite_colored(THEME.anchor_selector, 1, _ax, _ay);
		if(mouse_lpress(active)) {
			drag_value = array_clone(_val);
			drag_type  = 1;
			drag_mx    = _mx;
			drag_my    = _my;
			drag_sx    = __ax;
			drag_sy    = __ay;
		}
	} 
	
	var rh1 = point_in_circle(_mx, _my, _ax1, _ay1, _r);
	if(hover && active && (_mode == PUPPET_FORCE_MODE.move || _mode == PUPPET_FORCE_MODE.puppet) && rh1) {
		_hov = 2;
		draw_anchor(0, _ax1, _ay1, ui(10), 2);
		if(mouse_lpress(active)) {
			drag_value = array_clone(_val);
			drag_type = 2;
			drag_mx   = _mx;
			drag_my   = _my;
			drag_sx   = __ax1;
			drag_sy   = __ay1;
		}
	} 
	
	return _hov;
}