function nodeValue_Dimension(name = "Dimension") { 
	var _unit = PREFERENCES.node_def_dim_unit;
	var _val  = _unit? [1,1] : DEF_SURF;
	
	return new __NodeValue_Dimension(self, _val, name); 
}

function __NodeValue_Dimension(_node, value, _name = "Dimension") : __NodeValue_Vec2(_name, _node, value, true) constructor {
	def_length = 2;
	
	use_mask    = false;
	mask_input  = undefined;
	unitTooltip = new tooltipSelector("Unit", ["Pixel", "Global"]).setSubtitle(__txt("Shift") + ": " + __txt("Change without conversion"));
	attributes.use_project_dimension = PREFERENCES.node_def_dim_unit;
	
	static setUnit = function(u) {
		attributes.use_project_dimension = u;
		unitTooltip.index      = u;
		editProjDim.icon_index = u;
			
		if(editWidget) {
			editWidget.setSuffix(u? "x" : "");
			editWidget.setSlideInt(!u);
		}
	}
	
	editProjDim = button(function() /*=>*/ {
		var ot = attributes.use_project_dimension;
		var nt = (ot + 1) % (2 + use_mask);
		setUnit(nt);
		
		if(key_mod_press(SHIFT)) { 
			node.triggerRender();
			return;
		}
		
		var sw;
		var sh;
		
		if(!use_mask) {
			sw = ot? NPROJ_SURF_W : 1 / NPROJ_SURF_W;
			sh = ot? NPROJ_SURF_H : 1 / NPROJ_SURF_H;
			
		} else {
			var _msk = mask_input.getValue();
			var mx = surface_get_width_safe(_msk);
			var my = surface_get_height_safe(_msk);
			
			switch(ot) {
				case 0 : sw = 1 / NPROJ_SURF_W;   sh = 1 / NPROJ_SURF_H;  break;
				case 1 : sw = NPROJ_SURF_W / mx;  sh = NPROJ_SURF_H / my; break;
				case 2 : sw = mx;                 sh = my;                break;
			}
		}
		
		for( var i = 0, n = array_length(animator.values); i < n; i++ ) {
			var v = animator.values[i];
			v.value[0] *= sw;
			v.value[1] *= sh;
		}
		
		if(sep_axis) {
			var _anims = getAnimators();
			for( var i = 0, n = array_length(_anims[0].values); i < n; i++ )
				_anims[0].values[i].value *= sw;
			
			for( var i = 0, n = array_length(_anims[1].values); i < n; i++ )
				_anims[1].values[i].value *= sh;
		}
		
		is_modified = true;
		node.triggerRender();
		
	}).setIcon(THEME.node_use_project, attributes.use_project_dimension, COLORS._main_icon).iconPad().setTooltip(unitTooltip);
	
	static onInitWidget = function() { 
		editWidget.setSideButton(editProjDim); 
		setUnit(attributes.use_project_dimension);
	}
	
	////- GET
	
	static getValue = function(_time = NODE_CURRENT_FRAME, applyUnit = true, arrIndex = 0, useCache = false, log = false) { 
		if(__tempValue != undefined) return __tempValue;
		
		getValueRecursive(self.__curr_get_val, _time);
		
		var val = __curr_get_val[0];
		var nod = __curr_get_val[1]; if(!is(nod, NodeValue)) return val;
		
		var _d = array_get_depth(val);
		
		if(applyUnit && nod == self) {
			relw = 1;
			relh = 1;
			
			switch(attributes.use_project_dimension) {
				case 1 : relw = NPROJ_SURF_W; 
					     relh = NPROJ_SURF_H; break;
				
				case 2 : var _msk = mask_input.getValue(_time);
					     relw = surface_get_width_safe(_msk); 
					     relh = surface_get_height_safe(_msk); break;
			}
			
			if(_d == 0) return [ val, val ];
			if(_d == 1) return [ val[0] * relw, val[1] * relh ];
			if(_d == 2) return array_map(val, function(v, i) /*=>*/ {return [ v[0] * relw, v[1] * relh ]});
			
			return val;
		}
		
		var typ = nod.type;
		
		if(typ == VALUE_TYPE.pbBox) {
			if (is(val, __pbBox))  {
				var _bbox = val.getBBOX();
				return [ _bbox[2] - _bbox[0], _bbox[3] - _bbox[1] ];
			}
			
			return [ 1, 1 ];
		}
		
		if(typ != VALUE_TYPE.surface) {
			__nod       = nod;
			__applyUnit = applyUnit;
			__arrIndex  = arrIndex;
			
			if(_d == 0) return [ val, val ];
			if(_d == 1) return _array_verify(val, 2);
			if(_d == 2) return array_map(val, function(v, i) /*=>*/ {return _array_verify(v, 2)});
			
			return val;
		}
		
		if(is_array(val)) {
			var eqSize = true;
			var sArr = [];
			var _osZ = 0;
			
			for( var i = 0, n = array_length(val); i < n; i++ ) {
				if(!is_surface(val[i])) continue;
				
				var surfSz = surface_get_dimension(val[i]);
				array_push(sArr, surfSz);
				
				if(i && !array_equals(surfSz, _osZ))
					eqSize = false;
				
				_osZ = surfSz;
			}
			
			if(eqSize) return _osZ;
			return sArr;
			
		} else if (is_surface(val)) 
			return surface_get_dimension(val);
		
		return [1,1];
	}
	
	static __getAnimValue = function(_time = NODE_CURRENT_FRAME) {
		if(sep_axis) getAnimators();
		
		if(!getAnim()) {
			if(sep_axis) return array_create_ext(2, function(i) /*=>*/ {return animators[i].values[0].value});
			return array_empty(animator.values)? DEF_SURF : animator.values[0].value;
		}
		
		if(sep_axis) return [ animators[0].getValue(_time), animators[1].getValue(_time) ];
		return animator.getValue(_time);
	}
	
	////- SET
	
	static setValue = function(val = 0, record = true, time = NODE_CURRENT_FRAME, _update = true) { //// Set value
		switch(attributes.use_project_dimension) {
			case 1 : 
				val = [ val[0] / NPROJ_SURF_W, 
					    val[1] / NPROJ_SURF_H ];
				break;
			
			case 2 : 
				var _msk = mask_input.getValue(time);
				val = [ val[0] / surface_get_width_safe(_msk),
					    val[1] / surface_get_height_safe(_msk) ];
				break;
		}
		
		var _set = setValueDirect(val, noone, record, time, _update);
		if(onSetValue != undefined) onSetValue(val);
		
		return _set;
	}
	
	static onSetFrom = function() {
		setUnit(0);
	}
	
	////- DESERIALIZE
	
	static postSerialize = function(_map) {
		
	}
	
	static postApplyDeserialize = function(_map) {
		
		if(LOADING_VERSION < 1_21_06_0) {
			var dval = animator.values[0].value;
			if(PREFERENCES.node_def_dim_unit == 0 && dval[0] == 1 && dval[1] == 1) {
				attributes.use_project_dimension = 1;
				return;
			}
		}
		
		var baseDim = NPROJ_SURF;
		if(attributes.use_project_dimension && ((LOADING_VERSION < 1_20_01_3 && is_modified) || (LOADING_VERSION < 1_18_00))) {
			for( var i = 0, n = array_length(animator.values); i < n; i++ ) {
				var v = animator.values[i];
				if(v.value[0] > 1) v.value[0] /= baseDim[0];
				if(v.value[1] > 1) v.value[1] /= baseDim[1];
			}
			
			if(sep_axis) {
				var _anims = getAnimators();
			
				for( var i = 0, n = array_length(_anims[0].values); i < n; i++ ) {
					var v = _anims[0].values[i];
					if(v.value > 1) v.value /= baseDim[0];
				}
				
				for( var i = 0, n = array_length(_anims[1].values); i < n; i++ ) {
					var v = _anims[1].values[i];
					if(v.value > 1) v.value /= baseDim[1];
				}
			}
		}
	}
	
}