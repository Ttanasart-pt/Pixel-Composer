#region ___function registers
    function global_fullscreen()        { CALL("fullscreen");        winMan_setFullscreen(!window_is_fullscreen);                                        }
    function global_project_close()     { CALL("close_project");     PANEL_GRAPH.close();                                                                }
    function global_project_close_all() { CALL("close_project_all"); for( var i = array_length(PROJECTS) - 1; i >= 0; i-- ) closeProject(PROJECTS[i]);   }
    function global_theme_reload()      { CALL("reload_theme");      loadGraphic(PREFERENCES.theme); refreshPanel();                                       }
    
    function global_render_all()        { CALL("render_all");        RenderAllReorder();                     }
    function global_render_all_force()  { CALL("render_all_force");  PROJECT.purgeAll(); RenderAllReorder(); }
    function global_export_all()        { 
        for (var i = 0, n = array_length(PROJECT.allNodes); i < n; i++) {
            var node = PROJECT.allNodes[i];
            if(!node.active || !is(node, Node_Export)) continue;
            node.doExport();
        }
    }
    function global_clear_cache_all()   {
        for (var i = 0, n = array_length(PROJECT.allNodes); i < n; i++) {
            var node = PROJECT.allNodes[i];
            if(!node.active) continue;
            
            node.clearCache();
        }
    }
    
    function __fnInit_Global() {
    	var n = MOD_KEY.none;
    	var c = MOD_KEY_CTRL;
    	var s = MOD_KEY.shift;
    	var a = MOD_KEY.alt;
    	
        registerFunction("", "New file", "N", c, NEW ).setMenu("new_file", THEME.new_file)
        
        if(!DEMO) {
            registerFunction("", "Save",            "S",    c,   SAVE      ).setMenu("save",           THEME.save)
            	.setDesc("Save current project. Call file selector dialog if a project is not saved before.")
                .setArg([])
                
            registerFunction("", "Save As",         "S",    c|s, SAVE_AS   ).setMenu("save_as",        THEME.save)
            	.setDesc("Save current project to a new location using file selector dialog.")
                .setArg([])
                
            registerFunction("", "Save At",         "",     n,   SAVE_AT   ).setMenu("save_at",        THEME.save)
                .setDesc("Save project to a set location.")
                .setArg([ ARG("project", function() /*=>*/ {return PROJECT}, true), ARG("path", "") ])
            
            registerFunction("", "Save All",         "S",   c|a, SAVE_ALL  ).setMenu("save_all",       THEME.icon_save_all)
            	.setDesc("Save all opening projects.")
                .setArg([])
                
            registerFunction("", "Open",             "O",   c,   LOAD      ).setMenu("open",           THEME.noti_icon_file_load)
            	.setDesc("Open project using file selector dialog.")
                .setArg([])
                
            registerFunction("", "Open in Safe Mode", "",   n,   LOAD_SAFE ).setMenu("open_safe",      THEME.noti_icon_file_load)
            	.setDesc("Open project in safe mode.")
                .setArg([])
            
            registerFunction("", "Open At",         "",     n,   LOAD_AT   ).setMenu("open_at",        THEME.noti_icon_file_load)
            	.setDesc("Open project at a set location.")
                .setArg([ ARG("path", ""), ARG("readonly", false), ARG("override", false) ])
            
            registerFunction("", "Append",          "",     n,   APPEND    ).setMenu("append",         )
            	.setDesc("Load project content to the current project.")
                .setArg([ ARG("path", ""), ARG("context", function() /*=>*/ {return PANEL_GRAPH.getCurrentContext()}, true) ])
            
            registerFunction("", "Recent Files",    "R",    c|s, function(_dat) /*=>*/ { 
            		if(ds_list_empty(RECENT_FILES)) return undefined;
            	
                    var amo = min(10, ds_list_size(RECENT_FILES));
                    var arr = array_create(amo);
                    var tip = array_create(amo);
                    
                    for(var i = 0; i < amo; i++)  {
                        var _rec = RECENT_FILES[| i];
                        var _thm = project_get_thumbnail_surface(_rec);
                        
                        arr[i] = menuItem(_rec, function(_d) /*=>*/ {return LOAD_PATH(_d)}, noone, noone, noone, _rec);
                        tip[i] = [ _thm, VALUE_TYPE.surface ];
                    }
                    
                    var _smenu = submenuCall(_dat, arr, "recent_files");
                    if(_smenu) _smenu.setTooltip(tip);
                    return _smenu;
                    
                }).setMenu("recent_files",, true);
                
            registerFunction("", "Import Project .zip",  "", n, __IMPORT_ZIP    ).setMenuAlt( "Compressed Archive (zip)", "import_zip"  )
            	.setDesc("Import project saved as .zip format.")
                .setArg([])
                
            registerFunction("", "Export Project .zip",  "", n, __EXPORT_ZIP    ).setMenuAlt( "Compressed Archive (zip)", "export_zip"  )
            	.setDesc("Export project as .zip format (containing embeded assets.)")
                .setArg([])
                
            registerFunction("", "Export Project .json", "", n, __EXPORT_JSON   ).setMenuAlt( "JSON Struct (json)",       "export_json" )
            	
            if(TESTING) {
            	registerFunction("", "Export Showcase Package",    "", n, __EXPORT_SHOWCASE          ).setMenuAlt( "Folder", "export_folder" )
            	registerFunction("", "Create Node Usage Repo",     "", n, Node_Usage_Repo_Create     ).setMenu( "create_node_repo" )
            }
            
            registerFunction("", "Import",          "",     n, function(_dat) /*=>*/ {return submenuCall(_dat, [ MENU_ITEMS.import_zip ])} ).setMenu("import_menu",, true);
            registerFunction("", "Export",          "",     n, function(_dat) /*=>*/ {return submenuCall(_dat, [ 
                MENU_ITEMS.export_zip,
                MENU_ITEMS.export_json,
            ])} ).setMenu("export_menu",, true);
        }
        
        registerFunction("", "Undo",                "Z",    c,   UNDO     ).setHold().setMenu("undo", THEME.undo )
        registerFunction("", "Redo",                "Z",    c|s, REDO     ).setHold().setMenu("redo", THEME.redo )
        
        registerFunction("", "Full Panel",          vk_f9,  n,   set_focus_fullscreen     ).setMenu("full_panel"      )
        registerFunction("", "Lock Panel",          "",     n,   function() /*=>*/ { PREFERENCES.panel_lock = !PREFERENCES.panel_lock; PREF_SAVE(); } )
        	.setMenu("lock_panel").setToggle(function() /*=>*/ {return PREFERENCES.panel_lock})
        	
        registerFunction("", "Reset Layout",        vk_f10, c,   refreshPanel             ).setMenu("reset_layout"    )
        
        registerFunction("", "Fullscreen",          vk_f11, n,   global_fullscreen        ).setMenu("fullscreen"      )
        registerFunction("", "Render All",          vk_f5,  n,   global_render_all        ).setMenu("render_all",       [ THEME.sequence_control, 1 ])
        registerFunction("", "Force Render All",    vk_f5,  s,   global_render_all_force  ).setMenu("render_all_force", [ THEME.sequence_control, 1 ])
        registerFunction("", "Export All",          vk_f6,  n,   global_export_all        ).setMenu("export_all",   THEME.play_all )
        registerFunction("", "Clear All Cache",     vk_f7,  n,   global_clear_cache_all   ).setMenu("clear_cache_all", THEME.cache )
        
        if(MAC) {
        	registerFunction("", "Close File",          "W",    c,   global_project_close     ).setMenu("close_file"      )
	        registerFunction("", "Close All Files",     "W",    c|s, global_project_close_all ).setMenu("close_all_files" )
	        registerFunction("", "Close Program",       "W",    c,   window_close             ).setMenu("close_software", THEME.window_exit_icon )
	        registerFunction("", "Close Project",       "",     n,   closeProject             ).setMenu("close_project"   ).setArg([ ARG("project", function() /*=>*/ {return PROJECT}, true) ])
	        
        } else {
	        registerFunction("", "Close File",          "W",    c,   global_project_close     ).setMenu("close_file"      )
	        registerFunction("", "Close All Files",     "W",    c|s, global_project_close_all ).setMenu("close_all_files" )
	        registerFunction("", "Close Program",       vk_f4,  a,   window_close             ).setMenu("close_software", THEME.window_exit_icon )
	        registerFunction("", "Close Project",       "",     n,   closeProject             ).setMenu("close_project"   ).setArg([ ARG("project", function() /*=>*/ {return PROJECT}, true) ])
        }
            
        registerFunction("", "Reload Theme",        vk_f10, c|s, global_theme_reload        ).setMenu("reload_theme")
        
        registerFunction("", "Addons",              "",     n, function(_dat) /*=>*/ {
            var arr = [ MENU_ITEMS.addons, -1 ];
            
            for( var i = 0, n = array_length(ADDONS); i < n; i++ ) {
            	var _menu = menuItem(ADDONS[i].name, function(d) /*=>*/ {return d.trigger(true)})
            					.setParam(ADDONS[i])
            					.setToggle(function(m) /*=>*/ {return m.params.activated});
            	
            	array_push(arr, _menu);
            }
            
            return submenuCall(_dat, arr);
        }).setMenu("addon_menu", THEME.addon_icon, true)
        
        registerFunction("", "Toggle Recording",   "R",     s|a, toggleRecording ).setMenu("toggle_recording")
    }
#endregion

#region ___global
    enum WINDOW_ACTION {
        Exit,
        Minimize, 
        Maximize,
        Fullscreen,
    }
#endregion

function Panel_Menu() : PanelContent() constructor {
    title     = __txt("Menu");
    auto_pin  = true;
	min_h     = ui(8);
    
    noti_flash        = 0;
    noti_flash_color  = COLORS._main_accent;
    noti_icon         = noone;
    noti_icon_show    = 0;
    noti_icon_time    = 0;
    
    new_version       = false;
    vertical_break    = ui(240);
    version_name_copy = 0;
    
    var _right = PREFERENCES.panel_menu_right_control;
    if(_right) action_buttons = [ WINDOW_ACTION.Exit, WINDOW_ACTION.Maximize, WINDOW_ACTION.Minimize, WINDOW_ACTION.Fullscreen ];
    else       action_buttons = [ WINDOW_ACTION.Exit, WINDOW_ACTION.Minimize, WINDOW_ACTION.Maximize, WINDOW_ACTION.Fullscreen ];
    
    #region ++++++++ Menu Items ++++++++
        menu_file_content = [
            "preference",
            "splash_screen",
            "command_palette",
            -1,
            "addon_menu",
            -1,
            "fullscreen",
            "close_file",
            "close_all_files",
            "close_software",
        ]; 
        
        if(MAC) array_remove(menu_file_content, "fullscreen");
        
        global.menuItems_main_file = menu_file_content;
        if(!DEMO) {
            global.menuItems_main_file = array_append([
                "new_file",
                "open",
                "open_safe",
                -1,
                
                "save",
                "save_as",
                "save_all",
                "recent_files",
                
                "autosave_folder",
                "import_menu",
                "export_menu",
                -1,
            ], menu_file_content);
        }
        menu_file = [ __txt("File"), "main_file" ];
        
        global.menuItems_main_edit      = [
            "undo",
            "redo",
            "history",
        ]; menu_edit      = [ __txt("Edit"),      "main_edit"      ];
        global.menuItems_main_preview   = [
            "preview_focus_content", 
            "preview_toggle_reset_view",
            "preview_view_control_toggle",
            -1,
            "preview_tiling_settings",
            "preview_split_view_settings",
            "preview_group_preview_bg",
            -1,
            "preview_copy_current_frame",
            "preview_save_current_frame", 
            "preview_save_all_current_frames", 
            -1,
            "preview_view_settings",
            "preview_grid_settings",
            "preview_snap_settings",
            "preview_3D_settings",
            "preview_3D_SDF_settings", 
            "preview_onion_settings",
        ]; menu_preview   = [ __txt("Preview"),   "main_preview"   ];
        global.menuItems_main_graph     = [
            "graph_add_node",
            "graph_replace_node",
            -1,
            "graph_duplicate",
            "graph_instance",
            "graph_copy",
            "graph_paste",
            -1,
            "graph_snap_nodes",
            "graph_auto_align",
            "graph_auto_organize_all",
            "graph_auto_organize",
            -1,
            "graph_focus_content",
            "graph_view_control_toggle",
            "graph_topbar_toggle",
            -1,
            "graph_export_image",
            -1,
            "graph_view_settings",
            "graph_grid_settings",
            "graph_connection_settings",
        ]; menu_graph     = [ __txt("Graph"),     "main_graph"     ];
        global.menuItems_main_animation = [
            "play_pause",
            "resume_pause",
            "first_frame",
            "last_frame",
            "previous_frame",
            "next_frame",
            "previous_keyframe",
            "next_keyframe",
            -1,
            "animation_quantize",
            "animation_stagger",
            "animation_repeat",
            "animation_distribute",
            "animation_reverse",
            "animation_envelope",
            -1,
            "animation_set_range_start",
            "animation_set_range_end",
            "animation_reset_range",
            -1,
            "animation_settings",
            "animation_scaler",
        ]; menu_animation = [ __txt("Animation"), "main_animation" ];
        global.menuItems_main_rendering = [
            "render_all",
            "render_all_force",
            "export_all",
            -1,
            "clear_cache_all",
        ]; menu_rendering = [ __txt("Rendering"), "main_rendering" ];
        
        menu_panels  = [ __txt("Panels"), [
            MENU_ITEMS.lock_panel,
            MENU_ITEMS.full_panel,
            MENU_ITEMS.reset_layout,
            menuItemShelf(__txt("Workspace"), function(_dat) /*=>*/ { 
		        var lay = [];
		        var f = file_find_first(DIRECTORY + "layouts/*", 0);
		        while(f != "") {
		        	var fname = filename_name_only(f);
		        	if(!string_starts_with(fname, "__") && filename_ext(f) == ".json")
		            	array_push(lay, fname);
		            f = file_find_next();
		        } file_find_close();
		            
                var arr = [];
                array_push(arr, menuItem(__txt("panel_menu_save_layout", "Save layout"), function() /*=>*/ {
                    var dia = dialogCall(o_dialog_file_name, mouse_mx + ui(8), mouse_my + ui(8));
                    if(dia) {
	                    dia.name = PREFERENCES.panel_layout_file;
	                    dia.onModify = function(name) /*=>*/ { 
	                        var cont = panelSerialize();
	                        json_save_struct(DIRECTORY + "layouts/" + name + ".json", cont);
	                    };
                    }
                }));
                
                array_push(arr, MENU_ITEMS.reset_layout);
                array_push(arr, -1);
                
                for(var i = 0; i < array_length(lay); i++)  {
                    array_push(arr, menuItem(lay[i], 
                        function(_dat) /*=>*/ { PREFERENCES.panel_layout_file = _dat.path; PREF_SAVE(); setPanel(); }, noone, noone, 
                        function(item) /*=>*/ {return item.name == PREFERENCES.panel_layout_file},
                        { path: lay[i] }));
                }
                
                return submenuCall(_dat, arr);
            }),
            menuItemShelf(__txt("New Floating Workspace"), function(_dat) /*=>*/ { 
		        var lay = [];
		        var f = file_find_first(DIRECTORY + "layouts/*", 0);
		        while(f != "") {
		            var fname = filename_name_only(f);
		        	if(!string_starts_with(fname, "__") && filename_ext(f) == ".json")
		            	array_push(lay, fname);
		            f = file_find_next();
		        } file_find_close();
		            
                var arr = [];
                for(var i = 0; i < array_length(lay); i++)  {
                    array_push(arr, menuItem(lay[i], 
                        function(_dat) /*=>*/ { 
                        	var _layout = json_load_struct($"{DIRECTORY}layouts/{_dat.path}.json");
                        	var _pdata  = _layout[$ "panel"];
                        	if(!is_struct(_pdata)) return;
                        	
                        	var _panel  = dialogPanelCall(_pdata);
                        	if(_panel) _panel.title_height = 0;
                        	
                        }, noone, noone, noone,
                        { path: lay[i] }));
                }
                
                return submenuCall(_dat, arr);
            }),
            -1,
            
            MENU_ITEMS.animation_panel,
            MENU_ITEMS.collections_panel,
            
            menuItemShelf(__txt("Color"), function(_dat) /*=>*/ {return submenuCall(_dat, [
                MENU_ITEMS.color_panel,
                MENU_ITEMS.palettes_panel,
                MENU_ITEMS.gradients_panel,
                -1,
                MENU_ITEMS.palettes_mixer_panel,
            ])}),
            
            MENU_ITEMS.file_explorer_panel,
            MENU_ITEMS.globalvar_panel,
            MENU_ITEMS.graph_panel,
            MENU_ITEMS.inspector_panel,
            
            menuItemShelf(__txt("Nodes"), function(_dat) /*=>*/ {return submenuCall(_dat, [
                MENU_ITEMS.align_panel,
                MENU_ITEMS.nodes_panel,
                MENU_ITEMS.randomizer_panel,
                MENU_ITEMS.tunnels_panel,
            ])}),
            
            MENU_ITEMS.notification_panel,
            
            menuItemShelf(__txt("Preview"), function(_dat) /*=>*/ {return submenuCall(_dat, [
                MENU_ITEMS.preview_histogram,
                MENU_ITEMS.preview_panel,
            ])}),
            
            MENU_ITEMS.workspace_panel,
            
            -1, 
            MENU_ITEMS.toolbar_panel,
            MENU_ITEMS.dialog_manager_panel,
            MENU_ITEMS.steam_workshop_panel,
        ], noone, "panel" ];
        
        menu_help = [ __txt("Help"), [
            menuItem(__txt("Pixel Composer Discord") + "...", function() /*=>*/ {return url_open("https://discord.gg/aHGbYjQh63")},    THEME.discord    ),
            menuItem(__txt("Pixel Composer Forum") + "...",   function() /*=>*/ {return url_open("https://forum.pixel-composer.com")}, THEME.forum_grey ),
            menuItem(__txt("Documentation") + "...",          function() /*=>*/ {return url_open("https://docs.pixel-composer.com")}),
            -1, 
            menuItem(__txt("panel_menu_local_directory", "Open local directory"),             function() /*=>*/ {return shellOpenExplorer(DIRECTORY)},               THEME.folder),
            menuItem(__txt("panel_menu_autosave_directory", "Open autosave directory"),       function() /*=>*/ {return shellOpenExplorer(DIRECTORY + "autosave/")}, THEME.folder),
            menuItem(__txt("panel_menu_reset_default", "Reset default collection, assets"),   function() /*=>*/ {
                zip_unzip($"{working_directory}pack/collections.zip", $"{DIRECTORY}Collections");
                zip_unzip($"{working_directory}pack/assets.zip", $"{DIRECTORY}Assets");
            }),
            -1,
            menuItem(__txt("panel_menu_connect_patreon", "Connect to Patreon"),               function() /*=>*/ {return dialogCall(o_dialog_patreon)},         THEME.patreon),
            menuItem(__txt("panel_menu_connect_patreon", "Connect to Patreon (legacy)"),      function() /*=>*/ {return dialogPanelCall(new Panel_Patreon())}, THEME.patreon),
            -1,
            menuItem(__txt("System Info") + "...",  function() /*=>*/ {return dialogPanelCall(new Panel_System_Info())}),
            menuItem(__txt("About Pixel Composer"), function() /*=>*/ {return dialogCall(o_dialog_about)}),
        ]];
        
        if(steam_initialised()) array_push(menu_help[1], -1, menuItem(__txt("panel_menu_steam_workshop", "Steam Workshop"), function() /*=>*/ {return steam_activate_overlay_browser("https://steamcommunity.com/app/2299510/workshop/")}, THEME.steam) );
        
        menu_test = [ __txt("Dev"), [
            MENU_ITEMS.console_panel,
            menuItemShelf(__txt("Debugger"), function(_dat) /*=>*/ {return submenuCall(_dat, [ 
                menuItem(__txt("Debug overlay"),   function() /*=>*/ { show_debug_overlay(true);                      }),
                menuItem(__txt("Render Profiler"), function() /*=>*/ { dialogPanelCall(new Panel_Profile_Render());   }),
                menuItem(__txt("Tester"),          function() /*=>*/ { dialogPanelCall(new Panel_Test());             }),
                -1,
                menuItem(__txt("panel_menu_test_warning", "Display Warning"), function() /*=>*/ {return log_warning("", "Error message")}),
                menuItem(__txt("panel_menu_test_error", "Display Error"),     function() /*=>*/ {return noti_error("Error message")}),
                menuItem(__txt("panel_menu_test_crash", "Force crash"),       function() /*=>*/ {return print(1 + "a")}),
            ])}),
            
            menuItemShelf(__txt("Tools"), function(_dat) /*=>*/ {return submenuCall(_dat, [ 
                menuItem(__txt("Process Maker"),      function() /*=>*/ {return dialogPanelCall(new Panel_Process_Maker())}),
                -1,
                menuItem(__txt("Nodes Manager"),      function() /*=>*/ {return dialogPanelCall(new Panel_Nodes_Manager())}),
                menuItem(__txt("Collection Manager"), function() /*=>*/ {return dialogPanelCall(new Panel_Collection_Manager())}),
                menuItem(__txt("Projects Manager"),   function() /*=>*/ {return dialogPanelCall(new Panel_Dev_Project_Manager())}),
                menuItem(__txt("Locale Manager"),     function() /*=>*/ {return dialogPanelCall(new Panel_Locale_Manager())}),
                menuItem(__txt("panel_menu_test_gen_guide", "Generate Node Locale"), function() /*=>*/ {return dialogPanelCall(new Panel_Node_Data_Gen())}),
                -1, 
                menuItem(__txt("Generate Texture Group"), function() /*=>*/ {return __generate_texturegroup()}),
                menuItem(__txt("Generate UGC Thumbnail"), function() /*=>*/ {return generate_patreon_thumbnail()}),
            ])}),
            
            -1,
            menuItem(__txt("Save frozen"),     function() /*=>*/ { PROJECT.freeze = true; SAVE();     }),
            menuItem(__txt("Capture Project"), function() /*=>*/ { dialogPanelCall(new Panel_Capture_Project());  }),
            -1,
            menuItemShelf(__txt("Misc."), function(_dat) /*=>*/ {return submenuCall(_dat, [ 
                menuItem("Video Intro",        function() /*=>*/ {return dialogCall(o_dialog_video_intro)}       ), 
                menuItem("Timer",              function() /*=>*/ {return dialogPanelCall(new Panel_Timer())}     ), 
                menuItem("Node credit dialog", function() /*=>*/ {return dialogPanelCall(new Panel_Node_Cost())} ), 
            ])}),
        ], CDEF.red];
        
        menus = [
            menu_file,
            menu_edit,
            
            menu_preview,
            menu_graph,
            menu_animation,
            
            menu_rendering,
            menu_panels,
            menu_help,
        ]; 
        
        if(TESTING) array_push(menus, menu_test);
        
        profile_menu = [];
        if(STEAM_ENABLED) {
            profile_menu = [
                menuItem(__txt("Steam Workshop"),      function() /*=>*/ {return dialogPanelCall(new Panel_Steam_Workshop())} ),
                menuItem(__txt("Your Workshop Page"),  function() /*=>*/ {
                    var _p = new Panel_Steam_Workshop(2, 0);
                    dialogPanelCall(_p);
                }),
            ];
            
            if(IS_PATREON) {
                array_push(profile_menu, menuItem(__txt("Patreon Bonus Projects"), function() /*=>*/ {
                    var _p = new Panel_Steam_Workshop(3, 1);
                    dialogPanelCall(_p);
                }));
            }
        }
    #endregion
    
    #region Context menus
    	context_visible = [
    		menuItem(__txt("Addon"),           function() /*=>*/ { PREFERENCES.panel_menu_show_addon     = !PREFERENCES.panel_menu_show_addon;     PREF_SAVE(); }).setToggle(function() /*=>*/ {return PREFERENCES.panel_menu_show_addon}     ),
    		menuItem(__txt("Command Palette"), function() /*=>*/ { PREFERENCES.panel_menu_show_command   = !PREFERENCES.panel_menu_show_command;   PREF_SAVE(); }).setToggle(function() /*=>*/ {return PREFERENCES.panel_menu_show_command}   ),
    		menuItem(__txt("Profile"),         function() /*=>*/ { PREFERENCES.panel_menu_show_profile   = !PREFERENCES.panel_menu_show_profile;   PREF_SAVE(); }).setToggle(function() /*=>*/ {return PREFERENCES.panel_menu_show_profile}   ),
    		menuItem(__txt("Workspace"),       function() /*=>*/ { PREFERENCES.panel_menu_show_workspace = !PREFERENCES.panel_menu_show_workspace; PREF_SAVE(); }).setToggle(function() /*=>*/ {return PREFERENCES.panel_menu_show_workspace} ),
		]
    #endregion
    
    function onFocusBegin() { PANEL_MENU = self; }
    
    function drawContent(panel) {
        var _sepFrame  = THEME_VALUE.panel_separation_type == "frame";
        var _right     = PREFERENCES.panel_menu_right_control// || OS != os_windows;
        var _action    = OS != os_macosx;
        var _draggable = pHOVER && pFOCUS;
        
        if(PREFERENCES.panel_menu_draw_bg) 
             draw_clear_alpha(COLORS.panel_bg_clear, 1);
        else draw_clear(COLORS.bg);
        
        var hori  = w > h;
        var font  = f_p3;
        var m     = [mx, my];
        var _padd = MAC? 2 : ui(THEME_VALUE.panel_menu_padding);
        var bh;
        
        var hover_title = false;
        
        var profile = PREFERENCES.panel_menu_show_profile && os_is_network_connected() && OS != os_macosx;
        
        #region starting position
        	var xx = ui(40);
        	var yy = ui(8);
        
        	if(hori) {
        		xx = ui(24);
        		bh = min(ui(28), h - _padd * 2);
        		
                if(!_right) {
                	xx = ui(4);
                	if(profile)
                		xx += bh + ui(12);
                	
                	if(MAC) {
                		if(!window_get_fullscreen()) {
                			xx += 64 * (1+YYC); // space for window buttons.
                			draw_set_color(COLORS._main_icon_dark);
                    		draw_line_round(xx, ui(8), xx, h - ui(8), ui(1));
                		}
                		
                	} else
                		xx += bh * 4;
                	
                    if(profile && _sepFrame) {
                    	draw_set_color(COLORS._main_icon_dark);
                    	draw_line_round(xx, ui(8), xx, h - ui(8), ui(1));
                    }
                    
                }
                
            }
        #endregion
        
        #region about
        	gpu_set_tex_filter(true);
        	
            if(hori) {
                var bx  = _right? xx : w - ui(24);
        		var ics = min(1, min(ui(28), max(ceil(h * .75), h - _padd * 2)) / sprite_get_height(THEME.icon_24));
                
                if(pHOVER && point_in_rectangle(mx, my, bx - ui(16), 0, bx + ui(16), ui(32))) {
                    draw_sprite_ext(THEME.icon_24, 0, bx, h/2, ics, ics);
                    _draggable = false;
                    if(mouse_lpress(pFOCUS)) dialogCall(o_dialog_splash);
                    
                } else 
                    draw_sprite_ext(THEME.icon_24_grey, 0, bx, h/2, ics, ics);
                
            } else {
                var bx = ui(20);
                var by = h - ui(20);
                
                if(pHOVER && point_in_rectangle(mx, my, bx - ui(16), by - ui(16), bx + ui(16), by + ui(16))) {
                    draw_sprite_ui_uniform(THEME.icon_24, 0, bx, by);
                    _draggable = false;
                    if(mouse_lpress(pFOCUS)) dialogCall(o_dialog_splash);
                    
                } else 
                    draw_sprite_ui_uniform(THEME.icon_24_grey, 0, bx, by);
            }
            
            gpu_set_tex_filter(false);
        #endregion
        
        #region menu
            if(hori) {
                xx += _right? ui(20) : ui(8);
                yy  = 0;
                
            } else {
                xx = ui(8);
                yy = w < vertical_break? ui(64) : ui(32);
            }
            
            var _menus = menus;
            var xc, x0, x1, yc, y0, y1;
            var  sx = xx;
            var _mx = xx;
            
            var len = array_length(_menus);
            var row = 1;
            var maxRow = ceil(h / ui(40));
            var ww, _ww = 0;
            
            draw_set_text(font, fa_center, fa_center, COLORS._main_text);
            
            for(var i = 0; i < len - 1; i++) {
                 ww = string_width(_menus[i][0]) + ui(16 + 8);
                _ww += ww;
                
                if(_ww > w * 0.4 - sx) {
                    row++;
                    _ww = 0;
                } 
            }
            
            row = min(row, maxRow);
            var _curRow = 0, currY;
            var _rowH   = (h - _padd * 2) / row;
            var _ww     = 0;
        	
        	var pd  = ui(8);
        	var icw = ui(16);
        	
            for(var i = 0; i < len; i++) {
                var _menu  = _menus[i];
                var _name  = _menu[0];
                var _cont  = _menu[1];
                var _colr  = array_safe_get_fast(_menu, 2, noone);
                var _tagg  = array_safe_get_fast(_menu, 3, "");
                
                var _icon  = noone;
                var _iconI = 0;
                
                var _mname = is_string(_cont)? _cont : $"menu_{_name}";
                
                switch(_tagg) {
                	case "panel": 
                		if(PREFERENCES.panel_lock) {
                			_icon  = THEME.lock_16;
							_iconI = 0;
                		}
                		break;
                }
                
                draw_set_text(font, fa_center, fa_center, COLORS._main_text);
                var ww = string_width(_name) + pd * 2;
                var hh = line_get_height()   + pd;
                
                if(hori) {
                    xc = xx + ww / 2;
                    x0 = xx;
                    x1 = xx + ww;
                    y0 = _padd + _rowH * _curRow;
                    y1 = y0 + _rowH;
                
                    yc = (y0 + y1) / 2;
                    currY = yc;
                    
                } else {
                    xc = w / 2;
                    yc = yy + hh / 2;
                
                    x0 = ui(6);
                    x1 = w - ui(6);
                    y0 = yy;
                    y1 = yy + hh;
                }
                
                if(_icon != noone && hori) {
                	ww += icw;
                	xc += icw;
                	x1 += icw;
                }
                
                if(_colr != noone) {
                	var cc = colorMultiply(COLORS.dialog_menubox_highlight, _colr);
                	draw_sprite_stretched_ext(THEME.box_r5, 0, x0, y0, x1 - x0, y1 - y0, cc, .5);
                }
                
                if((pHOVER || instance_exists(o_dialog_menubox)) && point_in_rectangle(mx, my, x0, y0, x1, y1)) {
                    _draggable = false;
                    var aa = .2;
                    draw_sprite_stretched_add(THEME.box_r5, 0, x0, y0, x1 - x0, y1 - y0, COLORS.dialog_menubox_highlight, aa);
                    
                    if((mouse_lpress(pFOCUS)) || (instance_exists(o_dialog_menubox) && o_dialog_menubox.menu_id != _mname)) {
                        var _mnx   = hori? x + x0 : x + x1;
                        var _mny   = hori? y + y1 : y + y0;
                        var _mcont = is_string(_cont)? menuItems_gen(_cont) : _cont;
                        
                        menuCall(_mname, _mcont, _mnx, _mny, fa_left, false);
                    }
                }
            	
            	if(_icon != noone) draw_sprite_ui_uniform(_icon, _iconI, x0 + ui(6) + icw / 2, yc, 1, COLORS._main_icon, .85);
            	
                draw_set_text(font, fa_center, fa_center, COLORS._main_text);
                draw_text_add(xc, yc, _name);
            	
                if(hori) {
                    xx  += ww + ui(4);
                    _mx  = max(_mx, xx);
                    _ww += ww + ui(4);
                    
                    if(_ww > w * 0.6 - sx) {
                        _curRow++;
                        _ww = 0;
                        xx  = sx;
                    }
                    
                } else
                    yy += hh + ui(4);
            }
        #endregion
        
        #region notification
            var nx0, ny0;
            var nw, nh;
                
            if(hori) {
                nx0 = _mx + ui(8);
                ny0 = h / 2;
                nh  = h - _padd * 2;
                
            } else {
                nx0 = ui(8);
                ny0 = yy + ui(16);
                nh  = ui(24);
            }
            
            var ny00 = ny0 - nh / 2;
            
            if(RENDERING != undefined) {
            	draw_set_font(font);
            	
            	var txt = __txt("Rendering") + "...";
                var nw  = hori? nh + string_width(txt) + ui(8) : w - ui(16);
                
                if(!MAC) draw_sprite_stretched_add(THEME.panel_menu_widget, 1, nx0, ny00, nw, nh, COLORS._main_value_positive, .5);
                
                draw_sprite_ui(THEME.loading_s, 0, nx0 + nh/2, ny0, .65, .65, current_time / 2, COLORS._main_icon, .8);
                
                draw_set_text(font, fa_left, fa_center, COLORS._main_value_positive);
                draw_text_add(nx0 + nh, ny0, txt);
                
            } else {
                var warning_amo = ds_list_size(WARNING);
                var error_amo   = ds_list_size(ERRORS);
                
                draw_set_text(font, fa_left, fa_center);
                
                var wr_w = ui(20) + ui(8) + string_width(string(warning_amo));
                var er_w = ui(20) + ui(8) + string_width(string(error_amo));
                
                if(noti_icon_time > 0) {
                    noti_icon_show = lerp_float(noti_icon_show, 1, 4);
                    noti_icon_time--;
                    
                } else 
                    noti_icon_show = lerp_float(noti_icon_show, 0, 4);
                
                var nw = hori? ui(8) + wr_w + ui(4) + er_w + noti_icon_show * ui(32) : w - ui(16);
                
                noti_flash = lerp_linear(noti_flash, 0, .02);
                var ev = animation_curve_eval(ac_flash, noti_flash);
                var cc = merge_color(c_white, noti_flash_color, ev);
                
                draw_sprite_stretched_ext(THEME.panel_menu_widget, 0, nx0, ny00, nw, nh, cc, 1);
                
                if(pHOVER && point_in_rectangle(mx, my, nx0, ny00, nx0 + nw, ny0 + nh / 2)) {
                    _draggable = false;
                    draw_sprite_stretched_add(THEME.panel_menu_widget, 1, nx0, ny00, nw, nh, cc, .3);
                    if(mouse_lpress(pFOCUS))
                        dialogPanelCall(new Panel_Notification(), nx0, ny0 + nh / 2 + ui(4), { anchor: ANCHOR.left | ANCHOR.top });
                    
                    setTOOLTIP($"{warning_amo} {__txt("Warnings")} {error_amo} {__txt("Errors")}");
                }
                
                draw_sprite_stretched_add(THEME.panel_menu_widget, 0, nx0, ny00, nw, nh, cc, ev/2);
                
                var _prg = noone;
                for( var i = 0, n = array_length(STATS_PROGRESS); i < n; i++ ) _prg = max(_prg, STATS_PROGRESS[i].progress);
                if(_prg > noone) {
                	var _prw = nw * clamp(_prg, 0, 1);
                	draw_sprite_stretched_ext(THEME.panel_menu_widget, 0, nx0, ny00, _prw, nh, COLORS._main_value_positive, .5);
                }
                
                if(noti_icon_show > 0) draw_sprite_ui_uniform(noti_icon, 0, nx0 + nw - ui(16), ny0, .75, c_white, noti_icon_show);
                
                draw_set_color(COLORS._main_text_inner);
                var wr_x = hori? nx0 + ui(4) : w / 2 - (wr_w + er_w + ui(16)) / 2;
                draw_sprite_ui_uniform(THEME.noti_icon_warning, warning_amo? 1 : 0, wr_x + ui(10), ny0, .75);
                draw_text_add(wr_x + ui(24), ny0, warning_amo);
                
                wr_x += wr_w + ui(4);
                draw_sprite_ui_uniform(THEME.noti_icon_error, error_amo? 1 : 0, wr_x + ui(10), ny0, .75);
                draw_text_add(wr_x + ui(24), ny0, error_amo);
                
            }
            
            if(hori) nx0 += nw + ui(6);
            else     ny0 += nh + ui(6);
        #endregion
        
        #region addons 
            if(PREFERENCES.panel_menu_show_addon && instance_exists(addon)) {
            	var wh = nh;
            	
                draw_set_text(font, fa_left, fa_center, COLORS._main_text);
                var name = string(instance_number(addon)) + " ";
                var tw   = string_width(name) + ui(34);
                var tx   = nx0;
                var ww   = tw;
                
                if(!hori) {
                    nx0 = ui(8);
                    tx  = w / 2 - tw / 2;
                    ww  = w - ui(16);
                }
                
                draw_sprite_stretched(THEME.panel_menu_widget, 0, nx0, ny0 - wh / 2, ww, wh);
                
                if(pHOVER && point_in_rectangle(mx, my, nx0, ny0 - wh / 2, nx0 + ww, ny0 + wh / 2)) {
                    _draggable = false;
                    setTOOLTIP(__txt("Addons"));
                    draw_sprite_stretched_add(THEME.panel_menu_widget, 1, nx0, ny0 - wh / 2, ww, wh, c_white, .3);
                    if(mouse_lpress(pFOCUS)) dialogPanelCall(new Panel_Addon());
                    
                }
                
                draw_text_add(tx + ui(8), ny0, name);
                draw_sprite_ui_uniform(THEME.addon_icon, 0, tx + ui(18) + string_width(name), ny0, .75, COLORS._main_icon);
                    
                if(hori) nx0 += ww + ui(6);
                else     ny0 += hh + ui(6);
            }
        #endregion
        
        #region command palette
        	if(PREFERENCES.panel_menu_show_command) {
	        	var wh = nh;
	        	
	            draw_set_text(font, fa_left, fa_center, COLORS._main_text);
	            var tw   = ui(32);
	            var tx   = nx0;
	            var ww   = tw;
	            
	            if(!hori) {
	                nx0 = ui(8);
	                tx  = w / 2 - tw / 2;
	                ww  = w - ui(16);
	            }
	            
	            draw_sprite_stretched(THEME.panel_menu_widget, 0, nx0, ny0 - wh / 2, ww, wh);
	            
	            if(pHOVER && point_in_rectangle(mx, my, nx0, ny0 - wh / 2, nx0 + ww, ny0 + wh / 2)) {
	                _draggable = false;
	                setTOOLTIP(new tooltipHotkey(__txt("Command Palette"), "", "Command Palette"));
	                draw_sprite_stretched_add(THEME.panel_menu_widget, 1, nx0, ny0 - wh / 2, ww, wh, c_white, .3);
	                
	                if(mouse_lpress(pFOCUS)) dialogCall(o_dialog_command_palette);
	            }
	            
	            draw_sprite_ui_uniform(THEME.search, 0, tx + tw / 2, ny0, 1, COLORS._main_icon);
	                
	            if(hori) nx0 += ww + ui(6);
	            else     ny0 += hh + ui(6);
        	}
        #endregion
        
        #region actions
        	var bamo   = array_length(action_buttons);
        	var aSpc   = ui(THEME_VALUE.panel_menu_action_spacing);
            var bRight = _right && (hori || w >= vertical_break);
        	
        	var bh = hori? min(ui(28), h - _padd * 2) : ui(28);
        	var bw = bh;
        	if(!hori && w < vertical_break)
        		bw = (w - _padd * 2 - aSpc * (bamo - 1)) / bamo;
        	
            var x1 = bRight? w - _padd : _padd + bw;
            
            var bspr = THEME.button_hide_fill;
            
            if(_action) {
            	var bs = min(1, bh / 36);
            	
                for( var i = 0, n = array_length(action_buttons); i < n; i++ ) {
                    var action = action_buttons[i];
                    if(MAC && action == WINDOW_ACTION.Fullscreen) continue;
                    
                    var bx = x1 - bw;
                    var by = hori? h / 2 - bh / 2 : _padd;
                    
                    switch(action) {
                        case WINDOW_ACTION.Exit:
                        	var bp = THEME.window_exit_icon;
                        	var bc = COLORS._main_accent;
                            var b  = buttonInstant(bspr, bx, by, bw, bh, m, pHOVER, true, "", bp, 0, bc, 1, bs);
                            if(b) _draggable = false;
                            if(b == 2) {
                            	if(panel.dialog) instance_destroy(panel.dialog);
                            	else window_close();
                            }
                            break;
                            
                        case WINDOW_ACTION.Maximize:
                            var win_max = window_is_maximized || window_is_fullscreen;
                            if(OS == os_macosx) win_max = __win_is_maximized;
                            
                            var bp = THEME.window_maximize_icon;
                            var bc = [ COLORS._main_icon, CDEF.lime ];
                            var b  = buttonInstant(bspr, bx, by, bw, bh, m, pHOVER, true, "", bp, win_max, bc, 1, bs);
                            if(b) _draggable = false;
                            if(b == 2) {
                            	switch(OS) {
                            		case os_windows : 
                            			if(window_is_fullscreen) {
	                                        winMan_setFullscreen(false);
	                                        winMan_Unmaximize();
	                                        
	                                    } else if(window_is_maximized) {
	                                        winMan_Unmaximize();
	                                        DISPLAY_REFRESH
	                                        
	                                    } else {
	                                        winMan_Maximize();
	                                        DISPLAY_REFRESH
	                                    }
	                                    break;

									case os_macosx:
										if(__win_is_maximized)  mac_window_minimize();
	                                    else                    mac_window_maximize();
										break;
                            	}
                            	
                            }
                            break;
                            
                        case WINDOW_ACTION.Minimize:
                        	var bp = THEME.window_minimize_icon;
                            var bc = [ COLORS._main_icon, CDEF.yellow ];
                            var b  = buttonInstant(bspr, bx, by, bw, bh, m, pHOVER, true, "", bp, 0, bc, 1, bs);
                            if(b) _draggable = false;
                            if(b == 2) winMan_Minimize();
                            break;
                            
                        case WINDOW_ACTION.Fullscreen:
                            var win_full = window_is_fullscreen;
                            var bp = THEME.window_fullscreen_icon;
                            var bc = [ COLORS._main_icon, CDEF.cyan ];
                            var b  = buttonInstant(bspr, bx, by, bw, bh, m, pHOVER, true, "", bp, win_full, bc, 1, bs);
                            if(b) _draggable = false;
                            if(b == 2) {
                                if(OS == os_windows)
                                    winMan_setFullscreen(!win_full);
                                    
                                else if(OS == os_macosx) {
                                    if(win_full) {
                                        winMan_setFullscreen(false);
                                        mac_window_minimize();
                                    } else
                                        winMan_setFullscreen(true);
                                }
                            }
                            break;
                    }
                    
                    if(bRight) x1 -= bw + aSpc;
                    else       x1 += bw + aSpc;
                }
            	
                if(_right) {
                    draw_set_color(COLORS.panel_separator);
                    if(hori) {
	                	if(_sepFrame)
	                    	 draw_line_width(x1, ui(8), x1, h - ui(8), ui(1));
	                    else draw_line_width(x1, 0, x1, h, ui(1));
	                    x1 -= ui(8);
	                    
                    } else {
                    	var ly = _padd + bh + aSpc;
                    	
                    	if(_sepFrame)
	                    	 draw_line_width(ui(8), ly, w - ui(8), ly, ui(1));
	                    else draw_line_width(0, ly, w, ly, ui(1));
                    }
                }
            }
        #endregion
        
        #region profile
            var uPad = ui(THEME_VALUE.panel_menu_user_padding);
            
            if(profile) {
                if(hori) {
                    var _sts = min(ui(28), max(ceil(h * .75), h - uPad * 2));
                    var _stx = x1 - _sts;
                    var _sty = (h - _sts) / 2;
                    
                } else {
                    var _sts = ui(24);
                    var _stx = ui(8);
                    var _sty = h - ui(32 + 6);
                    
                    if(PREFERENCES.panel_menu_show_workspace)
                    	_sty -= nh + ui(6);
                    
                    draw_set_color(COLORS.panel_separator);
                    if(_sepFrame)
	                     draw_line_round(ui(8), _sty, w - ui(8), _sty, ui(1));
                    else draw_line_width(0, _sty, w, _sty, ui(1));
                    
                    _sty -= _sts + ui(6);
                }
                
                var _hv = pHOVER && point_in_rectangle(mx, my, _stx, _sty, _stx + _sts, _sty + _sts);
                
                if(STEAM_AVATAR > 0 && sprite_exists(STEAM_AVATAR)) {
                    var _spr = STEAM_AVATAR;
                    var _sw  = sprite_get_width(_spr);
                    var _sh  = sprite_get_height(_spr);
                    var _ss  = _sts / max(_sw, _sh);
                    
                    draw_sprite_ext(STEAM_AVATAR, 0, _stx + _sts/2 - _sw*_ss/2, _sty + _sts/2 - _sw*_ss/2, _ss, _ss);
                    
                } else {
                    draw_sprite_stretched_ext(THEME.box_r2, 0, _stx, _sty, _sts, _sts, COLORS._main_icon_dark);
                    
                    var _spr = THEME.steam_creator;
                    var _ss  = _sts / sprite_get_width(_spr) * .7;
                    draw_sprite_ext(_spr, 0, _stx + _sts/2, _sty + _sts/2, _ss, _ss, 0, COLORS._main_icon, .5);
                }
                
                draw_sprite_stretched_add(THEME.box_r2, 1, _stx, _sty, _sts, _sts, c_white, .35 + _hv * .25);
                	
                if(_hv) {
                	_draggable = false;
                    if(ACCOUNT_ID == undefined) {
                        setTOOLTIP(__txt("Online Accounts"));
                        
                        if(mouse_lpress(true)) {
                            var _menu = array_clone(profile_menu, 1);
                            if(!array_empty(_menu)) array_push(_menu, -1);
                            array_push(_menu, 
                                menuItem(__txt("PXC Login"), function() /*=>*/ {return dialogPanelCall(new Panel_Account_Sign_In())} )
                            );
                            
                            menuCall("pxc_logout", _menu, 0, 0, fa_left, false);
                        }
                        
                    } else {
                        setTOOLTIP(__txt($"PXC Account: {ACCOUNT_DATA.displayName}"));
                        
                        if(mouse_lpress(true)) {
                            var _menu = array_clone(profile_menu, 1);
                            if(!array_empty(_menu)) array_push(_menu, -1);
                            array_push(_menu,
                                menuItem(__txt("Account Setting"),  function() /*=>*/ {return dialogPanelCall(new Panel_Account_Settings())} ),
                                -1,
                                menuItem(__txt("PXC Logout"), function() /*=>*/ {return PXC_Logout()}, THEME.cross_12)
                            );
                            
                            menuCall("pxc_user", _menu, 0, 0, fa_left, false);
                        }
                    }
                }
                
                if(!hori) { // draw name
                    draw_set_text(font, fa_left, fa_center, COLORS._main_text_sub);
                    draw_text_add(_stx + _sts + ui(6), _sty + _sts / 2, STEAM_USERNAME);
                }
                
                x1 -= _sts + ui(4);
            }
        #endregion
        
        #region version
            var _xx1 = _right? x1 : w - ui(40);
            
            var txt = $"v. {VERSION_STRING}";
            if(DEMO) txt += " DEMO";
            
            version_name_copy = lerp_float(version_name_copy, 0, 10);
            var tc  = merge_color(COLORS._main_text_sub, COLORS._main_value_positive, min(1, version_name_copy));
            var sc  = merge_color(c_white, COLORS._main_value_positive, min(1, version_name_copy));
            
            if(hori) {
                if(w > 1500) {
                    draw_set_text(font, fa_right, fa_center, tc);
                    var  ww = string_width(txt) + ui(12) + ui(20) * NIGHTLY + ui(20) * STEAM_ENABLED;
                    var  hh = nh;
                    var _x0 = _xx1 - ww;
                    var _x1 = _xx1;
                    
                    var _y0 = h / 2 - hh / 2;
                    var _y1 = h / 2 + hh / 2;
                    
                    if(pHOVER && point_in_rectangle(mx, my, _x0, _y0, _x1, _y1)) {
                        _draggable = false;
                        draw_sprite_stretched_add(THEME.box_r5, 0, _x0, _y0, _x1 - _x0, _y1 - _y0, COLORS.dialog_menubox_highlight, .2);
                        
                        if(NEW_VERSION) setTOOLTIP(__txt("New Version Available"));
                        
                        if(mouse_lpress(pFOCUS)) dialogPanelCall(new Panel_Release_Note(), noone, noone, { toggle: true });
                        if(mouse_rpress(pFOCUS)) {
                            clipboard_set_text(VERSION_STRING);
                            version_name_copy = 3;
                        }
                    }
                    
                    var _ty  = (_y0 + _y1) / 2;
                    var _tx1 = _x1 - ui(6) - ui(20) * STEAM_ENABLED;
                    draw_text_add(_tx1, _ty, txt);
                    
                    var ics = min(1, (nh * .95) / sprite_get_height(s_nightly));
                    
                    if(NEW_VERSION)   draw_sprite_ui(THEME.circle_16, 0, _tx1,        _ty-ui(8), .4,  .4,  0, COLORS._main_value_positive);
                    if(NIGHTLY)       draw_sprite_ext(s_nightly,      0, _x0 +ui(16), _ty,       ics, ics, 0, COLORS._main_icon);
                    if(STEAM_ENABLED) draw_sprite_ui(THEME.steam,     0, _tx1+ui(10), _ty,       .75, .75, 0, COLORS._main_icon);
                    
                    _xx1 = _x0 - ui(4);
                }
                
            } else {
                var _xx1 = ui(36);
                var  y1  = h - ui(20);
                
                draw_set_text(font, fa_left, fa_center, tc);
                var ww = string_width(txt) + ui(12);
                
                if(pHOVER && point_in_rectangle(mx, my, _xx1, y1 - ui(16), _xx1 + ww, y1 + ui(16))) {
                    _draggable = false;
                    draw_sprite_stretched_add(THEME.box_r5, 0, _xx1, y1 - ui(12), ww, ui(24), COLORS.dialog_menubox_highlight, .2);
                    
                    if(NEW_VERSION) setTOOLTIP(__txt("New Version Available"));
                    
                    if(mouse_lpress(pFOCUS))
                        dialogCall(o_dialog_release_note); 
                        
                    if(mouse_rpress(pFOCUS)) {
                        clipboard_set_text(VERSION_STRING);
                        version_name_copy = 3;
                    }
                }
                
                draw_text_add(_xx1 + ui(6), y1, txt);
                var _xx2 = _xx1 + ww - ui(6);
                if(NEW_VERSION)   draw_sprite_ui(THEME.circle_16, 0, _xx2, y1 - ui(8), .4, .4, 0, COLORS._main_value_positive);
            }
        #endregion
        
        #region workspace
        	if(PREFERENCES.panel_menu_show_workspace) {
	        	var txt = PREFERENCES.panel_layout_file;
				if(txt == "__default") txt = "Default";
				if(PANEL_MODIFIED) txt += "*";
	        	
	            if(hori) {
	            	draw_set_font(font);
	            	var ww = string_width(txt) + ui(14);
	            	
	            	var _x0 = _xx1 - ww;
	                var _x1 = _xx1;
	                
	                var _y0 = h / 2 - nh / 2;
	                var _y1 = h / 2 + nh / 2;
	                
	            } else {
	            	var _x0 = ui(6);
	                var _x1 = w - ui(6);
	                
	                var _y1 = h - ui(38);
	                var _y0 = _y1 - nh;
	                
	            }
	            
	            if(pHOVER && point_in_rectangle(mx, my, _x0, _y0, _x1, _y1)) {
	                _draggable = false;
	                draw_sprite_stretched_add(THEME.box_r5, 0, _x0, _y0, _x1 - _x0, _y1 - _y0, COLORS.dialog_menubox_highlight, .2);
	                
	                if(mouse_lpress(pFOCUS)) {
	                	var work = [];
						var f = file_find_first(DIRECTORY + "layouts/*", 0);
						while(f != "") {
							if(filename_ext(f) == ".json")
								array_push(work, filename_name_only(f));
							f = file_find_next();
						}
						
						array_sort(work, true);
						
	                	var _menu = [];
	                	array_push(_menu, menuItem( __txt("Save as New"), function() /*=>*/ {
	            			var cont = panelSerialize();
							json_save_struct($"{name}.json", cont);
							PREFERENCES.panel_layout_file = filename_name_only(name);
							PREF_SAVE();
	            		}, THEME.add ));
	            		
	            		array_push(_menu, menuItem( __txt("workspace_replace_current", "Replace with Current"), function() /*=>*/ {return workspace_replace(PREFERENCES.panel_layout_file)} ));
	            		array_push(_menu, menuItem( __txt("Reset"), function() /*=>*/ {return setPanel()}));
	            		array_push(_menu, -1);
	            		
	                	for( var i = 0, n = array_length(work); i < n; i++ )
	                		array_push(_menu, menuItem( work[i], function(l) /*=>*/ {return workspace_apply(l)} ).setParam(work[i]) );
	                	
	                	menuCall("", _menu);
	                }
	            }
	        
	            var _ty = (_y0 + _y1) / 2;
	            var _tx = (_x0 + _x1) / 2;
	            draw_set_text(font, fa_center, fa_center, COLORS._main_text_sub);
	            draw_text_add(_tx, _ty, txt);
        	}
        #endregion
        
        #region title
            var txt = PROJECT.path == ""? __txt("Untitled") : filename_name_only(PROJECT.path);
            if(PROJECT.modified) txt += "*";
            
            if(PREFERENCES.video_title != "") txt = PREFERENCES.video_title;
            
            var tx0, tx1, tcx;
            var ty0, ty1;
            var tbx0, tby0;
            var maxW;
            
            if(hori) {
                tx0 = nx0;
                tx1 = _xx1;
                ty0 = 0;
                ty1 = h;
                
            } else {
                tx0 = ui(8);
                tx1 = w < vertical_break? w - ui(16) : w - ui(144);
                
                ty0 = w < vertical_break? (_padd + bh + aSpc) + ui(8) : (bh - nh) / 2;
                ty1 = h;
                
                if(!_right && w >= vertical_break) {
            		var bs = hori? h - _padd * 2 : ui(24);
                    tx0 = x1 - bs;
                    tx1 = w - ui(16);
                }
            }
            
            tcx  = (tx0 + tx1) / 2;
            maxW = abs(tx0 - tx1);
            
            var tfont = MAC? f_p2b : f_p1b;
            draw_set_font(tfont);
            var full_name = hori && string_width(txt + ".pxc") < maxW;
            var tc = string_cut(txt, maxW);
            var tw = string_width(tc) + ui(16);
            var th = nh;
            
            if(hori) {
                tbx0 = tcx - tw / 2;
                tby0 = ty1 / 2 - th / 2;
                
            } else {
            	if(w < vertical_break)
            		 tbx0 = tcx - tw / 2;
            	else tbx0 = tx0;
            	
                tby0 = ty0;
            }
            
            if(full_name) tw += string_width(".pxc");
            // var _b = buttonInstant(THEME.button_hide_fill, tbx0, tby0, tw, th, m, pHOVER, pFOCUS);
            var _hov = pHOVER && point_in_rectangle(m[0], m[1], tbx0, tby0, tbx0 + tw, tby0 + th);
            var _b = 0;
            if(_hov) {
            	_b = 1;
            	_draggable  = false;
            	hover_title = true;
            	
            	draw_sprite_stretched_add(THEME.box_r5, 0, tbx0, tby0, tw, th, COLORS.dialog_menubox_highlight, .2);
            	if(mouse_lpress(pFOCUS)) {
	                _hov = true;
	                var amo = min(10, ds_list_size(RECENT_FILES));
	                var arr = array_create(amo);
	                var tip = array_create(amo);
	                
	                for(var i = 0; i < amo; i++)  {
	                    var _rec = RECENT_FILES[| i];
	                    var _dat = RECENT_FILE_DATA[| i];
	                    var _thm = project_get_thumbnail_surface(_dat.path);
	                    
	                    arr[i] = menuItem(_rec, function(_dat) /*=>*/ {return LOAD_PATH(_dat.path)}, noone, noone, noone, { path: _dat.path }) ;
	                    tip[i] = [ _thm, VALUE_TYPE.surface ];
	                }
	                
	                if(!array_empty(arr)) {
	                    var dx  = hori? x + tcx : x + w;
	                    var dy  = hori? y + h : y + tby0;
	                    var da  = hori? fa_center : fa_left;
	                    var dia = menuCall("title_recent_menu", arr, dx, dy, da, false).setTooltip(tip);
	                }
            	}
            }
            
            draw_set_font(tfont);
            var _tcw = string_width(tc);
            
            if(hori) {
                var _tyc = (ty0 + ty1) / 2;
                
                draw_set_text(tfont, fa_left, fa_center, COLORS._main_text);
                draw_text_int(tcx - _tcw / 2, _tyc, tc);
                
                if(full_name) {
                    draw_set_color(COLORS._main_text_sub);
                    draw_text_int(tcx + _tcw / 2, _tyc, ".pxc");
                    
                    if(PROJECT.readonly) {
                        var _rd_lx = tcx - _tcw / 2 - ui(2);
                        var _rd_ly = _tyc;
                        var _rd_t  = "Read only";
                        
                        draw_set_font(font);
                        var _rd_w = string_width(_rd_t)  + ui(8);
                        var _rd_h = string_height(_rd_t) + ui(4);
                        
                        var _rd_x0 = _rd_lx - _rd_w - ui(8);
                        var _rd_x1 = _rd_x0 + _rd_w;
                        
                        var _rd_y0 = _rd_ly - _rd_h / 2;
                        var _rd_y1 = _rd_ly + _rd_h / 2;
                        
                        draw_sprite_stretched_ext(THEME.box_r2, 0, _rd_x0, _rd_y0, _rd_w, _rd_h, COLORS._main_icon);
                        
                        draw_set_text(font, fa_center, fa_center, COLORS._main_icon_dark);
                        draw_text(_rd_x0 + _rd_w / 2, _rd_y0 + _rd_h / 2, _rd_t);
                    }
                }
                
            } else {
            	if(w < vertical_break) {
            		draw_set_text(tfont, fa_center, fa_center, COLORS._main_text);
	                draw_text_int(tcx, tby0 + th / 2, tc);
	                
	                if(full_name) {
	                	draw_set_text(tfont, fa_left, fa_center, COLORS._main_text_sub);
	                    draw_text_int(tcx + _tcw / 2, tby0 + th / 2, ".pxc");
	                }
	                
            	} else {
	                draw_set_text(tfont, fa_left, fa_center, COLORS._main_text);
	                draw_text_int(tx0 + ui(8), tby0 + th / 2, tc);
	                
	                if(full_name) {
	                    draw_set_color(COLORS._main_text_sub);
	                    draw_text_int(tx0 + ui(8) + _tcw, tby0 + th / 2, ".pxc");
	                }
            	}
            }
            
            draw_set_font(tfont);
            
            var _tw = string_width(tc);
            var _th = string_height(tc);
            var _cx, _cy;
            
            if(hori) {
                _cx = tcx + _tw / 2;
                _cy = (ty0 + ty1) / 2 - _th / 2;
                
            } else {
            	if(w < vertical_break)
            		 _cx = tcx + ui(2) + _tw / 2;
            	else _cx = tx0 + ui(8) + _tw;
            	
                _cy = tby0 + th / 2 - _th / 2;
            }
            
            if(full_name) _cx += string_width(".pxc");
            
            _cx += ui(2);
            _cy += ui(6);
            
            if(IS_PATREON && PREFERENCES.show_supporter_icon) {
                var _ib = COLORS._main_text_sub;
                
                if(pHOVER && point_in_rectangle(mx, my, _cx - 12, _cy - 12, _cx + 12, _cy + 12)) {
                    setTOOLTIP(__txt("Supporter"));
                    _ib = COLORS._main_accent;
                }
                
                draw_sprite_ui(THEME.patreon_supporter, 0, _cx, _cy, 1, 1, 0, _hov? COLORS._main_icon_dark : COLORS.panel_bg_clear, 1);
                draw_sprite_ui(THEME.patreon_supporter, 1, _cx, _cy, 1, 1, 0, _ib, 1);
            }
            
            if(PROJECT.path != "" && _cx + ui(40) < tx1) {
                var bs = th;
                var bx = _cx + ui(8);
                var by = _tyc - bs / 2;
                
                var _b = buttonInstant(THEME.button_hide_fill, bx, by, bs, bs, m, pHOVER, pFOCUS, __txt("Explore Folder"), THEME.folder, 0, COLORS._main_icon, .5);
                if(_b) _draggable = false;
                if(_b == 2) {
                    var dx = hori? x + tcx : x + w;
                    var dy = hori? y + h   : y + tby0;
                    
                    var _pan = dialogPanelCall(new Panel_File_Explorer());
                    var _dir = filename_dir(PROJECT.path);
                    _pan.content.setRoot(_dir);
                }
            }
            
            if(PREFERENCES.video_mode) {
            	if(hori) {
	                _cx = tcx - _tw / 2 - ui(16);
	                _cy = (ty0 + ty1) / 2;
	                
	                draw_sprite_ui(THEME.video, 0, _cx, _cy, .8, .8, 0, COLORS._main_icon);
            	}
            }
        #endregion
        
        #region mouse event
        	if(pHOVER && mouse_rclick(pFOCUS)) {
        		var _menu = context_visible;
        		if(hover_title) {
        			_menu = array_merge([
        				menuItem(__txt("Copy Project Path"), function() /*=>*/ {return clipboard_set_text(PROJECT.path)}, THEME.copy).setActive(PROJECT.path != ""),
        				-1, 
    				], context_visible);
        		}
        		
        		menuCall("", _menu);
        	}
        
            if(_draggable) {
            	switch(OS) {
            		case os_windows :
		                if(DOUBLE_CLICK) {
		                    if(window_is_maximized) winMan_Unmaximize();
		                    else                    winMan_Maximize();
		                    DISPLAY_REFRESH
		                }
		                
		                if(mouse_lpress()) {
		                	if(panel.dialog)
		                		panel.dialog.dragStart();
		                	else winMan_initDrag(0b1_0000);
		                }
            			break;
            			
            		case os_macosx : 
		                if(mouse_lpress()) {
		                	if(panel.dialog)
		                		panel.dialog.dragStart();
		                	else winMan_initDrag(0b1_0000);
		                }
            			break;
            	}
            }
        #endregion
    }
    
    ////- Action
    
    function setNotiIcon(icon) {
        noti_icon = icon;
        noti_icon_time = 90;
    }
    
    function undoUpdate() {
        var txt = __txt("Undo");
        if(!ds_stack_empty(UNDO_STACK)) {
            var act = ds_stack_top(UNDO_STACK);
            if(array_length(act) > 1) txt = $"{__txt("Undo")} {array_length(act)} {__txt("Actions")}";
            else                      txt = $"{__txt("Undo")} {act[0]}";
        }
        
        MENU_ITEMS.undo.active = !ds_stack_empty(UNDO_STACK);
        MENU_ITEMS.undo.name = txt;
        
        txt = __txt("Redo");
        if(!ds_stack_empty(REDO_STACK)) {
            var act = ds_stack_top(REDO_STACK);
            if(array_length(act) > 1) txt = $"{__txt("Redo")} {array_length(act)} {__txt("Actions")}";
            else                      txt = $"{__txt("Redo")} {act[0]}";
        }
        
        MENU_ITEMS.redo.active = !ds_stack_empty(REDO_STACK);
        MENU_ITEMS.redo.name = txt;
    }
}