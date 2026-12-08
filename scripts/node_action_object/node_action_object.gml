global.ACTIONS = [];

function NodeAction() constructor {
	name        = "New Action";
	displayName = name;
	
	spr  = s_node_action_default;
	node = noone;
	tags = [];
	
	tooltip	    = "";
	tooltip_spr = noone;
	new_node    = false;

	nodes		= [];
	connections = [];
	
	inputNode   = noone;
	outputNode  = noone;
	
	location = noone;
	filepath = "";
	sprPath  = "";
	
	static getName       = function() /*=>*/ {return displayName};
	static getSpr        = function() /*=>*/ {return spr};
	static getTooltip    = function() /*=>*/ {return tooltip};
	static getTooltipSpr = function() /*=>*/ {return tooltip_spr};
	
	static build = function(_x = 0, _y = 0, _group = PANEL_GRAPH.getCurrentContext(), _param = {}) {
		var _n = {};
		var _node_arr = [];
		var _node_in  = noone;
		var _node_out = noone;
		
		for( var i = 0, n = array_length(nodes); i < n; i++ ) {
			var __n = nodes[i];
			var _nx = has(__n, "x")? _x + __n.x : _x + 160 * i;
			var _ny = has(__n, "y")? _y + __n.y : _y;
			
			var _id   = struct_try_get(__n, "id", i);
			var _node = nodeBuild(__n.node, _nx, _ny, _group);
			
			array_push(_node_arr, _node)
			_n[$ _id] = _node;
			
			if(has(__n, "setValues")) {
				var _setVals = __n.setValues;
				
				if(is_array(_setVals)) {
					for(var j = 0, m = array_length(_setVals); j < m; j++ ) {
						var _setVal = _setVals[j];
						var _input  = is_string(_setVal.index)? _node.inputMap[$ _setVal.index] : _node.inputs[_setVal.index];
						if(_input == undefined) continue;
						if(!value_type_direct_settable(_input.type)) continue;
						
						if(has(_setVal, "unit")) {
							if(is(_input, __NodeValue_Dimension))
								 _input.attributes.use_project_dimension = _setVal.unit;
							else _input.unit.setMode(_setVal.unit);
						}
						
						if(has(_setVal, "value"))      _input.setValueDirect(_setVal.value);
						if(has(_setVal, "expression")) _input.setExpression(_setVal.expression);
					}
					
				} else if(is_struct(_setVals)) {
					var _keys = struct_get_names(_setVals);
					for (var j = 0, m = array_length(_keys); j < m; j++) {
						var _key   = _keys[j];
						var _input = _node.inputs[_key];
						if(_input == undefined) continue;
						if(!value_type_direct_settable(_input.type)) continue;
						
						var _setVal = _setVals[$ _key];
						
						if(has(_setVal, "unit")) {
							if(is(_input, __NodeValue_Dimension))
								 _input.attributes.use_project_dimension = _setVal.unit;
							else _input.unit.setMode(_setVal.unit);
						}
						
						if(has(_setVal, "value"))      _input.setValueDirect(_setVal.value);
						if(has(_setVal, "expression")) _input.setExpression(_setVal.expression);
					}
				}
			}
			
			if(i == inputNode)  _node_in  = _node;
			if(i == outputNode) _node_out = _node;
		}
	
		for( var i = 0, n = array_length(connections); i < n; i++ ) {
			var _c   = connections[i];
			var _frN = _n[$ _c.from];
			var _toN = _n[$ _c.to];
			if(_frN == undefined || _toN == undefined) continue;
			
			var _frO = is_string(_c.fromIndex)? _frN.outputMap[$ _c.fromIndex] : _frN.outputs[_c.fromIndex];
			var _toI = is_string(_c.toIndex)?   _toN.inputMap[$ _c.toIndex]    : _toN.inputs[_c.toIndex];
			if(_frO == undefined || _toI == undefined) continue;
			
			_toI.setFrom(_frO);
		}
	
		return { nodes: _n, nodeArray: _node_arr, inputNode: _node_in, outputNode: _node_out };
	}

	static serialize = function() {
		var map = { name, tooltip, nodes, connections, tags };
		return map;
	}
	
	static save = function() {
		file_delete_safe(filepath);
		
		var _path = $"{DIRECTORY}Nodes/Actions/{name}.json";
		var _map  = {
			name,
			sprPath : $"./{name}.png",
			tooltip,
			tags,
			location,
			nodes,
			connections,
			inputNode,
			outputNode,
		};
		
		json_save_struct(_path, _map);
		filepath = _path;
		
		var _newSPath = filename_change_ext(_path, ".png");
		if(sprPath != _newSPath) {
			file_copy(sprPath, _newSPath);
			file_delete(sprPath);
			sprPath = _newSPath;
		}
	}
	
	static saveSurface = function(_surf) {
		var _sPath = filename_change_ext(filepath, ".png");
		surface_save(_surf, _sPath);
	}
	
	static deleteFile = function() {
		file_delete_safe(filepath);
		file_delete_safe(filename_change_ext(filepath, ".png"));
	}
	
	static deserialize = function(path) {
		filepath = path;
		var map = json_load_struct(path);
		
		name        = map[$ "name"]        ?? "";
		displayName = map[$ "display"]     ?? name;
		
		tags        = map[$ "tags"]        ?? [];
		tooltip     = map[$ "tooltip"]     ?? "";
		nodes       = map[$ "nodes"]       ?? [];
		connections = map[$ "connections"] ?? [];
		
		inputNode   = map[$ "inputNode"]   ?? noone;
		outputNode  = map[$ "outputNode"]  ?? noone;
		
		location	= map[$ "location"]    ?? noone;
		
		if(has(map, "sprPath")) {
			var _path = string_replace(map.sprPath, "./", filename_dir(path) + "/");
			
			if(file_exists_empty(_path)) {
				sprPath = _path;
				spr = sprite_add_center(_path, 1, false, false, 0, 0);
			}
		}
	
		return self;
	}
}

function NodeAction_create() : NodeAction() constructor {
	name        = "Create Action...";
	displayName = name;
	
	spr     = THEME.node_action_create;
	hide_bg = true;
	
	static build = function() { 
		if(array_empty(PANEL_GRAPH.nodes_selecting)) return noone;
		dialogPanelCall(new Panel_Action_Manager().newAction(PANEL_GRAPH.nodes_selecting));
		return noone; 
	}
}

function NodeAction_manager() : NodeAction() constructor {
	name        = "Action Manager...";
	displayName = name;
	
	spr     = THEME.node_action_manager;
	hide_bg = true;
	
	static build = function() { dialogPanelCall(new Panel_Action_Manager()); return noone; }
}

function __initNodeActions(_update = false) {
	if(_update) {
		array_resize(NODE_ACTION_LIST, 2);
		
	} else 
		NODE_ACTION_LIST = [ new NodeAction_create(), new NodeAction_manager() ];
	
	var root = $"{DIRECTORY}Nodes/Actions";
	directory_verify(root);
	
	var _acts = directory_get_files_ext(root, [".json"]);
	
	for( var i = 0, n = array_length(_acts); i < n; i++ ) {
		var _f = _acts[i];
		var _c = new NodeAction().deserialize($"{root}/{_f}");
		array_push(NODE_ACTION_LIST, _c);
		
		if(_c.location == noone) continue;
		var _cat = array_safe_get(_c.location, 0, "");
		var _grp = array_safe_get(_c.location, 1, "");
	}
	
}