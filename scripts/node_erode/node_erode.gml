#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Erode", "Width > Set", KEY_GROUP.numeric, MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS_NUMBER _n.inputs[1].setValue(KEYBOARD_NUMBER); });
		addHotkey("Node_Erode", "Preserve Border > Toggle",  "B", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue(!_n.inputs[2].getValue()); });
		addHotkey("Node_Erode", "Use Alpha > Toggle",        "A", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[3].setValue(!_n.inputs[3].getValue()); });
	});
#endregion

function Node_Erode(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Erode";
	
	newActiveInput(6);
	newInput( 7, nodeValue_Toggle( "Channel", 0b1111, { data: array_create(4, THEME.inspector_channel) }));
	
	////- =Surfaces
	newInput( 0, nodeValue_Surface( "Surface In" )).setRequired();
	newInput( 4, nodeValue_Surface( "Mask"       ));
	newInput( 5, nodeValue_Slider(  "Mix", 1     ));
	__init_mask_modifier(4, 8); // inputs 8, 9, 
	
	////- =Erode
	newInput(11, nodeValue_EScroll( "Pattern",    0, [ "Radial", "Box", "Diamond", "Cross" ] )).setPieMenu();
	newInput( 1, nodeValue_Int(     "Width",      1 )).setHotkey("S").setMappable(10).setPieMenu();
	newInput( 2, nodeValue_Bool(    "Preserve Border", false ));
	newInput( 3, nodeValue_Bool(    "Use Alpha",        true ));
	// input 11
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [  6,  7,
		[ "Surfaces", true ],  0,  4,  5,  8,  9, 
		[ "Erode",   false ], 11,  1, 10,  3, 
	];
	
	////- Node
	
	attribute_surface_depth();
	attribute_oversample();
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		PROCESSOR_OVERLAY_CHECK
		
		var _dim = getDimension(preview_index);
		var _cx = _x + _dim[0] / 2 * _s;
		var _cy = _y + _dim[1] / 2 * _s;
		
		drawOverlayInput(inputs[1].drawOverlay(w_hoverable, active, _cx, _cy, _s, _mx, _my));
		
		return w_hovering;
	}
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _surf = _data[0];
			
			var _mod = _data[11];
			var _wid = _data[ 1];
			var _bor = _data[ 2];
			var _alp = _data[ 3];
		#endregion
		
		var _dim = surface_get_dimension(_surf);
		surface_set_shader(_outSurf, sh_erode);
			shader_set_i( "sampleMode", getAttribute("oversample"));
			shader_set_2( "dimension", _dim );
			
			shader_set_i( "mode",   _mod );
			shader_set_m( "size",   _wid, _data[10], inputs[1] );
			shader_set_i( "border", _bor );
			shader_set_i( "alpha",  _alp );
			
			draw_surface_safe(_surf);
		surface_reset_shader();
		
		__process_mask_modifier(_data);
		_outSurf = mask_apply_input(_surf, _outSurf, _data[4], _data[5], inputs[4]);
		_outSurf = channel_apply(_surf, _outSurf, _data[7]);
		
		return _outSurf;
	}
}