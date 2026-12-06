#region global
	enum KEYFRAME_DRAG_TYPE {
	    move,
	    ease_in,
	    ease_out, 
	    ease_both,
	    
	    scale,
	}
	
	enum KEYFRAME_MODULATE {
		envelope,
		randomize,
	}
	
    function panel_animation_delete_key()              { CALL("animation_delete_key");              PANEL_ANIMATION.deleteKeys();                                                                        }
    function panel_animation_duplicate()               { CALL("animation_duplicate");               PANEL_ANIMATION.doDuplicate();                                                                       }
    function panel_animation_copy()                    { CALL("animation_copy");                    PANEL_ANIMATION.doCopy();                                                                            }
    function panel_animation_paste()                   { CALL("animation_paste");     if(PANEL_ANIMATION.animator_focusing != noone) PANEL_ANIMATION.doPaste(PANEL_ANIMATION.animator_focusing.prop);          }
    function panel_animation_show_nodes()              { CALL("animation_toggle_nodes");            PROJECT.animationDisplay.show_nodes  = !PROJECT.animationDisplay.show_nodes;                                           }
    function panel_animation_collapseToggle()          { CALL("animation_collapse_toggle");         PANEL_ANIMATION.collapseToggle();                                                                    }
    function panel_animation_show_hidden()             { CALL("animation_toggle_hidden");           PANEL_ANIMATION.show_hidden = !PANEL_ANIMATION.show_hidden;                                          }
    function panel_animation_toggle_default_interp()   { CALL("animation_toggle_def_intp");         PROJECT.animationDisplay.default_interpolation = (PROJECT.animationDisplay.default_interpolation + 1) % 4; }
    function panel_animation_quantize()                { CALL("animation_quantize");                PANEL_ANIMATION.doQuantize();                                                                        }
    
    function panel_animation_select_all()              { CALL("animation_select_all");              PANEL_ANIMATION.selectAllKeys();         }
    function panel_animation_edit_keyframe_value()     { CALL("animation_edit_keyframe_value");     PANEL_ANIMATION.edit_keyframe_value();   }
    function panel_animation_edit_keyframe_lock_y()    { CALL("animation_edit_lock_keyframe_y");    PANEL_ANIMATION.edit_keyframe_lock_y();  }
    function panel_animation_edit_keyframe_stagger()   { CALL("animation_stagger");                 PANEL_ANIMATION.edit_keyframe_stagger(); }
    function panel_animation_keyframe_driver()         { CALL("animation_driver");                  PANEL_ANIMATION.edit_keyframe_driver();  }
    
    function panel_animation_keyframe_align_left()     { CALL("animation_align_left");              PANEL_ANIMATION.alignKeys(fa_left);   }
    function panel_animation_keyframe_align_center()   { CALL("animation_align_center");            PANEL_ANIMATION.alignKeys(fa_center); }
    function panel_animation_keyframe_align_right()    { CALL("animation_align_right");             PANEL_ANIMATION.alignKeys(fa_right);  }
    function panel_animation_keyframe_repeat()         { CALL("animation_repeat");                  PANEL_ANIMATION.repeatKeys();         }
    function panel_animation_keyframe_distribute()     { CALL("animation_distribute");              PANEL_ANIMATION.distributeKeys();     }
    function panel_animation_keyframe_reverse()        { CALL("animation_reverse");                 PANEL_ANIMATION.reverseKeys();        }
    function panel_animation_keyframe_envelope()       { CALL("animation_envelope");                PANEL_ANIMATION.modulateKeys(KEYFRAME_MODULATE.envelope);  }
    function panel_animation_keyframe_randomize()      { CALL("animation_randomize");               PANEL_ANIMATION.modulateKeys(KEYFRAME_MODULATE.randomize); }
    
    function panel_animation_group_rename()            { CALL("animation_rename_group");            PANEL_ANIMATION.group_rename();          }
    function panel_animation_group_remove()            { CALL("animation_remove_group");            PANEL_ANIMATION.group_remove();          }
    
    function panel_animation_toggle_anim()             { CALL("animation_toggle_anim");             PANEL_ANIMATION.toggle_anim();           }
    function panel_animation_remove_anim()             { CALL("animation_remove_anim");             PANEL_ANIMATION.remove_anim();           }
    
    function panel_animation_toggle_axis()             { CALL("animation_toggle_axis");             PANEL_ANIMATION.toggle_axis();           }
    function panel_animation_separate_axis()           { CALL("animation_separate_axis");           PANEL_ANIMATION.separate_axis();         }
    function panel_animation_combine_axis()            { CALL("animation_combine_axis");            PANEL_ANIMATION.combine_axis();          }
    
    function panel_animation_dopesheet_folder()        { CALL("animation_new_folder");              PANEL_ANIMATION.dopesheet_new_folder();        }
    function panel_animation_dopesheet_folder_select() { CALL("animation_new_folder_select");       PANEL_ANIMATION.dopesheet_new_folder_select(); }
    function panel_animation_dopesheet_expand()        { CALL("animation_dopesheet_expand");        PANEL_ANIMATION.dopesheet_expand();            }
    function panel_animation_dopesheet_collapse()      { CALL("animation_dopesheet_collapse");      PANEL_ANIMATION.dopesheet_collapse();          }
    
    function panel_animation_new_folder()              { CALL("animation_new_folder");              PANEL_ANIMATION.newFolder();              }
    function panel_animation_toggle_NodeNameType(d=1)  { CALL("animation_toggle_NodeNameType");     PANEL_ANIMATION.toggleNodeNameType(d);    }
    function panel_animation_toggle_NodeLabel()        { CALL("animation_toggle_NodeLabel");        PANEL_ANIMATION.toggleNodeLabel();        }
    function panel_animation_toggle_ViewContext()      { CALL("animation_toggle_ViewContext");      PANEL_ANIMATION.toggleViewContext();      }
    function panel_animation_toggle_KeyframeOverride() { CALL("animation_toggle_KeyframeOverride"); PANEL_ANIMATION.toggleKeyframeOverride(); }
    function panel_animation_toggle_OnionSkin()        { CALL("animation_toggle_OnionSkin");        PANEL_ANIMATION.toggleOnionSkin();        }
    
    function panel_animation_keys_move()               { CALL("animation_keys_move");               PANEL_ANIMATION.transformKeys_Move();     }
    function panel_animation_keys_scale()              { CALL("animation_keys_scale");              PANEL_ANIMATION.transformKeys_Scale();    }
    function panel_animation_keys_ease_both()          { CALL("animation_keys_ease_both");          PANEL_ANIMATION.transformKeys_Ease(0b11); }
    function panel_animation_keys_ease_start()         { CALL("animation_keys_ease_start");         PANEL_ANIMATION.transformKeys_Ease(0b10); }
    function panel_animation_keys_ease_end()           { CALL("animation_keys_ease_end");           PANEL_ANIMATION.transformKeys_Ease(0b01); }
    function panel_animation_keys_ease_toggle()        { CALL("animation_keys_ease_toggle");        PANEL_ANIMATION.transformKeys_Toggle();   }
    
    function panel_animation_transfer_ease()           { CALL("animation_transfer_ease");           PANEL_ANIMATION.transferEase();  }
    
    function panel_animation_region_create()           { CALL("animation_region_create");           PANEL_ANIMATION.region_create(); }
    function panel_animation_region_clear()            { CALL("animation_region_clear");            PANEL_ANIMATION.region_clear();  }
    
    function panel_animation_analyze_toggle()          { CALL("animation_analyze_toggle");          PANEL_ANIMATION.animation_analyze = !PANEL_ANIMATION.animation_analyze; }
    
	function __fnInit_Dopesheet() {
		var an = "Animation";
		var n  = MOD_KEY.none;
		var c  = MOD_KEY.ctrl;
		var s  = MOD_KEY.shift;
		var a  = MOD_KEY.alt;
		
		registerFunction(an, "Delete keys",        vk_delete,  n,  panel_animation_delete_key     ).setMenu("animation_delete_keys")
        registerFunction(an, "Duplicate",          "D",        c,  panel_animation_duplicate      ).setMenu("animation_duplicate", THEME.duplicate)
        registerFunction(an, "Copy",               "C",        c,  panel_animation_copy           ).setMenu("animation_copy",      THEME.copy)
        registerFunction(an, "Paste",              "V",        c,  panel_animation_paste          ).setMenu("animation_paste",     THEME.paste)
        registerFunction(an, "Collapse Toggle",    "C",        n,  panel_animation_collapseToggle ).setMenu("animation_collapse_toggle")
        registerFunction(an, "Toggle Nodes",       "H",        n,  panel_animation_show_nodes     ).setMenu("animation_toggle_nodes")
        
        registerFunction(an, "Select All Keys",    "A", c, panel_animation_select_all             ).setMenu("animation_select_all",          )
        registerFunction(an, "Edit Keyframe Value","",  n, panel_animation_edit_keyframe_value    ).setMenu("animation_edit_keyframe_value", )
        registerFunction(an, "Toggle Keyframe Y",  "",  n, panel_animation_edit_keyframe_lock_y   ).setMenu("animation_lock_keyframe_y",     )
        registerFunction(an, "Driver...",          "",  n, panel_animation_keyframe_driver        ).setMenu("animation_driver",              )
        
        registerFunction(an, "Align Left",         "A", n, panel_animation_keyframe_align_left    ).setMenu("animation_align_left"   )
        registerFunction(an, "Align Center",       "",  n, panel_animation_keyframe_align_center  ).setMenu("animation_align_center" )
        registerFunction(an, "Align Right",        "",  n, panel_animation_keyframe_align_right   ).setMenu("animation_align_right"  )
        
        registerFunction(an, "Quantize Keys",      "Q", n, panel_animation_quantize               ).setMenu("animation_quantize")
        registerFunction(an, "Stagger Keys",       "",  n, panel_animation_edit_keyframe_stagger  ).setMenu("animation_stagger",     )
        registerFunction(an, "Repeat Keys",        "R", n, panel_animation_keyframe_repeat        ).setMenu("animation_repeat"       )
        registerFunction(an, "Distribute Keys",    "D", n, panel_animation_keyframe_distribute    ).setMenu("animation_distribute"   )
        registerFunction(an, "Reverse Keys",       "I", n, panel_animation_keyframe_reverse       ).setMenu("animation_reverse"      )
        registerFunction(an, "Envelope Keys",      "",  n, panel_animation_keyframe_envelope      ).setMenu("animation_envelope"     )
        registerFunction(an, "Randomize Keys",     "",  n, panel_animation_keyframe_randomize     ).setMenu("animation_randomize"    )
        
        registerFunction(an, "Rename Group",          "", n, panel_animation_group_rename         ).setMenu("animation_rename_group",        )
        registerFunction(an, "Remove Group",          "", n, panel_animation_group_remove         ).setMenu("animation_remove_group",        THEME.cross)
        registerFunction(an, "Toggle Animation",      "", n, panel_animation_toggle_anim          ).setMenu("animation_toggle_anim",         )
        registerFunction(an, "Remove Animation",      "", n, panel_animation_remove_anim          ).setMenu("animation_remove_anim",         )
        registerFunction(an, "Separate/Combine Axis", "", n, panel_animation_toggle_axis          ).setMenu("animation_toggle_axis",         )
        registerFunction(an, "Separate Axis",         "", n, panel_animation_separate_axis        ).setMenu("animation_separate_axis",       )
        registerFunction(an, "Combine Axis",          "", n, panel_animation_combine_axis         ).setMenu("animation_combine_axis",        )
        
        registerFunction(an, "New Folder",                "", n, panel_animation_dopesheet_folder        ).setMenu("animation_new_folder",        THEME.folder     )
        registerFunction(an, "New Folder From Selection", "", n, panel_animation_dopesheet_folder_select ).setMenu("animation_new_folder_select", THEME.folder_sel )
        registerFunction(an, "Expand All",                "", n, panel_animation_dopesheet_expand        ).setMenu("animation_dopesheet_expand"   )
        registerFunction(an, "Collapse All",              "", n, panel_animation_dopesheet_collapse      ).setMenu("animation_dopesheet_collapse" )
        
        registerFunction(an, "Move Keys",            "G", n, panel_animation_keys_move            ).setMenu("animation_keys_move"        )
        registerFunction(an, "Scale Keys",           "S", n, panel_animation_keys_scale           ).setMenu("animation_keys_scale"       )
        registerFunction(an, "Ease Keys",            "E", n, panel_animation_keys_ease_both       ).setMenu("animation_keys_ease"        )
        registerFunction(an, "Ease Keys Start",      "[", n, panel_animation_keys_ease_start      ).setMenu("animation_keys_ease_start"  )
        registerFunction(an, "Ease Keys End",        "]", n, panel_animation_keys_ease_end        ).setMenu("animation_keys_ease_end"    )
        registerFunction(an, "Interpolation Toggle", "E", s, panel_animation_keys_ease_toggle     ).setMenu("animation_keys_ease_toggle" )
        registerFunction(an, "Transfer Easing",      "",  n, panel_animation_transfer_ease        ).setMenu("animation_transfer_ease"    )
        
        registerFunction(an, "Create Region",        "",  n, panel_animation_region_create        ).setMenu("animation_region_create"    )
        registerFunction(an, "Remove All Regions",   "",  n, panel_animation_region_clear         ).setMenu("animation_region_clear"     )
        
        registerFunction(an, "View Settings...",     "",  n, function() /*=>*/ {return dialogPanelCall(new Panel_Animation_View_Setting())}).setMenu("animation_view_settings", THEME.icon_visible_setting)
        
        registerFunction(an, "Toggle Default Interpolation", "", n, panel_animation_toggle_default_interp )
        	.setMenu("animation_toggle_default_intp", THEME.keyframe_def_intp).setSpriteInd(function() /*=>*/ {return PROJECT.animationDisplay.default_interpolation} )
        	.setTooltip(new tooltipSelector("Default Interpolation", [ "Linear", "Ease", "Smooth", "Hold" ])).setScroll()
        
        registerFunction(an, "Toggle Hidden",      "S", s,  panel_animation_show_hidden    )
        	.setMenu("animation_toggle_hidden", THEME.timeline_hide_24).setSpriteInd(function() /*=>*/ {return PANEL_ANIMATION.show_hidden} )
        	.setColorFn(function() /*=>*/ {return PANEL_ANIMATION.show_hidden? COLORS._main_icon : COLORS._main_accent} )
        
        registerFunction(an, "Node Name Display", "", n, panel_animation_toggle_NodeNameType    )
        	.setMenu("animation_toggle_NodeNameType",     THEME.node_name_type    ).setSpriteInd(function() /*=>*/ {return PROJECT.animationDisplay.node_name_type} )
        	.setTooltip(new tooltipSelector("Name Display", [
	            __txt("panel_animation_name_full", "Full name"),
	            __txt("panel_animation_name_type", "Node type"),
	            __txt("panel_animation_name_only", "Node name"),
	        ])).setScroll()
	        
        registerFunction(an, "Show Node Name",    "", n, panel_animation_toggle_NodeLabel       )
        	.setMenu("animation_toggle_NodeLabel",        THEME.visible           ).setSpriteInd(function() /*=>*/ {return PROJECT.animationDisplay.show_nodes}     )
        	
        registerFunction(an, "Toggle View Context", "", n, panel_animation_toggle_ViewContext   )
        	.setMenu("animation_toggle_ViewContext",      THEME.animation_context_global ).setSpriteInd(function() /*=>*/ {return PROJECT.animationDisplay.view_context}  )
        	.setTooltip(new tooltipSelector("View Context", [
	            __txt("All"),
	            __txt("Current and Children"),
	            __txt("Current Only"),
	            __txt("Selection Only"),
	        ]))
        	
        registerFunction(an, "Override Keyframe", "", n, panel_animation_toggle_KeyframeOverride)
        	.setMenu("animation_toggle_KeyframeOverride", THEME.keyframe_override ).setSpriteInd(function() /*=>*/ {return PREFERENCES.panel_animation_key_override} )
        	
        registerFunction(an, "Onion Skin",        "", n, panel_animation_toggle_OnionSkin       )
        	.setMenu("animation_toggle_OnionSkin",        THEME.onion_skin        ).setSpriteInd(function() /*=>*/ {return PROJECT.onion_skin.enabled}     )
        
	}
#endregion

function Panel_Animation_Dopesheet() {
	#region ---- Dimension ----
		tool_width_drag  = false;
	    tool_width_start = 0;
	    tool_width_mx    = 0;
	    tool_width_exp   = ui(320);
	    
	    is_scrolling = false;
	    scroll_my    = 0;
        scroll_sy    = 0;
                    
		dopesheet_y        = 0;
	    dopesheet_y_to     = 0;
	    dopesheet_y_max    = 0;
	    dopesheet_dragging = noone;
	    dopesheet_drag_mx  = 0;
	    
	    dopesheet_w            = w - tool_width;
        dopesheet_h            = h - timeline_h - ui(20);
        dopesheet_surface      = noone;
        dopesheet_name_surface = noone;
        
        mouse_on_timeline      = false;
    #endregion
	
	#region ---- Timeline ----
		tb_frame = textBox_Number(function(t) /*=>*/ {return PROJECT.animator.setFrame(round(t) -1)})
			.setFont(f_p3).setAlign(fa_left).setBoxColor(CDEF.main_mdwhite)
			.setLabelAlign(fa_right).setLabelColor(CDEF.main_mdwhite)
			.setTooltip(__txt("Frame"));
		
		tb_framerate = textBox_Number(function(t) /*=>*/ { PROJECT.animator.framerate = t; })
			.setFont(f_p3).setBoxColor(CDEF.main_mdwhite)
			.setTooltip(__txt("Framerate"));
		
		timeline_stretch      = 0;
        timeline_stretch_sx   = 0;
        timeline_stretch_mx   = 0;
        timeline_draggable    = true;
        timeline_frame_typing = false;
    	
    	scroll_s = sprite_get_width(THEME.ui_scrollbar);
        scroll_w = scroll_s;
        
        timeline_snap_points  = [];
        timeline_snap_line    = undefined;
        
        timeline_content_dragging   = undefined;
        timeline_content_drag_type  = 0;
        timeline_content_drag_dx    = 0;
		timeline_content_drag_mx    = 0;
		timeline_content_drag_range = [0,0];
		
		marker_dragging = undefined;
	#endregion
	
    #region ---- Keyframes ----
        keyframe_dragging      = noone;
        keyframe_drag_type     = -1;
        keyframe_dragout       = false;
        keyframe_dragging_mx   = 0;
        keyframe_drag_mx       = 0;
        keyframe_drag_my       = 0;
        keyframe_drag_sv       = 0;
        keyframe_drag_st       = 0;
        
        keyframe_selecting     = [];
        keyframe_selecting_f   = noone;
        keyframe_selecting_l   = noone;
    	_keyframe_selecting_f  = noone;
        _keyframe_selecting_l  = noone;
        
        keyframe_boxable       = true;
        keyframe_boxing        = false;
        keyframe_box_sel       = undefined;
        keyframe_box_sx        = -1;
        keyframe_box_sy        = -1;
        
        keyframe_graph_surface = noone;
        _graph_key_hover       = noone;
        _graph_key_hover_index = noone;
        _graph_key_hover_array = noone;
        _graph_key_hover_x     = noone;
        _graph_key_hover_y     = noone;
        graph_key_hover        = noone;
        graph_key_hover_index  = noone;
        graph_key_hover_array  = noone;
        graph_key_hover_range  = noone;
        
        edit_ease_lock_y       = true;
        graph_key_drag         = noone;
        graph_key_drag_index   = noone;
        graph_key_drag_array   = noone;
        graph_key_drag_range   = [0,1];
        graph_key_drag_value   = 0;
        graph_key_drag_yrange  = 1;
        
        graph_key_mx = 0;
        graph_key_my = 0;
        graph_key_sx = 0;
        graph_key_sy = 0;
    	
    	value_hovering = noone;
    	
        animator_hovering = noone;
        animator_focusing = noone;
        
        show_value = false;
        
        anim_toggle_key       = 0;
        anim_toggle_key_hover = undefined;
    #endregion
    
    #region ---- Display ---- 
        tooltip_loop_prop   = noone;
        tooltip_loop_type   = new tooltipSelector(__txt("panel_animation_looping_mode", "Looping mode"), global.junctionEndName);
        
        tooltip_action      = "";
        tooltip_action_time = 0;
    #endregion
    
    #region ---- Analyze ----     
        animation_analyze   = false;
        
        analyze_velocity    =  true;
        analyze_delta_pixel = false;
    #endregion
    
    #region ---- Graph ----
    	graph_height_dragging = noone;
    	graph_height_drag_sy  = 0;
    	graph_height_drag_my  = 0;
    	
    	graph_range_edit_tb   = textBox_Number(function(v) /*=>*/ {
    		if(graph_range_editing == undefined) return;
    		
    		var rng = graph_range_editing.attributes.graph_range;
    		rng[graph_range_edit_side] = v;
    		
    		rng[0] = min(rng[0], rng[1]);
    		rng[1] = max(rng[0], rng[1]);
    		graph_range_editing = undefined;
    		
    	}).setFont(f_p4).setAlign(fa_left).setPadding(ui(4));
    		
    	graph_range_editing   = undefined;
    	graph_range_edit_side = 0;
    #endregion
    
    #region ---- Item Hover ----
    	 item_selectings  = [];
    	_item_selectings  = [];
    	
    	 item_hovering    = noone;
    	_item_hovering    = noone;
    	
         item_dragging    = noone;
        _item_dragging    = noone;
        item_draggings    = [];
         
        item_dragging_mx  = noone;
        item_dragging_my  = noone;
        item_dragging_dx  = noone;
        item_dragging_dy  = noone;
        
        hovering_folder   = noone;
        hovering_order    = noone;
    #endregion
    
	#region ---- Draw ----
        bar_total_w     = 1;
        bar_total_shift = 1;
        
        top_frame_height = ui(24);
        region_height    = ui(16);
        topbar_height    = top_frame_height;
        
        anim_region_hovering  = undefined;
        drawSelectorInit();
	#endregion

    #region ---- Mouse Actions ----
    	globalvar __anim_hide_holding; __anim_hide_holding = undefined;
    	
        stagger_mode  = 0;
        stagger_index = 0;
    
	    on_end_dragging_anim = noone;
	    onion_dragging       = noone;
	    prev_cache           = array_create(GLOBAL_TOTAL_FRAMES);
	    copy_clipboard       = [];
	    
	    __keyframe_editing   = noone;
	    
	    modulate_animator    = noone;
	    modulate_type        = KEYFRAME_MODULATE.envelope;
	    modulate_keys        = [];
	    modulate_range       = [ 0, GLOBAL_TOTAL_FRAMES ];
	    modulate_value_range = [ 0, 0 ];
	    modulate_fade_anchor = [ 0, 0 ];
	    modulate_fade        = [ 0, 0 ];
	    modulate_curve       = CURVE_DEF_01;
	    
	    modulate_drag    = 0;
	    modulate_drag_mx = 0;
	    
	    transform_modes    = noone;
	    transform_mode_mod = 0;
	    transform_anim     = [];
	    transform_keys     = [];
	    transform_key_time = [];
	    transform_mouse_x  = 0;
	    transform_start_x  = 0;
	    
	    rename_object   = undefined;
	    tb_rename = textBox_Text(function(t) /*=>*/ { 
	    	if(rename_object == undefined) return; 
	    	rename_object.doRename(t);
	    	
	    	rename_object.renaming  = false; 
	    	rename_object.tb_rename = undefined; 
	    	rename_object = undefined; 
	    }).setFont(f_p3).setHide(2);
	    
	    tooltip_hidden = new tooltipHotkey(__txt("Toggle Hidden"), "Animation", "Toggle Hidden");
	    
	    tooltip_mark_togg = new tooltipHotkey(__txt( "Toggle Marker"        ), "Animation", "Toggle Marker"   );
	    tooltip_mark_prev = new tooltipHotkey(__txt( "Goto Previous Marker" ), "",          "Previous Marker" );
	    tooltip_mark_next = new tooltipHotkey(__txt( "Goto Next Marker"     ), "",          "Next Marker"     );
	    
	#endregion
	
    #region ---- Actions ----
    	__selecting_key_highlight = noone;
    	
        function edit_keyframe_value()   { if(array_empty(keyframe_selecting)) return; editKeyFrame(keyframe_selecting[0]); }
        function edit_keyframe_lock_y()  { array_foreach(keyframe_selecting, function(k) /*=>*/ { k.ease_y_lock = !k.ease_y_lock; });   }
        
        function edit_keyframe_stagger() { stagger_mode = 1; }
        function edit_keyframe_driver()  { 
        	var panel = new Panel_Keyframe_Driver();
        	var dx = x;
        	var dy = y - ui(8);
    		dialogPanelCall(panel, dx, dy, { anchor: ANCHOR.bottom | ANCHOR.left }); 
        }
        
        function dopesheet_new_folder()        { 
        	var _con = PROJECT.timelines.cloneData();
        	var _dir = new timelineItemGroup(); 
        	PROJECT.timelines.addItem(_dir); 
        	
        	recordAction(ACTION_TYPE.custom, function(_data, _undo) /*=>*/ {
        		var _con = PROJECT.timelines.cloneData();
        		PROJECT.timelines.setData(_data.content);
        		_data.content = _con;
        	}, { content: _con });
        }
        	
        function dopesheet_new_folder_select() {
        	var _con = PROJECT.timelines.cloneData(); 
        	var _dir = new timelineItemGroup(); 
        	PROJECT.timelines.addItem(_dir); 
        	
        	var _nodes = PANEL_GRAPH.nodes_selecting;
        	for( var i = 0, n = array_length(_nodes); i < n; i++ ) {
        		var _node = _nodes[i];
        		if(!_node.active || !_node.isAnimated()) continue;
        		
        		var _item = _node.timeline_item;
	        	_item.removeSelf();
                array_push(_dir.contents, _item);
                _item.parent = _dir;
        	}
        	
        	recordAction(ACTION_TYPE.custom, function(_data, _undo) /*=>*/ {
        		var _con = PROJECT.timelines.cloneData();
        		PROJECT.timelines.setData(_data.content);
        		_data.content = _con;
        	}, { content: _con });
        }
        
        function dopesheet_expand()      { for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) timeline_contents[i].item.show = true;  }
        function dopesheet_collapse()    { for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) timeline_contents[i].item.show = false; }
        
        function group_rename()  { run_in(1, function() /*=>*/ { context_selecting_item.item.rename(); }); }
        function group_remove()  { context_selecting_item.item.destroy();                      }
        
        function toggle_anim()   { context_selecting_prop.setAnim(!context_selecting_prop.is_anim); }
        function remove_anim()   { context_selecting_prop.setAnim(false); }
        
        function toggle_axis()   { context_selecting_prop.toggleAxisSeparation(); }
        function separate_axis() { context_selecting_prop.separateAxis();         }
        function combine_axis()  { context_selecting_prop.combineAxis();          }
        
	    context_selecting_item = noone;
	    context_selecting_prop = noone;
	    
	    function setSelectingItemColor(color) { if(context_selecting_item == noone) return; context_selecting_item.item.setColor(color); }
    	
    	function selectAllKeys() {
    		keyframe_selecting = [];
    		
    		for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
	            var _cont = timeline_contents[i];
	            if( _cont.type != "node") continue;
	            
	            var _node  = _cont.node;
	            var _anims = _cont.animations;
	            
	            for( var j = 0, m = array_length(_anims); j < m; j++ ) {
                    var _anim = _anims[j];
                    array_append(keyframe_selecting, _anim.values);
	            }
    		}
    	}
    	
    #endregion
    
    #region ++++ Sidebar ++++
    	global.menuItems_animation_sidebar = [
    		"animation_toggle_default_intp", 
    		{ cond: "graph_select_node",     items: [ "animation_new_folder_select" ], items_inv: [ "animation_new_folder" ] },
			"animation_toggle_ViewContext",
			"animation_toggle_NodeNameType",
			"animation_toggle_NodeLabel",
			"animation_toggle_KeyframeOverride",
			"animation_toggle_OnionSkin",
			"animation_view_settings",
		];
		
    	global.menuItems_animation_sidebar_context = [
    		"animation_edit_sidebar", 
    		"animation_reset_sidebar", 
		];
    #endregion
    
    #region ++++ Context Menu ++++
    	global.menuItems_animation_keyframe = [
	    	"animation_keyframe_color",
	    	-1,
	        "animation_edit_keyframe_value",
	        "animation_group_ease_in",
	        "animation_group_ease_out",
	        -1,
	        "animation_group_align",
	        "animation_driver",
	        "animation_reverse",
	        "animation_stagger",
	        "animation_envelope",
	        -1,
	        "animation_delete_keys",
	        "animation_duplicate",
	        "animation_copy",
	        "animation_paste",
	        -1, 
	        "animation_transfer_ease",
	    ];
	    
	    global.menuItems_animation_keyframe_empty = [
	        "animation_paste",
			-1,
			"animation_marker_add",
			"animation_marker_remove",
			"animation_marker_clear",
			-1,
			"animation_region_create",
			"animation_region_clear",
	    ];
	    
	    global.menuItems_animation_name_empty = [
	        "animation_new_folder",
	        "animation_new_folder_select",
	        -1,
	        "animation_dopesheet_expand", 
			"animation_dopesheet_collapse", 
	    ];
	    
	    global.menuItems_animation_name_item = [
	        "animation_group_label_color",
	        -1,
	        "animation_new_folder",
	        "animation_new_folder_select",
	        -1,
	        "animation_dopesheet_expand", 
			"animation_dopesheet_collapse", 
	    ];
	    
	    global.menuItems_animation_name_group = [
	        "animation_group_label_color",
	        "animation_rename_group",
	        "animation_remove_group",
	        -1,
	        "animation_new_folder",
	        "animation_new_folder_select",
	        -1,
	        "animation_dopesheet_expand", 
			"animation_dopesheet_collapse", 
	    ];
	    
	    global.menuItems_animation_name_prop = [
	        "animation_remove_anim",
	        -1,
	        
	        "animation_new_folder",
	        "animation_new_folder_select",
	        -1,
	        "animation_dopesheet_expand", 
			"animation_dopesheet_collapse", 
	    ];
	    
	    global.menuItems_animation_name_prop_axis = [
	    	"animation_remove_anim",
	        "animation_toggle_axis",
	    ];
	    
	    global.menuItems_animation_header_shy = [
	        "animation_toggle_hidden",
	    ];
	    
    #endregion ++++ context menu ++++
    
    ////- Interaction
    
    __collapse = false;
    function collapseToggle() {
        PANEL_ANIMATION.__collapse = !PANEL_ANIMATION.__collapse;
    
        for( var i = 0, n = array_length(PANEL_ANIMATION.timeline_contents); i < n; i++ )
            PANEL_ANIMATION.timeline_contents[i].item.show = PANEL_ANIMATION.__collapse;
    }
    
    function dopeSheet_TimelineScrub() {
        var bar_int_x = min(bar_x + bar_w, bar_x + bar_total_shift);
        var pad = ui(6);
        
        if(timeline_scubbing) {
            var rfrm = (mx - bar_x - timeline_shift) / timeline_scale - 1;
            if(!key_mod_press(KCONTROL) && !PREFERENCES.panel_animation_overflow) 
            	rfrm = clamp(rfrm, 0, GLOBAL_TOTAL_FRAMES - 1);
            
            PROJECT.animator.setFrame(rfrm, !key_mod_press(ALT));
            
            timeline_show_time  = GLOBAL_CURRENT_FRAME;
            if(timeline_show_time != _scrub_frame)
                _scrub_frame = timeline_show_time;
                
	        if(mouse_lrelease())
	            timeline_scubbing = false;
        }
        
        if(timeline_frame_typing) {
        	if(timeline_stretch == 0 && KEYBOARD_NUMBER != undefined) {
        		var rfrm = KEYBOARD_NUMBER - 1;
            	PROJECT.animator.setFrame(rfrm);
            	focusTimeline();
        	}
        	
        	if(KEYBOARD_ENTER || keyboard_check_pressed(vk_escape) || mouse_lpress()) {
        		timeline_stretch      = 0; 
        		timeline_frame_typing = false;
        	}
        	
        } else if(pHOVER) {
        	var _hov = point_in_rectangle(mx, my, bar_x, pad, min(bar_x + bar_w, bar_int_x), pad + ui(16));
        	
            if(timeline_draggable && _hov) { // Top bar
        		addCurrentHotkey("Timeline", [[ "Double Click", "Type Frame" ]]);
        		
            	if(DOUBLE_CLICK) {
					timeline_frame_typing = true;
            		KEYBOARD_RESET
            		
            	} else if(mouse_lpress(pFOCUS) && !key_mod_press_any()) {
                    timeline_scubbing = true;
                    timeline_scub_st  = GLOBAL_CURRENT_FRAME;
                    _scrub_frame      = timeline_scub_st;
                    KEYBOARD_RESET
            	}
            }
        }
        
        timeline_draggable = true;
    }
    
    function dopeSheet_TimelineStretch() {
    	var stx = bar_total_shift;
        var sty = ui(10);
        var pad = ui(6);
        
        var msx = mx - bar_x;
        var msy = my - pad;
        
        var len = timeline_frame_typing? (KEYBOARD_NUMBER != undefined? KEYBOARD_NUMBER : timeline_stretch_sx) :
                                         (round((mx - bar_x - timeline_shift) / timeline_scale));
            len = max(1, len);
        
        if(timeline_stretch == 1) {
            setTOOLTIP(__txt("panel_animation_length", "Animation length") + $" {len}");
            GLOBAL_TOTAL_FRAMES = len;
            
            timeline_draggable = false;
            if(mouse_lrelease()) {
            	UNDO_HOLDING = false;
            	if(!timeline_frame_typing)
            		timeline_stretch = 0;
            }
            return;
        } 
        
        if(timeline_stretch == 2) {
            setTOOLTIP(__txt("panel_animation_length", "Animation length") + $" {len}");
            var _len = GLOBAL_TOTAL_FRAMES;
            GLOBAL_TOTAL_FRAMES = len;
            
            if(_len != len) {
                for (var m = 0, n = array_length(PROJECT.allNodes); m < n; m++) {
                    var _node = PROJECT.allNodes[m];
                    if(!_node || !_node.active) continue;
                    
                    for(var i = 0, o = array_length(_node.inputs); i < o; i++) {
                        var in = _node.inputs[i];
                        if(!in.is_anim) continue;
                        
                        for(var j = 0, p = array_length(in.animator.values); j < p; j++) {
                            var t = in.animator.values[j];
                            t.time = t.ratio * (len - 1);
                            if(PREFERENCES.panel_animation_quan_scale)
                            	t.time = round(t.time);
                        }
                        
                        if(!in.sep_axis) continue;
                        
                        var _anims = in.getAnimators();
                        for(var k = 0, p = array_length(_anims); k < p; k++ )
                        for(var j = 0, q = array_length(_anims[k].values); j < q; j++) {
                            var t = _anims[k].values[j];
                            t.time = t.ratio * (len - 1);
                            if(PREFERENCES.panel_animation_quan_scale)
                            	t.time = round(t.time);
                        }
                    }
                }
            }
            
            timeline_draggable = false;
            if(mouse_lrelease()) {
            	UNDO_HOLDING = false;
            	
        		if(!timeline_frame_typing){
	            	timeline_stretch = 0;
	            	if(PREFERENCES.panel_animation_key_override)
            		for (var m = 0, n = array_length(PROJECT.allNodes); m < n; m++) {
	                    var _node = PROJECT.allNodes[m];
	                    if(!_node || !_node.active) continue;
	                    
	                    for(var i = 0, o = array_length(_node.inputs); i < o; i++) {
	                        var in = _node.inputs[i];
	                        if(!in.is_anim) continue;
	                        
	                        for(var j = array_length(in.animator.values) - 1; j >= 1; j--) {
	                            var t0 = in.animator.values[j-1];
	                            var t1 = in.animator.values[j  ];
	                            
	                            if(t0.time == t1.time) array_delete(in.animator.values, j, 1);
	                        }
	                        
	                        in.animator.updateKeyMap();
	                        
	                        if(!in.sep_axis) continue;
	                        var _anims = in.getAnimators();
	                        for(var k = 0, p = array_length(_anims); k < p; k++ ) {
		                        for(var j = array_length(_anims[k].values) - 1; j >= 1; j--) {
		                            var t0 = _anims[k].values[j-1];
		                            var t1 = _anims[k].values[j  ];
		                            
	                            	if(t0.time == t1.time) array_delete(_anims[k].values, j, 1);
		                        }
		                        
		                        _anims[k].updateKeyMap();
	                        }
	                    }
	                }
        		}
            }
            return;
        } 
        
        if(!GLOBAL_IS_PLAYING && pHOVER && point_in_circle(msx, msy, stx, sty, sty)) {
        	addCurrentHotkey("Timeline Stretch", [[ key_get_name(0, MOD_KEY.ctrl), "Adjust Length" ], [ key_get_name(0, MOD_KEY.alt), "Stretch" ]]);
        	
        	if(key_mod_press(ALT)) {
                setTOOLTIP(__txt("panel_animation_stretch", "Stretch animation"));
        		
                if(DOUBLE_CLICK) {
                	timeline_stretch      = 2;
                    timeline_stretch_sx   = GLOBAL_TOTAL_FRAMES;
                	timeline_frame_typing = true;
                	KEYBOARD_RESET
                	
                } else if(mouse_lpress(pFOCUS)) {
                    timeline_stretch    = 2;
                    timeline_stretch_mx = msx;
                    timeline_stretch_sx = GLOBAL_TOTAL_FRAMES;
                }
                
                if(timeline_stretch == 2) {
                    recordAction_variable_change(PROJECT.animator, "frames_total", PROJECT.animator.frames_total);
                    
                	for (var m = 0, n = array_length(PROJECT.allNodes); m < n; m++) {
	                    var _node = PROJECT.allNodes[m];
	                    if(!_node || !_node.active) continue;
	                    
	                    for(var i = 0; i < array_length(_node.inputs); i++) {
	                        var in = _node.inputs[i];
	                        if(!in.is_anim) continue;
	                        
	                        for(var j = 0; j < array_length(in.animator.values); j++) {
	                        	var kf = in.animator.values[j];
	                            kf.calcRatio();
	                            recordAction_variable_change(kf, "time", kf.time);
	                        }
	                        
	                        if(!in.sep_axis) continue;
	                        
	                        var _anims = in.getAnimators();
	                        for(var k = 0; k < array_length(_anims); k++ )
	                        for(var j = 0; j < array_length(_anims[k].values); j++) {
	                        	var kf = _anims[k].values[j];
	                            kf.calcRatio();
	                            recordAction_variable_change(kf, "time", kf.time);
	                        }
	                    }
	                }
	                
	                UNDO_HOLDING = true;
                }
                
            } else if(key_mod_press(KCONTROL)) {
                setTOOLTIP(__txt("panel_animation_adjust_length", "Adjust animation length"));
        		
                if(DOUBLE_CLICK) {
                	timeline_stretch      = 1;
                    timeline_stretch_sx   = GLOBAL_TOTAL_FRAMES;
                	timeline_frame_typing = true;
                	KEYBOARD_RESET
                	
                } else if(mouse_lpress(pFOCUS)) {
                    recordAction_variable_change(PROJECT.animator, "frames_total", PROJECT.animator.frames_total);
                    
                    timeline_stretch    = 1;
                    timeline_stretch_mx = msx;
                    timeline_stretch_sx = GLOBAL_TOTAL_FRAMES;
	                UNDO_HOLDING = true;
                }
            }
        }
    }
    
    function renameObject(obj) { 
    	rename_object = obj; 
    	rename_object.renaming = true;
    	
    	return tb_rename; 
    }
    
    ////- Editing
    
    function editKeyFrame(keyframe, _x = mouse_mx + ui(8), _y = mouse_my + ui(8)) {
        var _prop = keyframe.anim.prop;
        var _wid  = _prop.getEditWidget();
        __keyframe_editing = keyframe;
        
        switch(_prop.type) {
            case VALUE_TYPE.color : 
                switch(_prop.display_type) {
                	
                    case VALUE_DISPLAY.palette : 
                        var dia = dialogCall(o_dialog_palette);
                        if(dia) {
		        			dia.setDefault(keyframe.value);
		        			dia.setApply(function(val) /*=>*/ { 
		        				__keyframe_editing.value = val; 
		        				__keyframe_editing.anim.node.triggerRender(); 
		        			});
		        			dia.setDrop(_wid);
                        }
                        break;
                    
                    default :
                    	colorSelectorCall(keyframe.value, function(c) /*=>*/ { 
                        	__keyframe_editing.value = c; 
                        	__keyframe_editing.anim.node.triggerRender(); 
                        }).setDrop(_wid);
                        break;
                }
                break;
            
            case VALUE_TYPE.gradient : 
            	var dia = dialogCall(o_dialog_gradient);
            	if(dia) {
	                dia.setDefault(keyframe.value.clone());
		            dia.setApply(function(val) /*=>*/ { __keyframe_editing.value = val; });
		            dia.setDrop(_wid);
            	}
                break;
                
            default : 
                dialogCall(o_dialog_value_editor, _x, _y).setKey(keyframe);
        }
    }
    
    function deleteKeys() {
    	array_foreach(keyframe_selecting, function(k,i) /*=>*/ {return k.anim.removeKey(k)});
        keyframe_selecting = [];
    }
    
    function transformKeys_Move() {
    	if(transform_modes != noone || array_empty(keyframe_selecting)) { transform_modes = noone; return; }
    	
    	transform_modes    = "move";
    	transform_keys     = array_clone(keyframe_selecting, 1);
    	transform_anim     = [];
    	transform_key_time = [];
    	transform_mouse_x  = mx;
    	
    	for( var i = 0, n = array_length(transform_keys); i < n; i++ ) {
    		var k = transform_keys[i];
    		array_push(transform_anim, k.anim)
    		transform_key_time[i] = k.time;
    	}
    	
    	array_unique_ext(transform_anim);
    	KEYBOARD_RESET
    }
    
    function transformKeys_Scale() {
    	if(transform_modes != noone || array_empty(keyframe_selecting)) { transform_modes = noone; return; }
    	
    	transform_modes    = "scale";
    	transform_keys     = array_clone(keyframe_selecting, 1);
    	transform_anim     = [];
    	transform_key_time = [];
    	transform_mouse_x  = mx;
    	transform_start_x  = 0;
    	
    	for( var i = 0, n = array_length(transform_keys); i < n; i++ ) {
    		var k = transform_keys[i];
    		array_push(transform_anim, k.anim)
    		transform_key_time[i] = k.time;
    		transform_start_x += k.time;
    	}
    	
    	transform_start_x /= n;
    	
    	array_unique_ext(transform_anim);
    	KEYBOARD_RESET
    }
    
    function transformKeys_Ease(_side = 0b11, _reset = false) {
    	if(transform_modes != noone || array_empty(keyframe_selecting)) { transform_modes = noone; return; }
    	
    	transform_modes    = "ease";
    	transform_mode_mod = _side;
    	transform_keys     = array_clone(keyframe_selecting, 1);
    	transform_anim     = [];
    	transform_key_time = [];
    	transform_mouse_x  = mx;
    	
    	for( var i = 0, n = array_length(transform_keys); i < n; i++ ) {
    		var k = transform_keys[i];
    		recordAction_variable_change( k, "ease_in"  );
    		recordAction_variable_change( k, "ease_out" );
    		
    		array_push(transform_anim, k.anim)
    		transform_key_time[i] = _reset? [0,0] : [k.ease_in[0],k.ease_out[0]];
    	}
    	
    	array_unique_ext(transform_anim);
    	KEYBOARD_RESET
    }
    
    function transformKeys_Toggle() {
    	if(array_empty(keyframe_selecting)) return;
    	
    	var _k = keyframe_selecting[0];
    	var _y = _k.ease_in_type;
    	
    	switch(_y) {
    		case CURVE_TYPE.linear : 
    			array_foreach(keyframe_selecting, function(k,i) /*=>*/ { 
    				k.ease_in_type  = CURVE_TYPE.bezier; k.ease_in  = [1,1]; 
    				k.ease_out_type = CURVE_TYPE.bezier; k.ease_out = [1,0]; 
    			});
    			break;
			
			case CURVE_TYPE.bezier : 
    			array_foreach(keyframe_selecting, function(k,i) /*=>*/ { 
    				k.ease_in_type  = CURVE_TYPE.catmulrom;
    				k.ease_out_type = CURVE_TYPE.catmulrom;
    			});
    			break;
			
			case CURVE_TYPE.catmulrom : 
    			array_foreach(keyframe_selecting, function(k,i) /*=>*/ { 
    				k.ease_in_type  = CURVE_TYPE.cut;
    				k.ease_out_type = CURVE_TYPE.cut;
    			});
    			break;
			
			case CURVE_TYPE.cut : 
    			array_foreach(keyframe_selecting, function(k,i) /*=>*/ { 
    				k.ease_in_type  = CURVE_TYPE.linear; k.ease_in  = [0,1]; 
    				k.ease_out_type = CURVE_TYPE.linear; k.ease_out = [0,0]; 
    			});
    			break;
			
    	}
    }
    
    function transformKeys() {
    	if(transform_modes == noone) return;
    	
    	switch(transform_modes) {
    		case "move" :
    			var dx = (mx - transform_mouse_x) / timeline_scale;
    			if(KEYBOARD_NUMBER != undefined) 
    				dx = KEYBOARD_NUMBER;
    			
    			for( var i = 0, n = array_length(transform_keys); i < n; i++ ) {
    				var _time = transform_key_time[i] + dx;
    				    _time = round(_time);
    				    
		    		transform_keys[i].time = _time;
		    	}
    			break;
    		
    		case "scale" :
    			var sx = bar_x + timeline_shift + transform_start_x * timeline_scale;
    			var dx = (mx - sx) / (transform_mouse_x - sx);
    			
    			if(KEYBOARD_NUMBER != undefined) 
    				dx = KEYBOARD_NUMBER;
    				
    			for( var i = 0, n = array_length(transform_keys); i < n; i++ ) {
    				var _time = transform_start_x + (transform_key_time[i] - transform_start_x) * dx;
    				    _time = round(_time);
    				    
		    		transform_keys[i].time = _time;
		    	}
    			break;
    			
    		case "ease":
    			var dx = (mx - transform_mouse_x) / timeline_scale / 2;
    			if(transform_mode_mod == 0b10) dx = -dx;
    			
    			for( var i = 0, n = array_length(transform_keys); i < n; i++ ) {
    				var k = transform_keys[i];
    				
				    if(transform_mode_mod & 0b10) {
    					var e = transform_key_time[i][0] + dx;
    					    e = clamp(e, 0, 2);
					    
			    		k.ease_in[0]   = e;
			    		k.ease_in_type = e == 0? CURVE_TYPE.linear : CURVE_TYPE.bezier;
				    }
				    
				    if(transform_mode_mod & 0b01) {
    					var e = transform_key_time[i][1] + dx;
    					    e = clamp(e, 0, 2);
					    
			    		k.ease_out[0]   = e;
						k.ease_out_type = e == 0? CURVE_TYPE.linear : CURVE_TYPE.bezier;
				    }
		    	}
    			break;
    	}
    	
    	if(mouse_press(mb_any) || key_press(vk_enter)) {
    		run_in(1, function() /*=>*/ { transform_modes = noone; });
    		for( var i = 0, n = array_length(transform_anim); i < n; i++ )
	    		transform_anim[i].updateKeyMap();
    	}
    }
    
    ////- Draw Graph
    
    function drawDopesheet_Graph_Line_Modulate_Envelope(mmx, mmy, _gy0, _gy1) {
    	var _mod_st = modulate_range[0];
    	var _mod_ed = modulate_range[1];
    	
    	var _mod_x0 = timeline_shift + (_mod_st + 1) * timeline_scale;
    	var _mod_x1 = timeline_shift + (_mod_ed + 1) * timeline_scale;
    	var _gyc    = (_gy0 + _gy1) / 2;
    	var _hov    = point_in_rectangle(mmx, mmy, _mod_x0, _gy0, _mod_x1, _gy1);
    	
    	var _mod_fade_st = modulate_fade[0];
    	var _mod_fade_ed = modulate_fade[1];
    	
		var _mod_f0 = _mod_x0 + _mod_fade_st * timeline_scale;
		var _mod_f1 = _mod_x1 - _mod_fade_ed * timeline_scale;
		
    	drawSelector(_mod_x0, _gy0, _mod_x1, _gy1, COLORS._main_icon, .5, false);
    	drawSelector(_mod_f0, _gy0, _mod_f1, _gy1, COLORS._main_value_positive, .75, false);
    	
    	var _hovSt = pHOVER && point_in_rectangle(mmx, mmy, _mod_f0 - ui(12), _gy0, _mod_f0 + ui(12), _gy1);
    	var _hovEd = pHOVER && point_in_rectangle(mmx, mmy, _mod_f1 - ui(12), _gy0, _mod_f1 + ui(12), _gy1);
		
		draw_set_color(_hovSt? COLORS._main_value_positive : COLORS._main_icon); draw_line_round(_mod_f0,   _gyc - ui(6), _mod_f0,   _gyc + ui(8), ui(3));
		draw_set_color(_hovEd? COLORS._main_value_positive : COLORS._main_icon); draw_line_round(_mod_f1-1, _gyc - ui(6), _mod_f1-1, _gyc + ui(8), ui(3));
		
    	draw_set_color(COLORS._main_icon);
    	if(_mod_fade_st > 0) draw_line(_mod_x0, lerp(_gy1, _gy0, modulate_fade_anchor[0]), _mod_f0, _gy0);
    	if(_mod_fade_ed > 0) draw_line(_mod_f1, _gy0, _mod_x1, lerp(_gy1, _gy0, modulate_fade_anchor[1]));
    	
    	if(modulate_drag == 1) {
    		modulate_fade[0] = max(0, mmx - _mod_x0) / timeline_scale;
    		modulate_fade_anchor[0] = clamp(1 - (mmy - _gy0) / (_gy1 - _gy0), 0, 1);
    		
    		if(mouse_lrelease()) modulate_drag = 0;
    	}
    	
    	if(modulate_drag == -1) {
    		modulate_fade[1] = max(0, _mod_x1 - mmx) / timeline_scale;
    		modulate_fade_anchor[1] = clamp(1 - (mmy - _gy0) / (_gy1 - _gy0), 0, 1);
    		
    		if(mouse_lrelease()) modulate_drag = 0;
    	}
    	
    	var _mod_inf_st = _mod_st + _mod_fade_st;
    	var _mod_inf_ed = _mod_ed + _mod_fade_ed;
    	var _inf, _anc;
    	
    	for( var i = 0, n = array_length(modulate_keys); i < n; i++ ) {
    		var _modulate_keys = modulate_keys[i];
    		var _key = _modulate_keys[0];
    		var _ori = _modulate_keys[1];
    		var _val = _ori.value;
    		
    		if(is_numeric(_val)) {
	    		if(_mod_fade_st > 0) {
	    			_inf = clamp((_key.time - _mod_st) / _mod_fade_st, 0, 1);
	    			_anc = lerp(modulate_value_range[0], modulate_value_range[1], modulate_fade_anchor[0]);
	    			_val = lerp(_anc, _val, _inf);
	    		}
	    		
	    		if(_mod_fade_ed > 0) {
	    			_inf = clamp((_mod_ed - _key.time) / _mod_fade_ed, 0, 1);
	    			_anc = lerp(modulate_value_range[0], modulate_value_range[1], modulate_fade_anchor[1]);
	    			_val = lerp(_anc, _val, _inf);
	    		}
	    		
    		} else if(is_array(_val)) {
    			_val = array_clone(_ori.value);
    			
    			for( var j = 0, m = array_length(_val); j < m; j++ ) {
    				if(_mod_fade_st > 0) {
		    			_inf = clamp((_key.time - _mod_st) / _mod_fade_st, 0, 1);
		    			_anc = lerp(modulate_value_range[0], modulate_value_range[1], modulate_fade_anchor[0]);
		    			_val[j] = lerp(_anc, _val[j], _inf);
		    		}
		    		
		    		if(_mod_fade_ed > 0) {
		    			_inf = clamp((_mod_ed - _key.time) / _mod_fade_ed, 0, 1);
		    			_anc = lerp(modulate_value_range[0], modulate_value_range[1], modulate_fade_anchor[1]);
		    			_val[j] = lerp(_anc, _val[j], _inf);
		    		}
    			}
    		}
    		
    		_key.value = _val;
    	}
    	
    	if(mouse_lpress()) {
    		if(_hovSt) {
    			modulate_drag    = 1;
    			modulate_drag_mx = mmx;
    			
    		} else if(_hovEd) {
    			modulate_drag    = -1;
    			modulate_drag_mx = mmx;
    			
    		} else if(!_hov) modulate_animator = noone;
    	}
    }
    
    function drawDopesheet_Graph_Line_Modulate_Randomize(mmx, mmy, _gy0, _gy1) {
    	var _mod_st = modulate_range[0];
    	var _mod_ed = modulate_range[1];
    	
    	var _mod_x0 = timeline_shift + (_mod_st + 1) * timeline_scale;
    	var _mod_x1 = timeline_shift + (_mod_ed + 1) * timeline_scale;
    	var _gyc    = (_gy0 + _gy1) / 2;
    	var _hov    = point_in_rectangle(mmx, mmy, _mod_x0, _gy0, _mod_x1, _gy1);
    	
    	drawSelector(_mod_x0, _gy0, _mod_x1, _gy1, COLORS._main_icon, .5, false);
    	
    	if(mouse_lpress()) {
    		if(!_hov) modulate_animator = noone;
    	}
    }
    
    function drawDopesheet_Graph_Line_Modulate(mmx, mmy, _gy0, _gy1) {
    	keyframe_boxable = false;
    	
    	switch(modulate_type) {
    		case KEYFRAME_MODULATE.envelope  : return drawDopesheet_Graph_Line_Modulate_Envelope(mmx, mmy, _gy0, _gy1);
    		case KEYFRAME_MODULATE.randomize : return drawDopesheet_Graph_Line_Modulate_Randomize(mmx, mmy, _gy0, _gy1);
    	}
    	
    }
    
    function drawDopesheet_Graph_Line(animator, key_y, msx, msy) { 
    	if(modulate_animator != noone && modulate_animator != animator) return noone;
        var hovering = noone;
        prop = animator.prop;
        
        _gh  = ui(prop.attributes.graph_h - 16);
        _gy0 = ui(8);
        _gy1 = _gy0 + _gh;
        
        mmx  = msx;
        mmy  = msy - (key_y + ui(6));
        
        vals     = animator.values;
        kamo     = array_length(vals);
        valArray = is_array(vals[0].value);
        
        _gy_val_min = prop.attributes.graph_range[0];
		_gy_val_max = prop.attributes.graph_range[1];
        _range      = prop.prev_graph_range;
        _onEnd      = prop.on_end;
		    
        prop.graph_draw_y[0] = _gy0 + (key_y + ui(8));
        prop.graph_draw_y[1] = _gy1 + (key_y + ui(8));
        
        val_rng  = (_gy_val_max - _gy_val_min) / (_gy1 - _gy0);
        val_irng = (_gy0 - _gy1) / (_gy_val_max - _gy_val_min);
        
        ox = 0;
        nx = 0;
        ny = noone;
        
        baseC = c_white;
        _oy   = vals[0].value;
        
        var scis = gpu_get_scissor();
        
        var sx0 = max(0, timeline_shift);
        var sy0 = 0;
        var sx1 = min(w, timeline_shift + GLOBAL_TOTAL_FRAMES * timeline_scale);
        var sy1 = h;
        gpu_set_scissor(sx0, sy0, sx1 - sx0, sy1 - sy0);
        
        #region Draw line in between
	        if(!valArray) _oy = [ _oy ];
        	
	        ss = array_length(_oy);
	        oy = array_create(ss);
	        for( var ki = 0; ki < ss; ki++ ) oy[ki] = _gy1 + (_oy[ki] - _gy_val_min) * val_irng;
        	
	        function drawGraphKey(k, tOff = 0, color = baseC, k1 = k+1) {
	        	var _kv, _kn, sy;
	        	var _keys;
	        	
	        	var key_curr = vals[k];
	            var key_next = vals[k1];
	            var reverse  = k1 < k;
	            var key_prev, key_aftr;
	            
	            if(k1 > k) {
	                if(_onEnd == KEYFRAME_END.wrap) {
						key_prev = vals[pmod(k-1, kamo)];
						key_aftr = vals[(k1+1) % kamo];
						
	                } else {
	                	key_prev = vals[max(k-1, 0)];
	                	key_aftr = vals[min(k1+1, kamo-1)];
	                	
	                }
					
	            } else {
	            	if(_onEnd == KEYFRAME_END.wrap) {
						key_prev = vals[pmod(k1-1, kamo)];
						key_aftr = vals[(k+1) % kamo];
						
	                } else {
	                	key_prev = vals[max(k1-1, 0)];
	                	key_aftr = vals[min(k+1, kamo-1)];
	                	
	                }
					
	            }
	            
	            var tCurr = key_curr.time + tOff;
	            var tNext = key_next.time + tOff;
	            
	            var t  = key_curr.dopesheet_x + tOff * timeline_scale;
	            var dx = tNext - tCurr;
	            if(dx == 0) return;
	            
	            if(key_curr.driverObject != undefined) { // driver
	                nx    = (tCurr + 1) * timeline_scale + timeline_shift;
	                _keys = [ key_prev, key_curr, key_next, key_aftr ];
						
	                for( var _time = tCurr; _time <= tNext; _time++ ) {
	                    var rat = (_time - tCurr) / (tNext - tCurr);
	                    
	                    _kv = key_curr.driverObject.apply(_time, key_curr, key_next, prop.lerpAnimSmooth(_keys, rat), rat, animator);
	                    if(!valArray) _kv = [ _kv ];
	                    
	                    for( var ki = 0; ki < array_length(_kv); ki++ ) {
	                        var cc = COLORS.panel_animation_graph_line;
	                        if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
	                        else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
	                        
	                        cc = colorMultiplyRGB(cc, color); 
	                        draw_set_color(cc);
	                        
	                        ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
	                        
	                        if(_time == tCurr) draw_line(nx, oy[ki], nx, ny[ki]);
	                        else               draw_line(ox, oy[ki], nx, ny[ki]);
	                            
	                        oy[ki] = ny[ki];
	                        
		                    _range[0] = min(_range[0], _kv[ki]);
		                    _range[1] = max(_range[1], _kv[ki]);
	                    }
	                    
	                    ox  = nx;
	                    nx += timeline_scale;
	                }
	                
	            } else if(key_next.ease_in_type == CURVE_TYPE.cut) { // hold draw
	            	nx  = (tNext + 1) * timeline_scale + timeline_shift;
	                
	                _kv = key_curr.value;
	                _kn = key_next.value;
	                
	                if(!valArray) { _kv = [ _kv ]; _kn = [ _kn ]; }
	                
	                var kn = min(array_length(_kv), array_length(_kn));
	                for( var ki = 0; ki < kn; ki++ ) {
	                    var cc = COLORS.panel_animation_graph_line;
	                    if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
	                    else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
	                    
	                    cc = colorMultiplyRGB(cc, color); 
	                    draw_set_color(cc);
	                    
	                    ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
	                    
	                    if(array_length(oy) > ki) draw_line(t, oy[ki], t, ny[ki]);
	                    oy[ki] = ny[ki];
	                    
	                    ny[ki] = _gy1 + (_kn[ki] - _gy_val_min) * val_irng;
	                    
	                    draw_line( t, oy[ki], nx, oy[ki]);
	                    draw_line(nx, oy[ki], nx, ny[ki]);
	                    oy[ki] = ny[ki];
	                    
	                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
	                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
	                }
	                
	                ox = nx;
	                
	            } else if(key_curr.ease_out_type == CURVE_TYPE.linear && key_next.ease_in_type == CURVE_TYPE.linear) { // linear draw
	                nx  = (tNext + 1) * timeline_scale + timeline_shift;
	                
	                _kv = key_curr.value;
	                _kn = key_next.value;
	                
	                if(!valArray) { _kv = [ _kv ]; _kn = [ _kn ]; }
	                
	                var kn = min(array_length(_kv), array_length(_kn));
	                for( var ki = 0; ki < kn; ki++ ) {
	                    var cc = COLORS.panel_animation_graph_line;
	                         if(valArray)      cc = array_safe_get(COLORS.axis, ki, cc);
	                    else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
	                    
	                    cc = colorMultiplyRGB(cc, color);
	                    draw_set_color(cc);
	                    
	                    ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
	                    
	                    if(array_length(oy) > ki) draw_line(t, oy[ki], t, ny[ki]);
	                    oy[ki] = ny[ki];
	                    
	                    ny[ki] = _gy1 + (_kn[ki] - _gy_val_min) * val_irng;
	                    
	                    var x0 = min(t, nx);
	                    var x1 = max(t, nx);
	                    
	                    draw_line(x0, oy[ki], x1, ny[ki]);
	                    oy[ki] = ny[ki];
	                    
	                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
	                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
	                }
	                
	                ox = nx;
	                
	            } else { // Bezier easing
	                var _step   = abs(1 / dx);
	                var _catmul = key_curr.ease_out_type == CURVE_TYPE.catmulrom || key_next.ease_in_type == CURVE_TYPE.catmulrom;
	                var __v = 0, __i = 0;
	                
	                _keys = [ key_prev, key_curr, key_next, key_aftr ];
					
	                for( var _r = 0; _r <= 1; _r += _step ) {
	                	rr  = reverse? 1 - _r : _r;
	                    nx  = t + _r * dx * timeline_scale;
	                    
	                    _kv = key_curr.value;
	                    _kn = key_next.value;
	            		
	            		if(!valArray) { _kv = [_kv]; _kn = [_kn]; }
	            		
	                	var kn = min(array_length(_kv), array_length(_kn));
	                    for( var ki = 0; ki < kn; ki++ ) {
	                        var cc = COLORS.panel_animation_graph_line;
	                        if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
	                        else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
	                        
	                        cc = colorMultiplyRGB(cc, color); 
	                        draw_set_color(cc);
	                        
	                        if(_catmul) {
								if(valArray) __v = lerp_catmul(key_prev.value[ki], key_curr.value[ki], key_next.value[ki], key_aftr.value[ki], rr);
								else         __v = lerp_catmul(key_prev.value,     key_curr.value,     key_next.value,     key_aftr.value,     rr);
								
	                        } else {
		                        __i = KeyframeInterpolate(key_curr, key_next, rr);
		                        __v = lerp(_kv[ki], _kn[ki], __i);
	                        }
	                        
	                        ny[ki] = _gy1 + (__v - _gy_val_min) * val_irng;
	                        
	                        if(_r > 0) draw_line(ox, oy[ki], nx, ny[ki]);
	                        
	                        oy[ki] = ny[ki];
	                        
		                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
		                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
	                    }
	                    
	                    ox = nx;
	                    
	                }
	            }
	        }
	        
	        for(var k = 0; k < kamo - 1; k++)
	            drawGraphKey(k);
        #endregion
        
        #region Draw line outside animation range
        if(kamo > 0) {
        	switch(_onEnd) {
        		case KEYFRAME_END.hold :
        		case KEYFRAME_END.loop : 
				case KEYFRAME_END.ping : 
					/// Line before first frame
		            var key_first = animator.values[0];
		            var t_first  = (key_first.time + 1) * timeline_scale + timeline_shift;
		            
		            _kv = key_first.value;
		            if(!valArray) _kv = [ _kv ];
		            
		            for( var ki = 0, kn = array_length(_kv); ki < kn; ki++ ) {
		                var cc = COLORS.panel_animation_graph_line;
		                if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
		                else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
		                    
		                cc = colorMultiplyRGB(cc, COLORS._main_icon); 
		                draw_set_color(cc);
		                
		                sy = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
		                draw_line(0, sy, t_first, sy);
		                    
		                if(array_length(animator.values) == 1) oy[ki] = sy;
		            }
					break;
    		}
        	
    		/// Line after last frame
        	if(_onEnd == KEYFRAME_END.hold || kamo == 1) {
	            var key_last = array_last(animator.values);
	            var t_last = (key_last.time + 1) * timeline_scale + timeline_shift;
	                
	            if(key_last.time < GLOBAL_TOTAL_FRAMES) {
	                if(key_last.driverObject != undefined) {
	                    nx = t_last;
	                    
	                    for( var _time = key_last.time; _time < GLOBAL_TOTAL_FRAMES; _time++ ) {
	                        _kv = key_last.driverObject.apply(_time, key_last);
	                        if(!valArray) _kv = [ _kv ];
	                        
	                        for( var ki = 0, kn = array_length(_kv); ki < kn; ki++ ) {
	                            var cc = COLORS.panel_animation_graph_line;
	                            
	                                 if(valArray)      cc = array_safe_get(COLORS.axis, ki, cc);
	                            else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
	                            
	                            cc = colorMultiplyRGB(cc, COLORS._main_icon);
	                            draw_set_color(cc);
	                            
	                            ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
	                            
	                            if(_time == key_last.time)
	                                draw_line(t_last, oy[ki], t_last, ny[ki]);
	                            else 
	                                draw_line(ox, oy[ki], nx, ny[ki]);
	                            
	                            oy[ki] = ny[ki];
	                            
			                    _range[0] = min(_range[0], _kv[ki]);
			                    _range[1] = max(_range[1], _kv[ki]);
	                        }
	                        
	                        ox  = nx;
	                        nx += timeline_scale;
	                    }
	                    
	                } else {
	                    _kv = key_last.value;
	                    if(!valArray) _kv = [ _kv ];
	                    
	                    for( var ki = 0, kn = array_length(_kv); ki < kn; ki++ ) {
	                        var cc = COLORS.panel_animation_graph_line;
	                        
	                             if(valArray)      cc = array_safe_get(COLORS.axis, ki, cc);
	                        else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
	                        
	                        cc = colorMultiplyRGB(cc, COLORS._main_icon); 
	                        draw_set_color(cc);
	                        
	                        ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
	                        
	                        draw_line(t_last, oy[ki], t_last, ny[ki]);
	                        draw_line(t_last, ny[ki], bar_total_shift, ny[ki]);
	                        
		                    _range[0] = min(_range[0], _kv[ki]);
		                    _range[1] = max(_range[1], _kv[ki]);
	                    }
	                }
	            }
        	}
        	
        	if(kamo > 1)
	        switch(_onEnd) {
	        	case KEYFRAME_END.loop : 
	        		var _loopRng = prop.loop_range;
	        		
	        		var _lKidSt = _loopRng == -1? 0 : kamo - 1 - _loopRng;
	        		var _lKidEd = kamo - 1;
	        		
	        		var _lKeySt = vals[_lKidSt];
	        		var _lKeyEd = vals[_lKidEd];
	        		
	        		var _loopTim = _lKeyEd.time - _lKeySt.time;
	        		if(_loopTim < 1) break;
	        		
	        		var _prjTime = GLOBAL_TOTAL_FRAMES - _lKeyEd.time;
	        		var _loopAmo = ceil(_prjTime / _loopTim);
	        		
	        		for( var i = 0; i < _loopAmo; i++ ) {
	        			var offs = _lKeyEd.time - _lKeySt.time + i * _loopTim;
	        			for( var k = _lKidSt; k < _lKidEd; k++ )
	        				drawGraphKey(k, offs, COLORS._main_icon);
	        		}
	        		break;
	        	
	        	case KEYFRAME_END.ping : 
	        		var _loopRng = prop.loop_range;
	        		
	        		var _lKidSt = _loopRng == -1? 0 : kamo - 1 - _loopRng;
	        		var _lKidEd = kamo - 1;
	        		
	        		var _lKeySt = vals[_lKidSt];
	        		var _lKeyEd = vals[_lKidEd];
	        		
	        		var _loopTim = _lKeyEd.time - _lKeySt.time;
	        		var _pingTim = _loopTim * 2;
	        		
	        		if(_loopTim < 1) break;
	        		
	        		var _prjTime = GLOBAL_TOTAL_FRAMES - _lKeyEd.time;
	        		var _loopAmo = ceil(_prjTime / _pingTim);
	        		
	        		for( var i = 0; i < _loopAmo; i++ ) {
        				var offs = _lKeyEd.time - _lKeySt.time + i * _pingTim;
	        			
	        			for( var k = _lKidEd; k > _lKidSt; k-- ) {
	        				oy = [];
	        				var _off = offs + (_lKeyEd.time - vals[k-1].time) * 2 - (vals[k].time - vals[k-1].time) - _loopTim;
	        				drawGraphKey(k, _off, COLORS._main_icon, k-1);
	        			}
	        			
	        			offs += _loopTim;
	        			for( var k = _lKidSt; k < _lKidEd; k++ ) {
	        				oy = [];
	        				drawGraphKey(k, offs, COLORS._main_icon);
	        			}
	        				
	        		}
	        		break;
	        		
	        	case KEYFRAME_END.wrap :
	        		#region draw before
		        		var _kv, _kn, sy;
			        	var _keys;
			        	
			        	var key_curr = vals[kamo-1];
			            var key_next = vals[0];
						var key_prev = vals[kamo-2];
						var key_aftr = vals[1];
						
			            var tCurr = key_curr.time - GLOBAL_TOTAL_FRAMES;
			            var tNext = key_next.time;
			            
			            var t  = key_curr.dopesheet_x - GLOBAL_TOTAL_FRAMES * timeline_scale;
			            var dx = tNext - tCurr;
			            
			            if(key_next.ease_in_type == CURVE_TYPE.cut) { // hold draw
			            	nx  = (tNext + 1) * timeline_scale + timeline_shift;
			                
			                _kv = key_curr.value;
			                _kn = key_next.value;
			                
			                if(!valArray) { _kv = [ _kv ]; _kn = [ _kn ]; }
			                
			                var kn = min(array_length(_kv), array_length(_kn));
			                for( var ki = 0; ki < kn; ki++ ) {
			                    var cc = COLORS.panel_animation_graph_line;
			                    if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
			                    else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
			                    
			                    cc = colorMultiplyRGB(cc, COLORS._main_icon); 
			                    draw_set_color(cc);
			                    
			                    ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
			                    
			                    if(array_length(oy) > ki) draw_line(t, oy[ki], t, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    ny[ki] = _gy1 + (_kn[ki] - _gy_val_min) * val_irng;
			                    
			                    draw_line( t, oy[ki], nx, oy[ki]);
			                    draw_line(nx, oy[ki], nx, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
			                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
			                }
			                
			                ox = nx;
			                
			            } else if(key_curr.ease_out_type == CURVE_TYPE.linear && key_next.ease_in_type == CURVE_TYPE.linear) { // linear draw
			                nx  = (tNext + 1) * timeline_scale + timeline_shift;
			                
			                _kv = key_curr.value;
			                _kn = key_next.value;
			                
			                if(!valArray) { _kv = [ _kv ]; _kn = [ _kn ]; }
			                
			                var kn = min(array_length(_kv), array_length(_kn));
			                for( var ki = 0; ki < kn; ki++ ) {
			                    var cc = COLORS.panel_animation_graph_line;
			                         if(valArray)      cc = array_safe_get(COLORS.axis, ki, cc);
			                    else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
			                    
			                    cc = colorMultiplyRGB(cc, COLORS._main_icon);
			                    draw_set_color(cc);
			                    
			                    ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
			                    
			                    if(array_length(oy) > ki) draw_line(t, oy[ki], t, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    ny[ki] = _gy1 + (_kn[ki] - _gy_val_min) * val_irng;
			                    
			                    var x0 = min(t, nx);
			                    var x1 = max(t, nx);
			                    
			                    draw_line(x0, oy[ki], x1, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
			                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
			                }
			                
			                ox = nx;
			                
			            } else { // Bezier easing
			                var _step   = abs(1 / dx);
			                var _catmul = key_curr.ease_out_type == CURVE_TYPE.catmulrom || key_next.ease_in_type == CURVE_TYPE.catmulrom;
			                var __v = 0, __i = 0;
			                
			                _keys = [ key_prev, key_curr, key_next, key_aftr ];
							
			                for( var _r = 0; _r <= 1; _r += _step ) {
			                	rr  = _r;
			                    nx  = t + _r * dx * timeline_scale;
			                    
			                    _kv = key_curr.value;
			                    _kn = key_next.value;
			            		
			            		if(!valArray) { _kv = [_kv]; _kn = [_kn]; }
			            		
			                	var kn = min(array_length(_kv), array_length(_kn));
			                    for( var ki = 0; ki < kn; ki++ ) {
			                        var cc = COLORS.panel_animation_graph_line;
			                        if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
			                        else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
			                        
			                        cc = colorMultiplyRGB(cc, COLORS._main_icon); 
			                        draw_set_color(cc);
			                        
			                        if(_catmul) {
										if(valArray) __v = lerp_catmul(key_prev.value[ki], key_curr.value[ki], key_next.value[ki], key_aftr.value[ki], rr);
										else         __v = lerp_catmul(key_prev.value,     key_curr.value,     key_next.value,     key_aftr.value,     rr);
										
			                        } else {
				                        __i = KeyframeInterpolate(key_curr, key_next, rr);
				                        __v = lerp(_kv[ki], _kn[ki], __i);
			                        }
			                        
			                        ny[ki] = _gy1 + (__v - _gy_val_min) * val_irng;
			                        
			                        if(_r > 0) draw_line(ox, oy[ki], nx, ny[ki]);
			                        
			                        oy[ki] = ny[ki];
			                        
				                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
				                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
			                    }
			                    
			                    ox = nx;
			                    
			                }
			            }
	        		#endregion
	        		
	        		#region draw after
		        		var _kv, _kn, sy;
			        	var _keys;
			        	
			        	var key_curr = vals[kamo-1];
			            var key_next = vals[0];
						var key_prev = vals[kamo-2];
						var key_aftr = vals[1];
						
			            var tCurr = key_curr.time;
			            var tNext = key_next.time + GLOBAL_TOTAL_FRAMES;
			            
			            var t  = key_curr.dopesheet_x;
			            var dx = tNext - tCurr;
			            
			            if(key_next.ease_in_type == CURVE_TYPE.cut) { // hold draw
			            	nx  = (tNext + 1) * timeline_scale + timeline_shift;
			                
			                _kv = key_curr.value;
			                _kn = key_next.value;
			                
			                if(!valArray) { _kv = [ _kv ]; _kn = [ _kn ]; }
			                
			                var kn = min(array_length(_kv), array_length(_kn));
			                for( var ki = 0; ki < kn; ki++ ) {
			                    var cc = COLORS.panel_animation_graph_line;
			                    if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
			                    else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
			                    
			                    cc = colorMultiplyRGB(cc, COLORS._main_icon); 
			                    draw_set_color(cc);
			                    
			                    ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
			                    
			                    if(array_length(oy) > ki) draw_line(t, oy[ki], t, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    ny[ki] = _gy1 + (_kn[ki] - _gy_val_min) * val_irng;
			                    
			                    draw_line( t, oy[ki], nx, oy[ki]);
			                    draw_line(nx, oy[ki], nx, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
			                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
			                }
			                
			                ox = nx;
			                
			            } else if(key_curr.ease_out_type == CURVE_TYPE.linear && key_next.ease_in_type == CURVE_TYPE.linear) { // linear draw
			                nx  = (tNext + 1) * timeline_scale + timeline_shift;
			                
			                _kv = key_curr.value;
			                _kn = key_next.value;
			                
			                if(!valArray) { _kv = [ _kv ]; _kn = [ _kn ]; }
			                
			                var kn = min(array_length(_kv), array_length(_kn));
			                for( var ki = 0; ki < kn; ki++ ) {
			                    var cc = COLORS.panel_animation_graph_line;
			                         if(valArray)      cc = array_safe_get(COLORS.axis, ki, cc);
			                    else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
			                    
			                    cc = colorMultiplyRGB(cc, COLORS._main_icon);
			                    draw_set_color(cc);
			                    
			                    ny[ki] = _gy1 + (_kv[ki] - _gy_val_min) * val_irng;
			                    
			                    if(array_length(oy) > ki) draw_line(t, oy[ki], t, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    ny[ki] = _gy1 + (_kn[ki] - _gy_val_min) * val_irng;
			                    
			                    var x0 = min(t, nx);
			                    var x1 = max(t, nx);
			                    
			                    draw_line(x0, oy[ki], x1, ny[ki]);
			                    oy[ki] = ny[ki];
			                    
			                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
			                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
			                }
			                
			                ox = nx;
			                
			            } else { // Bezier easing
			                var _step   = abs(1 / dx);
			                var _catmul = key_curr.ease_out_type == CURVE_TYPE.catmulrom || key_next.ease_in_type == CURVE_TYPE.catmulrom;
			                var __v = 0, __i = 0;
			                
			                _keys = [ key_prev, key_curr, key_next, key_aftr ];
							
			                for( var _r = 0; _r <= 1; _r += _step ) {
			                	rr  = _r;
			                    nx  = t + _r * dx * timeline_scale;
			                    
			                    _kv = key_curr.value;
			                    _kn = key_next.value;
			            		
			            		if(!valArray) { _kv = [_kv]; _kn = [_kn]; }
			            		
			                	var kn = min(array_length(_kv), array_length(_kn));
			                    for( var ki = 0; ki < kn; ki++ ) {
			                        var cc = COLORS.panel_animation_graph_line;
			                        if(valArray)           cc = array_safe_get(COLORS.axis, ki, cc);
			                        else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
			                        
			                        cc = colorMultiplyRGB(cc, COLORS._main_icon); 
			                        draw_set_color(cc);
			                        
			                        if(_catmul) {
										if(valArray) __v = lerp_catmul(key_prev.value[ki], key_curr.value[ki], key_next.value[ki], key_aftr.value[ki], rr);
										else         __v = lerp_catmul(key_prev.value,     key_curr.value,     key_next.value,     key_aftr.value,     rr);
										
			                        } else {
				                        __i = KeyframeInterpolate(key_curr, key_next, rr);
				                        __v = lerp(_kv[ki], _kn[ki], __i);
			                        }
			                        
			                        ny[ki] = _gy1 + (__v - _gy_val_min) * val_irng;
			                        
			                        if(_r > 0) draw_line(ox, oy[ki], nx, ny[ki]);
			                        
			                        oy[ki] = ny[ki];
			                        
				                    _range[0] = min(_range[0], _kv[ki], _kn[ki]);
				                    _range[1] = max(_range[1], _kv[ki], _kn[ki]);
			                    }
			                    
			                    ox = nx;
			                    
			                }
			            }
	        		#endregion
	        		
	        		break;
	        }
        }
		#endregion
		
		gpu_set_scissor(scis);
		
        var rr = ui(8);
        
        if(modulate_animator == noone)
        for(var i = 0; i < kamo; i++) { // draw key
            var key = animator.values[i];
            var px  = key.dopesheet_x;
            var v   = valArray? key.value : [key.value];
            
            var ei  = key.ease_in;
            var eo  = key.ease_out;
            
            var spBef = /*i > 0?        key.time - animator.values[i-1].time : */2;
            var spAft = /*i < kamo - 1? animator.values[i+1].time - key.time : */2;
            
            ix  = px - ei[0] * timeline_scale * spBef;
            ox  = px + eo[0] * timeline_scale * spAft;
            
            for (var j = 0, m = array_length(v); j < m; j++) {
                py = _gy1 + (v[j] - _gy_val_min) * val_irng;
                
                iy = py + (1 - ei[1]) / val_rng;
                oy = py - (    eo[1]) / val_rng;
                
                var cc = COLORS.panel_animation_keyease_unselected;
                
                if(ei[0] != 0 && key.ease_in_type == CURVE_TYPE.bezier) {
                    var _hv = (graph_key_hover == key && ( graph_key_hover_index == KEYFRAME_DRAG_TYPE.ease_in || graph_key_hover_index == KEYFRAME_DRAG_TYPE.ease_both)) || 
                              (graph_key_drag  == key && ( graph_key_drag_index  == KEYFRAME_DRAG_TYPE.ease_in || graph_key_drag_index  == KEYFRAME_DRAG_TYPE.ease_both));
                    
                    draw_set_color(_hv? COLORS._main_accent : cc);
                    draw_line(ix, iy, px, py);
                    draw_sprite_ui_uniform(THEME.circle, 0, ix, iy, .75, _hv? COLORS._main_accent : cc);
                    
                    if(point_in_circle(mmx, mmy, ix, iy, rr)) {
                        _graph_key_hover       = key;
                        _graph_key_hover_index = KEYFRAME_DRAG_TYPE.ease_in;
                        
                        _graph_key_hover_x     = px;
                        _graph_key_hover_y     = py + (key_y + ui(8));
                        graph_key_hover_range  = val_rng;
                    }
                }
                
                if(eo[0] != 0 && key.ease_out_type == CURVE_TYPE.bezier) {
                    var _hv = (graph_key_hover == key && (graph_key_hover_index == KEYFRAME_DRAG_TYPE.ease_out || graph_key_hover_index == KEYFRAME_DRAG_TYPE.ease_both)) || 
                              (graph_key_drag  == key && (graph_key_drag_index  == KEYFRAME_DRAG_TYPE.ease_out || graph_key_drag_index  == KEYFRAME_DRAG_TYPE.ease_both));
                    
                    draw_set_color(_hv? COLORS._main_accent : cc);
                    draw_line(px, py, ox, oy);
                    draw_sprite_ui_uniform(THEME.circle, 0, ox, oy, .75, _hv? COLORS._main_accent : cc);
                    
                    if(point_in_circle(mmx, mmy, ox, oy, rr)) {
                        _graph_key_hover       = key;
                        _graph_key_hover_index = KEYFRAME_DRAG_TYPE.ease_out;
                        
                        _graph_key_hover_x     = px;
                        _graph_key_hover_y     = py + (key_y + ui(8));
                        graph_key_hover_range  = val_rng;
                    }
                }
                
                var _hv = (graph_key_hover == key && graph_key_hover_index == KEYFRAME_DRAG_TYPE.move) || 
                          (graph_key_drag  == key && graph_key_drag_index  == KEYFRAME_DRAG_TYPE.move);
                
                var cc = COLORS.panel_animation_graph_line;
                if(valArray)           cc = array_safe_get(COLORS.axis, j, cc);
                else if(prop.sep_axis) cc = array_safe_get(COLORS.axis, animator.index, cc);
                
                draw_sprite_ui_uniform(THEME.timeline_keyframe, 0, px, py, 1, _hv? COLORS._main_accent : cc);
                
                if(point_in_circle(mmx, mmy, px, py, ui(10))) {
                	setTOOLTIP(v[j]);
                	
                    _graph_key_hover       = key;
                    _graph_key_hover_index = KEYFRAME_DRAG_TYPE.move;
                    _graph_key_hover_array = j;
                    
                    _graph_key_hover_x     = px;
                    _graph_key_hover_y     = py + (key_y + ui(8));
                    graph_key_hover_range  = val_rng;
                }
            }
        } // draw key
        
        if(modulate_animator == animator) drawDopesheet_Graph_Line_Modulate(mmx, mmy, _gy0, _gy1);
    }
    
    function drawDopesheet_Graph_Prop(prop, key_y, msx, msy) {
        if(prop.type == VALUE_TYPE.color) { // draw color line
            var _gy0 = key_y - ui(4);
            var _gy1 = key_y + ui(4);
            
            var val = prop.animator.values;
            var amo = array_length(val);
            var _prevKey = val[0];
            
            draw_set_color(_prevKey.value);
            draw_rectangle(0, _gy0, _prevKey.dopesheet_x, _gy1, 0);
            
            var ox, nx, oc, nc;
            
            for(var k = 0; k < amo - 1; k++) {
                var key      = val[k];
                var key_next = val[k + 1];
                var dx         = key_next.time - key.time;
                var _step     = 1 / dx;
                
                for( var _r = 0; _r <= 1; _r += _step ) {
                    nx = key.dopesheet_x + _r * dx * timeline_scale;
                    var lrp = KeyframeInterpolate(key, key_next, _r);
                    nc = merge_color(key.value, key_next.value, lrp);
                    
                    if(_r > 0) draw_rectangle_color(ox, _gy0, nx, _gy1, oc, nc, nc, oc, 0);
                        
                    ox = nx;
                    oc = nc;
                }
            }
            
            key_next = array_last(val);
            if(key_next.time < GLOBAL_TOTAL_FRAMES) {
                draw_set_color(key_next.value);
                draw_rectangle(key_next.dopesheet_x, _gy0, bar_total_shift, _gy1, 0);
            }
            
            return;
        } // draw color line
        
        var _gh  = ui(prop.attributes.graph_h);
        var _gy0 = key_y + ui(8);
        var _gy1 = _gy0 + _gh;
        
        var _stW = timeline_separate * timeline_scale;
        var _st  = ceil(-timeline_shift / _stW);
        var _fr  = _st + ceil(bar_w / _stW);
        
        keyframe_graph_surface = surface_verify(keyframe_graph_surface, w, _gh);
        surface_set_target(keyframe_graph_surface);
            DRAW_CLEAR
            
            draw_set_color(COLORS.panel_animation_frame_divider);
            for(var i = _st; i <= _fr; i++) {
                var bar_frame  = i * timeline_separate;
                
                var fx = bar_frame * timeline_scale + timeline_shift;
                var aa = (i % timeline_separate == 0? 1 : 0.1) * ((bar_frame <= GLOBAL_TOTAL_FRAMES) * 0.5 + 0.5) * 0.3;
                
                draw_set_alpha(aa);
    			draw_line(fx, 0, fx, _gh);
            }
            draw_set_alpha(1);
            
            draw_set_color_alpha(COLORS.panel_animation_end_line, .5);
            var fx = GLOBAL_TOTAL_FRAMES * timeline_scale + timeline_shift; draw_line(fx, 0, fx, _gh);
            var fx =                   0 * timeline_scale + timeline_shift; draw_line(fx, 0, fx, _gh);
            draw_set_alpha(1);
            
            prop.prev_graph_range[0] =  infinity;
            prop.prev_graph_range[1] = -infinity;
            
            if(prop.sep_axis) {
                var _anims = prop.getAnimators();
                for( var i = 0, n = array_length(_anims); i < n; i++ ) {
                    if(!prop.attributes.show_graphs[i]) continue;
                    drawDopesheet_Graph_Line(_anims[i], key_y, msx, msy);
                }
                
            } else
                drawDopesheet_Graph_Line(prop.animator, key_y, msx, msy);
                
	        if(prop.attributes.graph_rauto) {
	            prop.attributes.graph_range[0] = prop.prev_graph_range[0];
	            prop.attributes.graph_range[1] = prop.prev_graph_range[1];
            }
            
        surface_reset_target();
        
        draw_surface(keyframe_graph_surface, 0, _gy0);
        
        var _hov = pHOVER && distance_to_line(msx, msy, 0, _gy1, w, _gy1) < ui(4);
        draw_set_color(COLORS._main_icon_dark);
        if(_hov) draw_set_color(CDEF.main_dkgrey);
        if(graph_height_dragging == prop) draw_set_color(COLORS._main_accent);
        
        draw_line_width(0, _gy1, w, _gy1, 1 + (_hov|| graph_height_dragging == prop));
        if(_hov) keyframe_boxable = false;
        
		if(_hov && mouse_lpress(pFOCUS)) {
			graph_height_dragging = prop;
			graph_height_drag_sy  = prop.attributes.graph_h;
			graph_height_drag_my  = msy;
		}
		
		if(graph_height_dragging == prop) {
			prop.attributes.graph_h = max(16, graph_height_drag_sy + (msy - graph_height_drag_my) / UI_SCALE);
			if(mouse_lrelease()) graph_height_dragging = noone;
		}
		
		draw_set_text(f_p4, fa_left, fa_top, COLORS._main_text_sub);
		
		if(prop.attributes.graph_rauto) {
			draw_set_valign(fa_top);
			draw_text_add(ui(4), _gy0, prop.attributes.graph_range[1]);
			
			draw_set_valign(fa_bottom);
			draw_text_add(ui(4), _gy1, prop.attributes.graph_range[0]);
			
		} else {
			var edit  = graph_range_editing == prop;
			var range = prop.attributes.graph_range;
			var rmin  = range[0];
			var rmax  = range[1];
			
			var hlin = line_get_height();
			var wmin = string_width(rmin);
			var wmax = string_width(rmax);
			
			var hmin = pHOVER && point_in_rectangle(msx, msy, 0, _gy1 - hlin - ui(2), wmin + ui(8), _gy1 + ui(2))
			var hmax = pHOVER && point_in_rectangle(msx, msy, 0, _gy0 - ui(2), wmax + ui(8), _gy0 + hlin + ui(2))
			
			if(edit && graph_range_edit_side == 0) {
				var _rw = ui(48);
				var _rh = ui(16);
				
				var _rx = ui(2);
				var _ry = _gy1 - _rh;
				
				graph_range_edit_tb.setFocusHover(pFOCUS, pHOVER);
				graph_range_edit_tb.draw(_rx, _ry, _rw, _rh, rmin, [msx, msy]);
				
			} else {
				var cc = hmin? COLORS._main_text : COLORS._main_text_sub
				draw_set_valign(fa_bottom);
				draw_set_color(cc);
				draw_text_add(ui(4), _gy1, rmin);
			}
			
			if(edit && graph_range_edit_side == 1) {
				var _rw = ui(48);
				var _rh = ui(16);
				
				var _rx = ui(2);
				var _ry = _gy0;
				
				graph_range_edit_tb.setFocusHover(pFOCUS, pHOVER);
				graph_range_edit_tb.draw(_rx, _ry, _rw, _rh, rmax, [msx, msy]);
				
			} else {
				var cc = hmax? COLORS._main_text : COLORS._main_text_sub
				draw_set_valign(fa_top);
				draw_set_color(cc);
				draw_text_add(ui(4), _gy0, rmax);
			}
			
			if(hmin) {
				mouse_on_timeline = false;
				keyframe_boxable  = false;
				
				if(mouse_lpress(pFOCUS)) {
					graph_range_editing   = prop;
					graph_range_edit_side = 0;
					KEYBOARD_STRING       = "";
					
					graph_range_edit_tb.activate(rmin);
				}
				
			} else if(hmax) {
				mouse_on_timeline = false;
				keyframe_boxable  = false;
				
				if(mouse_lpress(pFOCUS)) {
					graph_range_editing   = prop;
					graph_range_edit_side = 1;
					KEYBOARD_STRING       = "";
					
					graph_range_edit_tb.activate(rmax);
				}
				
			} else if(edit) {
				if(mouse_lpress(pFOCUS))
					graph_range_editing = undefined;
			}
		}
    }
    
    function drawDopesheet_Graph_BG(animator, msx, msy) { 
        var prop_dope_y = animator.y;
        var _cy = prop_dope_y - 1;
        
        var key_hover   = noone;
        var key_list    = animator.values;
        
        var rr = ui(8);
        
        // loop range
        if((animator.prop.on_end == KEYFRAME_END.loop || animator.prop.on_end == KEYFRAME_END.ping) && array_length(key_list) > 1) {
            var keyframe_s = animator.prop.loop_range == -1? key_list[0].time : key_list[array_length(key_list) - 1 - animator.prop.loop_range].time;
            var keyframe_e = array_last(key_list).time;
                                
            var ks_x = (keyframe_s + 1) * timeline_scale + timeline_shift;
            var ke_x = (keyframe_e + 1) * timeline_scale + timeline_shift;
                        
            draw_set_color(COLORS.panel_animation_loop_line);
            draw_set_alpha(0.2);
            draw_line_width(ks_x, _cy, ke_x, _cy, 4);
            draw_set_alpha(1);
        }
        
        if(PROJECT.animationDisplay.stat_line) {
	        if(is(animator.prop, __NodeValue_Active)) { // Draw active region
		        var _ox = timeline_shift, _nx;
	        	var _y1 = timeline_shift + GLOBAL_TOTAL_FRAMES * timeline_scale;
	        	var _ov, _nv;
	        	
	        	draw_set_color_alpha(COLORS._main_value_positive, .4);
	        	
	        	for( var k = 0, n = array_length(key_list); k < n; k++ ) {
		            var key = key_list[k];
		            _nx = key.dopesheet_x;
		            _nv = key.value;
		            
		            if(k && _ov)          draw_line_width(_ox, _cy, _nx, _cy, ui(4));
		            if(k == n - 1 && _nv) draw_line_width(_nx, _cy, _y1, _cy, ui(4));
		            
		            _ox = _nx;
		            _ov = _nv;
	        	}
	        	
	        	draw_set_alpha(1);
	        	
	        } else if(animator.prop.type == VALUE_TYPE.boolean) { // Draw boolean true region
	        	var _ox = timeline_shift, _nx;
	        	var _y1 = timeline_shift + GLOBAL_TOTAL_FRAMES * timeline_scale;
	        	var _ov, _nv;
	        	
	        	draw_set_color_alpha(COLORS._main_value_positive, .2);
	        	
	        	for( var k = 0, n = array_length(key_list); k < n; k++ ) {
		            var key = key_list[k];
		            _nx = key.dopesheet_x;
		            _nv = key.value;
		            
		            if(k == 0 && _nv || k && _ov) draw_line_width(_ox, _cy, _nx, _cy, ui(6));
		            if(k == n - 1 && _nv)         draw_line_width(_nx, _cy, _y1, _cy, ui(6));
		            
		            _ox = _nx;
		            _ov = _nv;
	        	}
	        	
	        	draw_set_alpha(1);
	        	
	        } else {
	        	var _ox = timeline_shift, _nx;
	        	var _ok;
	        	
	        	draw_set_color_alpha(CDEF.blue, .2);
	        	
	        	for( var k = 0, n = array_length(key_list); k < n; k++ ) {
		            var key = key_list[k];
		            _nx = key.dopesheet_x;
		            
		            if(!animator.hovering && k && _ok.freeze) draw_line_width(_ox, _cy, _nx, _cy, ui(12));
		            
		            _ok = key;
		            _ox = _nx;
	        	}
	        	
	        	draw_set_alpha(1);
	        }
        }
        
        var escl = timeline_scale * PROJECT.animationDisplay.ease_draw_scale;
        var ekss = PROJECT.animationDisplay.keyframe_draw_scale;
        
        for( var k = 0, n = array_length(key_list); k < n; k++ ) { // Draw easing
            var key = key_list[k];
            var t   = key.dopesheet_x;
        	
            if(key.ease_in_type == CURVE_TYPE.bezier) {
                var _tx = t - key.ease_in[0] * escl;
                draw_set_color(COLORS.panel_animation_keyframe_ease_line);
                draw_line_width(_tx, _cy, t, _cy, 2);
                
                if(key.ease_in[0] > 1) {
                	var _ttx = t - escl;
                	draw_set_color_alpha(CDEF.red, .75);
                	draw_line_width(_tx, _cy, _ttx, _cy, 2);
                	draw_set_alpha(1);
                }
                
                if(pHOVER && point_in_circle(msx, msy, _tx, prop_dope_y, rr)) {
                    key_hover = key;
                    draw_sprite_ui_uniform(THEME.timeline_key_ease, 0, _tx, prop_dope_y, ekss, COLORS.panel_animation_keyease_selected);
                    if(mouse_lpress(pFOCUS) && !key_mod_press(SHIFT)) {
                        keyframe_dragging  = animator.values[k];
                        keyframe_drag_type = KEYFRAME_DRAG_TYPE.ease_in;
                        keyframe_dragging_mx = mx;
                    }
                    
                } else 
                    draw_sprite_ui_uniform(THEME.timeline_key_ease, 0, _tx, prop_dope_y, ekss, COLORS.panel_animation_keyease_unselected);
            } 
            
            if(key.ease_out_type == CURVE_TYPE.bezier) {
                var _tx = t + key.ease_out[0] * escl;
            	draw_set_color(COLORS.panel_animation_keyframe_ease_line);
                draw_line_width(t, _cy, _tx, _cy, 2);
                                    
                if(key.ease_out[0] > 1) {
                	var _ttx = t + escl;
                	draw_set_color_alpha(CDEF.red, .75);
                	draw_line_width(_tx, _cy, _ttx, _cy, 2);
                	draw_set_alpha(1);
                }
                    
                if(pHOVER && point_in_circle(msx, msy, _tx, prop_dope_y, rr)) {
                    key_hover = key;
                    draw_sprite_ui_uniform(THEME.timeline_key_ease, 1, _tx, prop_dope_y, ekss, COLORS.panel_animation_keyease_selected);
                    if(mouse_lpress(pFOCUS) && !key_mod_press(SHIFT)) {
                        keyframe_dragging  = animator.values[k];
                        keyframe_drag_type = KEYFRAME_DRAG_TYPE.ease_out;
                        keyframe_dragging_mx = mx;
                    }
                    
                } else
                    draw_sprite_ui_uniform(THEME.timeline_key_ease, 1, _tx, prop_dope_y, ekss, COLORS.panel_animation_keyease_unselected);
            }
        }
        
        return key_hover;
    }
	
    function drawDopesheet_Graph_Analyze_Velocity(animator, msx, msy) {
        var _py   = animator.y;
        var _famo = TOTAL_FRAMES;
        
        var ov = animator.getValue(0);
        var nv;
        
        var y0 = _py - ui(9);
        var y1 = _py + ui(9);
        var x0 = timeline_shift + .5 * timeline_scale;
        var x1;
        
    	draw_set_alpha(1);
        
        var  delMax = animator.value_delta;
        var _delMax = 0;
        
        var valArr = is_array(ov);
        var valLen = array_safe_length(ov);
        
        var oc = undefined;
        var nc = undefined;
        
        for( var i = 1; i <= _famo; i++ ) {
        	nv = animator.getValue(i);
        	x1 = x0 + timeline_scale;
        	
        	var delt = 0;
        	if(valArr) {
        		for( var j = 0; j < valLen; j++ )
        			delt += sqr(ov[j] - nv[j]);
        		delt = sqrt(delt);
        		
        	} else 
        		delt = abs(nv - ov);
        	_delMax = max(_delMax, delt);
        	
        	if(delMax > 0) {
        		var _delDraw = delt / delMax;
        		
        		nc = get_delta_gradient(_delDraw);
        		oc = oc ?? nc;
	        	draw_rectangle_color(x0, y0, x1-1, y1, oc, nc, nc, oc, false);
	        	oc = nc;
        	}
        	
        	if(pHOVER && point_in_rectangle(msx, msy, x0, y0, x1-1, y1))
        		setTOOLTIP($"velocity: {delt}");
        	
        	x0 = x1;
        	ov = nv;
        }
        
        draw_set_alpha(1);
        
        animator.value_delta = _delMax;
    }
    
    function drawDopesheet_Graph_Analyze_Pixel(animator, msx, msy) {
    	var _py   = animator.y;
        var _famo = TOTAL_FRAMES;
        
        var ov = animator.getValue(0);
        var nv;
        
        var y0 = _py - ui(9);
        var y1 = _py + ui(9);
        var x0 = timeline_shift + .5 * timeline_scale;
        var x1;
        
    	draw_set_alpha(1);
        
        var valArr = is_array(ov);
        var valLen = array_safe_length(ov);
        
        var oc = undefined;
        var nc = undefined;
        var del;
        var applyUnit = animator.prop.unit.mode == VALUE_UNIT.reference;
        if(applyUnit) ov = animator.prop.unit.apply(ov);
        
        for( var i = 1; i <= _famo; i++ ) {
        	nv = animator.getValue(i);
        	if(applyUnit) nv = animator.prop.unit.apply(nv);
        	
        	x1 = x0 + timeline_scale;
        	
        	var px = 0;
        	
        	if(valArr) {
        		del = [];
        		for( var j = 0; j < valLen; j++ ) {
        			del[j] = frac(ov[j]-nv[j]);
        			px += frac(ov[j]-nv[j]) == 0? 0 : .5 - abs(frac(ov[j]-nv[j]) - .5);
        		}
        		px /= valLen;
        		
        	} else {
        		del = frac(nv-ov);
        		px  = frac(nv-ov) == 0? 0 : .5 - abs(frac(nv-ov) - .5);
        	}
        	px = abs(px);
        	
        	if(px != 0.) {
	    		draw_set_color_alpha(COLORS._main_value_negative, .5 + px);
	        	draw_rectangle(x0, y0, x1-1, y1, false);
        	}
        	
        	if(pHOVER && point_in_rectangle(msx, msy, x0, y0, x1-1, y1))
        		setTOOLTIP($"delta: {del}, off-pixel: {px}");
        	
        	x0 = x1;
        	ov = nv;
        }
        
        draw_set_alpha(1);
        
    }
    
    function drawDopesheet_Graph() {
        var msx = mx - bar_x;
        var msy = my - ui(8);
        
    	var key_hover          = noone;
        _graph_key_hover       = noone;
        _graph_key_hover_index = noone;
        _graph_key_hover_array = noone;
        _graph_key_hover_x     = 0;
        _graph_key_hover_y     = 0;
        graph_key_hover_range  = 1;
        
        for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
            var _cont = timeline_contents[i];
            if( _cont.type != "node") continue;
            var _node = _cont.node;
            
            if(_node.use_cache || PROJECT.onion_skin.enabled) { // cache status
	        	draw_set_alpha(0.05);
	            for(var j = 0, m = min(GLOBAL_TOTAL_FRAMES, array_length(_node.cache_result)); j < m; j++) {
	                var x0 = (j + 0) * timeline_scale + timeline_shift;
	                var x1 = (j + 1) * timeline_scale + timeline_shift;
	                
	                draw_set_color(_node.getAnimationCacheExist(j)? c_lime : c_red);
	                draw_rectangle(x0, _cont.y + ui(10) - ui(4), x1 - 1, _cont.y + ui(10) + ui(4), false);
	            }
                draw_set_alpha(1);
	        } // cache status
	        
	        if(PROJECT.animationDisplay.show_nodes && (!_cont.show || !_cont.item.show)) continue;
            
            for( var j = 0, m = array_length(_cont.props); j < m; j++ ) {
                var prop  = _cont.props[j];
                var _prop = prop.prop;
                var _dy   = prop.y;
                
                if(isGraphable(_prop)) {
                    var _graph_show = _prop.sep_axis? array_any(_prop.attributes.show_graphs, function(v,i) /*=>*/ {return v == true}) : _prop.attributes.show_graph;
                    if(_graph_show) drawDopesheet_Graph_Prop(_prop, _dy, msx, msy);
                }
                    
                var _anims = prop.animations;
                for( var k = 0, o = array_length(_anims); k < o; k++ ) {
                	var _anim = _anims[k];
                	
                    if(animation_analyze) {
                    	if(analyze_velocity)    drawDopesheet_Graph_Analyze_Velocity(_anim, msx, msy);
                    	if(analyze_delta_pixel) drawDopesheet_Graph_Analyze_Pixel(_anim, msx, msy);
                    }
                    
                    var key = drawDopesheet_Graph_BG(_anim, msx, msy);
                    if(key != noone) key_hover = key;
                    
                    _dy = _anims[k].y;
                }
            }
        }
        
        graph_key_hover       = _graph_key_hover;
        graph_key_hover_index = _graph_key_hover_index;
        graph_key_hover_array = _graph_key_hover_array;
        
        if(graph_key_drag != noone) {
            var k = graph_key_drag;
            
            if(graph_key_drag_index == KEYFRAME_DRAG_TYPE.move) {
                var tt = round((mx - bar_x - timeline_shift) / timeline_scale) - 1;
                    tt = max(tt, 0);
                
                if(is_numeric(graph_key_drag_value)) {
                	var  pr   = graph_key_drag.anim.prop.graph_draw_y;
                	var _mrat = (msy - pr[0]) / (pr[1] - pr[0]);
                	
	                var vv  = lerp(graph_key_drag_range[1], graph_key_drag_range[0], _mrat);
	                setTOOLTIP(vv);
	                k.value = vv;
	                
                } else if(is_array(graph_key_drag_value) && graph_key_drag_array >= 0 && graph_key_drag_array < array_length(graph_key_drag_value)) {
                	var  pr   = graph_key_drag.anim.prop.graph_draw_y;
                	var _mrat = (msy - pr[0]) / (pr[1] - pr[0]);
                	
	                var vv  = lerp(graph_key_drag_range[1], graph_key_drag_range[0], _mrat);
	                setTOOLTIP(vv);
	                k.value[graph_key_drag_array] = vv;
                }
                
                var edited = k.anim.setKeyTime(k, tt, false, true);
                if(edited) UNDO_HOLDING = true;
                
                if(mouse_lrelease()) k.anim.setKeyTime(k, k.time, true, true);
                
            } else {
            	var _dyy = graph_key_drag_range[1] - graph_key_drag_range[0];
                var _dx =  (graph_key_sx - msx) / timeline_scale / 2;
                var _dy = -(graph_key_sy - msy) * graph_key_drag_yrange;
                var _in = k.ease_in;
                var _ot = k.ease_out;
                
            	if(_dx < 0) _dy = -_dy;
            	
                if(!UNDO_HOLDING) {
                	recordAction(ACTION_TYPE.custom, function(_data, _undo) /*=>*/ {
                		var k = _data.key;
                		var ei = [ k.ease_in[0],  k.ease_in[1]  ];
                		var eo = [ k.ease_out[0], k.ease_out[1] ];
                		
                		k.ease_in  = [ _data.ease_in[0],  _data.ease_in[1]  ];
                		k.ease_out = [ _data.ease_out[0], _data.ease_out[1] ];
                		k.anim.node.triggerRender()
                		
                		_data.ease_in  = ei;
                		_data.ease_out = eo;
                	}, {
                		key : k,
                		ease_in  : [ k.ease_in[0],  k.ease_in[1]  ],
                		ease_out : [ k.ease_out[0], k.ease_out[1] ],
                	});
	                UNDO_HOLDING = true;
                }
                
                var edit_y = !edit_ease_lock_y || key_mod_press(ALT);
                
                switch(graph_key_drag_index) {
                    case KEYFRAME_DRAG_TYPE.ease_in :
                    	_dx = clamp(_dx, 0, 2);
                    	
                        k.ease_in_type = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
                        k.ease_in[0]   = _dx;
                        if(edit_y) k.ease_in[1]   = 1 - _dy;
                        break;
                         
                    case KEYFRAME_DRAG_TYPE.ease_out :
                    	_dx = clamp(-_dx, 0, 2);
                        
                        k.ease_out_type = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
                        k.ease_out[0]   = _dx;
                        if(edit_y) k.ease_out[1]   = _dy;
                        break;
                        
                    case KEYFRAME_DRAG_TYPE.ease_both :
                        _dx = clamp(abs(_dx), 0, 2);
                        if(abs(_dx) < .1) _dx = 0;
                        
                        k.ease_in_type  = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
                        k.ease_in[0]    = _dx;
                        if(edit_y) k.ease_in[1]    = 1 - _dy;
                    	
                        k.ease_out_type = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
                        k.ease_out[0]   = _dx;
                        if(edit_y) k.ease_out[1]   = _dy;
                        break;
                }
                
                if(mouse_lrelease()) UNDO_HOLDING = false;
                
                k.anim.node.triggerRender(); 
            }
            
            if(mouse_lrelease()) {
                graph_key_drag = noone;
                UNDO_HOLDING   = false;
            }
            
        } else if(graph_key_hover != noone) {
            key_hover = graph_key_hover;
            
            if(mouse_lpress()) {
                graph_key_drag       = _graph_key_hover;
                graph_key_drag_index = _graph_key_hover_index;
                graph_key_drag_array = _graph_key_hover_array;
                graph_key_mx         = msx;
                graph_key_my         = msy;
                graph_key_sx         = _graph_key_hover_x;
                graph_key_sy         = _graph_key_hover_y;
                
                var _prop = graph_key_drag.anim.prop;
                graph_key_drag_range[0] = _prop.attributes.graph_range[0];
        		graph_key_drag_range[1] = _prop.attributes.graph_range[1];
                graph_key_drag_value    = graph_key_drag.value;
                graph_key_drag_yrange   = graph_key_hover_range;
                
                if(DOUBLE_CLICK) {
	                graph_key_drag_index = KEYFRAME_DRAG_TYPE.ease_both;
	                keyframe_dragout     = false;
	            }
            }
        }
        
        return key_hover;
    }
    
    ////- Draw Animator
    
    function get_delta_gradient(val) {
    	if(val < .25) return merge_color(CDEF.dkgrey, CDEF.red,    (val - .00) * 4);
    	if(val < .50) return merge_color(CDEF.red,    CDEF.orange, (val - .25) * 4);
    	if(val < .75) return merge_color(CDEF.orange, CDEF.yellow, (val - .50) * 4);
    	              return merge_color(CDEF.yellow, CDEF.lime,   (val - .75) * 4);
    }
    
    function drawDopesheet_AnimatorKeys(_cont, animator, msx, msy) {
        var _node      = _cont.node;
        var prop_y     = animator.y;
        var node_y     = _cont.y;
        var anim_set   = true;
        var key_hover  = noone;
        
        var _scaling   = key_mod_check(MOD_KEY.ctrl | MOD_KEY.alt) && array_length(keyframe_selecting) > 1;
        var valAmo     = array_length(animator.values);
        
        var hov   = mouse_on_timeline;
        var toSel = undefined;
        var ot    = undefined;
        
        for(var k = 0; k < valAmo; k++) {
            var keyframe = animator.values[k];
            var _select  = array_exists(keyframe_selecting, keyframe);
            var t = keyframe.dopesheet_x;
            
            if(PROJECT.animationDisplay.show_nodes) {
            	for( var j = 0, n = array_length(_cont.contexts); j < n; j++ ) {
	                var _cxt = _cont.contexts[j];
	                if(!_cxt.show) continue;
	                draw_sprite_ui_uniform(THEME.timeline_key_empty, 0, t, _cxt.y + ui(10), 1, COLORS._main_icon);
	            }
	            
            	draw_sprite_ui_uniform(THEME.timeline_key_empty, 0, t, node_y + ui(10), 1, COLORS._main_icon);
            	if(!_cont.show || !_cont.item.show) continue;
            }
            
        	if(k) { // in-between keys
        		var ky0 = prop_y - ui(8);
        		var ky1 = prop_y + ui(8);
        		
        		var spa_hov = keyframe_dragging == noone && hov && point_in_rectangle(msx, msy, ot + ui(8), ky0, t - ui(8), ky1); 
        		if(spa_hov) {
        			region_hovering = keyframe;
        			
        			draw_set_color_alpha(CDEF.main_mdblack);
        			BLEND_MAX
        			draw_rectangle(ot, ky0 + ui(3), t, ky1 - ui(3), false);
        			BLEND_NORMAL
        			draw_set_alpha(1);
        			
        			if(DOUBLE_CLICK) toSel = [ animator.values[k-1], animator.values[k] ];
        		}
        	} // in-between keys
            
            var aa = 1;
            var cc = c_white;
            
            if(keyframe.colorUnselect == undefined) 
            	keyframe.colorUnselect = colorMultiply(keyframe.color, COLORS.panel_animation_keyframe_unselected);
            cc = keyframe.colorUnselect;
            
            if(on_end_dragging_anim == animator.prop && msx < t && anim_set) {
                animator.prop.loop_range = k == 0? -1 : valAmo - k;
                anim_set = false;
            }
            
            var key_hov  = hov && point_in_circle(msx, msy, t, prop_y, ui(8)); 
            var sca_back = keyframe == keyframe_selecting_f;
            
            if(key_hov) {
	            if(keyframe.colorSelect == undefined) 
	            	keyframe.colorSelect = colorMultiply(keyframe.color, COLORS.panel_animation_keyframe_selected);
	            cc = keyframe.colorSelect;
	            
                key_hover = keyframe;
                if(!instance_exists(o_dialog_menubox))
                    setTOOLTIP([ keyframe, animator.prop.type ]);
                
            	addCurrentHotkey("Keyframe", [[ key_get_name(0, MOD_KEY.ctrl), "Edit Value" ], [key_get_name(0, MOD_KEY.shift), "Toggle Selection"], [key_get_name(0, MOD_KEY.alt), "Duplicate Key"]]);
            	
                if(pFOCUS && !key_mod_press(SHIFT)) {
                    if(DOUBLE_CLICK) {
                        keyframe_dragging    = keyframe;
                        keyframe_drag_type   = KEYFRAME_DRAG_TYPE.ease_both;
                        keyframe_dragout     = false;
                        keyframe_drag_mx     = mx;
                        keyframe_drag_my     = my;
                        keyframe_dragging_mx = mx;
                        
                    	if(keyframe.driverObject != undefined)
                    		dialogPanelCall(new Panel_Keyframe_Driver().setKeyLock(keyframe));
                    	
                    	recordAction_variable_change( keyframe, "ease_in"  );
    					recordAction_variable_change( keyframe, "ease_out" );
                    	
                    } else if(mouse_lpress()) {
                        if(key_mod_check(MOD_KEY.ctrl)) {
                            editKeyFrame(keyframe);
                        	
                        } else {
                        	if(key_mod_check(MOD_KEY.alt)) {
                        		keyframe_dragging  = keyframe.cloneAnimator(0, animator, false);
                        		key_hover          = keyframe_dragging;
                        		
                        	} else 
                            	keyframe_dragging  = keyframe;
                        	
                            keyframe_drag_st   = keyframe_dragging.time;
                            keyframe_drag_type = _scaling? KEYFRAME_DRAG_TYPE.scale : KEYFRAME_DRAG_TYPE.move;
                            keyframe_drag_mx   = mx;
                            keyframe_drag_my   = my;
                            keyframe_dragging_mx = mx;
                            
                            keyframe_drag_sv   = sca_back? keyframe_selecting_l : keyframe_selecting_f;
                        }
                    }
                }
                
            }
            
            if(stagger_mode == 1 && _select)
                cc = key_hover == keyframe? COLORS.panel_animation_keyframe_selected : COLORS._main_accent;
            
            var ind = keyframe.getDrawIndex();
            if(show_value) {
        		draw_set_text(f_p4, fa_center, fa_center, COLORS._main_text_on_accent);
            	
            	switch(animator.prop.type) {
            		case VALUE_TYPE.integer : 
            		case VALUE_TYPE.float : 
            		case VALUE_TYPE.text : 
		            	var _val = string(keyframe.value);
		            	var _kw = max(ui(14), string_width(_val) + ui(8));
		            	var _kh = ui(14);
		            	var _kx = t;
		            	var _ky = prop_y;
		            	
		            	draw_sprite_stretched_ext(THEME.box_r2, 0, _kx - _kw/2, _ky - _kh/2, _kw, _kh, cc);
		            	draw_text(_kx, _ky, _val);
            			break;
            			
            		case VALUE_TYPE.color : 
		            	var _val = keyframe.value;
		            	var _kw = ui(14);
		            	var _kh = ui(14);
		            	var _kx = t;
		            	var _ky = prop_y;
		            	
		            	draw_sprite_stretched_ext(THEME.box_r2, 0, _kx - _kw/2, _ky - _kh/2, _kw, _kh, _val);
		            	draw_sprite_stretched_ext(THEME.box_r2, 1, _kx - _kw/2, _ky - _kh/2, _kw, _kh, cc);
            			break;
            	}
            	
            } else draw_sprite_ui_uniform(THEME.timeline_keyframe, ind, t, prop_y, PROJECT.animationDisplay.keyframe_draw_scale, cc, aa);
            
            if(_select) {
            	if(_keyframe_selecting_f == noone) _keyframe_selecting_f = keyframe;
            	else _keyframe_selecting_f = keyframe.time < _keyframe_selecting_f.time? keyframe : _keyframe_selecting_f;
            	
            	if(_keyframe_selecting_l == noone) _keyframe_selecting_l = keyframe;
            	else _keyframe_selecting_l = keyframe.time > _keyframe_selecting_l.time? keyframe : _keyframe_selecting_l;
            	
                if(_scaling && key_hov) {
                	if(sca_back) draw_sprite_ui_uniform(THEME.arrow, 2, t - ui(12), prop_y, 1, CDEF.cyan, .5);
                	else         draw_sprite_ui_uniform(THEME.arrow, 0, t + ui(12), prop_y, 1, CDEF.cyan, .5);
                }
                
                var hc = _scaling? CDEF.cyan : COLORS._main_accent;
                if(keyframe == __selecting_key_highlight)
                	hc = CDEF.lime;
                
                draw_sprite_ui_uniform(THEME.timeline_keyframe_selecting, ind, t, prop_y, 1, hc);
            }
            	
            if(keyframe_boxing) {
                var box_x0 = min(keyframe_box_sx, msx); 
                var box_x1 = max(keyframe_box_sx, msx);
                var box_y0 = min(keyframe_box_sy, msy);
                var box_y1 = max(keyframe_box_sy, msy);
                
                var sel = rectangle_in_circle(box_x0, box_y0, box_x1, box_y1, t, prop_y, ui(5));
                
                if(!sel && array_exists(keyframe_selecting, keyframe))
                    array_remove(keyframe_selecting, keyframe);
                    
                if(sel && !array_exists(keyframe_selecting, keyframe))
                    array_push(keyframe_selecting, keyframe);
            }
            
            ot = t;
        }
        
        if(toSel != undefined) {
        	keyframe_selecting = toSel;
        	return toSel[0];
        }
        
        return key_hover;
    }
    
    ////- Draw Label
    
    function drawDopesheet_Label_Animator(_item, _node, animator, msx, msy) {
        var prop = animator.prop;
        var aa   = _node.group == PANEL_GRAPH.getCurrentContext()? 1 : 0.9;
        var tx   = tool_width;
        var ty   = animator.y - 1 - topbar_height;
        var ty0  = ty - ui(8);
        var ty1  = ty0 + animator.h;
        var m    = [msx, msy];
        
        var drw  = ty0 < dopesheet_h + ui(16) && ty1 > -ui(16);
        var hov  = item_dragging == noone && point_in_rectangle(msx, msy, 0, ty0, w - side_width, ty1 - 1);
        var dhov = hov || HIGHLIGHT_PROP == prop;
        var foc  = pFOCUS;
        
        ////- =Draw Name
        
        var cc = prop.sep_axis? COLORS.axis[animator.index] : COLORS._main_text_sub;
        if(dhov) cc = COLORS._main_text_accent;
        
        var tw = ui(15);
        var th = ui(17);
        
        if(drw) {
	        var _gx = ui(8);
	        var _gy = ty - ui(9);
	        var  bc = [COLORS._main_icon, COLORS._main_icon_on_inner];
	        if(buttonInstant(noone, _gx, _gy, tw, th, m, hov, foc, __txt("Go to Property"), THEME.animate_prop_go, 0, bc, .75) == 2)
	            inspectorFocusProp(prop);
	        _gx += tw + 1;
	        
	        var ii = prop.attributes.timeline_hide;
	        var b  = buttonInstant(noone, _gx, _gy, tw, th, m, hov, foc, __txt("Hide"), THEME.timeline_hide, ii, bc, .75, .75);
	        if(b == 1 && __anim_hide_holding != undefined && __anim_hide_holding != prop.attributes.timeline_hide)
	        	prop.attributes.timeline_hide = __anim_hide_holding;
	        
	        if(b == 2) {
	        	prop.attributes.timeline_hide = !prop.attributes.timeline_hide;
	        	__anim_hide_holding = prop.attributes.timeline_hide;
	        }
	        _gx += tw + 1;
	        
	        var _title_x = _gx + ui(4);
	        draw_set_text(f_p4, fa_left, fa_center, cc);
	        
        	if(!PROJECT.animationDisplay.show_nodes) {
	            var _txt = animator.prop.node.getDisplayName();
	            
	            draw_set_alpha(aa * 0.5);
	            draw_text_add(_title_x, ty - 2, _txt);
	            draw_set_alpha(1);
	            
	            _title_x += string_width(_txt) + ui(4);
        	}
        	
	        var _txt = animator.getName();
	        draw_set_alpha(aa);
	        draw_text_add(_title_x, ty - 2, _txt);
	        draw_set_alpha(1);
        }
        
        if(hov) {
            animator_hovering = animator;
            if(mouse_lclick(pFOCUS))
                animator_focusing = animator;
                
            if(mouse_rpress(pFOCUS)) {
                context_selecting_prop = prop;
                context_selecting_item = _item;
            }
        }
        
        ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        
        var _tool_a = .75 + dhov * .25;
        
        if(drw) {
	        var _tool_x0 = tool_width - ui(20 + 16 * 4.5 + 12);
	        var _tool_x1 = tool_width;
        }
        
        var _graph_show = prop.sep_axis? prop.attributes.show_graphs[animator.index] : prop.attributes.show_graph;
        var tx = tool_width - ui(16);
        
        if(drw && isGraphable(prop)) {
            tx = tool_width - ui(16);
            if(pHOVER && point_in_rectangle(msx, msy, tx - ui(9), ty - ui(10), tx + ui(10), ty + ui(8))) {
                draw_sprite_ui_uniform(THEME.timeline_graph, 1, tx, ty, 1, COLORS._main_icon_on_inner, _tool_a);
                setTOOLTIP(_graph_show? __txt("panel_animation_hide_graph", "Hide graph") : __txt("panel_animation_show_graph", "Show graph"));
                
                if(mouse_lpress(pFOCUS)) {
                    if(prop.sep_axis) prop.attributes.show_graphs[animator.index] = !_graph_show;
                    else              prop.attributes.show_graph                  = !_graph_show;
                }
            } else
                draw_sprite_ui_uniform(THEME.timeline_graph, 1, tx, ty, 1, _graph_show? COLORS._main_accent : COLORS._main_icon, _graph_show? 1 : _tool_a);
        
        } tx -= tw;
        
        #region keyframe controls
        	if(drw) {
	            bc = [COLORS._main_icon, COLORS._main_icon_on_inner];    
	            if(buttonInstant(noone, tx-ui(10), ty-ui(9), tw, th, m, hov, foc, "", THEME.prop_keyframe, 2, bc, _tool_a) == 2) {
	                for(var k = 0; k < array_length(animator.values); k++) {
	                    var _key = animator.values[k];
	                    if(_key.time > GLOBAL_CURRENT_FRAME) {
	                        PROJECT.animator.setFrame(_key.time);
	                        break;
	                    }
	                }
	            
	            } tx -= tw;
	            
	            bc = [COLORS._main_accent, COLORS._main_icon_on_inner];
	            var b = buttonInstant(noone, tx-ui(10), ty-ui(9), tw, th, m, hov, foc, "", THEME.prop_keyframe, 1, bc, _tool_a);
	            if(b == 1 && anim_toggle_key_hover != animator) {
	            	     if(anim_toggle_key ==  1) { animator.toggleKey_Add();    anim_toggle_key_hover = animator; }
	            	else if(anim_toggle_key == -1) { animator.toggleKey_Remove(); anim_toggle_key_hover = animator; }
	            } 
	            if(b == 2) { anim_toggle_key = animator.toggleKey(); anim_toggle_key_hover = animator; }
	            tx -= tw;
	            
	            bc = [COLORS._main_icon, COLORS._main_icon_on_inner];
	            if(buttonInstant(noone, tx-ui(10), ty-ui(9), tw, th, m, hov, foc, "", THEME.prop_keyframe, 0, bc, _tool_a) == 2) {
	                var _t = -1;
	                for(var k = 0; k < array_length(animator.values); k++) {
	                    var _key = animator.values[k];
	                    if(_key.time < GLOBAL_CURRENT_FRAME)
	                        _t = _key.time;
	                }
	                if(_t > -1) PROJECT.animator.setFrame(_t);
	                
	            } tx -= tw;
        	}
        #endregion
        
        #region Looping
        	tx -= ui(4);
	        if(drw && hov && point_in_rectangle(msx, msy, tx - ui(10), ty - ui(9), tx + ui(10), ty + ui(8))) { 
	            draw_sprite_ui_uniform(THEME.prop_on_end, prop.on_end, tx, ty, 1, COLORS._main_icon_on_inner);
	            
	            if(tooltip_loop_prop != prop) tooltip_loop_type.arrow_pos = noone;
	            tooltip_loop_prop       = prop;
	            tooltip_loop_type.index = prop.on_end;
	            setTOOLTIP(tooltip_loop_type);
	                            
	            if(mouse_lrelease(pFOCUS)) prop.on_end = safe_mod(prop.on_end + 1, sprite_get_number(THEME.prop_on_end));
	            if(mouse_lpress(pFOCUS)) on_end_dragging_anim = prop;
	            
	            if(on_end_dragging_anim != noone) {
	            	prop.on_end = on_end_dragging_anim.on_end;
	            	_node.animation_range_update = true;
	            }
	            
	            addCurrentHotkey("On-end", [[ key_get_name(0, MOD_KEY.shift) + " + Wheel", "Switch Type" ]]);
	    		if(key_mod_press(SHIFT) && MOUSE_WHEEL != 0) {
	    			prop.on_end = (prop.on_end + sign(MOUSE_WHEEL) + sprite_get_number(THEME.prop_on_end)) % sprite_get_number(THEME.prop_on_end);
	    			_node.animation_range_update = true;
	    		}
	    		
	        } else
	            draw_sprite_ui_uniform(THEME.prop_on_end, prop.on_end, tx, ty, 1, on_end_dragging_anim == prop? COLORS._main_accent : COLORS._main_icon);
	        tx -= tw;
        #endregion
        
        #region graph settings
        	var _graph_show = prop.sep_axis? prop.attributes.show_graphs[animator.index] : prop.attributes.show_graph;
        	var tx = tool_width - ui(16);
        	var ty = animator.y - 1 - topbar_height + th + ui(2);
        	
	        if(_graph_show) {
	        	var bt  = __txt("Auto Range");
	        	var bsp = THEME.timeline_graph_range_auto;
	        	var bi  = prop.attributes.graph_rauto;
	        	var bc  = prop.attributes.graph_rauto? COLORS._main_accent : COLORS._main_icon;
	        	
	        	if(buttonInstant_Pad(noone, tx-tw/2, ty-th/2, tw, th, [msx,msy], pHOVER, pFOCUS, bt, bsp, bi, bc, .8) == 2)
	        		prop.attributes.graph_rauto = !prop.attributes.graph_rauto;
	        }
        #endregion
        
        draw_set_alpha(1);
        
        ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        
        var wl = tx - ui(16);
        var wh = ui(18);
        
        #region editWidget
        //	var _edt = prop.getTimelineWidget();
        //	var _wdw = wl * .5;
    	//	var _wh  = undefined;
        //	
        //	if(is(_edt, widget) && _wdw > ui(96)) {
	    //    	var _wdh = ui(15);
	    //    	var _wdx = tx - _wdw;
	    //    	var _wdy = ty - _wdh / 2 - ui(1);
	    //    	var _wrx = mouse_mx - msx;
	    //    	var _wry = mouse_my - msy;
	    //    	
	    //    	var _par = new widgetParam(_wdx, _wdy, _wdw, _wdh, prop.showValue(), m, _wrx, _wry)
	    //    		.setFont(f_p4).setHide(1)
	    //    		
        //		if(drw) {
		//        	_edt.setFocusHover(foc, hov);
		//        	_wh = _edt.drawParam(_par);
		//        	
        //		} else
        //			_wh = _edt.fetchHeight(_par);
        //		
	    //    	if(_wh) wh = max(wh, _wh + ui(2));
        //	}
        #endregion
        
        animator.h = wh;
        return wh;
    }
    
    function drawDopesheet_Label_Item(_item, _x, _y, msx = -1, msy = -1, alpha = 1) {
        var pd   = ui(4);
        
        var _itx = _x + pd;
        var _ity = _y;
        var _itw = tool_width - pd * 2;
        var _hov = pHOVER && (msy > 0 && msy < dopesheet_h);
        var _foc = pFOCUS;
        
        var _res = _item.item.drawLabel(_item, _itx, _ity, _itw, msx, msy, _hov, _foc, alpha);
        
        if(_res == 1) {
        	_item_hovering = _item;
        	if(mouse_lpress(_foc)) {
            	_item.item.selecting = true;
            	
            	if(_item_dragging == noone) {
	                _item_dragging   = _item;
	                item_dragging_mx = msx;
	                item_dragging_my = msy;
	                
	                item_dragging_dx = msx - _x;
	                item_dragging_dy = msy - _y;
            	}
            	
            }
            
            if(mouse_rpress(_foc))
                context_selecting_item = _item;
        }
        
        if(_item.item.selecting) 
        	array_push(_item_selectings, _item);
        
    }
	    
    function drawDopesheet_Label() { 
    	var pad = ui(6);
    	var xx = pad;
    	var yy = pad + topbar_height;
    	var ww = pad + tool_width;
    	var hh = pad + dopesheet_h - topbar_height;
    	var oy = topbar_height;
    	
    	dopesheet_name_surface = surface_verify(dopesheet_name_surface, tool_width, dopesheet_h - topbar_height);
    	
        surface_set_target(dopesheet_name_surface);    
        draw_clear_alpha(COLORS.panel_bg_clear_inner, 0);
        var msx = mx - xx;
        var msy = my - yy;
        
        draw_set_text(f_p2, fa_left, fa_center);
        
        animator_hovering = noone;
        if(mouse_lclick(pFOCUS))
            animator_focusing = noone;
            
        if(mouse_rpress(pFOCUS)) {
            context_selecting_item = noone;
            context_selecting_prop = noone;
        }
        
        #region draw
            hovering_folder = PROJECT.timelines;
            hovering_order  = 0;
            
            var _itx, _ity = -1, _itw;
            
            if(item_dragging != noone) {
            	var last_y = 0;
            	
            	_itx = 0;
            	_ity = dopesheet_y + ui(2);
            	_itw = tool_width;
            	
	            for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
	                var _cont = timeline_contents[i];
	                if(!_cont.show && PROJECT.animationDisplay.show_nodes) continue;
	                
	                var _y = _cont.y - oy;
	                var _h = _cont.h;
	                
	                if(array_exists(item_draggings, _cont)) continue;
	                
	                if(_cont.type == "folder") {
	                    if(msy > _y && msy <= _y + _h) {
	                        hovering_folder = _cont.item;
	                        hovering_order  = -1;
	                        
	                        _itx = (_cont.depth + 1) * ui(20);
		                    _ity = _y + _h;
		                    _itw = tool_width - (_cont.depth + 1) * ui(20);
	                    } 
	                    
	                } else if(_cont.type == "node") {
	                    if(msy > _y && msy <= _y + _h / 2) {
	                        hovering_folder = _cont.parent;
	                        hovering_order  = _cont.index;
	                        
	                        _itx = _cont.depth * ui(20);
		                    _ity = _y;
		                    _itw = tool_width - _cont.depth * ui(20);
		                    
	                    } else if(msy > _y + _h / 2 && msy <= _y + _h) {
	                        hovering_folder = _cont.parent;
	                        hovering_order  = _cont.index + 1;
	                        
	                        _itx = _cont.depth * ui(20);
		                    _ity = _y + _h;
		                    _itw = tool_width - _cont.depth * ui(20);
	                    }
	                }
	                
	                last_y = _y + _h;
	            }
	            
	            if(msy > last_y) {
	                hovering_folder = PROJECT.timelines;
	                hovering_order  = array_length(hovering_folder.contents);
	                
	                _itx = 0;
	                _ity = last_y;
	                _itw = tool_width;
	            }
            }
            
             item_selectings = _item_selectings;
            _item_selectings = [];
            
             item_hovering   = _item_hovering;
            _item_hovering   = noone;
            
            if(mouse_lpress(pFOCUS)) 
            for( var i = 0, n = array_length(timeline_contents); i < n; i++ )
                timeline_contents[i].item.selecting = false;
            
            for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
                var _cont = timeline_contents[i];
                if(!_cont.show && PROJECT.animationDisplay.show_nodes) continue;
                
                var _y = _cont.y;
                var _h = _cont.h;
                
                if(array_exists(item_draggings, _cont))
                    continue;
                
                if(_y + _h < 0) continue;
                if(_y > h) break;
                
                if(_cont.type == "node") {
	                var _node = _cont.node;
	                var _lx = ui(4);
	                var _ly = _cont.y - oy;
	                var _lw = tool_width - ui(8);
	                var _lh = _cont.h;
	                var _lc = _node.attributes.color;
	                
	                if(_lc != -1) {
	                	_lc = colorMultiply(_lc, CDEF.main_mdblack);
						draw_sprite_stretched_ext(THEME.box_r2, 0, _lx, _ly, _lw, _lh, _lc);
	                } else 
						draw_sprite_stretched_ext(THEME.box_r2, 0, _lx, _ly, _lw, _lh, CDEF.main_mdblack);
					// if(_sel) draw_sprite_stretched_ext(THEME.box_r2, 1, _x, _y, _w, lh, COLORS._main_accent, 1);
                }
				
                if(PROJECT.animationDisplay.show_nodes) drawDopesheet_Label_Item(_cont, 0, _cont.y - oy, msx, msy);
                
                if(_cont.type == "node" && (_cont.item.show || !PROJECT.animationDisplay.show_nodes)) {
                	var prop = _cont.item;
                    var tx   = tool_width;
        			var ty   = -infinity;
        			var ah;
        			
        			var _anims = _cont.animations;
	                for( var j = 0, m = array_length(_anims); j < m; j++ ) {
	                    ah = drawDopesheet_Label_Animator(_cont, _cont.node, _anims[j], msx, msy);
	                    ty = max(ty, _anims[j].y - 1);
	                }
	                
                }
            }
            
            if(_ity != -1) {
                draw_set_color(COLORS._main_accent);
                draw_line_width(_itx, _ity, _itx + _itw, _ity, 2);
            }    
            
            if(_item_dragging != noone) {
                if(point_distance(msx, msy, item_dragging_mx, item_dragging_my) > ui(6)) {
                    item_dragging  = _item_dragging;
                    _item_dragging = noone;
                    
                    item_draggings = array_clone(item_selectings, 1);
	                item_draggings = array_unique(item_draggings);
	                
                    for( var i = 0, n = array_length(item_draggings); i < n; i++ ) 
            			item_draggings[i].item.removeSelf();
                }
            }
        
            if(mouse_lrelease()) {
	            if(item_dragging != noone) {
	            	for( var i = 0, n = array_length(item_draggings); i < n; i++ ) {	
	            		var _it = item_draggings[i].item;
	            		
		            	if(hovering_order == -1) 
		                    array_insert(hovering_folder.contents, 0, _it);
		                else {
		                    var _ind = min(array_length(hovering_folder.contents), hovering_order);
		                    array_insert(hovering_folder.contents, _ind, _it);
		                }
		                
		                _it.parent = hovering_folder;
	            	}
	            }
            	
            	item_draggings = [];
                _item_dragging = noone;
                 item_dragging = noone;
            }
            
            if(mouse_lpress(pFOCUS)) { // clear selection
            	if(item_hovering == noone || item_hovering.type != "node") {
	            	PANEL_GRAPH.nodes_selecting = [];
	            	PANEL_GRAPH.refreshDraw();
	            	
	            	// for( var i = 0, n = array_length(timeline_contents); i < n; i++ )
	            	// 	timeline_contents[i].item.selecting = false;
	            	
            	}
            }
        #endregion
        
        BLEND_OVERRIDE
		gpu_set_colorwriteenable(0,0,0,1);
		draw_sprite_stretched_ext(s_fx_pixel, 0, 0, 0, tool_width, dopesheet_h - topbar_height, 0, 0);
		draw_sprite_stretched(THEME.ui_panel_bg, 4, 0, 0, tool_width, dopesheet_h - topbar_height);
		gpu_set_colorwriteenable(1,1,1,1);
		BLEND_NORMAL
		
        surface_reset_target();
        
        if(on_end_dragging_anim != noone && mouse_lrelease()) on_end_dragging_anim = noone;
    }
    
    function dopeSheet_LabelHeader() {
    	var pad = ui(6);
    	
    	var xx = pad;
    	var yy = pad;
    	var ww = pad + tool_width;
    	var hh = topbar_height;
    	var mm = [mx, my];
    	
    	var bb = THEME.button_hide_fill;
    	var bs = top_frame_height - ui(4);
    	var bx = xx + ui(2);
    	var by = yy + ui(2);
    	
    	// Frame
    	
    	var tw = ui(48);
    	tb_frame.rx = x;
    	tb_frame.ry = y;
    	tb_frame.setFocusHover(pFOCUS, pHOVER);
    	tb_frame.setLabel($"/{GLOBAL_TOTAL_FRAMES}");
    	tb_frame.setColor(COLORS._main_accent).setLabelColor(COLORS._main_text);
    	tb_frame.draw(bx, by, tw, bs, GLOBAL_CURRENT_FRAME + 1, mm);
    	bx += tw + ui(4);
    	
    	tw = ui(32);
    	tb_framerate.rx = x;
    	tb_framerate.ry = y;
    	tb_framerate.setColor(COLORS._main_text_sub);
    	tb_framerate.setFocusHover(pFOCUS, pHOVER);
    	tb_framerate.draw(bx, by, tw, bs, PROJECT.animator.framerate, mm);
    	bx += tw + ui(4);
    	
    	// Left
    	
    	var b = buttonInstant_Pad(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, tooltip_mark_prev, THEME.marker_goto, 1);
    	if(b == 2) toPrevMarker();
    	bx += bs + ui(1);
    	
    	var b = buttonInstant_Pad(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, tooltip_mark_togg, THEME.marker);
    	if(b == 2) toggleMarker(GLOBAL_CURRENT_FRAME + 1);
    	bx += bs + ui(1);
    	
    	var b = buttonInstant_Pad(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, tooltip_mark_next, THEME.marker_goto, 0);
    	if(b == 2) toNextMarker();
    	bx += bs + ui(1);
    	
    	draw_set_color(CDEF.main_dkblack);
    	bx += ui(1); draw_line_width(bx, by + ui(2), bx, by + bs - ui(2), 2); bx += ui(1);
    	
    	// Right
    	
    	bx = ww - bs - ui(2);
    	var spr = THEME.timeline_hide_24;
    	var sid = show_hidden;
    	var scc = show_hidden? COLORS._main_icon : COLORS._main_accent;
    	var b = buttonInstant_Pad(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, tooltip_hidden, spr, sid, scc);
    	if(b == 2) show_hidden = !show_hidden;
    	if(b == 3) menuCallGen("animation_header_shy");
    	bx -= bs + ui(1);
    	
    	var sel = !array_empty(PANEL_GRAPH.nodes_selecting);
    	var spr = sel? THEME.folder_sel : THEME.folder;
    	var txt = sel? __txt("New Folder from Selection") : __txt("New Folder");
    	var b = buttonInstant_Pad(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, txt, spr, 0, COLORS._main_icon);
    	if(b == 2) {
    		if(sel) dopesheet_new_folder_select();
    		else    dopesheet_new_folder();
    	}
    	bx -= bs + ui(1);
    	
    }
    
    ////- Draw
    
    function drawDopesheet() { 
    	if(item_dragging != noone) pHOVER = false;
    	var pad = ui(6);
    	
    	#region Tool width
    		var cc = COLORS._main_icon;
    		var aa = .5;
    		
	    	if(tool_width_drag) {
	            CURSOR = cr_size_we;
	            cc = COLORS._main_icon_light;
				aa = 1;
				
	            tool_width = tool_width_start + (mx - tool_width_mx);
	            tool_width = clamp(tool_width, tool_width_min, w - ui(128));
	            
	            if(mouse_lrelease()) {
	            	if(tool_width > tool_width_min)
	            		tool_width_exp  = tool_width;
	            	tool_width_drag = false;
	            }
	        }
	        
	        var sx0 = padding + tool_width;
	        var sx1 = sx0 + animPad;
            var cy  = pad + dopesheet_h / 2;
	        
	        if(pHOVER && point_in_rectangle(mx, my, sx0, pad, sx1, pad + dopesheet_h)) {
	            CURSOR = cr_size_we;
	            aa = 1;
	            
	            if(DOUBLE_CLICK) {
	            	tool_width = tool_width == tool_width_min? tool_width_exp : tool_width_min;
	            	
	            } else if(mouse_lpress(pFOCUS)) {
	                tool_width_drag  = true;
	                tool_width_start = tool_width;
	                tool_width_mx    = mx;
	            }
	            
	        } 
	        
            draw_set_color(cc);
	        draw_set_alpha(aa);
	        if(THEME_VALUE.panel_separation_type == "frame")
	             draw_line_round(sx0 + animPad/2, cy - ui(12), sx0 + animPad/2, cy + ui(12), ui(2));
	        else draw_line(sx0 + animPad/2, cy - ui(12), sx0 + animPad/2, cy + ui(12));
	        
            draw_set_alpha(1);
        #endregion
        
        if(pFOCUS) addCurrentHotkey("Dopesheet", [[ "Double " + key_get_name(0, MOD_KEY.alt), "Toggle Value Display" ]]);
        
        bar_total_w     = GLOBAL_TOTAL_FRAMES * timeline_scale;
        bar_total_shift = bar_total_w + timeline_shift;
        if(pFOCUS && key_mod_double(ALT)) show_value = !show_value;
        
        mouse_on_timeline = pHOVER && point_in_rectangle(mx, my, bar_x,         pad + topbar_height, 
                                                                 bar_x + bar_w, pad + dopesheet_h );
        
        var _regLine = array_length(PROJECT.animationRegionDisplay);
        topbar_height = top_frame_height + _regLine * region_height + ui(1) * _regLine + bool(_regLine) * ui(1);
        
        var menuCallable = true;
        
        #region Scroll
            dopesheet_y    = lerp_float(dopesheet_y, dopesheet_y_to, 4);
            dopesheet_y_to = clamp(dopesheet_y_to, -dopesheet_y_max, 0);
            
            if(pHOVER && point_in_rectangle(mx, my, pad, pad, bar_x, pad + dopesheet_h) && MOUSE_WHEEL != 0)
                dopesheet_y_to = clamp(dopesheet_y_to + ui(32) * MOUSE_WHEEL, -dopesheet_y_max, 0);
                
            var scr_x    = bar_x + dopesheet_w + ui(4);
            var scr_y    = pad;
            var scr_s    = dopesheet_h;
            var scr_prog = -dopesheet_y / dopesheet_y_max;
            var scr_size =  dopesheet_h / (dopesheet_h + dopesheet_y_max);
            
            var scr_scale_s = scr_s * scr_size;
            var scr_prog_s  = scr_prog * (scr_s - scr_scale_s);
            
            var scr_w   = scroll_w;
            var scr_h   = scr_s;
            var s_bar_w = scroll_w;
            var s_bar_h = scr_scale_s;
            var s_bar_x = scr_x;
            var s_bar_y = scr_y + scr_prog_s;
                
            if(is_scrolling) {
                if(scr_s - scr_scale_s != 0) {
                    dopesheet_y_to = scroll_sy - (my - scroll_my) / (scr_s - scr_scale_s) * dopesheet_y_max;
                    dopesheet_y_to = clamp(dopesheet_y_to, -dopesheet_y_max, 0);
                }
                
                if(mouse_lrelease()) is_scrolling = false;
            }
                
            draw_sprite_stretched_ext(THEME.ui_scrollbar, 0, s_bar_x, scr_y, s_bar_w, scr_s, COLORS.scrollbar_bg, 1);    
            var cc = is_scrolling? COLORS.scrollbar_hover : COLORS.scrollbar_idle;
            
            if(pHOVER && point_in_rectangle(mx, my, scr_x - ui(2), scr_y - ui(2), scr_x + scr_w + ui(2), scr_y + scr_h + ui(2))) {
            	cc = COLORS.scrollbar_hover;
                if(mouse_lclick(pFOCUS)) {
                    is_scrolling = true;
                    scroll_my    = my;
                    scroll_sy    = dopesheet_y_to;
                }
                
            }
            
            draw_sprite_stretched_ext(THEME.ui_scrollbar, 0, s_bar_x, s_bar_y, s_bar_w, s_bar_h, cc, 1);
            
            var _p   = PEN_USE && (is_scrolling || point_in_rectangle(mx, my, scr_x - ui(2), scr_y - ui(2), scr_x + scr_w + ui(2), scr_y + scr_h + ui(2)));
            scroll_w = lerp_float(scroll_w, _p? 12 : scroll_s, 5);
        #endregion
		
        var msx = mx - bar_x;
        var msy = my - pad;
        var _toSel = undefined;
    	
    	dopesheet_surface = surface_verify(dopesheet_surface, dopesheet_w, dopesheet_h);
        surface_set_target(dopesheet_surface);    
        draw_clear_alpha(COLORS.panel_bg_clear, 1);
        
        #region BG & set X, Y for Node and Prop
            draw_sprite_stretched_ext(THEME.ui_panel_bg, 2, 0, 0, bar_w, dopesheet_h, COLORS.panel_animation_timeline_blend, 1);
            
            dopesheet_y_max = 0;
            var key_y = ui(2) + topbar_height + dopesheet_y;
            var c0, c1;
            
            for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
                var _cont = timeline_contents[i];
                var _item = _cont.item;
                
                _cont.y   = key_y;
                _cont.h   = 0;
                
                if(!_cont.show && PROJECT.animationDisplay.show_nodes) continue;
                if(item_dragging != noone && item_dragging.item == _item) continue;
                
                var _expand = _cont.type == "node" && (_item.show || !PROJECT.animationDisplay.show_nodes); 
                
                var _ks = key_y;
                if(_item.color_dsp > -1) {
                    draw_set_color(_item.color_dsp);
                    draw_rectangle(0, _ks - 1, bar_total_shift, _ks + _item.h, false);
                }
                
                if(_item.color_cur > -1) {
                    c0 = colorMultiply(_item.color_cur, COLORS.panel_animation_dope_key_bg);
                    c1 = colorMultiply(_item.color_cur, COLORS.panel_animation_dope_key_bg_hover);
                    
                } else {
                    c0 = COLORS.panel_animation_dope_key_bg;
                    c1 = COLORS.panel_animation_dope_key_bg_hover;
                }
                
                key_y   += _item.h * PROJECT.animationDisplay.show_nodes + _expand * ui(10);
                _cont.h += _item.h * PROJECT.animationDisplay.show_nodes;
                _ks      = key_y - ui(10);
                
                if(_expand) 
                for( var j = 0, m = array_length(_cont.props); j < m; j++ ) {
                    var  prop   = _cont.props[j];
                    var _prop   = prop.prop;
                         prop.y = key_y;
                    
                    var _anims = prop.animations;
                    for( var k = 0, p = array_length(_anims); k < p; k++ ) {
                    	var _anim = _anims[k];
                    	var  ph   = max(ui(18), _anim.h);
                        _anim.y   = key_y;
                        
                        var _vFocus = animator_focusing != noone && _prop == animator_focusing.prop;
                        var _vHover = animator_hovering != noone && _prop == animator_hovering.prop;
                        _anim.hovering = _vHover;
                        
                        if(_item.color_cur > -1) {
                            draw_set_color(c0);
                            draw_rectangle(0, key_y - ui(10), bar_total_shift, key_y + ui(10), false);
                            
                        	     if(_vFocus) draw_sprite_stretched_ext(THEME.box_r2, 0, 0, key_y - ui(8), bar_total_shift, ui(16), c1);
                            else if(_vHover) draw_sprite_stretched_ext(THEME.box_r2, 0, 0, key_y - ui(8), bar_total_shift, ui(16), c1, .9);
                        }
                        
                        if(k) prop.y = key_y;
                        key_y       += ph;
                        _cont.h     += ph;
                    }
                    
                    var _graph_show = _prop.sep_axis? array_any(_prop.attributes.show_graphs, function(v,i) /*=>*/ {return v == true}) : _prop.attributes.show_graph;
                    if(_graph_show && _prop.type != VALUE_TYPE.color) {
                        draw_set_color(c1);
                        draw_rectangle(0, key_y - ui(10), bar_total_shift, key_y + ui(_prop.attributes.graph_h) - ui(2), false);
                        
                        var _gr_h = ui(_prop.attributes.graph_h);
                        key_y   += _gr_h + ui(8);
                        _cont.h += _gr_h + ui(8);
                    }
                }
                
                key_y -= _expand * ui(10);
                dopesheet_y_max += _cont.h;
            }
            
            dopesheet_y_max = max(0, dopesheet_y_max - dopesheet_h + ui(48));
            
            region_draw_bg();
    		
            draw_set_color_alpha(COLORS.panel_animation_frame_divider, .3);
            BLEND_ADD
            var _stW = 1 * timeline_scale;
            if(_stW > 5) {
	            var _st = ceil(-timeline_shift / _stW);
	            var _fr = _st + ceil(bar_w / _stW);
	            
	            for(var i = _st; i <= _fr; i++) {
	                var fx = i * timeline_scale + timeline_shift; 
	            	draw_line(fx, ui(16), fx, dopesheet_h);
	            }
            }
            
            draw_set_alpha(.6);
            var _stW = timeline_separate * timeline_scale;
            if(_stW > 4) {
	            var _st = ceil(-timeline_shift / _stW);
	            var _fr = _st + ceil(bar_w / _stW);
	            
	            for(var i = _st; i <= _fr; i++) {
	                var fx = (i  * timeline_separate) * timeline_scale + timeline_shift; 
	            	draw_line(fx, ui(16), fx, dopesheet_h);
	            }
	            
            }
        	BLEND_NORMAL
            
            var _total = GLOBAL_TOTAL_FRAMES;
            draw_set_color_alpha(COLORS.panel_animation_end_line, .5);
            var fx = _total * timeline_scale + timeline_shift; draw_line(fx, ui(16), fx, dopesheet_h);
            var fx =      0 * timeline_scale + timeline_shift; draw_line(fx, ui(16), fx, dopesheet_h);
            draw_set_alpha(1);
        #endregion
        
        var key_hover = drawDopesheet_Graph();
        
        #region Draw & Edit Keyframes 
        	_keyframe_selecting_f = noone;
        	_keyframe_selecting_l = noone;
        	region_hovering       = noone;
        	value_hovering        = animator_hovering? animator_hovering.prop : noone;
        	if(value_hovering != noone) _HIGHLIGHT_PROP = value_hovering;
        	
        	var _len = array_length(timeline_contents);
        	var _anim, _key;
        	
        	timeline_snap_points = array_verify(timeline_snap_points, _len + 1);
        	timeline_snap_line   = [];
        	
        	////- =Draw Timeline Content
        	
            for( var i = 0; i < _len; i++ ) {
                var _cont = timeline_contents[i];
                if(_cont.type != "node") continue;
                
                var _node  = _cont.node;
                var _anims = _cont.animations;
                
                if(!is_struct(timeline_snap_points[i])) {
	                timeline_snap_points[i] = {
	                	node   : _node,
	                	points : [],
	                }
                } else {
                	timeline_snap_points[i].node   = _node;
                	timeline_snap_points[i].points = [];
                }
                
                if(_node.parameters.timeline_override) {
                	var _x = timeline_shift;
                	var _y = _cont.y;
                	var _s = timeline_scale;
                	
                	var _hovering = _node.drawTimeline(_x, _y, _s, msx, msy, self);
                	if(_hovering) keyframe_boxable = false;
                	timeline_snap_points[i] = _node.timeline_content_snap;
                	
                } else if(PROJECT.animationDisplay.active_region) {
	                var _rs = _node.animation_range_start;
	        		var _re = _node.animation_range_end;
	                	
	                if(_rs != infinity && _rs != _re) { // Animation Area
	                	var _keyFirst = (_rs + 1) * timeline_scale + timeline_shift;
	        			var _keyLast  = (_re + 1) * timeline_scale + timeline_shift;
	                	
	                	var _cny = _cont.y + ui(10);
	                	
	                	var _ex0 = _keyFirst;
	                	var _ex1 = _keyLast;
	                	var _ey0 = _cny - ui(8);
	                	var _ey1 = _cny + ui(8);
	                	
	                	var frameFirst = (_keyFirst - timeline_shift) / timeline_scale;
	                	var frameLast  = (_keyLast  - timeline_shift) / timeline_scale;
	                	
	                	var _ew = _ex1 - _ex0;
	                	var _eh = _ey1 - _ey0;
	                	var _es = min(_eh, _ew / 3);
	                	
	                	var _shov = PROJECT.animationDisplay.show_nodes && mouse_on_timeline;
	                	var _hovF = _shov && point_in_rectangle(msx, msy, _ex0, _ey0, _ex0 + _es, _ey1);
	                	var _hovL = _shov && point_in_rectangle(msx, msy, _ex1 - _es, _ey0, _ex1, _ey1);
	                	var _hovC = _shov && point_in_rectangle(msx, msy, _ex0, _ey0, _ex1, _ey1);
	                	
	                	var _hov = 0;
	                	if(_hovC) _hov = 1;
	                	if(_hovF) _hov = 2;
	                	if(_hovL) _hov = 3;
	                	
	                	var baseC = _cont.item.getColor();
	                	if(baseC == -1) baseC = CDEF.main_ltgrey;
	                	
	                	var _drg = timeline_content_dragging != undefined && timeline_content_dragging.node == _cont.node;
	                	var _hlg = _hov || _drg;
	                	draw_sprite_stretched_ext(THEME.timeline_content, 0, _ex0, _ey0, _ew, _eh, baseC, .2 + _hlg * .3);
	                	draw_sprite_stretched_add(THEME.timeline_content, 1, _ex0, _ey0, _ew, _eh, baseC, .2);
	                	
	                	if(_drg) draw_sprite_stretched_ext(THEME.timeline_content, 1, _ex0, _ey0, _ew, _eh, COLORS._main_accent, 1);
	                	
	                	var _hlg = _hovF || (_drg && timeline_content_drag_type == 2);
	                	if(_hlg) {
	                		var cc = _drg && timeline_content_drag_type == 2? COLORS._main_accent : baseC;
	                		draw_sprite_stretched_ext(THEME.timeline_content, 0, _ex0, _ey0, _es, _eh, cc, 1);
	                	}
	                	
	                	var _hlg = _hovL || (_drg && timeline_content_drag_type == 3);
	                	if(_hlg) {
	                		var cc = _drg && timeline_content_drag_type == 3? COLORS._main_accent : baseC;
	                		draw_sprite_stretched_ext(THEME.timeline_content, 0, _ex1 - _es, _ey0, _es, _eh, cc, 1);
	                	}
	                	
	                	if(_hov) {
	                		keyframe_boxable = false;
	                		
	                		if(DOUBLE_CLICK) {
	                			var _allKeys = [];
	                			for( var j = 0, m = array_length(_anims); j < m; j++ )
				                    array_append(_allKeys, _anims[j].values);
				                
				                _toSel = _allKeys;
				                
	                		} else if(mouse_lpress(pFOCUS)) {
	                			timeline_content_dragging   = _cont;
	                			timeline_content_drag_type  = _hov;
	                			
	                			timeline_content_drag_dx       = 0;
	                			timeline_content_drag_mx       = msx;
	                			timeline_content_drag_range[0] = frameFirst;
	                			timeline_content_drag_range[1] = frameLast;
	                		}
	                	}
	                	
	                	timeline_snap_points[i].points = [ frameFirst, frameLast ];
	                }
                }
	            
                for( var j = 0, m = array_length(_anims); j < m; j++ ) {
                    _key = drawDopesheet_AnimatorKeys(_cont, _anims[j], msx, msy);
                    if(_key != noone) key_hover = _key;
                }
                
            }
        	
        	if(keyframe_boxing) {
            	array_append(keyframe_selecting, keyframe_box_sel);
            	array_unique(keyframe_selecting);
            }
            
            var _markers = PROJECT.timelineMarkers;
            timeline_snap_points[_len] = {
            	node   : undefined,
            	points : PROJECT.timelineMarkersArray,
            }
            
        	for( var i = 0, n = array_length(timeline_snap_line); i < n; i++ ) {
            	var _snapx = timeline_shift + timeline_snap_line[i] * timeline_scale;
            	
            	draw_set_color(COLORS._main_icon);
            	draw_line(_snapx, 0, _snapx, h);
        	}
            
            if(timeline_content_dragging != undefined) {
            	timeline_content_drag_dx += (msx - timeline_content_drag_mx) / timeline_scale;
            	timeline_content_drag_mx  = msx;
            	
            	var _delta = floor(timeline_content_drag_dx);
            	var _anims = timeline_content_dragging.animations;
            	
            	if(_delta != 0) {
	            	if(timeline_content_drag_type == 1) {
		                for( var j = 0, m = array_length(_anims); j < m; j++ ) {
		                    var _anim  = _anims[j];
					        for(var k = 0, p = array_length(_anim.values); k < p; k++)
					            _anim.values[k].time += _delta;
		                }
		                
	            	} else if(timeline_content_drag_type == 2 || timeline_content_drag_type == 3) {
	            		var _os = timeline_content_drag_range[0] - 1;
	            		var _oe = timeline_content_drag_range[1] - 1;
	            		
	            		timeline_content_drag_range[timeline_content_drag_type - 2] += _delta;
	            		
	            		var _ns = timeline_content_drag_range[0] - 1;
	            		var _ne = timeline_content_drag_range[1] - 1;
	            		
	            		for( var j = 0, m = array_length(_anims); j < m; j++ ) {
		                    var _anim  = _anims[j];
					        for(var k = 0, p = array_length(_anim.values); k < p; k++) {
					            _anim.values[k].time = lerp(_ns, _ne, (_anim.values[k].time - _os) / (_oe - _os));
					        }
		                }
		                
	            	}
	                
	            	timeline_content_drag_dx -= _delta;
	            	
	            	for( var j = 0, m = array_length(_anims); j < m; j++ ) {
                    	_anims[j].updateKeyMap();
                    	_anims[j].node.triggerRender();
	            	}
            	}
            	
            	if(mouse_lrelease()) {
            		timeline_content_dragging = undefined;
            	}
            }
            
            keyframe_selecting_f = _keyframe_selecting_f;
        	keyframe_selecting_l = _keyframe_selecting_l;
            
        	////- =Selection & Stagger
        	var hoverContent = pHOVER && point_in_rectangle(msx, msy, 0, topbar_height, dopesheet_w, dopesheet_h);
        	
	        if(hoverContent && timeline_stretch == 0) { 
	            if(mouse_rpress(pFOCUS) && key_hover == noone)
	                keyframe_selecting = [];
	                
	            var _ctrl = key_mod_press(KCONTROL);
	            if(!key_hover) addCurrentHotkey("Timeline", [[ key_get_name(0, MOD_KEY.ctrl), "Add Keyframe" ]]);
	            
	            if(_ctrl) {
	                var _fr = round((mx - bar_x - timeline_shift) / timeline_scale) - 1;
	                   
	            	if(animator_hovering != noone && key_hover == noone && _fr >= 0) {
		                var _kx = (_fr + 1) * timeline_scale + timeline_shift;
		                var _ky = animator_hovering.y;
		                draw_sprite_ui_uniform(THEME.add, 0, _kx, _ky, .5, COLORS._main_value_positive, 1);
		                
		                if(mouse_lpress(pFOCUS)) {
		                	var _nk  = new valueKey(_fr, variable_clone(animator_hovering.getValue(_fr)), animator_hovering);
		                	var _add = false;
		                	
		                	for(var k = 0; k < array_length(animator_hovering.values); k++) {
			                    var _key = animator_hovering.values[k];
			                    if(_key.time <= _fr) continue;
			                    
		                        array_insert(animator_hovering.values, k, _nk);
		                        _add = true;
		                        break;
			                }
		                	
		                	if(!_add) array_push(animator_hovering.values, _nk);
		                	animator_hovering.updateKeyMap();
		                }
            		}
	            	
	            	if(animator_hovering == noone && mouse_lclick(pFOCUS)) PROJECT.animator.setFrame(_fr);
	            } 
	            
	            if(!_ctrl && mouse_lpress(pFOCUS)) {
		            
	                if(_toSel != undefined)  keyframe_selecting = _toSel;
	                else if(key_hover == noone) {
	                	if(transform_modes == noone) {
			                if(!stagger_mode && keyframe_boxable) {
		                		if(!key_mod_press(SHIFT))
		                			keyframe_selecting = [];
			                    
			                    keyframe_box_sel = array_clone(keyframe_selecting, 1);
			                    keyframe_boxing  = true;
			                    keyframe_box_sx  = msx;
			                    keyframe_box_sy  = msy;
			                    
			                } else 
			                	keyframe_selecting = [];
	                	}
	                	
	                } else if(key_mod_press(SHIFT)) {
	                	array_toggle(keyframe_selecting, key_hover);
	                	
	                } else if(!array_exists(keyframe_selecting, key_hover)) {
	                	keyframe_selecting = [ key_hover ];
	                }
	                
	                if(stagger_mode == 1) {
	                    if(key_hover == noone || !array_exists(keyframe_selecting, key_hover)) 
	                        stagger_mode = 0;
	                    else {
	                        arrangeKeys();
	                        stagger_index = array_find(keyframe_selecting, key_hover);
	                        stagger_mode  = 2;
	                    }
	                    
	                } else if(stagger_mode == 2) {
	                    stagger_mode = 0;
	                    UNDO_HOLDING = false;
	                    
	                } 
	            }
	            
	            keyframe_boxable = true; 
	            
	            if(stagger_mode == 2) {
	                var ts = keyframe_selecting[stagger_index].time;
	                var tm = max(0, round((mx - bar_x - timeline_shift) / timeline_scale) - 1);
	                var st = tm - ts;
	                
	                staggerKeys(stagger_index, st);
	            }
	        }
        
            if(__selecting_key_highlight != noone && array_empty(keyframe_selecting))
            	__selecting_key_highlight = noone;
            
	        if(keyframe_dragging) { // drag key
	            if(keyframe_drag_type == KEYFRAME_DRAG_TYPE.move) {
	                var tt = round((mx - bar_x - timeline_shift) / timeline_scale) - 1;
	                tt = max(tt, 0);
	                
	                var sh = tt - keyframe_dragging.time;
	                var edited = false;
	                
	                for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
	                    var k  = keyframe_selecting[i];
	                    var kt = k.time + sh;
	                    
	                    if(k.anim.setKeyTime(k, kt, false, true))
	                        edited = true;
	                }
	                
	                if(edited) UNDO_HOLDING = true;
	                setTOOLTIP($"{__txt("Frame")} {floor(tt)+1}");
	                
	                if(mouse_lrelease()) {
	                    keyframe_dragging = noone;
	                    
	                    for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
	                        var k = keyframe_selecting[i];
	                        k.anim.setKeyTime(k, k.time, true, true);
	                    }
	                    
	                    UNDO_HOLDING = false;
	                }
	                
	            } else if(keyframe_drag_type == KEYFRAME_DRAG_TYPE.scale) {
	            	var tt = round((mx - bar_x - timeline_shift) / timeline_scale) - 1;
	                tt = max(tt, 0);
	                
	                var _sf = keyframe_drag_sv.time;
	                var _st = keyframe_dragging.time;
	                
	                if(_st != _sf) {
		                var _sca = (tt - _sf) / (_st - _sf);
		            	var edited = false;
		                
		                for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
		                    var k  = keyframe_selecting[i];
		                    var kt = _sf + (k.time - _sf) * _sca;
		                    
		                    if(k.anim.setKeyTime(k, kt, false, true))
		                        edited = true;
		                }
		                
		                if(edited) UNDO_HOLDING = true;
		                
		                var _tsca = (tt - _sf) / (keyframe_drag_st - _sf);
	                	setTOOLTIP($"{__txt("Key stretch")} {keyframe_drag_st - _sf} > {tt - _sf} [{string_format(_tsca * 100, -1, 2)}%]");
	                }
	                            
	                if(mouse_lrelease()) {
	                    keyframe_dragging = noone;
	                    
	                    for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
	                        var k  = keyframe_selecting[i];
	                        k.anim.setKeyTime(k, k.time, true, true);
	                    }
	                    
	                    UNDO_HOLDING = false;
	                }
	                
	            } else {
	                var _dx = ((keyframe_dragging.time + 1) - (mx - bar_x - timeline_shift) / timeline_scale) / 2;
	                var _in = keyframe_dragging.ease_in;
	                var _ot = keyframe_dragging.ease_out;
	            	
	                switch(keyframe_drag_type) {
	                    case KEYFRAME_DRAG_TYPE.ease_in :
	                    	_dx = clamp(_dx, 0, 2);
	                    	
	                        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
	                            var k = keyframe_selecting[i];
	                            
	                            k.ease_in_type = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
	                            k.ease_in[0]   = _dx;
	                            k.ease_in[1]   = 1;
	                        }
	                    
	                        break;
	                    case KEYFRAME_DRAG_TYPE.ease_out :
	                    	_dx = clamp(-_dx, 0, 2);
	                    	
	                        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
	                            var k = keyframe_selecting[i];
	                            
	                            k.ease_out_type = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
	                            k.ease_out[0]   = _dx;
	                            k.ease_out[1]   = 0;
	                        }
	                        break;
	                        
	                    case KEYFRAME_DRAG_TYPE.ease_both :
	                    	_dx = abs(_dx);
                            _dx = clamp(_dx, 0, 2);
                    		if(_dx < .1) _dx = 0;
                            
	                        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
	                            var k  = keyframe_selecting[i];
	                            
	                            k.ease_in_type  = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
	                            k.ease_in[0]    = _dx;
	                            k.ease_in[1]    = 1;
	                        
	                            k.ease_out_type = _dx > 0? CURVE_TYPE.bezier : CURVE_TYPE.linear;
	                            k.ease_out[0]   = _dx;
	                            k.ease_out[1]   = 0;
	                        }
	                        break;
	                }
                    
                    if(keyframe_dragging_mx != mx)
                    	keyframe_dragging.anim.node.triggerRender(); 
                    keyframe_dragging_mx = mx;
                    
	                if(mouse_lrelease()) {
	                    keyframe_dragging = noone;
	                    UNDO_HOLDING      = false;
	                }
	            }
	        }
        #endregion
        
        #region Overlay 
            var cc = PROJECT.animator.is_playing? COLORS._main_value_positive : COLORS._main_accent;
            var aa = (GLOBAL_CURRENT_FRAME >= 0 && GLOBAL_CURRENT_FRAME < GLOBAL_TOTAL_FRAMES) * .5 + .5;
            
            var _phover = pHOVER && msy > topbar_height;
            for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
                var _cont = timeline_contents[i];
                if(!_cont.show && PROJECT.animationDisplay.show_nodes) continue;
                
                var _hov  = _cont.item.drawDopesheetOver(timeline_shift, _cont.y, timeline_scale, msx, msy, _phover, pFOCUS);
                if(is_undefined(_hov)) continue;
                if(_hov) keyframe_boxable = false;
            }
            
	        draw_sprite_stretched_ext( THEME.ui_panel_bg_header, 0, 0, 0, bar_w, topbar_height, CDEF.main_mdwhite );
	        
        	region_draw(msx, msy);
	        
			#region Frame number
	            var _stW = timeline_separate * timeline_scale;
	            var _st  = ceil(-timeline_shift / _stW);
	            var _fr  = _st + ceil(bar_w / _stW);
	            
	            for(var i = _st; i <= _fr; i++) {
	                var bar_frame = i * timeline_separate;
	                var ln_x = bar_frame * timeline_scale + timeline_shift;
	                var ln_a = (bar_frame < 0 || bar_frame > GLOBAL_TOTAL_FRAMES)? .5 : 1;
	                
	                draw_set_text(f_p2, fa_center, fa_top, COLORS._main_text_sub, ln_a);
	                draw_text_add(ln_x, PANEL_PAD, bar_frame);
	            }
	            
	            draw_set_alpha(1);
	            draw_set_text(f_p2, fa_center, fa_top, CDEF.main_mdwhite);
	            var end_x = GLOBAL_TOTAL_FRAMES * timeline_scale + timeline_shift;
	            draw_text_add(end_x, PANEL_PAD, GLOBAL_TOTAL_FRAMES);
            
	            var end_x = 0 * timeline_scale + timeline_shift;
	            draw_text_add(end_x, PANEL_PAD, 0);
	            
	            if(pHOVER && point_in_rectangle(mx, my, 0, 0, w, h)) {
	            	var _frame_hover   = round((msx - timeline_shift) / timeline_scale);
	            	var _frame_hover_x = _frame_hover * timeline_scale + timeline_shift;
	            	
		            draw_set_text(f_p2, fa_center, fa_top, COLORS._main_text_sub, .5);
		            draw_text_add(_frame_hover_x, PANEL_PAD, _frame_hover);
		            draw_set_alpha(1);
	            }
            #endregion
            
            if(PROJECT.onion_skin.enabled) { // ONION SKIN
                var rang = PROJECT.onion_skin.range;
                var colr = PROJECT.onion_skin.color;
            
                var fr = GLOBAL_CURRENT_FRAME + 1;
                var tx = fr * timeline_scale + timeline_shift;
                var sx = (fr + rang[0]) * timeline_scale + timeline_shift;
                var ex = (fr + rang[1]) * timeline_scale + timeline_shift;
                var y0 = PANEL_PAD;
                var y1 = top_frame_height;
                var yc = (y0 + y1) / 2;
            
                draw_sprite_stretched_ext(THEME.timeline_onion_skin, 0, sx, y0, tx - sx, y1 - y0, colr[0], 1);
                draw_sprite_stretched_ext(THEME.timeline_onion_skin, 1, tx, y0, ex - tx, y1 - y0, colr[1], 1);
            
                var _sx = (fr + rang[0]) * timeline_scale + timeline_shift - ui(8);
                var _ex = (fr + rang[1]) * timeline_scale + timeline_shift + ui(8);
            
                if(point_in_circle(msx, msy, _sx, yc, ui(8))) {
                    draw_sprite_ui(THEME.arrow, 2, _sx, yc, 1, 1, 0, colr[0], 1);
                
                    if(mouse_lpress(pFOCUS))
                        onion_dragging = 0;
                    timeline_draggable = false;
                    
                } else
                    draw_sprite_ui(THEME.arrow, 2, _sx, yc, 1, 1, 0, colr[0], 0.5);
            
                if(point_in_circle(msx, msy, _ex, yc, ui(8))) {
                    draw_sprite_ui(THEME.arrow, 0, _ex, yc, 1, 1, 0, colr[1], 1);
                
                    if(mouse_lpress(pFOCUS))
                        onion_dragging = 1;
                    timeline_draggable = false;
                    
                } else 
                    draw_sprite_ui(THEME.arrow, 0, _ex, yc, 1, 1, 0, colr[1], 0.5);
                
                if(onion_dragging != noone) {
                    if(onion_dragging == 0) {
                        var mf = round((msx - timeline_shift + ui(8)) / timeline_scale) - fr;
                            mf = min(mf, 0);
                    
                        if(PROJECT.onion_skin.range[0] != mf)
                            PROJECT.onion_skin.range[0] = mf;
                        
                    } else if(onion_dragging == 1) {
                        var mf = round((msx - timeline_shift - ui(8)) / timeline_scale) - fr;
                            mf = max(mf, 0);
                    
                        if(PROJECT.onion_skin.range[1] != mf)
                            PROJECT.onion_skin.range[1] = mf;
                    }
                    
                    if(mouse_lrelease())
                        onion_dragging = noone;
                }
            }
            
            #region Current frame cursor
	            draw_set_font(f_p2);
	            var bar_line_x = (GLOBAL_CURRENT_FRAME + 1) * timeline_scale + timeline_shift;
	            draw_set_color_alpha(cc, aa);
	            var fx = (GLOBAL_CURRENT_FRAME+1) * timeline_scale + timeline_shift; draw_line(fx, top_frame_height, fx, dopesheet_h);
	            draw_set_alpha(1);
	            
	            var cf = string(GLOBAL_CURRENT_FRAME + 1);
	            var tw = string_width(cf) + ui(4);
	            var th = top_frame_height - 2;
	            var tx = bar_line_x - tw / 2;
	            var ty = 2;
	            
	            if(timeline_frame_typing && timeline_stretch == 0) {
		            draw_sprite_stretched_ext(THEME.timeline_frame_box, 0, tx, ty, tw, th, CDEF.main_dkblack, 1);
		            draw_sprite_stretched_ext(THEME.timeline_frame_box, 1, tx, ty, tw, th, cc, 1);
		            
		            draw_set_text(f_p2, fa_center, fa_top, cc);
		            draw_text_add(bar_line_x, PANEL_PAD, cf);
		            
	            } else {
		            draw_sprite_stretched_ext(THEME.timeline_frame_box, 0, tx, ty, tw, th, cc, 1);
		            
		            draw_set_text(f_p2, fa_center, fa_top, colorMultiply(cc, COLORS.panel_animation_dopesheet_frame_number));
		            draw_text_add(bar_line_x, PANEL_PAD, cf);
	            }
	            
	            if(timeline_frame_typing && timeline_stretch) {
	            	var bar_end_x = GLOBAL_TOTAL_FRAMES * timeline_scale + timeline_shift;
	            	var cc = COLORS._main_value_positive;
	            	var cf = string(GLOBAL_TOTAL_FRAMES);
	            	var tw = string_width(cf) + ui(4);
	            	var tx = bar_end_x - tw / 2;
	            	
	            	draw_sprite_stretched_ext(THEME.timeline_frame_box, 0, tx, ty, tw, th, CDEF.main_dkblack, 1);
		            draw_sprite_stretched_ext(THEME.timeline_frame_box, 1, tx, ty, tw, th, cc, 1);
		            
		            draw_set_text(f_p2, fa_center, fa_top, cc);
		            draw_text_add(bar_end_x, PANEL_PAD, cf);
	            }
	        #endregion
	            
			#region Markers
				var _markers = PROJECT.timelineMarkers;
				var _s = .5;
				var _y = sprite_get_height(THEME.timeline_marker) * .5 * _s - ui(2);
				
				var _mkHover = undefined;
				
				for( var i = 0, n = array_length(_markers); i < n; i++ ) {
					var _m = _markers[i];
					var _f = _m.frame;
					var _l = _m.label;
					var _c = _m.color;
					var _a  = .85;
					
					var mrx = timeline_shift + _f * timeline_scale;
					var mry = _y;
					
					var _curr = _f - 1 == GLOBAL_CURRENT_FRAME;
					var _hv   = pHOVER && point_in_circle(msx, msy, mrx, mry, ui(5));
					var _drg  = marker_dragging == _m;
					
					if(_hv) {
						if(_l != "") setTOOLTIP(_l);
						_mkHover = _m;
					}
					
					if(_hv || _drg) {
						_a = 1;
						mry += ui(2);
					}
					
					draw_sprite_ui(THEME.timeline_marker, 1, mrx, mry, _s, _s, 0, _c, _a);
					if(_drg) draw_sprite_ui(THEME.timeline_marker_select, 1, mrx, mry, _s, _s, 0, COLORS._main_accent, 1);
				}
				
				if(_mkHover != undefined) {
					timeline_draggable = false;
					
					if(mouse_lpress(pFOCUS)) marker_dragging = _mkHover;
					if(mouse_rpress(pFOCUS)) {
						menuCall("", [
							menuItem(__txt("Edit Marker") + "...", function(m) /*=>*/ 
								{return dialogPanelCall(new Panel_Animation_Marker_Settings(m), mouse_mx + ui(8), mouse_my + ui(8), 
									{ anchor: ANCHOR.left | ANCHOR.bottom })}).setParam(_mkHover),
							menuItem(__txt("Remove Marker"),  function(m) /*=>*/ {return array_remove(PROJECT.timelineMarkers, m)}).setParam(_mkHover),
						]);
						
						menuCallable = false;
					}
				}
				
				if(marker_dragging != undefined) {
					marker_dragging.frame = round((msx - timeline_shift) / timeline_scale);
					
					if(mouse_lrelease())
						marker_dragging = undefined;
				}
			#endregion
			
        #endregion
        
        #region End Line
        	var stx = bar_total_shift;
	        var sty = ui(10);
	        var drw = timeline_stretch > 0;
	        var _cc = timeline_stretch == 1? COLORS._main_accent : COLORS._main_value_positive;
	        
			if(!GLOBAL_IS_PLAYING && timeline_stretch == 0 && pHOVER && point_in_circle(msx, msy, stx, sty, sty)) { 
				_cc = COLORS._main_icon_light;
				drw = true;
			}
	        
            if(drw) {
	        	draw_set_color(_cc);
	        	var fx = GLOBAL_TOTAL_FRAMES * timeline_scale + timeline_shift; 
	        	draw_line(fx, sty - ui(10), fx, sty + ui(10));
            }
        #endregion
        
        drawSelectorStep();
        if(keyframe_boxing) {
            drawSelector(keyframe_box_sx, keyframe_box_sy, msx, msy);
            if(mouse_lrelease()) keyframe_boxing = false;
        }
        drawSelectorFade();
        
        BLEND_OVERRIDE
		gpu_set_colorwriteenable(0,0,0,1);
		draw_sprite_stretched_ext(s_fx_pixel, 0, 0, 0, dopesheet_w, dopesheet_h, 0, 0);
		draw_sprite_stretched(THEME.ui_panel_bg, 4, 0, 0, dopesheet_w, dopesheet_h);
		gpu_set_colorwriteenable(1,1,1,1);
		BLEND_NORMAL
		
        surface_reset_target();
        
    	////- =Draw
    	
        drawDopesheet_Label();
        var pd = pad;
        
        draw_sprite_stretched_ext( THEME.ui_panel_bg,        1, pd, pd, tool_width, dopesheet_h);
        draw_sprite_stretched_ext( THEME.ui_panel_bg_header, 0, pd, pd, tool_width, topbar_height, CDEF.main_mdwhite );
        draw_surface_safe(dopesheet_name_surface, pd, pd + topbar_height);
        // draw_sprite_stretched_ext( THEME.ui_panel,           1, pd, pd, tool_width, dopesheet_h,      COLORS.panel_frame_inner );
        
        draw_sprite_stretched(     THEME.ui_panel_bg, 1, bar_x, pd, bar_w, dopesheet_h );
        draw_surface_safe(dopesheet_surface, bar_x, pd);
        draw_sprite_stretched_ext( THEME.ui_panel,    1, bar_x, pd, bar_w, dopesheet_h, COLORS.panel_frame_inner );
        
        draw_sprite_stretched(THEME.ui_panel_bg_cover, 1, bar_x, pd, bar_w, dopesheet_h);
        
    	drawActionTooltip();
		
		if(mouse_lrelease()) anim_toggle_key = 0;
		
    	////- =Actions
    	
    	if(__anim_hide_holding != undefined && mouse_lrelease()) __anim_hide_holding = undefined;
    	
        if(menuCallable && mouse_rpress(pFOCUS)) { // context menu
        	__selecting_frame = clamp(round((mx - bar_x - timeline_shift) / timeline_scale), 0, GLOBAL_TOTAL_FRAMES - 1);
        	
            if(point_in_rectangle(mx, my, bar_x, pd, bar_x + dopesheet_w, pd + dopesheet_h)) {
            	if(anim_region_hovering != undefined)    region_context_menu();
                else if(array_empty(keyframe_selecting)) menuCallGen("animation_keyframe_empty");
                else                                     menuCallGen("animation_keyframe");
                
                if(array_length(keyframe_selecting) > 1)
                	__selecting_key_highlight = key_hover;
                
            } else if(point_in_rectangle(mx, my, pd, pd + topbar_height, pd + tool_width, pd + dopesheet_h)) {
                if(context_selecting_prop != noone) {
                    if(context_selecting_prop.sepable) menuCallGen("animation_name_prop_axis");
                    else                               menuCallGen("animation_name_prop");
                }
                
                else if(context_selecting_item == noone)                    menuCallGen("animation_name_empty");
                else if(is(context_selecting_item.item, timelineItemNode))  menuCallGen("animation_name_item");
                else if(is(context_selecting_item.item, timelineItemGroup)) menuCallGen("animation_name_group");
                
            }
            
        } // context menu
        
    	dopeSheet_LabelHeader();
    	dopeSheet_TimelineScrub();
    	dopeSheet_TimelineStretch();
    	
        transformKeys();
        
    	////- =Overlay
    	
    	if(animation_analyze) {
    		var bs = ui(28);
    		var bx = bar_x + bar_w - ui(4) - bs;
    		var by = pd + ui(4);
    		
    		if(buttonInstant(THEME.button_def, bx, by, bs, bs, [mx,my], pHOVER, pFOCUS, __txt("Analyze on"), 
    			THEME.keyframe_analyze, 0, COLORS._main_value_positive, 1, .75) == 2)
    			animation_analyze = false;
    	}
    	
        if(item_dragging != noone) {
        	var n = array_length(item_draggings);
        	var _dx = mx - item_dragging_dx + n * ui(8);
        	var _dy = my - item_dragging_dy + n * ui(8);
        	
        	for( var i = 0; i < n; i++ ) {
        		var _it = item_draggings[i];
        		var _aa = lerp(.1, .5, (i + 1) / n);
    			drawDopesheet_Label_Item(_it, _dx, _dy, -1, -1, _aa);
    			
    			_dx -= ui(8);
    			_dy -= ui(8);
        	}
        }
    }
    
    function setActionTooltip(txt, time = 1) { tooltip_action = txt; tooltip_action_time = time; return self; }
    function drawActionTooltip() {
    	if(tooltip_action_time <= 0) return;
    	var pad = ui(6);
    	
    	tooltip_action_time -= DELTA_TIME;
    	var aa = clamp(tooltip_action_time * 2, 0, 1);
    	
    	draw_set_text(f_p3, fa_right, fa_bottom, COLORS._main_text_sub);
    	var txt = tooltip_action;
    	var tw  = string_width(txt)  + ui(6 * 2);
    	var th  = string_height(txt) + ui(3 * 2);
    	
    	var tx1 = bar_x + bar_w - ui(4);
    	var ty1 = pad + dopesheet_h - ui(4);
    	var tx0 = tx1 - tw;
		var ty0 = ty1 - th;
		
		draw_sprite_stretched_ext(THEME.textbox, 3, tx0, ty0, tw, th, CDEF.main_white, aa);
		draw_set_alpha(aa);
		draw_text_add(tx1 - ui(6), ty1 - ui(3), txt);
		draw_set_alpha(1);
    }
    
    ////- Range
    
    function range_reset()     { 
    	recordAction_variable_change(PROJECT.animator, "frame_range_start", PROJECT.animator.frame_range_start);
    	recordAction_variable_change(PROJECT.animator, "frame_range_end",   PROJECT.animator.frame_range_end);
    	PROJECT.animator.frame_range_start = undefined; 
    	PROJECT.animator.frame_range_end   = undefined;
    }
    
    function range_set_start(_frame = PROJECT.animator.current_frame + 1) { 
    	recordAction_variable_change(PROJECT.animator, "frame_range_start", PROJECT.animator.frame_range_start);
    	recordAction_variable_change(PROJECT.animator, "frame_range_end",   PROJECT.animator.frame_range_end);
    	PROJECT.animator.frame_range_start = _frame; 
    	PROJECT.animator.frame_range_end   = PROJECT.animator.frame_range_end ?? PROJECT.animator.frames_total;
    }
    function range_set_end(_frame = PROJECT.animator.current_frame + 1)   { 
    	recordAction_variable_change(PROJECT.animator, "frame_range_start", PROJECT.animator.frame_range_start);
    	recordAction_variable_change(PROJECT.animator, "frame_range_end",   PROJECT.animator.frame_range_end);
    	PROJECT.animator.frame_range_start = PROJECT.animator.frame_range_start ?? 0; 
    	PROJECT.animator.frame_range_end   = _frame; 
    }
    
    function range_set_start_current()  { range_set_start();                  }
    function range_set_start_selected() { range_set_start(__selecting_frame); }
    
    function range_set_end_current()    { range_set_end();                    }
    function range_set_end_selected()   { range_set_end(__selecting_frame);   }
    
    ////- Regions

    region_hovering = noone;
    region_resize   = undefined;
    region_resize_s = 0;
    region_resize_v = 0;
    region_resize_x = 0;
    
    region_stretch       = undefined;
    region_stretch_t     = 0;
    region_stretch_s     = 0;
    region_stretch_e     = 0;
    region_stretch_dir   = 0;
    region_stretch_m     = 0;
    region_stretch_keys  = [];
    region_stretch_anims = [];
    
    region_drag    = undefined;
    region_draging = 0;
    region_drag_x0 = 0;
    region_drag_x1 = 0;
    region_drag_m  = 0;
    
    region_drag_mode  = false;
    region_drag_keys  = [];
    region_drag_anims = [];
        
    function region_draw_bg() {
    	BLEND_ADD 
    	draw_set_alpha(.05);
    	
        for( var i = 0, n = array_length(PROJECT.animationRegions); i < n; i++ ) {
        	var _reg = PROJECT.animationRegions[i]; 
        	var _col = _reg.color;
    		var _fst = _reg.frameStart;
    		var _fed = _reg.frameEnd;
    		
    		var bx0 = _fst * timeline_scale + timeline_shift;
    		var bx1 = _fed * timeline_scale + timeline_shift;
    		
    		draw_rectangle_color(bx0, 0, bx1, dopesheet_h, _col, c_black, c_black, _col, false);
        }
		
		draw_set_alpha(1);
		BLEND_NORMAL 
    }
    
    function region_draw(msx, msy) {
    	var _regions = PROJECT.animationRegionDisplay;
    	
    	var regHover = undefined;
    	var hanHover = false;
    	var _dsFrame = THEME_VALUE.panel_separation_type == "frame";
    	
    	var region_resize_hovering  = false;
    	var region_resize_hover_col = c_white;
    	var region_resize_hover_x   = 0;
    	var region_resize_hover_y   = 0;
    	
    	var hanW = ui(6);
    	
    	draw_set_circle_precision(16);
    	gpu_set_tex_filter(true);
    	for( var i = 0, n = array_length(_regions); i < n; i++ ) {
    		var _line = _regions[i];
    		var  by0  = top_frame_height + i * (region_height + ui(1));
    		var  by1  = by0 + region_height;
    		
    		for( var j = 0, m = array_length(_line); j < m; j++ ) {
        		var _reg = _line[j];
        		var _lab = _reg.label;
        		var _col = _reg.color;
        		var _fst = _reg.frameStart;
        		var _fed = _reg.frameEnd;
        		
        		var bx0 = _fst * timeline_scale + timeline_shift;
        		var bx1 = _fed * timeline_scale + timeline_shift;
        		
        		var hany = _dsFrame? (by0 + by1) / 2 : by1;
        		
        		var _hov = anim_region_hovering == _reg;
    			var _sel = PROJECT.animator.region_selecting == _reg;
    		
        		var _hoving = pHOVER && point_in_rectangle(msx, msy, bx0, by0, bx1, by1 + ui(1));
        		if(_hoving) regHover = _reg;
        		
        		bx0 += ui(1);
        		bx1 -= ui(1);
        		
        		var tc = _col;
        		if(_dsFrame) {
	        		draw_sprite_stretched_ext(THEME.box_r2, 0, bx0, by0 + 1, bx1 - bx0, region_height - 1, _col, .3 + _sel * .7);
	        		if(_hov) draw_sprite_stretched_add(THEME.box_r2, 1, bx0, by0 + 1, bx1 - bx0, region_height - 1, _col, .5);
	        		
	        		tc = _sel? (_color_get_light(_col) > .4? CDEF.main_dkblack : CDEF.main_white) : _col;
        			
        		} else {
	        		draw_set_color(_col);
	        		draw_set_alpha(.5 + .25 * _hov + .5 * _sel);
	        		draw_line_width(bx0, by1, bx1, by1, ui(1.5 + .5 * _hov));
	        		draw_set_alpha(1);
	        		
        		}
        		
        		draw_set_text(f_p4, fa_left, fa_bottom, tc);
        		draw_text_add(bx0 + ui(4), by1, _lab);
        		
        		var _resize = _hoving || anim_region_hovering == undefined;
        		if(!_resize) continue;
        		
    			var h0 = pHOVER && point_in_rectangle(msx, msy, bx0 - hanW, by0, bx0 + hanW, by1);
    			var h1 = pHOVER && point_in_rectangle(msx, msy, bx1 - hanW, by0, bx1 + hanW, by1);
    			
    			h0 |= region_resize == _reg && region_resize_s == 0;
    			h1 |= region_resize == _reg && region_resize_s == 1;
    			
    			if(h0) { 
    				region_resize_hover_col = _col;
					region_resize_hover_x   = bx0;
					region_resize_hover_y   = by0;
    			}
    			
        		if(h1) { 
    				region_resize_hover_col = _col;
					region_resize_hover_x   = bx1;
					region_resize_hover_y   = by0;
        		}
        		
        		if(h0 || h1) {
        			addCurrentHotkey("Region", [[ key_get_name(0, MOD_KEY.alt), "Scale Keyframes" ]]);
        			
        			hanHover = true;
        			if(mouse_lpress(pFOCUS)) {
				        if(key_mod_press(ALT)) {
				        	region_stretch   = _reg;
						    region_stretch_t = 0;
						    region_stretch_s = _fst;
						    region_stretch_e = _fed;
						    region_stretch_m = msx;
						    region_stretch_dir = h0? 0 : 1;
						    
				        } else {
				        	region_resize   = _reg;
					        region_resize_s = h0? 0 : 1;
					        region_resize_v = h0? _fst : _fed;
					        region_resize_x = msx;
					        
				        }
        			}
        		}
        		
    		}
    	}
    	gpu_set_tex_filter(false);
    	
    	if(hanHover) {
    		var xx = region_resize_hover_x;
    		var yy = region_resize_hover_y;
    		var cc = region_resize_hover_col;
    		draw_sprite_stretched_ext(THEME.box_r2, 0, xx - hanW, yy + 1, hanW * 2, region_height - 1, cc);
    		draw_sprite_stretched_ext(THEME.box_r2, 2, xx - hanW, yy + 1, hanW * 2, region_height - 1, c_black);
    		
    		keyframe_boxable = false;
    		regHover = undefined;
    	}
    	
    	anim_region_hovering = regHover;
    	
    	if(regHover) {
    		addCurrentHotkey("Region", [[ key_get_name(0, MOD_KEY.alt), "Move Keyframes" ]]);
    		
    		if(mouse_lpress(pFOCUS)) {
				PROJECT.animator.region_selecting = PROJECT.animator.region_selecting == regHover? undefined : regHover;
				
				region_drag      = regHover;
				region_draging   = 1;
				region_drag_m    = msx;
				region_drag_x0   = regHover.frameStart;
	    		region_drag_x1   = regHover.frameEnd;
	    		
	    		region_drag_mode  = key_mod_press(ALT);
				
				if(region_drag_mode) {
					region_drag_keys  = [];
					region_drag_anims = [];
					
					for (var m = 0, n = array_length(PROJECT.allNodes); m < n; m++) {
	                    var _node = PROJECT.allNodes[m];
	                    if(!_node || !_node.active) continue;
	                    
	                    for(var i = 0, o = array_length(_node.inputs); i < o; i++) {
	                        var in = _node.inputs[i];
	                        if(!in.is_anim) continue;
	                        
	                        var _include = false;
	                        for(var j = 0, p = array_length(in.animator.values); j < p; j++) {
	                            var t = in.animator.values[j];
	                            if(t.time+1 >= region_drag_x0 && t.time+1 <= region_drag_x1) {
	                            	array_push(region_drag_keys, t);
	                            	if(!_include) {
		                            	array_push(region_drag_anims, in.animator);
		                            	_include = true;
	                            	}
	                            }
	                        }
	                        
	                        if(!in.sep_axis) continue;
	                        
	                        var _anims = in.getAnimators();
	                        for(var k = 0, p = array_length(_anims); k < p; k++ ) {
	                        	var _include = false;
		                        for(var j = 0, q = array_length(_anims[k].values); j < q; j++) {
		                            var t = _anims[k].values[j];
		                            if(t.time+1 >= region_drag_x0 && t.time+1 <= region_drag_x1) {
		                            	array_push(region_drag_keys, t);
		                            	if(!_include) {
			                            	array_push(region_drag_anims, _anims[k]);
			                            	_include = true;
		                            	}
		                            }
		                        }
	                        }
	                    }
	                }
					
					for( var i = 0, n = array_length(region_drag_keys); i < n; i++ ) {
						var _keys = region_drag_keys[i];
						_keys.__ratio = _keys.time;
					}
				}
    		}
    	}
    	
    	if(region_drag != undefined) {
    		
    		if(region_draging == 1) {
    			var dx = msx - region_drag_m;
    			if(abs(dx) > ui(8)) 
    				region_draging = 2;
    			
    		} else if(region_draging == 2) {
    			var dx = round((msx - region_drag_m) / timeline_scale);
    			region_drag.frameStart = region_drag_x0 + dx;
    			region_drag.frameEnd   = region_drag_x1 + dx;
    			
    			if(region_drag_mode) {
					for( var i = 0, n = array_length(region_drag_keys); i < n; i++ ) {
						var _keys = region_drag_keys[i];
						_keys.time = _keys.__ratio + dx;
					}
		    		
		    		if(mouse_lrelease()) {
		    			for( var i = 0, n = array_length(region_drag_keys); i < n; i++ ) {
							var _keys = region_drag_keys[i];
							if(PREFERENCES.panel_animation_quan_scale)
                            	_keys.time = round(_keys.time);
						}
						
						for( var i = 0, n = array_length(region_drag_anims); i < n; i++ )
							region_drag_anims[i].recalculateKeys();
		    		}
    			}
    		}
    		
    		if(mouse_lrelease()) {
    			PROJECT.regionUpdate();
    			region_drag    = undefined;
    			region_draging = 0;
    		}
    	}
    	
    	if(region_resize != undefined) {
    		var dx = round((msx - region_resize_x) / timeline_scale);
    		var vv = region_resize_v + dx;
    		
    		if(region_resize_s == 0) region_resize.frameStart = vv;
    		if(region_resize_s == 1) region_resize.frameEnd   = vv;
    		
    		if(mouse_lrelease()) {
    			if(region_resize.frameStart - region_resize.frameEnd == 0)
    				array_remove(_regions, region_resize);
    				
    			PROJECT.regionUpdate();
    			region_resize = undefined;
    		}
    	}
    	
    	if(region_stretch != undefined) {
    		switch(region_stretch_t) {
    			case 0 :
    				var dx = abs(region_stretch_m - msx);
    				if(dx < ui(4)) break;
    				
					region_stretch_keys  = [];
					region_stretch_anims = [];
					region_stretch_t     = 1;

					for (var m = 0, n = array_length(PROJECT.allNodes); m < n; m++) {
	                    var _node = PROJECT.allNodes[m];
	                    if(!_node || !_node.active) continue;
	                    
	                    for(var i = 0, o = array_length(_node.inputs); i < o; i++) {
	                        var in = _node.inputs[i];
	                        if(!in.is_anim) continue;
	                        
	                        var _include = false;
	                        for(var j = 0, p = array_length(in.animator.values); j < p; j++) {
	                            var t = in.animator.values[j];
	                            if(t.time+1 >= region_stretch_s && t.time+1 <= region_stretch_e) {
	                            	array_push(region_stretch_keys, t);
	                            	if(!_include) {
		                            	array_push(region_stretch_anims, in.animator);
		                            	_include = true;
	                            	}
	                            }
	                        }
	                        
	                        if(!in.sep_axis) continue;
	                        
	                        var _anims = in.getAnimators();
	                        for(var k = 0, p = array_length(_anims); k < p; k++ ) {
	                        	var _include = false;
		                        for(var j = 0, q = array_length(_anims[k].values); j < q; j++) {
		                            var t = _anims[k].values[j];
		                            if(t.time+1 >= region_stretch_s && t.time+1 <= region_stretch_e) {
		                            	array_push(region_stretch_keys, t);
		                            	if(!_include) {
			                            	array_push(region_stretch_anims, _anims[k]);
			                            	_include = true;
		                            	}
		                            }
		                        }
	                        }
	                    }
	                }
					
					for( var i = 0, n = array_length(region_stretch_keys); i < n; i++ ) {
						var _keys = region_stretch_keys[i];
						_keys.__ratio = (_keys.time+1 - region_stretch_s) / (region_stretch_e - region_stretch_s);
					}
    				break;
    				
    			case 1 : 
    				var dx = round((msx - region_stretch_m) / timeline_scale);
		    		
		    		if(region_stretch_dir == 0) region_stretch.frameStart = region_stretch_s + dx;
		    		if(region_stretch_dir == 1) region_stretch.frameEnd   = region_stretch_e + dx;
		    		
		    		if(abs(dx) > 0) {
						for( var i = 0, n = array_length(region_stretch_keys); i < n; i++ ) {
							var _keys = region_stretch_keys[i];
							_keys.time = lerp(region_stretch.frameStart, region_stretch.frameEnd, _keys.__ratio)-1;
						}
		    		}
		    		
		    		if(mouse_lrelease()) {
		    			for( var i = 0, n = array_length(region_stretch_keys); i < n; i++ ) {
							var _keys = region_stretch_keys[i];
							if(PREFERENCES.panel_animation_quan_scale)
                            	_keys.time = round(_keys.time);
						}
						
						for( var i = 0, n = array_length(region_stretch_anims); i < n; i++ )
							region_stretch_anims[i].recalculateKeys();
		    		}
    				break;
    				
    		}
    		
    		if(mouse_lrelease()) {
    			region_stretch = undefined;
				region_stretch_keys  = [];
				region_stretch_anims = [];
    		}
    	}
    }
    
    function region_create() {
    	var _region  = new animationRegion();
    	
    	_region.label      = "Region";
		_region.color      = c_white;
		_region.frameStart = GLOBAL_CURRENT_FRAME + 1;
		_region.frameEnd   = TOTAL_FRAMES;
		
		dialogPanelCall(new Panel_Animation_Region_Settings(_region));
    	PROJECT.addRegion(_region);
    }
    
    function region_clear() {
		PROJECT.animationRegions = [];
		PROJECT.animator.region_selecting = undefined;
		PROJECT.regionUpdate();
    }
    
    function region_context_menu() {
    	menuCall("animation_region", [
    		menuItem(__txt("Edit Region"),   function(r) /*=>*/ {return dialogPanelCall(new Panel_Animation_Region_Settings(r), mouse_mx + ui(8), mouse_my + ui(8))})
    			.setParam(anim_region_hovering),
    			
    		menuItem(__txt("Remove Region"), function(r) /*=>*/ { 
    			array_remove(PROJECT.animationRegions, r);
    			if(r == PROJECT.animator.region_selecting) PROJECT.animator.region_selecting = undefined;
    			PROJECT.regionUpdate();
			}, THEME.cross).setParam(anim_region_hovering),
				
    		menuItem(__txt("Remove All Regions"), function() /*=>*/ {return region_clear()}, THEME.cross).setParam(),
			
     	]);
    }
    	
    ////- Actions
    	
    function doDuplicate() {
        if(array_empty(keyframe_selecting)) return;
        
        var clones = [];
        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
            var cl = keyframe_selecting[i].cloneAnimator(,, false);
            if(cl == noone) continue;
            array_push(clones, cl);
        }
        
        if(array_empty(clones)) return;
        
        keyframe_selecting = clones;
        keyframe_dragging  = keyframe_selecting[0];
        keyframe_drag_type = KEYFRAME_DRAG_TYPE.move;
        keyframe_drag_mx   = mx;
        keyframe_drag_my   = my;
        keyframe_dragging_mx = mx;
    }
    
    function doCopy() {
        copy_clipboard = [];
        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ )
            array_push(copy_clipboard, keyframe_selecting[i]);
    }
    
    function doPaste(targetValue = noone) {
        if(array_empty(copy_clipboard)) return;
        
        var kLen = array_length(copy_clipboard);
        var minx = array_reduce(copy_clipboard, function(t,k,i) /*=>*/ {return min(t, k.time)}, infinity);
        var kShf = GLOBAL_CURRENT_FRAME - minx;
        
        
        var multiVal = false;
        var __curVal = copy_clipboard[0].anim;
        for( var i = 1; i < kLen; i++ ) if(__curVal != copy_clipboard[i].anim) multiVal = true;
        
        if(targetValue == noone) {
        	for( var i = 0; i < kLen; i++ ) copy_clipboard[i].cloneAnimator(kShf, noone);
        	return;
        }
        
        if(!multiVal) {
        	for( var i = 0; i < kLen; i++ ) copy_clipboard[i].cloneAnimator(kShf, targetValue.animator);
        	return;
        }
        
        // multival targeted
        var nodeTo = targetValue.node;
        for( var i = 0; i < kLen; i++ ) {
            var propFrom = copy_clipboard[i].anim.prop;
            var propTo   = noone;
            
            for( var j = 0; j < array_length(nodeTo.inputs); j++ ) {
                if(nodeTo.inputs[j].name == propFrom.name) {
                    propTo = nodeTo.inputs[j].animator;
                    copy_clipboard[i].cloneAnimator(kShf, propTo);
                    break;
                }
            }
        }
        
    }
	
	function doQuantize() {
		for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
			var k = keyframe_selecting[i];
			k.time = round(k.time);
		}
	}
	
    function repeatKeys_anim(_anim) {
    	__anim = _anim;
    	var _keys = array_filter(keyframe_selecting, function(k) /*=>*/ {return k.anim == __anim});
        if(array_length(_keys) < 2) return;
        
    	var _tLast   = array_reduce(_anim.values,       function(v, k) /*=>*/ {return max(v, k.time)}, -infinity);
    	var _kFirst  = array_reduce(_keys, function(v, k) /*=>*/ {return min(v, k.time)},  infinity);
    	var _kLast   = array_reduce(_keys, function(v, k) /*=>*/ {return max(v, k.time)}, -infinity);
    	var _kLength = _kLast - _kFirst;
    	var _kEnds_last = -infinity;
    	
        if(array_length(_keys) == 2) {
        	for( var i = 0, n = array_length(_keys); i < n; i++ ) {
	    		var _k = _keys[i];
	    		var _nt = _tLast + _kLength + (_k.time - _kFirst);
	    		var _nk = _k.clone(_anim);
	    		
	    		_nk.value = variable_clone(_k.value);
	    		_nk.time  = _nt;
	    		_kEnds_last = max(_kEnds_last, _nt);
	    		
	    		array_push(_anim.values, _nk);
	    	}
        	
        } else {
	    	for( var i = 0, n = array_length(_keys); i < n; i++ ) {
	    		var _k = _keys[i];
	    		if(_k.time == _kFirst) continue;
	    		
	    		var _nt = _tLast + (_k.time - _kFirst);
	    		var _nk = _k.clone(_anim);
	    		
	    		_nk.value = variable_clone(_k.value);
	    		_nk.time  = _nt;
	    		_kEnds_last = max(_kEnds_last, _nt);
	    		
	    		array_push(_anim.values, _nk);
	    	}
        }
        
    	array_sort(_anim.values, function(a,b) /*=>*/ {return a.time - b.time});
    	_anim.updateKeyMap();
    	_anim.prop.node.triggerRender();
    }
    function repeatKeys() {
        if(array_empty(keyframe_selecting)) return;
        
        var _anims = array_create_ext(array_length(keyframe_selecting), function(i) /*=>*/ {return keyframe_selecting[i].anim});
            _anims = array_unique(_anims);
        
        array_foreach(_anims, function(a) /*=>*/ {return repeatKeys_anim(a)});
    }
    
    function distributeKeys_anim(_anim, _fr, _to) {
    	__anim = _anim;
    	var _keys = array_filter(keyframe_selecting, function(k) /*=>*/ {return k.anim == __anim});
        if(array_length(_keys) <= 2) return;
        
    	array_sort(_keys, function(a,b) /*=>*/ {return a.time - b.time});
    	for( var i = 0, n = array_length(_keys); i < n; i++ ) {
    		var _k = _keys[i];
    		var _t = lerp(_fr, _to, i / (n - 1));
    		
    		_k.time = _t;
    	}
    	
    	array_sort(_anim.values, function(a,b) /*=>*/ {return a.time - b.time});
    	_anim.updateKeyMap();
    	_anim.prop.node.triggerRender();
    }
    function distributeKeys() {
        if(array_length(keyframe_selecting) <= 2) return;
        
        var _anims = array_create_ext(array_length(keyframe_selecting), function(i) /*=>*/ {return keyframe_selecting[i].anim});
            _anims = array_unique(_anims);
        
    	__kFirst = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return min(v, k.time)},  infinity);
    	__kLast  = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return max(v, k.time)}, -infinity);
    	array_sort(keyframe_selecting, function(a,b) /*=>*/ {return sign(a.time - b.time)});
    	
        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
        	var _k = keyframe_selecting[i];
        	var _t = lerp(__kFirst, __kLast, i / (n - 1));
        	_k.time = _t;
        }
        
        array_foreach(_anims, function(a) /*=>*/ {return a.updateKeyMap()});
    }
    
    function alignKeys(halign = fa_left) {
        if(array_empty(keyframe_selecting)) return;
        
        __tt = 0;
        
        switch(halign) {
            case fa_left  : __tt = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return min(v, k.time)},  infinity); break;
            case fa_right : __tt = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return max(v, k.time)}, -infinity); break;
                
            case fa_center :    
            	__tt = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return v + k.time}, 0);
                __tt = round(__tt / array_length(keyframe_selecting));
                break;
        }
        
        array_foreach(keyframe_selecting, function(k) /*=>*/ { k.anim.setKeyTime(k, __tt,, true) });
    }
    
    function arrangeKeys() {}
    
    function staggerKeys(_index, _stag) {
        var modified = false;
        var t = keyframe_selecting[_index].time;
        
        for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
            var k = keyframe_selecting[i];
            var _t = t + abs(i -  _index) * _stag;
            
            modified = k.anim.setKeyTime(k, _t) || modified;
        }
        
        if(modified) UNDO_HOLDING = true;
    }
    
    function modulateKeys(_type = KEYFRAME_MODULATE.envelope) {
    	if(array_empty(keyframe_selecting)) return;
        
        __anim = keyframe_selecting[0].anim;
        __prop = __anim.prop; 
        __keys = array_filter(keyframe_selecting, function(k) /*=>*/ {return k.anim == __anim});
        
	    if(!isGraphable(__prop) || __prop.type == VALUE_TYPE.color) return;
        if(array_length(__keys) < 2) return;
        
	    __prop.attributes.show_graph = true;
    	modulate_animator = __anim;
	    modulate_keys     = array_create_ext(array_length(__keys), function(v) /*=>*/ {return [__keys[v], __keys[v].clone()]});
	    
	    var _kFirst = array_reduce(__keys, function(v, k) /*=>*/ {return min(v, k.time)},  infinity);
    	var _kLast  = array_reduce(__keys, function(v, k) /*=>*/ {return max(v, k.time)}, -infinity);
    	var _vFirst = array_reduce(__keys, function(v, k) /*=>*/ {return min(v, array_min(k.value))},  infinity);
    	var _vLast  = array_reduce(__keys, function(v, k) /*=>*/ {return max(v, array_max(k.value))}, -infinity);
    	
	    modulate_range       = [ _kFirst, _kLast ];
	    modulate_value_range = [ _vFirst, _vLast ];
	    
	    modulate_curve  = CURVE_DEF_01;
	    modulate_amount = [ 0, 0 ];
	    modulate_type   = _type;
    }
    
	function reverseKeys_anim(_anim, _fr, _to) {
		__anim = _anim;
    	var _keys = array_filter(keyframe_selecting, function(k) /*=>*/ {return k.anim == __anim});
        if(array_length(_keys) < 2) return;
        
    	for( var i = 0, n = array_length(_keys); i < n; i++ ) {
    		var _k = _keys[i];
    		var _t = _to - (_k.time - _fr);
    		_k.time = _t;
    	}
    	
    	array_sort(_anim.values, function(a,b) /*=>*/ {return a.time - b.time});
    	_anim.updateKeyMap();
    	_anim.prop.node.triggerRender();
	}
	function reverseKeys() {
		if(array_length(keyframe_selecting) < 2) return;
		
		var _anims = array_create_ext(array_length(keyframe_selecting), function(i) /*=>*/ {return keyframe_selecting[i].anim});
            _anims = array_unique(_anims);
        
    	__kFirst = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return min(v, k.time)},  infinity);
    	__kLast  = array_reduce(keyframe_selecting, function(v, k) /*=>*/ {return max(v, k.time)}, -infinity);
    	
        array_foreach(_anims, function(a) /*=>*/ {return reverseKeys_anim(a, __kFirst, __kLast)});
        
	}
	
	function transferEase() {
		if(__selecting_key_highlight == noone)    return;
		if(array_length(keyframe_selecting) <= 1) return;
		
		var t = __selecting_key_highlight;
		for( var i = 0, n = array_length(keyframe_selecting); i < n; i++ ) {
			var k = keyframe_selecting[i];
			if(k == t) continue;
			
			k.ease_in  = [ t.ease_in[0],  t.ease_in[1]  ];
			k.ease_out = [ t.ease_out[0], t.ease_out[1] ];
			
			k.ease_in_type  = t.ease_in_type;
			k.ease_out_type = t.ease_out_type;
		}
	}
}