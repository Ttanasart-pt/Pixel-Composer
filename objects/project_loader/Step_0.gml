
switch(load_process) {
    case 1 : 
        if(!has(content, "nodes")) {
            LOADING = false;
            
            log_warning("LOAD", "Cannot read node data.");
            instance_destroy();
            break;
        }
        
		var _node_list = content.nodes;
		var _t   = get_timer();
		var _skp = false;
		
    	try {
    		if(load_step == 0) {
        		load_total  = array_length(_node_list);
        		create_list = array_create(array_length(_node_list));
    		}
    		
    		while(load_step < load_total) {
    			var _node = nodeLoad(_node_list[load_step]);
    			
    			load_step++;
    			if(_node) create_list[node_length++] = _node;
    			
    			var _ts = get_timer() - _t;
    			if(_ts > load_delay) { _skp = true; break; }
    		}
    		
    	} catch(e) {
    		log_warning("LOAD", exception_print(e));
    	}
        
        load_noti.progress = lerp(0, .75, load_step / load_total);
        if(_skp) break;
        
		array_resize(create_list, node_length);
        
        printIf(log, $" > Load nodes : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        load_process = 2;
        load_step    = 0;
    break;
    
    case 2 : 
        ds_queue_clear(CONNECTION_CONFLICT);
        LOAD_MISSING_GROUP = {};
        
        try      { array_foreach(create_list, function(n,i) /*=>*/ {return n.loadGroup()} ); } 
        catch(e) { log_warning("LOAD, group", exception_print(e));    }
        
        var _missing_group_ids = struct_get_names(LOAD_MISSING_GROUP);
        for( var i = 0, n = array_length(_missing_group_ids); i < n; i++ ) {
        	var _mid = _missing_group_ids[i];
        	var _cnt = LOAD_MISSING_GROUP[$ _mid];
        	
        	var _grp = nodeBuild("Node_Group", 0, 0, noone);
        	    _grp.resetInternalName();
        	    
        	for( var j = 0, m = array_length(_cnt); j < m; j++ ) 
        		_grp.add(_cnt[j]);
        		
        	array_push(PROJECT.nodes, _grp);
        }
        
        printIf(log, $" > Load group : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        load_process = 3;
    // break;
    
    // case 3 : 
        try      { array_foreach(create_list, function(n,i) /*=>*/ {return n.postDeserialize()} ); } 
        catch(e) { log_warning("LOAD, deserialize", exception_print(e));    }
        
        printIf(log, $" > Deserialize: {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        load_process = 4;
    // break;
    
    // case 4 : 
        var _skp = false;
		var _t   = get_timer();
		
        try {
            for(; load_step < node_length; load_step++) {
                create_list[load_step].applyDeserialize();
     			// if(load_step < node_length - 1 && get_timer() - _t > load_delay) { _skp = true; break; }
            }
            
        } catch(e) {
        	log_warning("LOAD, apply deserialize", exception_print(e));
        }
        
        // load_noti.progress = lerp(.75, .9, load_step / node_length);
        // if(_skp) break;
        
        load_noti.progress = .9;
        printIf(log, $" > Apply deserialize : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        load_process = 5;
        load_step    = 0;
    // break;
    
    // case 5 : 
        try {
        	array_foreach(create_list, function(n,i) /*=>*/ {return n.preConnect()}  );
        	array_foreach(create_list, function(n,i) /*=>*/ {return n.connect()}     );
        	array_foreach(create_list, function(n,i) /*=>*/ {return n.postConnect()} );
        	
        } catch(e) {
        	log_warning("LOAD, connect", exception_print(e));
        }
        
        printIf(log, $" > Connect : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        
        if(!ds_queue_empty(CONNECTION_CONFLICT)) {
        	var pass = 0;
        	
        	try {
        		while(++pass < 4 && !ds_queue_empty(CONNECTION_CONFLICT)) {
        			var size = ds_queue_size(CONNECTION_CONFLICT);
        			log_message("LOAD", $"[Connect] {size} Connection conflict(s) detected (pass: {pass})");
        			repeat(size) ds_queue_dequeue(CONNECTION_CONFLICT).connect();
        			repeat(size) ds_queue_dequeue(CONNECTION_CONFLICT).postConnect();
        			RenderSync(PROJECT);
        		}
        		
        		if(!ds_queue_empty(CONNECTION_CONFLICT))
        			log_warning("LOAD", "Some connection(s) is unsolved. This may caused by render node not being update properly, or image path is broken.");
        	} catch(e) {
        		log_warning("LOAD, connect solver", exception_print(e));
        	}
        }
        
        load_noti.progress = 0.92;
        printIf(log, $" > Conflict : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        load_process = 6;
    // break;
    
    // case 6 : 
        try      { array_foreach(create_list, function(n,i) /*=>*/ {return n.clearInputCache()}); } 
        catch(e) { log_warning("LOAD, clear cache", exception_print(e));       }
        
        load_noti.progress = 0.95;
        printIf(log, $" > Clear cache : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        load_process = 7;
    // break;
    
    // case 7 : 
        RenderAllReorder();
        
        LOADING = false;
        PROJECT.modified = false;
        
        if(!IS_CMD) PANEL_MENU.setNotiIcon(THEME.noti_icon_file_load);
        
        refreshNodeMap();
        
        for (var i = 0, n = array_length(PROJECT.allNodes); i < n; i++) {
			var node = PROJECT.allNodes[i];
			node.onValueRefresh();
			node.onIOValidate();
			node.refreshNodeDisplay();
		}
		
        printIf(log, $" > Refresh map : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        
        if(has(content, "timelines") && !array_empty(content.timelines.contents))
        	PROJECT.timelines.deserialize(content.timelines);
        
        printIf(log, $" > Timeline : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
        
        try      { array_foreach(create_list, function(n,i) /*=>*/ {return n.postLoad()});  } 
        catch(e) { log_warning("LOAD, post load", exception_print(e)); }
        
        printIf(log, $" > Post load : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
    	
        if(!IS_CMD) {
            PANEL_GRAPH.toCenterNode();
            GraphRefresh();
        }
        
        log_message("FILE", $"load {path} completed in {(get_timer() - t0) / 1000} ms", THEME.noti_icon_file_load);
        log_console("Loaded project: " + path);
        
        printIf(log, $"========== Load {array_length(PROJECT.allNodes)} nodes completed in {(get_timer() - t0) / 1000} ms ==========");
        
        if((PROJECT.load_layout || PREFERENCES.save_layout) && has(content, "layout"))
        	loadPanelStruct(content.layout.panel);
        
        array_remove(STATS_PROGRESS, load_noti);
    	PROJECT.postDeserialize(content);
    	
        instance_destroy();
    
    if(!array_empty(PROJECT.migrationError) || version_conflict) 
    	dialogPanelCall(new Panel_Migration_Error(PROJECT).setConflict(PROJECT[$ "versions"]), WIN_W / 2, WIN_H * 2/3);
    
    try      { array_foreach(PROJECT.allNodes, function(n,i) /*=>*/ {return n.afterLoad()});  } 
    catch(e) { log_warning("LOAD, afterLoad", exception_print(e)); }
        
    run_in(2, function() /*=>*/ { 
    	if(PANEL_PREVIEW)   PANEL_PREVIEW.fullView();
    	if(PANEL_ANIMATION) PANEL_ANIMATION.resetView();
    	FORCE_UPDATE = true;
    	
    	GraphRefresh(); 
    	RenderAllReorder();
    });
}