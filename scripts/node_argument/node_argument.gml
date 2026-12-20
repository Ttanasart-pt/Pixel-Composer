function Node_Argument(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Argument";
	always_pad = true;
	setDimension(96, 48);
	
	draw_padding = 8;
	
	////- =Argument
	newInput( 0, nodeValue_Text(    "Long Tag" ));
	newInput( 3, nodeValue_Text(    "Short Tag" ));
	
	////- =Value
	newInput( 1, nodeValue_EScroll( "Type", 0, [ "String", "Number" ] ));
	newInput( 2, nodeValue_Text(    "Default value" ));
	// 4
	
	newOutput(0, nodeValue_Output("Value", VALUE_TYPE.text, ""));
	
	input_display_list = [
		[ "Argument", false ],  0,  3, 
		[ "Value",    false ],  1,  2, 
	];
	
	////- Node
	
	static update = function() {
		#region data
			var ltag  = getInputData( 0);
			var stag  = getInputData( 3);
			
			var typ   = getInputData( 1);
			var def   = getInputData( 2);
		#endregion
		
		var val = def;
		if(has(PROGRAM_ARGUMENTS, ltag)) val = PROGRAM_ARGUMENTS[$ ltag];
		if(has(PROGRAM_ARGUMENTS, stag)) val = PROGRAM_ARGUMENTS[$ stag];
		
		switch(typ) {
			case 0 : inputs[2].setType(VALUE_TYPE.text);  outputs[0].setType(VALUE_TYPE.text);  outputs[0].setValue(val);           break;
			case 1 : inputs[2].setType(VALUE_TYPE.float); outputs[0].setType(VALUE_TYPE.float); outputs[0].setValue(toNumber(val)); break;
		}
	}
	
	////- Draw
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		var tag  = getInputData(0);
		
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		draw_text_bbox(bbox, $"--{tag}");
	}
}