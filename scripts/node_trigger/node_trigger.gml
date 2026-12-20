function Node_Trigger(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Trigger";
	always_pad        = true;
	reactive_on_hover = true;
	setDimension(96, 56);
	
	newInput( 0, nodeValue_Trigger( "Trigger" )).setDisplay(VALUE_DISPLAY.button, { name: "Trigger", onClick: function() /*=>*/ {return insp1button.onClick()} });
	newInput( 1, nodeValue_Bool(    "UI Mode" )).setTooltip("Trigger event asynchronously in UI loop.");
	// 2
	
	newOutput( 0, nodeValue_Output( "Trigger", VALUE_TYPE.trigger, false ));
	
	input_display_list = [
		[ "Trigger", false ], 0, 1, 
	];
	
	////- Node
	
	ui_mode = undefined;
	
	insp1button = button(function() /*=>*/ { 
		if(ui_mode == undefined) return;
		
		if(ui_mode) {
			var _tos = outputs[0].getJunctionTo();
			for( var i = 0, n = array_length(_tos); i < n; i++ ) {
				var _to = _tos[i];
				if(_to.index == -1) _to.node.insp1button.onClick();
				if(_to.index == -2) _to.node.insp2button.onClick();
			}
			
		} else {
			inputs[0].setAnim(true); 
			inputs[0].setValue(true);
		}
		
	}).setTooltip(__txt("Trigger")).setIcon(THEME.sequence_control, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	static update = function() { 
		var _val = inputs[0].getValue();
		ui_mode  = inputs[1].getValue();
		
		inputs[0].setType(ui_mode? VALUE_TYPE.action : VALUE_TYPE.trigger);
		outputs[0].setType(ui_mode? VALUE_TYPE.action : VALUE_TYPE.trigger);
		
		if(!ui_mode) outputs[0].setValue(_val);
	}
	
	////- Draw
	
	static onPreDraw = function(_x, _y, _s, _iny, _outy) {
		var xx = x * _s + _x;
		var yy = y * _s + _y;
		var hh = h + showMeta() * 16;
		
		if(ui_mode == undefined) {
			ui_mode = inputs[1].getValue();
			outputs[0].setType(ui_mode? VALUE_TYPE.action : VALUE_TYPE.trigger);
		}
		
		if(ui_mode) {
			outputs[0].x = xx + w / 2 * _s; 
			outputs[0].y = yy + hh * _s;
		}
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		var bx = bbox.x0 + 4 * _s; 
		var by = bbox.y0 + 4 * _s; 
		var bw = bbox.w  - 8 * _s;
		var bh = bbox.h  - 8 * _s;
		
		var _hov = _hover && !PANEL_GRAPH.node_dragging;
		var b = buttonInstant(THEME.button_def, bx, by, bw, bh, [_mx,_my], _hov, _focus)
		
		if(b) draggable = false;
		if(b == 2) insp1button.onClick();
		
		var ts = .2 * _s;
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		draw_text_transformed(bbox.xc, bbox.yc, __txt("Trigger"), ts, ts, 0);
	}
}
