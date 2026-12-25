#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Noise", "Color Mode > Toggle", "C", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue((_n.inputs[2].getValue() + 1) % 3); });
	});
#endregion

function Node_Noise(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Noise";
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput( 7, nodeValue_Surface( "UV Map"     ));
	newInput( 8, nodeValue_Slider(  "UV Mix", 1  ));
	newInput( 6, nodeValue_Surface( "Mask"       ));
	
	////- =Noise
	newInput( 1, nodeValue_Seed());
	newInput(12, nodeValue_Vec2(     "Position", [0,0] )).useUnit();
	newInput(13, nodeValue_Rotation( "Rotation",  0    ));
	newInput(11, nodeValue_Vec2(     "Scale",    [1,1] ));
	
	////- =Rendering
	newInput( 9, nodeValue_SliRange( "Level In",      [0,1] ));
	newInput(10, nodeValue_SliRange( "Level Out",     [0,1] ));
	newInput( 2, nodeValue_EButton(  "Color Mode",     0, [ "Greyscale", "RGB", "HSV" ] ));
	newInput( 3, nodeValue_SliRange( "Color R Range", [0,1] ));
	newInput( 4, nodeValue_SliRange( "Color G Range", [0,1] ));
	newInput( 5, nodeValue_SliRange( "Color B Range", [0,1] ));
	// 14
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [
		[ "Output",     false ],  0,  7,  8,  6, 
		[ "Noise",      false ],  1, 12, 13, 11, 
		[ "Rendering",  false ],  9, 10,  2,  3,  4,  5, 
	];
	
	////- Nodes
	
	attribute_surface_depth();
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _dim = _data[ 0];
			
			var _sed = _data[ 1];
			var _pos = _data[12];
			var _rot = _data[13];
			var _sca = _data[11];
			
			var _lvl = _data[ 9];
			var _lvo = _data[10];
			
			var _col = _data[ 2];
			var _clr = _data[ 3];
			var _clg = _data[ 4];
			var _clb = _data[ 5];
			
			inputs[3].setVisible(_col != 0);
			inputs[4].setVisible(_col != 0);
			inputs[5].setVisible(_col != 0);
			
			inputs[3].name = _col == 1? "Color R range" : "Color H range";
			inputs[4].name = _col == 1? "Color G range" : "Color S range";
			inputs[5].name = _col == 1? "Color B range" : "Color V range";
		#endregion
		
		surface_set_shader(_outSurf, sh_noise);
			shader_set_uv(_data[7], _data[8]);
			
			shader_set_f( "seed", _sed );
			
			shader_set_2( "dimension", _dim );
			shader_set_2( "position",  _pos );
			shader_set_f( "rotation",  _rot );
			shader_set_2( "scale",     _sca );
			
			shader_set_2( "levelIn",   _lvl );
			shader_set_2( "levelOut",  _lvo );
			
			shader_set_i( "colored",   _col );
			shader_set_2( "colorRanR", _clr );
			shader_set_2( "colorRanG", _clg );
			shader_set_2( "colorRanB", _clb );
			draw_empty();
		surface_reset_shader();
		
		_outSurf = mask_apply_empty(_outSurf, _data[input_mask_index]);
		return _outSurf;
	}
}