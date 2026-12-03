function Node_Globalvar_Set(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Globalvar Set";
	color = COLORS._main_accent;
	always_pad = true;
	setDimension(96, 48);
	
	newInput( 0, nodeValue_Text( "Globalvar" ));
	newInput( 1, nodeValue_Any(  "Value"     )).setVisible(true, true).setRequired();
	inputs[1].requirementPass = function() /*=>*/ {return inputs[1].value_from != noone};
	// 2
	
	newOutput(0, nodeValue_Output( "Value", VALUE_TYPE.any, noone));
	
	input_display_list = [ 0, 1 ];
	
	////- Nodes
	
	static update = function() {
		#region data
			var _key = inputs[ 0].getValue();
			var _val = inputs[ 1].getValue();
		#endregion
		
		var _globalInput = project.globalNode.getInputKey(_key);
		if(_globalInput == noone) return;
		
		outputs[0].display_data = _globalInput.display_data;
		outputs[0].setType(_globalInput.type);
		outputs[0].setDisplay(_globalInput.display_type);
		
		inputs[1].display_data = _globalInput.display_data;
		inputs[1].setType(_globalInput.type);
		inputs[1].setDisplay(_globalInput.display_type);
		
		if(inputs[1].value_from != noone) {
			_globalInput.setValue(_val);
			outputs[0].setValue(_val);
			
		} else {
			var val = _globalInput.getValue();
			outputs[0].setValue(val);
		}
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var str  = getInputData(0);
		var bbox = draw_bbox;
		
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		draw_text_bbox(bbox, str);
	}
}
