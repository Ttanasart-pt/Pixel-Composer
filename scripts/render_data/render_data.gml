enum RENDER_TYPE {
	none = 0,
	partial = 1,
	full = 2
}

#region globalvar
	globalvar UPDATE;
	
	globalvar FORCE_UPDATE; FORCE_UPDATE        = false;
	globalvar UPDATE_RENDER_ORDER; UPDATE_RENDER_ORDER = false;
	globalvar LIVE_UPDATE; LIVE_UPDATE         = false;
	globalvar RENDERING; RENDERING           = undefined;
	globalvar WILL_RENDERING; WILL_RENDERING      = undefined;
	globalvar RENDER_LEAF; RENDER_LEAF         = [];
	
	globalvar RENDER_CONTEXT; RENDER_CONTEXT      = undefined;
	
	function RenderAll() { UPDATE |= RENDER_TYPE.full; }
	function RenderAllReorder() { 
		UPDATE |= RENDER_TYPE.full;    
		UPDATE_RENDER_ORDER = true; 
	}
	
	function RenderPartial() { UPDATE |= RENDER_TYPE.partial; }
	function RenderPartialReorder() { 
		UPDATE |= RENDER_TYPE.full; 
		UPDATE_RENDER_ORDER = true; 
	}
	
	global.getvalue_hit = 0;
#endregion

#region node topology
	function __sortNode(_arr, _node, _sorted, _nodeMap = undefined, _project = PROJECT) {
		if(struct_has(_sorted, _node.node_id)) return;
		
		var _parents = [];
		var _prev    = _node.getPreviousNodes();
		
		// Get list of nodes to the left (previous nodes)
		for( var i = 0, n = array_length(_prev); i < n; i++ ) {
			var _in = _prev[i];
			if(_in == noone || _in == _node || has(_sorted, _in.node_id)) continue; // node already sorted
			if(_nodeMap != undefined && !has(_nodeMap, _in.node_id))      continue; // not part of node map
			
			array_push(_parents, _in);
		}
		
		for( var i = 0, n = array_length(_parents); i < n; i++ ) 
			__sortNode(_arr, _parents[i], _sorted, _nodeMap, _project);
		
		if(struct_has(_sorted, _node.node_id)) return;
		
		// print($" Push: {_node}")
		array_push(_arr, _node);
		_sorted[$ _node.node_id] = 1;
		_node.__nextNodes        = noone;
		_node.__nextNodesToLoop  = noone;
		
		if(is(_node, Node_Collection) && !_node.managedRenderOrder)
			__topoSort(_arr, _node.nodes, _sorted, _project);
		
	}
	
	function __topoSort(_arr = [], _nodeArr = [], _sorted = {}, _project = PROJECT) {
		var _leaf     = [];
		var _leftOver = [];
		var _global   = _nodeArr == _project.nodes;
		var _nodeMap  = _global? undefined : {};
		__temp_nodes  = _nodeArr;
		
		for( var i = 0, n = array_length(_nodeArr); i < n; i++ ) {
			var _node   = _nodeArr[i];
			var _isLeaf = true;
			
			if(!_global) _nodeMap[$ _node.node_id]  = 1;
			
			if(is(_node, Node_Collection_Inline) && !_node.is_root) { array_push(_leftOver, _node); continue; }
			
			if(_node.attributes.show_update_trigger && !array_empty(_node.updatedOutTrigger.getJunctionTo())) {
				_isLeaf = false;
				
			} else {
				for( var j = 0, m = array_length(_node.outputs); j < m; j++ ) {
					var _to = _node.outputs[j].getJunctionTo();
					
					if(_global) _isLeaf = _isLeaf &&  array_empty(_to);
					else        _isLeaf = _isLeaf && !array_any(_to, function(_val,i) /*=>*/ {return array_exists(__temp_nodes, _val.node)});
					
					if(!_isLeaf) break;
				}
				
				if(is(_node, Node_Tunnel_In)) {
					if(!array_empty(_node.getNextNodes())) 
						_isLeaf = false;
				}
			}
			
			if(_isLeaf) array_push(_leaf, _node);
		}
		
		// print(">>>> TOPO <<<<")
		// print("LEAF", _leaf);
		
		for( var i = 0, n = array_length(_leaf); i < n; i++ ) 
			__sortNode(_arr, _leaf[i], _sorted, _nodeMap, _project);
		
		for( var i = 0, n = array_length(_leftOver); i < n; i++ ) {
			if(!struct_has(_sorted, _leftOver[i].node_id))
				array_insert(_arr, 0, _leftOver[i]);
		}
		
		// print(">>>> TOPO END <<<<")
		
		__temp_nodes = [];
		return _arr;
	}
	
	function NodeTopoSort(_project = PROJECT) {
		if(global.FLAG.render == 1) LOG($"======================= RESET TOPO =======================")
		
		_project.checkTunnels();
		var amo = array_length(_project.allNodes);
		var _t  = get_timer();
		
		array_foreach(_project.allNodes, function(n,i) /*=>*/ { if(is(n, Node_Collection)) n.refreshNodes(); return true; });
		
		// print("========== NodeTopoSort ==========")
		_project.nodeTopo = [];
		__topoSort(_project.nodeTopo, _project.nodes, {}, _project);
		_project.nodeTopo = array_unique(_project.nodeTopo);
		// print($"Node TOPO:\n{_project.nodeTopo}")
		
		array_foreach(_project.allNodes, function(n,i) /*=>*/ { if(is(n, Node_Group)) n.updateInstance(); return true; });
		
		_project.nodeTopoID = UUID_generate();
		// print($"+++++++ Topo Sort Completed: {array_length(_project.nodeTopo)}/{amo} nodes sorted in {(get_timer() - _t) / 1000} ms +++++++");
		
		NodeTreeSort(_project);
	}
	
	function NodeListSort(_nodeList, _project = PROJECT) { return __topoSort([], _nodeList, {}, _project); }
#endregion

#region rendering
	function __nodeLeafList(_arr) {
		var nodes     = [];
			
		for( var i = 0, n = array_length(_arr); i < n; i++ ) {
			var _node = _arr[i];
			if(!_node.active)			 { if(global.FLAG.render == 1) LOG_LINE($"Reject {_node.internalName} [inactive]");        continue; }
			if(!_node.isRenderActive())  { if(global.FLAG.render == 1) LOG_LINE($"Reject {_node.internalName} [render inactive]"); continue; }
			if(!_node.isLeafList(_arr))  { if(global.FLAG.render == 1) LOG_LINE($"Reject {_node.internalName} [not leaf]");        continue; }
			if(!_node.isRenderable())    { if(global.FLAG.render == 1) LOG_LINE($"Reject {_node.internalName} [not renderable]");  continue; }
			
			array_push(nodes, _node);
		}
		
		return nodes;
	}
	
	function __nodeIsRenderLeaf(_node) {
		if(is_undefined(_node)) { if(global.FLAG.render == 1) LOG($"Skip undefiend		  [{_node}]"); return -1; }
		if(!is(_node, Node))    { if(global.FLAG.render == 1) LOG($"Skip non-node		  [{_node}]"); return -2; }
		
		if(!_node.active)		{ if(global.FLAG.render == 1) LOG($"Skip inactive         [{_node.internalName}]"); return -3; }
		if(_node.is_group_io)   { if(global.FLAG.render == 1) LOG($"Skip group IO		  [{_node.internalName}]"); return -4; }
		
		if(_node.passiveDynamic)           { if(global.FLAG.render == 1) LOG($"Skip passive dynamic  [{_node.internalName}]"); return -5; }
		if(!_node.isRenderActive())		   { if(global.FLAG.render == 1) LOG($"Skip render inactive  [{_node.internalName}]"); return -6; }
		if(!_node.attributes.update_graph) { if(global.FLAG.render == 1) LOG($"Skip non-auto update  [{_node.internalName}]"); return -7; }
		
		if(!_node.isActiveDynamic()) { if(global.FLAG.render == 1) LOG($"Skip rendered static  [{_node.internalName}]"); return -8; }
		
		if(_node.inline_context != noone && _node.inline_context.managedRenderOrder) {
			if(global.FLAG.render == 1) LOG($"Skip managedRenderOrder  [{_node.internalName}]"); 
			return -9;
		}
		
		if(is(_node, Node_Tunnel_Out))  { if(global.FLAG.render == 1) LOG($"Skip tunnel receiver [{_node.internalName}]"); return -20; }
		
		return true;
	}
	
	function RenderObject(_project = PROJECT, _partial = false, _runAction = false) constructor {
		project     = _project;
		partial     = _partial;
		runAction   = _runAction;
		renderIndex = 0;
		renderQueue = [];
		
		logFlag = global.FLAG.render;
		
		static init = function() {
			LOG_END
			
			LOG_BLOCK_START
			if(logFlag) LOG($"============================== RENDER START [{partial? "PARTIAL" : "FULL"}] [frame {GLOBAL_CURRENT_FRAME}] ==============================");
			
			project.preRender();
			t  = get_timer();
			t1 = get_timer();
			
			render_time = 0;
			leaf_time   = 0;
			error       = 0;
			reset_all   = !partial || (project.animator.is_playing && project.animator.isFirstFrame());
			nodeCounts  = array_length(project.nodeTopo);
			
			if(reset_all) {
				if(logFlag == 1) LOG($"xxxxxxxxxx Resetting {array_length(project.nodeTopo)} nodes xxxxxxxxxx");
				array_foreach(project.allNodes, function(n,i) /*=>*/ {return n.setRenderStatus(false)});
			}
			
			// get leaf node
			if(logFlag == 1) LOG($"----- Finding leaf from {array_length(project.nodeTopo)} nodes -----");
			
			array_foreach(project.nodeTopo, function(n,i) /*=>*/ { 
				n.passiveDynamic = false;
				n.render_time    = 0;
				return true;
			});
			
			if(partial && !array_empty(RENDER_LEAF)) {
				for( var i = 0, n = array_length(RENDER_LEAF); i < n; i++ )
					array_push(renderQueue, RENDER_LEAF[i]);
				
				for( var i = 0, n = array_length(project.nodeTopo); i < n; i++ ) {
					var _node = project.nodeTopo[i];
					if(is(_node, Node_Collection_Inline) || is(_node, Node_Feedback_Inline))
						array_push(renderQueue, _node);
				}
				
				renderQueue = array_unique(renderQueue);
				
			} else {
				array_foreach(project.nodeTopo, function(n,i) /*=>*/ { 
					var _isLeaf = __nodeIsRenderLeaf(n);
					
					if(!_isLeaf) { 
						profile_log(3, $"Not Leaf: {n.getFullName()} [{_isLeaf}]");
						if(n.passiveDynamic) n.forwardPassiveDynamic();
						return true; 
					}
					
					profile_log(2, $"Leaf: {n.getFullName()}");
					array_push(renderQueue, n);
					n.forwardPassiveDynamic();
					return true; 
				});
			}
			
			if(PROFILER_STAT) {
				var ll = "";
				for( var i = 0, n = array_length(renderQueue); i < n; i++ )
					ll += $"{renderQueue[i].getFullName()}\n";
				
				profile_log(1, $"Found {array_length(renderQueue)} leaves", ll);
			}
			
			leaf_time = get_timer() - t;
			if(logFlag >= 1) LOG($"Get leaf complete: found {array_length(renderQueue)} leaves in {(get_timer() - t) / 1000} ms."); t = get_timer();
			if(logFlag == 1) LOG("================== Start rendering ==================");
		}
		
		static renderList = function(_maxDuration = PREFERENCES.render_max_time) {
			var _time_frame = get_timer();
			var _rendered   = 0;
			
			try {
				while( renderIndex < nodeCounts ) {
					var _node = project.nodeTopo[renderIndex++];
					
					RENDER_CONTEXT = _node;
					_node.doUpdate(); 
					RENDER_CONTEXT = undefined;
					
					if(_maxDuration != infinity && (get_timer() - _time_frame) / 1_000_000 >= _maxDuration)
						return false;
				}
			} catch(e) log_warning("Render", exception_print(e));
			
			postRender();
			return true;
		}
		
		static renderGraph = function(_maxDuration = PREFERENCES.render_max_time) {
			var _time_frame = get_timer();
			var _rendered   = 0;
			
			// print($"\n>>>>>> RENDER {GLOBAL_CURRENT_FRAME} [{partial}]");  
			
			try {
				while(array_length(renderQueue)) {
					LOG_BLOCK_START
					// if(logFlag == 1) print($"➤➤➤➤➤➤ CURRENT RENDER QUEUE {renderQueue}");
					
					var rendering  = array_shift(renderQueue);
					var renderable = rendering.isRenderable();
					
					// print($"Rendering {rendering.internalName} ({rendering.display_name}) : {renderable? "Update" : "Pass"} ({rendering.rendered})");
					// if(rendering.display_name == "Check") print($" >>> Check: {renderable}");
					
					if(renderable) {
						var render_pt = get_timer();
						
						// print($" >>> Rendering: {rendering.name}");
						// show_debug_message($" >>> Rendering: {rendering.name}");
						// log_console($" >>> Rendering: {rendering.name}")
						
						RENDER_CONTEXT = rendering;
						rendering.doUpdate(); 
						RENDER_CONTEXT = undefined;
						
						render_time += get_timer() - render_pt;
						_rendered++;
						
						var nextNodes = rendering.getNextNodes();
						
						// print($"     > nextNodes: {nextNodes}");
						
						for( var i = 0, n = array_length(nextNodes); i < n; i++ ) {
							var nextNode = nextNodes[i];
							// print($"→→ Push {nextNode.internalName} to queue [{nextNode.isRenderable()}].");
							if(!is(nextNode, __Node_Base) || !nextNode.isRenderable()) continue;
							
							array_push(renderQueue, nextNode);
							if(PROFILER_STAT) array_push(rendering.nextn, nextNode);
						}
						
						// if(runAction && rendering.insp1Update) rendering.insp1button.onClick();
							
						if(PROFILER_STAT) rendering.summarizeReport(render_pt, renderQueue);
						
					} else if(rendering.force_requeue)
						array_push(renderQueue, rendering);
					
					LOG_BLOCK_END
					
					var _timer = (get_timer() - _time_frame) / 1_000_000;
					if(_maxDuration != infinity && _timer >= _maxDuration) {
						// print($"Break rendering midframe after {_timer}s [{_rendered} nodes].")
						return false;
					}
				}
			
			} catch(e) log_warning("Render", exception_print(e));
			
			postRender();
			return true;
		}
		
		static postRender = function() {
			render_time /= 1000;
				
			if(global.FLAG.renderTime || logFlag >= 1) 
				LOG($"=== RENDER FRAME {GLOBAL_CURRENT_FRAME} COMPLETE IN {(get_timer() - t1) / 1000} ms ===\n");
				
			if(logFlag > 1) {
				LOG($"=== RENDER SUMMARY STA ===");
				LOG($"  total time:  {(get_timer() - t1) / 1000} ms");
				LOG($"  leaf:        {leaf_time / 1000} ms");
				LOG($"  render loop: {(get_timer() - t) / 1000} ms");
				LOG($"  render only: {render_time} ms");
				LOG($"=== RENDER SUMMARY END ===");
			}
			
			// print("\n============== render stat ==============");
			// print($"Get value hit: {global.getvalue_hit}");
			
			project.postRender();
			
			LOG_END
			GraphRefresh();
			FORCE_UPDATE = false;
		}
		
		static renderTo = function(_node) {
			var _time_frame = get_timer();
			var _rendered   = 0;
			var _completed  = false;
			
			try {
				while(array_length(renderQueue)) {
					var rendering  = array_shift(renderQueue);
					var renderable = rendering.isRenderable();
					
					if(renderable) {
						var render_pt = get_timer();
						rendering.doUpdate(); 
						render_time += get_timer() - render_pt;
						_rendered++;
						
						var nextNodes = rendering.getNextNodes();
						
						for( var i = 0, n = array_length(nextNodes); i < n; i++ ) {
							var nextNode = nextNodes[i];
							if(!is(nextNode, __Node_Base) || !nextNode.isRenderable()) continue;
							
							array_push(renderQueue, nextNode);
							if(PROFILER_STAT) array_push(rendering.nextn, nextNode);
						}
						
						if(PROFILER_STAT) rendering.summarizeReport(render_pt, renderQueue);
						
						if(rendering == _node) {
							_completed = true;
							break;
						}
						
					} else if(rendering.force_requeue)
						array_push(renderQueue, rendering);
				}
			
			} catch(e) {
				log_warning("Render", exception_print(e));
			}
			
			if(_completed) {
				render_time /= 1000;
				project.postRender();
				
				GraphRefresh();
			}
		}
		
		render = renderGraph;
		
		init();
	}
	
	function Render(_project = PROJECT, _partial = false, _runAction = false) { 
		if(_project.attributes.update_on_release && mouse_check_button(mb_any))
			return noone;
		
		if(RENDERING == undefined) {
			WILL_RENDERING = undefined;
			
			var _ren = new RenderObject(_project, _partial, _runAction);
			var _fin = _ren.render(PREFERENCES.render_max_time);
			RENDERING   = _fin? undefined : _ren;
			RENDER_LEAF = [];
			
			return RENDERING;
		}
		
		WILL_RENDERING = { project: _project, partial: _partial };
		return noone; 
	}
	
	function RenderSync(_project = PROJECT, _partial = false, _runAction = false) {
		if(_project.attributes.update_on_release && mouse_check_button(mb_any))
			return noone;
		
		var _renderObj = new RenderObject(_project, _partial, _runAction);
		    _renderObj.render(infinity);
		return _renderObj;
	}
	
	function __renderListReset(arr) { 
		array_foreach(arr, function(a,i) /*=>*/ { a.setRenderStatus(false); if(has(a, "nodes")) __renderListReset(a.nodes); return true; });
	}
	
	function RenderList(arr) {
		LOG_BLOCK_START
		if(global.FLAG.render == 1) LOG($"=============== RENDER LIST START [{array_length(arr)}] ===============");
		var queue = ds_queue_create();
		
		try {
			var rendering = noone;
			var error	  = 0;
			var t		  = current_time;
			
			__renderListReset(arr);
			
			// get leaf node
			for( var i = 0, n = array_length(arr); i < n; i++ )
				arr[i].passiveDynamic = false;
			
			for( var i = 0, n = array_length(arr); i < n; i++ ) {
				var _node = arr[i];
				
				if(!__nodeIsRenderLeaf(_node))
					continue;
				
				if(global.FLAG.render == 1) LOG($"Found leaf {_node.internalName}");
				ds_queue_enqueue(queue, _node);
				_node.forwardPassiveDynamic();
			}
			
			if(global.FLAG.render == 1) LOG("Get leaf complete: found " + string(ds_queue_size(queue)) + " leaves.");
			if(global.FLAG.render == 1) LOG("=== Start rendering ===");
			
			// render forward
			while(!ds_queue_empty(queue)) {
				LOG_BLOCK_START
				rendering = ds_queue_dequeue(queue)
				var renderable = rendering.isRenderable();
				
				if(global.FLAG.render == 1) LOG($"Rendering {rendering.internalName} ({rendering.display_name}) : {renderable? "Update" : "Pass"}");
				
				if(renderable) {
					rendering.doUpdate();
					
					var nextNodes = rendering.getNextNodes();
					for( var i = 0, n = array_length(nextNodes); i < n; i++ ) {
						var _node = nextNodes[i];
						if(array_exists(arr, _node) && _node.isRenderable())
							ds_queue_enqueue(queue, _node);
					}
				} 
				
				LOG_BLOCK_END
			}
		
		} catch(e) {
			log_warning("Render", exception_print(e));
		}
		
		LOG_BLOCK_END
		if(global.FLAG.render == 1) LOG("=== RENDER COMPLETE ===\n");
		LOG_END
		
		ds_queue_destroy(queue);
	}
#endregion

#region tree
	function NodeTreeItem(_node = noone) constructor {
		x = 0;
		y = 0;
		
		node      = _node;
		parent    = noone;
		children  = [];
		childAmo  = 0;
		
		surfaceChild = undefined;
		nodeChain    = undefined;
		
		height   = 1;
		
		hovering = false;
		selected = false;
		expanded = true;
		
		if(node != noone) {
			node.treeItem = self;
			
			var _frm = [];
			for(var i = 0, n = array_length(node.inputDisplayList); i < n; i++) { //inputs
				var jun = node.inputDisplayList[i];
				var _fr = jun.getNodeFrom(false);
				if(_fr == noone || !_fr.active) continue;
				
				array_push(_frm, _fr);
				if(surfaceChild == undefined && jun.type == VALUE_TYPE.surface)
					surfaceChild = _fr;
			}
			
			_frm = array_unique(_frm);
			children = array_create(array_length(_frm));
			for( var i = 0, n = array_length(_frm); i < n; i++ )
				children[i] = new NodeTreeItem(_frm[i]).setParent(self);
		}
		
		static setParent = function(p) /*=>*/ { parent = p; return self; }
		static getChild  = function() /*=>*/ {return array_length(children) == 1? children[0] : noone};
		
		static setHeight = function() {
			childAmo  = array_length(children);
			
			if(childAmo == 0) return;
			
			if(childAmo == 1) {
				var hh = 0;
				var lh, ch = self;
				
				do {
					lh = ch;
					ch = ch.getChild();
					hh++;
				} until(ch == noone);
				
				height = hh;
				
				if(!array_empty(lh.children))
					array_foreach(lh.children, function(c,i) /*=>*/ {return c.setHeight()});
				
			} else array_foreach(children, function(c,i) /*=>*/ {return c.setHeight()});
		}
		
		static createChain = function() {
			nodeChain = parent && parent.surfaceChild == node? parent.nodeChain : [];
			array_push(nodeChain, self);
			
			for( var i = 0, n = array_length(children); i < n; i++ ) 
				children[i].createChain();
		}
	
		static toggleExpand = function(_exp) {
			
			var _len = array_length(children);
			if(_len > 1) { expanded = _exp; return; } 
			
			if(_len == 1) children[0].toggleExpand();
		}
	}
	
	function NodeTreeSort(_project = PROJECT, _nlist = _project.nodes) { 
		var roots = [];
		var tree  = [];
		
		for( var i = 0, n = array_length(_nlist); i < n; i++ ) {
			var _node = _nlist[i];
			
			if(is(_node, Node_Frame)) continue;
			if(!_node.active)         continue;
			
			if(is(_node, Node_Collection)) 
				_node.nodeTree = NodeTreeSort(_project, _node.nodes);
			
			if(array_empty(_node.getNodeTo())) 
				array_push(tree, new NodeTreeItem(_node));
		}
		
		array_foreach(tree, function(t,i) /*=>*/ {return t.setHeight()});
		// array_foreach(tree, (t,i) => t.createChain());
		
		var _tree = new NodeTreeItem();
		    _tree.children = tree;
		   
		if(_nlist == _project.nodes)
			_project.nodeTree = _tree;
		
		return _tree;
	}
#endregion

#region log
	function logGlobalNode(_txt) {
		if(!is(RENDER_CONTEXT, __Node_Base)) return;
		RENDER_CONTEXT.logNode(_txt, false);
	}
#endregion