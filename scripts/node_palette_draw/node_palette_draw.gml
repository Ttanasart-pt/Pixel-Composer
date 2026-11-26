function Node_Palette_Draw(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Draw Palette";
	
	////- Output
	newInput( 0, nodeValue_Dimension());
	
	////- Palette
	newInput( 1, nodeValue_Palette( "Palette" )).setVisible(true, true).setRequired();
	newInput( 7, nodeValue_Slider(  "Shift",    0, [-1,1,.01] ));
	newInput( 8, nodeValue_Float(   "Scale",    1 ));
	newInput( 6, nodeValue_EScroll( "Overflow", 0, [ "Loop", "Ping Pong", "Clamp" ] ));
	
	////- Transform
	newInput( 3, nodeValue_Vec2( "Position", [.5,.5] )).setUnitSimple().setHotkey("G");
	newInput( 4, nodeValue_Rot(  "Rotation",  0      )).setHotkey("R");
	newInput( 5, nodeValue_Vec2( "Scale",    [1,1]   )).setHotkey("S");
	
	////- Rendering
	__gradTypes = __enum_array_gen(["Linear", "Circular", "Radial", "Diamond"], s_node_gradient_type);
	newInput( 2, nodeValue_EScroll( "Pattern", 0, __gradTypes ));
	// 9
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 
		[ "Output",    false ],  0, 
		[ "Palette",   false ],  1,  7,  8,  6, 
		[ "Transform", false ],  3,  4,  5, 
		[ "Rendering", false ],  2, 
	];
	
	////- Nodes
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _pos = getInputSingle(3);
		var  px  = _x + _pos[0] * _s;
		var  py  = _y + _pos[1] * _s;
		
		drawOverlayInput(inputs[ 3].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
		drawOverlayInput(inputs[ 4].drawOverlay(w_hoverable, active, px, py, _s, _mx, _my));
		
		return w_hovering;
	}
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _dim  = _data[ 0];
			
			var _palt = _data[ 1];
			var _pshf = _data[ 7];
			var _psca = _data[ 8];
			var _over = _data[ 6];
			
			var _posi = _data[ 3];
			var _rota = _data[ 4];
			var _scal = _data[ 5];
			
			var _patt = _data[ 2];
		#endregion
		
		_outSurf = surface_verify(_outSurf, _dim[0], _dim[1]);
		var pamo = array_length(_palt);
		
		surface_set_shader(_outSurf, sh_palette_draw);
			shader_set_2( "dimension", _dim  );
			
			shader_set_i( "pattern",   _patt );
			shader_set_f( "pShift",    _pshf );
			shader_set_f( "pScale",    _psca );
			shader_set_i( "overflow",  _over );
			
			shader_set_2( "position",  _posi );
			shader_set_f( "rotation",  _rota );
			shader_set_2( "scale",     _scal );
			
			shader_set_palette( _palt );
			
			draw_empty();
		surface_reset_shader();
		
		return _outSurf; 
	}
}

/* dynamic inputs
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		newInput(index, nodeValue_Surface("Input")).setVisible(true, true);
		
		postCreateNewInput(index);
		refreshDynamicDisplay();
		return inputs[index];
	} 
	
	setDynamicInput(1);
*/