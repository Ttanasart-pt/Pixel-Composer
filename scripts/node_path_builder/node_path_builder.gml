function Node_Path_Builder(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Path Builder";
	preview_select_surface = false;
	setDimension(96, 48);
	setDrawIcon();
	
	////- =Path
	newInput( 1, nodeValue_Bool(  "Loop",     false ));
	newInput( 2, nodeValue_Bool(  "Curved",    true ));
	
	////- =Points
	newInput( 0, nodeValue_Float( "Point array", [] )).setVisible(true, true).setArrayDepth(2);
	// 3
	
	newOutput(0, nodeValue_Output("Path", VALUE_TYPE.pathnode, undefined ));
	
	input_display_list = [   
		[ "Path",   false ],  1,  2, 
		[ "Points", false ],  0, 
	]
	
	function createNewInput(index = array_length(inputs)) {
		newInput(index, nodeValue_Float( "Points", [] )).setVisible(true, true).setArrayDepth(2);
		
		array_push(input_display_list, index);
		postCreateNewInput(index);
		return inputs[index];
	} setDynamicInput(1, true, VALUE_TYPE.float);
	
	////- Tool
	
	tool_addP = new NodeTool( "Add Point", THEME.control_add );
	tool_subP = new NodeTool( "Remove Point", THEME.control_subtract );
	tools     = [ tool_addP, tool_subP ];
		
	point_editing    = undefined;
	point_editing_sx = 0;
	point_editing_sy = 0;
	point_editing_mx = 0;
	point_editing_my = 0;
	
	////- Path
	
	function __path_builder_path(_node) : Path(_node) constructor {
		#region ---- path ----
			path_loop    = false;
			path_amount  = 0;
			
			bezier       = false;
			anchors		 = [];
			segments     = [];
			lengths		 = [];
			lengthAccs	 = [];
			lengthTotal	 = 0;
			boundary     = new BoundingBox();
			
			lines = [];
			cached_pos = ds_map_create();
		#endregion
		
		static updateLength = function() {
			boundary    = array_create(path_amount);
			segments    = array_create(path_amount);
			lengths     = array_create(path_amount);
			lengthAccs  = array_create(path_amount);
			lengthTotal = array_create(path_amount);
			
			var sample  = PREFERENCES.path_resolution;
			
			for(var p = 0; p < path_amount; p++) {
				var _anchor = anchors[p];
				var ansize  = array_length(_anchor);
				if(ansize < 2) continue;
				
				var con = path_loop? ansize : ansize - 1;
				var _bb = new BoundingBox();
				
				for(var i = 0; i < con; i++) {
					var _a0 = _anchor[(i + 0) % ansize];
					var _a1 = _anchor[(i + 1) % ansize];
					
					var len = 0, _ox = 0, _oy = 0, _nx = 0, _ny = 0;
					var sg = array_create((sample + 1) * 2);
					
					for(var j = 0; j <= sample; j++) {
						var rat = j / sample;
						
						if(!bezier || (_a0[4] == 0 && _a0[5] == 0 && _a1[2] == 0 && _a1[3] == 0)) {
							_nx = lerp(_a0[0], _a1[0], rat);
							_ny = lerp(_a0[1], _a1[1], rat);
							
						} else {
							_nx = eval_bezier_x(rat, _a0[0],  _a0[1], _a1[0],  _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
							_ny = eval_bezier_y(rat, _a0[0],  _a0[1], _a1[0],  _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
						}
						
						sg[j * 2 + 0] = _nx;
						sg[j * 2 + 1] = _ny;
						
						_bb.addPoint(_nx, _ny);
						if(j) len += point_distance(_nx, _ny, _ox, _oy);	
						
						_ox = _nx;
						_oy = _ny;
					}
					
					boundary[p]      = _bb;
					segments[p][i]   = sg;
					lengths[p][i]    = len;
					lengthTotal[p]  += len;
					lengthAccs[p][i] = lengthTotal[p];
				}
			}
		}
		
		static getLineCount		= function()    /*=>*/ {return path_amount};
		static getSegmentCount	= function(i=0) /*=>*/ {return array_length(lengths[i])};
		static getBoundary		= function(i=0) /*=>*/ {return boundary[i]};
		
		static getLength		= function(i=0) /*=>*/ {return lengthTotal[i]};
		static getAccuLength	= function(i=0) /*=>*/ {return lengthAccs[i]};
		
		static getPointDistance = function(_dist, ind = 0, out = undefined) {
			if(!is(out, PathPoint)) out = new PathPoint(); else out.reset();
			
			var _cKey = $"{ind}, {string_format(_dist, 0, 6)}";
			if(ds_map_exists(cached_pos, _cKey))
				return out.apply(cached_pos[? _cKey]);
				
			if(path_loop) _dist = safe_mod(_dist, lengthTotal[ind], true);
			
			var _anchor = anchors[ind];
			var ansize  = array_length(_anchor);
			if(ansize == 0) return out;
			
			var _a0, _a1;
			var _len = lengths[ind];
			
			for(var i = 0; i < ansize; i++) {
				_a0 = _anchor[(i + 0) % ansize];
				_a1 = _anchor[(i + 1) % ansize];
				
				if(_dist > _len[i]) {
					_dist -= _len[i];
					continue;
				}
				
				var _t = _dist / _len[i];
				
				if(!bezier || (_a0[4] == 0 && _a0[5] == 0 && _a1[2] == 0 && _a1[3] == 0)) {
					out.x = lerp(_a0[0], _a1[0], _t);
					out.y = lerp(_a0[1], _a1[1], _t);
					
				} else {
					out.x = eval_bezier_x(_t, _a0[0], _a0[1], _a1[0], _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
					out.y = eval_bezier_y(_t, _a0[0], _a0[1], _a1[0], _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
				}
				
				cached_pos[? _cKey] = out.clone();
				return out;
			}
			
			return out;
		}
		
		static getPointRatio = function(_rat, ind = 0, out = undefined) {
			var pix = (path_loop? frac(_rat) : clamp(_rat, 0, 0.99)) * lengthTotal[ind];
			return getPointDistance(pix, ind, out);
		}
	}
	
	////- Update
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _outPath = outputs[0].getValue();
		if(!is(_outPath, __path_builder_path)) return;
		
		draw_set_color(COLORS._main_accent);
		for(var p = 0; p < _outPath.path_amount; p++)
		for( var i = 0, n = array_length(_outPath.segments[p]); i < n; i++ ) { 
			var _seg = _outPath.segments[p][i];
			var _ox  = 0, _oy = 0, _nx = 0, _ny = 0;
				
			for( var j = 0, m = array_length(_seg); j < m; j += 2 ) {
				_nx = _x + _seg[j + 0] * _s;
				_ny = _y + _seg[j + 1] * _s;
					
				if(j) draw_line_width(_ox, _oy, _nx, _ny, ui(1));
				
				_ox = _nx;
				_oy = _ny;
			}
		}
		
		if(inputs[0].value_from != noone) return w_hovering;
		
		var _points = inputs[0].getValue();
		var _d = array_get_depth(_points);
		if(_d != 2) return;
		
		var msx = (_mx - _x) / _s;
		var msy = (_my - _y) / _s;
		
		var hv = undefined;
		for( var i = 0, n = array_length(_points); i < n; i++ ) {
			var p  = _points[i];
			var px = _x + p[0] * _s;
			var py = _y + p[1] * _s;
			
			var hov = hover && point_in_circle(_mx, _my, px, py, ui(8));
			draw_anchor(hov, px, py);
			if(hov) {
				w_hovering = true;
				hv = i;
			}
		}
		
		var t = PANEL_PREVIEW.tool_current;
		if(t == tool_addP) {
			if(mouse_lpress(active)) {
				array_push(_points, [msx, msy]);
				inputs[0].setValue(_points);
				triggerRender();
			}
			
		} else if(t == tool_subP) {
			if(hv != undefined && mouse_lpress(active)) {
				array_delete(_points, hv, 1);
				inputs[0].setValue(_points);
				triggerRender();
			}
			
		} else {
			if(hv != undefined && mouse_lpress(active)) {
				var p  = _points[hv];
				
				point_editing    = hv;
				point_editing_sx = p[0];
				point_editing_sy = p[1];
				point_editing_mx = _mx;
				point_editing_my = _my;
			}
			
		}
		
		if(point_editing != undefined) {
			var dx = (_mx - point_editing_mx) / _s;
			var dy = (_my - point_editing_my) / _s;
			
			p = _points[point_editing];
			p[0] = point_editing_sx + dx;
			p[1] = point_editing_sy + dy;
			
			addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.ctrl), "Round Position"]]);
			if(key_mod_press(KCONTROL)) {
				p[0] = round(p[0]);
				p[1] = round(p[1]);
			}
			
			if(MOUSE_MOVED) triggerRender();
			
			if(mouse_lrelease()) {
				UNDO_HOLDING  = false;
				point_editing = undefined;
			}
		}
		
		return w_hovering;
	}
	
	static update = function() {
		#region data
			path_loop   = getInputData( 1);
			bezier      = getInputData( 2);
			
			var _anc    = getInputData( 0);
		#endregion
		
		var _outPath = outputs[0].getValue();
		if(!is(_outPath, __path_builder_path))
			_outPath = new __path_builder_path(self);
		outputs[0].setValue(_outPath);
		
		ds_map_clear(_outPath.cached_pos);
		_outPath.path_amount = 0;
		
		if(!is_array(_anc) || array_empty(_anc)) return;
		
		var _d = array_get_depth(_anc);
		switch(_d) {
			case 1  : // single point
				_anc = [_anc]; 
				for( var i = input_fix_len, n = array_length(inputs); i < n; i++ ) {
					var panc = getInputData(i);
					if(array_get_depth(panc) == 1)
						array_push(_anc, panc);
				}
				
				_anc = [_anc];
				break;
				
			case 2  : // point array
				_anc = [_anc]; 
				for( var i = input_fix_len, n = array_length(inputs); i < n; i++ ) {
					var panc = getInputData(i);
					if(array_get_depth(panc) == 2)
						array_push(_anc, panc);
				}
				
				break;
			
			case 3  : break;
			default : return;
		}
		
		_outPath.path_amount = array_length(_anc);
		_outPath.anchors     = array_create(_outPath.path_amount);
		
		if(bezier) {
			for (var i = 0, n = _outPath.path_amount; i < n; i++) {
				var _anchors = _anc[i];
				for (var j = 0, m = array_length(_anchors); j < m; j++)
					_outPath.anchors[i][j] = array_verify(_anchors[j], 7);
			}
			
		} else {
			for (var i = 0, n = _outPath.path_amount; i < n; i++) {
				var _anchors = _anc[i];
				for (var j = 0, m = array_length(_anchors); j < m; j++)
					_outPath.anchors[i][j] = array_verify(_anchors[j], 2);
			}
		}
		
		_outPath.updateLength();
	}
}