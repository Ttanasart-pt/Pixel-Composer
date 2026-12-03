function Node_Keyboard_Press(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Keyboard Press";
	setDimension(96, 48);
	setDrawIcon();
	
	////- =Update
	newInput( 0, nodeValue_EButton( "Update", 0, [ "Always", "On Event", "On Frame" ] ));
	
	////- =Key
	__type_list = [ "Character", "Index", -1, 
		"Numpad 0", "Numpad 1", "Numpad 2", "Numpad 3", "Numpad 4", "Numpad 5", "Numpad 6", "Numpad 7", "Numpad 8", "Numpad 9", -1,
		"Ctrl", "Alt", "Shift", -1, 
		"Spacebar", "Tab", "Enter", "Backsapce", "Insert", "Delete", "Home", "End", "Page Up", "Page Down", -1, 
		"Arrow Left", "Arrow Right", "Arrow Up", "Arrow Down", -1, 
		"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12", 
	];
	
	newInput( 1, nodeValue_EScroll( "Type",      0, { data : __type_list, horizontal : 1 } ));
	newInput( 2, nodeValue_Text(    "Character", "" ));
	newInput( 3, nodeValue_Int(     "Index",     0  ));
	newInput( 4, nodeValue_Toggle(  "Modifiers", 0, [ "Ctrl", "Shift", "Alt" ]  ));
	// 5
	
	newOutput( 0, nodeValue_Output( "Pressing",  VALUE_TYPE.boolean, false ));
	
	suppress_key = false;
	b_suppress_key = button(function() /*=>*/ { suppress_key = !suppress_key }).setText("Suppress Hotkey");
	
	input_display_list  = [ b_suppress_key, 
		[ "Update", false ],  0,
		[ "Key",    false ],  1,  2,  3,  4, 
	];
	
	////- Nodes
	
	live_update  = false;
	key_detect   = 0;
	
	static step = function() {
		LIVE_UPDATE |= live_update == 0;
		
		if(suppress_key) HOTKEY_BLOCK = true;
		b_suppress_key.setBaseColor(suppress_key? COLORS._main_value_negative : c_white);
		
		if(live_update == 1) {
			var _event = keyboard_check_pressed(key_detect) || keyboard_check_released(key_detect);
			if(_event) triggerRender();
		}
	}
	
	static update = function() {
		#region data
			live_update = inputs[ 0].getValue();
			
			var _type = inputs[ 1].getValue();
			var _char = inputs[ 2].getValue();
			var _indx = inputs[ 3].getValue();
			var _modi = inputs[ 4].getValue();
			
			inputs[2].setVisible(_type == 0);
			inputs[3].setVisible(_type == 1);
		#endregion
		
		update_on_frame = live_update == 2;
		if(!renamedManual) setDisplayName(__type_list[_type], false, false);
		
		switch(__type_list[_type]) {
			case "Character" : 
				key_detect = ord(_char);
				if(key_detect >= ord("a") || key_detect <= ord("z"))
					key_detect = ord(string_upper(_char));
					
				if(!renamedManual) {
					if(_char != "") setDisplayName(_char, false, false);
					else setDisplayName("Keyboard Press", false, false);
				}
				break;
				
			case "Index" :
				key_detect = _indx;
				if(!renamedManual) 
					setDisplayName("Keyboard Press", false, false);
				break;
			
			case "Numpad 0" :    key_detect = vk_numpad0;   break;
			case "Numpad 1" :    key_detect = vk_numpad1;   break;
			case "Numpad 2" :    key_detect = vk_numpad2;   break;
			case "Numpad 3" :    key_detect = vk_numpad3;   break;
			case "Numpad 4" :    key_detect = vk_numpad4;   break;
			case "Numpad 5" :    key_detect = vk_numpad5;   break;
			case "Numpad 6" :    key_detect = vk_numpad6;   break;
			case "Numpad 7" :    key_detect = vk_numpad7;   break;
			case "Numpad 8" :    key_detect = vk_numpad8;   break;
			case "Numpad 9" :    key_detect = vk_numpad9;   break;
			
			case "Ctrl" :        key_detect = vk_control;   break;
			case "Alt" :         key_detect = vk_alt;       break;
			case "Shift"  :      key_detect = vk_shift;     break;
			
			case "Spacebar" :    key_detect = vk_space;     break;
			case "Tab" :         key_detect = vk_tab;       break;
			case "Enter" :       key_detect = vk_end;       break;
			case "Backsapce" :   key_detect = vk_backspace; break;
			case "Insert" :      key_detect = vk_insert;    break;
			case "Delete" :      key_detect = vk_delete;    break;
			case "Home" :        key_detect = vk_home;      break;
			case "End" :         key_detect = vk_end;       break;
			case "Page Up" :     key_detect = vk_pageup;    break;
			case "Page Down"  :  key_detect = vk_down;      break;
			
			case "Arrow Left" :  key_detect = vk_left;      break;
			case "Arrow Right" : key_detect = vk_right;     break;
			case "Arrow Up" :    key_detect = vk_up;        break;
			case "Arrow Down"  : key_detect = vk_down;      break;
			
			case "F1" :          key_detect = vk_f1;        break;
			case "F2" :          key_detect = vk_f2;        break;
			case "F3" :          key_detect = vk_f3;        break;
			case "F4" :          key_detect = vk_f4;        break;
			case "F5" :          key_detect = vk_f5;        break;
			case "F6" :          key_detect = vk_f6;        break;
			case "F7" :          key_detect = vk_f7;        break;
			case "F8" :          key_detect = vk_f8;        break;
			case "F9" :          key_detect = vk_f9;        break;
			case "F10" :         key_detect = vk_f10;       break;
			case "F11" :         key_detect = vk_f11;       break;
			case "F12" :         key_detect = vk_f12;       break;
			
		}
		
		var _key = __keyboard_check(key_detect);
		var _mod = _modi == HOTKEY_MOD;
		
		outputs[0].setValue(_key && _mod);
	}
}
