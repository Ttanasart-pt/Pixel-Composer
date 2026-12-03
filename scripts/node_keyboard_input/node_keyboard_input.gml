function Node_Keyboard_Input(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Keyboard Input";
	setDimension(96, 48);
	setDrawIcon();
	
	newInput( 0, nodeValue_EButton( "Update", 0, [ "Always", "On Event", "On Frame" ] ));
	// 1
	
	newOutput( 0, nodeValue_Output( "Keyboard String",  VALUE_TYPE.text, "" ));
	newOutput( 1, nodeValue_Output( "Last Character",   VALUE_TYPE.text, "" ));
	newOutput( 2, nodeValue_Output( "Pressing Key",     VALUE_TYPE.text, "" ));
	
	suppress_key = false;
	b_suppress_key = button(function() /*=>*/ { suppress_key = !suppress_key }).setText("Suppress Hotkey");
	
	input_display_list  = [ b_suppress_key, 0 ];
	
	////- Nodes
	
	live_update  = false;
	
	static step = function() {
		LIVE_UPDATE |= live_update == 0;
		
		if(suppress_key) HOTKEY_BLOCK = true;
		b_suppress_key.setBaseColor(suppress_key? COLORS._main_value_negative : c_white);
		
		if(live_update == 1) {
			var _event = keyboard_check_pressed(vk_anykey);
			if(_event) triggerRender();
		}
	}
	
	static update = function() {
		live_update     = inputs[ 0].getValue();
		update_on_frame = live_update == 2;
		
		var _pressing = "";
		for( var i = 0, n = array_length(KEY_STRING_KEY); i < n; i++ ) {
			var _k = KEY_STRING_KEY[i];
			var _s = KEY_STRING_MAP[$ _k];
			
			if(keyboard_check(_k))
				_pressing = _s;
		}
		
		outputs[0].setValue(KEYBOARD_STRING);
		outputs[1].setValue(keyboard_lastchar);
		outputs[2].setValue(_pressing);
	}
}
