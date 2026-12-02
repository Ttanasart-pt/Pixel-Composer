#region Global
	global.node_shape_types = [ 
		    "Rectangle", "Diamond", "Trapezoid", "Parallelogram", "Quadrilateral", "Half", 
		-1, "Triangle", 
		-1, "Ellipse", "Arc", "Donut", "Crescent", "Disk Segment", "Pie", "Squircle", "Superellipse", 
		-1, "Regular Polygon", "Star", "Cross", "Rounded Cross",  "Shine", 
		-1, "Line", "Arrow", 
		-1, "Teardrop", "Leaf", "Heart", "Gear", 
	];
	
	global.Node_Shape_alias = array_merge(global.node_shape_types, [
		"square", 
		"circle", "ring", 
		"triangle", "pentagon", "hexagon",
	]);
	
	global.node_shape_types_map = {};
	global.node_shape_types_map[$ "Rectangle"]       = new scrollItem("Rectangle",       s_node_shape_rectangle     );
	global.node_shape_types_map[$ "Diamond"]         = new scrollItem("Diamond",         s_node_shape_diamond       );
	global.node_shape_types_map[$ "Trapezoid"]       = new scrollItem("Trapezoid",       s_node_shape_trapezoid     );
	global.node_shape_types_map[$ "Parallelogram"]   = new scrollItem("Parallelogram",   s_node_shape_paral         );
	global.node_shape_types_map[$ "Quadrilateral"]   = new scrollItem("Quadrilateral",   s_node_shape_quadrilateral );
	global.node_shape_types_map[$ "Half"]            = new scrollItem("Half",            s_node_shape_half          );
	
	global.node_shape_types_map[$ "Triangle"]        = new scrollItem("Triangle",        s_node_shape_triangle      );
	
	global.node_shape_types_map[$ "Ellipse"]         = new scrollItem("Ellipse",         s_node_shape_circle        );
	global.node_shape_types_map[$ "Arc"]             = new scrollItem("Arc",             s_node_shape_arc           );
	global.node_shape_types_map[$ "Donut"]           = new scrollItem("Donut",           s_node_shape_donut         );
	global.node_shape_types_map[$ "Crescent"]        = new scrollItem("Crescent",        s_node_shape_crescent      );
	global.node_shape_types_map[$ "Disk Segment"]    = new scrollItem("Disk Segment",    s_node_shape_disk_segment  );
	global.node_shape_types_map[$ "Pie"]             = new scrollItem("Pie",             s_node_shape_pie           );
	global.node_shape_types_map[$ "Squircle"]        = new scrollItem("Squircle",        s_node_shape_squircle      );
	global.node_shape_types_map[$ "Superellipse"]    = new scrollItem("Superellipse",    s_node_shape_superelli     );
	
	global.node_shape_types_map[$ "Regular Polygon"] = new scrollItem("Regular Polygon", s_node_shape_hexagon       );
	global.node_shape_types_map[$ "Star"]            = new scrollItem("Star",            s_node_shape_star          );
	global.node_shape_types_map[$ "Cross"]           = new scrollItem("Cross",           s_node_shape_cross         );
	global.node_shape_types_map[$ "Rounded Cross"]   = new scrollItem("Rounded Cross",   s_node_shape_cross_round   );
	global.node_shape_types_map[$ "Shine"]           = new scrollItem("Shine",           s_node_shape_shine         );
	
	global.node_shape_types_map[$ "Line"]            = new scrollItem("Line",            s_node_shape_line          );
	global.node_shape_types_map[$ "Arrow"]           = new scrollItem("Arrow",           s_node_shape_arrow         );
	
	global.node_shape_types_map[$ "Teardrop"]        = new scrollItem("Teardrop",        s_node_shape_teardrop      );
	global.node_shape_types_map[$ "Leaf"]            = new scrollItem("Leaf",            s_node_shape_leaf          );
	global.node_shape_types_map[$ "Heart"]           = new scrollItem("Heart",           s_node_shape_heart         );
	global.node_shape_types_map[$ "Gear"]            = new scrollItem("Gear",            s_node_shape_gear          );
	
	function Node_create_Shape(_x, _y, _group = noone, _param = {}) {
		var quer = _param[$ "query"]; var query = (is_struct(quer) && quer[$ "type"] == "alias"? quer[$ "value"] : "") ?? "";
		var node  = new Node_Shape(_x, _y, _group);
		var ind   = undefined;
		
		switch(query) {
			case "square" :   ind = "Rectangle" break;
			case "circle" :   ind = "Ellipse"   break;
			case "ring" :     ind = "Donut"     break;
			case "triangle" : ind = "Regular Polygon"; node.inputs[4].setValue(3); break;
			case "pentagon" : ind = "Regular Polygon"; node.inputs[4].setValue(5); break;
			case "hexagon" :  ind = "Regular Polygon"; node.inputs[4].setValue(6); break;
			
			default : ind = string_titlecase(query);
		}
		
		if(has(global.node_shape_types_map, ind)) 
			node.inputs[2].skipDefault().setValue(ind);
		
		return node;
	}
	
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Shape", "Shape > Rectangle",       "R", 0, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue("Rectangle");       });
		addHotkey("Node_Shape", "Shape > Ellipse",         "E", 0, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue("Ellipse");         });
		addHotkey("Node_Shape", "Shape > Regular Polygon", "P", 0, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue("Regular Polygon"); });
		addHotkey("Node_Shape", "Shape > Star",            "S", 0, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue("Star");            });
		addHotkey("Node_Shape", "Anti-aliasing > Toggle",  "A", 0, function() /*=>*/ { GRAPH_FOCUS var i=_n.inputs[ 6]; i.setValue(!i.getValue());        });
		addHotkey("Node_Shape", "Height Render > Toggle",  "H", 0, function() /*=>*/ { GRAPH_FOCUS var i=_n.inputs[12]; i.setValue(!i.getValue());        });
		addHotkey("Node_Shape", "Background > Toggle",     "B", 0, function() /*=>*/ { GRAPH_FOCUS var i=_n.inputs[ 1]; i.setValue(!i.getValue());        });
		
		addHotkey("Node_Shape", "Scale > Set",             KEY_GROUP.numeric, 0, function() /*=>*/ { 
			GRAPH_FOCUS_NUMBER 
			     if(keyboard_check(ord("S"))) { _n.inputs[ 4].setValue(round(KEYBOARD_NUMBER));     }
			else if(keyboard_check(ord("I"))) { _n.inputs[ 5].setValue(toDecimal(KEYBOARD_NUMBER)); }
			else if(keyboard_check(ord("C"))) { _n.inputs[ 9].setValue(toDecimal(KEYBOARD_NUMBER)); }
			else                                _n.inputs[28].setValue(toDecimal(KEYBOARD_NUMBER));
			
			KEYBOARD_STRING = "";
		});
		
		hotkeyCustom("Node_Shape", "Draw area", "D");
	});
	
#endregion

function Node_Shape(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name   = "Draw Shape";
	inputs = array_create(51);
	
	onSurfaceSize = function() /*=>*/ {return getInputData(0, PROJ_SURF)};
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput(50, nodeValue_Surface( "Mask"       ));
	newInput(44, nodeValue_Surface( "UV Map"     ));
	newInput(45, nodeValue_Slider(  "UV Mix", 1  ));
	
	////- =Background
	newInput( 1, nodeValue_EButton( "Background",    2, [ "None", "Solid", "Surface" ] ));
	newInput(11, nodeValue_Color(   "BG Color",      ca_black ));
	newInput(46, nodeValue_Surface( "BG Surface"              ));
	newInput(47, nodeValue_EScroll( "BG Blend Mode", 0, [ "Override", "Max", "Additive", "Multiply", "Substract" ] ));
	
	////- =Transform
	newInput(15, nodeValue_EScroll(  "Positioning Mode",    1, [ "Area", "Center + Scale", "Full Image" ]))
	newInput( 3, nodeValue_Area(     "Position",          DEF_AREA_REF, { onSurfaceSize, useShape : false })).setUnitSimple();
	newInput(16, nodeValue_Vec2(     "Center",            [.5,.5] )).setHotkey("G").setUnitSimple();
	newInput(17, nodeValue_Vec2(     "Half Size",         [.5,.5] )).setUnitSimple().hideLabel();
	newInput(19, nodeValue_Rotation( "Shape Rotation",      0     )).setHotkey("R").setPieMenu();
	newInput(28, nodeValue_Slider(   "Shape Scale",         1     )).setHotkey("S").hideLabel().setPieMenu();
	
	////- =Shape
	newInput( 2, nodeValue_EString(  "Shape",  "Rectangle", { 
			data       : global.node_shape_types, 
			display    : global.node_shape_types_map, 
			horizontal : 1, 
			text_pad   : ui(16) 
			
		})).setHistory([ global.node_shape_types,
			{ cond: function() /*=>*/ {return LOADING_VERSION < 1_18_00_0}, list: global.node_shape_keys_18  }, 
			{ cond: function() /*=>*/ {return LOADING_VERSION < 1_20_01_0}, list: global.node_shape_keys_20  }, 
			{ cond: function() /*=>*/ {return LOADING_VERSION < 1_20_04_1}, list: global.node_shape_keys_204 }, 
			
		]).setTopbar();
		
	array_push(pie_junctions, menuItemGroup(__txt("Shape"), [
		[ [s_node_shape_rectangle, 0], function() /*=>*/ {return inputs[2].setValue("Rectangle")}       ],
		[ [s_node_shape_circle,    0], function() /*=>*/ {return inputs[2].setValue("Ellipse")}         ],
		[ [s_node_shape_hexagon,   0], function() /*=>*/ {return inputs[2].setValue("Regular Polygon")} ],
	]));
	
	newInput(32, nodeValue_Vec2(     "Point 1",       [ 0, 0]                  )).setUnitSimple().hideLabel();
	newInput(33, nodeValue_Vec2(     "Point 2",       [ 1, 1]                  )).setUnitSimple().hideLabel();
	newInput(35, nodeValue_Vec2(     "Point 3",       [ 1, 0]                  )).setUnitSimple().hideLabel();
	newInput(52, nodeValue_Vec2(     "Point 4",       [.6,.2]                  )).setUnitSimple().hideLabel();
	newInput(40, nodeValue_Vec2(     "Half Point",    [.5,.5]                  )).setUnitSimple().hideLabel();
	newInput(34, nodeValue_Slider(   "Thickness",      .1                      )).hideLabel();
	
	newInput( 9, nodeValue_Slider(   "Corner Radius",   0, [0,.5,.001]         )).setUnitSimple().hideLabel();
	newInput( 4, nodeValue_Int(      "Sides",           3                      )).hideLabel().setVisible(false);
	newInput(13, nodeValue_Slider(   "Start Radius",   .1                      )).hideLabel().setVisible(false);
	newInput( 5, nodeValue_Slider(   "Inner Radius",   .5                      )).hideLabel().setVisible(false);
	newInput( 7, nodeValue_Rotation( "Rotation",        0                      )).hideLabel();
	newInput( 8, nodeValue_RotRange( "Angle Range",    [0,180]                 )).hideLabel();
	newInput(14, nodeValue_Path(     "Shape Path"                              )).hideLabel();
	newInput(21, nodeValue_SliRange( "Angles",         [.5, 1.]                )).hideLabel();
	newInput(38, nodeValue_Slider(   "Top Side",        .5                     )).hideLabel();
	newInput(39, nodeValue_Slider(   "Botton Side",      1                     )).hideLabel();
	newInput(22, nodeValue_Slider(   "Skew",            .5                     )).hideLabel();
	newInput(23, nodeValue_Float(    "Arrow Sizes",     .3                     )).hideLabel();
	newInput(24, nodeValue_Float(    "Arrow Head",       1                     )).hideLabel();
	newInput(25, nodeValue_Int(      "Teeth Amount",     6                     )).hideLabel();
	newInput(26, nodeValue_Vec2(     "Teeth Size",     [.2,.2], { slideSpeed: .01 } )).hideLabel();
	newInput(27, nodeValue_Rotation( "Teeth Rotation",   0                     )).hideLabel();
	newInput(43, nodeValue_Slider(   "Teeth Taper",      0                     ));
	newInput(30, nodeValue_Bool(     "Caps",             false                 )).hideLabel();
	newInput(31, nodeValue_Float(    "Factor",           2.5                   )).hideLabel();
	newInput(36, nodeValue_EButton(  "Corner Shape",     0, [ "Round", "Cut" ] ));
	newInput(49, nodeValue_Bool(     "Uniform Corner",  true                   ));
	newInput(48, nodeValue_Vec4(     "Custom Corner",   [0,0,0,0]              )).setUnitSimple();
	
	////- =Deform
	newInput(41, nodeValue_Slider(   "Twist",            0, [-1,1,.01 ]        ));
	newInput(42, nodeValue_Vec2(     "Shear",           [0,0]                  ));
	
	////- =Render
	newInput(10, nodeValue_Color(    "Shape Color",      ca_white              )).setHotkeyAuto("C").setPieMenu();
	newInput(18, nodeValue_Bool(     "Tile",             false                 ));
	newInput( 6, nodeValue_Bool(     "Anti-Aliasing",    false                 ));
	newInput(51, nodeValue_Bool(     "Multiply Alpha",   false                 ));
	
	////- =Height
	newInput(12, nodeValue_Bool(     "Height",           false                 ));
	newInput(29, nodeValue_Curve(    "Curve",            CURVE_DEF_01          ));
	newInput(20, nodeValue_SliRange( "Level",            [0,1]                 ));
	newInput(37, nodeValue_Bool(     "Opacity",          false                 ));
	// 53
	
	newOutput( 0, nodeValue_Output( "Colored", VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "Mask",    VALUE_TYPE.surface, noone )).setCustomData(global.SURFACE_MASK_JUNC);
	newOutput( 2, nodeValue_Output( "Height",  VALUE_TYPE.surface, noone )).setCustomData(global.SURFACE_MASK_JUNC);
	newOutput( 3, nodeValue_Output( "UV",      VALUE_TYPE.surface, noone )).setCustomData(global.SURFACE_UV_JUNC);
	
	b_dimShape = button(function() /*=>*/ { 
		var _dim     = current_data[ 0];
		var _posMode = current_data[15];
		var _shaSca  = current_data[28];
		
		var x0 = 0;
		var y0 = 0;
		var x1 = _dim[0];
		var y1 = _dim[1];
		
		switch(_posMode) {
			case 0 : // area
				var _ara = current_data[ 3];
				x0 = _ara[0] - _ara[2] * _shaSca;
				y0 = _ara[1] - _ara[3] * _shaSca;
				
				x1 = _ara[0] + _ara[2] * _shaSca;
				y1 = _ara[1] + _ara[3] * _shaSca;
				break;
				
			case 1 : // center scale
				var _cen = current_data[16];
				var _siz = current_data[17];
				
				x0 = _cen[0] - _siz[0] * _shaSca;
				y0 = _cen[1] - _siz[1] * _shaSca;
				
				x1 = _cen[0] + _siz[0] * _shaSca;
				y1 = _cen[1] + _siz[1] * _shaSca;
				break;
				
			case 2 : // full
				var ww = _dim[0] * _shaSca;
				var hh = _dim[1] * _shaSca;
				
				x0 = _dim[0] / 2 - ww / 2;
				y0 = _dim[1] / 2 - hh / 2;
				
				x1 = _dim[0] / 2 + ww / 2;
				y1 = _dim[1] / 2 + hh / 2;
				break;
		}
		
		x0 = round(x0);
		y0 = round(y0);
		
		x1 = round(x1);
		y1 = round(y1);
		
		var sw = abs(x1 - x0);
		var sh = abs(y1 - y0);
		
		inputs[ 0].attributes.use_project_dimension = false;
		inputs[ 0].setValue([sw, sh]);
		inputs[28].setValue(1);
		
		switch(_posMode) {
			case 0 : // area
				inputs[3].setValue([ sw/2, sh/2, sw/2, sh/2, AREA_SHAPE.rectangle, AREA_MODE.area ]);
				break;
				
			case 1 : // center scale
				inputs[16].setValue([ sw/2, sh/2 ]);
				inputs[17].setValue([ sw/2, sh/2 ]);
				break;
				
			case 2 : // full
				
				break;
		}
		
	}).setText(__txt("Set Dimension to Shape"));
	
	input_display_list = [ 
		[ "Output",     false     ],  0, 50, 44, 45,
		[ "Background", false     ],  1, 11, 46, 47, 
		[ "Transform",  false     ], 15,  3, 16, 17, 19, 28, b_dimShape, 
		
		[ "Shape",	    false     ],  2, 32, 33, 35, 52, 40, 34, 49, 48,  9,  4, 13,  5,  7,  8, 
		                             38, 39, 22, 23, 24, 25, 26, 27, 43, 30, 31, 36, 
		                             
		[ "Deform",	     true     ], 41, 42, 
		[ "Render",	    false     ], 10, 18,  6, 51, 
		[ "Height",	     true, 12 ], 29, 20, 37,  
	];
	
	////- Nodes
	
	attribute_surface_depth();
	temp_surface = [ noone ];
	
	#region ---- tools ----
		tools = [ new NodeTool("Draw area", THEME.area_tool, "Node_Shape") ];
		
		tool_draw_mode  = 0;
		tool_draw_sx    = 0;
		tool_draw_sy    = 0;
		tool_draw_mx    = 0;
		tool_draw_my    = 0;
		
		corner_dragging = false;
		corner_drag_sv  = 0;
		corner_drag_mx  = 0;
		corner_drag_my  = 0;
	#endregion
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		PROCESSOR_OVERLAY_CHECK
		var _msx = (_mx - _x) / _s;
		var _msy = (_my - _y) / _s;
		
		if(isUsingTool("Draw area")) {
			switch(tool_draw_mode) {
				case 0 :
					if(mouse_lpress(active)) {
						tool_draw_sx   = _msx;
						tool_draw_sy   = _msy;
						tool_draw_mode = 1;
						
						inputs[15].setValue(0);
					}
					break;
					
				case 1 : 
					tool_draw_mx = _msx;
					tool_draw_my = _msy;
					
					var _x0 = min(tool_draw_mx, tool_draw_sx);
					var _y0 = min(tool_draw_my, tool_draw_sy);
					var _x1 = max(tool_draw_mx, tool_draw_sx);
					var _y1 = max(tool_draw_my, tool_draw_sy);
					
					var _xc = (_x0 + _x1) / 2;
					var _yc = (_y0 + _y1) / 2;
					var _hw = (_x1 - _x0) / 2;
					var _hh = (_y1 - _y0) / 2;
					
					var _area = [ _xc, _yc, _hw, _hh, AREA_SHAPE.rectangle, AREA_MODE.area ];
					if(inputs[3].setValue(_area))
						UNDO_HOLDING = true;
					
					if(mouse_lrelease()) {
						UNDO_HOLDING   = false;
						tool_draw_mode = 0;
						PANEL_PREVIEW.resetTool();
					}
					break;
			}
			
			draw_set_color(COLORS._main_accent);
			draw_line(_mx, 0, _mx, WIN_H);
			draw_line(0, _my, WIN_W, _my);
			
			return true;
		}
		
		var _dim     = current_data[ 0];
		var _shape   = current_data[ 2];
		var _posMode = current_data[15];
		var _rot     = current_data[19];
		var _shaSca  = current_data[28]; if(!is_numeric(_shaSca)) return;
		var _pos     = [ 0, 0 ];
		var _sca     = [ 1, 1 ];
		
		switch(_shape) {
			case "Line" : 
			case "Arrow" : _shaSca = 1; break;
		}
		
		switch(_posMode) {
			case 0 : _pos = [ current_data[3][0], current_data[3][1] ];
				     _sca = [ current_data[3][2], current_data[3][3] ]; break;
				
			case 1 : _pos = [ current_data[16][0], current_data[16][1] ];
				     _sca = [ current_data[17][0], current_data[17][1] ]; break;
				
			case 2 : _pos = [ _dim[0] / 2, _dim[1] / 2 ];
				     _sca = [ _dim[0] / 2, _dim[1] / 2 ]; break;
		}
		
		var _rsca = [ _sca[0], _sca[1] ];
		
		_sca[0] *= _shaSca;
		_sca[1] *= _shaSca;
		
		var _px = _x  + _pos[0] * _s;
		var _py = _y  + _pos[1] * _s;
			
		var _x0 = _px - _sca[0] * _s;
		var _y0 = _py - _sca[1] * _s;
		var _x1 = _px + _sca[0] * _s;
		var _y1 = _py + _sca[1] * _s;
		
		if(_posMode == 1) {
			draw_set_color(COLORS._main_accent);
			draw_rectangle_dashed_ext(_x0, _y0, _x1, _y1, _rot);
		}
		
		switch(_shape) {
			case "Arrow" :
			case "Line"	 :
				var _p0 = current_data[32];
				var _p1 = current_data[33];
				var _th = current_data[34];
				
				var _p0x = _x + _p0[0] * _s;
				var _p0y = _y + _p0[1] * _s;
				
				var _p1x = _x + _p1[0] * _s;
				var _p1y = _y + _p1[1] * _s;
				
				var _paa = point_direction(_p0x, _p0y, _p1x, _p1y);
				
				if(_shape == "Arrow") {
					var _ars = current_data[23];
					var _arh = current_data[24];
					
					var _pds = _s * _sca[0] * 2;
					var _phs = _s * _sca[0] * _ars * 2.;
					
					var _phx = _p1x + lengthdir_x(_ars * _pds, _paa + 180);
					var _phy = _p1y + lengthdir_y(_ars * _pds, _paa + 180);
					
					var _pex = _phx + lengthdir_x(_arh * _phs, _paa -  90);
					var _pey = _phy + lengthdir_y(_arh * _phs, _paa -  90);
					
					var _pcx = (_p0x + _phx) / 2;
					var _pcy = (_p0y + _phy) / 2;
					
				} else {
					var _pcx = (_p0x + _p1x) / 2;
					var _pcy = (_p0y + _p1y) / 2;
				}
				
				var _tx  = _pcx + lengthdir_x(_th * _s * _sca[0] * 2, _paa + 90);
				var _ty  = _pcy + lengthdir_y(_th * _s * _sca[0] * 2, _paa + 90);
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_p0x, _p0y, _p1x, _p1y);
				draw_line_dashed(_pcx, _pcy, _tx, _ty);
				
				drawOverlayInput(inputs[32].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, 2));
				drawOverlayInput(inputs[33].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, 2));
				
				drawOverlayInput(inputs[34].drawOverlay(w_hoverable, active, _pcx, _pcy, _s * _sca[0] * 2, _mx, _my, _paa + 90, 1, 1));
				
				if(_shape == "Arrow") {
					draw_set_color(COLORS._main_accent);
					draw_line_dashed(_phx, _phy, _pex, _pey);
				
					drawOverlayInput(inputs[23].drawOverlay(w_hoverable, active, _p1x, _p1y, _pds, _mx, _my, _paa + 180, 1, 1));
					drawOverlayInput(inputs[24].drawOverlay(w_hoverable, active, _phx, _phy, _phs, _mx, _my, _paa -  90, 1, 1));
				}
				
				return w_hovering;
				
			case "Half"	:
				drawOverlayInput(inputs[40].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, 1));
				return w_hovering;
				
			case "Trapezoid" : 
				drawOverlayInput(inputs[38].drawOverlay(w_hoverable, active, _px, _y0, _s * _sca[0], _mx, _my, 0, 1, 1));
				drawOverlayInput(inputs[39].drawOverlay(w_hoverable, active, _px, _y1, _s * _sca[0], _mx, _my, 0, 1, 1));
				break;
				
			case "Parallelogram" : 
				drawOverlayInput(inputs[22].drawOverlay(w_hoverable, active, _x0, _y1, _s * _sca[0] * 2, _mx, _my, 0, 1, 1));
				break;
				
			case "Quadrilateral" : 
				var _p0 = current_data[32];
				var _p1 = current_data[33];
				var _p2 = current_data[35];
				var _p3 = current_data[52];
				
				var _p0x = _x + _p0[0] * _s;
				var _p0y = _y + _p0[1] * _s;
				
				var _p1x = _x + _p1[0] * _s;
				var _p1y = _y + _p1[1] * _s;
				
				var _p2x = _x + _p2[0] * _s;
				var _p2y = _y + _p2[1] * _s;
				
				var _p3x = _x + _p3[0] * _s;
				var _p3y = _y + _p3[1] * _s;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_p0x, _p0y, _p1x, _p1y);
				draw_line_dashed(_p1x, _p1y, _p2x, _p2y);
				draw_line_dashed(_p2x, _p2y, _p3x, _p3y);
				draw_line_dashed(_p3x, _p3y, _p0x, _p0y);
				
				drawOverlayInput(inputs[32].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				drawOverlayInput(inputs[33].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				drawOverlayInput(inputs[35].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				drawOverlayInput(inputs[52].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				break;
				
			case "Pie" : 
				drawOverlayInput(inputs[8].drawOverlay(w_hoverable, active, _px, _py, _s, _mx, _my));
				break;
				
			case "Arc" : 
				var _inn = current_data[5];
				var _ix  = _x1 - _inn * _s * _sca[0];
				var _iy = _py;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_x1, _py, _ix, _iy);
				
				drawOverlayInput(inputs[ 8].drawOverlay(w_hoverable, active, _px, _py, _s, _mx, _my));
				drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _x1, _py, _s * _sca[0], _mx, _my, 180, 1, 1));
				break;
				
			case "Donut" : 
				var _inn = current_data[5];
				var _ix  = _x1 - _inn * _s * _sca[0];
				var _iy = _py;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_x1, _py, _ix, _iy);
				
				drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _x1, _py, _s * _sca[0], _mx, _my, 180, 1, 1));
				break;
				
			case "Crescent" : 
				var _shf = current_data[ 5];
				var _inn = current_data[13];
				
				var _ix = _x1 - _shf * _s * _sca[0] * _inn;
				var _iy = _py - _inn * _sca[1] * _s;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_px, _py, _px, _iy);
				
				drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _x1, _py, _s * _sca[0] * _inn, _mx, _my, 180, 1, 1));
				drawOverlayInput(inputs[13].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[1], _mx, _my,  90, 1, 1));
				break;
				
			case "Disk Segment" : 
				drawOverlayInput(inputs[13].drawOverlay(w_hoverable, active, _px, _y0, _s * _sca[1] * 2, _mx, _my, -90, 1, 1));
				break;
				
			case "Squircle" : 
				var _fact = current_data[31];
				
				var _ix = _px + _fact * _s * _sca[0] / 4;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_px, _py, _ix, _py);
				
				drawOverlayInput(inputs[31].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[0] / 4, _mx, _my, 0, 1, 1));
				break;
				
			case "Regular Polygon" : 
				var _side = current_data[4];
				
				var _iy = _py - _side * _s * _sca[1] / 12;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_px, _py, _px, _iy);
				
				drawOverlayInput(inputs[4].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[1] / 12, _mx, _my, 90, 1, 1));
				break;
				
			case "Star" : 
				var _side = current_data[4];
				var _inn  = current_data[5];
				
				var _ix = _px + _inn * _s * _sca[0];
				var _iy = _py;
				
				var _sy = _py - _side * _s * _sca[1] / 12;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_px, _py, _ix, _iy);
				draw_line_dashed(_px, _py, _px, _sy);
				
				drawOverlayInput(inputs[4].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[1] / 12, _mx, _my, 90, 1, 1));
				drawOverlayInput(inputs[5].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[0], _mx, _my, 0, 1, 1));
				break;
				
			case "Cross" : 
				drawOverlayInput(inputs[13].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[0], _mx, _my, 0, 1, 1));
				break;
				
			case "Teardrop" : 
				var _r0 = current_data[ 5];
				var _r1 = current_data[13];
				
				var _ty0 = _py - _sca[1] * _s * .5;
				var _ty1 = _py + _sca[1] * _s * .5;
				
				draw_set_color(COLORS._main_accent);
				draw_circle_dash(_px, _ty1, _r0 * _s * _sca[0]);
				draw_circle_dash(_px, _ty0, _r1 * _s * _sca[0]);
				
				drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _px, _ty1, _s * _sca[0], _mx, _my, 0, 1, 1));
				drawOverlayInput(inputs[13].drawOverlay(w_hoverable, active, _px, _ty0, _s * _sca[0], _mx, _my, 0, 1, 1));
				break;
				
			case "Leaf" : 
				var _r0 = current_data[ 5];
				var _r1 = current_data[13];
				
				var _ty0 = _py - _sca[1] * _s * .5;
				var _ty1 = _py + _sca[1] * _s * .5;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_px, _ty0, _px + _r0 * _s * _sca[0], _ty0);
				draw_line_dashed(_px, _ty1, _px + _r1 * _s * _sca[0], _ty1);
				
				drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _px, _ty0, _s * _sca[0], _mx, _my, 0, 1, 1));
				drawOverlayInput(inputs[13].drawOverlay(w_hoverable, active, _px, _ty1, _s * _sca[0], _mx, _my, 0, 1, 1));
				break;
				
			case "Gear" : 
				var _inn = current_data[13];
				var _tam = current_data[25];
				
				var _sy = _py - _tam * _s * _sca[1] / 12;
				var _sx = _px + _inn * _s * _sca[0];
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_px, _py, _px, _sy);
				draw_line_dashed(_px, _py, _sx, _py);
				
				drawOverlayInput(inputs[25].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[1] / 12, _mx, _my, 90, 1, 1 ));
				drawOverlayInput(inputs[13].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[0],      _mx, _my,  0, 1, 1 ));
				drawOverlayInput(inputs[27].drawOverlay(w_hoverable, active, _px, _py, _s,                _mx, _my           ));
				drawOverlayInput(inputs[26].drawOverlay(w_hoverable, active, _px, _py, _s * _sca[0],      _mx, _my,  1       ));
				break;
				
			case "Triangle" : 
				var _p0 = current_data[32];
				var _p1 = current_data[33];
				var _p2 = current_data[35];
				
				var _p0x = _x + _p0[0] * _s;
				var _p0y = _y + _p0[1] * _s;
				
				var _p1x = _x + _p1[0] * _s;
				var _p1y = _y + _p1[1] * _s;
				
				var _p2x = _x + _p2[0] * _s;
				var _p2y = _y + _p2[1] * _s;
				
				draw_set_color(COLORS._main_accent);
				draw_line_dashed(_p0x, _p0y, _p1x, _p1y);
				draw_line_dashed(_p0x, _p0y, _p2x, _p2y);
				draw_line_dashed(_p1x, _p1y, _p2x, _p2y);
				
				drawOverlayInput(inputs[32].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				drawOverlayInput(inputs[33].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				drawOverlayInput(inputs[35].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				break;
				
		}
		
		if(inputs[7].show_in_inspector) drawOverlayInput(inputs[7].drawOverlay(w_hoverable, active, _px, _py, _s, _mx, _my));
		
		if(inputs[9].show_in_inspector) { // corner
			var aa = -45;
			
				 if(_sca[0] < 0 && _sca[1] < 0) { aa =  135; }
			else if(_sca[0] < 0 && _sca[1] > 0) { aa = -135; }
			else if(_sca[0] > 0 && _sca[1] < 0) { aa =   45; }
			
			aa += _rot;
			
			var dir = point_direction(_px, _py, _x0, _y0);
			var dis = point_distance( _px, _py, _x0, _y0);
			var crx = _px + lengthdir_x(dis, dir + _rot);
			var cry = _py + lengthdir_y(dis, dir + _rot);
			
			var side = max(abs(_sca[0]), abs(_sca[1]));
			var cnr  = .2 * _s * side;
			var cnx  = crx + lengthdir_x(cnr, aa);
			var cny  = cry + lengthdir_y(cnr, aa);
			var _r   = ui(PREVIEW_OVERLAY_RAD);
			var _hv  = w_hoverable && point_in_circle(_mx, _my, cnx, cny, _r)
			if(_hv) { w_hoverable = false; w_hovering  = true; }
			
			draw_anchor(_hv || corner_dragging, cnx, cny, _r, 2);
			if(_hv && mouse_lpress(active)) {
				corner_dragging = true;
				corner_drag_sv  = current_data[9];
				corner_drag_mx  = _mx;
				corner_drag_my  = _my;
			}
			
			if(corner_dragging) {
				var dx  = _mx - corner_drag_mx;
				var dy  = _my - corner_drag_my;
				var axs = abs(dx) > abs(dy);
				var dv = axs? dx : dy;
				
				var cr = corner_drag_sv + dv / _s;
				if(inputs[9].setValue(cr)) UNDO_HOLDING = true;
				
				if(mouse_lrelease()) {
					corner_dragging = false;
					UNDO_HOLDING    = false;
				}
			}
		} // corner
		
		switch(_posMode) {
			case 0 : 
				drawOverlayInput(inputs[ 3].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
				break;
			
			case 1 : 
				drawOverlayInput(inputs[16].drawOverlay(w_hoverable, active,  _x,  _y, _s, _mx, _my));
				drawOverlayInput(inputs[17].drawOverlay(w_hoverable, active, _px, _py, _s, _mx, _my, 1, [1,1], _rot));
				break;
		}
		
		#region shape transform
			var _ll  = _rsca[0];
			drawOverlayInput(inputs[19].drawOverlay(w_hoverable, active, _px, _py, _s, _mx, _my));
			drawOverlayInput(inputs[28].drawOverlay(w_hoverable, active, _px, _py, _s, _mx, _my, _rot, _ll, 0));
		#endregion
		
		return w_hovering;
	}
	
	static processData = function(_outData, _data, _array_index) {
		#region data
			var _dim	= _data[ 0];
			var _mask	= _data[50];
			var _aa		= _data[ 6];
			var _mulpA  = _data[51];
			
			var _shape	= _data[ 2];
			var _corner = _data[ 9];
			var _color  = _data[10];
			var _hegiht = _data[12];
			
			var _posTyp	= _data[15];
			var _tile   = _data[18];
			var _rotat  = _data[19];
			var _level  = _data[20];
			var _curve  = _data[29];
			var _shpSca = _data[28];
			
			var _crnPro  = _data[36];
			var _draOpa  = _data[37];
			var _cornerU = _data[49];
			var _corner4 = _data[48];
			
			var _twst   = _data[41];
			var _sher   = _data[42];
			
			var _bg     = _data[ 1];
			var _bgcol  = _data[11];
			var _bgSurf = _data[46];
			var _bgBlnd = _data[47];
			
			var _center = [ 0, 0 ];
			var _scale  = [ 0, 0 ];
			
			switch(_posTyp) {
				case 0 :
					var _area = _data[3];
					
					_center = [     _area[0] / _dim[0],      _area[1] / _dim[1]  ];
					_scale  = [ abs(_area[2] / _dim[0]), abs(_area[3] / _dim[1]) ];
					break;
					
				case 1 :
					var _posit = _data[16];
					var _scal  = _data[17];
					
					_center = [     _posit[0] / _dim[0],     _posit[1] / _dim[1]  ];
					_scale  = [  abs(_scal[0] / _dim[0]), abs(_scal[1] / _dim[1]) ];
					break;
					
				case 2 :
					_center = [ 0.5, 0.5 ];
					_scale  = [ 0.5, 0.5 ];
					break;
			}
			
			_scale[0] *= _shpSca;
			_scale[1] *= _shpSca;
			
			_level = [ _level[0] / _shpSca, _level[1] / _shpSca];
			
			inputs[ 3].setVisible(_posTyp == 0);
			inputs[16].setVisible(_posTyp == 1);
			inputs[17].setVisible(_posTyp == 1);
			
			inputs[15].setVisible(true);
			
			inputs[30].setVisible(false);
			inputs[31].setVisible(false);
			inputs[32].setVisible(false);
			inputs[33].setVisible(false);
			inputs[34].setVisible(false);
			inputs[35].setVisible(false);
			inputs[36].setVisible(false);
			inputs[43].setVisible(false);
			
			inputs[ 4].setVisible(false);
			inputs[ 5].setVisible(false);
			inputs[ 7].setVisible(false);
			inputs[ 8].setVisible(false);
			inputs[ 9].setVisible(false);
			inputs[13].setVisible(false);
			inputs[18].setVisible( true);
			inputs[21].setVisible(false);
			inputs[38].setVisible(false);
			inputs[39].setVisible(false);
			inputs[52].setVisible(false);
			inputs[40].setVisible(false);
			inputs[22].setVisible(false);
			inputs[23].setVisible(false);
			inputs[24].setVisible(false);
			inputs[25].setVisible(false);
			inputs[26].setVisible(false);
			inputs[27].setVisible(false);
			inputs[48].setVisible(false);
			inputs[49].setVisible(false);
			
			inputs[11].setVisible(_bg == 1);
			
			     if(_bg == 0 &&  is_surface(_bgSurf)) _bg = 2;
			else if(_bg == 2 && !is_surface(_bgSurf)) _bg = 0;
		#endregion
		
		for( var i = 0, n = array_length(_outData); i < n; i++ ) 
			_outData[i] = surface_verify(_outData[i], _dim[0], _dim[1], attrDepth());
		
		surface_set_shader(_outData, sh_shape);
			draw_clear_alpha(0, _bg);
			BLEND_OVERRIDE
			
			if(is_struct(_shape)) _shape = _shape.data;
			
			shader_set_uv(_data[44], _data[45]);
			
			switch(_shape) {
				case "Rectangle" :
					inputs[49].setVisible( true);
					inputs[48].setVisible(!_cornerU);
					inputs[ 9].setVisible( _cornerU);
					
					inputs[18].setVisible(false);
					inputs[36].setVisible( true);
					
					var c4 = _cornerU? array_create(4, _corner) : _corner4;
					
					shader_set_i("shape",   0  );
					shader_set_4("corner4", c4 );
					break;
					
				case "Diamond" :
					inputs[ 9].setVisible( true);
					
					shader_set_i("shape", 10);
					break;
										
				case "Trapezoid" :
					inputs[ 9].setVisible( true);
					inputs[38].setVisible( true);
					inputs[39].setVisible( true);
					
					shader_set_i("shape", 11);
					shader_set_2("trep",  [_data[38], _data[39]]);
					break;
					
				case "Parallelogram" :
					inputs[ 9].setVisible( true);
					inputs[22].setVisible( true);
					
					shader_set_i("shape",  12);
					shader_set_f("parall", _data[22]);
					break;
				
				case "Quadrilateral":
					inputs[ 9].setVisible(true);
					
					inputs[32].setVisible(true);
					inputs[33].setVisible(true);
					inputs[35].setVisible(true);
					inputs[52].setVisible(true);
					
					shader_set_i("shape", 24);
					shader_set_2("triangle_p0", _data[32]); 
					shader_set_2("triangle_p1", _data[33]);
					shader_set_2("triangle_p2", _data[35]);
					shader_set_2("triangle_p3", _data[52]);
					break;
				
				case "Half":
					inputs[40].setVisible(true);
					
					shader_set_i("shape", 21);
					shader_set_2("point1",	 _data[40]);
					break;
				
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
					
				case "Triangle":
					inputs[ 9].setVisible(true);
					
					inputs[32].setVisible(true);
					inputs[33].setVisible(true);
					inputs[35].setVisible(true);
					
					shader_set_i("shape", 23);
					shader_set_2("triangle_p0", _data[32]); 
					shader_set_2("triangle_p1", _data[33]);
					shader_set_2("triangle_p2", _data[35]);
					break;
				
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
				
				case "Ellipse" :	
					shader_set_i("shape", 1);
					break;
					
				case "Arc" :
					inputs[ 5].setVisible(true);
					inputs[ 8].setVisible(true);
					inputs[30].setVisible(true);
					
					inputs[5].name = "Thickness";
					
					var ar = _data[8];
					var center =  degtorad(ar[0] + ar[1]) / 2;
					var range  =  abs(degtorad(ar[0] - ar[1]) / 2);
					
					shader_set_i("shape",       4);
					shader_set_i("endcap",      _data[30]);
					shader_set_f("angle",       center);
					shader_set_f("angle_range", [ sin(range), cos(range) ] );
					shader_set_f("inner",       _data[5] / 2);
					break;
					
				case "Donut" :
					inputs[ 5].setVisible(true);
					
					inputs[ 5].name = "Thickness";
					
					shader_set_i("shape", 9);
					shader_set_f("inner", 1 - _data[5]);
					break;
				
				case "Crescent" :
					inputs[ 5].setVisible(true);
					inputs[ 7].setVisible(true);
					inputs[13].setVisible(true);
					
					inputs[ 5].name = "Shift";
					inputs[13].name = "Inner circle";
					
					shader_set_i("shape", 8);
					shader_set_f("outer", _data[ 5]);
					shader_set_f("angle", -degtorad(_data[7]));
					shader_set_f("inner", _data[13]);
					break;
					
				case "Disk Segment":
					inputs[13].setVisible(true);
					
					inputs[13].name = "Segment Size";
					
					shader_set_i("shape", 14);
					shader_set_f("inner", -1 + clamp(_data[13], 0, 1) * 2.);
					break;
				
				case "Pie":
					inputs[ 8].setVisible(true);
					
					var ar = _data[8];
					var center =  degtorad(ar[0] + ar[1]) / 2;
					var range  =  abs(degtorad(ar[0] - ar[1]) / 2);
					
					shader_set_i("shape", 15);
					shader_set_f("angle",       center);
					shader_set_f("angle_range", [ sin(range), cos(range) ] );
					break;
					
				case "Squircle" :	
					inputs[31].setVisible(true);
				
					shader_set_i("shape", 19);
					shader_set_f("squircle_factor", abs(_data[31]));
					break;
					
				case "Superellipse" :	
					inputs[ 4].setVisible(true);
					inputs[ 9].setVisible(true);
					inputs[31].setVisible(true);
				
					shader_set_i("shape", 22);
					shader_set_f("super_factor", abs(_data[31]));
					shader_set_f("super_sides",  _data[4]);
					break;
					
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
				
				case "Regular Polygon" :
					inputs[ 4].setVisible(true);
					inputs[ 7].setVisible(true);
					inputs[ 9].setVisible(true);
					inputs[36].setVisible(true);
					
					shader_set_i("shape", 2);
					shader_set_i("sides", _data[4]);
					shader_set_f("angle", degtorad(_data[7]));
					break;
					
				case "Star" :
					inputs[ 4].setVisible(true);
					inputs[ 5].setVisible(true);
					inputs[ 7].setVisible(true);
					inputs[ 9].setVisible(true);
					inputs[36].setVisible(true);
					
					inputs[5].name = "Inner radius";
					
					shader_set_i("shape", 3);
					shader_set_i("sides", _data[4]);
					shader_set_f("angle", degtorad(_data[7]));
					shader_set_f("inner", 1 - _data[5]);
					break;
					
				case "Shine" :
					inputs[ 4].setVisible(true);
					inputs[ 5].setVisible(true);
					inputs[ 7].setVisible(true);
					inputs[34].setVisible(true);
					inputs[36].setVisible(true);
					
					inputs[5].name = "Inner radius";
					
					shader_set_i("shape", 25);
					shader_set_i("sides", _data[4]);
					shader_set_f("angle", degtorad(_data[7]));
					shader_set_f("inner", 1 - _data[5]);
					shader_set_f("thickness", _data[34]);
					break;
					
				case "Cross" :
					inputs[ 9].setVisible(true);
					inputs[13].setVisible(true);
					inputs[36].setVisible(true);
					
					inputs[13].name = "Outer radius";
					
					shader_set_i("shape", 6);
					shader_set_f("outer", _data[13]);
					break;
					
				case "Rounded Cross":
					inputs[ 9].setVisible(true);
					
					shader_set_i("shape", 16);
					break;
					
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
				
				case "Line":
					inputs[32].setVisible(true);
					inputs[33].setVisible(true);
					inputs[34].setVisible(true);
					inputs[36].setVisible(true);
					
					shader_set_i("shape", 20);
					shader_set_2("point1",	  _data[32]);
					shader_set_2("point2",	  _data[33]);
					shader_set_f("thickness", _data[34]);
					break;
					
				case "Arrow":
					inputs[23].setVisible(true);
					inputs[24].setVisible(true);
					inputs[32].setVisible(true);
					inputs[33].setVisible(true);
					inputs[34].setVisible(true);
					
					shader_set_i("shape", 17);
					shader_set_f("arrow",      _data[23] * _data[24]);
					shader_set_f("arrow_head", 1 / _data[24]);
					
					shader_set_2("point1",	   _data[32]);
					shader_set_2("point2",	   _data[33]);
					shader_set_f("thickness",  _data[34]);
					break;
					
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
				
				case "Teardrop" :
					inputs[ 5].setVisible(true);
					inputs[13].setVisible(true);
					
					inputs[ 5].name = "End radius";
					inputs[13].name = "Start radius";
					
					shader_set_i("shape", 5);
					shader_set_f("edRad", _data[ 5]);
					shader_set_f("stRad", _data[13]);
					break;
					
				case "Leaf" :
					inputs[ 5].setVisible(true);
					inputs[13].setVisible(true);
					
					inputs[ 5].name = "Inner radius";
					inputs[13].name = "Outer radius";
					
					shader_set_i("shape", 7);
					shader_set_f("inner", _data[ 5]);
					shader_set_f("outer", _data[13]);
					break;
					
				case "Heart":
					
					shader_set_i("shape", 13);
					break;
					
				case "Gear":
					inputs[ 9].setVisible(true);
					inputs[13].setVisible(true);
					inputs[25].setVisible(true);
					inputs[26].setVisible(true);
					inputs[27].setVisible(true);
					inputs[43].setVisible(true);
					
					inputs[13].name = "Inner Radius";
					
					shader_set_i("shape", 18);
					shader_set_f("inner", _data[13]);
					
					shader_set_i("teeth",		_data[25]);
					shader_set_2("teethSize",	_data[26]);
					shader_set_f("teethAngle",	_data[27]);
					shader_set_f("teethTaper",	_data[43]);
					break;
					
			}
			
			shader_set_f("dimension",   _dim    );
			
			shader_set_mask(_mask, inputs[50] );
			shader_set_i(  "multiplyAlpha",_mulpA );
			
			shader_set_i(  "drawBG",      _bg     );
			shader_set_i(  "bgBlend",     _bgBlnd );
			shader_set_s(  "bgSurf",      _bgSurf );
			shader_set_c(  "bgColor",     _bgcol  );
			
			shader_set_i(  "aa",          _aa     );
			shader_set_i(  "drawOpacity", _draOpa );
			shader_set_i(  "drawDF",      _hegiht );
			shader_set_2(  "dfLevel",     _level  );
			shader_set_i(  "tile",        _tile   );
			shader_set_f(  "corner",      _corner );
			shader_set_cr( "w",           _curve  );
			shader_set_i(  "cornerShape", _crnPro );
			
			shader_set_f(  "twist",	    _twst   );
			shader_set_2(  "shear",	    _sher   );
			
			shader_set_2(  "center",      _center );
			shader_set_2(  "scale",       _scale  );
			shader_set_f(  "shapeScale",  _shpSca );
			shader_set_f(  "rotation",    degtorad(_rotat));
			shader_set_c(  "baseColor",   _color  );
			
			draw_empty();
		surface_reset_shader();
		
		return _outData;
	}
	
	////- Serialize
	
	static postDeserialize = function() {
		if(CLONING) return;
		
		if(LOADING_VERSION < 1_18_00_0) {
			if(array_length(load_map.inputs) <= 15)
				load_map.inputs[15] = { raw_value : { d : 0 } };
			
			if(array_length(load_map.inputs) >= 23) {
				var _dat = load_map.inputs[23].raw_value;
				for( var i = 0, n = array_length(_dat); i < n; i++ )
					_dat[i][1] = is_array(_dat[i][1])? array_safe_get(_dat[i][1], 1) : _dat[i][1];
			}
		}
	}
}

global.node_shape_keys_18 = [ 
	    "Rectangle", "Diamond", "Trapezoid", "Parallelogram", 
	-1, "Ellipse", "Arc", "Donut", "Crescent", "Disk Segment", "Pie", "Squircle", 
	-1, "Regular Polygon", "Star", "Cross", "Rounded Cross",  
	-1, "Teardrop", "Leaf", "Heart", "Arrow", "Gear", 
];

global.node_shape_keys_20 = [ 
    "Rectangle", "Diamond", "Trapezoid", "Parallelogram", "Half", 
	-1, "Ellipse", "Arc", "Donut", "Crescent", "Disk Segment", "Pie", "Squircle", 
	-1, "Regular Polygon", "Star", "Cross", "Rounded Cross",  
	-1, "Line", "Arrow", 
	-1, "Teardrop", "Leaf", "Heart", "Gear", 
];

global.node_shape_keys_204 = [ 
    "Rectangle", "Diamond", "Trapezoid", "Parallelogram", "Half", 
	-1, "Ellipse", "Arc", "Donut", "Crescent", "Disk Segment", "Pie", "Squircle", "Superellipse", 
	-1, "Regular Polygon", "Star", "Cross", "Rounded Cross",  
	-1, "Line", "Arrow", 
	-1, "Teardrop", "Leaf", "Heart", "Gear", 
];
