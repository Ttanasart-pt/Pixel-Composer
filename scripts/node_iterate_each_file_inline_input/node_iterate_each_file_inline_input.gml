function Node_Iterate_Each_File_Inline_Input(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Loop Input";
	color = COLORS.node_blend_loop;
	loop  = noone;
	parameters.inline_draw_input = true;
	setDimension(96, 48);
	
	loopable = false;
	clonable = false;
	
	inline_input         = false;
	manual_ungroupable	 = false;
	
	newActiveInput(3);
	
	////- =Loop
	newInput( 0, nodeValue_FPath(   "Path" )).setDisplay(VALUE_DISPLAY.path_load, { filter: "dir" }).setVisible(true, false);
	newInput( 1, nodeValue_Text(    "Extensions", ".png" ));
	newInput( 2, nodeValue_EScroll( "Type", 0, [ "Surface", "Text" ] ));
	// 4
	
	newOutput( 0, nodeValue_Output( "Surface", VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "Path",    VALUE_TYPE.path,    ""    ));
	
	input_display_list = [ 3, 
		[ "Loop", false ], 0, 1, 2, 
	];
	
	////- Node
	
	temp_surface = [ noone ];
	
	static onGetPreviousNodes = function(arr) /*=>*/ { array_push(arr, loop); }
	
	static update = function() {
		if(!is(loop, Node_Iterate_Each_File_Inline)) return;
		
		var val = loop.paths;
		var itr = loop.iterated - 1;
		if(!is_array(val)) return;
		
		var _path = array_safe_get_fast(val, itr)
		var _surf = noone;
		
		if(file_exists_empty(_path) && file_is_graphic(_path)) {
			var _spr = sprite_add_map(_path);
			var _sw  = sprite_get_width(_spr);
			var _sh  = sprite_get_height(_spr);
			
			temp_surface[0] = surface_verify(temp_surface[0], _sw, _sh);
			surface_set_shader(temp_surface[0]);
				draw_sprite(_spr, 0, 0, 0);
			surface_reset_shader();
			
			sprite_delete(_spr);
			
			_surf = temp_surface[0];
		}
		
		outputs[0].setValue(_surf);
		outputs[1].setValue(_path);
	}
	
	////- Serialize
	
	static postLoad = function() {
		
		if(LOADING_VERSION < 1_22_04_0) { // move loop controls from inline parent to node.
			if(loop == noone) return;
			inputs[ 0].setData(loop.inputs[ 0]); loop.inputs[ 0].setAnim(false);
			inputs[ 1].setData(loop.inputs[ 1]); loop.inputs[ 1].setAnim(false);
			inputs[ 2].setData(loop.inputs[ 2]); loop.inputs[ 2].setAnim(false);
			inputs[ 3].setData(loop.inputs[ 3]); loop.inputs[ 3].setAnim(false);
		}
	}
	
}