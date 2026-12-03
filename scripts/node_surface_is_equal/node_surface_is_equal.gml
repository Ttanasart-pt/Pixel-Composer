function Node_Surface_Is_Equal(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Surface is Equal";
	always_pad = true;
	setDimension(96, 48);
	
	newInput( 0, nodeValue_Surface("Surface 1")).setRequired();
	newInput( 1, nodeValue_Surface("Surface 2")).setRequired();
	// 2
	
	newOutput(0, nodeValue_Output("Is Equal", VALUE_TYPE.boolean, false));
	
	input_display_list = [ 0, 1 ];
	
	////- Nodes
	
	static processData = function(_outSurf, _data, _array_index = 0) {
		var _surf1 = _data[0];
		var _surf2 = _data[1];
		return surface_is_equal(_surf1, _surf2); 
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var str  = outputs[0].getValue();
		var bbox = draw_bbox;
		
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		draw_text_bbox(bbox, str? "True" : "False");
	}
}