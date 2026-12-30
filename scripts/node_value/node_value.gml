function nodeValue(_name, _node, _connect, _type, _value, _tooltip = "") { return new NodeValue(_name, _node, _connect, _type, _value, _tooltip); }

function NodeValue(_name, _node, _connect, _type, _value, _tooltip = "") constructor {
	#region ---- Main ----
		active = true;
		from   = noone;
		name   = _name;
		dname  = _name;
		node   = _node;
		tags   = VALUE_TAG.none; static setTags = function(t) /*=>*/ { tags = t; return self; }
		
		x = node.x; rx = x; 
		y = node.y; ry = y;
		
		index   = array_length(_connect == CONNECT_TYPE.input? node.inputs : node.outputs);
		lIndex  = index;
		type    = _type;
		typeAny = type == VALUE_TYPE.any;
		typeSig = undefined;
		drawSig = undefined;
		
		forward     = true;
		_initName   = _name;
		name_custom = false;
		custom_type = undefined;
		
		inactive_tooltip = "";
		
		editWidgetSetted   = false;
		editWidget         = noone;
		editWidgetRaw      = noone;
		editWidgetMap      = {};
		editable           = true;
		widgetBoxColor     = undefined;
		
		is_dummy       = false;
		ghost_hover    = noone;
		dummy_get      = noone;
		dummy_undo     = -1;
		dummy_redo     = -1;
		
		pieWidget = undefined;
	#endregion
	
	#region ---- Tooltip ----
		tooltip     = _tooltip;
		tooltipData = undefined;
		
		var _inode = instanceof(node);
		if(has(LOCALE_NOTE_JUNC, _inode) && has(LOCALE_NOTE_JUNC[$ _inode], _initName)) {
			var _dat = LOCALE_NOTE_JUNC[$ _inode][$ _initName];
			
			if(has(LOCALE_NOTE_DATA, _dat.note)) {
				tooltipData = {
					title   : filename_name_only(_dat.note),
					content : LOCALE_NOTE_DATA[$ _dat.note],
				}
				tooltip = function() /*=>*/ {return dialogPanelCall(new Panel_Note_Md(tooltipData))};
			}
		}
	#endregion
	
	#region ---- Connection ----
		connect_type         = _connect;
		connect_type_bitmask = undefined; static setTypeBitmask = function(b) /*=>*/ { connect_type_bitmask = b; return self; }
	
		value_from        = noone;
		value_to          = [];
		
		accept_array      = true;
		array_depth       = 0;
		auto_connect      = true;
		setFrom_condition = -1;
		
		onSetTo   = noone;
	#endregion
	
	#region ---- Value ----
		
		static setDefValue = function(_value, _serialize = true) {
			if(connect_type == CONNECT_TYPE.input) {
				def_val    = variable_clone(_value);
				def_length = array_safe_length(def_val);
				def_depth  = array_get_depth(def_val);
			
				sepable    = is_array(_value) && array_length(_value) > 1;
				animVector = array_safe_length(_value, -1);
				animator   = new valueAnimator(_value, self, false);
				
				animators      = undefined;
				animatorSuffix = array_create(max(1, animVector), "");
				
			} else if(connect_type == CONNECT_TYPE.output) {
				def_val    = undefined;
				def_length = array_safe_length(_value);
				def_depth  = 0;
			
				sepable    = false;
				animVector = 0;
				animator   = new valueAnimator(_value, self, false);
				
				animators      = undefined;
				animatorSuffix = array_create(max(1, animVector), "");
				
			}
			
			return self;
		}
		
		is_anim		= false;
		sep_axis	= false;
		animable    = true;
		key_inter   = CURVE_TYPE.linear;
		on_end		= KEYFRAME_END.hold;
		loop_range  = -1;
		
		setDefValue(_value, false);
		
		def_preset    = false;
		unitUse       = false;
		unit		  = new nodeValueUnit(self);
		def_unit      = VALUE_UNIT.constant;
		def_unit_simp = false;
		
		is_modified     = false;
		always_modified = false;
		
		cache_value   = [ false, false, undefined, undefined ];
		cache_array   = [ false, false ];
		use_cache     = true;
		record_value  = true;
		
		process_array = true;
		dynamic_array = false;
		validateValue = true;
		
		__curr_get_val = [ 0, 0 ];
		validator      = noone;
		
		ign_array      = false; function toggleArray() { ign_array = !ign_array; node.triggerRender(); return self; }
		
		updateOnSet    = false;
		required       = false;
		
		bypass_use  = false;
		bypass_junc = undefined;
	#endregion
	
	#region ---- Attributes ----
		attributes    = {};   // serialized
		parameters    = {};   // non-serialized
		
		attributes.linked = false;
		attributes.override_instance = false;
		
		setAttribute  = function(k, v, r = false) /*=>*/ { 
			attributes[$ k] = v;
			if(r) node.triggerRender(); 
			node.project.modified = true; 
			return self;
		}
		
		toggleAttribute = function(k, r = false) /*=>*/ { 
			attributes[$ k] = !attributes[$ k]; 
			if(r) node.triggerRender(); 
			node.project.modified = true; 
			return self;
		}
		
		static getAttribute = function(k) /*=>*/ {return attributes[$ k] ?? 0};
		static isMapped     = function( ) /*=>*/ {return attributes.mapped};
	#endregion
	
	#region ---- Draw ----
		draw_group        = undefined; static setDrawGroup = function(g) /*=>*/ { draw_group = g; return self; }
		draw_group_object = undefined;
		
		draw_line_shift_x = 0;
		draw_line_shift_y = 0;
		draw_line_shift_e = -1;
		
		draw_line_thick		  = 1;
		draw_line_shift_hover = false;
		draw_line_blend       = 1;
		draw_line_feed		  = false;
		drawLineIndex		  = 1;
		drawLineIndexRaw	  = 1;
		draw_line_vb		  = noone;
		
		junction_drawing = [ THEME.node_junctions_single, type ];
		hover_in_graph   = false;
		highlight_name   = false;
		
		drag_type = 0;
		drag_mx   = 0;
		drag_my   = 0;
		drag_sx   = 0;
		drag_sy   = 0;
		drag_rx   = 0;
		drag_ry   = 0;
		
		color = -1;
		color_display = 0;
		
		draw_array = false;
		draw_bg = c_black;
		draw_fg = c_black;
		
		draw_blend       = 1;
		draw_blend_color = 1;
		
		__overlay_hover     = [];
		overlay_draw_text   = true;   hideLabel  = function() /*=>*/ { overlay_draw_text = false; return self; }
		overlay_label       = "";
		overlay_text_valign = fa_top;
		
		graph_selecting   = false;
		
		custom_icon  = undefined;
		custom_color = undefined;
		
		drawValue    = false;
		extendFactor = 1;
	#endregion
	
	#region ---- Inspector ----
		visible = _connect == CONNECT_TYPE.output || _type == VALUE_TYPE.surface || _type == VALUE_TYPE.path || _type == VALUE_TYPE.PCXnode;
		visible_def       = visible;
		visible_manual    = 0;
		visible_in_list   = true;
		
		show_in_inspector    = true;
		visible_in_inspector = false;
		inspector_x = 0; inspector_y = 0;
		inspector_w = 0; inspector_h = 0;
		
		display_type = VALUE_DISPLAY._default;
		if(_type == VALUE_TYPE.curve)			display_type = VALUE_DISPLAY.curve;
		else if(_type == VALUE_TYPE.d3vertex)	display_type = VALUE_DISPLAY.d3vertex;
		
		display_data		 = {};
		display_attribute	 = noone;
		inspector_timeline   = false;
		inspector_loopDetail = false;
		
		popup_dialog = noone;
		type_array   = typeArray(self);
		
		favorited     = false;
		latest_height = undefined;
		
		isSection       = false;
		sectionCollapse = undefined;
	#endregion
	
	#region ---- Graph ----
		attributes.show_graph  = false;
		attributes.show_graphs = array_create(array_safe_length(_value));
		attributes.graph_h     = 96;
		attributes.graph_range = [ 0, 1 ];
		attributes.graph_rauto = true;
		prev_graph_range = [ 0, 1 ];
		
		value_validation   = VALIDATION.pass;
		error_notification = noone;
		
		extract_node = "";
		
		graphWidget    = undefined;
		graphWidgetH   = 0;
		graphWidgetP   = undefined;
		
		static getGraphWidget = function() {
			if(is(graphWidget, widget)) return graphWidget;
			
			var wid = getEditWidget();
			if(!is(wid, widget)) return graphWidget;
			
			graphWidget = wid.clone();
			graphWidget.attributes = attributes;
			
			return graphWidget;
		}
	#endregion
	
	#region ---- Animation ----
		anim_presets             = [];          static setAnimPreset = function(_pres) /*=>*/ { array_append(anim_presets, _pres); return self; }
		timelineWidget           = undefined;
		attributes.timeline_hide = false;
		
		curveMode = false;
		
		static getTimelineWidget = function() {
			if(is(timelineWidget, widget)) return timelineWidget;
			
			var wid = getEditWidget();
			if(!is(wid, widget)) return timelineWidget;
			
			timelineWidget = wid.clone();
			timelineWidget.attributes = attributes;
			
			return timelineWidget;
		}
	#endregion
	
	#region ---- Expression ----
		expUse     = false;
		expression = "";
		expTree    = noone;
		expContext = { 
			name        : name,
			node_name   : node.display_name,
			value       : 0,
			node_values : node.input_value_map,
		};
		express_edit = undefined;
		
		function getExpresstionEditor() {
			if(express_edit) return express_edit;
			
			express_edit = textArea_Text(function(str) /*=>*/ { expression = str; expressionUpdate(); })
				.setFont(f_code).setBoxColor(COLORS._main_value_positive);
			
			express_edit.format                = TEXT_AREA_FORMAT.codeLUA;
			express_edit.autocomplete_server   = pxl_autocomplete_server;
			express_edit.autocomplete_context  = expContext;
			express_edit.function_guide_server = pxl_function_guide_server;
			express_edit.parser_server         = pxl_document_parser;
			
			if(unitUse) express_edit.setSideButton(unit.triggerButton);
			return express_edit;
		}
	#endregion
	
	#region ---- Serialization ----
		con_node  = -1;
		con_index = -1;
		con_tag   = VALUE_TAG.none;
		
		migrationVersion = undefined;
		migrationNote    = undefined;
		static setMigration = function(v = SAVE_VERSION, n = undefined) /*=>*/ { migrationVersion = v; migrationNote = n; return self; }
	#endregion
	
	#region ---- Init Fn ----
		static setIndex = function(_index) {
			index  = _index;
			lIndex = _index;
			
			if(_index < 0) { setVisible(true, true); return self; }
			
			if(connect_type == CONNECT_TYPE.input) {
				if(bypass_use) getBypassJunc().setIndex(index);
				node.inputs_data[index]  = def_val;
				
				if(node.is_dynamic_input) lIndex = (lIndex - node.input_fix_len) % node.data_length;
			}
			
			return self;
		}
		
		static setInternalName = function(_iname) {
			internalName = string_to_var(_iname);
			
			if(is(node, Node)) {
					 if(connect_type == CONNECT_TYPE.input)  node.inputMap[$ internalName]  = self;
				else if(connect_type == CONNECT_TYPE.output) node.outputMap[$ internalName] = self;
			}
			
			return self;
		}
		
		static updateName = function(_name, _custom = true) {
			name          = _name;
			name_custom  = name_custom || _custom;
			
			setInternalName(name);
			return self;
		} 
		
		updateName(_name, false);
		
		if(connect_type == CONNECT_TYPE.input)
			node.input_value_map[$ internalName] = _value;
	#endregion
	
	#region ---- Preview ----
		preview_hotkey = undefined;
		preview_hotkey_active = false;
		preview_hotkey_axis   = -1;
		preview_hotkey_spr    = THEME.tools_1d_move;
		preview_hotkey_step   = 0;
		
		preview_hotkey_s  = 0;
		preview_hotkey_s1 = 0;
		preview_hotkey_mx = 0;
		preview_hotkey_my = 0;
		
		preview_edit_shift_uniform = false;
		
		topbar_editWidget       = undefined;
		topbar_editWidget_width = undefined;
		
		static setHotkeySpr = function(s) /*=>*/ { preview_hotkey_spr = s; return self; }
		static setHotkey    = function(k = "", m = MOD_KEY.none) /*=>*/ { 
			preview_hotkey = new KeyCombination(k,m); 
			node.toolShow  = true; 
			return self; 
		}
		
		static setHotkeyAuto = function(k = "", m = MOD_KEY.none) /*=>*/ { 
			preview_hotkey = new KeyCombination(k,m); 
			node.toolShow  = true; 
			array_push(node.preview_overlay_inputs, self);
			return self; 
		}
		
		static setTopbar = function(_minWidth = topbar_editWidget_width) /*=>*/ { 
			topbar_editWidget_width = _minWidth;
			array_push(node.topbar_settings, [ "", function() /*=>*/ {return getTopbarWidget()}, function() /*=>*/ {return showValue()}, undefined, name ]); 
			return self; 
		}
		
		static getTopbarWidget = function() /*=>*/ {
			if(topbar_editWidget != undefined) return topbar_editWidget;
			topbar_editWidget = getEditWidget().clone();
			
			if(topbar_editWidget && topbar_editWidget_width != undefined) 
				topbar_editWidget.setMinWidth(topbar_editWidget_width);
			return topbar_editWidget;
		}
	#endregion
	
	#region ---- Randomizer ----
		randomizable    = false;
	#endregion
	
	////- META
	
	static setDummy = function(get_node, _dummy_undo = -1, _dummy_redo = -1) {
		is_dummy  = true;
		dummy_get = get_node;
		
		dummy_undo = _dummy_undo;
		dummy_redo = _dummy_redo;
		
		return self;
	}
	
	static setActive = function(_active, _tooltip) {
		INLINE
		active = _active;
		inactive_tooltip = _tooltip;
		
		return self;
	}
	
	static setWindows = function() { setActive(OS == os_windows, "Not available on this OS"); return self; 	}
	
	static setTooltip = function(_tip, _title = undefined) { 
		tooltip = _tip; 
		
		if(_title != undefined)
			tooltipData = { title: _title }
		return self; 
	}
	
	static setIcon = function(_ico, _colr = undefined) { custom_icon = _ico; custom_color = _colr; return self; }
	
	static setCustomData = function(param) {
		custom_type  = param;
		custom_icon  = param.icon(); 
		custom_color = param.color(); 
		
		if(has(param, "widg")) {
			editWidget = param.widg();
			editWidgetSetted = true;
		}
		
		return self;
	}
	
	static setOptions = function(_title, _key, _choices, _icon, _val = 0) {
		attributes[$ _key] = _val;
		
		optionButton = button(function(p) /*=>*/ {
			var _k = p.key;
			var _v = getAttribute(_k);
			var _a = (_v + 1) % p.choiceAmount;
			
			setAttribute(_k, _a);
		}).setParam({ key: _key, choiceAmount: array_length(_choices) })
		  .setIcon(_icon, function(p) /*=>*/ {return getAttribute(p.key)}, COLORS._main_icon)
		  .setTooltip(new tooltipSelector(_title, _choices, _val), function(p) /*=>*/ {return getAttribute(p.key)});
		  
		setSideButton(optionButton);
		return optionButton;
	}
	
	static setFavourite = function(_fav) {
		if(_fav == favorited) return;
		favorited = _fav;
		
		var proj = node.project;
		if(favorited) 
			 array_push_unique(proj.favoritedValues, self);
		else array_remove(proj.favoritedValues, self);
	}
	
	static nonValidate = function() { validateValue = false; return self; }
	
	static nonForward = function() {
		forward = false;
		return self;
	}
	
	static setRequired = function() /*=>*/ { required = true; return self; }
	
	static hasInstance = function() { return connect_type == CONNECT_TYPE.input && node.instanceBase; } 
	static useInstance = function() { return connect_type == CONNECT_TYPE.input && node.instanceBase && value_from == noone && !attributes.override_instance; } 
	static getInstance = function() { return connect_type == CONNECT_TYPE.input? node.instanceBase.getInputIndex(index, tags) : node.instanceBase.getOutputIndex(index, tags); } 
	
	////- NAME
	
	static getName = function() /*=>*/ {return name_custom? name : __txt_junction_name(instanceof(node), connect_type, lIndex, name)};
	
	static setName = function(_name, _custom = false) /*=>*/ { name = _name; name_custom = name_custom || _custom; return self; }
	
	////- VALUE
	
	static setType = function(_type) {
		randomizable = false;
		switch(_type) {
			case VALUE_TYPE.float   : 
			case VALUE_TYPE.integer : 
			case VALUE_TYPE.boolean : 
			
			case VALUE_TYPE.color   : 
				randomizable = true;
				break;
		}
		
		if(type == _type) return false;
		
		type = _type;
		updateColor();
		if(bypass_use) getBypassJunc().setType(_type);
		
		return true;
	} setType(_type);
	
	static setTypeSignature = function(_sig) /*=>*/ {
		if(!is_array(_sig) || array_empty(_sig)) {
			typeSig = undefined;
			drawSig = undefined;	
			return true;
		}
		
		typeSig = _sig;
		drawSig = is_array(_sig)? array_unique(array_spread(_sig)) : undefined;
		return true;
	}
	
	static getType          = function(_def = VALUE_TYPE.any) /*=>*/ {return value_from == noone? _def : value_from.type};
	static getDrawSignature = function() /*=>*/ {return value_from? value_from.getDrawSignature() : (drawSig ?? type)};
	
	static getShowSignature = function() /*=>*/ {return value_from? value_from.getShowSignature() : (typeSig ?? type)};
	static getTypeSignature = function() /*=>*/ {
		var sig = typeSig ?? type;
		if(value_from) sig = value_from.getTypeSignature();
		
		var sh = showValue();
		if(is_array(sh) && !is_array(sig)) sig = array_create(array_length(sh), sig);
		return sig;
	}
	
	static setDefault = function() {
		var key = instanceof(node);
		var dir = $"{DIRECTORY}Presets/{key}/";
		var pth = $"{dir}_values.json";
		var map;
		
		directory_verify(dir);
		map = file_exists(pth)? json_load_struct(pth) : {};
		map[$ internalName] = serialize(true, true);
		
		json_save_struct(pth, map, true);
		is_modified = false;
		def_preset  = true;
		
		if(!has(PRESETS_MAP, key)) PRESETS_MAP[$ key] = {};
		PRESETS_MAP[$ key]._values = { content: map };
		
		return self;
	}
	
	static clearDefault = function() {
		def_preset = false;
		
		var key = instanceof(node);
		var dir = $"{DIRECTORY}Presets/{key}/";
		var pth = $"{dir}_values.json";
		if(!file_exists(pth)) return;
		
		map = json_load_struct(pth);
		struct_remove_safe(map, internalName);
		json_save_struct(pth, map, true);
		
		if(!has(PRESETS_MAP, key)) PRESETS_MAP[$ key] = {};
		PRESETS_MAP[$ key]._values = { content: map };
		
		return self;
	}
	
	set_default = true;
	static skipDefault = function() /*=>*/ { set_default = false; return self; }
	static resetValue  = function() /*=>*/ {
		var _hasDefault = struct_has_ext(PRESETS_MAP, instanceof(node), "_values", "content", internalName);
		if(_hasDefault) {
			var _map = PRESETS_MAP[$ instanceof(node)][$ "_values"][$ "content"][$ internalName];
			applyDeserialize(_map, true);
			is_modified = always_modified;
			node.triggerRender();
			return;
		}
		
		unit.mode = def_unit;
		setValueDirect(variable_clone(def_val)); 
		
		is_modified       = always_modified;
		attributes.mapped = false;
		node.triggerRender();
	}
	
	static useUnit = function(relative = true, _unitRef = undefined) { 
		var _mode = relative? VALUE_UNIT.reference : VALUE_UNIT.constant;
		var _ref  = _unitRef ?? function(i) /*=>*/ {return node.getDimension(i)};
		
		unitUse = true;
		
		if(editWidget) editWidget.unit = unit;
		unit.reference = _ref;
		unit.mode      = _mode;
		def_unit       = _mode;
		def_unit_simp  = true;
		cache_value[0] = false;
		
		if(_mode == VALUE_UNIT.reference && PREFERENCES.node_def_dim_unit == 0) {
			var pxValue = unit.convertPixel(def_val, node.getDimension());
			setDefValue(pxValue);
			unit.mode = VALUE_UNIT.constant;
			def_unit = VALUE_UNIT.constant;
		}
		
		return self;
	}
	
	static setValidator    = function(v) /*=>*/ { validator     = v;     return self; }
	static rejectArray     = function( ) /*=>*/ { accept_array  = false; return self; } 
	static setArrayDepth   = function(a) /*=>*/ { array_depth   = a;     return self; }
	static setArrayDynamic = function( ) /*=>*/ { dynamic_array = true;  return self; }
	
	static rejectArrayProcess = function() {
		process_array = false;
		return self;
	}
	
	static setDropKey = function() {
		switch(type) {
			case VALUE_TYPE.integer		: drop_key = "Number"; break;
			case VALUE_TYPE.float		: drop_key = "Number"; break;
			case VALUE_TYPE.boolean		: drop_key = "Bool";   break;
			case VALUE_TYPE.color		: 
				switch(display_type) {
					case VALUE_DISPLAY.palette :  drop_key = "Palette";  break;
					default : drop_key = "Color";
				}
				break;
			case VALUE_TYPE.gradient    : drop_key = "Gradient"; break;
			case VALUE_TYPE.path		: drop_key = "Asset";  break;
			case VALUE_TYPE.text		: drop_key = "Text";   break;
			case VALUE_TYPE.pathnode	: drop_key = "Path";   break;
			case VALUE_TYPE.struct   	: drop_key = "Struct"; break;
			
			default : drop_key = "None";
		}
	} setDropKey();
	
	static setWidget = function(_widg) { editWidget = _widg; return self; }
	
	shaderPropKey = undefined;
	static setShaderProp = function(_key) { 
		shaderPropKey = _key;
		node.shaderProp[$ _key] = self; 
		return self; 
	}
	
	////- Mappable
	
	mapWidget   = noone;
	mapWidgetF  = noone;
	mappedJunc  = noone;
	mapped_vec4 = false;
	mapped_type = 0;
	
	static setMapped = function(junc) {
		mappedJunc = junc;
		isTimelineVisible = function() { INLINE return is_anim && value_from == noone && mappedJunc.attributes.mapped; }
		return self;
	}
	
	static setMappable = function(_index, _vec4 = false) {
		with(node) {
			var vmap = nodeValue_Surface($"{other.name} Map")
				.setCustomData(global.SURFACE_MAP_JUNC).setVisible(false, false).setMapped(other);
			newInput(_index + 0, vmap);
		}
		
		attributes.mapped     = false;
		parameters.mapped     = true;
		parameters.map_index  = node.inputs[_index];
		
		if(type == VALUE_TYPE.gradient) {
			with(node) {
				var vmap = new NodeValue($"{other.name} Map Range", self, CONNECT_TYPE.input, VALUE_TYPE.float, [ 0, 0, 1, 0 ])
					.setDisplay(VALUE_DISPLAY.gradient_range).setVisible(false, false).setMapped(other);
				newInput(_index + 1, vmap);
			}
			
			parameters.map_grad_index  = node.inputs[_index + 1];
		}
		
		mapped_vec4 = _vec4;
		mapped_type = 1;
		array_push(node.inputMappable, self);
		
		if(arrayLength == arrayLengthSimple) arrayLength = __arrayLength;
		
		mapButton = button(function() /*=>*/ { 
			toggleAttribute("mapped");
			
			if(type == VALUE_TYPE.integer || type == VALUE_TYPE.float) {
				var _currValue = getValue();
				
				if(attributes.mapped) {
					var _mappValue = undefined;
					
					if(mapped_vec4) {
						_mappValue = [ array_safe_get_fast(0, 0, 0), 
						               array_safe_get_fast(0, 1, 0), 
						               array_safe_get_fast(_currValue, 0, 0), 
						               array_safe_get_fast(_currValue, 1, 0) ];
						
					} else if(is_numeric(_currValue))
						_mappValue = [ 0, _currValue ];
					
					if(_mappValue != undefined)
						setValue(_mappValue);
					
				} else {
					var _mappValue = undefined;
					
					if(mapped_vec4)
						_mappValue = [ array_safe_get_fast(_currValue, 2, 0), array_safe_get_fast(_currValue, 3, 0) ];
						
					else if(is(self, __NodeValue_Vec2))
						_mappValue = [ array_safe_get_fast(_currValue, 0, 0), array_safe_get_fast(_currValue, 1, 0) ];
						
					else 
						_mappValue = array_safe_get_fast(_currValue, 1, 0);
					
					if(_mappValue != undefined)
						setValue(_mappValue);
				}
				
				setArrayDepth(attributes.mapped);
			}
			
			node.triggerRender(); 
		}).setIcon( THEME.mappable_parameter, [ function() /*=>*/ {return attributes.mapped} ], function() /*=>*/ {return attributes.mapped? c_white : COLORS._main_icon} )
		    .iconPad()
			.setTooltip("Toggle Map");
		
		if(type != VALUE_TYPE.gradient) {
			mapWidgetF = _vec4? function() /*=>*/ {return new vectorRangeBox(4, TEXTBOX_INPUT.number, function(v,i) /*=>*/ {return setValueDirect(v,i)}).setSideButton(mapButton)} : 
			                    function() /*=>*/ {return new rangeBox(function(v,i) /*=>*/ {return setValueDirect(v,i)}).setSideButton(mapButton)};
		}
		
		setSideButton(mapButton);
		return self;
	}
	
	static setMappableConst = function(_index, _suf = "Map") {
		attributes.mapped = false;
		parameters.mapped = true;
		mapped_type = 2;
		array_push(node.inputMappable, self);
		
		with(node) { 
			newInput(_index, nodeValue_Surface( $"{other.name} {_suf}" ))
				.setCustomData(global.SURFACE_MAP_JUNC)
				.setVisible(false, false)
		}
		
		parameters.map_index = node.inputs[_index];
		
		var mapButton = button(function() /*=>*/ { toggleAttribute("mapped"); node.triggerRender(); })
			.setIcon( THEME.mappable_parameter, [ function() /*=>*/ {return attributes.mapped} ], function() /*=>*/ {return attributes.mapped? c_white : COLORS._main_icon} )
			.iconPad().setTooltip("Toggle Map");
		
		setSideButton(mapButton);
		return self;
	}
	
	static setMappableRange = function(_index, _suf = "Map", _icon = THEME.mappable_parameter) {
		attributes.mapped = false;
		parameters.mapped = true;
		mapped_type = 2;
		array_push(node.inputMappable, self);
		
		with(node) { newInput(_index, nodeValue_Range( $"{other.name} {_suf}", [0,0] )).setVisible(false, false) }
		
		parameters.map_index = node.inputs[_index];
		
		var mapButton = button(function() /*=>*/ { toggleAttribute("mapped"); node.triggerRender(); })
			.setIcon( _icon, [ function() /*=>*/ {return attributes.mapped} ], function() /*=>*/ {return attributes.mapped? c_white : COLORS._main_icon} )
			.iconPad()
			.setTooltip($"Toggle {_suf}");
		
		setSideButton(mapButton);
		return self;
	}
	
	static setCurvable = function(_index, _val = CURVE_DEF_11, _suf = "Curve", _key = "curved", _icon = THEME.curvable) {
		attributes[$ _key]     =  false;
		
		parameters.curved      = true;
		parameters.curve_array = false;
		
		with(node) { newInput(_index, nodeValue_Curve( $"{other.name} {_suf}", _val )).setVisible(false, false); }
		
		if(!has(parameters, "cur_index"))
			parameters.cur_index = node.inputs[_index];
			
		else if(is_array(parameters.cur_index)) {
			array_push(parameters.cur_index, [_key, node.inputs[_index]]);
			parameters.curve_array = true;
			
		} else {
			parameters.cur_index = [["curved", parameters.cur_index], [_key, node.inputs[_index]]];
			parameters.curve_array = true;
		}
		
		array_push(node.inputMappable, self);
		
		var curveButton = button(function(_key) /*=>*/ { attributes[$ _key] = !attributes[$ _key]; node.triggerRender(); })
			.setIcon( _icon, function(_key) /*=>*/ {return attributes[$ _key]}, function(_key) /*=>*/ {return attributes[$ _key]? c_white : COLORS._main_icon_light} ).iconPad()
			.setTooltip(_suf == "Curve"? $"Toggle Curve" : $"Toggle {_suf} Curve")
			.setParam(_key);
		
		setSideButton(curveButton);
		return self;
	}
	
	static setGradable = function(_index, _val = gra_white, _suf = "Curve") {
		attributes.graded    = false;
		parameters.graded    = true;
		
		with(node) { newInput(_index, nodeValue_Gradient( $"{other.name} {_suf}", _val )).setVisible(false, false); }
		
		parameters.gra_index = node.inputs[_index];
		array_push(node.inputMappable, self);
		
		var gradeButton = button(function() /*=>*/ { toggleAttribute("graded");  node.triggerRender(); })
			.setIcon( THEME.curvable, [ function() /*=>*/ {return attributes.graded} ], function() /*=>*/ {return attributes.graded? c_white : COLORS._main_icon} ).iconPad()
			.setTooltip("Toggle Curve");
		
		setSideButton(gradeButton);
		return self;
	}
	
	static mappableStep = function() {
		if(has(parameters, "mapped")) {
			if(mapped_type == 1) {
				editWidget = editWidgetRaw;
				
				if(mapWidgetF && attributes.mapped) {
					if(mapWidget == noone) mapWidget = mapWidgetF();
					editWidget = mapWidget;
				}
				
				setArrayDepth(attributes.mapped);
				
				var inp = parameters.map_index;
				var vis = attributes.mapped && show_in_inspector;
				
				if(inp.visible != vis) {
					inp.setVisible(vis, vis);
					node.toRefreshNodeDisplay = true;
				}
				
			} else {
				var inp = parameters.map_index;
				var vis = attributes.mapped && show_in_inspector;
				
				if(inp.visible != vis) {
					inp.setVisible(vis, vis);
					node.toRefreshNodeDisplay = true;
				}
				
				if(inp.show_in_inspector != vis) {
					inp.show_in_inspector = vis;
					node.toRefreshNodeDisplay = true;
				}
			}
		}
		
		if(has(parameters, "curved")) {
			if(parameters.curve_array) {
				for( var i = 0, n = array_length(parameters.cur_index); i < n; i++ ) {
					var _cdata = parameters.cur_index[i];
					var _ckey  = _cdata[0];
					var _cind  = _cdata[1];
					
					var inp = _cind;
					var vis = attributes[$ _ckey] && show_in_inspector;
					
					if(inp.show_in_inspector != vis) {
						inp.show_in_inspector = vis;
						node.toRefreshNodeDisplay = true;
					}
				}
				
			} else {
				var inp = parameters.cur_index;
				var vis = attributes.curved && show_in_inspector;
				
				if(inp.show_in_inspector != vis) {
					inp.show_in_inspector = vis;
					node.toRefreshNodeDisplay = true;
				}
			}
		}
		
		if(has(parameters, "graded")) {
			var inp = parameters.gra_index;
			var vis = attributes.graded && show_in_inspector;
			
			if(inp.show_in_inspector != vis) {
				inp.show_in_inspector = vis;
				node.toRefreshNodeDisplay = true;
			}
		}
	}
	
	////- =Adj Inputs
	
	static addShift = function(_index) {
		var iname = string_to_var(internalName) + "_shift";
		with(node) {
			var _inp = newInput(_index, nodeValue_Slider( "Shift", 0, [-1,1,.01] )).setInternalName(iname);
			if(_inp && other.shaderPropKey != undefined) _inp.setShaderProp(other.shaderPropKey + "_shift");
		}
		return self;
	}
	
	static addOffset = function(_index) {
		var iname = string_to_var(internalName) + "_offset";
		with(node) {
			var _inp = newInput(_index, nodeValue_Range("Offset", [0,0] )).setInternalName(iname);
			if(_inp && other.shaderPropKey != undefined) _inp.setShaderProp(other.shaderPropKey + "_offset");
		}
		return self;
	}
	
	////- Axis
	
	static separateAxis = function(_setValue = true) {
		if(sep_axis) return;
		if(!_setValue) { sep_axis = true; return; }
		
		var _anims = getAnimators();
		var _vals  = animator.values;
		
		for( var i = 0, n = animVector; i < n; i++ ) {
			var _anim = _anims[i];
			_anim.values = [];
			
			for( var j = 0, m = array_length(_vals); j < m; j++ ) {
				var _axval = _vals[j];
				var _val   = array_safe_get_fast(_axval.value, i, 0);
				var _kf    = new valueKey(_axval.time, _val, _anim);
				
				_kf.ease_in       = array_clone(_axval.ease_in);
				_kf.ease_out      = array_clone(_axval.ease_out);
				_kf.ease_in_type  = _axval.ease_in_type;
				_kf.ease_out_type = _axval.ease_out_type;
				
				_anim.values[j] = _kf;
			}
			
			_anim.updateKeyMap();
		}
		
		sep_axis = true;
	}
	
	static combineAxis = function(_setValue = true) {
		if(!sep_axis) return;
		if(!_setValue) { sep_axis = false; return; }
		
		var _anims    = getAnimators();
		var _keyTimes = []; 
		
		for( var i = 0, n = animVector; i < n; i++ ) {
			var _anim = _anims[i];
			
			for( var j = 0, m = array_length(_anim.values); j < m; j++ )
				array_push(_keyTimes, _anim.values[j].time);
		}
		
		array_unique_ext(_keyTimes);
		array_sort(_keyTimes, true);
		
		animator.values = [];
		
		for( var i = 0, n = array_length(_keyTimes); i < n; i++ ) {
			var _val = getValue(_keyTimes[i], false);
			animator.values[i] = new valueKey(_keyTimes[i], _val, animator);
		}
		
		animator.updateKeyMap();
		sep_axis = false;
	}
	
	static toggleAxisSeparation = function(_setValue = true) {
		if(sep_axis) combineAxis(_setValue);
		else separateAxis(_setValue);
	}
	
	////- ANIMATION
	
	static getAnimators = function() {
		if(animators == undefined)
			animators = animVector? array_create_ext(animVector, function(i) /*=>*/ {return new valueAnimator(def_val[i], self, true).setIndex(i)}) : [];
		
		for( var i = 0, n = array_length(animators); i < n; i++ ) 
			animators[i].suffix = animatorSuffix[i];
		
		return animators;
	}
	
	static setAnimable = function(_anim = false) { animable = _anim; return self; } 
	
	static isAnimable = function() {
		if(useInstance()) return getInstance().isAnimable();
		
		if(type == VALUE_TYPE.PCXnode)				 return false;
		if(display_type == VALUE_DISPLAY.text_array) return false;
		return animable;
	}
	
	static onSetAnim = undefined;
	static setAnim = function(anim, record = false, force = false) {
		if(!force && is_anim == anim) return;
		is_modified = true;
		
		if(record) recordAction_variable_change(self, "is_anim", is_anim, $"{name} animation status")
			.setRef(node).setTrigger(function() /*=>*/ { node.refreshTimeline(); });
		is_anim = anim;
		
		if(is_anim) {
			if(sep_axis) {
				var _anims = getAnimators();
				
				for( var i = 0, n = animVector; i < n; i++ ) {
					if(array_length(_anims[i].values))
						array_push(_anims[i].values, new valueKey(NODE_CURRENT_FRAME, _anims[i].getValue(), _anims[i]));
					_anims[i].values[0].time = NODE_CURRENT_FRAME;
					_anims[i].updateKeyMap();
				}
				
			} else {
				if(array_empty(animator.values))
					array_push(animator.values, new valueKey(NODE_CURRENT_FRAME, animator.getValue(), animator));
				animator.values[0].time = NODE_CURRENT_FRAME;
				animator.updateKeyMap();
				
			}
			
		} else {
			if(sep_axis) {
				var _anims = getAnimators();
				
				for( var i = 0, n = animVector; i < n; i++ ) {
					var _val = _anims[i].getValue();
					_anims[i].values = [ new valueKey(0, _val, _anims[i]) ];
					_anims[i].updateKeyMap();
				}
				
			} else {
				var _val = animator.getValue();
				animator.values = [ new valueKey(0, _val, animator) ];
				animator.updateKeyMap();
				
			}
		}
		
		if(type == VALUE_TYPE.gradient && has(parameters, "map_grad_index")) 
			parameters.map_grad_index.setAnim(anim);
		
		node.refreshTimeline();
		node.project.toCheckAnimation = true;
		if(NOT_LOAD && node.group) node.group.checkPureFunction();
		
		if(onSetAnim != undefined) onSetAnim();
	}
	
	static getAnim = function() { return useInstance()? getInstance().is_anim : is_anim; }
	
	static isAnimated = function() {
		if(value_from != noone) return value_from.node.isAnimated();
		if(useInstance())       return getInstance().isAnimated();
		return is_anim;
	}
	
	////- Bypass
	
	static getBypassJunc = function() {
		if(connect_type != CONNECT_TYPE.input) return undefined;
		if(bypass_junc) return bypass_junc;
		
		bypass_junc = new __NodeValue_Input_Bypass(self, name, node, type);
		bypass_junc.setIndex(index);
		
		return bypass_junc;
	}
	
	static setBypass  = function(v) {
		bypass_use = v;
		
		var _junc = v? getBypassJunc() : bypass_junc;
		if(_junc) _junc.visible = v;
		
		if(v) array_push(   node.input_bypass, _junc );
		else if(_junc) array_remove( node.input_bypass, _junc );
		return self;
	}
	
	////- DISPLAY
	
	static setVisibleManual = function(v) {
		if(visible_manual == v) return self;
		visible_manual = v;
		node.toRefreshNodeDisplay = true;
		return self;
	}
	
	static setVisible = function(inspector) {
		var v    = visible;
		var _ref = false;
		
		if(connect_type == CONNECT_TYPE.input) {
			show_in_inspector = inspector;
			visible = argument_count > 1? argument[1] : visible;
			
		} else {
			visible = inspector;
		}
		
		if(v != visible && NOT_LOAD)
			node.toRefreshNodeDisplay = true;
		
		return self;
	}
	
	static forceVisible = function(_vis) {
		visible           = _vis;
		show_in_inspector = _vis;
		visible_manual    = 0;
		return self;
	}
	
	static isVisible = function() { 
		if(connect_type == CONNECT_TYPE.output) {
			if(!array_empty(value_to)) return true;
			if(visible_manual != 0)    return visible_manual == 1;
			
			return visible;
		}
		
		if(value_from)           return true;
		if(visible_manual != 0)  return visible_manual == 1;
		if(!visible)        	 return false;
		if(index == -1)          return true;
		
		return visible_in_list;
	}
	
	static setDisplayData = function(_data = display_data) { display_data = _data; return self; }
	
	static setDisplay = function(_type = VALUE_DISPLAY._default, _data = {}) {
		display_type = _type;
		display_data = _data;
		type_array   = typeArray(self);
		editWidgetSetted = false;
		setDropKey();
		
		switch(display_type) {
			case VALUE_DISPLAY.enum_string : 
				randomizable = true;
				break;
		}
		
		return self;
	}
	
	static onInitWidget    = undefined;
	static onGetEditWidget = undefined;
	static getEditWidget   = function() {
		if(!editWidgetSetted) {
			resetDisplay();
			editWidgetSetted = true;
		}
		
		if(onGetEditWidget) onGetEditWidget();
		return editWidget;
	}
	
	static getPieWidget = function() {
		if(pieWidget != undefined) return pieWidget;
		
		var wid = getEditWidget();
		pieWidget = wid.clone();
		return pieWidget;
	}
	
	static resetDisplay = function() {
		editWidget    = noone;
		editWidgetMap = {};
		
		if(display_type == VALUE_DISPLAY.button) {
			var _onClick = has(display_data, "onClick")? method(node, display_data.onClick) : 
				function() /*=>*/ { setAnim(true, true); setValueDirect(true); };
			
			editWidget = button(_onClick).setText(display_data[$ "name"] ?? "Trigger");
			visible    = false;
			rejectArray();
			return;
		}
		
		var _ext = undefined;
		
		switch(type) {
			case VALUE_TYPE.float :
			case VALUE_TYPE.integer :
				var _txt = TEXTBOX_INPUT.number;
				
				switch(display_type) { 
					case VALUE_DISPLAY._default :	
						editWidget = new textBox(_txt, function(val) /*=>*/ {return setValueInspector(val)});
						editWidget.unit = display_data[$ "unit"] ?? editWidget.unit;
						
						if(type == VALUE_TYPE.integer)        editWidget.setSlideInt();
						
						_ext = "Node_Number";
						break;
						
					case VALUE_DISPLAY.range :		
						editWidget = new rangeBox(function(val, i) /*=>*/ {return setValueInspector(val, i)});
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = " " + array_safe_get_fast(global.displaySuffix_Range, i);
						
						_ext = "Node_Number";
						break;
						
					case VALUE_DISPLAY.vector :		
						var len = display_data[$ "length"] ?? def_length;
						
						editWidget = new vectorBox(len, function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit );
						editWidget.axis       = display_data[$ "label"]    ?? editWidget.axis;
						editWidget.linkable   = display_data[$ "linkable"] ?? editWidget.linkable;
						
						editWidget.per_line   = display_data[$ "per_line"]   ?? editWidget.per_line;
						editWidget.draw_label = display_data[$ "draw_label"] ?? editWidget.draw_label;
						
						if(has(display_data, "drawType")) editWidget.drawType = display_data.drawType;
						if(type == VALUE_TYPE.integer)    editWidget.setSlideInt();
						
						switch(len) {
							case 2 : _ext = [ "Node_Vector2", "Node_Path" ]; break;
							case 3 : _ext = "Node_Vector3";                  break;
							case 4 : _ext = "Node_Vector4";                  break;
						}
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_Axis, i)}";
						
						break;
						
					case VALUE_DISPLAY.vector_range :
						var val = animator.getValue();
						
						editWidget = new vectorRangeBox(array_length(val), _txt, function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit );
						
							 if(array_length(val) == 2) _ext = "Node_Vector2";
						else if(array_length(val) == 3) _ext = "Node_Vector3";
						else if(array_length(val) == 4) _ext = "Node_Vector4";
							
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_VecRange, i)}";
							
						break;
						
					case VALUE_DISPLAY.rotation :	
						var _step = struct_try_get(display_data, "step", -1); 
						
						editWidget   = new rotator(function(val) /*=>*/ {return setValueInspector(val)}, _step);
						
						_ext = "Node_Number";
						break;
						
					case VALUE_DISPLAY.rotation_range :
						editWidget = new rotatorRange(function(val, i) /*=>*/ {return setValueInspector(val, i)});
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_Range, i)}";
						
						_ext = "Node_Rotation_Range_Data";
						break;
						
					case VALUE_DISPLAY.rotation_random :
						editWidget = new rotatorRandom(function(val, i) /*=>*/ {return setValueInspector(val, i)});
						
						_ext = "Node_Rotation_Random_Data";
						break;
						
					case VALUE_DISPLAY.slider :		
						var _range = struct_try_get(display_data, "range", [0,1,.01]);
						var _rstep = array_safe_get(_range, 2, .01);
						
						editWidget = textBox_Number(function(val) /*=>*/ {return setValueInspector(val)})
										.setSlideRange( _range[0], _range[1] )
										.setSlideStep(  _rstep );
						
						_ext = "Node_Number";
						break;
						
					case VALUE_DISPLAY.slider_range :
						var _range = struct_try_get(display_data, "range", [0,1,.01]);
						var _rstep = array_safe_get(_range, 2, .01);
						
						editWidget = new sliderRange(_rstep, type == VALUE_TYPE.integer, [ _range[0], _range[1] ], function(val, i) /*=>*/ {return setValueInspector(val, i)});
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_Range, i)}";
						
						_ext = "Node_Vector2";
						break;
						
					case VALUE_DISPLAY.area :		
						editWidget = new areaBox(function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit);
						editWidget.showShape = struct_try_get(display_data, "useShape", true);
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_Area, i, "")}";
						
						_ext = "Node_Area";
						break;
						
					case VALUE_DISPLAY.padding :	
						editWidget = new paddingBox(function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit);
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_Padding, i)}";
						
						_ext = "Node_Padding_Data";
						break;
						
					case VALUE_DISPLAY.corner :		
						editWidget = new cornerBox(function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit);
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {array_safe_get_fast(global.displaySuffix_Padding, i)}";
						
						_ext = "Node_Corner";
						break;
						
					case VALUE_DISPLAY.puppet_control :
						editWidget = new controlPointBox(function(val, i) /*=>*/ {return setValueInspector(val, i)});
						_ext = "";
						break;
						
					case VALUE_DISPLAY.grid_anchor :
						editWidget = new gridAnchorBox(function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit);
						_ext = "";
						break;
						
					case VALUE_DISPLAY.enum_scroll :
						if(!is_struct(display_data)) display_data = { data: display_data };
						var choices = __txt_junction_data(instanceof(node), connect_type, index, display_data.data);
						
						editWidget = new scrollBox(choices, function(val) /*=>*/ {return val == -1? undefined : setValueInspector(toNumber(val))} );
						
						if(has(display_data, "update_hover")) editWidget.update_hover = display_data.update_hover;
						if(has(display_data, "horizontal"))   editWidget.horizontal   = display_data.horizontal;
						if(has(display_data, "item_pad"))     editWidget.item_pad     = display_data.item_pad;
						if(has(display_data, "text_pad"))     editWidget.text_pad     = display_data.text_pad;
						if(has(display_data, "show_icon"))    editWidget.show_icon    = display_data.show_icon;
						
						rejectConnect();
						key_inter    = CURVE_TYPE.cut;
						_ext = "";
						break;
						
					case VALUE_DISPLAY.enum_button :
						if(!is_struct(display_data)) display_data = { data: display_data };
						var choices = __txt_junction_data(instanceof(node), connect_type, index, display_data.data);
						
						editWidget = new buttonGroup(choices, function(val) /*=>*/ {return setValueInspector(val)});
						
						rejectConnect();
						key_inter    = CURVE_TYPE.cut;
						_ext = "";
						break;
						
					case VALUE_DISPLAY.matrix :		
						editWidget = new matrixGrid(_txt, function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit );
						if(has(display_data, "size")) editWidget.setSize(display_data.size);
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {i}";
						
						setIcon(THEME.node_junction_matrix);
						_ext = "Node_Matrix";
						break;
						
					case VALUE_DISPLAY.boolean_grid :
						editWidget = new matrixGrid(_txt, function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit );
						if(has(display_data, "size")) editWidget.setSize(display_data.size);
						
						for( var i = 0, n = animVector; i < n; i++ )
							animatorSuffix[i] = $" {i}";
						
						_ext = "";
						break;
						
					case VALUE_DISPLAY.transform :	
						editWidget = new transformBox(function(val, i) /*=>*/ {return setValueInspector(val, i)});
						
						_ext = "Node_Transform_Array";
						break;
						
					case VALUE_DISPLAY.toggle :		
						editWidget = new toggleGroup(display_data.data, function(val) /*=>*/ {return setValueInspector(val)});
						
						rejectConnect();
						key_inter    = CURVE_TYPE.cut;
						_ext = "";
						break;
						
					case VALUE_DISPLAY.d3quarternion :
						editWidget = new quarternionBox(self, function(val, i) /*=>*/ { setValueInspector(val, i); node.triggerRender(); });
						
						_ext = "Node_Vector4";
						if(!has(attributes, "angle_display"))
							attributes.angle_display = QUARTERNION_DISPLAY.euler;
						break;
						
					case VALUE_DISPLAY.path_anchor :
						editWidget = new pathAnchorBox(function(val, i) /*=>*/ {return setValueInspector(val, i)}, unit);
						_ext = "Node_Path_Anchor";
						break;
						
					case VALUE_DISPLAY.number_array :
						editWidget = new numberArrayBox(function(val) /*=>*/ {return setValueInspector(val)});
						_ext = "Node_Number";
						break;
						
				}
				
				if(editWidget && has(editWidget, "setSlideInt")) editWidget.setSlideInt(type == VALUE_TYPE.integer);
				break;
				
			case VALUE_TYPE.boolean :	
				if(name == "Active") editWidget = new checkBoxActive(function() /*=>*/ {return setValueInspector(!animator.getValue())} );
				else				 editWidget = new checkBox(      function() /*=>*/ {return setValueInspector(!animator.getValue())} );
				
				key_inter = CURVE_TYPE.cut;
				_ext      = "Node_Boolean";
				break;
				
			case VALUE_TYPE.color :		
				switch(display_type) {
					case VALUE_DISPLAY._default :
						editWidget   = new buttonColor(function(_color) /*=>*/ {return setValueInspector(_color)});
						_ext         = "Node_Color";
						break;
						
					case VALUE_DISPLAY.palette :
						editWidget   = new buttonPalette(function(_color) /*=>*/ {return setValueInspector(_color)});
						_ext         = "Node_Palette";
						break;
				}
				break;
				
			case VALUE_TYPE.gradient :	
				editWidget   = new buttonGradient(function(gradient) /*=>*/ {return setValueInspector(gradient)});
				_ext = "Node_Gradient_Out";
				break;
				
			case VALUE_TYPE.path :		
				switch(display_type) {
					case VALUE_DISPLAY.path_array :
						editWidget = new pathArrayBox(self, display_data.filter, function(path) /*=>*/ {return setValueInspector(path)});
						break;
						
					case VALUE_DISPLAY.path_load :
						var _type = display_data[$ "type"] ?? "box";
						var _edFn = function(str) /*=>*/ { if(NOT_LOAD) check_directory_redirector(str); setValueInspector(str); };
						
						switch(_type) {
							case "box"  : editWidget = textBox_Text(_edFn);  break;
							case "area" : editWidget = textArea_Text(_edFn); break;
						}
						
						if(!is(node, Node_Global)) array_append(node.project.pathInputs, self);
						
						editWidget.align = fa_left;
						editWidget.setSideButton(button(function() /*=>*/ { 
							if(display_data.filter == "dir") {
								get_open_directory_compat(display_data.filter, undefined, function(_path) /*=>*/ {
									if(_path == "") return;
									if(NOT_LOAD) check_directory_redirector(_pathpath);
									return setValueInspector(_path);
								});
								
							} else {
								get_open_filename_compat(display_data.filter, "", undefined, undefined, function(_path) /*=>*/ {
									if(_path == "") return;
									if(NOT_LOAD) check_directory_redirector(_pathpath);
									return setValueInspector(_path);
								});
							}
							
						}).setIcon(THEME.button_path_icon, 0, COLORS._main_icon).setTooltip(__txt("Open Explorer") + "..."));
						
						editWidget.setFrontButton(button(function() /*=>*/ { 
							if(node.project.path == "") { log_warning("Value", "Save the current project first."); return; }
							
							var _pth = getValue();
							if(!file_exists(_pth)) return;
							
							var _nam = filename_name(_pth);
							var _dir = filename_dir(node.project.path);
							
							var _newpath = _dir + "/" + _nam;
							file_copy(_pth, _newpath);
							setValue("./" + _nam);
							
						}).setIcon(THEME.copy_20, 0, COLORS._main_icon).setTooltip(__txt("Copy to Project")));
						
						_ext = "Node_String";
						break;
						
					case VALUE_DISPLAY.path_save :
						var _type = display_data[$ "type"] ?? "box";
						var _edFn = function(str) /*=>*/ {return setValueInspector(str)};
						
						switch(_type) {
							case "box"  : editWidget = textBox_Text(_edFn);  break;
							case "area" : editWidget = textArea_Text(_edFn); break;
						}
						
						editWidget.align = fa_left;
						editWidget.setSideButton(button(function() { 
							var _dir  = "";
							var _path = "";
							
							if(has(display_data, "default_dir"))
								_dir = display_data.default_dir();
							
							if(_dir == "") _dir = PREFERENCES.dialog_path;
							
							if(display_data.filter == "dir") {
								get_open_directory_compat("", _dir, undefined, function(_path) /*=>*/ {
									if(_path == "") return noone;
									return setValueInspector(_path);		
								});
								
							} else {
								get_save_filename_compat(display_data.filter, "", "Save as", _dir, function(_path) /*=>*/ {
									if(_path == "") return noone;
									return setValueInspector(_path);
								});
							}
							
						}).setIcon(THEME.button_path_icon, 0, COLORS._main_icon).setTooltip(__txt("Open Explorer") + "..."));
						
						editWidget.setFrontButton(button(function() { 
							var project = node.project;
							if(project.path == "") {
								log_warning("Value", "Save the current project first.")
								return;
							}
							
							var _pth = getValue();
							var _nam = filename_name(_pth);
							var _dir = filename_dir(project.path);
							setValue("./" + _nam);
							
						}).setIcon(THEME.copy_20, 0, COLORS._main_icon).setTooltip(__txt("Make Relative")));
						
						_ext = "Node_String";
						break;
						
					default :
						editWidget = textBox_Text(function(str) /*=>*/ {return setValueInspector(str)});
						break;
				}
				break;
				
			case VALUE_TYPE.curve :		
				display_type = VALUE_DISPLAY.curve;
				editWidget  = new curveBox(function(_modified) /*=>*/ {return setValueInspector(_modified)});
				
				if(has(display_data, "update_edit")) editWidget.update_edit = display_data.update_edit;
				break;
				
			case VALUE_TYPE.text :		
				switch(display_type) {
					case VALUE_DISPLAY._default :
						editWidget = textArea_Text(function(str) /*=>*/ {return setValueInspector(str)});
						
						if(has(display_data, "collapsible")) editWidget.collapsible = display_data.collapsible;
						if(has(display_data, "collapsed"))   editWidget.collapsed   = display_data.collapsed;
						break;
						
					case VALUE_DISPLAY.text_box :
						editWidget   = textBox_Text(function(str) /*=>*/ {return setValueInspector(str)});
						break;
					
					case VALUE_DISPLAY.codeLUA :
						editWidget   = textArea_Text(function(str) /*=>*/ {return setValueInspector(str)});
						
						display_data.line_decorations = {};
						editWidget.font      = f_code;
						editWidget.format    = TEXT_AREA_FORMAT.codeLUA;
						editWidget.min_lines = 4;
						break;
						
					case VALUE_DISPLAY.codePCX :
						editWidget   = textArea_Text(function(str) /*=>*/ {return setValueInspector(str)});
						
						display_data.line_decorations = {};
						editWidget.font      = f_code;
						editWidget.format    = TEXT_AREA_FORMAT.codeLUA;
						editWidget.min_lines = 4;
						break;
						
					case VALUE_DISPLAY.codeHLSL:
						editWidget = textArea_Text(function(str) /*=>*/ {return setValueInspector(str)});
						
						display_data.line_decorations = {};
						
						editWidget.autocomplete_server	 = hlsl_autocomplete_server;
						editWidget.function_guide_server = hlsl_function_guide_server;
						editWidget.parser_server		 = hlsl_document_parser;
						editWidget.autocomplete_object	 = node;
						
						editWidget.font      = f_code;
						editWidget.format    = TEXT_AREA_FORMAT.codeHLSL;
						editWidget.min_lines = 4;
						break;
						
					case VALUE_DISPLAY.codeGLSL:
						editWidget = textArea_Text(function(str) /*=>*/ {return setValueInspector(str)});
						
						display_data.line_decorations = {};
						
						editWidget.autocomplete_server	 = glsl_autocomplete_server;
						editWidget.function_guide_server = glsl_function_guide_server;
						editWidget.parser_server		 = glsl_document_parser;
						editWidget.autocomplete_object	 = node;
						
						editWidget.font      = f_code;
						editWidget.format    = TEXT_AREA_FORMAT.codeGLSL;
						editWidget.min_lines = 4;
						break;
						
					case VALUE_DISPLAY.text_array :
						editWidget = new textArrayBox(function() /*=>*/ {return animator.values[0].value}, display_data.data, function() /*=>*/ {return node.doUpdate()});
						break;
						
					case VALUE_DISPLAY.enum_string :
						editWidget = new scrollBox(display_data.data, function(val) /*=>*/ {
							return setValueInspector(is_numeric(val)? display_data.data[val] : val)
						}).setStruct(display_data.display);
						
						if(has(display_data, "update_hover")) editWidget.update_hover = display_data.update_hover;
						if(has(display_data, "horizontal"))   editWidget.horizontal   = display_data.horizontal;
						if(has(display_data, "item_pad"))     editWidget.item_pad     = display_data.item_pad;
						if(has(display_data, "text_pad"))     editWidget.text_pad     = display_data.text_pad;
						if(has(display_data, "show_icon"))    editWidget.show_icon    = display_data.show_icon;
						
						rejectConnect();
						key_inter    = CURVE_TYPE.cut;
						break;
				}
				
				_ext = "Node_String";
				break;
			
			case VALUE_TYPE.font :
				editWidget = new fontScrollBox(function(val) /*=>*/ {return setValueInspector(val)});
				break;
				
			case VALUE_TYPE.d3Material :
				show_in_inspector = true;
				editWidget = new materialBox(function(ind) /*=>*/ { 
					var res = setValueInspector(ind); 
					node.triggerRender();
					return res;
				} );
				
				if(!has(display_data, "atlas")) display_data.atlas = true;
				_ext = "Node_Canvas_S";
				break;
				
			case VALUE_TYPE.surface :	
				show_in_inspector = true;
				editWidget = new surfaceBox(function(ind) /*=>*/ {return setValueInspector(ind)});
				
				if(!has(display_data, "atlas")) display_data.atlas = true;
				_ext = "Node_Canvas_S";
				break;
				
			case VALUE_TYPE.pathnode :    
				editWidget = new pathnodeBox(self); 
				_ext = ["Node_Path", "Node_Path_Shape"];
				break;
				
			case VALUE_TYPE.tileset :     editWidget = new tilesetBox(self);  _ext = "Node_Tile_Tileset"; break;
			case VALUE_TYPE.dynaSurface : editWidget = new surfaceDynaBox();                              break;
			case VALUE_TYPE.armature :    editWidget = new armatureBox(self);                             break;
			case VALUE_TYPE.mesh :        editWidget = new meshBox(self);                                 break;
			case VALUE_TYPE.pbBox :       editWidget = new pbBoxBox(self);                                break;
			case VALUE_TYPE.struct :      editWidget = new outputStructBox();                             break;
				
			case VALUE_TYPE.particle :    editWidget = new particleBox(self);                             break;
				
			default : editWidget = new outputBox(); break;
		}
		
		if(_ext != undefined && extract_node == "")
			extract_node = _ext;
			
		if(!is(editWidget, widget)) return;
		
		editWidgetRaw = editWidget;
		
		if(has(display_data, "tooltip"))      editWidget.setTooltip(     display_data.tooltip      );
		if(has(display_data, "side_button"))  editWidget.setSideButton(  display_data.side_button  );
		if(has(display_data, "front_button")) editWidget.setFrontButton( display_data.front_button );
		
		editWidget.display_data  = display_data;
		editWidget.attributes    = attributes;
		
		graphWidget    = undefined;
		timelineWidget = undefined;
		
		if(unitUse) editWidget.unit = unit;
		if(onInitWidget) onInitWidget();
		
	} 
	
	static setSideButton = function(b, s = false) { 
		var wid = getEditWidget();
		if(is(wid, widget)) wid.setSideButton(b, s); 
		return self; 
	} 
	
	static widgetBreakLine = function() { 
		var wid = getEditWidget();
		if(is(wid, widget)) 
			wid.always_break_line = true; 
		return self; 
	} 
	
	static setPieMenu = function() { array_push(node.pie_junctions, self); return self; }
	
	////- RENDER
	
	static isRendered = function() {
		if(type == VALUE_TYPE.node)	return true;
		if(value_from == noone)     return true;
		
		var controlNode = value_from.from? value_from.from : value_from.node;
		if(!controlNode.active)			  return true;
		if(!controlNode.isRenderActive()) return true;
		
		return controlNode.rendered;
	}
	
	static isActiveDynamic = function(useAnim = false) {
		INLINE
		if(value_from != noone) return false;
		if(node.instanceBase && !attributes.override_instance) return getInstance().isActiveDynamic();
		
		if(expUse) {
			if(!is_struct(expTree)) return false;
			var res = expTree.isDynamic();
			switch(res) {
				case EXPRESS_TREE_ANIM.none :		return false;
				case EXPRESS_TREE_ANIM.base_value : force_requeue = true; return false; // is_anim
				case EXPRESS_TREE_ANIM.animated :	force_requeue = true; return true;
			}
		}
		
		return useAnim && is_anim;
	}
	
	force_dynamic = true;
	__value_from  = noone;
	
	static resetDynamic = function() { 
		force_dynamic = false;
		__value_from  = value_from;	
		return self;
	}
	
	static isDynamic = function(_reset = true) { 
		if(force_dynamic)              { if(_reset) force_dynamic = false;      return true; }
		if(value_from != __value_from) { if(_reset) __value_from  = value_from; return true; }
		
		if(value_from != noone) return true;
		if(node.instanceBase && !attributes.override_instance) return getInstance().isDynamic();
		
		if(expUse) {
			if(!is_struct(expTree)) return false;
			var res = expTree.isDynamic();
			
			switch(res) {
				case EXPRESS_TREE_ANIM.none :		return false;
				case EXPRESS_TREE_ANIM.base_value : force_requeue = true; return is_anim;
				case EXPRESS_TREE_ANIM.animated :	force_requeue = true; return true;
			}
		}
		
		return is_anim;
	}
	
	////- CACHE
	
	static uncache = function() {
		use_cache = false;
		return self;
	}
	
	static resetCache = function() { cache_value[0] = false; }
	
	////- GET
	
	__tempValue = undefined;
	
	static valueProcess = function(_value, nodeFrom = undefined, applyUnit = true, arrIndex = 0) {
		var typeFrom = nodeFrom == undefined? VALUE_TYPE.any : nodeFrom.type;
		
		if(applyUnit && display_type == VALUE_DISPLAY.d3quarternion && attributes.angle_display == QUARTERNION_DISPLAY.euler)
			return quarternionFromEulerArray(_value);
		
		if(type == VALUE_TYPE.gradient && typeFrom == VALUE_TYPE.color) { // color compatibility [ color, palette, gradient ]
			if(is(_value, gradientObject)) return _value;
				
			if(is_array(_value)) {
				var amo  = array_length(_value);
				var grad = array_create(amo);
				
				for( var i = 0; i < amo; i++ )
					grad[i] = new gradientKey(i / amo, _value[i]);
					
				var g = new gradientObject();
				g.keys = grad;
				return g;
			} 
			
			return is_real(_value)? new gradientObject(_value) : new gradientObject(ca_black);
		}
	
		if(display_type == VALUE_DISPLAY.palette && !is_array(_value)) return [ _value ];
		
		if(display_type == VALUE_DISPLAY.area) {
			if(!is_undefined(nodeFrom)) {
				var surf     = nodeFrom.getDimension();
				var dispType = array_safe_get_fast(_value, 5, AREA_MODE.area);
				
				switch(dispType) {
					case AREA_MODE.area : 
						break;
					
					case AREA_MODE.padding : 
						var ww = unit.mode == VALUE_UNIT.reference? 1 : surf[0];
						var hh = unit.mode == VALUE_UNIT.reference? 1 : surf[1];
						
						var cx = (ww - _value[0] + _value[2]) / 2
						var cy = (_value[1] + hh - _value[3]) / 2;
						var sw = abs((ww - _value[0]) - _value[2]) / 2;
						var sh = abs(_value[1] - (hh - _value[3])) / 2;
						
						_value = [cx, cy, sw, sh, _value[4], _value[5]];
						break;
					
					case AREA_MODE.two_point : 
						var cx = (_value[0] + _value[2]) / 2
						var cy = (_value[1] + _value[3]) / 2;
						var sw = abs(_value[0] - _value[2]) / 2;
						var sh = abs(_value[1] - _value[3]) / 2;
					
						_value = [cx, cy, sw, sh, _value[4], _value[5]];
						break;
				}
			}
			
			return applyUnit? unit.apply(_value, arrIndex) : _value;
		}
		
		if(typeNumeric(typeFrom) && type == VALUE_TYPE.color) return _value;
		
		if(type == VALUE_TYPE.integer || type == VALUE_TYPE.float) {
			if(typeFrom == VALUE_TYPE.text) _value = toNumber(_value);
			
			_value = applyUnit? unit.apply(_value, arrIndex) : _value;
			if(validator != noone) _value = validator.validate(_value);
			
			return _value;
		}
		
		if(type == VALUE_TYPE.surface && connect_type == CONNECT_TYPE.input && !is_surface(_value) && def_val == USE_DEF)
			return DEF_SURFACE;
		
		return _value;
	}
	
	static getStaticValue = function() { INLINE return array_empty(animator.values)? 0 : animator.values[0].value; } 
	
	static getValue = function(_time = NODE_CURRENT_FRAME, applyUnit = true, arrIndex = 0, useCache = false, log = false) { 
		if(__tempValue != undefined) return __tempValue;
		
		if(type == VALUE_TYPE.trigger) return _getValue(_time, false, 0, false);
		
		if(useCache && use_cache) {
			var cache_hit = cache_value[0];
			cache_hit = cache_hit && !isActiveDynamic(_time) || cache_value[1] == _time;
			cache_hit = cache_hit && cache_value[2] != undefined;
			cache_hit = cache_hit && cache_value[3] == applyUnit;
			cache_hit = cache_hit && (unit.reference == noone || unit.mode == VALUE_UNIT.constant);
			
			if(cache_hit) return cache_value[2];
		}
		
		var val = _getValue(_time, applyUnit, arrIndex, log);
		
		if(!accept_array && array_get_depth(val) > def_depth) { 
			log_warning("Value", $"{name} does not accept array data.", noone, node); 
			return 0; 
		}
		
		if(useCache) {
			cache_value[0] = true;
			cache_value[1] = _time;
		}
		
		cache_value[2] = val;
		cache_value[3] = applyUnit;
		
		return val;
	}
	
	static _getValue = function(_time = NODE_CURRENT_FRAME, applyUnit = true, arrIndex = 0, log = false) {
		getValueRecursive(self.__curr_get_val, _time);
		var val = __curr_get_val[0];
		var nod = __curr_get_val[1]; 
		
		if(!is(nod, NodeValue)) return val;
		if(connect_type == CONNECT_TYPE.output) return val;
		
		return is_array_safe(val)? val : valueProcess(val, nod, applyUnit, arrIndex);
		
		// val = arrayBalance(val);
		// if(isArray(val) && array_length(val) < 1024) { // Process data
		// 	var _val = array_create(array_length(val));
		// 	for( var i = 0, n = array_length(val); i < n; i++ )
		// 		_val[i] = valueProcess(val[i], nod, applyUnit, arrIndex);
		// 	return _val;
		// }
		
		// return valueProcess(val, nod, applyUnit, arrIndex);
	}
	
	static getValueRecursive = function(arr = __curr_get_val, _time = NODE_CURRENT_FRAME) {
		if(value_from && value_from != self)
			value_from.getValueRecursive(arr, _time);
			
		else if(useInstance()) {
			getInstance().getValueRecursive(arr);
			arr[1] = self;
			return;
			
		} else {
			arr[0] = __getAnimValue(_time);
			arr[1] = self;
		}
		
		if(!expUse || expTree == noone || !expTree.validate()) return;
			
		if(global.EVALUATE_HEAD == self) { 
			log_warning("Value", $"Expression evaluation error : recursive call detected."); 
			return; 
		} 
		
		if(global.EVALUATE_HEAD == noone) {
			global.EVALUATE_HEAD = self;
			
			expContext = { 
				name :        name,
				node_name :   node.display_name,
				value :       arr[0],
				node_values : node.input_value_map,
			};
			
			var _exp_res = undefined;
			// print(expTree);
			
			try { 
				_exp_res = expTree.eval({
					project:      node.project,
					name :        name,
					node_name :   node.display_name,
					value :       arr[0],
					node_values : node.input_value_map,
				});
				
			} catch(e) {
				// log_warning("Value", e[$ "message"]    ?? "");
				// log_warning("Value", e[$ "stacktrace"] ?? "");
				log_warning("PCX", exception_print(e));
			}
			
			printIf(global.LOG_EXPRESSION, $">>>> Result = {_exp_res}");
			
			if(is_undefined(_exp_res)) {
				arr[@ 0] = 0;
				log_warning("Value", "Expression returns undefine values.");
				
			} else 
				arr[@ 0] = _exp_res;
		}
		
		global.EVALUATE_HEAD = noone;
	}
	
	static arrayBalance = function(val) {
		if(!is_array(def_val)) return val;
		if(isDynamicArray())   return val;
		if(isArray(val))       return val;
		if(!is_array(val))     return array_create(def_length, val);
		
		if(array_length(val) < def_length) {
			val = variable_clone(val, 1);
			array_resize(val, def_length);
		}
		
		return val;
	}
	
	static isTimelineVisible = function() { INLINE return is_anim && value_from == noone; }
	
	show_val      = [];
	show_val_curr = undefined;
	static showValue = function() {
		if(useInstance()) return getInstance().showValue();
		
		var val = 0;
		
		if(value_from != noone || expUse) 
			val = getValue(, false);
		
		else if(is_anim) {
			if(sep_axis) {
				var _anims = getAnimators();
				show_val   = array_verify(show_val, animVector);
				
				for( var i = 0, n = animVector; i < n; i++ )
					show_val[i] = _anims[i].getValue();
				val = show_val;
				
			} else
				val = animator.getValue();
			
		} else if(sep_axis) {
			var _anims = getAnimators();
			show_val   = array_verify(show_val, animVector);
			
			for( var i = 0, n = animVector; i < n; i++ )
				show_val[i] = array_empty(_anims[i].values)? 0 : _anims[i].values[0].value;
			val = show_val;
			
		} else 
			val = array_empty(animator.values)? 0 : animator.values[0].value;
		
		show_val_curr = val;
		return val;
	}
	
	static isDynamicArray = function() {
		if(dynamic_array) return true;
		
		switch(display_type) {
			case VALUE_DISPLAY.curve :
			case VALUE_DISPLAY.palette :
				return true;
		}
		
		return false;
	}
	
	static isArray = function(val) { return array_get_depth(val) > array_depth + type_array; }
	
	__is_array     = false;
	__array_length = -1;
	
	static __arrayLength = function(val = undefined) {
		val ??= getValue();
		
		var _vdp = array_depth + type_array;
		var _dep = array_get_depth(val);
		__is_array = _dep > 0;
		
		return _dep > _vdp? array_length(val) : -1;
	}
	
	static arrayLengthSimple = function(val = undefined) {
		val ??= getValue();
		
		__is_array = is_array(val);
		return __is_array? array_length(val) : -1;
	}
	
	arrayLength = __arrayLength;
	
	static requirementPass = function() /*=>*/ {return true};
	
	////- ANIMATOR
	
	static __getAnimValue = function(_time = NODE_CURRENT_FRAME) {
		var _anim  = animator;
		
		if(!is_anim) {
			if(sep_axis) {
				var _anims = getAnimators();
				var val = array_create(array_length(_anims));
				for( var i = 0, n = array_length(_anims); i < n; i++ )
					val[i] = _anims[i].values[0].value;
				return val;
			}
			
			if(array_empty(_anim.values)) return 0;
			
			return _anim.values[0].value;
		}
		
		if(sep_axis) {
			var _anims = getAnimators();
			var val = [];
			for( var i = 0, n = array_length(_anims); i < n; i++ )
				val[i] = _anims[i].getValue(_time);
			return val;
		} 
		
		return _anim.getValue(_time);
	}
	
	static lerpAnimSmooth = function(keys, rat) { 
		var from = keys[1];
		var to   = keys[2];
		
		__f = from.value;
		__t = to.value;
		var _af = array_safe_length(__f, -1);
		var _at = array_safe_length(__t, -1);
		
		if(to.ease_in_type == CURVE_TYPE.catmulrom || from.ease_out_type == CURVE_TYPE.catmulrom) {
			__k = keys;
			__i = rat;
			
			return array_create_ext(min(_af, _at), function(i) /*=>*/ 
				{return lerp_catmul(__k[0].value[i], __k[1].value[i], __k[2].value[i], __k[3].value[i], __i)}
			);
		}
		
		__i = KeyframeInterpolate(from, to, rat);
		
		if(_af ==  0 || _at ==  0) return 0;
		if(_af == -1 || _at == -1) return lerp(__f, __t, __i);
		
		return array_create_ext(min(_af, _at), function(i) /*=>*/ {return lerp(__f[i], __t[i], __i)});
	}
	
	////- SET
	
	static onValidate = undefined;
	
	static onSetValue = undefined;
	static setValue = function(_val = 0, record = true, time = NODE_CURRENT_FRAME, _update = true) { //// Set value
		set_default = false;
		
		if(unitUse && unit.mode == VALUE_UNIT.reference) _val = unit.convertFraction(_val, node.getDimension(node.preview_index));
		var _set = setValueDirect(_val, noone, record, time, _update);
		if(onSetValue != undefined) onSetValue(_val);
		
		return _set;
	}
	
	static overrideValue = function(_val) {
		animator.values = [];
		array_push(animator.values, new valueKey(0, _val, animator));
		
		if(sep_axis) {
			var _anims = getAnimators();
			for( var i = 0, n = animVector; i < n; i++ ) {
				_anims[i].values = [];
				array_push(_anims[i].values, new valueKey(0, array_safe_get_fast(_val, i), _anims[i]));
			}
		}
	}
	
	static setValueInspector = function(_val = 0, _index = noone, time = NODE_CURRENT_FRAME) { // This should be in panel_inspector not here. 
		INLINE
		var res = false;
		
		if(PANEL_INSPECTOR && PANEL_INSPECTOR.inspectGroup == 1) {
			var ind = index;
			for( var i = 0, n = array_length(PANEL_INSPECTOR.inspectings); i < n; i++ ) {
				var _node = PANEL_INSPECTOR.inspectings[i];
				var _in = array_safe_get_fast(_node.inputs, ind);
        		if(!is(_in, NodeValue)) continue;
        	
				var r = _in.setValueDirect(_val, _index, true, time);
				if(_node == node) res = r;
			}
			
		} else
			res = setValueDirect(_val, _index, true, time);
		
		if(onSetValue != undefined) onSetValue(_val);
		
		return res;
	}
	
	static setDefaultValue = function(v, i = noone) { 
		if(i == noone) def_val = v; 
		else array_safe_set(def_val, i, v);
		
		is_modified = true; 
		return self; 
	}
	
	#macro setValueForceUpdate -9
	static onSetValueDirect = undefined;
	static setValueDirect = function(val = 0, _index = noone, record = true, time = NODE_CURRENT_FRAME, _render = true) {
		is_modified   = true;
		force_dynamic = true;
		
		var _upd = updateOnSet;
		var _val = val;
		var _rec = record && record_value;
		
		if(_index == setValueForceUpdate) _upd = true;
		
		if(is_array(val) && _index >= 0) { // create vector array when setting 1 element to array.
			if(sep_axis) {} // TODO: implement vector array in separate axis mode.
			else {
				_val = animator.getValue(time);
				var _dep = array_get_depth(_val);
				
				// val = [1,2,3], index = 0;
				var _nlen = array_length(val);
				
				if(_dep == 0) { // scalar? already incorrect value
				    _val = array_create(_nlen);
				    for( var i = 0; i < _nlen; i++ ) {
				    	_val[i] = array_create(def_length, _val);
				    	_val[i][_index] = val[i];
				    }
				    
			    } else if(_dep == 1) { // create vector array
					var _nval = array_create(_nlen);
					
				    for( var i = 0; i < _nlen; i++ ) {
				    	_nval[i] = array_clone(_val);
				    	_nval[i][_index] = val[i];
				    }
				    
				    _val = _nval;
					
				} else if(_dep == 2) { // modify vector array
					var _olen = array_length(_val); // old length
					var _nval = array_create(max(_olen, _nlen));
					
					for( var i = 0; i < max(_olen, _nlen); i++ ) {
						var _oval = array_clone(_val[i % _olen]);
						_oval[_index] = val[i % _nlen];
						_nval[i] = _oval;
					}
					
					_val = _nval;
					
				} // else {} // too many dimension, just ignore
				
				_upd = animator.setValue(_val, _rec, time) || _upd;
			}
			
		} else if(sep_axis) {
			var _anims = getAnimators();
			if(_index < 0) {
				for( var i = 0, n = animVector; i < n; i++ )
					_upd = _anims[i].setValue(val[i], _rec, time) || _upd; 
			} else
				_upd = _anims[_index].setValue(val, _rec, time) || _upd;
				
		} else {
			if(_index >= 0) {
				_val = animator.getValue(time);
				_val = variable_clone(_val); 
				_val[_index] = val;
			}
			
			_upd = animator.setValue(_val, _rec, time) || _upd;
		}
		
		if(mouse_check_button_released(mb_any)) _upd = true; // huh??
		
		if(!_upd) return false;
		
		edited = true;
		
		if(index >= 0) {
			var _val = getValue(time);
			node.inputs_data[index]              = _val; // setInputData(index, _val);
			node.input_value_map[$ internalName] = _val; 
		}
		
		if(tags == VALUE_TAG.updateInTrigger || tags == VALUE_TAG.updateOutTrigger) return true;
		
		if(_render) { // This part used to have !NODE_IS_PLAYING
			if(is(node, Node_Global)) {
				RenderAll();
				
			} else {
				node.valueUpdate(index);
				node.triggerRender();
				node.clearCacheForward();
				
				if(is(from, Node)) {
					from.doUpdate();
					from.triggerRender();
				}
			}
		}
		
		if(!LOADING) node.project.setModified();
		cache_value[0] = false;
		
		if(validateValue && onValidate != undefined) onValidate();
		
		return true;
	}
	
	static getString = function() {
		var val = showValue();
		
		if(type == VALUE_TYPE.text) return val;
		return json_stringify(val);
	}
	
	static setString = function(str) {
		if(!editable || connect_type == CONNECT_TYPE.output) return;
		
		switch(type) {
			case VALUE_TYPE.text     : setValue(str); break;
			case VALUE_TYPE.surface  : setValue(str); break;
			
			case VALUE_TYPE.gradient : var _grad = new gradientObject().deserialize(str); setValueRaw(_grad); break;
				
			default : 
				try { 
					var _dat = json_parse(str);
					setValueRaw(_dat);
				} catch(e) {}
				break;
		}
		
	}
	
	static setValueRaw = function(_dat) { setValue(_dat); }
	
	////- CONNECT
	
	static rejectConnect = function() {
		auto_connect = false;
		return self;
	}
	
	static isConnectable = function(_valueFrom, checkRecur = true, _log = false) { 
		
		if(!is(_valueFrom, NodeValue)) {
			if(_log) log_warning("Value", $"LOAD: Cannot set node connection from {_valueFrom} to {name} of node {node.name}.",, node);
			return -1;
		}
		
		if(_valueFrom.type == VALUE_TYPE.pbBox && is(self, __NodeValue_Dimension)) 
			return 1;
		
		if(_valueFrom == value_from) {
			if(_log) log_warning("Value", "setFrom: Can't connect to itself");
			return -2;
		}
		
		if(_valueFrom == self) {
			if(_log) log_warning("Value", "setFrom: Self connection is not allowed.",, node);
			return -3;
		}
		
		if(!typeCompatible(_valueFrom.type, type)) { 
			if(_log) log_warning("Value", $"Connection error: Incompatible type {_valueFrom.type} to {type}",, node);
			return -4;
		}
		
		if(typeIncompatible(_valueFrom, self)) {
			if(_log) log_warning("Value", "Connection error: Incompatible type",, node);
			return -5;
		}
		
		if(connect_type_bitmask != undefined && ((1 << _valueFrom.type) & connect_type_bitmask) == 0) {
			if(_log) log_warning("Value", "Connection error: Incompatible type",, node);
			return -5;
		}
		
		if(connect_type == _valueFrom.connect_type) {
			if(_log) log_warning("Value", "setFrom: Connect type mismatch",, node);
			return -6;
		}
		
		if(checkRecur && _valueFrom.searchNodeBackward(node)) {
			if(_log) log_warning("Value", "setFrom: Cyclic connection not allowed.",, node);
			return -7;
		}
		
		if(LOADING || APPENDING) return 1;
		
		if(!accept_array && isArray(_valueFrom.getValue())) {
			log_warning("Value", $"Connection error: {name} does not support array input.",, node);
			return -8;
		}
			
		if(!accept_array && _valueFrom.type == VALUE_TYPE.surface && (type == VALUE_TYPE.integer || type == VALUE_TYPE.float) 
			&& display_type != VALUE_DISPLAY.vector) {
				
			if(_log) log_warning("Value", "setFrom: Array mismatch",, node);
			return -9;
		}
			
		return 1;
	} 
	
	static isConnectableStrict = function(_valueFrom) { return bool(value_bit(type) & value_bit(_valueFrom.type)); } 
	
	static triggerSetFrom = function() { node.valueUpdate(index); }
	
	onSetFrom = noone;
	static setFrom = function(_valueFrom, _update = true, checkRecur = true, log = false) { //// Set from
		if(is_dummy && dummy_get != noone) {
			var conn = isConnectable(_valueFrom, checkRecur, log);
			if(conn < 0) return conn;
			
			var _targ    = dummy_get(_valueFrom);
			dummy_target = _targ;
			UNDO_HOLDING = true;
			var _res     = _targ.setFrom(_valueFrom, _update, checkRecur, log);
			UNDO_HOLDING = false;
			
			recordAction(ACTION_TYPE.junction_connect, self, [ _targ, _valueFrom ]).setRef(node);
			return _res;
		}
		
		if(_valueFrom == noone) return removeFrom();
		var conn = isConnectable(_valueFrom, checkRecur, log);
		if(conn < 0) return conn;
		
		run_in(2, function() /*=>*/ { updateColor(getValue()); });
		
		if(setFrom_condition != -1 && !setFrom_condition(_valueFrom)) return -2;
		
		if(value_from != noone) array_remove(value_from.value_to, self);
		
		var _o = animator.getValue();
		recordAction(ACTION_TYPE.junction_connect, self, value_from).setRef(node);
		value_from = _valueFrom;
		
		array_push(_valueFrom.value_to, self);
		
		if(NOT_LOAD && node.inline_context == noone) {
			var _inCtx = _valueFrom.node.inline_context;
			if(_inCtx != noone && _inCtx.junctionIsInside(_valueFrom))
				_inCtx.addNode(node);
		}
		
		node.valueUpdate(index, _o);
		_valueFrom.node.resetRender(false);
		
		if(_update && connect_type == CONNECT_TYPE.input) {
			node.valueFromUpdate(index);
			node.triggerRender();
			node.clearCacheForward();
			
			if(PANEL_GRAPH) PANEL_GRAPH.connection_draw_update = true;
		}
		
		node.refreshNodeDisplay();
		_valueFrom.node.refreshNodeDisplay();
		
		cache_array[0] = false;
		cache_value[0] = false;
		
		if(NOT_LOAD && !CLONING) {
			draw_line_shift_x = 0;
			draw_line_shift_y = 0;
			node.project.setModified();
		}
		
		RenderPartialReorder();
		
		if(onSetFrom != noone)			onSetFrom(_valueFrom);
		if(_valueFrom.onSetTo != noone) _valueFrom.onSetTo(self);
		
		return true;
	}
	
	static getNodeFrom = function(_includePin = false) { 
		if(value_from == noone)  return noone;
		
		var _node = value_from.node;
		if(!_node.active)        return noone;
		if(_includePin || !is(_node, Node_Pin)) return _node;
		return _node.inputs[0].getNodeFrom(); 
	}
	
	static removeFrom = function(_remove_list = true) {
		run_in(2, function() /*=>*/ { updateColor(getValue()); });
		
		recordAction(ACTION_TYPE.junction_disconnect, self, value_from).setRef(node);
		if(_remove_list && value_from != noone)
			array_remove(value_from.value_to, self);
		value_from = noone;
		
		if(connect_type == CONNECT_TYPE.input)
			node.valueFromUpdate(index);
		node.clearCacheForward();
		node.refreshNodeDisplay();
		
		node.project.setModified();
		if(PANEL_GRAPH) PANEL_GRAPH.connection_draw_update = true;
						
		RenderAllReorder();
		
		return false;
	}
	
	static checkConnection = function(_remove_list = true) {
		if(value_from == noone) return;
		if(value_from.node.active) return;
		
		removeFrom(_remove_list);
	}
	
	static searchNodeBackward = function(_node) {
		if(node == _node) return true;
			
		if(NOT_LOAD && has(node, "__key") && has(_node, "__key") && node.__key == _node.__key)
			return true;
		
		for(var i = 0; i < array_length(node.inputs); i++) {
			var _in = node.inputs[i].value_from;
			if(_in && _in.searchNodeBackward(_node))
				return true;
		}
		return false;
	}
	
	static getJunctionTo = function() { return array_filter(value_to, function(v,_) /*=>*/ {return v.value_from == self && v.node.active}); }
	
	static hasJunctionFrom = function() /*=>*/ {return value_from != noone};
	static hasJunctionTo   = function() /*=>*/ {return array_length(getJunctionTo())};
	
	static removeTo = function() {
		var _jto = getJunctionTo();
		for( var i = 0, n = array_length(_jto); i < n; i++ )
			_jto[i].removeFrom();
	}
	
	////- DRAW
	
	static setColor = function(_color) { color = _color >= 0? color_real(_color) : _color; updateColor(); return self; }
	
	static updateColor = function(val = undefined) {
		draw_array = is_array(val);
		if(color == -1) {
			draw_bg = draw_array? value_color_bg_array(type) : value_color_bg(type);
			draw_fg = value_color(type);
			
		} else {
			draw_bg = draw_array? merge_color(color, colorMultiply(color, CDEF.main_dkgrey), 0.5) : value_color_bg(type);
			draw_fg = color;
		}
		
		color_display = type == VALUE_TYPE.action? #8fde5d : draw_fg;
	} updateColor();
	
	__preview_bbox = noone;
	static drawOverlayToggle = noone;
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my) { 
		if(attributes[$ "mapped"]) return -1;
		if(expUse) return -1;
		
		var argc = 7;
		__preview_bbox = node.__preview_bbox;
		
		switch(type) {
			case VALUE_TYPE.integer :
			case VALUE_TYPE.float :
				if(value_from != noone) return -1;
				switch(display_type) {
					case VALUE_DISPLAY.gradient_range :
						var _dim = argument[argc];
						
						if(mappedJunc.attributes.mapped)
							return preview_overlay_gradient_range(hover, active, _x, _y, _s, _mx, _my, _dim);
						break;
				}
				break;
				
			case VALUE_TYPE.pathnode :
				var _path   = getValue();
				var _params = argument[argc];
				
				if(has(_path, "drawOverlay")) 
					return _path.drawOverlay(hover, active, _x, _y, _s, _mx, _my, _params);
				break;
		}
		
		return -1;
	}
	
	static drawPreviewOverlay = function(_x, _y, _s, _panel = undefined) {
		var _raw = getValue();
		var _txt = _raw;
		
		var _sw = NPROJ_SURF_W * _s;
		var _sh = NPROJ_SURF_H * _s;
		var _x0 = _x;
		var _y0 = _y;
		var _x1 = _x + _sw;
		var _y1 = _y + _sh;
		
		var _bbox = new BBOX().fromPoints(_x0 + ui(32), _y0 + ui(32), _x1 - ui(32), _y1 - ui(32));
		if(_panel) {
			var pw = _panel.w;
			var ph = _panel.h;
			_bbox = new BBOX().fromPoints(ui(32), ui(32), pw - ui(32), ph - ui(32));
		}
		
		var _tc   = COLORS._main_icon_light;
		draw_set_text(f_sdf, fa_center, fa_center, _tc);
		
		switch(type) {
			case VALUE_TYPE.integer : 
			case VALUE_TYPE.float   : 
				// draw_clear(COLORS.panel_bg_clear_inner);
				if(display_type == VALUE_DISPLAY.matrix) {
					if(!is(_raw, Matrix)) return;
					var _siz = _raw.size;
					var _mw = _bbox.w / _siz[0];
					var _mh = _bbox.h / _siz[1];
					
					for( var i = 0; i < _siz[1]; i++ )
					for( var j = 0; j < _siz[0]; j++ ) {
						var _ind = i * _siz[0] + j;
						var _val = _raw.raw[_ind];
						
						var xx0 = _bbox.x0 + j * _mw;
						var xx1 = xx0 + _mw;
						var yy0 = _bbox.y0 + i * _mh;
						var yy1 = yy0 + _mh;
						
						draw_text_bbox(new BBOX().fromPoints(xx0, yy0, xx1, yy1), _val);
					}
					return;
				}
				
				if(display_type == VALUE_DISPLAY.vector) {
					if(array_empty(_raw)) return;
					
					var _d = array_get_depth(_raw);
					draw_set_color(COLORS._main_accent);
					draw_set_circle_precision(8);
					
					if(_d == 1) {
						var _px = _x + _raw[0] * _s;
						var _py = _y + _raw[1] * _s;
						draw_circle(_px, _py, ui(3), false);
						
					} else if(_d == 2) {
						for( var i = 0, n = array_length(_raw); i < n; i++ ) {
							var _p  = _raw[i];
							var _px = _x + _p[0] * _s;
							var _py = _y + _p[1] * _s;
							
							draw_circle(_px, _py, ui(3), false);
						}
					}
					return;
				}
				break;
			
			case VALUE_TYPE.boolean:
				// draw_clear(COLORS.panel_bg_clear_inner);
				if(is_array(_raw)) {
					_txt = [];
					for( var i = 0, n = array_length(_raw); i < n; i++ ) 
						_txt[i] = bool(_raw[i])? "True" : "False";
				} else 
					_txt = bool(_raw)? "True" : "False";
				break;
				
			case VALUE_TYPE.color:
				// draw_clear(COLORS.panel_bg_clear_inner);
				if(is_array(_raw)) {
					var _d = array_get_depth(_raw);
					if(_d == 1) {
						var _amo = array_length(_raw);
						var _x0  = _bbox.x0 - ui(32);
						var _x1  = _bbox.x1 + ui(32);
						var _y0  = _bbox.y0 - ui(32);
						var _y1  = _bbox.y1 + ui(32);
						var _w   = (_x1 - _x0) / _amo;
						
						for( var i = 0; i < _amo; i++ ) {
							draw_set_color(_raw[i]);
							draw_rectangle(_x0 + _w * i, _y0, _x0 + _w * (i + 1), _y1, false);
						}
					}
					return;
				} 
				
				draw_clear(_raw);
				
				if(colorBrightness(_raw) > .8) _tc = COLORS._main_icon_dark;
				_txt = $"#{colorToHex(_raw)}";
				break;
			
			case VALUE_TYPE.gradient:	
				// draw_clear(COLORS.panel_bg_clear_inner);
				if(is_array(_raw))
					return;
				
				if(is(_raw, gradientObject))
					_raw.draw(_x0, _y0, _x1 - _x0, _y1 - _y0);
				return;
				
			case VALUE_TYPE.path: 
			case VALUE_TYPE.curve: 
			case VALUE_TYPE.struct:
			case VALUE_TYPE.atlas:
			case VALUE_TYPE.audioBit:
			case VALUE_TYPE.font:
				return;
				
			case VALUE_TYPE.text: 
				// draw_clear(COLORS.panel_bg_clear_inner);
				break;
				
			default: return;
		}
		
		if(string_length(_txt) > 64) _txt = $"{string_copy(_txt, 1, 64)}...";
		draw_set_text(f_sdf, fa_center, fa_center, _tc);
		draw_text_bbox(_bbox, _txt);
	}
	
	static isHovering = function(_s, _dx, _dy, _mx, _my) { 
		hover_in_graph = point_in_rectangle(_mx, _my, x - _dx, y - _dy, x + _dx - 1, y + _dy - 1);
		return hover_in_graph;
	}
	
	static drawJunction = function(_s, _mx, _my, _aa = 1) { 
		var _hov = hover_in_graph || (draw_group_object != undefined && draw_group_object[3]);
		_s /= 2 * THEME_SCALE;
		
		var reqfail = required && !requirementPass();
		if(reqfail) __draw_sprite_ext(THEME.node_junction_selecting, 0, x, y, _s * 2, _s * 2, 0, COLORS._main_value_negative, .85);
		
		if(custom_icon != undefined) {
			var mirx = connect_type == CONNECT_TYPE.output? -1 : 1;
			__draw_sprite_ext(custom_icon, _hov, x, y, _s * mirx, _s, 0, c_white, _aa * (1 - is_dummy * .3));
			
		} else if(type == VALUE_TYPE.action) {
			__draw_sprite_ext(THEME.node_junction_inspector, _hov, x, y, _s, _s, 0, c_white, _aa);
			
		} else if(is_dummy) {
			if(ghost_hover == noone) 
				__draw_sprite_ext(THEME.node_junction_add, _hov, x, y, _s, _s, 0, c_white, _aa * (.5 + .5 * _hov));
			else {
				__draw_sprite_ext(THEME.node_junctions_bg,      ghost_hover.type, x, y, _s, _s, 0, ghost_hover.draw_bg, _aa);
				__draw_sprite_ext(THEME.node_junctions_outline, ghost_hover.type, x, y, _s, _s, 0, ghost_hover.draw_fg, _aa);
			}
			
			ghost_hover = noone;
			
		} else if(typeAny) {
			var _sig = getDrawSignature();
			
			     if(is_undefined(_sig)) drawJunctionType(type, x, y, _s, _mx, _my, _aa);
			else if(is_numeric(_sig))   drawJunctionType(_sig, x, y, _s, _mx, _my, _aa);
			else if(is_array(_sig)) {
				var _ox = 0;
				var _oy = 0;
				
				var jw = 20 * _s;
				var n  = array_length(_sig);
				
				for( var i = 0; i < n; i++ ) {
					drawJunctionType(_sig[i] ?? type, x + _ox, y + _oy, _s, _mx, _my, _aa);
					_ox += jw;
				}
			}
		} else 
			drawJunctionType(type, x, y, _s, _mx, _my, _aa);
		
		graph_selecting = false;
		
		if(drawValue) {
			var _val = string(getValue());
			draw_set_text(f_p3, fa_left, fa_center);
			
			var tw = string_width(_val) + 16;
			var th = string_height(_val) + 16;
			
			if(connect_type == CONNECT_TYPE.input) {
				var tx = x - 16 - 16 * _s;
				var ty = y;
				
				draw_set_halign(fa_right);
				draw_sprite_stretched_ext(THEME.textbox, 3, tx - tw - 8, ty - th / 2, tw, th, c_white, _aa);
				draw_sprite_stretched(    THEME.textbox, 1, tx - tw - 8, ty - th / 2, tw, th, c_white, _aa);
				draw_text_add(tx, ty, _val);
				
			} else {
				var tx = x + 16 + 16 * _s;
				var ty = y;
				
				draw_set_halign(fa_left);
				draw_sprite_stretched_ext(THEME.textbox, 3, tx - 8, ty - th / 2, tw, th, c_white, _aa);
				draw_sprite_stretched(    THEME.textbox, 1, tx - 8, ty - th / 2, tw, th, c_white, _aa);
				draw_text_add(tx, ty, _val);
					
			}
		}
		
	}
	
	static drawJunctionType = function(_type, _x, _y, _s, _mx, _my, _aa = 1) { 
		var _hov = hover_in_graph || (draw_group_object != undefined && draw_group_object[3]);
		
		var _cbg = draw_bg;
		var _cfg = custom_color ?? draw_fg;
		
		if(color == -1) {
			_cbg = draw_array? value_color_bg_array(_type) : value_color_bg(_type);
			_cfg = value_color(_type);
			
		} else {
			_cbg = draw_array? merge_color(color, colorMultiply(color, CDEF.main_dkgrey), 0.5) : value_color_bg(_type);
			_cfg = color;
		}
		
		if(draw_blend != -1) {
			_cbg = merge_color(draw_blend_color, _cbg, draw_blend);
			_cfg = merge_color(draw_blend_color, _cfg, draw_blend);
		}
		
		var _bgS = THEME.node_junctions_bg;
		var _fgS = _hov? THEME.node_junctions_outline_hover : THEME.node_junctions_outline;
		
		if(graph_selecting) 
			__draw_sprite_ext(THEME.node_junction_selecting, 0, _x, _y, _s*2, _s*2, 0, _cfg, _aa * .8);
		
		__draw_sprite_ext(_bgS, _type, _x, _y, _s, _s, 0, _cbg, _aa);
		gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_one);
		__draw_sprite_ext(_fgS, _type, _x, _y, _s, _s, 0, _cfg, _aa);
		gpu_set_blendmode(bm_normal);
		
		return 20 * _s;
	}
	
	static drawNameBG = function(_s) {
		var _p = THEME.node_junction_name_bg; 
		    // _p = THEME.box_r2_clr;
		var _f = node.attributes.show_preview? f_p2 : f_p3;
		draw_set_text(_f, fa_left, fa_center);
		
		var tw = string_width(name)  + 24;
		var th = string_height(name) + 12;
		
		if(type == VALUE_TYPE.action) {
			var tx = x;
			draw_sprite_stretched_ext(_p, 0, tx - tw / 2, y - th, tw, th, c_white, .75);
			
		} else if(connect_type == CONNECT_TYPE.input) {
			var tx = x - 12 * _s;
			draw_sprite_stretched_ext(_p, 0, tx - tw + 12, y - th / 2, tw, th, c_white, .75);
			
		} else {
			var tx = x + 12 * _s;
			draw_sprite_stretched_ext(_p, 0, tx - 12, y - th / 2, tw, th, c_white, .75);
		}
	}
	
	static drawName = function(_s, _mx, _my) {
		var _draw_hg = hover_in_graph || highlight_name;
		var _draw_cc = COLORS._main_text;
		var _draw_aa = .6 + _draw_hg * .4;
		highlight_name = false;
		
		var _f = node.attributes.show_preview? f_p2 : f_p3;
		draw_set_text(_f, fa_left, fa_center, _draw_cc, _draw_aa);
		
		if(type == VALUE_TYPE.action) {
			var tx = x;
			draw_set_text(_f, fa_center, fa_center, _draw_cc);
			draw_text_add(tx, y - (line_get_height() + 16) / 2, name);
			
		} else if(connect_type == CONNECT_TYPE.input) {
			var tx = x - 12 * _s;
			draw_set_halign(fa_right);
			draw_text_add(tx, y, name);
			
		} else {
			var tx = x + 12 * _s;
			draw_set_halign(fa_left);
			draw_text_add(tx, y, name);
			
		}
		
		draw_set_alpha(1);
	}
	
	static drawConnections = function(params = {}, _draw = true) {
		if(value_from == noone || !value_from.node.active || !isVisible()) return undefined;
		if(_draw) drawJuncConnection(value_from, self, params);
		
		return checkJuncConnection(value_from, self, params);
	}
	
	static drawConnectionMouse = function(params, _mx, _my, target = noone) {
		var ss = params.s;
		var aa = params.aa; // 1
		
		var drawCorner = type == VALUE_TYPE.action;
		if(target != noone)
			drawCorner |= target.type == VALUE_TYPE.action;
		
		var corner = node.project.graphConnection.line_corner * ss;
		var th     = max(1, node.project.graphConnection.line_width * ss);
		
		var sx = x;
		var sy = y;
		
		corner *= aa;
		th  *= aa;
		ss  *= aa;
		sx  *= aa;
		sy  *= aa;
		_mx *= aa;
		_my *= aa;
		
		var _fade = node.project.graphConnection.line_highlight_fade;
		var  col  = custom_color ?? merge_color(_fade, color_display, .5);
		draw_set_color(col);
		
		var _action = type == VALUE_TYPE.action;
		var _output = connect_type == CONNECT_TYPE.output;
		var _drawParam = {
			corner :     corner,
			fromextend : node.project.graphConnection.line_extend,
			toextend :   node.project.graphConnection.line_extend,
			fromIndex :  1,
			toIndex :    1,
			type :       LINE_STYLE.solid,
		}
		
		switch(node.project.graphConnection.type) {
			case 0 : 
				if(drawCorner) draw_line_width(sx, sy, _mx, _my, th); 
				else {
					if(_output) draw_line_connect(sx, sy, _mx, _my, ss, th, col, col, _drawParam);
					else		draw_line_connect(_mx, _my, sx, sy, ss, th, col, col, _drawParam);
				}
				break;
			
			case 1 : 
				if(drawCorner) {
					if(_action)	draw_line_curve_corner(_mx, _my, sx, sy, ss, th, col, col);
					else		draw_line_curve_corner(sx, sy, _mx, _my, ss, th, col, col);
				} else {
					if(_output) draw_line_curve_color(_mx, _my, sx, sy,,, ss, th, col, col);
					else		draw_line_curve_color(sx, sy, _mx, _my,,, ss, th, col, col);
				}
				break;
				
			case 2 : 
				if(drawCorner) {
					if(_action)	draw_line_elbow_corner(_mx, _my, sx, sy, ss, th, col, col, _drawParam);
					else		draw_line_elbow_corner(sx, sy, _mx, _my, ss, th, col, col, _drawParam);
				} else {
					if(_output)	draw_line_elbow_color(sx, sy, _mx, _my,,, ss, th, col, col, _drawParam);
					else		draw_line_elbow_color(_mx, _my, sx, sy,,, ss, th, col, col, _drawParam);
				}
				break;
				
			case 3 : 
				if(drawCorner) {
					if(_action)	draw_line_elbow_diag_corner(_mx, _my, sx, sy, ss, th, col, col, _drawParam);
					else		draw_line_elbow_diag_corner(sx, sy, _mx, _my, ss, th, col, col, _drawParam);
				} else {
					if(_output)	draw_line_elbow_diag_color(sx, sy, _mx, _my,,, ss, th, col, col, _drawParam);
					else		draw_line_elbow_diag_color(_mx, _my, sx, sy,,, ss, th, col, col, _drawParam);
				}
				break;
		}
		
		var _sprs = ss / 2 / THEME_SCALE;
		
		if(custom_icon != undefined) {
			__draw_sprite_ext(custom_icon, type, _mx, _my, _sprs, _sprs, 0, c_white, 1);
			return;
		}
		
		__draw_sprite_ext(THEME.node_junctions_bg,      type, _mx, _my, _sprs, _sprs, 0, draw_bg, 1);
		__draw_sprite_ext(THEME.node_junctions_outline, type, _mx, _my, _sprs, _sprs, 0, draw_fg, 1);
	}
	
	////- EXPRESSION
	
	static setUseExpression = function(useExp) {
		INLINE
		
		if(expUse == useExp) return;
		expUse = useExp;
		node.triggerRender();
	}
	
	static setExpression = function(_expression) {
		INLINE
		
		expUse = true;
		expression = _expression;
		expressionUpdate();
	}
	
	static expressionUpdate = function() {
		expTree = evaluateFunctionList(expression);
		resetCache();
		node.triggerRender();
	}
	
	////- SERIALIZE
	
	static serialize = function(scale = false, preset = false) {
		var _map = {};
		
		if(visible != visible_def) _map.v = real(visible);
		if(visible_manual != 0)    _map.visible_manual = visible_manual;
		if(color != -1)            _map.color          = color;
		if(drawValue)              _map.drawValue      = drawValue;
		
		if(name_custom) { _map.name = name; _map.name_custom = name_custom; }
		if(connect_type == CONNECT_TYPE.output) return _map;
		
		if(inspector_timeline)          _map.insp_tm    = inspector_timeline;
		if(on_end != KEYFRAME_END.hold) _map.on_end		= on_end;
		if(loop_range != -1)            _map.loop_range	= loop_range;
		if(sep_axis)                    _map.sep_axis	= sep_axis;
		if(favorited)                   _map.favorited	= favorited;
		
		if(draw_line_shift_x !=  0)     _map.shift_x = draw_line_shift_x;
		if(draw_line_shift_y !=  0)     _map.shift_y = draw_line_shift_y;
		if(draw_line_shift_e != -1)     _map.shift_e = draw_line_shift_e;
		if(is_modified)                 _map.m = 1;
		
		if(!preset && value_from) {
			_map.from_node  = value_from.node.node_id;
			_map.from_index = value_from.index;
			_map.from_tag   = value_from.tags;
		}
		
		if(expUse)           _map.global_use = expUse;
		if(expression != "") _map.global_key = expression;
		if(is_anim)          _map.anim       = is_anim;
		if(ign_array)        _map.ign_array  = ign_array;
		
		_map.curveMode = curveMode;
		_map.def_val   = def_val;
		_map.unit      = unit.mode;
		_map.r         = animator.serialize(scale);
		_map.scoll     = sectionCollapse;
		
		if(sep_axis && animVector) {
			var _anims = getAnimators();
			var _animm = array_create(animVector);
			
			for( var i = 0; i < animVector; i++ )
				_animm[i] = _anims[i].serialize(scale);
				
			_map.animators    = _animm;
		}
		
		if(bypass_use)        _map.bypass       = bypass_use;
		if(extendFactor != 1) _map.extendFactor = extendFactor;
		
		#region attributes
			attri = variable_clone(attributes);
			if(struct_try_get(attri, "mapped") == 0)                   struct_remove(attri, "mapped");
			if(struct_try_get(attri, "timeline_hide") == false)        struct_remove(attri, "timeline_hide");
			
			if(SERIALIZE_STRIP) {
				struct_remove(attri, "show_graph");
				struct_remove(attri, "show_graphs");
				struct_remove(attri, "graph_h");
				struct_remove(attri, "graph_range");
				struct_remove(attri, "graph_rauto");
				
			} else {
				if(struct_try_get(attri, "show_graph") == false)           struct_remove(attri, "show_graph");
				if(struct_try_get(attri, "graph_h") == 96)                 struct_remove(attri, "graph_h");
				if(struct_try_get(attri, "graph_rauto") == true)           struct_remove(attri, "graph_rauto");
			}
			
			if(struct_names_count(attri)) _map.attri = attri;
		#endregion
		
		// if(is(self, __NodeValue_Dimension)) print("Par Serialize", _map.attri.use_project_dimension, _map.r)
		postSerialize(_map);
		
		return _map;
	}
	
	static postSerialize = function(_map) {}
	
	static applyDeserialize = function(_map, scale = false, preset = false) {
		force_dynamic = true;
		if(_map == undefined) return;
		if(_map == noone)     return;
		if(!is_struct(_map))  return;
		
		// if(is(self, __NodeValue_Dimension)) print("Par Deserialize", _map.attri.use_project_dimension, _map.r)
		
		if(!preset) {
			visible = visible_def;
			visible = _map[$ "v"]       ?? visible;
			visible = _map[$ "visible"] ?? visible;
			
			visible_manual = _map[$ "visible_manual"] ?? 0;
			color   	   = _map[$ "color"] ?? -1;
		}
		
		inspector_timeline = _map[$ "insp_tm"] ?? inspector_timeline;
		drawValue          = _map[$ "drawValue"] ?? drawValue;
		
		if(has(_map, "global_name")) {
			name_custom = true;
			name = _map[$ "global_name"];
			
		} else {
			name_custom = _map[$ "name_custom"]   ?? false;
			if(name_custom) name = _map[$ "name"] ?? name;
		}
		
		if(connect_type == CONNECT_TYPE.output) return;
		
		on_end     = _map[$ "on_end"]     ?? on_end;
		loop_range = _map[$ "loop_range"] ?? loop_range;
		ign_array  = _map[$ "ign_array"]  ?? ign_array;
		
		expUse     = _map[$ "global_use"] ?? false;
		expression = _map[$ "global_key"] ?? "";
		expTree    = expression == ""? noone : evaluateFunctionList(expression); 
		
		curveMode  = _map[$ "curveMode"]  ?? curveMode;
		if(has(_map, "def_val") && _map.def_val != noone) {
			if(array_safe_length(def_val) == array_safe_length(_map.def_val)) // some older version store empty array or scalar for array value
				def_val = _map.def_val;
		}
		
		sep_axis   = _map[$ "sep_axis"]   ?? sep_axis;
		favorited  = _map[$ "favorited"]  ?? favorited;
		if(has(_map, "anim")) setAnim(_map[$ "anim"]);
		
		draw_line_shift_x = _map[$ "shift_x"] ?? draw_line_shift_x;
		draw_line_shift_y = _map[$ "shift_y"] ?? draw_line_shift_y;
		draw_line_shift_e = _map[$ "shift_e"] ?? draw_line_shift_e;
		sectionCollapse   = _map[$ "scoll"]   ?? sectionCollapse;
		
		if(has(_map, "attri"))  struct_append(attributes, _map.attri);
		
		if(!preset) {
			con_node  = _map[$ "from_node"]  ?? -1;
			con_index = _map[$ "from_index"] ?? -1;
			con_tag   = _map[$ "from_tag"]   ?? VALUE_TAG.none;
		}
		
		if(has(_map, "m"))           is_modified = bool(_map.m);
		if(has(_map, "is_modified")) is_modified = bool(_map.is_modified);
		if(!is_modified && def_preset) 
			node.project.addError($"{toStringS()}: modified default.", self).setSpr(THEME.icon_default);
		
		if(has(_map, "raw_value"))   animator.deserialize(_map[$ "raw_value"], scale);
		if(has(_map, "r"))           animator.deserialize(_map[$ "r"],         scale);
		if(is_anim) animator.updateKeyMap();
		
		if(con_node != -1) unit.mode = def_unit;
		if(unitUse) {
			var _err = "";
			
			if(!has(_map, "unit") && is_modified) {
				_map[$ "unit"] = 0;
				_err = "unit unset.";
				
			} else if(!is_modified && _map[$ "unit"] != def_unit)
				_err = "unit mismatch.";
			
			if(_err != "") node.project.addError($"{toStringS()}: {_err}", self).setSpr(THEME.unit_ref).setFix(
				button(function() /*=>*/ { unit.mode = !unit.mode; node.triggerRender(); })
					.setIcon(THEME.gear).iconPad().setBaseSprite(THEME.button_hide_fill)
					.setTooltip(__txt("Switch Unit"))
			);
		}
		
		unit.mode = _map[$ "unit"] ?? unit.mode;
		
		setBypass(_map[$ "bypass"] ?? false);
		extendFactor = _map[$ "extendFactor"] ?? 1;
		
		if(sep_axis && has(_map, "animators")) {
			var _anims = getAnimators();
			var _animm = _map.animators;
			var amo    = min(array_length(_animm), animVector);
			
			for( var i = 0; i < amo; i++ ) {
				_anims[i].deserialize(_animm[i], scale);
				if(is_anim) _anims[i].updateKeyMap();
			}
		}
		
		if(index >= 0) {
			node.inputs_data[index]              = def_val;
			node.input_value_map[$ internalName] = def_val;
		}
		
		if(migrationVersion != undefined && LOADING_VERSION < migrationVersion) {
			var _nod = ALL_NODES[$ instanceof(node)];
			var _spr = _nod? _nod.spr : noone;
			var _txt = migrationNote == undefined? __txt("code changed") : migrationNote;
			node.project.addError($"{toStringS()}: {_txt}", self).setSpr(_spr);
		}
		
		postApplyDeserialize(_map);
		attributeApply();
		
		if(validateValue && onValidate != undefined) onValidate();
	}
	
	static postApplyDeserialize = function(_map) {}
	
	static attributeApply = function() {
		if(has(attributes, "mapped") && attributes.mapped) 
			mappableStep();
	}
	
	static connect = function(log = false, _nodeGroup = undefined) {
		if(con_node  == -1) return true;
		if(con_index == -1 && con_tag == VALUE_TAG.none) return true;
		
		var _nodeid = con_node;
		if(APPENDING) {
			_nodeid = GetAppendID(con_node);
			
			if(_nodeid == noone || !ds_map_exists(node.project.nodeMap, _nodeid)) {
				// var txt = $"Node connect error : Node ID {_nodeid} not found.";
				// log_warning("APPEND", $"[Connect] {txt}", node);
				return true;
			}
		}
		
		if(!ds_map_exists(node.project.nodeMap, _nodeid)) {
			var txt = $"Node connect error : Node ID {_nodeid} not found.";
			log_warning("LOAD", $"[Connect] {txt}", node);
			return false;
		}
		
		var _nd = node.project.nodeMap[? _nodeid];
		var _ol = array_length(_nd.outputs);
		
		if(_nd.group != node.group) return true;
		if(_nodeGroup != undefined && !has(_nodeGroup, _nodeid)) return true;
		
		// if(log) log_warning("LOAD", $"    [Connect] Connecting {node.name} to {_nd.name}", node);
		
		var _from = _nd.getOutputIndex(con_index, con_tag);
		if(_from == noone) {
			log_warning("LOAD", $"[Connect] Connection conflict {node.name} to {_nd.name} : Output not exist [{con_index}].", node);
			return false;
		}
		
		var _set = setFrom(_from, false, true, log);
		if(_set) return true;
		
			 if(_set == -1) log_warning("LOAD", $"[Connect] Connection conflict {node.name} to {_nd.name} : Not connectable.",        node);
		else if(_set == -2) log_warning("LOAD", $"[Connect] Connection conflict {node.name} to {_nd.name} : Condition not met.",      node); 
		else                log_warning("LOAD", $"[Connect] Connection conflict {node.name} to {_nd.name} : General failure {_set}.", node);
		
		return false;
	}
	
	////- ACTION
	
	static animationCurrentKey = function() {
		var _anim = animator;
		for( var i = 0, n = array_length(_anim.values); i < n; i++ ) {
			if(_anim.values[i].time == NODE_CURRENT_FRAME) 
				return _anim.values[i];
		}
		
		return undefined;
	}
	
	static animationToggleKey = function() {
		var _anim = animator;
		var _remv = false;
		
		for( var i = 0, n = array_length(_anim.values); i < n; i++ ) {
			var _key = _anim.values[i];
			
			if(_key.time == NODE_CURRENT_FRAME) {
				_anim.removeKey(_key);
				return;
			}
		}
		
		_anim.setValue(showValue(), true, GLOBAL_CURRENT_FRAME);
	}
	
	static animationGotoBefore = function() {
		var _anim = animator;
		var _t = -1;
		for( var i = 0, n = array_length(_anim.values); i < n; i++ ) {
			var _key = _anim.values[i];
			if(_key.time < NODE_CURRENT_FRAME)
				_t = _key.time;
		}
		
		if(_t > -1) PROJECT.animator.setFrame(_t);
	}
	
	static animationGotoAfter = function() {
		var _anim = animator;
		for( var i = 0, n = array_length(_anim.values); i < n; i++ ) {
			var _key = _anim.values[i];
			if(_key.time > NODE_CURRENT_FRAME) {
				PROJECT.animator.setFrame(_key.time);
				break;
			}
		}
	}
	
	////- MISC
	
	static globalExtractable = function() { return array_exists(global.GLOBALVAR_TYPES, type) && struct_find_key(global.GLOBALVAR_DISPLAY_MAP, display_type) != undefined; }
	
	static extractGlobal = function() {
		if(!globalExtractable()) return noone;
		
		var _key = $"{node.getDisplayName()}_{name}";
		    _key = string_to_var(_key);
		var _glb = node.project.globalNode;
		
		if(_glb.inputExist(_key))
			_key += string(array_length(_glb.inputs)); 
			
		var _newVal = _glb.createValue();
		
		_newVal.name = _key;
		_newVal.setType(type);
		_newVal.setDisplay(display_type, display_data);
		_newVal.editor.updateType();
		_newVal.setValue(getValue());
		_glb.step();
		
		if(!expUse) setExpression(_key);
		
		return _newVal;
	}
	
	static setExtractNode = function(e) /*=>*/ { extract_node = e; return self; }
	static extractNode = function(_type = extract_node, _x = undefined, _y = undefined) {
		if(is_array(_type)) _type = _type[0];
		if(_type == "") return noone;
		
		var ext = nodeBuild(_type, _x ?? node.x, _y ?? node.y);
		    ext.skipDefault();
		    
		if(_x == undefined) ext.x -= ext.w + 32;
		
		for( var i = 0; i < array_length(ext.outputs); i++ )
			if(setFrom(ext.outputs[i])) break;
		
		var len = 2;
		switch(_type) {
			case "Node_Padding_Data" : 
			case "Node_Vector4" : len++;
			case "Node_Vector3" : len++;
			case "Node_Vector2" : 
				for( var j = 0; j < len; j++ ) {
					var _in = ext.inputs[j];
					_in.setAnim(is_anim);
					_in.animator.values = [];
				}
				
				for( var i = 0, n = array_length(animator.values); i < n; i++ ) {
					var _arrVal = animator.values[i];
					
					for( var j = 0; j < len; j++ ) {
						var _in   = ext.inputs[j];
						var _kf   = _arrVal.clone(_in.animator);
						
						var _oval = _kf.value;
						var _d    = array_get_depth(_oval);
						
						if(_d == 2) {
							var _olen = array_length(_oval);
							var _nval = array_create(_olen);
							for( var k = 0; k < _olen; k++ ) 
								_nval[k] = _oval[k][j];
							
							_kf.value = _nval;
							
						} else 
							_kf.value = _oval[j];
						
						array_push(_in.animator.values, _kf);
					}
				}
				break;
				
			case "Node_Matrix" : 
				var _in = ext.inputs[1];
				_in.setAnim(is_anim);
				_in.animator.values = [];
				
				for( var i = 0, n = array_length(animator.values); i < n; i++ ) {
					var _vl = animator.values[i];
					var _kf = _vl.clone(_in.animator);
					_kf.value = _kf.value.clone();
					
					array_push(_in.animator.values, _kf);
				}
				break;
			
			case "Node_Path" : 
				if(type == VALUE_TYPE.pathnode) break;
				
				var _amo  = array_length(animator.values);
				var _anim = _amo > 1;
				ext.inputs[0].setAnim(_anim);
				
				for( var i = 0; i < _amo; i++ ) {
					var _key = animator.values[i];
					var _val = _key.value;
					    _val = unit.apply(_val);
					
					ext.createNewInput(array_length(ext.inputs), _val[0], _val[1]);
					
					if(_anim) {
						var _v = i / (_amo - 1);
						var _t = _key.time;
						ext.inputs[0].animator.setValue(_v, false, _t);
					}
				}
				
				unit.setMode(VALUE_UNIT.constant);
				setAnim(false);
				break;
			
			default :
				var _in = undefined;
				for( var i = 0, n = array_length(ext.inputs); i < n; i++ )
					if(ext.inputs[i].type == type) { _in = ext.inputs[i]; break; }
					
				if(_in == undefined) break;
				_in.setAnim(is_anim);
				_in.animator.values = [];
				
				for( var i = 0, n = array_length(animator.values); i < n; i++ ) {
					var _vl = animator.values[i];
					var _kf = _vl.clone(_in.animator);
					array_push(_in.animator.values, _kf);
				}
				break;
		}
		
		ext.triggerRender();
	}
	
	static setQuickAnim = function(_qanim) {
		var currValue = getValue();
		
		setAnim(true);
		animator.values = [];
		for( var i = 0, n = array_length(_qanim); i < n; i++ ) {
			var a = _qanim[i];
			var t,v;
			
			if(a == noone) a = [noone, noone];
			
			t = NODE_CURRENT_FRAME;
			v = currValue;
			
			if(a[0] != noone) t = is_method(a[0])? a[0](t) : a[0] * (GLOBAL_TOTAL_FRAMES - 1);
			if(a[1] != noone) v = is_method(a[1])? a[1](v) : a[1];
			
			animator.values[i] = new valueKey(t, v, animator);
		}
		
		animator.recalculateKeys();
		node.triggerRender();
	}
	
	static dragValue = function() {
		if(drop_key == "None") return;
		
		DRAGGING = { 
			type: drop_key, 
			data: showValue(),
		}
		
		if(type == VALUE_TYPE.path) {
			DRAGGING.data = new FileObject(DRAGGING.data);
			DRAGGING.data.getSpr();
		}
		
		if(connect_type == CONNECT_TYPE.input)
			DRAGGING.from = self;
	}
	
	static destroy = function() {
		if(error_notification != noone) ds_list_remove(ERRORS, error_notification);
	}
	
	static restore   = function() {
		if(error_notification != noone) ds_list_add(ERRORS, error_notification);
	}
	
	static cleanUp = function() {
		var wid = getEditWidget();
		if(wid) wid.free();
		
		if(mapWidget)    mapWidget.free();
		if(express_edit) express_edit.free();
		
		if(bypass_junc) { bypass_junc.cleanUp(); delete bypass_junc; }
		
		if(error_notification != noone) ds_list_remove(ERRORS, error_notification);
	}
		
	static toString  = function() /*=>*/ {return (connect_type == CONNECT_TYPE.input? "Input" : "Output") + $" junction {index} of [{name}]: {node}"};
	static toStringS = function() /*=>*/ {return $"{node.name} > {name}"}
	
	static clone = function(_node) {
		var _n = new NodeValue(name, _node, connect, type, def_val, tooltip);
		    _n.setDisplay(display_type, display_data);
		return _n;
	}
	
	static setData = function(_value) {
		if(_value.type != type) return;
		
		setAnim(_value.is_anim);
		animator.setData(_value.animator);
		
		return self;
	}
	
}

#region FUNCTIONS
	function checkJuncConnection(from, to, params) {
		if(from == noone || to == noone)          return undefined;
		if(!params.active || !PANEL_GRAPH.pHOVER) return undefined;
		
		to.draw_line_shift_hover = false;
		
		var sett = params.setting;
		var _s   = params.s;
		var mx   = params.mx;
		var my   = params.my;
		
		var jx  =   to.x, jy  =   to.y;
		var frx = from.x, fry = from.y;
		
		if(params.minx != 0 && params.maxx != 0) {
			if((jx < params.minx && frx < params.minx) || (jx > params.maxx && frx > params.maxx) || 
			   (jy < params.miny && fry < params.miny) || (jy > params.maxy && fry > params.maxy)) return undefined;
		}
	
		var shx = to.draw_line_shift_x * _s;
		var shy = to.draw_line_shift_y * _s;
		
		var cx  = round((frx + jx) / 2 + shx);
		var cy  = round((fry + jy) / 2 + shy);
		var th  = max(1, sett.line_width * _s);
		var hovDist = max(th * 2, 12);
		
		var _fin = from.draw_line_shift_e > -1? from.draw_line_shift_e : from.drawLineIndex;
		var _tin = to.draw_line_shift_e   > -1? to.draw_line_shift_e   : to.drawLineIndex;
		
		var _x0 = min(jx, cx, frx) - hovDist - max(_fin, _tin) * sett.line_extend;
		var _y0 = min(jy, cy, fry) - hovDist;
		
		var _x1 = max(jx, cx, frx) + hovDist + max(_fin, _tin) * sett.line_extend;
		var _y1 = max(jy, cy, fry) + hovDist;
		
		var downDirection = to.type == VALUE_TYPE.action || from.type == VALUE_TYPE.action;
		var _loop   = params[$ "loop"] ?? false;
		var _chNode = params[$ "checkNode"] ?? noone;
		var _hPoint = [ 0, 0 ];
		
		if(_chNode == noone && !point_in_rectangle(mx, my, _x0, _y0, _x1, _y1)) return undefined;
		
		if(_loop || from.node == to.node) {
			point_to_line_feedback(mx, my, jx, jy, frx, fry, _s, _hPoint);
			
		} else {
			var exF = from.extendFactor * sett.line_extend;
			var exT = to.extendFactor   * sett.line_extend;
			
			switch(sett.type) { 
				case 0 : 
					if(downDirection) point_to_line(mx, my, jx, jy, frx, fry, _hPoint);
					else point_to_linear_connection(mx, my, frx, fry, jx, jy, _s, exF, exT, _hPoint);
					break;
					
				case 1 : 
					if(downDirection) point_to_curve_corner(mx, my, jx, jy, frx, fry, _s, _hPoint);
					else point_to_curve(mx, my, jx, jy, frx, fry, cx, cy, _s, _hPoint);
					break;
					
				case 2 : 
					if(downDirection) point_to_elbow_corner(mx, my, frx, fry, jx, jy, _hPoint);
					else point_to_elbow(mx, my, frx, fry, jx, jy, cx, cy, _s, _hPoint);
					break;
					
				case 3 :
					if(downDirection) point_to_elbow_diag_corner(mx, my, frx, fry, jx, jy, _hPoint);
					else point_to_elbow_diag(mx, my, frx, fry, jx, jy, cx, cy, _s, exF, exT, _fin, _tin, _hPoint);
					break;
					
				default : return undefined;
					
			}
		} 
		
		var hover;
		if(_chNode == noone) {
			var _dx = _hPoint[0] - mx;
			var _dy = _hPoint[1] - my;
			hover = _dx * _dx + _dy * _dy < hovDist * hovDist;
			
		} else
			hover = _chNode.pointIn(params.x, params.y, _hPoint[0], _hPoint[1], params.s);
		
		if(PANEL_GRAPH.value_focus == noone) to.draw_line_shift_hover = hover;
		return hover? [ self, _hPoint ] : undefined;
	}
	
	function drawJuncConnection(from, to, params, _hover = 0) {
		if(from == noone || to == noone) return noone;
		
		static drawParam = {
			fromextend : 0,
			toextend :   0,
			fromIndex :  0,
			toIndex :    0,
			corner :     0,
			type :       0,
		}
		
		var sett = params.setting;
		var high = params.highlight;
		var bg   = params.bg;
		var aa   = params.aa;
		
		var _s	= params.s;
		var jx  =   to.x, jy  =   to.y;
		var frx = from.x, fry = from.y;
		
		if(params.minx != 0 && params.maxx != 0) {
			if((jx < params.minx && frx < params.minx) || (jx > params.maxx && frx > params.maxx) || 
			   (jy < params.miny && fry < params.miny) || (jy > params.maxy && fry > params.maxy)) return noone;
		}
		
		var shx = to.draw_line_shift_x * _s;
		var shy = to.draw_line_shift_y * _s;
		var cx  = round((frx + jx) / 2 + shx);
		var cy  = round((fry + jy) / 2 + shy);
		var th  = max(1, sett.line_width * _s) * (1 + _hover);
		
		#region draw parameters	
			var corner = sett.line_corner * _s;
			
			var ty = LINE_STYLE.solid;
			if(to.type == VALUE_TYPE.node || struct_try_get(params, "dashed"))
				ty = LINE_STYLE.dashed;
			
			var c0, c1;
			var _selc = to.node.branch_drawing && from.node.branch_drawing;
			
			if(high) {
				var _fade = sett.line_highlight_fade;
				var _colr = _selc? 1 : _fade;
				
				c0 = merge_color(bg, from.custom_color ?? from.color_display, _colr);
				c1 = to.typeAny? c0 : merge_color(bg, to.custom_color ?? to.color_display, _colr);
				
				to.draw_blend_color = bg;
				to.draw_blend       = _colr;
				from.draw_blend     = max(from.draw_blend, _colr);
				
			} else {
				c0 = from.custom_color ?? from.color_display;
				c1 = to.typeAny? c0 : (to.custom_color ?? to.color_display);
				
				to.draw_blend_color = bg;
				to.draw_blend       = -1;
			}
		#endregion
			
		var ss  = _s * aa;
		jx  *= aa;
		jy  *= aa;
		frx *= aa;
		fry *= aa;
		cx  *= aa;
		cy  *= aa;
		corner *= aa;
		th = max(1, round(th * aa));
		
		var _loop = params[$ "loop"] ?? false;
		if(_loop) { draw_line_feedback(jx, jy, frx, fry, th, c1, c0, ss); return; }
		
		var down = to.type == VALUE_TYPE.action || from.type == VALUE_TYPE.action;
		drawParam.fromextend = from.extendFactor * sett.line_extend;
		drawParam.toextend   = to.extendFactor   * sett.line_extend;
		drawParam.fromIndex  = from.draw_line_shift_e > -1? from.draw_line_shift_e : from.drawLineIndex;
		drawParam.toIndex    = to.draw_line_shift_e   > -1? to.draw_line_shift_e   : to.drawLineIndex;
		drawParam.corner     = corner;
		drawParam.type       = ty;
		
		switch(sett.type) { 
			case 0 : 
				if(down) draw_line_width_color(jx, jy, frx, fry, th, c0, c1);
				else     draw_line_connect(frx, fry, jx, jy, ss, th, c0, c1, drawParam);
				break;
				
			case 1 : 
				if(down) draw_line_curve_corner(frx, fry, jx, jy, ss, th, c0, c1); 
				else     draw_line_curve_color(jx, jy, frx, fry, cx, cy, ss, th, c0, c1, ty); 
				break;
				
			case 2 : 
				if(down) draw_line_elbow_corner(frx, fry, jx, jy, ss, th, c0, c1, drawParam); 
				else     draw_line_elbow_color(frx, fry, jx, jy, cx, cy, ss, th, c0, c1, drawParam); 
				break;
				
			case 3 : 
				if(down) draw_line_elbow_diag_corner(frx, fry, jx, jy, ss, th, c0, c1, drawParam); 
				else     draw_line_elbow_diag_color(frx, fry, jx, jy, cx, cy, ss, th, c0, c1, drawParam); 
				break;
		} 
	}

	function juncSwap(j1, j2) {
		j1.is_modified = true;
		j2.is_modified = true;
		
		var v1 = j1.serialize();
		var v2 = j2.serialize();
		
		j1.applyDeserialize(v2);
		j2.applyDeserialize(v1);
		
		j1.connect();
		j2.connect();
		
		j1.node.triggerRender();
		j2.node.triggerRender();
	}
#endregion