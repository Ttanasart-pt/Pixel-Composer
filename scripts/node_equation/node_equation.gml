function Node_create_Equation(_x, _y, _group = noone, _param = {}) {
	var quer  = _param[$ "query"]; 
	var query = (is_struct(quer) && quer[$ "type"] == "alias"? quer[$ "value"] : "") ?? "";
	var node  = new Node_Equation(_x, _y, _group);
	
	if(query == "") return node;
	
	node.inputs[0].setValue(query);
	var ind  = 1;
	var amo  = string_length(query);
	var str  = "";
	var pres = global.EQUATION_PRES;
	var vars = [];
	
	for( var ind = 1; ind <= amo; ind++ ) {
		var ch = string_char_at(query, ind);
		if(ds_map_exists(pres, ch) || ch == "(" || ch == ")") {
			if(str != "" && str != toNumber(str)) 
				array_push_unique(vars, str);
			str = "";
			
		} else
			str += ch;
	}
	
	if(str != "" && str != toNumber(str)) 
		array_push_unique(vars, str);
	
	for( var i = 0, n = array_length(vars); i < n; i++ ) {
		var _inpNam = node.createNewInput();
		_inpNam.setValue(vars[i]);
	}
	
	return node;
}

function Node_Equation(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name		= "Equation";
	color		= COLORS.node_blend_number;
	draw_pad_w  = 10;
	always_pad  = true;
	setDimension(96, 48);
	
	ast = [];
	attributes.size = 0;
	
	////- =Function
	newInput( 0, nodeValue_Text( "Equation" )).setTooltip(function() /*=>*/ {return dialogPanelCall(new Panel_Code_Reference(global.pcx_function_list))}, __txt("PCX Reference"));
	newInput( 1, nodeValue_EScroll( "Return Type",  0, { data: [ "Number", "String", "Struct" ], update_hover: false } ));
	// 2
	
	newOutput( 0, nodeValue_Output("Result", VALUE_TYPE.float, 0));
	
	argumentRenderer();
	
	input_display_list = [ 
		[ "Function",  false ], 0, 1, 
		[ "Arguments", false, noone, b_argAdd ], argument_renderer,
		[ "Inputs",     true ], 
	];
	
	pxc_dtype = [ "Number", "String", "Surface", "Struct" ];
	
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		
		newInput(index + 0, nodeValue_Text(    "Argument Name" )).setDisplay(VALUE_DISPLAY.text_box);
		newInput(index + 1, nodeValue_EScroll( "Argument Type",  0, { data: pxc_dtype, update_hover: false }));
		newInput(index + 2, nodeValue_Any(     "Argument Value", 0 )).setVisible(true, true);
							
		array_push(input_display_list, inAmo, inAmo + 1, inAmo + 2);
		postCreateNewInput(index);
		return inputs[index];
	} 
	
	setDynamicInput(3, false, VALUE_TYPE.any, DYNA_INPUT_COND.all);
	
	////- Nodes
	
	static processData = function(_output, _data, _array_index = 0, _frame = CURRENT_FRAME) {
		#region data
			var eq    = _data[ 0];
			var _rtyp = _data[ 1];
			
			switch(_rtyp) {
				case 0 : outputs[0].setType(VALUE_TYPE.float);  break;
				case 1 : outputs[0].setType(VALUE_TYPE.text);   break;
				case 2 : outputs[0].setType(VALUE_TYPE.struct); break;
			}
			
			var params = { project };
			for( var i = input_fix_len, n = array_length(_data); i < n; i += data_length ) {
				var _pName = _data[i+0];
				var _pType = _data[i+1];
				var _pVal  = _data[i+2];
				
				inputs[i+2].setName(_pName);
				
				var _rest = false;
				switch(_pType) {
					case 0 : _rest = inputs[i+2].setType(VALUE_TYPE.float);   break;
					case 1 : _rest = inputs[i+2].setType(VALUE_TYPE.text);    break;
					case 2 : _rest = inputs[i+2].setType(VALUE_TYPE.surface); break;
					case 3 : _rest = inputs[i+2].setType(VALUE_TYPE.struct);  break;
				}
				
				if(_rest) inputs[i+2].resetDisplay();
				
				if(_pName != "")
					params[$ _pName] = _pVal;
			}
		#endregion
		
		var _tree = array_safe_get_fast(ast, _array_index, noone);
		if(_tree == noone || _tree.fx != eq) {
			ast[_array_index] = { fx: eq, tree: evaluateFunctionTree(eq) };
			_tree = ast[_array_index];
		}
		
		if(_tree == noone) return noone;
		return _tree.tree.eval(params);
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		var str = getInputData(0);
		
		var bbox = draw_bbox;
		var ss	 = string_scale(str, bbox.w, bbox.h);
		draw_text_transformed(bbox.xc, bbox.yc, str, ss, ss, 0);
	}
	
	////- Serialize
	
	static postDeserialize = function() {
		if(LOADING_VERSION >= 1_22_05_0) return;
		
		var _inps = load_map.inputs;
		
		var _iamo = (array_length(_inps) - input_fix_len) / data_length;
		
		for( var i = 0; i < _iamo; i++ ) {
			var _ind = input_fix_len + i * data_length;
			_inps[_ind + 2] = _inps[_ind + 1];
			_inps[_ind + 1] = -4;
		}
	}
}