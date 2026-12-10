function Node_Application_In(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "GUI In";
	requirePermission(PERM_TYPE.monitor);
	update_on_frame = true;
	
	newInput( 0, nodeValue_Surface("GUI"));
	// 1
	
	input_display_list = [
		trust_label, 0, 
	];
	
	////- Node
	
	APP_SURF_OVERRIDE = true;
	
	static onPermissionDenied = function() { renderActive = false; }
	static step = function() { LIVE_UPDATE = true; }
	
	static update = function() {
		if(!permissionCheck()) 
			return;
		
		var s = inputs[0].getValue();
		
		if(!is_surface(s)) return;
		
		surface_set_target(POST_APP_SURF);
		BLEND_OVERRIDE
		draw_surface_stretched(s, 0, 0, WIN_W, WIN_H);
		BLEND_NORMAL
		surface_reset_target();
	}
}