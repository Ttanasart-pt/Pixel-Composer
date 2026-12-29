function Node_Lua_Global(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Lua Global";
	preview_channel = 1;
	lua_state = lua_create();
	
	////- =Main
	newInput(2, nodeValue(         "Execution Thread", self, CONNECT_TYPE.input, VALUE_TYPE.node, lua_state)).setVisible(false, true);
	newInput(1, nodeValue_EScroll( "Run Order",  0, [ "On start", "Every frame" ]));
	newInput(0, nodeValue_Text(    "Lua Code" )).setDisplay(VALUE_DISPLAY.codeLUA)
		.setTooltip(function() /*=>*/ {return dialogPanelCall(new Panel_Code_Reference(global.lua_functions))}, __txt("Lua Reference"))
	// 3
	
	newOutput(0, nodeValue_Output("Execution Thread", VALUE_TYPE.node, lua_state ));
	
	lb_warning = new Inspector_Label("Warning", f_code)
		.setColor(COLORS._main_text)
		.setBoxColor(COLORS._main_value_negative)
		.setBorder(COLORS._main_value_negative)
		.setVisible(false);
	
	input_display_list = [ 
		[ "Main",   false ],  2,  1, 
		[ "Script", false ],  0, lb_warning, 
	];
	
	////- Nodes
	
	lua_state_current = lua_state;
	is_beginning = false;
	
	function setWarning(state, msg) {
		value_validation[VALIDATION.error] = 1;
		lb_warning.setVisible(true);
		lb_warning.setText(msg);
		
		var _head = string_split(msg, "\n");
		if(array_empty(_head)) return;
		var _cont = string_split(_head[0], ":");
		
		var _scr = array_safe_get_fast(_cont, 0, "");
		var _lin = array_safe_get_fast(_cont, 1, "");
		var _wrn = array_safe_get_fast(_cont, 2, "");
		if(_lin == "") return;
		
		_lin = toNumber(_lin) - 1;
		inputs[0].getEditWidget();
		inputs[0].display_data.line_decorations[$ _lin] = { type: "warning", text: _wrn };
		
	}
	
	static getState = function() /*=>*/ {return lua_state_current};
	
	static update = function(frame = CURRENT_FRAME) {
		var _code = getInputData(0);
		var _stat = getInputData(2);
		var _type = getInputData(1);
		
		update_on_frame   = _type;
		
		var _stat = getState();
		if(!lua_state_exists(_stat)) 
			_stat = lua_state;
		lua_state_current = _stat;
			
		if(!lua_state_exists(_stat)) {
			log_warning("Lua", "Lua state error");
			return;
		}
		
		lua_projectData(_stat);
		outputs[0].setValue(_stat);
		
		inputs[0].display_data.line_decorations = {};
		value_validation[VALIDATION.error] = 0;
		lb_warning.setVisible(false);
		lua_error_handler = setWarning;
		
		try		 { lua_add_code(_stat, _code);         }
		catch(e) { log_warning("Lua", exception_print(e), noone, self); }
		draw_set_alpha(1);
	}
	
	static onDestroy = function() /*=>*/ { lua_state_destroy(lua_state); }
	static onRestore = function() /*=>*/ { lua_state = lua_create(); inputs[2].setValue(lua_state); }
}