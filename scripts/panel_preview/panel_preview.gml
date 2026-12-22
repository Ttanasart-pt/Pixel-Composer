#region global
	#region ___function calls
	    function panel_preview_add_node()    { CALL("preview_add_node");   PANEL_PREVIEW.callAddDialog();  }
	    function panel_preview_clear_tool()  { CALL("preview_clear_tool"); PANEL_PREVIEW.clearTool();      }
	    
	    function panel_preview_focus_content()              { CALL("preview_focus_content");             PANEL_PREVIEW.fullView(0, false, true);  }
	    function panel_preview_save_current_frame()         { CALL("preview_save_current_frame");        PANEL_PREVIEW.saveCurrentFrame();        }
	    function panel_preview_saveCurrentFrameToFocus()    { CALL("preview_save_to_focused_file");      PANEL_PREVIEW.saveCurrentFrameToFocus(); }
	    function panel_preview_saveCurrentFrameProject()    { CALL("preview_save_to_project");           PANEL_PREVIEW.saveCurrentFrameProject(); }
	    function panel_preview_save_all_current_frame()     { CALL("preview_save_all_current_frame");    PANEL_PREVIEW.saveAllCurrentFrames();    }
	    function panel_preview_preview_window()             { CALL("preview_preview_window");            create_preview_window(PANEL_PREVIEW.getNodePreview());  }
	    function panel_preview_cycle_channel()              { CALL("preview_cycle_channel");             PANEL_PREVIEW.cyclePreviewChannel();     }
	    
	    function panel_preview_pan()                  { CALL("preview_pan");                       PANEL_PREVIEW.view_drag_key(); }
	    function panel_preview_zoom()                 { CALL("preview_zoom");                      PANEL_PREVIEW.view_zoom_key(); }
	    
	    function panel_preview_3d_view_front()        { CALL("preview_3d_front_view");             PANEL_PREVIEW.d3_view_action_front();  }
	    function panel_preview_3d_view_back()         { CALL("preview_3d_back_view");              PANEL_PREVIEW.d3_view_action_back();   }
	    function panel_preview_3d_view_right()        { CALL("preview_3d_right_view");             PANEL_PREVIEW.d3_view_action_right();  }
	    function panel_preview_3d_view_left()         { CALL("preview_3d_left_view");              PANEL_PREVIEW.d3_view_action_left();   }
	    function panel_preview_3d_view_top()          { CALL("preview_3d_top_view");               PANEL_PREVIEW.d3_view_action_top();    }
	    function panel_preview_3d_view_bottom()       { CALL("preview_3d_bottom_view");            PANEL_PREVIEW.d3_view_action_bottom(); }
	    function panel_preview_3d_view_projection()   { CALL("preview_3d_projection_toggle");      PANEL_PREVIEW.d3_view_projection();    }
	    
	    function panel_preview_set_zoom(zoom)         { CALL("preview_preview_set_zoom");          PANEL_PREVIEW.fullViewNoTool(zoom);    }
	    
	    function panel_preview_set_tile_off()         { CALL("preview_set_tile_off");              PANEL_PREVIEW.tileMode = 0; }
	    function panel_preview_set_tile_horizontal()  { CALL("preview_set_tile_horizontal");       PANEL_PREVIEW.tileMode = 1; }
	    function panel_preview_set_tile_vertical()    { CALL("preview_set_tile_vertical");         PANEL_PREVIEW.tileMode = 2; }
	    function panel_preview_set_tile_both()        { CALL("preview_set_tile_both");             PANEL_PREVIEW.tileMode = 3; }
	    function panel_preview_set_tile_toggle(d=1)   { CALL("preview_set_tile_toggle");           mod_del_mf0 PANEL_PREVIEW.tileMode mod_del_mf1 PANEL_PREVIEW.tileMode mod_del_mf2  4 mod_del_mf3  4 mod_del_mf4; }
	    
	    function panel_preview_set_split_off()        { CALL("preview_set_split_off");             PANEL_PREVIEW.splitView = 0;        }
	    function panel_preview_set_split_horizontal() { CALL("preview_set_split_horizontal");      PANEL_PREVIEW.splitView = 1;        }
	    function panel_preview_set_split_vertical()   { CALL("preview_set_split_vertical");        PANEL_PREVIEW.splitView = 2;        } 
	    function panel_preview_toggle_split_view(d=1) { CALL("preview_toggle_split_view");         mod_del_mf0 PANEL_PREVIEW.splitView mod_del_mf1 PANEL_PREVIEW.splitView mod_del_mf2  3 mod_del_mf3  3 mod_del_mf4 }
	    
	    function panel_preview_new_preview_window()   { CALL("preview_new_preview_window");        PANEL_PREVIEW.new_preview_window();    }
	    function panel_preview_saveCurrentFrame()     { CALL("preview_saveCurrentFrame");          PANEL_PREVIEW.saveCurrentFrame();      }
	    function panel_preview_saveAllCurrentFrames() { CALL("preview_saveAllCurrentFrames");      PANEL_PREVIEW.saveAllCurrentFrames();  }
	    function panel_preview_copyCurrentFrame()     { CALL("preview_copyCurrentFrame");          PANEL_PREVIEW.copyCurrentFrame();      }
	    function panel_preview_copy_color()           { CALL("preview_copy_color");                PANEL_PREVIEW.copy_color();            }
	    function panel_preview_copy_color_hex()       { CALL("preview_copy_color_hex");            PANEL_PREVIEW.copy_color_hex();        }
	    
	    function panel_preview_toggle_grid_pixel()    { CALL("preview_toggle_grid_pixel");         PROJECT.previewGrid.pixel = !PROJECT.previewGrid.pixel;                  }
	    function panel_preview_toggle_grid_visible()  { CALL("preview_toggle_grid_visible");       PROJECT.previewGrid.show  = !PROJECT.previewGrid.show;                   }
	    function panel_preview_toggle_grid_snap()     { CALL("preview_toggle_grid_snap");          PROJECT.previewGrid.snap  = !PROJECT.previewGrid.snap;                   }
	    
	    function panel_preview_onion_enabled()        { CALL("preview_onion_enabled");             PROJECT.onion_skin.enabled = !PROJECT.onion_skin.enabled;                }
	    function panel_preview_onion_on_top()         { CALL("preview_onion_on_top");              PROJECT.onion_skin.on_top  = !PROJECT.onion_skin.on_top;                 }
	    
	    function panel_preview_set_reset_view_off()   { CALL("preview_set_reset_view_off");        PANEL_PREVIEW.set_reset_view_off();               }
	    function panel_preview_set_reset_view_on()    { CALL("preview_set_reset_view_on");         PANEL_PREVIEW.set_reset_view_on();                }
	    function panel_preview_toggle_reset_view(d=1) { CALL("preview_toggle_reset_view");         mod_del_mf0 PANEL_PREVIEW.resetViewOnDoubleClick mod_del_mf1 PANEL_PREVIEW.resetViewOnDoubleClick mod_del_mf2  2 mod_del_mf3  2 mod_del_mf4; }
	    
	    function panel_preview_set_mode_2d()          { CALL("preview_set_mode_2d");     PANEL_PREVIEW.preview_mode = PREV_MODE.D2; }
	    function panel_preview_set_mode_3d()          { CALL("preview_set_mode_3d");     PANEL_PREVIEW.preview_mode = PREV_MODE.D3; }
	    function panel_preview_toggle_mode(d=1)       { CALL("preview_toggle_mode");     PANEL_PREVIEW.preview_mode = !PANEL_PREVIEW.preview_mode;  }
	    function panel_preview_toggle_original()      { CALL("preview_toggle_original"); PANEL_PREVIEW.togglePreviewOriginal(); }
	    
	    function panel_preview_toggle_lock()          { CALL("preview_toggle_lock");               PANEL_PREVIEW.toggle_lock();        }
	    function panel_preview_toggle_mini()          { CALL("preview_toggle_mini");               PANEL_PREVIEW.toggle_mini();        }
	    function panel_preview_toggle_gizmo()         { CALL("preview_toggle_gizmo");              PANEL_PREVIEW.toggle_gizmo();       }
	    function panel_preview_toggle_gizmo_trans()   { CALL("preview_toggle_gizmo_trans");        PANEL_PREVIEW.toggle_gizmo_trans(); }
	    
		function panel_preview_view_control_toggle()  { PANEL_PREVIEW.view_control_toggle(); }
		function panel_preview_view_control_show()    { PANEL_PREVIEW.view_control_show();   }
		function panel_preview_view_control_hide()    { PANEL_PREVIEW.view_control_hide();   }
		
		function panel_preview_select_all()           { PANEL_PREVIEW.selectAll();           }
		function panel_preview_blend_selection()      { PANEL_PREVIEW.blendAtSelection();    }
		
		function panel_preview_tool_l_toggle()        { PROJECT.previewSetting.tool_always_l = !PROJECT.previewSetting.tool_always_l; }
		function panel_preview_tool_r_toggle()        { PROJECT.previewSetting.tool_always_r = !PROJECT.previewSetting.tool_always_r; }
		
		function panel_preview_overlay_2d_toggle()    { PANEL_PREVIEW.render_2d_overlay = !PANEL_PREVIEW.render_2d_overlay; }
		                                                         
	    function __fnInit_Preview() {
	    	var p  = "Preview";
	    	var n  = MOD_KEY.none;
	    	var s  = MOD_KEY.shift;
	    	var c  = MOD_KEY_CTRL;
	    	var a  = MOD_KEY.alt;
	    	var cs = c | MOD_KEY.shift;
	    	
	    	registerFunction(p, "Add Node",                 "A",       s, panel_preview_add_node           ).setMenu("preview_add_node", THEME.add_20)
	        registerFunction(p, "Clear Tool",               vk_escape, n, panel_preview_clear_tool         ).setMenu("preview_focus_content" );
	        
	        registerFunction(p, "Focus Content",            "F", n, panel_preview_focus_content            ).setMenu("preview_focus_content",      THEME.icon_center_canvas )
	        registerFunction(p, "Save Current Frame...",    "S", s, panel_preview_save_current_frame       ).setMenu("preview_save_current_frame", THEME.icon_preview_export).setActiveFn(function() /*=>*/ {return is_surface(PANEL_PREVIEW.getNodePreviewSurface())})
	        registerFunction(p, "Save All Current Frames...","", n, panel_preview_saveAllCurrentFrames     ).setMenu("preview_save_all_current_frames").setActiveFn(function() /*=>*/ {return is_surface(PANEL_PREVIEW.getNodePreviewSurface())})
	        registerFunction(p, "Save to Focused File",     "",  n, panel_preview_saveCurrentFrameToFocus  ).setMenu("preview_save_to_focused_file")
	        registerFunction(p, "Save to Project",          "",  n, panel_preview_saveCurrentFrameProject  ).setMenu("preview_save_to_project")
	        registerFunction(p, "Save all Current Frames...","", n, panel_preview_save_all_current_frame   ).setMenu("preview_save_all_current_frame").setActiveFn(function() /*=>*/ {return is_surface(PANEL_PREVIEW.getNodePreviewSurface())})
	        registerFunction(p, "Preview Window",           "P", c, panel_preview_preview_window           ).setMenu("preview_preview_window")
	        registerFunction(p, "Cycle Channel",            vk_tab, n, panel_preview_cycle_channel         ).setMenu("preview_cycle_channel")
	    
	        registerFunction("", "Preview Pan",             "", c,     panel_preview_pan                   ).setMenu("preview_pan")
	        registerFunction("", "Preview Zoom",            "", a | c, panel_preview_zoom                  ).setMenu("preview_zoom")
	        
	        registerFunction(p, "3D Front View",            vk_numpad1, n, panel_preview_3d_view_front     ).setMenu("preview_3d_front_view")
	        registerFunction(p, "3D Back View",             vk_numpad1, a, panel_preview_3d_view_back      ).setMenu("preview_3d_back_view")
	        registerFunction(p, "3D Right View",            vk_numpad3, n, panel_preview_3d_view_right     ).setMenu("preview_3d_right_view")
	        registerFunction(p, "3D Left View",             vk_numpad3, a, panel_preview_3d_view_left      ).setMenu("preview_3d_left_view")
	        registerFunction(p, "3D Top View",              vk_numpad7, n, panel_preview_3d_view_top       ).setMenu("preview_3d_top_view")
	        registerFunction(p, "3D Bottom View",           vk_numpad7, a, panel_preview_3d_view_bottom    ).setMenu("preview_3d_bottom_view")
	        registerFunction(p, "3D Projection Toggle",     vk_numpad5, n, panel_preview_3d_view_projection).setMenu("preview_3d_toggle_projection")
	        
	        registerFunction(p, "Scale x1",                 "1", n, function() /*=>*/ { panel_preview_set_zoom(1) }    ).setMenu("preview_scale_x1")
	        registerFunction(p, "Scale x2",                 "2", n, function() /*=>*/ { panel_preview_set_zoom(2) }    ).setMenu("preview_scale_x2")
	        registerFunction(p, "Scale x4",                 "3", n, function() /*=>*/ { panel_preview_set_zoom(4) }    ).setMenu("preview_scale_x4")
	        registerFunction(p, "Scale x8",                 "4", n, function() /*=>*/ { panel_preview_set_zoom(8) }    ).setMenu("preview_scale_x8")
	        
	        registerFunction(p, "Tile Off",                 "", n, panel_preview_set_tile_off              ).setMenu("preview_set_tile_off")
	        registerFunction(p, "Tile Horizontal",          "", n, panel_preview_set_tile_horizontal       ).setMenu("preview_set_tile_horizontal")
	        registerFunction(p, "Tile Vertical",            "", n, panel_preview_set_tile_vertical         ).setMenu("preview_set_tile_vertical")
	        registerFunction(p, "Tile Both",                "", n, panel_preview_set_tile_both             ).setMenu("preview_set_tile_both")
	        registerFunction(p, "Tile Draw",                "", n, function() /*=>*/ { PREFERENCES.panel_preview_show_tiles = !PREFERENCES.panel_preview_show_tiles; PREF_SAVE(); } )
	        	.setMenu("preview_set_tile_draw").setToggle(function() /*=>*/ {return PREFERENCES.panel_preview_show_tiles});
	        	
	        registerFunction(p, "Toggle Tile",              "", n, panel_preview_set_tile_toggle           )
	        	.setMenu("preview_toggle_tile", THEME.icon_tile_view)
	        	.setSpriteInd( function() /*=>*/ {return PANEL_PREVIEW.tileMode} )
	        	.setColorFn(   function() /*=>*/ {return PANEL_PREVIEW.tileMode? COLORS._main_accent : COLORS._main_icon} )
	        	.setTooltip(new tooltipSelector(__txt("Tiling"), [ __txt("Off"), __txt("Horizontal"), __txt("Vertical"), __txt("Both") ]))
	        	.setContext([ 
	                 MENU_ITEMS.preview_set_tile_off,
	                 MENU_ITEMS.preview_set_tile_horizontal,
	                 MENU_ITEMS.preview_set_tile_vertical,
	                 MENU_ITEMS.preview_set_tile_both,
	                 -1, 
	                 MENU_ITEMS.preview_set_tile_draw,
	             ])
	        registerFunction(p, "Tiling Settings",          "", n, function(_dat) /*=>*/ { submenuCall(_dat, [
	                 MENU_ITEMS.preview_set_tile_off,
	                 MENU_ITEMS.preview_set_tile_horizontal,
	                 MENU_ITEMS.preview_set_tile_vertical,
	                 MENU_ITEMS.preview_set_tile_both,
	             ]) }).setMenu("preview_tiling_settings", noone, true)
	        
	        registerFunction(p, "Split View Off",           "", n, panel_preview_set_split_off             ).setMenu("preview_set_split_off")
	        registerFunction(p, "Split View Horizontal",    "", n, panel_preview_set_split_horizontal      ).setMenu("preview_set_split_horizontal")
	        registerFunction(p, "Split View Vertical",      "", n, panel_preview_set_split_vertical        ).setMenu("preview_set_split_vertical")
	        registerFunction(p, "Toggle Split View",        "", n, panel_preview_toggle_split_view         )
	        	.setMenu("preview_toggle_split_view", THEME.icon_split_view)
	        	.setSpriteInd( function() /*=>*/ {return PANEL_PREVIEW.splitView} )
	        	.setColorFn(   function() /*=>*/ {return PANEL_PREVIEW.splitView? COLORS._main_accent : COLORS._main_icon} )
	        	.setTooltip(new tooltipSelector(__txt("Split view"), [ __txt("Off"), __txt("Horizontal"), __txt("Vertical"), ]))
	        	.setContext([ 
	                 MENU_ITEMS.preview_set_split_off,
		             MENU_ITEMS.preview_set_split_horizontal,
		             MENU_ITEMS.preview_set_split_vertical,
	             ])
	        registerFunction(p, "Split View Settings",      "", n, function(_dat) /*=>*/ { submenuCall(_dat, [
		             MENU_ITEMS.preview_set_split_off,
		             MENU_ITEMS.preview_set_split_horizontal,
		             MENU_ITEMS.preview_set_split_vertical,
		         ]) }).setMenu("preview_split_view_settings", noone, true)
	                                                                                                        
	        registerFunction(p, "Set Reset View Off",       "", n, panel_preview_set_reset_view_off        ).setMenu("preview_set_reset_view_off")
	        registerFunction(p, "Set Reset View On",        "", n, panel_preview_set_reset_view_on         ).setMenu("preview_set_reset_view_on")
	        registerFunction(p, "Toggle Reset View",        "", n, panel_preview_toggle_reset_view         )
	        	.setMenu("preview_toggle_reset_view", THEME.icon_reset_when_preview).setSpriteInd(function() /*=>*/ {return !PANEL_PREVIEW.resetViewOnDoubleClick} )
	        	.setTooltip(new tooltipSelector(__txt("panel_preview_on_preview", "On Preview Changed"), [ __txt("Center view"), __txt("Keep view") ]))
	                                                               
	        registerFunction(p, "Set Mode 2D",  "", n,     panel_preview_set_mode_2d ).setMenu("preview_set_mode_2d")
	        registerFunction(p, "Set Mode 3D",  "", n,     panel_preview_set_mode_3d ).setMenu("preview_set_mode_3d")
	        registerFunction(p, "Toggle Mode",  vk_tab, s, panel_preview_toggle_mode )
	        	.setMenu("preview_toggle_mode", THEME.icon_preview_mode)
	        	.setSpriteInd(function() /*=>*/ {return PANEL_PREVIEW.preview_lock? 2 : bool(PANEL_PREVIEW.d3_active)} )
	        	.setColorFn(function()   /*=>*/ {return PANEL_PREVIEW.previewing_node && PANEL_PREVIEW.previewing_node.is_3D? COLORS._main_accent : COLORS._main_icon} )
	        	.setTooltip(new tooltipSelector(__txt("Mode"), [ __txt("2D"), __txt("3D"), __txt("3D Locked") ]))
	        	
	        registerFunction(p, "Preview Original", "P", s, panel_preview_toggle_original )
	        	.setMenu("preview_toggle_original", THEME.icon_preview_original)
	        	.setSpriteInd(function() /*=>*/ {return PANEL_PREVIEW.preview_original})
	        	.setColorFn(function()   /*=>*/ {return PANEL_PREVIEW.preview_original? COLORS._main_accent : COLORS._main_icon} )
	        
	        registerFunction(p, "Set Preview Object", "", n, function(_dat) /*=>*/ { 
	        	var _indx = PANEL_PREVIEW.d3_preview_objects;
	        	var _menu = [];
	        	for( var i = 0, n = array_length(_indx); i < n; i++ ) 
	        		_menu[i] = new MenuItem(_indx[i][0], function(i) /*=>*/ { PANEL_PREVIEW.d3_preview_object_index = i; }, _indx[i][1]).setParam(i);
	        	submenuCall(_dat, _menu);
	        }).setMenu("preview_set_3d_object", function() /*=>*/ {return PANEL_PREVIEW.d3_preview_objects[PANEL_PREVIEW.d3_preview_object_index][1]}, true)
	                                   
	        registerFunction(p, "New Preview Window",       "",  n, panel_preview_new_preview_window        ).setMenu("preview_new_preview_window")
	        registerFunction(p, "Copy Current Frame",       "C", c, panel_preview_copyCurrentFrame          ).setMenu("preview_copy_current_frame", THEME.copy)
	        registerFunction(p, "Copy Color",               "",  n, panel_preview_copy_color                ).setMenu("preview_copy_color")
	        registerFunction(p, "Copy Color Hex",           "",  n, panel_preview_copy_color_hex            ).setMenu("preview_copy_color_hex")
	        
	        registerFunction(p, "Toggle Grid",              "G", c,  panel_preview_toggle_grid_visible      ).setMenu("preview_toggle_grid_visible")
	        registerFunction(p, "Toggle Pixel Grid",        "G", cs, panel_preview_toggle_grid_pixel        ).setMenu("preview_toggle_grid_pixel")
	        registerFunction(p, "Toggle Snap to Grid",      "",  n,  panel_preview_toggle_grid_snap         ).setMenu("preview_toggle_grid_snap")
	        
	        registerFunction(p, "Toggle Onion Skin",        "", n, panel_preview_onion_enabled              ).setMenu("preview_onion_enabled")
	        registerFunction(p, "Toggle Onion Skin view",   "", n, panel_preview_onion_on_top               ).setMenu("preview_onion_on_top")
	        registerFunction(p, "Toggle Lock",              "", n, panel_preview_toggle_lock                )
	        	.setMenu("preview_toggle_lock", THEME.lock )
	        	.setSpriteInd( function() /*=>*/ {return !PANEL_PREVIEW.locked} )
	        	.setColorFn(   function() /*=>*/ {return PANEL_PREVIEW.locked? COLORS._main_accent : COLORS._main_icon} )
	        registerFunction(p, "Toggle Minimap",           "", n, panel_preview_toggle_mini               ).setMenu("preview_toggle_mini",        THEME.icon_minimap     ).setSpriteInd(function() /*=>*/  {return PANEL_PREVIEW.minimap_show}    )
	        registerFunction(p, "Toggle Gizmo",             "", n, panel_preview_toggle_gizmo              ).setMenu("preview_toggle_gizmo",       THEME.icon_gizmo       ).setSpriteInd(function() /*=>*/  {return PANEL_PREVIEW.gizmo_show}      )
	        registerFunction(p, "Toggle Gizmo Transform",   "", n, panel_preview_toggle_gizmo_trans        ).setMenu("preview_toggle_gizmo_trans", THEME.icon_gizmo_trans ).setSpriteInd(function() /*=>*/  {return PANEL_PREVIEW.gizmo_transform} )
	        registerFunction(p, "Toggle Left Panel",        "[",n, panel_preview_tool_l_toggle             ).setMenu("preview_toggle_left_tool"                           )
	        registerFunction(p, "Toggle Right Panel",       "]",n, panel_preview_tool_r_toggle             ).setMenu("preview_toggle_right_tool"                          )
	        registerFunction(p, "Toggle 2D Overlay",        "", n, panel_preview_overlay_2d_toggle         ).setMenu("preview_toggle_2d_overlay",  THEME.splash_thumbnail ).setSpriteInd(function() /*=>*/ {return !PANEL_PREVIEW.render_2d_overlay} )
	        
	        registerFunction(p, "Popup",            		"", n, function() /*=>*/ { create_preview_window(PANEL_PREVIEW.getNodePreview());         }).setMenu("preview_popup",          THEME.node_goto_thin    )
	        registerFunction(p, "Grid Settings...",         "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_Grid_Setting())  })
	        	.setMenu("preview_grid_settings",  THEME.icon_grid_setting )
	        	.setSpriteInd( function() /*=>*/ {return PROJECT.previewGrid.show || PROJECT.previewGrid.pixel} )
	        	.setColorFn(   function() /*=>*/ {return PROJECT.previewGrid.show || PROJECT.previewGrid.pixel? COLORS._main_accent : COLORS._main_icon} )
	        	
	        registerFunction(p, "Onion Skin Settings...",   "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_Onion_Setting()) })
	        	.setMenu("preview_onion_settings", THEME.onion_skin )
	        	.setSpriteInd( function() /*=>*/ {return PROJECT.onion_skin.enabled}     )
	        	.setColorFn(   function() /*=>*/ {return PROJECT.onion_skin.enabled? c_white : COLORS._main_icon} )
	        	
	        registerFunction(p, "3D View Settings...",      "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_3D_Setting(PANEL_PREVIEW))        }).setMenu("preview_3D_settings",        THEME.d3d_preview_settings )
	        registerFunction(p, "3D SDF View Settings...",  "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_3D_SDF_Setting(PANEL_PREVIEW))    }).setMenu("preview_3D_SDF_settings",    THEME.d3d_preview_settings )
	        registerFunction(p, "3D Grid Settings...",      "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_3D_Grid_Setting(PANEL_PREVIEW))   }).setMenu("preview_3D_grid_settings",   THEME.icon_grid_setting    )
	        registerFunction(p, "3D Snap Settings...",      "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_Snap_Setting(PANEL_PREVIEW))      }).setMenu("preview_snap_settings",      THEME.d3d_snap_settings    )
	        registerFunction(p, "View Settings...",         "", n, function() /*=>*/ { PANEL_PREVIEW.subDialogCall(new Panel_Preview_View_Setting(PANEL_PREVIEW))      }).setMenu("preview_view_settings",      THEME.icon_visible_setting )
	        
			registerFunction(p, "Toggle View Control",      "", n, panel_preview_view_control_toggle  ).setMenu("preview_view_control_toggle", noone, false, function() /*=>*/ {return PROJECT.previewSetting.show_view_control});
			registerFunction(p, "Show View Control",        "", n, panel_preview_view_control_show    ).setMenu("preview_view_control_show");
			registerFunction(p, "Hide View Control",        "", n, panel_preview_view_control_hide    ).setMenu("preview_view_control_hide");
			
			registerFunction(p, "Select All",               "A", c, panel_preview_select_all          ).setMenu("preview_select_all");
			registerFunction(p, "Blend at Selection",       "",  n, panel_preview_blend_selection     ).setMenu("preview_blend_selection");
			
			registerFunction(p, "Edit Preview Toolbar...",        "", n, function() /*=>*/ {return menuItemEdit("preview_toolbar"        )}).setMenu("preview_edit_toolbar");
			registerFunction(p, "Edit Preview 3D Toolbar...",     "", n, function() /*=>*/ {return menuItemEdit("preview_toolbar_3d"     )}).setMenu("preview_edit_toolbar_3d");
			registerFunction(p, "Edit Preview 3D SDF Toolbar...", "", n, function() /*=>*/ {return menuItemEdit("preview_toolbar_3d_sdf" )}).setMenu("preview_edit_toolbar_3d_sdf");
			registerFunction(p, "Edit Preview Actions...",        "", n, function() /*=>*/ {return menuItemEdit("preview_actions"        )}).setMenu("preview_edit_preview_actions");
			
			registerFunction(p, "Reset Preview Toolbar",          "", n, function() /*=>*/ {return menuItemReset("preview_toolbar"        )}).setMenu("preview_reset_toolbar");
			registerFunction(p, "Reset Preview 3D Toolbar",       "", n, function() /*=>*/ {return menuItemReset("preview_toolbar_3d"     )}).setMenu("preview_reset_toolbar_3d");
			registerFunction(p, "Reset Preview 3D SDF Toolbar",   "", n, function() /*=>*/ {return menuItemReset("preview_toolbar_3d_sdf" )}).setMenu("preview_reset_toolbar_3d_sdf");
			registerFunction(p, "Reset Preview Actions",          "", n, function() /*=>*/ {return menuItemReset("preview_actions"        )}).setMenu("preview_reset_preview_actions");
			
			registerFunction(p, "Preview Channel > RGBA",       "",  n, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  0? 0 :  0; }).setMenu("preview_channel_rgba");
			registerFunction(p, "Preview Channel > Red",        "R", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  2? 0 :  2; }).setMenu("preview_channel_red");
			registerFunction(p, "Preview Channel > Green",      "G", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  3? 0 :  3; }).setMenu("preview_channel_green");
			registerFunction(p, "Preview Channel > Blue",       "B", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  4? 0 :  4; }).setMenu("preview_channel_blue");
			registerFunction(p, "Preview Channel > Hue",        "H", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  6? 0 :  6; }).setMenu("preview_channel_hue");
			registerFunction(p, "Preview Channel > Saturation", "S", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  7? 0 :  7; }).setMenu("preview_channel_sat");
			registerFunction(p, "Preview Channel > Value",      "V", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader ==  8? 0 :  8; }).setMenu("preview_channel_val");
			registerFunction(p, "Preview Channel > Alpha",      "A", s, function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader = p.preview_shader == 10? 0 : 10; }).setMenu("preview_channel_alpha");
			registerFunction(p, "Preview Channel > Apply Alpha","A", cs,function() /*=>*/ { var p = PANEL_PREVIEW; p.preview_shader_alpha = !p.preview_shader_alpha;  }).setMenu("preview_channel_keep_alpha");
			registerFunction(p, "Preview Channel > Scroll",     "",  n, function() /*=>*/ { 
				var p = PANEL_PREVIEW; 
				var s = p.preview_shaders;
				do { p.preview_shader = (p.preview_shader + 1) % array_length(s); } 
				until (s[p.preview_shader] != -1);
			}).setMenu("preview_channel_scroll");
			
	        __fnGroupInit_Preview();
	    }
	    
	    function __fnGroupInit_Preview() {
	        MENU_ITEMS.preview_group_preview_bg = menuItemGroup(__txt("panel_menu_preview_background", "Preview background"), [
	            [ THEME.preview_bg_transparent, function() /*=>*/ { PROJECT.previewSetting.bg_type = 1; PROJECT.previewSetting.bg_color = -1;      } ],
	            [ THEME.preview_bg_white,       function() /*=>*/ { PROJECT.previewSetting.bg_type = 0; PROJECT.previewSetting.bg_color = c_white; } ],
	            [ THEME.preview_bg_black,       function() /*=>*/ { PROJECT.previewSetting.bg_type = 0; PROJECT.previewSetting.bg_color = c_black; } ],
	        ], ["Preview", "Background"]);
	        registerFunction("Preview", "Background", "",  MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.menu_group_preview_bg ]); });
	        
	    }
	#endregion

	enum PREV_MODE { D2, D3 }
#endregion

function Panel_Preview() : PanelContent() constructor {
    title = __txt("Preview");
    icon  = THEME.panel_preview_icon;
    context_str = "Preview";
    
    last_focus = noone;
    
    #region ---- canvas control & sample ----
        initSize = function() /*=>*/ { canvas_x = w / 2; canvas_y = h / 2; }
        run_in(1, function() /*=>*/ {
        	initSize();
        	fullView();
    	});
        
        canvas_x    = 0;
        canvas_y    = 0;
        canvas_s    = 1;
        canvas_w    = ui(128);
        canvas_h    = ui(128);
        canvas_a    = 0;
        
        canvas_mx   = 0;
        canvas_my   = 0;
        do_fullView = false;
        
        canvas_hover        = true;
        canvas_dragging_key = false;
        canvas_dragging     = false;
        canvas_drag_key     = 0;
        canvas_drag_mx      = 0;
        canvas_drag_my      = 0;
        canvas_drag_sx      = 0;
        canvas_drag_sy      = 0;
    
        canvas_zooming_key  = false;
        canvas_zooming      = false;
        canvas_zoom_mx      = 0;
        canvas_zoom_my      = 0;
        canvas_zoom_m       = 0;
        canvas_zoom_s       = 0;
        
        view_pan_tool       = false;
        view_zoom_tool      = false;
        
        sample_data         = noone;
        sample_color_for    = PROJECT.previewSetting.color_format;
        sample_color_raw    = noone;
        sample_color        = noone;
        sample_x            = noone;
        sample_y            = noone;
        
        static view_drag_key = function() { if(measure_mode) return; canvas_dragging_key = true; }
        static view_zoom_key = function() { if(measure_mode) return; canvas_zooming_key  = true; }
   #endregion
    
    #region ---- selection ----
    	drawSelectorInit();
    	
    	selection_selecting = 0;
    	selection_snap_grid = false;
    	selection_mx = 0;
    	selection_my = 0;
    	selection_sx = 0;
    	selection_sy = 0;
    	selecting_w  = 0;
    	selecting_h  = 0;
    	
    	selection_active = false;
    	selection_focus  = false;
    	selection_x0 = 0; 
    	selection_y0 = 0; 
    	selection_x1 = 0; 
    	selection_y1 = 0; 
    	
    	mouse_on_array   = false;
    	mouse_on_content = false;
        mouse_on_gizmo   = false;
    #endregion
    
    #region ---- preview ----
    	preview_mode        = PREV_MODE.D2;
    	preview_lock        = false;
        locked              = false;
    	
    	previewing_node     = noone;
        preview_node        = [ noone, noone ];
        preview_data        = [ noone, noone ];
        preview_surfaces    = [ 0, 0 ];
    	preview_original    = false;
        
        preview_junction    = noone;
        tile_surface        = noone;
        __temp_preview      = undefined;
        
        preview_sequence    = [ 0, 0 ];
        _preview_sequence   = preview_sequence;
        preview_rate        = 10;
        preview_selecting   = false;
        
        right_menu_x        = 0;
        right_menu_y        = 8;
        mouse_on_preview    = 0;
        _mouse_on_preview   = 0;
        
        splitView           = 0;
        splitPosition       = 0.5;
        splitSelection      = 0;
    
        splitViewDragging   = false;
        splitViewStart      = 0;
        splitViewMouse      = 0;
    
        tileMode            = 0;
        bg_color_default    = COLORS.panel_preview_bg;
        
        resetViewOnDoubleClick = true;
        
	    tb_framerate  = textBox_Number(function(v) /*=>*/ { preview_rate = real(v); });
        tb_zoom_level = textBox_Number(function(z) /*=>*/ { setZoom(z); }).setColor(c_white).setAlign(fa_right).setHide(3).setFont(f_p2);
        
	    mouse_pos_string    = "";
	    tooltip_action      = "";
        tooltip_action_time = 0;
        
        preview_shader_alpha = true;
        preview_shader       = 0;
        preview_shaders      = [
        	new scrollItem( "Raw"        ).setData(sh_channel_RGBA), 
        	-1,
        	new scrollItem( "Red"        ).setData(sh_channel_R), 
        	new scrollItem( "Green"      ).setData(sh_channel_G), 
        	new scrollItem( "Blue"       ).setData(sh_channel_B), 
        	-1,
        	new scrollItem( "Hue"        ).setData(sh_channel_H), 
        	new scrollItem( "Saturation" ).setData(sh_channel_S), 
        	new scrollItem( "Value"      ).setData(sh_channel_V), 
        	-1,
        	new scrollItem( "Alpha"      ).setData(sh_channel_A), 
    	];
    	
    	sb_shader = new scrollBox(preview_shaders, function(i) /*=>*/ { preview_shader = i; }).setFont(f_p3);
    	bb_shader = new buttonGroup(array_create(8, THEME.preview_channels), function(i) /*=>*/ { preview_shader = i; }).setFont(f_p3);
    	
    	ruler_width   = ui(16);
    	ruler_hover   = noone;
    	
    	ruler_edit_h  = false;
    	ruler_edit_hi = 0;
    	ruler_edit_hs = 0;
    	ruler_edit_hm = 0;
    	
    	ruler_edit_v  = false;
    	ruler_edit_vi = 0;
    	ruler_edit_vs = 0;
    	ruler_edit_vm = 0;
    	
        zoom_slide = false;
        zoom_mx    = 0;
        zoom_sx    = 0;
        
        preview_action_y     = 0;
        preview_action_y_to  = 0;
    #endregion
    
    #region ---- array display ----
    	tb_arrIndex = textBox_Number(function(i) /*=>*/ {
    		var _node = getNodePreview();
    		if(!is(_node, Node)) return;
    		
    		_node.preview_index = max(0, round(i));
    		_node.refreshNodePreview();
    		
            if(resetViewOnDoubleClick) 
            	do_fullView = true;
            GraphRefresh(1);
            
    	}).setFont(f_p3).setAlign(fa_left).setLabelAlign(fa_right)
    		.setBoxColor(CDEF.main_mdwhite).setColor(COLORS._main_accent).setLabelColor(COLORS._main_text)
			.setTooltip(__txt("Index"))
		
        preview_array_surf  = undefined;
        preview_x           = 0;
        preview_x_to        = 0;
        preview_x_max       = 0;
        
        array_preview_size   = ui(40);
        array_display_offset = 0;
    #endregion
    
    #region ---- tool ----
        tool_x       = 0;
        tool_x_to    = 0;
        tool_x_max   = 0;
        
        tool_y       = 0;
        tool_y_to    = 0;
        tool_y_max   = 0;
        
        tool_ry      = 0;
        tool_ry_to   = 0;
        tool_ry_max  = 0;
        
        tool_current     = noone;
        toolbar_size     = ui(32);
        
        topbar_width_l   = new Easer_UI();
        topbar_width_r   = new Easer_UI();
        topbar_height_t  = new Easer_UI();
        topbar_height_b  = new Easer_UI();
        
        toolbar_bottom_l = new Easer_UI();
        toolbar_bottom_r = new Easer_UI();
        
        toolbar_content_l = new Easer_UI();
        toolbar_content_r = new Easer_UI();
        
         tool_hovering   = noone;
        _tool_hovering   = noone;
        
        tool_side_draw_l = false;
        tool_side_draw_r = false;
        tool_side_draw_t = false;
        tool_side_draw_b = false;
        
        overlay_hovering = false;
        view_hovering    = false;
        
        tool_show_key    = false;
        tool_clearable   = false;
        tool_clearKey    = FUNCTIONS[$ string_to_var2("Preview", "Clear tool")];
        
        hk_editing       = noone;
        
        sbChannel = new scrollBox([], function(i) /*=>*/ {
            var node = __getNodePreview();
            if(!is(node, Node) || !node.active) return;
            
            if(!is_numeric(i)) return;
            if(i < 0 || i >= array_length(sbChannelIndex)) return;
            
            var _ind = sbChannelIndex[i];
            node.preview_channel = _ind; 
            node.setHeight();
            
            if(resetViewOnDoubleClick) 
            	do_fullView = true;
            	
        }).setFrontButton(button(function() /*=>*/ {
        	preview_original = !preview_original;
			getPreviewData();
        })  .setIcon(THEME.icon_preview_original, function() /*=>*/ {return preview_original}, function() /*=>*/ {return preview_original? COLORS._main_accent : COLORS._main_icon})
        	.iconPad().setTooltip(new tooltipHotkey(__txt("Preview Original"), "Preview", "Preview Original"))
    	);
        
        sbChannelIndex       = [];
        sbChannel.font       = f_p3;
        sbChannel.align      = fa_left;
        sbChannel.useScissor = false;
        
        pen_scroll   = 0;
		pen_scroll_x = 0;
    #endregion
    
    #region ---- 3d ----
        d3_active            = NODE_3D.none;
        d3_active_transition = 0;
        
        d3_surface           = noone;
        d3_surface_normal    = noone;
        d3_surface_depth     = noone;
        d3_surface_uv        = noone;
        
        d3_surface_outline   = noone;
        d3_surface_bg        = noone;
        d3_preview_channel   = 0;
        
        d3_deferData         = noone;
        d3_drawBG            = false;
        
        d3_mousex = undefined;
        d3_mousey = undefined;
        d3_mousez = undefined;
        
        render_2d_overlay          = true;
    	render_2d_overlay_size     = ui(128);
    	render_2d_overlay_resizing = false;
    	render_2d_overlay_s        = 0;
		render_2d_overlay_m        = 0;

        global.SKY_SPHERE    = new __3dUVSphere(.5, 16, 8, true);
        
        #region camera
            d3_camera            = new __3dCamera();
        	d3_camera.projection = CAMERA_PROJECTION.perspective;
            d3_camera_preview    = d3_camera;
            d3_camera.setFocusAngle(135, 45, 4);
            d3_camera_dist = d3_camera.focus_dist;
            
            d3_camW          = 1;
            d3_camH          = 1;
        
            d3_camLerp       = 0;
            d3_camLerp_x     = 0;
            d3_camLerp_y     = 0;
    
            d3_camTarget     = new __vec3();
        
            d3_camPanning    = false;
            d3_camPan_mx     = 0;
            d3_camPan_my     = 0;
            
            d3_zoom_speed    = 0.2;
            d3_pan_speed     = 2;
            d3_cam_projection_lock = d3_camera.projection;
        #endregion
        
        #region scene
            d3_scene               = new __3dScene(d3_camera, "Preview panel");
            d3_scene.lightAmbient  = $404040;
            d3_scene.cull_mode     = cull_counterclockwise;
            d3_scene_preview       = d3_scene;
            d3_shader              = 0;
            
            d3_scene_light_enabled = true;
            
            d3_scene_light0        = new __3dLightDirectional();
            d3_scene_light0_ha     = 45;
            d3_scene_light0_va     = 45;
            d3_scene_light0.transform.setPolar(d3_scene_light0_ha, d3_scene_light0_va, 4);
            
            d3_scene_light0.color  = $FFFFFF;
            d3_scene_light0.shadow_active    = false;
            d3_scene_light0.shadow_map_scale = 4;
            
            d3_scene_light1        = new __3dLightDirectional();
            d3_scene_light1_ha     = 45 + 180;
            d3_scene_light1_va     = 45;
            d3_scene_light1.transform.setPolar(d3_scene_light1_ha, d3_scene_light1_va, 4);
            
            d3_scene_light1.color  = $202020;
        #endregion
        
        #region object
        	d3_preview_object_index = 2;
        	d3_preview_objects = [
        		[ "Plane",    s_node_3d_mesh_plane,     undefined, function() /*=>*/ {return new __3dPlane(2)} ], 
        		[ "Cube",     s_node_3d_mesh_cube,      undefined, function() /*=>*/ {return new __3dCube()}   ], 
        		[ "Sphere",   s_node_3d_mesh_sphere_uv, undefined, function() /*=>*/ {return new __3dUVSphere(.5, 64, 32, true)} ], 
        		[ "Cylinder", s_node_3d_mesh_cylinder,  undefined, function() /*=>*/ {return new __3dCylinder(.5,  1, 32, true)} ], 
    		];
        	
        	d3_preview_material = new __d3dMaterial();
        #endregion
    #endregion
    
    #region ---- gizmo ----
    	gizmo_show      = true;
    	gizmo_transform = false;
    #endregion
    
    #region ---- minimap ----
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
    
    #region ---- graph navigator ----
    	graph_nav   = false;
    	graph_nav_x = 0;
		graph_nav_y = 0;
		graph_nav_s = 1;
		
		graph_nav_node     = undefined;
		graph_nav_node_ini = undefined;
		graph_nav_graph_x0 = 0;
		graph_nav_graph_y0 = 0;
		graph_nav_graph_x1 = 0;
		graph_nav_graph_y1 = 0;
		graph_nav_ox       = 0;
		graph_nav_oy       = 0;
		
    	graph_nav_hover = undefined;
    #endregion
    
    #region ---- measure ----
    	measure_mode      = false;
    	measure_tool_curr = undefined;
    	
    	measure_tool_ruler      = { name: __txt("Ruler"),     icon: THEME.measure_ruler     };
    	measure_tool_angle      = { name: __txt("Angle"),     icon: THEME.measure_angle     };
    	measure_tool_rectangle  = { name: __txt("Rectangle"), icon: THEME.measure_rectangle };
    	
    	measure_tools = [
    		measure_tool_ruler, 
    		measure_tool_angle, 
    		-1,
    		measure_tool_rectangle,
    	];
    	
    	measure_step = 0;
    	measure_x0   = 0; measure_y0   = 0;
    	measure_x1   = 0; measure_y1   = 0;
    	measure_x2   = 0; measure_y2   = 0;
    	
    	measure_drag    = undefined;
    	measure_drag_sx  = 0; measure_drag_sy  = 0;
    	measure_drag_sx0 = 0; measure_drag_sy0 = 0;
    	measure_drag_sx1 = 0; measure_drag_sy1 = 0;
    	measure_drag_sx2 = 0; measure_drag_sy2 = 0;
    	
    	measure_drag_mx  = 0; measure_drag_my  = 0;
    #endregion
    
    #region ++++ Toolbars & Actions ++++
    	MENUITEM_CONDITIONS[$ "preview_3d_is_unlock"] = function() /*=>*/ {return !preview_lock};
    	
    	static subDialogCall = function(_dia) {
    		var pd  = THEME_VALUE.panel_toolbar_padding;
	    	dialogPanelCall(_dia, x + w - ui(8), y + h - (toolbar_size + pd) - ui(8), { anchor: ANCHOR.bottom | ANCHOR.right });
	    }
	     
        static new_preview_window  = function() /*=>*/ { create_preview_window(getNodePreview()); } 
        static copy_color          = function() /*=>*/ { clipboard_set_text(sample_color); }
        static copy_color_hex      = function() /*=>*/ { clipboard_set_text(colorToHex(sample_color)); }
        
        static set_reset_view_off  = function() /*=>*/ { resetViewOnDoubleClick = 0; } 
        static set_reset_view_on   = function() /*=>*/ { resetViewOnDoubleClick = 1; } 
        
        static toggle_lock         = function() /*=>*/ { locked          = !locked;            }
        static toggle_mini         = function() /*=>*/ { minimap_show    = !minimap_show;      }
        static toggle_gizmo        = function() /*=>*/ { gizmo_show      = !gizmo_show;        }
        static toggle_gizmo_trans  = function() /*=>*/ { gizmo_transform = !gizmo_transform;   }
        
        static d3_view_action_front  = function() /*=>*/ { d3_camLerp = 1; d3_camLerp_x =   0; d3_camLerp_y =   0; d3_camera.projection = 1; }
        static d3_view_action_back   = function() /*=>*/ { d3_camLerp = 1; d3_camLerp_x = 180; d3_camLerp_y =   0; d3_camera.projection = 1; }
        static d3_view_action_right  = function() /*=>*/ { d3_camLerp = 1; d3_camLerp_x =  90; d3_camLerp_y =   0; d3_camera.projection = 1; }
        static d3_view_action_left   = function() /*=>*/ { d3_camLerp = 1; d3_camLerp_x = -90; d3_camLerp_y =   0; d3_camera.projection = 1; }
        static d3_view_action_bottom = function() /*=>*/ { d3_camLerp = 1; d3_camLerp_x =   0; d3_camLerp_y = -89; d3_camera.projection = 1; }
        static d3_view_action_top    = function() /*=>*/ { d3_camLerp = 1; d3_camLerp_x =   0; d3_camLerp_y =  89; d3_camera.projection = 1; }
        static d3_view_projection    = function() /*=>*/ { 
        	d3_camera.projection = !d3_camera.projection;
        	d3_cam_projection_lock = d3_camera.projection;
        }
        
		function view_control_toggle() { PROJECT.previewSetting.show_view_control = !PROJECT.previewSetting.show_view_control; }
		function view_control_show()   { PROJECT.previewSetting.show_view_control =  true; }
		function view_control_hide()   { PROJECT.previewSetting.show_view_control = false; }
		
		function ruler_toggle() { PROJECT.previewSetting.show_ruler = !PROJECT.previewSetting.show_ruler; }
		function ruler_show()   { PROJECT.previewSetting.show_ruler =  true; }
		function ruler_hide()   { PROJECT.previewSetting.show_ruler = false; }
		
        hk_editing     = noone;
        hk_selecting   = noone;
        
    	global.menuItems_preview_toolbar_context = [ "preview_edit_toolbar", "preview_edit_preview_actions" ];
        global.menuItems_preview_toolbar = [
        	"preview_toggle_mode",
        	-1, 
        	"preview_toggle_reset_view",
        	"preview_toggle_split_view",
        	"preview_toggle_tile",
        	"preview_grid_settings",
        	"preview_onion_settings",
    	];
    	
    	global.menuItems_preview_toolbar_3d_context = [ "preview_edit_toolbar_3d", "preview_edit_preview_actions" ];
    	global.menuItems_preview_toolbar_3d = [
    		"preview_toggle_mode",
    		{ cond : "preview_3d_is_unlock", items : [ "preview_set_3d_object" ] },
        	-1, 
    		"preview_3D_settings",
    		"preview_3D_grid_settings",
    		"preview_snap_settings",
    		-1,
    		"preview_toggle_2d_overlay",
		];
        
        global.menuItems_preview_toolbar_3d_sdf_context = [ "preview_edit_toolbar_3d_sdf", "preview_edit_preview_actions" ];
    	global.menuItems_preview_toolbar_3d_sdf = [
    		"preview_toggle_mode",
        	-1, 
    		"preview_3D_SDF_settings",
    		"preview_3D_grid_settings",
    		"preview_snap_settings",
    		-1,
    		"preview_toggle_2d_overlay",
		];
        
        global.menuItems_preview_actions_context = [ "preview_edit_preview_actions" ];
        global.menuItems_preview_actions = [
        	"preview_save_current_frame",
        	"preview_toggle_lock",
        	"preview_focus_content",
        	"preview_toggle_gizmo",
        	"preview_toggle_gizmo_trans",
        	"preview_toggle_mini",
        	"preview_view_settings",
        	"preview_popup", 
    	];
    	
    	if(TESTING) {
    		array_push(global.menuItems_preview_actions, new MenuItem("Annotate", function() /*=>*/ {
    			PREFERENCES.annotation = !PREFERENCES.annotation;
    			PREF_SAVE();
    		}, THEME.annotate).setColorGet(function() /*=>*/ {return PREFERENCES.annotation? COLORS._main_accent : COLORS._main_icon}));
    	}
        
        global.menuItems_preview_context_menu = [
        	"preview_add_node", 
            "preview_preview_window", 
            // "preview_new_preview_window", 
            -1,
            "preview_focus_content",
            -1,
            "preview_select_all",
            "preview_blend_selection",
            -1,
            "preview_save_current_frame", 
            "preview_save_all_current_frames", 
            "preview_save_to_project", 
            -1,
            "preview_copy_current_frame", 
            "preview_copy_color", 
            "preview_copy_color_hex", 
            -1,
            "preview_group_preview_bg",
    	];
        
    #endregion
    
    ////- DATA
    
    static setNodePreview = function(_node, _lock = locked, _view = true) {
    	if(locked) return self;
        
        if(_view && resetViewOnDoubleClick)
            do_fullView = true;
        
        resetTool();
        preview_node[splitView? splitSelection : 0] = _node;
        locked = _lock;
        
        return self;
    }
    
    static removeNodePreview = function(_node) {
        if(locked) return;
        
        if(preview_node[0] == _node) preview_node[0] = noone;
        if(preview_node[1] == _node) preview_node[1] = noone;
    }
    
    static resetNodePreview = function() {
        preview_node = [ noone, noone ]; 
        locked = false;
    }
    
    static __getNodePreview = function() { return preview_node[splitView? splitSelection : 0]; }
    static   getNodePreview = function() { 
        var _node = __getNodePreview();
        if(_node == noone) return noone;
        if(!_node.project.active) { resetNodePreview(); return noone; }
        
        return is(_node, Node)? _node.getPreviewingNode() : _node;
    }
    
    static getNodePreviewData     = function() { return preview_data[     splitView? splitSelection : 0 ]; }
    static getNodePreviewSurface  = function() { return preview_surfaces[ splitView? splitSelection : 0 ]; }
    static getNodePreviewSequence = function() { return preview_sequence[ splitView? splitSelection : 0 ]; }
    
    static getPreviewData = function() {
    	preview_junction = noone;
    	
        var _prevNode = preview_node[0];
        if(is(_prevNode, Node) && _prevNode.active) {
        	var _ch = _prevNode.preview_channel;
        	preview_junction = array_safe_get(_prevNode.outputs, _ch, noone);
        }
        
        preview_data     = [ noone, noone ];
        preview_surfaces = [ noone, noone ];
        preview_sequence = [ noone, noone ];
            
        for( var i = 0; i < 2; i++ ) {
            var node = preview_node[i];
            if(node == noone) continue;
            if(!node.active) { resetNodePreview(); continue; }
            
            var value = preview_original? node.getInputSurface() : node.getPreviewValues();
            
            if(is_array(value)) {
                preview_sequence[i] = value;
                canvas_a = array_length(value);
                
            } else {
                preview_data[i] = value;
                canvas_a = 0;
            }
            
            if(preview_sequence[i] != noone) {
                if(array_length(preview_sequence[i]) == 0) return;
                preview_data[i] = preview_sequence[i][safe_mod(node.preview_index, array_length(preview_sequence[i]))];
            }
            
            preview_surfaces[i] = has(preview_data[i], "getSurface")? preview_data[i].getSurface() : preview_data[i];
        }
        
        var prevS = getNodePreviewSurface();
        if(is_surface(prevS)) {
            canvas_w = surface_get_width_safe(prevS);
            canvas_h = surface_get_height_safe(prevS);    
        }
    }
    
    static onFocusBegin = function() { PANEL_PREVIEW = self; }
    
    static cyclePreviewChannel = function(_forward = true) {
    	var node = __getNodePreview();
        if(node == noone) return;
        
        var _chanCurr = node.preview_channel;
        var _chanList = sbChannelIndex;
        if(array_empty(_chanList)) return;
        
        var _chanInfd = array_find(_chanList, _chanCurr);
        var _chanAmo  = node.getOutputChannelAmount();
        
        if(_chanInfd < 0 ) { node.preview_channel = _chanList[0]; return; }
        _chanInfd = (_chanInfd + (_forward? 1 : -1) + _chanAmo) % _chanAmo;
        node.preview_channel = _chanList[_chanInfd];
        
        if(resetViewOnDoubleClick) 
        	do_fullView = true;
    }
    
    static togglePreviewOriginal = function() {
		preview_original = !preview_original;
		getPreviewData();
		return self;
    }
    
    ////- VIEW
    
    function setZoom(z = graph_s) {
    	var _s = canvas_s;
    	canvas_s = clamp(z, 0.10, 64);
        if(_s == canvas_s) return;
    	
        var dx = (canvas_s - _s) * ((w / 2 - canvas_x) / _s);
        var dy = (canvas_s - _s) * ((h / 2 - canvas_y) / _s);
        canvas_x -= dx;
        canvas_y -= dy;   
        
    }
    
    static dragCanvas = function() {
        if(canvas_dragging) {
        	if(!MOUSE_WRAPPING) {
                var dx = mx - canvas_drag_mx;
                var dy = my - canvas_drag_my;
                
                canvas_x += dx;
                canvas_y += dy;
            }
            
            canvas_drag_mx = mx;
            canvas_drag_my = my;
            setMouseWrap();
            
            if(mouse_release(canvas_drag_key)) {
                canvas_dragging = false;
                view_pan_tool   = false;
            }
        }
        
        if(canvas_zooming) {
            if(!MOUSE_WRAPPING) {
                // var mdx = mx - canvas_zoom_mx;
                var mdy = my - canvas_zoom_m;
                
                var dd = -(mdy) / 200;
                
                var _s = canvas_s;
                canvas_s = clamp(canvas_s * (1 + dd), 0.10, 64);
                
                if(_s != canvas_s) {
                    var dx = (canvas_s - _s) * ((canvas_zoom_mx - canvas_x) / _s);
                    var dy = (canvas_s - _s) * ((canvas_zoom_my - canvas_y) / _s);
                    canvas_x -= dx;
                    canvas_y -= dy;
                }
            }
                
            canvas_zoom_m = my;
            setMouseWrap();
            
            if(mouse_release(canvas_drag_key)) {
                canvas_zooming = false;
                view_zoom_tool = false;
            }
        }
        
        var _canvas_s = canvas_s;
        
        if(pHOVER && canvas_hover) {
	        if(GESTURE_USE) {
	        	canvas_x += GESTURE_PAN_X;
	            canvas_y += GESTURE_PAN_Y;
	        	canvas_s  = clamp(canvas_s * (1 + GESTURE_PINCH), 0.10, 64);
	        	
	        	if(GESTURE_PAN_Y != 0)
	        		MOUSE_WHEEL = 0;
	        }
	        
            var _doDragging = false;
            var _doZooming  = false;
            
            if(canvas_dragging_key) CURSOR = cr_size_all;
            
            if(mouse_press(PREFERENCES.pan_mouse_key)) {
                _doDragging = true;
                canvas_drag_key = PREFERENCES.pan_mouse_key;
                
            } else if(mouse_lpress() && canvas_dragging_key) {
                _doDragging = true;
                canvas_drag_key = mb_left;
                
            } else if(mouse_lpress() && canvas_zooming_key) {
                _doZooming = true;
                canvas_drag_key = mb_left;
            }
            
            if(_doDragging) {
                canvas_dragging = true;    
                canvas_drag_mx  = mx;
                canvas_drag_my  = my;
                canvas_drag_sx  = canvas_x;
                canvas_drag_sy  = canvas_y;
            }
            
            if(_doZooming) {
                canvas_zooming  = true;    
                canvas_zoom_mx  = mx;
                canvas_zoom_my  = my;
                canvas_zoom_m   = my;
                canvas_zoom_s   = canvas_s;
            }
            
            var inc = .1;
                 if(canvas_s > 16) inc =  2;
            else if(canvas_s >  8) inc =  1;
            else if(canvas_s >  3) inc = .50;
            else if(canvas_s >  1) inc = .25;
            
            if(!key_mod_press_any() && MOUSE_WHEEL != 0) {
            	if(frac(MOUSE_WHEEL) == 0) canvas_s = clamp(value_snap(canvas_s + MOUSE_WHEEL * inc, inc), 0.10, 1024);
            	else                       canvas_s = clamp(canvas_s + MOUSE_WHEEL * inc, 0.10, 1024);
            }
            
        }
	        
        if(_canvas_s != canvas_s) {
            var dx = (canvas_s - _canvas_s) * ((mx - canvas_x) / _canvas_s);
            var dy = (canvas_s - _canvas_s) * ((my - canvas_y) / _canvas_s);
            canvas_x -= dx;
            canvas_y -= dy;
        }
        
        var pd = THEME_VALUE.panel_toolbar_padding;
        canvas_dragging_key = false;
        canvas_zooming_key  = false;
        canvas_hover        = point_in_rectangle(mx, my, pd, pd + toolbar_size, w - pd * 2, h - toolbar_size - pd);
    }
    
    static dragCanvas3D = function() {
        if(d3_camLerp) {
            d3_camera.focus_angle_x = lerp_float(d3_camera.focus_angle_x, d3_camLerp_x, 3, 1);
            d3_camera.focus_angle_y = lerp_float(d3_camera.focus_angle_y, d3_camLerp_y, 3, 1);
            
            if(d3_camera.focus_angle_x == d3_camLerp_x && d3_camera.focus_angle_y == d3_camLerp_y)
                d3_camLerp = false;
        }
        
        if(d3_camPanning) {
            if(!MOUSE_WRAPPING) {
                var dx = mx - d3_camPan_mx;
                var dy = my - d3_camPan_my;
                
                var px = d3_camera.focus_angle_x;
                var py = d3_camera.focus_angle_y;
                var ax = px + dx * 0.2 * d3_pan_speed;
                var ay = py + dy * 0.1 * d3_pan_speed;
                
                d3_camera.focus_angle_x = ax;
                d3_camera.focus_angle_y = ay;
                d3_camera.projection = d3_cam_projection_lock;
            }
            
            d3_camPan_mx = mx;
            d3_camPan_my = my;
            setMouseWrap();
            
            if(mouse_release(canvas_drag_key)) {
                d3_camPanning = false;
                view_pan_tool = false;
            }
        }
        
        if(canvas_zooming) {
            if(!MOUSE_WRAPPING) {
                var dy = -(my - canvas_zoom_m) / 200;
                d3_camera.focus_dist = clamp(d3_camera.focus_dist + dy, 1, 1000);
            }
                
            canvas_zoom_m = my;
            setMouseWrap();
            
            if(mouse_release(canvas_drag_key)) {
                canvas_zooming = false;
                view_zoom_tool = false;
            }
        }
        
        if(pHOVER && canvas_hover) {
            var _doDragging = false;
            var _doZooming  = false;
            
            if(mouse_press(PREFERENCES.pan_mouse_key, pFOCUS)) {
                _doDragging = true;
                canvas_drag_key = PREFERENCES.pan_mouse_key;
                
            } else if(mouse_lpress(pFOCUS) && canvas_dragging_key) {
                _doDragging = true;
                canvas_drag_key = mb_left;
                
            } else if(mouse_lpress(pFOCUS) && canvas_zooming_key) {
                _doZooming = true;
                canvas_drag_key = mb_left;
                
            }
            
            if(_doDragging) {
                d3_camPanning = true;
                d3_camPan_mx  = mx;
                d3_camPan_my  = my;
            }
            
            if(_doZooming) {
                canvas_zooming  = true;    
                canvas_zoom_m   = my;
            }
            
            if(!key_mod_press_any() && MOUSE_WHEEL != 0) 
            	d3_camera_dist = clamp(d3_camera_dist * (1 - d3_zoom_speed * MOUSE_WHEEL), 1, 1000);
        }
        
    	d3_camera.focus_dist = lerp_float(d3_camera.focus_dist, d3_camera_dist, 3);
    	
    	var pd  = THEME_VALUE.panel_toolbar_padding;
        canvas_dragging_key = false;
        canvas_zooming_key  = false;
        canvas_hover        = point_in_rectangle(mx, my, pd, pd + toolbar_size, w - pd * 2, h - toolbar_size - pd);
    }
    
    static fullView = function(scale = 0, gizmo = false, sel = false) {
        var bbox = noone;
        
        var node = getNodePreview();
        if(node != noone) bbox = gizmo? node.getPreviewBoundingBoxExpanded() : node.getPreviewBoundingBox();
        if(bbox == noone) bbox = new BBOX().fromWH(0, 0, PROJECT.attributes.surface_dimension[0], PROJECT.attributes.surface_dimension[1]);
        
        var _x = bbox.x0, _y = bbox.y0;
        var _w = bbox.w,  _h = bbox.h;
        
        if(sel && selection_active) {
        	if(selection_focus) {
	        	_x = selection_x0;
	        	_y = selection_y0; 
	        	_w = selection_x1 - selection_x0;
	        	_h = selection_y1 - selection_y0;
        	}
        	
        	selection_focus = !selection_focus;
        } else selection_focus = true;
        	
        if(_w == 0 || _h == 0) { 
            _x = 0; 
            _y = 0;
            _w = DEF_SURF_W;
            _h = DEF_SURF_H;
        }
        
        var pd  = THEME_VALUE.panel_toolbar_padding;
        var mrg = THEME_VALUE.panel_toolbar_merge;
        
    	var x0 = ui(16), x1 = w - ui(16);
    	var y0 = ui(16), y1 = h - ui(16);
        
    	
        x0 += (mrg && tool_side_draw_l) * (toolbar_size + ui(8));
        x1 -= (mrg && tool_side_draw_r) * (toolbar_size + ui(8));
        
        y0 += toolbar_size;
        y1 -= toolbar_size;
        
        // y0 += tool_side_draw_t * (toolbar_size + ui(8));
        // y1 -= tool_side_draw_b * (toolbar_size + ui(8));
        
        if(PROJECT.previewSetting.show_ruler && !d3_active) {
        	x0 += ruler_width;
        	y0 += ruler_width;
        }
        
        var ss = scale? scale : min((x1-x0) / _w, (y1-y0) / _h);
        
        canvas_s = ss;
        canvas_x = (x0 + x1) / 2 - (_x + _w / 2) * canvas_s;
        canvas_y = (y0 + y1) / 2 - (_y + _h / 2) * canvas_s;
    }
    
    static fullViewNoTool = function(scale = 0) {
    	if(tool_current == noone || tool_current.getToolObject() == noone)
    		fullView(scale);
    }
    
    static selectAll = function() {
    	var prevN = getNodePreview();
    	if(!is(prevN, Node) || !prevN.preview_select_boxable) return;
    	
    	var inspN = PANEL_INSPECTOR.getInspecting();
    	var applS = inspN == noone || inspN.preview_select_surface;
    	
    	var prevS =  applS && !array_empty(prevN.outputs) && prevN.outputs[0].type == VALUE_TYPE.surface;
    	if(prevS) {
    		var surf = prevN.outputs[0].getValue();
    		
        	selection_x0 = 0;
	    	selection_y0 = 0;
	    	selection_x1 = surface_get_width_safe(surf);
	    	selection_y1 = surface_get_height_safe(surf);
	    	
    		selection_active = true;
    		
    	} 
    	
    	if(prevN.selectAll != undefined) prevN.selectAll();
    	
    }
    
    static d3dGetUVFromMouse = function(_mx, _my) {
    	if(d3_active != NODE_3D.polygon)             return undefined;
    	if(!is_just_surface(d3_surface_uv))          return undefined;
    	if(_mx < 0 || _mx > w || _my < 0 || _my > h) return undefined;
    	
    	var _data = surface_getpixel_ext(d3_surface_uv, _mx, _my);
    	return is_array(_data) && _data[3] > 0? [ _data[1], _data[2] ] : undefined;
    }
    
    static onFullScreen = function() { fullView(); }
    
    static getPreviewArea = function() {
    	var pd = THEME_VALUE.panel_toolbar_padding;
    	
    	var x0 = 0;
    	var y0 = toolbar_size;
    	var x1 = w;
    	var y1 = h - toolbar_size;
    	
        x0 += tool_side_draw_l * (toolbar_size + pd);
        x1 -= tool_side_draw_r * (toolbar_size + pd);
        y0 += tool_side_draw_t * (toolbar_size + pd);
        y1 -= tool_side_draw_b * (toolbar_size + pd);
        
    	return [x0, y0, x1, y1];
    }
    
    ////- TOOL
    
    static clearSelection = function() {
    	selection_active = false;
        var prevN = getNodePreview();
        if(is(prevN, Node) && prevN.selectClear != undefined) prevN.selectClear();
    }
    
    static useTool = function( ) /*=>*/ { return tool_current != noone; }
    static getTool = function( ) /*=>*/ { return tool_current; }
    static setTool = function(t) /*=>*/ { tool_current = t; return self; }
    
    static resetTool = function() {
    	if(tool_current == noone) return;
    	var _tobj = tool_current.getToolObject();
    	
		if(_tobj) {
    		if(!_tobj.escapable()) return;
			_tobj.disable();
		}
		
        tool_current = noone;
    }
    
    static clearTool = function(_bypass_clearable = false) { 
    	if(!tool_clearable && !_bypass_clearable) return;
    	resetTool();
    }
    
    static drawToolsLeft = function(_node) {
    	var pd    = THEME_VALUE.panel_toolbar_padding;
    	var hori  = PREFERENCES.panel_preview_toolbar_horizontal;
    	var toolH = _tool_hovering;
    	
        tool_clearable = true;
        
        if(!PROJECT.previewSetting.tool_always_l && !_node.showTool()) { tool_current = noone; return; } 
        
        var aa  = d3_active? 0.8 : 1;
        var txx = pd;
        var tyy = pd + toolbar_size;
        
        var scs = gpu_get_scissor();
        
        if(hori) {
	        var tww = w - pd * 2;
	        var thh = toolbar_size;
		
	        gpu_set_scissor(pd, 0, tww - ui(2), h);
	            
        } else {
        	tyy += pd;
        	
        	var tww = toolbar_size;
	        var thh = h - pd * 2;
	        
	        gpu_set_scissor(0, tyy, w, toolbar_content_l.value - ui(2));
	            
        }
	    
        tool_y_max = 0; 
        tool_y   = lerp_float(tool_y, tool_y_to, 5);
        
        var thov = pHOVER && point_in_rectangle(mx, my, txx, tyy, txx + tww, tyy + thh);
        if(thov) {
        	canvas_hover = false;
        	mouse_on_preview = 0;
        	if(mouse_rpress(pFOCUS)) menuCall("", [ MENU_ITEMS.preview_toggle_left_tool ]);
        }
        
        if(pFOCUS) {
        	setHOTKEY("Preview", [Key(,MOD_KEY.alt), "Show Hotkeys"]);
        	if(key_mod_double(ALT)) 
        		tool_show_key = !tool_show_key;
        }
        
        var __tool_show_key = tool_show_key || hk_editing != noone || key_mod_press(ALT);
        
        if(hori) {
        	var xx = txx + tool_y;
        	var yy = tyy + toolbar_size / 2;
        	
        } else {
	        var xx = txx + toolbar_size / 2;
	        var yy = tyy + tool_y;	
        }
        
        ////- Toolbar Lock
        
        var bs = ui(16);
        var ts  = toolbar_size - ui(4);
        var ts2 = ts / 2;
        
        if(hori) xx += bs + ui(10) + ts2;
        else     yy += bs + ui(10) + ts2;
        tool_y_max  += bs + ui(10) + ts2;
        
        ////- Left tools
        
        var _draw_sep = true;
    	var _spFrm    = THEME_VALUE.panel_separation_type == "frame";
        var pd        = ui(1);
    	
        for( var i = 0, n = array_length(_node.tools); i < n; i++ ) {
            var tool = _node.tools[i];
            
            var _x0  = xx - ts2;
            var _y0  = yy - ts2;
            var _x1  = xx + ts2;
            var _y1  = yy + ts2;
                
            var _bx = _x0 + pd;
            var _by = _y0 + pd;
            var _bs = ts - pd * 2;
            
            if(tool == -1) {
                draw_set_color(COLORS.panel_separator);
                if(hori) {
                	var lx = _x0 + ui(4);
                	if(_spFrm) draw_line_width(lx, tyy + ui(4), lx, tyy + thh - ui(4), ui(1));
	                else       draw_line(      lx, tyy,         lx, tyy + thh - 1);
	                
                } else {
                	var ly = _y0 + ui(4);
	                if(_spFrm) draw_line_width(txx + ui(4), ly, txx + tww - ui(4), ly, ui(1));
	                else       draw_line(      txx,         ly, txx + tww - 1,     ly);
                }
                
                if(hori) xx += ui(8);
                else     yy += ui(8);
                tool_y_max  += ui(8);
                continue;
            }
            
            if(thov && point_in_rectangle(mx, my, _x0, _y0, _x1, _y1))
                tool_hovering = tool;
            
            if(tool.subtools > 0 && toolH == tool) { // hovering subtools
                var s_ww = ts;
                var s_hh = ts;
                if(hori) s_hh *= tool.subtools;
                else     s_ww *= tool.subtools;
                
                draw_sprite_stretched(THEME.box_r2_clr, 0, _x0 - pd, _y0 - pd, s_ww + pd * 2, s_hh + pd * 2);
                    
                var stool = tool.spr;
                        
                for( var j = 0; j < array_length(stool); j++ ) {
                    var _sxx = xx;
                    var _syy = yy;
                    
                    if(hori) _syy += j * ts;
                	else     _sxx += j * ts;
                
                    var _sx0  = _sxx - ts2;
                    var _sy0  = _syy - ts2;
                    var _sx1  = _sxx + ts2;
                    var _sy1  = _syy + ts2;
                    
                    if(point_in_rectangle(mx, my, _sx0, _sy0, _sx1, _sy1)) {
                        setTOOLTIP(tool.getDisplayName(j));
                        draw_sprite_stretched(THEME.button_hide_fill, 1, _sx0 + pd, _sy0 + pd, ts - pd * 2, ts - pd * 2);
                            
                        if(mouse_lpress(pFOCUS)) tool.toggle(j);
                    	if(mouse_rpress(pFOCUS)) tool.rightClick();
                    } 
                            
                    if(tool_current == tool && tool.selecting == j) {
                        draw_sprite_stretched_ext(THEME.button_hide_fill, 2, _sx0 + pd, _sy0 + pd, ts - pd * 2, ts - pd * 2, COLORS.panel_preview_grid, 1);
                        draw_sprite_stretched_ext(THEME.button_hide_fill, 3, _sx0 + pd, _sy0 + pd, ts - pd * 2, ts - pd * 2, COLORS._main_accent, 1);
                    }
                    
                    draw_sprite_colored(stool[j], 0, _sxx, _syy);
                }
                    
                if(point_in_rectangle(mx, my, _x0, _y0, _x0 + s_ww, _y0 + s_hh)) {
                     tool_hovering    = tool;
                    _mouse_on_preview = false;
                }
            
            } else { // single tools
                if(tool_hovering == tool) {
                    draw_sprite_stretched(THEME.button_hide_fill, 1, _bx, _by, _bs, _bs);
                    setTOOLTIP(tool.getDisplayName());
                    
                    if(mouse_lpress(pFOCUS)) tool.toggle();
                    if(mouse_rpress(pFOCUS)) tool.rightClick();
                }
                
                if(tool_current == tool) {
                    draw_sprite_stretched_ext(THEME.button_hide_fill, 2, _bx, _by, _bs, _bs, COLORS.panel_preview_grid, 1);
                    draw_sprite_stretched_ext(THEME.button_hide_fill, 3, _bx, _by, _bs, _bs, COLORS._main_accent, 1);
                }
                
                var _spr = tool.subtools > 0? tool.spr[tool.selecting] : tool.spr;
                draw_sprite_colored(_spr, 0, xx, yy);
            }
            
            var _key = tool.checkHotkey();
            if(_key != noone && pFOCUS && WIDGET_CURRENT == undefined) {
            	if(tool_clearKey.hotkey.isEqual(_key)) tool_clearable = false;
                if(_key.isPressing()) {
                	tool.toggleKeyboard();
                	HOTKEY_BLOCK = true;
                }
                
                var _hkstr = _key.getKeyName();
                if(_hkstr != "" && __tool_show_key) {
                	draw_set_text(f_p4, fa_right, fa_bottom, COLORS._main_text);
	            	var hkw = string_width(_hkstr)  + ui(4);
	            	var hkh = string_height(_hkstr) + ui(0);
	            	
	            	var _hkx0 = _x1 - hkw;
	            	var _hky0 = _y1 - hkh;
	            	
	            	draw_sprite_stretched_ext(THEME.ui_panel, 0, _hkx0, _hky0, hkw, hkh, COLORS.panel_bg_clear_inner);
	            	draw_text_add(_hkx0 + hkw - ui(2), _hky0 + hkh - ui(0), _hkstr);
                }
            }
            
            if(tool == hk_editing) {
            	draw_sprite_stretched_ext(THEME.button_hide, 3, _bx, _by, _bs, _bs, COLORS._main_accent, 1);
            	
            	if(KEYBOARD_ENTER)  hk_editing = noone;
				else hotkey_editing(tool.hk_object);
					
				if(keyboard_check_pressed(vk_escape)) hk_editing = noone;
            }
            
            if(hori) xx += ts + 1;
            else     yy += ts + 1;
            tool_y_max  += ts + 1;
            
            _draw_sep = false;
        }
        
        var _keys   = [];
        var inpList = _node.input_display_list;
        var useList = inpList != -1;
        var amo     = useList? array_length(inpList) : array_length(_node.inputs);
        
        for( var i = 0; i < amo; i++ ) {
        	var ind = useList? inpList[i] : i;
        	if(!is_real(ind)) continue;
        	
        	var _in = array_safe_get_fast(_node.inputs, ind);
        	if(!is(_in, NodeValue))             continue;
        	if(!_in.show_in_inspector)          continue;
        	if(_in.preview_hotkey == undefined) continue;
        	
            var _x0  = xx - ts2;
            var _y0  = yy - ts2;
            var _x1  = xx + ts2;
            var _y1  = yy + ts2;
            
        	if(_draw_sep == false) {
        		draw_set_color(COLORS.panel_separator);
        		if(hori) {
        			var lx = _x0 + ui(4);
                	if(_spFrm) draw_line_width(lx, tyy + ui(4), lx, tyy + thh - ui(4), ui(1));
	                else       draw_line(      lx, tyy,         lx, tyy + thh - 1);
	                
                } else {
                	var ly = _y0 + ui(4);
	                if(_spFrm) draw_line_width(txx + ui(4), ly, txx + tww - ui(4), ly, ui(1));
	                else       draw_line(      txx,         ly, txx + tww - 1,     ly);
                }
                
                if(hori) xx += ui(8);
                else     yy += ui(8);
                tool_y_max  += ui(8);
        		_draw_sep    = true;
        	}
        	
            var _x0  = xx - ts2;
            var _y0  = yy - ts2;
            var _x1  = xx + ts2;
            var _y1  = yy + ts2;
            
            var _bx = _x0 + pd;
            var _by = _y0 + pd;
            var _bs = ts - pd * 2;
            
        	var _key = _in.preview_hotkey;
        	var _spr = _in.preview_hotkey_spr;
        	var _act = _in.value_from == noone;
        	var _hov = _act && thov && point_in_rectangle(mx, my, _x0, _y0, _x1, _y1);
        	
        	if(pFOCUS) array_push(_keys, [_key.toString(), _in.name]);
        	
        	if(_hov) {
        		setTOOLTIP(new tooltipKey($"Set {_in.name}", _key.toString()));
        		if(_in.drawOverlayToggle != noone) {
	        		draw_sprite_stretched(THEME.button_hide_fill, 1, _bx, _by, _bs, _bs);
	        		if(mouse_lpress(pFOCUS)) _in.drawOverlayToggle();
        		}
        	}
        	
        	if(_act) draw_sprite_colored(_spr, 0, xx, yy);
        	else {
        		var num = sprite_get_number(_spr);
				
				draw_sprite_ui(_spr, 0, xx, yy, 1, 1, 0, COLORS._main_icon, .75);
				if(num % 2 == 0) draw_sprite_ui(_spr, num / 2, xx, yy, 1, 1, 0, COLORS._main_icon, .75);
        	}
        	
            var _hkstr = _key.toString();
        	if(_act && _hkstr != "") {
            	draw_set_text(f_p4, fa_right, fa_bottom, COLORS._main_text);
            	var hkw = string_width(_hkstr)  + ui(4);
            	var hkh = string_height(_hkstr) + ui(0);
            	
            	var _hkx0 = _x1 - hkw;
            	var _hky0 = _y1 - hkh;
            	
            	draw_sprite_stretched_ext(THEME.ui_panel, 0, _hkx0, _hky0, hkw, hkh, COLORS.panel_bg_clear_inner);
            	draw_text_add(_hkx0 + hkw - ui(2), _hky0 + hkh - ui(0), _hkstr);
            }
        	
        	if(hori) xx += ts + 1;
        	else     yy += ts + 1;
            tool_y_max  += ts + 1;
        }
        
        for( var i = 0, n = array_length(_node.hotkey_displays); i < n; i++ ) {
        	var _hk  = _node.hotkey_displays[i];
        	var _nam = _hk[0];
        	var _spr = _hk[1];
        	var _key = _hk[2];
        	var _str = _key.getKeyName();
        	
            var _x0  = xx - ts2;
            var _y0  = yy - ts2;
            var _x1  = xx + ts2;
            var _y1  = yy + ts2;
            
            if(i == 0) {
	            draw_set_color(COLORS.panel_separator);
	    		if(hori) {
	    			var lx = _x0 + ui(4);
	            	if(_spFrm) draw_line_width(lx, tyy + ui(4), lx, tyy + thh - ui(4), ui(1));
	                else       draw_line(      lx, tyy,         lx, tyy + thh - 1);
	                
	            } else {
	            	var ly = _y0 + ui(4);
	                if(_spFrm) draw_line_width(txx + ui(4), ly, txx + tww - ui(4), ly, ui(1));
	                else       draw_line(      txx,         ly, txx + tww - 1,     ly);
	            }
	            
	            if(hori) xx += ui(8);
	            else     yy += ui(8);
	            tool_y_max  += ui(8);
            }
            
            if(pFOCUS) array_push(_keys, [_key, _nam]);
        	draw_sprite_colored(_spr, 0, xx, yy);
        	
        	draw_set_text(f_p4, fa_right, fa_bottom, COLORS._main_text);
        	var hkw = string_width(_str)  + ui(4);
        	var hkh = string_height(_str) + ui(0);
        	
        	var _hkx0 = _x1 - hkw;
        	var _hky0 = _y1 - hkh;
        	
        	draw_sprite_stretched_ext(THEME.ui_panel, 0, _hkx0, _hky0, hkw, hkh, COLORS.panel_bg_clear_inner);
        	draw_text_add(_hkx0 + hkw - ui(2), _hky0 + hkh - ui(0), _str);
            	
        	if(hori) xx += ts + 1;
        	else     yy += ts + 1;
            tool_y_max  += ts + 1;
        }
        
        if(_node.drawPreviewToolbar != noone) {
        	draw_set_color(COLORS.panel_separator);
    		if(hori) {
    			xx += ui(4);
    			var x0 = xx - ts2;
            	if(_spFrm) draw_line_width(x0, tyy + ui(4), x0, tyy + thh - ui(4), ui(1));
                else       draw_line(      x0, tyy,         x0, tyy + thh - 1);
    			xx += ui(4);
                
            } else {
    			yy += ui(4);
    			var y0 = yy - ts2;
                if(_spFrm) draw_line_width(txx + ui(4), y0, txx + tww - ui(4), y0, ui(1));
                else       draw_line(      txx,         y0, txx + tww - 1,     y0);
    			yy += ui(4);
            }
            
        	_h = _node.drawPreviewToolbar(mx, my, xx, yy, ts, thov, pFOCUS, self);
	        if(hori) xx += _h;
	        else     yy += _h;
	        tool_y_max  += _h;
        }
        
		setHOTKEYS(_node.name, _keys);
		
        var pd = THEME_VALUE.panel_toolbar_padding;
        var ltool_h = clamp(tool_y_max - ui(8), 0, h - toolbar_size * 2 - pd * 4 - array_display_offset * (array_preview_size + pd));
        toolbar_content_l.goto(ltool_h);
        
        if(hori) tool_y_max = max(0, tool_y_max - w + toolbar_size * 2 + pd * 3);
        else     tool_y_max = max(0, tool_y_max - h + toolbar_size * 2 + pd * 3);
        if(thov && !key_mod_press_any() && MOUSE_WHEEL != 0)
            tool_y_to += ui(64) * MOUSE_WHEEL;
        tool_y_to = clamp(tool_y_to, -tool_y_max, 0);
        
        gpu_set_scissor(scs);
    }
    
    static drawToolsRight = function(_node) {
    	var pd    = THEME_VALUE.panel_toolbar_padding;
    	var hori  = PREFERENCES.panel_preview_toolbar_horizontal;
        var toolH = _tool_hovering;
    	
        if(!PROJECT.previewSetting.tool_always_r && _node.rightTools == -1) return;
        
        var scs = gpu_get_scissor();
        var aa  = d3_active? 0.8 : 1;
        
        if(hori) {
        	var txx = pd;
	        var tyy = h - pd - toolbar_size - toolbar_size;
	        var tww = w - pd * 2;
	        var thh = toolbar_size;
	        
	        gpu_set_scissor(pd, 0, tww - ui(2), h);
        	
        } else {
	        var txx = w + 1 - toolbar_size - pd;
	        var tyy = pd + toolbar_size + pd;
	        var tww = toolbar_size;
	        var thh = h;
	        
        	gpu_set_scissor(0, tyy, w, toolbar_content_r.value - ui(2));
        }
        
        if(!hori) right_menu_x = w - toolbar_size - pd - ui(8);
        tool_ry_max  = 0; 
        tool_ry      = lerp_float(tool_ry, tool_ry_to, 5);
        
        var thov = pHOVER && point_in_rectangle(mx, my, txx, tyy, txx + tww, tyy + thh);
        if(thov) {
        	canvas_hover = false;
        	mouse_on_preview = 0;
        	if(mouse_rpress(pFOCUS)) menuCall("", [ MENU_ITEMS.preview_toggle_right_tool ]);
        }
        
        var __tool_show_key = tool_show_key || hk_editing != noone || key_mod_press(ALT);
        
        if(hori) {
        	var xx = txx + tool_ry;
        	var yy = tyy + toolbar_size / 2;
        	
        } else {
	        var xx = txx + toolbar_size / 2;
	        var yy = tyy + tool_ry;	
        }
        
        ////- Toolbar Lock
        
        var ts  = toolbar_size - ui(4);
        var ts2 = ts / 2;
        
        var bs = ui(16);
        if(hori) xx += bs + ui(10) + ts2;
        else     yy += bs + ui(10) + ts2;
        tool_ry_max += bs + ui(10) + ts2;
        
        ////- Right tools
        
        var _spFrm  = THEME_VALUE.panel_separation_type == "frame";
        var pd      = ui(1);
        
        for(var i = 0; i < array_length(_node.rightTools); i++) {
            var tool = _node.rightTools[i];
            
            var _x0  = xx - ts2;
            var _y0  = yy - ts2;
            var _x1  = xx + ts2;
            var _y1  = yy + ts2;
             
            var _bx  = _x0 + pd;
            var _by  = _y0 + pd;
            var _bs  = ts - pd * 2;
            
            if(tool == -1) {
                draw_set_color(COLORS.panel_separator);
                if(hori) {
                	var lx = _x0 + ui(4);
                	if(_spFrm) draw_line_width( lx, tyy + ui(4), lx, tyy + thh - ui(4), ui(1));
	                else       draw_line(       lx, tyy,         lx, tyy + thh - 1);
	                
                } else {
                	var ly = _y0 + ui(4);
	                if(_spFrm) draw_line_width(txx + ui(4), ly, txx + tww - ui(4), ly, ui(1));
	                else       draw_line(      txx,         ly, txx + tww - 1,     ly);
                }
                
                if(hori) xx += ui(8);
                else     yy += ui(8);
                tool_ry_max += ui(8);
                continue;
            }
            
            if(thov && point_in_rectangle(mx, my, _x0, _y0, _x1, _y1))
                tool_hovering = tool;
        	
            if(tool.subtools > 0 && toolH == tool) { // hovering subtools
                var stool = tool.spr;
                var s_ww  = ts;
                var s_hh  = ts;
                
                if(hori) s_hh *= tool.subtools;
                else     s_ww *= tool.subtools;
                
                var tx = _x0;
                var ty = _y0;
                
                if(hori) ty -= s_hh - ts;
                else     tx -= s_ww - ts;
                
                draw_sprite_stretched(THEME.box_r2_clr, 0, tx - pd, ty - pd, s_ww + pd * 2, s_hh + pd * 2);
                
                var _am = array_length(stool);
                
                for( var j = 0; j < _am; j++ ) {
                    var _sind = _am - 1 - j;
                    var _sxx = tx + ts2;
                    var _syy = ty + ts2;
                    
                    if(hori) _syy += j * ts;
                    else     _sxx += j * ts;
                       
                    var _sx0  = _sxx - ts2;
                    var _sy0  = _syy - ts2;
                    var _sx1  = _sxx + ts2;
                    var _sy1  = _syy + ts2;
                    
                    if(point_in_rectangle(mx, my, _sx0, _sy0, _sx1, _sy1)) {
                        setTOOLTIP(tool.getDisplayName(_sind));
                        draw_sprite_stretched(THEME.button_hide_fill, 1, _sx0 + pd, _sy0 + pd, ts - pd * 2, ts - pd * 2);
                        
                        if(mouse_lpress(pFOCUS)) tool.toggle(_sind);
                    	if(mouse_rpress(pFOCUS)) tool.rightClick();
                    }
                        
                    if(tool_current == tool && tool.selecting == _sind) {
                        draw_sprite_stretched_ext(THEME.button_hide_fill, 2, _sx0 + pd, _sy0 + pd, ts - pd * 2, ts - pd * 2, COLORS.panel_preview_grid, 1);
                        draw_sprite_stretched_ext(THEME.button_hide_fill, 3, _sx0 + pd, _sy0 + pd, ts - pd * 2, ts - pd * 2, COLORS._main_accent, 1);
                    }
                    
                    draw_sprite_colored(stool[_sind], 0, _sxx, _syy);
                    
                }
                
                if(point_in_rectangle(mx, my, tx, _y0, tx + s_ww, _y1)) {
                     tool_hovering    = tool;
                    _mouse_on_preview = false;
                }
            
            } else { // single tools
                if(tool_hovering == tool) {
                    draw_sprite_stretched(THEME.button_hide_fill, 1, _bx, _by, _bs, _bs);
                    setTOOLTIP(tool.getDisplayName());
                	
                    if(mouse_lpress(pFOCUS)) tool.toggle();
                    if(mouse_rpress(pFOCUS)) tool.rightClick();
                }
                
                if(tool_current == tool) {
                    draw_sprite_stretched_ext(THEME.button_hide_fill, 2, _bx, _by, _bs, _bs, COLORS.panel_preview_grid, 1);
                    draw_sprite_stretched_ext(THEME.button_hide_fill, 3, _bx, _by, _bs, _bs, COLORS._main_accent, 1);
                }
            
                var _spr = tool.subtools > 0? tool.spr[tool.selecting] : tool.spr;
                draw_sprite_colored(_spr, 0, xx, yy);
                
            }
            
            var _key = tool.checkHotkey();
            if(_key != noone && pFOCUS && WIDGET_CURRENT == undefined) {
            	if(tool_clearKey.hotkey.isEqual(_key)) tool_clearable = false;
                if(_key.isPressing()) {
                	tool.toggleKeyboard();
                	HOTKEY_BLOCK = true;
                }
                
                var _hkstr = _key.getKeyName();
                if(_hkstr != "" && __tool_show_key) {
                	draw_set_text(f_p4, fa_right, fa_bottom, COLORS._main_text);
	            	var hkw = string_width(_hkstr)  + ui(4);
	            	var hkh = string_height(_hkstr) + ui(4);
	            	
	            	var _hkx0 = _x1 + ui(2) - hkw;
	            	var _hky0 = _y1 + ui(2) - hkh;
	            	
	            	draw_sprite_stretched_ext(THEME.ui_panel, 0, _hkx0, _hky0, hkw, hkh, COLORS.panel_bg_clear_inner);
	            	draw_text_add(_hkx0 + hkw - ui(2), _hky0 + hkh - ui(2), _hkstr);
                }
            }
            
            if(tool == hk_editing) {
            	draw_sprite_stretched_ext(THEME.button_hide, 3, _bx, _by, _bs, _bs, COLORS._main_accent, 1);
            	
            	if(KEYBOARD_ENTER)  hk_editing = noone;
				else hotkey_editing(tool.hk_object);
					
				if(keyboard_check_pressed(vk_escape)) hk_editing = noone;
            }
            
            if(hori) xx += ts + 1;
            else     yy += ts + 1;
            tool_ry_max += ts + 1;
        } 
        
        var pd = THEME_VALUE.panel_toolbar_padding;
        var rtool_h = clamp(tool_ry_max - ui(8), 0, h - toolbar_size * 2 - pd * 4 - array_display_offset * (array_preview_size + pd));
        toolbar_content_r.goto(rtool_h);
        
        if(hori) tool_ry_max = max(0, tool_ry_max - w);
        else     tool_ry_max = max(0, tool_ry_max - h + toolbar_size * 2);
        if(thov && !key_mod_press_any() && MOUSE_WHEEL != 0)
            tool_ry_to += ui(64) * MOUSE_WHEEL;
        tool_ry_to = clamp(tool_ry_to, -tool_ry_max, 0);
        
        gpu_set_scissor(scs);
    }
    
    static drawToolsMeasure = function() {
    	var pd    = THEME_VALUE.panel_toolbar_padding;
    	var hori  = PREFERENCES.panel_preview_toolbar_horizontal;
    	
        var aa  = d3_active? 0.8 : 1;
        var txx = pd;
        var tyy = pd + toolbar_size;
        
        var scs = gpu_get_scissor();
        
        if(hori) {
	        var tww = w - pd * 2;
	        var thh = toolbar_size;
		
	        gpu_set_scissor(pd, 0, tww - ui(2), h);
	            
        } else {
        	tyy += pd;
        	
        	var tww = toolbar_size;
	        var thh = h - pd * 2;
	        
	        gpu_set_scissor(0, tyy, w, toolbar_content_l.value - ui(2));
	            
        }
	    
        tool_y_max = 0; 
        tool_y   = lerp_float(tool_y, tool_y_to, 5);
        
        var thov = pHOVER && point_in_rectangle(mx, my, txx, tyy, txx + tww, tyy + thh);
        if(thov) {
        	canvas_hover = false;
        	mouse_on_preview = 0;
        }
        
        if(hori) {
        	var xx = txx + tool_y;
        	var yy = tyy + toolbar_size / 2;
        	
        } else {
	        var xx = txx + toolbar_size / 2;
	        var yy = tyy + tool_y;	
        }
        
        ////- Toolbar Lock
        
        var bs  = ui(16);
        var ts  = toolbar_size - ui(4);
        var ts2 = ts / 2;
        
        if(hori) xx += bs + ui(10) + ts2;
        else     yy += bs + ui(10) + ts2;
        tool_y_max  += bs + ui(10) + ts2;
        
        ////- Left tools
        
        var _draw_sep = true;
    	var _spFrm    = THEME_VALUE.panel_separation_type == "frame";
        var pd        = ui(1);
    	
        for( var i = 0, n = array_length(measure_tools); i < n; i++ ) {
            var tool = measure_tools[i];
            
            var _x0  = xx - ts2;
            var _y0  = yy - ts2;
            var _x1  = xx + ts2;
            var _y1  = yy + ts2;
                
            var _bx = _x0 + pd;
            var _by = _y0 + pd;
            var _bs = ts - pd * 2;
            
            if(tool == -1) {
                draw_set_color(COLORS.panel_separator);
                if(hori) {
                	var lx = _x0 + ui(4);
                	if(_spFrm) draw_line_width(lx, tyy + ui(4), lx, tyy + thh - ui(4), ui(1));
	                else       draw_line(      lx, tyy,         lx, tyy + thh - 1);
	                
                } else {
                	var ly = _y0 + ui(4);
	                if(_spFrm) draw_line_width(txx + ui(4), ly, txx + tww - ui(4), ly, ui(1));
	                else       draw_line(      txx,         ly, txx + tww - 1,     ly);
                }
                
                if(hori) xx += ui(8);
                else     yy += ui(8);
                tool_y_max  += ui(8);
                continue;
            }
            
            var _nam = tool.name;
            var _icn = tool.icon;
            var _hov = thov && point_in_rectangle(mx, my, _x0, _y0, _x1, _y1);
            
            if(_hov) {
                draw_sprite_stretched(THEME.button_hide_fill, 1, _bx, _by, _bs, _bs);
                setTOOLTIP(_nam);
                if(mouse_lpress(pFOCUS)) measure_tool_curr = measure_tool_curr == tool? undefined : tool;
            }
            
            if(measure_tool_curr == tool) {
                draw_sprite_stretched_ext(THEME.button_hide_fill, 2, _bx, _by, _bs, _bs, COLORS.panel_preview_grid, 1);
                draw_sprite_stretched_ext(THEME.button_hide_fill, 3, _bx, _by, _bs, _bs, COLORS._main_accent, 1);
            }
            
            draw_sprite_colored(_icn, 0, xx, yy);
            
            if(hori) xx += ts + 1;
            else     yy += ts + 1;
            tool_y_max  += ts + 1;
            
            _draw_sep = false;
        }
        
        var pd = THEME_VALUE.panel_toolbar_padding;
        var ltool_h = clamp(tool_y_max - ui(8), 0, h - toolbar_size * 2 - pd * 4 - array_display_offset * (array_preview_size + pd));
        toolbar_content_l.goto(ltool_h);
        
        if(hori) tool_y_max = max(0, tool_y_max - w + toolbar_size * 2 + pd * 3);
        else     tool_y_max = max(0, tool_y_max - h + toolbar_size * 2 + pd * 3);
        if(thov && !key_mod_press_any() && MOUSE_WHEEL != 0)
            tool_y_to += ui(64) * MOUSE_WHEEL;
        tool_y_to = clamp(tool_y_to, -tool_y_max, 0);
        
        gpu_set_scissor(scs);
    }
    
    static drawToolSettings = function(_node) {
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
    	var settings = [];
    	array_append(settings, _node.getToolSettings());
    	
    	if(tool_current) {
    		array_append(settings, tool_current.settings);
    		
	    	var _toolObj = tool_current.getToolObject();
	    	if(is(_toolObj, canvas_tool_with_selector))
	    		array_append(settings, _toolObj.tool.settings);
	    		
    	} else
    		array_append(settings, _node.topbar_settings);
    	
        tool_x = lerp_float(tool_x, tool_x_to, 5);
        
        var pad = ui(4);
        
        var tolx  = tool_x + pad + pd;
        var toly  = ui(5)  + pd;
        var tolw  = ui(48);
        var tolh  = toolbar_size - ui(10);
        var tol_max_w = ui(16);
        
        var tbarX = pd;
        var tbarY = pd;
        var tbarW = topbar_width_l.value;
        var tbarH = toolbar_size;
        
        var _hover = pHOVER && point_in_rectangle(mx, my, tbarX, tbarY, tbarX + tbarW, tbarY + tbarH);
        var _focus = pFOCUS;
        var _scis  = gpu_get_scissor();
        gpu_set_scissor(tbarX, tbarY, tbarW, tbarH);
        
        for( var i = 0, n = array_length(settings); i < n; i++ ) {
            var sett = settings[i];
            
            if(is_callable(sett)) {
            	var _data = sett();
            	if(!surface_exists(_data)) continue;
            	
            	var _sw = surface_get_width(_data);
            	var _sh = surface_get_height(_data);
            	var _ss = (toolbar_size - ui(16)) / _sh;
            	
            	draw_surface_ext(_data, tolx, ui(8), _ss, _ss, 0, c_white, 1);
            	
            	tolx      += _sw * _ss + pad;
            	tol_max_w += _sw * _ss + pad;
            	continue;
            }
            
            var nme  = sett[0];
            var wdg  = sett[1];
            var key  = array_safe_get_fast(sett, 2);
            var atr  = array_safe_get_fast(sett, 3, {});
            var ttip = array_safe_get_fast(sett, 4, "");
            
            if(is_callable(wdg)) wdg = wdg();
            var _val = is_callable(key)? key() : atr[$ key];
            
            if(is(wdg, checkBox) && (is_numeric(nme) && sprite_exists(nme))) {
            	var cbw = tolh;
            	var hov = _hover && point_in_rectangle(mx, my, tolx, pd, tolx + cbw, pd + toolbar_size);
            	
            	var spr = THEME.button_def;
            	var spi = _val? 2 : 0;
            	draw_sprite_stretched(spr, spi, tolx, toly, cbw, tolh);
            	draw_sprite_stretched_ext(spr, 3, tolx, toly, cbw, tolh, _val? COLORS._main_accent : CDEF.main_dark);
            	
            	if(hov) {
            		draw_sprite_stretched_add(spr, 3, tolx, toly, cbw, tolh, COLORS._main_icon, .5);
            		if(mouse_lpress(_focus)) wdg.onClick();
            	}
            	
            	var cc = _val? COLORS._main_accent : COLORS._main_icon_light;
            	var ss = (cbw - ui(8)) / max(sprite_get_width(nme), sprite_get_height(nme));
            	draw_sprite_ext(nme, _val, tolx + cbw / 2, pd + toolbar_size / 2, ss, ss, 0, cc);
        		if(hov && ttip != "") setTOOLTIP(ttip);
        		
	            tolx      += cbw + pad;
	            tol_max_w += cbw + pad;
	            continue;
            }
            
            draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
            if(nme != "") {
	        	if(is_string(nme)) {
	        		tolx      += ui(4);
	            	tol_max_w += ui(4);
	            	
	                draw_text_add(tolx, pd + toolbar_size / 2, nme);
	                tolx      += string_width(nme) + ui(8);
	                tol_max_w += string_width(nme) + ui(8);
	                
	        	} else if(sprite_exists(nme)) {
	        		var ss = (toolbar_size - ui(16)) / sprite_get_height(nme);
	        		draw_sprite_ext(nme, 0, tolx + ui(8), pd + toolbar_size / 2, ss, ss, 0, COLORS._main_icon);
	        		
	        		if(ttip != "" && _hover && point_in_rectangle(mx, my, tolx, pd, tolx + ui(20), pd + toolbar_size))
	        			setTOOLTIP(ttip);
	        		
	                tolx      += ui(20);
	                tol_max_w += ui(20);
	                
	        	}
            }
            
            wdg.register();
            wdg.setFocusHover(_focus, _hover);
            
            var _font = f_p3;
            draw_set_font(_font);
            
            switch(instanceof(wdg)) {
                case "textBox"       : 
                	tolw  = max(wdg.minWidth, ui(24) + string_width(_val)); 
                	tolw += (wdg.side_button != noone) * (tolh + ui(8));
                	
                	wdg.disp_x    = 0;
                	wdg.disp_x_to = 0;
                	break;
                	
                case "vectorBox"     : tolw = max(wdg.minWidth, ui(32)) * wdg.size; break;
                case "buttonGroup"   : 
                case "checkBoxGroup" : tolw = tolh * wdg.size;             break;
                case "checkBox"      : tolw = tolh;                        break;
                case "scrollBox"     : tolw = max(wdg.minWidth, ui(96));   break;
                case "buttonClass"   : tolw = wdg.text == ""? tolh : tolw; break;
                case "buttonAnchor"  : tolw = ui(28);                      break;
            }
            
            if(ttip != "" && _hover && point_in_rectangle(mx, my, tolx, toly, tolx + tolw, toly + tolh))
    			setTOOLTIP(ttip);
            			
            var params = new widgetParam(tolx, toly, tolw, tolh, _val, [ mx, my ], x, y)
            				.setFont(_font)
            
            wdg.drawParam(params);
            
            tolx      += tolw + pad;
            tol_max_w += tolw + pad;
        }
        
        gpu_set_scissor(_scis);
        var tol_disp_w = tol_max_w;
        tol_max_w = max(0, tol_max_w - tbarW);            
        if(_hover && !key_mod_press_any() && MOUSE_WHEEL != 0)
            tool_x_to = clamp(tool_x_to + ui(64) * MOUSE_WHEEL, -tol_max_w, 0);
            
        if(PEN_USE) { // pen scroll
        	if(_hover && mouse_lpress(_focus) && WIDGET_CURRENT == undefined) {
        		pen_scroll   = 1;
        		pen_scroll_x = PEN_X;
        	}
        	
        	if(pen_scroll == 1) {
        		if(abs(pen_scroll_x - PEN_X) > 8)
        			pen_scroll = 2;
        		
        	} else if(pen_scroll == 2) 
        		tool_x_to = clamp(tool_x_to + PEN_X - pen_scroll_x, -tol_max_w, 0);
        		
        	if(pen_scroll && !PEN_CONTACT) 
        		pen_scroll = 0;
        	
        } else 
        	pen_scroll = 0;
        	
        return tol_disp_w;
    }
    
    ////- DRAW
    
    static drawOnionSkin = function(node, psx, psy, ss) {
        var _surf = preview_surfaces[0];
        var _rang = PROJECT.onion_skin.range;
        
        var _alph = PROJECT.onion_skin.alpha;
        var _colr = PROJECT.onion_skin.color;
        
        var _step = PROJECT.onion_skin.step;
        var _top  = PROJECT.onion_skin.on_top;
        
        var fr = GLOBAL_CURRENT_FRAME;
        var st = min(_rang[0], _rang[1]);
        var ed = max(_rang[0], _rang[1]);
        var surf, aa, cc;
            
        st = floor(fr / _step) * _step - abs(st);
        ed = floor(fr / _step) * _step + abs(ed);
        
        if(!_top) {
            draw_surface_ext_safe(_surf, psx, psy, ss, ss);
            BLEND_ADD
        }
        
        for( var i = st; i <= ed; i += _step ) {
            surf = node.getCacheFrame(i);
            if(!is_surface(surf)) continue;
                
            aa = power(_alph, abs((i - fr) / _step));
            cc = i < fr? _colr[0] : _colr[1];
            
            draw_surface_ext_safe(surf, psx, psy, ss, ss, 0, cc, aa);
        }
        
        BLEND_NORMAL
        
        if(_top) draw_surface_ext_safe(_surf, psx, psy, ss, ss);
        
    }
    
    preview_surface_width  = 0;
    preview_surface_height = 0;
    
    static drawNodePreview = function() { // DRAW PREVIEW CONTENT
        var ss   = canvas_s;
        var psx  = 0, psy  = 0;
        var psw  = 0, psh  = 0;
        var psx1 = 0, psy1 = 0;
        
        preview_surface_width  = DEF_SURF_W * ss;
    	preview_surface_height = DEF_SURF_H * ss;
        
        var ssx = 0, ssy = 0;
        var ssw = 0, ssh = 0;
        
		var _ps0 = is_surface(preview_surfaces[0]);
        var _ps1 = is_surface(preview_surfaces[1]);
        
        if(_ps0) {
            psx = canvas_x + preview_node[0].preview_x * ss;
            psy = canvas_y + preview_node[0].preview_y * ss;
            
            psw = surface_get_width_safe(preview_surfaces[0]);
            psh = surface_get_height_safe(preview_surfaces[0]);
            preview_surface_width  = psw * ss;
            preview_surface_height = psh * ss;
            
            psx1 = psx + preview_surface_width;
            psy1 = psy + preview_surface_height;    
        }
        
        if(_ps1) {
            var ssx = canvas_x + preview_node[1].preview_x * ss;
            var ssy = canvas_y + preview_node[1].preview_y * ss;
            
            var ssw = surface_get_width_safe(preview_surfaces[1]);
            var ssh = surface_get_height_safe(preview_surfaces[1]);
        }
        
        var _node = getNodePreview();
        if(_node) title = _node.renamed? _node.display_name : _node.name;
        
		#region >>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Draw Surfaces <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
	    	var _shader_data = array_safe_get_fast(preview_shaders, preview_shader);
	    	var _shader_prev = struct_try_get(_shader_data, "data");
    		if(_shader_prev) {
    			shader_set(_shader_prev);
    			shader_set_i("keepAlpha", preview_shader_alpha);
    			shader_reset();
    		}
    		
	        if(!_ps0 && !_ps1) {
	        	var _prevS = PROJECT.getOutputSurface();
				draw_surface_ext_safe(_prevS, canvas_x, canvas_y, canvas_s, canvas_s); 
				draw_set_color(COLORS.panel_preview_surface_outline);
				draw_rectangle(canvas_x, canvas_y, canvas_x + DEF_SURF_W * canvas_s - 1, canvas_y + DEF_SURF_H * canvas_s - 1, true);
	        }
	        
            if(splitView == 0 && _ps0) {
                preview_node[0].previewing = 1;
                
                if(tileMode < 3 && PREFERENCES.panel_preview_show_tiles) 
                	draw_surface_tiled_ext_safe(preview_surfaces[0], psx, psy, ss, ss, 0, c_white, .2); 
                
                switch(tileMode) {
                    case 0 :
                    	if(_shader_prev) shader_set(_shader_prev);
						if(PROJECT.onion_skin.enabled) drawOnionSkin(_node, psx, psy, ss); 
						else draw_surface_ext(preview_surfaces[0], psx, psy, ss, ss, 0, c_white, preview_node[0].preview_alpha); 
			    		if(_shader_prev) shader_reset();
                        break;
                        
                    case 1 : 
                        tile_surface = surface_verify(tile_surface, w, preview_surface_height);
                        surface_set_target(tile_surface);
                            DRAW_CLEAR
                            BLEND_OVERRIDE
                            draw_surface_tiled_ext_safe(preview_surfaces[0], psx, 0, ss, ss); 
                            BLEND_NORMAL
                        surface_reset_target();
                        
                        if(_shader_prev) shader_set(_shader_prev);
                        draw_surface_safe(tile_surface, 0, psy);
			    		if(_shader_prev) shader_reset();
                        break;
                        
                    case 2 : 
                        tile_surface = surface_verify(tile_surface, preview_surface_width, h);
                        surface_set_target(tile_surface);
                            DRAW_CLEAR
                            BLEND_OVERRIDE
                            draw_surface_tiled_ext_safe(preview_surfaces[0], 0, psy, ss, ss); 
                            BLEND_NORMAL
                        surface_reset_target();
                        
                        if(_shader_prev) shader_set(_shader_prev);
                        draw_surface_safe(tile_surface, psx, 0);
			    		if(_shader_prev) shader_reset();
                        break;
                        
                    case 3 : 
                    	tile_surface = surface_verify(tile_surface, w, h);
                    	surface_set_target(tile_surface);
                            DRAW_CLEAR
                            BLEND_OVERRIDE
                            draw_surface_tiled_ext_safe(preview_surfaces[0], psx, psy, ss, ss); 
                            BLEND_NORMAL
                        surface_reset_target();
                        
                        if(_shader_prev) shader_set(_shader_prev);
                        draw_surface_safe(tile_surface, 0, 0);
			    		if(_shader_prev) shader_reset();
                    	break;
                }
            }
            
            switch(splitView) {
                case 1 :
                    var sp = splitPosition * w;
            		if(_shader_prev) shader_set(_shader_prev);
                	
                    if(_ps0) {
                        preview_node[0].previewing = 2;
                        var maxX = min(sp, psx1);
                        var sW   = min(psw, (maxX - psx) / ss);
                    
                        if(sW > 0)
                            draw_surface_part_ext_safe(preview_surfaces[0], 0, 0, sW, psh, psx, psy, ss, ss, 0, c_white, 1);
                    }
                	
                    if(_ps1) {
                        preview_node[1].previewing = 3;
                        var minX = max(ssx, sp);
                        var sX   = (minX - ssx) / ss;
                        var spx  = max(sp, ssx);
                    
                        if(sX >= 0 && sX < ssw)
                            draw_surface_part_ext_safe(preview_surfaces[1], sX, 0, ssw - sX, ssh, spx, ssy, ss, ss, 0, c_white, 1);
                    }
                    if(_shader_prev) shader_reset();
                    break;
                    
                case 2 :
                    var sp = splitPosition * h;
            		if(_shader_prev) shader_set(_shader_prev);
                    
                    if(_ps0) {
                        preview_node[0].previewing = 4;
                        var maxY = min(sp, psy1);
                        var sH   = min(psh, (maxY - psy) / ss);
                    
                        if(sH > 0)
                            draw_surface_part_ext_safe(preview_surfaces[0], 0, 0, psw, sH, psx, psy, ss, ss, 0, c_white, 1);
                    }
                	
                    if(_ps1) {
                        preview_node[1].previewing = 5;
                        var minY = max(ssy, sp);
                        var sY   = (minY - ssy) / ss;
                        var spy  = max(sp, ssy);
                    
                        if(sY >= 0 && sY < ssh) 
                            draw_surface_part_ext_safe(preview_surfaces[1], 0, sY, ssw, ssh - sY, ssx, spy, ss, ss, 0, c_white, 1);
                    }
                    if(_shader_prev) shader_reset();
                    break;
            } 
    		
            if(preview_junction != noone && preview_junction.node.draw_preview_junction) {
            	preview_junction.drawPreviewOverlay(canvas_x, canvas_y, canvas_s, self);
            	preview_junction.node.previewing = 1;
            }
        #endregion
        
        if(!instance_exists(o_dialog_menubox)) { // color sample
            sample_color_raw = noone;
            sample_color     = noone;
            sample_x         = noone;
            sample_y         = noone;
        	var _sampleable  = !is(_node, Node) || _node.preview_surface_sample;
        	    _sampleable &= !measure_mode;
                _sampleable &= mouse_on_preview;
                
            var surf = getNodePreviewSurface();
            
            if(_sampleable) {
            	if(is_surface(surf)) setHOTKEY("Preview", [ Key(,MOD_KEY.ctrl), "Sample Color" ]);
            	
            	if(key_mod_down(KCONTROL)) sample_color_for = PROJECT.previewSetting.color_format;
            	
            	if(mouse_rpress() || key_mod_press(KCONTROL)) {
	                sample_x = floor((mx - canvas_x) / canvas_s);
	                sample_y = floor((my - canvas_y) / canvas_s);
	                
	                if(is_surface(surf)) {
		                sample_color_raw = surface_getpixel_ext(surf, sample_x, sample_y);
		                sample_color     = is_array(sample_color_raw)? 
		                	make_color_rgba(clamp(sample_color_raw[0] * 255, 0, 255), 
		                					clamp(sample_color_raw[1] * 255, 0, 255), 
		                					clamp(sample_color_raw[2] * 255, 0, 255), 
		                					clamp(sample_color_raw[3] * 255, 0, 255)) : sample_color_raw;
						
						sample_data = {
							type:  "color",
							data:  sample_color_raw,
							color: sample_color,
						};
	                }
	                
            		setHOTKEY("Preview", [ Key(,MOD_KEY.shift), "Switch Format" ]);
	                if(key_mod_down(SHIFT)) sample_color_for = (sample_color_for + 1) % 3;
	            }
            }
        }
        
        if(_ps0) { // outline
        	var pxAlways = PROJECT.previewGrid.pixelAlway;
        	var pxScale  = PROJECT.previewGrid.pixelScale;
        	var pxUse    = PROJECT.previewGrid.pixel;	
        	
            if(pxUse && (pxAlways || canvas_s >= pxScale)) {
                var gw = preview_surface_width  / canvas_s;
                var gh = preview_surface_height / canvas_s;
                
                var cx = canvas_x;
                var cy = canvas_y;
                
                var cc = PROJECT.previewGrid.pixelColor;
                var _a = pxAlways? 1 : (.5 * clamp((canvas_s - pxScale) / pxScale, 0, 1));
                var aa = PROJECT.previewGrid.pixelAlpha * _a;
                
                draw_set_color_alpha(cc, aa);
                
                for( var i = 1; i < gw; i++ ) {
                    var _xx = round(cx + i * canvas_s);
                    if(_xx < 0) continue;
                    if(_xx > w) break;
                    
                    draw_line(_xx, cy, _xx, cy + preview_surface_height);
                }
            	
                for( var i = 1; i < gh; i++ ) {
                    var _yy = round(cy + i * canvas_s);
                    if(_yy < 0) continue;
                    if(_yy > h) break;
                    
                    draw_line(cx, _yy - 1, cx + preview_surface_width, _yy - 1);
                }
                
                draw_set_alpha(1);
            }
            
            draw_set_color(COLORS.panel_preview_surface_outline);
            draw_rectangle(psx, psy, psx + preview_surface_width - 1, psy + preview_surface_height - 1, true);
            
        } else {
        	draw_set_color_alpha(COLORS.panel_preview_surface_outline);
            draw_rectangle(canvas_x, canvas_y, canvas_x + DEF_SURF_W * canvas_s - 1, canvas_y + DEF_SURF_H * canvas_s - 1, true);
        }
    } // DRAW PREVIEW CONTENT
    
    static drawNodeGrid = function() {
    	if(!is(previewing_node, Node)) return;
    	
    	var _bypass = previewing_node[$ "bypass_grid"] ?? false;
    	if(_bypass) return; 
    	
        if(!PROJECT.previewGrid.show) return;
        
        var _gw = PROJECT.previewGrid.size[0] * canvas_s;
        var _gh = PROJECT.previewGrid.size[1] * canvas_s;
        
        var gw = preview_surface_width  / _gw;
        var gh = preview_surface_height / _gh;
    	
        var cx = canvas_x;
        var cy = canvas_y;
    
        draw_set_color(PROJECT.previewGrid.color);
        draw_set_alpha(PROJECT.previewGrid.opacity);
        
        for( var i = 1; i < gw; i++ ) {
            var _xx = cx + i * _gw;
            draw_line(_xx, cy, _xx, cy + preview_surface_height);
        }
    
        for( var i = 1; i < gh; i++ ) {
            var _yy = cy + i * _gh;
            draw_line(cx, _yy, cx + preview_surface_width, _yy);
        }
        
        draw_set_alpha(1);
    }
    
    static draw3DPolygon = function(_node) {
        surface_depth_disable(false);
        
        _node.previewing = 1;
        d3_scene.shader  = d3_shader == 0? _node.project.attributes.shader : d3_shader - 1;
        d3_scene_preview = _node[$ "scene"] ?? d3_scene;
        d3_scene_preview.camera = d3_camera;
        
        d3_surface         = surface_verify(d3_surface,         w, h);
        d3_surface_normal  = surface_verify(d3_surface_normal,  w, h);
        d3_surface_depth   = surface_verify(d3_surface_depth,   w, h);
        d3_surface_uv      = surface_verify(d3_surface_uv,      w, h, surface_rgba16float);
        d3_surface_outline = surface_verify(d3_surface_outline, w, h);
        
        #region view
            var _pos, targ, _blend = 1;
            
            targ = d3_camTarget;
            _pos = d3d_PolarToCart(targ.x, targ.y, targ.z, d3_camera.focus_angle_x, d3_camera.focus_angle_y, d3_camera.focus_dist);
            
            if(d3_active_transition == 1) {
                var _up  = new __vec3(0, 0, -1);
                
                d3_camera.position._lerp_float(_pos, 5, 0.1);
                d3_camera.focus._lerp_float(   targ, 5, 0.1);
                d3_camera.up._lerp_float(       _up, 5, 0.1);
                
                if(d3_camera.position.equal(_pos) && d3_camera.focus.equal(targ))
                    d3_active_transition = 0;
                    
            } else if(d3_active_transition == -1) {
                var _pos = new __vec3(0, 0, 8);
                var targ = new __vec3(0, 0, 0);
                var _up  = new __vec3(0, 1, 0);
                
                d3_camera.position._lerp_float(_pos, 5, 0.1);
                d3_camera.focus._lerp_float(   targ, 5, 0.1);
                d3_camera.up._lerp_float(       _up, 5, 0.1);
                
                _blend = d3_camera.position.distance(_pos) / 2;
                _blend = clamp(_blend, 0, 1);
                
                if(d3_camera.position.equal(_pos) && d3_camera.focus.equal(targ))
                    d3_active_transition = 0;
                    
            } else {
                d3_camera.position.set(_pos);
                d3_camera.focus.set(targ);
            }
            
            if(d3_camera.projection == CAMERA_PROJECTION.perspective)
            	d3_camera.setViewSize(w, h);
            	
            else if(d3_camera.projection == CAMERA_PROJECTION.orthograph) {
            	var _orth = d3_camera.focus_dist;
            	d3_camera.setViewSize(1 * _orth, h / w * _orth);
            }
            	
            d3_camera.setMatrix();
        #endregion
        
        #region background
        	d3_surface_bg = surface_verify(d3_surface_bg, w, h);
            if(d3_scene_preview != d3_scene) d3_scene_preview.renderBackground(d3_surface_bg);
        #endregion
    	
    	#region preview objects
    		var _prev_obj  = noone;
    		var _prev_objs = [];
    		
    		if(has(_node, "getPreviewObject"))
    			_prev_obj = _node.getPreviewObject();
    		else {
    			var _data = getNodePreviewData();
    			
    			var _prev = d3_preview_objects[d3_preview_object_index];
    			if(_prev[2] == undefined) _prev[2] = _prev[3]();
    			var _obj = _prev[2];
    			
    			var _mat = d3_preview_material;
    			if(is(_data, __d3dMaterial)) _mat = _data;
    			else if(is_surface(_data))   _mat.setSurface(_data);
    			
    			for( var i = 0, n = _obj.object_counts; i < n; i++ ) 
    				_obj.materials[i] = _mat;
    			_prev_obj = _obj;
    		}
    		
    		if(has(_node, "getPreviewObjects"))
    			_prev_objs = _node.getPreviewObjects();
    		else
    			_prev_objs = [ _prev_obj ];
    	#endregion
    	
        #region shadow
            if(d3_scene_preview == d3_scene) {
                d3_scene_light0.shadow_map_scale = d3_camera.focus_dist * 2;
                
                if(_prev_obj != noone) {
                    d3_scene_light0.submitShadow(d3_scene_preview, _prev_obj);
                    _prev_obj.submitShadow(d3_scene_preview, _prev_obj);
                }
            }
        
            if(_prev_obj) 
            	d3_deferData = d3_scene_preview.deferPass(_prev_obj, w, h, d3_deferData);
        #endregion
        
        #region render
        	var cc = PROJECT.previewSetting.bg_color_3d;
    		if(cc == -1) cc = COLORS.panel_preview_bg_3d;
        	
        	surface_clear( d3_surface,       cc );
        	surface_clear( d3_surface_normal    );
        	surface_clear( d3_surface_depth     );
        	surface_clear( d3_surface_uv        );
        	
            surface_set_target_ext(0, d3_surface);
            surface_set_target_ext(1, d3_surface_normal);
            surface_set_target_ext(2, d3_surface_depth);
            surface_set_target_ext(3, d3_surface_uv);
            
            var vn = d3_camera_preview.view_near;
			var vf = d3_camera_preview.view_far;
            d3_camera_preview.view_near = 0.01;
			d3_camera_preview.view_far  = 10000;
            d3_camera_preview.setMatrix();
            d3_camera_preview.applyCamera();
            
            if(PROJECT.previewGrid.d3_show) {
	            gpu_set_ztestenable(true);
	            gpu_set_zwriteenable(false);
	            gpu_set_cullmode(cull_noculling); 
	            
	            shader_set(sh_d3d_grid_view);
	                var _dist = round(d3_camera_preview.focus.distance(d3_camera_preview.position));
	                var _tx   = round(d3_camera_preview.focus.x);
	                var _ty   = round(d3_camera_preview.focus.y);
	            
	                var _scale = _dist * PROJECT.previewGrid.d3_scale;
	                while(_scale > 64) _scale /= 4;
	                
	                var _fade = max(.5, 1 - power(_scale / 64, 2));
	                
	                shader_set_f( "axisBlend", _blend );
	                shader_set_f( "scale",     _scale );
	                shader_set_f( "fade",      _fade  );
	                shader_set_f( "shift",     _tx / _dist / 2, _ty / _dist / 2 );
	                
	                shader_set_f( "opacity",   PROJECT.previewGrid.d3_opacity );
	                shader_set_c( "color",     PROJECT.previewGrid.d3_color   );
	                
	                draw_sprite_stretched(s_fx_pixel, 0, _tx - _dist, _ty - _dist, _dist * 2, _dist * 2);
	            shader_reset();
	            
	            gpu_set_zwriteenable(true);
            }
            
            d3_scene_preview.reset();
            d3_camera_preview.view_near = vn;
			d3_camera_preview.view_far  = vf;
			d3_camera_preview.setMatrix();
            d3_scene_preview.setRendering();
            
            if(d3_scene_preview == d3_scene) {
                if(d3_scene_light_enabled) d3_scene_preview.addLightDirectional(d3_scene_light0);
            }
            
            for( var i = 0, n = array_length(_prev_objs); i < n; i++ ) {
                var _prev = _prev_objs[i];
                if(_prev == noone) continue;
                 
                _prev.submitShader(d3_scene_preview);
            }
                
            d3_scene_preview.apply(d3_deferData);
            
            for( var i = 0, n = array_length(_prev_objs); i < n; i++ ) {
                var _prev = _prev_objs[i];
                if(_prev == noone) continue;
                
                _prev.submit(d3_scene_preview);
            }
            
            d3_scene_preview.resetRendering();
            surface_reset_target();
        #endregion
        
        #region draw
        	var cc = PROJECT.previewSetting.bg_color_3d;
    		if(cc == -1) cc = COLORS.panel_preview_bg_3d;
        	
            draw_clear(cc);
            
            switch(d3_preview_channel) {
                case 0 : 
                    if(d3_scene_preview.draw_background) 
                    	draw_surface_safe(d3_surface_bg);    
                    
                    draw_surface_safe(d3_surface);
                    
                    if(is_struct(d3_deferData) && d3_scene_preview.ssao_enabled) {
                        BLEND_MULTIPLY
                        draw_surface_safe(d3_deferData.ssao);
                        BLEND_NORMAL
                    }
                    break;
                case 1 : draw_surface_safe(d3_surface_normal); break;
                case 2 : draw_surface_safe(d3_surface_depth);  break;
            }
            
        #endregion
        
        #region outline
            var inspect_node = PANEL_INSPECTOR.getInspecting();
            
            if(inspect_node && inspect_node.is_3D == NODE_3D.polygon) {
                var _inspect_obj = inspect_node.getPreviewObjectOutline();
                
                surface_set_target(d3_surface_outline);
                draw_clear(c_black);
                    
                d3_scene_preview.camera.applyCamera();
                    
                gpu_set_ztestenable(false);
                    for( var i = 0, n = array_length(_inspect_obj); i < n; i++ ) {
                        if(_inspect_obj[i] == noone) continue;
                        _inspect_obj[i].submitSel(d3_scene_preview);
                    }
                surface_reset_target();
                    
                shader_set(sh_d3d_outline);
                    shader_set_dim("dimension", d3_surface_outline);
                    shader_set_color("outlineColor", COLORS._main_accent);
                    draw_surface_safe(d3_surface_outline);
                shader_reset();
            }
        #endregion
        
        d3_scene_preview.camera.resetCamera();
        
        surface_depth_disable(true);
    }
    
    static draw3DSdf = function(_node) {
        _node.previewing = 1;
        
        var _env = _node.environ; 
        var _obj = _node.object; 
        
        d3_scene_preview = d3_scene;
        d3_scene_preview.camera = d3_camera;
        
        #region view
            d3_camera.fov = max(1, _env.fov * 1.23);
            var _pos, targ, _blend = 1;
            
            targ = d3_camTarget;
            _pos = d3d_PolarToCart(targ.x, targ.y, targ.z, d3_camera.focus_angle_x, d3_camera.focus_angle_y, d3_camera.focus_dist);
            
            if(d3_active_transition == 1) {
                var _up  = new __vec3(0, 0, -1);
                
                d3_camera.position._lerp_float(_pos, 5, 0.1);
                d3_camera.focus._lerp_float(   targ, 5, 0.1);
                d3_camera.up._lerp_float(       _up, 5, 0.1);
                
                if(d3_camera.position.equal(_pos) && d3_camera.focus.equal(targ))
                    d3_active_transition = 0;
                    
            } else if(d3_active_transition == -1) {
                var _pos = new __vec3(0, 0, 8);
                var targ = new __vec3(0, 0, 0);
                var _up  = new __vec3(0, 1, 0);
                
                d3_camera.position._lerp_float(_pos, 5, 0.1);
                d3_camera.focus._lerp_float(   targ, 5, 0.1);
                d3_camera.up._lerp_float(       _up, 5, 0.1);
                
                _blend = d3_camera.position.distance(_pos) / 2;
                _blend = clamp(_blend, 0, 1);
                
                if(d3_camera.position.equal(_pos) && d3_camera.focus.equal(targ))
                    d3_active_transition = 0;
                    
            } else {
                d3_camera.position.set(_pos);
                d3_camera.focus.set(targ);
            }
            
            d3_camera.setViewSize(w, h);
            d3_camera.setMatrix();
        #endregion
        
        var cc = PROJECT.previewSetting.bg_color_3d;
		if(cc == -1) cc = COLORS.panel_preview_bg_3d;
        	
        draw_clear(cc);
            
        gpu_set_texfilter(true);
        shader_set(sh_rm_primitive);
            var zm = 4 / d3_camera.focus_dist;
            
            shader_set_f( "camRotation", [ d3_camera.focus_angle_y, -d3_camera.focus_angle_x, 0 ] );
            shader_set_f( "camScale",    zm  );
            shader_set_f( "camRatio",    w/h );
            shader_set_i( "shapeAmount", 0   );
            
            _env.apply();
            if(_obj) _obj.apply();
            
            shader_set_i( "drawBg",      d3_drawBG );
            shader_set_f( "depthInt",    0 );
            
            var _scale = zm / 2;
            var _step  = 1;
            while(_scale > 32) {
                _scale /= 2;
                _step  /= 2;
            }
            
            shader_set_i( "drawGrid",    PROJECT.previewGrid.d3_show );
            shader_set_f( "gridStep",    _step );
            shader_set_f( "gridScale",   zm/2  );
            shader_set_f( "axisBlend",   1     );
            shader_set_f( "viewRange",   [d3_camera.view_near,d3_camera.view_far] );
            
            shader_set_f( "gridDrawScale", PROJECT.previewGrid.d3_scale / 2 );
            shader_set_f( "gridOpacity",   PROJECT.previewGrid.d3_opacity   );
            shader_set_c( "gridColor",     PROJECT.previewGrid.d3_color     );
            
            draw_sprite_stretched(s_fx_pixel, 0, 0, 0, w, h);
        shader_reset();
        gpu_set_texfilter(false);
    }
    
    static draw3DCustom = function(_node) {
    	_node.previewing = 1;
    	
        #region view
            var _pos, targ, _blend = 1;
            
            targ = d3_camTarget;
            _pos = d3d_PolarToCart(targ.x, targ.y, targ.z, d3_camera.focus_angle_x, d3_camera.focus_angle_y, d3_camera.focus_dist);
            
            if(d3_active_transition == 1) {
                var _up  = new __vec3(0, 0, -1);
                
                d3_camera.position._lerp_float(_pos, 5, 0.1);
                d3_camera.focus._lerp_float(   targ, 5, 0.1);
                d3_camera.up._lerp_float(       _up, 5, 0.1);
                
                if(d3_camera.position.equal(_pos) && d3_camera.focus.equal(targ))
                    d3_active_transition = 0;
                    
            } else if(d3_active_transition == -1) {
                var _pos = new __vec3(0, 0, 8);
                var targ = new __vec3(0, 0, 0);
                var _up  = new __vec3(0, 1, 0);
                
                d3_camera.position._lerp_float(_pos, 5, 0.1);
                d3_camera.focus._lerp_float(   targ, 5, 0.1);
                d3_camera.up._lerp_float(       _up, 5, 0.1);
                
                _blend = d3_camera.position.distance(_pos) / 2;
                _blend = clamp(_blend, 0, 1);
                
                if(d3_camera.position.equal(_pos) && d3_camera.focus.equal(targ))
                    d3_active_transition = 0;
                    
            } else {
                d3_camera.position.set(_pos);
                d3_camera.focus.set(targ);
            }
            
            d3_camera.setViewSize(w, h);
            d3_camera.setMatrix();
        #endregion
        
        var cc = PROJECT.previewSetting.bg_color_3d;
		if(cc == -1) cc = COLORS.panel_preview_bg_3d;
        	
        draw_clear(cc);
    	_node.drawPreviewPanel(self);
    }
    
    static draw3D = function() {
        var _node = getNodePreview();
        if(_node == noone) return;
        
        switch(d3_active) {
            case NODE_3D.polygon : draw3DPolygon(_node); break;
            case NODE_3D.sdf :     draw3DSdf(_node);     break;
            case NODE_3D.custom :  draw3DCustom(_node);  break;
        }
    }
    
    static drawInfo = function() {
    	var pd  = THEME_VALUE.panel_toolbar_padding;
        right_menu_y = toolbar_size + pd;
        
        if(PROJECT.previewSetting.show_view_control == 2) {
            if(d3_active) right_menu_y += ui(72);
            else          right_menu_y += ui(40);
        } 
        
        if(PROJECT.previewSetting.show_ruler && !d3_active)
        	right_menu_y += ruler_width;
        	
        if(tool_side_draw_t)
        	right_menu_y += toolbar_size;
        	
        toolbar_draw = false;
        var _node = getNodePreview();
        
        if(right_menu_x == 0) right_menu_x = w - ui(8);
        
        if(PROJECT.previewSetting.show_info) { // status texts (top right)
        	#region data
	        	var _active = PANEL_PREVIEW == self;
	        	
	            var _cc_fps = fps >= PROJECT.animator.framerate? COLORS._main_text_inner : COLORS._main_value_negative;
	            if(!window_has_focus()) _cc_fps = COLORS._main_text_inner; 
	            
	            var _cc_fra  = frac(GLOBAL_CURRENT_FRAME) == 0? COLORS._main_text_inner : COLORS._main_value_negative; 
	            var mpx, mpy, _txt_mou = undefined;
	            
	            if(d3_active == NODE_3D.none) {
		            mpx = floor((mx - canvas_x) / canvas_s);
		            mpy = floor((my - canvas_y) / canvas_s);
		            _txt_mou = $"[{mpx}, {mpy}]";
		            
	            } else if(d3_mousex != undefined) {
	            	_txt_mou = $"[{d3_mousex}, {d3_mousey}, {d3_mousez}]";
	            }
	            
	            var _txt_sel = $"[{selecting_w}, {selecting_h}]";
	            var _txt_ses = $"[{selection_x1 - selection_x0}, {selection_y1 - selection_y0}]";
			#endregion
            
        	if(PROJECT.previewSetting.status_display == 1) {
            	draw_set_text(f_p3, fa_right, fa_top, COLORS._main_text);
            	var _lh = line_get_height();
                if(_active) {
                    draw_set_color(COLORS._main_text_accent);
                    draw_text(right_menu_x, right_menu_y, __txt("Active"));
                    right_menu_y += _lh;
                }
                var _txt_fps = $"{__txt("fps")} {fps}";
	            if(PREFERENCES.panel_preview_show_real_fps) _txt_fps += $" / {FPS_REAL}";
                var _txt_fra = $"{__txt("Frame")} {GLOBAL_CURRENT_FRAME + 1}/{GLOBAL_TOTAL_FRAMES}";
                
                draw_set_color(_cc_fps); draw_text(right_menu_x, right_menu_y, _txt_fps); right_menu_y += _lh; 
                draw_set_color(_cc_fra); draw_text(right_menu_x, right_menu_y, _txt_fra);
            	
                if(d3_active == NODE_3D.none) {
                    right_menu_y += _lh;
                    
                    var _zmsl = tb_zoom_level.selecting || tb_zoom_level.hovering || tb_zoom_level.sliding;
                    var _zms  = $"x{canvas_s}";
                    var _zmw  = string_width(_zms) + ui(16);
                    var _zmx  = right_menu_x + ui(8);
                    var _zmc  = _zmsl? COLORS._main_text : COLORS._main_text_inner;
                    
                    if(_zmsl) draw_sprite_stretched(THEME.textbox, 3, _zmx - _zmw + ui(4), right_menu_y + ui(2), _zmw - ui(10), _lh - ui(2));
                    
                    tb_zoom_level.postBlend = _zmc;
                    tb_zoom_level.setFocusHover(pFOCUS, pHOVER);
                    tb_zoom_level.setFont(f_p3);
                    tb_zoom_level.draw(_zmx, right_menu_y, _zmw, _lh, string(canvas_s), [mx,my], fa_right);
                    if(tb_zoom_level.hovering) {
                    	mouse_on_preview = false;
                    	CURSOR_SPRITE    = THEME.view_zoom;
                    }
                    
                	draw_set_text(f_p3, fa_right, fa_top, _zmc);
                    if(!tb_zoom_level.selecting && !tb_zoom_level.sliding)
	                	draw_text(_zmx - _zmw + ui(14), right_menu_y, "x");
                    
                	draw_set_color(COLORS._main_text_inner);
                	
                    if(pHOVER) {
                        right_menu_y += _lh; 
                        draw_text(right_menu_x, right_menu_y, _txt_mou);
                        
                        if(selection_selecting) {
                        	right_menu_y += _lh; 
				        	draw_text(right_menu_x, right_menu_y, _txt_sel);
				        	
                        } else if(selection_active) {
                        	right_menu_y += _lh; 
				        	draw_text(right_menu_x, right_menu_y, _txt_ses);
                        }
                        
                        if(mouse_pos_string != "") {
                            right_menu_y += _lh; 
                            draw_text(right_menu_x, right_menu_y, mouse_pos_string);
                        }
                    }
                    
                    if(_node != noone) {
                    	var _txt_surf = $"{canvas_w} x {canvas_h}px";
	            		if(canvas_a) _txt_surf = $"{canvas_a} x {_txt_surf}";
	            
                        right_menu_y += _lh; 
                        draw_text(right_menu_x, right_menu_y, _txt_surf);
                    	
                        right_menu_y += _lh;
                    }
                
                } else {
                    if(pHOVER) {
                    	if(_txt_mou != undefined) {
		                    right_menu_y += _lh; 
		                    draw_text(right_menu_x, right_menu_y, _txt_mou);
                    	}
	                    
	                	if(mouse_pos_string != "") {
	                        right_menu_y += _lh; 
	                        draw_text(right_menu_x, right_menu_y, mouse_pos_string);
	                    }
                    }
                }
                
            } else if(PROJECT.previewSetting.status_display == 2) {
            	draw_set_text(f_p4, fa_right, fa_top, COLORS._main_text_inner);
            	right_menu_y += ui(2);
            	
            	var ls = THEME.box_r5_clr;
            	var lh = ui(16);
            	var lc = CDEF.main_dark;
            	
            	var rx = right_menu_x;
            	var ry = right_menu_y;
            	
            	if(_active) {
            		var tw = ui(40);
            		draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
                    draw_set_color(COLORS._main_text_accent);
                    draw_text(rx, ry, __txt("Active"));
                    rx -= tw + ui(2);
                }
                
                var _prj_frm = PROJECT.animator.framerate;
                var _txt_fps = $"{_prj_frm}/{fps}f";
                var _txt_fra = $"{GLOBAL_CURRENT_FRAME + 1}/{GLOBAL_TOTAL_FRAMES}";
                
                var tw = string_width(_txt_fps) + ui(8);
                draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
                draw_set_color(_cc_fps); draw_text_add(rx, ry, _txt_fps); 
                rx -= tw + ui(2); 
                
                var tw = string_width(_txt_fra) + ui(8);
                draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
                draw_set_color(_cc_fra); draw_text_add(rx, ry, _txt_fra); 
                rx -= tw + ui(2); 
            	
            	if(d3_active == NODE_3D.none) {
                	if(WIDGET_CURRENT == tb_zoom_level) {
                		var tw = ui(40);
                		draw_sprite_stretched_ext(ls, 1, rx-tw+ui(4), ry, tw, lh, lc, 1);
                		
                		mouse_on_preview = false;
                		tb_zoom_level.setFont(f_p4);
                		tb_zoom_level.setFocusHover(pFOCUS, pHOVER);
	                	tb_zoom_level.draw(rx, ry, tw, lh, string(canvas_s), [mx,my], fa_right);
	                	
                	} else {
                		var tw = string_width($"x{canvas_s}") + ui(8);
	                	var hv = pHOVER && point_in_rectangle(mx, my, rx-tw+ui(4), ry, rx+ui(4), ry+lh);
	        			if(hv) mouse_on_preview = false;
	        			
	                	draw_sprite_stretched_ext(ls, hv, rx-tw+ui(4), ry, tw, lh, hv? COLORS._main_text_inner : lc, .8 + hv * .2);
	                	draw_text_add(rx, ry, $"x{canvas_s}"); 
            			
            			if(hv && mouse_lpress(pFOCUS)) {
            				tb_zoom_level.activate(canvas_s);
            				zoom_slide = 1;
					        zoom_mx    = mx;
					        zoom_sx    = canvas_s;
            			}
                	}
		                	
			        if(zoom_slide == 1 && abs(zoom_mx - mx) > 4) {
			        	tb_zoom_level.deactivate();
			        	zoom_slide = 2;
			        	zoom_mx    = mx;
				        zoom_sx    = canvas_s;
			        }
			        
			        if(zoom_slide == 2)
			        	setZoom(zoom_sx + (mx - zoom_mx) / ui(32));
			        
			        if(zoom_slide && mouse_lrelease())
		        		zoom_slide = 0;
        		
            		rx -= tw + ui(2); 
            	}
            	
            	if(is(_node, Node)) {
            		rx  = right_menu_x;
	            	ry += lh + ui(2);
	            	
	            	var _jval;
					var _jname;

	            	if(preview_original) {
	            		_jval  = false;
						_jname = $"Input";

	            	} else if(_node.preview_channel >= 0) {
		            	var _junc  = array_safe_get(_node.outputs, _node.preview_channel);
		            	_jval  = is(_junc, NodeValue);
		            	_jname = _jval? _junc.name : __txt("no output");
		            	
	            	} else {
	            		_jval  = false;
		            	_jname = $"Temp surface {-_node.preview_channel-1}";
	            	}
	            	
	            	var tw = string_width(_jname) + ui(8);
	                draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
	                draw_set_color(_jval? COLORS._main_text_inner : COLORS._main_text_sub); 
	                draw_text_add(rx, ry, _jname); 
	                rx -= tw + ui(2); 
	                
	                draw_sprite_ui(THEME.arrow, 0, rx, ry + lh/2, .75, .75, 0, COLORS._main_icon);
	                
	                rx -= ui(10);
	            	var _nodeName = _node.getDisplayName();
	                var tw = string_width(_nodeName) + ui(8);
	                draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
	                draw_set_color(COLORS._main_text_inner); draw_text_add(rx, ry, _nodeName); 
	                rx -= tw + ui(2); 
	                
            	} else {
            		rx  = right_menu_x;
	            	ry += lh + ui(2);
	            	
	            	var _txt = __txt("no data");
	                var tw   = string_width(_txt) + ui(8);
	                draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
	                draw_set_color(COLORS._main_text_sub); draw_text_add(rx, ry, _txt); 
	                rx -= tw + ui(2); 
	                
            	}
            	
            	if(d3_active == NODE_3D.none) {
            		rx  = right_menu_x;
	            	ry += lh + ui(2);
	            	
            		draw_set_text(f_p4, fa_right, fa_top, COLORS._main_text_inner);
            		
                    if(pHOVER) {
                		var tw = string_width(_txt_mou) + ui(8);
                    	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
                        draw_text_add(rx, ry, _txt_mou); 
                        rx -= tw + ui(2); 
                        
                        if(selection_selecting) {
                    		var tw = string_width(_txt_sel) + ui(8);
                        	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
				        	draw_text_add(rx, ry, _txt_sel); 
				        	rx -= tw + ui(2); 
				        	
                        } else if(selection_active) {
                        	var tw = string_width(_txt_ses) + ui(8);
                        	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
				        	draw_text_add(rx, ry, _txt_ses); 
				        	rx -= tw + ui(2); 
                        }
                        
                        if(mouse_pos_string != "") {
                        	var tw = string_width(mouse_pos_string) + ui(8);
                        	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
                            draw_text_add(rx, ry, mouse_pos_string); 
                            rx -= tw + ui(2); 
                        }
                    }
                    
                    if(_node != noone) {
                    	var _txt_surf = $"{canvas_w} x {canvas_h}";
	            		if(canvas_a) _txt_surf = $"{canvas_a} x {_txt_surf}";
	            		
	            		var tw = string_width(_txt_surf) + ui(8);
                    	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
                        draw_text_add(rx, ry, _txt_surf); 
                        rx -= tw + ui(2); 
                    }
            	
            	} else {
            		draw_set_text(f_p4, fa_right, fa_top, COLORS._main_text_inner);
	            	rx  = right_menu_x;
	            	ry += lh + ui(2);
	            	
                    if(pHOVER) {
                    	if(_txt_mou != undefined) {
			            	var tw = string_width(_txt_mou) + ui(8);
		                	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
		                    draw_text_add(rx, ry, _txt_mou); 
		                    rx -= tw + ui(2); 
                    	}
                    	
	                    if(mouse_pos_string != "") {
	                    	var tw = string_width(mouse_pos_string) + ui(8);
	                    	draw_sprite_stretched_ext(ls, 0, rx-tw+ui(4), ry, tw, lh, lc, .8);
	                        draw_text_add(rx, ry, mouse_pos_string); 
	                        rx -= tw + ui(2); 
	                    }
                    }
            	}
            }
        }
        
        d3_mousex = undefined;
        d3_mousey = undefined;
        d3_mousez = undefined;
        mouse_pos_string = "";
        right_menu_x = w - ui(8);
    }
    
    static drawDataArray = function() {
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
        if(mouse_lrelease()) preview_selecting = false;
        array_display_offset = false;
        mouse_on_array       = false;
        
        var _node = getNodePreview();
        var  pseq = getNodePreviewSequence();
        
        var _preview_x_max = preview_x_max;
             preview_x_max = 0;
        
        if(_node == noone || pseq == noone) return;
        
        var pseql = array_safe_length(pseq);
        if(pseql <= 1) return;
        
        preview_x = lerp_float(preview_x, preview_x_to, 4);
        if(!array_equals(pseq, _preview_sequence)) {
            _preview_sequence = pseq;
            preview_x    = 0;
            preview_x_to = 0;
        }
    	
    	array_display_offset = true;
        var pad   = ui(4);
        var arw   = ui(56);
        
        // var x0 = pd +     tool_side_draw_l * toolbar_size + (PROJECT.previewSetting.show_ruler && !d3_active) * ruler_width;
        // var x1 = w - pd - tool_side_draw_r * toolbar_size;
        var x0 = pd;
        var x1 = w - pd;
        var ww = x1 - x0;
        
        var hh    = array_preview_size;
        var prevS = array_preview_size - pad * 2;
        
        var y1 = h - pd - toolbar_size - pd - tool_side_draw_b * toolbar_size;
        var y0 = y1 - hh;
        
    	draw_sprite_stretched_ext(THEME.toolbar, 0, x0, y0, ww, hh+2, COLORS._main_icon, .5);
    	BLEND_MAX
    	draw_sprite_stretched_ext(THEME.tool_side, 0, x0, y0, arw, hh+2, COLORS._main_icon_light);
		BLEND_NORMAL
    	
        var hovering = pHOVER && point_in_rectangle(mx, my, x0, y0, x1, y1);
        if(hovering) {
        	mouse_on_content = false;
        	mouse_on_preview = false;
            canvas_hover     = false;
            mouse_on_array   = true;
            
            if(MOUSE_WHEEL != 0 && !key_mod_press_any()) 
            	preview_x_to = clamp(preview_x_to + prevS * MOUSE_WHEEL, -_preview_x_max, 0);
        }
        
    	preview_array_surf = surface_verify(preview_array_surf, ww - arw, hh);
    	surface_set_target(preview_array_surf);
    	DRAW_CLEAR
    	
        var sx  = preview_x + pad;
        var sy  = pad;
        var msx = mx - x0 - arw;
        var msy = my - y0;
        var aHover = hovering && msx > 0;
    	
        for( var i = 0; i < pseql; i++ ) {
            var prev = pseq[i];
        	var xx   = sx + (prevS + pad) * i;
        	var yy   = sy;
        	
        	if(xx + prevS < -pad * 2) continue;
        	if(xx > w + pad)          break;
            
            if(is(prev, __3dObject))    prev = array_safe_get(prev.materials, 0);
            if(is(prev, __d3dMaterial)) prev = prev.surface;
            if(is(prev, Atlas))         prev = prev.getSurface();
        	
        	draw_sprite_stretched_ext(THEME.box_r2, 1, xx, yy, prevS, prevS, COLORS.panel_preview_surface_outline, .5);
    		var hov = aHover && point_in_rectangle(msx, msy, xx, yy, xx + prevS, yy + prevS);
    		var sel = i == _node.preview_index;
    		
            if(is_surface(prev)) {
	            var prev_w  = surface_get_width_safe(prev);
	            var prev_h  = surface_get_height_safe(prev);
	            var ss = prevS / max(prev_w, prev_h);
	            var pw = prev_w * ss;
	            var ph = prev_h * ss;
	            
	            var ssx = xx + prevS / 2 - pw / 2;
	            var ssy = yy + prevS / 2 - ph / 2;
	            
	            draw_sprite_stretched_ext(THEME.box_r5, 0, ssx, ssy, pw, ph);
	            BLEND_MULTIPLY
	        	draw_surface_ext_safe(prev, ssx, ssy, ss, ss);
	        	BLEND_NORMAL
	        	
	        	if(sel || hov) draw_sprite_stretched_ext(THEME.box_r5, 2, ssx, ssy, pw, ph, COLORS._main_icon_dark);
	        	
	        	draw_sprite_stretched_add(THEME.box_r5, 1, ssx, ssy, pw, ph, COLORS.panel_preview_surface_outline, .2);
	        	if(sel) draw_sprite_stretched_ext(THEME.box_r5, 1, ssx, ssy, pw, ph, COLORS._main_accent);
	        	if(hov) draw_sprite_stretched_add(THEME.box_r5, 1, ssx, ssy, pw, ph, c_white, .3);
	        	
            } else if(sel) draw_sprite_stretched_ext(THEME.box_r5, 1, xx, yy, prevS, prevS, COLORS._main_accent);
            
            if(hov && mouse_lpress(pFOCUS)) {
                _node.preview_index = i;
                _node.refreshNodePreview();
                
                if(resetViewOnDoubleClick) 
                	do_fullView = true;
                GraphRefresh(1);
            }
        }
        
        surface_reset_target();
        
        draw_surface(preview_array_surf, x0 + arw, y0);
        
        var bw = arw - ui(8);
        var bh = ui(20);
        
        var bx = x0 + ui(4);
        var by = y0 + ui(4);
        
        tb_arrIndex.rx = x;
    	tb_arrIndex.ry = y;
    	tb_arrIndex.setFocusHover(pFOCUS, pHOVER);
    	tb_arrIndex.setLabel($"/{pseql-1}");
    	tb_arrIndex.draw(bx, by, bw, bh, _node.preview_index, [mx,my]);
    	
        preview_x_max = max((prevS + pad) * pseql + ui(100) - ww, 0);
        preview_x_to  = clamp(preview_x_to, -preview_x_max, 0);
    }
    
    static drawViewController = function() {
        if(!PROJECT.previewSetting.show_view_control) return;
        
        var mrg   = THEME_VALUE.panel_toolbar_merge;
        var pd    = max(ui(8), THEME_VALUE.panel_toolbar_padding);
        var _left = PROJECT.previewSetting.show_view_control == 1;
        
        var _side   = _left? 1 : -1;
        var _view_x = _left? tool_side_draw_l * (toolbar_size + pd) + pd : 
                         w - tool_side_draw_r * (toolbar_size + pd) - pd;
        var _view_y = pd + toolbar_size + pd * !mrg + tool_side_draw_t * toolbar_size;
        
        var _hab    = pHOVER && tool_hovering == noone && !view_pan_tool && !view_zoom_tool;
        view_hovering = false;
        
        if(PROJECT.previewSetting.show_ruler && !d3_active) {
        	if(_left) _view_x += ruler_width;
        	_view_y += ruler_width;
        }
        
        if(d3_active) { 
            var d3_view_wr = ui(32);
            
            var _d3x = _view_x + d3_view_wr * _side;
            var _d3y = _view_y + d3_view_wr;
            var _hv  = false;
            
            if(_hab && point_in_circle(mx, my, _d3x, _d3y, d3_view_wr)) {
                _hv = true;
                view_hovering = true;
                
                if(mouse_lpress(pFOCUS)) {
                    canvas_drag_key = mb_left;
                    d3_camPanning   = true;
                    d3_camPan_mx    = mx;
                    d3_camPan_my    = my;
                    
                    view_pan_tool = true;
                }
            }
            
            if(view_pan_tool)
                _hv = true;
            
            draw_circle_ui(_d3x, _d3y, d3_view_wr, _hv? 0 : 0.01, COLORS._main_icon, 0.3);
            
            var _qview = new BBMOD_Quaternion().FromEuler(d3_camera.focus_angle_y, -d3_camera.focus_angle_x, 0);
            var _as = [
                new BBMOD_Vec3(-1, 0, 0),
                new BBMOD_Vec3(0,  0, 1),
                new BBMOD_Vec3(0, -1, 0),
            ];
            
            for(var i = 0; i < 3; i++) {
                _as[i] = _qview.Rotate(_as[i]);
                
                draw_set_color(COLORS.axis[i]);
                draw_line_round(_d3x, _d3y, _d3x + _as[i].X * (d3_view_wr * 0.75), _d3y + _as[i].Y * (d3_view_wr * 0.75), ui(1));
            }
            
            var d3_view_wz = ui(16);
            var _d3x = _view_x + (d3_view_wr * 2 + ui(20)) * _side;
            var _d3y = _view_y + d3_view_wz;
            var _hv  = false;
            
            if(_hab && point_in_circle(mx, my, _d3x, _d3y, d3_view_wz)) {
                _hv = true;
                view_hovering = true;
                
                if(mouse_lpress(pFOCUS)) {
                    canvas_drag_key = mb_left;
                    canvas_zooming  = true;    
                    canvas_zoom_m   = my;
                    view_zoom_tool  = true;
                }
            }
            
            if(view_zoom_tool)
                _hv = true;
            
            draw_circle_ui(_d3x, _d3y, d3_view_wz, _hv? 0 : 0.02, COLORS._main_icon, 0.3);
            draw_sprite_ui(THEME.view_zoom, 0, _d3x, _d3y, 1, 1, 0, view_zoom_tool? COLORS._main_accent : COLORS._main_icon, 1);
            
        } else {
            var d3_view_wz = ui(16);
            
            var _d3x = _view_x + d3_view_wz * _side;
            var _d3y = _view_y + d3_view_wz;
            var _hv  = false;
            
            if(_hab && point_in_circle(mx, my, _d3x, _d3y, d3_view_wz)) {
                _hv = true;
                view_hovering = true;
                
                if(mouse_lpress(pFOCUS)) {
                    canvas_drag_key = mb_left;
                    canvas_dragging = true;
                    canvas_drag_mx  = mx;
                    canvas_drag_my  = my;
                    canvas_drag_sx  = canvas_x;
                    canvas_drag_sy  = canvas_y;
                    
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
                    canvas_drag_key = mb_left;
                    canvas_zooming  = true;    
                    canvas_zoom_mx  = w / 2;
                    canvas_zoom_my  = h / 2;
                    canvas_zoom_m   = my;
                    canvas_zoom_s   = canvas_s;
                    
                    view_zoom_tool  = true;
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
        }
        
        if(view_hovering) mouse_on_content = false;
        if(view_hovering && mouse_rpress(pFOCUS)) {
        	mouse_on_preview = false;
        	menuCall("preview_view_controller", [ menuItem("Hide view controllers", function() /*=>*/ { PROJECT.previewSetting.show_view_control = 0; }) ]);
        }
    }
    
    static drawAllNodeGizmo = function(active) {
    	var _mx = mx;
        var _my = my;
        var overHover = pHOVER && mouse_on_preview == 1;
        var tool_size  = ui(32);
        
        var cx = canvas_x;
        var cy = canvas_y;
        var _snx = 0, _sny = 0;
        
        if(key_mod_press(KCONTROL)) {
            _snx = PROJECT.previewGrid.show? PROJECT.previewGrid.size[0] : 1;
            _sny = PROJECT.previewGrid.show? PROJECT.previewGrid.size[1] : 1;
            
        } else if(PROJECT.previewGrid.snap) {
            _snx = PROJECT.previewGrid.size[0];
            _sny = PROJECT.previewGrid.size[1];
        }
            
        var pd = THEME_VALUE.panel_toolbar_padding;
		var _hovering = false;
        
        overHover = overHover && !view_hovering;
        overHover = overHover && tool_hovering == noone && !overlay_hovering;
        overHover = overHover && !canvas_dragging && !canvas_zooming;
        overHover = overHover && !mouse_on_array;
        overHover = overHover && point_in_rectangle(mx, my, 
        	tool_side_draw_l * toolbar_size, 
        	(pd + toolbar_size) + tool_side_draw_t * toolbar_size, 
        	w - tool_side_draw_r * toolbar_size, 
        	h - (pd + toolbar_size) - tool_side_draw_b * toolbar_size
    	);
        
        overHover = overHover && !key_mod_press(KCONTROL);
        
        var overActive = active && overHover && !graph_nav;
        var params = { w, h, toolbar_size };
        params.panel = self;
        
        var _nlist = PANEL_GRAPH.nodes_list;
        if(gizmo_show)
        for( var i = 0, n = array_length(_nlist); i < n; i++ ) {
        	var _n = _nlist[i];
        	if(!is(_n, Node))     continue;
        	if(!_n.isGizmoGlobal) continue;
        	
        	var _h = _n.doDrawOverlay(overHover, overActive, cx, cy, canvas_s, _mx, _my, params);
        	if(_h == true) {
        		_hovering  = true;
        		overHover  = false;
        		overActive = false;
        	}
        }
        
        mouse_on_gizmo = _hovering;
    }
    
    static drawNodeActions = function(active, _node) {
        var overHover = pHOVER && mouse_on_preview == 1, overActive;
        
        var pd = THEME_VALUE.panel_toolbar_padding;
        var cx = canvas_x + _node.preview_x * canvas_s;
        var cy = canvas_y + _node.preview_y * canvas_s;
        var _snx = 0, _sny = 0;
        
        overHover = overHover && !view_hovering;
        overHover = overHover && tool_hovering == noone && !overlay_hovering;
        overHover = overHover && !canvas_dragging && !canvas_zooming;
        overHover = overHover && !mouse_on_array;
        overHover = overHover && point_in_rectangle(mx, my, 
        	tool_side_draw_l * toolbar_size, 
        	(pd + toolbar_size) + tool_side_draw_t * toolbar_size, 
        	w - tool_side_draw_r * toolbar_size, 
        	h - (pd + toolbar_size) - tool_side_draw_b * toolbar_size
    	);
        
        overActive = active && overHover && !graph_nav;
        overHover  = overHover && !key_mod_press(KCONTROL);
        mouse_on_content = overHover;
        
        var _params = { w, h, toolbar_size };
            _params.panel = self;
            _params.scene = d3_scene;
        
        overlay_hovering = false;
        mouse_on_gizmo    = false;
        
        if(!gizmo_show) return;
    	
    	switch(_node.is_3D) {
    		case NODE_3D.polygon :
    		case NODE_3D.sdf : 
	            if(key_mod_press(KCONTROL) || PROJECT.previewSetting.d3_tool_snap) {
	                _snx = PROJECT.previewSetting.d3_tool_snap_position;
	                _sny = PROJECT.previewSetting.d3_tool_snap_rotation;
	            }
	            
	            mouse_on_gizmo = _node.drawOverlay3D(overActive, mx, my, _params) ?? true;
	            break;
        }
        
        if(key_mod_press(KCONTROL)) {
            _snx = PROJECT.previewGrid.show? PROJECT.previewGrid.size[0] : 1;
            _sny = PROJECT.previewGrid.show? PROJECT.previewGrid.size[1] : 1;
            
        } else if(PROJECT.previewGrid.snap) {
            _snx = PROJECT.previewGrid.size[0];
            _sny = PROJECT.previewGrid.size[1];
        }
        
        var _ovx = cx;
        var _ovy = cy;
        var _ovs = canvas_s;
		var _node_prev = _node.getPreviewValues();
        
        if(d3_active == NODE_3D.none) {
        	if(gizmo_transform) {
	            var _prevNode = getNodePreview();
	            if(_prevNode != _node && is(_prevNode, Node)) {
	            	var _trans = _prevNode.drawOverlayChainTransform(_node);
	            	_ovx += _trans[0] * _ovs;
					_ovy += _trans[1] * _ovs;
					_ovs *= _trans[2];
	            }
        	}
        	
        } else if(render_2d_overlay && is_surface(_node_prev)) {
			var _node_pw = surface_get_width_safe(_node_prev);
			var _node_ph = surface_get_height_safe(_node_prev);
			
			_ovs = render_2d_overlay_size / max(_node_pw, _node_ph);
			_ovx = w - tool_side_draw_r * toolbar_size -                         ui(8) - _node_pw * _ovs;
			_ovy = h - tool_side_draw_b * toolbar_size - (pd + toolbar_size) - ui(8) - _node_ph * _ovs;
			
			var area_w = _node_pw * _ovs;
			var area_h = _node_ph * _ovs;
			var _hov   = pHOVER && point_in_rectangle(mx, my, _ovx, _ovy, _ovx + area_w, _ovy + area_h);
			var _hovRs = pHOVER && point_in_rectangle(mx, my, _ovx - ui(8), _ovy - ui(8), _ovx + ui(8), _ovy + ui(8));
			
			draw_surface_ext_safe(_node_prev, _ovx, _ovy, _ovs, _ovs);
			draw_set_color(COLORS.panel_preview_surface_outline);
			draw_set_alpha(.75 + .25 * (_hov || _hovRs));
			draw_rectangle(_ovx, _ovy, _ovx + area_w - 1, _ovy + area_h - 1, true);
			draw_set_alpha(1);
			
			if(_hovRs) overHover = false;
			
			if(render_2d_overlay_resizing) {
				draw_sprite_ui(THEME.node_resize_corner, 1, _ovx - ui(4), _ovy - ui(4), .65, .65, 180, COLORS._main_accent);
				
			} else if(_hov || _hovRs) {
				var hc = _hovRs? COLORS._main_icon_light : COLORS._main_icon;
				draw_sprite_ui(THEME.node_resize_corner, 1, _ovx - ui(4), _ovy - ui(4), .65, .65, 180, hc);
				
				if(_hovRs && mouse_lpress(pFOCUS)) {
					render_2d_overlay_resizing = true;
					render_2d_overlay_s = render_2d_overlay_size;
					render_2d_overlay_m = mx;
				}
			}
    	}
    	
    	if(render_2d_overlay_resizing) {
    		var vv = render_2d_overlay_s - (mx - render_2d_overlay_m);
    		render_2d_overlay_size = clamp(vv, ui(32), w * .75);
    		
    		if(mouse_lrelease()) {
    			render_2d_overlay_resizing = false;
    		}
    	}
        
        mouse_on_gizmo = _node.doDrawOverlay(overHover, overActive, _ovx, _ovy, _ovs, mx, my, _params);
    }
    
    static drawNodeToolOverlay = function(_node) {
        if(_node.drawPreviewToolOverlay == undefined) return;
        var pd = THEME_VALUE.panel_toolbar_padding;
        
    	var _param = { x, y, w, h, toolbar_size, 
            x0: _node.showTool() * ui(40),
            x1: w,
            y0: toolbar_size - ui(8), 
            y1: h - toolbar_size 
        };
    	
        if(_node.drawPreviewToolOverlay(pHOVER, pFOCUS, mx, my, _param)) {
            canvas_hover     = false;
            overlay_hovering = true;
        }
    }
    
    static drawNodeHotkey = function(_node) {
        if(_node.preview_hotkeys == undefined) return;
    	__hotkeyMap = HOTKEYS_CUSTOM[$ instanceof(_node)];
    	if(__hotkeyMap == undefined) return;
    	
    	array_foreach(_node.preview_hotkeys, function(h, i) /*=>*/ {
    		var _hname = h[0];
    		var _hact  = h[1];
    		var _hotk  = __hotkeyMap[$ _hname];
    		
			if(_hotk && _hotk.isPressing()) {
				setActionTooltip(_hname);
				_hact(); 
			}
			
			return false;
		});
    }
    
    static drawNodeChannel = function(_node, _x, _y) {
    	var _chAmo = _node.getOutputChannelAmount();
    	_node.preview_channel = min(_node.preview_channel, _chAmo - 1);
    	
        sbChannelIndex = [];
        var chName     = [];
        
        draw_set_text(sbChannel.font, fa_center, fa_center);
        var ww  = 0;
        var hh  = TEXTBOX_HEIGHT - ui(2);
        var amo = _node.getOutputJunctionAmount();
        
        for( var i = 0; i < amo; i++ ) {
            var _outi = _node.getOutputJunctionIndex(i);
            var _name = _node.getOutputChannelName(_outi);
            
            array_push(sbChannelIndex, _outi);
            array_push(chName, _name);
            
            ww = max(ww, string_width(_name) + ui(40));
        }
        
        if(TESTING && is_array(_node.temp_surface)) {
            array_push(sbChannelIndex, -1);
            array_push(chName, -1);
            
	        for( var i = 0, n = array_length(_node.temp_surface); i < n; i++ ) {
	        	var _outi = -1 - i;
	        	var _name = $"Temp surface {i}";
	        	
	            array_push(sbChannelIndex, _outi);
	            array_push(chName, _name);
	            
	            ww = max(ww, string_width(_name) + ui(40));
	        }
        }
        
        if(array_length(sbChannelIndex) <= 1) return 0;
        
        if(!array_empty(chName)) {
        	var chn = _node.preview_channel;
        	var currName = chn >= 0? _node.getOutputChannelName(chn) : $"Temp surface {-chn - 1}";
        	if(preview_original) currName = "Input";
        	
            sbChannel.data_list = chName;
            sbChannel.setFocusHover(pFOCUS, pHOVER);
            sbChannel.draw(_x - ww, _y - hh / 2, ww, hh, currName, [mx, my], x, y);
            right_menu_y += ui(40);
        }
        
        return ww;
    }
    
    static drawTopbar = function(_node) {
    	var aa  = d3_active? 0.8 : 1;
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
    	var tx = pd;
        var ty = pd;
        var tw = w - pd * 2;
        var th = toolbar_size;
        
        if(mrg) draw_sprite_stretched_ext(THEME.toolbar, 1, tx, ty, tw, th, c_white, aa);
        else {
	        if(tool_side_draw_t) {
	        	draw_set_color(CDEF.main_dkgrey);
	        	draw_line(tx + ui(8), ty + th, tx + tw - ui(8), ty + th);
	        	
	        } else {
        		if(topbar_width_l.value > 0) draw_sprite_stretched_ext(THEME.toolbar, 1, tx, ty, topbar_width_l.value, th, c_white, aa);
        		if(topbar_width_r.value > 0) draw_sprite_stretched_ext(THEME.toolbar, 1, tx+tw-topbar_width_r.value, ty, topbar_width_r.value, th, c_white, aa);
        	}
        }
    	
    	var _tw  = 0;
    	var _trw = 0;
    	
        if(sample_data != noone) {
            var cx = pd + ui(6);
            var cy = pd + ui(6);
            var cw = ui(32);
            var ch = toolbar_size - ui(10);
            
            var sType = sample_data.type;
            _tw = ui(6);
            
            switch(sType) {
	            case "color" :
	            	var _da = sample_data.data;
	            	var _cc = sample_data.color;
		            drawColor(_cc, cx, cy, cw, ch);
		            draw_sprite_stretched_add(THEME.box_r2, 1, cx, cy, cw, ch, c_white, 0.3);
		            _tw += cw + ui(8);
		            
		            var _shader_data = array_safe_get_fast(preview_shaders, preview_shader);
		            var _shader_prev = struct_try_get(_shader_data, "data");
		            var _chan_val    = "";
		            
		            var tx = cx + cw + ui(8);
		            draw_set_text(f_p0, fa_left, fa_center, COLORS._main_text);
		            
		            if(is_array(_da)) {
		            	draw_text(tx, cy + ch / 2, _da);
		            	_tw += string_width(_da);
		            	 tx += string_width(_da);
		            	
		            	switch(_shader_prev) {
		            		case sh_channel_R : _chan_val = $"r:{array_safe_get(_da, 0, "")}"; break;
							case sh_channel_G : _chan_val = $"g:{array_safe_get(_da, 1, "")}"; break;
							case sh_channel_B : _chan_val = $"b:{array_safe_get(_da, 2, "")}"; break;
							case sh_channel_A : _chan_val = $"a:{array_safe_get(_da, 3, "")}"; break;
		            	}
		            	
		            } else {
		            	var _txt = "";
		            	
		            	switch(sample_color_for) {
		            		case 0 : 
				                var hx = colorToHex(_cc);
				                draw_text(tx, cy + ch / 2, hx);
				            
				                 tx += string_width(hx) + ui(8);
				                _tw += string_width(hx) + ui(8);
				                draw_set_color(COLORS._main_text_sub);
				                
				                _txt = $"({color_get_alpha(_cc)})";
				                break;
				                
			                case 1 : 
			                	var _r = _color_get_r(_cc) * 100;
			                	var _g = _color_get_g(_cc) * 100;
			                	var _b = _color_get_b(_cc) * 100;
			                	var _a = _color_get_a(_cc) * 100;
			                	
			                	_txt = $"r {_r}%, g {_g}%, b {_b}%, a {_a}%";
			                	break;
			                	
			                case 2 : 
			                	var _r = color_get_r(_cc);
			                	var _g = color_get_g(_cc);
			                	var _b = color_get_b(_cc);
			                	var _a = color_get_a(_cc);
			                	
			                	_txt = $"r {_r}, g {_g}, b {_b}, a {_a}";
			                	break;
		            	}
		            	
	                	draw_text(tx, cy + ch / 2, _txt);
	                	_tw += string_width(_txt);
	                	 tx += string_width(_txt);
		            	
		            	switch(_shader_prev) {
		            		case sh_channel_R : _chan_val = $"r:{color_get_r(_cc)}"; break;
							case sh_channel_G : _chan_val = $"g:{color_get_g(_cc)}"; break;
							case sh_channel_B : _chan_val = $"b:{color_get_b(_cc)}"; break;
							case sh_channel_A : _chan_val = $"a:{color_get_a(_cc)}"; break;
		            	}
		            	
		            }
		            
		            if(_chan_val != "") {
		            	var _ctxt = $" ({_chan_val})";
		            	
		            	_tw += ui(2);
		            	 tx += ui(2);
		            	 
		            	draw_text(tx, cy + ch / 2, _ctxt);
	                	_tw += string_width(_ctxt);
		            }
		            
		            _tw += ui(6)
		            break;
	            
            	case "tileset":
	            	cw = ch;
	            	
					var _in = sample_data.index;
					
					sample_data.drawFn(_in, cx, cy, cw, ch);
					draw_sprite_stretched_add(THEME.box_r2, 1, cx, cy, cw, ch, c_white, 0.3);
					_tw += cw + ui(8);
					
					var tx = cx + cw + ui(8);
					draw_set_text(f_p0, fa_left, fa_center, COLORS._main_text);
					
					var _txt = $"Tile {_in}";
					draw_text(tx, cy + ch / 2, _txt);
					_tw += string_width(_txt);
					break;
            }
            
        } else {
			var m  = [mx,my];
			
			var ttx = w - ui(6) - pd;
			var tty = ui(6) + pd;
			var tth = toolbar_size - ui(11);
			
			var cw = ui(120);
			var ch = tth;
			var cx = ttx - cw;
			var cy = tty;
			
			sb_shader.setFocusHover(pFOCUS, pHOVER);
			sb_shader.setTextColor(preview_shader? COLORS._main_accent : COLORS._main_text);
			sb_shader.draw(cx, cy, cw, ch, preview_shader, m, x, y);
			_trw += cw + ui(6);
			
			var bx  = cx - ui(2);
			var by  = cy;
			var bs  = tth;
			var bb  = THEME.button_hide;
			
			var spr = THEME.shader_alpha;
			var sid = preview_shader_alpha;
			var cc  = preview_shader_alpha? COLORS._main_icon : COLORS._main_accent;
			
			bx -= bs + ui(2);
			if(buttonInstant_Pad(bb, bx, by, bs, bs, m, pHOVER, pFOCUS, __txt("Apply Alpha"), spr, sid, cc) == 2)
				preview_shader_alpha = !preview_shader_alpha;
			_trw += bs + ui(2); 
			
			var spr = THEME.preview_measure;
			var cc  = measure_mode? COLORS._main_accent : COLORS._main_icon;
			bx -= bs + ui(2);
			if(buttonInstant_Pad(bb, bx, by, bs, bs, m, pHOVER, pFOCUS, __txt("Measure..."), spr, 0, cc) == 2) {
				measure_mode = !measure_mode;
				if(measure_mode) measure_tool_curr = measure_tool_ruler;
			}
			_trw += bs + ui(2); 
			
			_trw += ui(8); 
			if(_node && !measure_mode) _tw = clamp(drawToolSettings(_node) - ui(8), 0, w - _trw - pd * 3);
		}
        
        topbar_width_l.goto(max(_tw, toolbar_size));
        topbar_width_r.goto(_trw);
            
        sample_data = noone;
    }
    
    static drawToolBar = function(_node) {
    	var pd  = THEME_VALUE.panel_toolbar_padding;
    	var mrg = THEME_VALUE.panel_toolbar_merge;
    	
    	var tx = pd;
        var ty = h - toolbar_size - pd;
        var tw = w - pd * 2;
        var th = toolbar_size;
        
    	var _spFrm = THEME_VALUE.panel_separation_type == "frame";
        var aa = d3_active? 0.8 : 1;
        
        if(mrg) draw_sprite_stretched_ext(THEME.toolbar, 0, tx, ty, tw, th, c_white, aa);
        else {
        	if(tool_side_draw_b) {
	        	draw_set_color(CDEF.main_dkgrey);
	        	draw_line(tx + ui(8), ty, tx + tw - ui(8), ty);
	        	
        	} else {
	        	draw_sprite_stretched_ext(THEME.toolbar, 0, tx, ty, toolbar_bottom_l.value, th, c_white, aa);
	        	draw_sprite_stretched_ext(THEME.toolbar, 0, tx+tw-toolbar_bottom_r.value, ty, toolbar_bottom_r.value, th, c_white, aa);
        	}
        }
        
        var scs = gpu_get_scissor();
        
        ////- =Left tools
        
        var _m  = [mx,my];
        
        var  tbx = tx + ui(4);
        var  tby = ty + toolbar_size / 2;
        
        var  tbw = mrg? tw : toolbar_bottom_l.value;
        var _tbw = ui(4);
        
        var bs  = toolbar_size - ui(8);
        var bsc = 1;
        
        var toolbar_left = 0;
    	var hov = pHOVER && point_in_rectangle(mx, my, tx, ty, tx + tbw, ty + th);
    	var foc = pFOCUS;
    	
    	var _toolbars = "preview_toolbar";
        switch(d3_active) {
            case NODE_3D.none :     _toolbars = "preview_toolbar";        break;
            case NODE_3D.polygon :  _toolbars = "preview_toolbar_3d";     break;
            case NODE_3D.sdf :      _toolbars = "preview_toolbar_3d_sdf"; break;
        }
        
        if(mouse_rpress(hov && foc)) menuCallGen($"{_toolbars}_context");
    	var _tool_b = menuItems_gen(_toolbars);
        for( var i = 0, n = array_length(_tool_b); i < n; i++ ) {
			var _menu = _tool_b[i];
			if(_menu == -1) {
				draw_set_color(COLORS.panel_separator);
				
				var lx = tbx + ui(3);
				if(_spFrm) draw_line_width( lx, ty + ui(4), lx, ty + th - ui(4), ui(1));
				else       draw_line(       lx, ty,         lx, ty + th - 1);
				
				 tbx += ui(8);
				_tbw += ui(8);
				continue;
			} 
			
			var bx = tbx;
            var by = tby - bs / 2;
            
			_menu.draw(bx, by, bs, bs, _m, hov, foc, _toolbars);
			 tbx += bs + ui(2);
			_tbw += bs + ui(2);
		}
		
		_tbw += ui(4);
		
		toolbar_bottom_l.goto(_tbw);
        toolbar_left = tbx + ui(2);
		if(!mrg) toolbar_left += pd * 2;
		
        ////- =Right tools
        
        var pad = ui(4);
        
        if(mrg) {
        	gpu_set_scissor(toolbar_left, ty, tw-toolbar_left, toolbar_size);
        	hov = pHOVER && point_in_rectangle(mx, my, toolbar_left, ty, tx+tw, ty+th);
        	
        } else {
        	gpu_set_scissor(tx+tw-toolbar_bottom_r.value + pad, ty + pad, toolbar_bottom_r.value - pad*2, toolbar_size - pad*2);
        	hov = pHOVER && point_in_rectangle(mx, my, tx+tw-toolbar_bottom_r.value, ty, tx+tw, ty+th);
        }
        
        var tbx = tx + tw + preview_action_y - ui(4);
        var trw = ui(4);
        var sep = false;
        
        var _nodeRaw = __getNodePreview();
        if(_nodeRaw) {
        	var chw = drawNodeChannel(_nodeRaw, tbx, tby);
        	tbx -= chw + ui(4);
        	trw += chw + ui(4);
        	
        	sep = true;
        }
           
        ////- =Action buttons
        
        var _action_b = menuItems_gen("preview_actions");
        if(mrg && sep && !array_empty(_action_b)) {
        	draw_set_color(COLORS.panel_separator);
        	if(_spFrm) draw_line_width(tbx, ty + ui(4), tbx, ty + th - ui(4), ui(1));
        	else       draw_line(      tbx, ty,         tbx, ty + th - 1);
        	
        	tbx -= ui(4);
        	trw += ui(4);	
        }
        
        var by = tby - bs / 2;
        
        for( var i = 0, n = array_length(_action_b); i < n; i++ ) {
        	var _menu = _action_b[i];
			if(_menu == -1) {
				draw_set_color(COLORS.panel_separator);
				var lx = tbx - ui(4);
				if(_spFrm) draw_line_width( lx, ty + ui(4), lx, ty + th - ui(4), ui(1));
				else       draw_line(       lx, ty,         lx, ty + th - 1);
				
				trw += ui(8);
				tbx -= ui(8);
				continue;
			} 
			
			trw += bs;
			tbx -= bs;
			
			_menu.draw(tbx, by, bs, bs, _m, hov, foc, _toolbars);
			
			trw += ui(2);
			tbx -= ui(2);
        }
        
        trw += ui(2);
        tbx -= ui(2);
        
        var cntW   = trw - ui(2);
        var shwW   = (w - pd * !mrg) - toolbar_left;
        var actMax = max(0, cntW - shwW);
        
        if(hov) preview_action_y_to += MOUSE_WHEEL * (bs + ui(2));
        preview_action_y_to = clamp(preview_action_y_to, 0, actMax);
        preview_action_y    = lerp_float(preview_action_y, preview_action_y_to, 5);
        gpu_set_scissor(scs);
        
        if(mrg) {
	        var _lx = max(toolbar_left, tbx - ui(2));
	        var _ly = tby;
	        var _lh = toolbar_size / 2 - ui(8);
        
	        draw_set_color(COLORS.panel_separator);
	        if(_spFrm) draw_line_width(_lx, ty + ui(4), _lx, ty + th - ui(4), ui(1));
	        else       draw_line(      _lx, ty,         _lx, ty + th - 1);
        }
        
    	var tolrw = min(trw, w - pd * 3 - _tbw);
    	toolbar_bottom_r.goto(tolrw);
    	toolbar_bottom_r.value = min(toolbar_bottom_r.value, tolrw);
    	
    }
    
    static drawSplitView = function() {
        if(splitView == 0) return;
        
        draw_set_color(COLORS.panel_preview_split_line);
        
        if(splitViewDragging) {
            if(splitView == 1) {
                var cx = splitViewStart + (mx - splitViewMouse);
                splitPosition = clamp(cx / w, .1, .9);
                
            } else if(splitView == 2) {
                var cy = splitViewStart + (my - splitViewMouse);
                splitPosition = clamp(cy / h, .1, .9);
            }
            
            if(mouse_lrelease())
                splitViewDragging = false;
        }
        
        if(splitView == 1) {
            var sx = w * splitPosition;
            
            if(mouse_on_preview && point_in_rectangle(mx, my, sx - ui(4), 0, sx + ui(4), h)) {
            	mouse_on_content = false;
                draw_line_width(sx, 0, sx, h, ui(1));
                
                if(mouse_lpress(pFOCUS)) {
                    splitViewDragging = true;
                    splitViewStart    = sx;
                    splitViewMouse    = mx;
                }
                
            } else 
                draw_line_width(sx, 0, sx, h, ui(1));
            
            var pd  = THEME_VALUE.panel_toolbar_padding;
            var spx = splitSelection? sx + ui(16) : sx - ui(16);
            var spy = pd + toolbar_size + ui(16);
            draw_sprite_ui_uniform(THEME.icon_active_split, 0, spx, spy, 1, COLORS._main_accent);
            
            if(mouse_on_preview && mouse_lpress(pFOCUS)) {
            	     if(point_in_rectangle(mx, my, 0, 0, sx, h)) splitSelection = 0;
                else if(point_in_rectangle(mx, my, sx, 0, w, h)) splitSelection = 1;
            }
            
        } else {
            var sy = h * splitPosition;
            
            if(mouse_on_preview && point_in_rectangle(mx, my, 0, sy - ui(4), w, sy + ui(4))) {
                mouse_on_content = false;
            	draw_line_width(0, sy, w, sy, ui(1));
            	
                if(mouse_lpress(pFOCUS)) {
                    splitViewDragging = true;
                    splitViewStart    = sy;
                    splitViewMouse    = my;
                }
                
            } else
                draw_line_width(0, sy, w, sy, ui(1));
            draw_sprite_ui_uniform(THEME.icon_active_split, 0, ui(16), splitSelection? sy + ui(16) : sy - ui(16),, COLORS._main_accent);
            
            if(mouse_on_preview && mouse_lpress(pFOCUS)) {
                     if(point_in_rectangle(mx, my, 0, 0, w, sy)) splitSelection = 0;
                else if(point_in_rectangle(mx, my, 0, sy, w, h)) splitSelection = 1;
            }
        }
    }
    
    static setActionTooltip  = function(txt, time = 1) { tooltip_action = txt; tooltip_action_time = time; return self; }
    static drawActionTooltip = function() {
    	if(tooltip_action_time <= 0) return;
    	
    	tooltip_action_time -= DELTA_TIME;
    	var aa = clamp(tooltip_action_time * 2, 0, 1);
    	var pd = THEME_VALUE.panel_toolbar_padding;
    	
    	draw_set_text(f_p3, fa_right, fa_bottom, COLORS._main_text_sub);
    	var txt = tooltip_action;
    	var tw  = string_width(txt)  + ui(6 * 2);
    	var th  = string_height(txt) + ui(3 * 2);
    	
    	var tx1 = w - ui(6 + 2);
    	var ty1 = h - (pd + toolbar_size) - ui(3);
    	var tx0 = tx1 - tw;
		var ty0 = ty1 - th;
		
		draw_sprite_stretched_ext(THEME.textbox, 3, tx0, ty0, tw, th, c_white, aa);
		draw_set_alpha(aa);
		draw_text_add(tx1 - ui(6), ty1 - ui(3), txt);
		draw_set_alpha(1);
    }
    
    static drawMinimap = function() { //
        if(!minimap_show) return;
        
        var pd  = THEME_VALUE.panel_toolbar_padding;
        var mrg = THEME_VALUE.panel_toolbar_merge;
        
        var mx1 = w - ui(8);
        var my1 = h - (pd + toolbar_size) - ui(8);
        
        mx1 -= tool_side_draw_r * toolbar_size;
        
        my1 -= tool_side_draw_b * toolbar_size;
        my1 -= array_display_offset * array_preview_size;
        
        var mx0 = mx1 - minimap_w;
        var my0 = my1 - minimap_h;
        
        minimap_w = min(minimap_w, w - ui(16));
        minimap_h = min(minimap_h, h - ui(16) - (pd + toolbar_size));
        
        var mini_hover = false;
        if(pHOVER && point_in_rectangle(mx, my, mx0, my0, mx1, my1)) {
            mouse_on_preview = false;
            mouse_on_content  = false;
            mini_hover       = true;
        }
        
        var hover = mini_hover && !point_in_rectangle(mx, my, mx0, my0, mx0 + ui(16), my0 + ui(16)) && !minimap_dragging;
        minimap_surface = surface_verify(minimap_surface, minimap_w, minimap_h);
        
        surface_set_target(minimap_surface);
        DRAW_CLEAR
    	draw_sprite_stretched_ext(THEME.ui_panel, 0, 0, 0, minimap_w, minimap_h, COLORS.panel_bg_clear_inner, .75 + .25 * hover);
    	
        	var _surf = getNodePreviewSurface();
            var _dim  = [ 1, 1 ];
        	var minx, maxx, miny, maxy;
            
        	if(is_surface(_surf)) {
        		_dim = surface_get_dimension(_surf);
        		
        		minx = -32;
	            maxx =  32 + _dim[0];
	            miny = -32;
	            maxy =  32 + _dim[1];
	            
        	} else {
        		minx = -32;
        		maxx =  32;
        		miny = -32;
        		maxy =  32;
        	}
        	
        	var cx  = (minx + maxx) / 2;
            var cy  = (miny + maxy) / 2;
            var spw = maxx - minx;
            var sph = maxy - miny;
            var ss  = min(minimap_w / spw, minimap_h / sph);
            
            var nx0 = minimap_w / 2 + (0       - cx) * ss;
            var ny0 = minimap_h / 2 + (0       - cy) * ss;
            var nx1 = minimap_w / 2 + (_dim[0] - cx) * ss;
            var ny1 = minimap_h / 2 + (_dim[1] - cy) * ss;
            
            var vx0 = (-canvas_x    ) / canvas_s;
			var vy0 = (-canvas_y    ) / canvas_s;
			var vx1 = (-canvas_x + w) / canvas_s;
			var vy1 = (-canvas_y + h) / canvas_s;
			
            var gx0 = minimap_w / 2 + (vx0 - cx) * ss;
            var gy0 = minimap_h / 2 + (vy0 - cy) * ss;
            var gx1 = minimap_w / 2 + (vx1 - cx) * ss;
            var gy1 = minimap_h / 2 + (vy1 - cy) * ss;
            var gw  = gx1 - gx0;
            var gh  = gy1 - gy0;
            
            if(is_surface(_surf))
            	draw_surface_ext(_surf, nx0, ny0, ss, ss, 0, c_white, 1);
            	
            draw_sprite_stretched_ext(THEME.ui_panel, 1, gx0, gy0, gw, gh, COLORS._main_icon_light, 1);
		     
	        var _mini_mx = minx + (mx - mx0) / minimap_w * spw;
	        var _mini_my = miny + (my - my0) / minimap_h * sph;
	        
	        if(minimap_panning) {
	            canvas_x = w / 2 - _mini_mx * canvas_s;
	            canvas_y = h / 2 - _mini_my * canvas_s;
	            
	            if(mouse_lrelease())
	                minimap_panning = false;
	        }
	        
	        if(mouse_lclick(hover))
	            minimap_panning = true;
	            
        BLEND_MULTIPLY
        draw_sprite_stretched_ext(THEME.ui_panel, 0, 0, 0, minimap_w, minimap_h, c_white, 1);
        BLEND_NORMAL
        
        surface_reset_target();
                
        draw_surface_ext_safe(minimap_surface, mx0, my0, 1, 1, 0, c_white, 1);
        draw_sprite_stretched_add(THEME.ui_panel, 1, mx0, my0, minimap_w, minimap_h, COLORS.panel_graph_minimap_outline, .5);
        
        if(minimap_dragging) {
            mouse_on_preview = false;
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
    
    static drawSelection = function() {
    	if(measure_mode) return;
    	
    	var prevN = getNodePreview();
    	if(is(prevN, Node) && !prevN.preview_select_boxable) { 
    		selection_active = false; 
    		return; 
    	}
    	
    	var inspN = PANEL_INSPECTOR.getInspecting();
    	var applS = inspN == noone || inspN.preview_select_surface;
    	
    	var mmx = mx;
    	var mmy = my;
    	
        drawSelectorStep();
        
    	if(PROJECT.previewGrid.snap || key_mod_press(KCONTROL)) {
	    	var _snx = PROJECT.previewGrid.show? PROJECT.previewGrid.size[0] : 1;
	        var _sny = PROJECT.previewGrid.show? PROJECT.previewGrid.size[1] : 1;
	        
	        mmx = value_snap(mmx, _snx);
			mmy = value_snap(mmy, _sny);
    	}
    	
    	if(mouse_on_content && !mouse_on_gizmo) { // clear selection
        	if(mouse_lpress(pFOCUS)) {
        		selection_active    = false;
        		selection_selecting = 1;
        		selection_snap_grid = DOUBLE_CLICK && PROJECT.previewGrid.show;
        		
        		selection_sx = mmx;
        		selection_sy = mmy;
        	}
        } // clear selection
        
        if(selection_selecting) {
        	setHOTKEY("Preview", [ Key(,MOD_KEY.ctrl), "Toggle Snap" ]);
        	
        	selection_mx = mmx;
    		selection_my = mmy;
    		
	    	var _x0 = (selection_sx - canvas_x) / canvas_s;
	    	var _y0 = (selection_sy - canvas_y) / canvas_s;
    		var _x1 = (selection_mx - canvas_x) / canvas_s;
	    	var _y1 = (selection_my - canvas_y) / canvas_s;
    		
    		var _px0 = min(_x0, _x1);
			var _py0 = min(_y0, _y1);
			var _px1 = max(_x0, _x1);
			var _py1 = max(_y0, _y1);
			
			_px0 = floor( _px0 );
			_py0 = floor( _py0 );
			_px1 = ceil(  _px1 );
			_py1 = ceil(  _py1 );
    		
    		if(selection_snap_grid) {
        		var _gridSize = PROJECT.previewGrid.size;
        		
        		_px0 = floor( _px0 / _gridSize[0] ) * _gridSize[0];
				_py0 = floor( _py0 / _gridSize[1] ) * _gridSize[1];
				_px1 = ceil(  _px1 / _gridSize[0] ) * _gridSize[0];
				_py1 = ceil(  _py1 / _gridSize[1] ) * _gridSize[1];
    		}
        		
    		var _xx0 = canvas_x + _px0 * canvas_s;
        	var _yy0 = canvas_y + _py0 * canvas_s;
        	var _xx1 = canvas_x + _px1 * canvas_s;
        	var _yy1 = canvas_y + _py1 * canvas_s;
        	
        	selecting_w  = _px1 - _px0;
    		selecting_h  = _py1 - _py0;
        	
        	selection_x0 = _px0;
	    	selection_y0 = _py0;
	    	selection_x1 = _px1;
	    	selection_y1 = _py1;
	    	
	    	var _dragDist = point_distance(selection_sx, selection_sy, selection_mx, selection_my);
        	if(_dragDist > ui(32)) selection_selecting = max(selection_selecting, 2);
        	
    		if(selection_selecting > 1) drawSelector(_xx0, _yy0, _xx1, _yy1);
        	
    		if(mouse_lrelease()) {
    			if(applS && selection_selecting > 1) 
    				selection_active = true;
    			selection_selecting = 0;
    		}
        }
        
        drawSelectorFade();
        
        if(selection_active) {
        	var sx0 = canvas_x + selection_x0 * canvas_s;
        	var sy0 = canvas_y + selection_y0 * canvas_s;
        	var sx1 = canvas_x + selection_x1 * canvas_s;
        	var sy1 = canvas_y + selection_y1 * canvas_s;
        	
        	draw_set_color(COLORS._main_accent);
        	draw_rectangle(sx0, sy0, sx1, sy1, true);
        	draw_set_color(c_white);
        	draw_rectangle_dashed(sx0 - 1, sy0 - 1, sx1, sy1);
        	
        	if(key_press(vk_escape)) clearSelection();
        }
    }
    
    static drawTemp = function() {
    	draw_clear(c_black);
    	
    	var surf = __temp_preview;
    	var sw = surface_get_width_safe(surf);
    	var sh = surface_get_height_safe(surf);
    	var ss = min((w - ui(32)) / sw, (h - ui(32)) / sh);
    	
    	var x0 = w / 2 - sw * ss / 2;
    	var y0 = h / 2 - sh * ss / 2;
    	
    	draw_surface_ext(surf, x0, y0, ss, ss, 0, c_white, 1);
    }
    
    static drawRuler = function() {
    	var hori  = PREFERENCES.panel_preview_toolbar_horizontal;
    	var pd    = THEME_VALUE.panel_toolbar_padding;
    	
    	var x0 =     tool_side_draw_l * toolbar_size;
        var x1 = w - tool_side_draw_r * toolbar_size;
        
        var y0 =     (toolbar_size  + pd)  + tool_side_draw_t * toolbar_size;
        var y1 = h - (toolbar_size + pd) - tool_side_draw_b * toolbar_size;
        
		var prevSurf = is_surface(preview_surfaces[0]);
        var sw = prevSurf? surface_get_width( preview_surfaces[0]) : DEF_SURF_W;
        var sh = prevSurf? surface_get_height(preview_surfaces[0]) : DEF_SURF_H;
        
        var hovable = pHOVER && tool_hovering == noone;
    	var hov_h   = hovable && point_in_rectangle(mx, my, x0, y0, x1, y0 + ruler_width);
    	var hov_v   = hovable && point_in_rectangle(mx, my, x0, y0, x0 + ruler_width, y1);
    	if(hov_h || hov_v) _mouse_on_preview = false;
		
        #region draw
	        draw_set_color(hov_h? CDEF.main_black : CDEF.main_mdblack); draw_rectangle(0, 0, w, y0 + ruler_width, false);
	        draw_set_color(hov_v? CDEF.main_black : CDEF.main_mdblack); draw_rectangle(0, 0, x0 + ruler_width, h, false);
	        
	        var _spac = PROJECT.previewSetting.ruler_spacing;
	        while(_spac * canvas_s < 6) _spac *= 2;
	        draw_set_color(CDEF.main_dark);
	        
        	for( var i = _spac; i < sw; i += _spac ) {
        		var spx = canvas_x + i * canvas_s;
		        draw_line(spx, y0 + ruler_width / 2, spx, y0 + ruler_width);
        	}
        	
        	for( var i = _spac; i < sh; i += _spac ) {
        		var spy = canvas_y + i * canvas_s;
		        draw_line(x0 + ruler_width / 2, spy, x0 + ruler_width, spy);
        	}
        	
	    	var cx0 = canvas_x;
	    	var cy0 = canvas_y;
	    	var cx1 = canvas_x + sw * canvas_s - 1;
	    	var cy1 = canvas_y + sh * canvas_s - 1;
	    	
	        draw_set_color(CDEF.main_ltgrey);
	    	draw_line(cx0, y0, cx0, y0 + ruler_width);
	    	draw_line(cx1, y0, cx1, y0 + ruler_width);
	    	
	    	draw_line(x0, cy0, x0 + ruler_width, cy0);
	    	draw_line(x0, cy1, x0 + ruler_width, cy1);
		#endregion
        
        #region lines
        	var cc = PROJECT.previewSetting.ruler_color > -1? PROJECT.previewSetting.ruler_color : CDEF.main_ltgrey;
        	var hv = noone;
        	
        	for( var i = 0, n = array_length(PROJECT.previewRuler); i < n; i++ ) {
        		var _r = PROJECT.previewRuler[i];
        		var  a = _r[0];
        		var  v = _r[1] * canvas_s;
        		var _h = false;
        		
        		draw_set_color(cc);
        		
        		if(a == 0) {
        			if(ruler_edit_hi == _r && hov_h) draw_set_color(COLORS._main_value_negative);
        			var _line_y = canvas_y + v;
        			_h = pHOVER && point_in_rectangle(mx, my, x0, _line_y - 2, x0 + ruler_width, _line_y + 2);
        			draw_line_width(0, _line_y, w, _line_y, ui(1) + (ruler_hover == i) * 2);
        		}
        		
        		if(a == 1) {
        			if(ruler_edit_vi == _r && hov_v) draw_set_color(COLORS._main_value_negative);
        			var _line_x = canvas_x + v;
        			_h = pHOVER && point_in_rectangle(mx, my, _line_x - 2, y0, _line_x + 2, y0 + ruler_width);
        			draw_line_width(_line_x, 0, _line_x, h, ui(1) + (ruler_hover == i) * 2);
        		}
        		
        		if(_h) hv = i;
        	}
        	
        	ruler_hover = hv;
        	
        	if(pHOVER && hv == noone) {
		    	var mpx = floor((mx - canvas_x) / canvas_s);
		        var mpy = floor((my - canvas_y) / canvas_s);
		        
		        draw_set_color(COLORS._main_accent);
		        draw_line(mx, y0, mx, y0 + ruler_width);
		    	draw_line(x0, my, x0 + ruler_width, my);
	        }
        #endregion
        
        #region edit
        	var _snap = PROJECT.previewGrid.snap;
        	var _size = PROJECT.previewGrid.size;
        	
        	if(ruler_edit_h) {
        		var v = ruler_edit_hs + (my - ruler_edit_hm) / canvas_s;
        		if(abs(v -  0) < 8 / canvas_s) v =  0;
        		if(abs(v - sh) < 8 / canvas_s) v = sh;
        		
        		setHOTKEY("Ruler", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
        		if(_snap) v = value_snap(v, _size[1]);
        		if(key_mod_press(KCONTROL)) v = round(v);
        		
        		ruler_edit_hi[1] = v;
        		
        		if(mouse_lrelease()) {
        			if(hov_h) array_remove(PROJECT.previewRuler, ruler_edit_hi);
        			ruler_edit_hi = noone;
        			ruler_edit_h  = false;
        		}
        	}
        	
        	if(ruler_edit_v) {
        		var v = ruler_edit_vs + (mx - ruler_edit_vm) / canvas_s;
        		if(abs(v -  0) < 8 / canvas_s) v =  0;
        		if(abs(v - sw) < 8 / canvas_s) v = sw;
        		
        		setHOTKEY("Ruler", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
        		if(_snap) v = value_snap(v, _size[0]);
        		if(key_mod_press(KCONTROL)) v = round(v);
        		
        		ruler_edit_vi[1] = v;
        		
        		if(mouse_lrelease()) {
        			if(hov_v) array_remove(PROJECT.previewRuler, ruler_edit_vi);
        			
        			ruler_edit_vi = noone;
        			ruler_edit_v  = false;
        		}
        	}
        	
        	if(mouse_lpress(pFOCUS)) {
	        	if(ruler_hover == noone) {
			        if(hov_h) {
			        	ruler_edit_h  = true;
			        	ruler_edit_hi = [0, 0];
			        	ruler_edit_hs = (my - canvas_y) / canvas_s;
			        	ruler_edit_hm = my;
			        	
			        	array_push(PROJECT.previewRuler, ruler_edit_hi);
			        } 
			    	
			    	if(hov_v) {
			        	ruler_edit_v  = true;
			        	ruler_edit_vi = [1, 0];
			        	ruler_edit_vs = (mx - canvas_x) / canvas_s;
			        	ruler_edit_vm = mx;
			        	
			        	array_push(PROJECT.previewRuler, ruler_edit_vi);
			        } 
			        
	        	} else {
	        		var _r = PROJECT.previewRuler[ruler_hover];
	        		
	        		if(_r[0] == 0) {
			        	ruler_edit_h  = true;
			        	ruler_edit_hi = _r;
			        	ruler_edit_hs = _r[1];
			        	ruler_edit_hm = my;
			        } 
			    	
			    	if(_r[0] == 1) {
			        	ruler_edit_v  = true;
			        	ruler_edit_vi = _r;
			        	ruler_edit_vs = _r[1];
			        	ruler_edit_vm = mx;
			        } 
			        
	        	}
        	}
        #endregion
        
    	/// Post outline
    	draw_set_color(CDEF.main_black);
        draw_rectangle(x0, y0, x0 + ruler_width, y0 + ruler_width, false);
        
        draw_set_color(CDEF.main_dkgrey);
    	draw_line(0, y0 + ruler_width, w, y0 + ruler_width);
    	draw_line(x0 + ruler_width, 0, x0 + ruler_width, h);
    	
    }
    
    ////- Measure
    
    static measureRuler = function() {
    	var _hover = pHOVER && mouse_on_preview == 1;
    	var _focus = pFOCUS && mouse_on_preview == 1;
    	
    	switch(measure_step) {
			case 0 :
				if(_hover && mouse_lpress(_focus)) {
					measure_step = 1;
					
			    	measure_x0   = canvas_mx;
			    	measure_y0   = canvas_my;
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x0 = round(measure_x0);
						measure_y0 = round(measure_y0);
			    	}
			    	
			    	measure_x1   = measure_x0;
		    		measure_y1   = measure_y0;
				}
				break;
			
			case 1 : 
				measure_x1   = canvas_mx;
		    	measure_y1   = canvas_my;
		    	
		    	var _dirr = point_direction(measure_x0, measure_y0, measure_x1, measure_y1);
		    	var _diss = point_distance(measure_x0, measure_y0, measure_x1, measure_y1);
		    	
		    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
		    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
		    	
		    	measure_x1   = measure_x0 + lengthdir_x(_diss, _dirr);
		    	measure_y1   = measure_y0 + lengthdir_y(_diss, _dirr);
		    	
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x1 = round(measure_x1);
					measure_y1 = round(measure_y1);
		    	}
		    	
				if(mouse_lrelease()) 
					measure_step = 2;
				break;
		}
		
		if(measure_step == 0) return;
		
		var _x0 = canvas_x + measure_x0 * canvas_s;
		var _y0 = canvas_y + measure_y0 * canvas_s;
		var _x1 = canvas_x + measure_x1 * canvas_s;
		var _y1 = canvas_y + measure_y1 * canvas_s;
		
		var _hoverAnc = undefined;
		if(_hover) {
			if(distance_to_line(mx, my, _x0, _y0, _x1, _y1) < ui(6)) _hoverAnc = 2;
			if(point_in_circle(mx, my, _x0, _y0, ui(8))) _hoverAnc = 0;
			if(point_in_circle(mx, my, _x1, _y1, ui(8))) _hoverAnc = 1;
		}
		
		draw_set_color(c_black); draw_line_width(_x0, _y0, _x1, _y1, ui(4 + 1 * (_hoverAnc == 2)));
		draw_set_color(c_white); draw_line_width(_x0, _y0, _x1, _y1, ui(2 + 1 * (_hoverAnc == 2)));
		
		draw_anchor(_hoverAnc == 0, _x0, _y0, ui(8));
		draw_anchor(_hoverAnc == 1, _x1, _y1, ui(8));
		
		var _dirr = point_direction(measure_x0, measure_y0, measure_x1, measure_y1);
    	var _diss = point_distance(measure_x0, measure_y0, measure_x1, measure_y1);
    	
    	var cx = (_x0 + _x1) / 2;
    	var cy = (_y0 + _y1) / 2;
    	
    	draw_set_text(f_p4, fa_left, fa_top, COLORS._main_text);
    	var pd = ui(6);
    	var lh = line_get_height();
    	
    	var _txt0 = $"Length: {_diss} px";
    	var _txt1 = $"Direction: {_dirr} deg";
    	
    	var tbw = max(string_width(_txt0), string_width(_txt1));
    	var tbh = lh * 2;
    	
    	var tbx = cx + ui(8);
    	var tby = cy + ui(8);
    	
    	if(_x1 > _x0 && _y1 > _y0) tby = cy - ui(8) - (tbh + pd*2);
    	if(_x1 < _x0 && _y1 < _y0) tby = cy - ui(8) - (tbh + pd*2);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby, tbw + pd*2, tbh + pd*2, c_white, .75);
    	draw_text_add(tbx + pd, tby - ui(1) + pd,      _txt0);
    	draw_text_add(tbx + pd, tby - ui(1) + pd + lh, _txt1);
    	
    	draw_set_text(f_p4, fa_center, fa_top, COLORS._main_text);
    	
    	var txt = $"{measure_x0}, {measure_y0}";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = _x0 - tbw/2;
    	var tby = _y1 > _y0? _y0 - ui(8) - tbh : _y0 + ui(8);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby, tbw, tbh, c_white, .75);
    	draw_text_add(tbx + tbw/2, tby - ui(1) + pd, txt);
    	
    	var txt = $"{measure_x1}, {measure_y1}";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = _x1 - tbw/2;
    	var tby = _y1 > _y0? _y1 + ui(8) : _y1 - ui(8) - tbh;
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby, tbw, tbh, c_white, .75);
    	draw_text_add(tbx + tbw/2, tby - ui(1) + pd, txt);
    	
		if(measure_step == 2) {
			if(mouse_lpress(_focus)) {
				if(_hoverAnc == 0 || _hoverAnc == 1) {
					measure_drag    = _hoverAnc;
			    	measure_drag_sx = _hoverAnc == 0? measure_x0 : measure_x1;
			    	measure_drag_sy = _hoverAnc == 0? measure_y0 : measure_y1;
			    	measure_drag_mx = mx;
			    	measure_drag_my = my;
			    
				} else if(_hoverAnc == 2) {	
					measure_drag     = _hoverAnc;
			    	measure_drag_sx0 = measure_x0;
			    	measure_drag_sy0 = measure_y0;
			    	measure_drag_sx1 = measure_x1;
			    	measure_drag_sy1 = measure_y1;
			    	measure_drag_mx  = mx;
			    	measure_drag_my  = my;
			    	
				} else {
					measure_step = 0;
				}
			}
			
			if(measure_drag == 0 || measure_drag == 1) {
				var vx = measure_drag_sx + (mx - measure_drag_mx) / canvas_s;
				var vy = measure_drag_sy + (my - measure_drag_my) / canvas_s;
				
				if(measure_drag == 0) {
					var _dirr = point_direction(measure_x1, measure_y1, vx, vy);
			    	var _diss = point_distance(measure_x1, measure_y1, vx, vy);
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
			    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
			    	
					measure_x0 = measure_x1 + lengthdir_x(_diss, _dirr);
					measure_y0 = measure_y1 + lengthdir_y(_diss, _dirr);
					
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x0 = round(measure_x0);
						measure_y0 = round(measure_y0);
			    	}
					
				} else {
					var _dirr = point_direction(measure_x0, measure_y0, vx, vy);
			    	var _diss = point_distance(measure_x0, measure_y0, vx, vy);
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
			    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
			    	
					measure_x1 = measure_x0 + lengthdir_x(_diss, _dirr);
					measure_y1 = measure_y0 + lengthdir_y(_diss, _dirr);
					
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x1 = round(measure_x1);
						measure_y1 = round(measure_y1);
			    	}
					
				}
				
				if(mouse_lrelease()) measure_drag = undefined;
				
			} else if(measure_drag == 2) {
				var dx = (mx - measure_drag_mx) / canvas_s;
				var dy = (my - measure_drag_my) / canvas_s;
				
				var _dirr = point_direction(0, 0, dx, dy);
		    	var _diss = point_distance(0, 0, dx, dy);
		    	
			    setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
		    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
		    	
				dx = lengthdir_x(_diss, _dirr);
				dy = lengthdir_y(_diss, _dirr);
				
		    	if(key_mod_press(KCONTROL)) {
		    		dx = round(dx);
		    		dy = round(dy);
		    	}
		    	
		    	measure_x0 = measure_drag_sx0 + dx;
				measure_y0 = measure_drag_sy0 + dy;
		    	
		    	measure_x1 = measure_drag_sx1 + dx;
				measure_y1 = measure_drag_sy1 + dy;
		    	
				if(mouse_lrelease()) measure_drag = undefined;
			}
		}
    }
    
    static measureAngle = function() {
    	var _hover = pHOVER && mouse_on_preview == 1;
    	var _focus = pFOCUS && mouse_on_preview == 1;
    	
    	switch(measure_step) {
			case 0 :
				if(_hover && mouse_lpress(_focus)) {
					measure_step = 1;
					
			    	measure_x0   = canvas_mx;
			    	measure_y0   = canvas_my;
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x0 = round(measure_x0);
						measure_y0 = round(measure_y0);
			    	}
			    	
			    	measure_x1   = measure_x0;
		    		measure_y1   = measure_y0;
				}
				break;
			
			case 1 : 
				measure_x1   = canvas_mx;
		    	measure_y1   = canvas_my;
		    	
		    	var _dirr = point_direction(measure_x0, measure_y0, measure_x1, measure_y1);
		    	var _diss = point_distance(measure_x0, measure_y0, measure_x1, measure_y1);
		    	
		    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
		    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
		    	
		    	measure_x1   = measure_x0 + lengthdir_x(_diss, _dirr);
		    	measure_y1   = measure_y0 + lengthdir_y(_diss, _dirr);
		    	
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x1 = round(measure_x1);
					measure_y1 = round(measure_y1);
		    	}
		    	
				if(mouse_lrelease()) 
					measure_step = 2;
				break;
				
			case 2 :
				measure_x2   = canvas_mx;
		    	measure_y2   = canvas_my;
		    	
		    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x2 = round(measure_x2);
					measure_y2 = round(measure_y2);
		    	}
		    	
				if(mouse_lpress()) 
					measure_step = 3;
				break;
		}
		
		if(measure_step == 0) return;
		
		var _x0 = canvas_x + measure_x0 * canvas_s;
		var _y0 = canvas_y + measure_y0 * canvas_s;
		var _x1 = canvas_x + measure_x1 * canvas_s;
		var _y1 = canvas_y + measure_y1 * canvas_s;
		var _x2 = canvas_x + measure_x2 * canvas_s;
		var _y2 = canvas_y + measure_y2 * canvas_s;
		
		var _d1 = point_direction(measure_x0, measure_y0, measure_x1, measure_y1);
		var _d2 = point_direction(measure_x0, measure_y0, measure_x2, measure_y2);
    	
		var _s1 = point_distance(measure_x0, measure_y0, measure_x1, measure_y1);
		var _s2 = point_distance(measure_x0, measure_y0, measure_x2, measure_y2);
    	
		var _hoverAnc = undefined;
		if(_hover) {
			if(point_in_circle(mx, my, _x0, _y0, ui(8))) _hoverAnc = 0;
			if(point_in_circle(mx, my, _x1, _y1, ui(8))) _hoverAnc = 1;
			if(point_in_circle(mx, my, _x2, _y2, ui(8))) _hoverAnc = 2;
		}
		
		if(measure_step >= 2) {
			var _rr = min(ui(32), min(_s1, _s2) * canvas_s / 2);
			draw_set_color(c_black);             draw_arc_fast(_x0, _y0, _rr, _d1, _d2, ui(4), 32);
			draw_set_color(COLORS._main_accent); draw_arc_fast(_x0, _y0, _rr, _d1, _d2, ui(1), 32);
			
			draw_set_color(c_black); draw_line_width(_x0, _y0, _x2, _y2, ui(4));
			draw_set_color(c_white); draw_line_width(_x0, _y0, _x2, _y2, ui(1));
		}
		
		draw_set_color(c_black); draw_line_width(_x0, _y0, _x1, _y1, ui(4));
		draw_set_color(c_white); draw_line_width(_x0, _y0, _x1, _y1, ui(2));
		
		if(measure_step >= 2)
			draw_anchor(_hoverAnc == 2, _x2, _y2, ui(8));
		
		draw_anchor(_hoverAnc == 0, _x0, _y0, ui(8));
		draw_anchor(_hoverAnc == 1, _x1, _y1, ui(8));
		
    	var _a0 = (_d2 - _d1 + 360) % 360;
    	var _a1 = 360 - _a0;
    	
    	var cx = (_x0 + _x1) / 2;
    	var cy = (_y0 + _y1) / 2;
    	
    	if(measure_step < 2) return;
    	
    	draw_set_text(f_p4, fa_left, fa_top, COLORS._main_text);
    	var _txt0 = $"CCW: {_a0} deg";
    	var _txt1 = $"CW: {_a1} deg";
    	
    	var pd = ui(6);
    	var lh = line_get_height();
    	var tbw = max(string_width(_txt0), string_width(_txt1));
    	var tbh = lh * 2;
    	
    	var tbx = cx + ui(8);
    	var tby = cy + ui(8);
    	
    	if(_x1 > _x0 && _y1 > _y0) tby = cy - ui(8) - (tbh + pd*2);
    	if(_x1 < _x0 && _y1 < _y0) tby = cy - ui(8) - (tbh + pd*2);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby, tbw + pd*2, tbh + pd*2, c_white, .75);
    	draw_text_add(tbx + pd, tby - ui(1) + pd,      _txt0);
    	draw_text_add(tbx + pd, tby - ui(1) + pd + lh, _txt1);
    	
    	draw_set_text(f_p4, fa_center, fa_top, COLORS._main_text);
    	
    	var txt = $"{measure_x0}, {measure_y0}";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = _x0 - tbw/2;
    	var tby = _y0 + ui(8);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby, tbw, tbh, c_white, .75);
    	draw_text_add(tbx + tbw/2, tby - ui(1) + pd, txt);
    	
		if(measure_step == 3) {
			if(mouse_lpress(_focus)) {
				if(_hoverAnc != undefined) {
					measure_drag    = _hoverAnc;
					
					if(_hoverAnc == 0) {
				    	measure_drag_sx = measure_x0;
				    	measure_drag_sy = measure_y0;
				    	
					} else if(_hoverAnc == 1) {
				    	measure_drag_sx = measure_x1;
				    	measure_drag_sy = measure_y1;
				    	
					} else if(_hoverAnc == 2) {
				    	measure_drag_sx = measure_x2;
				    	measure_drag_sy = measure_y2;
				    	
					}
					
			    	measure_drag_mx = mx;
			    	measure_drag_my = my;
			    
				} else {
					measure_step = 0;
				}
			}
			
			if(measure_drag != undefined) {
				var vx = measure_drag_sx + (mx - measure_drag_mx) / canvas_s;
				var vy = measure_drag_sy + (my - measure_drag_my) / canvas_s;
				
				if(measure_drag == 1) {
					var _dirr = point_direction(measure_x0, measure_y0, vx, vy);
			    	var _diss = point_distance(measure_x0, measure_y0, vx, vy);
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
			    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
			    	
					measure_x1 = measure_x0 + lengthdir_x(_diss, _dirr);
					measure_y1 = measure_y0 + lengthdir_y(_diss, _dirr);
					
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x1 = round(measure_x1);
						measure_y1 = round(measure_y1);
			    	}
					
				} else if(measure_drag == 2) {
					var _dirr = point_direction(measure_x0, measure_y0, vx, vy);
			    	var _diss = point_distance(measure_x0, measure_y0, vx, vy);
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
			    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
			    	
					measure_x2 = measure_x0 + lengthdir_x(_diss, _dirr);
					measure_y2 = measure_y0 + lengthdir_y(_diss, _dirr);
					
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x2 = round(measure_x2);
						measure_y2 = round(measure_y2);
			    	}
					
				} else {
					measure_x0 = vx;
					measure_y0 = vy;
					
					setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x0 = round(measure_x0);
						measure_y0 = round(measure_y0);
			    	}
					
				}
				
				if(mouse_lrelease()) measure_drag = undefined;
			} 
		}
    }
    
    static measureRectangle = function() {
    	var _hover = pHOVER && mouse_on_preview == 1;
    	var _focus = pFOCUS && mouse_on_preview == 1;
    	
    	switch(measure_step) {
			case 0 :
				if(_hover && mouse_lpress(_focus)) {
					measure_step = 1;
					
			    	measure_x0   = canvas_mx;
			    	measure_y0   = canvas_my;
			    	
			    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
			    	if(key_mod_press(KCONTROL)) {
			    		measure_x0 = round(measure_x0);
						measure_y0 = round(measure_y0);
			    	}
			    	
			    	measure_x1   = measure_x0;
		    		measure_y1   = measure_y0;
				}
				break;
			
			case 1 : 
				measure_x1   = canvas_mx;
		    	measure_y1   = canvas_my;
		    	
		    	var _dirr = point_direction(measure_x0, measure_y0, measure_x1, measure_y1);
		    	var _diss = point_distance(measure_x0, measure_y0, measure_x1, measure_y1);
		    	
		    	setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ], [ Key(,MOD_KEY.shift), "Snap Angle" ]);
		    	if(key_mod_press(SHIFT)) _dirr = value_snap(_dirr, 45);
		    	
		    	measure_x1   = measure_x0 + lengthdir_x(_diss, _dirr);
		    	measure_y1   = measure_y0 + lengthdir_y(_diss, _dirr);
		    	
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x1 = round(measure_x1);
					measure_y1 = round(measure_y1);
		    	}
		    	
				if(mouse_lrelease()) 
					measure_step = 2;
				break;
		}
		
		if(measure_step == 0) return;
		
		var _x0 = canvas_x + measure_x0 * canvas_s;
		var _y0 = canvas_y + measure_y0 * canvas_s;
		var _x1 = canvas_x + measure_x1 * canvas_s;
		var _y1 = canvas_y + measure_y1 * canvas_s;
		
		var _hoverAnc = undefined;
		if(_hover) {
			if(distance_to_line(mx, my, _x0, _y0, _x1, _y1) < ui(6)) _hoverAnc = 4;
			
			if(point_in_circle(mx, my, _x0, _y0, ui(8))) _hoverAnc = 0;
			if(point_in_circle(mx, my, _x1, _y0, ui(8))) _hoverAnc = 1;
			if(point_in_circle(mx, my, _x0, _y1, ui(8))) _hoverAnc = 2;
			if(point_in_circle(mx, my, _x1, _y1, ui(8))) _hoverAnc = 3;
		}
		
		draw_set_color(c_black); draw_line_width(_x0, _y0, _x1, _y0, ui(4 + 1 * (_hoverAnc == 4)));
		draw_set_color(c_white); draw_line_width(_x0, _y0, _x1, _y0, ui(2 + 1 * (_hoverAnc == 4)));
		
		draw_set_color(c_black); draw_line_width(_x0, _y1, _x1, _y1, ui(4 + 1 * (_hoverAnc == 4)));
		draw_set_color(c_white); draw_line_width(_x0, _y1, _x1, _y1, ui(2 + 1 * (_hoverAnc == 4)));
		
		draw_set_color(c_black); draw_line_width(_x0, _y0, _x0, _y1, ui(4 + 1 * (_hoverAnc == 4)));
		draw_set_color(c_white); draw_line_width(_x0, _y0, _x0, _y1, ui(2 + 1 * (_hoverAnc == 4)));
		
		draw_set_color(c_black); draw_line_width(_x1, _y0, _x1, _y1, ui(4 + 1 * (_hoverAnc == 4)));
		draw_set_color(c_white); draw_line_width(_x1, _y0, _x1, _y1, ui(2 + 1 * (_hoverAnc == 4)));
		
		draw_anchor(_hoverAnc == 0, _x0, _y0, ui(8));
		draw_anchor(_hoverAnc == 1, _x1, _y0, ui(8));
		draw_anchor(_hoverAnc == 2, _x0, _y1, ui(8));
		draw_anchor(_hoverAnc == 3, _x1, _y1, ui(8));
		
		var _width  = abs(measure_x1 - measure_x0);
		var _height = abs(measure_y1 - measure_y0);
		var _area   = _width * _height;
		
    	draw_set_text(f_p4, fa_center, fa_center, COLORS._main_text);
    	
    	var pd  = ui(6);
    	var lh  = line_get_height();
    	
    	var txt = $"{_width} px";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = (_x0 + _x1) / 2;
    	var tby = max(_y0, _y1) + ui(8);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx - tbw / 2, tby, tbw, tbh, c_white, .75);
    	draw_text_add(tbx, tby + tbh / 2, txt);
    	
    	var txt = $"{_height} px";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = max(_x0, _x1) + ui(8);
    	var tby = (_y0 + _y1) / 2 + ui(8);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby - tbh / 2, tbw, tbh, c_white, .75);
    	draw_text_add(tbx + tbw / 2, tby, txt);
    	
    	var txt = $"{_area} px2";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = (_x0 + _x1) / 2;
    	var tby = (_y0 + _y1) / 2;
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx - tbw / 2, tby - tbh / 2, tbw, tbh, c_white, .75);
    	draw_text_add(tbx, tby, txt);
    	
    	draw_set_text(f_p4, fa_right, fa_bottom, COLORS._main_text);
    	
    	var txt = $"{min(measure_x0, measure_x1)}, {min(measure_y0, measure_y1)}";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = min(_x0, _x1) - ui(8);
    	var tby = min(_y0, _y1) - ui(8);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx-tbw, tby-tbh, tbw, tbh, c_white, .75);
    	draw_text_add(tbx - pd, tby - pd, txt);
    	
    	draw_set_text(f_p4, fa_left, fa_top, COLORS._main_text);
    	
    	var txt = $"{max(measure_x0, measure_x1)}, {max(measure_y0, measure_y1)}";
    	var tbw = string_width(txt) + pd*2;
    	var tbh = lh + pd*2;
    	
    	var tbx = max(_x0, _x1) + ui(8);
    	var tby = max(_y0, _y1) + ui(8);
    	
    	draw_sprite_stretched_ext(THEME.box_r2_clr, 0, tbx, tby, tbw, tbh, c_white, .75);
    	draw_text_add(tbx + pd, tby + pd, txt);
    	
		if(measure_step == 2) {
			if(mouse_lpress(_focus)) {
				if(_hoverAnc == 0) {
					measure_drag    = _hoverAnc;
			    	measure_drag_sx = measure_x0;
			    	measure_drag_sy = measure_y0;
			    	measure_drag_mx = mx;
			    	measure_drag_my = my;
			    	
				} else if(_hoverAnc == 1) {
					measure_drag    = _hoverAnc;
			    	measure_drag_sx = measure_x1;
			    	measure_drag_sy = measure_y0;
			    	measure_drag_mx = mx;
			    	measure_drag_my = my;
			    	
				} else if(_hoverAnc == 2) {
					measure_drag    = _hoverAnc;
			    	measure_drag_sx = measure_x0;
			    	measure_drag_sy = measure_y1;
			    	measure_drag_mx = mx;
			    	measure_drag_my = my;
			    	
				} else if(_hoverAnc == 3) {
					measure_drag    = _hoverAnc;
			    	measure_drag_sx = measure_x1;
			    	measure_drag_sy = measure_y1;
			    	measure_drag_mx = mx;
			    	measure_drag_my = my;
			    	
				} else measure_step = 0;
			}
			
			if(measure_drag == 0) {
				measure_x0 = measure_drag_sx + (mx - measure_drag_mx) / canvas_s;
				measure_y0 = measure_drag_sy + (my - measure_drag_my) / canvas_s;
				
				setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x0 = round(measure_x0);
					measure_y0 = round(measure_y0);
		    	}
				
				if(mouse_lrelease()) measure_drag = undefined;
				
			} else if(measure_drag == 1) {
				measure_x1 = measure_drag_sx + (mx - measure_drag_mx) / canvas_s;
				measure_y0 = measure_drag_sy + (my - measure_drag_my) / canvas_s;
				
				setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x1 = round(measure_x1);
					measure_y0 = round(measure_y0);
		    	}
				
				if(mouse_lrelease()) measure_drag = undefined;
				
			} else if(measure_drag == 2) {
				measure_x0 = measure_drag_sx + (mx - measure_drag_mx) / canvas_s;
				measure_y1 = measure_drag_sy + (my - measure_drag_my) / canvas_s;
				
				setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x0 = round(measure_x0);
					measure_y1 = round(measure_y1);
		    	}
				
				if(mouse_lrelease()) measure_drag = undefined;
				
			} else if(measure_drag == 3) {
				measure_x1 = measure_drag_sx + (mx - measure_drag_mx) / canvas_s;
				measure_y1 = measure_drag_sy + (my - measure_drag_my) / canvas_s;
				
				setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
		    	if(key_mod_press(KCONTROL)) {
		    		measure_x1 = round(measure_x1);
					measure_y1 = round(measure_y1);
		    	}
				
				if(mouse_lrelease()) measure_drag = undefined;
				
			} 
			
		}
    }
    
    static drawMeasure = function() {
    	switch(measure_tool_curr) {
    		case measure_tool_ruler :     measureRuler();     break;
			case measure_tool_angle :     measureAngle();     break;
			case measure_tool_rectangle : measureRectangle(); break;
    	}
    	
    	var _mx = canvas_mx;
		var _my = canvas_my;
		
		setHOTKEY("Measure", [ Key(,MOD_KEY.ctrl), "Round Position" ]);
		if(key_mod_press(KCONTROL)) {
			_mx = round(_mx);
			_my = round(_my);
		}
		
		_mx = canvas_x + _mx * canvas_s;
		_my = canvas_y + _my * canvas_s;

		BLEND_ADD
		draw_set_color(COLORS._main_icon);
		draw_set_alpha(.5);
		draw_line(_mx, 0, _mx, h);
		draw_line(0, _my, w, _my);
		draw_set_alpha(1);
		BLEND_NORMAL
    }
    
    static graphNavigator = function() {
    	if(!PROJECT.previewSetting.quick_nav) return;
    	
    	if(graph_nav) {
    		graph_nav_node = undefined;
    		
    		var curr = getNodePreview();
    		var ox = graph_nav_ox;// + (mx - graph_nav_x) / 2;
    		var oy = graph_nav_oy;// + (my - graph_nav_y) / 2;
    		
    		var _list = PANEL_GRAPH.getNodeList();
    		for( var i = 0, n = array_length(_list); i < n; i++ ) {
				var _n = _list[i];
				if(is(_n, Node_Collection_Inline)) continue;
			
				var nx = graph_nav_x + graph_nav_s * (_n.x - ox);
				var ny = graph_nav_y + graph_nav_s * (_n.y - oy);
				
				var nw = graph_nav_s * _n.w;
				var nh = graph_nav_s * _n.h;
				
				var dx = nx - nw / 2;
				var dy = ny - nh / 2;
				
				var cc = _n.getColor();
				var aa = _n.bg_spr_add;
				
				var hov = point_in_rectangle(mouse_mx, mouse_my, dx, dy, dx + nw, dy + nh);
				
				draw_sprite_stretched_ext(THEME.node_bg, 0, dx, dy, nw, nh, CDEF.main_dkblack, .5); 
				if(curr == _n)
				     draw_sprite_stretched_ext(THEME.node_bg, 1, dx, dy, nw, nh, COLORS._main_accent, 1);
				else draw_sprite_stretched_add(THEME.node_bg, 1, dx, dy, nw, nh, cc, aa + hov * .5);
				
				var _prev = _n.getGraphPreviewSurface();
				if(is_surface(_prev)) {
					var _pw = surface_get_width_safe(_prev);
					var _ph = surface_get_height_safe(_prev);
					var _ss = min((nw - ui(4)) / _pw, (nh - ui(4)) / _ph);
					
					draw_surface_ext_fixed(_prev, dx + nw/2 - _pw * _ss/2, dy + nh/2 - _ph * _ss/2, _ss, _ss, 0, c_white, .8 + .2 * hov);
				}
				
				if(hov) graph_nav_node = _n;
    		}
    		
    		if(graph_nav_node != undefined) {
    			if(mouse_lpress()) panelFocusNode(graph_nav_node);
    		}
    		
    		if(MOUSE_WHEEL > 0) graph_nav_s = clamp(graph_nav_s / .8, .1, 2);
    		if(MOUSE_WHEEL < 0) graph_nav_s = clamp(graph_nav_s * .8, .1, 2);
    		
    		if(keyboard_check_released(vk_alt))
    			graph_nav = false;
    			
    	} else if(pHOVER) {
    		setHOTKEY("Preview", [ Key(,MOD_KEY.shift | MOD_KEY.alt), "Graph Navigator" ]);
    		
    		if(key_mod_press(ALT) && key_mod_press(SHIFT)) {
	    		graph_nav   = true;
	    		graph_nav_x = mouse_mx;
	    		graph_nav_y = mouse_my;
	    		graph_nav_s = .5;
	    		
				graph_nav_node_ini = getNodePreview();
				graph_nav_graph_x0 =  infinity;
				graph_nav_graph_y0 =  infinity;
				graph_nav_graph_x1 = -infinity;
				graph_nav_graph_y1 = -infinity;
				
				var _list = PANEL_GRAPH.getNodeList();
				for( var i = 0, n = array_length(_list); i < n; i++ ) {
					var _n = _list[i];
					if(is(_n, Node_Collection_Inline)) continue;
					
					graph_nav_graph_x0 = min( graph_nav_graph_x0, _n.x        );
					graph_nav_graph_y0 = min( graph_nav_graph_y0, _n.y        );
					graph_nav_graph_x1 = max( graph_nav_graph_x1, _n.x + _n.w );
					graph_nav_graph_y1 = max( graph_nav_graph_y1, _n.y + _n.h );
				}
				
				if(array_empty(_list)) {
					graph_nav_ox = 0;
					graph_nav_oy = 0;
					
				} else {
					graph_nav_ox = (graph_nav_graph_x0 + graph_nav_graph_x1) / 2;
		    		graph_nav_oy = (graph_nav_graph_y0 + graph_nav_graph_y1) / 2;
				}
				
	    	}
    	
    	}
    }
    
    ////- DRAW MAIN
    
    static drawContent = function(panel) { // >>>>>>>>>>>>>>>>>>>>>>>>>>>>>> MAIN DRAW <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
    	if(__temp_preview != undefined) { 
    		drawTemp(); 
    		if(pHOVER && pFOCUS && mouse_lpress()) __temp_preview = undefined; 
    		return; 
    	}
    	
    	previewing_node = getNodePreview();
    	
		var pd = THEME_VALUE.panel_toolbar_padding;
    	 mouse_on_preview = pHOVER && point_in_rectangle(mx, my, 0, pd + toolbar_size, w, h - (toolbar_size + pd)) && _mouse_on_preview;
        _mouse_on_preview = true;
        
        if(do_fullView) fullView();
        do_fullView = false;
        
        if(previewing_node && previewing_node.is_3D) {
        	preview_lock = previewing_node.lock_3D;
        	d3_active    = preview_mode || preview_lock? previewing_node.is_3D : NODE_3D.none;
        	
        } else {
        	preview_lock = false;
        	d3_active    = preview_mode? NODE_3D.polygon : NODE_3D.none;
        }
        
        switch(PROJECT.previewSetting.bg_type) {
        	case 0 : 
        		var cc = PROJECT.previewSetting.bg_color;
        		if(cc == -1) cc = COLORS.panel_preview_bg;
        		draw_clear(cc); 
        		break;
        	
        	case 1 :
        		var cc = PROJECT.previewSetting.bg_color;
        		if(cc == -1) cc = COLORS.panel_preview_bg;
        		
        		var ch = PROJECT.previewSetting.bg_color_ch;
        		if(ch == -1) ch = COLORS.panel_preview_transparent;
        		
        		var _ts = max(canvas_s, .1);
        		draw_clear(cc);
        		draw_sprite_tiled_ext(s_transparent, 0, canvas_x, canvas_y, _ts, _ts, ch, 1);
        		break;
        		
        }
        
        draw_set_color(COLORS._main_icon_dark);
        draw_line_width(canvas_x, 0, canvas_x, h, ui(1));
        draw_line_width(0, canvas_y, w, canvas_y, ui(1));
        
        title = __txt("Preview");
        getPreviewData();
        
        ////- =Drawer
        
        if(previewing_node) {  
            if(d3_active) {
                dragCanvas3D();
                draw3D();
                
            } else {
                dragCanvas();
                drawNodePreview();
            }
            
        } else {
        	dragCanvas();
        	
        	draw_surface_ext_fixed(PROJECT.getOutputSurface(), canvas_x, canvas_y, canvas_s, canvas_s); 
        	draw_set_color(COLORS.panel_preview_surface_outline);
            draw_rectangle(canvas_x, canvas_y, canvas_x + DEF_SURF_W * canvas_s - 1, canvas_y + DEF_SURF_H * canvas_s - 1, true);
        }
        
        var inspect_node = PANEL_INSPECTOR.getInspecting();
        var toolNode     = (inspect_node && inspect_node.getToolNode)? inspect_node.getToolNode() : inspect_node; 
        
        drawViewController();
        drawInfo();
        
        canvas_mx = (mx - canvas_x) / canvas_s;
        canvas_my = (my - canvas_y) / canvas_s;
        if(!d3_active) {
        	drawSelection();
        	if(PROJECT.previewSetting.show_ruler) drawRuler();
        }
        
        ////- =Draw Node Overlay
        
        #region Toolbar checking
	    	var hori = PREFERENCES.panel_preview_toolbar_horizontal;
	    	var pd   = THEME_VALUE.panel_toolbar_padding;
	    	var mrg  = THEME_VALUE.panel_toolbar_merge;
	    	var aa   = d3_active? .8 : 1;
	    	
	    	var drawToolLeft  = toolNode && toolNode.showTool();
	    	var drawToolRight = toolNode && toolNode.rightTools != -1;
	    	
	    	if(measure_mode) drawToolLeft = true;
	    	
    		tool_side_draw_t = hori && (PROJECT.previewSetting.tool_always_l || drawToolLeft);
	        tool_side_draw_b = hori && (PROJECT.previewSetting.tool_always_r || drawToolRight);
	        
	        tool_side_draw_l = !hori && (PROJECT.previewSetting.tool_always_l || drawToolLeft);
	        tool_side_draw_r = !hori && (PROJECT.previewSetting.tool_always_r || drawToolRight);
	        
	        if(!tool_side_draw_t) topbar_height_t.goto(0);
	        if(!tool_side_draw_b) topbar_height_b.goto(0);
	        
	        if(!tool_side_draw_l) toolbar_content_l.goto(0);
	        if(!tool_side_draw_r) toolbar_content_r.goto(0);
        #endregion
        
        if(measure_mode) drawMeasure();
        
        if(PANEL_PREVIEW == self) {
        	if(toolNode && !measure_mode) {
				drawNodeActions(pFOCUS, toolNode);
				drawNodeToolOverlay(toolNode);
				drawNodeHotkey(toolNode);
				
				_tool_hovering = tool_hovering;
				 tool_hovering = noone;
        	}

        	if(mrg) {
	        	if(toolNode) {
		        	if(tool_side_draw_t) {
			        	var txx  = pd;
				        var tyy  = pd;
				        var tww  = w - pd * 2;
				        var thh  = toolbar_size * 2;
				        topbar_height_t.goto(thh);
				        
			        	if(mrg) draw_sprite_stretched_ext(THEME.tool_side, 2, txx, tyy, tww, thh, c_white, aa);
			        	if(point_in_rectangle(mx, my, txx, tyy, txx+tww, tyy+thh)) _mouse_on_preview = false;
		        	} 
		        	
		        	if(tool_side_draw_l) {
		        		var txx  = pd;
				        var tyy  = toolbar_size + pd * 2;
				        var tww  = toolbar_size;
				        var thh  = h - toolbar_size * 2 - pd * 4;
				        
				        if(mrg) draw_sprite_stretched_ext(THEME.tool_side, 0, txx, tyy, tww, thh, c_white, aa);
				        if(point_in_rectangle(mx, my, txx, tyy, txx+tww, tyy+thh)) _mouse_on_preview = false;
		        	}
			        	
		        	if(tool_side_draw_b) {
			        	var txx = pd;
				        var tyy = h - pd;
				        var tww = w - pd * 2;
				        var thh = toolbar_size + toolbar_size;
				        topbar_height_b.goto(thh);
				        
			        	if(mrg) draw_sprite_stretched_ext(THEME.tool_side, 3, txx, tyy - thh, tww, thh, c_white, aa);
			        	if(point_in_rectangle(mx, my, txx, tyy-thh, txx+tww, tyy)) _mouse_on_preview = false;
			        } 
			        
			        if(tool_side_draw_r) {
				        var txx = w + 1 - toolbar_size - pd;
				        var tyy = toolbar_size + pd * 2;
				        var tww = toolbar_size;
				        var thh = h - toolbar_size - pd * 2;
				        
			        	if(mrg) draw_sprite_stretched_ext(THEME.tool_side, 1, txx, tyy, tww, thh, c_white, aa);
			        	if(point_in_rectangle(mx, my, txx, tyy, txx+tww, tyy+thh)) _mouse_on_preview = false;
			        }
		        
	        	}
	        	
        	} else {
        		if(hori) {
		        	var txx  = pd;
			        var tyy  = pd;
			        var tww  = w - pd * 2;
			        var thh  = toolbar_size * 2;
			        
			        if(tool_side_draw_t) topbar_height_t.goto(thh);
			        if(topbar_height_t.value > ui(2)) {
			        	draw_sprite_stretched_ext(THEME.tool_side, 2, txx, tyy, tww, topbar_height_t.value, c_white, aa);
        				if(point_in_rectangle(mx, my, txx, tyy, txx+tww, tyy+topbar_height_t.value)) _mouse_on_preview = false;
			        }
        			
        			var txx = pd;
			        var tyy = h - pd;
			        var tww = w - pd * 2;
			        var thh = toolbar_size + toolbar_size;
			        
			        if(tool_side_draw_b) topbar_height_b.goto(thh);
			        if(topbar_height_b.value > ui(2)) {
			        	draw_sprite_stretched_ext(THEME.tool_side, 3, txx, tyy - topbar_height_b.value, tww, topbar_height_b.value, c_white, aa);
			        	if(point_in_rectangle(mx, my, txx, tyy-topbar_height_b.value, txx+tww, tyy)) _mouse_on_preview = false;
			        }
			        
        		} else {
	        		var txx  = pd;
			        var tyy  = toolbar_size + pd * 2;
			        var tww  = toolbar_size;
			        var thh  = h - toolbar_size * 2 - pd * 4;
			        
			        if(toolbar_content_l.value > ui(2)) {
			        	draw_sprite_stretched_ext(THEME.tool_side, 0, txx, tyy, tww, toolbar_content_l.value, c_white, aa);
			        	if(point_in_rectangle(mx, my, txx, tyy, txx+tww, tyy+toolbar_content_l.value)) _mouse_on_preview = false;
			        }
			        
			        var txx = w + 1 - toolbar_size - pd;
			        var tyy = toolbar_size + pd * 2;
			        var tww = toolbar_size;
			        var thh = h - toolbar_size - pd * 2;
			        
			        if(toolbar_content_r.value > ui(2)) {
			        	draw_sprite_stretched_ext(THEME.tool_side, 0, txx, tyy, tww, toolbar_content_r.value, c_white, aa);
			        	if(point_in_rectangle(mx, my, txx, tyy, txx+tww, tyy+toolbar_content_r.value)) _mouse_on_preview = false;
			        }
        		}
        	}
        	
        	if(tool_side_draw_l || tool_side_draw_t) { 
		        var bs  = ui(16);
		        var pd  = THEME_VALUE.panel_toolbar_padding;
		        var txx = pd;
        		var tyy = pd + toolbar_size;
		        
		        if(tool_side_draw_t) {
		        	var xx = txx + tool_y;
		        	var yy = tyy + toolbar_size / 2;
		        	
		        	var bx = xx + ui(8);
			        var by = yy - bs / 2;
			        
		        } else {
		        	var xx = txx + toolbar_size / 2;
			        var yy = tyy + tool_y + pd;	
			        
			        var bx = xx - bs / 2;
			        var by = yy + ui(8);
		        }
		        
		        var bi = PROJECT.previewSetting.tool_always_l;
		        var bc = bi? COLORS._main_accent : COLORS._main_icon;
		        if(buttonInstant_Pad(THEME.button_hide, bx, by, bs, bs, [mx, my], pHOVER, pFOCUS, "", THEME.pin, bi, bc) == 2)
		        	PROJECT.previewSetting.tool_always_l = !PROJECT.previewSetting.tool_always_l;
        	}
        	
        	if(tool_side_draw_r || tool_side_draw_b) { 
        		var bs  = ui(16);
		        var pd  = THEME_VALUE.panel_toolbar_padding;
		        
		        if(tool_side_draw_b) {
		        	var txx = pd;
			        var tyy = h - pd - toolbar_size - toolbar_size;
			        
		        	var xx = txx + tool_y;
		        	var yy = tyy + toolbar_size / 2;
		        	
		        	var bx = xx + ui(8);
			        var by = yy - bs / 2;
			        
		        } else {
		        	var txx = w + 1 - toolbar_size - pd;
			        var tyy = pd + toolbar_size + pd;
			        
		        	var xx = txx + toolbar_size / 2;
			        var yy = tyy + tool_y + pd;	
			        
			        var bx = xx - bs / 2;
			        var by = yy + ui(8);
		        }
		        
		        var bi = PROJECT.previewSetting.tool_always_r;
		        var bc = bi? COLORS._main_accent : COLORS._main_icon;
		        if(buttonInstant_Pad(THEME.button_hide, bx, by, bs, bs, [mx, my], pHOVER, pFOCUS, "", THEME.pin, bi, bc) == 2)
		        	PROJECT.previewSetting.tool_always_r = !PROJECT.previewSetting.tool_always_r;
        	}
        	
        	if(measure_mode) {
        		drawToolsMeasure();
        		
        	} else if(toolNode) {
				drawToolsLeft(toolNode);
				drawToolsRight(toolNode);
            }
            
            if(!is(toolNode, Node)) { // no node selectied
            	mouse_on_content = true;
            	if(tool_current != noone) {
	                var _tobj = tool_current.getToolObject();
	        		if(has(_tobj, "disable")) _tobj.disable();
	                tool_current = noone;
            	}
	        	
                drawAllNodeGizmo(pFOCUS);
                if(PROJECT.previewSetting.show_ruler && !d3_active) drawRuler();
            }
        }
        
        ////- =Draw Overlay
        
        drawNodeGrid();
        
        if(d3_active == NODE_3D.none) drawSplitView();
        drawDataArray();
        drawTopbar(toolNode);
        drawToolBar(toolNode);
        
        if(hk_editing != noone) { 
			if(key_press(vk_enter)) hk_editing = noone;
			else hotkey_editing(hk_editing);
			if(key_press(vk_escape)) hk_editing = noone;
		}
		
        if(d3_active == NODE_3D.none) drawMinimap();
        drawActionTooltip();
        
        ////////////////////////////////// Actions //////////////////////////////////
        
        if(mouse_on_preview && mouse_rpress(pFOCUS) && !key_mod_press(SHIFT))
            menuCall("preview_context_menu", menuItems_gen("preview_context_menu"), 0, 0, fa_left, getNodePreview());
        
        if(pFOCUS && keyboard_check_pressed(vk_escape))
        	clearTool(true);
        
        ////////////////////////////////// File drop //////////////////////////////////
        
        if(pHOVER) {
            var _node = getNodePreview();
            
            if(_node && _node.dropPath != noone) {
                
                if(DRAGGING && DRAGGING.type == "Asset") {
                    draw_sprite_stretched_ext(THEME.ui_panel_selection, 0, 8, 8, w - 16, h - 16, COLORS._main_value_positive, 1);
                    
                    if(mouse_lrelease())
                        _node.dropPath(DRAGGING.data.path);
                }
                
                if(FILE_IS_DROPPING) 
                    draw_sprite_stretched_ext(THEME.ui_panel_selection, 0, 8, 8, w - 16, h - 16, COLORS._main_value_positive, 1);
                    
                if(FILE_DROPPED && !array_empty(FILE_DROPPING)) 
                    _node.dropPath(FILE_DROPPING[0]);
            }
        }
        
    }
    
    static drawGUI = function() {
    	graphNavigator();
    }
    
    ////- ACTION
    
    static blendAtSelection = function() {
    	if(!selection_active) return;
    	
    	var node  = getNodePreview();
    	var surf  = getNodePreviewSurface();
    	if(!node || !is_just_surface(surf)) return;
    	if(node.preview_channel < 0) return;
    	
    	var sel_x = selection_x0;
    	var sel_y = selection_y0;
    	var sel_w = selection_x1 - selection_x0;
    	var sel_h = selection_y1 - selection_y0;
    	
    	var bx = node.x + node.w + 32;
    	var by = node.y;
    	
    	var sx = node.x;
    	var sy = node.y + node.h + 32;
    	
    	var ori_w = surface_get_width(surf);
    	var ori_h = surface_get_height(surf);
    	
    	var pos_x = (sel_x + sel_w / 2) / ori_w;
    	var pos_y = (sel_y + sel_h / 2) / ori_h;
    	
    	var _blend = nodeBuild("Node_Blend", bx, by); 
    	    _blend.skipDefault();
    	    
    	var _solid = nodeBuild("Node_Solid", sx, sy); 
    	    _solid.skipDefault();
    	
    	_blend.inputs[0].setFrom(node.outputs[node.preview_channel]);
    	_blend.inputs[1].setFrom(_solid.outputs[0]);
    	
    	_solid.inputs[0].setAttribute("use_project_dimension", 0);
    	_solid.inputs[0].setValue([sel_w, sel_h]);
    	
    	_blend.inputs[14].setValue([pos_x, pos_y]);
    }
    
    static copyCurrentFrame = function() {
        var prevS = getNodePreviewSurface();
        if(!is_surface(prevS)) return;
        
    	if(selection_active) {
        	var x0 = selection_x0;
        	var y0 = selection_y0;
        	var x1 = selection_x1;
        	var y1 = selection_y1;
        	
        	var ww = x1 - x0;
        	var hh = y1 - y0;
        	var _s = surface_create(ww, hh);
        	surface_set_shader(_s);
        	draw_surface(prevS, -x0, -y0);
        	surface_reset_shader();
        	
        	clipboard_set_surface(_s);
        	surface_free(_s);
        	
        } else 
        	clipboard_set_surface(prevS);
    }
    
    static saveCurrentFrameToFocus = function() {
        var prevS = getNodePreviewSurface();
        if(!is_surface(prevS))     return;
        if(!is_struct(PANEL_FILE)) return;
        
        var _fileO = PANEL_FILE.file_focus;
        if(_fileO == noone) return;
        
        var path = _fileO.path;
        if(path == "") return;
        
        if(filename_ext(path) != ".png") path += ".png";
        
        surface_save_safe(prevS, path);
        _fileO.refreshThumbnail();
    }
    
    static saveCurrentFrameProject = function(_max_size = undefined, _path = undefined) {
    	var prevS = getNodePreviewSurface();
        if(!is_surface(prevS)) return;
        
        var path = _path ?? PROJECT.path; 
        if(!file_exists_empty(path)) { noti_warning("Save the project first."); return; }
        path = filename_ext_verify(path, ".png");
        
        if(_max_size == undefined) {
        	surface_save_safe(prevS, path);
        	return;
        }
        
        var _sw = surface_get_width_safe(prevS);
        var _sh = surface_get_height_safe(prevS);
        var _ss = max(1, min(_max_size / _sw, _max_size / _sh));
        
        var _surf = surface_create(_ss * _sw, _ss * _sh);
        surface_set_shader(_surf, sh_sample, true, BLEND.over);
        	draw_surface_ext(prevS, 0, 0, _ss, _ss, 0, c_white, 1);
        surface_reset_shader();
        
        surface_save_safe(_surf, path);
        surface_free(_surf);
    }
    
    static saveCurrentFrame = function() {
        __prevS   = getNodePreviewSurface();
        var _node = getNodePreview();
        if(_node == noone || !is_surface(__prevS)) return;
        
        var fname = filename_name_only(PROJECT.path);
        get_save_filename_compat("image|*.png;*.jpg", fname, "Save surface as", undefined, function(_path) /*=>*/ {
	        if(_path == "") return;
        	
	        _path = filename_ext_verify(_path, ".png");
	        surface_save_safe(__prevS, _path);
        }); 
        
    }
    
    static saveAllCurrentFrames = function() {
        var _node = getNodePreview();
        if(_node == noone) return;
        
        var fname = filename_name_only(PROJECT.path);
        get_save_filename_compat("image|*.png;*.jpg", fname, "Save surfaces as", undefined, function(_path) /*=>*/ {
        	if(_path == "") return;
        	
	        var ext  = ".png";
	        var name = string_replace_all(_path, ext, "");
	        var ind  = 0;
	        
	        var pseq = getNodePreviewSequence();
	        for(var i = 0; i < array_length(pseq); i++) {
	            var prev  = pseq[i];
	            if(!is_surface(prev)) continue;
	            
	            surface_save_safe(prev, $"{name}{ind}{ext}");
	            ind++;
	        }
        }); 
        
    }
    
    static callAddDialog = function() {
    	var  ctx = PANEL_GRAPH.getCurrentContext();
    	var _dia = dialogCall(o_dialog_add_node, mouse_mx + 8, mouse_my + 8, { context: ctx });
    	if(_dia) _dia.buildCallback = function(n) /*=>*/ {return addNodeCallback(n)};
    }
    
    static addNodeCallback = function(_node) {
    	if(!is(_node, Node)) return;
    	
    	var _baseNode = getNodePreview();
    	setNodePreview(_node);
    	
    	if(!is(_baseNode, Node)) return;
    	var _currOutp = _baseNode.getOutput();
    	
    	if(is(_baseNode, Node_Composite)) {
			var _outp = _node.getOutput();
    		if(_outp && _outp.type == VALUE_TYPE.surface) {
	    		_node.x = _baseNode.x - 32 - _node.w;
	    		_baseNode.addInput(_outp);
	    		_baseNode.dynamic_input_inspecting = _baseNode.getInputAmount() - 1;
	    		setNodePreview(_baseNode);
    		}
    		
    	} else if(_currOutp && _currOutp.type == VALUE_TYPE.surface) {
    		var _addInp = _node.getInput();
    		if(_addInp && _addInp.type == VALUE_TYPE.surface)
    			_addInp.setFrom(_currOutp);
    		
    		panelFocusNode(_node);
    	}
    	
    }
    
    static snapX = function(v) {
    	var _snx = 0;
    	     if(key_mod_press(KCONTROL))      _snx = PROJECT.previewGrid.show? PROJECT.previewGrid.size[0] : 1;
        else if(PROJECT.previewGrid.snap) _snx = PROJECT.previewGrid.size[0];
    	v = value_snap(v, _snx);
        
        if(!PROJECT.previewSetting.show_ruler) 
        	return v;
        
    	var r = PROJECT.previewRuler;
    	for( var i = 0, n = array_length(r); i < n; i++ ) {
    		var _r = r[i];
    		if(_r[0] == 1 && abs(v - _r[1]) < 8 / canvas_s) v = _r[1];
    	}
        
        return v;
    }
    
    static snapY = function(v) {
        var _sny = 0;
    	     if(key_mod_press(KCONTROL))      _sny = PROJECT.previewGrid.show? PROJECT.previewGrid.size[1] : 1;
        else if(PROJECT.previewGrid.snap) _sny = PROJECT.previewGrid.size[1];
        v = value_snap(v, _sny);
        
        if(!PROJECT.previewSetting.show_ruler) 
        	return v;
    	
    	var r = PROJECT.previewRuler;
    	for( var i = 0, n = array_length(r); i < n; i++ ) {
    		var _r = r[i];
    		if(_r[0] == 0 && abs(v - _r[1]) < 8 / canvas_s) v = _r[1];
    	}
        
        return v;
    }
    
    ////- Serialize
    
    static serialize   = function() { 
        return { 
            name:          instanceof(self), 
            preview_node : [ node_get_id(preview_node[0]), node_get_id(preview_node[1]) ],
            
            canvas_x,
            canvas_y,
            canvas_s,
            
            locked,
        }; 
    }
    
    static deserialize = function(data) { 
        if(has(data, "preview_node"))
            preview_node = [ node_from_id(data.preview_node[0]), node_from_id(data.preview_node[1]) ];
        
        canvas_x = struct_try_get(data, "canvas_x", canvas_x);
        canvas_y = struct_try_get(data, "canvas_y", canvas_y);
        canvas_s = struct_try_get(data, "canvas_s", canvas_s);
        
        locked   = struct_try_get(data, "locked", locked);
        
        fullView();
        return self; 
    }
    
}