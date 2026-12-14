function GetAppendID(old_id) { return ds_map_try_get(APPEND_MAP, old_id, old_id); }

function APPEND(_path, context = PANEL_GRAPH.getCurrentContext()) {
	CALL("append");
	
	if(_path == "") return noone;
	var _map = json_load_struct(_path);
	if(_map == -1) { printIf(log, "Decode error"); return noone; }
	
	var node_create = __APPEND_MAP(_map, context);
	recordAction(ACTION_TYPE.collection_loaded, array_clone(node_create), _path);
	log_message("FILE", "append file " + _path, THEME.noti_icon_file_load);
	
	if(is_array(node_create) && array_length(node_create) == 1) {
		var _n = node_create[0];
    	if(is(_n, Node_Collection))
        	_n.collPath = _path;
    }
	
	return node_create;
}

function __APPEND_MAP(_map, context = PANEL_GRAPH.getCurrentContext(), appended_list = [], _connect_outside = false, _scale = true, _default = false) {
	static log   = false;
	UNDO_HOLDING = true;
	PROJECT.migrationError = [];
	
	version_conflict = undefined;
	if(has(_map, "version")) {
		var _v = _map.version;
		var vs = _map[$ "versions"] ?? _v;
		LOADING_VERSION = _v;
		
		if(PREFERENCES.notify_load_version && floor(_v) != floor(SAVE_VERSION))
			version_conflict = vs;
		
	} else 
		version_conflict = true;
	
	if(!CLONING && has(_map, "meta") && is_struct(_map.meta)) {
		var _meta = new MetaDataManager().deserialize(_map.meta);
		PROJECT.evalTrust(_meta.checkTrust());
	}
	
	if(!has(_map, "nodes")) return noone;
	var _node_list	  = _map.nodes;
	var node_create   = [];
	
	APPENDING = true;
	
	ds_queue_clear(CONNECTION_CONFLICT);
	if(!CLONING) ds_map_clear(APPEND_MAP);
	
	var t = current_time;
	
	for(var i = 0; i < array_length(_node_list); i++) {
		var ex = ds_map_exists(APPEND_MAP, _node_list[i].id);
		
		var _node = nodeLoad(_node_list[i], _scale, context);
		if(_node == noone) continue;
		
		if(_scale) _node.load_scale = !CLONING;
		if(!ex) array_push(appended_list, _node);
	}
	printIf(log, $"Load time: {current_time - t}"); t = current_time;
	
	var _append_len = array_length(appended_list);
	
	try {
		for(var i = 0; i < _append_len; i++) {
			var _node = appended_list[i];
			_node.loadGroup(context);
			
			if(_node.group == context) array_push(node_create, _node);
		}
	} catch(e) {
		log_warning("APPEND, node", exception_print(e));
	}
	printIf(log, $"Load group time: {current_time - t}"); t = current_time;
	
	try {
		for(var i = 0; i < _append_len; i++) {
			var _node = appended_list[i];
			_node.postDeserialize();
		}
	} catch(e) {
		log_warning("APPEND, deserialize", exception_print(e));
	}
	printIf(log, $"Deserialize time: {current_time - t}"); t = current_time;
	
	try {
		for(var i = 0; i < _append_len; i++) {
			var _node = appended_list[i];
			_node.applyDeserialize();
			if(_default) _node.setAllDefault();
		}
		
	} catch(e) {
		log_warning("APPEND, apply deserialize", exception_print(e));
	}
	printIf(log, $"Apply deserialize time: {current_time - t}"); t = current_time;
	
	try {
		var _nodeGroup = undefined;
		if(!_connect_outside) {
			_nodeGroup = {};
			for(var i = 0; i < _append_len; i++) 
				_nodeGroup[$ appended_list[i].node_id] = appended_list[i];
		}
		
		for(var i = 0; i < _append_len; i++) appended_list[i].preConnect();
		for(var i = 0; i < _append_len; i++) appended_list[i].connect(false, _nodeGroup);
		for(var i = 0; i < _append_len; i++) appended_list[i].postConnect();
			
	} catch(e) {
		log_warning("APPEND, connect", exception_print(e));
	}
	printIf(log, $"Connect time: {current_time - t}"); t = current_time;
	
	try {
		for(var i = 0; i < _append_len; i++)
			appended_list[i].doUpdate();
	} catch(e) {
		log_warning("APPEND, update", exception_print(e));
	}
	printIf(log, $"Update time: {current_time - t}"); t = current_time;
	
	RenderSync(PROJECT, true);
	
	if(!ds_queue_empty(CONNECTION_CONFLICT)) {
		var pass = 0;
		
		try {
			while(++pass < 3 && !ds_queue_empty(CONNECTION_CONFLICT)) {
				var size = ds_queue_size(CONNECTION_CONFLICT);
				log_message("APPEND", $"[Connect] {size} Connection conflict(s) detected (pass: {pass})");
				repeat(size) {
					var junc = ds_queue_dequeue(CONNECTION_CONFLICT);
					var res = junc.connect(true);	
					
					log_message("APPEND", $"[Connect] Reconnecting {junc.name} {res? "SUCCESS" : "FAILED"}");
				}
				RenderSync(PROJECT, true);
			}
		
			if(!ds_queue_empty(CONNECTION_CONFLICT))
				log_warning("APPEND", "Some connection(s) is unresolved. This may caused by render node not being update properly, or image path is broken.");
		} catch(e) {
			log_warning("APPEND, Conflict solver error : ", exception_print(e));
		}
	}
	printIf(log, $"Conflict time: {current_time - t}"); t = current_time;
	
	try { for(var i = 0; i < _append_len; i++) appended_list[i].postLoad(); } 
	catch(e) { log_warning("APPEND, connect", exception_print(e)); }
	
	UNDO_HOLDING = false;
	APPENDING    = false;
	
	if(has(_map, "metadata")) {
		var meta = _map.metadata;
		for( var i = 0; i < array_length(node_create); i++ ) {
			var _node = node_create[i];
			if(!has(_node, "metadata")) continue;
			
			_node.metadata.deserialize(meta, true);
		}
	}
	
	refreshNodeMap();
	RenderAllReorder();
	
	if(has(_map, "timelines")) {
		var _time = new timelineItemGroup().deserialize(_map.timelines);
		array_append(PROJECT.timelines.contents, _time.contents);
	}
	
	try { for(var i = 0; i < _append_len; i++) appended_list[i].afterLoad(); } 
	catch(e) { log_warning("APPEND, connect", exception_print(e)); }
	
	for(var i = 0; i < _append_len; i++)
		appended_list[i].onValueRefresh();
	
    if(!CLONING && (!array_empty(PROJECT.migrationError) || version_conflict != undefined)) 
    	dialogPanelCall(new Panel_Migration_Error(PROJECT).setConflict(version_conflict), WIN_W / 2, WIN_H * 2/3);
    
	return node_create;
}