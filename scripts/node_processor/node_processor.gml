enum ARRAY_PROCESS {
	loop,
	hold,
	expand,
	expand_inv,
}

#macro PROCESSOR_OVERLAY_CHECK if(array_length(current_data) != array_length(inputs)) return 0;

function Node_Processor(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	current_data	   = [];
	inputs_is_array    = [];
	inputs_data_raw    = [];
	inputs_data_array  = undefined;
	outputs_data_array = undefined;
	
	process_amount	 = 0;
	process_length   = [];
	process_running  = [];
	
	manage_atlas = true;
	atlas_index  = 0;
	use_depth    = false;
	
	icon = THEME.node_processor_icon;
	
	attributes.process       = true;
	attributes.array_process = ARRAY_PROCESS.loop;
	
	array_push(attributeEditors, "Array processor");
	array_push(attributeEditors, Node_Attribute("Array Process", function() /*=>*/ {return attributes.process}, 
		function() /*=>*/ {return new checkBox(function() /*=>*/ {return setProcess(!attributes.process)})}));
		
	array_push(attributeEditors, Node_Attribute("Array Process Type", function() /*=>*/ {return attributes.array_process}, 
		function() /*=>*/ {return new scrollBox([ "Loop", "Hold", "Expand", "Expand inverse" ], function(v) /*=>*/ {return setAttribute("array_process", v, true)}, false)}));
	
	////- Getters
	
	static getInputData  = function(index, def = 0, _arr = preview_index) { return inputs_data_array  != undefined? array_safe_get_fast(inputs_data_array[_arr],  index, def) : inputs[index].getValue();  }
	static getOutputData = function(index, def = 0, _arr = preview_index) { return outputs_data_array != undefined? array_safe_get_fast(outputs_data_array[_arr], index, def) : outputs[index].getValue(); }
	
	static getDimension = function(arr = 0) { 
		if(dimension_index == -1 || inputs_data_array == undefined) return PROJ_SURF;
		
		var _ip = array_safe_get(inputs, dimension_index, noone);
		var _dt = inputs_data_array[arr][dimension_index];
		
	    if(is(_ip, __NodeValue_Dimension)) return _dt;
	    if(is(_ip, __NodeValue_Surface))   return is_surface(_dt)? surface_get_dimension(_dt) : PROJ_SURF;
		return PROJ_SURF;
	} 
	
	////- Process
	
	static setProcess = function(_process = attributes.process) {
		attributes.process = _process;
		icon = attributes.process? THEME.node_processor_icon : noone;
		
		if(_process) {
			update    = updateProcess;
			getInputs = getInputsProcess;
			
		} else {
			update    = updateSimple;
			getInputs = getInputsSimple;
		}
		
		triggerRender();
	}
	
	static preGetInputs  = undefined;
	static getInputsProcess = function(frame = CURRENT_FRAME) {
		if(preGetInputs != undefined) preGetInputs();
		
		var _inpLen = array_length(inputs);
		__frame  = frame;
		
		process_amount	 = 1;
		inputs_data      = array_verify(inputs_data,      _inpLen);
		inputs_is_array	 = array_verify(inputs_is_array,  _inpLen);
		inputs_data_raw  = array_verify(inputs_data_raw,  _inpLen);
		process_length   = array_verify(process_length,   _inpLen);
		process_running  = array_verify(process_running,  _inpLen);
		
		var raw, amo, val;
		
		__dimUpdate = false;
		if(dimension_index >= 0 && dimension_index < array_length(inputs))  {
			var _dimInput = inputs[dimension_index];
			__dimUpdate   = !project.animator.is_playing || _dimInput.isDynamic();
		}
		
		array_foreach(inputs, function(_in, i) /*=>*/ {
			var _update  = !project.animator.is_playing || _in.isDynamic();
			if(_in.unit.mode == VALUE_UNIT.reference) 
				_update |= __dimUpdate;
			
			if(_update) {
				raw = _in.getValue(__frame, is(_in, __NodeValue_Dimension));
				amo = _in.arrayLength(raw);
				val = raw;
				
				if(_in.bypass_use) _in.getBypassJunc().setValue(val);
				
					 if(amo == 0) val = noone;		// empty array
				else if(amo == 1) val = raw[0];		// spread single array
				amo = max(1, amo);
				
				input_value_map[$ _in.internalName] = val;
				inputs_is_array[i]  = amo > 1;
				inputs_data_raw[i]  = raw;
				inputs_data[i]      = val;
				
			} else {
				raw = inputs_data_raw[i];
				amo = process_length[i];
				val = raw;
			}
			
			if(!_in.ign_array)
			switch(attributes.array_process) {
				case ARRAY_PROCESS.loop : 
				case ARRAY_PROCESS.hold :   
					process_amount = max(process_amount, amo);	
					break;
					
				case ARRAY_PROCESS.expand : 
				case ARRAY_PROCESS.expand_inv : 
					process_amount *= amo;
					break;
			}
			
			process_length[i]  = amo;
			process_running[i] = process_amount;
			return true;
		});
		
		var amoMax = process_amount, i = 0;
		repeat(_inpLen) {
			amoMax /= inputs[i].ign_array? 1 : process_length[i];
			process_running[i]   = amoMax;
			i++;
		}
		
		var pid = 0;
		inputs_data_array = array_verify(inputs_data_array, process_amount);
		repeat(process_amount) { // input preparation
			inputs_data_array[pid] = array_verify(inputs_data_array[pid], _inpLen);
			var _dat = inputs_data_array[pid];
			
			for( var i = 0; i < _inpLen; i++ ) {
				if(!inputs_is_array[i]) {
					_dat[i] = inputs_data[i];
					continue;
				}
				
				var _index = 0;
				switch(attributes.array_process) {   
					case ARRAY_PROCESS.loop :		_index = safe_mod(pid, process_length[i]);                                  break;
					case ARRAY_PROCESS.hold :		_index = min(pid, process_length[i] - 1);                                   break;
					case ARRAY_PROCESS.expand :		_index = floor(pid / process_running[i]) % process_length[i];               break;
					case ARRAY_PROCESS.expand_inv : _index = floor(pid / process_running[_inpLen - 1 - i]) % process_length[i]; break;
				}
				
				_dat[i] = inputs_data[i][_index];
			}
			
			////- =Unit
			
			var _dim = PROJ_SURF;
			if(dimension_index > -1) {
				var _ip = array_safe_get(inputs, dimension_index, noone);
				var _dt = _dat[dimension_index];
				     if(is(_ip, __NodeValue_Dimension)) _dim = _dt;
			    else if(is(_ip, __NodeValue_Surface))   _dim = surface_get_dimension(_dt);
			}
			
			for( var i = 0; i < _inpLen; i++ ) {
				if(inputs[i].unit.mode == VALUE_UNIT.reference)
					_dat[i] = inputs[i].unit.convertPixel(_dat[i], _dim);
			}
			
			pid++;
		}
		
	}
	
	static getInputsSimple = function(frame) {
		var _inpLen = array_length(inputs);
		inputs_data = array_verify(inputs_data, _inpLen);
		
		for( var i = 0; i < _inpLen; i++ ) {
			var _inp = inputs[i];
			if(!project.animator.is_playing || _inp.isDynamic()) inputs_data[i] = _inp.getValue(frame, is(_inp, __NodeValue_Dimension));
			if(_inp.bypass_use) _inp.getBypassJunc().setValue(inputs_data[i]);
		}
		
		var _dim = PROJ_SURF;
		if(dimension_index > -1) {
			var _ip = array_safe_get(inputs, dimension_index, noone);
			var _dt = _dat[dimension_index];
			     if(is(_ip, __NodeValue_Dimension)) _dim = _dt;
		    else if(is(_ip, __NodeValue_Surface))   _dim = surface_get_dimension(_dt);
		}
		
		for( var i = 0; i < _inpLen; i++ ) {
			if(inputs[i].unit.mode == VALUE_UNIT.reference)
				inputs_data[i] = inputs[i].unit.convertPixel(inputs_data[i], _dim);
		}
		
		inputs_data_array = [inputs_data];
	}
	
	__process_signature  = undefined;
	static processData   = function(_outSurf, _data, _array_index = 0, _frame = CURRENT_FRAME) { return _outSurf; }
	
	static processOutput = function(frame = CURRENT_FRAME) { 
		var _is  = array_length(inputs);
		var _os  = array_length(outputs);
		
		var _out = array_create_ext(_os, function(i) /*=>*/ {return outputs[i].getValue()});
		var data;
		
		var _surfOut = outputs[0];
		var _skip    = active_index != -1 && !inputs_data_array[0][active_index];
		
		if(_skip) {
			var _skp = inputs_data[0];
			if(inputs[0].type == VALUE_TYPE.surface)
				_skp = process_amount == 1? surface_clone(inputs_data[0], _out[0]) : surface_array_clone(inputs_data[0]);
			_surfOut.setValue(_skp);
			return;
		}
		
		if(process_amount == 1) {
			current_data = inputs_data_array[0];
			
			if(dimension_index > -1) {
				if(use_depth) surface_depth_disable(false);
				
				var _dim = getDimension();
				for(var i = 0; i < _os; i++) {
					if(outputs[i].type != VALUE_TYPE.surface || outputs[i].parameters.skip_verify) continue;
					_out[i] = surface_verify(_out[i], _dim[0], _dim[1], attrDepth());
				}
				
				if(use_depth) surface_depth_disable(true);
			}
			
			if(_os == 1) {
				__process_signature = outputs[0].type;
				data = processData(_out[0], inputs_data_array[0], 0, frame);
				if(data == undefined) return;
				
				outputs_data_array = [[data]];
				outputs[0].setTypeSignature(__process_signature);
				outputs[0].setValue(data);
				
			} else {
				__process_signature = array_create_ext(_os, function(i) /*=>*/ {return outputs[i].type});
				data = processData(_out, inputs_data_array[0], 0, frame);
				if(data == undefined) return;
				
				outputs_data_array = [data];
				var _amo = min(_os, array_length(data));
				for(var i = 0; i < _amo; i++) {
					outputs[i].setTypeSignature(__process_signature[i]);
					outputs[i].setValue(data[i]);
				}
			}
			
			return;
		}
			
		var _inputs  = array_create(_is);
		var _outputs = array_create(_os);
		var _signat  = array_create(_os);
		outputs_data_array = array_verify(outputs_data_array, process_amount);
		
		for( var l = 0; l < process_amount; l++ ) {
			_inputs = inputs_data_array[l];
			if(l == 0 || l == preview_index) current_data = _inputs;
			
			var _outa = array_create(_os);
				
			if(dimension_index > -1) {
				var _dim  = getDimension(l);
				var i = 0;
				
				if(use_depth) surface_depth_disable(false);
				
				for(var i = 0; i < _os; i++) {
					_outa[i] = array_safe_get(_out[i], l);
					
					if(outputs[i].type != VALUE_TYPE.surface || outputs[i].parameters.skip_verify) continue;
					_outa[i] = surface_verify(_outa[i], _dim[0], _dim[1], attrDepth());
				}
				
				if(use_depth) surface_depth_disable(true);
				
			} else {
				var i = 0;
				repeat(_os) { _outa[i] = array_safe_get(_out[i], l); i++; }
			}
			
			if(_os == 1) {
				__process_signature = outputs[0].type;
				data = processData(_outa[0], _inputs, l, frame);
				
				outputs_data_array[l] = [data];
				_signat[0][l]  = __process_signature;
				_outputs[0][l] = data;
				
			} else {
				__process_signature = array_create_ext(_os, function(i) /*=>*/ {return outputs[i].type});
				data = processData(_outa, _inputs, l, frame);
				
				outputs_data_array[l] = data;
				var i = 0;
				repeat(_os) { 
					_signat[i][l]  = __process_signature[i];
					_outputs[i][l] = data[i]; 
					i++; 
					
				}
			}
		}
		
		for( var i = 0, n = _os; i < n; i++ ) {
			outputs[i].setTypeSignature(_signat[i]);
			outputs[i].setValue(_outputs[i]);
		}
		
	} 
	
	////- Update
	
	static processData_prebatch  = undefined;
	static processData_postbatch = undefined;
	static postProcess           = undefined;
	static postPostProcess       = undefined;
	
	static updateProcess = function(frame = CURRENT_FRAME) { 
		if(processData_prebatch  != undefined) processData_prebatch(frame);
		
		processOutput(frame);
			
		if(processData_postbatch != undefined) processData_postbatch(frame);
		if(postProcess           != undefined) postProcess(frame);
		if(postPostProcess       != undefined) postPostProcess(frame);
	}
	
	static updateSimple = function(frame = CURRENT_FRAME) { 
		var _outputs = undefined;
		var os = array_length(outputs);
		
		var _dim = getDimension();
		if(use_depth) surface_depth_disable(false);
		current_data = inputs_data;
		
		if(os == 1) {
			_outputs = outputs[0].getValue(frame);
			if(outputs[0].type == VALUE_TYPE.surface)
				_outputs = surface_verify(_outputs, _dim[0], _dim[1]);
					
			__process_signature = outputs[0].type;
			var _res = processData(_outputs, inputs_data, 0, frame);
			
			outputs_data_array = [[_res]];
			outputs[0].setTypeSignature(__process_signature);
			outputs[0].setValue(_res);
			
		} else {
			_outputs = [];
			
			for( var i = 0, n = os; i < n; i++ ) {
				var _out = outputs[i];
				_outputs[i] = _out.getValue(frame);
				if(_out.type == VALUE_TYPE.surface)
					_outputs[i] = surface_verify(_outputs[i], _dim[0], _dim[1]);
			}
			
			__process_signature = array_create_ext(os, function(i) /*=>*/ {return outputs[i].type});
			var _res = processData(_outputs, inputs_data, 0, frame);
			
			outputs_data_array = [_res];
			for( var i = 0, n = array_length(_res); i < n; i++ ) {
				outputs[i].setTypeSignature(__process_signature[i]);
				outputs[i].setValue(_res[i]);
			}
				
		}
		
		if(use_depth) surface_depth_disable(true);
		
		if(processData_postbatch != undefined) processData_postbatch(frame);
		if(postProcess           != undefined) postProcess(frame);
		if(postPostProcess       != undefined) postPostProcess(frame);
	}
	
	////- CACHE
	
	static cacheCurrentFrameIndex = function(_aindex, _surface) {
		cacheArrayCheck();
		var _frame = CURRENT_FRAME;
		if(_frame < 0) return;
		if(_frame >= array_length(cached_output)) return;
		
		var _surfs = cached_output[_frame];
		var _cache = array_safe_get_fast(_surfs, _aindex);
		
		if(is_array(_surface)) {
			surface_array_free(_cache);
			_surfs[_aindex] = surface_array_clone(_surface);
			
		} else if(surface_exists(_surface)) {
			var _sw = surface_get_width(_surface);
			var _sh = surface_get_height(_surface);
			
			_cache = surface_verify(_cache, _sw, _sh);
			surface_set_target(_cache);
				DRAW_CLEAR BLEND_OVERRIDE
				draw_surface(_surface, 0, 0);
			surface_reset_target();
			
			_surfs[_aindex] = _cache;
		}
		
		cached_output[_frame] = _surfs;
		array_safe_set(cache_result, _frame, true);
		
		return cached_output[_frame];
	}
	
	static getCacheFrameIndex = function(_aindex = 0, _frame = CURRENT_FRAME) {
		if(_frame < 0) return false;
		if(!cacheExist(_frame)) return noone;
		
		var surf = array_safe_get_fast(cached_output, _frame);
		return array_safe_get_fast(surf, _aindex, noone);
	}
	
	////- Serialize
	
	static attributeDeserialize = function(attr) {
		attributeDeserializeBase(attr);
		
		setProcess();
		if(doAttributeDeserialize) doAttributeDeserialize(attr);
	}
	
	setProcess();
}