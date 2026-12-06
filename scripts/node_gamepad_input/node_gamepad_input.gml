function Node_Gamepad_Input(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Gamepad Input";
	setDimension(96, 48);
	setDrawIcon();
	
	newInput( 0, nodeValue_EButton( "Update", 0, [ "Always", "On Frame" ] ));
	
	////- =Device
	newInput( 1, nodeValue_Int(     "Device Index",  0 ));
	newInput( 2, nodeValue_EScroll( "Button Layout", 0, [ "Xbox", "Playstation" ] ));
	// 3
	
	newOutput( 0, nodeValue_Output( "L Analog",      VALUE_TYPE.float,   [0,0] )).setDisplay(VALUE_DISPLAY.vector);
	newOutput( 1, nodeValue_Output( "R Analog",      VALUE_TYPE.float,   [0,0] )).setDisplay(VALUE_DISPLAY.vector);
	
	newOutput( 2, nodeValue_Output( "L Analog Press",VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput( 3, nodeValue_Output( "R Analog Press",VALUE_TYPE.boolean, false )).setVisible(false);
	
	newOutput( 4, nodeValue_Output( "Face Button 1", VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput( 5, nodeValue_Output( "Face Button 2", VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput( 6, nodeValue_Output( "Face Button 3", VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput( 7, nodeValue_Output( "Face Button 4", VALUE_TYPE.boolean, false )).setVisible(false);
	
	newOutput( 8, nodeValue_Output( "Dpad Up",       VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput( 9, nodeValue_Output( "Dpad Down",     VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput(10, nodeValue_Output( "Dpad Left",     VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput(11, nodeValue_Output( "Dpad Right",    VALUE_TYPE.boolean, false )).setVisible(false);
	
	newOutput(12, nodeValue_Output( "L Shoulder",    VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput(13, nodeValue_Output( "L Trigger",     VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput(14, nodeValue_Output( "R Shoulder",    VALUE_TYPE.boolean, false )).setVisible(false);
	newOutput(15, nodeValue_Output( "R Trigger",     VALUE_TYPE.boolean, false )).setVisible(false);
	
	input_display_list  = [  0, 
		[ "Device", false ],  1,  2,  
	];
	
	////- Nodes
	
	live_update  = 0;
	
	static step = function() {
		LIVE_UPDATE |= live_update == 0;
	}
	
	static update = function() {
		live_update     = inputs[ 0].getValue();
		update_on_frame = live_update == 1;
		
		var _dev = inputs[ 1].getValue();
		var _lay = inputs[ 2].getValue();
		
		if(_lay == 0) {
			outputs[ 4].setName("A Button");
			outputs[ 5].setName("B Button");
			outputs[ 6].setName("X Button");
			outputs[ 7].setName("Y Button");
			
		} else if(_lay == 0) {
			outputs[ 4].setName("Cross Button");
			outputs[ 5].setName("Circle Button");
			outputs[ 6].setName("Square Button");
			outputs[ 7].setName("Triangle Button");
			
		}
		
		var lh = gamepad_axis_value(_dev, gp_axislh);
		var lv = gamepad_axis_value(_dev, gp_axislv);

		var rh = gamepad_axis_value(_dev, gp_axisrh);
		var rv = gamepad_axis_value(_dev, gp_axisrv);
		
		outputs[ 0].setValue([lh, lv]);
		outputs[ 1].setValue([rh, rv]);
		
		outputs[ 2].setValue( gamepad_button_check(_dev, gp_stickl) );
		outputs[ 3].setValue( gamepad_button_check(_dev, gp_stickr) );
		
		outputs[ 4].setValue( gamepad_button_check(_dev, gp_face1) );
		outputs[ 5].setValue( gamepad_button_check(_dev, gp_face2) );
		outputs[ 6].setValue( gamepad_button_check(_dev, gp_face3) );
		outputs[ 7].setValue( gamepad_button_check(_dev, gp_face4) );
		
		outputs[ 8].setValue( gamepad_button_check(_dev, gp_padu) );
		outputs[ 9].setValue( gamepad_button_check(_dev, gp_padd) );
		outputs[10].setValue( gamepad_button_check(_dev, gp_padl) );
		outputs[11].setValue( gamepad_button_check(_dev, gp_padr) );
		
		outputs[12].setValue( gamepad_button_check(_dev, gp_shoulderl)  );
		outputs[13].setValue( gamepad_button_check(_dev, gp_shoulderlb) );
		outputs[14].setValue( gamepad_button_check(_dev, gp_shoulderr)  );
		outputs[15].setValue( gamepad_button_check(_dev, gp_shoulderrb) );
		
	}
}
