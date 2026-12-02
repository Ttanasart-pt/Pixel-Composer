function Node_Color_Temp(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Color from Temp";
	setDimension(96, 48);
	
	newInput( 0, nodeValue_Float( "Temperature (K)", 2700 ));
	newInput( 1, nodeValue_Slider( "Alpha", 1 ));
	// 2
	
	newOutput(0, nodeValue_Output("Color", VALUE_TYPE.color, c_white));
	
	input_display_list = [
		[ "Temperature", false ],  0,  1, 
	];
	
	////- Node
	
	static processData = function(_output, _data, _array_index = 0, _frame = CURRENT_FRAME) {  
		var _temp = _data[ 0];
		var _alph = _data[ 1];
		
		var temp = _temp / 100;
		var red = temp > 66? 329.698727446  * power(temp - 60., -0.1332047592) : 255.;
		var grn = temp > 66? 288.1221695283 * power(temp - 60., -0.0755148492) : 99.4708025861 * ln(temp) - 161.1195681661;
		var blu = temp >= 66? 255 : (temp > 19? 138.5177312231 * ln(temp - 10.) - 305.0447927307 : 0.);
		
		red = clamp(round(red), 0, 255);
		grn = clamp(round(grn), 0, 255);
		blu = clamp(round(blu), 0, 255);

		var _clr = make_color_rgba(red, grn, blu, _alph * 255);
		return _clr;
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