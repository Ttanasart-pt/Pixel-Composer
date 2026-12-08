/// @description init
event_inherited();

#region resize
	dialog_resizable = true;
	dialog_w_min = ui(480);
	dialog_h_min = ui(320);
	dialog_w_max = WIN_W - ui(32);
	dialog_h_max = WIN_H - ui(32);
	
	onResize = function() {
		PREFERENCES.dialog_add_node_width  = dialog_w;
		PREFERENCES.dialog_add_node_height = dialog_h;
	}
	
	onResetPosition = function() {
		dialog_w_max = min(dialog_w_max, WIN_W - ui(8) - dialog_x);
		dialog_h_max = min(dialog_h_max, WIN_H - ui(8) - dialog_y);
		
		dialog_w  = clamp(dialog_w, dialog_w_min, dialog_w_max);
		dialog_h  = clamp(dialog_h, dialog_h_min, dialog_h_max);
	}
#endregion

#region page
	mode = 0;
	
	btg_mode = new buttonGroup(["Node","Asset"], function(i) /*=>*/ {return setMode(i)});
	
	function setMode(i) {
		mode = i;
		
		if(search_string != "") {
			if(mode == 0) searchNodes();
			else          searchAssets();
		}
	}
#endregion

#region data
	draggable = false;
	dialog_w  = clamp(PREFERENCES.dialog_add_node_width,  dialog_w_min, dialog_w_max);
	dialog_h  = clamp(PREFERENCES.dialog_add_node_height, dialog_h_min, dialog_h_max);
	volatile  = true;
	destroy_on_click_out = true;
	
	context_str       = "Add Node";
	title             = "Add node";
	node_target_x	  = undefined;
	node_target_y	  = undefined;
	
	junction_called   = noone;
	build_at_junction = false;
	node_replace      = noone;
	
	node_list         = [];
	node_selecting    =  0;
	node_focusing     = -1;
	
	recent_nodes = [];
	var _context = context ?? PANEL_GRAPH.getCurrentContext();
	if(is_array(global.RECENT_NODES))
	for( var i = 0, n = array_length(global.RECENT_NODES); i < n; i++ ) {
		var _nodeIndex = global.RECENT_NODES[i];
		if(!has(ALL_NODES, _nodeIndex)) continue;
		
		var _node = ALL_NODES[$ _nodeIndex];
		
		if(!_node.show_in_recent) 
			continue;
		
		if(_node.context != noone && !array_exists(_node.context, instanceof(_context)))
			continue;
			
		array_push(recent_nodes, _node);
	}
	
	node_tooltip   = noone;
	node_tooltip_x = 0;
	node_tooltip_y = 0;
	node_surface   = noone;
	node_icon      = noone;
	node_icon_fil  = true;
	node_icon_x    = 0;
	node_icon_y    = 0;
	
	node_goto      = undefined;
	node_goto_draw = undefined;
	node_goto_fade = 0;
	
	anchor = ANCHOR.left | ANCHOR.top;
	node_menu_selecting = noone;
	
	display_grid_size = ui(56); display_grid_size_to = display_grid_size;
	display_list_size = ui(28); display_list_size_to = display_list_size;
	
	left_free  = true;
	right_free = !mouse_rclick();
	is_global  = PANEL_GRAPH.getCurrentContext() == noone;
	
	tooltip_surface   = -1;
	content_hoverable = true;
	
	canvas       = false;
	collapsed    = {};
	
	hk_edit_node = noone;
	hk_editing   = noone;
	hk_selecting = noone;
	
	subgroups      = [];
	subgroups_size = [];
	subgroup_index = 0;
	
	menuDialog     = undefined;
	
	view_tooltip   = new tooltipSelector("View",  [ __txt("view_grid", "Grid view"), __txt("view_list", "List view") ]);
	group_tooltip  = new tooltipSelector("Group", [ __txt("Disabled"), __txt("Inline"), __txt("Stacked") ]);
	
	#region ---- category ----
		category = NODE_CATEGORY;
		
		switch(instanceof(context)) {
			case "Node_DynaSurf" : category = NODE_PCX_CATEGORY; break;
		}
		
		draw_set_font(f_p2);
		var maxLen = 0;
		for(var i = 0, n = array_length(category); i < n; i++) {
			var cat = category[i];
			
			if(cat[$ "filter"] != undefined && !array_exists(cat.filter, instanceof(context)))
				continue;
			
			var name = __txt(string_trim(cat.name, ["/"]));
			maxLen   = max(maxLen, string_width(name));
		}
		
		node_category_width = maxLen + ui(32) + PREFERENCES.dialog_add_node_icon * ui(32);
		category_width      = node_category_width;
	#endregion
	
	function isTop() { return true; }
	
	function trigger_favourite(nodeName = undefined) {
		if(!is_string(nodeName)) return;
		
		array_toggle(NODE_FAV, nodeName);
		refreshNodeFavourite();
		PREF_SAVE();
	}
	
	function rightClick(node, path = undefined) {
		if(!is(node, NodeObject)) return;
		
		node_menu_selecting = node;
		var fav = struct_exists(NODE_FAV_MAP, node.nodeName);
		var fvt = fav? __txt("add_node_remove_favourite", "Remove from favourite") : __txt("add_node_add_favourite", "Add to favourite");
		hk_selecting = struct_try_get(GRAPH_ADD_NODE_MAPS, node.nodeName, noone);
		
		var menu = [ menuItem(fvt, trigger_favourite, THEME.star, noone, noone, node.nodeName) ];
		if(path != undefined)
			array_push(menu, menuItem("View original path", function(p) /*=>*/ {
				search_string           = "";
				tb_search._input_text   = "";
				tb_search._current_text = "";
				
				searchNodes();
				setPage(p.categoryId, max(0, p.groupId));
				node_goto = p.node;
			}).setParam(path));
		array_push(menu, -1);
		
		array_append(menu, [
			menuItem(__txt("Edit Hotkey"),  function() /*=>*/ { 
				var _n  = node_menu_selecting.nodeName;
				var _hk = __fnGraph_BuildNode(_n);
				
				hk_edit_node = node_menu_selecting;
				hk_editing   = _hk.modify();
			}),
			
			menuItem(__txt("Reset Hotkey"), function() /*=>*/ {return hk_selecting.reset(true)}, THEME.refresh_20).setActive(hk_selecting != noone && hk_selecting.isModified()),
		]);
		
		menuCall("add_node_window_menu", menu, 0, 0, fa_left);
	}
	
	function checkValid(node, skipConnect = false) {
		if(!is(node, NodeObject))             return true;
		if(!node.show_in_global && is_global) return false;
		if(!node.is_supported_os)                return false;
		
		return true;
	}
	
	function setPage(pageIndex, subPageIndex = 0) {
		ADD_NODE_PAGE = min(pageIndex, array_length(category) - 1);
		subgroups      = [];
		subgroup_index = 0;
		node_list      = [];
		
		if(ADD_NODE_PAGE == -2) { // All
			for( var i = 0, n = array_length(category); i < n; i++ ) {
				var cat = category[i];			
				var catName = cat.name;
				var curSec  = undefined;
				
				if(cat[$ "filter"] != undefined && !array_exists(cat.filter, instanceof(context)))
					continue;
				
				for( var j = 0, m = array_length(cat.list); j < m; j++ ) {
					var _node = cat.list[j];
					if(is(_node, NodeObject)) {
						if(!_node.isVisible()) continue;
						array_push(node_list, _node);
					}
					
					if(is_string(_node)) {
						var _isSub = string_starts_with(_node, "/");
						if(_isSub) continue;
						array_push(node_list, $"{catName}/{_node}");
						
						// var _secName = _isSub? $"{catName}/{curSec}{_node}" : $"{catName}/{_node}";
					}
				}
			}
		
		} else if(ADD_NODE_PAGE == -1) { // New
			for( var i = 0, n = array_length(NEW_NODES); i < n; i++ )
				array_push(node_list, NEW_NODES[i]);
		
		} else if(ADD_NODE_PAGE == NODE_PAGE_DEFAULT && category == NODE_CATEGORY) { // page 0 global context
			var sug = [];
			
			if(junction_called != noone) {
				array_append(sug, nodeReleatedQuery(
					junction_called.connect_type == CONNECT_TYPE.input? "connectTo" : "connectFrom", 
					junction_called.type
				));
			}
			
			array_append(sug, nodeReleatedQuery("context", instanceof(context)));
			
			if(!array_empty(sug)) {
				array_push(node_list, "Related");
				for( var i = 0, n = array_length(sug); i < n; i++ ) {
					var k = array_safe_get_fast(sug, i);
					if(k == 0) continue;
					if(has(ALL_NODES, k))
						array_push(node_list, ALL_NODES[$ k]);
				}
			}
			
			var _fvnd = [];
			for( var i = 0, n = array_length(NODE_FAV); i < n; i++ ) {
				var _nodeFav = NODE_FAV[i];
				if(!has(ALL_NODES, _nodeFav)) continue;
				
				var _node = ALL_NODES[$ _nodeFav];
				if(!_node.show_in_recent) continue;
				
				array_push(_fvnd, _node);
			}
			array_sort(_fvnd, function(v1, v2) /*=>*/ {return string_compare(v1.name, v2.name)});
			
			if(!array_empty(_fvnd)) {
				array_push(node_list, "Favourites");
				for( var i = 0, n = array_length(_fvnd); i < n; i++ ) array_push(node_list, _fvnd[i]);
			}
			
			if(!array_empty(recent_nodes)) {
				array_push(node_list, "Recents");
				for( var i = 0, n = array_length(recent_nodes); i < n; i++ )
					array_push(node_list, recent_nodes[i]);
			}
			
			if(!array_empty(NODE_COMMONS)) {
				array_push(node_list, "Commons");
				for( var i = 0, n = array_length(NODE_COMMONS); i < n; i++ ) {
					var _nodeIndex = NODE_COMMONS[i];
					if(!has(ALL_NODES, _nodeIndex)) continue;
					
					var _node = ALL_NODES[$ _nodeIndex];
					array_push(node_list, _node);
				}
					
			}
			
		} else {
			var _l = category[ADD_NODE_PAGE].list;
			for( var i = 0, n = array_length(_l); i < n; i++ ) {
				var _node = _l[i];
				if(is(_node, NodeObject) && !_node.isVisible()) continue;
				array_push(node_list, _node);
			}
		}
		
		for( var i = 0, n = array_length(node_list); i < n; i++ ) {
			var _node = node_list[i];
			if(!is_string(_node)) continue;
			if(string_starts_with(_node, "/")) continue;
			
			array_push(subgroups, _node);
		}
		
		setSubgroup(subPageIndex);
	}
	
	function setSubgroup(_subg) {
		subgroup_index   = _subg;
		ADD_NODE_SUBPAGE = _subg;
	}
#endregion

#region pie
	function onInit() {
		if(!key_mod_press(ALT) && mouse_rclick()) {
			var pie = pieMenuCallGen("pie_add_node", dialog_x, dialog_y);
			if(pie) {
				pie.setHalf();
				pie.onActivate = function() /*=>*/ { instance_destroy(); instance_destroy(o_dialog_menubox); }
			}
		}
	}
#endregion

#region build
	buildCallback = undefined;
	doCallback    = true;
	
	function buildNode(_node, _param = {}) {
		instance_destroy();
		instance_destroy(o_dialog_menubox);
		
		if(!_node) return;
		if(canvas) return context.addNodeTool(_node); 
		
		var _new_node = noone;
		var _inputs   = [];
		var _outputs  = [];
		
		var nodex = node_target_x ?? PANEL_GRAPH.mouse_grid_x;
		var nodey = node_target_y ?? PANEL_GRAPH.mouse_grid_y;
		
		if(is(_node, NodeObject)) {
			var _context = context ?? PANEL_GRAPH.getCurrentContext();
			var _skipc   = false;
			
			if(is(context, Node_Collection_Inline)) {
				_context = context.group;
				_skipc   = true;
			}
			
			_new_node = _node.build(nodex, nodey, _context, _param, _skipc);
			if(!_new_node) return;
			if(_new_node.set_default) _new_node.resetDefault()
			
			if(category == NODE_CATEGORY && _node.show_in_recent) {
				array_remove(global.RECENT_NODES, _node.nodeName);
				array_insert(global.RECENT_NODES, 0, _node.nodeName);
				
				if(array_length(global.RECENT_NODES) > PREFERENCES.node_recents_amount)
					array_pop(global.RECENT_NODES);
			}
			
			if(is(context, Node_Collection_Inline))
				context.addNode(_new_node);
			
			for( var i = 0, n = array_length(_new_node.inputs); i < n; i++ ) 
				array_push(_inputs, _new_node.inputs[i]);
			
			if(_new_node.dummy_input)
				array_push(_inputs, _new_node.dummy_input);
			
			for( var i = 0, n = array_length(_new_node.outputs); i < n; i++ ) 
				array_push(_outputs, _new_node.outputs[i]);
			
			var _query = struct_try_get(_param, "query", {});
			if(struct_try_get(_query, "type") == "preset") {
				_new_node.skipDefault();
				_new_node.setPreset(_query[$ "value"]);
			}
			
		} else if(is(_node, NodeAction)) {  // NOT IMPLEMENTED
			var _dat = _node.build(nodex, nodey,, _param);
			if(_dat == noone) return;
			
			var _node_in  = _dat[$ "inputNode"]  ?? noone;
			var _node_out = _dat[$ "outputNode"] ?? noone;
			
			run_in(1, function(a) /*=>*/ {return PANEL_GRAPH.selectDragNode(a, false)}, [_dat.nodeArray]);
			
			if(_node_in != noone)
			for( var i = 0, n = array_length(_node_in.inputs); i < n; i++ ) 
				array_push(_inputs, _node_in.inputs[i]);
			
			if(_node_out != noone)
			for( var i = 0, n = array_length(_node_out.outputs); i < n; i++ ) 
				array_push(_outputs, _node_out.outputs[i]);
			
		} else { // Collection
			var _new_list = APPEND(_node.path);
			if(_new_list == noone) return;
			
			var tx = 99999;
			var ty = 99999;
			for( var i = 0; i < array_length(_new_list); i++ ) {
				tx = min(tx, _new_list[i].x);
				ty = min(tx, _new_list[i].y);
				
				if(is(context, Node_Collection_Inline) && !is(_new_list[i], Node_Collection_Inline))
					context.addNode(_new_list[i]);
			}
			
			var shx = tx - nodex;
			var shy = ty - nodey;
			
			for( var i = 0; i < array_length(_new_list); i++ ) {
				_new_list[i].x -= shx;
				_new_list[i].y -= shy;
			}
			
			for( var i = 0; i < array_length(_new_list); i++ ) {
				var _in = _new_list[i].inputs;
				for( var j = 0; j < array_length(_in); j++ ) {
					if(_in[j].value_from == noone)
						array_push(_inputs, _in[j]);
				}
				
				var _ot = _new_list[i].outputs;
				for( var j = 0; j < array_length(_ot); j++ ) {
					if(array_empty(_ot[j].value_to))
						array_push(_outputs, _ot[j]);
				}
			}
			
			_new_node = array_safe_get_fast(_new_list, 0, noone);
		}
		
		if(_new_node) { // Select
			if(PANEL_INSPECTOR) PANEL_INSPECTOR.setInspecting(_new_node);
			
			if(PANEL_GRAPH && PANEL_GRAPH == preFocus && PREFERENCES.node_add_select && node_replace == noone)
				run_in(1, function(_n, _j) /*=>*/ {return PANEL_GRAPH.selectDragNode(_n, _j)}, [_new_node, junction_called == noone]);
			
			if(doCallback && buildCallback != undefined) buildCallback(_new_node);
		}
		
		if(node_replace != noone) { // Replace Nodes
			nodeReplace(node_replace, _new_node);
			return;
		}
		
		if(junction_called != noone) { // Connect to called junction
			var _call_input = junction_called.connect_type == CONNECT_TYPE.input;
			var _from       = junction_called.value_from;
			var _call_node  = junction_called.node;
			var _junc_list  = _call_input? _outputs : _inputs;
			
			for(var i = 0; i < array_length(_junc_list); i++) {
				var _target = _junc_list[i]; 
				if(!_target.auto_connect) continue;
				
				if(_call_input && junction_called.isConnectableStrict(_junc_list[i]) == 1) {
					junction_called.setFrom(_junc_list[i]);
					_new_node.x -= _new_node.w;
					
					if(build_at_junction) {
						_new_node.x = _call_node.x - _new_node.w - 32;
						_new_node.y = junction_called.ry;
					}
					break;
				} 
				
				if(!_call_input && _junc_list[i].isConnectableStrict(junction_called) == 1) {
					_junc_list[i].setFrom(junction_called);
					
					if(build_at_junction) {
						_new_node.x = _call_node.x + _call_node.w + 32;
						_new_node.y = junction_called.ry;
					}
					break;
				}
			}
			
			if(!_call_input || _from == noone) return;
			
			for(var i = 0; i < array_length(_inputs); i++) {
				var _target = _inputs[i]; 
				if(_target.isConnectableStrict(_from) == 1) {
					_target.setFrom(_from);
					break;
				}
			}
		}
		
	}
#endregion

#region content
	cat_disp_y = undefined;
	
	content_x  = 0;
	content_y  = 0;
	
	content_w  = 1;
	content_h  = 1;
	
	catagory_pane = new scrollPane(category_width, dialog_h - ui(66), function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear, 1);
		
		var font  = f_p2;
		var fontS = f_p2b;
		
		var ww    = catagory_pane.surface_w;
		var hh    = 0;
		var hg    = line_get_height(font, 4);
		var start = category == NODE_CATEGORY? -2 : 0;
		
		for(var i = start, n = array_length(category); i < n; i++) {
			var name  = "";
			var cat   = undefined;
			
			     if(i == -2) name = "All";
			else if(i == -1) name = "New";
			else {
				cat  = category[i];
				name = cat.name;
				
				if(cat[$ "filter"] != undefined) {
					if(!array_exists(cat.filter, instanceof(context))) {
						if(ADD_NODE_PAGE == i) 
							setPage(NODE_PAGE_DEFAULT);
						continue;
					}
					draw_set_color(COLORS._main_text_accent);
				}
			}
			
			var _hov = false;
			
			if(sHOVER && catagory_pane.hover && point_in_rectangle(_m[0], _m[1], 0, _y + hh, ww, _y + hh + hg - 1)) {
				catagory_pane.hover_content = true;
				
				BLEND_OVERRIDE
				draw_sprite_stretched_ext(THEME.box_r5_clr, 0, 0, _y + hh, ww, hg, CDEF.main_ltgrey, 1);
				BLEND_NORMAL
				
				_hov = true;
				
				if(i != ADD_NODE_PAGE && (mouse_lclick(sFOCUS) || init_rclick)) {
					setPage(i);
					content_pane.scroll_y		= 0;
					content_pane.scroll_y_raw	= 0;
					content_pane.scroll_y_to	= 0;
				}
			}
			
			var cc = COLORS._main_text_inner;
			
			switch(name) {
				case "All" : 
				case "New" : 
				case "Favourites" : 
				case "Action" : 
				case "Custom" : 
				case "Extra" : 
					cc = merge_color(COLORS._main_text_inner, COLORS._main_text_sub, 0.75);
					break;
			}
			
			if(i == ADD_NODE_PAGE)
				cat_disp_y = _y + hh;
			
			if(i == ADD_NODE_PAGE) draw_set_text(fontS, fa_left, fa_center, COLORS._main_text_accent);
			else                   draw_set_text(font,  fa_left, fa_center, cc);
			
			var _is_extra = name == "Extra";
			
			var _tx = ui(6);
			var _ty = _y + hh + hg / 2;
			
			if(PREFERENCES.dialog_add_node_icon) {
				var spr = cat && cat[$ "filter"] != undefined && is(context, Node)? context.icon : undefined;
				if(!sprite_exists(spr))
					spr = asset_get_index($"s_node_cat_{string_lower(name)}");
				
				if(sprite_exists(spr)) {
					var _ss = (hg - ui(6)) / sprite_get_width(spr);
					var _cc = i == ADD_NODE_PAGE? COLORS._main_accent : COLORS._main_icon;
					var _aa = i == ADD_NODE_PAGE? 1 : .75;
					
					gpu_set_tex_filter(true);
					draw_sprite_ext(spr, 0, _tx + hg / 2, _ty, _ss, _ss, 0, _cc, _aa);
					gpu_set_tex_filter(false);
				}
				
				_tx += hg + ui(2);
			}
			
			name = __txt(name);
			draw_text_add(_tx, _ty, name);
			
			if(_is_extra) {
				var _cx = _tx + string_width(name) + ui(4);
				var _cy = _ty - string_height(name) / 2 + ui(6);
				
				gpu_set_colorwriteenable(1, 1, 1, 0);
				draw_sprite_ui(THEME.patreon_supporter, 0, _cx, _cy, 1, 1, 0, _hov? COLORS._main_icon_dark : COLORS.panel_bg_clear, 1);
				gpu_set_colorwriteenable(1, 1, 1, 1);
				
				draw_sprite_ui(THEME.patreon_supporter, 1, _cx, _cy, 1, 1, 0, i == ADD_NODE_PAGE? COLORS._main_text_accent : cc, 1);
			}
			
			if(cat && cat[$ "color"] != undefined) {
				var cc = merge_color(COLORS._main_icon_dark, cat.color, .5);
				draw_sprite_stretched_ext(THEME.ui_panel, 0, 0, _y + hh, ui(4), hg, cc, 1);
				// draw_sprite_stretched_ext(THEME.ui_panel, 1, 0, _y + hh, ww,    hg, cc, 1);
			}
			
			hh += hg;
		}
		
		return hh;
	});
	catagory_pane.scroll_color_bg        = undefined;
	catagory_pane.scroll_color_bar_alpha = .5;
	
	subcatagory_x = 0;
	subcatagory_y = 0;
	subcatagory_w = ui(128);
	
	subcatagory_pane = new scrollPane(subcatagory_w, dialog_h - ui(66), function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear_inner, 0);
		draw_sprite_stretched(THEME.ui_panel_bg, 1, subcatagory_x, subcatagory_y, content_w, content_h);
		
		var font  = f_p2;
		var fontS = f_p2b;
		var yy    = _y + ui(4);
		var hh    = 0 + ui(4);
		var hg    = line_get_height(font, 4);
		
		var  ww     = subcatagory_pane.surface_w;
		var _hover  = subcatagory_pane.hover;
		var _active = subcatagory_pane.active;
		
		var txtW    = 0;
		
		for( var i = 0, n = array_length(subgroups); i < n; i++ ) {
			var _hv = _hover && point_in_rectangle(_m[0], _m[1], 0, yy, ww, yy + hg - ui(1)); 
			var _sz = array_safe_get(subgroups_size, i, 1);
			if(_sz == 0) continue;
			
			if(_hv) {
				draw_sprite_stretched_ext(THEME.box_r5_clr, 0, ui(4), yy, ww - ui(4), hg, CDEF.main_grey, 1);
				if(mouse_lclick(_active) || init_rclick) setSubgroup(i);
			}
			
			var _txt = __txt(subgroups[i]);
			var _f   = i == subgroup_index? fontS : font;
			var _c   = i == subgroup_index? COLORS._main_text_accent : COLORS._main_text_sub;
			
			draw_set_text(_f, fa_left, fa_top, _c);
			draw_text_add(ui(12), yy + ui(2), _txt);
			txtW = max(txtW, string_width(_txt));
			
			yy += hg;
			hh += hg;
		}
		
		subcatagory_w = max(ui(128), txtW + ui(24));
		
		return hh;
	});
	
	subcatagory_pane.show_scroll   = false;
	subcatagory_pane.scroll_resize = false;
	
	content_pane = new scrollPane(dialog_w - category_width - ui(40), dialog_h - ui(66), function(_y, _m) {
		draw_clear_alpha(c_white, 0);
		
		if(node_list == noone) { setPage(NODE_PAGE_DEFAULT); return 0; }
		
		var _hover = sHOVER && content_pane.hover;
		var _focus = sFOCUS && content_pane.active;
		var _list  = [];
		var ww     = content_pane.surface_w;
		var conh   = content_pane.surface_h;
		var hh     = 0;
		
		var _subg_cur = -1;
		subgroups_size = array_create(array_length(subgroups), 0);
		
		for( var i = 0, n = array_length(node_list); i < n; i++ ) {
			var _n = node_list[i];
			if(!checkValid(_n)) continue;
				
			if(PREFERENCES.dialog_add_node_grouping != 2 || array_empty(subgroups)) {
				array_push(_list, _n); 
				continue;
			}
			
			if(is_string(_n) && !string_starts_with(_n, "/"))
				_subg_cur++
				
			else if(_subg_cur == subgroup_index)
				array_push(_list, _n);
			
			if(is(_n, NodeObject) && _subg_cur >= 0) subgroups_size[_subg_cur]++;
		}
		
		var node_count    = array_length(_list);
		var group_labels  = [];
		var _hoverContent = _hover;
		var _lbh    = PREFERENCES.dialog_add_node_grouping == 1? ui(24) : ui(16);
		var _repeat = PREFERENCES.dialog_add_node_grouping == 2 || ADD_NODE_PAGE < 0; // show duplicated nodes in all/new pages.
		var _shown  = {};
		
		if(!content_hoverable) _hoverContent = false;
		content_hoverable = true;
			
		var drwCnt = 0;
			
		if(PREFERENCES.dialog_add_node_view == 0) { // grid
			var grid_size  = display_grid_size;
			var grid_width = grid_size * 1.25;
			var grid_space = ui(12);
			var curr_height = 0;
			
			var col   = floor(ww / (grid_width + grid_space));
			var row   = ceil(node_count / col);
			var yy    = _y + grid_space;
			var lh    = line_get_height(f_p3);
			var cProg = 0;
			var grdH  = grid_size + grid_space + lh*3;
			
			hh += grid_space;
			
			grid_width   = round(ww - grid_space) / col - grid_space;
			
			for(var index = 0; index < node_count; index++) {
				var _node = _list[index];
				if(is_undefined(_node)) continue;
				
				if(is(_node, NodeObject)) {
					if(is_global && !_node.show_in_global) continue;
					if(!_repeat && has(_shown, _node))     continue;
					
					_shown[$ _node] = 1;
				}
				
				if(is_string(_node)) {
					if(PREFERENCES.dialog_add_node_grouping == 0) continue;
					if(PREFERENCES.dialog_add_node_grouping == 1 && string_starts_with(_node, "/")) continue;
					
					hh += curr_height;
					yy += curr_height;
					
					cProg = 0;
					curr_height = 0;
					var _key = $"{ADD_NODE_PAGE}:{index}";
					
					array_push(group_labels, { y: yy, text: __txt(string_trim_start(_node, ["/"])), key: _key });
					
					if(struct_try_get(collapsed, _key, 0)) {
						hh += _lbh + ui(4);
						yy += _lbh + ui(4);
						
						while(index + 1 < node_count) {
							var _s = _list[index + 1];
							if(is_string(_s) && (!string_starts_with(_s, "/") || PREFERENCES.dialog_add_node_grouping == 2)) break;
							
							index++;
						}
					} else {
						hh += _lbh + ui(12);
						yy += _lbh + ui(12);
					}
					continue;
				}
				
				var _name = _node.getName();
				var _draw = yy > -grdH && yy < conh;
				
				if(_draw) {
					drwCnt++;
					var _nx   = grid_space + (grid_width + grid_space) * cProg;
					var _boxx = _nx + (grid_width - grid_size) / 2;
					var cc    = c_white;
					var spr   = _node.getSpr();
					
					     if(is(_node, NodeObject))  cc = c_white;
					else if(is(_node, NodeAction))  cc = COLORS.add_node_blend_action;
					else if(is(_node, AddNodeItem)) cc = COLORS.add_node_blend_generic;
					else                            cc = COLORS.dialog_add_node_collection;
					
					if(!struct_try_get(_node, "hide_bg", false)) {
						BLEND_OVERRIDE
						var nc = colorMultiply(cc, CDEF.main_black);
						draw_sprite_stretched_ext(THEME.node_bg, 0, _nx, yy, grid_width, grid_size, nc, 1);
						BLEND_NORMAL
					}
					
					var _hov = _hoverContent && point_in_rectangle(_m[0], _m[1], _nx, yy, _nx + grid_width, yy + grid_size);
					if(is(_node, NodeAction_create) && array_empty(PANEL_GRAPH.nodes_selecting)) _hov = false;
					
					if(_hov) {
						content_pane.hover_content = true;
						draw_sprite_stretched_ext(THEME.node_bg, 2, _nx, yy, grid_width, grid_size, COLORS._main_accent, 1);
						
						if(sFOCUS) {
							if(mouse_lrelease(left_free) || (init_rclick && mouse_rrelease())) 
								buildNode(_node);
								
							if(mouse_rrelease(right_free)) 
								rightClick(_node);
						}
					}
					
					if(_node == node_goto) {
						content_pane.setScroll(-hh + content_pane.surface_h / 2);
						node_goto      = undefined;
						node_goto_draw = _node;
						node_goto_fade = 1;
					}
					
					if(_node == node_goto_draw && node_goto_fade > 0) {
						var aa = node_goto_fade * 1;
						draw_sprite_stretched_ext(THEME.node_bg, 2, _nx, yy, grid_width, grid_size, COLORS._main_accent, aa);
						node_goto_fade = lerp_float(node_goto_fade, 0, 50);
					}
					
					if(is(_node, NodeObject)) {
						_node.drawGrid(_nx, yy, _m[0], _m[1], grid_width, grid_size);
						
					} else {
						var spr_x = _boxx + grid_size / 2;
						var spr_y = yy + grid_size / 2;
						var spr_a = 1;
						
						if(is(_node, NodeAction_create) && array_empty(PANEL_GRAPH.nodes_selecting)) spr_a = .5;
						if(variable_struct_exists(_node, "getSpr")) _node.getSpr();
						
						if(sprite_exists(spr)) {
							if(is(_node, NodeAction))
								 draw_sprite_fit(spr, 0, spr_x, spr_y, grid_size - ui(16), grid_size - ui(16), c_white, spr_a);
							else draw_sprite_ui_uniform(spr, 0, spr_x, spr_y, 0.5, c_white, spr_a);
						}
						
						if(is(_node, NodeAction) && !struct_try_get(_node, "hide_bg", false))
							draw_sprite_ui_uniform(THEME.play_action, 0, _boxx + grid_size - 16, yy + grid_size - 16, 1, COLORS.add_node_blend_action);
					}
					
					if(_node.getTooltip() != "" || _node.getTooltipSpr() != noone) {
						gpu_set_tex_filter(true);
						BLEND_ADD
						if(_hoverContent && point_in_rectangle(_m[0], _m[1], _nx, yy, _nx + ui(16), yy + ui(16))) {
							content_pane.hover_content = true;
							
							draw_sprite_ui_uniform(THEME.info, 0, _nx + ui(8), yy + ui(8), 0.7, COLORS._main_icon, 1.0);
							node_tooltip   = _node;
							node_tooltip_x = content_pane.x + _nx;
							node_tooltip_y = content_pane.y + yy;
						} else 
							draw_sprite_ui_uniform(THEME.info, 0, _nx + ui(8), yy + ui(8), 0.7, COLORS._main_icon, 0.5);
						BLEND_NORMAL
						gpu_set_tex_filter(false);
					}
					
					var  cc   = COLORS._main_text;
					if(is(_node, NodeAction_manager)) cc = COLORS._main_text_sub;
					if(is(_node, NodeAction_create))  cc = array_empty(PANEL_GRAPH.nodes_selecting)? COLORS._main_text_sub : COLORS._main_value_positive;
					
					draw_set_text(f_p3, fa_center, fa_top, cc);
					draw_text_ext_add(_boxx + grid_size / 2, yy + grid_size + 4, _name, -1, grid_width);
					
					var name_height = string_height_ext(_name, -1, grid_width) + 8;
					curr_height = max(curr_height, grid_size + grid_space + name_height);
					
				} else {
					draw_set_font(f_p3);
					var name_height = string_height_ext(_name, -1, grid_width) + 8;
					curr_height = max(curr_height, grid_size + grid_space + name_height);
					
				}
				
				if(++cProg >= col) {
					hh += curr_height;
					yy += curr_height;
					
					cProg       = 0;
					curr_height = 0;
				}
			}
			
			if(PREFERENCES.dialog_add_node_grouping) {
				var len = array_length(group_labels);
				if(len && group_labels[0].y < 0) {
					gpu_set_blendmode(bm_subtract);
					draw_set_color(c_white);
					draw_rectangle(0, 0, ww, _lbh + ui(12), false);
					gpu_set_blendmode(bm_normal);
					
					content_hoverable = content_hoverable && !point_in_rectangle(_m[0], _m[1], 0, 0, ww, _lbh + ui(12));
				}
				
				var _cAll = 0;
				
				for( var i = 0; i < len; i++ ) {
					var lb    = group_labels[i];
					var _name = lb.text;
					var _key  = lb.key;
					var _coll = struct_try_get(collapsed, _key, 0);
					
					var _yy = max(lb.y, i == len - 1? ui(8) : min(ui(8), group_labels[i + 1].y - ui(32)));
					var _hv = _hover && point_in_rectangle(_m[0], _m[1], 0, _yy, ww, _yy + _lbh);
					var _tc = COLORS._main_text_sub;
					
					BLEND_OVERRIDE
					if(PREFERENCES.dialog_add_node_grouping == 1)
                    	draw_sprite_stretched_ext(THEME.box_r5_clr, 0, ui(16), _yy, ww - ui(32), _lbh, _hv? COLORS.section_hover : COLORS.section_bg, 1);
                    else {
                    	draw_set_color(COLORS.panel_bg_clear_inner);
                    	draw_rectangle(ui(16), _yy, ww - ui(16), _yy + _lbh, false);
                    }
                    
					if(_hv && _focus) {
						if(PREFERENCES.dialog_add_node_grouping == 2) _tc = COLORS._main_text;
						
                    	if(DOUBLE_CLICK) {
                    		_cAll = _coll? -1 : 1;
                    		left_free = false;
                    		
                    	} else if(mouse_lpress()) {
                        	if(_coll) struct_set(collapsed, _key, 0);
                        	else      struct_set(collapsed, _key, 1);
                    		left_free = false;
                        }
                    }
                        
					BLEND_NORMAL
					
					draw_sprite_ui(THEME.arrow, _coll? 0 : 3, ui(16 + 16), _yy + _lbh / 2, 1, 1, 0, COLORS._main_icon, 1);    
					draw_set_text(f_p2, fa_left, fa_center, _tc);
					draw_text_add(ui(16 + 28), _yy + _lbh / 2, __txt(_name));
				}
				
					 if(_cAll ==  1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 0); } 
				else if(_cAll == -1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 1); }
			}
			
			hh += curr_height;
			yy += curr_height;
			
			if(_hover && key_mod_press(KCONTROL) && MOUSE_WHEEL != 0)
				display_grid_size_to = clamp(display_grid_size_to + ui(8) * MOUSE_WHEEL, ui(32), ui(128));
			display_grid_size = lerp_float(display_grid_size, display_grid_size_to, 3);
			
		} else if(PREFERENCES.dialog_add_node_view == 1) { // list
			var list_width  = ww;
			var list_height = display_list_size;
			
			var bg_ind = 0;
			var yy     = _y + ui(12);
			var pd     = ui(8);
			var sec_pd = ui(4);
			
			hh = list_height;
			
			for(var i = 0; i < node_count; i++) {
				var _node = _list[i];
				if(is_undefined(_node)) continue;
				
				if(is_string(_node)) {
					if(PREFERENCES.dialog_add_node_grouping == 0) continue;
					if(PREFERENCES.dialog_add_node_grouping == 1 && string_starts_with(_node, "/"))
						continue;
					
					hh += sec_pd * bool(i);
					yy += sec_pd * bool(i);
					
					var _key = $"{ADD_NODE_PAGE}:{i}";
					
					array_push(group_labels, { y: yy, text: __txt(string_trim_start(_node, ["/"])), key: _key });
					
					if(struct_try_get(collapsed, _key, 0)) {
						hh += _lbh;
						yy += _lbh;
						
						while(i + 1 < node_count) {
							var _s = _list[i + 1];
							if(is_string(_s) && (!string_starts_with(_s, "/") || PREFERENCES.dialog_add_node_grouping == 2)) break;
							
							i++;
						}
					} else {
						hh += _lbh + sec_pd;
						yy += _lbh + sec_pd;
					}
					continue;
				}
				
				if(is(_node, NodeObject)) {
					if(is_global && !_node.show_in_global) continue;
					if(!_repeat && has(_shown, _node))     continue;
					
					_shown[$ _node] = 1;
				}
				
				if(yy < -list_height) {
					yy += list_height;
					hh += list_height;
					continue;
				}
				
				if(yy > conh) {
					hh += list_height * (node_count - 1 - i);
					break;
				}
				
				drwCnt++;
				var spr = _node.getSpr();
				
				if(++bg_ind % 2) draw_sprite_stretched_add(THEME.node_bg, 0, pd, yy, list_width - pd * 2, list_height, COLORS.node_base_bg, 0.1);
				
				var _hov = _hoverContent && point_in_rectangle(_m[0], _m[1], pd + ui(16 * 2), yy, list_width, yy + list_height - 1);
				if(is(_node, NodeAction_create) && array_empty(PANEL_GRAPH.nodes_selecting)) _hov = false;
				
				if(_hov) {
					content_pane.hover_content = true;
					node_icon      = spr;
					node_icon_x    = content_pane.x + pd + list_height / 2 + ui(32);
					node_icon_y    = content_pane.y + yy + list_height / 2;
					node_icon_fil  = true;
					
					draw_sprite_stretched_ext(THEME.node_bg, 2, pd, yy, list_width - pd * 2, list_height, COLORS._main_accent, 1);
					
					if(sFOCUS) {
						if(mouse_lrelease(left_free) || (init_rclick && mouse_rrelease()))
							buildNode(_node);
							
						if(mouse_rrelease(right_free)) 
							rightClick(_node);
					}
				}
				
				var tx = 0;
				
				if(_node == node_goto) {
					content_pane.setScroll(-hh + content_pane.surface_h / 2);
					node_goto      = undefined;
					node_goto_draw = _node;
					node_goto_fade = 1;
				}
				
				if(_node == node_goto_draw && node_goto_fade > 0) {
					var aa = node_goto_fade * 1;
					draw_sprite_stretched_ext(THEME.node_bg, 0, pd, yy, list_width - pd * 2, list_height, COLORS._main_accent, aa);
					node_goto_fade = lerp_float(node_goto_fade, 0, 50);
				}
				
				if(is(_node, NodeObject)) {
					tx = _node.drawList(pd, yy, _m[0], _m[1], list_height, list_width - pd);
					var _hotkey = GRAPH_ADD_NODE_MAPS[$ _node.nodeName];
					if(_hotkey != undefined) {
						draw_set_text(f_hotkey, fa_right, fa_center, COLORS._main_text_sub);
						draw_text_add(ww - ui(16), yy + list_height / 2, _hotkey.getKeyName());
					}
					
				} else {
					var spr_x = pd + list_height / 2 + ui(32);
					var spr_y = yy + list_height / 2;
					var spr_a = 1;
					
					if(is(_node, NodeAction_create) && array_empty(PANEL_GRAPH.nodes_selecting)) spr_a = .5;
					
					if(variable_struct_exists(_node, "getSpr")) _node.getSpr();
					if(sprite_exists(spr)) {
						var ss = (list_height - ui(8)) / max(sprite_get_width(spr), sprite_get_height(spr));
						draw_sprite_ext(spr, 0, spr_x, spr_y, ss, ss, 0, c_white, spr_a);
					}
					
					if(is(_node, NodeAction) && !struct_try_get(_node, "hide_bg", false))
						draw_sprite_ui_uniform(THEME.play_action, 0, spr_x + list_height / 2 - 8, spr_y + list_height / 2 - 8, 0.5, COLORS.add_node_blend_action);
					
					var _name = _node.getName();
					var  cc   = COLORS._main_text;
					
					if(is(_node, NodeAction_manager)) 
						cc = COLORS._main_text_sub;
						
					if(is(_node, NodeAction_create)) {
						cc = array_empty(PANEL_GRAPH.nodes_selecting)? COLORS._main_text_sub : COLORS._main_value_positive;
						if(array_empty(PANEL_GRAPH.nodes_selecting))
							_name = __txt("Select Node(s) to Create Action.")
					}
					
					tx = pd + list_height + ui(32 + 4);
					draw_set_text(f_p2, fa_left, fa_center, cc);
					draw_text_add(tx, yy + list_height / 2, _name);
					tx += string_width(_node.getName());
				}
				
				if(_hoverContent && point_in_rectangle(_m[0], _m[1], 0, yy, pd + ui(32), yy + list_height - 1)) {
					if(is(_node, NodeObject)) {
						var fav = struct_exists(NODE_FAV_MAP, _node.nodeName);
						gpu_set_tex_filter(true); BLEND_ADD
						draw_sprite_ui_uniform(THEME.favorite, fav, pd + ui(16), yy + list_height / 2, .8, c_white, .5);
						gpu_set_tex_filter(false); BLEND_NORMAL
						
						if(mouse_lpress(sFOCUS)) trigger_favourite(_node.nodeName);
					}
				}
				
				var _hinfo = _hoverContent && point_in_circle(_m[0], _m[1], tx + ui(12), yy + list_height / 2, list_height / 2);
				if(_node.getTooltip() != "" || _node.getTooltipSpr() != noone) {
					gpu_set_tex_filter(true);
					BLEND_ADD
					draw_sprite_ui_uniform(THEME.info, 0, tx + ui(12), yy + list_height / 2, 0.7, COLORS._main_icon, .5 + _hinfo * .25);
					BLEND_NORMAL
					gpu_set_tex_filter(false);
					
					if(_hinfo) {
						node_tooltip   = _node;
						node_tooltip_x = content_pane.x + pd;
						node_tooltip_y = content_pane.y + yy
					}
				}
				
				yy += list_height;
				hh += list_height;
			}
			
			if(PREFERENCES.dialog_add_node_grouping) {
				var len = array_length(group_labels);
				if(len && group_labels[0].y < 0) {
					gpu_set_blendmode(bm_subtract);
					draw_set_color(c_white);
					draw_rectangle(0, 0, ww, _lbh + sec_pd + ui(4), false);
					gpu_set_blendmode(bm_normal);
					
					content_hoverable = content_hoverable && !point_in_rectangle(_m[0], _m[1], 0, 0, ww, _lbh + ui(12));
				}
				
				var _cAll = 0;
				
				for( var i = 0; i < len; i++ ) {
					var lb = group_labels[i];
					var _name = lb.text;
					var _key  = lb.key;
					var _coll = struct_try_get(collapsed, _key, 0);
					
					var _yy = max(lb.y, i == len - 1? ui(8) : min(ui(8), group_labels[i + 1].y - ui(32)));
					var _hv = _hover && point_in_rectangle(_m[0], _m[1], 0, _yy, ww, _yy + _lbh);
					var _tc = COLORS._main_text_sub;
					
					BLEND_OVERRIDE
					if(PREFERENCES.dialog_add_node_grouping == 1)
                    	draw_sprite_stretched_ext(THEME.box_r5_clr, 0, ui(16), _yy, ww - ui(32), _lbh, _hv? COLORS.section_hover : COLORS.section_bg, 1);
                	else {
                    	draw_set_color(COLORS.panel_bg_clear_inner);
                    	draw_rectangle(ui(16), _yy, ww - ui(16), _yy + _lbh, false);
                    }
                    
					if(_hv && _focus) {
						if(PREFERENCES.dialog_add_node_grouping == 2) _tc = COLORS._main_text;
						
                    	if(DOUBLE_CLICK) {
                    		_cAll = _coll? -1 : 1;
                    		left_free = false;
                    		
                    	} else if(mouse_lpress()) {
                        	if(_coll) struct_set(collapsed, _key, 0);
                        	else      struct_set(collapsed, _key, 1);
                    		left_free = false;
                        	
                        }
                    }
                        
					BLEND_NORMAL
					
					draw_sprite_ui(THEME.arrow, _coll? 0 : 3, ui(16 + 16), _yy + _lbh / 2, 1, 1, 0, COLORS._main_icon, 1);    
					
					draw_set_text(f_p2, fa_left, fa_center, _tc);
					draw_text_add(ui(16 + 28), _yy + _lbh / 2, __txt(_name));
				}
				
					 if(_cAll ==  1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 0); } 
				else if(_cAll == -1) { for( var i = 0; i < len; i++ ) struct_set(collapsed, group_labels[i].key, 1); }
			}
			
			if(_hover && key_mod_press(KCONTROL) && MOUSE_WHEEL != 0)
				display_list_size_to = clamp(display_list_size_to + ui(4) * MOUSE_WHEEL, ui(16), ui(64));
			display_list_size = lerp_float(display_list_size, display_list_size_to, 3);
		}
		
		if(mouse_lrelease()) left_free = true;
		
		return hh;
	});
	
	if(PREFERENCES.add_node_remember) {
		content_pane.scroll_y_raw = ADD_NODE_SCROLL;
		content_pane.scroll_y_to  = ADD_NODE_SCROLL;
		
	} else {
		ADD_NODE_PAGE    = 0;
		ADD_NODE_SUBPAGE = 0;
	}
	
	setPage(ADD_NODE_PAGE, ADD_NODE_SUBPAGE);
#endregion

#region search
	if(NODE_SEARCH_INDEXED == 0) nodeIndexStart();
	
	search_string = "";
	searching_str = "";
	searching     = false;
	search_list   = [];
	search_prlist = ds_priority_create();
	
	search_start_time = 0;
	searching_index   = 0;
	search_index_stat = 0;
	
	search_lower  = "";
	search_array  = [];
	
	search_steam  = true;
	march_array   = [0,0];
	
	KEYBOARD_RESET
	tb_search = textBox_Text(function(str) /*=>*/ { 
		search_string = string(str); 
		     if(mode == 0) searchNodes(); 
		else if(mode == 1) searchAssets(); 
		
	}).setAlign(fa_left).setAutoupdate().setHide(2);
	tb_search.activate();
	
	function searchNodes(_force = false) { 
		if(search_string == "" || (search_string == searching_str && !_force)) return;
		
		ds_priority_clear(search_prlist);
		
		search_start_time = get_timer();
		searching_index   = 0;
		search_index_stat = NODE_SEARCH_INDEXED;
		
		searching_str = search_string;
		search_lower  = string_lower(search_string);
		search_array  = string_to_array(search_lower);
		
		searching    = true;
	}
	
	function searchingNodes() { 
		var t = get_timer();
		// print($"    > Searching {search_lower} [{searching_index}/{array_length(NODE_INDEX)}]")
		
		#region Internal Add
			if(has(ALL_NODES, search_string)) {
				var _node = ALL_NODES[$ search_string];
				var searchData = { 
					search : true, 
					name   : _node.name, 
					node   : _node, 
					param  : undefined, 
					match  : [99999,noone], 
					weight : 99999, 
					path   : undefined, 
				};
				
				ds_priority_add(search_prlist, searchData, 99999);
			}
		#endregion
		
		#region Nodes Index
			var ctxStr   = instanceof(context);
			
			for(n = array_length(NODE_INDEX); searching_index < n; searching_index++ ) {
				var _nodeData = NODE_INDEX[searching_index];
				if(!_nodeData.visible) continue;
				
				var _node    = _nodeData.node;
				
				var _name    = _nodeData.name;
				var _nameArr = _nodeData.nameArr;
				
				var _path    = _nodeData.path;
				var _mtch    = _nodeData.matchRes;
				
				var _catFilter = _path.cateFilter;
				if(_catFilter != undefined && !has(_catFilter, ctxStr)) 
					continue;
				
				var _match     = string_partial_match_array(_nameArr, search_array, _mtch);
				var _matchNode = _match[0] > -1000;
				var _param     = "";
				
				// Alias
				var _alis = _nodeData.alias;
				var _alia = _nodeData.aliasArray;
				for( var k = 0, p = array_length(_alis); k < p; k++ ) {
					var mat = string_partial_match_array(_alia[k], search_array);
					mat[0]--;
					if(mat[0] >= _match[0]) {
						_match = mat;
						_param = {
							type  : "alias",
							value : _node.tags[k]
						};
					}
				}
				var _matchNode = _match[0] > -1000;
				
				// Preset
				var _pres = _nodeData.preset;
				for( var p = 0, m = array_length(_pres); p < m; p++ ) {
					var _presetData = _pres[p];
					var pname = _presetData.name;
					var pnode = _presetData.isNode;
					if(!pnode && !_matchNode) continue;
					
					var mat = string_partial_match_res(pname, search_lower);
					if(!pnode) mat[0] -= 10;
					
					if(mat[0] > 0) {
						if(!pnode) mat[1] = array_copy_trim_start(mat[1], string_length(_name) + 1);
						
						var searchData = { 
							search : true, 
							name   : _node.name, 
							node   : _node, 
							param  : {
								type  : "preset",
								value : _presetData.key,
								data  : _presetData.preset, 
							}, 
							
							match  : mat, 
							weight : mat[0], 
							path   : _path, 
						};
						
						ds_priority_add(search_prlist, searchData, mat[0]);
					}
				}
				
				if(!_matchNode) continue;
				
				// Fav
				if(is(_node, NodeObject)) {
					if(_match[0] > -1000 && PREFERENCES.dialog_add_node_search_fav && has(NODE_FAV_MAP, _node.nodeName)) 
						_match[0] += 100;
					
					if(PREFERENCES.dialog_add_node_search_typ && is(junction_called, NodeValue)) {
						var _b = junction_called.connect == CONNECT_TYPE.input? _node.output_type_mask : _node.input_type_mask;
						_match[0] += bool(_b & value_bit(junction_called.type)) * 5;
					}
					
				}
				
				var searchData = { 
					search : true, 
					name   : _node.name, 
					node   : _node, 
					param  : _param, 
					match  : _match, 
					weight : _match[0], 
					path   : _path, 
				};
				
				ds_priority_add(search_prlist, searchData, _match[0]);
				if(get_timer() - t > 50_000) { searching_index++; return; }
			}
		#endregion
		
		#region Collection
			if(PREFERENCES.dialog_add_node_collection)
				searchCollectionData(search_prlist, search_string, search_steam);
		#endregion
		
		#region Tunnel
			var _match   = string_partial_match_res("tunnel", search_lower);
			var _tunnels = PROJECT.tunnel_keys;
			var _tunnelOutNode = ALL_NODES[$ "Node_Tunnel_Out"];
				
			if(_match[0] > -9999) {
				for( var i = 0, n = array_length(_tunnels); i < n; i++ ) {
					var _tun = _tunnels[i];
					if(_tun == "") continue;
					
					var _match = string_partial_match_res("tunnel " + string_lower(_tun), search_lower);
					if(_match[0] <= -9999) continue;
					_match[0] += 100;
					
					var searchData = { 
						search : true, 
						name   : _tunnelOutNode.name, 
						node   : _tunnelOutNode, 
						param  : { type: "value", value: _tun }, 
						match  : _match, 
						weight : _match[0], 
						path   : undefined, 
					};
					
					ds_priority_add(search_prlist, searchData, _match[0]);
				}
				
			} else {
				for( var i = 0, n = array_length(_tunnels); i < n; i++ ) {
					var _tun = _tunnels[i];
					if(_tun == "") continue;
					
					var _match = string_partial_match_res(string_lower(_tun), search_lower);
					if(_match[0] <= -9999) continue;
					_match[0] += 100;
					
					var searchData = { 
						search : true, 
						name   : _tunnelOutNode.name, 
						node   : _tunnelOutNode, 
						param  : { type: "value", value: _tun }, 
						match  : _match, 
						weight : _match[0], 
						path   : undefined, 
					};
					
					ds_priority_add(search_prlist, searchData, _match[0]);
				}
				
			}
		#endregion
		
		// print($"search for '{search_string}' completed in {(get_timer() - search_start_time) / 1000}ms");
		searching = false;
	}
	
	function searchNodeSort() {
		var dspr = ds_priority_create();
		ds_priority_copy(dspr, search_prlist);
		
		var _curr_weight = undefined;
		var _curr_arr    = [];
		search_list      = [];
		
		repeat(ds_priority_size(dspr)) {
			var _data = ds_priority_delete_max(dspr);
			var _wigh = _data.weight;
			
			if(_curr_weight != _wigh) { // group node with the same weight and sort alphanumerically
				if(!array_empty(_curr_arr)) {
					array_sort(_curr_arr, function(a,b) /*=>*/ {return string_compare(a.name, b.name)});
					array_append(search_list, _curr_arr);
				}
				
				_curr_arr    = [_data];
				_curr_weight = _wigh;
				
			} else
				array_push(_curr_arr, _data);
				
		}
		
		ds_priority_destroy(dspr);
		
		if(!array_empty(_curr_arr)) {
			array_sort(_curr_arr, function(a,b) /*=>*/ {return string_compare(a.name, b.name)});
			array_append(search_list, _curr_arr);
		}
		
	}
	
	search_pane = new scrollPane(dialog_w - ui(36), dialog_h - ui(66), function(_y, _m) {
		draw_clear_alpha(c_white, 0);
		
		var equation = hk_editing == noone && string_char_at(search_string, 0) == "=";
		var amo		 = array_length(search_list);
		var ww       = search_pane.surface_w;
		var hh		 = 0;
		var _hover	 = sHOVER && search_pane.hover;
		
		var grid_size  = ui(56);
		var grid_width = ui(80);
		var grid_space = ui(12);
		
		var highlight  = PREFERENCES.dialog_add_node_search_high;
		
		if(equation) {
			var eq  = string_replace(search_string, "=", "");
			var tx  = search_pane.w / 2;
			var cy  = search_pane.h / 2;
			
			draw_set_text(f_h5, fa_center, fa_bottom, COLORS._main_text_sub);
			var ty  = cy - ui(8);
			var txt = __txt("add_node_create_equation", "Create equation") + ": " + eq;
			draw_text_line(tx, ty, txt, -1, search_pane.w - ui(32));
			
			draw_set_text(f_p0, fa_center, fa_top, COLORS._main_text_sub);
			var ty  = cy - ui(4);
			var txt = __txt("add_node_equation_enter", "Press Enter to create equation node.");
			draw_text_add(tx, ty, txt);
			
			if(KEYBOARD_ENTER) buildNode(ALL_NODES[$ "Node_Equation"], { query: { type: "alias", value: eq } });
			
			return hh;
		}
		
		if(PREFERENCES.dialog_add_node_view == 0) { // grid
			var col = floor(search_pane.surface_w / (grid_width + grid_space));
			var yy  = _y + grid_space;
			var ind = 0;
			var nmh = 0;
			var cc;
			
			grid_width = round(search_pane.surface_w - grid_space) / col - grid_space;
			hh += (grid_space + grid_size) * 2;
			
			for(var i = 0; i < amo; i++) {
				var s_res  = search_list[i];
				var _node  = s_res;
				var _param = {};
				var _query = {};
				var _mrng  = noone;
				var _path  = undefined;
				
				if(s_res[$ "search"]) {
					_node  = s_res.node;
					_query = s_res.param;
					_mrng  = s_res.match[1];
					_path  = s_res.path;
				}
				
				if(!checkValid(_node, false)) continue;
				
				_param.search_string = highlight? search_string : 0;
				_param.query = _query;
				
				var _nx   = grid_space + (grid_width + grid_space) * ind;
				var _boxx = _nx + (grid_width - grid_size) / 2;
				var _drw  = yy > -grid_size && yy < search_pane.h;
				
				if(_drw) {
						 if(is(_node, NodeObject))	cc = c_white;
					else if(is(_node, NodeAction))	cc = COLORS.add_node_blend_action;
					else if(is(_node, AddNodeItem))	cc = COLORS.add_node_blend_generic;
					else							cc = COLORS.dialog_add_node_collection;
					
					var spr = has(_node, "getSpr")? _node.getSpr() : _node.spr;
					
					if(!struct_try_get(_node, "hide_bg", false)) {
						BLEND_OVERRIDE
						var nc = colorMultiply(cc, CDEF.main_black);
						draw_sprite_stretched_ext(THEME.node_bg, 0, _nx, yy, grid_width, grid_size, nc, 1);
						BLEND_NORMAL
					}
					
					var _minput = _hover && (MOUSE_MOVED || mouse_release(mb_any));
					if(_minput && point_in_rectangle(_m[0], _m[1], _nx, yy, _nx + grid_width, yy + grid_size)) {
						search_pane.hover_content = true;
						node_selecting = i;
						
						if(mouse_lrelease(sFOCUS))
							buildNode(_node, _param);
							
						else if(has(_node, "node") && mouse_rrelease(right_free && sFOCUS))
							rightClick(_node, _path);
					}
					
					if(node_selecting == i) {
						draw_sprite_stretched_ext(THEME.node_bg, 2, _nx, yy, grid_width, grid_size, COLORS._main_accent, 1);
						if(hk_editing == noone && KEYBOARD_ENTER)
							buildNode(_node, _param);
					}
					
					if(is(_node, NodeObject)) {
						_node.drawGrid(_nx, yy, _m[0], _m[1], grid_width, grid_size, _param);
						
					} else {
						if(sprite_exists(spr)) {
							var _si = current_time * PREFERENCES.collection_preview_speed /  3000;
							var _sw = sprite_get_width(spr);
							var _sh = sprite_get_height(spr);
							var _ss = ui(32) / max(_sw, _sh);
					
							var _sox = sprite_get_xoffset(spr);
							var _soy = sprite_get_yoffset(spr);
					
							var _sx = _boxx + grid_size / 2;
							var _sy =  yy   + grid_size / 2;
							_sx -= (_sw / 2 - _sox) * _ss;
							_sy -= (_sh / 2 - _soy) * _ss;
					
							draw_sprite_ext(spr, _si, _sx, _sy, _ss, _ss, 0, c_white, 1);
						}
					
						if(is(_node, NodeAction) && !struct_try_get(_node, "hide_bg", false))
							draw_sprite_ui_uniform(THEME.play_action, 0, _boxx + grid_size - 16, yy + grid_size - 16, 1, COLORS.add_node_blend_action);
					}
					
					if(has(_node, "tooltip") && (_node.getTooltip() != "" || _node.getTooltipSpr() != noone)) {
						BLEND_ADD
						if(_hover && point_in_rectangle(_m[0], _m[1], _nx, yy, _nx + ui(16), yy + ui(16))) {
							search_pane.hover_content = true;
							
							draw_sprite_ui_uniform(THEME.info, 0, _nx + ui(8), yy + ui(8), 0.7, COLORS._main_icon, 1.0);
							node_tooltip   = _node;
							node_tooltip_x = search_pane.x + _nx;
							node_tooltip_y = search_pane.y + yy
						} else 
							draw_sprite_ui_uniform(THEME.info, 0, _nx + ui(8), yy + ui(8), 0.7, COLORS._main_icon, 0.5);
						BLEND_NORMAL
					}
				
				}
				
				var _name = _node.getName();
				var _nmy  = yy + grid_size + 4, _nmh = 0;
				var _drw  = _nmy > -grid_size && _nmy < search_pane.h;
				
				var _pKey  = undefined;
				if(struct_try_get(_query, "type") == "preset") {
					var _preset = _query.data;
					if(_preset.content[$ "asNode"]) 
						 _name = _query[$ "value"];
					else _pKey = _query[$ "value"];
					
				} else if(has(_query, "value"))
					_pKey = _query[$ "value"];
				
				if(_pKey != undefined) {
					draw_set_font(f_p3);
					_pKey = string_trim_start(_pKey, ["-4|"]);
					_pKey = string_title(_pKey);
					
					draw_set_text(f_p3, fa_center, fa_top, COLORS._main_text_sub);
					_nmh = string_height_ext(_name, -1, grid_width);
					if(_drw) draw_text_ext_add(_boxx + grid_size / 2, _nmy, _name, -1, grid_width); 
					_nmy += _nmh - ui(2);
					
					draw_set_text(f_p3, fa_center, fa_top, COLORS._main_text);
					var _qhh = string_height_ext(_pKey, -1, grid_width);
					if(_drw) {
						if(highlight && _mrng != noone) _qhh = draw_text_match_range_ext(_boxx + grid_size / 2, _nmy, _pKey, grid_width, _mrng); 
						else draw_text_ext(_boxx + grid_size / 2, _nmy, _pKey, -1, grid_width); 
					}
					
					_nmy += _qhh;
					_nmh += _qhh;
					
				} else {
					draw_set_font(f_p3);
					_nmh = string_height_ext(_name, -1, grid_width);
				
					draw_set_text(f_p3, fa_center, fa_top, COLORS._main_text);
					if(_drw) {
						if(highlight && _mrng != noone) 
							_nmh = draw_text_match_range_ext(_boxx + grid_size / 2, _nmy, _name, grid_width, _mrng);
						else draw_text_ext(_boxx + grid_size / 2, _nmy, _name, -1, grid_width);
					}
				}
				
				nmh = max(nmh, _nmh);
				
				if(node_focusing == i) search_pane.scroll_y_to = -max(0, hh - search_pane.h);	
					
				if(++ind >= col) {
					ind = 0;
					var hght = grid_size + grid_space + nmh;
					nmh = 0;
					hh += hght;
					yy += hght;
				}
			}
			
		} else if(PREFERENCES.dialog_add_node_view == 1) { // list
			var list_width  = search_pane.surface_w;
			var list_height = ui(28);
			var sy  = _y + list_height / 2;
			var pd  = ui(8);
			var ind = 0;
			
			for(var i = 0; i < amo; i++) {
				var s_res  = search_list[i];
				var yy     = sy + list_height * ind;
				var yc     = yy + list_height / 2;
				
				var _node  = s_res;
				var _query = {};
				var _weig  = 0;
				var _mrng  = noone;
				var _path  = undefined;
				var _param = {};
				
				if(s_res[$ "search"]) {
					_node  = s_res.node;
					_query = s_res.param;
					_weig  = s_res.match[0];
					_mrng  = s_res.match[1];
					_path  = s_res.path;
				}
				
				if(!checkValid(_node, false)) continue;
				ind++;
				
				if(yy < -list_height || yy > search_pane.h) continue;
				_param.search_string = highlight? search_string : 0;
				_param.query  = _query;
				_param.range  = _mrng;
				_param.weight = _weig;
				
				if(i % 2) draw_sprite_stretched_add(THEME.node_bg, 0, pd, yy, list_width - pd * 2, list_height, COLORS.node_base_bg, 0.1);
				
				var spr = has(_node, "getSpr")? _node.getSpr() : _node.spr;
				var _minput  = _hover && (MOUSE_MOVED || mouse_release(mb_any));
				var _mouseOn = point_in_rectangle(_m[0], _m[1], pd + ui(16 * 2), yy, list_width, yy + list_height - 1);
				
				if(_mouseOn) {
					search_pane.hover_content = true;
					node_icon     = spr;
					node_icon_fil = is(_node, NodeObject);
					
					if(struct_try_get(_query, "type") == "preset") {
						var _preset = _query.data;
						if(_preset.content == undefined) _preset.content = json_load_struct(_preset.path);
						if(_preset.thumbnail_data == -1) _preset.thumbnail_data = struct_try_get(_preset.content, "thumbnail", -1);
						var _thm = _preset.getThumbnail();
						
						if(is_just_surface(_thm)) {
							node_icon    = noone;
							node_surface = _thm;
						}
					}
					
					node_icon_x = search_pane.x + pd + list_height / 2 + ui(32);
					node_icon_y = search_pane.y + yc;
					
					if(RUN_IDE) node_icon_x += ui(32);
				}
				
				if(_minput && _mouseOn) {
					node_selecting = i;
					
					if(sFOCUS) {
						if(mouse_lrelease())
							buildNode(_node, _param);
							
						if(has(_node, "node") && mouse_rrelease(right_free))
							rightClick(_node, _path);
					}
				}
				
				if(node_selecting == i) {
					draw_sprite_stretched_ext(THEME.node_bg, 2, pd, yy, list_width - pd * 2, list_height, COLORS._main_accent, 1);
					if(hk_editing == noone && KEYBOARD_ENTER) buildNode(_node, _param);
				}
				
				var tx;
				
				if(is(_node, NodeObject)) {
					var ttx = pd;
					
					if(RUN_IDE) {
						draw_set_text(f_p4, fa_left, fa_center, COLORS._main_text_sub);
						draw_text_add(ttx + ui(8), yy + list_height / 2, _weig);
						ttx += ui(32);
					}
					
					var tx = _node.drawList(ttx, yy, _m[0], _m[1], list_height, list_width - ttx, _param);
					
					var _hotkey = GRAPH_ADD_NODE_MAPS[$ _node.nodeName];
					if(_hotkey != undefined) {
						draw_set_text(f_hotkey, fa_right, fa_center, COLORS._main_text_sub);
						draw_text_add(ww - ui(16), yc, _hotkey.getKeyName());
					}
					
				} else {
					if(sprite_exists(spr)) {
						var _si = current_time * PREFERENCES.collection_preview_speed / 3000;
						var _sw = sprite_get_width(spr);
						var _sh = sprite_get_height(spr);
						var _ss = (list_height - ui(8)) / max(_sw, _sh);
					
						var _sox = sprite_get_xoffset(spr);
						var _soy = sprite_get_yoffset(spr);
					
						var _sx = pd + list_height / 2 + ui(32);
						var _sy = yc;
						_sx -= (_sw / 2 - _sox) * _ss;
						_sy -= (_sh / 2 - _soy) * _ss;
					
						draw_sprite_ext(spr, _si, _sx, _sy, _ss, _ss, 0, c_white, 1);
					
						if(is(_node, NodeAction) && !struct_try_get(_node, "hide_bg", false))
							draw_sprite_ui_uniform(THEME.play_action, 0, _sx + list_height / 2 - 8, _sy + list_height / 2 - 8, 0.5, COLORS.add_node_blend_action);
					}
					
					tx = pd + list_height + ui(32 + 4);
					
					if(is(_node, NodeAction)) {
						draw_sprite_ui_uniform(THEME.arrow, 0, tx + ui(10), yc, 1, COLORS._main_icon);
						tx += ui(20);
						
					} else if(is(_node, FileObject)) {
						draw_sprite_ui_uniform(THEME.folder_16, 0, tx + ui(8), yc, 1, COLORS._main_icon);
						tx += ui(20);
					}
					
					draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
					if(highlight) draw_text_match(tx, yc, _node.getName(), search_string);
					else          draw_text(      tx, yc, _node.getName());
					
					tx += string_width(_node.getName());
				}
				
				if(_hover && point_in_rectangle(_m[0], _m[1], 0, yy, pd + ui(32), yy + list_height - 1)) {
					node_selecting = noone;
					
					if(is(_node, NodeObject)) {
						var fav = struct_exists(NODE_FAV_MAP, _node.nodeName);
						gpu_set_tex_filter(true); BLEND_ADD
						draw_sprite_ui_uniform(THEME.favorite, fav, pd + ui(16), yc, .8, c_white, .5);
						gpu_set_tex_filter(false); BLEND_NORMAL
						
						if(mouse_lpress(sFOCUS)) trigger_favourite(_node.nodeName);
					}
				}
				
				var _toolt = false;
				if(has(_node, "getTooltip"))    _toolt = _toolt || _node.getTooltip()    != "";
				if(has(_node, "getTooltipSpr")) _toolt = _toolt || _node.getTooltipSpr() != noone;
				
				if(_toolt) {
					var _hinfo = _hover && point_in_circle(_m[0], _m[1], tx + ui(12), yc, list_height / 2);
					
					BLEND_ADD
					draw_sprite_ui_uniform(THEME.info, 0, tx + ui(12), yc, 0.7, COLORS._main_icon, .5 + _hinfo * .25);
					BLEND_NORMAL
					
					if(_hinfo) {
						node_tooltip   = _node;
						node_tooltip_x = search_pane.x + pd;
						node_tooltip_y = search_pane.y + yy;
					}
					
					tx += ui(24);
				} else 
					tx += ui(8);
				
				if(_path) {
					var catg = _path.category.name;
					var grop = _path.group;
					var sgrp = _path.subgroup;
					
					draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
					var _txt = __txt(catg);
					if(grop != "") _txt += "/" + __txt(grop);
					if(sgrp != "") _txt += ""  + __txt(sgrp);
					
					var tww = string_width(_txt) + ui(10);
					var thh = list_height - ui(6);
					draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tx, yc - thh / 2, tww, thh, COLORS._main_icon);
					draw_sprite_stretched_add(THEME.box_r2, 1, tx, yc - thh / 2, tww, thh, COLORS._main_icon, .1);
					draw_text_add(tx + ui(5), yc, _txt);
				}
			}
			
			hh = list_height * (ind + 1);
		}
		
		node_focusing = -1;
		
		if(keyboard_check_pressed(vk_up)) {
			if(PREFERENCES.dialog_add_node_view == 0) {
				node_selecting = safe_mod(node_selecting - 1 + amo, amo);
				node_focusing  = node_selecting;
			} else {
				node_selecting--;
				if(node_selecting < 0) {
					node_selecting = amo - 1;
					search_pane.scroll_y_to = -list_height * node_selecting + list_height * 4;
				} else 
					search_pane.scroll_y_to = max(search_pane.scroll_y_to, -list_height * node_selecting + list_height * 4);
			}
		}
		
		if(keyboard_check_pressed(vk_down)) {
			if(PREFERENCES.dialog_add_node_view == 0) {
				node_selecting = safe_mod(node_selecting + 1, amo);
				node_focusing  = node_selecting;
			} else {
				node_selecting++;
				if(node_selecting >= amo) {
					node_selecting = 0;
					search_pane.scroll_y_to = -list_height * node_selecting + list_height * 4;
				} else 
					search_pane.scroll_y_to = min(search_pane.scroll_y_to, -list_height * node_selecting - list_height * 4 + search_pane.h);
			}
		}
		
		return hh;
	});
#endregion

#region functions
	function toggleSearchFav()   { PREFERENCES.dialog_add_node_search_fav = !PREFERENCES.dialog_add_node_search_fav; }
	function toggleSearchType()  { PREFERENCES.dialog_add_node_search_typ = !PREFERENCES.dialog_add_node_search_typ; }
	function toggleSearchColl()  { PREFERENCES.dialog_add_node_collection = !PREFERENCES.dialog_add_node_collection; }
	function toggleSearchSteam() { search_steam = !search_steam; }
#endregion

#region asset
	assetGridSize = ui(64);
	if(global.ASSET_CURRENT == undefined)
		global.ASSET_CURRENT = global.ASSETS;
	
	function gotoDir(dirName) {
		for(var i = 0; i < array_length(global.ASSETS.subDir); i++) {
			var d = global.ASSETS.subDir[i];
			if(d.name != dirName) continue;
			
			d.open = true;
			setContext(d);
		}
	}
	
	function setContext(cont) {
		global.ASSET_CURRENT = cont;
		asset_contentPane.scroll_y_raw = 0;
		asset_contentPane.scroll_y_to	 = 0;
	}

	asset_folderPane = new scrollPane(0, 0, function(_y, _m) {
		draw_clear_alpha(COLORS.panel_bg_clear, 1);
		
		var xx = ui(4);
		var yy = _y;
		var hh  = 0;
		var ww  = asset_folderPane.surface_w - ui(16);
		var hg;
		
		draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
		
		var _setter = function(c) /*=>*/ {return setContext(c)};
		var _params = {
			font    : f_p2,
			hold    : true,
			padding : ui(2), 
			
			context   : global.ASSET_CURRENT, 
			ctxSetter : _setter, 
		}
		
		for(var i = 0, n = array_length(global.ASSETS.subDir); i < n; i++) {
			hg = global.ASSETS.subDir[i].draw(self, xx, yy, _m, ww, sHOVER, sFOCUS, global.ASSETS, _params);
			hh += hg;
			yy += hg;
		}
		
		asset_folderPane.hover_content = true;
		return hh;
	});
	asset_folderPane.scroll_color_bg = CDEF.main_mdblack;
	
	asset_contentPane = new scrollPane(0, 0, function(_y, _m) {
		draw_clear_alpha(c_white, 0);
		
		var contents = search_string == ""? global.ASSET_CURRENT.content : assetSearchResult;
		var amo   = array_length(contents);
		var surfh = asset_contentPane.surface_h + 4;
		var frame = current_time * PREFERENCES.collection_preview_speed / 8000;
		
		var grid_size   = assetGridSize;
		var img_size    = grid_size - ui(16);
		var grid_space  = ui(12);
		var grid_height = grid_size + line_get_height(f_p4, 4);
		
		var col = max(1, floor(asset_contentPane.surface_w / (grid_size + grid_space)));
		var row = ceil(amo / col);
		
		var yy   = _y + grid_space;
		var hght = grid_height + grid_space;
		var hh   = grid_space + hght * row;
		
		var _build = undefined;
		var _ind   = 0;
		
		var row_h  = grid_height;
		
		var scis   = gpu_get_scissor();
		
		for( var i = 0; i < amo; i++ ) {
			var content = contents[i];
			if(content.name == "__icon") continue;
			
			var _r = floor(_ind / col);
			var _c = _ind % col;
			_ind++;
			
			var xx = grid_space + (grid_size + grid_space) * _c;
			
			if(_ind > 1 && _c == 0) {
				yy += row_h;
				hh += row_h;
				row_h = grid_height;
			}
			
			var nam  = content.name;
			
			var draw = yy > -hght && yy < surfh;
			if(draw) {
				BLEND_OVERRIDE
				draw_sprite_stretched_ext(THEME.node_bg, 0, xx, yy, grid_size, grid_size, COLORS.node_base_bg);
				BLEND_NORMAL
				
				var spr = content.getSpr();
				
				if(sprite_exists(spr)) {
					var sw = sprite_get_width(spr);
					var sh = sprite_get_height(spr);
					var ss = img_size / max(sw, sh);
					var sx = xx + (grid_size - sw * ss) / 2;
					var sy = yy + (grid_size - sh * ss) / 2;
					var sn = sprite_get_number(spr);
					
					draw_sprite_ext(spr, frame, sx, sy, ss, ss, 0, c_white, 1);
					
					var _txt = $"{sw}x{sh}";
					if(sn) _txt = $"[{sn}] " + _txt;
					
					draw_set_text(_f_p4, fa_right, fa_bottom, COLORS._main_text_inner);
					var _tw = string_width(_txt) + ui(6);
					var _th = 14;
					var _nx = xx + grid_size - 1 - _tw;
					var _ny = yy + grid_size - _th;
					
					draw_sprite_stretched_ext(THEME.ui_panel, 0, _nx, _ny, _tw, _th - 1, COLORS.panel_bg_clear_inner, 0.85);
					draw_text_add(xx + grid_size - ui(3), yy + grid_size - ui(2), _txt);
					
				} else if(spr == -1) {
					var _rr = lerp(.075, .2, abs(dsin(current_time / 2)));
					draw_circle_ui(xx + grid_size / 2, yy + grid_size / 2, grid_size * .25, _rr, COLORS._main_icon, 1);
				}
				
				draw_set_text(f_p4, fa_center, fa_top, COLORS._main_text);
				gpu_set_scissor(xx, yy + grid_size, grid_size, grid_height);
				draw_text_ext_add(xx + grid_size / 2, yy + grid_size + ui(1), nam, -1, grid_size);
				gpu_set_scissor(scis);
				
				var th = grid_size + ui(1) + string_height_ext(nam, -1, grid_size) + ui(2);
				row_h = max(row_h, th);
				
				var _hov = sHOVER && asset_contentPane.hover && point_in_rectangle(_m[0], _m[1], xx, yy, xx + grid_size, yy + grid_size);
				if(_hov) {
					asset_contentPane.hover_content = true;
					setTOOLTIP([ spr, "sprite" ]);
					
					draw_sprite_stretched_ext(THEME.node_bg, 1, xx, yy, grid_size, grid_size, COLORS._main_accent, 1);
					if(mouse_lpress(sFOCUS)) _build = content;
				}
				
			} else {
				var th = grid_size + ui(1) + string_height_ext(nam, -1, grid_size) + ui(2);
				row_h = max(row_h, th);
				
			}
		}
		
		if(_build != undefined) {
			var nodex = node_target_x ?? PANEL_GRAPH.mouse_grid_x;
			var nodey = node_target_y ?? PANEL_GRAPH.mouse_grid_y;
			var _node = Node_create_Image_path(nodex, nodey, _build.path);
			
			if(PANEL_INSPECTOR) PANEL_INSPECTOR.setInspecting(_node);
			
			if(PANEL_GRAPH && PANEL_GRAPH == preFocus && PREFERENCES.node_add_select)
				run_in(1, function(_n, _j) /*=>*/ {return PANEL_GRAPH.selectDragNode(_n, _j)}, [_node, junction_called == noone]);
			
			instance_destroy();
			instance_destroy(o_dialog_menubox);
		}
		
		return hh;
	});
	
#endregion

#region asset search
	assetSearchResult = [];
	assetSearchPri    = ds_priority_create();

	function searchAssets() {
		assetSearchResult = [];
		if(search_string == "") return;
		
		ds_priority_clear(assetSearchPri);
		
		search_lower  = string_lower(search_string);
		search_array  = string_to_array(search_lower);
		global.ASSETS.search(search_array, assetSearchPri);
		
		var amo = ds_priority_size(assetSearchPri);
		repeat(amo) {
			var _top = ds_priority_delete_max(assetSearchPri);
			array_push(assetSearchResult, _top);
		}
		
	}
	
#endregion