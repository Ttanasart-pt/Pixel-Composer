function Node_create_SVG_path(_x, _y, path) {
	if(!file_exists_empty(path)) return noone;
	
	var node = new Node_SVG(_x, _y, PANEL_GRAPH.getCurrentContext());
	node.skipDefault();
	node.inputs[0].setValue(path);
	node.doUpdate();
	return node;	
}

function Node_SVG(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "SVG";
	color = COLORS.node_blend_input;
	requirePermission(PERM_TYPE.file_read);
	
	newInput( 0, nodeValue_FPath( "Path" )).setDisplay(VALUE_DISPLAY.path_load, { filter: "Scalable Vector Graphics (.svg)|*.svg" });
	
	////- =Dimension
	newInput( 2, nodeValue_EButton( "Type",  0, [ "Scale", "Constant" ] ));
	newInput( 1, nodeValue_Float(   "Scale", 1 ));
	newInput( 3, nodeValue_Dimension());
	// 4
	
	newOutput( 0, nodeValue_Output( "Surface Out",    VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "Base Dimension", VALUE_TYPE.integer, [1,1] )).setDisplay(VALUE_DISPLAY.vector);
	
	input_display_list = [ trust_label, 0, 
		[ "Dimension", false ],  2,  1,  3, 
	];
	
	// attribute_surface_depth();
	
	////- Nodes
	
	edit_time  = 0;
	curr_path  = "";
	
	attributes.file_checker = true;
	array_push(attributeEditors, Node_Attribute( "File Watcher", function() /*=>*/ {return attributes.file_checker}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("file_checker")})}));
	
	on_drop_file = function(path) {
		inputs[0].setValue(path);
		return false;
	}
	
	////- =Node
	
	buffer = undefined;
	temp_surface = [noone];
	
	static step = function() {
		if(!attributes.file_checker)      return;
		if(!file_exists_empty(curr_path)) return;
		
		if(file_get_modify_s(curr_path) > edit_time)
			triggerRender();
	}
	
	static update = function(frame = CURRENT_FRAME) {
		var path = path_get(getInputData(0));
		if(!file_exists_empty(path)) return;
		if(!permissionCheck(path))   return noone;
		
		var _res = svg_setup(path);
		logNode($"reading: {path} [{_res}]");
		
		if(_res < 0) { log_warning("SVG", "Read SVG error"); return; }
		
		#region dimension
			var _stype = getInputData(2);
			
			var bw = svg_get_base_width();
			var bh = svg_get_base_height();
			
			var ww = bw;
			var hh = bh;
			
			switch(_stype) {
				case 0 : 
					inputs[1].setVisible(true);
					inputs[3].setVisible(false);
					
					var _scale = getInputData(1);
					ww = bw * _scale;
					hh = bh * _scale;
					break;
				
				case 1 : 
					inputs[1].setVisible(false);
					inputs[3].setVisible(true);
					
					var _tdim = getInputData(3);
					ww = _tdim[0];
					hh = _tdim[1];
					break;
			}
			
	    #endregion
		
		var bsize = ww * hh * 4;
		buffer = buffer_verify(buffer, bsize);
		var _res = svg_read_pixel(buffer_get_address(buffer), ww, hh);
		logNode($"read pixel: [{_res}]");
		
		svg_free();
		
		var outSurf = outputs[0].getValue();
		outSurf = surface_verify(outSurf, ww, hh);
		temp_surface[0] = surface_verify(temp_surface[0], ww, hh);
		
		buffer_set_surface(buffer, temp_surface[0], 0);
		
		surface_set_shader(outSurf, sh_svg_channel);
			draw_surface(temp_surface[0], 0, 0);
		surface_reset_shader();
				
		outputs[0].setValue(outSurf);
		outputs[1].setValue([bw,bh]);
	}
	
	static dropPath = function(path) {
		if(is_array(path)) path = array_safe_get(path, 0);
		if(!file_exists_empty(path)) return;
		
		inputs[0].setValue(path);
	}
}