#region create
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Normal", "Height > Set", KEY_GROUP.numeric, MOD_KEY.none, function(val) /*=>*/ { GRAPH_FOCUS_NUMBER _n.inputs[1].setValue(KEYBOARD_NUMBER); });
		addHotkey("Node_Normal", "Flip X > Toggle",    "F", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[5].setValue(!_n.inputs[5].getValue()); });
		addHotkey("Node_Normal", "Normalize > Toggle", "N", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[4].setValue(!_n.inputs[4].getValue()); });
	});
#endregion

function Node_Normal(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Normal";
	
	newActiveInput(3);
	
	////- =Surfaces
	newInput( 0, nodeValue_Surface("Surface In")).setRequired();
	
	////- =Normal
	newInput( 1, nodeValue_Float(  "Height",    1           )).setMappable(6).setPieMenu();
	newInput( 2, nodeValue_Slider( "Smooth",    0, [0,4,.1] )).setMappable(7).setPieMenu().setTooltip("Include diagonal pixel in normal calculation, which leads to smoother output.");
	newInput( 9, nodeValue_Bool(   "Trim Flat", false       )).setPieMenu();
	
	////- =Rendering
	newInput(11, nodeValue_Slider( "Mix",            1 ))
	newInput( 5, nodeValue_Bool(   "Flip X",      true )).setPieMenu();
	newInput( 8, nodeValue_Bool(   "Flip Y",     false )).setPieMenu();
	newInput( 4, nodeValue_Bool(   "Normalize",   true )).setPieMenu();
	newInput(10, nodeValue_Bool(   "Solid BG",   false ));
	// 12
		
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [  3,
		[ "Surfaces",  false ],  0,
		[ "Normal",    false ],  1,  6,  2,  7, 9, 
		[ "Rendering", false ], 11,  5,  8,  4, 10, 
	];
	
	////- Node
	
	attribute_surface_depth();
	attribute_oversample();
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		PROCESSOR_OVERLAY_CHECK
		
		var _dim = getDimension(preview_index);
		var _cx = _x + _dim[0] / 2 * _s;
		var _cy = _y + _dim[1] / 2 * _s;
		
		drawOverlayInput(inputs[ 1].drawOverlay(w_hoverable, active, _cx, _cy, _s, _mx, _my,  0, _dim[0] / 32));
		drawOverlayInput(inputs[ 2].drawOverlay(w_hoverable, active, _cx, _cy, _s, _mx, _my, 90, _dim[1] /  2));
		
		return w_hovering;
	}
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _surf = _data[ 0];
			
			var _hei  = _data[ 1];
			var _smt  = _data[ 2];
			var _igb  = _data[ 9];
			
			var _mix  = _data[11];
			var _swx  = _data[ 5];
			var _swy  = _data[ 8];
			var _nor  = _data[ 4];
			var _sol  = _data[10];
		#endregion
		
		surface_set_shader(_outSurf, sh_normal);
			gpu_set_texfilter(true);
			shader_set_i( "sampleMode", getAttribute("oversample")   );
			shader_set_f( "dimension",  surface_get_dimension(_surf) );
			shader_set_f( "blend",   _mix );
			
			shader_set_m( "height",  _hei, _data[6], inputs[1]);
			shader_set_m( "smooth",  _smt, _data[7], inputs[2]);
			shader_set_i( "ignoreBlack", _igb );
			
			shader_set_i( "normal",  _nor );
			shader_set_i( "swapx",   _swx );
			shader_set_i( "swapy",   _swy );
			shader_set_i( "solidBG", _sol );
			
			draw_surface_safe(_surf);
			gpu_set_texfilter(false);
		surface_reset_shader();
		
		return _outSurf;
	}
}