#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Cross_Section", "Axis > Toggle", "A", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[1].setValue((_n.inputs[1].getValue() + 1) % 2); });
		addHotkey("Node_Cross_Section", "Mode > Toggle", "M", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[4].setValue((_n.inputs[4].getValue() + 1) % 2); });
	});
#endregion

function Node_Cross_Section(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Draw Cross Section";
	
	////- =Surfaces
	newInput( 0, nodeValue_Surface( "Surface In" )).setRequired();
	newInput( 5, nodeValue_Surface( "Mask"       ));
	
	////- =Axis
	newInput( 1, nodeValue_EButton( "Axis", 0 , [ "X", "Y" ] )).setPieMenu();
	newInput( 2, nodeValue_Slider(  "Position", 0 )).setHotkey("G").setPieMenu();
	
	////- =Output
	newInput( 4, nodeValue_EButton(  "Mode",           0 , [ "BW", "Colored" ] )).setPieMenu();
	newInput( 7, nodeValue_SliRange( "Level",         [0,1] ));
	newInput( 3, nodeValue_Bool(     "Anti-aliasing", false )).setPieMenu();
	newInput( 6, nodeValue_Bool(     "To Alpha",      false )).setPieMenu();
	// 8
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone ));
	
	input_display_list = [
		[ "Surfaces", false ],  0,  5, 
		[ "Axis",     false ],  1,  2, 
		[ "Output",   false ],  4,  7,  3,  6, 
	];
	
	////- Node
	
	attribute_surface_depth();
		
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, params) {
		PROCESSOR_OVERLAY_CHECK
		
		var _surf = getInputData(0);
		var _iaxs = getInputData(1);
		var _posi = getInputData(2);
		var _dim  = getDimension(preview_index);
		
		if(_iaxs == 0) {
			var _x0 = _x;
			var _y0 = _y + _posi * _dim[1] * _s;
			var _x1 = _x + _dim[0] * _s;
			var _y1 = _y0;
			
		} else {
			var _x0 = _x + _posi * _dim[0] * _s;
			var _y0 = _y;
			var _x1 = _x0;
			var _y1 = _y + _dim[1] * _s;
		}
		
		var cx = _x + _dim[0] * _s / 2;
		var cy = _y + _dim[1] * _s / 2;
		
		draw_set_color(COLORS._main_accent);
		draw_line(_x0, _y0, _x1, _y1);
		
		if(_iaxs == 0) drawOverlayInput(inputs[2].drawOverlay(w_hoverable, active, cx, _y, _s, _mx, _my, -90, _dim[0] ));
		else           drawOverlayInput(inputs[2].drawOverlay(w_hoverable, active, _x, cy, _s, _mx, _my,   0, _dim[1] ));
	}
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _surf = _data[ 0];
			
			var _iaxs = _data[ 1];
			var _posi = _data[ 2];
			
			var _mode = _data[ 4];
			var _levl = _data[ 7];
			var _aa   = _data[ 3];
			var _alph = _data[ 6];
		#endregion
		
		var _dim  = surface_get_dimension(_surf);
		_outSurf  = surface_verify(_outSurf, _dim[0], _dim[1]);
		
		surface_set_shader(_outSurf, sh_cross_section);
			gpu_set_tex_filter(_aa);
			shader_set_f( "dimension", _dim  );
			
			shader_set_i( "iAxis",     _iaxs );
			shader_set_f( "position",  _posi );
			
			shader_set_i( "aa",        _aa   );
			shader_set_i( "mode",      _mode );
			shader_set_i( "alpha",     _alph );
			shader_set_2( "level",     _levl );
			
			draw_surface_safe(_surf);
			gpu_set_tex_filter(false);
		surface_reset_shader();
		
		_outSurf = mask_apply_empty(_outSurf, _data[input_mask_index]);
		return _outSurf;
	}
}