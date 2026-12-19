#region global
	FN_NODE_TOOL_INVOKE {
		hotkeyCustom("Node_RM_Primitive", "Transform", "T");
	});
	
	global.node_rm_primitive_keys = [ 
		"plane",      "box",     "box frame",  "box round",         "cube", 
		"sphere",     "ellipse", "cut sphere", "cut hollow sphere", "torus",       "capped torus",
		"cylinder",   "prism",   "capsule",    "cone",              "capped cone", "round cone",    "3d arc", "pie", 
		"octahedron", "pyramid", 
	];
	
	function Node_create_RM_Primitive(_x, _y, _group = noone, _param = {}) {
		var quer = _param[$ "query"]; var query = (is_struct(quer) && quer[$ "type"] == "alias"? quer[$ "value"] : "") ?? "";
		var node  = new Node_RM_Primitive(_x, _y, _group);
		
		switch(query) {
			case "cube" : ind = array_find_string(node.shape_types, "box");	break;
			default     : ind = array_find_string(node.shape_types, query);
		}
		
		if(ind >= 0) node.inputs[1].skipDefault().setValue(ind);
		return node;
	}
#endregion

function Node_RM_Primitive(_x, _y, _group = noone) : Node_RM(_x, _y, _group) constructor {
	name  = "RM Primitive";
	
	newInput(0, nodeValue_Dimension());
	
	shape_types_str = [];
	shape_types     = [ 
		    "Plane", "Box", "Box Frame", "Box Round", 
		-1, "Sphere", "Ellipse", "Cut Sphere", "Cut Hollow Sphere", "Torus", "Capped Torus",
		-1, "Cylinder", "Prism", "Capsule", "Cone", "Capped Cone", "Round Cone", "3D Arc", "Pie", 
		-1, "Octahedron", "Pyramid", 
	];
	
	var _ind = 0;
	for( var i = 0, n = array_length(shape_types); i < n; i++ )
		shape_types_str[i] = shape_types[i] == -1? -1 : new scrollItem(shape_types[i], s_node_shape_sdf, _ind++, COLORS._main_icon_light);
	
	////- =Primitive
	newInput( 1, nodeValue_EScroll(  "Shape",         1, { data: shape_types_str, horizontal: 1, text_pad: ui(16) } ));
	newInput(21, nodeValue_Vec3(     "Size",         [1,1,1]                 ));
	newInput(22, nodeValue_Slider(   "Radius",       .7                      ));
	newInput(23, nodeValue_Slider(   "Thickness",    .2                      ));
	newInput(24, nodeValue_Slider(   "Crop",          0, [-1,1,.01]          ));
	newInput(25, nodeValue_Rotation( "Angle",         30                     ));
	newInput(26, nodeValue_Slider(   "Height",       .5                      ));
	newInput(27, nodeValue_SliRange( "Radius Range", [.7,.1]                 ));
	newInput(28, nodeValue_Slider(   "Uniform Size",  1                      ));
	newInput(39, nodeValue_Vec4(     "Corner",       [.25,.25,.25,.25]       ));
	newInput(40, nodeValue_Vec2(     "2D Size",      [.5,.5]                 ));
	newInput(41, nodeValue_Int(      "Side",          3                      ));
	
		////- =/Modify
	newInput(12, nodeValue_Slider(   "Rounded",       0                      ));
	newInput(11, nodeValue_Vec3(     "Elongate",     [0,0,0]                 ));
	
		////- =/Deform
	newInput(15, nodeValue_Vec3(     "Wave Amplitude", [4,4,4]               ));
	newInput(16, nodeValue_Vec3(     "Wave Intensity", [0,0,0]               ));
	newInput(17, nodeValue_Vec3(     "Wave Phase",     [0,0,0]               ));
	newInput(18, nodeValue_EButton(  "Twist Axis",      0, [ "X", "Y", "Z" ] ));
	newInput(19, nodeValue_Slider(   "Twist Amount",    0, [ 0, 8, 0.1 ]     ));
	
	////- =Transform
	newInput( 2, nodeValue_Vec3(     "Position",      [0,0,0]                ));
	newInput( 3, nodeValue_Vec3(     "Rotation",      [0,0,0]                ));
	newInput( 4, nodeValue_Slider(   "Scale",         1, [0,4,.01]           ));
	
	////- =Tile
	newInput(45, nodeValue_Bool(     "Tile",           false                 ));
	newInput(20, nodeValue_Vec3(     "Tile Distance",  [1,1,1]               ));
	newInput(29, nodeValue_Vec3(     "Tile Amount",    [1,1,1]               ));
	newInput(46, nodeValue_Vec3(     "Tiled Shift",    [0,0,0]               ));
	newInput(47, nodeValue_Vec3(     "Tiled Rotation", [0,0,0]               ));
	newInput(48, nodeValue_Float(    "Tiled Scale",     0                    ));
	
	////- =Material
	newInput( 9, nodeValue_Color(    "Base Color",      ca_white             ));
	newInput(36, nodeValue_Surface(  "Texture"                               ));
	
		////- =/Shader
	newInput(51, nodeValue_Slider(   "Specular",              0              ));
	newInput(35, nodeValue_Slider(   "Reflective",            0              ));
	
		////- =/Texture
	newInput(50, nodeValue_Bool(     "Texture Interpolation", false          ));
	newInput(38, nodeValue_Float(    "Texture Scale",         1              ));
	newInput(37, nodeValue_Slider(   "Triplanar Smoothing",   1, [0,10,.1]   ));
	
	////- =Camera
	newInput(42, nodeValue_Vec3(     "Camera Rotation", [30,45,0]            ));
	newInput(43, nodeValue_Slider(   "Camera Scale",     1, [0,4,.01]        ));
	newInput(13, nodeValue_EButton(  "Projection",       0, [ "Perspective", "Orthographic" ]));
	newInput(14, nodeValue_Float(    "Ortho Scale",      1                   ))
	newInput( 5, nodeValue_Slider(   "FOV",              30, [0,90,1]        ));
	newInput( 6, nodeValue_Vec2(     "View Range",      [3,6]                ));
	
	////- =/Depth
	newInput(54, nodeValue_Vec2(     "Depth Range",      [1,10]    ));
	newInput( 7, nodeValue_Slider(   "Depth",             0        ));
	
	////- =Render
	newInput(44, nodeValue_Bool(     "Render",           true      ));
	
		////- =/Background
	newInput(31, nodeValue_Bool(     "Draw BG",          false     ));
	newInput(30, nodeValue_Color(    "Background",       ca_black  ));
	newInput(34, nodeValue_Surface(  "Environment"                 ));
	newInput(49, nodeValue_Bool(     "Env Interpolation", false    ));
	newInput(10, nodeValue_Slider(   "Ambient Level",    .2        ));
	
		////- =/Light
	newInput( 8, nodeValue_Vec3(     "Position",       [-.4,-.5,1] ));
	newInput(53, nodeValue_Float(    "Intensity",         1        ));
	newInput(52, nodeValue_Color(    "Color",          ca_white    ));
	
	////- =Volumetric
	newInput(32, nodeValue_Bool(     "Volumetric",        false    ));
	newInput(33, nodeValue_Slider(   "Density",          .3        ));
	// 55
	
	newOutput( 0, nodeValue_Output( "Surface Out", VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "SDF Object",  VALUE_TYPE.sdf,     noone ));
	
	input_display_list = [ 0,
		[ "Primitive",   false     ],  1, 21, 22, 23, 24, 25, 26, 27, 28, 39, 40, 41, 
			[ "/Modify", false     ], 12, 11, 
			[ "/Deform",  true     ], 15, 16, 17, 18, 19, 
			
		[ "Transform",   false     ],  2,  3,  4, 
		[ "Tile",         true, 45 ], 20, 29, /*46, 47, 48,*/
		[ "Material",    false     ],  9, 36, 
			[ "/Shader",  true     ], 51, 35, 
			[ "/Texture", true     ], 50, 38, 37, 
			
		[ "Camera",      false     ], 42, 43, 13, 14,  5,  6, 
			[ "/Depth",  false     ], 54,  7, 
			
		[ "Render",      false, 44 ], 
			[ "/Background", false ], 31, 30, 34, 49, 10, 
			[ "/Light",      false ],  8, 53, 52, 
			
		[ "Volumetric",   true, 32 ], 33, 
	];
	
	////- Node
	
	tool_pos = new NodeTool( "Transform", THEME.tools_3d_transform, "Node_3D_Object" );
	tools    = [ tool_pos ];
	
	object = new RM_Shape();
	
	#region ---- overlay ----
		drag_axis  = noone;
		drag_sv    = 0;
		drag_delta = 0;
		drag_pre0  = 0;
		drag_pre1  = 0;
		drag_dist  = 0;
		drag_val   = 0;
		
		drag_mx = 0;
		drag_my = 0;
		drag_px = 0;
		drag_py = 0;
		drag_cx = 0;
		drag_cy = 0;
		drag_rot_axis = new BBMOD_Quaternion();
		
		drag_original = 0;
		
		axis_hover = noone;
	#endregion
	
	static drawGizmoPosition = function(index, _vpos, active, _params, _mx, _my) {
		#region ---- main ----
			var _pos  = inputs[index].getValue(,,, true);
			    // _pos  = [ -_pos[0], _pos[2], -_pos[1] ];
			var _qinv = new BBMOD_Quaternion().FromAxisAngle(new BBMOD_Vec3(1, 0, 0), 90);
			
			var _camera = _params.scene.camera;
			var _qview  = new BBMOD_Quaternion().FromEuler(_camera.focus_angle_y, -_camera.focus_angle_x, 0);
			
			var _hover     = noone;
			var _hoverDist = 10;
		
			var _posView = _camera.worldPointToViewPoint(_vpos);
		
			var cx   = _posView.x;
			var cy   = _posView.y;
			
			var ga   = [];
			var size = 64;
			var hs   = size / 2;
			var sq   = 8;
			var th;
		#endregion
			
		#region display
			ga[0] = new BBMOD_Vec3(-size, 0, 0);
			ga[1] = new BBMOD_Vec3(0, 0,  size);
			ga[2] = new BBMOD_Vec3(0, -size, 0);
			
			ga[3] = [	new BBMOD_Vec3(-hs + sq,        0,  hs - sq),
						new BBMOD_Vec3(-hs - sq,        0,  hs - sq), 
						new BBMOD_Vec3(-hs - sq,        0,  hs + sq), 
						new BBMOD_Vec3(-hs + sq,        0,  hs + sq), ];
			ga[4] = [	new BBMOD_Vec3(       0, -hs + sq,  hs - sq),
						new BBMOD_Vec3(       0, -hs - sq,  hs - sq), 
						new BBMOD_Vec3(       0, -hs - sq,  hs + sq), 
						new BBMOD_Vec3(       0, -hs + sq,  hs + sq), ];
			ga[5] = [	new BBMOD_Vec3(-hs + sq, -hs - sq,        0),
						new BBMOD_Vec3(-hs - sq, -hs - sq,        0), 
						new BBMOD_Vec3(-hs - sq, -hs + sq,        0), 
						new BBMOD_Vec3(-hs + sq, -hs + sq,        0), ];
			
			ga[0] = new BBMOD_Vec3(-size, 0, 0);
			ga[1] = new BBMOD_Vec3(0, -size, 0);
			ga[2] = new BBMOD_Vec3(0, 0, -size);
			
			ga[3] = [	new BBMOD_Vec3(-hs + sq, -hs - sq,        0),
						new BBMOD_Vec3(-hs - sq, -hs - sq,        0), 
						new BBMOD_Vec3(-hs - sq, -hs + sq,        0), 
						new BBMOD_Vec3(-hs + sq, -hs + sq,        0), ];
			ga[4] = [	new BBMOD_Vec3(       0, -hs + sq, -hs - sq),
						new BBMOD_Vec3(       0, -hs - sq, -hs - sq), 
						new BBMOD_Vec3(       0, -hs - sq, -hs + sq), 
						new BBMOD_Vec3(       0, -hs + sq, -hs + sq), ];
			ga[5] = [	new BBMOD_Vec3(-hs + sq,        0, -hs - sq),
						new BBMOD_Vec3(-hs - sq,        0, -hs - sq), 
						new BBMOD_Vec3(-hs - sq,        0, -hs + sq), 
						new BBMOD_Vec3(-hs + sq,        0, -hs + sq), ];
				
			for( var i = 0; i < 3; i++ ) {
				ga[i] = _qview.Rotate(_qinv.Rotate(ga[i]));
				
				th = 2 + (axis_hover == i || drag_axis == i);
				if(drag_axis != noone && drag_axis != i)
					continue;
				
				draw_set_color(COLORS.axis[i]);
				if(point_distance(cx, cy, cx + ga[i].X, cy + ga[i].Y) < 5)
					draw_line_round(cx, cy, cx + ga[i].X, cy + ga[i].Y, th);
				else 
					draw_line_round_arrow(cx, cy, cx + ga[i].X, cy + ga[i].Y, th, 3);
				
				var _d = distance_to_line(_mx, _my, cx, cy, cx + ga[i].X, cy + ga[i].Y);
				if(_d < _hoverDist) {
					_hover = i;
					_hoverDist = _d;
				}
			}
			
			// for( var i = 3; i < 6; i++ ) {
			// 	for( var j = 0; j < 4; j++ )
			// 		ga[i][j] = _qview.Rotate(_qinv.Rotate(ga[i][j]));
				
			// 	th = 1;
				
			// 	var p0x = cx + ga[i][0].X, p0y = cy + ga[i][0].Y;
			// 	var p1x = cx + ga[i][1].X, p1y = cy + ga[i][1].Y;
			// 	var p2x = cx + ga[i][2].X, p2y = cy + ga[i][2].Y;
			// 	var p3x = cx + ga[i][3].X, p3y = cy + ga[i][3].Y;
				
			// 	var _pax = (p0x + p1x + p2x + p3x) / 4;
			// 	var _pay = (p0y + p1y + p2y + p3y) / 4;
				
			// 	if((abs(p0x - _pax) + abs(p1x - _pax) + abs(p2x - _pax) + abs(p3x - _pax)) / 4 < 1)
			// 		continue;
			// 	if((abs(p0y - _pay) + abs(p1y - _pay) + abs(p2y - _pay) + abs(p3y - _pay)) / 4 < 1)
			// 		continue;
				
			// 	draw_set_color(COLORS.axis[(i - 3 - 1 + 3) % 3]);
			// 	if(axis_hover == i || drag_axis == i) {
			// 		draw_primitive_begin(pr_trianglestrip);
			// 			draw_vertex(p0x, p0y);
			// 			draw_vertex(p1x, p1y);
			// 			draw_vertex(p3x, p3y);
			// 			draw_vertex(p2x, p2y);
			// 		draw_primitive_end();
					
			// 	} else if (drag_axis == noone) {
			// 		draw_line(p0x, p0y, p1x, p1y);
			// 		draw_line(p1x, p1y, p2x, p2y);
			// 		draw_line(p2x, p2y, p3x, p3y);
			// 		draw_line(p3x, p3y, p0x, p0y);
			// 	} else 
			// 		continue;
				
			// 	if(point_in_rectangle_points(_mx, _my, p0x, p0y, p1x, p1y, p3x, p3y, p2x, p2y))
			// 		_hover = i;
			// }
			
			axis_hover = _hover;
		#endregion display
		
		if(drag_axis != noone) {
			if(!MOUSE_WRAPPING) {
				drag_mx += _mx - drag_px;
				drag_my += _my - drag_py;
					
				var mAdj, nor, prj, app;
					
				var ray = _camera.viewPointToWorldRay(drag_mx, drag_my);
				var val = [ drag_val[0], drag_val[1], drag_val[2] ];
				
				switch(drag_axis) {
					case 0 : 
					case 3 : nor = new __vec3(0, 1, 0); prj = new __vec3(1, 0, 0); app =  0; break;
					case 1 : 
					case 4 : nor = new __vec3(0, 0, 1); prj = new __vec3(0, 1, 0); app = -2; break;
					case 2 : 
					case 5 : nor = new __vec3(1, 0, 0); prj = new __vec3(0, 0, 1); app =  1; break;
				}
				
				var pln = new __plane(drag_original, nor);
				mAdj = d3d_intersect_ray_plane(ray, pln);
				
				if(drag_pre0 != undefined) {
					var _diff = mAdj.subtract(drag_pre0);
					var _dist = _diff.dot(prj);
					
					val[abs(app)] -= _dist * (app >= 0? 1 : -1);
				}
				
				drag_pre0 = mAdj;
				
				if(inputs[index].setValue(val))
					UNDO_HOLDING = true;
				
				drag_val  = [ val[0], val[1], val[2] ];
			}
				
			setMouseWrap();
			drag_px = _mx;
			drag_py = _my;
		}
			
		if(_hover != noone && mouse_lpress(active)) {
			drag_axis = _hover;
			drag_pre0 = undefined;
			drag_pre1 = undefined;
			drag_mx	= _mx;
			drag_my	= _my;
			drag_px = _mx;
			drag_py = _my;
			drag_cx = cx;
			drag_cy = cy;
			
			drag_val = _pos;
			drag_original = new __vec3(_pos);
		}
	}
	
	static drawOverlay3D = function(active, _mx, _my, _params) {
		var _pos    = getInputData(2);
		var _camera = _params.scene.camera;
		var _vpos   = new __vec3( -_pos[0], _pos[2], -_pos[1] );
		
		if(isUsingTool("Transform")) drawGizmoPosition(2, _vpos, active, _params, _mx, _my);
		
		if(drag_axis != noone && mouse_lrelease()) {
			drag_axis    = noone;
			UNDO_HOLDING = false;
		}
		
	}
	
	static processData = function(_outData, _data, _array_index = 0) {
		#region data
			var _dim  = _data[ 0];
			
			var _shp  = _data[ 1];
			var _size = _data[21];
			var _rad  = _data[22];
			var _thk  = _data[23];
			var _crop = _data[24];
			var _angl = _data[25];
			var _heig = _data[26];
			var _radR = _data[27];
			var _sizz = _data[28];
			var _corn = _data[39];
			var _sz2d = _data[40];
			var _side = _data[41];
			
			var _rond = _data[12];
			var _elon = _data[11];
			
			var _wavA = _data[15];
			var _wavI = _data[16];
			var _wavS = _data[17];
			var _twsX = _data[18];
			var _twsA = _data[19];
			
			var _pos  = _data[ 2];
			var _rot  = _data[ 3];
			var _sca  = _data[ 4];
			
			var _tileActive  = _data[45];
			var _tileSpace   = _data[20];
			var _tileAmount  = _data[29];
			var _tilePos     = _data[46];
			var _tileRot     = _data[47];
			var _tileSca     = _data[48];
			
			var _amb  = _data[ 9];
			var _tex  = _data[36];
			var _texF = _data[50];
			
			var _spec = _data[51];
			var _refl = _data[35];
			
			var _triS = _data[37];
			var _texs = _data[38];
			
			var _crt  = _data[42];
			var _csa  = _data[43];
			var _ort  = _data[13];
			var _ortS = _data[14];
			var _fov  = _data[ 5];
			var _rng  = _data[ 6];
			
			var _ren  = _data[44];
			var _bgd  = _data[31];
			var _bgc  = _data[30];
			var bgEnv = _data[34];
			var _eint = _data[49];
			var _ambI = _data[10];
			
			var _depR = _data[54];
			var _dpi  = _data[ 7];
			
			var _lPos = _data[ 8];
			var _lInt = _data[53];
			var _lCol = _data[52];
			
			var _vol  = _data[32];
			var _vden = _data[33];
		#endregion
		
		#region visibility
			inputs[21].setVisible(false);
			inputs[22].setVisible(false);
			inputs[23].setVisible(false);
			
			outputs[0].setVisible(_ren);
			
			var _shape = shape_types[_shp];
			switch(_shape) { // Size
				case "Box" : 
				case "Box Frame" : 
				case "Ellipse" : 
					inputs[21].setVisible(true);
					break;
			}
			
			switch(_shape) { // Radius
				case "Sphere" : 
				case "Torus" : 
				case "Cut Sphere" : 
				case "Cut Hollow Sphere" : 
				case "Capped Torus" : 
				case "Cylinder" : 
				case "Capsule" : 
				case "3D Arc" : 
				case "Pie" : 
					inputs[22].setVisible(true);
					break;
			}
			
			switch(_shape) { // Thickness
				case "Box Frame" : 
				case "Box Round" : 
				case "Torus" : 
				case "Cut Hollow Sphere" : 
				case "Capped Torus" : 
				case "Terrain" : 
				case "Extrude" : 
				case "Prism" : 
				case "Pie" : 
					inputs[23].setVisible(true);
					break;
			}
			
			inputs[24].setVisible(_shape == "Cut Sphere"   || _shape == "Cut Hollow Sphere");
			inputs[25].setVisible(_shape == "Capped Torus" || _shape == "Cone"    || _shape == "3D Arc"  || _shape == "Pie");
			inputs[26].setVisible(_shape == "Cylinder"     || _shape == "Capsule" || _shape == "Cone"    || _shape == "Capped Cone" || _shape == "Round Cone");
			inputs[27].setVisible(_shape == "Capped Cone"  || _shape == "Round Cone" );
			inputs[28].setVisible(_shape == "Octahedron"   || _shape == "Pyramid" || _shape == "Terrain" || _shape == "Extrude");
			inputs[39].setVisible(_shape == "Box Round");
			inputs[40].setVisible(_shape == "Box Round");
			inputs[41].setVisible(_shape == "Prism");
			
			inputs[ 5].setVisible(_ort == 0);
			inputs[14].setVisible(_ort == 1);
		#endregion
		
		var _outSurf = surface_verify(_outData[0], _dim[0], _dim[1]);
		temp_surface[1] = surface_verify(temp_surface[1], 8192, 8192);
		
		var _shape = shape_types[_shp];
		var _shpI  = 0;
		
		switch(_shape) {
			case "Plane" :				_shpI = 100;							break;
			case "Box" :				_shpI = 101;							break;
			case "Box Frame" :      	_shpI = 102;							break;
			case "Box Round" :      	_shpI = 103;							break;
								
			case "Sphere" :         	_shpI = 200;							break;
			case "Ellipse" :        	_shpI = 201;							break;
			case "Cut Sphere" :     	_shpI = 202;							break;
			case "Cut Hollow Sphere" :	_shpI = 203; _crop = _crop / pi * 2.15;	break;
			case "Torus" :          	_shpI = 204;							break;
			case "Capped Torus" :   	_shpI = 205;							break;
			
			case "Cylinder" :       	_shpI = 300;							break;
			case "Capsule" :        	_shpI = 301;							break;
			case "Cone" :           	_shpI = 302;							break;
			case "Capped Cone" :    	_shpI = 303;							break;
			case "Round Cone" :     	_shpI = 304;							break;
			case "3D Arc" :         	_shpI = 305;							break;
			case "Prism" :         		_shpI = 306;							break;
			case "Pie" :         		_shpI = 307;							break;
			
			case "Octahedron" :     	_shpI = 400;							break;
			case "Pyramid" :        	_shpI = 401;							break;
		}
		
		#region object
			object.operations    = -1;
			object.shapeAmount   =  1;
			
			object.shape         = _shpI;
			object.size          = _size;
			object.radius        = _rad ;
			object.thickness     = _thk ;
			object.crop          = _crop;
			object.angle         = degtorad(_angl);
			object.height        = _heig;
			object.radRange      = _radR;
			object.sizeUni       = _sizz;
			object.elongate      = _elon;
			object.rounded       = _rond;
			object.corner        = _corn;
			object.size2D        = _sz2d;
			object.sides         = _side;
			
			object.waveAmp       = _wavA;
			object.waveInt       = _wavI;
			object.waveShift     = _wavS;
			
			object.twistAxis     = _twsX;
			object.twistAmount   = _twsA;
			
			object.position      = _pos;
			object.rotation      = _rot;
			object.objectScale   = _sca;
			
			object.tileActive    = _tileActive;
			object.tileAmount    = _tileAmount;
			object.tileSpace     = _tileSpace;
			object.tilePos       = _tilePos;
			object.tileRot       = _tileRot;
			object.tileSca       = _tileSca;
			
			object.diffuseColor  = colorToArray(_amb, true);
			object.specular      = _spec;
			object.reflective    = _refl;
			    
			object.volumetric    = _vol;
			object.volumeDensity = _vden;
			    
			object.texture       = [ _tex  ];
			object.textureFilter = [ _texF ];
			object.useTexture    = is_surface(_tex);
			object.textureScale  = _texs;
			object.triplanar     = _triS;
				
			object.setTexture(temp_surface[1]);
		#endregion
		
		#region environment
			var txs = attributes.texture_size;
			temp_surface[0] = surface_verify(temp_surface[0], txs, txs);
			
			var tx = 1024;
			surface_set_shader(temp_surface[0]);
				gpu_set_tex_filter(_eint);
				draw_surface_stretched_safe(bgEnv, tx * 0, tx * 0, tx, tx);
				gpu_set_tex_filter(false);
			surface_reset_shader();
			
			environ.surface    = temp_surface[0];
			environ.bgEnv      = bgEnv;
			environ.envFilter  = _eint;
			
			environ.projection = _ort;
			environ.fov        = _fov;
			environ.orthoScale = _ortS;
			environ.viewRange  = _rng;
			
			environ.depthRange = _depR;
			environ.depthInt   = _dpi;
			
			environ.bgColor    = _bgc;
			environ.bgDraw     = _bgd;
			environ.ambInten   = _ambI;
			
			environ.light      = _lPos;
			environ.lightInten = _lInt;
			environ.lightColor = _lCol;
		#endregion
			
		if(_ren) {
			surface_set_shader(_outSurf, sh_rm_primitive);
			gpu_set_texfilter(getAttribute("interpolate") > 1);
				shader_set_f( "camRotation", _crt );
				shader_set_f( "camScale",    _csa );
				shader_set_f( "camRatio",    _dim[0] / _dim[1] );
				
				environ.apply();
				object.apply();
				
				draw_empty();
			surface_reset_shader();
		}
		
		var _shapeItem = array_safe_get(shape_types_str, _shp);
		if(_ren) {
			node_draw_icon = undefined; 
			always_pad     = false; 
		} else if(is(_shapeItem, scrollItem))
			setDrawIcon(s_node_shape_sdf, true, _shapeItem.spr_ind);
		
		_outData[0] = _outSurf;
		_outData[1] = object;
		
		return _outData; 
	}
	
} 
