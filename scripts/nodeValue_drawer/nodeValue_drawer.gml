enum INSP_VIEW_MODE { compact, spacious }

function drawWidgetInit() {
	anim_toggling = false;
	anim_hold     = noone;
	visi_hold     = noone;
	fav_hold      = noone;
	ins_hold      = noone;
	reset_hold    = noone;
	def_hold      = noone;
	
	juncHover     = undefined;
	contentPane   = undefined;
	segOffset     = false;
	
	widgPrevX     = 0;
	widgNameX     = 0;
	widgPrevW     = 0;
	
	min_w      = ui(160);
	viewMode   = PREFERENCES.inspector_view_default;
	drawParam  = new widgetParam(0,0,1,1,0);
	fetchParam = new widgetParam(0,0,1,1,0);
	
	tooltip_loop_type = new tooltipSelector(__txt("panel_animation_looping_mode", "Looping mode"), global.junctionEndName);
}

function drawWidget(xx, yy, ww, _m, _jun, global_var = true, _hover = false, _focus = false, 
	_scrollPane = noone, rx = 0, ry = 0, _ID = undefined, _blend = c_white) { 
		
	#region data
		var _viewSpac = viewMode == INSP_VIEW_MODE.spacious;
		var _input    = _jun.connect_type == CONNECT_TYPE.input;
		var _hasInst  = _jun.hasInstance();
		var _useInst  = _jun.useInstance();
		
		var jun = _useInst? _jun.getInstance() : _jun;
		
		var _font     = _viewSpac? f_p2 : f_p3;
		var breakLine = _viewSpac || jun.expUse;
		var mbRight   = true;
		
		var lb_h  = line_get_height(_font, 4 + viewMode * 2);
		var lb_y  = yy + lb_h / 2;
		var cHov  = false;
		
		var _name     = jun.getName();
		var dispName  = _name;
		var wid       = jun.getEditWidget();
		var _showVal  = jun.showValue();
		var _boxColr  = jun.widgetBoxColor;
		
		var _reqfail  = jun.required && !jun.requirementPass();
		
		if(is(_showVal, ArrayObject) && _showVal.drawWidget) 
			wid = _showVal.drawWidget;
		
		if(_ID != undefined) {
			var _map = jun.editWidgetMap;
			if(!has(_map, _ID)) _map[$ _ID] = wid.clone();
			wid = _map[$ _ID];
		}
		
		if(is(wid, widget)) {
			breakLine = breakLine || wid.always_break_line;
		
			switch(instanceof(wid)) {
				case "matrixGrid"      : breakLine = breakLine || wid.size[0] > 5; break;
				case "outputStructBox" : breakLine = breakLine || wid.expand;      break;
			}
		}
	#endregion
	
	#region left buttons
		var bs   = _viewSpac? ui(20) : ui(15);
		var ics  = _viewSpac? .9 : .75;
		var butx = xx + bs/2;
		var lb_x = xx + bs/2 + bs;
		var padx = ui(12 + 4 * _viewSpac);
		
		if(mouse_lrelease()) {
			anim_hold  = noone;
			visi_hold  = noone;	
			fav_hold   = noone;	
			ins_hold   = noone;	
			reset_hold = noone;	
			def_hold   = noone;	
		}
		
		draw_set_font(_font);
		var ds_w  = jun.node.inspector_pad_label ?? string_width(dispName);
		var lb_w  = ds_w + padx + ui(4);
		var conn  = _input? jun.hasJunctionFrom() : jun.hasJunctionTo();
		
		var dKey = PREFERENCES.inspector_draw_key;
		var aspr = dKey? THEME.timeline_keyframe : THEME.animate_clock;
		var drawLeft = dKey? juncHover == _jun : true;
		var cirAA    = .3;
		
		if(_input) {
			if(conn) { // Connected
				var index = 2;
				var cc    = COLORS._main_accent;
				var _hov  = _hover && point_in_circle(_m[0], _m[1], butx, lb_y, bs / 2);
				
				draw_sprite_ui_uniform(THEME.animate_clock, index, butx, lb_y, ics, cc, .8 + .2 * _hov);
				
				if(_hov) {
					mbRight = false;
					cHov    = true;
					
					draw_sprite_ui_uniform(THEME.animate_clock, index, butx, lb_y, ics, index == 2? COLORS._main_accent : c_white, 1);
					
					if(_input) {
						setTOOLTIP(__txt("panel_inspector_link", "Connected"));
						if(mouse_rpress(_focus))
							jun.removeFrom();
					}
				}
				
			} else if(jun.isAnimable() && !jun.expUse) { // Animation
				var index = jun.is_anim;
				var cc    = jun.is_anim? COLORS._main_value_positive : COLORS._main_icon_light;
				var _hov  = _hover && point_in_circle(_m[0], _m[1], butx, lb_y, bs / 2);
				
				if(drawLeft || jun.is_anim)
					draw_sprite_ui_uniform(aspr, dKey? 0:index, butx, lb_y, ics, cc, .8 + .2 * _hov);
				else 
					draw_sprite_ui_uniform(THEME.circle_16, 0, butx, lb_y, ics * .4, COLORS._main_icon, cirAA);
				
				if(_hov) {
					mbRight = false;
					cHov    = true;
					
					if(anim_hold != noone) 
						jun.setAnim(anim_hold, true);
					
					draw_sprite_ui_uniform(aspr, dKey? 0:index, butx, lb_y, ics, index == 2? COLORS._main_accent : c_white, 1);
					setTOOLTIP(__txt("panel_inspector_toggle_anim", "Toggle Animation"));
							
					if(mouse_lpress(_focus)) {
						jun.setAnim(!jun.is_anim, true);
						anim_hold = jun.is_anim;
					}
					
					if(mouse_rpress(_focus)) jun.inspector_timeline = !jun.inspector_timeline;
				}
				
			} else if(!dKey) {
				draw_sprite_ui_uniform(aspr, conn * 2, butx, lb_y, ics, conn? COLORS._main_accent : COLORS._main_icon_light, .3);
				
			}
		}
		
		lb_w += bs;
		
		if(!global_var) { // Visibility / Expression / Fav / Override
			butx += bs;
			lb_x += bs;
			lb_w += bs;
			
			var _visi = conn? 2 : jun.isVisible();
			var  hov  = _hover && point_in_circle(_m[0], _m[1], butx, lb_y, bs / 2);
			
			var  aa = _visi || hov? 1 : .8;
			var  cc = _visi? jun.color_display : COLORS._main_icon_light;
			
			if(dKey) {
				var _bgS = THEME.node_junctions_bg;
				var _fgS = THEME.node_junctions_outline;
				
				var _cbg = jun.draw_bg;
				var _cfg = jun.custom_color ?? jun.draw_fg;
				
				if(_visi) {
					draw_sprite_ui_uniform(_bgS, jun.type, butx, lb_y, ics*.7, _cbg, aa);
					gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_one);
					draw_sprite_ui_uniform(_fgS, jun.type, butx, lb_y, ics*.7, _cfg, aa);
					gpu_set_blendmode(bm_normal);
					
				} else if(drawLeft)
					draw_sprite_ui_uniform(_bgS, jun.type, butx, lb_y, ics*.5, COLORS._main_icon_light, aa);
				else 
					draw_sprite_ui_uniform(THEME.circle_16, 0, butx, lb_y, ics * .4, COLORS._main_icon, cirAA);
				
			} else {
				draw_sprite_ui_uniform(THEME.junc_visible, _visi, butx, lb_y, ics, cc, aa);
			}
			
			if(hov) {
				mbRight = false;
				cHov    = true;
				
				if(visi_hold != noone && jun.visible_manual != visi_hold) {
					jun.setVisibleManual(visi_hold);
					jun.node.refreshNodeDisplay();
				}
				
				if(!dKey) draw_sprite_ui_uniform(THEME.junc_visible, _visi, butx, lb_y, ics, cc, 1);
				setTOOLTIP(__txt("Visibility"));
				
				if(mouse_lpress(_focus)) {
					jun.setVisibleManual(_visi? -1 : 1);
					visi_hold = jun.visible_manual;
				}
			}
			
			if(_input && PREFERENCES.widget_draw_favourite) {
				butx += bs;
				lb_x += bs;
				lb_w += bs;
				
				var cc = jun.favorited? CDEF.yellow : COLORS._main_icon_light;
				var aa = jun.favorited? 1 : .8;
				var ii = dKey? 1 : jun.favorited;
				var ss = dKey? ics * .9 : ics;
				
				if(drawLeft || jun.favorited)
					draw_sprite_ui_uniform(THEME.favorite, ii, butx, lb_y, ss, cc, aa);
				else 
					draw_sprite_ui_uniform(THEME.circle_16, 0, butx, lb_y, ics * .4, COLORS._main_icon, cirAA);
				
				if(_hover && point_in_circle(_m[0], _m[1], butx, lb_y, bs / 2)) {
					mbRight = false;
					cHov    = true;
					
					if(fav_hold != noone)
						jun.setFavourite(fav_hold);
					
					draw_sprite_ui_uniform(THEME.favorite, ii, butx, lb_y, ss, cc, 1);
					setTOOLTIP(__txt("Favorite"));
					
					if(mouse_lpress(_focus))
						jun.setFavourite(!jun.favorited);
				}
			}
			
			if(_hasInst) {
				butx += bs;
				lb_x += bs;
				lb_w += bs;
				
				var over = _jun.attributes.override_instance;
				var cc   = over? COLORS._main_accent : c_white;
				var aa   = over? 1 : .8;
				var iss  = _viewSpac? .75 : .5;
				
				if(drawLeft || over)
					draw_sprite_ui_uniform(THEME.instance_override, over, butx, lb_y, iss, cc, aa);
				else 
					draw_sprite_ui_uniform(THEME.circle_16, 0, butx, lb_y, ics * .4, COLORS._main_icon, cirAA);
					
				if(_hover && point_in_circle(_m[0], _m[1], butx, lb_y, bs / 2)) {
					mbRight = false;
					cHov    = true;
					
					if(ins_hold != noone && over != ins_hold) {
						_jun.attributes.override_instance = ins_hold;
						_jun.node.triggerRender();
						jun = _jun.useInstance()? _jun.getInstance() : _jun;
					}
					
					draw_sprite_ui_uniform(THEME.instance_override, over, butx, lb_y, iss, cc, 1);
					setTOOLTIP(__txt("Override"));
					
					if(mouse_lpress(_focus)) {
						_jun.attributes.override_instance = !_jun.attributes.override_instance;
						_jun.node.triggerRender();
						jun = _jun.useInstance()? _jun.getInstance() : _jun;
						
						ins_hold = _jun.attributes.override_instance;
					}
				}
			}
		} // Visibility & Expression
			
		var cc = COLORS._main_text;
		if(jun.expUse) {
			var expValid = jun.expTree != noone && jun.expTree.validate();
			cc = expValid? COLORS._main_value_positive : COLORS._main_value_negative;
		}
		
		if(jun.is_anim)           cc = COLORS._main_value_positive;
		if(jun.hasJunctionFrom()) cc = COLORS._main_accent;
		
		if(jun.color != -1) {
			lb_x += ui( 4); lb_w += ui( 4);
			draw_sprite_ui_uniform(THEME.timeline_color, 1, lb_x, lb_y, .5, jun.color);
			lb_x += ui(10); lb_w += ui(10);
		}
		
		if(!jun.active) {
			draw_set_text(_font, fa_left, fa_center, COLORS._main_text_sub_inner);
			draw_text_add(lb_x, lb_y - ui(2), dispName);
			
			if(jun.inactive_tooltip != "") {
				var tx = xx + ui(40) + ds_w + ui(16);
				var ty = lb_y - ui(1);
				
				if(_hover && point_in_circle(_m[0], _m[1], tx, ty, ui(10))) {
					cHov  = true;
					
					setTOOLTIP(jun.inactive_tooltip);
					draw_sprite_ui(THEME.info, 0, tx, ty,,,, COLORS._main_icon_light, 1);
				} else 
					draw_sprite_ui(THEME.info, 0, tx, ty,,,, COLORS._main_icon_light, 0.75);
			}
			
			return [ lb_h, true, cHov, false, lb_x, lb_w ];
		}
	#endregion
	
	#region section
		var cs = ui(12);
		
		if(jun.isSection) {
			var coll = jun.sectionCollapse;
			
			var cx = lb_x + cs / 2 - ui(2);
			var cy = yy + lb_h / 2;
			var hv = _hover && point_in_rectangle(_m[0], _m[1], cx - cs/2, yy, cx + cs/2, yy + lb_h);
			var sc = hv? COLORS._main_icon_light : COLORS._main_icon;
			
			draw_sprite_ui(THEME.arrow, (!coll) * 3, cx, cy, 1, 1, 0, sc);
			if(hv && mouse_lpress(_focus)) 
				jun.sectionCollapse = !jun.sectionCollapse;
				
			lb_x += cs + ui(2);
			
		} else if(segOffset) {
			lb_x += cs + ui(2);
			if(cc == COLORS._main_text)
				cc = COLORS._main_text_sub;
		}
	#endregion
	
	#region draw name
		if(_reqfail) cc = COLORS._main_value_negative;
		draw_set_text(_font, fa_left, fa_center, cc);
		
		var lbHov = _hover && point_in_rectangle(_m[0], _m[1], lb_x - padx / 2, yy, lb_x + ds_w + padx, yy + lb_h);
		if(lbHov) {
			if(_reqfail) setTOOLTIP(__txt("Required"));
			draw_sprite_stretched_ext(THEME.box_r2, 0, lb_x - padx / 2, yy, ds_w + padx, lb_h, COLORS._main_icon_dark, .5);
		}
        
        widgNameX = lb_x;
		draw_text_add(lb_x, lb_y, dispName);
		var dtx1 = lb_x + ds_w;
		
		if(_input && jun.is_modified) {
			draw_set_color(COLORS._main_accent);
			draw_text_add(lb_x + ds_w, lb_y, "*");
			dtx1 += ui(8);
		}
		var _tip = jun.tooltip;
		
		if(_tip != "") { // Tooltip
			var tcs = _viewSpac? .75 : .6;
			var tx  = dtx1 + ui(16) * tcs;
			var ty  = lb_y;
			var aa  = .75;
			var cc  = COLORS._main_icon_light;
			
			var tipTitle = _tip;
			if(jun.tooltipData != undefined)
				tipTitle = jun.tooltipData.title + "...";
			
			if(_hover && point_in_circle(_m[0], _m[1], tx, ty, ui(10))) {
				cHov = true;
				aa   = 1;
				
				if(is_string(tipTitle))
					setTOOLTIP(tipTitle);
				
				if(!is_string(_tip)) {
					cc = COLORS._main_accent;
					CURSOR = cr_handpoint;
					
					if(mouse_lpress(_focus)) {
						if(is_callable(_tip)) _tip();
						else dialogCall(_tip);
					}
				}
			} 
			
			draw_sprite_ui(THEME.info_light, 0, tx, ty, tcs, tcs, 0, cc, aa);
			lb_w += ui(24) * tcs;
		}
	#endregion
	
	#region right buttons
		var hv = _hover;
		var fc = _focus;
		
		var bb = THEME.button_hide_fill;
		var bx = xx + ww;
		var by = lb_y - bs/2;
		var b;
		
		if(_input) { 
			if(jun.is_anim) { // Keyframe
				var buttons = breakLine? PREFERENCES.widget_exp_draw_order_anim : PREFERENCES.widget_draw_order_anim;
				var kfCurr  = jun.animationCurrentKey();
				var kfFocus = kfCurr != undefined;
				
				for( var i = array_length(buttons) - 1; i >= 0; i--) {
					var _widgetButton = buttons[i];
					
					switch(_widgetButton) {
						case "Next Key" :
							bx  -= bs; b = buttonInstant_Pad(bb, bx, by, bs, bs, _m, hv, fc, "", THEME.prop_keyframe, 2); bx -= ui(4);
							cHov = cHov || b;
							if(b == 2) jun.animationGotoAfter();
							break;
							
						case "Toggle Key" :
							_boxColr = kfFocus? COLORS._main_value_positive : (jun.widgetBoxColor ?? c_white);
							var  cc  = kfFocus? COLORS._main_value_positive : COLORS._main_icon;
							var _tlp = kfFocus? __txt("panel_inspector_remove_key", "Remove keyframe") : 
							                    __txt("panel_inspector_add_key", "Add keyframe");
							bx  -= bs; b = buttonInstant_Pad(bb, bx, by, bs, bs, _m, hv, fc, _tlp, THEME.prop_keyframe, 1, cc); bx -= ui(4);
							cHov = cHov || b;
							if(b == 2) jun.animationToggleKey();
							break;
							
						case "Previous Key" :
							bx  -= bs; b = buttonInstant_Pad(bb, bx, by, bs, bs, _m, hv, fc, "", THEME.prop_keyframe, 0); bx -= ui(4);
							cHov = cHov || b;
							if(b == 2) jun.animationGotoBefore();
							break;
							
						case "Loop" :
							tooltip_loop_type.index = jun.on_end;
						
							_tlp = tooltip_loop_type;
							bx  -= bs; b = buttonInstant_Pad(bb, bx, by, bs, bs, _m, hv, fc, _tlp, THEME.prop_on_end, jun.on_end); bx -= ui(4);
							cHov = cHov || b;
							
							var p = sprite_get_number(THEME.prop_on_end);
							if(b == 1 && key_mod_press(SHIFT) && MOUSE_WHEEL != 0)   
								jun.on_end = (jun.on_end + sign(MOUSE_WHEEL) + p) % p;
							if(b == 2) mod_inc_mf0 jun.on_end mod_inc_mf1 jun.on_end mod_inc_mf2  p mod_inc_mf3;
							break;
							
						case "Driver" :
							var bt = __txt("Driver");
							var bh = kfFocus && _hover;
							var ba = .25 + kfFocus * .55;
							var cc = kfFocus? (kfCurr.driverObject != undefined? COLORS._main_accent : COLORS._main_icon_light) : COLORS._main_icon;
							bx  -= bs; 
							b    = buttonInstant(bb, bx, by, bs, bs, _m, bh, _focus, bt, THEME.driver, 0, cc, ba, ics * .7); 
							bx  -= ui(4);
							cHov = cHov || b;
							
							if(b == 2) {
								var dia = new Panel_Keyframe_Driver().setKeyLock(kfCurr);
								dia.auto_pin = false;
								dialogPanelCall(dia, rx + bx + ui(4) + bs, ry + by + bs, { anchor: ANCHOR.right | ANCHOR.top });
							}
							
							break;
					}
				}
				
			} else {
				var buttons = breakLine? PREFERENCES.widget_exp_draw_order : PREFERENCES.widget_draw_order;
				_boxColr = jun.widgetBoxColor ?? c_white;
				
				for( var i = array_length(buttons) - 1; i >= 0; i--) {
					var _widgetButton = buttons[i];
					
					switch(_widgetButton) {
						case "Set Default" :
							var bt = __txt("panel_inspector_default", "Set default");
							var bh = _hover;
							var ba = .25 + jun.is_modified * .55 + (jun.def_preset * .5);
							var cc = COLORS._main_icon_light;
							
							bx  -= bs; 
							b    = buttonInstant(bb, bx, by, bs, bs, _m, bh, _focus, bt, THEME.icon_default, 0, cc, ba, ics); 
							bx  -= ui(4);
							cHov = cHov || b;
							
							if(b == 1 && def_hold && jun.is_modified) 
								jun.setDefault();
								
							if(b == 2) {
								jun.setDefault();
								def_hold = true;
							}
							
							if(b == 3) {
								mbRight = false;
								menuCall("", [ 
									new MenuItem(__txt("Edit Default") + "...", function(j) /*=>*/ {return dialogPanelCall(new Panel_Default_Editor(j.node))}).setParam(jun), 
									new MenuItem(__txt("Remove Default"), function(j) /*=>*/ {return j.clearDefault()}).setParam(jun), 
								]);
							}
							break;
						
						case "Reset" : 
							var bt = __txt("panel_inspector_reset", "Reset");
							var ba = .25 + jun.is_modified * .55;
							var bh = jun.is_modified && _hover;
							var cc = COLORS._main_icon_light;
							
							bx  -= bs; 
							b    = buttonInstant(bb, bx, by, bs, bs, _m, bh, _focus, bt, THEME.refresh_16, 0, cc, ba, ics); 
							bx  -= ui(4);
							cHov = cHov || b;
							
							if(b == 1 && reset_hold != noone && reset_hold != jun && jun.is_modified) 
								jun.resetValue();
								
							if(b == 2) {
								jun.resetValue();
								reset_hold = jun;
							}
							break;
						
						case "Expression":
							var ic_b = c_white;
							var bt = __txt("panel_inspector_use_expression", "Use expression");
							
							bx  -= bs; 
							b    = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, bt, THEME.node_use_expression, jun.expUse, ic_b, .8, ics); 
							bx  -= ui(4);
							cHov = cHov || b;
							
							if(b == 2) {
								jun.setUseExpression(!jun.expUse);
								if(!jun.expUse) widget_reset();
							}
							break;
							
						case "Bypass" : 
							var bypas = jun.getBypassJunc();
							if(!bypas) break;
							
							var ic_b = jun.bypass_use? COLORS._main_accent : c_white;
							var t  = __txt("Bypass");
							var si = jun.bypass_use;
							
							bx  -= bs; 
							b    = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, t, THEME.junction_bypass, si, ic_b, .8, ics); 
							bx  -= ui(4);
							cHov = cHov || b;
							
							if(b == 2) {
								jun.setBypass(!jun.bypass_use); 
								jun.node.refreshNodeDisplay();
							}
							break;
							
						case "Favourite" : 
							var ic_b = jun.favorited? CDEF.yellow : COLORS._main_icon;
							var t  = __txt("Favourite");
							
							bx  -= bs; 
							b    = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, t, THEME.favorite, jun.favorited, ic_b, .8, ics); 
							bx  -= ui(4);
							cHov = cHov || b;
							
							if(b == 2) {
								jun.favorited = !jun.favorited;
								var proj = jun.node.project;
								if(jun.favorited) 
									 array_push_unique(proj.favoritedValues, jun);
								else array_remove(proj.favoritedValues, jun);
							}
							break;
							
					}
				}
				
				if(!global_var && breakLine) {
					if(jun.expUse) {
						var cc = NODE_DROPPER_TARGET == jun? COLORS._main_value_positive : c_white;
						var bt = __txt("panel_inspector_dropper", "Node Dropper");
						bx  -= bs; b  = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, bt, THEME.node_dropper, 0, cc, .8, ics); bx -= ui(4);
						cHov = cHov || b;
						if(b == 2) NODE_DROPPER_TARGET = NODE_DROPPER_TARGET == jun? noone : jun;
						
						var cc = c_white;
						var bt = __txt("Disable Expression");
						bx  -= bs; b  = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, bt, THEME.node_use_expression, 1, cc, .8, ics); bx -= ui(4);
						cHov = cHov || b;
						if(b == 2) jun.setUseExpression(false);
						
					}
					
					if(jun.expUse || is(wid, textArea)) {
						var cc = jun.popup_dialog == noone? c_white : COLORS._main_value_positive;
						var t  = __txt("panel_inspector_pop_text", "Pop up Editor");
						bx  -= bs; b = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, t, THEME.text_popup, 0, cc, .8, ics); bx -= ui(4);
						cHov = cHov || b;
						if(b == 2) {
							var _editor = undefined;
							
							if(jun.expUse)	_editor = new Panel_Text_Editor(jun.getExpresstionEditor(), function() /*=>*/ {return context.expression}, jun);
							else			_editor = new Panel_Text_Editor(wid, function() /*=>*/ {return context.showValue()}, jun);
							
							_editor.editor.display_data = jun.display_data;
							jun.popup_dialog = dialogPanelCall(_editor);
							if(jun.popup_dialog) jun.popup_dialog.title = $"{jun.node.name} - {_name}";
						}
						
						var cc = c_white;
						var t  = __txt("PCX Reference");
						bx  -= bs; b = buttonInstant(bb, bx, by, bs, bs, _m, hv, fc, t, THEME.info_light, 0, cc, .8, ics); bx -= ui(4);
						cHov = cHov || b;
						if(b == 2) dialogPanelCall(new Panel_Code_Reference(global.pcx_function_list));
						
					}
					
				}
				
				if(RANDOMIZER_ACTIVE != undefined) {
					bx  -= bs;
					if(jun.randomizable) {
						var _rand = PROJECT.randomizer;
						var _ran  = _rand.hasValue(jun);
						
						var bt = _ran? __txt("Remove Randomizer") : __txt("Add to Randomizer");
						var bc = _ran? COLORS._main_accent : COLORS._main_icon_light;
						
						b = buttonInstant_Pad(bb, bx, by, bs, bs, _m, hv, fc, bt, THEME.icon_random, 0, bc, 1, ui(2)); 
						cHov = cHov || b;
						
						if(b == 2) {
							if(_ran) _rand.removeValue(jun);
							else {
								_rand.addTrack(new Project_Randomizer_Value(jun));
								RANDOMIZER_ACTIVE.editing = true;
							}
						}
					}
					bx -= ui(4);
				}
			}
			
		}
	#endregion
	
	if(!is(wid, widget)) return [ lb_h, mbRight, cHov, lbHov, lb_x, lb_w ];
	
	#region draw widget
		wid.junction = jun;
		
		var labelWidth = max(lb_w, min(ww * .4, ui(200)));
		
		var editBoxX = xx	+ !breakLine * labelWidth;
		var editBoxY =  breakLine? yy + lb_h + ui(4) : yy;
		var editBoxW = (breakLine? xx + ww : bx) - editBoxX;
		var editBoxH =  breakLine? TEXTBOX_HEIGHT : lb_h;
		
		var _widH    = breakLine? editBoxH : 0;
		
		if(jun.expUse) {
			var expValid = jun.expTree != noone && jun.expTree.validate();
			var expEdit  = jun.getExpresstionEditor();
			if(!is(expEdit, widget)) return [ lb_h, true, cHov, lbHov, lb_x, lb_w ];
			
			expEdit.boxColor = expValid? COLORS._main_value_positive : COLORS._main_value_negative;
			expEdit.rx = rx;
			expEdit.ry = ry;
			
			expEdit.setFocusHover(_focus, _hover);
			if(_focus) expEdit.register(_scrollPane);
			
			var wd_h = expEdit.draw(editBoxX, editBoxY, editBoxW, editBoxH, jun.expression, _m);
			_widH = wd_h + ui(4);
			
			var hvWid = expEdit.inBBOX(_m);
			cHov  = cHov  || hvWid;
			lbHov = lbHov && !hvWid;
			
			var un = jun.unit;
			if(un.reference != noone) {
				un.triggerButton.icon_index    = un.mode;
				un.triggerButton.tooltip.index = un.mode;
			}
		
		} else if(wid && jun.display_type != VALUE_DISPLAY.none) {
			wid.setFocusHover(_focus, _hover);
			
			if(_input) {
				var _interactable = jun.editable && !jun.hasJunctionFrom();
				if(is(wid, Inspector_Custom_Renderer))
					_interactable = true;
				
				wid.setInteract(_interactable);
				if(_focus) wid.register(_scrollPane);
				
			} else 
				wid.setInteract(false);
			
			drawParam.set(editBoxX, editBoxY, editBoxW, editBoxH, _m).setR(rx,ry)
				     .setData(_showVal)
				     .setFont(_viewSpac? f_p2 : f_p3)
				     .setSepAxis(jun.sep_axis)
				     .setBoxColor(_boxColr)
			
			if(_blend != c_white) drawParam.setBoxColor(_blend);
			
			switch(jun.type) {
				case VALUE_TYPE.float : 
				case VALUE_TYPE.integer : 
					switch(jun.display_type) {
						case VALUE_DISPLAY.puppet_control : 
						case VALUE_DISPLAY.transform : 
							drawParam.h = _viewSpac? drawParam.h : lb_h;
							break;
					}
					break;
				
				case VALUE_TYPE.surface : 
				case VALUE_TYPE.d3Material : 
				case VALUE_TYPE.dynaSurface : 
					drawParam.h = breakLine? ui(96) : ui(48);
					break;
				
			}
			
			jun.inspector_x = editBoxX; 
			jun.inspector_y = editBoxY;
			jun.inspector_w = editBoxW;
			jun.inspector_h = editBoxH;
			jun.visible_in_inspector = true;
			
			wid.junction = jun;
			_widH = wid.drawParam(drawParam) ?? 0;
			if(breakLine) _widH += ui(4);
			else          _widH -= lb_h;
			_widH = max(0, _widH);
			
			var hvWid = wid.inBBOX(_m);
			cHov  = cHov  || hvWid;
			lbHov = lbHov && !hvWid;
			
			mbRight = mbRight && wid.right_click_block;
		}
		
		widgPrevX = editBoxX;
		widgPrevW = editBoxW;
	#endregion
	
	return [ lb_h + _widH, mbRight, cHov, lbHov, lb_x, lb_w ];
}	

function fetchWidgetH(xx, yy, ww, _m, jun, global_var = true, _hover = false, _focus = false, _scrollPane = noone, rx = 0, ry = 0, _ID = undefined) { 
	#region data
		var _viewSpac = viewMode == INSP_VIEW_MODE.spacious;
		var _input    = jun.connect_type == CONNECT_TYPE.input;
		
		var _font     = _viewSpac? f_p2 : f_p3;
		var breakLine = _viewSpac || jun.expUse;
		
		var lb_h  = line_get_height(_font, 4 + viewMode * 2);
		var wid   = jun.getEditWidget();
		
		if(is(wid, widget)) {
			breakLine = breakLine || wid.always_break_line;
			
			switch(instanceof(wid)) {
				case "matrixGrid"      : breakLine = breakLine || wid.size[0] > 5; break;
				case "outputStructBox" : breakLine = breakLine || wid.expand;      break;
			}
		}
		
	#endregion
	
	if(!is(wid, widget)) return [ lb_h, true, false, false, 0 ];
	
	#region draw widget
		var labelWidth = min(ww * 0.4, ui(200));
		var editBoxX   = xx	+ !breakLine * labelWidth;
		var editBoxY   = breakLine? yy + lb_h + ui(4) : yy;
		var editBoxW   = xx + ww - editBoxX;
		var editBoxH   = breakLine? TEXTBOX_HEIGHT : lb_h;
		var _widH	   = breakLine? editBoxH : 0;
		
		if(jun.expUse) {
			var expEdit = jun.getExpresstionEditor();
			var wd_h    = expEdit.fetchHeight(new widgetParam(editBoxX, editBoxY, editBoxW, editBoxH, jun.expression));
			_widH = wd_h - (TEXTBOX_HEIGHT * !breakLine);
			
		} else if(wid && jun.display_type != VALUE_DISPLAY.none) {
			fetchParam.set(editBoxX, editBoxY, editBoxW, editBoxH, _m).setR(rx,ry)
				      .setData(jun.def_val)
				      .setFont(_viewSpac? f_p2 : f_p3)
				      .setSepAxis(jun.sep_axis)
			
			switch(jun.type) {
				case VALUE_TYPE.float : 
				case VALUE_TYPE.integer : 
					switch(jun.display_type) {
						case VALUE_DISPLAY.puppet_control : 
						case VALUE_DISPLAY.transform : 
							fetchParam.h = _viewSpac? fetchParam.h : lb_h;
							break;
					}
					break;
				
				case VALUE_TYPE.boolean : 
					if(is(wid, checkBoxActive)) break;
					
					fetchParam.halign = breakLine? fa_left : fa_center;
					fetchParam.s      = editBoxH;
					
					if(!breakLine) {
						fetchParam.w = ww - min(ui(80) + ww * 0.2, ui(200));
						fetchParam.x = editBoxX + editBoxW - fetchParam.w;
					}
					break;
					
				case VALUE_TYPE.surface : 
				case VALUE_TYPE.d3Material : 
				case VALUE_TYPE.dynaSurface : 
					fetchParam.h = breakLine? ui(96) : ui(48);
					break;
				
			}
			
			_widH = wid.fetchHeight(fetchParam) ?? 0;
			if(breakLine) _widH += ui(4);
			else          _widH -= lb_h;
			_widH = max(0, _widH);
			
		}
	#endregion
	
	return [ lb_h + _widH, true, false, false, 0 ];
}	