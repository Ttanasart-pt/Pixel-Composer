function __EXPORT_JSON(project = PROJECT) {
	if(DEMO) return false;
	__project = project;
	
	get_save_filename_compat("JSON (.json)|*.json", "", undefined, undefined, function(_path) /*=>*/ {
		if(_path == "") return false;
		
		var _map = __project.serialize();
		var _str = json_stringify(_map, true);
		file_text_write_all(_path, _str);
	}); 
	
	return true;
}