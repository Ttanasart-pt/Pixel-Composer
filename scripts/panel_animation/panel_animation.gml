#region ___function calls
    function panel_animation_settings_call() { dialogPanelCall(new Panel_Animation_Setting(), noone, noone, {anchor:ANCHOR.none}); }
    function panel_animation_scale_call()    { dialogPanelCall(new Panel_Animation_Scaler());                                      }
    
    function panel_animation_toggle_type()   { PANEL_ANIMATION.timeline_frame = !PANEL_ANIMATION.timeline_frame; }
    
    function panel_animation_play_pause()    { CALL("play_pause");    PROJECT.animator.play_pause();   }
    function panel_animation_resume()        { CALL("resume_pause");  PROJECT.animator.resume_pause(); }
    function panel_animation_stop()          { CALL("stop");          PROJECT.animator.stop();         }
    
    function panel_animation_first_frame()   { CALL("first_frame");        if(GLOBAL_IS_RENDERING) return; PROJECT.animator.firstFrame();    }
    function panel_animation_last_frame()    { CALL("last_frame");         if(GLOBAL_IS_RENDERING) return; PROJECT.animator.lastFrame();     }
    function panel_animation_prev_frame()    { CALL("previous_frame");     if(GLOBAL_IS_RENDERING) return; PROJECT.animator.previousFrame(); }
    function panel_animation_next_frame()    { CALL("next_frame");         if(GLOBAL_IS_RENDERING) return; PROJECT.animator.nextFrame();     }
    function panel_animation_prev_keyframe() { CALL("previous_keyframe");  if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toPrevKeyframe(); }
    function panel_animation_next_keyframe() { CALL("next_keyframe");      if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toNextKeyframe(); }
    function panel_animation_prev_keyframeS(){ CALL("previous_keyframeS"); if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toPrevKeyframeS();}
    function panel_animation_next_keyframeS(){ CALL("next_keyframeS");     if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toNextKeyframeS();}
    
    function panel_animation_prev_marker()   { CALL("previous_marker");    if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toPrevMarker(); }
    function panel_animation_next_marker()   { CALL("next_marker");        if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toNextMarker(); }
    function panel_animation_toggle_marker() { CALL("toggle_marker");      if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.toggleMarker(GLOBAL_CURRENT_FRAME + 1); }
    
    function panel_animation_move_again_left()  { CALL("again_left");      if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.moveAgainLeft();  }
    function panel_animation_move_again_right() { CALL("again_right");     if(GLOBAL_IS_RENDERING) return; PANEL_ANIMATION.moveAgainRight(); }
    
    function panel_animation_range_set_start()         { CALL("animation_range_set_start");         PANEL_ANIMATION.range_set_start();          }
    function panel_animation_range_set_start_s()       { CALL("animation_range_set_start_sel");     PANEL_ANIMATION.range_set_start_selected(); }
    function panel_animation_range_set_end()           { CALL("animation_range_set_end");           PANEL_ANIMATION.range_set_end();            }
    function panel_animation_range_set_end_s()         { CALL("animation_range_set_end_sel");       PANEL_ANIMATION.range_set_end_selected();   }
    function panel_animation_range_reset()             { CALL("animation_range_reset");             PANEL_ANIMATION.range_reset();              }
    
    function panel_animation_reset_view()              { CALL("animation_view_reset");              PANEL_ANIMATION.resetView();    }
    
    function panel_animation_marker_add()              { CALL("animation_marker_add");              PANEL_ANIMATION.addMarker();    }
    function panel_animation_marker_remove()           { CALL("animation_marker_remove");           PANEL_ANIMATION.removeMarker(); }
    function panel_animation_marker_clear()            { CALL("animation_marker_clear");            PANEL_ANIMATION.clearMarker();  }
    
	function __fnInit_Animation() {
		var an = "Animation";
		var n  = MOD_KEY.none;
		var c  = MOD_KEY_CTRL;
		var s  = MOD_KEY.shift;
		var a  = MOD_KEY.alt;
		
        registerFunction("", "Toggle Dopesheet",   vk_tab,     c,  function() /*=>*/ { PANEL_ANIMATION.toggleDopesheet(); } ).setTContext(an).setMenu("animation_dopesheet_toggle")
        registerFunction("", "Play/Pause",         vk_space,   n,  panel_animation_play_pause     ).setTContext(an).setMenu("play_pause")
        registerFunction("", "Resume",             vk_space,   s,  panel_animation_resume         ).setTContext(an).setMenu("resume")
        registerFunction("", "Stop",               "",         n,  panel_animation_stop           ).setTContext(an).setMenu("stop")
		
        registerFunction("", "First Frame",            vk_home,    n, panel_animation_first_frame    ).setTContext(an).setMenu("first_frame")
        registerFunction("", "Last Frame",             vk_end,     n, panel_animation_last_frame     ).setTContext(an).setMenu("last_frame")
        registerFunction("", "Previous Frame",         vk_left,    n, panel_animation_prev_frame     ).setTContext(an).setHold(0).setMenu("previous_frame")
        registerFunction("", "Next Frame",             vk_right,   n, panel_animation_next_frame     ).setTContext(an).setHold(0).setMenu("next_frame")
        registerFunction("", "Previous Keyframe",      vk_left,    s, panel_animation_prev_keyframe  ).setTContext(an).setHold(0).setMenu("previous_keyframe")
        registerFunction("", "Next Keyframe",          vk_right,   s, panel_animation_next_keyframe  ).setTContext(an).setHold(0).setMenu("next_keyframe")
        registerFunction("", "Previous Node Keyframe", vk_left,  c|s, panel_animation_prev_keyframeS ).setTContext(an).setHold(0).setMenu("previous_keyframeS")
        registerFunction("", "Next Node Keyframe",     vk_right, c|s, panel_animation_next_keyframeS ).setTContext(an).setHold(0).setMenu("next_keyframeS")
        
        registerFunction(an, "Toggle Marker",      "M",        n,  panel_animation_toggle_marker  ).setTContext(an).setMenu("toggle_marker")
    	registerFunction("", "Previous Marker",    vk_left,    c,  panel_animation_prev_marker    ).setTContext(an).setMenu("previous_marker")
        registerFunction("", "Next Marker",        vk_right,   c,  panel_animation_next_marker    ).setTContext(an).setMenu("next_marker")
        
        registerFunction("", "Move Left Again",    vk_left,    a,  panel_animation_move_again_left  ).setTContext(an).setMenu("frame_again_left")
        registerFunction("", "Move Right Again",   vk_right,   a,  panel_animation_move_again_right ).setTContext(an).setMenu("frame_again_right")
    	
        registerFunction(an, "Toggle Frame View",  "",         n,  panel_animation_toggle_type    ).setMenu("animation_toggle_view_type")
        
        registerFunction(an, "Animation Settings...", "S",    c|s, panel_animation_settings_call  ).setMenu("animation_settings", THEME.animation_setting )
        registerFunction(an, "Animation Scaler...",   "",     n,   panel_animation_scale_call     ).setMenu("animation_scaler",   THEME.animation_timing  )
        
        registerFunction(an, "Set Start",             "", n, panel_animation_range_set_start      ).setMenu("animation_set_range_start",     [ THEME.frame_range, 0 ])
        registerFunction(an, "Set Start at Select",   "", n, panel_animation_range_set_start_s    ).setMenu("animation_set_range_start_s",   [ THEME.frame_range, 0 ])
        registerFunction(an, "Set End",               "", n, panel_animation_range_set_end        ).setMenu("animation_set_range_end",       [ THEME.frame_range, 1 ])
        registerFunction(an, "Set End at Select",     "", n, panel_animation_range_set_end_s      ).setMenu("animation_set_range_end_s",     [ THEME.frame_range, 1 ])
        registerFunction(an, "Reset Range",           "", n, panel_animation_range_reset          ).setMenu("animation_reset_range",         )
        registerFunction(an, "Reset View",           "F", n, panel_animation_reset_view           ).setMenu("animation_reset_view",          )
        
        registerFunction(an, "Add Marker",            "", n, panel_animation_marker_add           ).setMenu("animation_marker_add", [ THEME.timeline_marker, 2 ] )
        registerFunction(an, "Remove Marker",         "", n, panel_animation_marker_remove        ).setMenu("animation_marker_remove" )
        registerFunction(an, "Clear Markers",         "", n, panel_animation_marker_clear         ).setMenu("animation_marker_clear" )
        
        registerFunction(an, "Edit Sidebar...",   "", n, function() /*=>*/ {return menuItemEdit("animation_sidebar")}  ).setMenu("animation_edit_sidebar");
        registerFunction(an, "Reset Sidebar",     "", n, function() /*=>*/ {return menuItemReset("animation_sidebar")} ).setMenu("animation_reset_sidebar", THEME.refresh_20);
        
        __fnInit_Dopesheet();
        __fnGroupInit_Animation();
    }
    
    function __fnGroupInit_Animation() {
    	var an = "Animation";
    	var s  = THEME.timeline_ease;
        var t  = "panel_animation_ease";
        
        var _clrs = COLORS.labels;
        var _item = array_create(array_length(_clrs));

        for( var i = 0, n = array_length(_clrs); i < n; i++ ) {
            _item[i] = [ 
                [ THEME.timeline_color, i > 0, _clrs[i] ], 
                function(_data) /*=>*/ {  PANEL_ANIMATION.setSelectingKeyColor(_data.color); }, "", { color: i == 0? -1 : _clrs[i] }
            ];
        }
		
        array_push(_item, [ [ THEME.timeline_color, 2 ], function() /*=>*/ { colorSelectorCall(c_white, PANEL_ANIMATION.setSelectingKeyColor); }]);
		
        MENU_ITEMS.animation_keyframe_color = menuItemGroup(__txt("Color"),  _item);
        registerFunction(an, "Keyframe Color",  "", MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.animation_keyframe_color ]); });
        
        MENU_ITEMS.animation_group_ease_in = menuItemGroup(__txt($"{t}_in", "Ease in"),  [ 
			[ [s,0], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(0,0)}, __txt($"{t}_linear",    "Linear")    ],
			[ [s,1], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(0,1)}, __txt($"{t}_smooth",    "Ease")      ],
			[ [s,6], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(0,5)}, __txt($"{t}_auto",      "Smooth")    ],
			// [ [s,2], () => PANEL_ANIMATION.setKeyEase(0,2), __txt($"{t}_overshoot", "Overshoot") ],
			// [ [s,3], () => PANEL_ANIMATION.setKeyEase(0,3), __txt($"{t}_sharp",     "Sharp")     ],
			[ [s,4], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(0,4)}, __txt($"{t}_hold",      "Hold")      ],
        ], [ "Animation", "Ease In" ]);
        registerFunction(an, "Ease In",  "", MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.animation_group_ease_in ]); });
        
        MENU_ITEMS.animation_group_ease_out = menuItemGroup(__txt($"{t}_out", "Ease out"),  [ 
            [ [s,0], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(1,0)}, __txt($"{t}_linear",    "Linear")    ],
            [ [s,1], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(1,1)}, __txt($"{t}_smooth",    "Ease")      ],
            [ [s,6], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(1,5)}, __txt($"{t}_auto",      "Smooth")    ],
            // [ [s,2], () => PANEL_ANIMATION.setKeyEase(1,2), __txt($"{t}_overshoot", "Overshoot") ],
            // [ [s,3], () => PANEL_ANIMATION.setKeyEase(1,3), __txt($"{t}_sharp",     "Sharp")     ],
            [ [s,4], function() /*=>*/ {return PANEL_ANIMATION.setKeyEase(1,4)}, __txt($"{t}_hold",      "Hold")      ],
        ], [ "Animation", "Ease Outs" ]);
        registerFunction(an, "Ease Out", "", MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.animation_group_ease_out ]); });
        
        MENU_ITEMS.animation_group_align = menuItemGroup(__txt("Align"),  [ 
            [ [THEME.object_halign, 0], function() /*=>*/ { PANEL_ANIMATION.alignKeys(fa_left);   } ],
            [ [THEME.object_halign, 1], function() /*=>*/ { PANEL_ANIMATION.alignKeys(fa_center); } ],
            [ [THEME.object_halign, 2], function() /*=>*/ { PANEL_ANIMATION.alignKeys(fa_right);  } ],
        ], [ "Animation", "Align" ]);
        registerFunction(an, "Align",    "", MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.animation_group_align ]); });
        
        var _clrs = COLORS.labels;
        var _item = array_create(array_length(_clrs));
        
        for( var i = 0, n = array_length(_clrs); i < n; i++ )
            _item[i] = [ [ THEME.timeline_color, i > 0, _clrs[i] ], function(_data) /*=>*/ { PANEL_ANIMATION.setSelectingItemColor(_data.color); }, "", { color: i == 0? -1 : _clrs[i] } ];
        
        array_push(_item, [ 
            [ THEME.timeline_color, 2 ], 
            function(_data) /*=>*/ { colorSelectorCall(PANEL_ANIMATION.context_selecting_item? PANEL_ANIMATION.context_selecting_item.item.getColor() : c_white, PANEL_ANIMATION.setSelectingItemColor); }
        ]);
        
        MENU_ITEMS.animation_group_label_color = menuItemGroup(__txt("Color"), _item, ["Animation", "Label Color"]).setSpacing(ui(24));
        registerFunction(an, "Label Color", "", MOD_KEY.none, function() /*=>*/ { menuCall("", [ MENU_ITEMS.animation_group_label_color ]); });
    }
    
#endregion

function Panel_Animation() : PanelContent() constructor {
    title        = __txt("Animation");
    context_str  = "Animation";
    icon         = THEME.panel_animation_icon;
    project      = undefined;
    padding		 = ui(6);
    
	#region ---- Dimension ----
	    min_w = ui(40);
	    min_h = ui(40);
	    
	    expands_h  = ui(240);
	    side_width = ui(44);
	    
	    tool_width_min = ui(200);
	    tool_width     = tool_width_min;
	    
	    timeline_w = w - tool_width - ui(68);
	    timeline_h = ui(THEME_VALUE.panel_animation_min_h);
	    timeline_h_dope = ui(28);
	    
	    bar_x = 0;
	    bar_y = 0;
	    bar_w = 0;
	    bar_h = 0;
	    
	    animPad = ui(4);
	    
	    dopesheet_show   = true;
	#endregion

    Panel_Animation_Dopesheet();
    
    #region ---- Timeline ----
    	timeline_display    = 0;
    	timeline_surface    = noone;
	    
        timeline_scubbing   = false;
        timeline_scub_st    = 0;
        timeline_scale      = 20;
        timeline_scale_min  = 1;
        timeline_scale_max  = 100;
        
        timeline_sep_base   = 5;
        timeline_separate   = 5;
        _scrub_frame        = -1;
        
        timeline_shift      = 0;
        timeline_shift_to   = 0;
        timeline_dragging   = false;
        timeline_drag_sx    = 0;
        timeline_drag_sy    = 0;
        timeline_drag_mx    = 0;
        timeline_drag_my    = 0;
        
        timeline_show_time      = undefined;
        timeline_preview        = noone;
        
        timeline_contents   = [];
        timeline_keys       = [];
        
        do_resetView        = true;
        resetView_region    = false;
    
    	timeline_frame      = true;
    	
    	show_hidden         = 1;
    	previous_move       = 1;
    	
    	__selecting_frame   = undefined;
    #endregion
    
    #region ++++ Control Buttons ++++
        tooltip_toggle_nodes = new tooltipHotkey(__txt("panel_animation_show_node", "Toggle node label"), "Animation", "Toggle Nodes");
        tooltip_resume       = new tooltipHotkey(__txt("Resume"), "", "Resume" );
        tooltip_pause        = new tooltipHotkey(__txt("Pause"),  "", "Resume" );
        tooltip_stop         = new tooltipHotkey(__txt("Stop"),   "", "Stop"   );
        tooltip_fr_first     = new tooltipHotkey(__txt("panel_animation_go_to_first_frame", "Go to first frame"),  "", "First Frame");
        tooltip_fr_last      = new tooltipHotkey(__txt("panel_animation_go_to_last_frame", "Go to last frame"),    "", "Last Frame");
        tooltip_fr_prev      = new tooltipHotkey(__txt("panel_animation_previous_frame", "Previous frame"),        "", "Previous Frame");
        tooltip_fr_next      = new tooltipHotkey(__txt("panel_animation_next_frame", "Next frame"),                "", "Next Frame");
    
        control_buttons = [ 
            [ tooltip_stop,      4, -1,                function() /*=>*/ {return PROJECT.animator.stop()}          ],
            [ -1,               -1, -1,                function() /*=>*/ {return PROJECT.animator.resume_pause()}  ],
            [ tooltip_fr_first,  3, COLORS._main_icon, function() /*=>*/ {return PROJECT.animator.firstFrame()}    ],
            [ tooltip_fr_last,   2, COLORS._main_icon, function() /*=>*/ {return PROJECT.animator.lastFrame()}     ],
            [ tooltip_fr_prev,   5, COLORS._main_icon, function() /*=>*/ {return PROJECT.animator.previousFrame()} ],
            [ tooltip_fr_next,   6, COLORS._main_icon, function() /*=>*/ {return PROJECT.animator.nextFrame()}     ],
        ];
    #endregion
    
    #region ++++ Menu ++++
    	sidebar_y     = 0;
    	sidebar_y_to  = 0;
    	
    	global.menuItems_animation_summary = [
    		"animation_toggle_view_type",
    		-1,
    		"animation_set_range_start_s",
			"animation_set_range_end_s",
			"animation_reset_range",
			-1,
			"animation_marker_add",
			"animation_marker_remove",
			"animation_marker_clear",
		];
    #endregion
    
    function onFocusBegin() { PANEL_ANIMATION = self; }
    
    ////- Navigation
    
    function toPrevKeyframe() {
    	var _t = -infinity;
    	
    	for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
            var _cont = timeline_contents[i];
            if(_cont.type != "node") continue;
            
            var _anims = _cont.animations;
            for( var j = 0, m = array_length(_anims); j < m; j++ ) {
                var animator = _anims[j];
            
		    	for(var k = 0; k < array_length(animator.values); k++) {
		            var _key = animator.values[k];
		            if(_key.time < GLOBAL_CURRENT_FRAME)
                        _t = max(_t, _key.time);
		        }
    		}
    	}
    	
    	if(_t != -infinity) PROJECT.animator.setFrame(_t);
    }
    
    function toNextKeyframe() {
    	var _t = infinity;
    	
    	for( var i = 0, n = array_length(timeline_contents); i < n; i++ ) {
            var _cont = timeline_contents[i];
            if(_cont.type != "node") continue;
            
            var _anims = _cont.animations;
            for( var j = 0, m = array_length(_anims); j < m; j++ ) {
                var animator = _anims[j];
            
		    	for(var k = 0; k < array_length(animator.values); k++) {
		            var _key = animator.values[k];
		            if(_key.time > GLOBAL_CURRENT_FRAME)
		            	_t = min(_t, _key.time);
		        }
    		}
    	}
    	
    	if(_t != infinity) PROJECT.animator.setFrame(_t); 
    }
    
    function toPrevKeyframeS() {
    	var _node = PANEL_INSPECTOR.getInspecting();
    	if(!is(_node, Node)) return;
    	
    	var _t = -infinity;
    	for( var i = 0, n = array_length(_node.inputs); i < n; i++ ) {
    		var _inp = _node.inputs[i];
    		if(!_inp.getAnim()) continue;
    		
    		var _anims = _inp.sep_axis? _inp.getAnimators() : [_inp.animator];
	        for( var j = 0, m = array_length(_anims); j < m; j++ ) {
	            var animator = _anims[j];
	        
		    	for(var k = 0; k < array_length(animator.values); k++) {
		            var _key = animator.values[k];
		            if(_key.time < GLOBAL_CURRENT_FRAME)
	                    _t = max(_t, _key.time);
		        }
			}
    	}
        
    	if(_t != -infinity) PROJECT.animator.setFrame(_t);
    }
    
    function toNextKeyframeS() {
    	var _node = PANEL_INSPECTOR.getInspecting();
    	if(!is(_node, Node)) return;
    	
    	var _t = infinity;
    	for( var i = 0, n = array_length(_node.inputs); i < n; i++ ) {
    		var _inp = _node.inputs[i];
    		if(!_inp.getAnim()) continue;
    		
    		var _anims = _inp.sep_axis? _inp.getAnimators() : [_inp.animator];
            for( var j = 0, m = array_length(_anims); j < m; j++ ) {
                var animator = _anims[j];
            	
		    	for(var k = 0; k < array_length(animator.values); k++) {
		            var _key = animator.values[k];
		            if(_key.time > GLOBAL_CURRENT_FRAME)
		            	_t = min(_t, _key.time);
		        }
    		}
    	}
    	
    	if(_t != infinity) PROJECT.animator.setFrame(_t); 
    }
    
    function toPrevMarker() {
    	var _m = PROJECT.timelineMarkers;
    	var _t = -infinity;
    	
    	for( var i = 0, n = array_length(_m); i < n; i++ ) {
    		var _f = _m[i].frame - 1;
            if(_f < GLOBAL_CURRENT_FRAME)
                _t = max(_t, _f);
    	}
    	
    	if(_t != -infinity) PROJECT.animator.setFrame(_t);
    }
    
    function toNextMarker() {
    	var _m = PROJECT.timelineMarkers;
    	var _t = infinity;
    	
    	for( var i = 0, n = array_length(_m); i < n; i++ ) {
    		var _f = _m[i].frame - 1;
            if(_f > GLOBAL_CURRENT_FRAME)
            	_t = min(_t, _f);
    	}
    	
    	if(_t != infinity) PROJECT.animator.setFrame(_t); 
    }
    
    function moveAgainLeft()  { PROJECT.animator.setFrame(GLOBAL_CURRENT_FRAME - abs(previous_move)); }
    function moveAgainRight() { PROJECT.animator.setFrame(GLOBAL_CURRENT_FRAME + abs(previous_move)); }
    
    ////- Interaction
    
    function timelineScrub() {
        var bar_total_w = GLOBAL_TOTAL_FRAMES * timeline_scale;
    	var bar_line_w  = GLOBAL_TOTAL_FRAMES * timeline_scale + timeline_shift;
        var bar_int_x   = min(bar_x + bar_w, bar_x + bar_line_w);
        
        timeline_shift = lerp_float(timeline_shift, timeline_shift_to, 4);
        
        if(timeline_scubbing) {
            var rfrm = (mx - bar_x - timeline_shift) / timeline_scale - 1;
            if(!key_mod_press(KCONTROL) && !PREFERENCES.panel_animation_overflow) 
            	rfrm = clamp(rfrm, 0, GLOBAL_TOTAL_FRAMES - 1);
            
            PROJECT.animator.setFrame(rfrm, !key_mod_press(ALT));
            
            timeline_show_time = GLOBAL_CURRENT_FRAME;
            if(timeline_show_time != _scrub_frame)
                _scrub_frame = timeline_show_time;
                
	        if(mouse_lrelease())
	            timeline_scubbing = false;
        }
    
    	if(timeline_dragging) {
    		if(!MOUSE_WRAPPING) {
    			var dx = mx - timeline_drag_mx;
    			var dy = my - timeline_drag_my;
    			
	            timeline_shift_to += dx;
	            timeline_shift     = timeline_shift_to;
	            dopesheet_y_to     = clamp(dopesheet_y_to + dy, -dopesheet_y_max, 0);
    		}
			
			timeline_drag_mx = mx;
			timeline_drag_my = my;
			setMouseWrap();
                
            if(mouse_release(mb_middle))
                timeline_dragging = false;
        }
        
        timeline_separate = timeline_sep_base;
             if(timeline_scale <=  1) { timeline_separate = timeline_sep_base * 10; }
        else if(timeline_scale <=  3) { timeline_separate = timeline_sep_base *  4; }
        else if(timeline_scale <= 10) { timeline_separate = timeline_sep_base *  2; }
        
    	if(pHOVER && point_in_rectangle(mx, my, bar_x, ui(16), bar_x + bar_w, bar_y + bar_h)) {
            var sca = timeline_scale;
            setHOTKEY("Timeline", [Key(mk_wheel,MOD_KEY.shift), "Scroll Horizontal"], [Key(mk_wheel,MOD_KEY.ctrl), "Scroll Vertical"], 
            	[Key(mk_wheel,MOD_KEY.alt), "Scroll Frame"], [Key(mk_wheel,MOD_KEY.alt|MOD_KEY.shift), "Keyframe Jump"] );
            
            if(MOUSE_WHEEL != 0) {
            	if(key_mod_press(ALT)) {
            		if(key_mod_press(SHIFT)) {
            			if(MOUSE_WHEEL > 0) toPrevKeyframe()
						else                toNextKeyframe()
            			
            		} else if(key_mod_press(CTRL)) {
            			if(MOUSE_WHEEL > 0) PROJECT.animator.setFrame(0);
						else                PROJECT.animator.setFrame(GLOBAL_TOTAL_FRAMES - 1);
            			
            		} else {
	            		var rfrm = GLOBAL_CURRENT_FRAME - MOUSE_WHEEL;
	            		    rfrm = round(rfrm);
	            		    rfrm = clamp(rfrm, 0, GLOBAL_TOTAL_FRAMES - 1);
	            		PROJECT.animator.setFrame(rfrm);
            		}
            		
            	} else if(key_mod_press(CTRL)) {
                	dopesheet_y_to = clamp(dopesheet_y_to + ui(32) * MOUSE_WHEEL, -dopesheet_y_max, 0);
                	
            	} else if(key_mod_press(SHIFT)) {
            		timeline_shift_to = timeline_shift_to + MOUSE_WHEEL * ui(40);
            		
            	} else 
            		timeline_scale = clamp(timeline_scale + MOUSE_WHEEL, timeline_scale_min, timeline_scale_max);
            }
            
            if(sca != timeline_scale) {
                var mfb = (mx - bar_x - timeline_shift) / timeline_scale;
                var mfa = (mx - bar_x - timeline_shift) / sca;
                
                timeline_shift_to = timeline_shift_to - (mfa - mfb) * timeline_scale;
                timeline_shift    = timeline_shift_to;
            }
            
            if(mouse_press(mb_middle, pFOCUS)) {
                timeline_dragging = true;
                
                timeline_drag_sx = timeline_shift;
                timeline_drag_sy = dopesheet_y_to;
                timeline_drag_mx = mx;
                timeline_drag_my = my;
            }
        }
            
        if(pHOVER && point_in_rectangle(mx, my, bar_x, bar_y, bar_x + bar_w, bar_y + bar_h)) {
        	if(DOUBLE_CLICK) {
				timeline_frame_typing = true;
        		KEYBOARD_RESET
        		
        	} else if(mouse_lpress(pFOCUS) && mx < bar_int_x) {
                timeline_scubbing = true;
                timeline_scub_st  = GLOBAL_CURRENT_FRAME;
                _scrub_frame      = timeline_scub_st;
                KEYBOARD_RESET
        	}
            
            if(mouse_rpress(pFOCUS)) {
                __selecting_frame = clamp(round((mx - bar_x - timeline_shift) / timeline_scale), 0, GLOBAL_TOTAL_FRAMES - 1);
                menuCall("animation_summary", menuItems_gen("animation_summary"));
            }
        }
    }
    
    ////- Content
    
    function setDimension() {
    	var hPad = ui(6);
    	var pPad = hPad;
    	
    	timeline_w = w - tool_width - side_width - animPad - pPad;
    	bar_x      = pPad + tool_width + animPad;
        bar_w      = timeline_w;
        
        dopesheet_w    = timeline_w;
        dopesheet_h    = h - pPad * 2 - timeline_h_dope - animPad;
        dopesheet_show = dopesheet_h > timeline_h_dope - ui(4);
        
        if(dopesheet_show) {
        	timeline_h = timeline_h_dope;
	        bar_y      = h - pPad - timeline_h;
	        bar_h      = timeline_h;
	        
        } else {
	    	timeline_h = h - hPad * 2;
	        bar_y      = h - timeline_h - hPad;
	        bar_h      = timeline_h;
        }
    }
    
    function getTimelineContentFolder(folder, _context = [], _depth = 0, _show = true) {
        var _ind = 0;
        var _ctx = PANEL_GRAPH.getCurrentContext();
        
        var _sel    = PANEL_GRAPH.nodes_selecting;
        var _selAny = array_length(_sel) > 0;
        
        var _prpHv  = PANEL_INSPECTOR.prop_hover;
        var _prpAny = _prpHv == noone;
        
        var _vCtx = PROJECT.animationDisplay.view_context;
        
        for( var i = 0, n = array_length(folder.contents); i < n; i++ ) {
            var _cont = folder.contents[i];
            if(!_cont.active) continue;
            
            var _content = {
                y: 0,
                h: 0,
                item:     _cont,
                parent:   _cont.parent,
                index:    _ind,
                contexts: _context,
                depth:    _depth,
                show:     _show,
            };
            
            if(is(_cont, timelineItemNode)) {
                var _node = _cont.node;
                if(!is_struct(_node))                              continue;
                if(_node.instanceBase != undefined)                continue;
                if(!show_hidden && _node.attributes.timeline_hide) continue;
                
                     if(_vCtx == 1 && !_node.isChildOf(_ctx)) continue;
                else if(_vCtx == 2 && _node.group != _ctx)    continue;
                else if(_vCtx == 3) {
                	var disp = true;
                	if(_selAny && !_node.is_selecting && PANEL_INSPECTOR.inspecting != _node) 
                		disp = false;
                		
                	if(!disp) continue;
                }
                
                var _anim = [];
                var _prop = [];
                
                for( var j = 0, m = array_length(_node.inputs); j < m; j++ ) {
                    var prop = _node.inputs[j];
                    if(!prop.isTimelineVisible())                     continue;
                    if(!show_hidden && prop.attributes.timeline_hide) continue;
                    
                    var anim = prop.sep_axis? prop.getAnimators() : [ prop.animator ];
                    array_append(_anim, anim);
                    array_push(_prop, { prop, animations: anim, y: 0 });
                }
                
                _content.type       = "node";
                _content.node       = _node;
                _content.props      = _prop;
                _content.animations = _anim;
                
                array_push(timeline_contents, _content);
                
                var _fullSize = !_selAny || _node.is_selecting;
                for( var j = 0, m = array_length(_anim); j < m; j++ ) {
                	var keys = _anim[j].values;
                	var keyf = _fullSize && (_prpAny || _prpHv == _anim[j].prop);
                	
                	for( var k = 0, p = array_length(keys); k < p; k++ ) {
                		var key = keys[k];
                		key.dopesheet_x = (key.time + 1) * timeline_scale + timeline_shift;
                		key.dopesheet_s = keyf;
                	}
                	
                	array_append(timeline_keys, keys);
                }
                
            } else if(is(_cont, timelineItemGroup)) {
            	if(!show_hidden && _cont.timeline_hide) continue;
            	
                _content.type = "folder";
                array_push(timeline_contents, _content);
                
                var _context_folder = array_create(array_length(_context) + 1);
                for( var j = 0, m = array_length(_context); j < m; j++ ) 
                    _context_folder[j] = _context[j];
                _context_folder[m] = _content;
                
                if(item_dragging == noone || item_dragging.item != _cont)
                    getTimelineContentFolder(_cont, _context_folder, _depth + 1, _show && _cont.show || !PROJECT.animationDisplay.show_nodes);
                    
            }
            
            if(item_dragging == noone || item_dragging.item != _cont) _ind++;
        }
        
    }
    
    function getTimelineContent() {
        timeline_contents = [];
        timeline_keys     = [];
        getTimelineContentFolder(PROJECT.timelines);
    }
    
    function toggleMarker(_frame = __selecting_frame) {
    	var _del = false;
    	
    	for( var i = array_length(PROJECT.timelineMarkers) - 1; i >= 0; i-- ) {
    		if(PROJECT.timelineMarkers[i].frame == _frame) {
    			array_delete(PROJECT.timelineMarkers, i, 1);
    			_del = true;
    		}
    	}
    	
    	if(_del) return;
    	array_push(PROJECT.timelineMarkers, new timelineMarker(_frame));
    }
    
    function addMarker(_frame = __selecting_frame) {
    	array_push(PROJECT.timelineMarkers, new timelineMarker(_frame));
    	PROJECT.markerUpdate();
    }
    
    function removeMarker(_frame = __selecting_frame) {
    	for( var i = array_length(PROJECT.timelineMarkers) - 1; i >= 0; i-- ) {
    		if(PROJECT.timelineMarkers[i].frame == _frame)
    			array_delete(PROJECT.timelineMarkers, i, 1);
    	}
    	PROJECT.markerUpdate();
    }
    
    function clearMarker() {
    	PROJECT.timelineMarkers = [];
    	PROJECT.markerUpdate();
    }
    
    ////- Draw
    
    function drawTimeline() {
        var bar_total_w = GLOBAL_TOTAL_FRAMES * timeline_scale;
        var inspecting  = PANEL_INSPECTOR.getInspecting();
        var animActive  = PROJECT.isAnimated();
        
        var msx = mx - bar_x;
        var msy = my - bar_y;
        
        timeline_surface = surface_verify(timeline_surface, timeline_w, timeline_h);    
        surface_set_target(timeline_surface);    
        draw_clear_alpha(COLORS.panel_bg_clear, 0);
        
        draw_sprite_stretched(THEME.ui_panel_bg, 1, 0, 0, bar_w, bar_h);
        draw_sprite_stretched_ext(THEME.ui_panel_bg, 2, 0, 0, bar_w, bar_h, COLORS.panel_animation_timeline_blend, 1);
        
		BLEND_ADD draw_set_alpha(.15);
        for( var i = 0, n = array_length(PROJECT.animationRegions); i < n; i++ ) {
        	var _reg = PROJECT.animationRegions[i]; 
        	var _col = _reg.color;
    		var _fst = _reg.frameStart;
    		var _fed = _reg.frameEnd;
    		
    		var bx0 = _fst * timeline_scale + timeline_shift;
    		var bx1 = _fed * timeline_scale + timeline_shift;
    		
    		draw_rectangle_color(bx0, 0, bx1, bar_h, _col, c_black, c_black, _col, false);
        }
		BLEND_NORMAL draw_set_alpha(1);
        
        if(IS_RENDERING) {
        	var _prg = CURRENT_FRAME / TOTAL_FRAMES;
        	draw_sprite_stretched_add(THEME.ui_panel_bg, 4, 0, 0, bar_w * _prg, bar_h, COLORS._main_value_positive, .35);
        }
        
        if(inspecting && inspecting.use_cache) { // cache
        	draw_set_alpha(0.05);
            for(var i = 0, n = min(GLOBAL_TOTAL_FRAMES, array_length(inspecting.cache_result)); i < n; i++) {
                var x0 = (i + 0) * timeline_scale + timeline_shift;
                var x1 = (i + 1) * timeline_scale + timeline_shift;
                
                draw_set_color(inspecting.getAnimationCacheExist(i)? COLORS._main_value_positive : COLORS._main_value_negative);
                draw_rectangle(x0, 0, x1 - 1, bar_h, false);
            }
            draw_set_alpha(1);
        }
    	
        #region Regions
        	var _regions = PROJECT.animationRegionDisplay;
            var _regLine = array_length(_regions);
            var _reg_h   = ui(3);
            var _reg_y   = bar_h - ui(1) - _regLine * _reg_h;
            
        	for( var i = 0, n = _regLine; i < n; i++ ) {
        		var _line = _regions[i];
        		var by    = _reg_y + i * _reg_h;
        		
        		for( var j = 0, m = array_length(_line); j < m; j++ ) {
	        		var _reg = _line[j];
	        		var _col = _reg.color;
	        		var _fst = _reg.frameStart;
	        		var _fed = _reg.frameEnd;
	        		
	        		var bx0 = _fst * timeline_scale + timeline_shift + ui(2);
	        		var bx1 = _fed * timeline_scale + timeline_shift - ui(2);
	        		
	        		var sel = PROJECT.animator.region_selecting == _reg;
	        		
	        		draw_set_color(_col);
	        		draw_set_alpha(.5 + .5 * sel);
	        		draw_line_width(bx0, by, bx1, by, ui(2));
	        		draw_set_alpha(1);
        		}
        	}
        #endregion
	        
    	#region Line
            BLEND_ADD
    		draw_set_color_alpha(COLORS.panel_animation_frame_divider, .3);
            
            var _stW = 1 * timeline_scale;
            if(_stW > 5) {
	            var _st = ceil(-timeline_shift / _stW);
	            var _fr = _st + ceil(bar_w / _stW);
	            
	            for(var i = _st; i <= _fr; i++) {
	                var fx = i * timeline_scale + timeline_shift; 
	            	draw_line(fx, ui(0), fx, bar_h);
	            }
            }
            
            draw_set_alpha(1);
            
            var _stW = timeline_separate * timeline_scale;
            var _st  = ceil(-timeline_shift / _stW);
            var _fr  = _st + ceil(bar_w / _stW);
            
            for(var i = _st; i <= _fr; i++) {
                var bar_frame  = i * timeline_separate;
                var bar_line_x = bar_frame * timeline_scale + timeline_shift;
                var ln_a = (bar_frame < 0 || bar_frame > GLOBAL_TOTAL_FRAMES)? .3 : .6;
                
                draw_set_alpha(ln_a);
                draw_set_color(COLORS.panel_animation_frame_divider);
                draw_line(bar_line_x, ui(12), bar_line_x, bar_h - PANEL_PAD);
                    
                draw_set_text(f_p2, fa_center, fa_bottom, COLORS._main_text_sub);
                draw_text(bar_line_x, ui(16), string(bar_frame));
            }
            
            draw_set_alpha(1);
            BLEND_NORMAL
        
            var bar_line_x = GLOBAL_TOTAL_FRAMES * timeline_scale + timeline_shift;
            
            draw_set_text(f_p2, fa_center, fa_bottom, CDEF.main_mdwhite);
            draw_text_add(bar_line_x, ui(16), GLOBAL_TOTAL_FRAMES);
            
            draw_set_color_alpha(COLORS.panel_animation_end_line, .5);
            draw_line_width(bar_line_x, ui(12), bar_line_x, bar_h, 2);
            
            var bar_line_x = 0 * timeline_scale + timeline_shift;
            
            draw_set_text(f_p2, fa_center, fa_bottom, CDEF.main_mdwhite);
            draw_text_add(bar_line_x, ui(16), 0);
            
            draw_set_color_alpha(COLORS.panel_animation_end_line, .5);
            draw_line_width(bar_line_x, ui(12), bar_line_x, bar_h, 2);
            	
            draw_set_alpha(1);
        #endregion
        
        #region Range
        var rs = GLOBAL_FRAME_RANGE_START;
        var re = GLOBAL_FRAME_RANGE_END;
        
        if(rs || re) { 
            var _fr_x0 = rs * timeline_scale + timeline_shift - 6;
            var _fr_x1 = re * timeline_scale + timeline_shift + 2;
            var _rng_spr = PROJECT.animator.is_simulating? THEME.ui_selection_range_sim_hori : THEME.ui_selection_range_hori;
            var _rng_clr = PROJECT.animator.is_simulating? COLORS.panel_animation_range_sim  : COLORS.panel_animation_range;
            
            draw_sprite_stretched_ext(_rng_spr, 0, _fr_x0, 0, _fr_x1 - _fr_x0, bar_h, _rng_clr, 1);
        }
        #endregion
        
		#region Markers
			var _markers = PROJECT.timelineMarkers;
			var _s = .4;
			var _y = timeline_h - sprite_get_height(THEME.timeline_marker) * .5 * _s;
			
			for( var i = 0, n = array_length(_markers); i < n; i++ ) {
				var _m = _markers[i];
				var _f = _m.frame;
				var _l = _m.label;
				
				var _x = timeline_shift + _f * timeline_scale + 1;
				if(_f - 1 == GLOBAL_CURRENT_FRAME)
					 draw_sprite_ui(THEME.timeline_marker, 0, _x, _y, _s, _s, 0, COLORS._main_accent, 1);
				else draw_sprite_ui(THEME.timeline_marker, 0, _x, _y, _s, _s, 0, COLORS._main_icon,  .7);
			}
		#endregion
           
        #region Hovering
        if(pHOVER && point_in_rectangle(mx, my, 0, 0, w, h)) {
        	var _frame_hover   = round((msx - timeline_shift) / timeline_scale);
        	var _frame_hover_x = _frame_hover * timeline_scale + timeline_shift;
        	
        	draw_set_alpha(0.5);
        	draw_set_color(COLORS._main_text_sub);
        	draw_line(_frame_hover_x, ui(15), _frame_hover_x, bar_h - PANEL_PAD);
            draw_set_text(f_p2, fa_center, fa_bottom, COLORS._main_text_sub);
            draw_text_add(_frame_hover_x, ui(16), _frame_hover);
            draw_set_alpha(1);
        }
        #endregion
        
        #region Current Frame
        	if(animActive) {
	            var bar_line_x = (GLOBAL_CURRENT_FRAME + 1) * timeline_scale + timeline_shift;
	            var cc = PROJECT.animator.is_playing? COLORS._main_value_positive : COLORS._main_accent;
	            
	            draw_set_color(cc);
	            draw_set_alpha((GLOBAL_CURRENT_FRAME >= 0 && GLOBAL_CURRENT_FRAME < GLOBAL_TOTAL_FRAMES) * .5 + .5);
	            draw_line(bar_line_x, ui(15), bar_line_x, bar_h - PANEL_PAD);
	            draw_set_alpha(1);
	            
	            draw_set_text(f_p2, fa_center, fa_bottom, cc);
	            var cf = string(GLOBAL_CURRENT_FRAME + 1);
	        	var tx = string_width(cf) + ui(4);
	        	
	            draw_text_add(bar_line_x, ui(16), cf);
        	}
        #endregion
        
        if(inspecting && inspecting.drawAnimationTimeline != undefined) 
        	inspecting.drawAnimationTimeline(timeline_shift, bar_w, bar_h, timeline_scale);
        
        var ky = ui(12) + (bar_h - ui(12)) / 2;
        
        for( var i = 0, n = array_length(timeline_keys); i < n; i++ ) {
        	var key = timeline_keys[i];
        	var ks  = key.dopesheet_s? THEME.timeline_keyframe : THEME.timeline_key_empty;
        	var ka  = .55 + key.dopesheet_s * .25;
        	
        	draw_sprite_ui_uniform(ks, 0, key.dopesheet_x, ky, PROJECT.animationDisplay.keyframe_draw_scale, key.color, ka);
        }
        	
        BLEND_MULTIPLY
        draw_sprite_stretched(THEME.ui_panel, 0, 0, 0, timeline_w, timeline_h);
        BLEND_NORMAL
        surface_reset_target();
        
        var aa = .5 + animActive * .5;
        var cc = animActive? c_white : COLORS._main_icon;
        
        draw_surface_ext_safe(timeline_surface, bar_x, bar_y, 1, 1, 0, cc, aa);
        draw_sprite_stretched_ext( THEME.ui_panel, 1, bar_x, bar_y, bar_w, bar_h, CDEF.black );
        
        draw_sprite_stretched_ext(THEME.ui_panel, 1, bar_x, bar_y, bar_w, bar_h, COLORS.panel_frame_inner);
        if(IS_RENDERING)
	        draw_sprite_stretched_add( THEME.ui_panel, 1, bar_x, bar_y, bar_w, bar_h, COLORS._main_value_positive, .75);
    }
    
    function drawFrames() {
        var bar_total_w = GLOBAL_TOTAL_FRAMES * timeline_scale;
        var inspecting  = PANEL_INSPECTOR.getInspecting();
        var animActive  = PROJECT.isAnimated();
        
        var msx = mx - bar_x;
        var msy = my - bar_y;
        
        timeline_surface = surface_verify(timeline_surface, timeline_w, timeline_h);    
        surface_set_target(timeline_surface);    
        draw_clear_alpha(COLORS.panel_bg_clear, 0);
        
        draw_sprite_stretched(THEME.ui_panel_bg, 1, 0, 0, bar_w, bar_h);
        draw_sprite_stretched_ext(THEME.ui_panel_bg, 2, 0, 0, bar_w, bar_h, COLORS.panel_animation_timeline_blend, 1);
        
        if(IS_RENDERING) {
        	var _prg = CURRENT_FRAME / TOTAL_FRAMES;
        	draw_sprite_stretched_add(THEME.ui_panel_bg, 4, 0, 0, bar_w * _prg, bar_h, COLORS._main_value_positive, .35);
        }
        
    	var size = timeline_scale;
    	var amou = ceil(timeline_w / size) + 1;
    	var fram = floor(-timeline_shift / size);
    	var kx   = (fram + .5) * timeline_scale + timeline_shift;
    	
    	var pdw = ui(1);
    	var pdh = ui(2);
    	
    	var _ww = size  - pdw * 2;
    	var _hh = bar_h - pdh * 2;
    	
    	repeat(amou) {
    		var _x0 = kx;
    		var _x1 = _x0 + _ww;
    		var _y0 = pdh;
    		var _y1 = _y0 + _hh;
    		var  ta = .5;
    		
    		var hov = pHOVER && point_in_rectangle(msx, msy, _x0, 0, _x0 + size - 1, bar_h);
    		var hig = (fram + 1) % timeline_separate == 0;
    		var cc  = hig? COLORS._main_icon_light : COLORS._main_icon;
    		var ii  = 1 + (hig || (animActive && fram == GLOBAL_CURRENT_FRAME));
    		
    		if(fram >= 0 && fram < GLOBAL_TOTAL_FRAMES) {
	    		ta = 1;
	    		
	    		if(is(inspecting, Node)) {
		    		var _surf = array_safe_get(inspecting.preview_cache, fram);
		    		draw_surface_fit(_surf, _x0 + _ww / 2, _y0 + _hh / 2, _ww - ui(4), _hh - ui(4));
	    		}
	    		
	    		if(is(inspecting, Node) && inspecting.use_cache) { // cache
	                var cachcol = inspecting.getAnimationCacheExist(fram)? COLORS._main_value_positive : COLORS._main_value_negative;
	                draw_sprite_stretched_add(THEME.box_r2, ii, _x0, _y0, _ww, _hh, cachcol, .2);
		        }
    		} 
    		
    		if(animActive && fram == GLOBAL_CURRENT_FRAME) 
    			    draw_sprite_stretched_ext(THEME.box_r2, ii, _x0, _y0, _ww, _hh, COLORS._main_accent, 1);
    		if(hov) draw_sprite_stretched_add(THEME.box_r2, ii, _x0, _y0, _ww, _hh, c_white, ta * .3);
    		
    		BLEND_ADD
    		draw_set_color_alpha(COLORS.panel_animation_frame_divider, 1);
			draw_line(_x0-pdw*2, 0, _x0-pdw*2, bar_h);
    		
    		draw_set_text(f_p4, fa_right, fa_bottom, COLORS._main_text_sub, ta);
    		draw_text(_x1 - ui(3), _y1 - ui(2), fram + 1);
    		draw_set_alpha(1);
    		BLEND_NORMAL
    		
    		kx += size;
    		fram++;
    	}
    	
    	draw_set_alpha(1);
    	
        BLEND_MULTIPLY
        draw_sprite_stretched(THEME.ui_panel, 0, 0, 0, timeline_w, timeline_h);
        BLEND_NORMAL
        surface_reset_target();
        
        var aa = .5 + animActive * .5;
        var cc = animActive? c_white : COLORS._main_icon;
        
        draw_surface_ext_safe(timeline_surface, bar_x, bar_y, 1, 1, 0, cc, aa);
        draw_sprite_stretched_ext(THEME.ui_panel, 1, bar_x, bar_y, timeline_w, timeline_h, COLORS.panel_frame_inner);
        if(IS_RENDERING)
	        draw_sprite_stretched_add( THEME.ui_panel, 1, bar_x, bar_y, bar_w, bar_h, COLORS._main_value_positive, .75);
    }
    
    function drawAnimationSettings() {
    	var bSpr = THEME.button_hide_fill;
    	
        var m   = [mx, my];
        var bc  = COLORS._main_icon;
		var foc = pFOCUS;
		var hov = pHOVER;
        
        var bs = ui(24);
    	var by = h - bs - padding;
        var bx = w - bs - padding;
        
        var bt = __txt("panel_animation_animation_settings", "Animation settings");
        var b  = buttonInstant_Pad(bSpr, bx, by, bs, bs, m, hov, foc, bt, THEME.gear, 2, bc, 1, ui(6));
        if(b == 2) dialogPanelCall(new Panel_Animation_Setting(), x + bx + bs, y + by - padding, { anchor: ANCHOR.right | ANCHOR.bottom }); 
        
        if(!dopesheet_show) return;
        
        by -= bs + ui(4); if(by < 8) return;
        var b = buttonInstant_Pad(bSpr, bx, by, bs, bs, m, hov, foc, __txt("Animation Tools"), THEME.animation_timing, 2, bc, 1, ui(6));
        if(b == 2) {
        	var _dx = x + bx + ui(32);
        	var _dy = y + by - ui(8);
        	
        	var param = { x : _dx, y : _dy };
        	
        	menuCall("animation_tools", [
        		menuItem(__txt("panel_animation_scale_animation", "Scaler"),  function(d) /*=>*/ { 
        			dialogPanelCall(new Panel_Animation_Scaler(),  d.x, d.y, { anchor: ANCHOR.right | ANCHOR.bottom }); 
        		}).setParam(param),
        			
        		menuItem(__txt("panel_animation_clean_animation", "Cleaner"), function(d) /*=>*/ { 
        			dialogPanelCall(new Panel_Animation_Cleaner(), d.x, d.y, { anchor: ANCHOR.right | ANCHOR.bottom }); 
        		}).setParam(param),
        		
        		-1,	
        		
        		menuItem(__txt("panel_animation_analyze", "Analyze..."), function(d) /*=>*/ { 
        			dialogPanelCall(new Panel_Animation_Analyze_Settings(), d.x, d.y, { anchor: ANCHOR.right | ANCHOR.bottom }); 
        		}).setParam(param),
        			
    		], _dx, _dy);
        
        }
        
        var max_y = by - ui(4); 
        if(by < bs) return;
        
        var scis = gpu_get_scissor();
        var sidh = ui(16);
        gpu_set_scissor(bx, 0, bs + padding, max_y);
        hov = hov && point_in_rectangle(mx, my, bx, 0, w, max_y);
        by  = padding - sidebar_y;
        
        if(mouse_rpress(hov && foc)) menuCallGen("animation_sidebar_context");
        
        var _side_b = menuItems_gen("animation_sidebar");
        for( var i = 0, n = array_length(_side_b); i < n; i++ ) {
			var _menu = _side_b[i];
			if(_menu == -1) {
				draw_set_color(CDEF.main_mdblack);
				draw_line_width(bx, by + ui(3), bx + bs, by + ui(3), 2);
				
				by   += ui(8);
				sidh += ui(8);
				continue;
			} 
			
			_menu.draw(bx, by, bs, bs, m, hov, foc, "", ui(6));
			by   += bs + ui(2);
			sidh += bs + ui(2);
		}
		
		gpu_set_scissor(scis);
		
		if(hov && MOUSE_WHEEL != 0) 
			sidebar_y_to = clamp(sidebar_y - MOUSE_WHEEL * ui(32), 0, max(0, sidh - max_y));
		sidebar_y = lerp_float(sidebar_y, sidebar_y_to, 5);
    }
    
    function drawAnimationControl() {
        var mini = w < ui(348);
    	var pad  = ui(6);
        
        var amo = array_length(control_buttons);
        var bx, by;
    	var bs = ui(28);
        
        if(dopesheet_show) {
        	bx = tool_width / 2 - (bs + ui(4)) * amo / 2 + pad;
        	by = h - pad - timeline_h + (timeline_h - bs) / 2;
        	
        } else {
        	// bs = h - ui(12);
        	bx = tool_width / 2 - (bs + ui(4)) * amo / 2 + pad;
        	by = h - ui(6) - timeline_h + (timeline_h - bs) / 2;
        }
        
        var col = floor((w - pad) / (bs + ui(4)));
    	var row = ceil(amo / col);
    	
        if(col < 1) return;
        
        var ss = THEME.button_hide_fill;
        var m  = [mx, my];
        
        var focus = pFOCUS && !GLOBAL_IS_RENDERING;
        var hover = pHOVER && !GLOBAL_IS_RENDERING;
        
        for( var i = 0; i < row; i++ ) {
            var colAmo = min(amo - i * col, col);
            if(mini) bx = w / 2 - (bs + ui(4)) * colAmo / 2;
            
            for( var j = 0; j < colAmo; j++ ) {
                var ind = i * col + j;
                if(ind >= amo) return;
                
                var but = control_buttons[ind];
                var txt = but[0];
                if(txt == -1) txt = PROJECT.animator.is_playing? tooltip_pause : tooltip_resume;
                
                var sid = but[1];
                if(sid == -1) sid = !PROJECT.animator.is_playing;
                
                var bcc = GLOBAL_IS_RENDERING? COLORS._main_icon_dark : but[2];
                if(bcc == -1) bcc = PROJECT.animator.is_playing? COLORS._main_accent : COLORS._main_icon;
            	
                if(buttonInstant_Pad(ss, bx, by, bs, bs, m, hover, focus, txt, THEME.sequence_control, sid, bcc, 1, ui(8)) == 2)
                    but[3]();
            
                bx += bs + ui(4);
            }
            
            by -= bs + ui(4);
        }
        
        if(mini) {
            var y0 = padding;
            var y1 = by + bs - ui(4);
            var cy = (y0 + y1) / 2;
            
            if(y1 - y0 < 12) return;
            
            draw_sprite_stretched(THEME.ui_panel_bg, 1, padding, y0, w - padding*2, y1 - y0);
            
            var pw = w - padding * 2;
            var px = padding + pw * (GLOBAL_CURRENT_FRAME / GLOBAL_TOTAL_FRAMES);
            draw_set_color(COLORS._main_accent);
            draw_line(px, y0, px, y1);
            
            if(point_in_rectangle(mx, my, padding, y0, w - padding*2, y1) && timeline_stretch == 0) {
                if(mouse_lclick(pFOCUS)) {
                    var rfrm = (mx - padding) / (w - padding*2) * GLOBAL_TOTAL_FRAMES;
                    if(!key_mod_press(KCONTROL)) rfrm = clamp(rfrm, 0, GLOBAL_TOTAL_FRAMES - 1); // clamp to animating region
                    PROJECT.animator.setFrame(rfrm);
                }
            }
            
            var txt = $"{GLOBAL_CURRENT_FRAME + 1}/{GLOBAL_TOTAL_FRAMES}";
            
            if(y1 - y0 < ui(40)) {
                draw_set_text(f_p1, fa_left, fa_center, COLORS._main_text_sub);
                draw_text_add(ui(16), cy, __txt("Frame"));
                
                draw_set_text(f_p1, fa_right, fa_center, PROJECT.animator.is_playing? COLORS._main_accent : COLORS._main_text_sub);
                draw_text_add(w - ui(16), cy, txt);
                
            } else {
                draw_set_text(f_p1, fa_center, fa_center, COLORS._main_text_sub);
                draw_text_add(w / 2, cy - ui(12), __txt("Frame"));
            
                draw_set_text(f_h5, fa_center, fa_center, PROJECT.animator.is_playing? COLORS._main_accent : COLORS._main_text_sub);
                draw_text_add(w / 2, cy + ui(6), txt);
            }
        }
    }
    
    function drawContent(panel) {
        draw_clear_alpha(COLORS.panel_bg_clear, 1);
        if(!PROJECT.active) return;
        
        if(project != PROJECT) keyframe_selecting = [];
        project = PROJECT;
        setDimension();
        getTimelineContent();
        
        timeline_display = true;
        
        if(w >= ui(348)) {
        	timeline_display = !timeline_frame || timeline_scale < ui(24);
        	
            if(timeline_display) drawTimeline();
            else drawFrames();
            timelineScrub();
            
            if(dopesheet_show) drawDopesheet();
        	drawAnimationSettings();
        }
        
        var animActive  = PROJECT.isAnimated();
        drawAnimationControl();
        
        if(timeline_show_time != undefined) {
            setTOOLTIP($"{__txt("Frame")} {floor(timeline_show_time)+1}");
            setHOTKEY("Timeline Scrubbing", [ Key(,MOD_KEY.ctrl), "Unclamp" ], [ Key(,MOD_KEY.alt), "In-between" ]);
            timeline_show_time = undefined;
        }
        
        if(do_resetView) {
        	resetView();
        	do_resetView = false;
        }
    }
    
    ////- Actions
	
    static setKeyEase = function(_side = 0, _type = 0) {
    	if(_side == 0) {
    		switch(_type) {
	    		case 0 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_in_type = CURVE_TYPE.linear;     k.ease_in = [0, 1]; }); break;
				case 1 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_in_type = CURVE_TYPE.bezier;     k.ease_in = [1, 1]; }); break;
				case 2 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_in_type = CURVE_TYPE.bezier;     k.ease_in = [1, 2]; }); break;
				case 3 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_in_type = CURVE_TYPE.bezier;     k.ease_in = [0, 0]; }); break;
				case 4 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_in_type = CURVE_TYPE.cut;        k.ease_in = [0, 0]; }); break;
				case 5 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { 
					k.ease_in_type  = CURVE_TYPE.catmulrom; k.ease_in  = [0, 0]; 
					k.ease_out_type = CURVE_TYPE.catmulrom; k.ease_out = [0, 0];
				}); break;
    		}
    		
    	} else {
    		switch(_type) {
	    		case 0 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_out_type = CURVE_TYPE.linear;    k.ease_out = [0, 0]; }); break;
				case 1 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_out_type = CURVE_TYPE.bezier;    k.ease_out = [1, 0]; }); break;
				case 2 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_out_type = CURVE_TYPE.bezier;    k.ease_out = [1,-1]; }); break;
				case 3 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_out_type = CURVE_TYPE.bezier;    k.ease_out = [0, 1]; }); break;
				case 4 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { k.ease_out_type = CURVE_TYPE.cut;       k.ease_out = [0, 0]; }); break;
				case 5 : array_foreach(keyframe_selecting, function(k,i) /*=>*/ { 
					k.ease_in_type  = CURVE_TYPE.catmulrom; k.ease_in  = [0, 0]; 
					k.ease_out_type = CURVE_TYPE.catmulrom; k.ease_out = [0, 0];
				}); break;
    		}
    		
    	}
    }
    
    function setSelectingKeyColor(c) { 
        __temp_color = c;
        array_foreach(keyframe_selecting, function(k,i) /*=>*/ {return k.setColor(__temp_color)});
    }
    
    function toggleDopesheet() {
    	 if(panel.parent) {
    		var pd = panel.padding * 2;
    		var hh = h > min_h + pd? min_h + pd : expands_h + pd;
    		panel.parent.resplit_v(undefined, hh);
    	}
    }
	
	function resetView() {
		var _firstFrame = 0;
		var _range      = GLOBAL_TOTAL_FRAMES - _firstFrame;
		
		if(resetView_region && PROJECT.animator.region_selecting) {
			_firstFrame = -PROJECT.animator.region_selecting.frameStart;
			_range = PROJECT.animator.region_selecting.frameEnd + _firstFrame;
		}
		
		var _sca = timeline_w / (_range + 3);
		    _sca = clamp(_sca, timeline_scale_min, timeline_scale_max);
		var _shf = _sca * (_firstFrame + 1);
		
		timeline_scale    = _sca;
		timeline_shift    = _shf;
		timeline_shift_to = _shf;
		resetView_region  = !resetView_region;
	}
	
    function focusTimeline() {
    	var bar_line_x  = (GLOBAL_CURRENT_FRAME + 1) * timeline_scale;
    	var bar_line_sx = bar_line_x + timeline_shift;
    	
    	if(bar_line_sx < 0 || bar_line_sx > bar_w) {
    		timeline_shift_to = bar_w / 2 - bar_line_x;
    		timeline_shift    = timeline_shift_to;
    	}
    }
    
    function newFolder() { PROJECT.timelines.addItem(new timelineItemGroup()); }
    
    function toggleNodeNameType(_d=1) { PROJECT.animationDisplay.node_name_type  = (PROJECT.animationDisplay.node_name_type + _d + 3) % 3; }
    function toggleNodeLabel()        { PROJECT.animationDisplay.show_nodes      = !PROJECT.animationDisplay.show_nodes;                   }
    function toggleViewContext()      { PROJECT.animationDisplay.view_context    = (PROJECT.animationDisplay.view_context + 1) % 4;        }
    function toggleKeyframeOverride() { PREFERENCES.panel_animation_key_override = !PREFERENCES.panel_animation_key_override;              }
    function toggleOnionSkin()        { PROJECT.onion_skin.enabled               = !PROJECT.onion_skin.enabled;                            }
}