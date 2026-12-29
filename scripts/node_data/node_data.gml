#region global
	#macro SHOW_PARAM (attributes.show_preview && attributes.show_parameter)
	globalvar PERMISSION_STRING; PERMISSION_STRING = [ "Execute Shell", "Network", "Monitor Capture", "File Read", "File Write", ];
	
	enum NODE_3D { none, polygon, sdf, custom }
	
	enum DYNA_INPUT_COND {
		none       = 0, 
		connection = 1 << 0,
		zero       = 1 << 1,
		all        = 1 << 2,
	}
	
	function getNodeID(node) { return is(node, Node)? node.node_id : -4; }
#endregion

function Node(_x, _y, _group = noone) : __Node_Base(_x, _y) constructor {
	
	#region ---- MetaData ----
		node_database = undefined;
		
		static getMeta = function() /*=>*/ {
			if(node_database) return node_database;
			node_database = ALL_NODES[$ instanceof(self)];
			return node_database;
		}
		
		static getMetaSpr = function() /*=>*/ { var _meta = getMeta(); return _meta? _meta.getSpr() : noone; }
	#endregion
	
	#region ---- Main & Active ----
		x = _x;
		y = _y;
		
		project      = PROJECT;
		itype        = noone;
		active       = true;
		renderActive = true;
		reqpass      = true;
		
		node_id              = UUID_generate();
		internalSeed         = seed_random(5);
		group                = _group;
		manual_deletable	 = true;
		manual_ungroupable	 = true;
		destroy_when_upgroup = false;
		
		if(NOT_LOAD) {
			project.toCheckAnimation = true;
			var _parentGroup = project.nodes; 
			if(has(_group, "getNodeList"))
				_parentGroup = _group.getNodeList();
			array_push(_parentGroup, self);
		}
		
		if(NODE_ADD_GLOBAL)
			array_push(project.allNodes, self);
		
		inline_input   = true;
		inline_output  = true;
		inline_context = noone;
		
		doubleClickPreview = true;
		onDoubleClick      = -1;
		
		search_match       = -9999;
		is_controller      = false;
		is_instancer       = false;
		
		static setParam    = function() /*=>*/ {return false};
	#endregion
	
	#region ---- 3D ----
		is_3D   = NODE_3D.none;
		lock_3D = true;
	#endregion
	
	if(NOT_LOAD) {
		project.nodeMap[? node_id] = self;
		project.setModified();
		
		run_in(1, function() /*=>*/ { 
			resetInternalName();
			onValueRefresh();
			
			if(renamed || renamedManual) return;
			display_name = __txt_node_name(instanceof(self), name);
			if(!LOCALE_DEF || TESTING) renamed = true;
		});
		
		RenderPartialReorder();
	}
	
	#region ---- Display ----
		visible        = true;
		drawable       = true;
		
		color          = c_white;
		icon           = noone;
		icon_24        = noone;
		icon_blend     = undefined;
		node_draw_icon = undefined;
		node_draw_icon_index = undefined;
		
		bg_spr         = THEME.node_bg;
		bg_spr_add     = .25;
		bg_spr_add_clr = c_white;
		
		name           = "";
		display_name   = "";
		internalName   = "";
		renamed        = false;
		renamedManual  = false;
		tooltip        = "";
		
		w       = 128; 
		min_w   = w;
		h       = PREFERENCES.node_def_height;
		h_param = h;
		
		hover_use_distance = false;
		radius  = 24;
		
		preserve_height_for_preview = false;
		name_height    = 16;
		auto_height    = true;
		
		selectable     = true;
		clonable       = true;
		draw_padding   = 4;
		draw_pad_w     = 0;
		draw_pad_h     = 0;
		
		draw_name      = true;
		always_pad     = false;
		draggable      = true;
		
		draw_bbox           = new BBOX();
		draw_boundary       = [0,0,0,0];
		draw_graph_culled   = false;
		
		active_drawing      = false;
		active_draw_index   = -1;
		active_draw_anchor  = false;
		
		draw_droppable      = false;
		
		junction_draw_pad_y = 32;
		junction_draw_hei_y = 16;
		junction_outp_hei_y = 16;
		
		branch_drawing      = false;
		draw_metadata       = true;
		
		__draw_inputs       = [];
		__draw_inputs_len   = 0;
	#endregion
	
	#region ---- Junctions ----
		inputs           = [];
		outputs          = [];
		
		input_seed       = undefined;
		input_bypass     = [];
		inputm           = {};
		inputMappable    = [];
		
		inputMap         = {};
		outputMap        = {};
		input_value_map  = {};
		dimension_index  = 0;
		
		active_index     = -1;
		active_value     = true;
		
		use_display_list       = true;
		input_display_list     = -1;
		input_display_deco     = undefined;
		output_display_section = ["Outputs", false];
		output_display_list    = -1;
		inspector_display_list = -1;
		is_dynamic_output      = false;
		
		frameInput             = nodeValue_Float(   "Render Frame",   0 ).setIndex(-1);
		inspectInput1          = nodeValue_Action(  "Toggle Execution"  ).setIndex(-1);
		inspectInput2          = nodeValue_Action(  "Toggle Execution"  ).setIndex(-2);
		updatedInTrigger       = nodeValue_Trigger( "Update"            ).setIndex(-1).setTags(VALUE_TAG.updateInTrigger);
		updatedOutTrigger      = nodeValue_Output(  "Updated", VALUE_TYPE.trigger, false ).setIndex(-1).setTags(VALUE_TAG.updateOutTrigger);
		
		is_dynamic_input       = false;
		auto_input             = false;
		input_display_len      = 0;
		input_fix_len          = 0;
		data_length            = 1;
		inputs_data            = [];
		input_hash             = "";
		input_hash_raw         = "";
		
		inputs_amount          =  0;
		in_cache_len           = -4;
		inputDisplayList       = [];
		inputDisplayBypass     = [];
		inputDisplayGroup      = [];
		inputDisplayBuilding   = false;
		outputDisplayList      = [];
		
		inputs_draw_index      = [];
		outputs_draw_index     = [];
		out_cache_len          = -4;
		
		toRefreshNodeDisplay   = true;
		input_mask_index       = -1;
		input_mix_index        = -1;
		input_uvmap_index      = -1;
		input_uvmix_index      = -1;
		__mask_index           = undefined;
		__mask_mod_index       = undefined;
		
		junc_meta     = [
			nodeValue_Output( "Name",     VALUE_TYPE.text,  ""    ).setIndex(0).setTags(VALUE_TAG.matadata),
			nodeValue_Output( "Position", VALUE_TYPE.float, [0,0] ).setDisplay(VALUE_DISPLAY.vector).setIndex(1).setTags(VALUE_TAG.matadata),
		];
		
		pie_junctions = [];
	#endregion
	
	#region ---- Attributes ----
		attributes.update_on_release = false;
		attributes.preview_size      = PREFERENCES.node_def_height;
		attributes.node_param_width  = PREFERENCES.node_param_width;
		attributes.show_preview      = true;
		attributes.show_parameter    = PREFERENCES.node_param_show;
		attributes.node_width        = 0;
		attributes.node_height       = 0;
		attributes.outp_meta         = false;
		attributes.show_render_frame = false;
		attributes.cache             = false;
		attributes.resizeManual      = false;
		
		attributes.annotation        = "";
		attributes.annotation_size   = .4;
		attributes.annotation_color  = COLORS._main_text_sub;
		
		attribute_defaults = {};
		panel_custom_data  = 0;
		
		onSetAttribute  = undefined;
		setAttribute    = function(k,v,r=0) /*=>*/ { 
			if(!has(attributes, k)) return self;
			recordAction_variable_change(attributes, k, attributes[$ k], "Modify Attribute");
			
			attributes[$ k] = v;
			if(r == 1) triggerRender(); 
			if(r == 2) refreshNodeDisplay(); 
			
			if(onSetAttribute) onSetAttribute(k,v);
			project.modified = true; 
			
			if(PANEL_INSPECTOR) PANEL_INSPECTOR.__attribute_set_msg = { key:k, value:v, render:r };
			
			switch(k) {
				case "cache":
					checkCache();
					break;
					
				case "node_width" :
				case "node_height" :
				case "preview_size" :
				case "node_param_width" :
					attributes.resizeManual = true;
					break;
				
				case "show_timeline":
					anim_timeline = attributes.show_timeline;
					refreshTimeline();
					break;
					
				case "show_parameter":	
					GraphRefresh(2);
					break;
			}
			
			return self;
		}
		
		toggleAttribute = function(k,r=0) /*=>*/ {return setAttribute(k, !attributes[$ k], r)};
		
		attrCacheEdit = Node_Attribute("Cache Output", function() /*=>*/ {return attributes.cache},  function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("cache", true)} )});
		
		array_append(attributeEditors, [
			"Display",  
			Node_Attribute("Annotation",     function() /*=>*/ {return attributes.annotation},       function() /*=>*/ {return textArea_Text( function(v) /*=>*/ {return setAttribute("annotation", v,  2)})} ),
			Node_Attribute("Show Preview",   function() /*=>*/ {return attributes.show_preview},     function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("show_preview",   2)})} ),
			Node_Attribute("Parameter View", function() /*=>*/ {return attributes.show_parameter},   function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("show_parameter", 2)})} ),
			
			"Size",  
			Node_Attribute("Node Width",     function() /*=>*/ {return attributes.node_width},       function() /*=>*/ {return textBox_Number(function(v) /*=>*/ {return setAttribute("node_width", v, 2)})}            ),
			Node_Attribute("Node Height",    function() /*=>*/ {return attributes.node_height},      function() /*=>*/ {return textBox_Number(function(v) /*=>*/ {return setAttribute("node_height", v, 2)})}           ),
			Node_Attribute("Preview Height", function() /*=>*/ {return attributes.preview_size},     function() /*=>*/ {return textBox_Number(function(v) /*=>*/ {return setAttribute("preview_size", max(32, v, 2))})} ),
			Node_Attribute("Params Width",   function() /*=>*/ {return attributes.node_param_width}, function() /*=>*/ {return textBox_Number(function(v) /*=>*/ {return setAttribute("node_param_width", v, 2)})}      ),
			
			"Node",
			attrCacheEdit,
			Node_Attribute("Auto Update",                  function() /*=>*/ {return attributes.update_graph},      function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("update_graph",      2)})} ),
			Node_Attribute("Update Only On Mouse Release", function() /*=>*/ {return attributes.update_on_release}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("update_on_release", 2)})} ),
			
			Node_Attribute("Render Frame Input",function() /*=>*/ {return attributes.show_render_frame},   function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("show_render_frame", 2)})}   ),
			Node_Attribute("Update Trigger",    function() /*=>*/ {return attributes.show_update_trigger}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("show_update_trigger", 2)})} ),
			Node_Attribute("Output Metadata",   function() /*=>*/ {return attributes.outp_meta},           function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("outp_meta", 2)})}           ),
			Node_Attribute("Show In Timeline",  function() /*=>*/ {return attributes.show_timeline},       function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("show_timeline")})}          ),
		]);
			
		static attrDepth = function() {
			if(instanceBase) return instanceBase.attrDepth();
			if(!has(attributes, "color_depth")) return surface_rgba8unorm;
			
			var form = global.SURFACE_FORMAT[attributes.color_depth];
			if(form >= 0) return form;
			
			if(form == -1) { // input
				var _s = getInputData(0);
				while(is_array(_s) && array_length(_s)) _s = _s[0];
				return surface_get_format_safe(_s);
			}
			
			if(form == -2) {
				if(group != noone) return group.attrDepth();
				var _ind = project.attributes.color_depth + 2;
				
				return global.SURFACE_FORMAT[_ind];
			} // inherited
			
			return surface_rgba8unorm;
		}
		
		static getAttribute = function(_key) {
			if(instanceBase) return instanceBase.getAttribute(_key);
			
			var _val = struct_try_get(attributes, _key, 0);
			
			switch(_key) {
				case "interpolate" :
				case "oversample" :
					if(_val != 0)      return _val;
					if(group != noone) return group.getAttribute(_key);
					
					return struct_try_get(project.attributes, _key, 0) + 1;
					
			}
			
			return _val;
		}
	#endregion
	
	#region ---- Preview ----
		inspecting = false;
		previewing = 0;
		
		show_input_name        = false;
		show_output_name       = false;
		
		show_input_name_force  = false;
		show_output_name_force = false;
		
		draw_preview_junction  = true;
		node_dimension_text    = "";
		
		preview_surface	       = noone;
		preview_amount         = 0;
		preview_draw           = true;
		preview_index	       = 0;
		preview_alpha	       = 1;
		preview_channel        = 0; 
		preview_channel_temp   = undefined; _preview_channel_temp = undefined;
		
		preview_is_surface     = false;
		__preview_sw           = noone;
		__preview_sh           = noone;
		
		preview_surface_sample = true;
		preview_select_surface = true;
		preview_select_boxable = true;
		
		preview_x  = 0;
		preview_y  = 0;
		preview_mx = 0;
		preview_my = 0;
		
		graph_preview_alpha	= 1;
		getPreviewingNode   = function() /*=>*/ {return self};
		
		w_hovering  = false;
		w_hoverable = false;
		w_active    = false;
		preview_overlay_inputs = [];
		
		inspector_scroll     = 0;
		inspector_collapse   = {};
		inspector_edited     = {};
		inspector_animated   = {};
		inspector_count      = {};
		inspector_section_h  = {};
		
		reactive_on_hover  = false;
		
		preview_hotkeys    = undefined;
	#endregion
	
	#region ---- Rendering ----
		animation_range_update = false;
		animation_range_start  = undefined;
		animation_range_end    = undefined;
		
		rendered         = false;
		update_on_frame  = false;
		
		render_timer     = 0;
		render_time		 = 0;
		manual_render_time = false;
		
		render_cached    = false;
		updated			 = false;
		passiveDynamic   = false;
		force_requeue    = false;
		
		temp_surface     = [];
		
		is_simulation    = false;
		is_group_io      = false;
		
		loopable         = true;
		renderAll        = false;
		
		treeItem         = undefined;
	#endregion
	
	#region ---- Timeline ----
		timeline_item    = new timelineItemNode(self);
		anim_priority    = array_length(project.allNodes);
		is_anim_timeline = false;
		
		timeline_content_snap      = { points: [] }
		timeline_content_snap.node = self;
	#endregion
	
	#region ---- Notification ----
		value_validation = [0,0,0];
		manual_updated   = false;
	#endregion
	
	#region ---- Tools ----
		tools		= -1;
		rightTools	= -1;
		toolShow    = false;
		
		isGizmoGlobal   = false;
		tool_settings	= [];
		tool_attribute	= {};
		
		topbar_settings = [];
		
		hotkey_displays = [];
	#endregion
	
	#region ---- Log ----
		messages     = [];
		messages_bub = false;
		messages_dbg = [];
		
		static logNode = function(text, _bubble = true) { 
			var _time = $"{string_lead_zero(current_hour, 2)}:{string_lead_zero(current_minute, 2)}.{string_lead_zero(current_second, 2)}";
			array_push(messages, [ _time, text ]); 
			if(_bubble) messages_bub = true;
		}
		
		static logNodeDebug = function(text, level = 1, _icon = THEME.noti_icon_log) { 
			if(global.FLAG.render >= level) LOG(text);
			if(PROFILER_STAT == 0) return undefined;
			
			var _report = new profile_message(level, text)
				.setIcon(_icon).setNode(self);
			array_push(PROFILER_DATA, _report); 
			return _report;
		}
	#endregion
	
	#region ---- History ----
		undo_stack = ds_stack_create();
		redo_stack = ds_stack_create();
		
		static nodeUndo = function() {
			if(ds_stack_empty(undo_stack)) return;
			
			IS_UNDOING = true;
			var _act = ds_stack_pop(undo_stack);
			    _act.undo();
			IS_UNDOING = false;
			
			ds_stack_push(redo_stack, _act);
			return self;
		}
		
		static nodeRedo = function() {
			if(ds_stack_empty(redo_stack)) return;
			
			IS_UNDOING = true;
			var _act = ds_stack_pop(redo_stack);
			    _act.redo();
			IS_UNDOING = false;
			
			ds_stack_push(undo_stack, _act);
			return self;
		}
		
		static nodeRecordAction = function(_action) {
			if(IS_UNDOING) return self;
			
			ds_stack_push(undo_stack, _action);
			ds_stack_clear(redo_stack);
			return self;
		} 
		
		nodeRecordAction = method(self, nodeRecordAction);
	#endregion
	
	#region ---- Serialization ----
		load_scale  = false;
		load_map    = -1;
		load_inst   = noone;
		load_group  = noone;
		load_igroup = noone;
	#endregion
	
	#region ---- Permission ----
		enum PERM_TYPE {
			shell,
			http,
			monitor,
			file_read,
			file_write,
		}
		
		permission_checking = false;
		
		static requirePermission = function(_type) {
			permission_type = _type;
			trusted_manual  = project.trusted;
			trusted         = false;
			trust_label     = new Inspector_Label("Untrusted", f_p3, COLORS._main_text)
				.setBorder(COLORS._main_value_negative).setVisible(false);
		}
		
		static permissionCheck = function(_cmd = "") {
			if(permission_checking) return false;
			var _allows = array_exists(PREFERENCES.allowed_premission, PERMISSION_STRING[permission_type]);
			
			switch(permission_type) {
				case PERM_TYPE.http       : trusted = http_allowed(_cmd); break;
				case PERM_TYPE.file_read  : trusted = file_allowed(_cmd); break;
				case PERM_TYPE.file_write : trusted = file_allowed(_cmd); break;
			}
			
			var _trusted = _allows || trusted || trusted_manual || project.trusted;
			trust_label.setVisible(!_trusted);
			if(!_trusted) { 
				permission_checking = true;
				var dia = dialogCall(o_dialog_run_shell, noone, noone, {}, true);
				if(dia) dia.setData(self, _cmd);
			}
			
			return _trusted;
		}
		
		static onPermissionAccepted = function() {}
		static onPermissionDenied   = function() { triggerRender(); }
	#endregion
	
	////- NAME
	
	static getFullName       = function() /*=>*/ {return renamed? $"[{name}] " + display_name : name};
	static getDisplayName    = function() /*=>*/ {return renamed?                display_name : name};
	static getInternalName   = function() /*=>*/ {return internalName != ""?     internalName : name};
	
	static resetInternalName = function() /*=>*/ {
		var _str = string_replace_all(name, " ", "_");
			_str = string_replace_all(_str,  "/", "");
			_str = string_replace_all(_str,  "-", "");
		
		ds_map_delete(project.nodeNameMap, internalName);
		internalName = $"{_str}{internalSeed}";
		project.nodeNameMap[? internalName] = self;
	}
	
	static onSetDisplayName  = noone;
	static setDisplayName    = function(_name, _rec = true, _rename = true) {
		if(NOT_LOAD && _rec && display_name != _name) 
			recordAction(ACTION_TYPE.custom, function(data) /*=>*/ { 
			var _name = data.name;
			data.name = display_name;
			setDisplayName(_name, false);
		}, { name : display_name, tooltip : $"Rename node" }).setRef(self);
		
		if(_rename) renamedManual = true;
		renamed      =  true;
		display_name = _name;
		internalName = string_replace_all(display_name, " ", "_");
		refreshNodeMap();
		GraphRefresh();
		
		if(onSetDisplayName) onSetDisplayName();
		return self;
	}
	
	static getNodeBase = function() /*=>*/ {return instanceBase ?? self};
	
	////- INSPECTOR
	
	buttonCacheClear = button(function() /*=>*/ {return clearCache()}).setTooltip(__txt("Clear cache"))
		.setIcon(THEME.dCache_clear, 0, COLORS._main_icon).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	insp1button = undefined;
	insp2button = undefined;
	static onInspect = undefined;
	
	static insp1show = function() /*=>*/ {return insp1button && insp1button.visible};
	static insp2show = function() /*=>*/ {return insp2button && insp2button.visible};
	
	static triggerInsp = function(i) {
		var b = undefined;
		switch(i) {
			case 1 : b = insp1button;      break;
			case 2 : b = insp2button;      break;
			case 3 : b = buttonCacheClear; break;
		}
		
		if(b && b.visible) 
			b.onClick();
	}
	
	static triggerCheck = function() {
		if(insp1show()) {
			inspectInput1.name = insp1button.tooltip;
			if(inspectInput1.getStaticValue())
				insp1button.onClick();
		}
		
		if(insp2show()) {
			inspectInput2.name = insp2button.tooltip;
			if(inspectInput2.getStaticValue())
				insp2button.onClick();
		}
	}
	
	static insertMapDisplay = function() {
		for(var i = array_length(input_display_list) - 1; i >= 0; i--) {
			var _dis = input_display_list[i];
			if(!is_real(_dis)) continue;
			
			var _inp = inputs[_dis];
			var _map = _inp.parameters[$ "map_index"];
			if(!is(_map, NodeValue)) continue;
			
			var _ind = _map.index;
			array_insert(input_display_list, i+1, _ind);
		}
	}
	
	////- STEP
	
	static stepBegin = function() {
		if(attributes.show_update_trigger) {
			if(updatedInTrigger.getValue()) { 
				getInputs();
				update(); 
				updatedInTrigger.setValue(false);
			}
			updatedOutTrigger.setValue(false);
		}
		
		if(attributes.outp_meta) {
			junc_meta[0].setValue(getDisplayName());
			junc_meta[1].setValue([ x, y ]);
		}
		
		if(toRefreshNodeDisplay) {
			refreshNodeDisplay();
			toRefreshNodeDisplay = false;
		}
		
		if(animation_range_update) {
			refreshAnimationRange();
			animation_range_update = false;
		}
	}
	
	static checkMask = function() {
		var _msk = is_surface(getInputData(__mask_index));
		inputs[__mask_mod_index + 0].setVisible(_msk);
		inputs[__mask_mod_index + 1].setVisible(_msk);
	}
	
	static checkMap = function() {
		for( var i = 0, n = array_length(inputMappable); i < n; i++ )
			inputMappable[i].mappableStep();
	}
	
	static step = undefined;
	
	////- DYNAMIC IO
	
	dummy_input        = noone;
	dummy_insert       = noone;
	dummy_add_index    = noone;
	_dummy_add_index   = noone;
	_dummy_start       = 0;
	
	createNewInput     = -1;
	dynamic_visibility = -1;
	
	auto_input                 = false;
	dyna_input_check_shift     =  0;
	input_display_dynamic      = -1;
	input_display_dynamic_full = undefined;
	dynamic_input_inspecting   = noone;
	
    static setDynamicInput = function(_data_length = 1, _auto_input = true, _dummy_type = VALUE_TYPE.any, _dynamic_input_cond = DYNA_INPUT_COND.connection) {
		is_dynamic_input	= true;						
		auto_input			= _auto_input;
		dummy_type	 		= _dummy_type;
		data_length			= _data_length;
		dynamic_input_cond  = _dynamic_input_cond;
		
		if(auto_input) {
			dummy_input = nodeValue("Add value", self, CONNECT_TYPE.input, dummy_type, 0)
				.setDummy(function() /*=>*/ {
					var index = array_length(inputs);
					if(dummy_insert != noone) 
						index = input_fix_len + dummy_insert * data_length;
					
					repeat(data_length) array_insert(inputs, index, 0);
					return createNewInput(index);
				})
				.setVisible(false, true);
		}
		
		attributes.size = 0;
		resetDynamicInput();
	}
	
	static postCreateNewInput = function(ind = array_length(inputs)) {
		for( var i = 0; i < data_length; i++ )
			inputs[ind + i].resetValue();
	}
	
	static resetDynamicInput = function() {
		input_display_list_raw = array_clone(input_display_list, 1);
		input_display_len	   = input_display_list == -1? 0 : array_length(input_display_list);
		input_fix_len		   = array_length(inputs);
	}
	
	static refreshDynamicInput = function() {
		if(LOADING || APPENDING) return;
		if(dynamic_input_cond == DYNA_INPUT_COND.none) return;
		
		var _in = [];
		
		for( var i = 0; i < input_fix_len; i++ )
			array_push(_in, inputs[i]);
		
		var _input_display_list = array_clone(input_display_list_raw, 1);
		var sep = false;
		
		for( var i = input_fix_len, n = array_length(inputs); i < n; i += data_length ) {
			var _active = false;
			var _inp    = inputs[i + dyna_input_check_shift];
			
			if(dynamic_input_cond & DYNA_INPUT_COND.connection)
				_active = _active || _inp.hasJunctionFrom();
				
			if(dynamic_input_cond & DYNA_INPUT_COND.zero) {
				var _val = _inp.getValue();
				_active = _active || _val != 0 || _val != "";
			}
			
			if(dynamic_input_cond & DYNA_INPUT_COND.all)
				_active = true;
			
			if(_active) {
				if(sep && data_length > 1) array_push(_input_display_list, new Inspector_Spacer(20, true));
				sep = true;
				
				for( var j = 0; j < data_length; j++ ) {
					var _ind = i + j;
					
					if(_input_display_list != -1)
						array_push(_input_display_list, array_length(_in));
					array_push(_in, inputs[_ind]);
				}
			} else {
				for( var j = 0; j < data_length; j++ )
					delete inputs[i + j];
			}
		}
		
		array_foreach(_in, function(inp, i) /*=>*/ { inp.index = i; return true; });
		
		if(dummy_input) dummy_input.index = array_length(_in);
		inputs = _in;
		setHeight();
		
		if(input_display_dynamic == -1) input_display_list = _input_display_list;
	}
	
	static refreshDynamicDisplay = function() {
		if(input_display_dynamic == -1) return;
		array_resize(input_display_list, array_length(input_display_list_raw));
		
		var _amo = getInputAmount();
		if(_amo == 0) { dynamic_input_inspecting = noone; return; }
		
		dynamic_input_inspecting = min(dynamic_input_inspecting, _amo - 1);
		
		if(dynamic_input_inspecting == noone) {
			for( var i = 0; i < _amo; i++ ) {
				var _ind = input_fix_len + i * data_length;
				var _list = input_display_dynamic;
				
				if(!is_undefined(input_display_dynamic_full))
					_list = input_display_dynamic_full(i);
					
				for( var j = 0, n = array_length(_list); j < n; j++ ) {
					var v = _list[j]; 
					if(is_real(v)) v += _ind;
							
					if(is_array(v) && array_length(v) > 2 && v[2] >= 0)
						v = [v[0], v[1], v[2] + _ind];
					
					array_push(input_display_list, v);
				}
			}
			return;
		} 
		
		var _ind = input_fix_len + dynamic_input_inspecting * data_length;
		for( var i = 0, n = array_length(input_display_dynamic); i < n; i++ ) {
			var v = input_display_dynamic[i]; 
			if(is_real(v)) v += _ind;
			
			if(is_array(v) && array_length(v) > 2 && v[2] >= 0)
				v = [v[0], v[1], v[2] + _ind];
			
			array_push(input_display_list, v);
		}
		
		if(dynamic_visibility != -1) dynamic_visibility();
	}
	
	static getInputAmount = function() /*=>*/ {return (array_length(inputs) - input_fix_len) / data_length};
	
	static onInputResize  = function() /*=>*/ { refreshDynamicInput(); triggerRender(); }
	
	static getInputSurface = function() {
		var list  = array_empty(inputDisplayList)? inputs : inputDisplayList;
		for( var i = 0, n = array_length(list); i < n; i++ ) {
			var _inp = list[i];
			if(is(_inp, NodeValue) && _inp.type == VALUE_TYPE.surface) 
				return _inp.getValue();
		}
		
		return noone;
	}
	
	static getInput = function(_y = 0, _junc = noone, _shft = input_fix_len, _over = false) {
		var _targ = noone;
		var _dy   = infinity;
		var list  = array_empty(inputDisplayList)? inputs : inputDisplayList;
		
		for( var i = 0, n = array_length(list); i < n; i++ ) {
			var _inp = list[i];
			if(!is(_inp, NodeValue))               continue;
			if(!_over && _inp.value_from != noone) continue;
			if(_junc != noone && (value_bit(_junc.type) & value_bit(_inp.type)) == 0) continue;
			
			var _ddy = abs(_inp.y - _y);
			if( _ddy < _dy) {
				_targ = _inp;
				_dy   = _ddy;
			}
		}
		
		if(dummy_input) {
			var _ddy = abs(dummy_input.y - _y);
			if(_ddy < _dy) _targ = dummy_input;
		}
		
		return _targ;
	}
	
	static getInputIndex = function(_ind = 0, _tag = VALUE_TAG.none) {
		switch(_tag) {
			case VALUE_TAG.updateInTrigger  : return updatedInTrigger;
			case VALUE_TAG.updateOutTrigger : return updatedOutTrigger;
			case VALUE_TAG.matadata         : return array_safe_get_fast(junc_meta, _ind, noone);
		}
		
		return array_safe_get_fast(inputs, _ind, noone);
	}	
	
	static getOutput = function(_y = 0, junc = noone) {
		var _targ = noone;
		var _dy   = infinity;
		
		for( var i = 0; i < array_length(outputs); i++ ) {
			var _outp = outputs[i];
			
			if(!is(_outp, NodeValue)) continue;
			if(!_outp.isVisible())    continue;
			if(junc != noone && !junc.isConnectable(_outp, true)) continue;
			
			var _ddy = abs(_outp.y - _y);
			if(_ddy < _dy) {
				_targ = _outp;
				_dy   = _ddy;
			}
		}
		return _targ;
	}
	
	static onGetOutputIndex = function(_ind = 0) { return undefined; }
	static getOutputIndex = function(_ind = 0, _tag = VALUE_TAG.none) {
		switch(_tag) {
			case VALUE_TAG.updateInTrigger  : return updatedInTrigger;
			case VALUE_TAG.updateOutTrigger : return updatedOutTrigger;
			case VALUE_TAG.matadata         : return array_safe_get_fast(junc_meta, _ind, noone);
			case VALUE_TAG.misc             : return onGetOutputIndex(_ind);
		}
		
		if(_ind >= 1000) { // connect bypass
			var _inp = array_safe_get_fast(inputs, _ind - 1000, noone);
			return _inp == noone? noone : _inp.getBypassJunc();
		}
		
		return array_safe_get_fast(outputs, _ind, noone);
	}
	
	static deleteDynamicInput = function(index) {
		var _ind = input_fix_len + index * data_length;
		for( var i = 0; i < data_length; i++ )
			array_remove(inputMappable, inputs[_ind + i]);
		
		array_delete(inputs, _ind, data_length);
		dynamic_input_inspecting = min(dynamic_input_inspecting, getInputAmount() - 1);
		refreshDynamicDisplay();
		triggerRender();

	}
	
	////- JUNCTIONS
	
	static newActiveInput = function(i  ) /*=>*/ { var _inp = newInput(i, nodeValue_Active()); active_index = i; return _inp; }
	static newInput       = function(i,j) /*=>*/ { 
		if(array_length(inputs) < i) array_resize(inputs, i);
		
		inputm[$ j.name] = j;
		inputs[i] = j; 
		
		if(is(j, __NodeValue_Dimension))
			dimension_index = i;
		
		j.setIndex(i); 
		switch(j.name) {
			case "Mask"   : input_mask_index  = i; break;
			case "Mix"    : input_mix_index   = i; break;
			
			case "UV Map" : input_uvmap_index = i; break;
			case "UV Mix" : input_uvmix_index = i; break;
		}
		
		return j;
	}
	
	static newOutput = function(i,j) /*=>*/ { outputs[i] = j; j.setIndex(i); return j; }
	
	static getInputJunctionAmount  = function( ) /*=>*/ {return (input_display_list == -1 || !use_display_list)? array_length(inputs) : array_length(input_display_list)};
	static getInputJunctionIndex   = function(i) /*=>*/ { 
		if(input_display_list == -1 || !use_display_list) return i;
		var _junci = input_display_list[i];
		if(is_array(_junci)) _junci = _junci[0];
		return is_numeric(_junci)? _junci : noone;
	}
	
	static getOutputJunctionAmount = function( ) /*=>*/ {return output_display_list == -1? array_length(outputs) : array_length(output_display_list)};
	static getOutputJunctionIndex  = function(i) /*=>*/ {return output_display_list == -1? i : output_display_list[i]};
	
	static getOutputChannelAmount  = function( ) /*=>*/ {return array_length(outputs)};
	static getOutputChannelName    = function(i) /*=>*/ {return i >= 0? outputs[i].name : undefined};
	
	static updateIO = function() {
		
		for( var i = 0, n = array_length(inputs); i < n; i++ )
			if(is(inputs[i], NodeValue)) inputs[i].visible_in_list = false;
		
		inputs_amount     = getInputJunctionAmount();
		inputs_draw_index = [];
		
		for( var i = 0; i < inputs_amount; i++ ) {
			var _input = getInputJunctionIndex(i);
			if(_input == noone) continue;
			
			var _inp = array_safe_get(inputs, _input);
			if(!is(_inp, NodeValue)) continue;
			
			_inp.visible_in_list = true;
			
			if(_inp.index && _inp.isVisible()) array_push(inputs_draw_index, _inp.index);
		}
		
		outputs_draw_index  = array_create_ext(getOutputJunctionAmount(), function(i) /*=>*/ {return getOutputJunctionIndex(i)});
	}
	
	static getJunctionList = function() {
		inputDisplayList   = [];
		inputDisplayBypass = [];
		
		var iamo = getInputAmount();
		if(input_display_dynamic != -1 && iamo) {
			
			for( var i = 0, n = array_length(input_display_list_raw); i < n; i++ ) {
				var ind = input_display_list_raw[i];
				if(!is_real(ind)) continue;
				
				var jun = array_safe_get(inputs, ind, noone);
				if(!is(jun, NodeValue) || !jun.isVisible()) continue;
				
				array_push(inputDisplayList, jun);
			}
			
			for( var i = 0; i < iamo; i++ ) {
				var ind = input_fix_len + i * data_length;
				
				for( var j = 0, n = array_length(input_display_dynamic); j < n; j++ ) {
					if(!is_real(input_display_dynamic[j])) continue;
					
					var _in_ind = ind + input_display_dynamic[j];
					var jun = array_safe_get(inputs, _in_ind, noone);
					if(!is(jun, NodeValue) || !jun.isVisible()) continue;
					
					array_push(inputDisplayList, jun);
				}
			}
			
		} else if (input_display_list != -1) {
			
			for( var i = 0, n = array_length(input_display_list); i < n; i++ ) {
				var ind = input_display_list[i];
				
				if(is_real(ind)) {
					var jun = array_safe_get(inputs, ind, noone);
					if(is(jun, NodeValue) && jun.isVisible()) 
						array_push(inputDisplayList, jun);
					
				} 
				
				if(is_array(ind)) {
					var _sgInd = ind[0];
					if(is_real(_sgInd)) {
						var jun = array_safe_get(inputs, _sgInd, noone);
						if(is(jun, NodeValue) && jun.isVisible()) 
							array_push(inputDisplayList, jun);
					}
					
					if(array_length(ind) >= 3) {
						var _trInd = ind[2];
						var jun = array_safe_get(inputs, _trInd, noone);
						if(is(jun, NodeValue) && jun.isVisible()) 
							array_push(inputDisplayList, jun);
					}
				}
			}
			
		} else {
			for( var i = 0, n = array_length(inputs); i < n; i++ ) {
				var jun = inputs[i];
				if(!is(jun, NodeValue) || !jun.isVisible()) continue;
				array_push(inputDisplayList, jun);
			}
		}
		
		if(auto_input && dummy_input) {
			if(dummy_add_index == noone) array_push(inputDisplayList, dummy_input);
			else array_insert(inputDisplayList, _dummy_start + dummy_add_index, dummy_input);
		}
		
		if(attributes.show_render_frame) array_insert(inputDisplayList, 0, frameInput);
		
		outputDisplayList = [];
		
		array_foreach(outputs, function(jun,i) /*=>*/ { 
			if(jun.isVisible()) array_push(outputDisplayList, jun);
			return true; 
		});
		
		array_foreach(inputs,  function(jun,i) /*=>*/ { 
			if(!jun.bypass_use) return true;
			
			var j = jun.getBypassJunc();
			if(j.visible) array_push(outputDisplayList, jun.getBypassJunc()); 
			return true; 
		});
		
		if(attributes.outp_meta) array_foreach(junc_meta, function(jun,i) /*=>*/ { 
			if(jun.isVisible()) array_push(outputDisplayList, jun); 
			return true; 
		});
	}
	
	static onIOValidate = function() {
		var _inline_input = noone;
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _j = inputs[i];
			if(!is(_j, NodeValue) || _j.value_from == noone) continue;
			
			var _n = _j.value_from.node;
			if(_n.inline_context == noone) continue;
			
			if(_inline_input != noone && _inline_input != _n.inline_context)
				log_warning("Node", $"Node {getDisplayName()} connected to multiple inline loop inputs, this can cause render error.", noone, self);
				
			_inline_input = _n.inline_context;
		}
		
		var _inline_output = noone;
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _j = outputs[i];
			if(!is(_j, NodeValue)) continue;
			
			var _t = _j.getJunctionTo();
			
			for( var j = 0, m = array_length(_t); j < m; j++ ) {
				var _n = _t[j].node;
				if(_n.inline_context == noone) continue;
				
				if(_inline_output != noone && _inline_output != _n.inline_context)
					log_warning("Node", $"Node {getDisplayName()} connected to multiple inline loop outputs, this can cause render error.", noone, self);
					
				_inline_output = _n.inline_context;
			}
		}
		
		if(_inline_input == _inline_output && _inline_input != noone && _inline_input != inline_context) {
			log_warning("Node", $"Node {getDisplayName()} connected between two inline nodes, but the node itself is not part of the group. The program has automatically add the node back to inline group.", noone, self);
			_inline_input.addNode(self);
		}
	}
	
	static getJunctionTos = function() {
		var _vto = array_create(array_length(outputs));
		for (var j = 0; j < array_length(outputs); j++)
			_vto[j] = array_clone(outputs[j].value_to);
			
		return _vto;
	}
	
	static getNodeFrom = function(_includePin = false) { 
		var _nodes = [];
		
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++) { //inputs
			var jun = inputDisplayList[i];
			var _fr = jun.getNodeFrom(_includePin);
			if(_fr != noone) array_push(_nodes, _fr);
		}
		
		return array_unique(_nodes);
	}
	
	static getAllNodeFrom = function(_nodes = []) { 
		var _cnodes = [];
		
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++) { //inputs
			var jun = inputDisplayList[i];
			var _fr = jun.getNodeFrom(false);
			if(_fr != noone) array_push(_cnodes, _fr);
		}
		
		for( var i = 0, n = array_length(_cnodes); i < n; i++ ) {
			array_push(_nodes, _cnodes[i]);
			array_append(_nodes, _cnodes[i].getAllNodeFrom(_nodes));
		}
		
		return array_unique(_nodes);
	}
	
	static getNodeTo = function() {
		var _nodes = [];
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _to = outputs[i].value_to;
			for( var j = 0, m = array_length(_to); j < m; j++ )
				if(_to[j].node.active) array_push(_nodes, _to[j].node);
		}
		
		return array_unique(_nodes);
	}
	
	static getAllNodeTo = function(_nodes = []) {
		var _cnodes = getNodeTo();
		array_append(_nodes, _cnodes);
		
		for( var i = 0, n = array_length(_cnodes); i < n; i++ )
			array_append(_nodes, _cnodes[i].getAllNodeTo(_nodes));
		
		return array_unique(_nodes);
	}
	
	static checkConnectGroup = function(_io) {
		var _y  = y;
		var _n  = noone;
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _in = inputs[i];
			if(_in.value_from == noone)				continue;
			if(_in.value_from.node.group == group)	continue;
			
			var _ind = string(_in.value_from);
			_io.map[$ _ind] = _in.value_from;
			
			if(!has(_io.inputs, _ind))
				_io.inputs[$ _ind] = [];
			array_push(_io.inputs[$ _ind], _in);
		}
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _ou = outputs[i];
			
			for(var j = 0, m = array_length(_ou.value_to); j < m; j++) {
				var _to = _ou.value_to[j];
				if(_to.value_from != _ou)   continue;
				if(!_to.node.active)        continue;
				if(_to.node.group == group) continue;
				
				var _ind = string(_ou);
				_io.map[$ _ind] = _ou;
				
				if(!has(_io.outputs, _ind))
					_io.outputs[$ _ind] = [];
				array_push(_io.outputs[$ _ind], _to);
			}
		}
	}
	
	////- PRESETS 
	
	set_default        = true;
	overwrited_default = false;
	
	static skipDefault = function() /*=>*/ { set_default = false; return self; }
	
	static resetDefault = function() {
		display_name   = "";
		renamed        = false;
		
		var _defPreset = setPreset("_default");
		if(_defPreset) return;
		
		array_foreach(inputs, function(i,_) /*=>*/ { if(i.set_default) i.resetValue(); return true; });
	} 
	
	static setAllDefault = function() {
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _in = inputs[i];
			_in.is_modified = false;
			
			var val = _in.getValue();
			_in.def_val = variable_clone(val);
		}
	}
	
	static setDefaultAttr = function(attrKey) {
		var key = instanceof(self);
		var dir = $"{DIRECTORY}Presets/{key}/";
		var pth = $"{dir}_values.json";
		
		directory_verify(dir);
		map = file_exists(pth)? json_load_struct(pth) : {};
		if(!has(map, "attr")) map.attr = {};
		map.attr[$ attrKey] = attributes[$ attrKey];
		
		json_save_struct(pth, map, true);
		
		if(!has(PRESETS_MAP, key)) PRESETS_MAP[$ key] = {};
		PRESETS_MAP[$ key]._values.content = map;
	}
	
	static removeDefaultAttr = function(attrKey) {
		var key = instanceof(self);
		var dir = $"{DIRECTORY}Presets/{key}/";
		var pth = $"{dir}_values.json";
		
		directory_verify(dir);
		map = file_exists(pth)? json_load_struct(pth) : {};
		if(!has(map, "attr")) map.attr = {};
		struct_remove(map.attr, attrKey);
		
		json_save_struct(pth, map, true);
		
		if(!has(PRESETS_MAP, key)) PRESETS_MAP[$ key] = {};
		PRESETS_MAP[$ key]._values.content = map;
	}
	
	static __resetDefaultAttr = function(attrKey) { 
		attributes[$ attrKey] = attribute_defaults[$ attrKey] ?? 0; 
		triggerRender(); 
	}
		
	static resetDefaultAttr   = function(attrKey) {
		var key = instanceof(self);
		if(!has(PRESETS_MAP, key))              return __resetDefaultAttr(attrKey);
		if(!has(PRESETS_MAP[$ key], "_values")) return __resetDefaultAttr(attrKey);
		
		var map = PRESETS_MAP[$ key]._values.content;
		if(!has(map, "attr"))                   return __resetDefaultAttr(attrKey);
		if(!has(map.attr, attrKey))             return __resetDefaultAttr(attrKey);
		
		attributes[$ attrKey] = map.attr[$ attrKey];
		triggerRender();
	}
	
	static setPreset = function(pName) {
		var _key = instanceof(self);
		if(!has(PRESETS_MAP, _key)) return false;
		
		var _pres = PRESETS_MAP[$ _key];
		
		if(pName == "_default") {
			var _vals = _pres[$ "_values"];
			if(_vals == undefined) return false;
			
			var _cont = _vals.content;
			var _keys = struct_get_names(_cont);
			overwrited_default = !array_empty(_keys);
			
			for( var i = 0, n = array_length(_keys); i < n; i++ ) {
				var _inptKey = _keys[i];
				var _inptDat = _cont[$ _inptKey];
				if(!has(inputMap, _inptKey)) continue;
				
				inputMap[$ _inptKey].applyDeserialize(_inptDat, true, true);
				inputMap[$ _inptKey].def_preset  =  true;
				inputMap[$ _inptKey].is_modified = false;
			}
			
			if(has(_cont, "attr")) {
				var _attrs    = _cont.attr;
				var _attrKeys = struct_get_names(_attrs);
				
				for( var i = 0, n = array_length(_attrKeys); i < n; i++ ) {
					var _key = _attrKeys[i];
					var _val = _attrs[$ _key];
					attributes[$ _key] = _val;
				}
				
				triggerRender();
			}
			
			return true;
		}
		
		if(has(_pres, pName)) {
			var _preset = _pres[$ pName];
			if(_preset.content == undefined) 
				_preset.content = json_load_struct(_preset.path);
			
			deserialize(_preset.content, true, 1 + (pName == "_default"));
			
			if(_preset.content[$ "asNode"])
				name = pName;
		}
		
		return true;
	}
	
	static savePreset = function(pName) {
		var dir = $"{DIRECTORY}Presets/{instanceof(self)}/";
		var pth = $"{dir}{pName}.json";
		directory_verify(dir);
		
		var map = serialize(true, true);
		var thm = getPreviewValues();
		
		if(is_surface(thm)) map.thumbnail = surface_encode(thm, false);
		if(file_exists_empty(pth)) file_delete(pth);
		json_save_struct(pth, map);
		__initPresets();
	}
	
	static savePresetThumbnail = function(pName) {
		var dir = $"{DIRECTORY}Presets/{instanceof(self)}/";
		var pth = $"{dir}{pName}.json";
		directory_verify(dir);
		
		var map = json_load_struct(pth);
		var thm = getPreviewValues();
		
		if(is_surface(thm)) map.thumbnail = surface_encode(thm, false);
		if(file_exists_empty(pth)) file_delete(pth);
		json_save_struct(pth, map);
		__initPresets();
	}
	
	////- INPUTS
	
	static addInput = function(junctionFrom, shift = input_fix_len) {
		var targ = getInput(y, junctionFrom, shift);
		if(targ == noone) return noone;
		
		return targ.setFrom(junctionFrom);
	}
	
	static getInputs = function(frame = CURRENT_FRAME) {
		inputs_data	= array_verify_min(inputs_data, array_length(inputs));
		__frame     = frame;
		
		__dimUpdate = false;
		if(dimension_index >= 0 && dimension_index < array_length(inputs))  {
			var _dimInput = inputs[dimension_index];
			__dimUpdate   = !project.animator.is_playing || _dimInput.isDynamic();
		}
		
		array_foreach(inputs, function(_inp, i) /*=>*/ {
			if(!is(_inp, NodeValue)) return true;
			
			var _update  = !project.animator.is_playing || _inp.isDynamic();
			if(_inp.unit.mode == VALUE_UNIT.reference) 
				_update |= __dimUpdate;
			if(!_update) return true;
			
			var val = _inp.getValue(__frame);
			if(_inp.bypass_use) _inp.getBypassJunc().setValue(val);
			
			inputs_data[i] = val;
			input_value_map[$ _inp.internalName] = val;
			return true;
		});
		
	}
	
	////- UPDATE
	
	static setRenderActive = function(_ren) {
		renderActive = _ren;
		return self;
	}
	
	static projectPreUpdate = function() {
		cacheArrayCheck();
	}
	
	static projectPostUpdate = function() {
		if(IS_RENDERING) 
			return;
			
		if(CURRENT_FRAME < 0 || CURRENT_FRAME >= array_length(preview_cache)) 
			return;
		
		if(!inspecting) 
			return;
		
		var _prev = getGraphPreviewSurface();
		var _size = 32;
		if(!is_surface(_prev)) return;
		
		preview_cache[CURRENT_FRAME] = surface_verify(preview_cache[CURRENT_FRAME], _size, _size);
		surface_set_shader(preview_cache[CURRENT_FRAME]);
			draw_surface_fit(_prev, _size/2, _size/2, _size, _size);
		surface_reset_shader();
	}
	
	static preUpdate = undefined
	static update    = function() /*=>*/ {} 
	
	static checkRequirement = function() /*=>*/ {return array_all(inputs, function(inp,i) /*=>*/ {return !inp.required || inp.requirementPass()})};
	
	static forceUpdate = function() {
		input_hash = "";
		doUpdate();
	}
	
	static doUpdateLite = function(frame = CURRENT_FRAME) { 
		if(project.safeMode) return;
		if(is_3D == NODE_3D.polygon) USE_DEPTH = true;
		
		setRenderStatus(true);
		reqpass = checkRequirement();
		
		render_timer = get_timer();
		if(preUpdate) preUpdate(frame); 
		
		if(use_cache == CACHE_USE.auto && recoverCache()) {
			render_cached = true;
			
		} else {
			render_cached = false;
			
			if(frameInput.value_from != noone) frame = frameInput.getValue() - 1;
			__frame = frame;
			array_foreach(input_bypass, function(i,_) /*=>*/ {return i.setValue(i.from_junc.getValue(__frame))});
			
			var _upd  = attributes.update_graph;
			if(attributes.update_on_release && !FORCE_UPDATE)
			    _upd &= !mouse_check_button(mb_any) || mouse_check_button_released(mb_any);
			    
			if(_upd) {
				try      { update(frame); } 
				catch(e) { log_warning("RENDER", exception_print(e), self); }
			}
			
			if(cache_index < array_length(outputs))
			if(use_cache == CACHE_USE.auto || project.onion_skin.enabled)
				cacheCurrentFrame(outputs[cache_index].getValue());
		}
		
		if(!manual_render_time) render_time = get_timer() - render_timer;
		refreshNodePreview();
	}
	
	static doUpdateFull = function(frame = CURRENT_FRAME) { 
		if(project.safeMode) return;
		if(is_3D == NODE_3D.polygon) USE_DEPTH = true;
		
		var _updateRender = !is(self, Node_Collection) || !managedRenderOrder;
		if(_updateRender) setRenderStatus(true);
		
		reqpass = checkRequirement();
		
		render_timer = get_timer();
		if(preUpdate) preUpdate(frame); 
		
		if(use_cache == CACHE_USE.auto && recoverCache()) {
			render_cached = true;
			
		} else {
			render_cached = false;
			
			if(frameInput.value_from != noone) frame = frameInput.getValue() - 1;
			getInputs(frame);
			
			LOG_BLOCK_START
			if(global.FLAG.render == 1) LOG($">>>>>>>>>> DoUpdate called from {getInternalName()} <<<<<<<<<<");
			
			var sBase = surface_get_target();
			
			try { 
				var _upd  = attributes.update_graph;
				if(attributes.update_on_release && !FORCE_UPDATE)
			    	_upd &= !mouse_check_button(mb_any) || mouse_check_button_released(mb_any);
			    
				if(_upd) update(frame); 
				
			} catch(exception) {
				var sCurr = surface_get_target();
				while(surface_get_target() != sBase)
					surface_reset_target();
				
				log_warning("RENDER", exception_print(exception), self);
			}
			
			if(cache_index < array_length(outputs))
			if(use_cache == CACHE_USE.auto || project.onion_skin.enabled)
				cacheCurrentFrame(outputs[cache_index].getValue());
		}
		
		if(!IS_PLAYING) {
			array_foreach(inputs,  function(in, i) /*=>*/ { in.updateColor(getInputData(i)); });
			array_foreach(outputs, function(in, i) /*=>*/ { in.updateColor(in.getValue());   });
		}
		
		updatedOutTrigger.setValue(true);
		
		if(!manual_render_time && !is(self, Node_Collection)) render_time = get_timer() - render_timer;
		refreshNodePreview();
		
		LOG_BLOCK_END
	}
	
	doUpdate     = doUpdateFull;
	static getInputData      = function(i,d=0) /*=>*/ {return array_safe_get_fast(inputs_data, i, d)};
	
	static valueUpdate       = function(i=noone) /*=>*/ { onValueUpdate(i); onValueRefresh(); cacheCheck(); }
	static valueFromUpdate   = function(i=noone) /*=>*/ {
		onValueFromUpdate(i);
		onValueUpdate(i);
		onValueRefresh();
		
		if(auto_input && !LOADING && !APPENDING) 
			refreshDynamicInput();
		
		cacheCheck();
	}
	
	static onValueRefresh    = function(i=noone) /*=>*/ {}
	static onValueUpdate     = function(i=noone) /*=>*/ {}
	static onValueFromUpdate = function(i=noone) /*=>*/ {}
	
	static getDimension      = function() /*=>*/ {
		if(dimension_index < 0 || dimension_index >= array_length(inputs)) return PROJ_SURF;
		var _inp = inputs[dimension_index];
		
		if(is(_inp, __NodeValue_Surface))   return surface_get_dimension(_inp.getValue());
		if(is(_inp, __NodeValue_Dimension)) return _inp.getValue();
		return PROJ_SURF;
	}
	
	////- RENDER
	
	static isAnimated = function(frame = CURRENT_FRAME) {
		if(update_on_frame) return true;
		if(instanceBase)    return instanceBase.isAnimated();
		
		return array_any(inputs, function(inp,i) /*=>*/ {return inp.getAnim()});
	}
	
	static isActiveDynamic = function(frame = CURRENT_FRAME) {
		if(update_on_frame) return true;
		if(!rendered)       return true;
		if(instanceBase)    return true;
		
		force_requeue = false;
		
		var _rs = animation_range_start;
		var _re = animation_range_end;
		if(animation_range_start != infinity && animation_range_start != animation_range_end)
			if(frame < animation_range_start || frame > animation_range_end) return false;
		
		__temp_frame  = frame;
		if(array_any(inputs, function(inp,i) /*=>*/ {return inp.isActiveDynamic(__temp_frame)}))
			return true;
		
        return false;
	}
	
	static onTriggerRender = undefined
	static triggerRender   = function(resetSelf = true) {
		LOG_BLOCK_START
		if(global.FLAG.render == 1) LOG($"Trigger render for {getFullName()}");
		
		if(resetSelf) resetRender(false);
		
		if(renderAll) RenderAll();
		else {
			if(!IS_PLAYING)
				array_push(RENDER_LEAF, self);
			RenderPartial();
		}
		
		if(!IS_PLAYING) {
			if(is(group, Node_Collection)) group.triggerRender();
			
		} else if(!array_empty(inputs))
			array_foreach(inputs, function(n,i) /*=>*/ { n.__init_dynamic = true; return true; })
		
		for( var i = 0, n = array_length(instanceChild); i < n; i++ ) 
			instanceChild[i].triggerRender(resetSelf);
		
		if(onTriggerRender) onTriggerRender();
		LOG_BLOCK_END
	}
	
	static forwardPassiveDynamic = function() {
		rendered = false;
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _outp = outputs[i];
			
			array_foreach(_outp.getJunctionTo(), function(_t,_) /*=>*/ {
				if(!_t.node.active || !_t.node.renderActive) return false;
				
				if(has(_t, "from") && is(_t.from, Node_Group_Input)) {
					profile_log(3, $"Propagate passive dynamic to group io {_t.from}");
					_t.from.passiveDynamic = true;
					_t.from.rendered       = false;
				}
				
				profile_log(3, $"Propagate passive dynamic to {_t.node}");
				_t.node.passiveDynamic = true;
				_t.node.rendered       = false;
				
				return true;
			});
		}
	}
	
	static resetRender = function(_clearCache = false) { setRenderStatus(false); if(_clearCache) clearInputCache(); }
	
	static isLeaf = function(frame = CURRENT_FRAME) { return array_all(inputs, function(inp, i) /*=>*/ {return inp.value_from == noone}); }
	
	static isLeafList = function(list = noone) {
		INLINE 
		
		if(list == noone) return isLeaf();
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _inp = inputs[i].value_from;
			
			if(_inp != noone && array_exists(list, _inp.node)) 
				return false;
		}
		
		return true;
	}
	
	static isRenderActive = function() { return !is_instancer && renderActive; }
	
	static isRenderable = function(log = false) { // Check if every input is ready (updated)
		if(!active || !isRenderActive()) return false;
		
		for(var i = 0, n = array_length(inputs); i < n; i++) {
			if(inputs[i].isRendered()) continue;
			
			if(global.FLAG.render == 1) LOG($"→→ x Node {internalName} {inputs[i]} not rendered.");
			return false;
		}
		
		return true;
	}
	
	static setRenderStatus = function(result) {
		if(rendered == result) return;
		logNodeDebug($"Set render status for {getFullName()} : {result}", 3);
		
		rendered = result;
	}
	
	static onGetPreviousNodes = undefined;
	static getPreviousNodes   = function() {
		var prev = [];
		var prMp = {};
		var _n;
		
		if(attributes.show_update_trigger && updatedInTrigger.value_from) {
			_n = updatedInTrigger.value_from.node;
			
			if(!has(prMp, _n.node_id)) {
				array_push(prev, _n);
				prMp[$ _n.node_id] = 1;
			}
		}
		
		if(frameInput.value_from != noone) {
			_n = frameInput.value_from.node;
			if(!has(prMp, _n.node_id)) {
				array_push(prev, _n);
				prMp[$ _n.node_id] = 1;
			}
		}
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _in = inputs[i];
			
			if(_in.value_from != noone) {
				_n = _in.value_from.node;
				if(!has(prMp, _n.node_id)) {
					array_push(prev, _n);
					prMp[$ _n.node_id] = 1;
				}
			}
		}
		
		if(onGetPreviousNodes) onGetPreviousNodes(prev);
		return prev;
	}
	
	__nextNodes = noone;
	
	static getNextNodes = function() {
		if(__nextNodes != noone) return __nextNodes;
		var nodes = [];
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _ot = outputs[i];
			if(is(_ot, NodeValue) && !_ot.forward) continue;
			
			for( var j = 0, m = array_length(_ot.value_to); j < m; j++ ) {
				var _jto = _ot.value_to[j];
				if(_jto.value_from != _ot || !_jto.node.active) continue;
				array_push(nodes, _jto.node);
			}
		}	
		
		for( var i = 0, n = array_length(junc_meta); i < n; i++ ) {
			var _ot  = junc_meta[i];
			
			for( var j = 0, m = array_length(_ot.value_to); j < m; j++ ) {
				var _jto = _ot.value_to[j];
				if(_jto.value_from != _ot || !_jto.node.active) continue;
				array_push(nodes, _jto.node);
			}
		}
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			if(!inputs[i].bypass_use) continue;
			
			var _in = inputs[i].getBypassJunc();
			if(!_in.visible) continue;
			
			for( var j = 0, m = array_length(_in.value_to); j < m; j++ ) {
				var _jto = _in.value_to[j];
				if(_jto.value_from != _in || !_jto.node.active) continue;
				array_push(nodes, _jto.node);
			}
		}
		
		nodes = array_unique(nodes);
		__nextNodes = nodes;
		
		return nodes;
	}
	
	static getNextNodesRaw = function() {
		var nodes = [];
		
		for(var i = 0; i < array_length(outputs); i++) {
			var _ot = outputs[i];
			if(!is(_ot, NodeValue)) continue;
			if(!_ot.forward || _ot.type == VALUE_TYPE.node) continue;
			
			var _tos = _ot.getJunctionTo();
			for( var j = 0; j < array_length(_tos); j++ )
				array_push(nodes, _tos[j].node);
		}	
		
		for(var i = 0; i < array_length(inputs); i++) {
			var _in = inputs[i];
			if(!is(_in, NodeValue)) continue;
			if(!_in.bypass_use)     continue;
			
			var _tos = _in.getBypassJunc().getJunctionTo();
			for( var j = 0; j < array_length(_tos); j++ )
				array_push(nodes, _tos[j].node);
		}
		
		return nodes;
	}
	
	__getNodeChildList_cache   = {};
	__getNodeChildList_cacheId = "";
	
	static __getNodeChildList = function(_node, _arr) {
		if(_node == self) {
			array_push(_arr, self);
			return true;
		}
		
		var _prev = getPreviousNodes();
		for( var i = 0, n = array_length(_prev); i < n; i++ ) {
			if(_prev[i].__getNodeChildList(_node, _arr)) {
				array_push(_arr, self);
				return true;
			}
		}
		
		return false;
	}
	
	static getNodeChildList = function(_node) {
		if(__getNodeChildList_cacheId != project.nodeTopoID) 
			__getNodeChildList_cache = {};
		
		if(has(__getNodeChildList_cache, _node)) return __getNodeChildList_cache[$ _node];
		
		var _ind_self = array_find(project.nodeTopo, self);
		var _ind_node = array_find(project.nodeTopo, _node);
		if(_ind_self == -1 || _ind_node == -1) return noone;
		
		var _arr  = [];
		var _reach = __getNodeChildList(_node, _arr);
		if(_reach == false) _arr = noone;
		
		__getNodeChildList_cache[$ _node] = _arr;
		__getNodeChildList_cacheId = project.nodeTopoID;
		return _arr;
	}
	
	static onAnimationStart = function() { if(use_cache == CACHE_USE.auto && !isAllCached()) clearCache(); }
	static onAnimationEnd   = undefined;
	
	static postRender = undefined;
	
	////- DRAW
	
	static showMeta = function() { 
		var d = project.graphDisplay;
		return drawDimension != undefined 
				&& (d.node_meta_view == 1 || d.node_meta_view == 2 && attributes.show_preview)
				&& (d.show_dimension || d.show_compute); 
	} 
	
	static setDrawIcon = function(_icon = -1, _padd = true, _ind = 0) { 
		node_draw_icon_index = _ind; 
		node_draw_icon = _icon; 
		always_pad     = _padd; 
		return self; 
	}
	
	static setHeight = function() {
		w = attributes.node_width? attributes.node_width : min_w;
		if(SHOW_PARAM) w = attributes.node_param_width;
		
		if(!auto_height) return;
		
		var _ps = is_surface(getGraphPreviewSurface()) || preserve_height_for_preview;
		var _oo = array_safe_get(outputs, preview_channel, noone)
		var _ou = _oo != noone && _oo.type == VALUE_TYPE.surface;
		var _prev_surf = attributes.show_preview && preview_draw && (_ps || _ou);
		
		junction_draw_hei_y = SHOW_PARAM? 32 : 16;
		junction_draw_pad_y = SHOW_PARAM? attributes.preview_size : 24;
		
		var surf_h = min(w, attributes.preview_size);
		var _hi, _ho;
		
		if(SHOW_PARAM) {
			_hi = attributes.preview_size;
			_ho = 24;
			
		} else if(attributes.show_preview) {
			_hi = junction_draw_pad_y;
			_ho = junction_draw_pad_y;
			
		} else {
			junction_draw_hei_y = 16;
			junction_draw_pad_y = name_height / 2;
			
			_hi = name_height;
			_ho = name_height;
		}
		
		var _p = attributes.show_preview;
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			if(!inputs[i].isVisible()) continue;
			
			if(_p) _hi += junction_draw_hei_y;
			_p = true;
		}
		
		if(_p && auto_input && dummy_input) _hi += junction_draw_hei_y;
		var _p = attributes.show_preview;
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			if(!outputs[i].isVisible()) continue;
			
			if(_p) _ho += junction_draw_hei_y;
			_p = true;
		}
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			if(!inputs[i].bypass_use) continue;
			
			if(_p) _ho += junction_outp_hei_y;
			_p = true;
		}
		
		if(attributes.outp_meta) 
		for( var i = 0, n = array_length(junc_meta); i < n; i++ ) {
			if(!junc_meta[i].isVisible()) continue;
			
			if(_p) _ho += junction_draw_hei_y;
			_p = true;
		}
		
		h = max(attributes.show_preview? attributes.preview_size : name_height, _prev_surf * surf_h, _hi, _ho);
		if(attributes.node_height) h = max(h, attributes.node_height);
	}
	
	static setShowParameter = function(showParam) { attributes.show_parameter = showParam; return self; }
	
	static setPreviewable = function(prev) {
		if(attributes.show_preview == prev) return;
		
		attributes.show_preview = prev;
		y += attributes.show_preview? -16 : 16;
	}
	
	static setVisible = function(vis) { visible = vis; return self; }
	
	static pointIn = function(_x, _y, _mx, _my, _s, _panel) {
		var xx = x * _s + _x;
		var yy = y * _s + _y;
		
		var hh = h + showMeta() * 16;
		var x1 = xx + w  * _s;
		var y1 = yy + hh * _s;
		
		var _hov = point_in_rectangle(_mx, _my, xx, yy, x1, y1);
		
		if(key_mod_press(ALT) && !_hov && point_in_rectangle(_mx, _my, x1 - 24, y1 - 24, x1 + 24, y1 + 24)) { 
			_panel.node_hover_type = 1;
			_hov = true;
		}
		
		return _hov;
	}
	
	static cullCheck = function(_x, _y, _s, minx, miny, maxx, maxy) {
		var x0 = x * _s + _x;
		var y0 = y * _s + _y;
		var x1 = (x + w) * _s + _x;
		var y1 = (y + h) * _s + _y;
		
		draw_boundary[0] = minx;
		draw_boundary[1] = miny;
		draw_boundary[2] = maxx;
		draw_boundary[3] = maxy;
		
		draw_graph_culled = !rectangle_in_rectangle(minx, miny, maxx, maxy, x0, y0, x1, y1);
		return !draw_graph_culled;
	}
	
	static refreshNodeDisplay = function() {
		updateIO();
		setHeight();
		getJunctionList();
		setJunctionIndex();
		
		GraphRefresh();
		__preDraw_data.force = true;
	} 
	
	static refreshPreDraw = function() /*=>*/ { __preDraw_data.force = true; return self; }
	
	__preDraw_data = { 
		_x: undefined, 
		_y: undefined, 
		_w: undefined, 
		_h: undefined, 
		_s: undefined, 
		_p: undefined, 
		sp: undefined,
		av: undefined,
		force: false, 
	};
	
	static onPreDraw = undefined; // onPreDraw = function(_x, _y, _s, _iny, _outy) {}
	static preDraw   = function(_x, _y, _mx, _my, _s) {
		var xx = x * _s + _x;
		var yy = y * _s + _y;
		
		var _d   = __preDraw_data;
		var _upd = _d.force 
				|| _d._x != xx 
				|| _d._y != yy 
				|| _d._s != _s 
				|| _d._w != w 
				|| _d._h != h 
				|| _d._p != attributes.show_preview 
				|| _d.sp != attributes.show_parameter 
				|| _d.av != project.graphDisplay.avoid_label 
		
		_d._x = xx;
		_d._y = yy;
		_d._w = w;
		_d._h = h;
		_d._s = _s;
		_d._p = attributes.show_preview;
		_d.sp = attributes.show_parameter;
		_d.av = project.graphDisplay.avoid_label;
		
		_d.force = false;
		
		#region dummy
			_dummy = auto_input && dummy_input && PANEL_GRAPH.value_dragging;
			
			if(_dummy || _dummy_add_index != dummy_add_index) {
				getJunctionList();
				GraphRefresh();
			}
			
			_dummy_add_index = dummy_add_index;
			dummy_add_index  = noone;
			dummy_insert     = noone;
		#endregion
		
		if(!_upd && !_dummy) { // cache
			if(SHOW_PARAM) h = h_param;
			if(onPreDraw) onPreDraw(_x, _y, _s, _iy, _oy);
			return;
		}
		
		drawSetBbox(xx, yy, _s);
		
		var jun;
		
		var insp1 = insp1show();
		var insp2 = insp2show();
		var inspc = insp1 + insp2;
		var ind   = 1;
		
		if(insp1) { inspectInput1.x = xx + w * _s * ind / (inspc + 1); inspectInput1.y = yy; ind++; }
		if(insp2) { inspectInput2.x = xx + w * _s * ind / (inspc + 1); inspectInput2.y = yy; ind++; }
		
		updatedInTrigger.x  = xx;
		updatedInTrigger.y  = yy + name_height / 2 * _s;
		
		updatedOutTrigger.x = xx + w * _s;
		updatedOutTrigger.y = yy + name_height / 2 * _s;
		
		if(in_cache_len != array_length(inputDisplayList) || out_cache_len != array_length(outputs)) {
			refreshNodeDisplay();
			
			in_cache_len  = array_length(inputDisplayList);
			out_cache_len = array_length(outputs);
		}
		
		if(SHOW_PARAM) {
			var _junRy = attributes.preview_size + junction_draw_hei_y / 2;
			var _junSy = yy + _junRy * _s;
			
			_ix = xx;           _rix = x;
			_iy = _junSy;       _riy = y + _junRy;
			
			var _junRy = 24;
			var _junSy = yy + _junRy * _s;
			
			_ox = xx + w * _s;  _rox = x + w;
			_oy = _junSy;       _roy = y + _junRy;
			
		} else {
			var _junRy = junction_draw_pad_y;
			var _junSy = yy + _junRy * _s;
		
			_ix = xx;           _rix = x;
			_iy = _junSy;       _riy = y + _junRy;
			
			_ox = xx + w * _s;  _rox = x + w;
			_oy = _junSy;       _roy = y + _junRy;
			
		}
		
		__s  = _s;
		__mx = _mx;
		__my = _my;
		
		array_foreach(inputs,  function(jun,i) /*=>*/ { jun.x = _ix; jun.y = _iy; return true; });
		array_foreach(outputs, function(jun,i) /*=>*/ { jun.x = _ox; jun.y = _oy; return true; });
		
		inputDisplayGroup = [];
		_curr_group  = noone;
		_curr_index  = noone;
		
		_dummy_curr  = 0; 
		_dummy_start = 0;
		_dummy       = _dummy && key_mod_press(KCONTROL);
		if(_dummy) dummy_insert = 0;
		
		array_foreach(inputDisplayList, function(jun, i) /*=>*/ { 
			jun.x = _ix; jun.rx = _rix; 
			jun.y = _iy; jun.ry = _riy; 
			
			if(_dummy) {
				if(jun.index < input_fix_len)
					_dummy_start = max(_dummy_start, i + 1);
				
				var _jy = _iy - junction_draw_hei_y * __s * .5;
				
				if(!jun.is_dummy) 
					_dummy_curr = max(_dummy_curr, floor((jun.index - input_fix_len) / data_length) + 1);
				
				if(jun.index >= input_fix_len && __my > _jy) {
					dummy_add_index = i - _dummy_start;
					dummy_insert    = _dummy_curr;
				}
			}
			
			if(is_dynamic_input && !jun.is_dummy && jun.index >= input_fix_len) {
				var _ind = floor((jun.index - input_fix_len) / data_length);
				
				if(_ind != _curr_index || _curr_group == noone) {
					_curr_index = _ind;
					_curr_group = [ jun.x, jun.y, undefined, 0, jun.custom_color ?? jun.draw_fg ];
					
				} else if(_curr_group[2] == undefined) {
					_curr_group[2] = jun.y;
					array_push(inputDisplayGroup, _curr_group);
					
				} else 
					_curr_group[2] = max(_curr_group[2], jun.y);
			}
			
			if(jun.draw_group != undefined) {
				if(jun.draw_group != _curr_index || _curr_group == noone) {
					_curr_index = jun.draw_group;
					_curr_group = [ jun.x, jun.y, undefined, 0, jun.custom_color ?? jun.draw_fg ];
					
				} else if(_curr_group[2] == undefined) {
					_curr_group[2] = jun.y;
					array_push(inputDisplayGroup, _curr_group);
					
				} else 
					_curr_group[2] = max(_curr_group[2], jun.y);
					
				jun.draw_group_object = _curr_group;
			}
			
			_riy += junction_draw_hei_y;
			_iy  += junction_draw_hei_y * __s;
			
			return true;
		});
		
		array_foreach(outputDisplayList, function(jun, i) /*=>*/ { 
			jun.x = _ox; jun.rx = _rox; 
			jun.y = _oy; jun.ry = _roy; 
			
			if(jun.draw_group != undefined) {
				if(jun.draw_group != _curr_index || _curr_group == noone) {
					_curr_index = jun.draw_group;
					_curr_group = [ jun.x, jun.y, undefined, 0, jun.custom_color ?? jun.draw_fg ];
					
				} else if(_curr_group[2] == undefined) {
					_curr_group[2] = jun.y;
					array_push(inputDisplayGroup, _curr_group);
					
				} else 
					_curr_group[2] = max(_curr_group[2], jun.y);
					
				jun.draw_group_object = _curr_group;
			}
			
			_roy += junction_outp_hei_y; 
			_oy  += junction_outp_hei_y * __s; 
			
			return true;
		});
		
		if(SHOW_PARAM) h = h_param;
		if(onPreDraw) onPreDraw(_x, _y, _s, _iy, _oy);
	}
	
	static isHighlightingInGraph = function() { return !project.graphDisplay.highlight || active_draw_index == 0 || branch_drawing; }
	
	static getColor = function() { return attributes.color == -1? color : attributes.color; }
	
	static drawNodeBase = function(xx, yy, _s) { 
		var cc = colorMultiply(getColor(), COLORS.node_base_bg);
		var aa = .75 * (.25 + .75 * isHighlightingInGraph());
		var hh = h + showMeta() * 16;
		
		if(FILTER_ANIMATION && !isAnimated())
			aa = .25;
		
		draw_sprite_stretched_ext(bg_spr, 0, xx, yy, w * _s, hh * _s, cc, aa); 
	}
	
	static drawNodeOverlay = undefined; // static drawNodeOverlay = function(xx, yy, _mx, _my, _s) {}
	
	static drawSetBbox = function(xx, yy, _s) {
		var pad_label = (project.graphDisplay.avoid_label && draw_name) || always_pad;
		
		var x0 = xx;
		var x1 = xx + w * _s;
		var y0 = yy;
		var y1 = yy + h * _s;
		
		if(pad_label)  y0 += name_height * _s;
		if(SHOW_PARAM) y1  = yy + attributes.preview_size  * _s;
		
		x0 += max(draw_padding, draw_pad_w) * _s; 
		x1 -= max(draw_padding, draw_pad_w) * _s;
		y0 += max(draw_padding, draw_pad_h) * _s; 
		y1 -= max(draw_padding, draw_pad_h) * _s;
		
		var _w = x1 - x0;
		var _h = y1 - y0;
		
		var _xc = (x0 + x1) / 2;
		var _yc = (y0 + y1) / 2;
		
		_w *= project.graphDisplay.preview_scale / 100;
		_h *= project.graphDisplay.preview_scale / 100;
		
		x0 = _xc - _w / 2;
		x1 = _xc + _w / 2;
		y0 = _yc - _h / 2;
		y1 = _yc + _h / 2;
		
		return draw_bbox.fromPoints(x0, y0, x1, y1);
	}
	
	static drawNodeName = function(xx, yy, _s, _panel = noone) {
		var _name = renamed? display_name : name;
		if(_name == "") return;
		
		draw_name = true;
		
		var nodeC = colorMultiply(getColor(), COLORS.node_name_bg);
		var aa = (.25 + .5 * renderActive) * (.25 + .75 * isHighlightingInGraph());
		var nh = attributes.show_preview? name_height * _s : h * _s;
		var ba = aa;
		
		if(_panel && _panel.node_hovering == self) ba = .1;
		draw_sprite_stretched_ext(bg_spr, 3, xx, yy, w * _s, nh, nodeC, ba);
		
		var cc = renderActive? COLORS._main_text : COLORS._main_text_sub;
		
		if(PREFERENCES.node_show_render_status && !rendered)
			cc = isRenderable()? COLORS._main_value_positive : COLORS._main_value_negative;
		if(!reqpass)
			cc = COLORS._main_value_negative;
		
		aa += 0.25;
		
		var tx = xx + 4 * _s;
		var ty = round(yy + nh / 2);
		
		if(_panel && _panel.is_searching && _panel.search_string != "" && search_match == -9999)
			aa *= .15;
		if(FILTER_ANIMATION && !isAnimated()) 
			aa  = .25;
		
		var ic = instanceBase? THEME.node_instance_icon : icon;
		if(ic) {
			var _icx = tx + 6 * _s;
			var _ics = _s / THEME_SCALE * .8;
			var _icc = icon_blend ?? getColor();
			if(active_index != -1 && !active_value)
				_icc = COLORS._main_value_negative;
			
			BLEND_ALPHA_MULP
			gpu_set_texfilter(true);
			draw_sprite_ext(ic, 0, _icx, ty, _ics, _ics, 0, _icc, .75 * aa);
			if(sprite_get_number(ic) > 1) 
				draw_sprite_ext(ic, 1, _icx, ty, _ics, _ics, 0, c_white, .8);
			BLEND_NORMAL
			gpu_set_texfilter(false);
			
			tx += 16 * _s;
		}
		
		var _tx   = round(tx);
		var _ts   = _s * .275 / UI_SCALE;
		var _scis = gpu_get_scissor();
		
		gpu_set_scissor(xx, yy, w * _s - 4, nh);
		draw_set_text(f_sdf, fa_left, fa_center, cc, aa);
			BLEND_ALPHA_MULP
			
			if(THEME_VALUE.node_name_shadow) {
				draw_set_color(c_black); 
				draw_text_transformed(_tx+1, ty+1, _name, _ts, _ts, 0);
			}
			
			draw_set_color(cc);
			draw_text_transformed(_tx, ty, _name, _ts, _ts, 0);
			
			if(active_index != -1 && !active_value) draw_line_width(_tx, ty, _tx + string_width(_name) * _ts, ty, max(1, _s * 1));
			
			BLEND_NORMAL
		draw_set_alpha(1);
		gpu_set_scissor(_scis);
	}
	
	static drawJunctionWidget = function(_x, _y, _mx, _my, _s, _hover, _focus, _panel = noone) {
		var hover = noone;
		
		var _m = [ _mx, _my ];
		var pd = junction_draw_pad_y * _s;
		var wh = junction_draw_hei_y * _s;
		
		var ww = w * _s * 0.5;
		var wt = w * _s * 0.25;
		var wx = _x + w * _s - ww - 8 * _s;
		var lx = _x + 12 * _s;
		
		var jy = _y + attributes.preview_size * _s + wh / 2;
		
		var rx = _panel? _panel.x : 0;
		var ry = _panel? _panel.y : 0;
		
		var extY = 0;
		var drwT = _s > PREFERENCES.graph_zoom_simplify;
		var outY = 24;
		var _fnt = _s < 2? f_p4 : f_p3;
		
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++) {
			var jun = inputDisplayList[i];
			var wd  = jun.getGraphWidget();
			
			jun.y = jy;
			
			if(drwT) {
				draw_set_text(f_sdf, fa_left, fa_center, jun.color_display);
				draw_text_add(lx, jun.y, jun.getName(), _s * 0.25 / UI_SCALE);
				
			} else {
				draw_set_color(jun.color_display);
				draw_rectangle(lx, jun.y - 1 * _s, lx + wt, jun.y + 4 * _s, false);
			}
			
			if(!drwT || jun.value_from || !is(wd, widget)) {
				extY += junction_draw_hei_y;
				jy   += wh;
				continue;
			}
			
			var _param = jun.graphWidgetP ?? new widgetParam(0, 0, 0, 0, 0);
			jun.graphWidgetP = _param;
			
			_param.w    = ww;
			_param.h    = wh - 4 * _s;
			_param.x    = wx;
			_param.y    = jy - _param.h / 2;
			
			_param.data = jun.showValue();
			_param.m	= _m;
			_param.rx	= rx;
			_param.ry	= ry;
			_param.s    = wh;
			_param.font = _fnt;
			_param.color = getColor();
			
			wd.max_lines  = 2;
			wd.max_height = 64 * _s;
			
			wd.setInteract(wh > line_get_height(_fnt));
			wd.setFocusHover(_focus, _hover);
			var _h = wd.drawParam(_param);
			jun.graphWidgetH = _h / _s;
			
			extY += max(0, jun.graphWidgetH + 4);
			jy   += (jun.graphWidgetH + 4) * _s;
			
			if(wd.isHovering()) draggable = false;
		}
		
		for( var i = 0, n = array_length(outputs); i < n; i++ )
			outY += junction_outp_hei_y * outputs[i].isVisible();
		
		extY += bool(extY) * 4;
		h = max(outY, attributes.preview_size + extY);
		h_param = h;
	}
	
	static onCheckJunctions = undefined; // oncheckJunctions = function(_x, _y, _mx, _my, _s, _fast) {
	static checkJunctions = function(_x, _y, _mx, _my, _s, _fast = false) {
		var hover = noone;
		
		var _dy = junction_draw_hei_y * _s / 2;
		var _oy = 16 * _s / 2;
		var _dx = _fast? 6  * _s : _dy;
		
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++) {
			jun = inputDisplayList[i];
			
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
			if(jun.hover_in_graph) hover = jun;
		}
		
		preview_channel_temp = undefined;
		for(var i = 0, n = array_length(outputs); i < n; i++) {
			jun = outputs[i];
			if(!jun.isVisible()) continue;
			
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _oy, jun.x + _dx - 1, jun.y + _oy - 1);
			if(jun.hover_in_graph) {
				hover = jun;
				
				if(jun.type == VALUE_TYPE.surface)
					preview_channel_temp = i;
			}
		}
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			if(!inputs[i].bypass_use) continue;
			
			jun = inputs[i].getBypassJunc();
			if(!jun.visible) continue;
			
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
			if(jun.hover_in_graph) hover = jun;
		}
		
		if(insp1show()) {
			jun = inspectInput1;
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
			if(jun.hover_in_graph) hover = jun;
		}
		
		if(insp2show()) {
			jun = inspectInput2;
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
			if(jun.hover_in_graph) hover = jun;
		}
		
		if(attributes.show_update_trigger) {
			jun = updatedInTrigger;
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
			if(jun.hover_in_graph) hover = jun;
			
			jun = updatedOutTrigger;
			jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
			if(jun.hover_in_graph) hover = jun;
		}
		
		if(attributes.outp_meta) {
			for( var i = 0, n = array_length(junc_meta); i < n; i++ ) {
				jun = junc_meta[i];
				if(!jun.isVisible()) continue;
				
				jun.hover_in_graph = point_in_rectangle(_mx, _my, jun.x - _dx, jun.y - _dy, jun.x + _dx - 1, jun.y + _dy - 1);
				if(jun.hover_in_graph) hover = jun;
			}
		}
		
		if(onCheckJunctions) {
			var _h = onCheckJunctions(_x, _y, _mx, _my, _s, _fast);
			if(_h != noone) hover = _h;
		}
		
		return hover;
	}
	
	static drawJunctionGroups = function(_x, _y, _mx, _my, _s, _active, _crop = false, _alpha = .75) {
		if(_crop) {
			var _scs = gpu_get_scissor();
			gpu_set_scissor(_x, _y, w * _s, h * _s);
		}
		
		draw_set_circle_precision(64);
		
		var bc = COLORS._main_icon_dark;
		var fc = COLORS._main_icon;
		
		var _js = 16 * _s;
		for( var i = 0, n = array_length(inputDisplayGroup); i < n; i++ ) {
			var _gr  = inputDisplayGroup[i];
			
			var _gx  = _gr[0] - 1;
			var _gx0 = _gx - _js/2;
			var _gx1 = _gx + _js/2;
			
			var _gy0 = _gr[1] - 1 - _js/2;
			var _gy1 = _gr[2] - 1 + _js/2;
			
			var _gh  = _gy1 - _gy0;
			var _ghv = point_in_rectangle(_mx, _my, _gx0, _gy0, _gx1, _gy1);
			
			if(_active) {
				if(_ghv) setHOTKEY("Node", [Key(,MOD_KEY.shift), "Select Junction Group"]);
				_gr[3] = key_mod_press(SHIFT) && _ghv;
			}
			
			draw_sprite_stretched_ext(THEME.node_junction_group, 0, _gx0, _gy0,       _js, _js,           bc, _alpha);
			draw_sprite_stretched_ext(THEME.node_junction_group, 1, _gx0, _gy0 + _js, _js, _gh - _js * 2, bc, _alpha);
			draw_sprite_stretched_ext(THEME.node_junction_group, 2, _gx0, _gy1 - _js, _js, _js,           bc, _alpha);
			
			var _gc = _gr[3]? _gr[4] : fc;
			draw_sprite_stretched_ext(THEME.node_junction_group, 3, _gx0, _gy0,       _js, _js,           _gc, _alpha);
			draw_sprite_stretched_ext(THEME.node_junction_group, 4, _gx0, _gy0 + _js, _js, _gh - _js * 2, _gc, _alpha);
			draw_sprite_stretched_ext(THEME.node_junction_group, 5, _gx0, _gy1 - _js, _js, _js,           _gc, _alpha);
		}
		
		if(_crop) gpu_set_scissor(_scs);
	}
	
	static onDrawJunctionsFast = undefined; // onDrawJunctionsFast = function(_x, _y, _mx, _my, _s) {
	static drawJunctionsFast = function(_x, _y, _mx, _my, _s) {
		draw_set_circle_precision(4);
		
		var s1 = _s * 1.5, s4 = _s * 4.0;
		var jun;
		
		var aa = (FILTER_ANIMATION && !isAnimated())? .5 : 1; 
		draw_set_alpha(aa);
		
		var i = 0, n = array_length(inputDisplayList);
		repeat(n) {
			jun = inputDisplayList[i++];
			
			draw_set_color(jun.custom_color ?? jun.draw_fg);
			draw_rectangle(jun.x - s1, jun.y - s4, jun.x + s1, jun.y + s4, false);
		}
		
		preview_channel_temp = undefined;
		var i = 0, n = array_length(outputDisplayList);
		repeat(n) {
			jun = outputDisplayList[i++];
			
			draw_set_color(jun.custom_color ?? jun.draw_fg);
			draw_rectangle(jun.x - s1, jun.y - s4, jun.x + s1, jun.y + s4, false);
		}
		
		if(insp1show()) {
			jun = inspectInput1;
			draw_set_color(jun.draw_fg);
			draw_rectangle(jun.x - s4, jun.y - s1, jun.x + s4, jun.y + s1, false);
		}
		
		if(insp2show()) {
			jun = inspectInput2;
			draw_set_color(jun.draw_fg);
			draw_rectangle(jun.x - s4, jun.y - s1, jun.x + s4, jun.y + s1, false);
		}
		
		if(attributes.show_update_trigger) {
			jun = updatedInTrigger;
			draw_set_color(jun.draw_fg);
			draw_rectangle(jun.x - s1, jun.y - s1, jun.x + s1, jun.y + s1, false);
			
			jun = updatedOutTrigger;
			draw_set_color(jun.draw_fg);
			draw_rectangle(jun.x - s1, jun.y - s1, jun.x + s1, jun.y + s1, false);
		}
		
		if(attributes.outp_meta) {
			var i = 0, n = array_length(junc_meta);
			repeat(n) {
				jun = junc_meta[i++];
				if(!jun.isVisible()) continue;
				
				draw_set_color(jun.draw_fg);
				draw_rectangle(jun.x - s1, jun.y - s4, jun.x + s1, jun.y + s4, false);
			}
		}
		
		draw_set_alpha(1);
		
		if(onDrawJunctionsFast) onDrawJunctionsFast(_x, _y, _mx, _my, _s);
	}
		
	static onDrawJunctions = undefined; // onDrawJunctions = function(_x, _y, _mx, _my, _s) {
	static drawJunctions = function(_x, _y, _mx, _my, _s) {
		var aa = (FILTER_ANIMATION && !isAnimated())? .5 : 1; 
		
		var jun;
		for(var i = 0, n = array_length(inputDisplayList); i < n; i++)
			inputDisplayList[i].drawJunction(_s, _mx, _my, aa);
		
		preview_channel_temp = undefined;
		for(var i = 0, n = array_length(outputDisplayList); i < n; i++)
			outputDisplayList[i].drawJunction(_s, _mx, _my, aa);
		
		var a = key_mod_press(ALT);
		
		if(insp1show()) {
			var _jh = inspectInput1.hover_in_graph;
			var _jx = inspectInput1.x;
			var _jy = inspectInput1.y;
			var _js = a? THEME.node_junction_inspector_button : THEME.node_junction_inspector;
			if(_jh) setHOTKEY("Node", [Key(,MOD_KEY.alt), "Activate Action"]);
			
			var  ss = _s / (2 * THEME_SCALE);
			if(_jh && mouse_lclick() && a)
				ss *= .8;
			
			__draw_sprite_ext(_js, _jh, _jx, _jy, ss, ss, 0, c_white, 1);
			if(_jh && mouse_lpress() && a)
				insp1button.onClick();
		}
		
		if(insp2show()) {
			var _jh = inspectInput2.hover_in_graph;
			var _jx = inspectInput2.x;
			var _jy = inspectInput2.y;
			var _js = a? THEME.node_junction_inspector_button : THEME.node_junction_inspector;
			if(_jh) setHOTKEY("Node", [Key(,MOD_KEY.alt), "Activate Action"]);
			
			var  ss = _s / (2 * THEME_SCALE);
			if(_jh && mouse_lclick() && a)
				ss *= .8;
				
			__draw_sprite_ext(_js, _jh, _jx, _jy, ss, ss, 0, c_white, 1);
			if(_jh && mouse_lpress() && a)
				insp2button.onClick();
		}
		
		if(attributes.show_update_trigger) {
			updatedInTrigger.drawJunction(_s, _mx, _my, aa);
			updatedOutTrigger.drawJunction(_s, _mx, _my, aa);
		}
		
		if(attributes.outp_meta)
		for( var i = 0, n = array_length(junc_meta); i < n; i++ ) {
			jun = junc_meta[i];
			if(!jun.isVisible()) continue;
			
			jun.drawJunction(_s, _mx, _my, aa);
		}
		
		if(onDrawJunctions) onDrawJunctions(_x, _y, _mx, _my, _s);
	}
	
	static drawJunctionNames = function(_x, _y, _mx, _my, _s, _panel = noone) {
		var xx = x * _s + _x;
		var yy = y * _s + _y;
		
		var y0 = attributes.show_preview? yy + name_height * _s : yy;
		var y1 = yy + h * _s;
		
		var _hov = _panel.pHOVER && (_panel.node_hovering == noone || _panel.node_hovering == self);
		show_input_name   = _hov;
		show_output_name  = _hov;
		
		show_input_name   = show_input_name  && point_in_rectangle(_mx, _my, xx - (    12) * _s, y0, xx + (    12) * _s, y1);
		show_output_name  = show_output_name && point_in_rectangle(_mx, _my, xx + (w - 12) * _s, y0, xx + (w + 12) * _s, y1);
		
		show_input_name  |= show_input_name_force;
		show_output_name |= show_output_name_force;
		
		show_input_name_force  = false;
		show_output_name_force = false;
		
		if(_panel.value_dragging && _panel.node_hovering == self) {
			if(_panel.value_dragging.connect_type == CONNECT_TYPE.input)  show_output_name = true;
			if(_panel.value_dragging.connect_type == CONNECT_TYPE.output) show_input_name  = true;
		}
		
		__s  = _s;
		__mx = _mx;
		__my = _my;
		
		if(show_input_name) {
			array_foreach(inputDisplayList, function(i,_) /*=>*/ {return i.drawNameBG(__s)});
			array_foreach(inputDisplayList, function(i,_) /*=>*/ {return i.drawName(__s, __mx, __my)});
		}
		
		if(show_output_name) {
			array_foreach(outputDisplayList, function(i,_) /*=>*/ {return i.drawNameBG(__s)});
			array_foreach(outputDisplayList, function(i,_) /*=>*/ {return i.drawName(__s, __mx, __my)});
		}
		
		if(insp1show() && _panel.pHOVER && point_in_circle(_mx, _my, inspectInput1.x, inspectInput1.y, 10 * _s)) {
			inspectInput1.drawNameBG(_s);
			inspectInput1.drawName(_s, _mx, _my);
		}
		
		if(insp2show() && _panel.pHOVER && point_in_circle(_mx, _my, inspectInput2.x, inspectInput2.y, 10 * _s)) {
			inspectInput2.drawNameBG(_s);
			inspectInput2.drawName(_s, _mx, _my);
		}
	}
	
	static setJunctionIndex = function() {
		var drawLineIndex  = 1;
		__draw_outputs_len = 0;
		
		for(var i = 0, n = array_length(outputs); i < n; i++) {
			var _jun      = outputs[i];
			var connected = !array_empty(_jun.value_to);
			
			if(connected) __draw_outputs_len++;
		}
		
		var _ind = 0;
		for(var i = 0, n = array_length(outputs); i < n; i++) {
			var _jun      = outputs[i];
			var connected = !array_empty(_jun.value_to);
			
			if(connected) {
				_jun.drawLineIndex = 1 + (_ind > __draw_outputs_len / 2? (__draw_outputs_len - 1 - _ind) : _ind) * 0.5;
				_ind++;
			}
		}
		
		__draw_inputs = array_verify(__draw_inputs, array_length(inputs));
		var drawLineIndex = 1;
		__draw_inputs_len = 0;
		
		if(attributes.show_render_frame && frameInput.value_from != noone)
			__draw_inputs[__draw_inputs_len++] = frameInput;
		
		for(var i = 0, n = array_length(inputs); i < n; i++) {
			_jun = inputs[i];
			
			if(!is_struct(_jun) || _jun.value_from == noone || !_jun.value_from.node.active || !_jun.isVisible()) continue;
			__draw_inputs[__draw_inputs_len++] = _jun;
		}
		
		for( var i = 0; i < __draw_inputs_len; i++ ) {
			_jun = __draw_inputs[i];
			_jun.drawLineIndexRaw = i;
			_jun.drawLineIndex = 1 + (i > __draw_inputs_len / 2? (__draw_inputs_len - 1 - i) : i) * 0.5;
		}
	}
	
	static drawConnections = function(params = {}, _draw = true) { 
		if(!active) return undefined;
		
		var _hov, hovering = undefined;
		if(insp1show()) { _hov = inspectInput1.drawConnections(params, _draw); hovering ??= _hov; }
		if(insp2show()) { _hov = inspectInput2.drawConnections(params, _draw); hovering ??= _hov; }
		
		for( var i = 0; i < __draw_inputs_len; i++ ) {
			var _jun = __draw_inputs[i];
			if(_jun.bypass_use) _jun.getBypassJunc().drawBypass(params);
			
			_hov = _jun.drawConnections(params, _draw); 
			hovering ??= _hov;
		}
		
		if(attributes.show_update_trigger) {
			_hov = updatedInTrigger.drawConnections(params, _draw);  hovering ??= _hov;
			_hov = updatedOutTrigger.drawConnections(params, _draw); hovering ??= _hov;
		}
		
		return hovering;
	}
	
	static getDrawPreview = function() {
		_preview_channel_temp = preview_channel_temp;
		var surf = getGraphPreviewSurface();
		if(surf == noone) {
			preview_surface = noone;
			return;
		}
		
		preview_amount = array_safe_length(surf);
		if(is_array(surf)) {
			if(preview_amount == 0) return;
			surf = array_safe_get(surf, preview_index);
		}
		
		if(is(surf, dynaSurf))
			surf = surf.getSurface();
		
		preview_surface    = surf;
		preview_is_surface = is_just_surface(surf);
		if(!preview_is_surface) return;
		
		__preview_sw = surface_get_width_safe(preview_surface);
		__preview_sh = surface_get_height_safe(preview_surface);
	}
	static drawPreview    = function(xx, yy, _s) {
		if(preview_channel_temp != _preview_channel_temp) getDrawPreview();
		if(!reqpass || !preview_is_surface)  return;
		
		if(!surface_exists(preview_surface)) return;
		
		var bbox = draw_bbox;
		
		var _sw = __preview_sw;
		var _sh = __preview_sh;
		var _ss = min(bbox.w / _sw, bbox.h / _sh);
		
		var  aa = 1;
		if(FILTER_ANIMATION && !isAnimated()) aa = .5;
		
		__channel_pre(preview_surface);
		draw_surface_ext(preview_surface, bbox.xc - _sw * _ss / 2, bbox.yc - _sh * _ss / 2, _ss, _ss, 0, c_white, aa);
		__channel_pos(preview_surface);
	}
	
	static getNodeDimension = function() { 
		node_dimension_text = "";
		
		if(!preview_is_surface) {
			var otp = array_safe_get_fast(outputs, max(0, preview_channel));
			if(!is(otp, NodeValue)) return;
			
			var txt = "";
			var val = otp.getValue();
			var pnt = val;
			
			if(!is_array(pnt)) {
				node_dimension_text = "1";
				return;
			}
			
			while(is_array(pnt)) {
				if(txt != "") txt += " x ";
				txt += string(array_length(pnt));
				pnt  = array_safe_get(pnt, 0);
			}
			
			node_dimension_text = $"[{txt}]";
			return;
		}
		
		if(!is_surface(preview_surface)) {
			node_dimension_text = "";
			return;
		}
		
		var otp = array_safe_get_fast(outputs, max(0, preview_channel));
		if(!is(otp, NodeValue) || otp.type != VALUE_TYPE.surface) {
			node_dimension_text = "";
			return;
		}
		
		var pw = surface_get_width(preview_surface);
		var ph = surface_get_height(preview_surface);
		var fr = surface_get_format(preview_surface);
		
		var txt = $"[{pw} x {ph}";
		if(preview_amount) txt = $"{preview_amount} x {txt}";
		
		switch(fr) {
			case surface_rgba8unorm	 : break;
			case surface_rgba4unorm  : txt += " 4RGBA";  break;
			case surface_rgba16float : txt += " 16RGBA"; break;
			case surface_rgba32float : txt += " 32RGBA"; break;
			case surface_r8unorm     : txt += " 8BW";    break;
			case surface_r16float    : txt += " 16BW";   break;
			case surface_r32float    : txt += " 32BW";   break;
		}
		
		txt += "]";
		
		node_dimension_text = txt;
	}
	static drawDimension    = function(xx, yy, _s) {
		if(!project.graphDisplay.show_dimension && !project.graphDisplay.show_compute) return;
		draw_set_text(f_sdf_medium, fa_center, fa_top);
		
		var ts = _s * .275 / UI_SCALE;
		var tx = xx + w * _s / 2;
		var ty = yy + (h + 2) * _s;
		
		var hh = line_get_height() * ts;
		var vv = showMeta();
		if(!vv && project.graphDisplay.node_meta_view == 2) return;
		
		BLEND_ALPHA_MULP
		
		if(vv) {
			draw_set_color(COLORS._main_icon);
			draw_set_alpha(.3);
			draw_line(xx + 1, ty - 2 * _s, xx + w * _s - 1, ty - 2 * _s);
			draw_set_alpha(1);
		}
		
		if(project.graphDisplay.show_dimension) {
			draw_set_color(COLORS.panel_graph_node_dimension);
			var txt = node_dimension_text;
			
			if(vv) {
				draw_set_halign(fa_left);
				draw_text_transformed(xx + 4 * _s, round(ty), txt, ts, ts, 0);
				
			} else {
				draw_text_transformed(round(tx), round(ty), txt, ts, ts, 0);
				ty += hh - 2;
			}
		}
		
		if(project.graphDisplay.show_compute) {
			var rt = 0, unit = "";
			
			if(render_time == 0) {
				draw_set_color(COLORS._main_text_sub);
				unit = "us";
				
			} else if(render_time < 1000) {
				rt   = round(render_time / 10) * 10;
				unit = "us";
				draw_set_color(COLORS.speed[2]);
				
			} else if(render_time < 1000_000) {
				rt   = string_format(render_time / 1000, -1, 2);
				unit = "ms";
				draw_set_color(COLORS.speed[1]);
				
			} else {
				rt   = string_format(render_time / 100_0000, -1, 2);
				unit = "s";
				draw_set_color(COLORS.speed[0]);
			}
			
			if(render_cached) draw_set_color(COLORS._main_text_sub);
			
			if(vv) {
				draw_set_halign(fa_right);
				draw_text_transformed(xx + (w - 4) * _s, round(ty), $"{rt} {unit}", ts, ts, 0);
				
			} else {
				draw_text_transformed(round(tx), round(ty), $"{rt} {unit}", ts, ts, 0);
				
			}
			
		}
		
		BLEND_NORMAL
	}
	
	static refreshNodePreview = function() { 
		getDrawPreview();
		getNodeDimension(); 
	}
	
	static drawPreviewBackground = undefined; // static drawPreviewBackground = function(_x, _y, _mx, _my, _s) {}
	static drawNodeBehind = undefined; // static drawNodeBehind = function(_x, _y, _mx, _my, _s) {}
	static onDrawNode     = undefined; // static onDrawNode     = function(xx, yy, _mx, _my, _s, _hover, _focus) {}
	static onDrawHover    = undefined; // static onDrawHover    = function(xx, yy, _mx, _my, _s, _hover = false, _focus = false) {}
	static drawNodeBG     = undefined; // static drawNodeBG     = function(_x, _y, _mx, _my, _s) {}
	static drawNodeFG     = undefined; // static drawNodeFG     = function(_x, _y, _mx, _my, _s, _panel = noone) {}
	
	////- =Draw Node
	static drawNode    = function(_draw, _x, _y, _mx, _my, _s, _panel = noone, _deco = true) { 
		var xx = x * _s + _x + 1;
		var yy = y * _s + _y + 1;
		var hh = h + showMeta() * 16;
		
		var _ww = w  * _s;
		var _hh = hh * _s;
		
		preview_mx = _mx;
		preview_my = _my;
		
		if(_deco && value_validation[VALIDATION.error])
			draw_sprite_stretched_ext(THEME.node_glow_border, 0, xx-ui(8), yy-ui(8), _ww+ui(16), _hh+ui(16), COLORS._main_value_negative, 1);
		
		drawNodeBase(xx, yy, _s);
		draggable = true;
		
		var _hover = false, _focus = false;
		if(_panel) {
			_hover = _panel.node_hovering     == self;
			_focus = _panel.getFocusingNode() == self;
		}
		
		if(attributes.show_preview) {
			if(preview_draw) 
				drawPreview(xx, yy, _s);
			
			if(node_draw_icon != undefined) {
				if(node_draw_icon == -1)
					draw_sprite_bbox_uniform(getMetaSpr(), 0, draw_bbox, c_white, 1, true);
				
				if(node_draw_icon != -1)
					draw_sprite_bbox_uniform(node_draw_icon, node_draw_icon_index, draw_bbox, c_white, 1, true);
			}
			
			if(onDrawNode) {
				try { onDrawNode(xx, yy, _mx, _my, _s, _hover, _focus); }
				catch(e) { log_warning("NODE onDrawNode", exception_print(e)); }
			}
		} 
		
		if(SHOW_PARAM) drawJunctionWidget(xx, yy, _mx, _my, _s, _hover, _focus, _panel);
		
		draw_name = false;
		if((attributes.show_preview && _s >= 0.5) || (!attributes.show_preview && h * _s >= name_height * .5)) 
			drawNodeName(xx, yy, _s, _panel);
		
		if(attributes.annotation != "") {
			draw_set_text(f_sdf_medium, fa_left, fa_bottom, attributes.annotation_color);
			var _ts = _s * attributes.annotation_size;
			
			BLEND_ADD
			draw_text_ext_transformed(xx, yy - 4  * _s, attributes.annotation, -1, (w + 8) * _s / _ts, _ts, _ts, 0);
			BLEND_NORMAL
		}
		
		if(THEME_VALUE.node_border) draw_sprite_stretched_ext(bg_spr, 1, xx, yy, _ww, _hh, COLORS.node_border, 1);
		if(bg_spr_add > 0) draw_sprite_stretched_add(bg_spr, 1, xx, yy, _ww, _hh, getColor(), bg_spr_add);
		
		active_drawing = active_draw_index > -1;
		if(_deco && active_draw_index > -1) {
			switch(active_draw_index) {
				case 1 :  draw_sprite_stretched_ext(bg_spr, 2, xx, yy, _ww, _hh, COLORS.node_border_context, 1);   break;
				case 2 :  draw_sprite_stretched_ext(bg_spr, 2, xx, yy, _ww, _hh, COLORS.node_border_file_drop, 1); break;
				default : draw_sprite_stretched_ext(bg_spr, 2, xx, yy, _ww, _hh, COLORS._main_accent, 1);
			}
			
			if(active_draw_anchor) draw_sprite_stretched_add(bg_spr, 2, xx, yy, _ww, _hh, COLORS._main_accent, .5);
			
			if(_panel && _panel.pHOVER && key_mod_press(ALT)) { 
				var x1 = xx + _ww;
				var y1 = yy + _hh;
				var ss = ui(12);
				
				var hv = point_in_rectangle(_mx, _my, x1-ss, y1-ss, x1+ss, y1+ss);
				var cc = hv? COLORS._main_accent : COLORS._main_icon;
				
				draw_sprite_ui_uniform(THEME.anchor_scale, 0, x1, y1, 1, cc);
			}
			
			active_draw_anchor = false;
			active_draw_index  = -1;
		}
		
		if(_deco && draw_droppable) {
			var _dx = xx - 2 * _s;
			var _dy = yy - 2 * _s;
			var _dw = _ww + 4 * _s;
			var _dh = _hh + 4 * _s;
			
			draw_sprite_stretched_ext(THEME.color_picker_box, 0, _dx, _dy, _dw, _dh, COLORS._main_value_positive, 1);
			draw_droppable = false;
		}
		
		if(_deco && value_validation[VALIDATION.error])
			draw_sprite_stretched_ext(bg_spr, 2, xx, yy, _ww, _hh, COLORS._main_value_negative, 1);
		
		if(drawNodeOverlay) drawNodeOverlay(xx, yy, _mx, _my, _s);
	}
	static drawBadge   = function(_x, _y, _s) {
		var bPreview = bool(previewing);
		var bInspect = bool(inspecting);
		var bTool    = group != noone && group.toolNode == self;
		
		var _full    = attributes.show_preview && w * _s > 64;
		var _scale   = UI_SCALE;
		
		if(_full) {
			var xx = x * _s + _x + w * _s;
			var yy = y * _s + _y;
			var xw = 22 * _scale;
			
			if(bPreview) { draw_sprite_ui_uniform(THEME.node_state, bool(is_3D) * 3, xx, yy); xx -= xw; }
			if(bInspect) { draw_sprite_ui_uniform(THEME.node_state, 1,               xx, yy); xx -= xw; }
			if(bTool)    { draw_sprite_ui_uniform(THEME.node_state, 2,               xx, yy); xx -= xw; }
			
		} else {
			var xx = _x + _s * (x + w - 10);
			var yy = _y + _s *  y;
			
			var ss = .5 * _s;
			var xw = 12 * _s * _scale;
			
			gpu_set_tex_filter(true);
			if(bPreview) { draw_sprite_ui_uniform(THEME.circle_16, 0, xx, yy, ss, CDEF.orange); xx -= xw; }
			if(bInspect) { draw_sprite_ui_uniform(THEME.circle_16, 0, xx, yy, ss, CDEF.lime);   xx -= xw; }
			if(bTool)    { draw_sprite_ui_uniform(THEME.circle_16, 0, xx, yy, ss, CDEF.blue);   xx -= xw; }
			gpu_set_tex_filter(false);
		}
		
		inspecting = false;
		previewing = 0;
	} 
	static drawBranch  = function(_depth = 0) {
		if(branch_drawing) return;
		branch_drawing = true;
		
		if(!project.graphConnection.line_highlight_all && _depth == 1) return;
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			if(inputs[i].value_from == noone) continue;
			inputs[i].value_from.node.drawBranch(_depth + 1);
		}
	}
	static drawActive  = function(_ind   = 0) {
		active_draw_index = max(active_draw_index, _ind);
		if(project.graphDisplay.highlight) drawBranch();
	}
	
	static drawOverlayInput = function(hv) {
		hv = hv ?? false;
		w_hovering  = w_hovering || bool(hv); 
		w_hoverable = w_hoverable && !hv;
		return hv;
	}
	
	static doDrawOverlay = function(_hover, _active, _x, _y, _s, _mx, _my, _params = {}) { 
		w_hovering     = false; 
		w_hoverable    = _hover;
		w_active       = _active;
		__preview_bbox = getPreviewBoundingBox();
		
		try {
			var _hv = drawOverlay(_hover, _active, _x, _y, _s, _mx, _my, _params);
			if(_hv != undefined) w_hovering = w_hovering || _hv;
		} catch(e) { log_warning($"{toString()}, drawOverlay", exception_print(e)); }
		
		attribute_drawOverlay(_hover, _active);
		for( var i = 0, n = array_length(preview_overlay_inputs); i < n; i++ ) 
			drawOverlayInput(preview_overlay_inputs[i].drawOverlay(w_hoverable, _active, _x, _y, _s, _mx, _my));
		
		return w_hovering;
	}
	static drawOverlay   = function(_hover, _active, _x, _y, _s, _mx, _my, _params = {}) {}
	
	static drawOverlayTransform      = undefined; // function(_node) { return noone; }
	static drawOverlayChainTransform = function(_node) {
		var _ch = getNodeChildList(_node);
		var _tr = [ 0, 0, 1, 1, 0 ];
		if(_ch == noone) return _tr;
		
		for( var i = 0, n = array_length(_ch) - 1; i < n; i++ ) {
			var _nod = _ch[i + 1];
			if(_nod.drawOverlayTransform == undefined) continue;
			
			var _trn = _nod.drawOverlayTransform(_ch[i]);
			if(!is_array(_trn)) continue;
			
			_tr[0]  = (_trn[0] + _tr[0]) * _tr[2];
			_tr[1]  = (_trn[1] + _tr[1]) * _tr[2];
			_tr[2] *= _trn[2];
		}
		
		return _tr;
	}
	
	static drawPreviewToolOverlay = undefined; // function(_hover, _active, _mx, _my, _panel) { return false; }
	static drawAnimationTimeline  = undefined; // function(_w, _h, _s) {}
	static drawTimeline           = undefined; // function(_x, _y, _s, _mx, _my, _panel) {}
	static drawProcessShort       = undefined; // function(cx, cy, cw, ch, _prog) {}
	
	////- PREVIEW
	
	static getPreviewValues = function() {
		if(preview_channel < 0) return array_safe_get(temp_surface, -preview_channel-1, noone);
		if(preview_channel >= array_length(outputs)) return noone;
		
		var _type = outputs[preview_channel].type;
		if(_type != VALUE_TYPE.surface && _type != VALUE_TYPE.dynaSurface)
			return noone;
		
		var val = outputs[preview_channel].getValue();
		if(is(val, dynaSurf)) val = array_safe_get_fast(val.surfaces, 0, noone);
		return val;
	}
	
	static getPreviewBoundingBox = function() {
		var _surf = getPreviewValues();
		if(is_array(_surf)) 
			_surf = array_safe_get_fast(_surf, preview_index, noone);
		
		if(!is_surface(_surf)) return new BBOX().fromWH(0, 0, PROJ_SURF_W, PROJ_SURF_H);
		return new BBOX().fromWH(preview_x, preview_y, surface_get_width_safe(_surf), surface_get_height_safe(_surf));
	}
	
	__preview_bbox = new BBOX();
	static getPreviewBoundingBoxExpanded = function() /*=>*/ {return __preview_bbox};
	
	__shortProgress       = 0;
	__shortPreviewSurface = undefined;
	static getShortsPreviewSurface = function(_channel) {
		var _dim  = getDimension(preview_index);
		
		var _outp = outputs[_channel];
		var _outv = _outp.getValue();
		
		switch(_outp.type) {
			case VALUE_TYPE.pathnode : 
				if(!is_path(_outv)) break;
				
				__shortPreviewSurface = surface_verify(__shortPreviewSurface, _dim[0], _dim[1]);
				surface_set_target(__shortPreviewSurface);
					DRAW_CLEAR
					
					var _res = 64;
					var __p  = new PathPoint();
					var ox, oy, nx, ny;
					var lamo = _outv.getLineCount();
					
					draw_set_color(COLORS._main_accent);
					for( var j = 0; j < lamo; j++ ) 
					for( var i = 0; i <= _res; i++ ) {
						var t = i / _res * __shortProgress;
						__p = _outv.getPointRatio(t, j, __p);
						
						nx = __p.x;
						ny = __p.y;
						
						if(i) draw_line_round(ox, oy, nx, ny, ui(1));
						
						ox = nx;
						oy = ny;
					}
				surface_reset_target();
				return __shortPreviewSurface;
				
			case VALUE_TYPE.armature : 
				if(!is(_outv, __Bone)) break;
				
				__shortPreviewSurface = surface_verify(__shortPreviewSurface, _dim[0], _dim[1]);
				surface_set_target(__shortPreviewSurface);
					DRAW_CLEAR
					
					var _points = _outv.toPoints();
					var namo = array_length(_points) / 3;
					var pamo = namo;
					
					draw_set_color(COLORS._main_accent);
					for( var i = 0; i < namo; i++ ) {
						var _p0 = _points[i*3 + 1];
						var _p1 = _points[i*3 + 2];
						var _pr = clamp(pamo - i, 0, 1);
						if(_pr <= 0) continue;
						
						var x0 = _p0.x;
						var y0 = _p0.y;
						var x1 = lerp(_p0.x, _p1.x, _pr);
						var y1 = lerp(_p0.y, _p1.y, _pr);
						
						draw_line_round(x0, y0, x1, y1, ui(1));
					}
					
					for( var i = 0; i < namo; i++ ) {
						var _p0 = _points[i*3 + 1];
						var _p1 = _points[i*3 + 2];
						var _pr = clamp(pamo - i, 0, 1);
						if(_pr <= 0) continue;
						
						var x0 = _p0.x;
						var y0 = _p0.y;
						var x1 = lerp(_p0.x, _p1.x, _pr);
						var y1 = lerp(_p0.y, _p1.y, _pr);
						
						draw_set_color(c_white);
						draw_circle(x0-1, y0-1, 2, false);
						draw_circle(x1-1, y1-1, 2, false);
						
						draw_set_color(COLORS._main_accent);
						draw_circle_border(x0, y0, 2, 1);
						draw_circle_border(x1, y1, 2, 1);
					}
				surface_reset_target();
				return __shortPreviewSurface;
				
			case VALUE_TYPE.particle : 
				if(!is(_outv, pSystem_Particles)) break;
				__shortPreviewSurface = surface_verify(__shortPreviewSurface, _dim[0], _dim[1]);
			
				surface_set_target(__shortPreviewSurface);
					DRAW_CLEAR
					_outv.drawOverlay(false, false, 0, 0, 1, 0, 0, { size : 3 });
				surface_reset_target();
					
				return __shortPreviewSurface;
				
			case VALUE_TYPE.struct : 
				if(_outp.custom_type == global.MKTREE_JUNC) {
					__shortPreviewSurface = surface_verify(__shortPreviewSurface, _dim[0], _dim[1]);
					
					if(!is_array(_outv)) _outv = [_outv];
					
					surface_set_target(__shortPreviewSurface);
						DRAW_CLEAR
						for( var i = 0, n = array_length(_outv); i < n; i++ ) 
							_outv[i].draw();
					surface_reset_target();
					
					return __shortPreviewSurface;
					
				} else if(_outp.custom_type == global.MKBLAST_JUNC) {
					__shortPreviewSurface = surface_verify(__shortPreviewSurface, _dim[0], _dim[1]);
					
					surface_set_target(__shortPreviewSurface);
						DRAW_CLEAR
						for( var i = 0, n = array_length(_outv); i < n; i++ ) 
							_outv[i].drawUI();
					surface_reset_target();
					
					return __shortPreviewSurface;
					
				}
				
				break;
		}
		
		return getGraphPreviewSurface();
	}
	
	static getGraphPreviewSurface = function() { 
		var _node = array_safe_get(outputs, max(0, preview_channel_temp ?? preview_channel));
		if(!is(_node, NodeValue)) return noone;
		
		switch(_node.type) {
			case VALUE_TYPE.surface :
			case VALUE_TYPE.dynaSurface :
				return _node.showValue();
		}
		
		return noone;
	}
	
	static drawPreviewPanel = function(_panel) {}
	
	////- TOOLS
	
	toolSetting = function(_name, _widg, _key, _attr, _tool = "") /*=>*/ {return [_name, _widg, _key, _attr, _tool]};
	
	static isNotUsingTool = function() { var t = PANEL_PREVIEW.tool_current; return t == noone || t.ctx != instanceof(self); }
	static isUsingTool    = function(i = undefined, subt = noone) {
		if(tools == -1)    return false;
		
		var t = PANEL_PREVIEW.tool_current;
		if(t == noone)     return false; // not using any tool
		if(i == undefined) return true;  // check for any tool
		
		if(is_real(i)     && t != tools[i])               return false;
		if(is_string(i)   && t.getName(t.selecting) != i) return false;
		if(is(i,NodeTool) && i != t)                      return false;
		
		return subt == noone || t.selecting == subt;
	}
	
	static getUsingToolName   = function() { 
		var _tool  = PANEL_PREVIEW.tool_current;
		return _tool == noone? "" : _tool.getName(_tool.selecting);
	}
	
	static getToolNode        = undefined;
	static getToolSettings    = function() /*=>*/ {return tool_settings};
	static showTool           = function() /*=>*/ {return tools != -1 || toolShow};
	static drawPreviewToolbar = noone;
	
	static selectAll   = undefined;
	static selectClear = undefined;
	
	////- INSTANCE
	
	static setInstance = function(n = undefined) /*=>*/ { 
		if(instanceBase) array_remove(instanceBase.instanceChild, self);
		
		if(n == undefined) {
			instanceBase = n;
			return;
		}
		
		instanceBase = n.instanceBase ?? n; 
		if(instanceBase) 
			array_push(instanceBase.instanceChild, self);
			
		return self; 
	}
	
	////- CACHE
	
	use_cache     = CACHE_USE.none;
	preview_cache = [];
	cached_output = [];
	cache_result  = [];
	cache_index   = 0;
	cache_group   = noone;
	clearCacheOnChange = true;
	
	static checkCache = function() {
		if(use_cache == CACHE_USE.manual) return;
		
		use_cache = attributes.cache? CACHE_USE.auto : CACHE_USE.none;
		buttonCacheClear.visible = bool(use_cache);
		if(!attributes.cache) clearCache();
		
	} run_in(1, function() /*=>*/ {return checkCache()});
	
	static setCacheAuto = function() {
		use_cache = CACHE_USE.auto;
		attributes.cache = true;
		checkCache();
	}
	
	static setCacheManual = function() {
		use_cache = CACHE_USE.manual;
		array_remove(attributeEditors, attrCacheEdit);
	}
	
	static isAllCached = function() {
		for( var i = 0; i < TOTAL_FRAMES; i++ )
			if(!cacheExist(i)) return false;
		return true;
	}
	
	static cacheCheck = function() {
		INLINE
		
		if(cache_group) cache_group.enableNodeGroup();
		if(group != noone) group.cacheCheck();
	}
	
	static getAnimationCacheExist = function(f) /*=>*/ {return cacheExist(f)};
	
	static clearInputCache = function() {
		for( var i = 0; i < array_length(inputs); i++ )
			inputs[i].cache_value[0] = false;
	}
	
	static cacheArrayCheck = function() {
		cached_output = array_verify(cached_output, TOTAL_FRAMES + 1);
		cache_result  = array_verify(cache_result,  TOTAL_FRAMES + 1);
		preview_cache = array_verify(preview_cache, TOTAL_FRAMES + 1);
	}
	
	static cacheCurrentFrame = function(_val, _frame = CURRENT_FRAME) {
		if(_frame < 0 || _frame >= array_length(cached_output)) return;
		
		surface_array_free(cached_output[_frame]);
		cached_output[_frame] = surface_array_clone(_val);
		
		array_safe_set(cache_result, _frame, true);
		return cached_output[_frame];
	}
	
	static cacheExist = function(_frame = CURRENT_FRAME) {
		if(_frame < 0 || _frame >= min(array_length(cache_result), array_length(cached_output))) return false;
		return array_safe_get_fast(cache_result, _frame, false);
	}
	
	static getCacheFrame = function(_frame = CURRENT_FRAME) {
		return cacheExist(_frame)? array_safe_get_fast(cached_output, _frame) : noone;
	}
	
	static recoverCache = function(_frame = CURRENT_FRAME) {
		if(!cacheExist(_frame)) return false;
		
		var _s = cached_output[CURRENT_FRAME];
		if(cache_index >= array_length(outputs)) return false;
		
		outputs[cache_index].setValue(_s);
		return true;
	}
	
	static onClearCache = undefined;
	static clearCache   = function(_force = false) {
		clearInputCache();
		if(onClearCache) onClearCache();
		
		if(!_force) {
			if(!use_cache)          return;
			if(!clearCacheOnChange) return;
			if(!isRenderActive())   return;
		}
		
		surface_array_free(cached_output);
		array_map_ext(cached_output, function() /*=>*/ {return undefined});
		array_map_ext(cache_result,  function() /*=>*/ {return false});
	}
	
	static clearCacheForward = function() {
		if(!isRenderActive()) return;
		
		clearCache();
		var arr = getNextNodesRaw();
		for( var i = 0, n = array_length(arr); i < n; i++ )
			arr[i].clearCacheForward();
	}
	
	static cachedPropagate = function(_group = group) {
		if(group != _group) return;
		setRenderStatus(true);
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _input = inputs[i];
			if(_input.value_from == noone) continue;
			
			_input.value_from.node.cachedPropagate(_group);
		}
	}
	
	static clearInputCache = function() {
		for( var i = 0; i < array_length(inputs); i++ ) {
			if(!is(inputs[i], NodeValue)) continue;
			inputs[i].resetCache();
		}
	}
	
	////- SERIALIZE
	
	static serialize = function(scale = false, preset = false) {
		if(!active) return;
		
		var _map = {};
		
		_map.version = SAVE_VERSION;
		if(!visible)     _map.visible      = visible;
		if(is_instancer) _map.is_instancer = is_instancer;
		
		if(!preset) {
			_map.id	     = node_id;
			_map.name	 = display_name;
			_map.iname	 = internalName;
			_map.x		 = x;
			_map.y		 = y;
			_map.type    = itype == noone? instanceof(self) : itype;
			if(preview_channel != 0)
				_map.prevCh  = preview_channel;
			
			if(group != noone)          _map.group = group.node_id;
			if(inline_context != noone) _map.ictx  = inline_context.node_id;
			
			if(!renderActive)    _map.render         = renderActive;
			if(inspector_scroll) _map.insp_scr       = inspector_scroll;
			
			if(!SERIALIZE_STRIP)
				_map.insp_col = variable_clone(inspector_collapse);
		}
		
		var _attr = attributeSerialize();
		var attri = struct_append(variable_clone(attributes), _attr); 
		
		#region attribute stripping // TODO : make it an array
			if(struct_try_get(attri, "color_depth")         == 3)     struct_remove(attri, "color_depth");
			if(struct_try_get(attri, "interpolate")         == 1)     struct_remove(attri, "interpolate");
			if(struct_try_get(attri, "oversample")          == 1)     struct_remove(attri, "oversample");
			if(struct_try_get(attri, "node_width")          == 0)     struct_remove(attri, "node_width");
			if(struct_try_get(attri, "node_height")         == 0)     struct_remove(attri, "node_height");
			if(struct_try_get(attri, "node_param_width")    == 192)   struct_remove(attri, "node_param_width");
			if(struct_try_get(attri, "outp_meta")           == false) struct_remove(attri, "outp_meta");
			
			if(struct_try_get(attri, "annotation")          == "")                    struct_remove(attri, "annotation");
			if(struct_try_get(attri, "annotation_size")     == .4)                    struct_remove(attri, "annotation_size");
			if(struct_try_get(attri, "annotation_color")    == COLORS._main_text_sub) struct_remove(attri, "annotation_color");
			
			if(struct_try_get(attri, "color")               == -1)    struct_remove(attri, "color");
			if(struct_try_get(attri, "update_graph")        == true)  struct_remove(attri, "update_graph");
			if(struct_try_get(attri, "show_update_trigger") == false) struct_remove(attri, "show_update_trigger");
			if(struct_try_get(attri, "array_process")       == 0)     struct_remove(attri, "array_process");
			
			if(SERIALIZE_STRIP) {
				struct_remove(attri, "show_timeline");
				struct_remove(attri, "show_parameter");
				struct_remove(attri, "preview_size");
				struct_remove(attri, "process");
				struct_remove(attri, "timeline_hide");
				struct_remove(attri, "cache");
				struct_remove(attri, "color_depth");
				struct_remove(attri, "interpolate");
				struct_remove(attri, "oversample");
				struct_remove(attri, "resizeManual");
				struct_remove(attri, "color_depth");
				struct_remove(attri, "show_render_frame");
				struct_remove(attri, "show_preview");
			}
			
			if(struct_names_count(attri)) _map.attri = attri;
		#endregion	
		
		if(is(panel_custom_data, Panel_Custom_Data))
			_map.panel_custom_data = panel_custom_data.serialize();
		
		_map.attriTool = variable_clone(tool_attribute);
		
		if(is_dynamic_input) {
			_map.input_fix_len  = input_fix_len;
			_map.data_length    = data_length;
		}
		
		var _inputs = [];
		for(var i = 0, n = array_length(inputs); i < n; i++) {
			var _inDat = inputs[i].serialize(scale, preset);
			_inputs[i] = _inDat;
		}
		_map.inputs = _inputs;
		
		var _outputs = [];
		for(var i = 0; i < array_length(outputs); i++)
			array_push(_outputs, outputs[i].serialize(scale, preset));
		_map.outputs = _outputs;
		
		var _trigger = [];
		_trigger[0] = inspectInput1.serialize(scale, preset);
		_trigger[1] = inspectInput2.serialize(scale, preset);
		_trigger[2] = updatedInTrigger.serialize(scale, preset);
		_trigger[3] = updatedOutTrigger.serialize(scale, preset);
		_trigger[4] = frameInput.serialize(scale, preset);
		_map.inspectInputs = _trigger;
		
		var _outMeta = [];
		for(var i = 0, n = array_length(junc_meta); i < n; i++)
			_outData[i] = junc_meta[i].serialize(scale, preset);
		
		if(!array_empty(_outMeta)) _map.outputMeta    = _outMeta;
		if(renamed)                _map.renamed       = renamed;
		if(renamedManual)          _map.renamedManual = renamedManual;
		if(instanceBase)           _map.instanceBase  = instanceBase.node_id;
		
		doSerialize(_map);
		processSerialize(_map);
		
		return _map;
	}
	
	static attributeSerialize = function( ) /*=>*/ { return {}; }
	static doSerialize		  = function(m) /*=>*/ {}
	static processSerialize   = function(m) /*=>*/ {}
	
	////- DESERIALIZE
	
	static deserialize = function(_map, scale = false, preset = false) {
		if(preset) LOADING_VERSION = _map[$ "version"] ?? SAVE_VERSION;
		
		load_map   = _map;
		load_scale = scale;
		
		preDeserialize();
		
		if(!preset) {
			if(APPENDING) APPEND_MAP[? load_map.id] = node_id;
			else		  node_id = load_map.id;
			
			project.nodeMap[? node_id] = self;
			renamed       = load_map[$ "renamed"]       ?? false;
			renamedManual = load_map[$ "renamedManual"] ?? false;
			
			preview_channel = load_map[$ "prevCh"] ?? preview_channel;
			
			if(has(load_map, "name")) setDisplayName(load_map.name);
			internalName = load_map[$ "iname"] ?? internalName;
			if(internalName == "") resetInternalName();
			
			load_inst  = load_map[$ "instanceBase"] ?? noone;
			load_group = load_map[$ "group"]        ?? noone;
			if(load_group == -1) load_group = noone;
			
			x = load_map[$ "x"] ?? 0;
			y = load_map[$ "y"] ?? 0;
			setRenderActive(load_map[$ "render"] ?? true);
			load_igroup   = load_map[$ "ictx"]   ?? "";
			
			attributes.show_preview   = load_map[$ "previewable"]    ?? attributes.show_preview;
			attributes.show_parameter = load_map[$ "show_parameter"] ?? attributes.show_parameter;
			inspector_scroll = load_map[$ "insp_scr"] ?? inspector_scroll;
			if(has(load_map, "insp_col")) inspector_collapse = variable_clone(load_map[$ "insp_col"]);
		}
		
		visible      = load_map[$ "visible"] ?? true;
		is_instancer = load_map[$ "is_instancer"] ?? is_instancer;
		
		if(has(load_map, "attri")) {
			var _lattr = load_map.attri;
			_lattr.color_depth         = _lattr[$ "color_depth"]      ?? 3;
			_lattr.interpolate         = _lattr[$ "interpolate"]      ?? 1;
			_lattr.oversample          = _lattr[$ "oversample"]       ?? 1;
			_lattr.node_width          = _lattr[$ "node_width"]       ?? 0;
			_lattr.node_height         = _lattr[$ "node_height"]      ?? 0;
			_lattr.node_param_width    = _lattr[$ "node_param_width"] ?? 192;
			_lattr.outp_meta           = _lattr[$ "outp_meta"]        ?? false;
		
			_lattr.color               = _lattr[$ "color"]               ?? -1;
			_lattr.update_graph        = _lattr[$ "update_graph"]        ?? true;
			_lattr.show_update_trigger = _lattr[$ "show_update_trigger"] ?? false;
			_lattr.array_process       = _lattr[$ "array_process"]       ?? 0;
			
			if(LOADING_VERSION < 1_20_01_2) {
				     if(_lattr.oversample == 2) _lattr.oversample = 3; // clamp
				else if(_lattr.oversample == 3) _lattr.oversample = 4; // repeat
				else if(_lattr.oversample == 4) _lattr.oversample = 2; // black
			}
			
			attributeDeserialize(CLONING? variable_clone(_lattr) : _lattr);
		}
		
		if(is_struct(load_map[$ "panel_custom_data"])) 
			panel_custom_data = new Panel_Custom_Data(self).deserialize(load_map.panel_custom_data);
		
		if(has(load_map, "attriTool")) 
			tool_attribute = struct_override(tool_attribute, load_map.attriTool);
		
		if(is_dynamic_input) {
			inputBalance();
			inputGenerate();
		}
		
		doDeserialize(_map);
		
		if(preset) {
			postDeserialize();
			applyDeserialize(preset);
			
			triggerRender();
			postLoad();
			onValueRefresh();
		}
		
		anim_timeline = attributes[$ "show_timeline"] ?? false;
		if(anim_timeline) refreshTimeline();
		
		checkCache();
	}
	
	static inputBalance = function() { // Cross-version compatibility for dynamic input nodes
		if(!has(load_map, "data_length")) {
			array_resize(load_map.inputs, input_fix_len)
			return;
		}
		
		var _input_fix_len  = load_map.input_fix_len;
		var _data_length    = load_map.data_length;
		var _dynamic_inputs = (array_length(load_map.inputs) - _input_fix_len) / _data_length;
		if(frac(_dynamic_inputs) != 0) {
			log_warning("Node", "LOAD: Uneven dynamic input.", noone, self);
			_dynamic_inputs = ceil(_dynamic_inputs);
		}
		
		if(data_length != _data_length) {
			var _pad_dyna = data_length - _data_length;
			for( var i = _dynamic_inputs; i >= 1; i-- ) {
				var _ind = _input_fix_len + i * _data_length;
				
				if(_pad_dyna > 0)
					repeat(_pad_dyna) array_insert(load_map.inputs, _ind, noone);
				else
					array_delete(load_map.inputs, _ind + _pad_dyna, -_pad_dyna);
			}
		}
		
		if(input_fix_len != _input_fix_len) {
			var _pad_fix = input_fix_len - _input_fix_len;
			repeat(_pad_fix) array_insert(load_map.inputs, _input_fix_len, noone);
		}
		
	}
	
	static inputGenerate = function() { // Generate inputs for dynamic input nodes
		if(createNewInput == noone) return;
		
		var _dynamic_inputs = ceil((array_length(load_map.inputs) - input_fix_len) / data_length);
		repeat(_dynamic_inputs) createNewInput();
	}
	 
	static doAttributeDeserialize = undefined
	static attributeDeserialize   = function(attr) {
		attributeDeserializeBase(attr);
		if(doAttributeDeserialize) doAttributeDeserialize(attr);
	}
	
	static attributeDeserializeBase   = function(attr) {
		struct_override(attributes, attr, true); 
		if(CLONING) return;
		
		if(LOADING_VERSION < 1_18_02_0) {
			if(has(attributes, "color_depth")) attributes.color_depth += (!array_empty(inputs) && inputs[0].type == VALUE_TYPE.surface)? 1 : 2;
			if(has(attributes, "interpolate")) attributes.interpolate++;
			if(has(attributes, "oversample"))  attributes.oversample++;
		}
		
		if(has(attributes, "color_depth")) {
			var _depth = attributes[$ "color_depth"];
			var _supp  = array_safe_get_fast(global.SURFACE_FORMAT_SUPP, _depth, true);
			if(!_supp) attributes.color_depth = PREFERENCES.node_default_depth;
		}
	}
	
	static doDeserialize   = function(m) /*=>*/ {}
	static preDeserialize  = function( ) /*=>*/ {}
	static postDeserialize = function( ) /*=>*/ {}
	
	static applyDeserialize = function(preset = false) {
		preApplyDeserialize();
		if(!has(load_map, "inputs")) return;
		
		var _inputs = load_map.inputs;
		var _inpAmo = min(array_length(inputs), array_length(_inputs));
		
		var i = -1;
		repeat(_inpAmo) { 
			i++;
			if(_inputs[i] == noone) continue;
			if(preset == 2 && !inputs[i].set_default) continue;
			
			inputs[i].applyDeserialize(_inputs[i], load_scale, preset);
		}
		
		if(has(load_map, "outputs")) {
			var _outputs = load_map.outputs;
			var _outAmo  = min(array_length(outputs), array_length(_outputs));
			
			var i = -1;
			repeat(_outAmo) { i++; outputs[i].applyDeserialize(_outputs[i], load_scale, preset); }
		}
		
		if(has(load_map, "inspectInputs")) {
			var _insInp = load_map.inspectInputs;
			var _insAmo = array_length(_insInp);
			
			inspectInput1.applyDeserialize(_insInp[0], load_scale, preset);
			inspectInput2.applyDeserialize(_insInp[1], load_scale, preset);
			
			if(_insAmo > 2) updatedInTrigger.applyDeserialize(_insInp[2], load_scale, preset);
			if(_insAmo > 3) updatedOutTrigger.applyDeserialize(_insInp[3], load_scale, preset);
			if(_insAmo > 4) frameInput.applyDeserialize(_insInp[4], load_scale, preset);
		}
		
		if(has(load_map, "outputMeta")) {
			var _outMeta = load_map.outputMeta;
			var _amoMeta = min(array_length(_outMeta), array_length(junc_meta));
			var i = -1;
			repeat(_amoMeta) { i++; junc_meta[i].applyDeserialize(_outMeta[i], load_scale, preset); }
		}
		
		refreshAnimationRange();
		postApplyDeserialize();
	}
	
	static preApplyDeserialize  = function() /*=>*/ {}
	static postApplyDeserialize = function() /*=>*/ {}
	
	static onLoadGroup = function() /*=>*/ {}
	static loadGroup   = function(ctx = noone) /*=>*/ { 
		if(load_igroup != noone) {
			load_igroup = GetAppendID(load_igroup);
			if(ds_map_exists(project.nodeMap, load_igroup)) {
				var _grp = project.nodeMap[? load_igroup];
				if(is(_grp, Node_Collection_Inline))
					_grp.addNode(self);
			}
		}
		
		if(load_group == noone) {
			if(ctx) ctx.add(self);
			else    array_push(project.nodes, self);
			
		} else {
			if(APPENDING) {
				load_group = GetAppendID(load_group);
				load_inst  = GetAppendID(load_inst);
			}
			
			if(ds_map_exists(project.nodeMap, load_group)) {
				var _grp = project.nodeMap[? load_group];
				if(has(_grp, "add")) _grp.add(self);
				else {
					if(!has(LOAD_MISSING_GROUP, load_group)) LOAD_MISSING_GROUP[$ load_group] = [];
					array_push(LOAD_MISSING_GROUP[$ load_group], self);
					log_warning("Node", $"Group load failed. Node ID {load_group} is not a group.");
				}
				
			} else {
				if(!has(LOAD_MISSING_GROUP, load_group)) LOAD_MISSING_GROUP[$ load_group] = [];
				array_push(LOAD_MISSING_GROUP[$ load_group], self);
				log_warning("Node", $"Group load failed. Can't find node ID {load_group}");
			}
		}
		
		if(ds_map_exists(project.nodeMap, load_inst))
			setInstance(project.nodeMap[? load_inst])
		
		onLoadGroup();
	}
	
	static connect = function(log = false, _nodeGroup = undefined) {
		var connected = true;
		for( var i = 0, n = array_length(inputs); i < n; i++ )
			connected = inputs[i].connect(log, _nodeGroup) && connected;
		
		inspectInput1.connect(    log, _nodeGroup );
		inspectInput2.connect(    log, _nodeGroup );
		updatedInTrigger.connect( log, _nodeGroup );
		frameInput.connect(       log, _nodeGroup );
		
		if(!connected) {
			// if(log) log_warning("LOAD", $"[Connect] Connection failed {name}", self);
			ds_queue_enqueue(CONNECTION_CONFLICT, self);
		}
		refreshTimeline();
		
		return connected;
	}
	
	static preConnect  = function() /*=>*/ {}
	static postConnect = function() /*=>*/ {}
	static postLoad    = function() /*=>*/ {}
	static afterLoad   = function() /*=>*/ {}
	
	////- CLEAN UP
	
	static purgeData = function() {
		clearCache();
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _outp = outputs[i];
			var _oval = _outp.getValue();
			
			switch(_outp.type) {
				case VALUE_TYPE.surface : surface_array_free(_oval); break;
			}
		}
		
		triggerRender();
	}
	
	static onCleanUp = undefined
	static cleanUp   = function() {
		if(onCleanUp) onCleanUp();
		
		for( var i = 0, n = array_length(inputs); i < n;  i++ ) { inputs[i].cleanUp();  delete inputs[i];  }
		for( var i = 0, n = array_length(outputs); i < n; i++ ) { outputs[i].cleanUp(); delete outputs[i]; }
		
		if(has(self, "__blur_pass")) {
			surface_free_safe(__blur_pass[0]);
			surface_free_safe(__blur_pass[1]);
		}
		
		surface_array_free(temp_surface);
		surface_array_free(cache_result);
		surface_array_free(preview_cache);
	}
	
	////- ACTION
	
	static setDimension = function(_w = 128, _h = undefined, _apply = undefined) {
		if(attributes.resizeManual) return;
		INLINE
		
		min_w = _w;
		w     = max(w, min_w);
		
		if(_h != undefined && (NODE_NEW_MANUAL || LOADING_VERSION < 1_19_05_0)) attributes.preview_size = _h;
		if(_apply == undefined) return;
		
		refreshNodeDisplay();
	}
	
	static move = function(_x, _y, _direct = true) {
		moved = true;
		if(x == _x && y == _y) return;
		
		x = _x;
		y = _y; 
		
		if(!LOADING) project.setModified();
	}
	
	static enable  = function() { INLINE active = true;  timeline_item.active = true;  project.toCheckAnimation = true; }
	static disable = function() { INLINE active = false; timeline_item.active = false; project.toCheckAnimation = true; }
	
	static onDestroy = undefined
	static destroy   = function(_merge = false, record = true, _deleteGroup = {}) {
		if(!active) return;
		disable();
		
		GraphRefresh();
		var l = group == noone? project.nodes : group.getNodeList();
		array_remove(l, self);
		
		if(PANEL_GRAPH.node_hover == self) PANEL_GRAPH.node_hover = noone;
		array_remove(PANEL_GRAPH.nodes_selecting, self);
		
		if(PANEL_INSPECTOR.inspecting == self) PANEL_INSPECTOR.clearInspecting();
		PANEL_PREVIEW.removeNodePreview(self);
		
		var val_from_map = {};
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _i = inputs[i];
			
			if(_i.value_from != noone && !has(val_from_map, _i.type)) 
				val_from_map[$ _i.type] = _i.value_from;
		}
		
		var val_to_map = {};
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _o = outputs[i];
			for( var j = 0, m = array_length(_o.value_to); j < m; j++ ) {
				var _vt = _o.value_to[j];
				if((_vt.value_from != noone || _vt.value_from.node == self) && !has(val_to_map, _o.type))
					val_to_map[$ _o.type] = _vt;
			}
		}
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var jun = outputs[i];
			
			for(var j = array_length(jun.value_to) - 1; j >= 0; j--) {
				var _vt = jun.value_to[j];
				
				if(_vt.value_from == noone || _vt.value_from.node != self) 
					continue;
				
				if(has(_deleteGroup, _vt.node.node_id))
					continue;
				
				if(_merge && has(val_from_map, _vt.type))
					 _vt.setFrom(val_from_map[$ _vt.type]);
				else _vt.removeFrom(false);
			}
			
			jun.value_to = [];
		}
		
		for( var i = 0, n = array_length(inputs);  i < n; i++ ) inputs[i].destroy();
		for( var i = 0, n = array_length(outputs); i < n; i++ ) outputs[i].destroy();
		
		if(onDestroy != undefined) onDestroy();
		if(group)  group.refreshNodes();
		if(record) recordAction(ACTION_TYPE.node_delete, self).setRef(self);
		
		RenderAllReorder();
	}
	
	static onRestore = undefined
	static restore   = function() {
		if(active) return;
		enable();
		
		GraphRefresh();
		array_push(group == noone? project.nodes : group.getNodeList(), self);
		
		for( var i = 0, n = array_length(inputs);  i < n; i++ ) inputs[i].restore();
		for( var i = 0, n = array_length(outputs); i < n; i++ ) outputs[i].restore();
		
		if(onRestore != undefined) onRestore();
		if(group) group.refreshNodes();
		
		RenderAllReorder();
	}
	
	static droppable = function(dragObj) {
		for( var i = 0; i < array_length(inputs); i++ ) {
			if(dragObj.type == inputs[i].drop_key)
				return true;
		}
		return false;
	}
	
	on_drop_file  = undefined;
	static onDrop = function(dragObj) {
		if(dragObj.type == "Asset" && is_callable(on_drop_file)) {
			on_drop_file(dragObj.data.path);
			return;
		}
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			if(dragObj.type == inputs[i].drop_key) {
				inputs[i].setValue(dragObj.data);
				return;
			}
		}
	}
	
	static dropPath = noone;
	
	static onClone  = undefined
	static clone    = function(_group = PANEL_GRAPH.getCurrentContext()) {
		LOADING_VERSION = SAVE_VERSION;
		
		CLONING = true;
		var _type = instanceof(self);
		var _node = nodeBuild(_type, x, y, _group);
		CLONING = false;
		
		if(!is(_node, Node)) return undefined;
		
	    _node.skipDefault();
		CLONING = true;
		
		var _nid = _node.node_id;
		_node.deserialize(serialize());
		_node.postDeserialize();
		_node.applyDeserialize();
		_node.node_id = _nid;
		
		project.nodeMap[? node_id] = self;
		project.nodeMap[? _nid]    = _node;
		CLONING = false;
		refreshTimeline();
		
		if( instanceBase != undefined ) _node.setInstance(instanceBase);
		if( onClone      != undefined ) onClone(_node, _group);
		
		return _node;
	}
	
	static isChildOf = function(ctx) {
		if(ctx == noone) return true;
		var _p = group;
		while(_p != noone) {
			if(_p == ctx) return true;
			_p = _p.group;
		}
		
		return false;
	}
	
	static postBuild = undefined
	
	////- MISC
	
	nextn = [];
	static generateNodeRenderReport = function(_queue) {
		var _report = {};
		
		_report.search_res = true;
		_report.type       = "render";
		_report.node       = self;
		_report.inputs     = array_create(array_length(inputs));
		_report.outputs    = array_create(array_length(outputs));
		
		for( var i = 0, n = array_length(inputs); i < n; i++ ) {
			var _j = inputs[i];
			_report.inputs[i] = _j.getValue();
			
			if(_j.type == VALUE_TYPE.surface)
				_report.inputs[i] = surface_array_clone(_report.inputs[i]);
		}
		
		for( var i = 0, n = array_length(outputs); i < n; i++ ) {
			var _j = outputs[i];
			_report.outputs[i] = _j.getValue();
			
			if(_j.type == VALUE_TYPE.surface)
				_report.outputs[i] = surface_array_clone(_report.outputs[i]);
		}
		
		_report.logs  = array_clone(messages_dbg);
		
		_report.nextn = nextn;
		_report.queue = array_clone(_queue, 1);
		
		nextn = [];
		
		return _report;
	}
	static summarizeReport = function(_startTime, _queue) {
		var _srcstr = $"{getFullName()}";
		var _report = generateNodeRenderReport(_queue);
		
		for( var i = 0, n = array_length(_report.nextn); i < n; i++ ) _srcstr += $"{_report.nextn[i].getFullName()}";
		for( var i = 0, n = array_length(_report.queue); i < n; i++ ) _srcstr += $"{_report.queue[i].getFullName()}";
		
		_report.time          = get_timer() - _startTime;
		_report.renderTime    = render_time;
		_report.search_string = _srcstr;
		array_push(PROFILER_DATA, _report);
	}
	
	static toString = function() /*=>*/ {return $"Node [{internalName}] [{instanceof(self)}]: {node_id}"};
}