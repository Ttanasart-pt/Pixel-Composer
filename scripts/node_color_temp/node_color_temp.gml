function Node_Color_Temp(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Color from Temp";
	setDimension(96, 48);
	
	////- =Temperature
	newInput( 0, nodeValue_Float(  "Temperature (K)", 2700 ));
	newInput( 1, nodeValue_Slider( "Alpha",           1    ));
	// 2
	
	newOutput(0, nodeValue_Output("Color", VALUE_TYPE.color, c_white));
	
	input_display_list = [
		[ "Temperature", false ],  0,  1, 
	];
	
	////- Node
	
	static processData = function(_output, _data, _array_index = 0, _frame = CURRENT_FRAME) {  
		#region data
			var _temp = _data[ 0];
			var _alph = _data[ 1];
		#endregion
		
		return make_color_blackbody(_temp, _alph);
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		if(bbox.h < 1) return;
		
		var col = outputs[0].getValue();
		
		if(is_array(col)) {
			drawPalette(col, bbox.x0, bbox.y0, bbox.w, bbox.h);
			return;
		}
		
		drawColor(col, bbox.x0, bbox.y0, bbox.w, bbox.h);
	}
}