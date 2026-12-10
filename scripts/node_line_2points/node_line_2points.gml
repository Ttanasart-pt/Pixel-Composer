/*
#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("", " > Set", KEY_GROUP.numeric, MOD_KEY.none, () => { GRAPH_FOCUS_NUMBER _n.inputs[1].setValue(KEYBOARD_NUMBER); });
		addHotkey("", " > ", "", MOD_KEY.none, () => { GRAPH_FOCUS _n.inputs[1].setValue(); });
		addHotkey("", " > Toggle", "", MOD_KEY.none, () => { GRAPH_FOCUS _n.inputs[1].setValue((_n.inputs[1].getValue() + 1) % 2); });
	});
#endregion
*/

function Node_Line_2Points(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Draw Line 2 Points";
	icon = THEME.node_processor_icon;
	
	newInput( 1, nodeValue_Seed());
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput(12, nodeValue_Surface( "BG Surface" ));
	
	////- =Points
	newInput(16, nodeValue_EScroll( "Point Mode",   0, [ "2 Point", "Start + Offset", "Start + Polar" ] ));
	newInput( 2, nodeValue_Vec2(    "Start Point", [0,.5] )).useUnit();
	newInput( 3, nodeValue_Vec2(    "End Point",   [1,.5] )).useUnit();
	newInput(17, nodeValue_Vec2(    "Offset",      [0, 1] )).useUnit();
	newInput(18, nodeValue_Rotation("Direction",    0     ));
	newInput(19, nodeValue_Float(   "Distance",    .5     )).useUnit();
	newInput(22, nodeValue_Range(   "Range",       [0, 1] ));
	
	////- =Line
	newInput( 4, nodeValue_Bool(    "1px Mode", false       )).setTooltip("Render pixel perfect 1px line.");
	newInput( 5, nodeValue_Range(   "Width",    [2,2], true )).setCurvable( 6, CURVE_DEF_11);
	newInput( 9, nodeValue_Toggle(  "Cap",      0, [ "Start", "End" ] ));
	newInput(11, nodeValue_Int(     "Segment",  1           ));
	
	////- =Rendering
	newInput(10, nodeValue_EScroll(  "Blend Mode", 0, [ "Normal", "Additive", "Maximum" ] ));
	
		////- =/Colors
	newInput( 7, nodeValue_Gradient( "Base Color",        gra_white )).addShift(20);
	newInput( 8, nodeValue_Gradient( "Color Over Length", gra_white )).addShift(21);
	
		////- =/Texture
	newInput(13, nodeValue_Surface(  "Texture" ));
	newInput(14, nodeValue_Vec2(     "UV Position", [0,0] ));
	newInput(15, nodeValue_Vec2(     "UV Scale",    [1,1] ));
	// 23
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [  1,
		[ "Output",       false ],  0, 12, 
		[ "Points",       false ], 16,  2,  3, 17, 18, 19, 22, 
		[ "Line",         false ],  4,  5,  6,  9, 11, 
		[ "Rendering",    false ], 10, 
			[ "/Colors",  false ], [7, true], 20, -1, [8, true], 21, -1, 
			[ "/Texture", false ], 13, 14, 15, 
	];
	
	////- Nodes
	
	attribute_surface_depth();
	attribute_interpolation();
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) {
		drawOverlayInput(inputs[ 2].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
		drawOverlayInput(inputs[ 3].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
	}
	
	static update = function() {
		#region data
			var _seed  = getInputData( 1);
			
			var _dim   = getInputData( 0);
			var _bgS   = getInputData(12);
			
			var _pMode = getInputData(16);
			var _p0    = getInputData( 2);
			var _pEnd  = getInputData( 3);
			var _off   = getInputData(17);
			var _dirr  = getInputData(18);
			var _diss  = getInputData(19);
			var _rang  = getInputData(22);
			
			var _1px   = getInputData( 4);
			var _wid   = getInputData( 5);
			var _widC  = getInputData( 6), widthCurve = inputs[ 5].attributes.curved? new curveMap(_widC) : undefined;
			var _cap   = getInputData( 9);
			var _segs  = getInputData(11);
			
			var _blnd  = getInputData(10);
			var _cBase = getInputData( 7), _cBaseS = getInputData(20);
			var _cLen  = getInputData( 8), _cLenS  = getInputData(21);
			
			var _text  = getInputData(13);
			var _tpos  = getInputData(14);
			var _tsca  = getInputData(15);
			
			inputs[ 3].setVisible(_pMode == 0);
			inputs[17].setVisible(_pMode == 1);
			inputs[18].setVisible(_pMode == 2);
			inputs[19].setVisible(_pMode == 2);
			
			inputs[ 5].setVisible(!_1px);
			
			_cBase.cache();
			_cLen.cache();
		#endregion
		
		random_set_seed(_seed);
		
		var outSurf = outputs[0].getValue();
		    outSurf = surface_verify(outSurf, _dim[0], _dim[1], attrDepth());
		
		var _p1 = _pEnd;
		
		switch(_pMode) {
			case 0 : _p1 = _pEnd; break;
			case 1 : _p1 = [ _p0[0] + _off[0], _p0[1] + _off[1] ]; break;
			case 2 : _p1 = [ _p0[0] + lengthdir_x(_diss, _dirr), _p0[1] + lengthdir_y(_diss, _dirr) ]; break;
		}
		
		var d0 = array_get_depth(_p0);
		var d1 = array_get_depth(_p1);
		
		if(d0 > 2 || d1 > 2) return;
		
		if(d0 == 1) _p0 = [_p0];
		if(d1 == 1) _p1 = [_p1];
		
		var l0 = array_length(_p0);
		var l1 = array_length(_p1);
		var lineAmo = max(l0,l1);
		
		var _subSt = 1 / _segs;
		
		surface_set_shader(outSurf, _1px? noone : sh_draw_line_width);
			shader_set_interpolation(_text);
			draw_surface_safe(_bgS);
			
			if(!_1px) {
				shader_set_2( "uvPosition", _tpos );
				shader_set_2( "uvScale",    _tsca );
				
				shader_set_i( "capStart",   bool(_cap & 0b01) );
				shader_set_i( "capEnd",     bool(_cap & 0b10) );
			}
			
			switch(_blnd) {
				case 0 : BLEND_NORMAL; break;
				case 1 : BLEND_ADD;    break;
				case 2 : BLEND_MAX;    break;
			}
			
			for( var i = 0; i < lineAmo; i++ ) {
				var i0 = i % l0;
				var i1 = i % l1;
				
				var p0 = _p0[i0];
				var p1 = _p1[i1];
				
				var p0x = p0[0];
				var p0y = p0[1];
				var p1x = p1[0];
				var p1y = p1[1];
				
				var _dir = point_direction( p0x, p0y, p1x, p1y );
				var _len = point_distance(  p0x, p0y, p1x, p1y );
				
				p0x = p0[0] + lengthdir_x(_rang[0] * _len, _dir);
				p0y = p0[1] + lengthdir_y(_rang[0] * _len, _dir);
				
				p1x = p0[0] + lengthdir_x(_rang[1] * _len, _dir);
				p1y = p0[1] + lengthdir_y(_rang[1] * _len, _dir);
				
				var _len = point_distance(  p0x, p0y, p1x, p1y );
				
				var baseColor = _cBase.evalFast(pfract(random(1) + _cBaseS));
				var _thk = random_range(_wid[0], _wid[1]);
				
				if(!_1px) {
					shader_set_f( "lineThickness", _thk );
					shader_set_f( "lineLength",    _len );
				}
				
				shader_set_gradient( _cLen );
				shader_set_f(  "gradientShift", _cLenS );
				shader_set_cr( "widthCurve", inputs[ 5].attributes.curved? _widC : undefined );
				
				draw_primitive_begin_texture(pr_trianglelist, surface_get_texture(_text));
				for( var j = 0; j < _segs; j++ ) {
					var j0 = _subSt *  j;
					var j1 = _subSt * (j + 1);
					
					var p0x = lerp(p0x, p1x, j0);
					var p0y = lerp(p0y, p1y, j0);
					
					var p1x = lerp(p0x, p1x, j1);
					var p1y = lerp(p0y, p1y, j1);
					
					if(_1px) draw_line_color(p0x, p0y, p1x, p1y, c_white, c_white);
					else     draw_line_width2_prim(p0x, p0y, p1x, p1y, _thk, _thk, _cap, c_white, c_white, j0, j1, 0, 1);
				}
				draw_primitive_end();
			}
			
		surface_reset_shader();
		
		outputs[0].setValue(outSurf);
	}
}
