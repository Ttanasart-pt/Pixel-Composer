function Panel_Graph_Selector(_graph) : PanelContent() constructor {
	title = __txt("Node Selector");
	graph = _graph;
	auto_pin = true;
	
	w = ui(320); 
	h = ui(96);  
	
	#region data
		padding  = ui(6);
		wdgw     = ui(64);
		font     = f_p3;
	
		bg_y    = -1;
		bg_y_to = -1;
		bg_a    =  0;
		
		prop_height = line_get_height(font, 12);
	#endregion
	
	#region selector
		text     = "";
		nodetype = "";
		node     = undefined;
		recur    = false;
		color    = -1;
		
		static select = function() {
			if(!is(graph, Panel_Graph)) return;
			
			var hasCond = text != "" || nodetype != "" || color != -1;
			if(!hasCond) {
				graph.selectNodes([]);
				return;
			}
			
			var _nod = graph.getNodeList();
			if(array_empty(_nod)) return;
			
			var _sel = [];
			
			for( var i = 0, len = array_length(_nod); i < len; i++ ) {
				var n = _nod[i];
				var c = false;
				var mAny = false;
				var mAll = true;
				
				if(text != "") {
					var s = regex_match_c(string_lower(n.getDisplayName()), string_lower(text));
					mAny |= s; mAll &= s;
				}
				
				if(nodetype != "") {
					var s = instanceof(n) == nodetype;
					mAny |= s; mAll &= s;
				}
				
				if(color != -1) {
					var s = n.attributes.color == color;
					mAny |= s; mAll &= s;
				}
				
				if(mAll) array_push(_sel, n);
			}
			
			graph.selectNodes(_sel);
			
		}
	#endregion
	
	#region widget
		type_list = [ "Name", "Type", "Color", "From", "To", "Sibling", "Connected", 
			-1, "Has Animation", "Use Cache", "Non-Render", "Orphan", 
			-1, "Inverse Selection" 
		];
		
		prop_name = textBox_Text(function(t) /*=>*/ { text = t; select(); }).setEmpty().setClearable(function() /*=>*/ { nodetype = ""; color = -1; }).setHide(1);
		
		prop_node_type = button(function() /*=>*/ {return graph.dropperActive(function(n) /*=>*/ {
			nodetype = is(n, Node)? instanceof(n) : "";
			select();
		})}, THEME.node_drop).iconPad(ui(6)).setTooltip(__txt("Type Picker"));
		
		prop_color         = new buttonColor(function(c) /*=>*/ { color = c; }).isSimple().setTooltip(__txt("Color Picker"));
		prop_color.padding = ui(4);
		prop_color.trigger = function() /*=>*/ {return graph.dropperActive(function(n) /*=>*/ {
			color = is(n, Node)? n.attributes.color : -1; 
			select();
		})};
		
		prop_node_from     = button(function() /*=>*/ {return graph.dropperActive(function(n) /*=>*/ {
			if(!is(n, Node)) return;
			var _sel = recur? n.getAllNodeFrom() : n.getNodeFrom();
			graph.selectNodes(_sel);
			
		})}, THEME.node_sel_from).iconPad(ui(6)).setTooltip(__txt("Select Node From"));
		
		prop_node_to       = button(function() /*=>*/ {return graph.dropperActive(function(n) /*=>*/ {
			if(!is(n, Node)) return;
			var _sel = recur? n.getAllNodeTo() : n.getNodeTo();
			graph.selectNodes(_sel);
			
		})}, THEME.node_sel_to).iconPad(ui(6)).setTooltip(__txt("Select Node To"));
		
		prop_node_sibling  = button(function() /*=>*/ {return graph.dropperActive(function(n) /*=>*/ {
			if(!is(n, Node)) return;
			_sel = [];
			var _tos = n.getNodeTo();
			
			for( var i = 0, len = array_length(_tos); i < len; i++ ) {
				var _to = _tos[i];
				var _fr = _to.getNodeFrom();
				_sel = array_append(_sel, _fr);
			}
			
			_sel = array_unique(_sel);
			graph.selectNodes(_sel);
			
		})}, THEME.node_sel_sib).iconPad(ui(6)).setTooltip(__txt("Select Siblings"));
		
		prop_node_con      = button(function() /*=>*/ {return graph.dropperActive(function(n) /*=>*/ {
			if(!is(n, Node)) return;
			_sel = recur? array_append(n.getAllNodeFrom(), n.getAllNodeTo()) : array_append(n.getNodeFrom(), n.getNodeTo());
			array_push(_sel, n);
			
			_sel = array_unique(_sel);
			graph.selectNodes(_sel);
			
		})}, THEME.node_sel_conn).iconPad(ui(6)).setTooltip(__txt("Select Connected Node"));
		
		prop_recur         = new checkBox(function() /*=>*/ { recur = !recur; }).setTooltip(__txt("Recursive"));
		
		filter_buttons = [
			prop_node_from,
			prop_node_to,
			prop_node_sibling,
			prop_node_con,
		];
		
		///////////////////////////////////////////////////////////////////////////////////////////
		
		prop_sel_anim    = button(function() /*=>*/ {
			var _nod = graph.getNodeList();
			if(array_empty(_nod)) return;
			
			var _sel = array_filter(_nod, function(n,i) /*=>*/ {return n.isAnimated()});
			graph.selectNodes(_sel);
			
		}, THEME.node_sel_anim).iconPad(ui(6)).setTooltip(__txt("Has Animation"));
		
		prop_sel_cache   = button(function() /*=>*/ {
			var _nod = graph.getNodeList();
			if(array_empty(_nod)) return;
			
			var _sel = array_filter(_nod, function(n,i) /*=>*/ {return n.attributes.cache});
			graph.selectNodes(_sel);
			
		}, THEME.node_sel_cache).iconPad(ui(6)).setTooltip(__txt("Has Cache"));
		
		prop_sel_non_render = button(function() /*=>*/ {
			var _nod = graph.getNodeList();
			if(array_empty(_nod)) return;
			
			var _sel = array_filter(_nod, function(n,i) /*=>*/ {return !n.renderActive});
			graph.selectNodes(_sel);
			
		}, THEME.node_sel_render_none).iconPad(ui(6)).setTooltip(__txt("Not Rendered"));
		
		prop_sel_orphan  = button(function() /*=>*/ {
			var _nod = graph.getNodeList();
			if(array_empty(_nod)) return;
			
			var _sel = array_filter(_nod, function(n,i) /*=>*/ {return array_empty(n.getNodeFrom()) && array_empty(n.getNodeTo())});
			graph.selectNodes(_sel);
			
		}, THEME.node_sel_orphan).iconPad(ui(6)).setTooltip(__txt("Orphan"));
		
		prop_sel_invert  = button(function() /*=>*/ {
			var _nod = graph.getNodeList();
			var _sel = array_substract(_nod, graph.nodes_selecting);
			graph.selectNodes(_sel);
			
		}, THEME.node_sel_invert).iconPad(ui(6)).setTooltip(__txt("Invert Selection"));
		
		action_buttons = [
			prop_sel_anim, 
			prop_sel_cache, 
			prop_sel_non_render, 
			prop_sel_orphan, 
		];
		
	#endregion
	
	function drawContent() {
		draw_clear_alpha(COLORS.panel_bg_clear, 1);
		
		var px = padding;
		var py = padding;
		var pw = w - padding * 2;
		var ph = h - padding * 2;
		draw_sprite_stretched(THEME.ui_panel_bg, 1, px - ui(8), py - ui(8), pw + ui(16), ph + ui(16));
		
		var tx = px;
		var ty = py;
		var tw = pw; 
		var lh = ui(28);
		
		var focus = pFOCUS;
		var hover = pHOVER;
		var m  = [mx,my];
		
		var ttx = tx;
		var ttw = tw;
		
		prop_sel_invert.setFocusHover(focus, hover)
		prop_sel_invert.drawParam(new widgetParam(tx, ty, lh, lh, 0, m, x, y)); 
		ttx += lh + ui(4); ttw -= lh + ui(4);
		
		prop_color.setFocusHover(focus, hover)
		prop_color.drawParam(new widgetParam(tx + tw - lh, ty, lh, lh, color, m, x, y)); 
		ttw -= lh + ui(4);
		
		prop_node_type.icon_blend = COLORS._main_icon_light;
		prop_node_type.setFocusHover(focus, hover)
		prop_node_type.drawParam(new widgetParam(tx + tw - lh - ui(4) - lh, ty, lh, lh, 0, m, x, y));
		ttw -= lh + ui(4);
		
		#region name
			draw_sprite_stretched_ext(THEME.textbox, 3, ttx, ty, ttw, lh, c_white);
			draw_sprite_stretched_ext(THEME.textbox, 0, ttx, ty, ttw, lh, c_white);
			
			if(nodetype != "") {
				var lab = string_trim_start(nodetype, ["Node_"]);
				
				draw_set_text(f_p4, fa_left, fa_center, COLORS._main_text);
				var sw = string_width(lab);
				var bbx = ttx + ui(4);
				var bby = ty + ui(4);
				var bbw = sw + ui(8);
				var bbh = lh - ui(8);
				
				var hv = hover && point_in_rectangle(mx, my, bbx, bby, bbx + bbw, bby + bbh);
				
				draw_sprite_stretched_ext(THEME.box_r2, 0, bbx, bby, bbw, bbh, COLORS._main_icon, .2);
				draw_sprite_stretched_add(THEME.box_r2, 1, bbx, bby, bbw, bbh, COLORS._main_icon, .1 + hv * .3);
				draw_text_add(bbx + ui(4), ty + lh / 2, lab);
				
				if(mouse_lpress(hv && focus)) {
					nodetype = "";
					select();
				}
				
				ttx += ui(4) + bbw;
				ttw -= ui(4) + bbw;
			}
			
			if(color != -1) {
				draw_set_text(f_p4, fa_left, fa_center, COLORS._main_text);
				var bbx = ttx + ui(4);
				var bby = ty + ui(4);
				var bbw = lh - ui(8);
				var bbh = lh - ui(8);
				
				var hv = hover && point_in_rectangle(mx, my, bbx, bby, bbx + bbw, bby + bbh);
				
				draw_sprite_stretched_ext(THEME.box_r2, 0, bbx, bby, bbw, bbh, COLORS._main_icon, .2);
				draw_sprite_stretched_add(THEME.box_r2, 1, bbx, bby, bbw, bbh, COLORS._main_icon, .1 + hv * .3);
				draw_sprite_stretched_ext(THEME.box_r2, 0, bbx + ui(2), bby + ui(2), bbw - ui(4) - 1, bbh - ui(4) - 1, color);
				
				if(mouse_lpress(hv && focus)) {
					color = -1;
					select();
				}
				
				ttx += ui(4) + bbw;
				ttw -= ui(4) + bbw;
			}
			
			if(nodetype != "" || color != -1) {
				ttx += ui(4);
				ttw -= ui(4);
			}
			
			prop_name.register();
			prop_name.setFocusHover(focus, hover)
			prop_name.drawParam(new widgetParam(ttx, ty, ttw, lh, text, m, x, y).setFont(font)); 
		#endregion
		
		ty += lh + ui(6);
		draw_set_color_alpha(COLORS._main_icon, .5);
		draw_line(tx + ui(8), ty, tx + tw - ui(8), ty);
		draw_set_alpha(1);
		ty += ui(6);
		
		var am = array_length(filter_buttons);
		var xx = px;
		var fx = xx;
		var fw = pw;
		
		prop_recur.setFocusHover(focus, hover)
		prop_recur.drawParam(new widgetParam(xx, ty, lh, lh, recur, m, x, y)); 	
		fx += lh + ui(4);
		fw -= lh + ui(4);
			
		var bw = (fw - ui(4) * (am - 1)) / am;
		for( var i = 0; i < am; i++ ) {
			filter_buttons[i].setFocusHover(focus, hover)
			filter_buttons[i].drawParam(new widgetParam(fx, ty, bw, lh, 0, m, x, y)); 	
			fx += bw + ui(4);
		}
		
		ty += lh + ui(6);
		draw_set_color_alpha(COLORS._main_icon, .5);
		draw_line(tx + ui(8), ty, tx + tw - ui(8), ty);
		draw_set_alpha(1);
		ty += ui(6);
		
		var am = array_length(action_buttons);
		var xx = px;
		var bw = (pw - ui(4) * (am - 1)) / am;
		for( var i = 0; i < am; i++ ) {
			action_buttons[i].setFocusHover(focus, hover)
			action_buttons[i].drawParam(new widgetParam(xx, ty, bw, lh, 0, m, x, y));
			xx += bw + ui(4);
		}
		
	}
}