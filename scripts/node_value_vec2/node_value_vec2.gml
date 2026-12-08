function nodeValue_Vec2( _name, _value, _data = {}) { return new __NodeValue_Vec2( _name, self, _value, _data); }
function nodeValue_IVec2(_name, _value, _data = {}) { return new __NodeValue_IVec2(_name, self, _value, _data); }

function __NodeValue_Vec2(_name, _node, _value, _data = {}) : NodeValue(_name, _node, CONNECT_TYPE.input, VALUE_TYPE.float, _value, "") constructor {
	if(is_bool(_data)) _data = {linked: _data};
	attributes.linked = _data[$ "linked"] ?? false;
	
	_data.length = 2;
	setDisplay(VALUE_DISPLAY.vector, _data);
	
	preview_hotkey_spr = THEME.tools_2d_move;
	def_length         = 2;
	
	extract_node = [ "Node_Vector2", "Node_Path" ];
	anim_presets = [
		[ "0, 1",  [ [0, [0,0]], [1, [1,1]] ], THEME.apreset_01 ], 
		[ "1, 0",  [ [0, [1,1]], [1, [0,0]] ], THEME.apreset_10 ], 
		-1,
		[ "Zero to Current", [[0,[0,0]], noone] ], 
		[ "Current to One ", [noone, [1,[1,1]]] ], 
	];
	
	////- Path
	
	attributes.usePath = false;
	attributes.path    = [];
	
	////- GET
	
	__temp_path_sampler = new PathPoint();
	
	static valueProcess = function(value, nodeFrom = undefined, applyUnit = true, arrIndex = 0) {
		var typeFrom = nodeFrom == undefined? VALUE_TYPE.any : nodeFrom.type;
		
		if(typeFrom == VALUE_TYPE.text) value = toNumber(value);
		if(validator != noone)          value = validator.validate(value);
		
		return applyUnit? unit.apply(value, arrIndex) : value;
	}
	
	static getValue = function(_time = NODE_CURRENT_FRAME, applyUnit = true, arrIndex = 0, useCache = false, log = false) {
		if(__tempValue != undefined) return __tempValue;
		
		getValueRecursive(self.__curr_get_val, _time);
		var val = __curr_get_val[0]; 
		var nod = __curr_get_val[1]; 
		
		if(!is(nod, NodeValue)) return val;
		
		var typ = nod.type;
		if(typ == VALUE_TYPE.surface) return surface_get_dimension(val);
		
		if(is_path(val)) {
			var _rat = __getAnimValue(_time)[0];
			val.getPointRatio(_rat, 0, __temp_path_sampler);
			return [ __temp_path_sampler.x, __temp_path_sampler.y ];
		}
		
		if(array_empty(val)) return val;
		
		var _d = array_get_depth(val);
		
		__nod       = nod;
		__applyUnit = applyUnit;
		__arrIndex  = arrIndex;
		
		switch(_d) {
			case 0: return valueProcess([val,val], nod, applyUnit, arrIndex);
			case 1: return valueProcess( val,      nod, applyUnit, arrIndex);
			case 2: return array_map(val, function(v, i) /*=>*/ {return valueProcess(array_verify_min_new(v, 2), __nod, __applyUnit, __arrIndex)}); 
		}
		
		return val;
	}
	
	static __getAnimValue = function(_time = NODE_CURRENT_FRAME) {
		if(sep_axis) getAnimators();
		
		if(!getAnim()) {
			if(sep_axis) return [
				animators[0].values[0].value,
				animators[1].values[0].value
			];
			
			return array_empty(animator.values)? 0 : animator.values[0].value;
		}
		
		if(sep_axis) return [
			animators[0].getValue(_time),
			animators[1].getValue(_time)
		];
		
		return animator.getValue(_time);
	}

	static isAnimable = function() {
		if(type == VALUE_TYPE.PCXnode)				 return false;
		if(display_type == VALUE_DISPLAY.text_array) return false;
		if(!animable) return animable;
		
		if(show_val_curr != undefined)
			return array_get_depth(show_val_curr) == 1;
		return animable;
	}
	
	////- ANIMATOR
	
	static lerpAnimSmooth = function(keys, rat) { 
		var from = keys[1];
		var to   = keys[2];
		
		if(to.ease_in_type == CURVE_TYPE.catmulrom || from.ease_out_type == CURVE_TYPE.catmulrom) {
			return sep_axis? lerp_catmul(keys[0].value, keys[1].value, keys[2].value, keys[3].value, rat) : [
				lerp_catmul(keys[0].value[0], keys[1].value[0], keys[2].value[0], keys[3].value[0], rat),
				lerp_catmul(keys[0].value[1], keys[1].value[1], keys[2].value[1], keys[3].value[1], rat),
			];
		}
		
		__f = from.value;
		__t = to.value;
		__i = KeyframeInterpolate(from, to, rat);
		
		return sep_axis? lerp(__f, __t, __i) : [
			lerp(__f[0], __t[0], __i),
			lerp(__f[1], __t[1], __i),
		];
	}
	
	////- DRAW
	
	path_point_drag = undefined;
	path_point_sx   = 0;
	path_point_sy   = 0;
	path_point_mx   = 0;
	path_point_my   = 0;
	
	path_editing    = false;
	b_path_edit     = undefined;
	
	static onInitWidget  = function() {
		b_path_edit = button(function() /*=>*/ { path_editing = !path_editing; }).setVisible(path_editing)
			.setIcon(THEME.path_edit, function() /*=>*/ {return path_editing}).iconPad().setTooltip(__txt("Edit Path"));
		editWidget.setFrontButton(b_path_edit);
	}
	
	static isEditingPath = function() {
		if(value_from == noone) return undefined;
		
		var _val = value_from.node;
		if(b_path_edit) b_path_edit.setVisible(is(_val, Node_Path));
		
		if(!path_editing) return undefined;
		if(is(_val, Node_Path)) return _val;
		return undefined;
	}
	
	static drawPath = function(hover, active, _x, _y, _s, _mx, _my, _params) {
		static DRAW_SAMPLE = 32;
		
		if(value_from != noone) {
			var _val = value_from.node;
			if(is(_val, Node_Path)) return _val.drawOverlay(hover, active, _x, _y, _s, _mx, _my, _params);
			return false;
		}
		
		if(!is_anim || sep_axis) return false;
		
		var pointHover = undefined;
		var pointPos   = undefined;
		var sx, sy, ox, oy, nx, ny;
		var samp = min(DRAW_SAMPLE, NODE_TOTAL_FRAMES);
		var smtp = NODE_TOTAL_FRAMES / samp;
		
		draw_primitive_begin(pr_linestrip);
		draw_set_color(COLORS._main_accent);
		draw_set_alpha(0.5);
		for( var f = 0; f < samp; f++ ) {
			var pos = getValue(f * smtp);
			
			nx = _x + pos[0] * _s;
			ny = _y + pos[1] * _s;
			if(f == 0) { sx = nx; sy = ny; }
			draw_vertex(nx, ny);
			
			ox = nx;
			oy = ny;
		}
		
		if(on_end == KEYFRAME_END.wrap)
			draw_vertex(sx, sy);
		
		draw_primitive_end();
		draw_set_alpha(1);
		
		for( var i = 0, n = array_length(animator.values); i < n; i++ ) {
			var val = animator.values[i].value;
			var pos = unit.apply(val);
			
			var px = _x + pos[0] * _s;
			var py = _y + pos[1] * _s;
			
			var hv = hover && point_in_circle(_mx, _my, nx, ny, ui(8));
			draw_anchor(0, px, py, ui(8 + hv * 4), 1 + hv);
			
			if(hv) {
				pointHover = i;
				pointPos   = pos;
			}
		}
		
		if(pointHover != undefined && mouse_lpress(active)) {
			path_point_drag = pointHover;
			path_point_sx   = pointPos[0];
			path_point_sy   = pointPos[1];
			path_point_mx   = _mx;
			path_point_my   = _my;
			
		}
		
		if(path_point_drag != undefined) {
			var vx = path_point_sx + (_mx - path_point_mx) / _s;
			var vy = path_point_sy + (_my - path_point_my) / _s;
			
			var key = animator.values[path_point_drag];
			var pos = unit.mode == VALUE_UNIT.constant? [vx,vy] : unit.convertFraction([vx,vy], node.getDimension(preview_index));
			
			key.value    = pos;
			UNDO_HOLDING = true;
			node.triggerRender();
			
			if(mouse_lrelease()) {
				path_point_drag = undefined;
				UNDO_HOLDING    = false;
			}
		}
		
		return pointHover != undefined || path_point_drag != undefined;
	}
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _typ = 0, _sca = [ 1, 1 ], _rot = 0) {
		if(!is_array(_sca)) _sca = [ _sca, _sca ];
		
		if(attributes[$ "mapped"]) return false;
		if(!is_real(_rot))         return false;
		
		if(expUse || value_from != noone) {
			var _currVal = getValue();
			if(array_get_depth(_currVal) == 1) {
				var cx = _x + _currVal[0] * _sca[0] * _s;
				var cy = _y + _currVal[1] * _sca[1] * _s;
				
				draw_set_color(COLORS._main_icon);
				draw_circle(cx, cy, ui(6), false);
			}
			return false;
		}
		
		var _hovering = preview_hotkey_active;
		
		if(preview_hotkey_active) {
			var _mmx = PANEL_PREVIEW.snapX(_mx);
			var _mmy = PANEL_PREVIEW.snapY(_my);
			
			var _dx = KEYBOARD_NUMBER == undefined? (_mmx - preview_hotkey_mx) / _s / _sca[0] : KEYBOARD_NUMBER;
			var _dy = KEYBOARD_NUMBER == undefined? (_mmy - preview_hotkey_my) / _s / _sca[1] : KEYBOARD_NUMBER;
			
			setHOTKEY(name, [Key(,MOD_KEY.shift), "Link Axis"]);
			
			if(key_mod_press(SHIFT)) {
				_dx = min(_dx, _dy);
				_dy = _dx;
			}
			
			var _vx = preview_hotkey_s[0];
			var _vy = preview_hotkey_s[1];
			
			if(preview_hotkey_axis == -1 || preview_hotkey_axis == 0) _vx = preview_hotkey_s[0] + _dx;
			if(preview_hotkey_axis == -1 || preview_hotkey_axis == 1) _vy = preview_hotkey_s[1] + _dy;
			
			if(setValue([_vx, _vy])) UNDO_HOLDING = true;
			
			if(key_press(ord("X"))) { preview_hotkey_axis = preview_hotkey_axis == 0? -1 : 0; KEYBOARD_STRING = ""; }
			if(key_press(ord("Y"))) { preview_hotkey_axis = preview_hotkey_axis == 1? -1 : 1; KEYBOARD_STRING = ""; }
			
			var _vdx = _x + _vx * _s * _sca[0];
			var _vdy = _y + _vy * _s * _sca[1];
			draw_set_color(COLORS._main_icon);
			if(preview_hotkey_axis == 0) draw_line_dashed(0, _vdy, 9999, _vdy);
			if(preview_hotkey_axis == 1) draw_line_dashed(_vdx, 0, _vdx, 9999);
			
			draw_anchor(0, _vdx, _vdy, ui(8), 2);
			
			if(mouse_lpress() || key_press(vk_enter) || preview_hotkey.isPressing()) {
				preview_hotkey_active = false;
				UNDO_HOLDING = false;
			}
			
		}
		
		if(active && preview_hotkey && preview_hotkey.isPressing()) {
			var _val = getValue();
			preview_hotkey_active = true;
			preview_hotkey_axis   = -1;
			
			preview_hotkey_s  = array_clone(_val);
			preview_hotkey_mx = _mx;
			preview_hotkey_my = _my;
			
			KEYBOARD_STRING = "";
		}
		
		if(drag_type == 1) {
			if(key_press(ord("X"))) { preview_hotkey_axis = preview_hotkey_axis == 0? -1 : 0; KEYBOARD_STRING = ""; }
			if(key_press(ord("Y"))) { preview_hotkey_axis = preview_hotkey_axis == 1? -1 : 1; KEYBOARD_STRING = ""; }
			
			var _vdx = drag_sx;
			var _vdy = drag_sy;
			draw_set_color(COLORS._main_icon);
			if(preview_hotkey_axis == 0) draw_line_dashed(0, _vdy, 9999, _vdy);
			if(preview_hotkey_axis == 1) draw_line_dashed(_vdx, 0, _vdx, 9999);
			
		}
		
		_hovering = _hovering || preview_overlay_vector(hover, active, _x, _y, _s, _mx, _my, _typ, _sca, _rot);
		return _hovering;
	}
	
}

function __NodeValue_IVec2(_name, _node, _value, _data = {}) : NodeValue(_name, _node, CONNECT_TYPE.input, VALUE_TYPE.integer, _value, "") constructor {
	setDisplay(VALUE_DISPLAY.vector, _data);
	def_length = 2;
	
	////- GET
	
	static valueProcess = function(value, nodeFrom = undefined, applyUnit = true, arrIndex = 0) {
		var typeFrom = nodeFrom == undefined? VALUE_TYPE.any : nodeFrom.type;
		
		if(typeFrom == VALUE_TYPE.text) value = toNumber(value);
		if(validator != noone)          value = validator.validate(value);
		
		var val = applyUnit? unit.apply(value, arrIndex) : value;
		val[0] = round(val[0]);
		val[1] = round(val[1]);
		
		return val;
	}
	
	static getValue = function(_time = NODE_CURRENT_FRAME, applyUnit = true, arrIndex = 0, useCache = false, log = false) {
		if(__tempValue != undefined) return __tempValue;
		
		getValueRecursive(self.__curr_get_val, _time);
		var val = __curr_get_val[0]; 
		var nod = __curr_get_val[1]; 
		
		if(!is(nod, NodeValue)) return val;
		
		var typ = nod.type;
		if(typ == VALUE_TYPE.surface) return surface_get_dimension(val);
		
		if(array_empty(val)) return val;
		
		var _d = array_get_depth(val);
		
		__nod       = nod;
		__applyUnit = applyUnit;
		__arrIndex  = arrIndex;
		
		switch(_d) {
			case 0: return valueProcess([val,val], nod, applyUnit, arrIndex);
			case 1: return valueProcess( val,      nod, applyUnit, arrIndex);
			case 2: return array_map(val, function(v, i) /*=>*/ {return valueProcess(array_verify_new(v, 2), __nod, __applyUnit, __arrIndex)}); 
		}
		
		return val;
	}
	
	static __getAnimValue = function(_time = NODE_CURRENT_FRAME) {
		if(sep_axis) getAnimators();
		
		if(!getAnim()) {
			if(sep_axis) return [
				animators[0].values[0].value,
				animators[1].values[0].value
			];
			
			return array_empty(animator.values)? 0 : animator.values[0].value;
		}
		
		if(sep_axis) return [
			animators[0].getValue(_time),
			animators[1].getValue(_time)
		];
		
		return animator.getValue(_time);
	}

}