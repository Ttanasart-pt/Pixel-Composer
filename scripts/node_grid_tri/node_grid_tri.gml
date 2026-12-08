#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Grid_Tri", "Render Type > Toggle", "R", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[8].setValue((_n.inputs[8].getValue() + 1) % 4); });
	});
#endregion

function Node_Grid_Tri(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Triangle Grid";
	
	newInput( 9, nodeValue_Seed());
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput(23, nodeValue_Surface( "UV Map"     ));
	newInput(24, nodeValue_Slider(  "UV Mix", 1  ));
	newInput(22, nodeValue_Surface( "Mask" ));
	
	////- =Pattern
	newInput( 1, nodeValue_Vec2(     "Position", [.5,.5]   )).setHotkey("G").useUnit();
	newInput( 4, nodeValue_Rotation( "Angle",     0        )).setHotkey("R").setMappable(13).setPieMenu();
	newInput( 2, nodeValue_Vec2(     "Scale",    [.25,.25] )).setHotkey("S").useUnit().setMappable(11).setPieMenu();
	newInput( 3, nodeValue_Slider(   "Gap",      .1, [0,.5,.001] )).setMappable(12).setPieMenu();
	
	////- =Shift
	newInput(29, nodeValue_Slider(   "Shift",            0, [-1,1,.01] ));
	newInput(31, nodeValue_Slider(   "Random Shift",     0             ));
	newInput(32, nodeValue_SeedFloat( "Shift Seed"                      ));
	newInput(30, nodeValue_Slider(   "Secondary Shift",  0             ));
	
	////- =Render
	newInput( 8, nodeValue_EScroll(  "Render Type",  0, ["Colored tile", "Height map", "Texture grid", "Texture sample"]));
	newInput( 5, nodeValue_Gradient( "Tile Color", gra_white        )).setMappable(17).addShift(27);
	newInput(28, nodeValue_SeedFloat( "Color Seed"                   ));
	newInput( 6, nodeValue_Color(    "Gap Color",  ca_black         ));
	
	newInput( 7, nodeValue_Surface(  "Texture"                      ));
	newInput(21, nodeValue_Bool(     "Use Texture Dimension", false ));
	newInput(10, nodeValue_Bool(     "Anti-aliasing",         false ));
	
	newInput(20, nodeValue_SliRange( "Level In",              [0,1] ));
	newInput(33, nodeValue_SliRange( "Level Out",             [0,1] ));
	
	////- =Texture Transform
	newInput(14, nodeValue_Bool(       "Truchet",         false           ));
	newInput(15, nodeValue_Int(        "Texture Seed",    seed_random()   ));
	newInput(25, nodeValue_Vec2_Range( "Random Position", [0,0,0,0]       ));
	newInput(19, nodeValue_RotRange(   "Random Angle",    [0,0]           ));
	newInput(26, nodeValue_Vec2_Range( "Random Scale",    [1,1,1,1], true ));
	newInput(16, nodeValue_Slider(     "Flip Threshold",  .5              ));
	// input 34
	
	input_display_list = [ 9, 
		[ "Output",  false ],  0, 23, 24, 22, 
		[ "Pattern", false ],  1,  4, 13,  2, 11,  3, 12, 
		[ "Shift",   false ], 29, [31, true], 32, -1, 30, 
		[ "Render",	 false ],  8,  [5, true], 17, 27, 28, -1,  6,  7, 21, 10, 20, 33, 
			[ "/Texture Transform", true, 14], 15, 25, 19, 26, 16, 
	];
	
	newOutput( 0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone) );
	newOutput( 1, nodeValue_Output("Heightmap",   VALUE_TYPE.surface, noone) );
	
	////- Nodes
	
	attribute_surface_depth();
	attribute_interpolation();
	attribute_oversample();
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _dim = getDimension(preview_index);
		var _pos = getInputData(1);
		var _rot = getInputData(4);
		var  px  = _x + _pos[0] * _s;
		var  py  = _y + _pos[1] * _s;
		
		drawOverlayInput(inputs[ 1].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my                           ));
		drawOverlayInput(inputs[ 2].drawOverlay(w_hoverable, active, px, py, _s, _mx, _my, 1, [1.5,sqrt(3)/2], _rot ));
		drawOverlayInput(inputs[ 4].drawOverlay(w_hoverable, active, px, py, _s, _mx, _my                           ));
		drawOverlayInput(inputs[18].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, getInputData(0)        ));
		
		return w_hovering;
	}
	
	static getDimension = function(_arr = 0) {
		var _dim = getInputData( 0,, _arr);
		var _sam = getInputData( 7,, _arr);
		var _mod = getInputData( 8,, _arr);
		var _txd = getInputData(21,, _arr);
		var _tex = _mod == 3 || _mod == 4;
		
		if(is_surface(_sam) && _tex && _txd) 
			return surface_get_dimension(_sam);
		return _dim;
	}
	
	static processData = function(_outData, _data, _array_index) {
		#region data
			var _dim  = getDimension(_array_index);
			var _pos  = _data[ 1];
			var _sam  = _data[ 7];
			var _mode = _data[ 8];
			var _sed  = _data[ 9];
			var _aa   = _data[10];
			
			var _col_gap  = _data[6];
			var _tex_mode = _mode == 2 || _mode == 3;
			
			inputs[ 5].setVisible(_mode != 1);
			inputs[ 6].setVisible(_mode != 1);
			inputs[20].setVisible(_mode == 1);
			
			inputs[ 7].setVisible(_tex_mode, _tex_mode);
			inputs[21].setVisible(_tex_mode, _tex_mode);
		#endregion
		
		surface_set_shader(_outData, sh_grid_tri);
			shader_set_uv(_data[23], _data[24]);
		    shader_set_interpolation(_sam);
		    
			shader_set_f( "position",  _pos[0] / _dim[0], _pos[1] / _dim[1]);
			shader_set_f( "dimension", _dim[0], _dim[1]);
			
			shader_set_m( "scale", _data[2], _data[11], inputs[2]);
			shader_set_m( "width", _data[3], _data[12], inputs[3]);
			shader_set_m( "angle", _data[4], _data[13], inputs[4]);
			
			shader_set_f( "seed",      _sed      );
			shader_set_i( "mode",      _mode     );
			shader_set_i( "aa",        _aa       );
			shader_set_c( "gapCol",    _col_gap  );
			
			shader_set_2( "levelIn",   _data[20] );
			shader_set_2( "levelOut",  _data[33] );
			
			shader_set_f( "shift",         _data[29] );
			shader_set_f( "secShift",      _data[30] );
			shader_set_f( "randShift",     _data[31] );
			shader_set_f( "randShiftSeed", _data[32] );
			
			shader_set_i( "textureTransform", _data[14] );
			shader_set_f( "textureSeed",      _data[15] );
			shader_set_4( "texturePosition",  _data[25] );
			shader_set_2( "textureAngle",     _data[19] );
			shader_set_4( "textureScale",     _data[26] );
			shader_set_f( "textureFlip",      _data[16] );
			
			shader_set_f( "gradient_shift",   _data[27] );
			shader_set_f( "gradient_seed",    _data[28] );
			shader_set_gradient(_data[5], _data[17], _data[18], inputs[5]);
			
			if(is_surface(_sam))	draw_surface_stretched_safe(_sam, 0, 0, _dim[0], _dim[1]);
			else					draw_sprite_ext(s_fx_pixel, 0, 0, 0, _dim[0], _dim[1], 0, c_white, 1);
		surface_reset_shader();
		
		_outData[0] = mask_apply_empty(_outData[0], _data[input_mask_index]);
		return _outData;
	}
}