#region ___function calls
	globalvar GRAPH_ADD_NODE_KEYS, GRAPH_ADD_NODE_MAPS;
	
    #macro PANEL_GRAPH_PROJECT_CHECK if(PANEL_GRAPH.project == noone || !PANEL_GRAPH.project.active) return;
	#macro GRAPH_FOCUS        var _n = array_safe_get_fast(PANEL_GRAPH.nodes_selecting, 0, noone); if(_n == noone) return;
	#macro GRAPH_FOCUS_NUMBER var _n = array_safe_get_fast(PANEL_GRAPH.nodes_selecting, 0, noone); if(_n == noone || KEYBOARD_NUMBER == undefined) return;
	
	#macro FN_NODE_CONTEXT_INVOKE if(!variable_global_exists("__FN_NODE_CONTEXT") || variable_global_get("__FN_NODE_CONTEXT") == undefined) variable_global_set("__FN_NODE_CONTEXT", []); \
	array_push(global.__FN_NODE_CONTEXT, function()
	
    function panel_graph_add_node() { CALL("graph_add_node"); PANEL_GRAPH.callAddDialog(); }
    
    function panel_graph_replace_node()            { CALL("graph_replace_node");        PANEL_GRAPH.callReplaceDialog();     }
    function panel_graph_focus_content()           { CALL("graph_focus_content");       PANEL_GRAPH.fullView();              }
    function panel_graph_preview_focus()           { CALL("graph_preview_focus");       PANEL_GRAPH.setCurrentPreview();     }
    
    function panel_graph_select_all()              { CALL("graph_select_all");          PANEL_GRAPH.nodes_selecting = PANEL_GRAPH.nodes_list; }
    function panel_graph_select_none()             { CALL("graph_select_none");         PANEL_GRAPH.nodes_selecting = []; 
                                                                                        PANEL_INSPECTOR.inspecting  = PANEL_GRAPH.getCurrentContext(); }
    function panel_graph_select_prev()             { CALL("graph_select_prev");         PANEL_GRAPH.selectPrevious();        }
    function panel_graph_select_next()             { CALL("graph_select_next");         PANEL_GRAPH.selectNext();            }
    function panel_graph_select_prev_all()         { CALL("graph_select_prev_all");     PANEL_GRAPH.selectAllPrevious();     }
    function panel_graph_select_next_all()         { CALL("graph_select_next_all");     PANEL_GRAPH.selectAllNext();         }
    
    function panel_graph_toggle_grid()             { CALL("graph_toggle_grid");         PANEL_GRAPH.project.graphDisplay.show_grid      = !PANEL_GRAPH.project.graphDisplay.show_grid;        }
    function panel_graph_toggle_meta_view()        { CALL("graph_toggle_meta_view");    PANEL_GRAPH.project.graphDisplay.node_meta_view = !PANEL_GRAPH.project.graphDisplay.node_meta_view;   }
    function panel_graph_toggle_dimension()        { CALL("graph_toggle_dimension");    PANEL_GRAPH.project.graphDisplay.show_dimension = !PANEL_GRAPH.project.graphDisplay.show_dimension;   }
    function panel_graph_toggle_compute()          { CALL("graph_toggle_compute");      PANEL_GRAPH.project.graphDisplay.show_compute   = !PANEL_GRAPH.project.graphDisplay.show_compute;     }
    function panel_graph_toggle_avoid_label()      { CALL("graph_toggle_avoid_label");  PANEL_GRAPH.project.graphDisplay.avoid_label    = !PANEL_GRAPH.project.graphDisplay.avoid_label;      }
    
    function panel_graph_toggle_control()          { CALL("graph_toggle_control");      PREFERENCES.panel_graph_show_control            = !PREFERENCES.panel_graph_show_control;     }
    
    function panel_graph_group()                   { CALL("graph_group");               PANEL_GRAPH.doGroup();                }
    function panel_graph_ungroup()                 { CALL("graph_ungroup");             PANEL_GRAPH.doUngroup();              }
    function panel_graph_uninstance()              { CALL("graph_uninstance");          PANEL_GRAPH.doGroupRemoveInstance();  }
    function panel_graph_update()                  { CALL("graph_update");              PANEL_GRAPH.doGroupUpdate();          }
	
    function panel_graph_canvas_send()             { CALL("graph_canvas_send");         PANEL_GRAPH.setCurrentCanvasSend();   }
    function panel_graph_canvas_copy()             { CALL("graph_canvas_copy");         PANEL_GRAPH.setCurrentCanvas();       }
    function panel_graph_canvas_blend()            { CALL("graph_canvas_blend");        PANEL_GRAPH.setCurrentCanvasBlend();  }
    
    function panel_graph_rename()                  { CALL("graph_rename");              PANEL_GRAPH.doRename();               }
    function panel_graph_delete_break()            { CALL("graph_delete_break");        PANEL_GRAPH.doDelete(false);          }
    function panel_graph_delete_merge()            { CALL("graph_delete_merge");        PANEL_GRAPH.doDelete(true);           }
    function panel_graph_duplicate()               { CALL("graph_duplicate");           PANEL_GRAPH.doDuplicate();            }
    function panel_graph_instance()                { CALL("graph_instance");            PANEL_GRAPH.doInstance();             }
    function panel_graph_copy()                    { CALL("graph_copy");                PANEL_GRAPH.doCopy();                 }
    function panel_graph_paste()                   { CALL("graph_paste");               PANEL_GRAPH.doPaste();                }
    function panel_graph_mass_connect()            { CALL("graph_mass_connect");        PANEL_GRAPH.doMassConnect();          }
    function panel_graph_purge_data()              { CALL("graph_purge_data");          PANEL_GRAPH.doPurge();                }
    
	function panel_graph_halign_right()            { CALL("graph_halign_right");        node_halign(PANEL_GRAPH.nodes_selecting, fa_right,  PANEL_GRAPH.nodes_select_anchor); }
	function panel_graph_halign_center()           { CALL("graph_halign_center");       node_halign(PANEL_GRAPH.nodes_selecting, fa_center, PANEL_GRAPH.nodes_select_anchor); }
	function panel_graph_halign_left()             { CALL("graph_halign_left");         node_halign(PANEL_GRAPH.nodes_selecting, fa_left,   PANEL_GRAPH.nodes_select_anchor); }
	                                    
	function panel_graph_valign_bottom()           { CALL("graph_valign_bottom");       node_valign(PANEL_GRAPH.nodes_selecting, fa_bottom, PANEL_GRAPH.nodes_select_anchor); }
	function panel_graph_valign_middle()           { CALL("graph_valign_middle");       node_valign(PANEL_GRAPH.nodes_selecting, fa_middle, PANEL_GRAPH.nodes_select_anchor); }
	function panel_graph_valign_top()              { CALL("graph_valign_top");          node_valign(PANEL_GRAPH.nodes_selecting, fa_top,    PANEL_GRAPH.nodes_select_anchor); }
	
	function panel_graph_hdistribute()             { CALL("graph_hdistribute");         node_hdistribute(PANEL_GRAPH.nodes_selecting);       }
	function panel_graph_vdistribute()             { CALL("graph_vdistribute");         node_vdistribute(PANEL_GRAPH.nodes_selecting);       }
	
    function panel_graph_auto_organize_all()       { CALL("graph_auto_organize_all");   node_auto_organize(PANEL_GRAPH.nodes_list);      }
    function panel_graph_auto_organize()           { CALL("graph_auto_organize");       node_auto_organize(PANEL_GRAPH.nodes_selecting); }
    function panel_graph_auto_align()              { CALL("graph_auto_align");          node_auto_align(PANEL_GRAPH.nodes_selecting);    }
    function panel_graph_snap_nodes()              { CALL("graph_snap_nodes");          node_snap_grid(PANEL_GRAPH.nodes_selecting, PANEL_GRAPH.project.graphGrid.size);                }
    function panel_graph_search()                  { CALL("graph_search");              PANEL_GRAPH.toggleSearch();                                                                     }
    function panel_graph_toggle_minimap()          { CALL("graph_toggle_minimap");      PANEL_GRAPH.minimap_show = !PANEL_GRAPH.minimap_show;                                           }
                                                                                                                            
    function panel_graph_pan()                     { CALL("graph_pan");                 PANEL_GRAPH.toggleDragKey(); }
    function panel_graph_zoom()                    { CALL("graph_zoom");                PANEL_GRAPH.toggleZoomKey(); }
    
    function panel_graph_send_to_preview()         { CALL("graph_send_to_preview");     PANEL_GRAPH.send_to_preview();                        }
    function panel_graph_preview_window()          { CALL("graph_preview_window");      create_preview_window(PANEL_GRAPH.getFocusingNode()); }
    function panel_graph_inspector_panel()         { CALL("graph_inspector_panel");     PANEL_GRAPH.inspector_panel();      }
    function panel_graph_send_to_export()          { CALL("graph_send_to_export");      PANEL_GRAPH.send_hover_to_export(); }
    function panel_graph_toggle_preview()          { CALL("graph_toggle_preview");      PANEL_GRAPH.setTriggerPreview();    }
    function panel_graph_toggle_render()           { CALL("graph_toggle_render");       PANEL_GRAPH.setTriggerRender();     }
    function panel_graph_toggle_parameter()        { CALL("graph_toggle_parameter");    PANEL_GRAPH.setTriggerParameter();  }
    function panel_graph_enter_group()             { CALL("graph_enter_group");         PANEL_GRAPH.enter_group();          }
    function panel_graph_exit_group()              { CALL("graph_exit_group");          PANEL_GRAPH.exitContext();          }
    function panel_graph_hide_disconnected()       { CALL("graph_hide_disconnected");   PANEL_GRAPH.hideDisconnected();     }
    function panel_graph_hide_selecting()          { CALL("graph_hide_selecting");      PANEL_GRAPH.hideSelecting();        }
    function panel_graph_disconnect_all()          { CALL("graph_disconnect_all");      PANEL_GRAPH.disconnectAll();        }
    function panel_graph_setBG()                   { CALL("graph_setBG");               PANEL_GRAPH.setOutputGraphBG();     }
    
    function panel_graph_open_group_tab()          { CALL("graph_open_group_tab");      PANEL_GRAPH.open_group_tab();                         }
    function panel_graph_set_as_tool()             { CALL("graph_open_set_as_tool");    PANEL_GRAPH.set_as_tool();                            }
    
    function panel_graph_doCopyProp()              { CALL("graph_doCopyProp");          PANEL_GRAPH.doCopyProp();                             }
    function panel_graph_doPasteProp()             { CALL("graph_doPasteProp");         PANEL_GRAPH.doPasteProp();                            }
    function panel_graph_createTunnel()            { CALL("graph_createTunnel");        PANEL_GRAPH.createTunnel();                           }
    
    function panel_graph_node_snap()               { CALL("graph_node_snap");           PANEL_GRAPH_PROJECT_CHECK PANEL_GRAPH.project.graphGrid.snap_node   = !PANEL_GRAPH.project.graphGrid.snap_node;   }
    function panel_graph_grid_snap()               { CALL("graph_grid_snap");           PANEL_GRAPH_PROJECT_CHECK PANEL_GRAPH.project.graphGrid.snap        = !PANEL_GRAPH.project.graphGrid.snap;        }
    function panel_graph_show_origin()             { CALL("graph_grid_show_origin");    PANEL_GRAPH_PROJECT_CHECK PANEL_GRAPH.project.graphGrid.show_origin = !PANEL_GRAPH.project.graphGrid.show_origin; }
    function panel_graph_searchWiki()              { CALL("graph_searchWiki");          PANEL_GRAPH.searchWiki();                               }
    function panel_graph_viewSource()              { CALL("graph_viewSource");          PANEL_GRAPH.viewSource();                               }
    function panel_graph_swapConnection()          { CALL("graph_swapConnection");      PANEL_GRAPH.swapConnection();                           }
    function panel_graph_transferConnection()      { CALL("graph_transferConnection");  PANEL_GRAPH.transferConnection();                       }
    
    function panel_graph_nodePinToggle()           { CALL("graph_nodePinToggle");       PANEL_GRAPH.nodePinToggle(); }
    function panel_graph_nodePinAdd()              { CALL("graph_nodePinAdd");          PANEL_GRAPH.nodePinAdd();    }
    function panel_graph_nodePinRemove()           { CALL("graph_nodePinRemove");       PANEL_GRAPH.nodePinRemove(); }
				                    
	function panel_graph_topbar_toggle()           { PANEL_GRAPH.topbar_toggle();       }
	function panel_graph_topbar_show()             { PANEL_GRAPH.topbar_show();         }
	function panel_graph_topbar_hide()             { PANEL_GRAPH.topbar_hide();         }
	                                                         
	function panel_graph_view_control_toggle()     { PANEL_GRAPH.view_control_toggle(); }
	function panel_graph_view_control_show()       { PANEL_GRAPH.view_control_show();   }
	function panel_graph_view_control_hide()       { PANEL_GRAPH.view_control_hide();   }
	
	function panel_graph_slideShow_next()          { PANEL_GRAPH.slideShow_next();   }
	function panel_graph_slideShow_prev()          { PANEL_GRAPH.slideShow_prev();   }
	
    function panel_graph_set_node_display_mini() { 
    	var nodes = PANEL_GRAPH.nodes_selecting; 
    	
    	for( var i = 0, n = array_length(nodes); i < n; i++ ) {
			if(!is(nodes[i], Node)) return;
			
			nodes[i].setPreviewable(false);
	    	nodes[i].refreshNodeDisplay();
    	}
    	
    	GraphRefresh(2);
	}
    
    function panel_graph_set_node_display_default() { 
    	var nodes = PANEL_GRAPH.nodes_selecting; 
    	
    	for( var i = 0, n = array_length(nodes); i < n; i++ ) {
			if(!is(nodes[i], Node)) return;
			
			nodes[i].setPreviewable(true);
			nodes[i].setShowParameter(false);
	    	nodes[i].refreshNodeDisplay();
    	}
    	
    	GraphRefresh(2);
	}
    
    function panel_graph_set_node_display_parameter() { 
    	var nodes = PANEL_GRAPH.nodes_selecting; 
    	
    	for( var i = 0, n = array_length(nodes); i < n; i++ ) {
			if(!is(nodes[i], Node)) return;
			
			nodes[i].setPreviewable(true);
			nodes[i].setShowParameter(true);
	    	nodes[i].refreshNodeDisplay();
    	}
    	
    	GraphRefresh(2);
	}
    
    function __fnInit_Graph() {
    	var g = "Graph";
    	var n = MOD_KEY.none;
    	var c = MOD_KEY_CTRL;
    	var s = MOD_KEY.shift;
    	var a = MOD_KEY.alt;
    	
    	registerFunction(g, "Add Node",              "A", s, panel_graph_add_node            ).setMenu("graph_add_node", THEME.add_20)
        registerFunction(g, "Replace Node",          "R", c, panel_graph_replace_node        ).setMenu("graph_replace_node")
        registerFunction(g, "Focus Content",         "F", n, panel_graph_focus_content       ).setMenu("graph_focus_content", THEME.icon_center_canvas)
        registerFunction(g, "Preview Focusing Node", "P", n, panel_graph_preview_focus       ).setMenu("graph_preview_focusing_node")
		
        registerFunction(g, "Select All",            "A", c, panel_graph_select_all          ).setMenu("graph_select_all")
        registerFunction(g, "Select None",     vk_escape, n, panel_graph_select_none         ).setMenu("graph_select_none")
        registerFunction(g, "Select Previous",       "[", n, panel_graph_select_prev         ).setMenu("graph_select_prev")
        registerFunction(g, "Select Next",           "]", n, panel_graph_select_next         ).setMenu("graph_select_next")
        registerFunction(g, "Select All Previous",   "[", s, panel_graph_select_prev_all     ).setMenu("graph_select_prev_all")
        registerFunction(g, "Select All Next",       "]", s, panel_graph_select_next_all     ).setMenu("graph_select_next_all")
        
        registerFunction(g, "Toggle Grid",           "G", n, panel_graph_toggle_grid         ).setMenu("graph_toggle_grid")
        registerFunction(g, "Toggle Meta View",      "",  n, panel_graph_toggle_meta_view    ).setMenu("graph_toggle_meta_view")
        registerFunction(g, "Toggle Dimension",      "",  n, panel_graph_toggle_dimension    ).setMenu("graph_toggle_dimension")
        registerFunction(g, "Toggle Compute",        "",  n, panel_graph_toggle_compute      ).setMenu("graph_toggle_compute")
        registerFunction(g, "Toggle Control",        "",  n, panel_graph_toggle_control      ).setMenu("graph_toggle_control")
        registerFunction(g, "Toggle Avoid Label",    "",  n, panel_graph_toggle_avoid_label  ).setMenu("graph_toggle_avoid_label")
        
        registerFunction(g, "Send to Canvas",        "C", c|s, panel_graph_canvas_send       ).setMenu("graph_canvas_send")
        registerFunction(g, "Copy to Canvas",        "",  n,   panel_graph_canvas_copy       ).setMenu("graph_canvas_copy")
        registerFunction(g, "Blend Canvas",          "C", c|a, panel_graph_canvas_blend      ).setMenu("graph_canvas_blend")
        registerFunction(g, "Canvas",                "",  n,                    
        	function(d) /*=>*/ {return submenuCall(d, [ 
        		MENU_ITEMS.graph_canvas_send, 
        		MENU_ITEMS.graph_canvas_copy, 
        		MENU_ITEMS.graph_canvas_blend 
    		])}).setMenu("graph_canvas", noone, true)
		
        registerFunction(g, "Rename",                vk_f2,     n, panel_graph_rename        ).setMenu("graph_rename")
        
        if(MAC) {
        	registerFunction("GraphNode", "Delete (break)", vk_backspace, s|c, panel_graph_delete_break  ).setMenu("graph_delete_break", THEME.cross)
	        registerFunction("GraphNode", "Delete (merge)", vk_backspace, c,   panel_graph_delete_merge  ).setMenu("graph_delete_merge", THEME.cross)
	        
        } else {
	        registerFunction("GraphNode", "Delete (break)", vk_delete, s, panel_graph_delete_break  ).setMenu("graph_delete_break",    THEME.cross)
	        registerFunction("GraphNode", "Delete (merge)", vk_delete, n, panel_graph_delete_merge  ).setMenu("graph_delete_merge",    THEME.cross)
        }
    
        registerFunction(g, "Duplicate",             "D", c, panel_graph_duplicate           ).setMenu("graph_duplicate",       THEME.duplicate)
        registerFunction(g, "Instance",              "D", a, panel_graph_instance            ).setMenu("graph_instance",        THEME.instance_icon)
        registerFunction(g, "Copy",                  "C", c, panel_graph_copy                ).setMenu("graph_copy",            THEME.copy)
        registerFunction(g, "Paste",                 "V", c, panel_graph_paste               ).setMenu("graph_paste",           THEME.paste)
        registerFunction(g, "Mass Connect",          "",  n, panel_graph_mass_connect        ).setMenu("graph_mass_connect",    THEME.obj_auto_organize)
        registerFunction(g, "Purge Data",            "",  n, panel_graph_purge_data          ).setMenu("graph_purge")
        
        registerFunction("", "Graph Pan",            "", c,  panel_graph_pan                 ).setMenu("graph_pan")
        registerFunction("", "Graph Zoom",           "", a|c,panel_graph_zoom                ).setMenu("graph_zoom")
        
        registerFunction(g, "Auto Align",            "L", n, panel_graph_auto_align          ).setMenu("graph_auto_align", THEME.obj_auto_align)
        registerFunction(g, "Auto Organize...",      "L", c, function() /*=>*/ { 
        	var l = array_empty(PANEL_GRAPH.nodes_selecting)? PANEL_GRAPH.nodes_list : PANEL_GRAPH.nodes_selecting;
        	dialogPanelCall(new Panel_Graph_Auto_Organize(l)) 
        } ).setMenu("graph_auto_organize", THEME.obj_auto_organize);
        registerFunction(g, "Auto Organize All",     "",  n, panel_graph_auto_organize_all   ).setMenu("graph_auto_organize_all", THEME.obj_auto_organize)
        registerFunction(g, "Snap Nodes to Grid",    "",  n, panel_graph_snap_nodes          ).setMenu("graph_snap_nodes")
        registerFunction(g, "Node Selector...",      "",  n, function() /*=>*/ {return PANEL_GRAPH.subDialogCall(new Panel_Graph_Selector(PANEL_GRAPH))}              ).setMenu("graph_node_selector", THEME.node_selector);
        registerFunction(g, "Node Position...",      "",  n, function() /*=>*/ {return PANEL_GRAPH.subDialogCall(new Panel_Graph_Node_Position(PANEL_GRAPH.project))} ).setMenu("graph_node_position", THEME.node_position);
        registerFunction(g, "Node Action Pie",       "Q", n, function() /*=>*/ {return PANEL_GRAPH.nodeQuickPie()}     ).setMenu("graph_node_action_pie");
        registerFunction(g, "Node Preset Pie",       "P", a, function() /*=>*/ {return PANEL_GRAPH.nodePresetPie()}    ).setMenu("graph_node_preset_pie");
        registerFunction(g, "Node Attribute Pie",    "A", a, function() /*=>*/ {return PANEL_GRAPH.nodeAttributePie()} ).setMenu("graph_node_attribute_pie");
        	
        registerFunction(g, "Node Multiplier...",    "",  n, function() /*=>*/ { 
        	if(array_empty(PANEL_GRAPH.nodes_selecting)) return;
        	dialogPanelCall(new Panel_Graph_Node_Multiplier(PANEL_GRAPH.nodes_selecting[0]));
    	} ).setMenu("graph_node_multiply", THEME.obj_auto_organize);
        
        registerFunction(g, "Search",                "F", c, panel_graph_search              ).setMenu("graph_search", THEME.search_24)
        registerFunction(g, "Toggle Minimap",        "M", c, panel_graph_toggle_minimap      ).setMenu("graph_toggle_minimap", THEME.icon_minimap).setSpriteInd(function() /*=>*/ {return PANEL_GRAPH.minimap_show} )
        
        registerFunction(g, "Align Horizontal Right", "", n, panel_graph_halign_right        ).setMenu("graph_halign_right",  THEME.object_halign ).setSpriteInd(function() /*=>*/ {return 2})
        registerFunction(g, "Align Horizontal Center","", n, panel_graph_halign_center       ).setMenu("graph_halign_center", THEME.object_halign ).setSpriteInd(function() /*=>*/ {return 1})
        registerFunction(g, "Align Horizontal Left",  "", n, panel_graph_halign_left         ).setMenu("graph_halign_left",   THEME.object_halign ).setSpriteInd(function() /*=>*/ {return 0})
        
        registerFunction(g, "Align Vertical Top",    "",  n, panel_graph_valign_bottom       ).setMenu("graph_valign_bottom", THEME.object_valign ).setSpriteInd(function() /*=>*/ {return 2})
        registerFunction(g, "Align Vertical Middle", "",  n, panel_graph_valign_middle       ).setMenu("graph_valign_middle", THEME.object_valign ).setSpriteInd(function() /*=>*/ {return 1})
        registerFunction(g, "Align Vertical Bottom", "",  n, panel_graph_valign_top          ).setMenu("graph_valign_top",    THEME.object_valign ).setSpriteInd(function() /*=>*/ {return 0})
        
        registerFunction(g, "Distribute Horizontal", "",  n, panel_graph_hdistribute         ).setMenu("graph_hdistribute",   THEME.obj_distribute_h ).setSpriteInd(function() /*=>*/ {return 0})
        registerFunction(g, "Distribute Vertical",   "",  n, panel_graph_vdistribute         ).setMenu("graph_vdistribute",   THEME.obj_distribute_v ).setSpriteInd(function() /*=>*/ {return 0})
        
        registerFunction(g, "Send To Preview",       "",  n, panel_graph_send_to_preview     ).setMenu("graph_preview_hovering_node")
        registerFunction(g, "Send To Preview Window","P", c, panel_graph_preview_window      ).setMenu("graph_preview_window")
        registerFunction(g, "Send To Inspector",     "",  n, panel_graph_inspector_panel     ).setMenu("graph_inspect")
        registerFunction(g, "Toggle Preview",        "H", n, panel_graph_toggle_preview      ).setMenu("graph_toggle_preview")
        registerFunction(g, "Toggle Render",         "R", n, panel_graph_toggle_render       ).setMenu("graph_toggle_render")
        registerFunction(g, "Toggle Parameters",     "M", n, panel_graph_toggle_parameter    ).setMenu("graph_toggle_parameters")
        registerFunction(g, "Node Display",          "",  n, function(d) /*=>*/ {return submenuCall(d, [ 
        	menuItem( "Minimized", panel_graph_set_node_display_mini      ), 
        	menuItem( "Default",   panel_graph_set_node_display_default   ), 
        	menuItem( "Parameter", panel_graph_set_node_display_parameter ), 
    	])}).setMenu("graph_node_display", noone, true)
        
        registerFunction(g, "Hide Disconnected",     "",  n, panel_graph_hide_disconnected   ).setMenu("graph_hide_disconnected")
        registerFunction(g, "Hide Junction",         "",  n, panel_graph_hide_selecting      ).setMenu("graph_hide_selecting",  THEME.junc_visible)
        registerFunction(g, "Disconnect All",        "",  n, panel_graph_disconnect_all      ).setMenu("graph_disconnect_all",  THEME.cross)
        registerFunction(g, "Use as Graph BG",       "",  n, panel_graph_setBG               ).setMenu("graph_setBG")
        
        registerFunction(g, "Enter Group",           "",  n, panel_graph_enter_group         ).setMenu("graph_enter_group",     THEME.group)
        registerFunction(g, "Exit Group",           192,  n, panel_graph_exit_group          ).setMenu("graph_exit_group",      THEME.group)
        registerFunction(g, "Open Group In New Tab", "",  n, panel_graph_open_group_tab      ).setMenu("graph_open_in_new_tab", THEME.group)
        registerFunction(g, "Group",                 "G", c, panel_graph_group               ).setMenu("graph_group",           THEME.group)
        registerFunction(g, "Ungroup",               "G", c|s,panel_graph_ungroup            ).setMenu("graph_ungroup",         THEME.group)
        registerFunction(g, "Uninstance",            "",  n, panel_graph_uninstance          ).setMenu("graph_uninstance")
        registerFunction(g, "Set As Group Tool",     "",  n, panel_graph_set_as_tool         ).setMenu("graph_set_as_tool")
        registerFunction(g, "Update Group",          "",  n, panel_graph_update              ).setMenu("graph_update")
        
        registerFunction(g, "Copy Value",            "",  n, panel_graph_doCopyProp          ).setMenu("graph_copy_value")
        registerFunction(g, "Paste Value",           "",  n, panel_graph_doPasteProp         ).setMenu("graph_paste_value")
        registerFunction(g, "Create Tunnel",         "",  n, panel_graph_createTunnel        ).setMenu("graph_create_tunnel")
        
        registerFunction(g, "Toggle Grid Snap",      "",  n, panel_graph_grid_snap           ).setMenu("graph_grid_snap")
        registerFunction(g, "Toggle Node Snap",      "",  n, panel_graph_node_snap           ).setMenu("graph_node_snap")
        registerFunction(g, "Toggle Show Origin",    "",  n, panel_graph_show_origin         ).setMenu("graph_show_origin")
        registerFunction(g, "Search Wiki",         vk_f1, n, panel_graph_searchWiki          ).setMenu("graph_search_wiki")
        registerFunction(g, "View Source",        vk_f12, c, panel_graph_viewSource          ).setMenu("graph_view_source")
        registerFunction(g, "Swap Connections",      "S", a, panel_graph_swapConnection      ).setMenu("graph_swap_connection")
        registerFunction(g, "Transfer Connections",  "T", a, panel_graph_transferConnection  ).setMenu("graph_transfer_connection")
        
        registerFunction(g, "Pin Toggle",            "",  n, panel_graph_nodePinToggle       ).setMenuAlt("Toggle Node Pin", "graph_pin_toggle")
        registerFunction(g, "Pin Add",               "",  n, panel_graph_nodePinAdd          ).setMenuAlt("Pin Node",        "graph_pin_add", [THEME.pin, 1])
        registerFunction(g, "Pin Remove",            "",  n, panel_graph_nodePinRemove       ).setMenuAlt("Unpin Node",      "graph_pin_remove")
		
		registerFunction(g, "Export Hovering Node",   "",  n, panel_graph_send_to_export ).setMenu("graph_export_hover")
        registerFunction(g, "Export As Image...",     "",  n, function() /*=>*/ { PANEL_GRAPH.subDialogCall(new Panel_Graph_Export_Image(PANEL_GRAPH)) })
        	.setMenu("graph_export_image",        THEME.icon_preview_export           )
        registerFunction(g, "Connection Settings...", "",  n, function() /*=>*/ { PANEL_GRAPH.subDialogCall(new Panel_Graph_Connection_Setting())      })
        	.setMenu("graph_connection_settings", THEME.icon_curve_connection_setting ).setSpriteInd(function() /*=>*/ {return PANEL_GRAPH.project.graphConnection.type})
        registerFunction(g, "Grid Settings...",       "",  n, function() /*=>*/ { PANEL_GRAPH.subDialogCall(new Panel_Graph_Grid_Setting())            })
        	.setMenu("graph_grid_settings",       THEME.icon_grid_setting             ).setSpriteInd(function() /*=>*/ {return 1})
        registerFunction(g, "View Settings...",       "",  n, function() /*=>*/ { PANEL_GRAPH.subDialogCall(new Panel_Graph_View_Setting(PANEL_GRAPH, PROJECT.graphDisplay)) })
        	.setMenu("graph_view_settings",       THEME.icon_visible_setting          )
        
		registerFunction(g, "Toggle Topbar",       "", n, panel_graph_topbar_toggle  ).setMenu("graph_topbar_toggle", noone, false, function() /*=>*/ {return PROJECT.graphDisplay.show_topbar});
		registerFunction(g, "Show Topbar",         "", n, panel_graph_topbar_show    ).setMenu("graph_topbar_show");
		registerFunction(g, "Hide Topbar",         "", n, panel_graph_topbar_hide    ).setMenu("graph_topbar_hide");
		registerFunction(g, "Edit Topbar...",      "", n, function() /*=>*/ {return menuItemEdit("graph_topbar_menu")}  ).setMenu("graph_topbar_edit");
		registerFunction(g, "Reset Topbar",        "", n, function() /*=>*/ {return menuItemReset("graph_topbar_menu")} ).setMenu("graph_topbar_reset", THEME.refresh_20);
		
		registerFunction(g, "Toggle View Control", "", n, panel_graph_view_control_toggle  ).setMenu("graph_view_control_toggle", noone, false, function() /*=>*/ {return PROJECT.graphDisplay.show_view_control});
		registerFunction(g, "Show View Control",   "", n, panel_graph_view_control_show    ).setMenu("graph_view_control_show");
		registerFunction(g, "Hide View Control",   "", n, panel_graph_view_control_hide    ).setMenu("graph_view_control_hide");
		
		registerFunction(g, "Slideshow Next",      vk_pagedown, n, panel_graph_slideShow_next ).setMenu("graph_slideShow_next");
		registerFunction(g, "Slideshow Previous",  vk_pageup,   n, panel_graph_slideShow_prev ).setMenu("graph_slideShow_prev");
		
		registerFunction(g, "Edit Graph Toolbar...", "", n, function() /*=>*/ {return menuItemEdit("graph_toolbars_general")}  ).setMenu("graph_edit_toolbar"                          );
		registerFunction(g, "Reset Graph Toolbar",   "", n, function() /*=>*/ {return menuItemReset("graph_toolbars_general")} ).setMenu("graph_reset_toolbar",       THEME.refresh_20 );
		
        __fnGroupInit_Graph();
        
        for( var i = 0, n = array_length(global.__FN_NODE_CONTEXT); i < n; i++ ) 
        	global.__FN_NODE_CONTEXT[i]();
        
        __fnInit_Graph_Nodes();
    }
    
    function __fnGraph_BuildNode(_k, _key = "", _mod = MOD_KEY.none) {
    	if(has(GRAPH_ADD_NODE_MAPS, _k)) 
    		return GRAPH_ADD_NODE_MAPS[$ _k];
    	
    	var _h = new Hotkey("Add Node", _k, _key, _mod, function(k) /*=>*/ { PANEL_GRAPH.createNodeHotkey(k) }).setParam(_k);
		array_push(GRAPH_ADD_NODE_KEYS, _h);
		GRAPH_ADD_NODE_MAPS[$ _k] = _h;
		
		return _h;
    }
    
    function __fnInit_Graph_Nodes() {
    	GRAPH_ADD_NODE_KEYS = [];
    	GRAPH_ADD_NODE_MAPS = {};
    	
    	var n = MOD_KEY.none;
    	var c = MOD_KEY_CTRL;
    	var s = MOD_KEY.shift;
    	
    	__fnGraph_BuildNode("Node_Number",    "1", n   );
    	__fnGraph_BuildNode("Node_Vector2",   "2", n   );
    	__fnGraph_BuildNode("Node_Vector3",   "3", n   );
    	__fnGraph_BuildNode("Node_Vector4",   "4", n   );
    	
    	__fnGraph_BuildNode("Node_Transform", "T", c   );
    	__fnGraph_BuildNode("Node_Blend",     "B", c   );
    	__fnGraph_BuildNode("Node_Composite", "B", c|s );
    	__fnGraph_BuildNode("Node_Array",     "A", c|s );
    	__fnGraph_BuildNode("Node_Frame",     "F", s   );
    	__fnGraph_BuildNode("Node_Export",    "E", c   );
    	
        if(struct_has(HOTKEYS_DATA, "graph")) {
        	var _grps = HOTKEYS_DATA.graph;
        	var _keys = struct_get_names(_grps);
        	
        	for( var i = 0, n = array_length(_keys); i < n; i++ )
        		__fnGraph_BuildNode(_keys[i]).deserialize(_grps[$ _keys[i]]);
        }
    }
    
    function __fnGroupInit_Graph() {
        
        MENU_ITEMS.graph_group_align = menuItemGroup(__txt("panel_graph_align_nodes", "Align"), [
                [ [THEME.inspector_surface_halign, 0], function() /*=>*/ {return node_halign(PANEL_GRAPH.nodes_selecting, fa_left,   PANEL_GRAPH.nodes_select_anchor)}   ],
                [ [THEME.inspector_surface_halign, 1], function() /*=>*/ {return node_halign(PANEL_GRAPH.nodes_selecting, fa_center, PANEL_GRAPH.nodes_select_anchor)} ],
                [ [THEME.inspector_surface_halign, 2], function() /*=>*/ {return node_halign(PANEL_GRAPH.nodes_selecting, fa_right,  PANEL_GRAPH.nodes_select_anchor)}  ],
                
                [ [THEME.inspector_surface_valign, 0], function() /*=>*/ {return node_valign(PANEL_GRAPH.nodes_selecting, fa_top)}    ],
                [ [THEME.inspector_surface_valign, 1], function() /*=>*/ {return node_valign(PANEL_GRAPH.nodes_selecting, fa_middle)} ],
                [ [THEME.inspector_surface_valign, 2], function() /*=>*/ {return node_valign(PANEL_GRAPH.nodes_selecting, fa_bottom)} ],
                
                [ [THEME.obj_distribute_h, 0],         function() /*=>*/ {return node_hdistribute(PANEL_GRAPH.nodes_selecting)}       ],
                [ [THEME.obj_distribute_v, 0],         function() /*=>*/ {return node_vdistribute(PANEL_GRAPH.nodes_selecting)}       ],
        ], ["Graph", "Align Nodes"]);
        registerFunction("Graph", "Align Nodes", "",  MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.graph_group_align ]); });
        
        //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        
        var _clrs = COLORS.labels;
        var _item = array_create(array_length(_clrs));

        for( var i = 0, n = array_length(_clrs); i < n; i++ ) {
            _item[i] = [ 
                [ THEME.timeline_color, i > 0, _clrs[i] ], 
                function(_data) /*=>*/ {  PANEL_GRAPH.setSelectingNodeColor(_data.color); }, "", { color: i == 0? -1 : _clrs[i] }
            ];
        }
		
        array_push(_item, [ [ THEME.timeline_color, 2 ], function() /*=>*/ { 
        	colorSelectorCall(PANEL_GRAPH.node_hover? PANEL_GRAPH.node_hover.attributes.color : c_white, PANEL_GRAPH.setSelectingNodeColor); 
        }]);
		        
        MENU_ITEMS.graph_group_node_color = menuItemGroup(__txt("Node Color"), _item, ["Graph", "Set Node Color"]).setSpacing(ui(24));
        registerFunction("Graph", "Set Node Color", "",  MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.graph_group_node_color ]); });
        
        //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        
        var _clrs = COLORS.labels;
        var _item = array_create(array_length(_clrs));

        for( var i = 0, n = array_length(_clrs); i < n; i++ ) {
            _item[i] = [ 
                [ THEME.timeline_color, i > 0, _clrs[i] ], 
                function(_data) /*=>*/ { PANEL_GRAPH.setSelectingJuncColor(_data.color); }, "", { color: i == 0? -1 : _clrs[i] }
            ];
        }

        array_push(_item, [ [ THEME.timeline_color, 2 ], function() /*=>*/ { 
        	colorSelectorCall(PANEL_GRAPH.__junction_hovering? PANEL_GRAPH.__junction_hovering.color : c_white, PANEL_GRAPH.setSelectingJuncColor); 
        }]);
        
        MENU_ITEMS.graph_group_junction_color = menuItemGroup(__txt("Connection Color"), _item, ["Graph", "Set Junction Color"]).setSpacing(ui(24));
        registerFunction("Graph", "Set Junction Color", "",  MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.graph_group_junction_color ]); });
    }
#endregion

function connectionParameter() constructor {
    log    = false;
    active = true;
    
    x  = 0;
    y  = 0;
    s  = 0;
    mx = 0;
    my = 0;
    aa = 0;
    bg = 0;
    
    minx = 0;
    miny = 0;
    maxx = 0;
    maxy = 0;
    
    max_layer = 0;
    highlight = 0;
    checkNode = noone;
    
    static setPos = function(_x, _y, _s, _mx, _my) { 
        self.x = _x;
        self.y = _y;
        self.s = _s;
        self.mx = _mx;
        self.my = _my;
    }

    static setBoundary = function(_minx, _miny, _maxx, _maxy) { 
        self.minx = _minx;
        self.miny = _miny;
        self.maxx = _maxx;
        self.maxy = _maxy;
    }

    static setProp = function(_max_layer, _highlight) { 
        self.max_layer = _max_layer;
        self.highlight = _highlight;
    }

    static setDraw = function(_aa, _bg = c_black) { 
        self.aa = _aa;
        self.bg = _bg;
    }
} 

	////- Graph

function Panel_Graph(_project = PROJECT) : PanelContent() constructor {
    title       = __txt("Graph");
    title_raw   = "";
    context_str = "Graph";
    icon        = THEME.panel_graph_icon;
    pause_when_rendering = true;
    node_focus_context   = undefined;
    
    auto_pin = true;
    w = ui(800);
    h = ui(640);
    
    applyGlobal = true; setLocalOnly = function() /*=>*/ { applyGlobal = false; return self; }
    hasGlobal   = true; noGlobal     = function() /*=>*/ { hasGlobal   = false; return self; }
    
    function setTitle() {
        title_raw = project.path == ""? "New project" : filename_name_only(project.path);
        title     = title_raw + (project.modified? "*" : ""); 
    }
    
    static reset = function() {
        onFocusBegin();
        resetContext();
    }
    
    #region // ---- display ----
        connection_param  = new connectionParameter();
        bg_color          = c_black;
        slider_width      = 0;
        tooltip_overlay   = {};
        toolbar_height    = ui(32);
        toolbar_left      = 0;
        
        function addKeyOverlay(_title, _keys) {
        	if(struct_has(tooltip_overlay, _title)) {
        		array_append(tooltip_overlay[$ _title], _keys);
        		return;
        	}
        	
        	tooltip_overlay[$ _title] = _keys;
        }
        
        tb_zoom_level = textBox_Number(function(z) /*=>*/ { setZoom(z); }).setColor(c_white)
        	.setAlign(fa_right).setHide(3).setFont(f_p2);
        
        tooltip_action      = "";
        tooltip_action_time = 0;
        
        pin_width    = ui(128);
        pin_drawn    = false;
        pin_drag     = 0;
        pin_drag_my  = 0;
		pin_dragging = undefined;
    #endregion
    
    #region // ---- position ----
        graph_x  = 0;
        graph_y  = 0;
        graph_cx = 0;
        graph_cy = 0;
        
        graph_autopan    = false;
        graph_pan_x_from = 0;
        graph_pan_y_from = 0;
        graph_pan_s_from = 0;
        graph_pan_x_to   = 0;
        graph_pan_y_to   = 0;
        graph_pan_s_to   = 0;
        graph_pan_speed  = 32;
        graph_pan_prog   = 0;
        
        scale       = [ 0.01, 0.02, 0.05, 0.10, 0.15, 0.20, 0.25, 0.33, 0.50, 0.65, 0.80, 1, 1.2, 1.35, 1.5, 2.0, 2.5, 3.0, 4.0 ];
        graph_s_def = 1;
        graph_s     = graph_s_def;
        graph_s_to  = graph_s_def;
        
        if(OS == os_macosx) { // scale to retina display
        	scale = array_map(scale, function(v,i) /*=>*/ {return v*2});
        	graph_s_def *= 2;
        	
        	graph_s    = graph_s_def;
        	graph_s_to = graph_s_def;
        }
        
        graph_dragging_key = false;
        graph_zooming_key  = false;
        
        graph_draggable= true;
        graph_dragging = false;
        graph_drag_mx  = 0;
        graph_drag_my  = 0;
        graph_drag_sx  = 0;
        graph_drag_sy  = 0;
        
        graph_zooming  = false;
        graph_zoom_mx  = 0;
        graph_zoom_my  = 0;
        graph_zoom_m   = 0;
        graph_zoom_s   = 0;
        
        view_hovering  = false;
        view_pan_tool  = false;
        view_zoom_tool = false;
        
        drag_key       = PREFERENCES.pan_mouse_key;
        drag_locking   = false;
        
        zoom_slide = false;
        zoom_mx    = 0;
        zoom_sx    = 0;
    #endregion
    
    #region // ---- mouse ----
        mouse_graph_x    = 0;
        mouse_graph_y    = 0;
        mouse_grid_x     = 0;
        mouse_grid_y     = 0;
         
        mouse_create_x   = undefined;
        mouse_create_y   = undefined;
        mouse_create_sx  = undefined;
        mouse_create_sy  = undefined;
        
        mouse_on_graph   = false;
        node_bg_hovering = false;
        
        file_drop_tooltip = new Panel_Graph_Drop_tooltip(self);
        
        mouse_glow_rad    = 0;
        mouse_glow_rad_to = 0;
        
        dropper_active   = false;
		dropper_callback = undefined;
    #endregion
    
    #region // ---- nodes ----
        node_context         = [];
        nodes_list           = [];
        
        node_drag_anchor_x   = [];
        node_drag_anchor_y   = [];
        node_drag_anchor_gx  = 0;
        node_drag_anchor_gy  = 0;
        node_drag_anchor_gs  = 0;
        
        node_dragging        = noone;
        node_drag_type       = 0;
        node_drag_mx         = 0;
        node_drag_my         = 0;
        node_drag_sw         = 0;
		node_drag_sh         = 0;
        node_drag_add        = false;
        
    	node_wran_connect      = noone;
    	node_wran_connect_junc = noone;
    	node_wran_connect_x    = noone;
    	node_wran_connect_y    = noone;
    	node_wran_removing     = false;
    	node_wran_remove       = [];
    	
    	frame_draggings        = [];
    	
    	node_drag_clone      = false;
		node_drag_nx         = undefined;
		node_drag_ny         = undefined;
		node_drag_bbox       = [0,0,1,1];

    	node_resize          = noone;
    	node_resize_mx       = 0;
    	node_resize_my       = 0;
    	node_resize_sx       = 0;
    	node_resize_sy       = 0;
    	
        selection_block      = 0;
        nodes_selecting      = [];
        nodes_selecting_jun  = [];
        nodes_select_anchor  = noone;
        nodes_select_drag    = 0;
        nodes_select_frame   = 0;
        nodes_select_mx      = 0;
        nodes_select_my      = 0;
     
        nodes_junction_d     = noone;
        nodes_junction_dx    = 0;
        nodes_junction_dy    = 0;
    
        node_hovering        = noone;
        node_hover_type      = 0;
        node_hover           = noone;
        
        junction_hovering    = noone;
        junction_hover_point = undefined;
        
        add_node_draw_junc   = noone;
        add_node_draw_x      = 0;
        add_node_draw_y      = 0;
        
        draw_refresh           = true;
        node_surface           = noone;
        node_surface_update    = true;
        
        connection_aa          = 2;
        connection_surface     = noone;
        connection_surface_cc  = noone;
        connection_surface_aa  = noone;
        
        connection_draw_mouse  = noone;
        connection_draw_target = noone;
        connection_draw_update = true;
        connection_cache       = {};
        
        value_focus        = noone;
        _value_focus       = noone;
        value_dragging     = noone;
        value_draggings    = [];
        value_drag_from    = noone;
        
        node_drag_search   = false;
        
        frame_hovering     = noone;
        frame_hoverings    = [];
        _frame_hovering    = noone;
        
        cache_group_edit   = noone;
        connect_related    = noone;
        
        node_highlighting  = undefined;
        
        drawSelectorInit();
    #endregion
    
    #region // ---- minimap ----
        minimap_show     = false;
        minimap_w        = ui(160);
        minimap_h        = ui(160);
        minimap_surface  = -1;
    
        minimap_panning  = false;
        minimap_dragging = false;
        minimap_drag_sx  = 0;
        minimap_drag_sy  = 0;
        minimap_drag_mx  = 0;
        minimap_drag_my  = 0;
    #endregion
    
    #region // ---- topbar ----
    	topbar_height  = ui(32);
    	topbar_padding = ui(4);
    	
        top_scroll     = 0;
		top_scroll_to  = 0;
		top_scroll_max = 0;
		
		topbar_node_w  = new Easer_UI();
		topbar_sett_w  = new Easer_UI();
		
		topbar_widget_dim = new vectorBox(2, function(v,i) /*=>*/ { 
			PROJECT.attributes.surface_dimension[i] = v; 
			PROJECT_ATTRIBUTES.surface_dimension = array_clone(PROJECT.attributes.surface_dimension);
			RenderAll(); 
		}).setFont(f_p3);
		
		topbar_int = new tooltipSelector(__txt("Interpolation"), [ __txt("Pixel"), __txt("Bilinear")  ]);
		topbar_ovr = new tooltipSelector(__txt("Oversample"),    [ __txt("Empty"), __txt("Repeat XY") ]);
		
		topbar_buttons = [
			[ s_attr_interpolate, 
			  topbar_int, 
			  function() /*=>*/ {return bool(PROJECT.attributes.interpolate)}, 
			  function() /*=>*/ {return PROJECT.setAttribute("interpolate", !PROJECT.attributes.interpolate)} 
			],
			[ s_attr_oversample, 
			  topbar_ovr, 
			  function() /*=>*/ {return bool(PROJECT.attributes.oversample)}, 
			  function() /*=>*/ {return PROJECT.setAttribute("oversample", !bool(PROJECT.attributes.oversample) * 3)} 
			],
			
		];
    #endregion
    
    #region // ---- context frame ----
        context_framing        = false;
        context_frame_progress = 0;
        context_frame_direct   = 0;
        context_frame_sx       = 0; 
        context_frame_ex       = 0;
        context_frame_sy       = 0; 
        context_frame_ey       = 0;
        
        toolbar_area_w         = new Easer_UI();
        context_area_w         = new Easer_UI();
    #endregion
    
    #region // ---- search ----
        is_searching  = false;
        search_string = "";
        search_index  = 0;
        search_result = [];
        
        tb_search             = textBox_Text(function(str) /*=>*/ { search_string = string(str); searchNodes(); });
        tb_search.align       = fa_left;
        tb_search.auto_update = true;
    #endregion
    
    function toCenterNode(_arr = nodes_list, _zoom = true) {
    	if(!project.active) return; 
        
        if(array_empty(_arr)) {
	        graph_s    = graph_s_def;
	        graph_s_to = graph_s_def;
	        
            graph_x = round(w / 2 / graph_s);
            graph_y = round(h / 2 / graph_s);
            return;
        }
        
        var vali =  false;
        var minx =  infinity;
        var miny =  infinity;
        var maxx = -infinity;
        var maxy = -infinity;
        
        for( var i = 0, n = array_length(_arr); i < n; i++ ) {
            var _node = _arr[i];
            
            if(!is(_node, Node)) continue;
            if(!_node.active)    continue;
            
            if(is(_node, Node_Feedback_Inline)) continue;
            
            if(is(_node, Node_Collection_Inline)) {
            	var _bbox = _node.bbox;
            	minx = min(minx, _bbox[0] - 32);
	            maxx = max(maxx, _bbox[2] + 32);
	                
	            miny = min(miny, _bbox[1] - 32);
	            maxy = max(maxy, _bbox[3] + 32);
	            vali = true;
            	continue;
            }
            
            var nodeH = _node.h + _node.showMeta() * 16;
            
            minx = min(minx, _node.x - 32);
            maxx = max(maxx, _node.x + _node.w + 32);
                
            miny = min(miny, _node.y - 32);
            maxy = max(maxy, _node.y + nodeH + 32);
            vali = true;
        }
        
        if(!vali) return;
        
        var cx = (minx + maxx) / 2;
        var cy = (miny + maxy) / 2;
        
        var ww = maxx - minx;
        var hh = maxy - miny;
        
        var topbar = project.graphDisplay.show_topbar * (topbar_height + THEME_VALUE.panel_toolbar_padding);
        var _w = w;
        var _h = h - toolbar_height - topbar;
        
        if(_zoom) {
	        var sc = min(_w / ww, _h / hh);
	            sc = clamp(sc, array_first(scale), array_last(scale));
	        
	        graph_s    = sc;
	        graph_s_to = sc;
        }
        
        graph_x = (_w / 2) / graph_s - cx;
        graph_y = (_h / 2) / graph_s - cy + topbar / 2;
    }
    
    function initSize() { toCenterNode(); }
    
    ////- Get
    
    function setCurrentPreview(_node = getFocusingNode()) {
        if(!_node) return;
    
        PANEL_PREVIEW.setNodePreview(_node);
    }

    function setTriggerPreview() {
        __temp_show = false;
        array_foreach(nodes_selecting, function(node, index) {
            if(index == 0) __temp_show = !node.attributes.show_preview;
            node.setPreviewable(__temp_show);
            node.refreshNodeDisplay();
        });
    }

    function setTriggerParameter() {
        __temp_show = false;
        array_foreach(nodes_selecting, function(node, index) {
            if(index == 0) __temp_show = !node.attributes.show_parameter;
            node.setShowParameter(__temp_show);
            node.refreshNodeDisplay();
        });
    }

    function setTriggerRender() {
        __temp_active = false;
        array_foreach(nodes_selecting, function(node, index) {
            if(index == 0) __temp_active = !node.renderActive;
            node.setRenderActive(__temp_active);
            return false;
        });
    }

    function setCurrentCanvas(_node = getFocusingNode()) {
        if(!_node) return;
    
        var _outp = -1;
        var surf  = -1;
    
        for( var i = 0; i < array_length(_node.outputs); i++ ) {
            if(_node.outputs[i].type != VALUE_TYPE.surface) continue;
            
            _outp = _node.outputs[i];
            surf  = _outp.getValue();
            break;
        }
    
        if(_outp == -1 || !is_just_surface(surf)) return;
        
        var _canvas = nodeBuild("Node_Canvas_S", _node.x + _node.w + 64, _node.y);
    		_canvas.skipDefault();
            _canvas.setSurface(surf);
    }

    function setCurrentCanvasSend(_node = getFocusingNode()) {
        if(!_node) return;
    		
        var _outp = -1;
        var surf  = -1;
        
        for( var i = 0; i < array_length(_node.outputs); i++ ) {
            if(_node.outputs[i].type != VALUE_TYPE.surface) continue;
            
            _outp = _node.outputs[i];
             surf = _outp.getValue();
            break;
        }
    	
        if(_outp == -1 || !is_just_surface(surf)) return;
        
        var _canvas = nodeBuild("Node_Canvas_S", _node.x + _node.w + 64, _node.y);
            _canvas.skipDefault();
        
        _canvas.inputs[0].attributes.use_project_dimension = false;
        _canvas.inputs[0].setValue(surface_get_dimension(surf));
    }

    function setCurrentCanvasBlend(_node = getFocusingNode()) {
        if(!_node) return;
    
        var _outp = -1;
        var surf = -1;
    
        for( var i = 0; i < array_length(_node.outputs); i++ ) {
            if(_node.outputs[i].type == VALUE_TYPE.surface) {
                _outp = _node.outputs[i];
                var _val = _node.outputs[i].getValue();
                if(is_array(_val))
                    surf  = _val[_node.preview_index];
                else
                    surf  = _val;
                break;
            }
        }
    
        if(_outp == -1) return;
    
        var _canvas = nodeBuild("Node_Canvas_S", _node.x, _node.y + _node.h + 64);
        	_canvas.skipDefault();
        	
        _canvas.inputs[0].attributes.use_project_dimension = false;
        _canvas.inputs[0].setValue(surface_get_dimension(surf));
    
        var _blend = nodeBuild("Node_Blend", _node.x + _node.w + 64, _node.y);
        	_blend.skipDefault();
        	
        _blend.inputs[0].setFrom(_outp);
        _blend.inputs[1].setFrom(_canvas.outputs[0]);
    }
    
    function setFocusingNode(_node) { nodes_selecting = [ _node ]; refreshDraw(); return self; }
    
    function getFocusingNode() { return array_empty(nodes_selecting)? noone : nodes_selecting[0]; }
    
    function getFreeY(_x, _y) {
    	var gls = project.graphGrid.size;
    	var fre = [];
    	var _node;
    	
    	for( var i = 0, n = array_length(nodes_list); i < n; i++ ) {
    		_node = nodes_list[i];
    		if(!_node.active || _node.x + _node.w < _x || _node.x > _x) continue;
    		
    		_y = max(_y, _node.y + _node.h);
    	}
    	
    	return _y;
    }
    
    ////- Menus
    
    #region +++++++++++++++ Toolbars +++++++++++++++
	    function subDialogCall(_dia) {
	    	var _type = instanceof(_dia);
    		var _dupe = false;
        	with(o_dialog_panel) {
        		if(instanceof(content) != _type) continue;
    			instance_destroy();
    			_dupe = true;
        	}
        	if(_dupe) return;
        	
        	dialogPanelCall(_dia, x + w - ui(8), y + h - toolbar_height - ui(8), { anchor: ANCHOR.bottom | ANCHOR.right });
	    }
	    
        hk_editing = noone;
        
        global.menuItems_graph_toolbars_general_context = ["graph_edit_toolbar", "graph_reset_toolbar"];
        global.menuItems_graph_toolbars_general = [
        	"graph_export_image", 
        	"graph_search",
        	"graph_focus_content",
        	"graph_toggle_minimap",
        	"graph_connection_settings",
        	"graph_grid_settings",
        	"graph_view_settings",
        	"graph_node_selector",
        	"graph_node_position",
        	
        	{ cond : "graph_select_multiple", items : [ 
        		-1, 
        		"graph_halign_right",
	            "graph_halign_center",
	            "graph_halign_left",
	            -1, 
	            "graph_valign_bottom",
	            "graph_valign_middle",
	            "graph_valign_top",
	            -1, 
	            "graph_hdistribute",
	            "graph_vdistribute",
	            -1, 
	            "graph_auto_align",
	            "graph_auto_organize"
            ] },
    	];
    	
    	if(TESTING) {
    		array_insert(global.menuItems_graph_toolbars_general, 0, new MenuItem("Export Doc", function() /*=>*/ {
	    		var _n = array_safe_get_fast(nodes_selecting, 0, noone);
	    		if(_n == noone) return;
	    		
	    		var nodeBase = string_lower(instanceof(_n));
	    		var dir = $"D:/Project/MakhamDev/LTS-PixelComposer/PixelComposer/docsdata/src/images/nodegen/{nodeBase}";
	    		directory_verify(dir);
	    		
	    		var surface  = graph_export_image(nodes_list, nodes_list, new graph_export_settings());
	    		surface_save(surface, $"{dir}/{nodeBase}-graph.png");
	    		surface_free(surface);
	    		
	    		LOADING_VERSION = SAVE_VERSION;
		    	SERIALIZE_STRIP = true;
		    	
		        var _map = { version: SAVE_VERSION, nodes: [] };
		        for( var i = 0, n = array_length(nodes_list); i < n; i++ )
		            SAVE_NODE(_map.nodes, nodes_list[i], 0, 0, false, getCurrentContext());
		        
		        SERIALIZE_STRIP = false;
		        json_save_struct($"{dir}/{nodeBase}-sample.txt", _map);
	    		
	    	}, THEME.icon_preview_export_doc)
	    		.setColorGet(function() /*=>*/ {return array_safe_get_fast(nodes_selecting, 0, noone) == noone? COLORS._main_icon : COLORS._main_accent}));
	    	
	    	array_insert(global.menuItems_graph_toolbars_general, 0, new MenuItem("Export Node Example", function() /*=>*/ {
	    		var _node = array_safe_get_fast(nodes_selecting, 0, noone);
	    		if(_node) Node_Usage_Repo_Create_Node(_node);
	    	}, THEME.icon_preview_export_node)
	    		.setColorGet(function() /*=>*/ {return array_safe_get_fast(nodes_selecting, 0, noone) == noone? COLORS._main_icon : COLORS._main_accent}));
	    	
	    	array_insert(global.menuItems_graph_toolbars_general, 0, new MenuItem("Export Selecting...", function() /*=>*/ {
	    		var _n = array_safe_get_fast(nodes_selecting, 0, noone);
	    		if(_n == noone) return;
	    		
	    		var nodeBase = string_lower(instanceof(_n));
	    		var dir = $"D:/Project/MakhamDev/LTS-PixelComposer/PixelComposer/docsdata/src/images/etc";
	    		fileNameCall(dir, "", function(f) /*=>*/ {
	    			var fpath = filename_ext_verify(f, ".png");
	    			var surface = graph_export_image(nodes_list, nodes_list, new graph_export_settings());
		    		surface_save(surface, fpath);
		    		surface_free(surface);
	    		});
	    		
	    	}, THEME.icon_preview_export_node)
	    		.setColorGet(function() /*=>*/ {return array_safe_get_fast(nodes_selecting, 0, noone) == noone? COLORS._main_icon : COLORS._main_accent}));
	    	
    	}
    	
        function topbar_toggle() { project.graphDisplay.show_topbar = !project.graphDisplay.show_topbar; }
		function topbar_show()   { project.graphDisplay.show_topbar =  true; }
		function topbar_hide()   { project.graphDisplay.show_topbar = false; }
		
		function view_control_toggle() { project.graphDisplay.show_view_control = !project.graphDisplay.show_view_control; }
		function view_control_show()   { project.graphDisplay.show_view_control =  true; }
		function view_control_hide()   { project.graphDisplay.show_view_control = false; }
		
	    global.menuItems_graph_topbar_context_menu = [
	    	"graph_topbar_hide", 
	    	"graph_topbar_edit", 
	    	"graph_topbar_reset", 
		];
		
        global.menuItems_graph_topbar_menu = [	
			"graph_auto_organize_all",
			-1,
			"graph_add_Node_Number",
			"graph_add_Node_Counter",
			{ name  : "Paths", items : [ "graph_add_Node_Path", "graph_add_Node_Path_Shape", ] },
			-1,
			"graph_add_Node_Shape",
	    	"graph_add_Node_Text",
	    	"graph_add_Node_Line", 
	    	"graph_add_Node_Solid",
	    	"graph_add_Node_Gradient",
	    	-1, 
	    	"graph_add_Node_Level",
	    	"graph_add_Node_Color_adjust",
	    	"graph_add_Node_Colorize",
	    	"graph_add_Node_Posterize",
	    	"graph_add_Node_Dither", 
	    	{ cond : "graph_context_group",    items : [ -1, "graph_add_Node_Group_Input", "graph_add_Node_Group_Output" ] },
	    	{ cond : "graph_context_group_pb", items : [ "graph_add_Node_PB_Output", -1, "graph_add_Node_PB_Box" ] },
		];
    #endregion
    
    #region ++++++++++++++++ Actions +++++++++++++++
        function send_to_preview()    { setCurrentPreview(node_hover); }
        
        function inspector_panel()    {
            var pan = dialogPanelCall(new Panel_Inspector());
            pan.destroy_on_click_out = false;
            pan.content.setInspecting(node_hover);
            pan.content.locked = true;
        }
        
        function send_hover_to_export()  { doExport(node_hover); }
        function enter_group()           { PANEL_GRAPH.addContext(node_hover); }
        
        function open_group_tab(group = node_hover) {
            if(group == noone) return;
            
            var graph = new Panel_Graph(project);
            panel.setContent(graph, true);
                                
            for( var i = 0; i < array_length(node_context); i++ ) 
                graph.addContext(node_context[i]);
            graph.addContext(group);
            
            setFocus(panel);
        }
        
        function set_as_tool() {
            if(node_hover == noone || node_hover.group == noone) return;
            node_hover.group.setTool(node_hover);
            refreshDraw();
        }
    #endregion
    
    #region ++++++++++++ Colors Setters ++++++++++++
    	__junction_hovering = noone;
        
        function setSelectingNodeColor(c) { 
            __temp_color = c;
            
            if(node_hover) node_hover.setAttribute("color", __temp_color);
            array_foreach(nodes_selecting, function(node) /*=>*/ { node.setAttribute("color", __temp_color); });
            
            refreshDraw();
        }
        
        function setSelectingJuncColor(c) {
            if(__junction_hovering == noone) return; 
            __junction_hovering.setColor(c);
            
            if(__junction_hovering.value_from != noone)
            	__junction_hovering.value_from.setColor(c);
            	
            refreshDraw();
        }
    #endregion
    
    #region ++++++++++++++++ Menus +++++++++++++++++
	    MENUITEM_CONDITIONS[$ "graph_not_select_node"]  = function() /*=>*/ {return array_empty(PANEL_GRAPH.nodes_selecting)};
	    
	    MENUITEM_CONDITIONS[$ "graph_select_node"]      = function() /*=>*/ {return array_length(PANEL_GRAPH.nodes_selecting) > 0};
	    MENUITEM_CONDITIONS[$ "graph_select_group"]     = function() /*=>*/ {return is(PANEL_GRAPH.node_hover, Node_Collection)};
	    MENUITEM_CONDITIONS[$ "graph_select_instance"]  = function() /*=>*/ {return is(PANEL_GRAPH.node_hover, Node_Collection) && PANEL_GRAPH.node_hover.instanceBase != undefined};
    	MENUITEM_CONDITIONS[$ "graph_select_in_group"]  = function() /*=>*/ {return PANEL_GRAPH.node_hover.group != noone};
    	MENUITEM_CONDITIONS[$ "graph_select_multiple"]  = function() /*=>*/ {return array_length(PANEL_GRAPH.nodes_selecting) > 1};
    	
    	MENUITEM_CONDITIONS[$ "graph_context_group"]    = function() /*=>*/ {return is(PANEL_GRAPH.getCurrentContext(), Node_Collection)};
    	MENUITEM_CONDITIONS[$ "graph_context_group_pb"] = function() /*=>*/ {return is(PANEL_GRAPH.getCurrentContext(), Node_Pixel_Builder)};
    	
	    global.menuItems_graph_node_select = [
	    	"graph_group_node_color", 
	    	-1, 
	    	"graph_preview_hovering_node", 
	    	"graph_preview_window", 
	    	"graph_inspect",
	    	"graph_export_hover",
	    	"graph_pin_add",
	    	-1, 
	    	"graph_node_display", 
	    	"graph_toggle_render", 
	    	"graph_hide_disconnected",
	    	{ cond : "graph_select_group",    items : [ -1, "graph_enter_group", "graph_open_in_new_tab", "graph_ungroup", "graph_update", "graph_instance" ] },
	    	{ cond : "graph_select_instance", items : [     "graph_uninstance"  ] },
	    	{ cond : "graph_select_in_group", items : [     "graph_set_as_tool" ] },
	    	{ cond : "graph_select_multiple", items : [ -1, "graph_group", "graph_add_Node_Frame" ] },
	    	-1, 
	    	"graph_rename", 
	    	"graph_delete_merge", 
	    	"graph_delete_break", 
	    	"graph_copy",
	    	"graph_duplicate", 
	    	"graph_instance", 
	    	-1, 
	    	"graph_replace_node", 
	    	"graph_add_Node_Transform", 
	    	"graph_canvas",
	    	{ cond : "graph_select_multiple", items : [ -1, "graph_group_align", "graph_add_Node_Blend", "graph_add_Node_Composite", "graph_add_Node_Array" ] },
    	];
    	
    	if(TESTING) array_push(global.menuItems_graph_node_select, new MenuItem("Copy Node ID", function() /*=>*/ {
    		if(array_empty(nodes_selecting)) return;
    		clipboard_set_text(nodes_selecting[0].node_id);
    	}), "graph_purge");
    	
	    global.menuItems_graph_junction_select = [
	    	"graph_group_junction_color",
	    	"graph_hide_selecting",
	    	"graph_disconnect_all",
	    	"graph_setBG",
    	];
    	
	    global.menuItems_graph_connection_select = [
	    	"graph_group_junction_color",
	    	"graph_create_tunnel",
	    	-1,
	    	"graph_copy", 
			"graph_paste",
    	];
    	
	    global.menuItems_graph_empty = [
	    	"graph_copy", 
			"graph_paste", 
    	];
    	
    	if(global.FLAG.use_pie) {
    		array_push(global.menuItems_graph_connection_select, -1, "addnode_edit_pie");
    		array_push(global.menuItems_graph_empty,             -1, "addnode_edit_pie");
    	}
	#endregion
    
    ////- Project
    
    static setProject = function(_project) {
        project         = _project;
        nodes_list      = _project.nodes;
        refreshDraw();
        connect_related = noone;
        connection_draw_update = true;
        
        setTitle();
        run_in(10, function() /*=>*/ { setSlideShow(0); });
    } 
    
    ////- Views
    
    static refreshDraw = function(t=1) /*=>*/ { draw_refresh = max(draw_refresh, t); }
    
    function setZoom(z = graph_s) {
    	var _s = graph_s;
                
        graph_s_to = clamp(z, array_first(scale), array_last(scale)); 
    	graph_s    = graph_s_to; 
        
        if(_s != graph_s) {
			graph_x += w / 2 * ((1 / graph_s) - (1 / _s));
			graph_y += h / 2 * ((1 / graph_s) - (1 / _s));
        }
        
    }
    
    function onFocusBegin() {
        PANEL_GRAPH = self; 
        if(applyGlobal)
        	PROJECT = project;
        
        nodes_select_drag = 0;
    } 
    
    function focusNode(_node) {
        if(_node == noone) { nodes_selecting = []; return; }
        
        setContext(_node);
        nodes_selecting = [ _node ];
        fullView();
    } 
    
    fullView_selecting = true;
    function fullView(_forceSelect = false) { 
    	if(_forceSelect) fullView_selecting = true;
    	toCenterNode(fullView_selecting && !array_empty(nodes_selecting)? nodes_selecting : nodes_list); 
    	fullView_selecting = !fullView_selecting;
    }
    
    function toggleDragKey() {
    	if(node_hovering || value_focus || junction_hovering) return; 
    	graph_dragging_key = true;
    }
    
    function toggleZoomKey() {
    	if(node_hovering || value_focus || junction_hovering) return; 
    	graph_zooming_key  = true;
    }
    
    function dragGraph() {
        if(graph_autopan) {
        	refreshDraw(1);
        	
        	// graph_pan_prog = lerp_float(graph_pan_prog, 1, graph_pan_speed, .001);
        	graph_pan_prog = lerp_linear(graph_pan_prog, 1, DELTA_TIME / graph_pan_speed * 25);
        	var pr = animation_curve_eval(ac_smoothstep, graph_pan_prog);
        	var gx = lerp(graph_pan_x_from, graph_pan_x_to, pr);
        	var gy = lerp(graph_pan_y_from, graph_pan_y_to, pr);
        	var gs = lerp(graph_pan_s_from, graph_pan_s_to, pr);
        	
            graph_x = w / 2 / gs - gx;
            graph_y = h / 2 / gs - gy;
            
            graph_s    = gs;
            graph_s_to = gs;
            
            if(project.slideShow_current) 
        		project.slideShow_current.slideStep(pr);
            
            if(pr == 1) graph_autopan = false;
            return;
        }
        
        if(graph_dragging) {
            if(!MOUSE_WRAPPING) {
                var dx = mx - graph_drag_mx; 
                var dy = my - graph_drag_my;
            	
                graph_x += dx / graph_s;
                graph_y += dy / graph_s;
            }
            
            graph_drag_mx = mx;
            graph_drag_my = my;
            setMouseWrap();
            
            if(mouse_release(drag_key)) { 
                graph_dragging = false;
                view_pan_tool  = false;
            }
        }
        
        if(graph_zooming) {
            if(!MOUSE_WRAPPING) {
                var dy = -(my - graph_zoom_m) / 200;
                
                var _s = graph_s;
                
                graph_s_to = clamp(graph_s_to * (1 + dy), scale[0], array_last(scale));
                graph_s    = graph_s_to;
                
                if(_s != graph_s) {
                    var mb_x = (graph_zoom_mx - graph_x * _s) / _s;
                    var ma_x = (graph_zoom_mx - graph_x * graph_s) / graph_s;
                    var md_x = ma_x - mb_x;
                    graph_x += md_x;
                
                    var mb_y = (graph_zoom_my - graph_y * _s) / _s;
                    var ma_y = (graph_zoom_my - graph_y * graph_s) / graph_s;
                    var md_y = ma_y - mb_y;
                    graph_y += md_y;
                }
            }
                
            graph_zoom_m = my;
            setMouseWrap();
            
            if(mouse_release(drag_key)) {
                graph_zooming  = false;
                view_zoom_tool = false;
            }
        }
    
        var _s = graph_s;
        
        if(mouse_on_graph && graph_draggable) {
	        if(GESTURE_USE) {
	        	if(pHOVER) {
		        	graph_x += GESTURE_PAN_X / graph_s;
		            graph_y += GESTURE_PAN_Y / graph_s;
		        	
		        	graph_s_to = clamp(graph_s_to * (1 + GESTURE_PINCH), scale[0], array_last(scale));
		        	graph_s    = graph_s_to;
		        	
		        	if(GESTURE_PAN_Y != 0)
		        		MOUSE_WHEEL = 0;
	        	}
	        	
	        } 
	        
	        if(pFOCUS) {
	            var _doDragging = false;
	            var _doZooming  = false;
	            
	            if(graph_dragging_key) {
	            	if(mouse_rclick()) CURSOR_SPRITE = THEME.scissor;
	            	else CURSOR = cr_size_all;
	            }
	            
	            if(mouse_press(PREFERENCES.pan_mouse_key)) {
	                _doDragging = true;
	                drag_key = PREFERENCES.pan_mouse_key;
	                
	            } else if(mouse_lpress() && graph_dragging_key) {
	                _doDragging = true;
	                drag_key = mb_left;
	                
	            } else if(mouse_lpress() && graph_zooming_key) {
	                _doZooming = true;
	                drag_key = mb_left;
	            }
	            
	            if(_doDragging) {
	                graph_dragging = true;    
	                graph_drag_mx  = mx;
	                graph_drag_my  = my;
	                graph_drag_sx  = graph_x;
	                graph_drag_sy  = graph_y;
	            }
	            
	            if(_doZooming) {
	                graph_zooming  = true;    
	                graph_zoom_mx  = mx;
	                graph_zoom_my  = my;
	                graph_zoom_m   = my;
	                graph_zoom_s   = graph_s;
	            }
	        }
	        
	        if(pHOVER) {
	            if((!key_mod_press_any() || key_mod_press(KCONTROL)) && MOUSE_WHEEL != 0) {
		            if(MOUSE_WHEEL == -1) {
		            	if(graph_s_to > array_last(scale)) graph_s_to = array_last(scale);
		            	
		                for( var i = 1, n = array_length(scale); i < n; i++ ) {
		                    if(scale[i - 1] < graph_s_to && graph_s_to <= scale[i]) {
		                        graph_s_to = scale[i - 1];
		                        break;
		                    }
		                }
		                
		            } else if(MOUSE_WHEEL == 1) { 
		                if(graph_s_to < array_first(scale)) graph_s_to = array_first(scale);
		            	
		            	for( var i = 1, n = array_length(scale); i < n; i++ ) {
		                    if(scale[i - 1] <= graph_s_to && graph_s_to < scale[i]) {
		                        graph_s_to = scale[i];
		                        break;
		                    }
		                }
		            } else
		            	graph_s_to = clamp(graph_s_to + MOUSE_WHEEL * .1, scale[0], array_last(scale));
	            }
	            
	            graph_s = lerp_float(graph_s, graph_s_to, PREFERENCES.graph_zoom_smoooth, .001);
	        }
        }
        
        if(_s != graph_s) {
            graph_x += (mx - graph_x * graph_s) / graph_s - (mx - graph_x * _s) / _s;
            graph_y += (my - graph_y * graph_s) / graph_s - (my - graph_y * _s) / _s;
            
        } else {
	        graph_x = round(graph_x);
	        graph_y = round(graph_y);
        }
        
        graph_draggable = true;
    }
    
    function autoPanTo(_x, _y, _speed = 32, _zoom = 0) {
        graph_autopan    = true;
        graph_pan_speed  = _speed;
        graph_pan_prog   = 0;
        
        graph_pan_x_from = w / 2 / graph_s - graph_x;
        graph_pan_y_from = h / 2 / graph_s - graph_y;
        graph_pan_s_from = graph_s;
        
        graph_pan_x_to   = _x;
        graph_pan_y_to   = _y;
        graph_pan_s_to   = _zoom;
    }
    
    function setSlideShow(index, skip = false) {
        var _targ = project.slideShowSet(index);
    	if(_targ == noone) return;
        
        setContext(_targ);
        
        var area_w = max(1, _targ.slide_size[0]);
		var area_h = max(1, _targ.slide_size[1]);
		var area_x = _targ.slide_anchor? _targ.x - area_w : _targ.x;
		var area_y = _targ.slide_anchor? _targ.y - area_h : _targ.y;
        
        var _gs = min((w - ui(16)) / (area_w * 2), (h - toolbar_height * 2 - ui(16)) / (area_h * 2));
        
        if(skip) {
            graph_x = w / 2 / _gs - area_x;
            graph_y = h / 2 / _gs - area_y;
            
        } else
            autoPanTo(area_x, area_y, _targ.slide_speed * .75, _gs);
            
        _targ.slideInit();
        RenderAllReorder();
    }
    
    ////- Context
    
    function getCurrentContext() { return array_empty(node_context)? noone : array_last(node_context); }
    
    function getNodeList(cont = getCurrentContext()) { return cont == noone? project.nodes : cont.getNodeList(); }
    
    function setContext(context) {
        if(context.group == getCurrentContext()) return;
        
        node_context = [];
        nodes_list   = project.nodes;
        refreshDraw();
        
        var _ctxs = [];
        var _ctx  = context;
        
        while(_ctx.group != noone) {
            array_insert(_ctxs, 0, _ctx.group);
            _ctx = _ctx.group;
        }
        
        for (var i = 0, n = array_length(_ctxs); i < n; i++) 
            addContext(_ctxs[i]);
    }
    
    function resetContext() {
        node_context = [];
        nodes_list   = project.nodes;
        refreshDraw();
        toCenterNode(, false);
    }
    
    function addContext(_node) {
    	if(!has(_node, "nodes")) return self;
    	
        nodes_list = _node.nodes;
        array_push(node_context, _node);
        
        node_dragging   = noone;
        nodes_selecting = [];
        selection_block = 1;
        
        setContextFrame(false, _node);
        toCenterNode(, false);
        return self;
    }
    
    function exitContext() {
    	if(getCurrentContext() == noone) return;
    	
    	array_pop(node_context);
    	nodes_list = getNodeList();
    	
        node_dragging   = noone;
        nodes_selecting = [];
        selection_block = 1;
        toCenterNode(, false);
    }
    
    function setContextFrame(dirr, node) {
        context_framing = true;
        
        context_frame_direct    = dirr;
        context_frame_progress    = 0;
        
        context_frame_sx        = w / 2 - 8;
        context_frame_sy        = h / 2 - 8;
        context_frame_ex        = context_frame_sx + 16;
        context_frame_ey        = context_frame_sy + 16;
        
        var gr_x = graph_x * graph_s;
        var gr_y = graph_y * graph_s;
        
        context_frame_sx        = gr_x + node.x * graph_s;
        context_frame_sy        = gr_y + node.y * graph_s;
        context_frame_ex        = context_frame_sx + node.w * graph_s;
        context_frame_ey        = context_frame_sy + node.h * graph_s;
    }
    
    ////- Step
    
    function stepBegin() { //
    	if(pFOCUS) ds_stack_push(FOCUS_STACK, "GraphNode");
    
    	if(node_focus_context != undefined) {
    		var _escap = mouse_lpress() || key_press(vk_space) || key_press(vk_escape);
    		
    		if(_escap) {
    			node_focus_context = undefined;
    			refreshDraw();
    			
    		} else
    			setFocusString(node_focus_context);
    		
    	}
    
        var gr_x = graph_x * graph_s;
        var gr_y = graph_y * graph_s;
        var m_x  = (mx - gr_x) / graph_s;
        var m_y  = (my - gr_y) / graph_s;
        mouse_graph_x = m_x;
        mouse_graph_y = m_y;
        
        mouse_grid_x = round(m_x / project.graphGrid.size) * project.graphGrid.size;
        mouse_grid_y = round(m_y / project.graphGrid.size) * project.graphGrid.size;
        
        setTitle();
    } 
    
    function nodeWrangler() {
    	var _focus = pFOCUS && !view_hovering;
    	
        if(node_wran_connect || node_wran_connect_junc) {
        	connection_param.setDraw(1, bg_color);
        	
        	var _from, _to;
        	var _fx = 0;
        	var _fy = 0;
    		var _draw = true;
    		var _conn = false;
    		
        	if(node_wran_connect) {
	        	node_wran_connect.drawActive(2);
	    		_from = node_wran_connect.getOutput();
	    		if(_from) {
	    			_fx = _from.x;
					_fy = _from.y;
	    		}
        	} 
        	
        	if(node_wran_connect_junc) {
        		_from = node_wran_connect_junc.value_from;
        		_fx = node_wran_connect_x;
				_fy = node_wran_connect_y;
        	}
        	
    		if(_from) {
	        	if(node_hovering != noone) {
	        		_to = node_hovering.getInput(my, _from, 0, key_mod_check(MOD_KEY_CTRL | MOD_KEY.shift));
	        		
	        		if(_to && _to.isConnectable(_from)) {
	        			node_hovering.show_input_name_force = true;
	        			node_hovering.drawActive(2);
	        			
	        			_from.drawConnectionMouse(connection_param, _to.x, _to.y, _to);
	        			_draw = false;
	        			_conn = true;
	        			
	        			if(mouse_lrelease())
	        				_to.setFrom(_from);
	        		}
	        	} 
	        	
	        	if(_draw) {
	        		draw_set_color(COLORS.node_border_file_drop);
	    			draw_line(_fx, _fy, mx, my);
	        	}
	        	
    		}
        	
        	if(mouse_lrelease()) {
            	if(!_conn) callAddDialog(getCurrentContext(), _from)
            	node_wran_connect_junc = noone;
            	node_wran_connect      = noone;
        	}
        }
        
        if(node_wran_removing) {
        	draw_circle_ui(mx, my, ui(8), 0, COLORS._main_value_negative, .25);
        	
        	if(junction_hovering != noone)
        		junction_hovering.removeFrom();
        	
        	if(mouse_rrelease())
            	node_wran_removing = false;
        }
        
        if(!_focus || !mouse_on_graph) return;
        if(value_focus != noone)       return;
        
        if(key_mod_check(MOD_KEY_CTRL)) {
	        if(mouse_lpress(pFOCUS)) {
	        	var _node = getFocusingNode();
	        	if(_node) node_wran_connect = _node;
	        	else if(junction_hovering) {
	        		node_wran_connect_junc = junction_hovering;
	        		node_wran_connect_x    = junction_hover_point != undefined? junction_hover_point[0] : mx;
					node_wran_connect_y    = junction_hover_point != undefined? junction_hover_point[1] : my;
	        	}
	        }
	        
	        if(mouse_rpress(pFOCUS)) {
	        	node_wran_removing = true;
	        	node_wran_remove   = [];
	        }
        }
    }
    
    ////- Drag
    
    function dragNodeStart(dragNode) {
    	node_dragging  = dragNode;
        node_drag_mx   = mouse_graph_x;
        node_drag_my   = mouse_graph_y;
        node_drag_bbox = [infinity,infinity,-infinity,-infinity];
        
        for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
            var _node = nodes_selecting[i];
            if(!is(_node, Node)) continue;
            
            _node.__drag_sx = _node.x;
            _node.__drag_sy = _node.y;
            
            if(is(_node, Node_Frame)) {
            	var _fns = _node.__nodes;
            	for( var j = 0, m = array_length(_fns); j < m; j++ ) {
            		var _fn = _fns[j];
		            _fn.__drag_sx = _fn.x;
		            _fn.__drag_sy = _fn.y;
            	}
            }
            
            node_drag_bbox[0] = min(node_drag_bbox[0], _node.x);
            node_drag_bbox[1] = min(node_drag_bbox[1], _node.y);
            
            node_drag_bbox[2] = max(node_drag_bbox[2], _node.x + _node.w);
            node_drag_bbox[3] = max(node_drag_bbox[3], _node.y + _node.h + _node.showMeta() * 16);
        }
        
        dragNodeAnchor();
    }
    
    function dragNodeEnd() {
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
            var _node = nodes_selecting[i];
            if(!is(_node, Node)) continue;
            
            if(_node.__drag_sx != _node.x) recordAction(ACTION_TYPE.var_modify, _node, [ _node.__drag_sx, "x", "node x position" ]);
            if(_node.__drag_sy != _node.y) recordAction(ACTION_TYPE.var_modify, _node, [ _node.__drag_sy, "y", "node y position" ]);
            
            if(is(_node, Node_Frame)) {
            	var _fns = _node.__nodes;
            	for( var j = 0, m = array_length(_fns); j < m; j++ ) {
            		var _fn = _fns[j];
		            if(_fn.__drag_sx != _fn.x) recordAction(ACTION_TYPE.var_modify, _fn, [ _fn.__drag_sx, "x", "node x position" ]);
		            if(_fn.__drag_sy != _fn.y) recordAction(ACTION_TYPE.var_modify, _fn, [ _fn.__drag_sy, "y", "node y position" ]);
            	}
            }
            
        }
        
    }
    
    function dragNodeAnchor() {
        node_drag_anchor_x = [];
        node_drag_anchor_y = [];
        
        node_drag_anchor_gx = graph_x;
		node_drag_anchor_gy = graph_y;
		node_drag_anchor_gs = graph_s;

    	var _node_select_map = {};
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) 
    		_node_select_map[$ nodes_selecting[i].node_id] = 1;
    	
    	for( var i = 0, n = array_length(nodes_list); i < n; i++ ) {
        	var _node = nodes_list[i];
        	if(has(_node_select_map, _node.node_id)) continue;
        	
            var nw  = _node.w;
            var nh  = _node.h + _node.showMeta() * 16;
            
            var nx0 = _node.x;
            var ny0 = _node.y;
            
            var nx1 = nx0 + nw;
            var ny1 = ny0 + nh;
            
            var sx0 = (graph_x + nx0) * graph_s;
            var sy0 = (graph_y + ny0) * graph_s;
            
            var sx1 = (graph_x + nx1) * graph_s;
            var sy1 = (graph_y + ny1) * graph_s;
            
            if(sx0 > w || sy0 > h || sx1 < 0 || sy1 < 0) continue;
            
            array_push(node_drag_anchor_x, nx0, nx1);
            array_push(node_drag_anchor_y, ny0, ny1);
        }
        
        node_drag_anchor_x = array_unique(node_drag_anchor_x);
        node_drag_anchor_y = array_unique(node_drag_anchor_y);
    }
    
    function dragNodes() {
    	var _focus = pFOCUS && !view_hovering;
        var gr_x   = graph_x * graph_s;
        var gr_y   = graph_y * graph_s;
        
    	if(mouse_lpress()) {
            if(node_drag_add && node_dragging && junction_hovering != noone) {
            	var _jfr = junction_hovering.value_from;
            	var _jto = junction_hovering;
            	var _shy = undefined;
            	
            	for( var i = 0, n = array_length(node_dragging.inputs); i < n; i++ ) {
            		var _inp = node_dragging.inputs[i];
            		if((value_bit(_inp.type) & value_bit(_jfr.type) != 0) && _inp.setFrom(_jfr)) { 
            			_shy = _jfr.node.y; 
            			break; 
            		}
            	}
            	
            	for( var i = 0, n = array_length(node_dragging.outputs); i < n; i++ ) {
            		if(_jto.setFrom(node_dragging.outputs[i])) {
            			_shy = _shy == undefined? _jto.node.y : (_shy + _jto.node.y) / 2;
            			break;
            		}
            	}
            	
            }
            
            if(node_dragging) nodes_selecting = [ node_dragging ];
            node_dragging   = noone;
            node_drag_add   = false;
        }
        
        for( var i = 0, n = array_length(nodes_list); i < n; i++ ) {
        	var _node = nodes_list[i];
            if(is(_node, Node_Collection_Inline)) 
            	_node.groupCheck(gr_x, gr_y, graph_s, mx, my);
            _node.moved = false;
        }
        
        if(node_drag_anchor_gx != graph_x || node_drag_anchor_gy != graph_y || node_drag_anchor_gs != graph_s)
        	dragNodeAnchor();
        
        var _mgx = mouse_graph_x;
        var _mgy = mouse_graph_y;
        var _grd = project.graphGrid.size;
        
        if(node_dragging)
    	switch(node_drag_type) {
    		case 0 : // DRAG
	            addKeyOverlay("Dragging node(s)", [[ "Ctrl", "Disable snapping" ]]);
	            refreshDraw(2);
        		
                var dx = _mgx - node_drag_mx;
                var dy = _mgy - node_drag_my;
                
	            var snGrid = !key_mod_press(KCONTROL) && project.graphGrid.snap;
	            var snNode = project.graphGrid.snap_node;
	            
	            if(key_mod_press(SHIFT)) {
	            	if(abs(dx) > abs(dy)) dy = 0;
	            	else                  dx = 0;
	            }
	            
                if(snNode) {
                	var snapTarget_x = [node_drag_bbox[0], node_drag_bbox[2]];
                	var snapTarget_y = [node_drag_bbox[1], node_drag_bbox[3]];
                	var snapLine_x   = [];
                	var snapLine_y   = [];
                	
                	var minDx = project.graphGrid.snap_dist;
                	var minDy = project.graphGrid.snap_dist;
                	
                	var snpx  = 0;
                	var snpy  = 0;
                	
                	var snapX = false;
                	var snapY = false;
                	
	                for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
	                    var _node = nodes_selecting[i];
	                    if(!is(_node, Node)) continue;
				        
			            var nw  = _node.w;
			            var nh  = _node.h + _node.showMeta() * 16;
			            
			            var nx0 = _node.__drag_sx;
			            var ny0 = _node.__drag_sy;
			            
			            var nx1 = nx0 + nw;
			            var ny1 = ny0 + nh;
			            
	                    array_push(snapTarget_x, nx0, nx1);
	                    array_push(snapTarget_y, ny0, ny1);
	                }
	                
                	for( var i = 0, n = array_length(node_drag_anchor_x); i < n; i++ ) {
                		var _ax = node_drag_anchor_x[i];
                		
                		for( var j = 0, m = array_length(snapTarget_x); j < m; j++ ) {
                			var _stx = snapTarget_x[j];
                			
	                		var _dx = abs(_stx + dx - _ax);
	                		if(_dx <= minDx) {
	                			if(_dx < minDx) snapLine_x = [];
	                			
	                			minDx = _dx;
	                			snpx  = _ax - _stx;
	                			snapX = true;
	                			
	                			array_push(snapLine_x, _ax);
	                		}
                		}
                	}
		                	
                	for( var i = 0, n = array_length(node_drag_anchor_y); i < n; i++ ) {
                		var _ay = node_drag_anchor_y[i];
                		
                		for( var j = 0, m = array_length(snapTarget_y); j < m; j++ ) {
                			var _sty = snapTarget_y[j];
                				
	                		var _dy = abs(_sty + dy - _ay);
	                		if(_dy <= minDy) {
	                			if(_dy < minDy) snapLine_y = [];
	                			
	                			minDy = _dy;
	                			snpy  = _ay - _sty;
	                			snapY = true;
	                			
	                			array_push(snapLine_y, _ay);
	                		}
	                		
                		}
                	}
                	
                	if(snapX) dx = snpx;
                	if(snapY) dy = snpy;
                	
                	snapLine_x = array_unique(snapLine_x);
                	snapLine_y = array_unique(snapLine_y);
                	
                	draw_set_color_alpha(COLORS._main_icon, .35);
                	for( var i = 0, n = array_length(snapLine_x); i < n; i++ ) {
                		var _line = snapLine_x[i];
            			var lx = (graph_x + _line) * graph_s;
            			draw_line(lx, 0, lx, h);
                	}
                	
                	for( var i = 0, n = array_length(snapLine_y); i < n; i++ ) {
                		var _line = snapLine_y[i];
            			var ly = (graph_y + _line) * graph_s;
            			draw_line(0, ly, w, ly);
                	}
                	draw_set_alpha(1);
                }
                
                for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
                    var _node = nodes_selecting[i];
                    if(!is(_node, Node)) continue;
                    
                    var _nx = _node.__drag_sx + dx;
                    var _ny = _node.__drag_sy + dy;
                    
                    if(snGrid) {
		                _nx = value_snap(_nx, _grd);
		                _ny = value_snap(_ny, _grd);
		            }
                    
                    if(!_node.moved) _node.move(_nx, _ny);
                }
                
	            if(!key_mod_press(SHIFT)) array_foreach(frame_draggings, function(f,_) /*=>*/ {return f.reFrame()});
	            
	            if(!node_drag_add && mouse_lrelease()) {
	            	node_dragging   = noone;
	            	frame_draggings = [];
	            	dragNodeEnd();
	            }
    			break;
    		
    		case 1 : // RESIZE
	            addKeyOverlay("Resizing node(s)", [[ "Ctrl", "Disable snapping" ]]);
	            refreshDraw(2);
        		
	            var  nw  = node_drag_sw + (_mgx - node_drag_mx);
	            var  nh  = node_drag_sh + (_mgy - node_drag_my);
	            var  sn  = !key_mod_press(KCONTROL) && project.graphGrid.snap;
	            if(sn) { nw = value_snap(nw, _grd); nh = value_snap(nh, _grd); }
	            
	            if(node_dragging.attributes.show_parameter)
	            	 node_dragging.attributes.node_param_width = nw;
	            else node_dragging.attributes.node_width       = nw;
	            
	            node_dragging.attributes.node_height      = nh;
	            node_dragging.attributes.preview_size     = nh;
	            node_dragging.attributes.resizeManual     = true;
	            node_dragging.setHeight();
	            
	            if(mouse_lrelease())
	            	node_dragging   = noone;
    			break;
    	}
        
        ////- =Start Drag
        
		if(!_focus || !mouse_on_graph)                  return;
		if(cache_group_edit != noone)                   return;
		if(value_focus != noone)                        return;
		if(key_mod_press(KCONTROL) || key_mod_press(SHIFT)) return;
		
        var _node = getFocusingNode();
		if(!is(_node, Node) || !_node.draggable) return;
        
        if(mouse_lpress()) {
        	node_drag_type  = node_hover_type;
            frame_draggings = frame_hoverings;
            
	        node_drag_sw  = _node.w;
	        node_drag_sh  = _node.h;
	        
        	dragNodeStart(_node);
        }
    }
    
    ////- Draw
    
    function drawBGBase() { //
    	draw_clear(bg_color);
        
        var minGrid = 10;
    	var gls = project.graphGrid.size;
    	var prd = project.graphGrid.highlight;
        while(gls * graph_s <= minGrid) gls *= prd;
        
    	if(OS == os_windows) {
	        shader_set(sh_panel_graph_grid);	
	        	shader_set_2("dimension", surface_get_dimension(surface_get_target()));
	        	shader_set_c("bgColor",   bg_color);
	        	
	        	shader_set_s("bgSurface",     project.graphBG);
	        	shader_set_i("useBgSurface",  is_surface(project.graphBG));
	        	shader_set_2("bgDimension",   surface_get_dimension(project.graphBG));
	        	
	        	shader_set_i("gridShow",      project.graphDisplay.show_grid);
	        	shader_set_f("gridSize",      gls);
	        	shader_set_f("gridSizeMin",   minGrid);
	        	shader_set_c("gridColor",     project.graphGrid.color);
	        	shader_set_f("gridAlpha",     project.graphGrid.opacity);
	        	shader_set_i("gridOrigin",    project.graphGrid.show_origin);
	        	shader_set_f("gridHighlight", project.graphGrid.highlight);
	        	
	        	shader_set_2("graphPos",   [graph_x, graph_y]);
	        	shader_set_f("graphScale", graph_s);
	        	
	        	shader_set_i("glowShow", mouse_glow_rad > 0);
	        	shader_set_2("glowPos",  [ mouse_graph_x, mouse_graph_y ]);
	        	shader_set_f("glowRad",  mouse_glow_rad / graph_s);
	        	
	        	draw_empty();
	        shader_reset();
	        
	        mouse_glow_rad    = lerp_float(mouse_glow_rad, mouse_glow_rad_to, 5);
	        mouse_glow_rad_to = 0;
	        
	        return;
    	}
    	
        var gr_x  = graph_x * graph_s;
        var gr_y  = graph_y * graph_s;
        var gr_ls = gls * graph_s;
        var xx = -gr_ls - 1, xs = safe_mod(gr_x, gr_ls);
        var yy = -gr_ls - 1, ys = safe_mod(gr_y, gr_ls);
        
        draw_set_color(project.graphGrid.color);
        var aa  = graph_s < 0.25? .3 : .5;
        var oa  = project.graphGrid.opacity;
        var ori = project.graphGrid.show_origin;
        var hig = project.graphGrid.highlight;
        
        while(xx < w + gr_ls) { 
            draw_set_alpha( oa * aa * (1 + (round((xx + xs - gr_x) / gr_ls) % hig == 0) * 2) );
            draw_line(xx + xs, 0, xx + xs, h);
            xx += gr_ls;
        }
        
        while(yy < h + gr_ls) {
            draw_set_alpha( oa * aa * (1 + (round((yy + ys - gr_y) / gr_ls) % hig == 0) * 2) );
            draw_line(0, yy + ys, w, yy + ys);
            yy += gr_ls;
        }
        
        draw_set_alpha(.2);
        if(ori) {
        	draw_line(gr_x, 0, gr_x, h);
        	draw_line(0, gr_y, w, gr_y);
        }
        
        draw_set_alpha(1);
    } 
    
    function drawViewController() { //
        if(h < ui(96)) return;
    	
        view_hovering = false;
        if(!project.graphDisplay.show_view_control) return;
        
        var mrg   = THEME_VALUE.panel_toolbar_merge;
        var pd    = max(ui(8), THEME_VALUE.panel_toolbar_padding);
        var _left = project.graphDisplay.show_view_control == 1;
        
        var _side = _left == 1? 1 : -1;
        var _hab  = pHOVER && !view_pan_tool && !view_zoom_tool;
        
        var d3_view_wz = ui(16);
        var _d3x = _left? pd + d3_view_wz : w - pd - d3_view_wz;
        var _d3y = pd + project.graphDisplay.show_topbar * (topbar_height + pd * !mrg) + d3_view_wz;
        var _hv  = false;
        
        if(_hab && point_in_circle(mx, my, _d3x, _d3y, d3_view_wz)) {
            _hv = true;
            view_hovering = true;
            
            if(mouse_lpress(pFOCUS)) {
                drag_key = mb_left;
                graph_dragging = true;    
                graph_drag_mx  = mx;
                graph_drag_my  = my;
                graph_drag_sx  = graph_x;
                graph_drag_sy  = graph_y;
                
                view_pan_tool = true;
            }
        }
        
        if(view_pan_tool)
            _hv = true;
        
        draw_circle_ui(_d3x, _d3y, d3_view_wz, _hv? 0 : 0.02, COLORS._main_icon, 0.3);
        draw_sprite_ui(THEME.view_pan, 0, _d3x, _d3y, 1, 1, 0, view_pan_tool? COLORS._main_accent : COLORS._main_icon, 1);
        
        _d3x += (d3_view_wz * 2 + ui(4)) * _side;
        _hv  =  false;
        
        if(_hab && point_in_circle(mx, my, _d3x, _d3y, d3_view_wz)) {
            _hv = true;
            view_hovering = true;
            
            if(mouse_lpress(pFOCUS)) {
                drag_key = mb_left;
                graph_zooming  = true;    
                graph_zoom_mx  = w / 2;
                graph_zoom_my  = h / 2;
                graph_zoom_m   = my;
                graph_zoom_s   = graph_s;
                
                view_zoom_tool = true;
            }
        }
        
        if(view_zoom_tool)
            _hv = true;
        
        draw_circle_ui(_d3x, _d3y, d3_view_wz, _hv? 0 : 0.02, COLORS._main_icon, 0.3);
        draw_sprite_ui(THEME.view_zoom, 0, _d3x, _d3y, 1, 1, 0, view_zoom_tool? COLORS._main_accent : COLORS._main_icon, 1);
        
        if(MAC) {
	        _d3x += (d3_view_wz * 2 + ui(4)) * _side;
	        _hv  =  false;
	        
	        if(_hab && point_in_circle(mx, my, _d3x, _d3y, d3_view_wz)) {
	            _hv = true;
	            view_hovering = true;
	            
	            var txt = PREFERENCES.gesture_enabled? "Disable Trackpad Gesture" : "Enable Trackpad Gesture"
	            setTOOLTIP(__txt(txt));
	            
	            if(mouse_lpress(pFOCUS)) {
	                PREFERENCES.gesture_enabled = !PREFERENCES.gesture_enabled;
                    PREF_SAVE();
	            }
	        }
	        
	        draw_circle_ui(_d3x, _d3y, d3_view_wz, _hv? 0 : 0.02, COLORS._main_icon, 0.3);
	        draw_sprite_ui(THEME.view_trackpad, GESTURE_USE, _d3x, _d3y, 1, 1, 0, COLORS._main_icon, 1);
        
        }
        
        if(view_hovering && mouse_rpress(pFOCUS)) {
        	mouse_on_graph = false;
        	menuCall("preview_view_controller", [ 
        		menuItem("Hide view controllers", function() /*=>*/ { project.graphDisplay.show_view_control = 0; }) 
    		]);
        }
    } 
    
    function drawBasePreview() { //
        var gr_x = graph_x * graph_s;
        var gr_y = graph_y * graph_s;
        var _hov = false;
        
        for( var i = 0, n = array_length(nodes_list); i < n; i++ ) {
        	if(nodes_list[i].drawPreviewBackground == undefined) continue;
            var hh = nodes_list[i].drawPreviewBackground(gr_x, gr_y, mx, my, graph_s);
            _hov = _hov || hh;
        }
        
        return _hov;
    } 
    
    function drawCacheCheck(_x, _y, _s, _w, _h) {
    	var _upd = false;
    	
    	_upd = _upd || (pFOCUS && (mouse_click(mb_any) || mouse_release(mb_any) || keyboard_check_pressed(vk_anykey)));
    	_upd = _upd || draw_refresh; if(draw_refresh) draw_refresh--;
    	
    	_upd = _upd || connection_cache[$ "_x"] != _x; connection_cache[$ "_x"] = _x;
		_upd = _upd || connection_cache[$ "_y"] != _y; connection_cache[$ "_y"] = _y;
		_upd = _upd || connection_cache[$ "_s"] != _s; connection_cache[$ "_s"] = _s;
		_upd = _upd || connection_cache[$ "_w"] != _w; connection_cache[$ "_w"] = _w;
		_upd = _upd || connection_cache[$ "_h"] != _h; connection_cache[$ "_h"] = _h;
		
		_upd = _upd || connection_cache[$ "type"]        != project.graphConnection.type;
		               connection_cache[$ "type"]        =  project.graphConnection.type;
		        
		_upd = _upd || connection_cache[$ "line_width"]  != project.graphConnection.line_width;
		               connection_cache[$ "line_width"]  =  project.graphConnection.line_width;
		        
		_upd = _upd || connection_cache[$ "line_corner"] != project.graphConnection.line_corner;
		               connection_cache[$ "line_corner"] =  project.graphConnection.line_corner;
		        
		_upd = _upd || connection_cache[$ "line_extend"] != project.graphConnection.line_extend;
		               connection_cache[$ "line_extend"] =  project.graphConnection.line_extend;
		        
		_upd = _upd || connection_cache[$ "line_aa"]     != project.graphConnection.line_aa;
		               connection_cache[$ "line_aa"]     =  project.graphConnection.line_aa;
		
		connection_draw_update = connection_draw_update || _upd;
		
		_upd = _upd || connection_cache[$ "frame"]     != GLOBAL_CURRENT_FRAME;
				       connection_cache[$ "frame"]     =  GLOBAL_CURRENT_FRAME;
				       
    	_upd = _upd || key_mod_release(ALT) || key_mod_press(ALT);
		node_surface_update    = node_surface_update || _upd;
    }
    
    __nodeActive = [];
    __nodeDraw   = [];
    
    function drawNodes() { 
        if(selection_block-- > 0) return;
        
        #region data
        	var log = 0, t = get_timer();
        	
	        var _highType   = project.graphConnection.line_highlight;
	        var _highlight  = !array_empty(nodes_selecting);
	        	_highlight &= (_highType == 1 && key_mod_press(ALT)) || _highType == 2;
	        project.graphDisplay.highlight = _highlight;
	        
	        var _focus = pFOCUS && !view_hovering;
	        var gr_x   = graph_x * graph_s;
	        var gr_y   = graph_y * graph_s;
	        
	        __gr_x = gr_x; 
			__gr_y = gr_y;
			__gr_s = graph_s;
			__gr_w = w;
			__gr_h = h;
			
			__mx = mx;
			__my = my;
			
			__self = self;
			
			drawCacheCheck(__gr_x, __gr_y, __gr_s, __gr_w, __gr_h);
		#endregion
		
        #region node list filter
	        array_foreach(project.allNodes, function(_n,i) /*=>*/ { _n.is_selecting = false; _n.region_hovering = false; return true; });
	        
	        var _node_active = array_filter(nodes_list, function(_n,i) /*=>*/ {return _n.active && _n.visible});
	        var _node_draw   = array_filter( _node_active, function(_n,i) /*=>*/ {
	        	_n.preDraw(__gr_x, __gr_y, __mx, __my, __gr_s);
	        	var _cull = _n.cullCheck(__gr_x, __gr_y, __gr_s, -32, -32, __gr_w + 32, __gr_h + 64);
	        	return _n.active && !_n.is_controller && _cull;
	    	});
	    #endregion
	    
	    node_hovering   = noone;
        node_hover_type = 0;
	    
        #region drawController
        	if(PREFERENCES.panel_graph_show_control) {
	        	var _node_controller = array_filter(_node_active, function(_n,i) /*=>*/ {return _n.is_controller});
		        array_foreach(_node_controller, function(_n,i) /*=>*/ { 
		        	_n.active_draw_index = -1;
		        	if(_n.drawNodeBG(__gr_x, __gr_y, __mx, __my, __gr_s))
		        		node_hovering = _n; 
		        	return true;
		        });
        	}
        #endregion
        
        #region drawNodeBG
	        _frame_hovering  = frame_hovering;
	         frame_hovering  = noone;
	         frame_hoverings = [];
	        _node_frames     = array_filter(_node_draw, function(_n,i) /*=>*/ {return is(_n, Node_Frame)});
	        
	        array_foreach(_node_frames, function(_n,i) /*=>*/ { 
	        	var _hov = _n.drawNodeBG(__gr_x, __gr_y, __mx, __my, __gr_s, __self);
	        	if(_hov) {
	        		frame_hovering = _n; 
	        		array_push(frame_hoverings, _n);
	        	}
	        	
	        	return true;
	        });
	        
	        array_foreach(_node_draw, function(_n,i) /*=>*/ { 
	        	if(is(_n, Node_Frame)) return true;
	        	
	        	_n.active_draw_index = -1;
            	var _xx = __gr_x + _n.x * __gr_s;
                var _yy = __gr_y + _n.y * __gr_s;
	        	
	        	if(!array_empty(_n.inputDisplayGroup)) 
            		_n.drawJunctionGroups(_xx, _yy, __mx, __my, __gr_s, true, false, .6);
		                		
	        	if(_n.drawNodeBG != undefined && _n.drawNodeBG(__gr_x, __gr_y, __mx, __my, __gr_s)) 
	        		frame_hovering = _n; 
	        		
	        	return true;
	        });
        #endregion
        
        #region node_hovering
        	__hover_dist = infinity;
        	__pad = 16 * __gr_s;
        	
	        if(pHOVER && node_hovering == noone) array_foreach(_node_draw, function(_n,i) /*=>*/ { 
	        	_n.branch_drawing = false;
	        	
	        	if(is(_n, Node_Collection_Inline)) {
	        		_n.region_hovering = true;
	        		return true;
	        	}
	        	
            	var _xx = __gr_x + _n.x * __gr_s;
                var _yy = __gr_y + _n.y * __gr_s;
                
                var _ww = _n.w * __gr_s;
                var _hh = (_n.h + _n.showMeta() * 16) * __gr_s;
                
                _n.region_hovering = point_in_rectangle(__mx, __my, _xx - __pad, _yy - __pad, _xx + _ww + __pad, _yy + _hh + __pad);
                
	        	if(_n.pointIn(__gr_x, __gr_y, __mx, __my, __gr_s, __self)) {
	        		if(_n.hover_use_distance) {
	        			var _dist = point_distance(__mx, __my, __gr_x + _n.x * __gr_s, __gr_y + _n.y * __gr_s);
	        			if(_dist < __hover_dist) {
	        				__hover_dist = _dist;
	        				node_hovering = _n;
	        			}
	        			
	        		} else 
 	                	node_hovering = _n;
	        	}
                return true;
	        });
	        
	        if(node_hovering != noone) {
	            _HOVERING_ELEMENT = node_hovering;
	            
	            if(_focus && node_hovering.onDoubleClick != -1) {
	            	if(PREFERENCES.panel_graph_group_require_shift && key_mod_press(SHIFT))
	            		CURSOR_SPRITE = THEME.group_s;
	            	
		        	if(DOUBLE_CLICK && node_hovering.onDoubleClick(self)) {
		                DOUBLE_CLICK  = false;
		                node_hovering = noone;
		            }
	            }
	        }
	        
	        if(node_hovering && node_hovering.onDrawHover) node_hovering.onDrawHover(gr_x, gr_y, mx, my, graph_s);
        #endregion
        
        #region ++++++++++++ interaction ++++++++++++
        	if(value_focus && !value_focus.node.active) value_focus = noone;
        	
	        if(mouse_on_graph && pHOVER) {
	        	if(node_dragging == noone && value_dragging == noone) {
	    			     if(value_focus)   addKeyOverlay("Select junction(s)", [[ "Shift", "Peek content"     ]]);
	        		else if(node_hovering) addKeyOverlay("Select node(s)",     [[ "Shift", "Toggle selection" ]]);
	        	}
            	
	            // Select
                var _anc = nodes_select_anchor;
                if(mouse_lpress(_focus)) _anc = noone;
                
                if(NODE_DROPPER_TARGET != noone && node_hovering) {
                    node_hovering.draw_droppable = true;
                    if(mouse_lpress(NODE_DROPPER_TARGET_CAN)) {
                        NODE_DROPPER_TARGET.expression += node_hovering.internalName;
                        NODE_DROPPER_TARGET.expressionUpdate(); 
                    }
                    
                } else if(mouse_lpress(_focus)) {
                	if(array_valid(frame_hovering)) array_foreach(frame_hovering, function(f,i) /*=>*/ {return f.getCoveringNodes(nodes_list)});
                	if(is(node_hovering, Node_Frame)) node_hovering.getCoveringNodes(nodes_list);
                	
                	if(dropper_active) {
			    		dropper_callback(node_hovering);
			    		dropper_active = false;
			    		
			    	} else if(key_mod_press(SHIFT)) { // Select Multiple
                        if(node_hovering) array_toggle(nodes_selecting, node_hovering);
                        // else nodes_selecting = [];
                            
                    } else if(value_focus || node_hovering == noone) { // Select Nothing
                    	nodes_selecting = [];
                        
                        if(DOUBLE_CLICK) {
                        	var _ctx = getCurrentContext();
                        	PANEL_INSPECTOR.setInspecting(_ctx); 
                        	
                        	if(_ctx || !array_empty(project.globalLayer_nodes)) 
                        		PANEL_PREVIEW.setNodePreview(_ctx);
                        }
                    	
                    } else if(cache_group_edit != noone) { // Edit Cache Group
                    	var _cache = cache_group_edit;
                    	if(node_hovering == _cache) {
                    		cache_group_edit = noone;
                    		
                    	} else {
	                    	if(_cache.containNode(node_hovering))
	                    		_cache.removeNode(node_hovering);
	                    	else 
	                    		_cache.addNode(node_hovering);
	                    		
	                    	_cache.refreshCacheGroup();
	                    	_cache.refreshGroupBG(true);
                    	}
                    	
                    } else if(DOUBLE_CLICK) { // Double Click on Node
                    	if(node_hovering.doubleClickPreview)
                        	PANEL_PREVIEW.setNodePreview(node_hovering);
                        
                        if(PREFERENCES.inspector_focus_on_double_click) {
                            if(PANEL_INSPECTOR.panel && struct_has(PANEL_INSPECTOR.panel, "switchContent"))
                                PANEL_INSPECTOR.panel.switchContent(PANEL_INSPECTOR);
                        }
                        
                    } else { // Single Click on Node
                    	var hover_selected = array_exists(nodes_selecting, node_hovering);
                        if(!hover_selected) nodes_selecting = [ node_hovering ];
                        
                        if(array_length(nodes_selecting) > 1)
                            _anc = nodes_select_anchor == node_hovering? noone : node_hovering;
                            
                        if(is(node_hovering, Node_Frame) && key_mod_press(KCONTROL)) { // Select Everything in Frame
                        	nodes_selecting = [ node_hovering ];
                        	array_append(nodes_selecting, node_hovering.__nodes);
                        }
                    }
                    
                    if(WIDGET_CURRENT) WIDGET_CURRENT.deactivate();
                    if(array_valid(nodes_selecting)) array_foreach(nodes_selecting, function(n,i) /*=>*/ {return bringNodeToFront(n)});
                }
                
                if(key_mod_press(ALT) && node_hover_type == 0 && !array_empty(nodes_selecting)) { // Alt copy
                	if(node_drag_clone) {
                		if(mouse_graph_x != node_drag_nx || mouse_graph_y != node_drag_ny) {
                			node_drag_clone = false;
                			nodes_selecting = array_clone(nodeClone(nodes_selecting), 1);
                		}
                		
                		if(mouse_release(node_drag_clone))
                			node_drag_clone = false;
                	}
                	
                	if(mouse_lpress(_focus)) {
						node_drag_clone = true;
						node_drag_nx = mouse_graph_x;
						node_drag_ny = mouse_graph_y;
                	}
                }
                
                nodes_select_anchor = _anc;
            
            	// Context Menu
	            if(mouse_rpress(_focus) && !key_mod_press(KCONTROL) && !key_mod_press(SHIFT)) {
	                node_hover = node_hovering;    
	                __junction_hovering = noone;
	                
	                if(value_focus) {
	                    __junction_hovering = value_focus;
	                    
	                    var menu = menuItems_gen("graph_junction_select");
	                    
	                    array_push(menu, menuWidget(__txt("Extends"), new buttonGroup(["-", "+"], function(i) /*=>*/ {
	                    	if(__junction_hovering) __junction_hovering.extendFactor += i? 1 : -1;
	                    	refreshDraw();
						}).setFont(f_p4), function() /*=>*/ {return -1}));
						
	                    if(value_focus.connect_type == CONNECT_TYPE.output) {
	                        var sep = false;
	                        for( var i = 0, n = array_length(value_focus.value_to); i < n; i++ ) {
	                            if(!sep) { array_push(menu, -1); sep = true; }
	                            
	                            var _to = value_focus.value_to[i];
	                            var _lb = $"[{_to.node.display_name}] {_to.getName()}";
	                            array_push(menu, menuItem(_lb, function(data) /*=>*/ { data.juncTo.removeFrom(); }, 
	                            	THEME.cross, noone, noone, { juncTo: _to }));
	                        }
	                        
	                    } else {
	                        var sep = false;
	                        if(value_focus.value_from) {
	                            if(!sep) { array_push(menu, -1); sep = true; }
	                            
	                            var _jun = value_focus.value_from;
	                            var _lb  = $"[{_jun.node.display_name}] {_jun.getName()}";
	                            array_push(menu, menuItem(_lb, function() /*=>*/ { __junction_hovering.removeFrom(); }, THEME.cross));
	                        }
	                    }
	                    
	                    menuCall("graph_junction_select", menu);
	                    
	                } else if(node_hover && node_hover.draggable) {
	                	menuCallGen("graph_node_select", 0, 0, fa_left, false);
	                	var pie = nodeQuickPie(false);
	                	if(pie) pie.setHalf();
	                    
	                } else if(node_hover == noone && junction_hovering == noone) {
	                    var ctx = is(frame_hovering, Node_Collection_Inline)? frame_hovering : getCurrentContext();
	                    var dia = callAddDialog(ctx);
	                    
	                    if(dia) {
	                    	var ax = dia.dialog_x - ui(THEME_VALUE.dialog_addnode_offset);
	        				var ay = dia.dialog_y;
	        				
		                    var menu = menuCallGen("graph_empty", ax, ay, fa_right, false );
		                    if(menu && ax - menu.dialog_w < 0) instance_destroy(menu);
		                    
		                    setFocus(dia);
	                    }
	                    
	                } else if(node_hover == noone) {
	                    __junction_hovering = junction_hovering;
	                    var ctx = is(frame_hovering, Node_Collection_Inline)? frame_hovering : getCurrentContext();
	                    var dia = callAddDialog(ctx);
	                    
	                    if(dia) {
	                    	var ax = dia.dialog_x - ui(THEME_VALUE.dialog_addnode_offset);
	        				var ay = dia.dialog_y;
	        				
		                    var menu = menuItems_gen("graph_connection_select");
		                    if(is(junction_hovering, Node_Feedback_Inline)) {
		                        var _jun = junction_hovering.junc_out;
		                        array_push(menu, menuItem($"[{_jun.node.display_name}] {_jun.getName()}", 
		                        	function(j) /*=>*/ { j.destroy(); }, THEME.feedback).setParam(__junction_hovering));
		                        
		                    } else {
		                        var _jun = junction_hovering.value_from;
		                        array_push(menu, menuItem($"[{_jun.node.display_name}] {_jun.getName()}", 
		                        	function(j) /*=>*/ { j.removeFrom(); }, THEME.cross).setParam(__junction_hovering));
		                    }
		                    
		                    var menu = menuCall("graph_connection_select", menu, ax, ay, fa_right, false );
		                    if(menu && ax - menu.dialog_w < 0) instance_destroy(menu);
		                    
		                    setFocus(dia);
	                    }
	                }
	            } 
	            
	            var _inline_focus = DOUBLE_CLICK; // or mouse_lpress()
	            if(is(frame_hovering, Node_Collection_Inline) && _inline_focus && array_empty(nodes_selecting)) { 
	                nodes_selecting = [ frame_hovering ];
	                
	                if(frame_hovering.attributes.show_preview) PANEL_PREVIEW.setNodePreview(frame_hovering);
	            } 
	        
	        }
	        
	        dragNodes();
	        nodeWrangler();
	        
	        if(_focus && mouse_on_graph && junction_hovering != noone && DOUBLE_CLICK) {
                var _mx = value_snap(mouse_graph_x,   project.graphGrid.size);
                var _my = value_snap(mouse_graph_y-8, project.graphGrid.size);
                
                var _pin = nodeBuild("Node_Pin", _mx, _my);
                    _pin.skipDefault();
                    _pin.inputs[0].setFrom(junction_hovering.value_from);
                    
                junction_hovering.setFrom(_pin.outputs[0]);
	        } 
	        
	        if(dropper_active && node_hovering)
	        	setTOOLTIP($"Select {node_hovering}");
        #endregion
        
        #region drawActive
	        array_foreach(nodes_selecting, function(_n,i) /*=>*/ { 
	        	_n.drawActive(instanceof(_n) == FOCUS_STR); 
	        	_n.is_selecting = true; 
	        	return true; 
	        });
        	
	        if(nodes_select_anchor) nodes_select_anchor.active_draw_anchor = true;
		#endregion
        
		#region draw connections
	        var aa = floor(min(8192 / w, 8192 / h, project.graphConnection.line_aa));
	        
	        connection_draw_update |= !surface_valid(connection_surface_cc,  w * aa, h * aa);
	        connection_surface      =  surface_verify(connection_surface,    w * aa, h * aa);
	        connection_surface_cc   =  surface_verify(connection_surface_cc, w * aa, h * aa);
	        connection_surface_aa   =  surface_verify(connection_surface_aa, w,      h     );
	        
	        __hov      = noone;
	        __hovPoint = undefined;
	        __context  = getCurrentContext();
	        
	        connection_param.setPos(gr_x, gr_y, graph_s, mx, my);
	        connection_param.setBoundary(-64, -64, w + 64, h + 64);
	        connection_param.setDraw(aa, bg_color);
	        
	        if(connection_draw_update || pHOVER) {
				connection_param.active    = pHOVER && (node_dragging == noone || node_drag_add);
				connection_param.checkNode = node_dragging != noone && node_drag_add? node_dragging : noone;
		        connection_param.setProp(array_length(_node_active), project.graphDisplay.highlight);
		        
		        surface_set_target(connection_surface_cc);
		        	if(connection_draw_update) DRAW_CLEAR
			    	
			        array_foreach(_node_active, function(n,i) /*=>*/ {
			        	if(n.group != __context) return true;
			        	
			        	var _hov = n.drawConnections(connection_param, connection_draw_update);
			        	if(!is_array(_hov)) return true;
			        	
			            __hov      = _hov[0];
			            __hovPoint = _hov[1];
			            return true;
			        });
			        
			        connection_draw_update--;
			    surface_reset_target();
	        }
	        
	        surface_set_target(connection_surface);
		        DRAW_CLEAR
		    	
		    	draw_surface(connection_surface_cc, 0, 0);
		        if(__hov) drawJuncConnection(__hov.value_from, __hov, connection_param, 1 + (node_drag_add && node_dragging));
		        
		        var _drawMouse = value_dragging && connection_draw_mouse != noone;
		        if(_drawMouse) {
		            var _cmx = connection_draw_mouse[0];
		            var _cmy = connection_draw_mouse[1];
		            var _cmt = connection_draw_target;
		            
		            if(array_empty(value_draggings)) {
		                value_dragging.drawConnectionMouse(connection_param, _cmx, _cmy, _cmt);
		                
		            } else {
		                var _stIndex = array_find(value_draggings, value_dragging);
		            	var _hh = 16 * graph_s;
		            	
		                for( var i = 0, n = array_length(value_draggings); i < n; i++ ) {
		                    var _dmx = _cmx;
		                    var _dmy = value_draggings[i].connect_type == CONNECT_TYPE.output? _cmy + (i - _stIndex) * _hh : _cmy;
		                
		                    value_draggings[i].drawConnectionMouse(connection_param, _dmx, _dmy, _cmt);
		                }
		            }
		            
		        } else if(add_node_draw_junc != noone) {
		        	
		        	if(!instance_exists(o_dialog_add_node))
		        		add_node_draw_junc = noone;
		        	else {
		        		var _amx = gr_x + add_node_draw_x * graph_s;
		        		var _amy = gr_y + add_node_draw_y * graph_s;
		        		
		        		add_node_draw_junc.drawConnectionMouse(connection_param, _amx, _amy);
		        	}
		        } 
		        
	        surface_reset_target();
	        
	        gpu_set_texfilter(true);
	        surface_set_shader(connection_surface_aa, sh_downsample);
	            shader_set_f("down", aa);
	            shader_set_f("dimension",  w, h);
				shader_set_f("cornerDis",  0.5);
				shader_set_f("mixAmo",     1);
				
	            shader_set_dim("dimension", connection_surface);
	            draw_surface_safe(connection_surface);
	        surface_reset_shader();
	        gpu_set_texfilter(false);
	        
	        BLEND_ALPHA_MULP
	        	if(FILTER_ANIMATION)
	        	     draw_surface_ext(connection_surface_aa, 0, 0, 1, 1, 0, c_white, .25);
	        	else draw_surface(connection_surface_aa, 0, 0);
	        BLEND_NORMAL
	        
	        junction_hovering    = __hov;
	        junction_hover_point = __hovPoint;
	        if(node_hovering != noone && node_hovering != node_dragging)
	        	junction_hovering = noone;
        #endregion
        
        #region draw node
	        _value_focus = value_focus;
	         value_focus = noone;
	        
	        var t = get_timer();
	        
	        node_surface_update = node_surface_update
	        	|| !surface_valid(node_surface, w, h)
	        	|| (node_hovering != noone && (node_hovering.reactive_on_hover || node_hovering.attributes.show_parameter))
	        	|| key_mod_press(SHIFT) || key_mod_release(SHIFT)
	        	
	        node_surface = surface_verify(node_surface, w, h);
	        
	        if(pHOVER) {
		        array_foreach(_node_draw, function(_n,i) /*=>*/ {
	                if(!_n.region_hovering) return true;
	            	
	            	var hov = node_hovering == noone || node_hovering == _n || node_hovering.hover_use_distance;
	            	if(!hov) return true;
	            	
	            	var _xx = __gr_x + _n.x * __gr_s;
	                var _yy = __gr_y + _n.y * __gr_s;
	                
	                var val = _n.checkJunctions(_xx, _yy, __mx, __my, __gr_s, __gr_s <= 0.5 || !_n.attributes.show_preview);
	                if(val) value_focus = val;
	                
	                return true;
		        });
	        }
	        
	        if(node_surface_update) {
		        surface_set_target(node_surface);
	        	draw_clear_alpha(bg_color, 0.);
	        	
	        	array_foreach(_node_draw, function(_n,i) /*=>*/ { if(_n.drawNodeBehind) _n.drawNodeBehind(__gr_x, __gr_y, __mx, __my, __gr_s); return true; });
	        	if(array_length(value_draggings) > 1) array_foreach(value_draggings, function(_v,i) /*=>*/ { _v.graph_selecting = true; return true; });
		        
		        array_foreach(_node_draw, function(_n,i) /*=>*/ {
	            	_n.drawNode(node_surface_update, __gr_x, __gr_y, __mx, __my, __gr_s, __self); 
	            	
	            	var _xx = __gr_x + _n.x * __gr_s;
	                var _yy = __gr_y + _n.y * __gr_s;
	                var _fs = __gr_s <= 0.5 || !_n.attributes.show_preview;
	                
	                gpu_set_texfilter(true);
	                if(_fs) {
	                	_n.drawJunctionsFast(_xx, _yy, __mx, __my, __gr_s);
		                
	                } else {
	                	if(!array_empty(_n.inputDisplayGroup)) 
	                		_n.drawJunctionGroups(_xx, _yy, __mx, __my, __gr_s, false, true, .75);
		                _n.drawJunctions(_xx, _yy, __mx, __my, __gr_s);
	                }
	                
	                gpu_set_texfilter(false);
	                
					if(_n.drawDimension) _n.drawDimension(_xx, _yy, __gr_s);
					return true;
		        });
		        
		        array_foreach(_node_draw, function(_n,i) /*=>*/ { _n.drawBadge(__gr_x, __gr_y, __gr_s); return true; });
		        array_foreach(_node_draw, function(_n,i) /*=>*/ { if(_n.drawNodeFG) _n.drawNodeFG(__gr_x, __gr_y, __mx, __my, __gr_s, __self); return true; });
				surface_reset_target();
	        }
		        
	        BLEND_ALPHA_MULP
	        	draw_surface_safe(node_surface);
		        array_foreach(_node_draw, function(_n,i) /*=>*/ { 
	                if(!_n.region_hovering) return true;
		        	_n.drawJunctionNames(__gr_x, __gr_y, __mx, __my, __gr_s, __self); 
		        	return true; 
		        });
	        BLEND_NORMAL
	        
	        #region drawController
	        	if(PREFERENCES.panel_graph_show_control)
			        array_foreach(_node_controller, function(_n,i) /*=>*/ {return _n.drawNodeFG(__gr_x, __gr_y, __mx, __my, __gr_s)});
	        #endregion
        	
	        if(value_focus != noone && key_mod_press(SHIFT)) {
            	setTOOLTIP([ value_focus.getValue(), value_focus.getShowSignature() ]);
            	if(pFOCUS && DOUBLE_CLICK) value_focus.drawValue = !value_focus.drawValue;
            }
            
            if(_value_focus != value_focus) refreshDraw();
	        	
	        if(PANEL_INSPECTOR && PANEL_INSPECTOR.prop_hover != noone)
            	value_focus = PANEL_INSPECTOR.prop_hover;
	        
	        node_surface_update = false;
	    #endregion
	    
	    #region highlight
	    	if(node_highlighting != undefined) {
	    		var hl = string_lower(node_highlighting);
	    		
	    		for( var i = 0, n = array_length(_node_draw); i < n; i++ ) {
	    			var _n = _node_draw[i];
	    			
	    			if(is(_n, Node_Collection_Inline)) 
	    				continue;
	    			
	    			if(is(_n, Node_Pin) || is(_n, Node_Tunnel_In) || is(_n, Node_Tunnel_Out)) 
	    				continue;
	    				
	    			if(string_lower(_n.name) != hl && string_lower(_n.display_name) != hl) 
	    				continue;
	    			
	    			var nx = __gr_x + _n.x * __gr_s;
	    			var ny = __gr_y + _n.y * __gr_s;
	    			var nw = _n.w * __gr_s;
	    			var nh = (_n.h + _n.showMeta() * 16) * __gr_s;
	    			var cc = _n.color == c_white? COLORS._main_accent : _n.color;
	    			draw_sprite_stretched_ext(THEME.node_glow_border, 0, nx - 9, ny - 9, nw + 18, nh + 18, cc, 1);
	    		}
	    		
	        	node_highlighting = undefined;
	        }
	    #endregion
	    
        #region draw selection frame
        	drawSelectorStep();
        	
	        if(nodes_select_drag) {
	            if(point_distance(nodes_select_mx, nodes_select_my, mx, my) > 16)
	                nodes_select_drag  = 2;
	            
	            if(nodes_select_drag == 2) {
	            	drawSelector(nodes_select_mx, nodes_select_my, mx, my);
	            	
	                var box_selecting = [];
	                
	                for( var i = 0, n = array_length(nodes_list); i < n; i++ ) {
	                    var _node = nodes_list[i];
	                    
	                    if(!_node.selectable) continue;
	                    if(!PREFERENCES.panel_graph_show_control && _node.is_controller) continue;
	                    if(is(_node, Node_Frame) && !nodes_select_frame)                 continue;
	                    
	                    if(_node.hover_use_distance) {
	                    	var _w = _node.radius * graph_s;
		                    var _h = _node.radius * graph_s;
	                    	var _x = (_node.x + graph_x) * graph_s - _w / 2;
		                    var _y = (_node.y + graph_y) * graph_s - _h / 2;
		                    
	                    } else {
		                    var _x = (_node.x + graph_x) * graph_s;
		                    var _y = (_node.y + graph_y) * graph_s;
		                    var _w = (_node.w) * graph_s;
		                    var _h = (_node.h + _node.showMeta() * 16) * graph_s;
	                    }
	                    
	                    var _sel = _w && _h && rectangle_in_rectangle(_x, _y, _x + _w, _y + _h, nodes_select_mx, nodes_select_my, mx, my);
	                    if(_sel) array_push(box_selecting, _node);
	                }
	                
	                for( var i = 0, n = array_length(nodes_list); i < n; i++ ) { //select inline parent
	                    var _node = nodes_list[i];
	                	if(!is(_node, Node_Collection_Inline)) continue;
	                	
	                	if(array_contains_ext(box_selecting, _node.nodes, true))
	                		array_push_unique(box_selecting, _node);
	                }
	                
	                nodes_selecting = [];
	                nodes_selecting = array_append(nodes_selecting, drag_box_selecting);
	                nodes_selecting = array_append(nodes_selecting, box_selecting);
	                
	                nodes_selecting = array_unique(nodes_selecting);
	            }
	        
	            if(mouse_lrelease())
	                nodes_select_drag = 0;
	        }
	        
	        drawSelectorFade();
        #endregion
        
        if(nodes_junction_d != noone) {
            var shx = nodes_junction_dx + (mx - nodes_select_mx) / graph_s;
            var shy = nodes_junction_dy + (my - nodes_select_my) / graph_s;
            
            shx = value_snap(shx, key_mod_press(KCONTROL)? 1 : 4);
            shy = value_snap(shy, key_mod_press(KCONTROL)? 1 : 4);
            
            nodes_junction_d.draw_line_shift_x = shx;
            nodes_junction_d.draw_line_shift_y = shy;
            
            if(mouse_lrelease())
                nodes_junction_d = noone;
        }
        
        if(mouse_on_graph && !node_bg_hovering && mouse_lpress(_focus) && !graph_dragging_key && !graph_zooming_key) {
            if(is(junction_hovering, NodeValue) && junction_hovering.draw_line_shift_hover) {
                nodes_select_mx   = mx;
                nodes_select_my   = my;
                nodes_junction_d  = junction_hovering;
                nodes_junction_dx = junction_hovering.draw_line_shift_x;
                nodes_junction_dy = junction_hovering.draw_line_shift_y;
                
                recordAction(ACTION_TYPE.var_modify, junction_hovering, [ junction_hovering.draw_line_shift_x, "draw_line_shift_x", "junction anchor x position" ]);
        		recordAction(ACTION_TYPE.var_modify, junction_hovering, [ junction_hovering.draw_line_shift_y, "draw_line_shift_y", "junction anchor y position" ]);
        		
            // } else if(array_empty(nodes_selecting) && !value_focus && !drag_locking) {
            } else if(node_hovering == noone && !value_focus && !drag_locking) {
            	if(frame_hovering == noone)
                	nodes_select_drag  = 1;
                else
                	nodes_select_drag  = DOUBLE_CLICK? 0 : 1;
                
                nodes_select_frame = frame_hovering == noone;
                drag_box_selecting = array_clone(nodes_selecting, 1);
                
                nodes_select_mx = mx;
                nodes_select_my = my;
            }
            drag_locking = false;
        }
        
    }  ////- Draw node
    
    function connectDraggingValueTo(target) {
        var _connect = [ 0, noone, noone ];
        if(array_length(value_draggings) == 1) {
        	value_dragging  = value_draggings[0];
        	value_draggings = [];
        }
        
        if(is(PANEL_INSPECTOR, Panel_Inspector) && PANEL_INSPECTOR.attribute_hovering != noone) {
            PANEL_INSPECTOR.attribute_hovering(value_dragging);
            
        } else if(target != noone && target != value_dragging) {
            
            if(target.connect_type == value_dragging.connect_type) {
                
                if(value_dragging.connect_type == CONNECT_TYPE.input) {
                    if(target.value_from) {
                        value_dragging.setFrom(target.value_from);
                        target.removeFrom();
                    }
                    
                } else if(value_dragging.connect_type == CONNECT_TYPE.output) {
                    var _tos = target.getJunctionTo();
                    
                    for (var i = 0, n = array_length(_tos); i < n; i++)
                        _tos[i].setFrom(value_dragging);
                }
                
            } else {
                var _addInput = target.value_from == noone && target.connect_type == CONNECT_TYPE.input && target.node.auto_input;
                
                if(value_dragging.connect_type == CONNECT_TYPE.input) {
                    if(array_empty(value_draggings))
                        _connect = [ value_dragging.setFrom(target), value_dragging, target ];
                    
                    else {
                        for( var i = 0, n = array_length(value_draggings); i < n; i++ )
                            value_draggings[i].setFrom(target);
                    }
                   
                } else if(_addInput && !array_empty(value_draggings)) {
                    for( var i = 0, n = array_length(value_draggings); i < n; i++ )
                        target.node.addInput(value_draggings[i]);
                        
                } else {
                    if(value_drag_from && target.value_from && value_drag_from.node == target.node)
                        value_drag_from.setFrom(target.value_from);
                    
                    if(array_empty(value_draggings))
                        _connect = [ target.setFrom(value_dragging), target, value_dragging ];
                    
                    else {
                        var _node = target.node;
                        var _iArr = _node.inputDisplayList;
                        var _indx = array_find(_iArr, target);
                        
                        for( var i = 0, n = array_length(value_draggings); i < n; i++ ) {
                        	if(_indx < 0 || _indx >= array_length(_iArr)) break;
                        	_iArr[_indx++].setFrom(value_draggings[i]);
                        }
                    }
                }
            }
            
        } else {
            if(value_dragging.connect_type == CONNECT_TYPE.input)
                value_dragging.removeFrom();
            value_dragging.node.triggerRender();
            
            if(value_focus != value_dragging) {
                var ctx   = is(frame_hovering, Node_Collection_Inline)? frame_hovering : getCurrentContext();
                var inCtx = value_dragging.node.inline_context;
                
                if(inCtx && inCtx.junctionIsInside(value_dragging)) {
                	addKeyOverlay("Connecting (inline)", [[ "Alt", "Connect to outside" ]]);
                	
					if(!key_mod_press(ALT)) ctx = inCtx;
                }
                
                callAddDialog(ctx, value_dragging);
                add_node_draw_junc = value_dragging;
                add_node_draw_x    = mouse_grid_x;
                add_node_draw_y    = mouse_grid_y;
            }
        }
        
        var _node     = value_dragging.node;
        var _loopable = !is(_node, Node_Pin) && _connect[1] != noone && _connect[2] != noone && 
                             _connect[1].node.loopable && _connect[2].node.loopable;
        
        if(_connect[0] == -7 && _loopable) {
            var menu = [
                menuItem("Feedback", function(d) /*=>*/ { 
                    var _n = nodeBuild("Node_Feedback_Inline", 0, 0);
                        _n.skipDefault().connectJunctions(d.junc_in, d.junc_out);
                }, THEME.feedback_24, noone, noone, { junc_in : _connect[1], junc_out : _connect[2] }),
                
                menuItem("Loop", function(d) /*=>*/ {
                    var _n = nodeBuild("Node_Iterate_Inline", 0, 0);
                        _n.skipDefault().connectJunctions(d.junc_in, d.junc_out);
                }, THEME.loop_24, noone, noone, { junc_in : _connect[1], junc_out : _connect[2] }),
            ];
            
            menuCall("", menu);
        }
        
        value_dragging        = noone;
        connection_draw_mouse = noone;
    }
    
    function draggingValue() {
        if(!value_dragging.node.active) { 
            value_dragging  = noone; 
            value_draggings = [];
            return; 
        }
        
        addKeyOverlay("Connecting", [[ "Ctrl", "Disable auto connect" ], [ "Shift", "Select multiple" ], [ "Double Shift", "Select all of same type" ]]);
								
        if(key_mod_double(SHIFT)) {
            var _n    = value_dragging.node;
        	var _type = value_dragging.type;
        	var _conn = value_dragging.connect_type;
        	
        	var _list = _conn == CONNECT_TYPE.input? _n.inputDisplayList : _n.outputDisplayList;
            
            array_push_unique(value_draggings, value_dragging);
            for (var i = 0, n = array_length(_list); i < n; i++) {
                var _j = _list[i];
                if(_j.type == _type) array_push_unique(value_draggings, _j);
            }
        	array_sort(value_draggings, function(a,b) /*=>*/ {return a.y-b.y});
        	
        } else {
        	if(key_mod_press(SHIFT)) {
	            array_push_unique(value_draggings, value_dragging);
	            var _typ = value_dragging.connect_type;
	            
	            if(value_focus && value_focus.connect_type == _typ && !array_exists(value_draggings, value_focus)) {
	                array_push(value_draggings, value_focus);
	                array_sort(value_draggings, function(a,b) /*=>*/ {return a.y-b.y});
	            }
	        }
	        
            var xx     = value_dragging.x;
            var yy     = value_dragging.y;
            var _mx    = mx;
            var _my    = my;
            var target = noone;
            
            if(value_focus && value_focus != value_dragging)
                target = value_focus;
                
            else if(!key_mod_press(KCONTROL) && node_hovering != noone) {
                if(value_dragging.connect_type == CONNECT_TYPE.input) {
                    target = node_hovering.getOutput(my, value_dragging);
                    if(target != noone) node_hovering.drawActive(1);
                        
                } else {
                    target = node_hovering.getInput(my, value_dragging, 0);
                    if(target != noone) node_hovering.drawActive(1);
                        
                }
            }
            
            var _mmx = target != noone? target.x : _mx;
            var _mmy = target != noone? target.y : _my;
            
            connection_draw_mouse  = [ _mmx, _mmy ];
            connection_draw_target = target;
            if(target) target.highlight_name = true;
			
            value_dragging.drawJunction(graph_s, value_dragging.x, value_dragging.y);
            if(target) {
            	target.ghost_hover = value_dragging;
            	target.drawJunction(graph_s, target.x, target.y);
            }
            
            var _inline_ctx = value_dragging.node.inline_context;
            
            if(_inline_ctx && !_inline_ctx.junctionIsInside(value_dragging))
                _inline_ctx = noone;
            
            if(_inline_ctx && !key_mod_press(SHIFT))
                _inline_ctx.addPoint(mouse_graph_x, mouse_graph_y);
            
            if(mouse_lrelease()) 
                connectDraggingValueTo(target);
                
        } 
        
        if(mouse_lrelease()) value_draggings = [];
    }
    
    function drawJunctionConnect() {
        var _focus = pFOCUS && !view_hovering;
        
        if(value_dragging) draggingValue();
		else node_drag_search = false;
        
        if(value_dragging == noone && value_focus && mouse_lpress(_focus) && !key_mod_press(ALT)) {
            value_dragging  = value_focus;
            value_draggings = [];
            value_drag_from = noone;
            
            if(key_mod_press(SHIFT) && value_focus.draw_group != undefined) {
            	value_draggings = [];
            	var _inpt = value_dragging.connect_type == CONNECT_TYPE.input;
            	var _list = _inpt? value_dragging.node.inputDisplayList : value_dragging.node.outputDisplayList;
            	
            	for( var i = 0, n = array_length(_list); i < n; i++ ) {
            		if(_list[i].draw_group == value_focus.draw_group)
            			array_push(value_draggings, _list[i]);
            	}
            }
            
            if(value_dragging.connect_type == CONNECT_TYPE.output) {
                if(key_mod_press(KCONTROL)) { // detach output
                    var _to = value_dragging.getJunctionTo();
                    
                    if(array_length(_to)) {
                        value_dragging  = _to[0];
                        value_draggings = array_create(array_length(_to));
                        
                        for( var i = 0, n = array_length(_to); i < n; i++ ) {
                            value_draggings[i] = _to[i];
                            _to[i].removeFrom();
                        }
                    }
                } else if(array_exists(nodes_selecting_jun, value_dragging.node)) { // drag junction from a selecting node.
                    var _jlist = ds_priority_create();
                    
                    for( var i = 0, n = array_length(nodes_selecting_jun); i < n; i++ ) {
                        var _node = nodes_selecting_jun[i];
                        
                        if(_node == value_focus.node) {
                            ds_priority_add(_jlist, value_focus, value_focus.y);
                            
                        } else if(value_dragging.tags == VALUE_TAG.none) {
                            for( var j = 0, m = array_length(_node.outputs); j < m; j++ ) {
                                var _junction = _node.outputs[j];
                                if(!_junction.visible) continue;
                                if(value_bit(_junction.type) & value_bit(value_dragging.type) == 0) continue;
                            
                                ds_priority_add(_jlist, _junction, _junction.y);
                                break;
                            }
                            
                        } else if(value_dragging.tags == VALUE_TAG.matadata) {
                        	for( var j = 0, m = array_length(_node.junc_meta); j < m; j++ ) {
                                var _junction = _node.junc_meta[j];
                                if(!_junction.visible) continue;
                                if(value_bit(_junction.type) & value_bit(value_dragging.type) == 0) continue;
                            	
                                ds_priority_add(_jlist, _junction, _junction.y);
                                break;
                            }
                            
                        } else if(value_dragging.tags == VALUE_TAG.updateInTrigger) {
                        	var _junction = _node.updatedInTrigger;
                            if(_junction.visible) ds_priority_add(_jlist, _junction, _junction.y);
                            
                        } else if(value_dragging.tags == VALUE_TAG.updateOutTrigger) {
                        	var _junction = _node.updatedOutTrigger;
                            if(_junction.visible) ds_priority_add(_jlist, _junction, _junction.y);
                        }
                    }
                    
                    while(!ds_priority_empty(_jlist))
                        array_push(value_draggings, ds_priority_delete_min(_jlist));
                    
                    ds_priority_destroy(_jlist);
                }
            } 
            
            if(value_dragging.connect_type == CONNECT_TYPE.input) {
                if(key_mod_press(KCONTROL) && value_dragging.value_from) {
                    value_drag_from = value_dragging;
                    
                    var fr = value_dragging.value_from;
                    value_dragging.removeFrom();
                    value_dragging = fr;
                }
            }
        }
        
        nodes_selecting_jun = array_clone(nodes_selecting, 1);
        
    }
    
    function callAddDialog(ctx = getCurrentContext(), conn = junction_hovering) { 
    	var dx  = mouse_mx + 8;
    	var dy  = mouse_my + 8;
        var dia = instance_create_depth(dx, dy, 0, o_dialog_add_node, { context: ctx });
        if(dia == undefined) return undefined;
        
        dia.resetPosition();
        setFocus(dia.id);
        
        connect_related = noone;
        
        if(pFOCUS) {
	        with(dia) {
	            junction_called   = conn;
	            
	            resetPosition();
	            alarm[0] = 1;
	        }
	        
	        if(is(conn, NodeValue)) {
	        	var _rel = nodeReleatedQuery("connectFrom", conn.type);
	        	connect_related = conn;
	        	
	        	var menu = [];
	        	for( var i = 0, n = array_length(_rel); i < n; i++ ) {
	        		var _r = _rel[i]
	        		var _k = $"graph_add_{_r}";
	        		if(!has(MENU_ITEMS, _k)) continue;
	        		
	        		var _orig = MENU_ITEMS[$ _k];
	        		var _item = new MenuItem(_orig.name, function(n) /*=>*/ {
	        			var _newNode = createNodeHotkey(n.node);
	        			if(!is(_newNode, Node)) return;
	        			
	        			var _junc = n.junc;
	        			if(_junc.connect_type == CONNECT_TYPE.input) {
	        				var _targ = _newNode.getOutput(0, _junc);
	        				if(_targ) _junc.setFrom(_targ);
	        				
	        			} else if(_junc.connect_type == CONNECT_TYPE.output) {
	        				var _targ = _newNode.getInput(0, _junc);
	        				if(_targ) _targ.setFrom(_junc);
	        			}
	        			
	        		}, _orig.spr).setParam({
	        			node: _r, 
	        			junc: conn, 
	        		});
	        		
	        		array_push(menu, _item);
	        	}
	        	
	        	if(instance_exists(o_dialog_add_node) && array_length(menu)) {
	        		var ax = o_dialog_add_node.dialog_x - ui(THEME_VALUE.dialog_addnode_offset);
	        		var ay = o_dialog_add_node.dialog_y;
	        		
		        	var _menu = menuCall("graph_connection_releated", menu, ax, ay, fa_right );
		        	if(_menu && ax - _menu.dialog_w < 0) instance_destroy(_menu);
	        	}
	        	
	            setFocus(dia);
	        }
	        
        }
        
        return dia;
    } 
    
    function callReplaceDialog(ctx = getCurrentContext()) { 
    	var _target = array_safe_get(nodes_selecting, 0, noone);
    	if(!is(_target, Node)) return;
    	
    	var _dia = dialogCall(o_dialog_add_node, mouse_mx + 8, mouse_my + 8, { context: ctx });
        with(_dia) {    
            node_target_x = _target.x;
            node_target_y = _target.y;
            node_replace  = _target;
            
            resetPosition();
            alarm[0] = 1;
        }
        
        return _dia;
    }
    
    function drawContext() { //
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
        draw_set_text(f_p2, fa_left, fa_center);
        var xx  = pd, tt;
        var bh  = toolbar_height - ui(8);
        var tbh = h - toolbar_height / 2 - pd;
        var cnt = noone;
        
    	var tx  = pd;
        var ty  = h - toolbar_height - pd;
        var ttw = 0;
        var tth = toolbar_height;
        
        xx  += ui(10);
        ttw += ui(10);
        
        if(!mrg) {
        	draw_sprite_stretched_ext(THEME.toolbar, 0, tx, ty, context_area_w.value, tth, c_white, 1);
        	if(pHOVER && point_in_rectangle(mx, my, tx, ty, tx + context_area_w.value, ty + tth))
	            mouse_on_graph = false;
        }
        
        for(var i = hasGlobal? -1 : 0, n = array_length(node_context); i < n; i++) {
            if(i == -1) {
            	cnt = noone;
                tt  = __txt("Global");
                
            } else {
                cnt = node_context[i];
                tt  = cnt.getDisplayName();
            }
            
            tw   = string_width(tt);
            ttw += tw + ui(4);
            
            if(i < n - 1) {
                if(buttonInstant(THEME.button_hide_fill, xx - ui(6), tbh - bh / 2, tw + ui(12), bh, [mx, my], pHOVER, pFOCUS) == 2) {
                    node_hover      = noone;
                    nodes_selecting = [];
                    PANEL_PREVIEW.resetNodePreview();
                    
                    var _ctx = node_context[i + 1];
                    var _nodeFocus = _ctx;
                    
                    if(i == -1) 
                        resetContext();
                    else {
                        array_resize(node_context, i + 1);
                        nodes_list = node_context[i].getNodeList();
                    }
                    
                    nodes_selecting = [ _nodeFocus ];
                    toCenterNode(nodes_selecting, false);
                    setContextFrame(true, _ctx);
                    break;
                }
                
                draw_sprite_ui_uniform(THEME.arrow, 0, xx + tw + ui(12), tbh + ui(1), .75, COLORS._main_icon);
            }
            
            var _aa = i < n - 1? 0.33 : 1;
            draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text, _aa);
            draw_text_add(xx, tbh, tt);
            draw_set_alpha(1);
            xx += tw + ui(4);
            
            if(is(cnt, Node_Collection) && cnt.show_instance) {
            	draw_set_text(f_p2b, fa_left, fa_center, COLORS._main_text_accent);
            	tt = "[" + __txt("node_instance_base_marker", "base") + "]";
            	tw = string_width(tt);
            	
            	draw_text_add(xx, tbh, tt);
            	xx  += tw + ui(4);
            	ttw += tw + ui(4);
            }
            
            xx  += ui(20);
            ttw += ui(20);
        }
        
        ttw = ttw - ui(20) + ui(6);
        context_area_w.goto(ttw);
        
        return xx;
    } 
    
    function drawContextFrame() { 
        if(!context_framing) return;
        context_frame_progress = lerp_float(context_frame_progress, 1, 8);
        if(context_frame_progress == 1) 
            context_framing = false;
        
        var _fr_x0 = 0; 
        var _fr_y0 = 0;
        var _fr_x1 = w;
        var _fr_y1 = h - toolbar_height;
        
        var _to_x0 = context_frame_sx;
        var _to_y0 = context_frame_sy;
        var _to_x1 = context_frame_ex;
        var _to_y1 = context_frame_ey;
        
        var prog = context_frame_direct? context_frame_progress : 1 - context_frame_progress;
        var frm_x0 = lerp(_fr_x0, _to_x0, prog);
        var frm_y0 = lerp(_fr_y0, _to_y0, prog);
        var frm_x1 = lerp(_fr_x1, _to_x1, prog);
        var frm_y1 = lerp(_fr_y1, _to_y1, prog);
        
        draw_set_color(COLORS._main_accent);
        draw_set_alpha(0.8);
        draw_roundrect_ext(frm_x0, frm_y0, frm_x1, frm_y1, THEME_VALUE.panel_corner_radius, THEME_VALUE.panel_corner_radius, true);
        draw_set_alpha(1);
    } 
    
    function drawToolBar() { //
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
    	var tx = pd;
        var ty = h - toolbar_height - pd;
        var tw = w - pd * 2;
        var th = toolbar_height;
        
        var scs = gpu_get_scissor();
        
        if(mrg) {
        	draw_sprite_stretched_ext(THEME.toolbar, 0, tx, ty, tw, th, c_white, 1);
        	var cont_x = drawContext();
        	
	        if(pHOVER && point_in_rectangle(mx, my, tx, ty, tx + tw, ty + th))
	            mouse_on_graph = false;
	        
	        gpu_set_scissor(cont_x, ty, w - cont_x, th);
	        
        } else {
        	var cont_x = drawContext();
        	
        	draw_sprite_stretched_ext(THEME.toolbar, 0, tx + tw - toolbar_area_w.value, ty, toolbar_area_w.value, th, c_white, 1);
	        if(pHOVER && point_in_rectangle(mx, my, tx + tw - toolbar_area_w.value, ty, tx + tw, ty + th))
	            mouse_on_graph = false;
	        
	        gpu_set_scissor(tx + tw - toolbar_area_w.value, ty, toolbar_area_w.value, th);
        }
        
        var bs  = toolbar_height - ui(8);
        var bsc = 1;
        var tbx = w - ui(4) - bs - pd;
        var tby = ty + th / 2;
        var _m  = [ mx, my ];
        
        var _spFrm = THEME_VALUE.panel_separation_type == "frame";
        var _lh    = toolbar_height / 2 - ui(8);
        
        var hov = pHOVER && point_in_rectangle(mx, my, cont_x, ty, w, h);
        var foc = pFOCUS;
        
        var tbs = "graph_toolbars_general";
        var tbb = menuItems_gen(tbs);
        var ttw = 0;
        
        for( var i = 0, n = array_length(tbb); i < n; i++ ) {
        	var _menu = tbb[i];
			if(_menu == -1) {
				draw_set_color(COLORS.panel_separator);
				if(_spFrm) draw_line_width(tbx + bs - ui(2), tby - _lh, tbx + bs - ui(2), tby + _lh, ui(1));
				else       draw_line(tbx + bs - ui(2), ty, tbx + bs - ui(2), ty + th);
				
				tbx -= ui(6);
				ttw += ui(6);
				continue;
			} 
			
			var bx = tbx;
            var by = tby - bs / 2;
            
			_menu.draw(bx, by, bs, bs, _m, hov, foc, tbs);
			tbx -= bs + ui(2);
			ttw += bs + ui(2);
			
			if(mrg && i == n - 1) {
				draw_set_color(COLORS.panel_separator);
				if(_spFrm) draw_line_width(tbx + bs - ui(2), tby - _lh, tbx + bs - ui(2), tby + _lh, ui(1));
				else       draw_line(tbx + bs - ui(2), ty, tbx + bs - ui(2), ty + th);
			}
        }
        
        tbx -= ui(6);
        ttw += ui(6);
        toolbar_area_w.goto(ttw);
        gpu_set_scissor(scs);
        
        if(hk_editing != noone) { 
			if(key_press(vk_enter)) hk_editing = noone;
			else hotkey_editing(hk_editing);
			
			if(key_press(vk_escape)) hk_editing = noone;
		}
    } 
    
    function drawTopbar() { 
    	if(!project.graphDisplay.show_topbar) return;
    	
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
    	var _spFrm = THEME_VALUE.panel_separation_type == "frame";
    	var _m = [mx,my];
    	
    	var tx  = pd;
        var ty  = pd;
        var tw  = w - pd * 2;
        var th  = topbar_height;
        var _lh = topbar_height / 2 - ui(8);
        
        if(mrg) {
	    	draw_sprite_stretched_ext(THEME.toolbar, 1, tx, ty, tw, th, c_white, 1);
			if(pHOVER && point_in_rectangle(mx, my, tx, ty, tx + tw, ty + th))
				mouse_on_graph = false;
				
        } 
        
    	////- =Global settings
    	
    	var rightW = 0;
    	
    	if(hasGlobal) {
    		if(!mrg) {
				draw_sprite_stretched_ext(THEME.toolbar, 1, tx + tw - topbar_sett_w.value, ty, topbar_sett_w.value, th, c_white, 1);
				if(pHOVER && point_in_rectangle(mx, my, tx + tw - topbar_sett_w.value, ty, tx + tw, ty + th))
					mouse_on_graph = false;
	        }
	    	
	    	var pad = ui(6);
	    	var ttw = 0;
	    	
	    	var wdw = ui(128);
	    	var wdh = th - pad * 2 + ui(1);
	    	
	    	var wdx = tx + tw - pad - wdw;
	    	var wdy = pad + pd;
	    	
	    	var bb  = THEME.button_hide_fill;
	    	var val = PROJECT.attributes.surface_dimension;
	    	topbar_widget_dim.setFocusHover(pFOCUS, pHOVER);
	    	topbar_widget_dim.drawParam(new widgetParam(wdx, wdy, wdw, wdh, val, _m, x, y).setFont(f_p3));
	    	ttw += wdw + pad;
	    	
	    	var pad = topbar_padding;
	    	var wdy = pad + pd;
	    	var bs  = th - pad * 2 + ui(1);
	    	
	    	for( var i = 0, n = array_length(topbar_buttons); i < n; i++ ) {
	    		var but = topbar_buttons[i];
	    		var spr = but[0];
	    		var tip = but[1];
	    		var ind = but[2]();
	    		var fn  = but[3];
	    		
	    		tip.index = ind;
	    		wdx -= bs + ui(2);
	    		ttw += bs + ui(2);
	    		
	    		if(buttonInstant_Pad(bb, wdx, wdy, bs, bs, _m, pHOVER, pFOCUS, tip, spr, ind, COLORS._main_icon, 1, ui(8)) == 2)
	    			fn();
	    	}
	    	
	    	tw   = wdx - ui(4);
	    	ttw += ui(4);
	    	
	    	rightW = ttw;
	    	topbar_sett_w.goto(ttw);
    	}
    	
    	if(mrg) {
	    	draw_set_color(COLORS.panel_separator);
			if(_spFrm) draw_line_width(tw, ty + th / 2 - _lh, tw, ty + th / 2 + _lh, ui(1));
			else       draw_line(tw, ty, tw, ty + th);
    	}
		
    	////- =Nodes bar
    	
    	var scis = gpu_get_scissor();
    	gpu_set_scissor(tx, ty, topbar_node_w.value, th);
    	
    	var _side_m = menuItems_gen("graph_topbar_menu");
    	var _pad = topbar_padding;
		var _mus = th - _pad * 2;
		var _mux = top_scroll + _pad + pd;
		var _muy = ty + _pad;
		
		var hover = pHOVER && point_in_rectangle(mx, my, tx, ty, tx + tw, ty + th);
		var _ww   = ui(16);
		var _cc   = [COLORS._main_icon, c_white];
		
		if(!mrg) {
			draw_sprite_stretched_ext(THEME.toolbar, 1, tx, ty, topbar_node_w.value, th, c_white, 1);
			if(pHOVER && point_in_rectangle(mx, my, tx, ty, tx + topbar_node_w.value, ty + th))
				mouse_on_graph = false;
        }
    	
		for( var i = 0, n = array_length(_side_m); i < n; i++ ) {
			var _menu = _side_m[i];
			if(_menu == -1) {
				draw_set_color(COLORS.panel_separator);
				if(_spFrm) draw_line_width(_mux + ui(1), ty + th / 2 - _lh, _mux + ui(1), ty + th / 2 + _lh, ui(1));
				else       draw_line(_mux + ui(1), ty, _mux + ui(1), ty + th);
				
				_mux += ui(6);
				_ww  += ui(6);
				continue;
			} 
			
			var _name = _menu.name;
			var _spr  = _menu.getSpr();
			if(!sprite_exists(_spr)) _spr = THEME.pxc_hub;
			
			var b = buttonInstant_Pad(THEME.button_hide_fill, _mux, _muy, _mus, _mus, _m, hover, pFOCUS, _name, _spr, 0, _cc, 1, ui(6));
			if(b == 2) {
				global.FUNCTION_CALL_EVENT.type = "button";
				var _res = _menu.toggleFunction();
				if(is(_res, Node)) selectDragNode(_res, true);
			}
			
			if(_menu.isShelf) draw_sprite_ui_uniform(THEME.menu_shelf, 0, _mux+_mus-ui(3), _muy+_mus-ui(3), 1, COLORS._main_icon, .75 + b * .25);
			
			_mux += _mus + ui(2);
			_ww  += _mus + ui(2);
		}
		
		var topW = clamp(_ww - ui(8), 0, w - pd * 3 - rightW);
		topbar_node_w.goto(topW);
		gpu_set_scissor(scis);
		
		top_scroll_max = max(_ww - tw + ui(16), 0);
		top_scroll = lerp_float(top_scroll, top_scroll_to, 5);
		
		if(pHOVER && point_in_rectangle(mx, my, tx, ty, tx + tw, ty + th)) {
			top_scroll_to = top_scroll_to + MOUSE_WHEEL * (_mus + ui(2));
			top_scroll_to = clamp(top_scroll_to, -top_scroll_max, 0);
			
			if(mouse_rpress(pFOCUS)) menuCallGen("graph_topbar_context_menu");
		}
    }
    
    function drawMinimap() { //
        if(!minimap_show) return;
        
        var pd  = THEME_VALUE.panel_toolbar_padding;
        var mrg = THEME_VALUE.panel_toolbar_merge;
        
        var mx1 = w - ui(8);
        var my1 = h - (pd + toolbar_height) - ui(8);
        var mx0 = mx1 - minimap_w;
        var my0 = my1 - minimap_h;
        
        minimap_w = min(minimap_w, w - ui(16));
        minimap_h = min(minimap_h, h - ui(16) - toolbar_height);
        
        var mini_hover = false;
        if(pHOVER && point_in_rectangle(mx, my, mx0, my0, mx1, my1)) {
            mouse_on_graph = false;
            mini_hover     = true;
        }
        
        var hover = mini_hover && !point_in_rectangle(mx, my, mx0, my0, mx0 + ui(16), my0 + ui(16)) && !minimap_dragging;
        
        if(!is_surface(minimap_surface) || surface_get_width_safe(minimap_surface) != minimap_w || surface_get_height_safe(minimap_surface) != minimap_h) {
            minimap_surface = surface_create_valid(minimap_w, minimap_h);
        }
        
        surface_set_target(minimap_surface);
        DRAW_CLEAR
    	draw_sprite_stretched_ext(THEME.ui_panel, 0, 0, 0, minimap_w, minimap_h, COLORS.panel_bg_clear_inner, .75 + .25 * hover);
    	
        if(!array_empty(nodes_list)) {
            var minx =  99999;
            var maxx = -99999;
            var miny =  99999;
            var maxy = -99999;
            
            for(var i = 0; i < array_length(nodes_list); i++) {
                var _node = nodes_list[i];
                minx = min(_node.x - 32, minx);
                maxx = max(_node.x + _node.w + 32, maxx);
                
                miny = min(_node.y - 32, miny);
                maxy = max(_node.y + _node.h + 32, maxy);
            }
            
            var cx  = (minx + maxx) / 2;
            var cy  = (miny + maxy) / 2;
            var spw = maxx - minx;
            var sph = maxy - miny;
            var ss  = min(minimap_w / spw, minimap_h / sph);
            
            for(var i = 0; i < array_length(nodes_list); i++) {
                var _node = nodes_list[i];
                
                var nx = minimap_w / 2 + (_node.x - cx) * ss;
                var ny = minimap_h / 2 + (_node.y - cy) * ss;
                var nw = _node.w * ss;
                var nh = _node.h * ss;
                
                draw_set_color(_node.getColor());
                draw_set_alpha(0.2 + 0.8 * (!is(_node, Node_Frame)));
                draw_rectangle(nx, ny, nx + nw, ny + nh, false);
                draw_set_alpha(1);
            }
            
            var gx = minimap_w / 2 - (graph_x + cx) * ss;
            var gy = minimap_h / 2 - (graph_y + cy) * ss;
            var gw = w / graph_s * ss;
            var gh = h / graph_s * ss;
            
            draw_sprite_stretched_ext(THEME.ui_panel, 1, gx, gy, gw, gh, COLORS._main_icon_light, 1);
		    
            if(minimap_panning) {
                graph_x = -((mx - mx0 - gw / 2) - minimap_w / 2) / ss - cx;
                graph_y = -((my - my0 - gh / 2) - minimap_h / 2) / ss - cy;
                
                graph_x = round(graph_x);
                graph_y = round(graph_y);
                
                if(mouse_lrelease())
                    minimap_panning = false;
            }
            
            if(mouse_lclick(hover))
                minimap_panning = true;
        }
        
        BLEND_MULTIPLY
        draw_sprite_stretched_ext(THEME.ui_panel, 0, 0, 0, minimap_w, minimap_h, c_white, 1);
        BLEND_NORMAL
        
        surface_reset_target();
        
        draw_surface_ext_safe(minimap_surface, mx0, my0, 1, 1, 0, c_white, .75 + .25 * hover);
        draw_sprite_stretched_add(THEME.ui_panel, 1, mx0, my0, minimap_w, minimap_h, COLORS.panel_graph_minimap_outline, .5);
        
        if(minimap_dragging) {
            mouse_on_graph = false;
            var sw = minimap_drag_sx + minimap_drag_mx - mx;
            var sh = minimap_drag_sy + minimap_drag_my - my;
            
            minimap_w = max(ui(64), sw);
            minimap_h = max(ui(64), sh);
            
            if(mouse_lrelease())
                minimap_dragging = false;
        }
        
        if(pHOVER && point_in_rectangle(mx, my, mx0, my0, mx0 + ui(16), my0 + ui(16))) {
            draw_sprite_ui(THEME.node_resize, 0, mx0 + ui(4), my0 + ui(4), 0.5, 0.5, 180, c_white, 0.75);
            if(mouse_lpress(pFOCUS)) {
                minimap_dragging = true;
                minimap_drag_sx = minimap_w;
                minimap_drag_sy = minimap_h;
                minimap_drag_mx = mx;
                minimap_drag_my = my;
            }
        } else 
            draw_sprite_ui(THEME.node_resize, 0, mx0 + ui(4), my0 + ui(4), 0.5, 0.5, 180, c_white, 0.3);
    } 
    
    function drawSearch() {
        if(!is_searching) return;
        
        var tw = ui(200);
        var th = line_get_height(f_p2, 6);
        
        var pd = ui(6);
        var ww = tw + pd * 2 + (ui(4) + ui(24)) * 3;
        var hh = th + pd * 2;
        
        var x1 = w - ui(8);
        var x0 = x1 - ww;
        
        var y0 = ui(8);
        var y1 = y0 + hh;
        
        draw_sprite_stretched(    THEME.ui_panel_bg, 3, x0, y0, ww, hh);
        // draw_sprite_stretched_add(THEME.ui_panel, 1, x0, y0, ww, hh, c_white, 0.1);
        draw_sprite_stretched(    THEME.button_hide_fill, 1, x0 + pd, y0 + pd, tw, th);
        
        tb_search.font = f_p2;
        tb_search.setFocusHover(pFOCUS, pHOVER);
        tb_search.draw(x0 + pd, y0 + pd, tw, th, search_string, [ mx, my ]);
        
        var bs = ui(24);
        var bx = x1 - bs - pd;
        var by = y0 + pd;
        if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, [ mx, my ], pHOVER, pFOCUS, "", THEME.cross_16) == 2
        || keyboard_check_pressed(vk_escape)
        || KEYBOARD_ENTER)
            is_searching = false;
        
        bx -= bs + ui(4);
        if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, [ mx, my ], pHOVER, pFOCUS, "", THEME.arrow_wire_16, 0) == 2) {
            if(!array_empty(search_result)) {
                search_index    = safe_mod(search_index + 1, array_length(search_result));
                nodes_selecting = [ search_result[search_index] ];
                toCenterNode(nodes_selecting);
            }
        }
        
        bx -= bs + ui(4);
        if(buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, [ mx, my ], pHOVER, pFOCUS, "", THEME.arrow_wire_16, 2) == 2) {
            if(!array_empty(search_result)) {
                search_index    = safe_mod(search_index - 1 + array_length(search_result), array_length(search_result));
                nodes_selecting = [ search_result[search_index] ];
                toCenterNode(nodes_selecting);
            }
        }
        
        if(point_in_rectangle(mx, my, x0, y0, x1, y1))
            mouse_on_graph = false;
    }
    
    function drawSlideShow() {
        if(!project.useSlideShow) return;
        
        var amo = project.slideShow_amount;
        var ind = project.slideShow_index;
        var cur = project.slideShow_current;
        
        var pd  = THEME_VALUE.panel_toolbar_padding;
        var mrg = THEME_VALUE.panel_toolbar_merge;
        
        var toolL = w - pd - toolbar_area_w.value;
        
        var _sl_w = (amo - 1) * ui(16) + ui(16 * 2);
        var _sl_h = ui(32);
        
        var _sl_x = w / 2 - _sl_w / 2;
        var _ss_x = _sl_x;
        
        if(cur != noone && cur.slide_title != "") {
            draw_set_text(f_p2, fa_center, fa_top, COLORS._main_icon_light);
            var _txtw = string_width(cur.slide_title) + ui(32);
            _sl_w = max(_sl_w, _txtw);
            _sl_h = _sl_h + ui(8 + 12);
        }
        
        slider_width = slider_width == 0? _sl_w : lerp_float(slider_width, _sl_w, 10);
        var _sl_x = w / 2 - slider_width / 2;
        var _sl_y = h - _sl_h - pd - mrg * (toolbar_height + pd);
        if(toolL < _ss_x + slider_width + pd) _sl_y -= toolbar_height; 
        
        var _ss_y = _sl_y + _sl_h - ui(16);
        
        var _dpd = 12;
        draw_sprite_stretched_ext( THEME.panel_slideshow, 0, _sl_x, _sl_y, slider_width, _sl_h );
        
        if(cur != noone) draw_text_add(round(w / 2), round(_sl_y + ui(8)), cur.slide_title);
        
        var _hv = false;
        var _sn = ui(8);
        
        for(var i = 0; i < amo; i++) {
            var _sx = _ss_x + ui(16) + i * ui(16);
            var _sy = _ss_y;
            
            var cc = i == ind? COLORS._main_accent : COLORS._main_icon;
            var aa = i == ind? 1 : .5;
            var ss = i == ind? 1 : .8;
            
            var slid = struct_try_get(project.slideShow, project.slideShow_keys[i], noone);
            
            if(pHOVER && point_in_rectangle(mx, my, _sx - _sn, _sy - _sn, _sx + _sn, _sy + _sn)) {
                if(slid) setTOOLTIP(slid.slide_title);
                _hv = true;
                aa  = 1;
                
                if(mouse_lpress(pFOCUS)) {
                	PREFERENCES.tutorial_mode = false;
                    setSlideShow(i);
                }
            }
            
            draw_sprite_ui(THEME.circle, 0, _sx, _sy, ss, ss, 0, cc, aa);
        }
        
        if(point_in_rectangle(mx, my, _sl_x, _sl_y, _sl_x + slider_width, _sl_y + _sl_h)) { 
            mouse_on_graph = false;
            
            if(pHOVER) draw_sprite_stretched_add( THEME.panel_slideshow, 1, _sl_x, _sl_y, slider_width, _sl_h, c_white, .3 );
        		
            if(pHOVER && !_hv) {
        		setTOOLTIP(new tooltipHotkey("Next Section", "Graph", "Slideshow Next"));
                
                if(mouse_lclick(pFOCUS)) {
                	draw_sprite_stretched_add( THEME.panel_slideshow, 0, _sl_x, _sl_y, slider_width, _sl_h, c_white, .2 );
                	draw_sprite_stretched_add( THEME.panel_slideshow, 1, _sl_x, _sl_y, slider_width, _sl_h, c_white, .3 );
                }
                
                if(mouse_lpress(pFOCUS)) {
                	PREFERENCES.tutorial_mode = false;
                    setSlideShow((ind + 1) % amo);
                }
            }
        }
        
        if(PREFERENCES.tutorial_mode) {
        	var pg = (500 - current_time % 500) / 500;
        	var pd = pg * 10;
        	var aa = .4 + pg * .6;
        	
        	draw_sprite_stretched_ext(THEME.ui_panel, 2, _sl_x-pd, _sl_y-pd, slider_width+pd*2, _sl_h+pd*2, COLORS._main_accent, aa);
        }
        
        var _dir = filename_name_only(filename_dir(project.path));
        if(_dir == "Getting started") {
        	var _spx1 = _sl_x - ui(8);
        	var _spx0 = _spx1 - ui(40);
        	
        	var _spy0 = _sl_y;
        	var _spy1 = _sl_y + _sl_h;
        	
        	var _spw = _spx1 - _spx0;
        	var _sph = _spy1 - _spy0;
        	
        	draw_sprite_stretched(THEME.ui_panel_bg, 3, _spx0, _spy0, _spw, _sph);
        	
        	if(point_in_rectangle(mx, my, _spx0, _spy0, _spx1, _spy1)) { 
	            mouse_on_graph = false;
	            
	            if(pHOVER && !_hv) {
	            	setTOOLTIP(__txt("Splash screen"));
	                draw_sprite_stretched_add(THEME.ui_panel_bg, 4, _spx0, _spy0, _spw, _sph, COLORS._main_icon, 0.05);
	                draw_sprite_stretched_add(THEME.ui_panel, 1, _spx0, _spy0, _spw, _sph, c_white, 0.1);
	                
	                if(mouse_lpress(pFOCUS)) 
	                    dialogCall(o_dialog_splash);
	            }
	        }
	        
	        draw_sprite_stretched_add( THEME.ui_panel, 1, _spx0, _spy0, _spw, _sph, COLORS._main_icon, .3 );
	        draw_sprite_ui(THEME.hamburger_s, 0, _spx0 + _spw / 2, _spy0 + _sph / 2, 1, 1, 0, COLORS._main_icon);
        }
    }
    
    function slideShow_next() { if(!project.useSlideShow) return; setSlideShow((project.slideShow_index + 1) % project.slideShow_amount);                            }
    function slideShow_prev() { if(!project.useSlideShow) return; setSlideShow((project.slideShow_index - 1 + project.slideShow_amount) % project.slideShow_amount); }
    
    function drawTooltipHints() {
    	if(!project.graphDisplay.show_tooltip) { tooltip_overlay = {}; return; }
		
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
        var _over = variable_struct_get_names(tooltip_overlay);
    	var _tx   = ui(16);
    	var _ty   = h - toolbar_height - ui(10) - pd * 2;
    	
    	var pd = ui(2);
    	
    	for( var j = 0, m = array_length(_over); j < m; j++ ) {
    		var _title = _over[j];
        	var _keys  = tooltip_overlay[$ _title];
        	
        	draw_set_text(f_p3, fa_left, fa_bottom, COLORS._main_text, .75);
			var _tw = 0;
			
			for( var i = 0, n = array_length(_keys); i < n; i++ ) 
				_tw = max(_tw, string_width(_keys[i][0]));
				
			var _ttx = _tx + _tw + ui(16);
			
			for( var i = array_length(_keys) - 1; i >= 0; i-- ) {
				var _key = _keys[i][0];
				var keyw = string_width(_key);
				var keyh = string_height(_key);
				
				// draw_sprite_stretched_ext(THEME.box_r2, 0, _tx - pd, _ty - keyh, keyw + pd*2, keyh, COLORS._main_icon_dark);
				
				draw_set_font(f_p3);
				draw_set_color(COLORS._main_text_inner);
				draw_text_add(_tx, _ty, _key);
				
				draw_set_font(f_p3);
				draw_set_color(COLORS._main_text);
				draw_text_add(_ttx, _ty, _keys[i][1]);
				
				_ty -= line_get_height();
			}
			
			_ty -= ui(4);
			draw_set_text(f_p2b, fa_left, fa_bottom, COLORS._main_text, .75);
			draw_text_add(_tx, _ty, _title);
			
			_ty -= line_get_height() + ui(8);
    	}
    	
    	if(getFocusNode() != noone) {
    		var _list = HOTKEYS[$ FOCUS_STR];
    		var _node = ALL_NODES[$ FOCUS_STR];
    		
    		draw_set_text(f_p3, fa_left, fa_bottom, COLORS._main_text, .75);
			var _tw = 0;
			for( var i = 0, n = array_length(_list); i < n; i++ ) 
				_tw = max(_tw, string_width(_list[i].getKeyName()));
    		
			var _ttx = _tx + _tw + ui(16);
			
    		for(var i = array_length(_list) - 1; i >= 0; i--) {
				var hotkey = _list[i];
				var _title = hotkey.name;
				var _key   = hotkey.getKeyName();
				
				var keyw = string_width(_key);
				var keyh = string_height(_key);
				
				draw_set_font(f_p3);
				draw_set_color(COLORS._main_text_inner);
				draw_text_add(_tx, _ty, _key);
				
				draw_set_font(f_p3);
				var _ttxx = _ttx;
				if(string_pos(">", _title)) {
    				var _sp = string_split(_title, ">");
    				
	    			draw_set_color(COLORS._main_text);
	    			draw_text_add(_ttxx, _ty, _sp[1]);
	    			_ttxx += string_width(_sp[1]) + ui(4);
	    			
	    			draw_set_color(COLORS._main_text_inner);
    				draw_text_add(_ttxx, _ty, _sp[0]);
    				_ttxx += string_width(_sp[0]) + ui(4);
    				
    			} else {
	    			draw_set_color(COLORS._main_text);
	    			draw_text_add(_ttxx, _ty, _title);
	    			_ttxx += string_width(_title) + ui(4);
    			}
    			
				_ty -= line_get_height();
			}
			
			_ty -= ui(4);
			draw_set_text(f_p2b, fa_left, fa_bottom, COLORS._main_text, .75);
			draw_text_add(_tx, _ty, _node? _node.name : string_replace_all(FOCUS_STR, "_", " "));
			
			_ty -= line_get_height() + ui(8);
			
			if(pHOVER) {
				if(key_press(vk_space) || key_press(vk_enter) || key_press(vk_escape)) 
					setFocus(panel);
			}
    	}
		
		draw_set_alpha(1);
        
        tooltip_overlay = {};
    }
    
    function setActionTooltip(txt, time = 1) { tooltip_action = txt; tooltip_action_time = time; return self; }
    function drawActionTooltip() {
    	if(tooltip_action_time <= 0) return;
    	
    	tooltip_action_time -= DELTA_TIME;
    	var pd = THEME_VALUE.panel_toolbar_padding;
    	var aa = clamp(tooltip_action_time * 2, 0, 1);
    	
    	draw_set_text(f_p3, fa_right, fa_bottom, COLORS._main_text_sub);
    	var txt = tooltip_action;
    	var tw  = string_width(txt)  + ui(6 * 2);
    	var th  = string_height(txt) + ui(3 * 2);
    	
    	var tx1 = w - ui(6 + 2);
     	var ty1 = h - toolbar_height - ui(3) - pd * 2;
    	var tx0 = tx1 - tw;
		var ty0 = ty1 - th;
		
		draw_sprite_stretched_ext(THEME.textbox, 3, tx0, ty0, tw, th, c_white, aa);
		draw_set_alpha(aa);
		draw_text_add(tx1 - ui(6), ty1 - ui(3), txt);
		draw_set_alpha(1);
    }
    
    static drawInfo = function() {
    	var _pinn = project.pinnedNode;
    	
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	var pad = THEME_VALUE.panel_toolbar_padding;
    	
    	var ovx = w - pad;
    	if(pin_drawn) ovx -= pin_width + (mrg? pad + ui(6 + 4) : ui(4));
    	
        var ovy = ui(4);
        if(project.graphDisplay.show_view_control == 2) ovy += ui(36);
        if(project.graphDisplay.show_topbar)            ovy += topbar_height + pad;
        
        if(PROJECT.previewSetting.status_display == 1) {
	    	draw_set_text(f_p2, fa_right, fa_top, COLORS._main_text_sub);
	        var _zmsl = tb_zoom_level.selecting || tb_zoom_level.hovering || tb_zoom_level.sliding;
	        var _zms  = $"x{graph_s_to}";
	        var _zmw  = string_width(_zms) + ui(16);
	        var _zmh  = string_height(_zms);
	        var _zmx  = ovx;
	        var _zmc  = _zmsl? COLORS._main_text : COLORS._main_text_sub;
	        if(tb_zoom_level.hovering) mouse_on_graph = false;
	        
	        if(_zmsl) draw_sprite_stretched(THEME.textbox, 3, _zmx - _zmw + ui(4), ovy + ui(2), _zmw - ui(10), _zmh - ui(2));
	                
	        tb_zoom_level.rx = x;
	        tb_zoom_level.ry = y;
	        tb_zoom_level.setFont(f_p2);
	        tb_zoom_level.setFocusHover(pFOCUS, pHOVER);
	        tb_zoom_level.postBlend = _zmc;
	        tb_zoom_level.draw(_zmx, ovy, _zmw, _zmh, string(graph_s_to), [ mx, my ], fa_right);
	        if(tb_zoom_level.hovering) mouse_on_graph = false;
	        
	    	draw_set_text(f_p2, fa_right, fa_top, _zmc);
	        if(!tb_zoom_level.selecting && !tb_zoom_level.sliding)
		    	draw_text(_zmx - _zmw + ui(14), ovy, "x");
		    	
        } else if(PROJECT.previewSetting.status_display == 2) {
        	var ls = THEME.box_r5_clr;
        	var lc = CDEF.main_grey;
        	
	    	draw_set_text(f_p4, fa_right, fa_top, COLORS._main_text_sub);
	        var _zms  = $"x{graph_s_to}";
	        var _zmw  = string_width(_zms) + ui(8);
	        var _zmh  = string_height(_zms);
	        var _zmx  = ovx;
	        var _zmy  = ovy;
	        
	        if(WIDGET_CURRENT == tb_zoom_level) {
	        	draw_sprite_stretched_ext(ls, 1, _zmx - _zmw, _zmy, _zmw, _zmh, lc, 1);
		        tb_zoom_level.setFocusHover(pFOCUS, pHOVER);
		        tb_zoom_level.setFont(f_p4);
		        tb_zoom_level.draw(_zmx, _zmy, _zmw, _zmh, string(graph_s_to), [ mx, my ], fa_right);
		        mouse_on_graph = false;
		        	
	        } else {
	        	var hv = pHOVER && point_in_rectangle(mx, my, _zmx - _zmw, _zmy, _zmx, _zmy + _zmh);
    			if(hv) mouse_on_graph = false;
    			
	        	draw_sprite_stretched_ext(ls, hv, _zmx - _zmw, _zmy, _zmw, _zmh, hv? CDEF.main_mdwhite : lc, .8 + hv * .2);
	        	draw_set_text(f_p4, fa_right, fa_center, COLORS._main_text_inner);
		        draw_text_add(_zmx - ui(4), _zmy + _zmh/2, _zms);
		        
    			if(hv && mouse_lpress(pFOCUS)) {
    				tb_zoom_level.activate(graph_s);
			        zoom_slide = 1;
			        zoom_mx    = mx;
			        zoom_sx    = graph_s;
    			}
	        }
	        
	        if(zoom_slide == 1 && abs(zoom_mx - mx) > 4) {
	        	tb_zoom_level.deactivate();
	        	zoom_slide = 2;
	        	zoom_mx    = mx;
		        zoom_sx    = graph_s;
	        }
	        
	        if(zoom_slide == 2)
	        	setZoom(zoom_sx + (mx - zoom_mx) / ui(32));
	        
	        if(zoom_slide && mouse_lrelease())
        		zoom_slide = 0;
        	_zmx -= _zmw + ui(2);
        		
        	if(FILTER_ANIMATION) {
        		draw_set_text(f_p4, fa_right, fa_center);
        		var _txt = __txt("Filtering Animaion");
        		var _zmw = string_width(_txt) + ui(8);
        		
        		var hv = pHOVER && point_in_rectangle(mx, my, _zmx - _zmw, _zmy, _zmx, _zmy + _zmh);
    			
	        	draw_sprite_stretched_ext(ls, 0, _zmx - _zmw, _zmy, _zmw, _zmh, hv? CDEF.main_mdwhite : lc, .8 + hv * .2);
        		draw_sprite_stretched_ext(THEME.box_r5, 1, _zmx - _zmw, _zmy, _zmw, _zmh, COLORS._main_value_positive, .75 + .25 * hv);
    			if(hv) mouse_on_graph = false;
	        	
	        	draw_set_text(f_p4, fa_right, fa_center, COLORS._main_value_positive);
		        draw_text_add(_zmx - ui(4), _zmy + _zmh/2, _txt);
		        
		        if(hv && mouse_lpress(pFOCUS)) FILTER_ANIMATION = false;
		        _zmx -= _zmw + ui(2);
        		
        	}
        }
    }
    
    static drawPin = function() {
    	pin_drawn = false;
    	
    	var _pinn = project.pinnedNode;
    	if(array_empty(_pinn)) return 0;
    	
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	var pad = THEME_VALUE.panel_toolbar_padding;
    	
    	var pnw = pin_width;
    	var pnh = line_get_height(f_p4, 4);
    	
    	var pnx = w - pnw - (mrg? pad + ui(6) : pad);
    	var pny = topbar_height + pad + ui(4);
    	
    	var _focus = pFOCUS;
    	var _hover = pHOVER;
    	
    	var toth = 0;
    	for( var i = 0, n = array_length(_pinn); i < n; i++ ) {
    		var _pinNodeId = _pinn[i];
    		var _pinNode   = project.getNodeFromID(_pinNodeId);
    		if(!is(_pinNode, Node) || !_pinNode.active) continue;
    		toth += pnh; 
    	}
    	
    	if(toth == 0) return 0;
    	
    	pin_drawn = true;
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, pnx, pny, pnw, toth);
    	
    	var scis = gpu_get_scissor();
    	var hovI = my > pny + toth - pnh / 2? array_length(_pinn) : 0;
    	var hovY = my > pny + toth - pnh / 2? pny + toth : pny;
    	
    	for( var i = 0, n = array_length(_pinn); i < n; i++ ) {
    		var _pinNodeId = _pinn[i];
    		var _pinNode   = project.getNodeFromID(_pinNodeId);
    		if(!is(_pinNode, Node) || !_pinNode.active) continue;
    		
    		var _name = _pinNode.getDisplayName()
    		
    		var _sel  = _pinNode.is_selecting;
    		var _hov  = _hover && point_in_rectangle(mx, my, pnx, pny, pnx + pnw, pny + pnh - 1);
    		
    		if(_hov) {
    			mouse_on_graph = false;
    			
    			var bs = pnh;
    			var bx = pnx + pnw - bs;
    			var by = pny;
    			
    			var bhov = mx > bx;
    			
    			draw_sprite_ui(THEME.hamburger_s, 0, bx+bs/2, by+bs/2, .75, .75, 0, COLORS._main_icon_light, .5 + bhov * .5);
    			
    			if(bhov) {
    				_hov = false;
    				draw_sprite_stretched_add(THEME.box_r2, 0, bx, by, bs, bs, COLORS._main_icon, .1);
    				
    				if(mouse_lpress(_focus)) {
    					pin_drag     = 1;
    					pin_drag_my  = my;
    					pin_dragging = _pinNodeId;
    				}
    				
    			} else {
    				draw_sprite_stretched_add(THEME.box_r2, 0, pnx, pny, pnw, pnh, COLORS._main_icon, .1);
    			}
    			
    			if(pin_drag == 2) {
    				if(my < pny + pnh / 2) {
    					hovI = i;
    					hovY = pny;
    					
    				} else {
    					hovI = i + 1;
    					hovY = pny + pnh;
    					
    				}
    			}
    		}
     		
    		gpu_set_scissor(pnx, pny, pnw, pnh);
    		draw_set_text(f_p4, fa_left, fa_center, COLORS._main_text);
    		draw_text_add(pnx + ui(6), pny + pnh / 2, _name);
    		gpu_set_scissor(scis);
    		
    		// if(_sel) draw_sprite_stretched_ext(THEME.box_r2, 1, pnx, pny, pnw, pnh, COLORS._main_accent, 1);
    		
    		if(_hov) {
    			if(mouse_lpress(_focus)) {
    				PANEL_PREVIEW.setNodePreview(_pinNode);
    				if(key_mod_press(SHIFT)) 
    					 array_toggle(nodes_selecting, _pinNode);
    				else nodes_selecting = [ _pinNode ];
    			}
    			
    			if(mouse_rpress(_focus)) 
    				menuCall("", [ 
    					menuItem(__txt("Unpin"), function(n) /*=>*/ {return project.nodePinRemove(n)}).setParam(_pinNode),
    					menuItem(__txt("Replace with Selecting"), function(i) /*=>*/ {
	    					if(array_length(nodes_selecting) != 1) return;
	    					project.pinnedNode[i] = nodes_selecting[0].node_id;
						}).setParam(i)
					]);
    		}
    		
    		pny += pnh;
    	}
    	
    	gpu_set_scissor(scis);
    	
		if(pin_drag == 2) {
    		draw_set_color(COLORS._main_accent);
    		draw_line_round(pnx + ui(8), hovY, pnx + pnw - ui(8), hovY, ui(2));
		}
    				
    	if(pin_drag == 1) {
    		if(abs(pin_drag_my - my) > ui(4)) {
    			pin_drag = 2;
    			array_remove(_pinn, pin_dragging);
    		}
    		
    		if(mouse_lrelease()) pin_drag = 0;
    	}
    	
    	if(pin_drag == 2) {
    		if(mouse_lrelease()) {
    			array_insert(_pinn, hovI, pin_dragging);
    			pin_drag = 0;
    		}
    		
    	}
    }
    
    static draw_debug_content = function() {
    	var _selNode = array_safe_get_fast(nodes_selecting, 0, noone);
    	var  pd = THEME_VALUE.panel_toolbar_padding;
    	var _x1 = w - ui(8);
    	var _y1 = h - toolbar_height - pd - ui(8);
    	
    	if(_selNode) {
    		var _title   = instanceof(_selNode);
    		
    		var nodeBase = string_lower(instanceof(_selNode));
    		var dir      = $"D:/Project/MakhamDev/LTS-PixelComposer/PixelComposer/docsdata/src/images/nodegen/{nodeBase}";
    		var dirValid = directory_exists(dir);
    		
			var noteName  = string_replace(nodeBase, "node", "note");
			var nodePath  = $"D:/Project/MakhamDev/LTS-PixelComposer/PixelComposer/notes/{noteName}/{noteName}.txt";
			var noteValid = file_exists(nodePath);
    		
    		var _font  = f_p4;
    		
			draw_set_font(_font);
			var lh = line_get_height();
			var pd = ui(1);
			var _w = ui(32) + max(ui(128), string_width(_title));
			var _h = ui(4 + 10) + (lh + pd) * 4;
			
			var _x0 = _x1 - _w;
			var _y0 = _y1 - _h;
			
			draw_sprite_stretched_ext(THEME.ui_panel_bg,  3, _x0, _y0, _w, _h, c_white, .8);
			draw_sprite_stretched_add(THEME.ui_panel, 1, _x0, _y0, _w, _h, c_white, .1);
			
			var txc = _x0 + _w / 2;
			var tx0 = _x0 + ui(8);
			var tx1 = _x1 - ui(4);
			var tyy = _y0 + ui(4);
			
			draw_set_text(_font, fa_center, fa_top, COLORS._main_text);
			draw_text_add(txc, tyy, _title);
    		tyy += lh + pd + ui(2);
    		draw_set_color(COLORS.panel_frame);
    		draw_line(_x0, tyy, _x1, tyy);
    		tyy += ui(4);
    		
			draw_set_text(_font, fa_left, fa_top);
			var txx = tx0;
			var txt = array_length(_selNode.inputs);
			draw_set_color(CDEF.cyan);
			draw_text_add(txx, tyy, txt); txx += string_width(txt) + ui(4);
			
			draw_set_color(COLORS._main_text_sub);
			draw_text_add(txx, tyy, $"inputs");
			
			var txx = txc;
			var txt = array_length(_selNode.outputs);
			draw_set_color(CDEF.yellow);
			draw_text_add(txx, tyy, txt); txx += string_width(txt) + ui(4);
			
			draw_set_color(COLORS._main_text_sub);
			draw_text_add(txx, tyy, $"outputs");
			tyy += lh + pd;
    		
    		var txx = tx0;
			var txt = "Doc: ";
			draw_set_color(COLORS._main_text_sub);
			draw_text_add(txx, tyy, txt); txx += string_width(txt) + ui(4);
			
			draw_set_color(dirValid? COLORS._main_text : COLORS._main_value_negative);
			draw_text_add(txx, tyy, dirValid? "Created" : "Not found");
			tyy += lh + pd;
			
    		var txx = tx0;
			var txt = "Note: ";
			draw_set_color(COLORS._main_text_sub);
			draw_text_add(txx, tyy, txt); txx += string_width(txt) + ui(4);
			
			draw_set_color(noteValid? COLORS._main_text : COLORS._main_value_negative);
			draw_text_add(txx, tyy, noteValid? "Created" : "Not found");
			tyy += lh + pd;
			
    	}
    }
    
    ////- Main Draw
    
    function drawContent(panel) { 
        if(!project.active) return;
        
        dragGraph();
        
        graph_cx = (w / 2) / graph_s - graph_x;
        graph_cy = (h / 2) / graph_s - graph_y;
        
        var context = getCurrentContext();
        bg_color = COLORS.panel_graph_bg;
        
        if(context != noone) {
        	title_raw += " > " + (context.renamed? context.display_name : context.name);
        	bg_color   = hsv_hue_swap(COLORS.panel_graph_bg, context.getColor(), 1);
        	
        	if(!context.active) {
        		resetContext();
        		context = noone;
        	}
        }
        
        drawBGBase();
        
        node_bg_hovering = drawBasePreview();
        
        try { drawNodes(); }
        catch(e) { log_warning("drawNodes", exception_print(e)); }
        
        drawJunctionConnect();
        drawContextFrame();
        mouse_on_graph = true;
        
        drawInfo();
        drawToolBar();
        drawTopbar();
        drawMinimap();
        drawPin();
        
        drawViewController();
        
        graph_dragging_key = false;
        graph_zooming_key  = false;
        
        drawSearch()
        
        if(dropper_active) CURSOR_SPRITE = THEME.node_dropper;
        
        var mrg = THEME_VALUE.panel_toolbar_merge;
    	var pad = THEME_VALUE.panel_toolbar_padding;
	    	
        if(LIVE_UPDATE) {
            draw_set_text(f_p0b, fa_right, fa_bottom, COLORS._main_value_negative);
			
			var txt = __txt("Live Update");
			var tx  = w - pad;
			var ty  = h - pad - toolbar_height - (pad * !mrg);
			var tw  = string_width(txt);
			var th  = string_height(txt);
			
			if((current_time % 1000) > 500)
				draw_sprite_ui_uniform(THEME.circle, 0, tx - tw - ui(12), ty - th / 2, 1, COLORS._main_value_negative);
            draw_text(tx, ty, txt);
        }
        
        drawSlideShow();
        drawActionTooltip();
        drawTooltipHints();
        
        if(project.safeMode) {
			var tx = w - ui(8);
			var ty = h - pad - toolbar_height - ui(6);
			
			draw_set_text(f_p2, fa_right, fa_bottom, COLORS._main_text_sub);
			draw_text_transform_add(tx, ty, __txt("safe_mode_desc", "Rendering disabled"));
			ty -= ui(16);
			
			draw_set_text(f_h5, fa_right, fa_bottom, COLORS._main_text_sub);
			draw_text_transform_add(tx, ty, __txt("safe_mode", "SAFE MODE"));
			
		}
		
        if(pHOVER) { // File Drop
            var gr_x = graph_x * graph_s;
            var gr_y = graph_y * graph_s;
            var _gx  = mx / graph_s - graph_x;
            var _gy  = my / graph_s - graph_y;
            var _node_hover = noone;
            
            var _mx = mouse_mxs - x;
            var _my = mouse_mys - y;
            
            for(var i = 0, n = array_length(nodes_list); i < n; i++) {
                var _n = nodes_list[i];
                if(is(_n, Node_Frame)) continue;
                if(_n.pointIn(gr_x, gr_y, _mx, _my, graph_s, self))
                    _node_hover = _n;
            }
            
            var _tip = "";
                
            if(DRAGGING || FILE_IS_DROPPING)
                draw_sprite_stretched_ext(THEME.ui_panel_selection, 0, 8, 8, w - 16, h - 16, COLORS._main_value_positive, 1);
            
            if(FILE_IS_DROPPING)
            	addKeyOverlay("Droping file(s)", [[ "Shift", "Options..." ]]);
                
            if(DRAGGING) { // file dropping
            	refreshDraw();
            	mouse_glow_rad_to = 80;
            	
                if(_node_hover && _node_hover.droppable(DRAGGING)) {
                    _node_hover.draw_droppable = true;
                    _tip = "Drop on node";
                    if(mouse_lrelease()) _node_hover.onDrop(DRAGGING);
                    
                } else if(mouse_lrelease()) checkDropItem();
            }
            
            if(FILE_IS_DROPPING && _node_hover && _node_hover.dropPath != noone) {
            	refreshDraw();
                _node_hover.draw_droppable = true;
                _tip = "Drop on node";
            }
            
            if(FILE_DROPPED && !array_empty(FILE_DROPPING)) {
                if(_node_hover && _node_hover.dropPath != noone) 
                    _node_hover.dropPath(FILE_DROPPING);
                else
                    run_in(1, load_file_path, [ FILE_DROPPING, _gx, _gy ]);
            }
            
            if(_tip != "") setTOOLTIP(_tip);
            
        } // File Drop
        
        if(RUN_IDE) draw_debug_content();
        
        if(LOADING) { // Loading overlay
        	draw_set_color(CDEF.main_dkblack);
        	draw_set_alpha(0.3);
        	draw_rectangle(0, 0, w, h, false);
        	draw_set_alpha(1);
        	
        	gpu_set_tex_filter(true);
        	draw_sprite_ui(THEME.loading, 0, w / 2, h / 2, 1, 1, current_time / 2, COLORS._main_icon);
        	gpu_set_tex_filter(false);
        	
        } // Loading overlay
    } 
    
    ////- Selection
    
    function selectNode(_node, _add = false) { 
    	if(_add) {
    		array_push(nodes_selecting, _node);
    		nodes_selecting = array_unique(nodes_selecting);
    		
    	} else nodes_selecting = [ _node ]; 
    	
    	refreshDraw(1); 
    	return self; 
    }
    
    function selectNodes(_nodes, _add = false) { 
    	if(_add) {
    		array_append(nodes_selecting, _nodes);
    		nodes_selecting = array_unique(nodes_selecting);
    		
    	} else nodes_selecting = _nodes;
    	
    	refreshDraw(1); 
    	return self; 
    }
    
    function selectDragNode(_node, _add = false) {
    	if(array_empty(_node)) return;
    	
    	nodes_selecting = is_array(_node)? _node : [ _node ];
    	node_dragging   = array_safe_get_fast(nodes_selecting, 0, noone);
    	
    	var tx = mouse_graph_x - node_dragging.w / 2;
		var ty = mouse_graph_y - node_dragging.h / 2;
    	
    	var dx = tx - node_dragging.x;
    	var dy = ty - node_dragging.y;
    	
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
    		var _n = nodes_selecting[i];
			_n.x += dx;
			_n.y += dy;
    	}
    		
		dragNodeStart(node_dragging);
        
        node_drag_add      = _add;
        node_focus_context = instanceof(node_dragging);
    }
    
    function selectPrevious() {
    	if(array_empty(nodes_selecting)) return;
    	
    	var _sel = [];
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
    		var _node = nodes_selecting[i];
    		array_push(  _sel, _node );
    		array_append(_sel, _node.getNodeFrom());
    	}
    	
    	selectNodes(array_unique(_sel));
    }
    
    function selectAllPrevious() {
    	if(array_empty(nodes_selecting)) return;
    	
    	var _sel = [];
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
    		var _node = nodes_selecting[i];
    		array_push(  _sel, _node );
    		array_append(_sel, _node.getAllNodeFrom());
    	}
    	
    	selectNodes(array_unique(_sel));
    }
    
    function selectNext() {
    	if(array_empty(nodes_selecting)) return;
    	
    	var _sel = [];
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
    		var _node = nodes_selecting[i];
    		array_push(  _sel, _node );
    		array_append(_sel, _node.getNodeTo());
    	}
    	
    	selectNodes(array_unique(_sel));
    }
    
    function selectAllNext() {
    	if(array_empty(nodes_selecting)) return;
    	
    	var _sel = [];
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
    		var _node = nodes_selecting[i];
    		array_push(  _sel, _node );
    		array_append(_sel, _node.getAllNodeTo());
    	}
    	
    	selectNodes(array_unique(_sel));
    }
    
    ////- Add Node
    
    function createNodeHotkey(_node, _select = true, _connect = false) {
    	var _nodeType = _node;
    	var _preset   = "";
    	    _select   = _select && PREFERENCES.node_add_select;
    	
    	var sNode = array_length(nodes_selecting) == 1? nodes_selecting[0] : noone;
    	var sOut  = sNode? sNode.getOutput() : noone;
    	
    	if(string_pos(">", _node)) {
    		var _sp   = string_split(_node, ">");
    		_nodeType = _sp[0];
			_preset   = _sp[1];
    	}
    	
    	var  node = noone;
        var _drag = false;
        var _conn = false;
        
    	switch(_nodeType) {
	    	case "Node_Blend" :     node = doBlend();                   break;
	    	case "Node_Math" :      node = doBlend("Node_Math");        break;
	    	
	    	case "Node_Composite" : node = doCompose();                 break;
	    	case "Node_Logic" :     node = doCompose("Node_Logic");     break;
	    	case "Node_Statistic" : node = doCompose("Node_Statistic"); break;
	    	case "Node_3D_Scene" :  node = doCompose("Node_3D_Scene");  break;
	    	
	    	case "Node_Array" :     node = doArray();  break;
	    	case "Node_Export" :    node = doExport(); break;
	    	case "Node_Frame" :     node = doFrame();  return;
	    	
	    	case "Node_Transform" : 
	    		if(sOut) switch(sOut.type) {
    				case VALUE_TYPE.d3Mesh   : 
    				case VALUE_TYPE.d3Scene  : _nodeType = "Node_3D_Transform";   break;
    				case VALUE_TYPE.pathnode : _nodeType = "Node_Path_Transform"; break;
    			}
	    		
	    		 node = doNewNode(_nodeType);
	    		_conn = true;
	    		break;
	    	
	    	default : 
	    		 node = doNewNode(_nodeType, true); 
	    		_conn = true;
	    		break;
    	}
    	
        if(!is(node, Node)) return undefined;
        
        if(_conn && sOut) {
    		var _jIn = node.getInput(0, sOut);
    		if(_jIn && _jIn.setFrom(sOut)) {
    			node.x = sNode.x + sNode.w + 64;
        		node.y = sNode.y;
        		_drag  = false;
    		}
        }
        
        if(_preset != "") {
        	node.skipDefault();
        	node.setPreset(_preset);
        }
        
        if(_select) {
        	nodes_selecting    = [node];
        	node_focus_context = instanceof(node);
        }
        
        if(_connect && is(connect_related, NodeValue) && connect_related.node.group == getCurrentContext()) {
        	var _inp = node.getInput(0, connect_related);
        	if(_inp) _inp.setFrom(connect_related);
        	
        	_drag = false;
        }
        
        if(_select) selectDragNode(node, _drag);
        connect_related = noone;
        return node;
    }
    
    function doBlend(_base = "") {
    	var _ty = _base == ""? "Node_Blend" : _base;
    	var _nd = undefined;
    	var _jj = undefined;
    	
    	if(value_dragging != noone) {
    		_jj = value_dragging;
    		_nd = _jj.node;
    		
    		value_dragging = noone;
    		
    	} else {
	        if(array_empty(nodes_selecting) || array_empty(nodes_selecting[0].outputs)) {
	        	var _node = nodeBuild(_ty, mouse_grid_x, mouse_grid_y, getCurrentContext());
	        	    _node.skipDefault();
	        	return _node;
	        }
	    	
	    	_nd = nodes_selecting[0];
	    	_jj = _nd.outputs[0];
    	}
    	
    	if(!is(_jj, NodeValue)) return;
    	
    	if(_base == "") {
				 if(value_bit(_jj.type) & (1 << 15) || is(_nd, Node_Path)) return doCompose();
			else if(value_bit(_jj.type) & (1 <<  3)) return doCompose();
			else if(value_bit(_jj.type) & (1 << 29)) return doCompose();
			else if(value_bit(_jj.type) & (1 <<  1)) _ty = "Node_Math";
			else if(value_bit(_jj.type) & (1 <<  5)) _ty = "Node_Blend";
			else if(value_bit(_jj.type) & (1 << 28)) _ty = "Node_Blend";
			
    	} 
    	
    	if(_ty == "") return;
    	
        if(array_length(nodes_selecting) <= 1) {
	        var _nodex = _nd.x + 160;
	        var _nodey = _nd.y;
	        var _blend = nodeBuild(_ty, _nodex, _nodey, getCurrentContext());
	        if(!is(_blend, Node)) return;
            
            _blend.skipDefault();
            
            switch(_ty) {
            	case "Node_Blend" : _blend.inputs[0].setFrom(_jj); break;
            	case "Node_Math" :  _blend.inputs[1].setFrom(_jj); break;
            }
        	
        	return _blend;
        }
        
        var _n0 = _nd.y < nodes_selecting[1].y? _nd : nodes_selecting[1];
        var _n1 = _nd.y < nodes_selecting[1].y? nodes_selecting[1] : _nd;
        
        if(_ty == "") return noone;
        
        var _nodex = max(_n0.x, _n1.x) + 160;
        var _nodey = round((_n0.y + _n1.y) / 2 / 32) * 32;
        var _blend = nodeBuild(_ty, _nodex, _nodey, getCurrentContext());
        if(!is(_blend, Node)) return _blend;
        
        _blend.skipDefault();
        if(array_empty(_n0.outputs)) return _blend;
        if(array_empty(_n1.outputs)) return _blend;
        
        var _j0 = _n0.outputs[0]; 
        var _j1 = _n1.outputs[0]; 
        
        switch(_ty) {
        	case "Node_Blend" :    
        		var i0 = 0;
        		var i1 = 0;
        		
        		while(i0 < array_length(_n0.outputs) && value_bit(_n0.outputs[i0].type) & (1 << 5) == 0) i0++;
        		if(i0 < array_length(_n0.outputs)) _blend.inputs[0].setFrom(_n0.outputs[i0]);
        		
        		while(i1 < array_length(_n1.outputs) && value_bit(_n1.outputs[i1].type) & (1 << 5) == 0) i1++;
            	if(i1 < array_length(_n1.outputs)) _blend.inputs[1].setFrom(_n1.outputs[i1]);
            	break;
        		
        	case "Node_Math" :    
	            _blend.inputs[1].setFrom(_j0);
	            _blend.inputs[2].setFrom(_j1); 
        		break;
        		
        }
    	
        nodes_selecting    = [ _blend ];
        node_focus_context = instanceof(_blend);
        
        return _blend;
    } 
    
    function doCompose(_base = "") { //
    	var _ty   = _base == ""? "Node_Composite" : _base;
    	var _nd   = undefined;
    	var _jj   = undefined;
    	var _drag = value_dragging != noone;
    	
    	if(value_dragging != noone) {
    		_jj = value_dragging;
    		_nd = _jj.node;
    		
    		value_dragging = noone;
    		
    	} else {
	        if(array_empty(nodes_selecting) || array_empty(nodes_selecting[0].outputs)) {
	        	var _compose = nodeBuild(_ty, mouse_grid_x, mouse_grid_y, getCurrentContext());
	        	    _compose.skipDefault();
	        	    
	        	nodes_selecting = [];
	        	return _compose;
	        }
	    	
	    	_nd = nodes_selecting[0];
	    	_jj = _nd.outputs[0];
	    	var _ty = _base;
    	}
    	
    	if(_base == "") {
	    	     if(value_bit(_jj.type) & (1 << 15) || is(_nd, Node_Path)) _ty = "Node_Path_Array";
			else if(value_bit(_jj.type) & (1 <<  5))   _ty = "Node_Composite";
			else if(value_bit(_jj.type) & (1 <<  3))   _ty = "Node_Logic";
			else if(value_bit(_jj.type) & (1 <<  1))   _ty = "Node_Statistic";
			else if(value_bit(_jj.type) & (1 << 29))   _ty = "Node_3D_Scene";
    	}
    	
        var cx   = _nd.x;
        var cy   = 0;
        var pr   = ds_priority_create();
        var len  = 0;
        
        if(_drag) {
        	cx  = max(cx, _nd.x);
            cy += _nd.y;
            
            ds_priority_add(pr, _jj, _nd.y);
            len++;
            
        } else {
        	var amo = array_length(nodes_selecting);
	        for(var i = 0; i < amo; i++) {
	            var _node = nodes_selecting[i];
	            if(array_empty(_node.outputs)) continue;
	            
	            var _jj = _node.outputs[0];
	            
	            switch(_ty) {
		        	case "Node_Composite" : if((value_bit(_jj.type) & (1 <<  5)) == 0) continue; break;
		        	case "Node_Logic"     : if((value_bit(_jj.type) & (1 <<  3)) == 0) continue; break;
		        	case "Node_Statistic" : if((value_bit(_jj.type) & (1 <<  1)) == 0) continue; break;
		        	case "Node_3D_Scene"  : if((value_bit(_jj.type) & (1 << 29)) == 0) continue; break;
		        	
		        	case "Node_Path_Array": 
		        		if(is(nodes_selecting[0], Node_Path)) _jj = _node.outputs[1];
		        		if((value_bit(_jj.type) & (1 << 15)) == 0) continue; 
	        		break;
		        }
	            
	            cx  = max(cx, _node.x);
	            cy += _node.y;
	            
	            ds_priority_add(pr, _jj, _node.y);
	            len++;
	        }
        }
        
        cx = cx + 160;
        cy = value_snap(cy / len, 16);
        
        var _compose = nodeBuild(_ty, cx, cy, getCurrentContext());
            _compose.skipDefault();
        
        repeat(len) _compose.addInput(ds_priority_delete_min(pr));
        
        nodes_selecting = [];
        ds_priority_destroy(pr);
        return _compose;
    } 

    function doArray() { 
    	var _nd   = undefined;
    	var _jj   = undefined;
    	var _drag = value_dragging != noone;
    	
    	if(value_dragging != noone) {
    		_jj = value_dragging;
    		_nd = _jj.node;
    		
    		value_dragging = noone;
    		
    	} else {
	        if(array_empty(nodes_selecting) || array_empty(nodes_selecting[0].outputs)) {
	        	var _node = nodeBuild("Node_Array", mouse_grid_x, mouse_grid_y, getCurrentContext());
        	        _node.skipDefault();
        		return _node;
	        }
	    	
	    	_nd = nodes_selecting[0];
	    	_jj = _nd.outputs[0];
	    	
    	}
    	
        var cx  = _nd.x;
        var cy  = 0;
        var pr  = ds_priority_create();
        var len = 0;
        
        if(_drag) {
        	cx  = max(cx, _nd.x);
            cy += _nd.y;
            
            ds_priority_add(pr, _jj, _nd.y);
            len++;
            
        } else {
	        var amo = array_length(nodes_selecting);
	        for(var i = 0; i < amo; i++) {
	            var _node = nodes_selecting[i];
	            if(array_length(_node.outputs) == 0) continue;
	            
	            cx  = max(cx, _node.x);
	            cy += _node.y;
	            
	            ds_priority_add(pr, _node, _node.y);
	            len++;
	        }
        }
        
        cx = cx + 160;
        cy = round(cy / len / 32) * 32;
    
        var _array = nodeBuild("Node_Array", cx, cy);
            _array.skipDefault();
        
        repeat(len) {
            var _node = ds_priority_delete_min(pr);
            _array.addInput(_node.outputs[0]);
        }
        
        nodes_selecting = [];
        ds_priority_destroy(pr);
        
        return _array;
    } 

    function doFrame() { //
        var x0 = infinity, y0 = infinity, x1 = -infinity, y1 = -infinity;
        
        for( var i = 0; i < array_length(nodes_selecting); i++ )  {
            var _node = nodes_selecting[i];
            x0 = min(x0, _node.x);
            y0 = min(y0, _node.y);
            x1 = max(x1, _node.x + _node.w);
            y1 = max(y1, _node.y + _node.h);
        }
        
        x0 -= 32;
        y0 -= 32;
        x1 += 32;
        y1 += 32;
    
        var _frame = nodeBuild("Node_Frame", x0, y0, getCurrentContext());
        _frame.skipDefault();
        _frame.inputs[0].setValue([x1 - x0, y1 - y0]);
        _frame.tb_name.activate("Frame");
        
        _frame.setCoveringNodes(nodes_selecting);
        _frame.reFrame();
        
        return _frame;
    } 
	
    function doExport(_node = getFocusingNode()) {
        if(!_node) return noone;
    
        var _outp = -1;
        var _path = -1;
    
        for( var i = 0; i < array_length(_node.outputs); i++ ) {
            if(_node.outputs[i].type == VALUE_TYPE.path)
                _path = _node.outputs[i];
            if(_node.outputs[i].type == VALUE_TYPE.surface && _outp == -1)
                _outp = _node.outputs[i];
        }
    
        if(_outp == -1) return noone;
    
        var _export = nodeBuild("Node_Export", _node.x + _node.w + 64, _node.y);
        if(_path != -1) _export.inputs[1].setFrom(_path);
    
        _export.inputs[0].setFrom(_outp);
        return _export;
    }
	
	function doNewNode(_nodeType, _atMouse = false) {
		if(pFOCUS && PREFERENCES.node_add_select) {
			if(mouse_create_x == undefined || mouse_create_sx != mouse_grid_x || mouse_create_sy != mouse_grid_y) {
	            mouse_create_sx = mouse_grid_x;
	            mouse_create_sy = mouse_grid_y;
	            
	            mouse_create_x = mouse_grid_x;
	            mouse_create_y = mouse_grid_y;
	        } 
		} else if(pHOVER && _atMouse) {
			mouse_create_x = mouse_grid_x;
            mouse_create_y = mouse_grid_y;
	            
		} else {
			mouse_create_x = graph_cx;
			mouse_create_y = graph_cy;
		}
        
        var _mx = mouse_create_x;
        var _my = mouse_create_y;
        
        var node = nodeBuild(_nodeType, _mx, _my);
        if(!PREFERENCES.node_add_select) {
	        node.x -= node.w / 2;
	        node.y -= node.h / 2;
        }
        
        if(node == noone) return noone;
        
        var _gs = project.graphGrid.size;
        mouse_create_y = ceil((mouse_create_y + node.h + _gs / 2) / _gs) * _gs;
        
        if(value_dragging != noone) {
	        if(value_dragging.connect_type == CONNECT_TYPE.output) {
	            if(node.input_display_list != -1) {
	                for (var i = 0, n = array_length(node.input_display_list); i < n; i++) {
	                	var ind = node.input_display_list[i];
	                    if(!is_real(ind)) continue;
	                    
	                    var inp = node.inputs[ind];
	                    if(!inp.isConnectableStrict(value_dragging)) continue;
	                    if(inp.setFrom(value_dragging)) break;
	                }
	                    
	            } else {
	                for (var i = 0, n = array_length(node.inputs); i < n; i++) {
	                    var inp = node.inputs[i];
	                    if(!inp.isConnectableStrict(value_dragging)) continue;
	                    if(inp.setFrom(value_dragging)) break;
	                }
	            }
	            
	        } else if(value_dragging.connect_type == CONNECT_TYPE.input) {
	            for (var i = 0, n = array_length(node.outputs); i < n; i++) {
	            	var _outp = node.outputs[i];
	            	if(!value_dragging.isConnectableStrict(_outp)) continue;
	                if(value_dragging.setFrom(_outp)) break;
	            }
	                
	        }
	        
	        value_dragging = noone;
	        return node;
        }
        
        return node;
	}
	
    function createTunnel() {
        if(__junction_hovering == noone) return;
        if(__junction_hovering.value_from == noone) return;
        
        var _jo = __junction_hovering.value_from;
        var _ji = __junction_hovering;
        
        var _key = $"{__junction_hovering.name} {seed_random(3)}";
        
        var _ti = nodeBuild("Node_Tunnel_In",  _jo.rx + 32, _jo.ry - 8); 
            _ti.skipDefault();
            
        var _to = nodeBuild("Node_Tunnel_Out", _ji.rx - 32, _ji.ry - 8); 
            _to.skipDefault();
        
        _to.inputs[0].setValue(_key);
        _ti.inputs[0].setValue(_key);
        
        _ti.inputs[1].setFrom(_jo);
        _ji.setFrom(_to.outputs[0]);
        
        _to.inputs[0].updateColor();
        _ti.inputs[1].updateColor();
        
        run_in(1, function() /*=>*/ { RenderAllReorder(); });
    }
    
    ////- Group
    
    function doGroup() { //
        if(array_empty(nodes_selecting)) return;
        groupNodes(nodes_selecting);
    } 
	
    function doUngroup() { //
        var _node = getFocusingNode();
        if(_node == noone) return;
        if(!is(_node, Node_Collection) || !_node.ungroupable) return;
    
        ungroupNode(_node);
    } 
	
	function doGroupRemoveInstance() {
		var _node = getFocusingNode();
        if(!is(_node, Node_Collection)) return;
        
        _node.resetInstance();
	}
	
	function doGroupUpdate() {
		var _node = getFocusingNode();
        if(is(!_node, Node_Collection)) return;
        if(_node.collPath == "")        return;
        
        saveCollection(_node, _node.collPath, false, _node.metadata);
	}
	
    ////- Action
    
    function getFocusNode() {
    	var _n = array_safe_get(nodes_selecting, 0);
    	return instanceof(_n) == FOCUS_STR? _n : noone;
    }
    
    function doDuplicate() {
        if(array_empty(nodes_selecting)) return;
        
        var _c = nodeClone(nodes_selecting);
        
        if(array_empty(APPEND_LIST)) return;
        
        for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
            var _orignal = nodes_selecting[i];
            
            var _cloned = ds_map_try_get(APPEND_MAP, _orignal.node_id, "");
            if(_cloned == "") continue;
            
            var _inline_ctx = _orignal.inline_context;
            if(_inline_ctx == noone) continue;
            
            _inline_ctx = ds_map_try_get(APPEND_MAP, _inline_ctx.node_id, _inline_ctx.node_id);
            _inline_ctx = project.nodeMap[? _inline_ctx]
            _inline_ctx.addNode(project.nodeMap[? _cloned]);
        }
        
        var x0 = infinity, y0 = infinity;
        
        for(var i = 0, n = array_length(APPEND_LIST); i < n; i++) {
            var _node = APPEND_LIST[i];
            x0 = min(x0, _node.x);
            y0 = min(y0, _node.y);
        }
    	
        nodes_selecting = APPEND_LIST;
        dragNodeStart(APPEND_LIST[0]);
        
        node_drag_mx  = x0; 
        node_drag_my  = y0;
    }

    function doInstance() {
        var node  = getFocusingNode();
    	var _cons = asset_get_index(instanceof(node));
    	if(!_cons) return;
    	
        var _nodeNew  = new _cons(0, 0, PANEL_GRAPH.getCurrentContext())
        	.setInstance(node);
    	
        nodes_selecting = [_nodeNew];
        dragNodeStart(_nodeNew);
        
        node_drag_mx  = _nodeNew.x; 
        node_drag_my  = _nodeNew.y;
        
    }

    function doCopy() {
        if(array_empty(nodes_selecting)) return;
        clipboard_set_text("");
    	LOADING_VERSION = SAVE_VERSION;
    	
        var _map = { version: SAVE_VERSION, nodes: [] };
        for( var i = 0, n = array_length(nodes_selecting); i < n; i++ )
            SAVE_NODE(_map.nodes, nodes_selecting[i], 0, 0, false, getCurrentContext());
        
        clipboard_set_text(json_stringify_minify(_map));
    } 
	
    function doPasteSurface() {
    	var s = clipboard_get_surface();
    	if(s == noone) return false;
    	
    	var n = nodeBuild("Node_Image_Buffer", mouse_grid_x, mouse_grid_y);
    	n.skipDefault();
    	n.attributes.data   = s.buffer;
		n.attributes.width  = s.w;
		n.attributes.height = s.h;
		surface_free_safe(s.surface);
		return true;
    }
    
    function doPasteNode(_map) {
    	var _context = getCurrentContext();
    	
    	ds_map_clear(APPEND_MAP);
        CLONING  = true;
        var _app = __APPEND_MAP(_map, _context, [], true);
        recordAction(ACTION_TYPE.collection_loaded, array_clone(_app));
        CLONING  = false;
        
        if(_app == noone || array_empty(_app)) return;
    	if(PREFERENCES.panel_graph_paste_inline && is(frame_hovering, Node_Collection_Inline)) {
    		for( var i = 0, n = array_length(_app); i < n; i++ )
				if(_app[i].manual_ungroupable) frame_hovering.addNode(_app[i]);
    	}
    	
        for( var i = 0, n = array_length(_app); i < n; i++ ) {
            var _sel = _app[i];
            
            var _inline_ctx_id = _sel[$ "ictx"] ?? "";
            if(_inline_ctx_id == "") continue;
            
            _inline_ctx_id  = ds_map_try_get(APPEND_MAP, _inline_ctx_id, _inline_ctx_id);
            var _inline_ctx = ds_map_try_get(project.nodeMap, _inline_ctx_id, noone);
            
        	if(_inline_ctx == noone) continue;
            _inline_ctx.addNode(_sel);
        }
        
        var x0 = infinity, y0 = infinity;
        for(var i = 0; i < array_length(_app); i++) {
            var _node = _app[i];
        
            x0 = min(x0, _node.x);
            y0 = min(y0, _node.y);
        }
		
        nodes_selecting = _app;
        dragNodeStart(_app[0]);
        
        node_drag_mx  = x0; 
        node_drag_my  = y0;
        
    }
    
    function doPaste() {
    	if(doPasteSurface()) return;
    	
        var txt  = clipboard_get_text();
        var _map = json_try_parse(txt, noone);
        if(txt == "") return;
        
        if(is_struct(_map)) { doPasteNode(_map); return; }
        
        var _ext = filename_ext_raw(string_trim(txt, ["\""]));
        var node = undefined;
        
        switch(_ext) {
        	case "pxc" : 
        	case "pxcc" : 
        		APPEND(txt); 
        		break;
        		
        	case "png" : 
        	case "jpg" : 
        		if(file_exists_empty(txt)) { 
        			node = Node_create_Image_path(0, 0, txt); 
        			break; 
        		}
        		
        		var path = $"{TEMPDIR}url_pasted_{seed_random()}.png";
	            var img  = http_get_file(txt, path);
	            node = new Node_Image(0, 0);
	            node.skipDefault();
	            
	            var args = [ node, path ];
	    		
	            global.FILE_LOAD_ASYNC[? img] = [ function(a) /*=>*/ { a[0].inputs[0].setValue(a[1]); }, args];
	            break;
        	
        	case "gif" : 
        		if(file_exists_empty(txt))
        			node = Node_create_Image_gif_path(0, 0, txt); 
    			break; 
        }
        
        if(PREFERENCES.panel_graph_paste_inline && is(frame_hovering, Node_Collection_Inline) && is(node, Node))
        	frame_hovering.addNode(node);
        
    } 

    function doDelete(_merge = false) { //
        __temp_merge = _merge;
        
        for(i = array_length(nodes_selecting) - 1; i >= 0; i--) {
            var _node = array_safe_get_fast(nodes_selecting, i, 0);
            if(_node && _node.manual_deletable) 
                _node.destroy(__temp_merge);
        }
        
        nodes_selecting    = [];
        node_focus_context = undefined;
    } 
    
    node_prop_clipboard = noone;
    function doCopyProp() { //
        if(node_hover == noone) return;
        node_prop_clipboard = node_hover;
    } 
        
    function doPasteProp() { //
        if(node_hover == noone) return;
        if(node_prop_clipboard == noone) return;
        if(!node_prop_clipboard.active) return;
        
        if(instanceof(node_prop_clipboard) != instanceof(node_hover)) return;
        
        var _vals = [];
        for( var i = 0, n = array_length(node_prop_clipboard.inputs); i < n; i++ ) {
            var _inp = node_prop_clipboard.inputs[i];
            _vals[i] = _inp.serialize();
        }
        
        for( var i = 0, n = array_length(node_hover.inputs); i < n; i++ ) {
            var _inp = node_hover.inputs[i];
            if(_inp.value_from != noone) continue;
            
            _inp.applyDeserialize(_vals[i]);
        }
        
        node_hover.clearInputCache();
        RenderPartial();
    } 
    
    function doRename() {
    	if(array_empty(nodes_selecting)) return;
    	
    	__renaming_node = nodes_selecting[0];
    	textboxCall(__renaming_node.getDisplayName(), function(txt) /*=>*/ {return __renaming_node.setDisplayName(txt)});
    }
    
    function doMassConnect() {
    	if(nodes_select_anchor == noone) return;
    	
    	var anc = nodes_select_anchor;
    	if(array_empty(anc.outputs)) return;
    	
    	var out = anc.outputs[0];
    	
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) {
    		var node = nodes_selecting[i];
    		if(node == anc) continue;
    		
    		var inp = node.getInput(0, out);
    		if(inp == noone) continue;
    		
    		inp.setFrom(out);
    	}
    }
    
    function doPurge() {
    	if(array_empty(nodes_selecting)) return;
    	
    	for( var i = 0, n = array_length(nodes_selecting); i < n; i++ ) 
    		nodes_selecting[i].purgeData();
    }
    
    function dropFile(path) { //
        if(node_hovering && is_callable(node_hovering.on_drop_file))
            return node_hovering.on_drop_file(path);
        return false;
    } 
    
    static checkDropItem = function() { //
        var node = noone;
        
        if(is(DRAGGING[$ "from"], NodeValue)) {
        	var _j = DRAGGING.from;
        	if(_j.extract_node != "") { 
        		_j.extractNode(_j.extract_node, mouse_grid_x, mouse_grid_y); 
        		return; 
        	}
        }
        
        switch(DRAGGING.type) {
            case "Color":
                node = nodeBuild("Node_Color", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                node.inputs[0].setValue(DRAGGING.data);
                break;
                
            case "Palette":
                node = nodeBuild("Node_Palette", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                node.inputs[0].setValue(DRAGGING.data);
                break;
                
            case "Gradient":
                node = nodeBuild("Node_Gradient_Out", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                node.inputs[0].setValue(DRAGGING.data);
                break;
            
            case "Number":
                if(is_array(DRAGGING.data) && array_length(DRAGGING.data) <= 4) {
                    switch(array_length(DRAGGING.data)) {
                        case 2 : node = nodeBuild("Node_Vector2", mouse_grid_x, mouse_grid_y); break;
                        case 3 : node = nodeBuild("Node_Vector3", mouse_grid_x, mouse_grid_y); break;
                        case 4 : node = nodeBuild("Node_Vector4", mouse_grid_x, mouse_grid_y); break;
                    }
                    
                	node.skipDefault();
                    for( var i = 0, n = array_length(DRAGGING.data); i < n; i++ )
                        node.inputs[i].setValue(DRAGGING.data[i]);
                
                } else {
                    node = nodeBuild("Node_Number", mouse_grid_x, mouse_grid_y);
                	node.skipDefault();
                    node.inputs[0].setValue(DRAGGING.data);
                }
                break;
                
            case "Bool":
                node = nodeBuild("Node_Boolean", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                node.inputs[0].setValue(DRAGGING.data);
                break;
                
            case "Text":
                node = nodeBuild("Node_String", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                node.inputs[0].setValue(DRAGGING.data);
                break;
                
            case "Path":
                node = nodeBuild("Node_Path", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                break;
                
            case "Struct":
                node = nodeBuild("Node_Struct", mouse_grid_x, mouse_grid_y);
                node.skipDefault();
                break;
                
            case "Asset":
                var app = Node_create_Image_path(mouse_grid_x, mouse_grid_y, DRAGGING.data.path);
                break;
                
            case "Collection":
                nodes_selecting = [];
                
            	var data = DRAGGING.data;
                var path = data.path;
                var app  = APPEND(data.path, getCurrentContext());
            	
                if(is_array(app)) {
                    var cx = 0;
                    var cy = 0;
                    var amo = array_length(app);
                    
                    for( var i = 0; i < amo; i++ ) {
                        cx += app[i].x;
                        cy += app[i].y;
                    }
                    
                    cx /= amo;
                    cy /= amo;
                    
                    for( var i = 0; i < amo; i++ ) {
                        app[i].x = app[i].x - cx + mouse_grid_x;
                        app[i].y = app[i].y - cy + mouse_grid_y;
                    }
                    
                } else if(is(app, Node)) {
                    app.x = mouse_grid_x;
                    app.y = mouse_grid_y;
                }
                
                project.setModified();
                break;
            
            case "Project":
                run_in(1, function(_data) /*=>*/ {
                	var _path = _data.path;
                	var _read = _data[$ "readonly"] ?? false;
                	
                	LOAD_PATH(_path, _read);
            	}, [ DRAGGING.data ]);
                break;
                
            case "Node":
                node = DRAGGING.data.build(mouse_grid_x, mouse_grid_y, getCurrentContext());
                nodes_selecting = [ node ];
                break;
                
            case "GMSprite" :
				node = Node_create_Image_path(mouse_grid_x, mouse_grid_y, DRAGGING.data.thumbnailPath);
				break;
				
            case "GMTileSet" :
				node = nodeBuild("Node_Tile_Tileset", mouse_grid_x, mouse_grid_y);
				node.skipDefault();
				node.bindTile(DRAGGING.data);
				break;
				
            case "GMRoom" :
				node = nodeBuild("Node_GMRoom", mouse_grid_x, mouse_grid_y);
				node.skipDefault();
				node.bindRoom(DRAGGING.data);
				break;
				
            case "Globalvar" :
				node = nodeBuild("Node_Globalvar", mouse_grid_x, mouse_grid_y);
				node.skipDefault();
				node.inputs[0].setValue(DRAGGING.data);
				break;
				
        }
        
        if(!key_mod_press(SHIFT) && node && struct_has(DRAGGING, "from") && DRAGGING.from.value_from == noone) {
            for( var i = 0; i < array_length(node.outputs); i++ )
                if(DRAGGING.from.setFrom(node.outputs[i])) break;
        }
    } 
    
    static bringNodeToFront = function(node) { //
        if(!array_exists(nodes_list, node)) return;
        
        array_remove(nodes_list, node);
        array_push(nodes_list, node);
    } 
    
    static onFullScreen = function() { fullView(); }
    
    function searchNodes() {
        nodes_selecting = [];
        search_result   = [];
        search_index    = 0;
        
        if(search_string == "") return;
        
        var _search = string_lower(search_string);
        
        for(var i = 0; i < array_length(nodes_list); i++) {
            var _nl   = nodes_list[i];
            var _name = string_lower(_nl.getDisplayName());
            
            var _match = string_full_match(_name, _search);
            _nl.search_match = _match;
            
            if( _match == -9999) continue;
            
            array_push(nodes_selecting, _nl);
            array_push(search_result,   _nl);
        }
        
        if(!array_empty(nodes_selecting))
            toCenterNode(nodes_selecting);
    }
    
    function toggleSearch() { 
        is_searching = !is_searching; 
        
        if(is_searching) {
            search_string  = "";
            tb_search.activate();
            KEYBOARD_RESET
        }
    }
    
    function hideDisconnected(_terminal = true) {
        var _list = array_empty(nodes_selecting)? nodes_list : nodes_selecting;
        
        for (var i = 0, n = array_length(_list); i < n; i++) {
            var _node = _list[i];
            
            var _hideIn = _terminal || array_any(_node.inputs, function(n,i) /*=>*/ {return n.value_from != noone});
            if(_hideIn) for(var j = 0; j < array_length(_node.inputs); j++) {
                var _jun = _node.inputs[j];
                if(!_jun.isVisible()) continue;
                
                if(_jun.value_from == noone)
                    _jun.setVisibleManual(-1);
            }
            
            var _hideOut = _terminal || array_any(_node.outputs, function(n,i) /*=>*/ {return !array_empty(n.getJunctionTo())});
            if(_hideOut) for(var j = 1; j < array_length(_node.outputs); j++) {
                var _jun = _node.outputs[j];
                if(!_jun.isVisible()) continue;
                
                if(array_empty(_jun.getJunctionTo()))
                    _jun.setVisibleManual(-1);
            }
            
            _node.refreshNodeDisplay();
        }
    }
    
    function hideSelecting() {
    	if(!__junction_hovering) return;
    	__junction_hovering.setVisibleManual(-1);
    }
    
    function disconnectAll() {
    	if(!__junction_hovering) return;
    	
    	if(__junction_hovering.connect_type == CONNECT_TYPE.input) {
    		if(__junction_hovering.value_from)
    			__junction_hovering.removeFrom();
    			
    	} else {
    		__junction_hovering.removeTo();
    		
    	}
    }
    
    function createAction() {
        if(array_empty(nodes_selecting)) return;
        
        var pan = new Panel_Action_Manager();
            pan.newAction(nodes_selecting);
            
        dialogPanelCall(pan);
    }
    
    function searchWiki() {
    	if(array_empty(nodes_selecting)) return;
    	
    	var _node = nodes_selecting[0];
    	var _type = string_lower(instanceof(_node));
    	var _url  = $"https://docs.pixel-composer.com/nodes/_index/{_type}.html";
    	
    	var dia = dialogCall(_p_dialog_modal)
    		.setContent("Open URL", $"Open documentation in browser?\n{_url}")
    		.setButtons([
				[ __txt("Open"),   function() /*=>*/ {
			    	var _node = nodes_selecting[0];
			    	var _type = string_lower(instanceof(_node));
			    	var _url  = $"https://docs.pixel-composer.com/nodes/_index/{_type}.html";
			    	URL_open(_url);
			    } ],
				[ __txt("Cancel"), undefined ],
			]);
    }
    
    function viewSource() {
    	if(array_empty(nodes_selecting)) return;
    	
    	var dia = dialogCall(_p_dialog_modal)
    		.setContent("Open URL", "Open source code in browser?")
    		.setButtons([
				[ __txt("Open"),   function() /*=>*/ {
			    	var _node = nodes_selecting[0];
			    	var _type = string_lower(instanceof(_node));
			    	var _url  = $"https://github.com/Ttanasart-pt/Pixel-Composer/blob/main/scripts/{_type}/{_type}.gml";
			    	URL_open(_url);
			    } ],
				[ __txt("Cancel"), undefined ],
			]);
    }
    
    function swapConnection() { 
    	var alen = array_length(nodes_selecting);
    	
    	if(alen == 1) {
    		var _n = nodes_selecting[0];
    		
    		if(array_length(_n.inputs) >= 2 && _n.inputs[0].type == _n.inputs[1].type) {
	    		var _f0 = _n.inputs[0].value_from;
	    		var _f1 = _n.inputs[1].value_from;
	    		
	    		_n.inputs[0].setFrom(_f1);
	    		_n.inputs[1].setFrom(_f0);
	    	}
	    	
	    	return;
    	} 
    	
    	if(alen == 2) {
	    	var _n0 = nodes_selecting[0];
			var _n1 = nodes_selecting[1];
	    	
	    	var x0 = _n0.x, y0 = _n0.y;
	    	var x1 = _n1.x, y1 = _n1.y;
	    	
	    	var _o0 = _n0.getOutput();
			var _o1 = _n1.getOutput();
			
	    	var _i0 = _n0.getInput(0, noone, 0, true);
			var _i1 = _n1.getInput(0, noone, 0, true);
			
			if(_o0 == noone || _o1 == noone) return;
			if(_i0 == noone || _i1 == noone) return;
			
			var _f0 = _i0.value_from;
			var _f1 = _i1.value_from;
			
			var _t0 = _o0.getJunctionTo();
			var _t1 = _o1.getJunctionTo();
			
			var conType = 0;
			
			for( var i = 0, n = array_length(_t0); i < n; i++ ) 
				if(_t0[i].node == _n1) conType = 1;
			
			for( var i = 0, n = array_length(_t1); i < n; i++ ) 
				if(_t1[i].node == _n0) conType = -1;
			
			switch(conType) {
				case 0 :
					for( var i = 0, n = array_length(_t0); i < n; i++ ) _t0[i].setFrom(_o1);
					for( var i = 0, n = array_length(_t1); i < n; i++ ) _t1[i].setFrom(_o0);
					break;
					
				case 1 : // _n0 - _n1
					_i1.setFrom(_f0);
					_i0.setFrom(_o1);
					
					for( var i = 0, n = array_length(_t1); i < n; i++ ) _t1[i].setFrom(_o0);
					break;
					
				case -1 : // _n1 - _n0
					_i0.setFrom(_f1);
					_i1.setFrom(_o0);
					
					for( var i = 0, n = array_length(_t0); i < n; i++ ) _t0[i].setFrom(_o1);
					break;
					
			}
			
			_n0.x = x1; _n0.y = y1;
			_n1.x = x0; _n1.y = y0;
			
	    	return;
    	}
    }
    
    function transferJunction(nFrom, nTo) {
    	var _toTarg = nTo.getOutput();
    	if(_toTarg == noone) return;
    	
    	for( var i = 0, n = array_length(nFrom.outputs); i < n; i++ ) {
    		var _ot = nFrom.outputs[i];
    		var _to = _ot.getJunctionTo();
    		
    		for( var j = 0, m = array_length(_to); j < m; j++ ) {
    			var _jto = _to[j];
    			if(_jto.node == nTo) continue;
    			
    			_jto.setFrom(_toTarg);
    		}
    	}
    }
    
    function transferConnection() { 
    	if(array_length(nodes_selecting) != 2) return;
    	
    	var _n0 = nodes_selecting[0];
		var _n1 = nodes_selecting[1];
    		
		     if(array_exists(_n1.getNodeFrom(), _n0)) transferJunction(_n0, _n1);
		else if(array_exists(_n0.getNodeFrom(), _n1)) transferJunction(_n1, _n0);
		else transferJunction(_n0, _n1);
    }
    
    function dropperActive(_callback) {
    	dropper_active   = true;
    	dropper_callback = _callback;
    }
    
    function setOutputGraphBG() {
    	if(!__junction_hovering) return;
    	if(__junction_hovering.connect_type != CONNECT_TYPE.output) return;
    	
    	var n = __junction_hovering.node.node_id;
    	var i = __junction_hovering.index;
    	var d = project.graphBGIndexData;
    	
    	if(d != undefined && n == d[0] && i == d[1])
    		 project.graphBGIndexData = undefined;
    	else project.graphBGIndexData = [ n, i ]
		
		RenderAll();
    }
    
    function nodePinToggle() { if(array_empty(nodes_selecting) && node_hover) project.nodePinToggle(node_hover); else array_foreach(nodes_selecting, function(n,_) /*=>*/ {return project.nodePinToggle(n)}); }
    function nodePinAdd()    { if(array_empty(nodes_selecting) && node_hover) project.nodePinAdd(node_hover);    else array_foreach(nodes_selecting, function(n,_) /*=>*/ {return project.nodePinAdd(n)});    }
    function nodePinRemove() { if(array_empty(nodes_selecting) && node_hover) project.nodePinRemove(node_hover); else array_foreach(nodes_selecting, function(n,_) /*=>*/ {return project.nodePinRemove(n)}); }
	
    ////- Pie Menu
    
    function nodeQuickPie(_context = true) {
    	if(!is(node_hovering, Node)) return;
    	
    	if(instance_exists(o_pie_menu) && o_pie_menu.active) {
    		o_pie_menu.deactivate();
    		node_focus_context = undefined;
    		return;
    	}
    	
    	var _pInp = node_hovering.pie_junctions;
    	if(array_empty(_pInp)) return;
    	
    	if(_context) {
    		node_focus_context = instanceof(node_hovering);
    		node_hovering.drawActive(1); 
    		refreshDraw(2);
    	}
    	
    	var _pmenu = [];
    	for( var i = 0, n = array_length(_pInp); i < n; i++ ) {
    		var _inp = _pInp[i];
    		
    		if(is(_inp, MenuItem))      array_push(_pmenu, _inp);
    		if(is(_inp, MenuItemGroup)) array_push(_pmenu, _inp);
    		if(is(_inp, MenuWidget))    array_push(_pmenu, _inp);
    		
    		if(is(_inp, NodeValue)) {
	    		if(!_inp.show_in_inspector) continue;
	    		var _wid = _inp.getPieWidget();
	    		array_push(_pmenu, menuWidget(_inp.getName(), _wid, function(_inp) /*=>*/ {return _inp.showValue()}, _inp));
    		}
    		
    	}
    	
		return array_empty(_pmenu)? noone : pieMenuCall($"node_action_{instanceof(node_hovering)}", _pmenu);
    }
    
    function nodePresetPie() {
    	if(!is(node_hovering, Node)) return;
    	
    	if(instance_exists(o_pie_menu) && o_pie_menu.active) {
    		o_pie_menu.deactivate();
    		return;
    	}
    	
    	var nodeType = instanceof(node_hovering);
    	if(!has(PRESETS_MAP, nodeType)) return;
    	
    	var pres = PRESETS_MAP[$ nodeType];
    	var keys = struct_get_names(pres);
		var amo  = array_length(keys);
		if(amo == 0) return;
		
    	var _pmenu = [
    		menuItem(__txt("Default"), function(_data) /*=>*/ { var p = _data.params; p.node.setPreset(p.preset); })
    			.setParam({ node: node_hovering, preset: "_default" })
		];
    	
    	for( var i = 0; i < amo; i++ ) {
    		var key = keys[i];
    		var men = menuItem(key, function(_data) /*=>*/ { var p = _data.params; p.node.setPreset(p.preset); })
    			.setParam({ node: node_hovering, preset: key });
    		
    		var preset = pres[$ key];
    		
			if(preset.content == undefined) {
				preset.content        = json_load_struct(preset.path);
				preset.thumbnail_data = struct_try_get(preset.content, "thumbnail", -1);
			}
			
    		var _thm   = preset.getThumbnail();
    		if(is_surface(_thm)) men.setSurface(_thm);
    		array_push(_pmenu, men);
    	}
    	
		return pieMenuCall($"node_preset_{instanceof(node_hovering)}", _pmenu);
    }
    
    function nodeAttributePie() {
    	if(!is(node_hovering, Node)) return;
    	
    	if(instance_exists(o_pie_menu) && o_pie_menu.active) {
    		o_pie_menu.deactivate();
    		return;
    	}
    	
    	var _node  = node_hovering;
    	var _pmenu = [];
    	
    	if(has(_node, "color_depth_editor")) array_push(_pmenu, new MenuWidget(_node.color_depth_editor[0], _node.color_depth_editor[2].clone(), _node.color_depth_editor[1] ))
    	if(has(_node, "interpolate_editor")) array_push(_pmenu, new MenuWidget(_node.interpolate_editor[0], _node.interpolate_editor[2].clone(), _node.interpolate_editor[1] ))
    	if(has(_node, "oversample_editor"))  array_push(_pmenu, new MenuWidget(_node.oversample_editor[0],  _node.oversample_editor[2].clone(),  _node.oversample_editor[1]  ))
    	
		return array_empty(_pmenu)? noone : pieMenuCall($"node_attribute_{instanceof(node_hovering)}", _pmenu);
    }
    
    ////- Serialize
    
    static serialize = function() { 
        _map = { 
            name: instanceof(self), 
            
            graph_x,
            graph_y,
            
            graph_s,
            graph_s_to,
        }; 
        
        if(!SAVING) _map.project = project;
        
        return _map;
    }
    
    static deserialize = function(data) { 
        if(struct_has(data, "project")) setProject(data.project);
        
        graph_x = struct_try_get(data, "graph_x", graph_x);
        graph_y = struct_try_get(data, "graph_y", graph_y);
        
        graph_s    = struct_try_get(data, "graph_s",    graph_s);
        graph_s_to = struct_try_get(data, "graph_s_to", graph_s_to);
        
        return self; 
    }
    
    function close() { //
        var panels = findPanels("Panel_Graph");
        
        for( var i = 0, n = array_length(panels); i < n; i++ ) {
            var _pan = panels[i];
            
            if(_pan == self) continue;
            
            if(_pan.project == project) { //Not the last panel with that project, hence not closing the project just a panel.
                panel.remove(self);
                return;
            }
        }
        
        if(!project.modified || project.readonly) {
            closeProject(project);
            return;
        }
        
        var hasDia = false;
        with(o_dialog_save) 
        	if(project == other.project) hasDia = true;
        
        if(!hasDia)  
	        with(dialogCall(o_dialog_save)) project = other.project;
    } 
    
    setProject(_project);
    initSize();
}

	////- Functions
    
function load_file_path(path, _x = undefined, _y = undefined) {
    if(!is_array(path)) path = [ path ];
    if(array_length(path) == 0) return; 
    
    _x = _x ?? (IS_CMD? 0 : PANEL_GRAPH.graph_cx);
    _y = _y ?? (IS_CMD? 0 : PANEL_GRAPH.graph_cy);
    
    var type = "others";
    
    if(array_length(path) == 1 && directory_exists(path[0]))
        type = "image";
        
	if(array_any(path, function(p,i) /*=>*/ {return file_is_image(p)})) 
		type = "image";
    
    var is_multi = type == "image" && (array_length(path) > 1 || directory_exists(path[0]));
    if(is_multi) { dialogCall(o_dialog_add_multiple_images).setPath(path); return; } 
    
    if(!IS_CMD) PANEL_GRAPH.onStepBegin();
    
    var node = noone;
    for( var i = 0, n = array_length(path); i < n; i++ ) {
        var p = path[i];
        var ext = filename_ext_raw(p);
        
        if(file_is_image(p)) {
        	if(keyboard_check_direct(vk_shift)) dialogCall(o_dialog_add_image).setPath(p);
            else node = Node_create_Image_path(_x, _y, p);
            
        } else if(string_starts_with(ext, "pxc")) { //backups pxc___ 
        	if(keyboard_check_direct(vk_shift)) dialogCall(o_dialog_add_pxc).setPath(p);
        	else LOAD_PATH(p);
        	
        } else {
	        switch(ext) {
	            case "txt"  : node = Node_create_Text_File_Read_path(_x, _y, p); break;
	            case "csv"  : node = Node_create_CSV_File_Read_path(_x, _y, p);  break;
	            
	            case "json" : 
	            	if(keyboard_check_direct(vk_shift)) dialogCall(o_dialog_add_json).setPath(p);
	                else node = Node_create_Json_File_Read_path(_x, _y, p);
	            	break;
	                
	            case "bbmodel" : node = Node_create_3D_Json_path(_x, _y, p); break;
	                
	            case "ase"      :
	            case "aseprite" : node = Node_create_ASE_File_Read_path(_x, _y, p); break;
	            
	            case "kra"  : node = Node_create_Krita_File_Read_path(_x, _y, p); break;
	            case "ora"  : node = Node_create_ORA_File_Read_path(_x, _y, p);   break;
	            
	            case "gif"  : node = Node_create_Image_gif_path(_x, _y, p);     break;
	            case "mp4"  : node = Node_create_Image_mp4_path(_x, _y, p);     break;
	            case "obj"  : node = Node_create_3D_Obj_path(_x, _y, p);        break;
	            case "wav"  : node = Node_create_WAV_File_Read_path(_x, _y, p); break;
	            case "xml"  : node = Node_create_XML_File_Read_path(_x, _y, p); break;
	            case "svg"  : node = Node_create_SVG_path(_x, _y, p);           break;
	            
	            case "pxc"  :
	            case "cpxc" : LOAD_PATH(p); break;
	            case "pxcc" : APPEND(p);    break;
	            
	            case "hex"  : 
	            case "gpl"  : 
	            case "pal"  : 
	                node = new Node_Palette(_x, _y, PANEL_GRAPH.getCurrentContext());
	                node.skipDefault()
	                node.inputs[0].setValue(loadPalette(p));
	                break;
	                
	        	case "cube" : 
	        		node = new Node_LUT(_x, _y, PANEL_GRAPH.getCurrentContext());
	                node.skipDefault()
	                node.inputs[7].setValue(p);
	                break;
	        }
        }
        
        if(!IS_CMD) PANEL_GRAPH.mouse_grid_y += 160;
    }
}

function Panel_Graph_Drop_tooltip(panel) constructor {
	self.panel   = panel;
	
	static drawTooltip = function() {
		var _drop = __txt("Import File");
		var _shft = __txt("Options") + "...";
		
		draw_set_font(f_p1);
		var w1 = string_width(_drop);
		var h1 = string_height(_drop);
		
		draw_set_font(f_p2);
		var w2 = string_width(_shft) + string_width("Shift") + ui(16);
		var h2 = string_height(_shft);
		
		var tw = max(w1, w2);
		var th = h1 + ui(8) + h2;
		var pd = ui(8);
	
		var tww = tw + pd * 2;
		var thh = th + pd * 2;
		
		TOOLTIP_SURFACE = surface_verify(TOOLTIP_SURFACE, tww, thh);
		surface_set_shader(TOOLTIP_SURFACE);
		draw_sprite_stretched(THEME.tooltip, 0, 0, 0, tww, thh);
		
		draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text);
		draw_text_add(pd, pd, _drop);
		
		draw_set_font(f_p2);
		var _hx = ui(12) + string_width("Shift");
		var _hy = ui(8) + h1 + ui(4) + h2 / 2 + ui(4);
		hotkey_draw("Shift", _hx, _hy);
		
		draw_set_text(f_p2, fa_left, fa_top, COLORS._main_text);
		draw_text_add(_hx + pd, pd + h1 + ui(6), _shft);
		surface_reset_shader();
	}
}

function GraphRefresh(_delay = undefined) { if(PANEL_GRAPH != undefined) PANEL_GRAPH.refreshDraw(_delay); }