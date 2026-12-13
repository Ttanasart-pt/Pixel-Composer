function Node_Byte_File_Read(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Byte File In";
	color = COLORS.node_blend_input;
	always_pad = true;
	requirePermission(PERM_TYPE.file_read);
	
	w = 128;
	
	newInput( 0, nodeValue_FPath( "Path" )).setDisplay(VALUE_DISPLAY.path_load, { filter: "All Files|*" }).rejectArray();
	// 1
	
	newOutput( 0, nodeValue_Output( "Content", VALUE_TYPE.buffer, noone ));
	newOutput( 1, nodeValue_Output( "Path",    VALUE_TYPE.path,   ""    )).setVisible(true, true);
	
	input_display_list = [ trust_label, 0 ];
	
	////- Node
	
	content = noone;
	
	on_drop_file = function(path) {
		path = path_get(path);
		inputs[0].setValue(path);
		
		if(updatePaths(path)) {
			doUpdate();
			return true;
		}
		
		return false;
	}
	
	path_current = "";
	edit_time    = 0;
	
	attributes.file_checker = true;
	array_push(attributeEditors, Node_Attribute("File Watcher", function() /*=>*/ {return attributes.file_checker}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("file_checker")})}));
	
	insp1button = button(function() /*=>*/ { updatePaths(path_get(getInputData(0))); triggerRender(); }).setTooltip(__txt("Refresh"))
		.setIcon(THEME.refresh_icon, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	static onPermissionAccepted = function() { 
		updatePaths();
		triggerRender(); 
	}
	
	function updatePaths(path = path_current) {
		if(path == -1) return false;
		if(!permissionCheck(path)) return noone;
		
		path_current = path;
		edit_time    = max(edit_time, file_get_modify_s(path_current));
		
		outputs[1].setValue(path_current);
		content = buffer_load(path_current);
		logNode($"Loaded file: {path}", false);
		
		return true;
	}
	
	static step = function() {
		if(attributes.file_checker && file_exists_empty(path_current)) {
			var _modi = file_get_modify_s(path_current);
			
			if(_modi > edit_time) {
				edit_time = _modi;
				
				run_in(2, function() { updatePaths(); triggerRender(); });
			}
		}
	}
	
	static update = function(frame = CURRENT_FRAME) {
		var path = path_get(getInputData(0));
		if(path_current != path)
			updatePaths(path);
			
		outputs[0].setValue(content);
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		var str  = filename_name(getInputData(0));
		
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		draw_text_bbox(bbox, str);
	}
	
	static dropPath = function(path) { 
		if(is_array(path)) path = array_safe_get(path, 0);
		if(!file_exists_empty(path)) return;
		
		inputs[0].setValue(path); 
		check_directory_redirector(path);
	}
}