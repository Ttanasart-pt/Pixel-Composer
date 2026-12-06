#region Global
	enum _ANCHOR {
		  x,   y,
		c1x, c1y,
		c2x, c2y,
		
		ind,
		amount
	}
	
	FN_NODE_TOOL_INVOKE {
		hotkeyCustom("Node_Path", "Transform",           "T");
		hotkeyCustom("Node_Path", "Anchor add / remove", "A");
		hotkeyCustom("Node_Path", "Edit Control point",  "C");
		hotkeyCustom("Node_Path", "Draw path",           "B");
		hotkeyCustom("Node_Path", "Rectangle",           "N");
		hotkeyCustom("Node_Path", "Circle",              "M");
		hotkeyCustom("Node_Path", "Weight edit",         "W");
		
		hotkeyCustom("Node_Path", "Move Selection",      "G");
		hotkeyCustom("Node_Path", "Rotate Selection",    "R");
		hotkeyCustom("Node_Path", "Scale Selection",     "S");
	});
	
	function is_path(p) { return has(p, "getPointRatio"); }
	
	function path_tool_move(_node) : ToolObject() constructor {
		setNode(_node);
		activeKeyboard = false;
		
		origins = [];
		origin_x = 0;
		origin_y = 0;
		
		drag_pmx = undefined;
		drag_pmy = undefined;
		
		drag_axis = -1;
		
		static init = function() {
			activeKeyboard = false;
			
			KEYBOARD_STRING = "";
			KEYBOARD_NUMBER = undefined;
		}
		
		static initKeyboard = function() /*=>*/ {
			var _ancs = node.anchor_select;
			if(array_empty(_ancs)) { PANEL_PREVIEW.resetTool(); return; }
			
			activeKeyboard = true;
			
			drag_pmx = undefined;
			drag_pmy = undefined;
			
			drag_axis = -1;
			
			origins  = [];
			origin_x = 0;
			origin_y = 0;
			
			for( var i = 0, n = array_length(_ancs); i < n; i++ ) {
				var _p = node.inputs[node.input_fix_len + _ancs[i]].getValue();
				origins[i] = array_clone(_p);
				
				origin_x += _p[0];
				origin_y += _p[1];
			}
				
			origin_x /= n;
			origin_y /= n;
		}
		
		static drawOverlay  = function(hover, active, _x, _y, _s, _mx, _my) /*=>*/ {
			if(!activeKeyboard)  { PANEL_PREVIEW.resetTool(); return; }
			
			var _ancs = node.anchor_select;
			
			drag_pmx = drag_pmx == undefined? _mx : drag_pmx;
			drag_pmy = drag_pmy == undefined? _my : drag_pmy;
			
			var ox = _x + origin_x * _s;
			var oy = _y + origin_y * _s;
			
			var dx = (_mx - drag_pmx) / _s;
			var dy = (_my - drag_pmy) / _s;
			
			for( var i = 0, n = array_length(_ancs); i < n; i++ ) {
				var inp = node.inputs[node.input_fix_len + _ancs[i]];
				var val = inp.getValue();
				var ori = origins[i];
				
				val[0] = ori[0];
				val[1] = ori[1];
				
				if(drag_axis == -1) {
					val[0] = ori[0] + dx;
					val[1] = ori[1] + dy;
					
				} else {
					if(KEYBOARD_NUMBER == undefined) {
						if(drag_axis == 0) val[0] = ori[0] + dx;
						if(drag_axis == 1) val[1] = ori[1] + dy;
						
					} else {
						if(drag_axis == 0) val[0] = ori[0] + KEYBOARD_NUMBER;
						if(drag_axis == 1) val[1] = ori[1] + KEYBOARD_NUMBER;
					}
				}
				
				if(inp.setValue(val)) UNDO_HOLDING = true;
			}
			
			draw_set_color(COLORS._main_icon);
			switch(drag_axis) {
				case  0: draw_line_dashed( 0, oy, 9999, oy); break;
				case  1: draw_line_dashed(ox,  0, ox, 9999); break;
			}
			
			if(key_press(ord("X"))) {
				drag_axis = drag_axis == 0? -1 : 0;
				KEYBOARD_STRING = "";
			}
			
			if(key_press(ord("Y"))) {
				drag_axis = drag_axis == 1? -1 : 1;
				KEYBOARD_STRING = "";
			}
				
			if(mouse_lpress() || key_press(vk_enter)) {
				activeKeyboard = false;
				UNDO_HOLDING   = false;
				PANEL_PREVIEW.resetTool();
			}
			
			var _tooltipText = "Dragging";
			switch(drag_axis) {
				case 0 : _tooltipText += " X"; break;
				case 1 : _tooltipText += " Y"; break;
			}
			
			if(KEYBOARD_NUMBER != undefined) _tooltipText += $" [{KEYBOARD_NUMBER}]";
			PANEL_PREVIEW.setActionTooltip(_tooltipText);
			
		}
	}
	
	function path_tool_rotate(_node) : ToolObject() constructor {
		setNode(_node);
		activeKeyboard = false;
		
		origins = [];
		origin_x = 0;
		origin_y = 0;
		
		drag_pmx = undefined;
		drag_pmy = undefined;
		
		rotate_acc = 0;
		
		static init = function() {
			activeKeyboard = false;
			
			KEYBOARD_STRING = "";
			KEYBOARD_NUMBER = undefined;
		}
		
		static initKeyboard = function() /*=>*/ {
			var _ancs = node.anchor_select;
			if(array_empty(_ancs)) { PANEL_PREVIEW.resetTool(); return; }
			
			activeKeyboard = true;
			
			rotate_acc = 0;
			drag_pmx = undefined;
			drag_pmy = undefined;
			
			origins  = [];
			origin_x = 0;
			origin_y = 0;
			
			for( var i = 0, n = array_length(_ancs); i < n; i++ ) {
				var _p = node.inputs[node.input_fix_len + _ancs[i]].getValue();
				origins[i] = array_clone(_p);
				
				origin_x += _p[0];
				origin_y += _p[1];
			}
				
			origin_x /= n;
			origin_y /= n;
		}
		
		static drawOverlay  = function(hover, active, _x, _y, _s, _mx, _my) /*=>*/ {
			if(!activeKeyboard)  { PANEL_PREVIEW.resetTool(); return; }
			
			var _ancs = node.anchor_select;
			
			if(drag_pmx == undefined) drag_pmx = _mx;
			if(drag_pmy == undefined) drag_pmy = _my;
			
			var ox = _x + origin_x * _s;
			var oy = _y + origin_y * _s;
			
			var _d0 = point_direction(ox, oy, drag_pmx, drag_pmy);
			var _d1 = point_direction(ox, oy, _mx, _my);
			
			drag_pmx = _mx;
			drag_pmy = _my;
			
			rotate_acc += angle_difference(_d1, _d0);
			var rr = KEYBOARD_NUMBER ?? rotate_acc;
			
			for( var i = 0, n = array_length(_ancs); i < n; i++ ) {
				var inp = node.inputs[node.input_fix_len + _ancs[i]];
				var val = inp.getValue();
				var ori = origins[i];
				
				var dis = point_distance(  origin_x, origin_y, ori[0], ori[1] );
				var dir = point_direction( origin_x, origin_y, ori[0], ori[1] );
				
				var ds0 = point_distance(  0, 0, ori[2], ori[3] );
				var dr0 = point_direction( 0, 0, ori[2], ori[3] );
				
				var ds1 = point_distance(  0, 0, ori[4], ori[5] );
				var dr1 = point_direction( 0, 0, ori[4], ori[5] );
				
				val[0] = origin_x + lengthdir_x(dis, dir + rr);
				val[1] = origin_y + lengthdir_y(dis, dir + rr);
				
				val[2] = lengthdir_x(ds0, dr0 + rr);
				val[3] = lengthdir_y(ds0, dr0 + rr);
				
				val[4] = lengthdir_x(ds1, dr1 + rr);
				val[5] = lengthdir_y(ds1, dr1 + rr);
				
				if(inp.setValue(val)) UNDO_HOLDING = true;
			}
			
			draw_set_color(COLORS._main_icon);
			draw_line_dashed(ox, oy, _mx, _my);
			
			if(mouse_lpress() || key_press(vk_enter)) {
				activeKeyboard = false;
				UNDO_HOLDING   = false;
				PANEL_PREVIEW.resetTool();
			}
			
			var _tooltipText = "Rotating";
			
			if(KEYBOARD_NUMBER != undefined) _tooltipText += $" [{KEYBOARD_NUMBER}]";
			PANEL_PREVIEW.setActionTooltip(_tooltipText);
			
		}
	}
	
	function path_tool_scale(_node) : ToolObject() constructor {
		setNode(_node);
		activeKeyboard = false;
		
		origins = [];
		origin_x = 0;
		origin_y = 0;
		
		drag_pmx = undefined;
		drag_pmy = undefined;
		
		drag_axis = -1;
		
		static init = function() {
			activeKeyboard = false;
			
			KEYBOARD_STRING = "";
			KEYBOARD_NUMBER = undefined;
		}
		
		static initKeyboard = function() /*=>*/ {
			var _ancs = node.anchor_select;
			if(array_empty(_ancs)) { PANEL_PREVIEW.resetTool(); return; }
			
			activeKeyboard = true;
			
			rotate_acc = 0;
			drag_pmx = undefined;
			drag_pmy = undefined;
			
			drag_axis = -1;
			
			origins  = [];
			origin_x = 0;
			origin_y = 0;
			
			for( var i = 0, n = array_length(_ancs); i < n; i++ ) {
				var _p = node.inputs[node.input_fix_len + _ancs[i]].getValue();
				origins[i] = array_clone(_p);
				
				origin_x += _p[0];
				origin_y += _p[1];
			}
				
			origin_x /= n;
			origin_y /= n;
		}
		
		static drawOverlay  = function(hover, active, _x, _y, _s, _mx, _my) /*=>*/ {
			if(!activeKeyboard)  { PANEL_PREVIEW.resetTool(); return; }
			
			var _ancs = node.anchor_select;
			
			drag_pmx = drag_pmx == undefined? _mx : drag_pmx;
			drag_pmy = drag_pmy == undefined? _my : drag_pmy;
			
			var ox = _x + origin_x * _s;
			var oy = _y + origin_y * _s;
			
			var _ss = point_distance(_mx, _my, ox, oy) / point_distance(drag_pmx, drag_pmy, ox, oy);
			var _sc = KEYBOARD_NUMBER ?? _ss;
			
			for( var i = 0, n = array_length(_ancs); i < n; i++ ) {
				var inp = node.inputs[node.input_fix_len + _ancs[i]];
				var val = inp.getValue();
				var ori = origins[i];
				
				val[0] = ori[0];
				val[1] = ori[1];
				
				if(drag_axis == -1) {
					val[0] = origin_x + (ori[0] - origin_x) * _sc;
					val[1] = origin_y + (ori[1] - origin_y) * _sc;
					
					val[2] = ori[2] * _sc;
					val[3] = ori[3] * _sc;
					
					val[4] = ori[4] * _sc;
					val[5] = ori[5] * _sc;
					
				} else {
					if(drag_axis == 0) {
						val[0] = origin_x + (ori[0] - origin_x) * _sc;
						val[2] = ori[2] * _sc;
						val[4] = ori[4] * _sc;
					}
					
					if(drag_axis == 1) {
						val[1] = origin_y + (ori[1] - origin_y) * _sc;
						val[3] = ori[3] * _sc;
						val[5] = ori[5] * _sc;
					}
					
				}
				
				if(inp.setValue(val)) UNDO_HOLDING = true;
			}
			
			draw_set_color(COLORS._main_icon);
			switch(drag_axis) {
				case -1: draw_line_dashed(ox, oy, _mx, _my); break;
				case  0: draw_line_dashed( 0, oy, 9999, oy); break;
				case  1: draw_line_dashed(ox,  0, ox, 9999); break;
			}
			
			if(key_press(ord("X"))) {
				drag_axis = drag_axis == 0? -1 : 0;
				KEYBOARD_STRING = "";
			}
			
			if(key_press(ord("Y"))) {
				drag_axis = drag_axis == 1? -1 : 1;
				KEYBOARD_STRING = "";
			}
				
			if(mouse_lpress() || key_press(vk_enter)) {
				activeKeyboard = false;
				UNDO_HOLDING   = false;
				PANEL_PREVIEW.resetTool();
			}
			
			var _tooltipText = "Scaling";
			switch(drag_axis) {
				case 0 : _tooltipText += " X"; break;
				case 1 : _tooltipText += " Y"; break;
			}
			
			if(KEYBOARD_NUMBER != undefined) _tooltipText += $" [{KEYBOARD_NUMBER}]";
			PANEL_PREVIEW.setActionTooltip(_tooltipText);
			
		}
	}
#endregion

function Node_Path(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Path";
	preview_channel = 1;
	preview_select_surface = false;
	setDrawIcon();
	setDimension(96, 48);
	
	////- =Path
	newInput( 1, nodeValue_Bool( "Loop",         false )).rejectArray();
	newInput( 3, nodeValue_Bool( "Round Anchor", false )).rejectArray();
	
	////- =Sampling
	newInput( 0, nodeValue_Slider(  "Sample Path", 0 )).setTooltip("Sample position from path.");
	newInput( 2, nodeValue_EScroll( "Sample Mode", 0, ["Entire line", "Segment"])).rejectArray();
	// 4
	
	newOutput( 0, nodeValue_Output( "Position out", VALUE_TYPE.float,    [0,0] )).setVisible(false).setDisplay(VALUE_DISPLAY.vector);
	newOutput( 1, nodeValue_Output( "Path data",    VALUE_TYPE.pathnode, noone ));
	newOutput( 2, nodeValue_Output( "Anchors",      VALUE_TYPE.float,    []    )).setVisible(false).setArrayDepth(1);
	newOutput( 3, nodeValue_Output( "Weights",      VALUE_TYPE.float,    []    )).setVisible(false).setArrayDepth(1);
	
	input_display_list  = [
		[ "Path",     false ], 1, 3, 
		[ "Sampling", false ], 0, 2, 
		[ "Anchors",  false ], 
	];
	
	output_display_list = [ 1, 0, 2, 3 ];
	
	setDynamicInput(1, true, VALUE_TYPE.float, DYNA_INPUT_COND.none);
	
	////- Nodes
	
	#region ---- tool ----
		tool_transform    = new NodeTool( "Transform",           THEME.path_tools_transform   );
		tool_anchor_edit  = new NodeTool( "Anchor add / remove", THEME.path_tools_add         );
		tool_control_edit = new NodeTool( "Edit Control point",  THEME.path_tools_anchor      )
		tool_shape        = new NodeTool( [ "Line", "Curve", "Arc" ],    [ THEME.path_tools_line, THEME.path_tools_line_curve, THEME.path_tools_arc, ] );
		tool_rectangle    = new NodeTool( "Rectangle",           THEME.path_tools_rectangle   );
		tool_circle       = new NodeTool( ["Circle", "Circle Midpoint"], [ THEME.path_tools_circle, THEME.path_tools_circle_mid_point, ] );
		
		tool_weight_edit  = new NodeTool( "Weight edit",         THEME.path_tools_weight_edit );
		
		tool_pathDrawer = new NodeTool( "Draw path", THEME.path_tools_draw )	
			.addSetting("Smoothness", VALUE_TYPE.float,   function(val) /*=>*/ { tool_pathDrawer.attribute.thres = val; }, "thres", 4)
			.addSetting("Replace",    VALUE_TYPE.boolean, function(   ) /*=>*/ { tool_pathDrawer.attribute.create = !tool_pathDrawer.attribute.create; }, "create", true);
		
		tool_polygon = new NodeTool( "Polygon", THEME.path_tools_polygon   )
				.addSetting("Sides", VALUE_TYPE.float, function(val) /*=>*/ { tool_polygon.attribute.polygon_sides = max(3, round(val)); }, "polygon_sides", 3)
				.addSetting("Angle", VALUE_TYPE.float, function(val) /*=>*/ { tool_polygon.attribute.angle = val; }, "angle", 0)
		
		tool_sel_move   = new NodeTool( "Move Selection",      THEME.tools_2d_move   ).setVisible(false).setToolObject( new path_tool_move(self)   );
		tool_sel_rotate = new NodeTool( "Rotate Selection",    THEME.tools_2d_rotate ).setVisible(false).setToolObject( new path_tool_rotate(self) );
		tool_sel_scale  = new NodeTool( "Scale Selection",     THEME.tools_2d_scale  ).setVisible(false).setToolObject( new path_tool_scale(self)  );
		
		tools = [
			tool_transform,
			tool_anchor_edit,
			tool_control_edit,
			tool_pathDrawer, 
			tool_shape,
			tool_rectangle,
			tool_circle,
			tool_polygon,
			
			tool_weight_edit,
			-1, 
			tool_sel_move,
			tool_sel_rotate,
			tool_sel_scale,
		];
		
		tool_settings = [
			toolSetting( THEME.node_path_snap,          new checkBox(function() /*=>*/ { attributes.snap_point  = !attributes.snap_point; }),  
				"snap_point",    attributes, "Snap" ),
				
			toolSetting( THEME.node_path_control_snap,  new checkBox(function() /*=>*/ { attributes.snap_anchor = !attributes.snap_anchor; }), 
				"snap_anchor",   attributes, "Snap Controls" ),
				
			toolSetting( THEME.node_snap_distance,      textBox_Number(function(v) /*=>*/ { attributes.snap_distance = max(1, v); }),          
				"snap_distance", attributes, "Snap Distance" ),
				
		];
		
		tool_arc_radius   = 0;
		tool_arc_angle_st = 0;
		tool_arc_angle_rg = 0;
		tool_arc_angle_pr = 0;
		
		tool_curve_angle  = 0;
		tool_curve_x0     = 0;
		tool_curve_y0     = 0;
		tool_curve_x1     = 0;
		tool_curve_y1     = 0;
	#endregion
	
	#region ---- attributes ----
		attributes.display_name  = false;
		attributes.snap_point    = true;
		attributes.snap_anchor   = false;
		attributes.snap_distance = 8;
		attributes.weight        = [ [ 0, 1 ], [ 100, 1 ] ];
		
		array_push(attributeEditors, "Display");
		array_push(attributeEditors, Node_Attribute("Display name", function() /*=>*/ {return attributes.display_name},  function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("display_name")})}));
	#endregion
	
	#region ---- editor ----
		line_hover   = -1;
		weight_hover = -1;
		
		drag_point    = -1;
		drag_points   = [];
		drag_type     = 0;
		drag_point_mx = 0;
		drag_point_my = 0;
		drag_point_sx = 0;
		drag_point_sy = 0;
		drag_point_px = 0;
		drag_point_py = 0;
		drag_point_data = [];
		
		transform_type = 0;
		transform_data = [];
		transform_minx = 0; transform_miny = 0;
		transform_maxx = 0; transform_maxy = 0;
		transform_cx = 0;   transform_cy = 0;
		transform_sx = 0;   transform_sy = 0;
		transform_mx = 0;   transform_my = 0;
		
		weight_drag    = noone;
		weight_drag_v  = 0;
		weight_drag_sx = 0;
		weight_drag_sy = 0;
		weight_drag_mx = 0;
		weight_drag_my = 0;
		
		anchor_freeze     = 0;
		anchor_hovering   = undefined;
		anchor_focus      = undefined;
		anchor_select     = [];
		anchor_select_map = {};
		
		line_editing     = undefined;
		line_edit_mx     = 0;
		line_edit_my     = 0;
		line_edit_data   = [];
	#endregion
	
	#region ---- actions ----
		function convertTo3D() {
			var node = nodeBuild("Node_Path_3D", x + w + 32, y, group);
			node.inputs[1].setValue(inputs[1].getValue());
			node.inputs[3].setValue(inputs[3].getValue());
			
			for( var i = input_fix_len, n = array_length(inputs); i < n; i++ ) {
				var _anc = inputs[i].getValue();
				node.createNewInput(, _anc[0] / 10, _anc[1] / 10, 0, 
				                      _anc[2] / 10, _anc[3] / 10, 0, 
				                      _anc[4] / 10, _anc[5] / 10, 0, false);
			}
		}
		
		insp1button = button(function(fr) /*=>*/ {return convertTo3D()}).setTooltip(__txt("Convert to 3D"))
			.setIcon(s_node_path_3d).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
		
		static insp1show = function() /*=>*/ {return false};
	#endregion
	
	////- Anchor
	
	static resetDisplayList = function() {
		recordAction(ACTION_TYPE.var_modify, self, [ array_clone(input_display_list), "input_display_list" ]).setRef(self);
		
		input_display_list = array_clone(input_display_list_raw);
		
		for( var i = input_fix_len, n = array_length(inputs); i < n; i++ ) {
			array_push(input_display_list, i);
			inputs[i].name = $"Anchor {i - input_fix_len}";
		}
	}
	
	static newAnchor = function(_x=0, _y=0, _dxx=0, _dxy=0, _dyx=0, _dyy=0) { return [ _x, _y, _dxx, _dxy, _dyx, _dyy, 0 ]; }
	
	function createNewInput(index = array_length(inputs), _x = 0, _y = 0, _dxx = 0, _dxy = 0, _dyx = 0, _dyy = 0, rec = true) {
		var inAmo = array_length(inputs);
		
		var ancIn = newInput(index, nodeValue_Path_Anchor("Anchor", newAnchor())).setUnitSimple();
		    ancIn.setValue(newAnchor( _x, _y, _dxx, _dxy, _dyx, _dyy ));
		
		if(rec) {
			recordAction(ACTION_TYPE.array_insert, inputs, [ inputs[index], index, $"add path anchor point {index}" ]).setRef(self);
			resetDisplayList();
		}
		
		return ancIn;
	}
	
	////- Values
	
	static onValueUpdate = function(index = 0) {
		if(index != 2) return;
		
		var type = getInputData(2);	
		inputs[0].setDisplay(type == 0? VALUE_DISPLAY.slider : VALUE_DISPLAY._default);
	}
	
	////- Draw
	
	static selectClear = function() { anchor_select = []; }
	static selectAll   = function() { 
		anchor_select = array_create(array_length(inputs) - input_fix_len);
		for( var i = input_fix_len, n = array_length(inputs); i < n; i++ )
			anchor_select[i - input_fix_len] = i - input_fix_len;
	}
	
	static drawPreview = function(_x, _y, _s) {}
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _pth  = outputs[1].getValue();
		if(!is(_pth, _pathObject)) return;
		
		var snap_dist = attributes.snap_distance;
		var ansize = array_length(inputs) - input_fix_len;
		var edited = false;
		var panel  = _params[$ "panel"] ?? noone;
		
		var _currTool = PANEL_PREVIEW.tool_current;
		var _toolObj  = _currTool? _currTool.getToolObject() : noone;
		var _tooln    = getUsingToolName();
		
		var pos = outputs[0].getValue();
		var p/*:_ANCHOR*/;
		
		if(_currTool == noone) {
			draw_set_color(COLORS._main_accent);
			draw_circle(_x + pos[0] * _s, _y + pos[1] * _s, 4, false);
		}
		
		//////////////////////////////////////////////////////// EDITING ////////////////////////////////////////////////////////
		
		if(transform_type > 0) { // Transform All
			if(transform_type == 5) { // move
				var mx = _mx, my = _my;
				
				addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Snap Angle"]]);
				if(key_mod_press(SHIFT)) {
					var dirr = point_direction(transform_sx, transform_sy, _mx, _my) + 360;
					var diss = point_distance( transform_sx, transform_sy, _mx, _my);
					var ang  = round((dirr) / 45) * 45;
					mx = transform_sx + lengthdir_x(diss, ang);
					my = transform_sy + lengthdir_y(diss, ang);
				}
				
				var _dat;
				var dx = (mx - transform_mx) / _s;
				var dy = (my - transform_my) / _s;
				
				for( var i = input_fix_len; i < array_length(inputs); i++ ) {
					_dat = transform_data[i-input_fix_len];
					p    = array_clone(_dat);
					p[@_ANCHOR.x] += dx;
					p[@_ANCHOR.y] += dy;
					
					if(inputs[i].setValue(p))
						edited = true;
				}
				
			} else { // scale
				var dx = (_mx - transform_mx) / _s;
				var dy = (_my - transform_my) / _s;
				var _dat;
				
				var transform_minx_n = transform_minx;
				var transform_miny_n = transform_miny;
				var transform_maxx_n = transform_maxx;
				var transform_maxy_n = transform_maxy;
				
				var ox0 = transform_minx,   ox1 = transform_maxx;
				var oy0 = transform_miny,   oy1 = transform_maxy;
				
				var orx = ox1 - ox0;
				var ory = oy1 - oy0;
				
				switch(transform_type) {
					case 1 :
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Uniform Scale"], [key_get_name(0, MOD_KEY.alt), "From Middle"]]);
						if(key_mod_press(SHIFT)) {
							var ss = max(abs(((ox1) - (ox0 + dx)) / orx), abs(((oy1) - (oy0 + dy)) / ory));
							var sx = ox1 - orx * ss;
							var sy = oy1 - ory * ss;
							
							dx = sx - ox0;
							dy = sy - oy0;
						}
						
						transform_minx_n = ox0 + dx;
						transform_miny_n = oy0 + dy;
						
						if(key_mod_press(ALT)) {
							transform_maxx_n = ox1 - dx;
							transform_maxy_n = oy1 - dy;
						}
						break;
						
					case 2 :
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Uniform Scale"], [key_get_name(0, MOD_KEY.alt), "From Middle"]]);
						if(key_mod_press(SHIFT)) {
							var ss = max(abs(((ox1 + dx) - (ox0)) / orx), abs(((oy1) - (oy0 + dy)) / ory));
							var sx = ox0 + orx * ss;
							var sy = oy1 - ory * ss;
							
							dx = sx - ox1;
							dy = sy - oy0;
						}
					
						transform_maxx_n = ox1 + dx;
						transform_miny_n = oy0 + dy;
						
						if(key_mod_press(ALT)) {
							transform_minx_n = ox0 - dx;
							transform_maxy_n = oy1 - dy;
						}
						break;
						
					case 3 :
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Uniform Scale"], [key_get_name(0, MOD_KEY.alt), "From Middle"]]);
						if(key_mod_press(SHIFT)) {
							var ss = max(abs(((ox1) - (ox0 + dx)) / orx), abs(((oy1 + dy) - (oy0)) / ory));
							var sx = ox1 - orx * ss;
							var sy = oy0 + ory * ss;
							
							dx = sx - ox0;
							dy = sy - oy1;
						}
					
						transform_minx_n = ox0 + dx;
						transform_maxy_n = oy1 + dy;
						
						if(key_mod_press(ALT)) {
							transform_maxx_n = transform_maxx_n - dx;
							transform_miny_n = transform_miny_n - dy;
						}
						break;
						
					case 4 :
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Uniform Scale"], [key_get_name(0, MOD_KEY.alt), "From Middle"]]);
						if(key_mod_press(SHIFT)) {
							var ss = max(abs(((ox1 + dx) - (ox0)) / orx), abs(((oy1 + dy) - (oy0)) / ory));
							var sx = ox0 + orx * ss;
							var sy = oy0 + ory * ss;
							
							dx = sx - ox1;
							dy = sy - oy1;
						}
					
						transform_maxx_n = ox1 + dx;
						transform_maxy_n = oy1 + dy;
						
						if(key_mod_press(ALT)) {
							transform_minx_n = ox0 - dx;
							transform_miny_n = oy0 - dy;
						}
						break;
				}
				
				var nx0 = transform_minx_n, nx1 = transform_maxx_n;
				var ny0 = transform_miny_n, ny1 = transform_maxy_n;
				
				for( var i = input_fix_len; i < array_length(inputs); i++ ) {
					var d = transform_data[i-input_fix_len];
					var p = array_clone(d);
					
					var _p2 = p[0] + p[2];
					var _p3 = p[1] + p[3];
					var _p4 = p[0] + p[4];
					var _p5 = p[1] + p[5];
					
					p[0] = lerp(nx0, nx1, (d[0] - ox0) / orx);
					p[1] = lerp(ny0, ny1, (d[1] - oy0) / ory);
					
					_p2 = lerp(nx0, nx1, (_p2 - ox0) / orx);
					_p3 = lerp(ny0, ny1, (_p3 - oy0) / ory);
					_p4 = lerp(nx0, nx1, (_p4 - ox0) / orx);
					_p5 = lerp(ny0, ny1, (_p5 - oy0) / ory);
					
					p[2] = _p2 - p[0];
					p[3] = _p3 - p[1];
					p[4] = _p4 - p[0];
					p[5] = _p5 - p[1];
					
					if(inputs[i].setValue(p))
						edited = true;
				}
			}
			
			if(edited) UNDO_HOLDING = true;
			
			if(mouse_lrelease()) {
				transform_type = 0;
				UNDO_HOLDING   = false;
				RenderAll();
			}
			
		} else if(drag_point > -1) { 
			if(drag_type == 0 || drag_type == 1 || drag_type == -1) {
				var mmx = PANEL_PREVIEW.snapX(drag_point_sx + (_mx - drag_point_mx) / _s);
				var mmy = PANEL_PREVIEW.snapY(drag_point_sy + (_my - drag_point_my) / _s);
				
				draw_set_color(COLORS._main_icon);
				if(attributes.snap_point && (drag_type == 0 || attributes.snap_anchor))
				for( var i = 0, n = array_length(_pth.anchors); i < n; i++ ) {
					if(drag_point == i && drag_type == 0) continue;
					if(has(anchor_select_map, i)) continue;
					
					var _a  = _pth.anchors[i];
					var _ax = _a[0];
					var _ay = _a[1];
					
					if(abs(_ax - mmx) < snap_dist / _s) { 
						mmx = _ax; draw_line(_x + _ax * _s, _y + _ay * _s, _x + mmx * _s, _y + mmy * _s);
					}
						
					if(abs(_ay - mmy) < snap_dist / _s) { 
						mmy = _ay; draw_line(_x + _ax * _s, _y + _ay * _s, _x + mmx * _s, _y + mmy * _s);
					}
					
				}
				
				addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.ctrl), "Round Position"], [key_get_name(0, MOD_KEY.shift), "Snap Axis"]]);
				
				var inp = inputs[input_fix_len + drag_point];
				var rnd = key_mod_press(KCONTROL);
				
				var onc = drag_point_data[input_fix_len + drag_point];
				var anc = array_clone(inp.getValue());
				
				var dx = mmx - (drag_point_mx - _x) / _s;
				var dy = mmy - (drag_point_my - _y) / _s;
					
				if(key_mod_press(SHIFT)) {
					if(abs(dx) > abs(dy)) {
						mmy = drag_point_sy; dy = 0;
						draw_line(0, _y + mmy * _s, WIN_W, _y + mmy * _s);
						
					} else {
						mmx = drag_point_sx; dx = 0;
						draw_line(_x + mmx * _s, 0, _x + mmx * _s, WIN_H);
						
					}
					
				}
				
				if(drag_type == 0) { // Drag anchor point
					anc[0] = rnd? round(mmx) : mmx;
					anc[1] = rnd? round(mmy) : mmy;
					
					for( var i = 0, n = array_length(anchor_select); i < n; i++ ) {
						var _a = anchor_select[i];
						if(_a == drag_point) continue;
						if(input_fix_len + _a >= array_length(inputs)) break;
						
						var _inp = inputs[input_fix_len + _a];
						var _onc = drag_point_data[input_fix_len + _a];
						var _anc = array_clone(_inp.getValue());
						
						_anc[0] = _onc[0] + dx;
						_anc[1] = _onc[1] + dy;
						
						if(_inp.setValue(_anc)) edited = true;
					}
			
				} else if(drag_type ==  1) { //drag control 1
					anc[2] = mmx - anc[0];
					anc[3] = mmy - anc[1];
					
					if(anc[6] == 0) {
						anc[4] = -anc[2];
						anc[5] = -anc[3];
						
					} else if(anc[6] == 1) {
						var _dir = point_direction( 0, 0, anc[2], anc[3] );
						var _dis = point_distance(  0, 0, anc[4], anc[5] );
						
						anc[4] = lengthdir_x(_dis, _dir + 180);
						anc[5] = lengthdir_y(_dis, _dir + 180);
					}
					
					if(rnd) {
						anc[2] = round(anc[2]);
						anc[3] = round(anc[3]);
						
						if(anc[6] < 2) {
							anc[4] = round(anc[4]);
							anc[5] = round(anc[5]);
						}
					}
					
				} else if(drag_type == -1) { //drag control 2
					anc[4] = mmx - anc[0];
					anc[5] = mmy - anc[1];
					
					if(anc[6] == 0) {
						anc[2] = -anc[4];
						anc[3] = -anc[5];
						
					} else if(anc[6] == 1) {
						var _dir = point_direction( 0, 0, anc[4], anc[5] );
						var _dis = point_distance(  0, 0, anc[2], anc[3] );
						
						anc[2] = lengthdir_x(_dis, _dir + 180);
						anc[3] = lengthdir_y(_dis, _dir + 180);
					}
					
					if(rnd) {
						anc[4] = round(anc[4]);
						anc[5] = round(anc[5]);
						
						if(anc[6] < 2) {
							anc[2] = round(anc[2]);
							anc[3] = round(anc[3]);
						}
					}
				} 
				
				if(inp.setValue(anc)) edited = true;
				
				if(mouse_lrelease()) {
					drag_point   = -1;
					UNDO_HOLDING = false;
				}
			}
			
			if(drag_type == 2) {
				var ox, oy, nx, ny;
				var pxx = (_mx - _x) / _s;
				var pxy = (_my - _y) / _s;
				
				draw_set_color(COLORS._main_accent);
				for( var i = 0, n = array_length(drag_points); i < n; i++ ) {
					var _p/*:_ANCHOR*/ = drag_points[i];
					nx = _x + _p[_ANCHOR.x] * _s;
					ny = _y + _p[_ANCHOR.y] * _s;
					
					if(i) draw_line(ox, oy, nx, ny);
					
					ox = nx;
					oy = ny;
				}
				
				if(point_distance(drag_point_mx, drag_point_my, pxx, pxy) > 4 / _s) {
					array_push(drag_points, [ pxx, pxy ]);
					
					drag_point_mx = pxx;
					drag_point_my = pxy;
				}
				
				if(mouse_lrelease()) {
					var amo		= array_length(drag_points);
					var _p      = 0;
					var points	= [];
					var thres   = tool_pathDrawer.attribute.thres;
					var replace = tool_pathDrawer.attribute.create;
					var asize   = array_length(inputs) - input_fix_len;
					
					for( var i = 0; i < amo; i++ ) {
						var pT = drag_points[i];
						
						if(i == 0 || i == amo - 1) {
							array_push(points, i);
							continue;
						}
						
						var maxT = 0;
						var pF   = drag_points[_p];
						
						for( var j = _p; j < i; j++ ) {
							var pP = drag_points[j];
							maxT = max(maxT, distance_to_line(pP[0], pP[1], pF[0], pF[1], pT[0], pT[1]));
						}
						
						if(maxT >= thres) {
							array_push(points, i);
							_p = i;
						}
					}
					
					var amo = array_length(points);
					if(!replace) amo = min(amo, asize);
					
					var i   = 0;
					var anc = [];
					
					for( i = 0; i < amo; i++ ) {
						var  ind = replace? i : clamp(i / amo * array_length(points), 0, array_length(points) - 1);
						var _ind = points[ind];
						var _p   = drag_points[_ind];
						var dxx  = 0;
						var dxy  = 0;
						var dyx  = 0;
						var dyy  = 0;
						
						if(i > 0 && i < amo - 1) {
							var _p0/*:_ANCHOR*/ = drag_points[points[i - 1]];
							var _p1/*:_ANCHOR*/ = drag_points[points[i + 1]];
							
							var d0  = point_direction(_p0[_ANCHOR.x], _p0[_ANCHOR.y],  _p[_ANCHOR.x],  _p[_ANCHOR.y]);
							var d1  = point_direction( _p[_ANCHOR.x],  _p[_ANCHOR.y], _p1[_ANCHOR.x], _p1[_ANCHOR.y]);
							
							var dd  = d0 + angle_difference(d1, d0) / 2;
							var ds0 = point_distance(_p0[_ANCHOR.x], _p0[_ANCHOR.y],  _p[_ANCHOR.x],  _p[_ANCHOR.y]);
							var ds1 = point_distance( _p[_ANCHOR.x],  _p[_ANCHOR.y], _p1[_ANCHOR.x], _p1[_ANCHOR.y]);
							
							dxx = lengthdir_x(ds0 / 3, dd + 180);
							dxy = lengthdir_y(ds0 / 3, dd + 180);
							dyx = lengthdir_x(ds1 / 3, dd);
							dyy = lengthdir_y(ds1 / 3, dd);
						}
						
						anc = [ _p[_ANCHOR.x], _p[_ANCHOR.y], dxx, dxy, dyx, dyy ];
						if(input_fix_len + i >= array_length(inputs))
							createNewInput(, _p[_ANCHOR.x], _p[_ANCHOR.y], dxx, dxy, dyx, dyy);
						else 
							inputs[input_fix_len + i].setValue(anc);
					}
					
					if(!replace) {
						for(; i < asize; i++ )
							inputs[input_fix_len + i].setValue(anc);
					}
				}
				
				if(mouse_lrelease()) {
					drag_point   = -1;
					UNDO_HOLDING = false;
				}
				
			}
			
		} else if(weight_drag != noone) {
			var _mmx = weight_drag_sx + (_mx - weight_drag_mx);
			var _mmy = weight_drag_sy + (_my - weight_drag_my);
			
			var _wei = max(0, weight_drag_v + (_mx - weight_drag_mx) / _s);
			
			addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.ctrl), "Round Weight"]]);
			if(key_mod_press(KCONTROL)) _wei = round(_wei);
			
			// var _wei = point_distance(weight_drag_sx, weight_drag_sy, _mmx, _mmy) / _s;
			// if(key_mod_press(KCONTROL)) _wei = round(_wei);
			
			attributes.weight[weight_drag][1] = _wei;
			if(_pth.loop && weight_drag == 0) array_last(attributes.weight)[1] = _wei;
			
			setTOOLTIP(__txt("Weight") + $": {_wei}");
			_pth.updateLength();
			
			if(mouse_lrelease()) {
				weight_drag = noone;
				triggerRender();
				UNDO_HOLDING = false;
			}
		
		} else if(line_editing != undefined) {
			var _loop = getInputData(1);
			
			if(input_fix_len + line_editing + !_loop >= array_length(inputs)) {
				line_editing = undefined;
				UNDO_HOLDING = false;
				
			} else {
				var dx = (_mx - line_edit_mx) / _s;
				var dy = (_my - line_edit_my) / _s;
				
				var ai0 = line_editing;
				var ai1 = line_editing + 1;
				
				if(_loop) ai1 = ai1 % ansize;
				
				var i0 = inputs[input_fix_len + ai0];
				var i1 = inputs[input_fix_len + ai1];
				
				var a0/*:_ANCHOR*/ = line_edit_data[ai0];
				var a1/*:_ANCHOR*/ = line_edit_data[ai1];
				
				var n0 = [ a0[_ANCHOR.x], a0[_ANCHOR.y], a0[_ANCHOR.c1x], a0[_ANCHOR.c1y], a0[_ANCHOR.c2x], a0[_ANCHOR.c2y], a0[_ANCHOR.ind] ];
				var n1 = [ a1[_ANCHOR.x], a1[_ANCHOR.y], a1[_ANCHOR.c1x], a1[_ANCHOR.c1y], a1[_ANCHOR.c2x], a1[_ANCHOR.c2y], a1[_ANCHOR.ind] ];
				
				if(a0[_ANCHOR.c2x] == 0 && a0[_ANCHOR.c2y] == 0 && a1[_ANCHOR.c1x] == 0 && a1[_ANCHOR.c1y] == 0) {
					n0[0] = a0[0] + dx;
					n0[1] = a0[1] + dy;
					
					n1[0] = a1[0] + dx;
					n1[1] = a1[1] + dy;
					
				} else {
					n0[4] = a0[4] + dx;
					n0[5] = a0[5] + dy;
					
					n1[2] = a1[2] + dx;
					n1[3] = a1[3] + dy;
					
				}
				
				var e0 = i0.setValue(n0);
				var e1 = i1.setValue(n1);
				
				if(e0 || e1) UNDO_HOLDING = true;
				
				if(mouse_lrelease()) {
					line_editing = undefined;
					UNDO_HOLDING = false;
				}
			}
		}
		
		/////////////////////////////////////////////////////// DRAW PATH ///////////////////////////////////////////////////////
		
		var _line_hover   = -1;
		var _weight_hover = -1;
		var _closet_dist  = undefined;
		var _point_hover  = noone;
		var _point_ratio  = 0;
		
		var anchor_hover  = -1;
		var hover_type    = 0;
		var hovering      = false;
		
		var points = [];
		var _a0, _a1;
		
		var minx =  99999, miny =  99999;
		var maxx = -99999, maxy = -99999;
		
		draw_set_color(COLORS._main_icon);
		switch(_tooln) {
			case "Rectangle" :
			case "Circle" : 
			case "Polygon" : 
				if(drag_point > -1) { 
					var minx = min(_mx, drag_point_mx);
					var maxx = max(_mx, drag_point_mx);
					var miny = min(_my, drag_point_my);
					var maxy = max(_my, drag_point_my);
					
					addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Square Ratio"], [key_get_name(0, MOD_KEY.alt), "From Middle"]]);
					
					if(key_mod_press(ALT)) {
						var _ccx = drag_point_mx;
						var _ccy = drag_point_my;
						
						var _ww  = (maxx - minx) / 2;
						var _hh  = (maxy - miny) / 2;
						
						if(key_mod_press(SHIFT)) {
							var _n = max(_ww, _hh);
							_ww = _n;
							_hh = _n;
						}
						
						minx = _ccx - _ww;
						maxx = _ccx + _ww;
						
						miny = _ccy - _hh;
						maxy = _ccy + _hh;
						
						draw_set_alpha(0.75);
						draw_line(_ccx, 0, _ccx, WIN_H);
						draw_line(0, _ccy, WIN_W, _ccy);
						draw_set_alpha(1);
						
					} else if(key_mod_press(SHIFT)) {
						var _n = max(maxx - minx, maxy - miny);
						maxx = minx + _n;
						maxy = miny + _n;
					}
					
					draw_set_alpha(0.5);
					draw_line(minx, 0, minx, WIN_H);
					draw_line(0, miny, WIN_W, miny);
					
					draw_line(maxx, 0, maxx, WIN_H);
					draw_line(0, maxy, WIN_W, maxy);
					draw_set_alpha(1);
					
				} else {
					draw_set_alpha(0.5);
					draw_line(_mx, 0, _mx, WIN_H);
					draw_line(0, _my, WIN_W, _my);
					draw_set_alpha(1);
				}
				break;
				
			case "Circle Midpoint" : 
				if(drag_point > -1) { 
					var dist = point_distance(drag_point_mx, drag_point_my, _mx, _my) ;
					var dx = dist;
					var dy = dist;
					
					var minx = drag_point_mx - dx;
					var maxx = drag_point_mx + dx;
					var miny = drag_point_my - dy;
					var maxy = drag_point_my + dy;
					
					draw_set_alpha(0.5);
					draw_line(minx, 0, minx, WIN_H);
					draw_line(0, miny, WIN_W, miny);
					
					draw_line(maxx, 0, maxx, WIN_H);
					draw_line(0, maxy, WIN_W, maxy);
					draw_set_alpha(1);
					
				} else {
					draw_set_alpha(0.5);
					draw_line(_mx, 0, _mx, WIN_H);
					draw_line(0, _my, WIN_W, _my);
					draw_set_alpha(1);
				}
				break;
			
			case "Arc" : 
				if(drag_point == 0) {
					draw_set_alpha(.75);
					draw_circle_prec(drag_point_mx, drag_point_my, tool_arc_radius, true);
					draw_set_alpha(1);
					
					var rx = drag_point_mx + lengthdir_x(tool_arc_radius, tool_arc_angle_st);
					var ry = drag_point_my + lengthdir_y(tool_arc_radius, tool_arc_angle_st);
					
					draw_set_color(COLORS._main_icon_light);
					draw_line(drag_point_mx, drag_point_my, rx, ry);
					draw_circle_prec(rx, ry, ui(4), false);
					
				} else if(drag_point == 1) {
					draw_set_alpha(.75);
					draw_circle_prec(drag_point_mx, drag_point_my, tool_arc_radius, true);
					draw_set_alpha(1);
					
					var rx = drag_point_mx + lengthdir_x(tool_arc_radius, tool_arc_angle_st);
					var ry = drag_point_my + lengthdir_y(tool_arc_radius, tool_arc_angle_st);
					
					draw_set_color(COLORS._main_icon);
					draw_line(drag_point_mx, drag_point_my, rx, ry);
					draw_circle_prec(rx, ry, ui(4), false);
					
					var rx = drag_point_mx + lengthdir_x(tool_arc_radius, tool_arc_angle_st + tool_arc_angle_rg);
					var ry = drag_point_my + lengthdir_y(tool_arc_radius, tool_arc_angle_st + tool_arc_angle_rg);
					
					draw_set_color(COLORS._main_icon_light);
					draw_line(drag_point_mx, drag_point_my, rx, ry);
					draw_circle_prec(rx, ry, ui(4), false);
					
				} else {
					draw_set_alpha(0.5);
					draw_line(_mx, 0, _mx, WIN_H);
					draw_line(0, _my, WIN_W, _my);
					draw_set_alpha(1);
				}
				break;
				
			case "Line" : 
			case "Curve" : 
				if(drag_point == -1 && drag_point == 0) {
					draw_set_alpha(0.5);
					draw_line(_mx, 0, _mx, WIN_H);
					draw_line(0, _my, WIN_W, _my);
					draw_set_alpha(1);
				}
				break;
		}
				
		if(!array_empty(_pth.anchors)) {
			draw_set_color(_tooln == "Transform"? COLORS._main_icon : COLORS._main_accent);
			
			var line_hovable = _tooln == "" || _tooln == "Anchor add / remove";
			
			var draw_w = _tooln == "Weight edit";
			var _ox = 0, _oy = 0, _ow = 0;
			var _nx = 0, _ny = 0, _nw = 0;
			
			var _ow1x = 0, _ow1y = 0, _ow2x = 0, _ow2y = 0;
			var _nw1x = 0, _nw1y = 0, _nw2x = 0, _nw2y = 0;
			
			// Draw Path
			for( var i = 0, n = array_length(_pth.segments); i < n; i++ ) {
				var _seg = _pth.segments[i];
				var  p  = 0;
				
				var _amo   = array_length(_seg);
				var _rat_s = _pth.lengthRatio[i];
				var _rat_e = _pth.lengthRatio[i + 1];
				var _wdir  = point_direction(_seg[0], _seg[1], _seg[2], _seg[3]);
				
				for( var j = 0; j < _amo; j += 2 ) {
					_nx = _x + _seg[j + 0] * _s;
					_ny = _y + _seg[j + 1] * _s;
					
					minx = min(minx, _nx); maxx = max(maxx, _nx);
					miny = min(miny, _ny); maxy = max(maxy, _ny);
					
					var _rat = round(lerp(_rat_s, _rat_e, j / _amo) * 100);
					
					if(draw_w) {
						_nw = array_safe_get_fast(_pth.weightRatio, _rat);
						
						if(j) _wdir = point_direction(_ox, _oy, _nx, _ny);
						_nw1x = _nx + lengthdir_x(_nw, _wdir + 90);
						_nw1y = _ny + lengthdir_y(_nw, _wdir + 90);
						_nw2x = _nx + lengthdir_x(_nw, _wdir - 90);
						_nw2y = _ny + lengthdir_y(_nw, _wdir - 90);
						
						if(i == 0 && j == 0) {
							draw_set_color(COLORS._main_icon);
							draw_line(_nx, _ny, _nw1x, _nw1y);
							draw_line(_nx, _ny, _nw2x, _nw2y);
						}
					}
					
					if(i || j) {
						if(hover) {
							var _p = point_to_line(_mx, _my, _ox, _oy, _nx, _ny);
							var _d = point_distance(_mx, _my, _p[0], _p[1]);
							
							if(_d < ui(16) && (_closet_dist == undefined || _d < _closet_dist)) {
								_closet_dist = _d;
								_point_hover = _p;
								_point_ratio = _rat;
								
							} 
							
							if(line_hovable && _d < ui(8)) _line_hover = i;
						}
						
						if(draw_w) {
							draw_set_color(COLORS._main_accent);
							draw_line(_ox, _oy, _nx, _ny);
							
							draw_set_color(COLORS._main_icon);
							draw_line(_ow1x, _ow1y, _nw1x, _nw1y);
							draw_line(_ow2x, _ow2y, _nw2x, _nw2y);
							
							if(i == n - 1 && j + 2 >= _amo) {
								draw_set_color(COLORS._main_icon);
								draw_line(_nx, _ny, _nw1x, _nw1y);
								draw_line(_nx, _ny, _nw2x, _nw2y);
							}
							
						} else {
							var lHov = line_hover == i || anchor_hovering == i || anchor_hovering == i+1;
							draw_line_width(_ox, _oy, _nx, _ny, ui(1) + lHov * ui(2));
						}
					}
					
					_ox = _nx;
					_oy = _ny;
					
					_ow   = _nw;
					_ow1x = _nw1x;
					_ow1y = _nw1y;
					_ow2x = _nw2x;
					_ow2y = _nw2y;
				}
			}
			
			var _showAnchor = hover != -1;
			switch(_tooln) {
				case "Transform" : 
				case "Weight edit" : 
					_showAnchor = false;
					break;
			}
			
			var _anAmo = min(array_length(_pth.anchors), array_length(inputs) - input_fix_len);
			
			if(_showAnchor)
			for(var i = 0, n = _anAmo; i < n; i++) { // Draw Anchor
				var _a   = _pth.anchors[i];
				var xx   = _x + _a[0] * _s;
				var yy   = _y + _a[1] * _s;
				var cont = false;
				
				var _ax0 = 0;
				var _ay0 = 0;
				var _ax1 = 0;
				var _ay1 = 0;
				
				var _inp = inputs[input_fix_len + i];
				
				if(array_length(_a) < 6) continue;
				
				if(_a[2] != 0 || _a[3] != 0 || _a[4] != 0 || _a[5] != 0) {
					_ax0 = _x + (_a[0] + _a[2]) * _s;
					_ay0 = _y + (_a[1] + _a[3]) * _s;
					_ax1 = _x + (_a[0] + _a[4]) * _s;
					_ay1 = _y + (_a[1] + _a[5]) * _s;
					cont = true;
					
					draw_set_color(COLORS.node_path_overlay_control_line);
					draw_line(_ax0, _ay0, xx, yy);
					draw_line(_ax1, _ay1, xx, yy);
					
					draw_circle(_ax0, _ay0, ui(3), false);
					draw_circle(_ax1, _ay1, ui(3), false);
				}
				
				var _anHov = 0;
				draw_set_color(COLORS._main_accent);
				
				if(PANEL_INSPECTOR.prop_hover == _inp || PANEL_ANIMATION.value_hovering == _inp)
					_anHov = 1;
					
				if(drag_point == i) {
					_anHov = 1;
					
				} else if(hover && point_in_circle(_mx, _my, xx, yy, ui(8))) {
					_anHov       = 1;
					anchor_hover = i;
					hover_type   = 0;
					
				} else if(cont && hover && point_in_circle(_mx, _my, _ax0, _ay0, ui(8))) {
					draw_circle(_ax0, _ay0, ui(4), false);
					anchor_hover = i;
					hover_type   = 1;
					
				} else if(cont && hover && point_in_circle(_mx, _my, _ax1, _ay1, ui(8))) {
					draw_circle(_ax1, _ay1, ui(4), false);
					anchor_hover =  i;
					hover_type   = -1;
				}
				
				var _type = anchor_focus == i? 2 : 1;
				draw_anchor(_anHov, xx, yy, ui(PREVIEW_OVERLAY_RAD), _type);
				
				if(attributes.display_name || _anHov) {
					draw_set_text(f_p1, fa_left, fa_bottom, COLORS._main_accent);
					draw_text(xx + ui(4), yy - ui(4), _inp.name);
				}
				
			}
			
			if(_tooln == "Weight edit") {
				var _w  = attributes.weight;
				var _wd = ui(12);
				
				for( var i = 0, n = array_length(_w); i < n; i++ ) {
					var _wg   = _w[i];
					var _wrat = _wg[0];
					var _wp   = _pth.getPointDistance(_wrat / 100 * _pth.lengthTotal);
					
					var _wx = _x + _wp.x * _s;
					var _wy = _y + _wp.y * _s;
					var _pd = point_distance(_mx, _my, _wx, _wy);
					
					if(_pd < _wd) {
						setTOOLTIP(__txt("Weight") + $": {_wg[1]}");
						
						_weight_hover = i;
						_wd = _pd;
					}
					
					var _sel = weight_hover == i || weight_drag == i;
					draw_set_color(_sel? COLORS._main_accent : COLORS._main_icon_light);
					draw_circle(_wx, _wy, ui(_sel? 5 : 3), false);
					
				}
				
			}
		}
		
		if(hover == -1) return false;
		anchor_hovering = anchor_hover;
		line_hover      = _line_hover;
		weight_hover    = _weight_hover;
		anchor_focus    = undefined;
		
		if(anchor_hover > -1) _HIGHLIGHT_PROP = inputs[input_fix_len + anchor_hover];
		
		/////////////////////////////////////////////////////// TOOLS ///////////////////////////////////////////////////////
		
		if(_tooln == "Edit Control point") hovering = true;
		
		switch(_tooln) {
			case "Transform" :
				anchor_select = [];
				hovering      = true;
				
				var hov = 0;
					 if(hover && point_in_circle(_mx, _my, minx, miny, 8)) hov = 1;
				else if(hover && point_in_circle(_mx, _my, maxx, miny, 8)) hov = 2;
				else if(hover && point_in_circle(_mx, _my, minx, maxy, 8)) hov = 3;
				else if(hover && point_in_circle(_mx, _my, maxx, maxy, 8)) hov = 4;
				else if(hover && point_in_rectangle(_mx, _my, minx, miny, maxx, maxy)) hov = 5;
				
				draw_set_color(COLORS._main_accent);
				draw_rectangle_border(minx, miny, maxx, maxy, 1 + (hov == 5));
				
				draw_sprite_colored(THEME.anchor_selector, hov == 1, minx, miny);
				draw_sprite_colored(THEME.anchor_selector, hov == 2, maxx, miny);
				draw_sprite_colored(THEME.anchor_selector, hov == 3, minx, maxy);
				draw_sprite_colored(THEME.anchor_selector, hov == 4, maxx, maxy);
				
				if(hov && mouse_lpress(active)) {
					transform_type = hov;
					transform_minx = (minx - _x) / _s;	transform_maxx = (maxx - _x) / _s;
					transform_miny = (miny - _y) / _s;	transform_maxy = (maxy - _y) / _s;
					transform_mx   = _mx;				transform_my   = _my;
					transform_sx   = _mx;				transform_sy   = _my;
					
					transform_cx   = (transform_minx + transform_maxx) / 2; 
					transform_cy   = (transform_miny + transform_maxy) / 2;
					
					transform_data = [];
					for( var i = input_fix_len; i < array_length(inputs); i++ )
						transform_data[i - input_fix_len] = array_clone(inputs[i].getValue());
				}
				break;
				
			case "Anchor add / remove" :
				anchor_select = [];
				hovering      = true;
				if(drag_point > -1) break;
				
				if(anchor_hover != -1 && hover_type == 0) { //remove
					CURSOR_SPRITE = THEME.cursor_remove;
					
					if(mouse_lpress(active)) {
						var _indx = input_fix_len + anchor_hover;
						recordAction(ACTION_TYPE.array_delete, inputs, [ inputs[_indx], _indx, "remove path anchor point" ])
							.setRef(self);
						
						array_delete(inputs, _indx, 1);
						resetDisplayList();
						doUpdate();
					} 
					
				} else {
					CURSOR_SPRITE = THEME.cursor_add;
					var _mmx = _mx;
					var _mmy = _my;
					
					
					if(_line_hover == -1 && array_length(_pth.anchors)) {
						if(attributes.snap_point)
						for( var i = 0, n = array_length(_pth.anchors); i < n; i++ ) {
							var _a  = _pth.anchors[i];
							var _ax = _x + _a[0] * _s;
							var _ay = _y + _a[1] * _s;
							
							if(abs(_ax - _mmx) < snap_dist) { 
								_mmx = _ax; 
								draw_set_color(COLORS._main_icon);
								draw_line(_ax, _ay, _mmx, _mmy);
							}
								
							if(abs(_ay - _mmy) < snap_dist) { 
								_mmy = _ay; 
								draw_set_color(COLORS._main_icon);
								draw_line(_ax, _ay, _mmx, _mmy);
							}
							
						}
						
						var _focusAnc = array_last(_pth.anchors);
						anchor_focus  = array_length(_pth.anchors) - 1;
						
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Snap Angle"], [key_get_name(0, MOD_KEY.alt), "Add Before First"]]);
						
						if(key_mod_check(MOD_KEY.alt)) {
							_focusAnc    = array_first(_pth.anchors);
							anchor_focus = 0
						}
							
						var _fax = _x + _focusAnc[0] * _s;
						var _fay = _y + _focusAnc[1] * _s;
						
						if(key_mod_press(SHIFT)) {
							var _mdx = _mmx - _fax;
							var _mdy = _mmy - _fay;
							var _dirr = value_snap(point_direction(_fax, _fay, _mmx, _mmy), 45);
							var _diss = point_distance(_fax, _fay, _mmx, _mmy);
							
							_mmx = _fax + lengthdir_x(_diss, _dirr);
							_mmy = _fay + lengthdir_y(_diss, _dirr);
							
							draw_set_color(COLORS._main_icon);
							draw_line(_fax, _fay, _mmx, _mmy);
						}
					}
					
					var _msx = PANEL_PREVIEW.snapX((_mmx - _x) / _s);
					var _msy = PANEL_PREVIEW.snapY((_mmy - _y) / _s);
					
					if(mouse_lpress(active)) {
						var ind = array_length(inputs);
						var anc = createNewInput(, _msx, _msy, 0, 0, 0, 0, false);
						
						if(_line_hover == -1) {
							if(key_mod_check(MOD_KEY.alt)) {
								array_remove(inputs, anc);
								array_insert(inputs, input_fix_len, anc);
								drag_point = 0;
								ind        = input_fix_len;
								
							} else 
								drag_point = array_length(inputs) - input_fix_len - 1;
							
						} else {
							array_remove(inputs, anc);
							array_insert(inputs, input_fix_len + _line_hover + 1, anc);
							
							drag_point = _line_hover + 1;
							ind        = input_fix_len + _line_hover + 1;
						}
						
						recordAction(ACTION_TYPE.array_insert, inputs, [ inputs[ind], ind, $"add path anchor point {ind}" ])
							.setRef(self);
						resetDisplayList();
						UNDO_HOLDING = true;
						
						drag_type     = -1;
						drag_point_mx =  _mx;
						drag_point_my =  _my;
						drag_point_sx = _msx;
						drag_point_sy = _msy;
						
						drag_point_data = array_verify(drag_point_data, array_length(inputs));
						for( var i = input_fix_len, n = array_length(inputs); i < n; i++ )
							drag_point_data[i] = array_clone(inputs[i].getValue());
							
						RenderAll();
					}
				}
				
				break;
			
			case "Draw path" :
				hovering      = true;
				anchor_select = [];
				
				draw_sprite_ui_uniform(THEME.path_tools_draw, 0, _mx + 16, _my + 16);
				
				if(mouse_lpress(active)) {
					var replace = tool_pathDrawer.attribute.create;
					if(replace) {
						while(array_length(inputs) > input_fix_len)
							array_delete(inputs, input_fix_len, 1);
						resetDisplayList();
					}
					
					drag_point    = 0;
					drag_type     = 2;
					drag_points   = [ [ (_mx - _x) / _s, (_my - _y) / _s ] ];
					drag_point_mx = (_mx - _x) / _s;
					drag_point_my = (_my - _y) / _s;
				}
				break;
				
			case "Line" :
			case "Curve" :
				hovering      = true;
				anchor_select = [];
				CURSOR_SPRITE = THEME.cursor_add;
				
				if(drag_point == -1 && mouse_lpress(active)) {
					while(array_length(inputs) > input_fix_len)
						array_delete(inputs, input_fix_len, 1);
					resetDisplayList();
					
					drag_point    = 0;
					drag_type     = _tooln;
					drag_point_mx = _mx;
					drag_point_my = _my;
					inputs[1].setValue(false);
					
					repeat(2) createNewInput(, PANEL_PREVIEW.snapX((_mx - _x) / _s), PANEL_PREVIEW.snapY((_my - _y) / _s));
				}
				
				if(_tooln == "Line" && drag_point == 0) {
					var x0 = (drag_point_mx - _x) / _s;
					var y0 = (drag_point_my - _y) / _s;
					var x1 = (_mx - _x) / _s;
					var y1 = (_my - _y) / _s;
					
					edited = inputs[input_fix_len + 0].setValue(newAnchor( x0, y0, 0, 0, 0, 0 )) || edited;
					edited = inputs[input_fix_len + 1].setValue(newAnchor( x1, y1, 0, 0, 0, 0 )) || edited;
					
					if(mouse_lrelease()) {
						drag_point   = -1;
						UNDO_HOLDING = false;
					}
					
				}
				
				if(_tooln == "Curve") {
					if(drag_point == 0) {
						var x0 = (drag_point_mx - _x) / _s;
						var y0 = (drag_point_my - _y) / _s;
						var x1 = (_mx - _x) / _s;
						var y1 = (_my - _y) / _s;
							
						tool_curve_angle = point_direction(x0, y0, x1, y1);
						edited = inputs[input_fix_len + 0].setValue(newAnchor( x0, y0, 0, 0, 0, 0 )) || edited;
						edited = inputs[input_fix_len + 1].setValue(newAnchor( x1, y1, 0, 0, 0, 0 )) || edited;
						
						if(mouse_lrelease()) {
							tool_curve_x0 = x0;
							tool_curve_y0 = y0;
							tool_curve_x1 = x1;
							tool_curve_y1 = y1;
							
							drag_point_mx = _mx;
							drag_point_my = _my;
							drag_point    = 1;
						}
						
					} else if(drag_point == 1) {
						var len = point_distance(tool_curve_x0, tool_curve_y0, tool_curve_x1, tool_curve_y1) / 3;
						var mds = distance_to_line_angle_signed(_mx, _my, drag_point_mx, drag_point_my, tool_curve_angle) / _s;
						var acx = lengthdir_x(mds, tool_curve_angle + 90);
						var acy = lengthdir_y(mds, tool_curve_angle + 90);
						
						edited = inputs[input_fix_len + 0].setValue(newAnchor( tool_curve_x0, tool_curve_y0, -acx, -acy,  acx,  acy )) || edited;
						edited = inputs[input_fix_len + 1].setValue(newAnchor( tool_curve_x1, tool_curve_y1,  acx,  acy, -acx, -acy )) || edited;
						
						if(mouse_lrelease()) {
							drag_point   = -1;
							UNDO_HOLDING = false;
						}
						
					}
					
				}
				break;
				
			case "Arc" : 
				hovering      = true;
				anchor_select = [];
				CURSOR_SPRITE = THEME.cursor_add;
				
				if(drag_point == -1 && mouse_lpress(active)) {
					while(array_length(inputs) > input_fix_len)
						array_delete(inputs, input_fix_len, 1);
					resetDisplayList();
					
					drag_point    = 0;
					drag_type     = _tooln;
					drag_point_mx = _mx;
					drag_point_my = _my;
					inputs[1].setValue(false);
				}
				
				if(drag_point == 0) {
					tool_arc_radius   = point_distance(  drag_point_mx, drag_point_my, _mx, _my );
					tool_arc_angle_st = point_direction( drag_point_mx, drag_point_my, _mx, _my );
					tool_arc_angle_rg = 0;
					tool_arc_angle_pr = undefined;
					
					if(mouse_lrelease())
						drag_point = 1;
					
				} else if(drag_point == 1) {
					var dd = point_direction(drag_point_mx, drag_point_my, _mx, _my);
					if(tool_arc_angle_pr != undefined)
						tool_arc_angle_rg += angle_difference(dd, tool_arc_angle_pr);
					tool_arc_angle_pr = dd;
					
					var _angSt = tool_arc_angle_st;
					var _angRg = tool_arc_angle_rg;
					
					if(tool_arc_angle_rg > 0)
						 _angSt = tool_arc_angle_st;
					else _angSt = tool_arc_angle_st + tool_arc_angle_rg;
					
					_angRg = abs(_angRg);
					var _stp = ceil(_angRg / 90);
					var _ast = _angRg / _stp;
					var _aas = tool_arc_radius / _s * lerp(.0, .5, sqr(dsin(abs(_ast))) );
					
					for( var i = 0; i <= _stp; i++ ) {
						var _ang = _angSt + i * _ast;
						var _ii  = input_fix_len + i;
						if(_ii >= array_length(inputs)) createNewInput();
						
						var _ax  = (drag_point_mx + lengthdir_x(tool_arc_radius, _ang) - _x) / _s;
						var _ay  = (drag_point_my + lengthdir_y(tool_arc_radius, _ang) - _y) / _s;
						
						var _adx = lengthdir_x(_aas, _ang - 90);
						var _ady = lengthdir_y(_aas, _ang - 90);
						
						edited = inputs[_ii].setValue(newAnchor( _ax, _ay, _adx, _ady, -_adx, -_ady)) || edited;
					}
					
					while(array_length(inputs) > input_fix_len + _stp + 1)
						array_delete(inputs, input_fix_len, 1);
					
					if(mouse_lrelease()) {
						drag_point   = -1;
						UNDO_HOLDING = false;
					}
				}
				break;
				
			case "Rectangle" : 
			case "Circle" :
			case "Circle Midpoint" :
				hovering      = true;
				anchor_select = [];
				CURSOR_SPRITE = THEME.cursor_add;
				
				if(mouse_lpress(active)) {
					while(array_length(inputs) > input_fix_len)
						array_delete(inputs, input_fix_len, 1);
					resetDisplayList();
					
					drag_point    = 0;
					drag_type     = _tooln;
					drag_point_mx = _mx;
					drag_point_my = _my;
					inputs[1].setValue(true);
					
					repeat(4) createNewInput(, PANEL_PREVIEW.snapX((_mx - _x) / _s), PANEL_PREVIEW.snapY((_my - _y) / _s));
				}
				
				if(drag_point == 0) {
					if(_tooln == "Circle Midpoint") {
						var dist = point_distance(drag_point_mx, drag_point_my, _mx, _my) / _s;
						var dx = dist;
						var dy = dist;
						
						var minx = (drag_point_mx - _x) / _s - dx;
						var maxx = (drag_point_mx - _x) / _s + dx;
						var miny = (drag_point_my - _y) / _s - dy;
						var maxy = (drag_point_my - _y) / _s + dy;
						
						minx = PANEL_PREVIEW.snapX(minx);
						maxx = PANEL_PREVIEW.snapX(maxx);
						miny = PANEL_PREVIEW.snapY(miny);
						maxy = PANEL_PREVIEW.snapY(maxy);
						
						var _cnx = (maxx + minx) / 2;
						var _cny = (maxy + miny) / 2;
						var _ccx = (maxx - minx) * 0.27614;
						var _ccy = (maxy - miny) * 0.27614;
						
						edited = inputs[input_fix_len + 0].setValue(newAnchor( _cnx, miny, -_ccx,     0,  _ccx,     0)) || edited;
						edited = inputs[input_fix_len + 1].setValue(newAnchor( maxx, _cny,     0, -_ccy,     0,  _ccy)) || edited;
						edited = inputs[input_fix_len + 2].setValue(newAnchor( _cnx, maxy,  _ccx,     0, -_ccx,     0)) || edited;
						edited = inputs[input_fix_len + 3].setValue(newAnchor( minx, _cny,     0,  _ccy,     0, -_ccy)) || edited;
						
					} else {
						var minx = min((_mx - _x) / _s, (drag_point_mx - _x) / _s);
						var maxx = max((_mx - _x) / _s, (drag_point_mx - _x) / _s);
						var miny = min((_my - _y) / _s, (drag_point_my - _y) / _s);
						var maxy = max((_my - _y) / _s, (drag_point_my - _y) / _s);
						
						minx = PANEL_PREVIEW.snapX(minx);
						maxx = PANEL_PREVIEW.snapX(maxx);
						miny = PANEL_PREVIEW.snapY(miny);
						maxy = PANEL_PREVIEW.snapY(maxy);
						
						if(key_mod_press(ALT)) {
							var _ccx = (drag_point_mx - _x) / _s;
							var _ccy = (drag_point_my - _y) / _s;
							
							var _ww  = (maxx - minx) / 2;
							var _hh  = (maxy - miny) / 2;
							
							if(key_mod_press(SHIFT)) {
								var _n = max(_ww, _hh);
								_ww = _n;
								_hh = _n;
							}
							
							minx = _ccx - _ww;
							maxx = _ccx + _ww;
							
							miny = _ccy - _hh;
							maxy = _ccy + _hh;
							
						} else if(key_mod_press(SHIFT)) {
							var _n = max(maxx - minx, maxy - miny);
							maxx = minx + _n;
							maxy = miny + _n;
						}
						
						if(_tooln == "Rectangle") {
							edited = inputs[input_fix_len + 0].setValue(newAnchor(minx, miny)) || edited;
							edited = inputs[input_fix_len + 1].setValue(newAnchor(maxx, miny)) || edited;
							edited = inputs[input_fix_len + 2].setValue(newAnchor(maxx, maxy)) || edited;
							edited = inputs[input_fix_len + 3].setValue(newAnchor(minx, maxy)) || edited;
							
						} else if(_tooln == "Circle") {
								
							var _cnx = (maxx + minx) / 2;
							var _cny = (maxy + miny) / 2;
							var _ccx = (maxx - minx) * 0.27614;
							var _ccy = (maxy - miny) * 0.27614;
							
							edited = inputs[input_fix_len + 0].setValue(newAnchor( _cnx, miny, -_ccx,     0,  _ccx,     0)) || edited;
							edited = inputs[input_fix_len + 1].setValue(newAnchor( maxx, _cny,     0, -_ccy,     0,  _ccy)) || edited;
							edited = inputs[input_fix_len + 2].setValue(newAnchor( _cnx, maxy,  _ccx,     0, -_ccx,     0)) || edited;
							edited = inputs[input_fix_len + 3].setValue(newAnchor( minx, _cny,     0,  _ccy,     0, -_ccy)) || edited;
							
						}
					}
					
					if(mouse_lrelease()) {
						drag_point   = -1;
						UNDO_HOLDING = false;
					}
					
				}
				break;
				
			case "Polygon":
				var _side = tool_polygon.attribute.polygon_sides;
				hovering      = true;
				anchor_select = [];
				CURSOR_SPRITE = THEME.cursor_add;
				
				if(mouse_lpress(active)) {
					while(array_length(inputs) > input_fix_len)
						array_delete(inputs, input_fix_len, 1);
					resetDisplayList();
					
					drag_point    = 0;
					drag_type     = _tooln;
					drag_point_mx = _mx;
					drag_point_my = _my;
					inputs[1].setValue(true);
					
					repeat(_side) createNewInput(, PANEL_PREVIEW.snapX((_mx - _x) / _s), PANEL_PREVIEW.snapY((_my - _y) / _s));
				}
				
				if(drag_point == 0) {
					var minx = min((_mx - _x) / _s, (drag_point_mx - _x) / _s);
					var maxx = max((_mx - _x) / _s, (drag_point_mx - _x) / _s);
					var miny = min((_my - _y) / _s, (drag_point_my - _y) / _s);
					var maxy = max((_my - _y) / _s, (drag_point_my - _y) / _s);
					
					minx = PANEL_PREVIEW.snapX(minx);
					maxx = PANEL_PREVIEW.snapX(maxx);
					miny = PANEL_PREVIEW.snapY(miny);
					maxy = PANEL_PREVIEW.snapY(maxy);
					
					if(key_mod_press(ALT)) {
						var _ccx = (drag_point_mx - _x) / _s;
						var _ccy = (drag_point_my - _y) / _s;
						
						var _ww  = (maxx - minx) / 2;
						var _hh  = (maxy - miny) / 2;
						
						if(key_mod_press(SHIFT)) {
							var _n = max(_ww, _hh);
							_ww = _n;
							_hh = _n;
						}
						
						minx = _ccx - _ww;
						maxx = _ccx + _ww;
						
						miny = _ccy - _hh;
						maxy = _ccy + _hh;
						
					} else if(key_mod_press(SHIFT)) {
						var _n = max(maxx - minx, maxy - miny);
						maxx = minx + _n;
						maxy = miny + _n;
					}
					
					var _anst = tool_polygon.attribute.angle;
					var ast = 360 / _side;
					
					var cx = (minx + maxx) / 2;
					var cy = (miny + maxy) / 2;
					var cw = (maxx - minx) / 2;
					var ch = (maxy - miny) / 2;
					
					var bminx =  infinity;
					var bmaxx = -infinity;
					var bminy =  infinity;
					var bmaxy = -infinity;
					
					for( var i = 0; i < _side; i++ ) {
						var aa = _anst + ast * i;
						var vx = cx + lengthdir_x(cw, aa);
						var vy = cy + lengthdir_y(ch, aa);
						
						bminx = min(bminx, vx);
						bmaxx = max(bmaxx, vx);
						bminy = min(bminy, vy);
						bmaxy = max(bmaxy, vy);
					}
					
					for( var i = 0; i < _side; i++ ) {
						var aa = _anst + ast * i;
						var vx = cx + lengthdir_x(cw, aa);
						var vy = cy + lengthdir_y(ch, aa);
						
						vx = lerp(minx, maxx, (vx - bminx) / (bmaxx - bminx));
						vy = lerp(miny, maxy, (vy - bminy) / (bmaxy - bminy));
						
						edited = inputs[input_fix_len + i].setValue(newAnchor(vx, vy)) || edited;
					}
					
					if(mouse_lrelease()) {
						drag_point   = -1;
						UNDO_HOLDING = false;
					}
					
				}
				break;
				
			case "Weight edit" : 
				hovering      = true;
					
				if(_point_hover != noone) {
					if(_weight_hover != -1) 
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Remove Weight Anchor"]]);
						
					if(_weight_hover == -1) {
						draw_set_color(COLORS._main_accent);
						draw_circle(_point_hover[0], _point_hover[1], 4, false);
						
					} else if(key_mod_press(SHIFT)) {
						CURSOR_SPRITE = THEME.cursor_remove;
						
						if(_weight_hover != -1 && mouse_lpress(active)) {
							if(_weight_hover == 0 || _weight_hover == array_length(attributes.weight) - 1) 
								attributes.weight[_weight_hover][0] = 1;
							else 
								array_delete(attributes.weight, _weight_hover, 1);
							triggerRender();
						}
						break;
					} 
					
					if(mouse_lpress(active)) {
						if(array_empty(attributes.weight)) attributes.weight = [ [ 0, 1 ], [ 100, 1 ] ];
						var _w = attributes.weight;
						
						if(_weight_hover != -1) {
							weight_drag = _weight_hover;
							
						} else {
							for( var i = 0, n = array_length(_w) - 1; i < n; i++ ) {
								if(_point_ratio > _w[i + 1][0]) continue;
								
								array_insert(_w, i + 1, [ _point_ratio, 1 ]);
								weight_drag = i + 1;
								break;
							}
						}
						
						weight_drag_v  = attributes.weight[weight_drag][1];
						weight_drag_sx = _point_hover[0];
						weight_drag_sy = _point_hover[1];
						weight_drag_mx = _mx;
						weight_drag_my = _my;
					}
					
				}
				break;
				
			default :
				if(anchor_hover != -1) {
					var _a/*:_ANCHOR*/ = array_clone(getInputData(input_fix_len + anchor_hover));
					
					if(hover_type == 0) addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Remove Anchor"]]);
					
					if(hover_type == 0 && _tooln == "Edit Control point") { // add / remove anchor point
						CURSOR_SPRITE = THEME.cursor_path_anchor;
						
						if(mouse_lpress(active)) {
							if(_a[_ANCHOR.c1x] != 0 || _a[_ANCHOR.c1y] != 0 || _a[_ANCHOR.c2x] != 0 || _a[_ANCHOR.c2y] != 0) {
								_a[@_ANCHOR.c1x] = 0;
								_a[@_ANCHOR.c1y] = 0;
								_a[@_ANCHOR.c2x] = 0;
								_a[@_ANCHOR.c2y] = 0;
								_a[@_ANCHOR.ind] = 0;
								inputs[input_fix_len + anchor_hover].setValue(_a);
								
							} else {
								_a[@_ANCHOR.c1x] = -8;
								_a[@_ANCHOR.c1y] = 0;
								_a[@_ANCHOR.c2x] = 8;
								_a[@_ANCHOR.c2y] = 0;	
								_a[@_ANCHOR.ind] = 0;
								
								drag_point    = anchor_hover;
								drag_type     = 1;
								drag_point_mx = _mx;
								drag_point_my = _my;
								drag_point_sx = _a[_ANCHOR.x];
								drag_point_sy = _a[_ANCHOR.y];
							}
							
							drag_point_data = array_verify(drag_point_data, array_length(inputs));
							for( var i = input_fix_len, n = array_length(inputs); i < n; i++ )
								drag_point_data[i] = array_clone(inputs[i].getValue());
						}
						
					} else if(hover_type == 0 && key_mod_press(SHIFT)) { // remove
						CURSOR_SPRITE = THEME.cursor_remove;
						
						if(mouse_lpress(active)) {
							var _indx = input_fix_len + anchor_hover;
							recordAction(ACTION_TYPE.array_delete, inputs, [ inputs[_indx], _indx, "remove path anchor point" ])
								.setRef(self);
							
							array_delete(inputs, _indx, 1);
							resetDisplayList();
							triggerRender();
						}
						
					} else {
						var _mode = 0;
						
						if(_tooln == "Edit Control point") {
							_mode = key_mod_press(SHIFT)? 2 : 1;
							
						} else {
							if(key_mod_press(SHIFT))
								_mode = key_mod_press(ALT)? 2 : 1;
						}
						
						var _spr = THEME.cursor_move;
						switch(_mode) {
							case 1 : _spr = THEME.cursor_path_anchor_unmirror; break;
							case 2 : _spr = THEME.cursor_path_anchor_detach;   break;
						}
						
						CURSOR_SPRITE = _spr;
						
						if(mouse_lpress(active)) {
							if(_mode != 0) {
								_a[@_ANCHOR.ind] = _mode;
								inputs[input_fix_len + anchor_hover].setValue(_a);
							}
								
							drag_point    = anchor_hover;
							drag_type     = hover_type;
							drag_point_sx = _a[_ANCHOR.x];
							drag_point_sy = _a[_ANCHOR.y];
							drag_point_mx = _mx;
							drag_point_my = _my;
							drag_point_px = PANEL_PREVIEW.snapX(drag_point_sx);
							drag_point_py = PANEL_PREVIEW.snapY(drag_point_sy);
							
							if(hover_type == 1) {
								drag_point_sx = _a[_ANCHOR.x] + _a[_ANCHOR.c1x];
								drag_point_sy = _a[_ANCHOR.y] + _a[_ANCHOR.c1y];	
								
							} else if(hover_type == -1) {
								drag_point_sx = _a[_ANCHOR.x] + _a[_ANCHOR.c2x];
								drag_point_sy = _a[_ANCHOR.y] + _a[_ANCHOR.c2y];
							} 
							
							drag_point_data = array_verify(drag_point_data, array_length(inputs));
							for( var i = input_fix_len, n = array_length(inputs); i < n; i++ )
								drag_point_data[i] = array_clone(inputs[i].getValue());
						}
					}
					
				} else if(_tooln != "Edit Control point" && line_hover != -1) {
					hovering = true;
					
					if(mouse_lpress(active)) {
						line_editing     = line_hover;
						line_edit_mx     = _mx;
						line_edit_my     = _my;
						line_edit_data   = array_clone(_pth.anchors);
					}
					
				}
				break;
		}
		
		if(edited) UNDO_HOLDING = true;
		var _show_selecting = isNotUsingTool();
			
		if(_toolObj != noone) {
			_toolObj.drawOverlay(hover, active, _x, _y, _s, _mx, _my);
			if(mouse_lclick()) anchor_freeze = 1;
			_show_selecting = true;
		}
		
		if(_show_selecting) {
			if(panel != noone && anchor_freeze == 0 && panel.selection_selecting && anchor_hover == -1) {
				var sx0 = panel.selection_x0;
				var sy0 = panel.selection_y0;
				var sx1 = panel.selection_x1;
				var sy1 = panel.selection_y1;
				
				anchor_select     = [];
				anchor_select_map = {};
				
				for( var i = 0, n = array_length(_pth.anchors); i < n; i++ ) {
					var _anc = _pth.anchors[i];
					
					if(point_in_rectangle(_anc[0], _anc[1], sx0, sy0, sx1, sy1)) {
						array_push(anchor_select, i);
						anchor_select_map[$ i] = 1;
					}
				}
				
			}
			
			if(mouse_lrelease()) 
				anchor_freeze = 0;
			
			for( var i = 0, n = array_length(anchor_select); i < n; i++ ) {
				var _a   = anchor_select[i];
				if(_a >= array_length(_pth.anchors)) continue;
				
				var _anc = _pth.anchors[_a];
				
				var ax = _x + _anc[0] * _s;
				var ay = _y + _anc[1] * _s;
				
				draw_anchor(0, ax, ay, ui(8), 2);
			}
			
			if(active && keyboard_delete()) {
				array_sort(anchor_select, false);
				for( var i = 0, n = array_length(anchor_select); i < n; i++ ) {
					var _indx = input_fix_len + anchor_select[i];
					array_delete(inputs, _indx, 1);
					resetDisplayList();
					triggerRender();
				}
				
				anchor_select     = [];
				anchor_select_map = {};
			}
		}
		
		return anchor_hover != -1 || hovering;
	}
	
	////- Path
	
	function _pathObject(_node) : Path(_node) constructor {
		loop = false;
		
		anchors		= [];
		lengths     = [];
		lengthAccs  = [];
		lengthTotal = 0;
		boundary    = new BoundingBox();
		weights     = [];
		__iacc      = 0;
		
		cached_pos  = {};
			
		_path_preview_surface = noone;
		 path_preview_surface = noone;
	
		static getLineCount		= function() /*=>*/ {return 1};
		static getSegmentCount	= function() /*=>*/ {return array_length(lengths)};
		static getBoundary		= function() /*=>*/ {return boundary};
		
		static getLength		= function() /*=>*/ {return lengthTotal};
		static getAccuLength	= function() /*=>*/ {return lengthAccs};
			
		static updateLength     = function() {
			boundary     = new BoundingBox();
			segments     = [];
			lengths      = [];
			lengthAccs   = [];
			lengthTotal  = 0;
			
			var _index  = 0;
			var sample  = PREFERENCES.path_resolution;
			var ansize  = array_length(anchors);
			if(ansize < 2) return;
			
			var con = loop? ansize : ansize - 1;
			
			for(var i = 0; i < con; i++) {
				var _a0 = anchors[(i + 0) % ansize];
				var _a1 = anchors[(i + 1) % ansize];
				
				var l = 0, _ox = 0, _oy = 0, _nx = 0, _ny = 0, p = 0;
				var sg = array_create((sample + 1) * 2);
				
				for(var j = 0; j <= sample; j++) {
					
					if(_a0[4] == 0 && _a0[5] == 0 && _a1[2] == 0 && _a1[3] == 0) {
						_nx = lerp(_a0[0], _a1[0], j / sample);
						_ny = lerp(_a0[1], _a1[1], j / sample);
						
					} else {
						_nx = eval_bezier_x(j / sample, _a0[0],  _a0[1], _a1[0],  _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
						_ny = eval_bezier_y(j / sample, _a0[0],  _a0[1], _a1[0],  _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
					}
					
					sg[j * 2 + 0] = _nx;
					sg[j * 2 + 1] = _ny;
					
					boundary.addPoint(_nx, _ny);
					if(j) l += point_distance(_nx, _ny, _ox, _oy);	
					
					_ox = _nx;
					_oy = _ny;
				}
				
				segments[i]   = sg;
				lengths[i]    = l;
				lengthTotal  += l;
				lengthAccs[i] = lengthTotal;
			}
			
			lengthRatio    = array_create(ansize + 1);
			lengthRatio[0] = 0;
			for( var i = 0; i < con; i++ )
				lengthRatio[i + 1] = lengthAccs[i] / lengthTotal;
			
			     if(array_empty(weights))       weightRatio = array_map(weightRatio, function(i) /*=>*/ {return 1});
			else if(array_length(weights) == 1) weightRatio = array_map(weightRatio, function(i) /*=>*/ {return weights[0][1]});
			else {
				var _wi   = 0;
				var _wamo = array_length(weights);
				var _amo  = 100;
				
				var _wf = weights[_wi + 0];
				var _wt = weights[_wi + 1];
				
				for( var i = 0; i <= _amo; i++ ) {
					if(i < _amo && i == _wt[0]) {
						_wi++;
						_wf = weights[(_wi + 0) % _wamo];
						_wt = weights[(_wi + 1) % _wamo];
					}
					
					weightRatio[i] = lerp(_wf[1], _wt[1], lerp_smooth((i - _wf[0]) / (_wt[0] - _wf[0])));
				}
			}
			
		}
		
		static updateThumbnail  = function() {
			var pad  = min(8, abs(boundary.maxx - boundary.minx) * 0.1, abs(boundary.maxy - boundary.miny) * 0.1);
			var minx = boundary.minx - pad, maxx = boundary.maxx + pad;
			var cx   = (minx + maxx) / 2;
			
			var miny = boundary.miny - pad, maxy = boundary.maxy + pad;
			var cy   = (miny + maxy) / 2;
			
			var rng  = max(maxx - minx, maxy - miny);
			
			var x0 = cx - rng / 2, x1 = cx + rng / 2;
			var y0 = cy - rng / 2, y1 = cy + rng / 2;
			
			var prev_s = 128;
			
			_path_preview_surface = surface_verify(_path_preview_surface, prev_s, prev_s);
			surface_set_target(_path_preview_surface);
				DRAW_CLEAR
				
				var ox, oy, nx, ny;
				draw_set_color(c_white);
				for (var i = 0, n = array_length(segments); i < n; i++) {
					var segment = segments[i];
					
					for (var j = 0, m = array_length(segment); j < m; j += 2) {
						nx = (segment[j + 0] - x0) / rng * prev_s;
						ny = (segment[j + 1] - y0) / rng * prev_s;
						
						if(j) draw_line_round(ox, oy, nx, ny, 4);
						
						ox = nx;
						oy = ny;
					}
				}
				
				draw_set_color(COLORS._main_accent);
				for (var i = 0, n = array_length(anchors); i < n; i++) {
					var _a0 = anchors[i];
					draw_circle((_a0[0] - x0) / rng * prev_s, (_a0[1] - y0) / rng * prev_s, 8, false);
				}
			surface_reset_target();
			
			path_preview_surface = surface_verify(path_preview_surface, prev_s, prev_s);
			surface_set_shader(path_preview_surface, sh_FXAA);
				shader_set_f("dimension",  prev_s, prev_s);
				shader_set_f("cornerDis",  0.5);
				shader_set_f("mixAmo",     1);
				
				draw_surface_safe(_path_preview_surface);
			surface_reset_shader();
		}
		
		static getPointDistance = function(_dis, _ind = 0, out = undefined) {
			if(!is(out, PathPoint)) out = new PathPoint(); else out.reset();
			if(array_empty(lengths)) return out;
			
			out.w = 1;
			if(_dis < 0) _dis = lengthTotal + _dis % lengthTotal;
			var _cKey  = _dis;
			
			if(struct_has(cached_pos, _cKey))
				return out.apply(cached_pos[$ _cKey]);
			
			if(loop && lengthTotal) _dis = safe_mod(_dis, lengthTotal, true);
			
			var ansize = array_length(anchors);
			if(ansize == 0) return out;
			
			var _a0, _a1;
			var i = 0;
			
			repeat(ansize) {
				var _l = array_safe_get(lengths, i, 0, ARRAY_OVERFLOW.clamp);
				if(_dis > _l) { _dis -= _l; i++; continue; }
				
				_a0 = anchors[i];
				_a1 = anchors[(i + 1) % ansize];
				
				var _t   = _l == 0? 0 : _dis / _l;
				var _rat = lerp(lengthRatio[i], lengthRatio[i + 1], _t) * 100;
				var _nw  = array_get_decimal(weightRatio, _rat);
				
				if(_a0[4] == 0 && _a0[5] == 0 && _a1[2] == 0 && _a1[3] == 0) {
					out.x = lerp(_a0[0], _a1[0], _t);
					out.y = lerp(_a0[1], _a1[1], _t);
					
				} else {
					out.x = eval_bezier_x(_t, _a0[0], _a0[1], _a1[0], _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
					out.y = eval_bezier_y(_t, _a0[0], _a0[1], _a1[0], _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
				}
				
				out.w = _nw;
				cached_pos[$ _cKey] = out.clone();
				return out;
			}
			
			return out;
		}
		static getPointRatio    = function(_rat, _ind = 0, out = undefined) {
			if(_rat < 0) _rat = 1 + frac(_rat);
			var pix = (loop? frac(_rat) : clamp(_rat, 0, 0.9999)) * lengthTotal;
			return getPointDistance(pix, _ind, out);
		}
		
		static getPointSegment  = function(_rat) {
			if(array_empty(lengths)) return new PathPoint();
			
			var ansize = array_length(anchors);
			
			if(_rat < 0) return new PathPoint(anchors[0][0], anchors[0][1]);
			
			_rat = safe_mod(_rat, ansize);
			var _i0 = clamp(floor(_rat), 0, ansize - 1);
			var _i1 = (_i0 + 1) % ansize;
			var _t  = frac(_rat);
			
			if(_i1 >= ansize && !loop) return new PathPoint(anchors[ansize - 1][0], anchors[ansize - 1][1]);
			
			var _a0 = anchors[_i0];
			var _a1 = anchors[_i1];
			var px, py;
			
			if(_a0[4] == 0 && _a0[5] == 0 && _a1[2] == 0 && _a1[3] == 0) {
				px = lerp(_a0[0], _a1[0], _t);
				py = lerp(_a0[1], _a1[1], _t);
			} else {
				px = eval_bezier_x(_t, _a0[0], _a0[1], _a1[0], _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
				py = eval_bezier_y(_t, _a0[0], _a0[1], _a1[0], _a1[1], _a0[0] + _a0[4], _a0[1] + _a0[5], _a1[0] + _a1[2], _a1[1] + _a1[3]);
			}
				
			return new PathPoint(px, py);
		}
	}
	
	////- Update
	
	static update = function(frame = CURRENT_FRAME) {
		var _rat = getInputData(0);
		var _lop = getInputData(1);
		var _typ = getInputData(2);
		var _rnd = getInputData(3);
		
		var _pth = outputs[1].getValue();
		if(!is(_pth, _pathObject)) _pth = new _pathObject(self);
		
		var _a = [];
		for(var i = input_fix_len; i < array_length(inputs); i++) {
			var _val = getInputData(i);
			var _anc = array_create(7, 0);
			
			for(var j = 0; j < 7; j++)
				_anc[j] = array_safe_get(_val, j);
				
			if(_rnd) {
				_anc[0] = round(_val[0]);
				_anc[1] = round(_val[1]);
			}
			
			array_push(_a, _anc);
		}
		
		_pth.loop    = _lop;
		_pth.anchors = _a;
		_pth.weights = attributes.weight;
		_pth.cached_pos  = {};
		
		_pth.updateLength();
		// _pth.updateThumbnail();
		
		outputs[2].setValue(_a);
		outputs[1].setValue(_pth);
		outputs[3].setValue(attributes.weight);
		
		if(is_array(_rat)) {
			var _out = array_create(array_length(_rat));
			
			for( var i = 0, n = array_length(_rat); i < n; i++ ) {
				if(_typ == 0)		_out[i] = _pth.getPointRatio(_rat[i]);
				else if(_typ == 1)	_out[i] = _pth.getPointSegment(_rat[i]);
			}
			
			outputs[0].setValue(_out);
			
		} else {
			var _out = [0, 0];
			
			if(_typ == 0)		_out = _pth.getPointRatio(_rat);
			else if(_typ == 1)	_out = _pth.getPointSegment(_rat);
			
			outputs[0].setValue(_out.toArray());
		}
		
	}
	
	static getPreviewBoundingBox = function() { 
		var _pth = outputs[0].getValue();
		return is(_pth, _pathObject)? new BBOX().fromBoundingBox(boundary) : new BBOX(); 
	}
	
	////- Serialize
	
	static preDeserialize = function() {
		if(CLONING) return;
		
		if(LOADING_VERSION < 1_20_07_6) {
			for( var i = input_fix_len, n = array_length(load_map.inputs); i < n; i++ ) {
				var _inp  = load_map.inputs[i];
				_inp.unit = 0;
			}
			
		}
	}
	
}