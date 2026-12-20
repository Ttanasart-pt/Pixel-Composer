function Node_Terminal_Trigger(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Terminal Trigger";
	draw_padding = 8;
	setDrawIcon();
	setDimension(128, 48);
	
	newOutput(0, nodeValue_Output("Terminal", VALUE_TYPE.action, false ));
	
	////- Draw
	
	static onPreDraw = function(_x, _y, _s, _iny, _outy) {
		var xx = x * _s + _x;
		var yy = y * _s + _y;
		var hh = h + showMeta() * 16;
		
		outputs[0].x = xx + w / 2 * _s; 
		outputs[0].y = yy + hh * _s;
	}
}