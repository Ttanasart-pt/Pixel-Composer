function Node_Shell(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name       = "Execute Shell";
	always_pad = true;
	requirePermission(PERM_TYPE.shell);
	setDimension(96, 48);
	
	newInput( 0, nodeValue_FPath( "Path"   ));
	newInput( 1, nodeValue_Text(  "Script" ));
	// 2
	
	input_display_list = [
		trust_label,
		[ "Shell", false ], 0, 1, 
	];
	
	////- =Node
	
	insp1button = button(function() /*=>*/ {return update()}).setTooltip(__txt("Run"))
		.setIcon(THEME.sequence_control, 1, COLORS._main_value_positive).iconPad(ui(6))
		.setBaseSprite(THEME.button_hide_fill);
	
	static onValueUpdate = function() { trusted = false; }
	static update = function() { 
		var _pro = getInputData(0);
		var _scr = getInputData(1);
		if(_pro == "" && _scr == "") return;
		
		if(!permissionCheck($"{_pro} {_scr}")) 
			return;
		
		shell_execute_async(_pro, _scr);
		
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		var txt  = getInputData(0);
		
		draw_set_text(f_p0, fa_center, fa_center, COLORS._main_text);
		draw_text_bbox(bbox, txt);
	}
}