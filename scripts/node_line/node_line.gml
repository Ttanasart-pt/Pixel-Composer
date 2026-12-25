#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Line", "Data Type > Toggle",  "D", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[27].setValue((_n.inputs[27].getValue() + 1) % 4); });
		addHotkey("Node_Line", "Fix Length > Toggle", "F", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[19].setValue((_n.inputs[19].getValue() + 1) % 2); });
		addHotkey("Node_Line", "1px Mode > Toggle",   "1", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[17].setValue((_n.inputs[17].getValue() + 1) % 2); });
	});
	
	function __LinePoint(_x, _y, _prog, _progCrop, _weight = 1) constructor {
		x        = _x;
		y        = _y;
		w        = _weight;
		prog     = _prog;
		progCrop = _progCrop;
		
		static clone    = function( ) /*=>*/ {return new __LinePoint(x, y, prog, progCrop, w)};
		static toString = function( ) /*=>*/ {return $"[{prog}/{progCrop}]({x},{y},{w})"};
		static equalTo  = function(p) /*=>*/ {return x == p.x && y == p.y};
	}
	
#endregion

function Node_Line(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {	
	name = "Draw Line";
	
	newInput(39, nodeValue_Seed());
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput(30, nodeValue_Bool(    "Use Path Bounding Box", false    ));
	newInput(59, nodeValue_Bool(    "Combine Array",         false    ));
	newInput(31, nodeValue_IPadding("Padding",              [0,0,0,0] ))
	newInput(16, nodeValue_Bool(    "Width Pass",            false    ));
	newInput(58, nodeValue_EScroll( "Width Blend Mode", 0, [ "Normal", "Add", "Max" ] ));
	
	////- =Background
	newInput( 1, nodeValue_EButton( "Background",    2, [ "None", "Solid", "Surface" ] ));
	newInput(48, nodeValue_Color(   "BG Color",      ca_black ));
	newInput(49, nodeValue_Surface( "BG Surface"              ));
	newInput(50, nodeValue_EScroll( "BG Blend Mode", 0, [ "Override", "Max" ] ));
	
	////- =Line Data
	newInput(27, nodeValue_EScroll(  "Data Type",      1, [ "Line", "Path", "Segments", "Two points" ]));
	newInput( 6, nodeValue_Rotation( "Rotation",       0     ));
	newInput( 7, nodeValue_Path(     "Path"                  ));
	newInput(28, nodeValue_Vector(   "Segment"               )).setArrayDepth(2);
	newInput(32, nodeValue_Vec2(     "Start Point",   [0,.5] )).useUnit();
	newInput(33, nodeValue_Vec2(     "End Point",     [1,.5] )).useUnit();
	newInput(35, nodeValue_Bool(     "Loop",           false ));
	newInput(19, nodeValue_Bool(     "Fix Length",     false )).setTooltip("Fix length of each segment instead of segment count.");
	newInput( 2, nodeValue_ISlider(  "Segment",        8, [1,32,.1] )).setPieMenu();
	newInput(20, nodeValue_Float(    "Segment Length", 8        ));
	
	////- =Width
	newInput(17, nodeValue_Bool(  "1px Mode",             false      )).setPieMenu().setTooltip("Render pixel perfect 1px line.");
	newInput( 3, nodeValue_Range( "Width",               [2,2], true )).setPieMenu().setCurvable(11, CURVE_DEF_11);
	newInput(12, nodeValue_Bool(  "Span Width over Path", false      )).setTooltip("Apply the full 'Width Curve' to the trimmed path.");
	
		////- =/Weight
	newInput(36, nodeValue_Bool(  "Apply Weight",     false ));
	newInput(70, nodeValue_Bool(  "Normalize Weight",  true ));
	newInput(62, nodeValue_Range( "Normalized Range", [0,1] )).setCurvable(63, CURVE_DEF_01);
	
	////- =Line Settings
	newInput( 8, nodeValue_SliRange( "Range",         [0,1] )).setPieMenu().setInternalName("path_range").setTooltip("Range of the path to draw.");
	newInput(25, nodeValue_Bool(     "Invert",        false )).setInternalName("path_invert");
	newInput( 9, nodeValue_Float(    "Shift",         0     )).setPieMenu().setInternalName("path_shift");
	newInput(26, nodeValue_Bool(     "Clamp Range",   false )).setInternalName("path_range_clamped");
	
	////- =Dash Line
	newInput(46, nodeValue_Bool(  "Dash",          false    ));
	newInput(44, nodeValue_Vec4(  "Dash Line",    [0,0,0,0], { linkable: false, drawType: "dash", draw_label: false } ));
	newInput(45, nodeValue_Float( "Dash Shift",    0        ));
	
	////- =Wiggle
	newInput(47, nodeValue_Bool(    "Use Wiggle",  false         ));
	newInput( 5, nodeValue_Seed(,    "Wiggle Seed"                ));
	newInput( 4, nodeValue_Range(   "Amplitude",   [4,4], true   )).setInternalName("wig_amplitude").setCurvable(53, CURVE_DEF_11);
	newInput(51, nodeValue_Slider(  "Frequency",   8, [0,32,.01] )).setInternalName("wig_frequency").setCurvable(54, CURVE_DEF_11);
	newInput(52, nodeValue_ISlider( "Detail",      4, [0,8,1]    )).setInternalName("wig_detail");
	newInput(55, nodeValue_Float(   "Phase",       0             )).setInternalName("wig_phase");
	newInput(56, nodeValue_Bool(    "Trim Range",  false         )).setInternalName("wig_trim_range");
	newInput(57, nodeValue_Bool(    "Trim Curve",  false         )).setInternalName("wig_trim_curve");
	
	////- =Segment Process
	newInput(67, nodeValue_Bool(    "Separate Segments", false   ));
	newInput(68, nodeValue_Range(   "Extension",    [1,1], true  ));
	newInput(69, nodeValue_RotRand( "Random Angle", ROTRAN_DEF_0 ));
	
	////- =Line Caps
	newInput(13, nodeValue_EButton( "Start Cap",     0, __enum_array_gen([ "None", "Round", "Tri", "Square" ], s_node_line_cap)));
	newInput(43, nodeValue_EButton( "End Cap",       0, __enum_array_gen([ "None", "Round", "Tri", "Square" ], s_node_line_cap)));
	newInput(14, nodeValue_ISlider( "Round Segment", 8, [2, 32, 0.1] ));
	
		////- =/Textured
	newInput(40, nodeValue_Surface(  "Start Cap"         )).setDrawGroup(0);
	newInput(41, nodeValue_Surface(  "End Cap"           )).setDrawGroup(0);
	newInput(42, nodeValue_Bool(     "Rotate Cap", true  ));
	newInput(60, nodeValue_RotRange( "Angles",     [0,0] ));
	newInput(61, nodeValue_Range(    "Offset",     [0,0] ));
	
	////- =Color
	newInput(10, nodeValue_Gradient( "Color over Length",    gra_white )).addShift(64).setPieMenu();
	newInput(24, nodeValue_Gradient( "Random Blend",         gra_white )).addShift(65);
	newInput(15, nodeValue_Bool(     "Span Color over Path", false     )).setTooltip("Apply the full 'color over length' to the trimmed path.");
	
		////- =/Weight
	newInput(37, nodeValue_Gradient( "Color Weight",         gra_white )).addShift(66);
	newInput(38, nodeValue_Vec2(     "Color Weight Range",   [0,1]     ));
	
		////- =/Texture
	newInput(18, nodeValue_Surface(  "Texture" ));
	newInput(21, nodeValue_Vec2(     "Texture Position",       [0,0] ));
	newInput(22, nodeValue_Rotation( "Texture Rotation",        0    ));
	newInput(23, nodeValue_Vec2(     "Texture Scale",          [1,1] ));
	newInput(29, nodeValue_Bool(     "Scale Texture to Length", true ));
	
	////- =Render
	newInput(34, nodeValue_EScroll( "SSAA", 0, [ "None", "2x", "4x", "8x" ] ));
	newInput(71, nodeValue_EScroll( "Lines Blend Mode", 0, [ "Normal", "Additive", "Max" ] ));
	// 71
	
	input_display_list = [ 39, 
		[ "Output",         true     ],  0, 30, 31, 16, 58, 
		[ "Background",    false     ],  1, 48, 49, 50, 
		[ "Line Data",     false     ], 27,  6,  7, 28, 32, 33, 35, 19,  2, 20, 
		
		[ "Width",         false     ], 17,  3, 11, 12, 
			[ "/Weight",    true, 36 ], 70, 62, 63, 
			
		[ "Line Settings", false     ],  8, 25,  9, 26, 
		[ "Dash",           true, 46 ], 44, 45, 
		[ "Wiggle",         true, 47 ],  5,  4, 53, 51, 54, 52, 55, 56, 57, 
		[ "Segment Process",true     ], 67, 68, 69, 
		
		[ "Line Cap",      false     ], 13, 43, 
			[ "/Textured", false     ], 40, 41, 42, 60, 61, 
			
		[ "Color",         false     ], [10, true], 64, -1, [24, true], 65, -1, 15, 
			[ "/Weight",    true     ], [37, true], 66, -1, 38, 
			[ "/Texture",   true     ], 18, 21, 22, 23, 29, 
		
		[ "Render",         true     ], 34, 71, 
	];
	
	newOutput( 0, nodeValue_Output( "Surface Out", VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "Width Pass",  VALUE_TYPE.surface, noone ));
	newOutput( 2, nodeValue_Output( "Line Data",   VALUE_TYPE.struct,  []    )).setVisible(false, false);
	
	////- Nodes
	
	lines        = [];
	line_data    = [];
	temp_surface = [ noone ];
	widthMap     = ds_map_create();
	__p = new PathPoint();
	
	attribute_surface_depth();
	attribute_interpolation(false, true);
	attribute_oversample();
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		draw_set_color(COLORS._main_icon);
		for( var i = 0, n = array_length(lines); i < n; i++ ) {
			var points = lines[i];
			if(array_length(points) < 2) continue;
				
			for( var j = 1; j < array_length(points); j++ ) {
				var x0 = _x + points[j-1].x * _s;
				var y0 = _y + points[j-1].y * _s;
				var x1 = _x + points[j  ].x * _s;
				var y1 = _y + points[j  ].y * _s;
				
				draw_line_width(x0, y0, x1, y1, ui(2));
			}
		}
		
		var _dtype = getInputData(27);
		
		if(_dtype == 1) {
			drawOverlayInput(inputs[7].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, _params));
			
		} else if(_dtype == 3) {
			drawOverlayInput(inputs[32].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
			drawOverlayInput(inputs[33].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
		}
		
		return w_hovering;
	}
	
	static onValueUpdate = function(index = 0) {
		if(index == 11) ds_map_clear(widthMap);
	}
	
	static processData = function(_outData, _data, _array_index) {
		#region data
			var _seed     = _data[39];
			
			var _bg       = _data[ 1];
			var _bgcol    = _data[48];
			var _bgSurf   = _data[49];
			var _bgBlnd   = _data[50];
			
			var _dim      = _data[ 0];
			var _pbbox    = _data[30];
			var _comArr   = _data[59];
			var _ppadd    = _data[31];
			var _colW     = _data[16];
			var _colWBld  = _data[58];
			
			var _dtype    = _data[27];
			var _ang      = _data[ 6];
			var _pat      = _data[ 7]; 
			var _segs     = _data[28];
			var _pnt0     = _data[32];
			var _pnt1     = _data[33];
			var _loop     = _data[35];
			var _fixL     = _data[19];
			var _seg      = _data[ 2] + 1;
			var _segL     = _data[20]; _segL = max(1, _segL);
			
			var _1px      = _data[17];
			var _wid      = _data[ 3];
			var _widc     = _data[11], _widcUse = inputs[3].attributes.curved;
			var _widap    = _data[12];
			
			var _wg2wid   = _data[36];
			var _wgNorm   = _data[70];
			var _wgRange  = _data[62];
			var _wgCuvdat = _data[63], _wgCurve = inputs[62].attributes.curved? new curveMap(_wgCuvdat) : undefined;
			
			var _ratio    = _data[ 8];
			var _ratInv   = _data[25];
			var _shift    = _data[ 9];
			var _clamp    = _data[26];
			var _capS     = _data[13];
			var _capE     = _data[43];
			// var _capP     = _data[14];
			
			var _dashUse  = _data[46];
			var _dashPat  = _data[44];
			var _dashShf  = _data[45];
			
			var _wigUse   = _data[47];
			var _wigSed   = _data[ 5];
			var _wigA     = _data[ 4];
			var _wigAC    = getInputData(53), curve_wigA = inputs[ 4].attributes.curved? new curveMap(_wigAC)  : undefined;
			
			var _wigF     = _data[51];
			var _wigFC    = getInputData(54), curve_wigF = inputs[ 4].attributes.curved? new curveMap(_wigFC)  : undefined;
			
			var _wigI     = _data[52];
			var _wigP     = _data[55];
			var _wigTrmR  = _data[56];
			var _wigTrmC  = _data[57];
			
			var _segSep   = _data[67];
			var _extn     = _data[68];
			var _ranAng   = _data[69];
			
			var _color    = _data[10], _color_shf  = _data[64]; _color.cache();
			var _colb     = _data[24], _colb_shf   = _data[65]; _colb.cache();
			var _colP     = _data[15];
			var _wg2clr   = _data[37], _wg2clr_shf = _data[66]; _wg2clr.cache();
			var _wg2clrR  = _data[38];
			
			var _tex      = _data[18];
			var _texPos   = _data[21];
			var _texRot   = _data[22]; _texRot = degtorad(_texRot);
			var _texSca   = _data[23];
			var _scaleTex = _data[29];
			
			var _cap_st   = _data[40];
			var _cap_ed   = _data[41];
			var _cap_rt   = _data[42];
			var _cap_ang  = _data[60];
			var _cap_off  = _data[61];
			
			var _aa       = power(2, _data[34]);
			var _blnd     = _data[71];
		#endregion
		
		#region visible
			var _utex = inputs[18].value_from != noone;
		
			inputs[ 3].setVisible(!_1px);
			inputs[12].setVisible(!_1px);
			inputs[13].setVisible(!_1px);
			inputs[43].setVisible(!_1px);
			inputs[14].setVisible(!_1px);
			inputs[18].setVisible(!_1px);
			
			inputs[15].setVisible(!_utex);
			// inputs[16].setVisible(!_utex);
			inputs[58].setVisible(_colW);
			
			inputs[19].setVisible(          _dtype != 2);
			inputs[ 2].setVisible(!_fixL && _dtype != 2);
			inputs[20].setVisible( _fixL);
			
			inputs[ 6].setVisible(_dtype == 0);
			inputs[ 7].setVisible(_dtype == 1, _dtype == 1);
			inputs[28].setVisible(_dtype == 2, _dtype == 2);
			
			inputs[30].setVisible( _dtype == 1 || _dtype == 2);
			inputs[31].setVisible((_dtype == 1 || _dtype == 2) && _pbbox);
			
			inputs[32].setVisible(_dtype == 3);
			inputs[33].setVisible(_dtype == 3);
			
			inputs[48].setVisible(_bg == 1);
			inputs[49].setVisible(_bg == 2, _bg == 2);
			inputs[50].setVisible(_bg == 2);
			
			outputs[1].setVisible(_colW);
			
			if(_dtype == 1 && !is_path(_pat))  
				_dtype = 0;
				
			if(_dtype == 2 && (array_invalid(_segs) || array_invalid(_segs[0]))) 
				_dtype = 0; 
		#endregion
		
		#region line data
			random_set_seed(_seed);
			
			if(IS_FIRST_FRAME || inputs[11].is_anim)
				ds_map_clear(widthMap);
			
			var _surfDim = [ _dim[0], _dim[1] ];
			var __debug_timer = get_timer();
			
			var _rtStr = min(_ratio[0], _ratio[1]) + _shift;
			var _rtEnd = max(_ratio[0], _ratio[1]) + _shift;
			if(_clamp) {
				_rtStr = clamp(_rtStr, 0, 1);
				_rtEnd = clamp(_rtEnd, 0, 1);
			}
			
			var _rtRng = _rtEnd - _rtStr;
			if(_rtRng <= 0) {
				for( var i = 0, n = array_length(_outData); i < n; i++ ) 
					surface_clear(_outData[i]);
				return _outData;
			}
			
			var _useTex = !_1px && is_surface(_tex);
			if(_useTex) _1px = false; 
			
			if(_1px) {
				_capS = false; 
				_capE = false; 
			}
			
			var _pathData = [];
			var minx = 999999, miny = 999999, maxx = -999999, maxy = -999999;
			
			var _ox, _nx, _nx1, _oy, _ny, _ny1;
			var _ow, _nw, _oa, _na, _oc, _nc, _owg, _nwg;
			var _op, _np;
			var wmin = 0, wmax = 1;
			
			switch(_dtype) {
				case 0 :
				case 3 :
					var x0, y0, x1, y1;
					
					if(_dtype == 0) {
						_ang = (_ang % 360 + 360) % 360;
					
						var _0 = point_rectangle_overlap(_dim[0], _dim[1], (_ang + 180) % 360);
						var _1 = point_rectangle_overlap(_dim[0], _dim[1], _ang);
						x0 = _0[0]; 
						y0 = _0[1];
						x1 = _1[0]; 
						y1 = _1[1];
						
					} else if(_dtype == 3) {
						x0 = _pnt0[0]; 
						y0 = _pnt0[1];
						x1 = _pnt1[0]; 
						y1 = _pnt1[1];
					}
					
					var _l = point_distance(x0, y0, x1, y1);
					var _d = point_direction(x0, y0, x1, y1);
					var _od = _d, _nd = _d;
						
					var ww          = _rtRng / _seg;
					var _total		= _rtRng;
					var _prog_total	= 0;
					var _prog_curr	= frac(_rtStr + _shift);
					var _prog_prev	= undefined;
					var points = [];
					
					lines     = [ points ];
					line_data = [ { length: 1 } ];
					
					var _wigPl = random(1);
					var _wigAl = random_range(_wigA[0], _wigA[1]);
					
					while(_total > 0) {
						
						if(_prog_prev != undefined) {
							var stepSize = min(_total, ww, 1 - _prog_curr);
							_prog_curr  += stepSize;
							_prog_total += stepSize;
							_total      -= stepSize;
						}
						
						_nx = x0 + lengthdir_x(_l * _prog_curr, _d);
						_ny = y0 + lengthdir_y(_l * _prog_curr, _d);
							
						if(_wigUse) {
							var pgr = _wigTrmR? _prog_total / _rtEnd : _prog_curr;
							var pgc = _wigTrmC? _prog_total / _rtEnd : _prog_curr;
							
							var wgAmp = _wigAl * (curve_wigA? curve_wigA.get(pgr) : 1);
							var wgFre = _wigF * (curve_wigF? curve_wigF.get(pgr) : 1);
							var wgLen = randomFractal(_seed + _wigSed, pgc + (_wigP + _wigPl) * pi * 2 / wgFre, wgFre, _wigI) * wgAmp;
							_nx += lengthdir_x(wgLen, _d + 90); 
							_ny += lengthdir_y(wgLen, _d + 90);
						}
						
						array_push(points, new __LinePoint(_nx, _ny, _prog_total / _rtEnd, _prog_curr));
						
						if(_prog_curr == 1) {
							_prog_curr = 0;
							_prog_prev = undefined;
							points = [];
							
							array_push(lines, points);
							array_push(line_data, { length: 1 });
							
						} else
							_prog_prev = _prog_curr;
						
						_ox = _nx;
						_oy = _ny;
					}
					
					break;
					
				case 1 :
					var lineCount = 1; 
					if(has(_pat, "getLineCount")) lineCount = _pat.getLineCount();
					if(has(_pat, "getPathData"))  _pathData = _pat.getPathData();
					
					lines = array_verify(lines, lineCount);
					
					var dist = _fixL && has(_pat, "getLength");
					var lamo =  0;
					var wmin =  infinity;
					var wmax = -infinity;
					
					var _nx, _ny, _nw, _pl;
					var _pathLength, _prog;
					var points;
					
					for( var i = 0; i < lineCount; i++ ) {
						var _pathRaw = _pat.getLength(i);
						_pathLength  = dist? _pathRaw : 1;
						if(_pathRaw <= 0) continue;
						
						var _pamo = dist? ceil(_pathLength / _segL) + 1 : _seg;
						points = array_create(_pamo);
						
						for( var j = 0; j < _pamo; j++ ) {
							if(dist) {
								_pl   = min(j * _segL, _pathLength);
								__p   = _pat.getPointDistance(_pl, i, __p);
								_prog = _pl / _pathLength; 
								
							} else {
								_prog = j / (_pamo - 1);
								__p   = _pat.getPointRatio(_prog, i, __p);
							}
							
							_nx = __p.x;
							_ny = __p.y;
							_nw = __p.w;
							
							points[j] = new __LinePoint( _nx, _ny, _prog, _prog, _nw );
							
							minx = min(minx, _nx); miny = min(miny, _ny);
							maxx = max(maxx, _nx); maxy = max(maxy, _ny);
							wmin = min(wmin, _nw); wmax = max(wmax, _nw);
						}
						
						if(_rtStr != 0 || _rtEnd != 1) { // trim
							var pointCrop = [];
							p0 = points[0];
							
							var _decSt = floor(_rtStr);
							var _decEd = ceil(_rtEnd);
							var g0, g1;
							
							for( var k = _decSt; k < _decEd; k++ ) {		
								for( var j = 0, m = array_length(points); j < m; j++ ) {
									g0 = k + p0.prog;
									
									if(j == 0 && k == _decSt) {
										if(array_empty(pointCrop) && g0 >= _rtStr && g0 <= _rtEnd)
											array_push(pointCrop, p0.clone());
										continue;
									}
									
									p1 = points[j];
									g1 = k + p1.prog;
									
									if(_rtStr > g0 && _rtStr < g1) {
										var _midProg = (_rtStr - g0) / (g1 - g0);
										array_push(pointCrop, new __LinePoint( 
											lerp(p0.x, p1.x, _midProg), 
											lerp(p0.y, p1.y, _midProg), 
											lerp(g0,   g1,   _midProg), 
											lerp(g0,   g1,   _midProg), 
											lerp(p0.w, p1.w, _midProg), 
										));
									}
									
									if(_rtEnd > g0 && _rtEnd < g1) {
										var _midProg = (_rtEnd - g0) / (g1 - g0);
										array_push(pointCrop, new __LinePoint( 
											lerp(p0.x, p1.x, _midProg), 
											lerp(p0.y, p1.y, _midProg), 
											lerp(g0,   g1,   _midProg), 
											lerp(g0,   g1,   _midProg), 
											lerp(p0.w, p1.w, _midProg), 
										));
									}
									
									if(g1 >= _rtStr && g1 <= _rtEnd)
										array_push(pointCrop, p1.clone());
									
									p0 = p1;
								}
							}
							
							for( var j = 0, m = array_length(pointCrop); j < m; j++ )
								pointCrop[j].prog = (pointCrop[j].prog - _rtStr) / _rtRng;
							
							points = pointCrop;
						} // trim
							
						var _wigPl = random_seed(1, _seed + i);
						var _wigAl = random_range(_wigA[0], _wigA[1]);
						
						if(_wigUse) { // wiggle
							for( var j = 0, m = array_length(points); j < m; j++ ) {
								var _p0 = points[clamp(j-1, 0, m-1)];
								var _p  = points[j];
								var _p1 = points[clamp(j+1, 0, m-1)];
								
								_p.dirr = point_direction(_p0.x, _p0.y, _p1.x, _p1.y); 
							}
							
							for( var j = 0, m = array_length(points); j < m; j++ ) {
								var _p  = points[j];
								var pgr = _wigTrmR? _p.progCrop : _p.prog;
								var pgc = _wigTrmC? _p.progCrop : _p.prog;
								
								var wgAmp = _wigAl * (curve_wigA? curve_wigA.get(pgc) : 1);
								var wgFre = _wigF  * (curve_wigF? curve_wigF.get(pgc) : 1);
								var wgPhs = pgr + (_wigP + _wigPl * bool(j)) * pi * 2 / wgFre;
								var wgDis = randomFractal(_seed + _wigSed, wgPhs, wgFre, _wigI) * wgAmp;
								var wgDir = _p.dirr + 90; 
								
								_p.x += lengthdir_x(wgDis, wgDir);
								_p.y += lengthdir_y(wgDis, wgDir);
							}
						} // wiggle
						
						if(array_empty(points)) continue;
						if(_loop) {
							if(array_length(points) > 2 && !points[0].equalTo(array_last(points)))
								array_push(points, points[0]);
							
						}
						
						if(_ratInv) array_reverse_ext(points);
						
						lines[lamo]     = points;
						line_data[lamo] = { length: _pathLength };
						
						lamo++;
					}
					
					array_resize(lines,     lamo);
					array_resize(line_data, lamo);
					
					if(wmax == wmin) { wmin = 0; wmax = 1; }
					
					if(_pbbox) _surfDim = [ max(1, maxx - minx + _ppadd[0] + _ppadd[2]), max(1, maxy - miny + _ppadd[1] + _ppadd[3]) ];
					
					break;
					
				case 2 :
					if(!is_array(_segs[0][0])) //spreaded single segment
						_segs = [ _segs ];
					
					lines     = array_create(array_length(_segs));
					line_data = array_create(array_length(_segs));
					
					for (var i = 0, n = array_length(_segs); i < n; i++) {
						var _seg = _segs[i];
						if(array_empty(_seg)) continue;
						
						var m = array_length(_seg);
						
						var _uselen = array_length(_seg[0]) >= 3;
						var _lin    = array_create(m);
						
						var _l, _len = [ 0 ], _lenTotal = 0;
						var ox = _seg[0][0], oy = _seg[0][1], nx, ny;
						
						for (var j = 1; j < m; j++) {
							nx = _seg[j][0];
							ny = _seg[j][1];
							_l = point_distance(ox, oy, nx, ny);
							
							_len[j]    = _l;
							_lenTotal += _l;
							
							ox = nx;
							oy = ny;
						}
						
						if(_uselen) {
							for (var j = 0; j < m; j++)
								_lin[j] = new __LinePoint( _seg[j][0],  _seg[j][1],  _seg[j][2],  _seg[j][2] );
							
						} else {
							for (var j = 0; j < m; j++)
								_lin[j] = new __LinePoint( _seg[j][0], _seg[j][1], _len[j] / _lenTotal, _len[j] / _lenTotal );
						}
						
						if(_loop) _lin[m] = _lin[0];
						
						for (var j = 0; j < m; j++) {
							minx = min(minx, _lin[j].x);
							miny = min(miny, _lin[j].y);
							maxx = max(maxx, _lin[j].x);
							maxy = max(maxy, _lin[j].y);
						}
						
						lines[i]     = _lin;
						line_data[i] = { length: _lenTotal };
					}
					
					if(_pbbox) _surfDim = [ max(1, maxx - minx + _ppadd[0] + _ppadd[2]), max(1, maxy - miny + _ppadd[1] + _ppadd[3]) ];
					break;
			}
		#endregion
			
		#region dash
			if(_dashUse) {
				if(array_length(_dashPat) == 1)
					_dashPat = [ _dashPat[0], _dashPat[0] ];
				
				var _dashAmo   = array_length(_dashPat);
				var _dashTotal = array_sum(_dashPat);
				
				if(_dashAmo >= 2 && _dashTotal >= 2) {
					var _dashed     = [];
					var _dashedData = [];
					var dash_index  = 0;
					var dash_left   = 0;
					
					var dash_shift = _dashShf;
					    dash_shift = dash_shift % _dashTotal;
					
					if(dash_shift < 0) 
						dash_shift = (dash_shift + _dashTotal) % _dashTotal;
					
					for( var i = 0, n = array_length(_dashPat); i < n; i++ ) {
						if(dash_shift < _dashPat[i]) break;
							
						dash_shift -= _dashPat[i];
						dash_index++;
					}
					
					for( var i = 0, n = array_length(lines); i < n; i++ ) {
						if(array_length(lines[i]) < 2) continue;
						var points  = lines[i];
						var ldata   = line_data[i];
						var dpoints = [];
						
						var op = points[0];
						var ox = op.x;
						var oy = op.y;
						
						for( var j = 1, m = array_length(points); j < m; j++ ) {
							var np = points[j];
							var nx = np.x;
							var ny = np.y;
							
							var dash_draw = !(dash_index % 2);
							var _lRaw = point_distance(ox, oy, nx, ny);
							var _l    = _lRaw;
							var _rat  = 0;
							
							dash_left = _dashPat[dash_index] - dash_shift;
							// print(op, np, "|", dash_index, dash_left, dash_shift);
								
							if(dash_draw) array_push(dpoints, op);
							while(_l > 0) {
								
								var dash_step = min(_l, dash_left);
								var dash_offs = dash_left - dash_step;
								
								_l   -= dash_step;
								_rat += dash_step / _lRaw;
								
								var rp = new __LinePoint(
									lerp(ox,          nx,          _rat), 
									lerp(oy,          ny,          _rat), 
									lerp(op.prog,     np.prog,     _rat), 
									lerp(op.progCrop, np.progCrop, _rat), 
									lerp(op.w,        np.w,        _rat),
								);
								
								// print(" > ", _rat, rp, dash_draw);
								
								if(!dash_draw) {
									if(array_length(dpoints) >= 2) {
										array_push(_dashed, dpoints);
										array_push(_dashedData, { length: 1 });
									} 
									
									dpoints = [rp];
									
								} else 
									array_push(dpoints, rp);
								
								if(dash_offs == 0) {
									dash_index =  (dash_index + 1) % _dashAmo;
									dash_draw  = !(dash_index % 2);
									dash_left  = _dashPat[dash_index];
									
								} else 
									dash_left -= dash_step;
							}
							
							dash_shift = _dashPat[dash_index] - dash_left;
							// print(dash_shift, dash_left)
							
							op = np;
							ox = nx;
							oy = ny;
						}
						
						if(array_length(dpoints) >= 2) {
							array_push(_dashed, dpoints);
							array_push(_dashedData, { length: 1 });
						}
					}
					
					for( var i = 0, n = array_length(_dashed); i < n; i++ ) {
						var d = _dashed[i];
						for( var j = array_length(d) - 1; j >= 1; j-- ) {
							if(abs(d[j].x - d[j-1].x) < 1.5 && abs(d[j].y - d[j-1].y) < 1.5)
								array_delete(d, j, 1);
						}
					}
					
					lines     = _dashed;
					line_data = _dashedData;
				}
			}
		#endregion
		
		#region segment post-process
			if(_segSep) {
				var _segLines     = [];
				var _segLine_data = [];
				
				for( var i = 0, n = array_length(lines); i < n; i++ ) {
					var _line = lines[i];
					var _ldat = line_data[i];
					var _sega = array_length(_line);
					
					for( var j = 0; j < _sega - 1; j++ ) {
						var p0 = _line[j + 0];
						var p1 = _line[j + 1].clone();
						
						var cx = (p0.x + p1.x) / 2;
						var cy = (p0.y + p1.y) / 2;
						
						var dir = point_direction(cx, cy, p1.x, p1.y);
						var dis = point_distance( cx, cy, p1.x, p1.y);
						
						dir += rotation_random_eval(_ranAng);
						dis *= random_range(_extn[0], _extn[1]);
						
						p0.x = cx - lengthdir_x(dis, dir);
						p0.y = cy - lengthdir_y(dis, dir);
						
						p1.x = cx + lengthdir_x(dis, dir);
						p1.y = cy + lengthdir_y(dis, dir);
					
						array_push(_segLines, [p0,p1]);
						array_push(_segLine_data, { length: 1 });
					}
				}
				
				lines     = _segLines;
				line_data = _segLine_data;
			}
		#endregion
		
		////- Draw
		
		var _colorPass = surface_verify(_outData[0], _surfDim[0], _surfDim[1], attrDepth());
		var _widthPass = surface_verify(_outData[1], _surfDim[0], _surfDim[1], attrDepth());
		var _padx = _pbbox * (_ppadd[2] - minx);
		var _pady = _pbbox * (_ppadd[1] - miny);
		
		var _wg2clrRng = _wg2clrR[1] - _wg2clrR[0];
		
		temp_surface[0] = surface_verify(temp_surface[0], _surfDim[0] * _aa, _surfDim[1] * _aa, attrDepth());
		var _cPassAA = temp_surface[0];
		var _capSta  = undefined;
		var _capEnd  = undefined;
		
		var _texId = _useTex? surface_get_texture(_tex) : -1;
		
		for( var i = 0, n = array_length(lines); i < n; i++ ) {
			if(array_length(lines[i]) < 2) continue;
			var points = lines[i];
			
			for( var j = 0, m = array_length(points); j < m; j++ ) {
				var p = points[j];
				p.x = p.x - .5 * _1px + _padx;
				p.y = p.y - .5 * _1px + _pady;
			}
		}
		
		var lineDirs = array_create(array_length(lines));
		for( var i = 0, n = array_length(lines); i < n; i++ ) {
			if(array_length(lines[i]) < 2) continue;
			var points = lines[i];
			var _dirs = [];
			var _dir;
			
			for( var j = 0, m = array_length(points); j < m; j++ ) {
				var p0   = points[j];
				var _nx  = p0.x;
				var _ny  = p0.y;
					
				_dir = 0;
				if(j) _dir = point_direction(_ox, _oy, _nx, _ny);
					
				_dirs[j] = _dir;
				_ox = _nx;
				_oy = _ny;
			}
				
			var _ddir = array_clone(_dirs);
			var _dlen = array_length(_dirs)
			
			if(_loop) {
				_dirs[0] = _ddir[1];
				_dirs[_dlen-2] = _ddir[_dlen-1];
				
				for( var j = 1, m = _dlen - 1; j < m; j++ ) {
					var d0 = _ddir[j];
					var d1 = _ddir[j+1];
					_dirs[j] = lerp_angle_direct(d0, d1, .5);
				}
				
				_dirs[0] = lerp_angle_direct(_dirs[_dlen-1], _dirs[0], .5);
				_dirs[_dlen-1] = _dirs[0];
				
			} else {
				_dirs[0] = _ddir[1];
				_dirs[_dlen-2] = _ddir[_dlen-1];
				
				for( var j = 1, m = _dlen - 1; j < m; j++ ) {
					var d0 = _ddir[j];
					var d1 = _ddir[j+1];
					_dirs[j] = lerp_angle_direct(d0, d1, .5);
				}
				
			}
			
			// print(_ddir)
			// print(_dirs)
			
			lineDirs[i] = _dirs;
		}	
		
		surface_set_target(_cPassAA);
			DRAW_CLEAR
			
			for( var i = 0, n = array_length(lines); i < n; i++ ) {
				if(array_length(lines[i]) < 2) continue;
				var points = lines[i];
				random_set_seed(_seed + i);
				
				var _ldata = line_data[i];
				var _len   = _ldata.length;
				var pxs    = [];
				var dat    = array_safe_get_fast(_pathData, i, noone);
				
				var _cappS = 0;
				var _cappE = 0;
				
				if(!_1px) {
					shader_set(sh_line_draw_map);
					shader_set_i("sampleMode", getAttribute("oversample"));
					
					shader_set_i("widthPass",  false   );
					shader_set_i("useTexture", _useTex );
					
					shader_set_2("position",   _texPos );
					shader_set_f("rotation",   _texRot );
					shader_set_2("scale",      _texSca );
					shader_set_i("flipAxis",   true    );
					shader_set_i("drawCap",    false   );
					
					shader_set_interpolation(_tex);
					// if(_scaleTex) shader_set_2("scale", [ _texSca[0] * _len, _texSca[1] ]);
				}
				
				switch(_blnd) {
					case 0 : BLEND_NORMAL; break;
					case 1 : BLEND_ADD;    break;
					case 2 : BLEND_MAX;    break;
				}
				
				draw_primitive_begin_texture(pr_trianglelist, _texId);
				
				var _col_base = dat == noone? _colb.evalFast(pfract(random(1) + _colb_shf)) : dat.color;
				_ow = 1;
				
				var _stx = 0, _sty = 0, _sta = 0;
				var _edx = 0, _edy = 0, _eda = 0;
				
				var _dirs = lineDirs[i];
				
				for( var j = 0, m = array_length(points); j < m; j++ ) {
					var p0   = points[j];
					var _nx  = p0.x;
					var _ny  = p0.y;
					
					var prog = p0.prog;
					var prgc = p0.progCrop;
					var _dir = _dirs[j];
					
					     if(j ==   0) { _stx = _nx; _sty = _ny;              }
					else if(j ==   1) { _sta = _dir;                         }
					else if(j == m-1) { _edx = _nx; _edy = _ny; _eda = _dir; }
					
					var widProg = value_snap_real(_widap? prog : prgc, 0.01);
					_nw = random_range(_wid[0], _wid[1]);
					
					if(_widcUse) {
						if(!ds_map_exists(widthMap, widProg))
							widthMap[? widProg] = eval_curve_x(_widc, widProg, 0.1);
						_nw *= widthMap[? widProg];
					}
					
					var _ww = _wgNorm? lerp_invert(p0.w, wmin, wmax) : p0.w;
					if(is_nan(_ww)) _ww = 1;
					if(_wg2wid) _nw = _nw * lerp(_wgRange[0], _wgRange[1], _wgCurve? _wgCurve.get(_ww) : _ww);
					
					_np = _colP? prog : prgc;
					_nc = _col_base;
					_nc = colorMultiply(_nc, _color.evalFast( pfract(min(.999, _np) + _color_shf)));
					_nc = colorMultiply(_nc, _wg2clr.evalFast(pfract(min(.999, (_ww - _wg2clrR[0]) / _wg2clrRng) + _wg2clr_shf)));
					_nd = _dir;
					
					if(_cappS == 0) {
						_cappS  = 1;
						_capSta = [ [_capS, _nc, _nx*_aa, _ny*_aa, _nw/2*_aa, 0, 0, [0,0], [1,1]],
							        [_capS, _nc, _nx*_aa, _ny*_aa, _nw/2*_aa, 0, 0, [0,0], [1,1]] ];
						
					} else if(_cappS == 1) {
						_d = _dir + 180;
						_cappS = 2;
						_capSta[0][5] = _d-90; _capSta[0][6] = _d;
						_capSta[1][5] = _d;    _capSta[1][6] = _d+90;
						
						var _dist    = point_distance(_ox, _oy, _nx, _ny);
						var _uvscale = (_np - _op) / _dist * _nw / 2 * _aa;
						
						_capSta[0][7][0] = 1 - _uvscale;
						_capSta[1][7][0] = 1 - _uvscale;
						
						_capSta[0][8][0] = _uvscale;
						_capSta[1][8][0] = _uvscale;
					}
					
					_d = _dir;
					_capEnd = [ [_capE, _nc, _nx*_aa, _ny*_aa, _nw/2*_aa, _d-90, _d, [0,0], [1,1]],
						        [_capE, _nc, _nx*_aa, _ny*_aa, _nw/2*_aa, _d, _d+90, [0,0], [1,1]] ];
						        
					if(j) {
						var _dist    = point_distance(_ox, _oy, _nx, _ny);
						var _uvscale = (_np - _op) / _dist * _nw / 2 * _aa;
						
						_capEnd[0][7][0] = 0;
						_capEnd[1][7][0] = 0;
						
						_capEnd[0][8][0] = _uvscale;
						_capEnd[1][8][0] = _uvscale;
					}
					
					if(j)
					if(_1px) { 
						var dst = point_distance(_ox, _oy, _nx, _ny);
						if(dst <= 1 && i < m - 1) continue;
						draw_line_color(_ox * _aa, _oy * _aa, _nx * _aa, _ny * _aa, _oc, _nc);
						
					} else { 
						if(_useTex) {
							var _len = m - 1;
							
							var _d0x = lengthdir_x(_ow / 2, _od + 90);
							var _d0y = lengthdir_y(_ow / 2, _od + 90);
							var _d1x = lengthdir_x(_nw / 2, _nd + 90);
							var _d1y = lengthdir_y(_nw / 2, _nd + 90);
							
							var ox0 = _ox + _d0x;
							var oy0 = _oy + _d0y;
							var nx0 = _nx + _d1x;
							var ny0 = _ny + _d1y;

							var ox1 = _ox - _d0x;
							var oy1 = _oy - _d0y;
							var nx1 = _nx - _d1x;
							var ny1 = _ny - _d1y;
							
							var _u0 = 0;
							var _u1 = 1;
							var _v0 = _op;
							var _v1 = _np;
							
							draw_vertex_texture_color(ox0 * _aa, oy0 * _aa, _u0, _v0, _oc, 1);
							draw_vertex_texture_color(ox1 * _aa, oy1 * _aa, _u1, _v0, _oc, 1);
							draw_vertex_texture_color(nx0 * _aa, ny0 * _aa, _u0, _v1, _nc, 1);
							
							draw_vertex_texture_color(ox1 * _aa, oy1 * _aa, _u1, _v0, _oc, 1);
							draw_vertex_texture_color(nx0 * _aa, ny0 * _aa, _u0, _v1, _nc, 1);
							draw_vertex_texture_color(nx1 * _aa, ny1 * _aa, _u1, _v1, _nc, 1);
							
						} else {
							var lx0 = _ox * _aa;
							var ly0 = _oy * _aa;
							var lx1 = _nx * _aa;
							var ly1 = _ny * _aa;
							
							var lw0 = _ow * _aa;
							var lw1 = _nw * _aa;
							
							var la0 = _od +  90;
							var la1 = _nd +  90;
	                    	
							var _d0x = lengthdir_x(lw0 / 2, la0);
							var _d0y = lengthdir_y(lw0 / 2, la0);
							var _d1x = lengthdir_x(lw1 / 2, la1);
							var _d1y = lengthdir_y(lw1 / 2, la1);
							
							var _lx0 = lx0 + _d0x;
							var _ly0 = ly0 + _d0y;
							var _lx1 = lx1 + _d1x;
							var _ly1 = ly1 + _d1y;
							
							draw_vertex_texture_color( lx0,  ly0, 0, .5, _oc, 1);
							draw_vertex_texture_color( lx1,  ly1, 1, .5, _nc, 1);
							draw_vertex_texture_color(_lx0, _ly0, 0,  0, _oc, 1);
							
							draw_vertex_texture_color( lx1,  ly1, 1, .5, _nc, 1);
							draw_vertex_texture_color(_lx0, _ly0, 0,  0, _oc, 1);
							draw_vertex_texture_color(_lx1, _ly1, 1,  0, _nc, 1);
							
							var _lx0 = lx0 - _d0x;
							var _ly0 = ly0 - _d0y;
							var _lx1 = lx1 - _d1x;
							var _ly1 = ly1 - _d1y;
							
							draw_vertex_texture_color( lx0,  ly0, 0, .5, _oc, 1);
							draw_vertex_texture_color( lx1,  ly1, 1, .5, _nc, 1);
							draw_vertex_texture_color(_lx0, _ly0, 0,  1, _oc, 1);
							
							draw_vertex_texture_color( lx1,  ly1, 1, .5, _nc, 1);
							draw_vertex_texture_color(_lx0, _ly0, 0,  1, _oc, 1);
							draw_vertex_texture_color(_lx1, _ly1, 1,  1, _nc, 1);
						}
					}
					
					_ox = _nx;
					_oy = _ny;
					_oc = _nc;
				
					_od = _nd;
					_ow = _nw;
					_op = _np;
					
					if(j % 64 == 0) {
						draw_primitive_end();
						draw_primitive_begin_texture(pr_trianglelist, _texId);
					}
				}
				
				draw_primitive_end();
				
				if(_capS && _capSta != undefined) {
					var c = _capSta[0]; drawCaps( 0, 0, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], false, _texId );
					var c = _capSta[1]; drawCaps( 1, 0, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], false, _texId );
				}
				
				if(_capE && _capEnd != undefined) {
					var c = _capEnd[0]; drawCaps( 0, 1, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], false, _texId );
					var c = _capEnd[1]; drawCaps( 1, 1, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], false, _texId );
				}
				
				if(!_1px) shader_reset();
				
				if(!array_empty(points)) {
					var _pp = [ 0, 0 ];
					shader_set(sh_sample);
					BLEND_ALPHA_MULP
					
					if(is_surface(_cap_st)) {
						var _cap_st_s = _aa;
						var _cap_st_w = surface_get_width_safe(_cap_st);
						var _cap_st_h = surface_get_height_safe(_cap_st);
						var _rr  = _cap_rt? _sta + 180 : 0;
						    _rr += _cap_ang[0];
						    
						_pp = point_rotate_origin(-_cap_st_w / 2, -_cap_st_h / 2, _rr, _pp);
						
						var _cap_st_x = (_stx + _pp[0]) * _aa + lengthdir_x(_cap_off[0], _sta + 180);
						var _cap_st_y = (_sty + _pp[1]) * _aa + lengthdir_y(_cap_off[0], _sta + 180);
						
						shader_set_interpolation(_cap_st);
						draw_surface_ext(_cap_st, _cap_st_x, _cap_st_y, _cap_st_s, _cap_st_s, _rr, c_white, 1);
					}
					
					if(is_surface(_cap_ed)) {
						var _cap_ed_s = _aa;
						var _cap_ed_w = surface_get_width_safe(_cap_ed);
						var _cap_ed_h = surface_get_height_safe(_cap_ed);
						var _rr  = _cap_rt? _eda : 0;
						    _rr += _cap_ang[1];
						    
						_pp = point_rotate_origin(-_cap_ed_w / 2, -_cap_ed_h / 2, _rr, _pp);
						
						var _cap_ed_x = (_edx + _pp[0]) * _aa + lengthdir_x(_cap_off[1], _sta);
						var _cap_ed_y = (_edy + _pp[1]) * _aa + lengthdir_y(_cap_off[1], _sta);
						
						shader_set_interpolation(_cap_ed);
						draw_surface_ext(_cap_ed, _cap_ed_x, _cap_ed_y, _cap_ed_s, _cap_ed_s, _rr, c_white, 1);
					}
					
					BLEND_NORMAL
					shader_reset();
				}
				
				BLEND_NORMAL
			}
			
		surface_reset_target();
		
		surface_set_shader(_colorPass, noone, true, BLEND.over);
			switch(_bg) {
				case 1 : 
					draw_clear(_bgcol); 
					BLEND_NORMAL
					break;
					
				case 2 : 
					BLEND_OVERRIDE
					draw_surface_safe(_bgSurf, 0, 0); 
					
					     if(_bgBlnd == 0) { BLEND_NORMAL }
					else if(_bgBlnd == 1) { BLEND_ADD    }
					break;
			}
			
			shader_set(sh_downsample);
			shader_set_dim("dimension", _cPassAA);
			shader_set_f("down", _aa);
			draw_surface(_cPassAA, 0, 0);
			shader_reset();
		surface_reset_shader();
		
		if(_colW && !_1px) { // width pass
			surface_set_target(_widthPass);
				DRAW_CLEAR
				
				switch(_colWBld) {
					case 0 : BLEND_NORMAL; break;
					case 1 : BLEND_ADD;    break;
					case 2 : BLEND_MAX;    break;
				}
				
				shader_set(sh_line_draw_map);
				shader_set_i("widthPass", true  );
				shader_set_i("drawCap",   false );
				
				for( var i = 0, n = array_length(lines); i < n; i++ ) {
					if(array_length(lines[i]) < 2) continue;
					var points = lines[i];
					
					draw_primitive_begin(pr_trianglelist);
					
					random_set_seed(_seed + i);
					var pxs = [];
					var dat = array_safe_get_fast(_pathData, i, noone);
					
					var _col_base = dat == noone? _colb.evalFast(pfract(random(1) + _colb_shf)) : dat.color;
					var _dirs = lineDirs[i];
				
					for( var j = 0, m = array_length(points); j < m; j++ ) {
						var p0   = points[j];
						var _nx  = p0.x - 0.5 * _1px;
						var _ny  = p0.y - 0.5 * _1px;
						
						var prog = p0.prog;
						var prgc = p0.progCrop;
						var _nd  = _dirs[j];
						
						var widProg = value_snap_real(_widap? prog : prgc, 0.01);
						_ww = lerp_invert(p0.w, wmin, wmax);
						_nw = random_range(_wid[0], _wid[1]);
						
						if(_widcUse) {
							if(!ds_map_exists(widthMap, widProg))
								widthMap[? widProg] = eval_curve_x(_widc, widProg, 0.1);
							_nw *= widthMap[? widProg];
						}
						
						if(_wg2wid) _nw = _nw * lerp(_wgRange[0], _wgRange[1], _wgCurve? _wgCurve.get(_ww) : _ww);
						
						if(j) draw_line_width2_angle_width(_ox, _oy, _nx, _ny, _ow, _nw, _od + 90, _nd + 90, c_white, c_white);
						
						_ox = _nx;
						_oy = _ny;
						_od = _nd;
						_ow = _nw;
						
						if(j % 120 == 0) {
							draw_primitive_end();
							draw_primitive_begin(pr_trianglelist);
						}
					}
					
					draw_primitive_end();
					
					if(_capS && _capSta != undefined) {
						var c = _capSta[0]; drawCaps( 0, 0, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], true );
						var c = _capSta[1]; drawCaps( 1, 0, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], true );
					}
					
					if(_capE && _capEnd != undefined) {
						var c = _capEnd[0]; drawCaps( 0, 1, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], true );
						var c = _capEnd[1]; drawCaps( 1, 1, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], true );
					}
				}
				
				shader_reset();
				
				BLEND_NORMAL
			surface_reset_target();
			
		}
		
		return [ _colorPass, _widthPass, lines ];
	}
	
	static drawCaps = function(_flip, _side, _typ, _cpc, _cpx, _cpy, _cpr, _a0, _a1, _uvp = [0,0], _uvs = [1,1], w = false, _texId = -1) {
		var _0 = c_black;
		var _1 = c_white;
		var _c = _cpc;
		var _a = draw_get_alpha();
		draw_set_color(_c);
		
		draw_primitive_begin_texture(pr_trianglelist, _texId);
		
		shader_set_i("drawCap",  true   );
		shader_set_i("capType",  _typ   );
		shader_set_i("capFlip",  _flip  );
		shader_set_i("capSide",  _side  );
		
		shader_set_2("capUVpos", _uvp  );
		shader_set_2("capUVsca", _uvs  );
		
		var _cx = _cpx;
		var _cy = _cpy;
		var _x0 = _cx + lengthdir_x(_cpr, _a0);
		var _y0 = _cy + lengthdir_y(_cpr, _a0);
		var _x1 = _cx + lengthdir_x(_cpr * sqrt(2), lerp_angle_direct(_a0, _a1, .5));
		var _y1 = _cy + lengthdir_y(_cpr * sqrt(2), lerp_angle_direct(_a0, _a1, .5));
		var _x2 = _cx + lengthdir_x(_cpr, _a1);
		var _y2 = _cy + lengthdir_y(_cpr, _a1);
		
		var c0 = w? _1 : _c;
		var c1 = w? _0 : _c;
		var c2 = w? _0 : _c;
		
		draw_vertex_texture_color(_cx, _cy, 0, 0, c0, _a);
		draw_vertex_texture_color(_x0, _y0, 0, 1, c1, _a);
		draw_vertex_texture_color(_x1, _y1, 1, 1, c2, _a);
		
		draw_vertex_texture_color(_cx, _cy, 0, 0, c0, _a);
		draw_vertex_texture_color(_x1, _y1, 1, 1, c2, _a);
		draw_vertex_texture_color(_x2, _y2, 1, 0, c1, _a);
		
		draw_primitive_end();
	}
}