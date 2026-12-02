function nodeValue_Range(_name, _value, _link = undefined) { return new __NodeValue_Range(_name, self, _value, _link); }

function __NodeValue_Range(_name, _node, _value, _link) : __NodeValue_Array(_name, _node, _value, "", 2) constructor {
	attributes.linked = _link ?? false;
	setDisplay(VALUE_DISPLAY.range);
	
	////- ANIMATOR
	
	static lerpAnimSmooth = function(keys, rat) { 
		var from = keys[1];
		var to   = keys[2];
		
		if(to.ease_in_type == CURVE_TYPE.catmulrom || from.ease_out_type == CURVE_TYPE.catmulrom) {
			return sep_axis? lerp_catmul(keys[0].value, keys[1].value, keys[2].value, keys[3].value, rat) : [
				lerp_catmul(keys[0].value[0], keys[1].value[0], keys[2].value[0], keys[3].value[0], rat),
				lerp_catmul(keys[0].value[1], keys[1].value[1], keys[2].value[1], keys[3].value[1], rat),
			];
		}
		
		__f = from.value;
		__t = to.value;
		__i = KeyframeInterpolate(from, to, rat);
		
		return sep_axis? lerp(__f, __t, __i) : [
			lerp(__f[0], __t[0], __i),
			lerp(__f[1], __t[1], __i),
		];
	}
	
}