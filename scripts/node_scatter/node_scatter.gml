#region
	enum NODE_SCATTER_DIST {
		area,
		border,
		map,
		data,
		path,
		tile
	}
	
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Scatter", "Distribution > Toggle", "D", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[ 6].setValue((_n.inputs[ 6].getValue() + 1) % 6); });
		addHotkey("Node_Scatter", "Scatter > Toggle",      "S", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[ 9].setValue((_n.inputs[ 9].getValue() + 1) % 2); });
		addHotkey("Node_Scatter", "Blend Mode > Toggle",   "B", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[18].setValue((_n.inputs[18].getValue() + 1) % 3); });
	});
#endregion

function Node_Scatter(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name      = "Scatter";
	use_depth = true;
	dimension_index = 1;
	
	newInput(10, nodeValue_Seed());
	
	////- =Output
	newInput( 1, nodeValue_Dimension());
	
	////- =Surfaces
	newInput( 0, nodeValue_Surface( "Surface In" )).setRequired();
	newInput(15, nodeValue_EScroll( "Array", 1, [ 
		new scrollItem( "Spread Output" ).setTooltip("Create multiple surfaces for each surface separately."), 
		new scrollItem( "Index"         ).setTooltip("Mix all input surfaces using spawn index as array index."), 
		new scrollItem( "Random"        ).setTooltip("Mix all input surfaces with random array index."), 
		new scrollItem( "Data"          ).setTooltip("Using third value (if exists) to determine array index."), 
		new scrollItem( "Texture"       ).setTooltip("Use external surface to select array index.") 
	]));
		
	newInput(24, nodeValue_IArray(  "Array Indices" )).setArrayDepth(1);
	newInput(25, nodeValue_Surface( "Array Texture" ));
	newInput(26, nodeValue_Range(   "Animation Speed",  [0,0], true ));
	newInput(63, nodeValue_Bool(    "Integer Speed",    false ));
	newInput(27, nodeValue_EScroll( "Animated End", 0, [ "Loop", "Ping Pong", "Hide", "Stop" ] ));
	
	////- =Scatter
	onSurfaceSize = function() /*=>*/ {return getInputData(1, PROJ_SURF)}; 
	
		////- =/Source
	newInput( 6, nodeValue_EScroll(  "Source",  5, [ "Area", "Border", "Map", "Points Array", "Path", "Full image" ] ));
	newInput( 5, nodeValue_Area(     "Area",          DEF_AREA_REF, { onSurfaceSize } )).setUnitSimple();
	newInput(13, nodeValue_Surface(  "Distribution Map"    ));
	newInput(14, nodeValue_Vec2(     "Points Array",    [] )).setAnimable(false).setArrayDepth(1);
	newInput(17, nodeValue_Text(     "Extra Value",     [] ))
		.setTooltip("Apply the third and later values in each data point (if exist) to the given properties.")
		.setDisplay(VALUE_DISPLAY.text_array, { data: [ "Scale", "Rotation", "Color", "Alpha", "Array Index", "Depth" ] });
		
	newInput( 9, nodeValue_EButton(  "Distribution",    1, [ "Uniform", "Random", "Poisson" ] ));
	newInput(35, nodeValue_RotRange( "Angle Range",    [0,360] ));
	
		////- =/Amount
	newInput(31, nodeValue_Bool(     "Auto Amount",     false  ));
	newInput( 2, nodeValue_Int(      "Amount",          8      )).setValidator(VV_min(0));
	newInput(30, nodeValue_IVec2(    "Uniform Amount", [4,4]   ));
	newInput(44, nodeValue_Float(    "Distance",        8      )).setValidator(VV_min(0));
	newInput(46, nodeValue_Int(      "Attempt",         8      ));
	
	////- =Path
	newInput(19, nodeValue_Path(     "Path"                    ));
	newInput(38, nodeValue_EButton(  "Spacing",           0, [ "After", "Between", "Around" ] ));
	newInput(20, nodeValue_Bool(     "Rotate Along Path", true ));
	newInput(45, nodeValue_Range(    "Path Range",       [0,1] ));
	newInput(21, nodeValue_Slider(   "Path Shift",        0    ));
	newInput(22, nodeValue_Float(    "Scatter Distance",  0    ));
	
		////- =/Weight
	newInput(62, nodeValue_Range(    "Weight Range",   [0,1]     ));
	newInput(60, nodeValue_Range(    "Scale Weight",   [1,1]     ));
	newInput(61, nodeValue_Gradient( "Blend Weight",   gra_white ));
	
	////- =Position
	newInput(40, nodeValue_Anchor());
	newInput(33, nodeValue_Range2( "Random Position", [0,0,0,0] ));
	newInput(50, nodeValue_Range2( "Offset Position", [0,0,0,0] )).setMappableConst(51).setTooltip("Move surface randomly.");
	newInput(36, nodeValue_Vec2(   "Shift Position",  [0,0]     )).setMappableConst(49).setTooltip("Move surface with fixed amount increase per copy.");
	newInput(39, nodeValue_Range(  "Shift Radial",    [0,0]     )).setTooltip("Move surface based on its rotation.");
	newInput(37, nodeValue_Bool(   "Exact",           false     ));
	
	////- =Rotation
	newInput(48, nodeValue_Rotation( "Rotation",           0           )).setMappableConst(59);
	newInput( 7, nodeValue_Bool(     "Point at Center",    false, "Rotate each copy to face the spawn center."));
	newInput( 4, nodeValue_RotRand(  "Random Angle",      ROTRAN_DEF_0 ));
	newInput(52, nodeValue_RotRand(  "Offset Angle",      ROTRAN_DEF_0 )).setMappableConst(53);
	newInput(32, nodeValue_Rotation( "Rotate per Radius",  0           ));
	
	////- =Scale
	newInput( 3, nodeValue_Range2(  "Scale",             [1,1,1,1], true )).setMappableConst(43);
	newInput(54, nodeValue_Range2(  "Offset Scale",      [0,0,0,0] )).setMappableConst(55);
	newInput(57, nodeValue_Range(   "Scale Random",      [1,1]     )).setTooltip("Random scale while maintaining aspect ratio.");
	newInput( 8, nodeValue_Bool(    "Uniform Scaling",    true     ));
	newInput(34, nodeValue_Vec2(    "Scale per Radius",  [0,0]     ));
	
	////- =Color
	newInput(11, nodeValue_Gradient( "Random Blend",    gra_white )).setHotkeyAuto("C").setMappable(28).addShift(58);
	newInput(12, nodeValue_SliRange( "Alpha",           [1,1]     ));
	newInput(16, nodeValue_Bool(     "Multiply Alpha",   true     ));
	
		////- =/Sample Color
	newInput(41, nodeValue_Surface(  "Sample Surface"             ));
	newInput(47, nodeValue_Anchor(   "Sample Anchor"              ));
	newInput(42, nodeValue_Range2(   "Sample Wiggle",   [0,0,0,0] ));
	
	////- =Rendering
	newInput(18, nodeValue_EScroll( "Blend Mode", 0, [ "Normal", "Add", "Max" ] ));
	newInput(23, nodeValue_Bool(    "Sort Y",     false ));
	newInput(56, nodeValue_Toggle(  "Tile",       0, [ "X", "Y" ] ))
	// 64
	
	//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	 
	newOutput(0, nodeValue_Output( "Surface Out", VALUE_TYPE.surface, noone ));
	newOutput(1, nodeValue_Output( "Atlas Data",  VALUE_TYPE.atlas,   []    )).setVisible(false).rejectArrayProcess();
	
	b_scatter_manual = button(function() /*=>*/ {
		inputs[ 6].setValue(3);
		inputs[17].setValue([ "Rotation", "Scale" ]);
	}).setIcon(THEME.pencil, 0, COLORS._main_value_positive).iconPad().setTooltip(__txt("Manual mode"));
	
	input_display_list = [ 10, 
		[ "Output",       false ],  1, 
		[ "Surfaces",      true ],  0, 15, 24, 25, 26, 63, 27, 
		[ "Scatter",      false, noone, b_scatter_manual ], 
		                            6,  5, 13, 14, 17,  9, 35,
			[ "/Amount",  false ], 31,  2, 30, 44, 46, 
			
		[ "Path",          true ], 19, 38, 20, 45, 21, 22, 
			[ "/Weight",   true ], 62, 60, 61, 
			
		[ "Position",     false ], 40, 33, 50, 51, 36, 49,  39, 37, 
		[ "Rotation",     false ], 48, 59,  7,  4, 52, 53, 32, 
		[ "Scale",        false ],  3, 43, 54, 57, 55,  8, 34, 
		[ "Color",        false ], [11, true], 28, 58, -1, 12, 16, 
			[ "/Sampler",  true ], 41, 47, 42, 
		[ "Rendering",    false ], 18, 23, 56, 
	];
	
	////- Nodes
	
	attribute_surface_depth();
	attribute_interpolation(false, true);
	
	#region data
		surface_size_map  = {};
		surface_valid_map = {};
		
		scatter_data = [];
		scatter_map  = noone;
		scatter_mapa = 0;
		scatter_maps = 0;
		scatter_mapp = [];
		
		posShiftSamp = new Surface_Sampler_Grey();
		posOffSamp   = new Surface_Sampler_Grey();
		rotSamp      = new Surface_Sampler_Grey();
		rotOffSamp   = new Surface_Sampler_Grey();
		scalSamp     = new Surface_Sampler_Grey();
		scaOffSamp   = new Surface_Sampler_Grey();
		
		surfSamp     = new Surface_sampler();
	#endregion
	
	#region tools
		tool_addP    = new NodeTool( "Add Point", THEME.control_add );
		tool_subP    = new NodeTool( "Remove Point", THEME.control_subtract );
		tools = [];
		
		point_editing    = undefined;
		point_editing_sx = 0;
		point_editing_sy = 0;
		point_editing_mx = 0;
		point_editing_my = 0;
		point_editing_cx = 0;
		point_editing_cy = 0;
		point_editing_ss = 0;
		point_edit_value = [];
		
		anchor_freeze    = 0;
		point_select     = undefined;
		point_selecting  = [];
		
		point_sel_edit   = undefined;
		
		hk_rotate = [ "Rotate Points", THEME.tools_2d_rotate, "R" ];
		hk_scale  = [ "Scale Points", THEME.tools_2d_scale,  "S" ];
	#endregion
	
	static getDimension = function() { return getInputData(1, PROJ_SURF); }
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		PROCESSOR_OVERLAY_CHECK
		
		tools = [];
		var _distType = current_data[6];
		
		var panel = _params[$ "panel"] ?? noone;
		var msx = (_mx - _x) / _s;
		var msy = (_my - _y) / _s;
		
		preview_select_surface = _distType != 3;
		hotkey_displays = [];
		
		if(_distType == 3) {
			tools = [ tool_addP, tool_subP ];
			
			if(inputs[14].value_from != noone) return w_hovering;
			var _points = current_data[14];
			
			var  hv = undefined;
			var _cx = 0;
			var _cy = 0;
			
			for( var i = 0, n = array_length(_points); i < n; i++ ) {
				var p  = _points[i];
				var px = _x + p[0] * _s;
				var py = _y + p[1] * _s;
				
				_cx += px;
				_cy += py;

				var hov = hover && point_in_circle(_mx, _my, px, py, ui(8));
				var _type = 1;
				
				if(point_editing == i || point_select  == i) 
					_type = 2;
				
				draw_anchor(hov, px, py, ui(PREVIEW_OVERLAY_RAD), _type);
				
				if(hov) {
					w_hovering = true;
					hv = i;
				}
			}
			
			if(n) {
				_cx /= n;
				_cy /= n;
			}
			
			if(!array_empty(point_selecting)) {
				_cx = 0;
				_cy = 0;
			
				for( var i = 0, n = array_length(point_selecting); i < n; i++ ) {
					var _a = point_selecting[i];
					var p  = _points[_a];
					var px = _x + p[0] * _s;
					var py = _y + p[1] * _s;
					
					_cx += px;
					_cy += py;
				}
				
				_cx /= n;
				_cy /= n;
			}
			
			var _show_selecting = false;
			
			switch(PANEL_PREVIEW.tool_current) {
				case tool_addP:
					if(mouse_lpress(active)) {
						array_push(_points, [msx, msy]);
						inputs[14].setValue(_points);
						triggerRender();
					}
					break;
					
				case tool_subP:
					if(hv != undefined && mouse_lpress(active)) {
						array_delete(_points, hv, 1);
						inputs[14].setValue(_points);
						triggerRender();
					}
					break;
					
				default:
					_show_selecting = true;
					if(hv != undefined && mouse_lpress(active)) {
						var p  = _points[hv];
						
						// if(array_empty(point_selecting))
						point_selecting  = [hv];
							
						point_editing    = hv;
						point_editing_sx = p[0];
						point_editing_sy = p[1];
						point_editing_mx = _mx;
						point_editing_my = _my;
						
						point_edit_value = variable_clone(_points);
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
				
				for( var i = 0, n = array_length(point_selecting); i < n; i++ ) {
					var _pedit = point_selecting[i];
					if(_pedit == point_editing) continue;
					
					var p = _points[_pedit];
					p[0] = point_edit_value[_pedit][0] + dx;
					p[1] = point_edit_value[_pedit][1] + dy;
						
					if(key_mod_press(KCONTROL)) {
						p[0] = round(p[0]);
						p[1] = round(p[1]);
					}
					
				}
				
				if(MOUSE_MOVED) {
					inputs[14].setValue(_points);
					triggerRender();
				}
				
				if(mouse_lrelease()) {
					UNDO_HOLDING  = false;
					point_editing = undefined;
				}
			}
			
			if(array_length(point_selecting)) {
				var _dim = getDimension();
				hotkey_displays = [ hk_rotate, hk_scale ];
				
				switch(point_sel_edit) {
					case 0 : // rotate
						draw_set_color(COLORS._main_accent);
						draw_line_dashed(point_editing_cx, point_editing_cy, _mx, _my);
						
						var r0 = point_direction(point_editing_cx, point_editing_cy, point_editing_mx, point_editing_my);
						var r1 = point_direction(point_editing_cx, point_editing_cy, _mx, _my);
						var rd = angle_difference(r1, r0);
						point_editing_ss += rd;
						
						point_editing_mx = _mx;
						point_editing_my = _my;
						
						addCurrentHotkey(name, [[key_get_name(0, MOD_KEY.shift), "Snap Angle"]]);
						
						for( var i = 0, n = array_length(point_selecting); i < n; i++ ) {
							var _a = point_selecting[i];
							var p  = _points[_a];
							p[2] = array_safe_get(point_edit_value[_a], 2, 0) + point_editing_ss;
							
							if(key_mod_press(SHIFT)) 
								p[2] = value_snap(p[2], 15);
						}
						
						inputs[14].setValue(_points);
						triggerRender();
						
						if(mouse_lpress()) {
							anchor_freeze  = 1;
							point_sel_edit = undefined;
							UNDO_HOLDING   = false;
						}
						break;
						
					case 1 : // scale
						draw_set_color(COLORS._main_accent);
						draw_line_dashed(point_editing_cx, point_editing_cy, _mx, _my);
						
						var s0 = point_distance(point_editing_cx, point_editing_cy, point_editing_mx, point_editing_my);
						var s1 = point_distance(point_editing_cx, point_editing_cy, _mx, _my);
						var sd = s1 / s0;
						
						for( var i = 0, n = array_length(point_selecting); i < n; i++ ) {
							var _a = point_selecting[i];
							var p  = _points[_a];
							p[3] = array_safe_get(point_edit_value[_a], 3, 1) * sd;
						}
						
						inputs[14].setValue(_points);
						triggerRender();
						
						if(mouse_lpress()) {
							anchor_freeze  = 1;
							point_sel_edit = undefined;
							UNDO_HOLDING   = false;
						}
						break;
				}
				
				if(active) {
					if(key_press(ord("R"))) {
						point_sel_edit   = 0;
						point_editing_ss = 0;
						point_editing_mx = _mx;
						point_editing_my = _my;
						point_editing_cx = _cx;
						point_editing_cy = _cy;
						point_edit_value = variable_clone(_points);
						
					} else if(key_press(ord("S"))) {
						point_sel_edit   = 1;
						point_editing_mx = _mx;
						point_editing_my = _my;
						point_editing_cx = _cx;
						point_editing_cy = _cy;
						point_edit_value = variable_clone(_points);
						
					}
				}
			}
			
			if(_show_selecting) {
				if(panel != noone && anchor_freeze == 0 && panel.selection_selecting && hv == undefined) {
					var sx0 = panel.selection_x0;
					var sy0 = panel.selection_y0;
					var sx1 = panel.selection_x1;
					var sy1 = panel.selection_y1;
					
					point_selecting = [];
					
					for( var i = 0, n = array_length(_points); i < n; i++ ) {
						var p = _points[i];
						
						if(point_in_rectangle(p[0], p[1], sx0, sy0, sx1, sy1))
							array_push(point_selecting, i);
					}
					
				}
				
				if(mouse_lrelease()) 
					anchor_freeze = 0;
				
				var rotRad = ui(20);
				for( var i = 0, n = array_length(point_selecting); i < n; i++ ) {
					var _a = point_selecting[i];
					var p  = _points[_a];
					
					var ax = _x + p[0] * _s;
					var ay = _y + p[1] * _s;
					
					draw_anchor(0, ax, ay, ui(8), 2);
					
					var _sl = array_length(p);
					if(array_length(p) > 2) {
						draw_set_color(COLORS._main_accent);
						draw_circle(ax, ay, rotRad, true);
						
						var rx = ax + lengthdir_x(rotRad, p[2]);
						var ry = ay + lengthdir_y(rotRad, p[2]);
						draw_circle(rx, ry, ui(4), false);
					}
				}
				
			}
			
		}
		
		switch(_distType) {
			case 0: case 1: case 2: drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));          break;
			case 4:                 drawOverlayInput(inputs[19].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, _params)); break;
		}
		
		drawOverlayInput(inputs[29].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, current_data[1]));
		
		return w_hovering;
	}
	
	static onValueUpdate = function(index) {
		if(index == 15) {
			var _arr = getInputData(15);
			inputs[0].array_depth = _arr;
			
			update();
		}
	}
	
	////- PROCESS
	
	static processData = function(_outData, _data, _array_index) {
		#region data
			var seed       = _data[10];
			
			var _inSurf    = _data[ 0];
			var _dim       = _data[ 1];
			var _arr       = _data[15];
			var arrId      = _data[24];
			var arrTex     = _data[25], useArrTex = is_surface(arrTex);
			var arrAnim    = _data[26];
			var arrAnimI   = _data[63];
			var arrAnimEnd = _data[27];
			
			var _dist      = _data[ 6];
			var _area      = _data[ 5];
			var _distMap   = _data[13];
			var _distData  = _data[14];
			var useV       = _data[17];
			var _scat      = _data[ 9];
			var uniAut     = _data[31];
			var _amount    = _data[ 2];
			var uniAmo     = _data[30];
			var cirRng     = _data[35];
			var poisDist   = _data[44];
			var attmp      = _data[46];
			
			var path       = _data[19];
			var pthSpac    = _data[38];
			var pathRot    = _data[20];
			var pathRng    = _data[45];
			var pathShf    = _data[21];
			var pathDis    = _data[22];
			
			var pweiRng    = _data[62];
			var pweiSca    = _data[60];
			var pweiGra    = _data[61];
			
			var anchor     = _data[40];
			var posWig     = _data[33];
			var posShf     = _data[36];
			var posShfMap  = _data[49]; posShiftSamp.setSurface(posShfMap);
			var posOff     = _data[50];
			var posOffMap  = _data[51]; posOffSamp.setSurface(posOffMap);
			var posExt     = _data[37];
			var shfRad     = _data[39];
			
			var _rotation  = _data[48];
			var rotMap     = _data[59]; rotSamp.setSurface(rotMap);
			var _pint      = _data[ 7];
			var _rota      = _data[ 4];
			var rotOff     = _data[52];
			var rotOffMap  = _data[53]; rotOffSamp.setSurface(rotOffMap);
			var uniRot     = _data[32];
			
			var _scale     = _data[ 3];
			var scaOff     = _data[54];
			var scaOffMap  = _data[55]; scaOffSamp.setSurface(scaOffMap);
			var scaRan     = _data[57];
			var _unis      = _data[ 8];
			var uniSca     = _data[34];
			var scalSam    = _data[43]; scalSamp.setSurface(scalSam);
			
			var color      = _data[11];
			var clr_map    = _data[28];
			var clr_rng    = _data[29];
			var clr_shf    = _data[58];
			
			var alpha      = _data[12];
			var mulpA      = _data[16];
			var sampSrf    = _data[41]; surfSamp.setSurface(sampSrf);
			var sampAnc    = _data[47];
			var sampWig    = _data[42];
			
			var blend      = _data[18];
			var sortY      = _data[23];
			var _tile      = _data[56];
		#endregion
		
		#region visible
			update_on_frame = _arr && (arrAnim[0] != 0 || arrAnim[1] != 0);
			
			inputs[0].array_depth = bool(_arr);
			
			inputs[13].setVisible(_dist == 2,   _dist == 2);
			inputs[14].setVisible(_dist == 3,   _dist == 3);
			inputs[17].setVisible(_dist == 3 || _dist == 4);
			inputs[ 9].setVisible(_dist != 2 && _dist != 3);
			inputs[19].setVisible(_dist == 4,   _dist == 4);
			inputs[20].setVisible(_dist == 4);
			inputs[45].setVisible(_dist == 4);
			inputs[21].setVisible(_dist == 4 && pthSpac == 0);
			inputs[22].setVisible(_dist == 4);
			inputs[38].setVisible(_dist == 4 && _scat == 0);
			inputs[46].setVisible(_dist == 2);
			
			inputs[24].setVisible(_arr == 3,    _arr  == 3);
			inputs[25].setVisible(_arr == 4,    _arr  == 4);
			inputs[26].setVisible(_arr);
			inputs[27].setVisible(_arr);
			
			inputs[ 5].setVisible(_dist <  3);
			inputs[ 2].setVisible(
				(_dist == 2) || 
				(_dist == 4) || 
				(_dist != 3 && _scat != 2)
			);
			
			inputs[44].setVisible((_dist == 0 || _dist == 1 || _dist == 5) && (_scat == 2));
			
			inputs[30].setVisible(false);
			inputs[31].setVisible(false);
			inputs[32].setVisible(false);
			inputs[34].setVisible(false);
			inputs[35].setVisible(false);
			
			if(_dist == 0 && _scat == 0) {
				if(_area[AREA_INDEX.shape] == AREA_SHAPE.elipse) {
					inputs[ 2].setVisible( uniAut);
					inputs[30].setVisible(!uniAut);
					inputs[31].setVisible( true);
					inputs[32].setVisible(!uniAut);
					inputs[34].setVisible(!uniAut);
					inputs[35].setVisible(!uniAut);
					
				} else {
					inputs[ 2].setVisible(false);
					inputs[30].setVisible( true);
				}
				
			} else if(_dist == 5) {
				inputs[ 2].setVisible(_scat == 1);
				inputs[30].setVisible(_scat == 0);
			}
		#endregion
		
		var iSca = 2 + array_get_index(useV, "Scale");
		var iRot = 2 + array_get_index(useV, "Rotation");
		var iCol = 2 + array_get_index(useV, "Color");
		var iAlp = 2 + array_get_index(useV, "Alpha");
		var iArr = 2 + array_get_index(useV, "Array Index");
		var iDef = 2 + array_get_index(useV, "Depth");
		
		var _dyna     = false;
		var surfArray = is_array_safe(_inSurf);
		var _arrLen   = array_safe_length(_inSurf);
		if(surfArray && array_empty(_inSurf)) return _outData;
		
		#region cache value
			surface_size_map  = {};
			surface_valid_map = {};
			
			if(surfArray) {
				for( var i = 0; i < _arrLen; i++ ) {
					var _ins = array_safe_get_fast(_inSurf, i);
					_dyna = _dyna || is(_ins, dynaSurf);
					surface_valid_map[$ _ins] = is_surface(_ins);
					surface_size_map[$ _ins]  = surface_get_dimension(_ins);
				}
				
			} else {
				_dyna = is(_inSurf, dynaSurf);
				surface_valid_map[$ _inSurf] = is_surface(_inSurf);
				surface_size_map[$ _inSurf]  = surface_get_dimension(_inSurf);
			}
			
			color.cache();
		#endregion
		
		#region data
			var _posDist = [];
			
			switch(_dist) {
				case NODE_SCATTER_DIST.area : 
					if(_scat == 0 && (!uniAut || _area[AREA_INDEX.shape] == AREA_SHAPE.rectangle)) 
						_amount = uniAmo[0] * uniAmo[1];
					
					if(_scat == 2) {
						var _points = area_get_random_point_poisson_c(_area, poisDist, seed);
						_amount = array_length(_points);
					}
					break;
					
				case NODE_SCATTER_DIST.map : 
					if(!is_surface(_distMap))
						return _outData;
					
					scatter_mapp = get_points_from_dist(_distMap, _amount, seed, attmp, scatter_mapp);
					scatter_map  = _distMap;
					scatter_maps = seed;
					scatter_mapa = _amount;
					
					_posDist = scatter_mapp;
					break;
				
				case NODE_SCATTER_DIST.data : 
					_amount = array_length(_distData);
					break;
				
				case NODE_SCATTER_DIST.path : 
					if(!is_path(path)) return _outData;
				
					var _pathProgress = 0;
					var path_amount   = has(path, "getLineCount")? path.getLineCount() : 1;
					var _pre_amount   = _amount;
					_amount *= path_amount;
					
					var path_line_index = 0;
					pweiGra.cache();
					break;
					
				case NODE_SCATTER_DIST.tile : 
					if(_scat == 0) _amount = uniAmo[0] * uniAmo[1];
					
					if(_scat == 2) {
						var _area   = [ _dim[0] / 2, _dim[1] / 2, _dim[0] / 2, _dim[1] / 2, 0 ];
						var _points = area_get_random_point_poisson_c(_area, poisDist, seed);
						_amount = array_length(_points);
					}
					break;
				
			}
		
			var _sed     = seed;
			var _sct     = array_verify(_outData[1], _amount);
			var _sct_len = 0;
			
			random_set_seed(_sed);
			
			var _wigX = posWig[0] != 0 || posWig[1] != 0;
			var _wigY = posWig[2] != 0 || posWig[3] != 0;
			
			var _scaUniX = _scale[0] == _scale[1];
			var _scaUniY = _scale[2] == _scale[3];
			
			var _alpUni = alpha[0] == alpha[1];
			
			var _clrMap = inputs[11].attributes.mapped;
			var _clrUni = color.keyLength == 1;
			var _clrSin = color.evalFast(0);
			
			var _useAtl = outputs[1].visible;
			var _datLen = array_length(scatter_data);
			
			var _p = [ 0, 0 ];
		#endregion
		
		var _outSurf = _outData[0];
		
		surface_set_shader(_outSurf, _dyna? sh_sample_shape : sh_sample);
			shader_set_interpolation(_inSurf, _dim);
			DRAW_CLEAR
			
			switch(blend) {
				case 0 :
					if(mulpA) BLEND_ALPHA_MULP
					else      BLEND_ALPHA
					break;
					
				case 1 : 
					BLEND_ADD 
					break;
					
				case 2 : 
					BLEND_ALPHA_MULP
					gpu_set_blendequation(bm_eq_max);
					break;
			}
			
			var positions = array_create(_amount);
			var posIndex  = 0;
			
			var  i  = -1;
			var _ww = _dim[0];
			var _hh = _dim[1];
			var uniAmoX = uniAmo[0];
			var uniAmoY = uniAmo[1];
			
			var _w2 = _ww / 2;
			var _h2 = _hh / 2;
			var _wa = _ww / uniAmoX;
			var _ha = _hh / uniAmoY;
			
			var sp = [0,0];
			var pp = new PathPoint();
			var _atl, _csed;
			var _x, _y, _v;
			
			var scaleX = _scaUniX? _scale[0] : undefined;
			var scaleY = _scaUniY? _scale[2] : undefined;
			
			var blnd   = ca_white;
			
			repeat(_amount) {
				i++;
				_csed = _sed + i * 100 * pi;
				random_set_seed(_csed);
				
				_v = noone;
				_x = 0;
				_y = 0;
				
				var _scx = scaleX ?? random_range_seed(_scale[0], _scale[1], _csed++);
				var _scy = scaleY ?? random_range_seed(_scale[2], _scale[3], _csed++);
				
				////- =Position
				switch(_dist) { // Distribute
					case NODE_SCATTER_DIST.area : 
						if(_scat == 2) {
							var _p = _points[i];
							_x = _p[0];
							_y = _p[1];
							break;
						}
						
						if(_scat == 0) {
							var _axc = _area[AREA_INDEX.center_x];
							var _ayc = _area[AREA_INDEX.center_y];
							var _aw  = _area[AREA_INDEX.half_w], _aw2 = _aw * 2;
							var _ah  = _area[AREA_INDEX.half_h], _ah2 = _ah * 2;
							var _ax0 = _axc - _aw, _ax1 = _axc + _aw;
							var _ay0 = _ayc - _ah, _ay1 = _ayc + _ah;
							
							var _acol = i % uniAmoX;
							var _arow = floor(i / uniAmoX);
								
							if(_area[AREA_INDEX.shape] == AREA_SHAPE.rectangle) {
								_x = uniAmoX == 1? _axc : _ax0 + (_acol + 0.5) * _aw2 / uniAmoX;
								_y = uniAmoY == 1? _ayc : _ay0 + (_arow + 0.5) * _ah2 / uniAmoY;
								
							} else if(_area[AREA_INDEX.shape] == AREA_SHAPE.elipse) {
								if(uniAut) {
									sp = area_get_random_point(_area, _dist, _scat, i, _amount, _csed++, sp);
									_x = sp[0];
									_y = sp[1];
									
								} else {
									var _ang = lerp(cirRng[0], cirRng[1], _acol / uniAmoX)
									              + _arow * uniRot;
									var _rad = uniAmoY == 1? 0.5 : _arow / (uniAmoY - 1);
									
									_x = _axc + lengthdir_x(_rad * _aw, _ang);
									_y = _ayc + lengthdir_y(_rad * _ah, _ang);
									
									_scx += _arow * uniSca[0];
									_scy += _arow * uniSca[1];
								}
							}
						} else {
							sp = area_get_random_point(_area, _dist, _scat, i, _amount, _csed++, sp);
							_x = sp[0];
							_y = sp[1];
						}
						break;
						
					case NODE_SCATTER_DIST.border : 
						sp = area_get_random_point(_area, _dist, _scat, i, _amount, _csed++, sp);
						_x = sp[0];
						_y = sp[1];
						break;
						
					case NODE_SCATTER_DIST.map : 
						var mapdat = array_safe_get_fast(_posDist, i);
						if(array_invalid(mapdat) || mapdat[0] == undefined) continue;
						
						_x = _area[0] + _area[2] * (mapdat[0] * 2 - 1.);
						_y = _area[1] + _area[3] * (mapdat[1] * 2 - 1.);
						break;
						
					case NODE_SCATTER_DIST.data : 
						var cusdat = array_safe_get_fast(_distData, i);
						if(!is_array(cusdat)) continue;
						_v = cusdat;
						
						_x = array_safe_get_fast(cusdat, 0);
						_y = array_safe_get_fast(cusdat, 1);
						break;
						
					case NODE_SCATTER_DIST.path : 
						if(_scat == 0) {
							switch(pthSpac) {
								case 0 :
									_pathProgress = i / max(1, _pre_amount);
									_pathProgress = frac(_pathProgress + pathShf);
									break;
									
								case 1 :
									_pathProgress = i / max(1, _pre_amount - 1);
									break;
									
								case 2 :
									_pathProgress = (i + 0.5) / max(1, _pre_amount);
									break;
									
							}
							
						} else {
							_pathProgress = random_seed(1, _sed++);
							_pathProgress = frac(_pathProgress + pathShf);
						}
						
						if(_pathProgress < pathRng[0] || _pathProgress > pathRng[1]) {
							_scx = 0;
							_scy = 0;
						}
						
						pp = path.getPointRatio(_pathProgress, path_line_index, pp);
						_x = pp.x + random_range_seed(-pathDis, pathDis, _csed++);
						_y = pp.y + random_range_seed(-pathDis, pathDis, _csed++);
						_v = [0, 0, pp.w];
						
						var weiNor = (pp.w - pweiRng[0]) / (pweiRng[1] - pweiRng[0]);
						
						var weiSca = lerp(pweiSca[0], pweiSca[1], weiNor);
						_scx *= weiSca;
						_scy *= weiSca;
						
						var weiClr = pweiGra.evalFast(clamp(weiNor, 0, 1));
						blnd = weiClr;
						break;
						
					case NODE_SCATTER_DIST.tile : 
						if(_scat == 0) {
							var _acol =       i % uniAmoX;
							var _arow = floor(i / uniAmoX);
								
							_x = uniAmoX == 1? _w2 : (_acol + 0.5) * _wa;
							_y = uniAmoY == 1? _h2 : (_arow + 0.5) * _ha;
								
						} else if(_scat == 1) {
							_x = random_range_seed(0, _ww, _csed++);
							_y = random_range_seed(0, _hh, _csed++);
							
						} else if(_scat == 2) {
							var _p = _points[i];
							_x = _p[0];
							_y = _p[1];
						}
						break;
				} // Distribute
				
				if(_wigX) _x += random_range_seed(posWig[0], posWig[1], _csed++);
				if(_wigY) _y += random_range_seed(posWig[2], posWig[3], _csed++);
			
				var v = posShiftSamp.active? posShiftSamp.getPixelNorm(_x, _y) : 1;
				_x += posShf[0] * i * v;
				_y += posShf[1] * i * v;
				
				var v  = posOffSamp.active? posOffSamp.getPixelNorm(_x, _y) : 1;
				var of = random_seed(1, _csed++);
				_x += lerp(posOff[0], posOff[1], of) * v;
				_y += lerp(posOff[2], posOff[3], of) * v;
				
				var shrRad = random_range_seed(shfRad[0], shfRad[1], _csed++);
				var shrAng = point_direction(_x, _y, _area[0], _area[1]);
				_x -= lengthdir_x(shrRad, shrAng);
				_y -= lengthdir_y(shrRad, shrAng);
				
				////- =Rotation
				var _r  = (_pint? point_direction(_area[0], _area[1], _x, _y) : 0) + rotation_random_eval(_rota, _csed++, i);
				    _r += _rotation;
				    
				if(iRot > 1 && _v != noone)
					_r += array_safe_get_fast(_v, iRot, 0);
					
				if(_dist == NODE_SCATTER_DIST.path && pathRot) {
					var pr1 = clamp(_pathProgress + 0.01, 0, 1);
					var pr0 = pr1 - 0.02;
					
					var p0 = path.getPointRatio(pr0, path_line_index);
					var p1 = path.getPointRatio(pr1, path_line_index);
					
					var dirr = point_direction(p0.x, p0.y, p1.x, p1.y);
					_r += dirr;
				}
				
				var v = rotSamp.active? rotSamp.getPixelNorm(_x, _y) : 1;
				_r *= v;
				
				var v = rotOffSamp.active? rotOffSamp.getPixelNorm(_x, _y) : 1;
				_r   += rotation_random_eval(rotOff, _csed++, i) * v;
				
				////- =Scale
				if(iSca > 1 && _v != noone) {
					var vSca = array_safe_get_fast(_v, iSca, 1);
					_scx *= vSca;
					_scy *= vSca;
				}
				
				if(scalSamp.active) {
					var _samC = scalSamp.getPixelNorm(_x, _y);
					_scx *= _samC;
					_scy *= _samC;
				}
				
				var v  = scaOffSamp.active? scaOffSamp.getPixelNorm(_x, _y) : 1;
				var of = random_seed(1, _csed++);
				_scx  += lerp(scaOff[0], scaOff[1], of) * v;
				_scy  += lerp(scaOff[2], scaOff[3], of) * v;
				
				var _scalRand = random_range_seed(scaRan[0], scaRan[1], _csed++);
				_scx *= _scalRand;
				_scy *= _scalRand;
				
				if(_unis) {
					_scy = max(_scx, _scy);
					_scx = _scy;
				}
				
				////- =Surface
				var surf = _inSurf;
				var ind  = 0;
				
				if(surfArray) {
					random_set_seed(_csed++);
					
					if(is(_inSurf, ArrayObject) && _arr == 2) {
						surf = _inSurf.getElementRandom();
						
					} else {
						switch(_arr) { 
							case 1 : ind  = safe_mod(i, _arrLen);             break;
							case 2 : ind  = irandom(_arrLen - 1);             break;
							case 3 : ind  = array_safe_get_fast(arrId, i, 0); break;
							case 4 : if(useArrTex) ind = colorBrightness(surface_get_pixel(arrTex, _x, _y)) * (_arrLen - 1); break;
						}
						
						if(arrAnim[0] != 0 || arrAnim[1] != 0) {
							var _arrAnim_spd = random_range_seed(arrAnim[0], arrAnim[1], _csed++);
							if(arrAnimI) _arrAnim_spd = round(_arrAnim_spd);
							
							var _animInd     = ind + CURRENT_FRAME * _arrAnim_spd;
							
							switch(arrAnimEnd) {
								case 0 : ind = pmod(_animInd, _arrLen); break;
									
								case 1 :
									if(_arrLen == 1) break;
									var pp = pmod(_animInd, _arrLen * 2 - 1);
									ind = pp < _arrLen? pp : _arrLen * 2 - pp;
									break;
									
								case 2 : ind = _animInd; break;
								case 3 : ind = clamp(_animInd, 0, _arrLen - 1); break;
							}
						}
						
						if(iArr > 1 && _v != noone) 
							ind = safe_mod(array_safe_get_fast(_v, iArr, ind), _arrLen);
							
						surf = array_safe_get_fast(_inSurf, ind, 0); 
					}
				}
				
				if(surf == 0 || !surface_valid_map[$ surf]) continue;
				
				var dim = surface_size_map[$ surf];
				var sw  = dim[0];
				var sh  = dim[1];
				
				////- =Position
				var _shf_x = sw * _scx * anchor[0];
				var _shf_y = sh * _scy * anchor[1];
				
				var _rawx = _x - _shf_x;
				var _rawy = _y - _shf_y;
				
				if(_r == 0) {
					_x -= _shf_x;
					_y -= _shf_y;
					
				} else {
					_p = point_rotate(_x - _shf_x, _y - _shf_y, _x, _y, _r, _p);
					_x = _p[0];
					_y = _p[1];
				}
				
				if(posExt) { 
					_x = round(_x); 
					_y = round(_y); 
				}
				
				////- =Color
				var grSamp = random_seed(1, _sed++);
				
				var clr = _clrSin;
				     if( _clrMap) clr = evaluate_gradient_map(grSamp, color, clr_map, clr_rng, inputs[11], true);
				else if(!_clrUni) clr = color.evalFast(pfract(random_seed(1, _csed++) + clr_shf));
				
				var alp = _alpUni? alpha[0] : random_range_seed(alpha[0], alpha[1], _csed++);
				
				if(iCol > 1 && _v != noone) 
					clr = colorMultiply(clr, array_safe_get_fast(_v, iCol, cola(c_white, 1)));
				
				if(surfSamp.active) {
					var _samx = _rawx + random_range_seed(sampWig[0], sampWig[1], _csed++);
					var _samy = _rawy + random_range_seed(sampWig[2], sampWig[3], _csed++);
					_samx += sampAnc[0] * _shf_x * 2;
					_samy += sampAnc[1] * _shf_y * 2;
					
					var _samC = surfSamp.getPixel(_samx, _samy);
					clr =  colorMultiply(clr, _samC);
					alp *= _color_get_alpha(_samC);
				}
				
				if(blnd != ca_white)
					clr =  colorMultiply(clr, blnd);
				
				if(iAlp > 1 && _v != noone) 
					alp += array_safe_get_fast(_v, iAlp, 0);
					
				////- =Atlas
				_atl = _sct_len >= _datLen? 0 : scatter_data[_sct_len];
				if(!is(_atl, SurfaceAtlasFast))  _atl = new SurfaceAtlasFast(surf, _x, _y, _r, _scx, _scy, clr, alp);
				else						     _atl.set(surf, _x, _y, _r, _scx, _scy, clr, alp);
				
				_atl.w = sw;
				_atl.h = sh;
				
				_sct[_sct_len] = _atl;
				_sct_len++;
				
				if(_dist == NODE_SCATTER_DIST.path)
					path_line_index = floor(i / _pre_amount);
				
				_atl.depth = _atl.y;
				if(iDef > 1 && _v != noone)
					_atl.depth = array_safe_get_fast(_v, iSca, 1);
				
			}
			
			array_resize(_sct, _sct_len);
			if(sortY) array_sort(_sct, function(a1, a2) /*=>*/ {return sign(a1.depth - a2.depth)});
			
			var i = 0;
			
			var tlx = _tile & 0b01;
			var tly = _tile & 0b10;
			var tla = tlx && tly;
			var sortOverlay  = [];
			var sortUnderlay = [];
			
			repeat(_sct_len) {
				var _atl = _sct[i++];
				
				surf = _atl.surface;
				_x   = _atl.x;
				_y	 = _atl.y;
				_scx = _atl.sx;
				_scy = _atl.sy;
				_r	 = _atl.rotation;
				clr	 = _atl.blend; 
				alp	 = _atl.alpha;
				
				if(_dyna) surf.draw(_x, _y, _scx, _scy, _r, clr, alp);
				else      draw_surface_ext(surf, _x, _y, _scx, _scy, _r, clr, alp);
				
				if(_tile == 0) continue;
				
				var _sw = _atl.w * _scx;
				var _sh = _atl.h * _scy;
				
				if(_dyna) {
					if(tlx && _x < _sw)                       surf.draw(_x + _ww, _y,       _scx, _scy, _r, clr, alp);
					if(tly && _y < _sh)                       surf.draw(      _x, _y + _hh, _scx, _scy, _r, clr, alp);
					if(tla && _x < _sw && _y < _sh)           surf.draw(_x + _ww, _y + _hh, _scx, _scy, _r, clr, alp);
					
					if(tlx && _x > _ww-_sw)                   surf.draw(_x - _ww, _y,       _scx, _scy, _r, clr, alp);
					if(tly && _y > _hh-_sh)                   surf.draw(_x,       _y - _hh, _scx, _scy, _r, clr, alp);
					if(tla && (_x > _ww-_sw || _y > _hh-_sh)) surf.draw(_x - _ww, _y - _hh, _scx, _scy, _r, clr, alp);
					
				} else {
					if(tlx && _x < _sw)
						draw_surface_ext(surf, _x + _ww, _y, _scx, _scy, _r, clr, alp);
						
					if(tly && _y < _sh) {
						draw_surface_ext(surf, _x, _y + _hh, _scx, _scy, _r, clr, alp);
					    if(sortY) array_push(sortOverlay, [surf, _x, _y + _hh, _scx, _scy, _r, clr, alp]); 
					}
						
					if(tla) {
						if(_x < _sw && _y < _sh) {
							draw_surface_ext(surf, _x + _ww, _y + _hh, _scx, _scy, _r, clr, alp);
						    if(sortY) array_push(sortOverlay, [surf, _x + _ww, _y + _hh, _scx, _scy, _r, clr, alp]); 
						}
						
						if(_x > _ww-_sw && _y < _sh) {
							draw_surface_ext(surf, _x - _ww, _y + _hh, _scx, _scy, _r, clr, alp);
						    if(sortY) array_push(sortOverlay, [surf, _x - _ww, _y + _hh, _scx, _scy, _r, clr, alp]); 
						}
					}
					
					if(tlx && _x > _ww-_sw)
						draw_surface_ext(surf, _x - _ww, _y,       _scx, _scy, _r, clr, alp);
						
					if(tly && _y > _hh-_sh) {
						if(!sortY) draw_surface_ext(surf, _x, _y - _hh, _scx, _scy, _r, clr, alp);
						else array_push(sortUnderlay, [surf, _x, _y - _hh, _scx, _scy, _r, clr, alp]);
					}
					
					if(tla) {
						if(_x < _sw || _y > _hh-_sh) {
							if(!sortY) draw_surface_ext(surf, _x + _ww, _y - _hh, _scx, _scy, _r, clr, alp);
							else array_push(sortUnderlay, [surf, _x + _ww, _y - _hh, _scx, _scy, _r, clr, alp]);
						}
						
						if(_x > _ww-_sw && _y < _sh) {
							draw_surface_ext(surf, _x - _ww, _y + _hh, _scx, _scy, _r, clr, alp);
						    if(sortY) array_push(sortOverlay, [surf, _x - _ww, _y + _hh, _scx, _scy, _r, clr, alp]); 
						}
					}
				}
			}
			
			for( var i = 0, n = array_length(sortOverlay); i < n; i++ ) {
				var _s = sortOverlay[i];
				draw_surface_ext(_s[0], _s[1], _s[2], _s[3], _s[4], _s[5], _s[6], _s[7]);
			}
			
			BLEND_NORMAL
			gpu_set_blendequation(bm_eq_add);
			
			gpu_set_blendmode_ext_sepalpha(bm_inv_dest_alpha, bm_dest_alpha, bm_src_alpha, bm_dest_alpha);
			for( var i = 0, n = array_length(sortUnderlay); i < n; i++ ) {
				var _s = sortUnderlay[i];
				draw_surface_ext(_s[0], _s[1], _s[2], _s[3], _s[4], _s[5], _s[6], _s[7]);
			}
			
			BLEND_NORMAL
			gpu_set_tex_filter(false);
		surface_reset_shader(); 
		
		scatter_data = _sct;
		
		_outData[0] = _outSurf;
		_outData[1] = _sct;
		
		return _outData;
	}
}