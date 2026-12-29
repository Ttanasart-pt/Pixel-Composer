#macro NODE_NEW_MANUAL  !LOADING && !APPENDING && !CLONING

#region Draw Transform
	enum TRANSFORM_HANDLE {
		move,
		rotate,
		scale
	}
	
	function node_draw_transform_init() {
		drag_type   = -1;
		dragging_sx = 0;
		dragging_sy = 0;
		
		dragging_mx = 0;
		dragging_my = 0;
		
		dragging_cx = 0;
		dragging_cy = 0;
		
		rot_anc_x   = 0;
		rot_anc_y   = 0;	
	}
	
	function node_draw_transform_box(active, _x, _y, _s, _mx, _my, _posInd, _rotInd, _scaInd, _scaUnit = false) {
		var _pos = getInputData(_posInd);
		var _rot = getInputData(_rotInd);
		var _sca = getInputData(_scaInd);
		
		if(drag_type > -1) {
			w_hovering = true;
			
			if(drag_type == TRANSFORM_HANDLE.move) {
				var _dx = (_mx - dragging_mx) / _s;
				var _dy = (_my - dragging_my) / _s;
				
				setHOTKEY("Transform", [Key(,MOD_KEY.shift), "Snap Axis"]);
				
				if(key_mod_press(SHIFT)) {
					if(abs(_dx) > abs(_dy) + ui(16))
						_dy = 0;
					else if(abs(_dy) > abs(_dx) + ui(16))
						_dx = 0;
					else {
						_dx = max(_dx, _dy);
						_dy = _dx;
					}
				}
				
				var nPos = [
					PANEL_PREVIEW.snapX(dragging_sx + _dx),
					PANEL_PREVIEW.snapY(dragging_sy + _dy),
				];
				
				if(inputs[_posInd].setValue(nPos))
					UNDO_HOLDING = true;
				
			} else if(drag_type == TRANSFORM_HANDLE.rotate) {
				var aa = point_direction(rot_anc_x, rot_anc_y, _mx, _my);
				var da = angle_difference(dragging_mx, aa);
				
				setHOTKEY("Transform", [Key(,MOD_KEY.shift), "Snap Angle"], [Key(,MOD_KEY.ctrl), "Round Angle"]);
				
				_rot = dragging_sx - da;
				if(key_mod_press(KCONTROL)) _rot = round(_rot);
				if(key_mod_press(SHIFT))    _rot = value_snap(_rot, 15);
				
				if(inputs[_rotInd].setValue(_rot))
					UNDO_HOLDING = true;
					
			} else if(drag_type == TRANSFORM_HANDLE.scale) {
				var mdx = dragging_sx + (_mx - dragging_mx) - dragging_cx;
				var mdy = dragging_sy + (_my - dragging_my) - dragging_cy;
				
				var _p = point_rotate(mdx, mdy, 0, 0, -_rot);
				var nsca = [ _sca[0], _sca[1] ];
				
				nsca[0] = _p[0] / _s;
				nsca[1] = _p[1] / _s;
				
				setHOTKEY("Transform", [Key(,MOD_KEY.shift), "Uniform Scale"]);
				
				if(key_mod_press(SHIFT)) {
					nsca[0] = min(nsca[0], nsca[1]);
					nsca[1] = min(nsca[0], nsca[1]);
				}
				
				if(inputs[_scaInd].setValue(nsca))
					UNDO_HOLDING = true;
			}
			
			if(mouse_lrelease()) {
				drag_type = -1;
				UNDO_HOLDING = false;
			}
		}
		
		var p0 = point_rotate(-_sca[0], -_sca[1],     0, 0, _rot);
		var pd0x = _x + (p0[0] + _pos[0]) * _s; 
		var pd0y = _y + (p0[1] + _pos[1]) * _s;
		
		var p1 = point_rotate( _sca[0], -_sca[1],     0, 0, _rot);
		var pd1x = _x + (p1[0] + _pos[0]) * _s; 
		var pd1y = _y + (p1[1] + _pos[1]) * _s;
		
		var p2 = point_rotate(-_sca[0],  _sca[1],     0, 0, _rot);
		var pd2x = _x + (p2[0] + _pos[0]) * _s; 
		var pd2y = _y + (p2[1] + _pos[1]) * _s;
		
		var p3 = point_rotate( _sca[0],  _sca[1],     0, 0, _rot);
		var pd3x = _x + (p3[0] + _pos[0]) * _s; 
		var pd3y = _y + (p3[1] + _pos[1]) * _s;
		
		var pr = point_rotate(       0, -_sca[1] - 24 / _s, 0, 0, _rot);
		var prx  = _x + (pr[0] + _pos[0]) * _s; 
		var pry  = _y + (pr[1] + _pos[1]) * _s;
		
		var prcx = (pd0x + pd1x) / 2;
		var prcy = (pd0y + pd1y) / 2;
		
		var psx = pd3x + lengthdir_x(16, _rot - 45);
		var psy = pd3y + lengthdir_y(16, _rot - 45);
		
		var hovering = -1;
		
		if(drag_type == -1) {
			if(point_in_rectangle_points(_mx, _my, pd0x, pd0y, pd1x, pd1y, pd2x, pd2y, pd3x, pd3y)) 
				hovering = TRANSFORM_HANDLE.move;
				
			if(point_in_circle(_mx, _my, prx, pry, 12)) 
				hovering = TRANSFORM_HANDLE.rotate;
				
			if(point_in_circle(_mx, _my, psx, psy, 12)) 
				hovering = TRANSFORM_HANDLE.scale;
		}
		
		draw_set_color(COLORS._main_accent);
		draw_line_width(pd0x, pd0y, pd1x, pd1y, hovering == TRANSFORM_HANDLE.move? TRANSFORM_HANDLE.scale : TRANSFORM_HANDLE.rotate);
		draw_line_width(pd0x, pd0y, pd2x, pd2y, hovering == TRANSFORM_HANDLE.move? TRANSFORM_HANDLE.scale : TRANSFORM_HANDLE.rotate);
		draw_line_width(pd3x, pd3y, pd1x, pd1y, hovering == TRANSFORM_HANDLE.move? TRANSFORM_HANDLE.scale : TRANSFORM_HANDLE.rotate);
		draw_line_width(pd3x, pd3y, pd2x, pd2y, hovering == TRANSFORM_HANDLE.move? TRANSFORM_HANDLE.scale : TRANSFORM_HANDLE.rotate);
		
		draw_line(prcx, prcy, prx, pry);
		draw_anchor(hovering == 1, prx, pry, ui(8), 1);
		
		draw_line(pd3x, pd3y, psx, psy);
		draw_anchor(hovering == 2, psx, psy, ui(8), 1);
		
		w_hovering = w_hovering || hovering != -1;
		if(hovering == -1) return;
		if(drag_type > -1) return;
		
		if(mouse_lpress(active)) {
			drag_type = hovering;
			
			if(hovering == TRANSFORM_HANDLE.move) {
				dragging_sx = _pos[0];
				dragging_sy = _pos[1];
				dragging_mx = _mx;
				dragging_my = _my;
				
			} else if(hovering == TRANSFORM_HANDLE.rotate) { //rot
				dragging_sx = _rot;
				rot_anc_x	= _x + _pos[0] * _s;
				rot_anc_y	= _y + _pos[1] * _s;
				dragging_mx = point_direction(rot_anc_x, rot_anc_y, _mx, _my);
				
			} else if(hovering == TRANSFORM_HANDLE.scale) { //sca
				dragging_sx = pd3x;
				dragging_sy = pd3y;
				dragging_cx	= _x + _pos[0] * _s;
				dragging_cy	= _y + _pos[1] * _s;
				dragging_mx	= _mx;
				dragging_my	= _my;
				
			}
		}
	}
#endregion

#region node function
	function node_get_id(node) { return node? node.node_id : noone; }
	function node_from_id(nid) { return nid != noone && ds_map_exists(PROJECT.nodeMap, nid)? PROJECT.nodeMap[? nid] : noone; }
	
	function nodeLoad(_data, scale = false, _group = noone) {
		INLINE
		if(!is_struct(_data)) return;
		
		var _x    = _data.x;
		var _y    = _data.y;
		var _type = _data.type;
		
		var _node = nodeBuild(_type, _x, _y, _group);
		if(_node) _node.deserialize(_data, scale);
		
		return _node;
	}
	
	function nodeCleanUp() {
		for (var i = 0, n = array_length(PROJECT.allNodes); i < n; i++) {
			var _node = PROJECT.allNodes[i];
			
			if(!is_struct(_node)) continue;
			_node.active = false;
			_node.cleanUp();
			delete _node;
		}
		
		ds_map_clear(APPEND_MAP);
	}
	
	function graphFocusNode(node, _moveView = true) {
		// PANEL_INSPECTOR.setInspecting(node);
		PANEL_GRAPH.focusNode(node);
		if(_moveView) PANEL_GRAPH.fullView(true);
	}
	
	function inspectorFocusProp(prop) {
		if(!is(prop, NodeValue)) return;
		
		graphFocusNode(prop.node);
		PANEL_INSPECTOR.highlightProp(prop);
	}
	
	function refreshNodeMap() {
		if(!ds_exists(PROJECT.nodeNameMap, ds_type_map)) return;
		ds_map_clear(PROJECT.nodeNameMap);
		
		for (var i = 0, n = array_length(PROJECT.allNodes); i < n; i++) {
			var node = PROJECT.allNodes[i];
			
			if(node.internalName != "") 
				PROJECT.nodeNameMap[? node.internalName] = node;
		}
	}
	
	function nodeGetData(str, project = PROJECT) {
		str = string_trim(str);
		var strs = string_split(str, ".");
		var _len = array_length(strs);
		
		switch(_len) {
			case 0 : return 0;
			
			case 1 : 
				var key = strs[0];
				var frm = project.animator.current_frame;
				var val = project.globalNode.getInputData(key, frm);
				return val;
			
			case 2 : 
				if(!has(PROJECT_VARIABLES, strs[0])) 
					return 0;
					
				var  cat = strs[0];
				var  fnc = strs[1];
				var _var = PROJECT_VARIABLES[$ cat];
				
				if(!has(_var, fnc)) { 
					log_warning("Node", $"Variable {fnc} not found."); 
					return 0; 
				}
				
				var val = _var[$ fnc][0];
				return is_callable(val)? val() : val;
				
			default :
				var key = strs[0];
				var typ = strs[1];
				var jun = strs[2];
				
				if(!ds_map_exists(project.nodeNameMap, key)) return 0;
			
				var node = project.nodeNameMap[? key];
				var map  = noone;
				
				switch(string_lower(typ)) {
					case "inputs"  : case "input"  : map = node.inputMap;  break;
					case "outputs" : case "output" : map = node.outputMap; break;
					default : return 0;
				}
				
				var _jkey = string_lower(jun);
				var _junc = struct_try_get(map, _jkey, noone);
				if(_junc == noone) { log_warning("Node", $"Junction {_jkey} not found."); return 0; }
				
				return _junc.getValue();
		}
		
		return 0;
	}
	
	function nodeGetDataAnim(str, project = PROJECT) {
		str = string_trim(str);
		var strs = string_splice(str, ".");
		
		if(array_length(strs) == 0) return 0;
		if(array_length(strs) == 1) return EXPRESS_TREE_ANIM.none;
		
		if(has(PROJECT_VARIABLES, strs[0])) {
			var _str_var = PROJECT_VARIABLES[$ strs[0]];
			if(!has(_str_var, strs[1])) return EXPRESS_TREE_ANIM.none;
			
			var val = _str_var[$ strs[1]][1];
			return val;
		} 
		
		if(array_length(strs) > 2) { 
			var key = strs[0];
			if(!ds_map_exists(project.nodeNameMap, key)) return EXPRESS_TREE_ANIM.none;
		
			var node = project.nodeNameMap[? key];
			var map  = noone;
			switch(string_lower(strs[1])) {
				case "inputs"  : case "input"  : map = node.inputMap;  break;
				case "outputs" : case "output" : map = node.outputMap; break;
				default : return EXPRESS_TREE_ANIM.none;
			}
			
			var _junc_key = string_lower(strs[2]);
			var _junc     = struct_try_get(map, _junc_key, noone);
			if(_junc == noone) return EXPRESS_TREE_ANIM.none;
			
			return _junc.is_anim * 2;
		}
		
		return EXPRESS_TREE_ANIM.none;
	}

	function create_preview_window(node) {
		if(node == noone) return;
		
		var preJ = array_safe_get(node.outputs, node.preview_channel, noone);
		if(preJ == noone) return;
		
		if(preJ.type == VALUE_TYPE.surface) {
			var win = new Panel_Preview_Window().setPreview(node, node.preview_channel, true);
			var dia = dialogPanelCall(win);
			dia.destroy_on_click_out = false;
			
		} else {
			var pan = dialogPanelCall(new Panel_Preview());
			pan.content.setNodePreview(node, true);
			pan.destroy_on_click_out = false;
		}
	}
#endregion