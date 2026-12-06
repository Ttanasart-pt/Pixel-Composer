function Node_Lua_Surface(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Lua Surface";
	preview_channel = 1;
	update_on_frame = true;
	lua_state = lua_create();
	
	newInput(3, nodeValue(      "Execution Thread", self, CONNECT_TYPE.input, VALUE_TYPE.node, lua_state )).setVisible(false, true);
	newInput(4, nodeValue_Bool( "Execute on Frame", true ));
	
	////- =Function
	newInput(0, nodeValue_Text( "Function Name", $"render{irandom_range(100000, 999999)}" ));
	newInput(1, nodeValue_Vec2( "Output Dimension", PROJ_SURF ));
	
	////- =Script
	newInput(2, nodeValue_Text( "Lua Code" )).setDisplay(VALUE_DISPLAY.codeLUA)
		.setTooltip(function() /*=>*/ {return dialogPanelCall(new Panel_Code_Reference(global.lua_functions))}, __txt("Lua Reference"));
	// 5
	
	newOutput(0, nodeValue_Output( "Execution Thread", VALUE_TYPE.node,    lua_state ));
	newOutput(1, nodeValue_Output( "Surface Out",      VALUE_TYPE.surface, noone     ));
	
	attribute_surface_depth();
	argumentRenderer(global.lua_arguments);
	
	lb_pre     = new Inspector_Label("", f_code);
	lb_pos     = new Inspector_Label("", f_code);
	lb_warning = new Inspector_Label("Warning", f_code)
		.setColor(COLORS._main_text)
		.setBoxColor(COLORS._main_value_negative)
		.setBorder(COLORS._main_value_negative)
		.setVisible(false);
	
	input_display_list = [ 3, 4, 
		[ "Function",  false ], 0, 1,
		[ "Arguments", false, noone, b_argAdd ], argument_renderer,
		[ "Script",    false ], lb_pre, 2, lb_pos, lb_warning, 
		[ "Inputs",     true ], 
	];
	
	argument_name = [];
	argument_val  = [];
	
	lua_dtype = [ "Number", "String", "Surface", "Struct" ];
	
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		
		newInput(index + 0, nodeValue_Text(    "Argument name")).setDisplay(VALUE_DISPLAY.text_box);
		newInput(index + 1, nodeValue_EScroll( "Argument type", 0, { data: lua_dtype, update_hover: false }));
		newInput(index + 2, nodeValue(         "Argument value", self, CONNECT_TYPE.input, VALUE_TYPE.float, 0 )).setVisible(true, true);
		
		array_push(input_display_list, inAmo, inAmo + 1, inAmo + 2);
		postCreateNewInput(index);
		return inputs[index + 0];
	} 
	
	setDynamicInput(3, false, VALUE_TYPE.any, DYNA_INPUT_COND.all);
	if(!LOADING && !APPENDING) createNewInput();
	
	////- Nodes
	
	lua_state_current = lua_state;
	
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
		inputs[2].getEditWidget();
		inputs[2].display_data.line_decorations[$ _lin] = { type: "warning", text: _wrn };
	}
	
	static getState = function() /*=>*/ {return lua_state_current};
	
	static update = function(frame = CURRENT_FRAME) {
		#region data 
			var _stat = getInputData( 3);
			var _exec = getInputData( 4);
			
			var _func = getInputData( 0);
			var _dimm = getInputData( 1);
			
			var _code = getInputData( 2);
			
			update_on_frame = _exec;
		#endregion
		
		#region inputs
			argument_name = [];
			argument_val  = [];
			
			for( var i = input_fix_len, n = array_length(inputs); i < n; i += data_length ) {
				var name = getInputData(i + 0);
				var type = getInputData(i + 1);
				var val  = getInputData(i + 2);
				
				if(name != "") {
					array_push( argument_name, name );
					array_push( argument_val,  val  );
				}
				
				switch(type) {
					case 0 : inputs[i + 2].setType(VALUE_TYPE.float);	break;
					case 1 : inputs[i + 2].setType(VALUE_TYPE.text);	break;
					case 2 : inputs[i + 2].setType(VALUE_TYPE.surface);	break;
					case 3 : inputs[i + 2].setType(VALUE_TYPE.struct);	break;
				}
					
				inputs[i + 2].name = name;
				inputs[i + 2].setDisplay(VALUE_DISPLAY._default);
			}
		#endregion
		
		#region Lua state
			if(!lua_state_exists(_stat)) 
				_stat = lua_state;
			lua_state_current = _stat;
				
			if(!lua_state_exists(_stat)) {
				noti_warning("Lua state error");
				return;
			}
			
			lua_projectData(_stat);
			lua_add_code(_stat,  "Surface        = {};");
			lua_add_code(_stat, $"Surface.width	 = {_dimm[0]};");
			lua_add_code(_stat, $"Surface.height = {_dimm[1]};");
			lua_add_code(_stat, $"Surface.format = {attrDepth()};");
			
			var lua_code = $"function {_func}(";
			for( var i = 0, n = array_length(argument_name); i < n; i++ ) 
				lua_code += (i? ", " : "") + argument_name[i];
			
			lb_pre.text = lua_code + ")";
			lb_pos.text = "end";
			lua_code   += $")\n{_code}\nend";
			
			lua_add_code(getState(), lua_code);
		#endregion
		
		#region Render
			var _outSurf = outputs[1].getValue();
			    _outSurf = surface_verify(_outSurf, _dimm[0], _dimm[1], attrDepth());
			
			inputs[2].display_data.line_decorations = {};
			value_validation[VALIDATION.error] = 0;
			lb_warning.setVisible(false);
			lua_error_handler = setWarning;
			
			surface_set_target(_outSurf);
				try      { lua_call_w(_stat, _func, argument_val); }
				catch(e) { noti_warning(exception_print(e), noone, self); }
				
				draw_set_alpha(1);
			surface_reset_target();
			
		#endregion
		
		outputs[0].setValue(_stat);
		outputs[1].setValue(_outSurf);
	}
	
	////- Serialize
	
	static postApplyDeserialize = function() {
		refreshDynamicInput();
		
		for( var i = input_fix_len; i < array_length(inputs) - data_length; i += data_length ) {
			var name = getInputData(i + 0);
			var type = getInputData(i + 1);
			
			inputs[i + 2].name = name;
			
			switch(type) {
				case 0 : inputs[i + 2].setType(VALUE_TYPE.float);	break;
				case 1 : inputs[i + 2].setType(VALUE_TYPE.text);	break;
				case 2 : inputs[i + 2].setType(VALUE_TYPE.surface);	break;
				case 3 : inputs[i + 2].setType(VALUE_TYPE.struct);	break;
			}
			
			inputs[i + 2].setDisplay(VALUE_DISPLAY._default);
		}
		
	}
	
	////- Action
	
	static onDestroy = function() /*=>*/ { lua_state_destroy(lua_state); }
	static onRestore = function() /*=>*/ { lua_state = lua_create(); inputs[3].setValue(lua_state); }
}