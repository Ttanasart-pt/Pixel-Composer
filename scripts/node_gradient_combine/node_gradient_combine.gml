function Node_Gradient_Combine(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Gradient Combine";
	setDimension(96, 48);
	
	////- =Combine
	newInput( 0, nodeValue_Float("Spacing", 0 ));
	
	////- =Gradients
	// 1
	
	newOutput( 0, nodeValue_Output("Surface Out", VALUE_TYPE.gradient, gra_black));
	
	input_display_list = [ 
		[ "Combine",   false ], 0, 
		[ "Gradients", false ], 
	];
	
	function createNewInput(index = array_length(inputs)) {
		var inAmo = array_length(inputs);
		
		newInput(index+0, nodeValue_Gradient( "Gradient"  )).setVisible(true, true);
		newInput(index+1, nodeValue_Float(    "Offset", 0 ));
		newInput(index+2, nodeValue_Float(    "Size",   1 ));
		
		array_push(input_display_list, index+0, index+1, index+2, -2);
		postCreateNewInput(index);
		refreshDynamicDisplay();
		return inputs[index];
	} 
	
	setDynamicInput( 3, true, VALUE_TYPE.gradient);
	
	////- Nodes
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _spac = _data[ 0];
		#endregion
		
		if(!is(_outSurf, gradientObject))
			_outSurf = new gradientObject();
			
		var _keys = [];
		var _amo  = getInputAmount();
		var _offs = 0;
		
		for( var i = 0; i < _amo; i++ ) {
			var _ind = input_fix_len + i * data_length;
			var _gra = _data[_ind + 0];
			var _off = _data[_ind + 1];
			var _siz = _data[_ind + 2];
			_offs += _off;
			
			for( var j = 0, m = array_length(_gra.keys); j < m; j++ ) {
				var _k = _gra.keys[j];
				var nk = _k.clone();
				
				nk.time = _offs + nk.time * _siz;
				array_push(_keys, nk);
			}
			
			_offs += _siz + _spac;
		}
		
		_offs -= _spac;
		
		for( var i = 0, n = array_length(_keys); i < n; i++ )
			_keys[i].time /= _offs;
		
		array_sort(_keys, function(a,b) /*=>*/ {return sign(a.time - b.time)});
		_outSurf.keys = _keys;
		
		return _outSurf; 
	}
	
	////- Draw
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		if(bbox.h < 1) return;
		
		var grad = outputs[0].getValue();
		if(!is_array(grad)) grad = [ grad ];
		
		var _y = bbox.y0;
		var gh = bbox.h / array_length(grad);
			
		for( var i = 0, n = array_length(grad); i < n; i++ ) {
			grad[i].draw(bbox.x0, _y, bbox.w, gh);
			_y += gh;
		}
	}
}
