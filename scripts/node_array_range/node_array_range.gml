function Node_Array_Range(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Array Range";
	always_pad = true;
	setDimension(96, 48);
	
	newInput( 4, nodeValue_EScroll(  "Type", 0, [ "Range", "Repeat" ] ));
	
	////- =Range
	newInput( 0, nodeValue_Float( "Start",         0 ));
	newInput( 1, nodeValue_Float( "End",          10 ));
	newInput( 2, nodeValue_Float( "Step",          1 ));
	newInput( 3, nodeValue_Bool(  "Inclusive", false ));
	// 5
	
	newOutput(0, nodeValue_Output("Array", VALUE_TYPE.float, []));
	
	input_display_list = [  4, 
		[ "Range", false ],   0,  1,  2,  3,
	];
	
	////- Node
	
	curr_typ = undefined;
	
	static processData = function(_outData, _data, _array_index) {
		#region data
			var typ = _data[ 4];
			
			var st  = _data[ 0];
			var ed  = _data[ 1];
			var stp = _data[ 2];
			var inE = _data[ 3];
			
			inputs[1].setVisible(typ == 0);
		#endregion
		
		if(typ != curr_typ) {
			curr_typ = typ;
			
			switch(typ) {
				case 0 : inputs[0].setName("Start");
					     inputs[2].setName("Step");  break;
						
				case 1 : inputs[0].setName("Value");
					     inputs[2].setName("Size");  break;
			}
		}
		
		switch(typ) {
			case 0 :
				if(stp == 0) return [];
				if(st == ed) return array_create(abs(stp), st);
				
				stp = abs(stp) * sign(ed - st);
				
				var famo = abs((ed - st) / stp);
				var amo  = floor(famo) + (ceil(frac(famo)) || inE);
				_outData = array_verify(_outData, amo);
				
				for( var i = 0; i < amo; i++ )
					_outData[i] = st + i * stp;
				break;
				
			case 1 : _outData = array_create(abs(stp), st); break;
		}
		
		__process_signature = array_create(array_length(_outData), VALUE_TYPE.float);
		
		return _outData;
	}
	
	////- Draw
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		var str = getInputSingle(0);
		var edd = getInputSingle(1);
		var stp = getInputSingle(2);
		var arr = outputs[0].getValue();
		
		var str	= "";
		switch(array_length(arr)) {
			case 0 : str = $"[]" break;
			case 1 : 
			case 2 : 
			case 3 : str = $"{arr}" break;
			
			default : str = $"[{arr[0]}, {arr[1]}, ..., {array_safe_get(arr, -1,, ARRAY_OVERFLOW.loop)}]"; break;
		}
		
		var bbox = draw_bbox;
		draw_text_bbox(bbox, str);
	}
}