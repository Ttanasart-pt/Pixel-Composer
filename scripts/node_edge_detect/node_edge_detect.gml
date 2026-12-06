#region
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Edge_Detect", "Algorithm > Toggle", "A", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[1].setValue((_n.inputs[1].getValue() + 1) % 4); });
	});
#endregion

function Node_Edge_Detect(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Edge Detect";
	
	newActiveInput(5);
	newInput(6, nodeValue_Toggle("Channel", 0b1111, { data: array_create(4, THEME.inspector_channel) }));
	
	////- =Surfaces
	newInput( 0, nodeValue_Surface( "Surface In" )).setRequired();
	newInput( 3, nodeValue_Surface( "Mask"       ));
	newInput( 4, nodeValue_Slider(  "Mix",    1  ));
	__init_mask_modifier(3, 7); // inputs 7, 8
	newInput( 2, nodeValue_EScroll( "Oversample mode", 0, [ "Empty", "Clamp", "Repeat" ]));
		
	////- =Edge
	newInput( 1, nodeValue_EScroll( "Algorithm",  2, ["Sobel", "Prewitt", "Laplacian", "Neighbor max diff", "Radial Scan"] )).setPieMenu();
	newInput(12, nodeValue_Bool(    "Shape Edge", true  ));
	newInput(13, nodeValue_Float(   "Radius",     3     )).setUnitSimple(false);
	newInput(16, nodeValue_Slider(  "Threshold", .1     ));
	
	////- =Rendering
	newInput( 9, nodeValue_EScroll(  "Color", 0, [ "Color", "Greyscale", "BW" ] ));
	newInput(14, nodeValue_Bool(     "Distance",      false ));
	/**/ newInput(15, nodeValue_Bool(     "Anti-Aliasing", false ));
	newInput(10, nodeValue_Range(    "Level In",      [0,1] ));
	newInput(11, nodeValue_Range(    "Level Out",     [0,1] ));
	// 17
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 5, 6, 
		[ "Surfaces",     true ],  0,  3,  4,  7,  8, 
		[ "Edge detect", false ],  1, 12, 13, 16, 
		[ "Rendering",   false ],  9, 14, 10, 11, 
	];
	
	////- Nodes
	
	attribute_surface_depth();
	attribute_oversample();
	
	attributes.filter = [ 1, 1, 0, 
	                      1, 0, 0, 
	                      0, 0, 0 ];
	filtering_vl      = false;
	
	filter_button = new buttonAnchor(noone, function(ind) /*=>*/ {
		if(mouse_lpress()) filtering_vl = !attributes.filter[ind];
		attributes.filter[ind] = filtering_vl;
		triggerRender();
	});
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var surf  = _data[ 0];
			
			var filt  = _data[ 1];
			var edge  = _data[12];
			var radi  = _data[13];
			var thrs  = _data[16];
			
			var colr  = _data[ 9];
			var dist  = _data[14];
			var daa   = _data[15];
			var levl  = _data[10];
			var levo  = _data[11];
			
			var over  = getAttribute("oversample");
			
			inputs[12].setVisible(filt != 4);
			inputs[13].setVisible(filt == 4);
			inputs[16].setVisible(filt == 4);
			
			inputs[ 9].setVisible(filt != 4);
			inputs[14].setVisible(filt == 4);
			inputs[15].setVisible(filt == 4);
		#endregion
		
		inputs[1].getEditWidget().setFrontButton(filt == 3? filter_button : noone);
		filter_button.index = attributes.filter;
		
		if(filt == 4) {
			surface_set_shader(_outSurf, sh_edge_detect_scan);
				shader_set_dim( "dimension",   surf );
				shader_set_i(   "sampleMode",  over );
				
				shader_set_i(   "colorMode",   colr );
				shader_set_2(   "levelIn",     levl );
				shader_set_2(   "levelOut",    levo );
				shader_set_i(   "rendDist",    dist );
				// shader_set_i(   "antialias",   daa  );
				
				shader_set_f(   "radius",      radi );
				shader_set_f(   "threshold",   thrs );
				shader_set_f(   "resolution",  32   );
				
				// if(daa) gpu_set_texfilter(true);
				draw_surface_safe(surf);
			surface_reset_shader();
			
		} else {
			surface_set_shader(_outSurf, sh_edge_detect);
				shader_set_dim( "dimension",   surf );
				shader_set_i(   "filter",      filt );
				shader_set_i(   "sampleMode",  over );
				
				shader_set_i(   "colorMode",   colr );
				shader_set_2(   "levelIn",     levl );
				shader_set_2(   "levelOut",    levo );
				
				shader_set_i(   "edge",        edge );
				shader_set_i(   "sides",       attributes.filter );
				
				draw_surface_safe(surf);
			surface_reset_shader();
		}
		
		__process_mask_modifier(_data);
		_outSurf = mask_apply_input(surf, _outSurf, _data[3], _data[4], inputs[3]);
		_outSurf = channel_apply(surf, _outSurf, _data[6]);
		
		return _outSurf;
	}
}