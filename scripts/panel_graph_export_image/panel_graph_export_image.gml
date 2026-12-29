function graph_export_settings() constructor {
	scale        = 2;
	padding      = 16;
	margin       = 64;
	
	wireEnable   = true;
	wireParam    = variable_clone(PREFERENCES.project_graphConnection);
	
	juncEnable   = true;
	juncEmpty    = true;
	
	bgEnable     = false;
	bgColor      = cola(COLORS.panel_bg_clear);
	
	gridEnable   = false;
	gridSize     = 32;
	gridThick    = 1;
	gridColor    = cola(PROJECT.graphGrid.color);
	gridAlpha    = PROJECT.graphGrid.opacity;
	
	borderEnable = false;
	borderPad    = 4;
	borderThick  = 1;
	borderColor  = ca_white;
	borderAlpha  = 0.05;
}

function graph_export_image(allList, nodeList, settings = {}) {
	var amo = array_length(nodeList);
	if(amo < 1) return;
	
	#region setting
		var _set = new graph_export_settings();
		struct_override(_set, settings);
		
		var scale        = _set.scale;
		var padding      = _set.padding;
		var margin       = _set.margin;
		
		var wireEnable   = _set.wireEnable;
		var wireParam    = _set.wireParam;
		
		var juncEnable   = _set.juncEnable;
		var juncEmpty    = _set.juncEmpty;
		
		var bgEnable     = _set.bgEnable;
		var bgColor      = _set.bgColor;
		
		var gridEnable   = _set.gridEnable;
		var gridSize     = _set.gridSize;
		var gridThick    = _set.gridThick;
		var gridColor    = _set.gridColor;
		var gridAlpha    = _set.gridAlpha;
		
		var borderEnable = _set.borderEnable;
		var borderPad    = _set.borderPad;
		var borderThick  = _set.borderThick;
		var borderColor	 = _set.borderColor;
		var borderAlpha	 = _set.borderAlpha;
	#endregion
	
	#region dimension
		var bbox_x0 = nodeList[0].x * scale;
		var bbox_y0 = nodeList[0].y * scale;
		var bbox_x1 = bbox_x0 + nodeList[0].w * scale;
		var bbox_y1 = bbox_y0 + nodeList[0].h * scale;
		
		for( var i = 0, n = array_length(nodeList); i < n; i++ ) {
			var _node = nodeList[i];
			_node.draw_graph_culled = false;
			if(!_node.drawable) continue;
			
			var _x = _node.x * scale;
			var _y = _node.y * scale;
			var _w = _node.w * scale;
			var _h = (_node.h + _node.showMeta() * 16) * scale;
			
			bbox_x0 = min(bbox_x0, _x);
			bbox_y0 = min(bbox_y0, _y);
			bbox_x1 = max(bbox_x1, _x + _w);
			bbox_y1 = max(bbox_y1, _y + _h);
		}
		
		bbox_x0 -= padding;
		bbox_y0 -= padding;
		bbox_x1 += padding;
		bbox_y1 += padding;
		
		var _lim_s = 16384 - (borderPad * 2);
		var bbox_w = min(_lim_s, bbox_x1 - bbox_x0);
		var bbox_h = min(_lim_s, bbox_y1 - bbox_y0);
		
		if(bbox_w == _lim_s || bbox_h == _lim_s) noti_warning("Maximum surface size reached. Reduce scale to prevent cropping.");
	#endregion
	
	var s  = surface_create(bbox_w, bbox_h);
	
	var connectAA = wireParam.line_aa;
	var cs = surface_create(bbox_w*connectAA, bbox_h*connectAA);
	
	var gr_x = -bbox_x0;
	var gr_y = -bbox_y0;
	var mx = gr_x;
	var my = gr_y;
	
	surface_set_target(s); // Draw nodes
		if(bgEnable) draw_clear(bgColor);
		else		 draw_clear_alpha(0, 0);
		
		if(gridEnable) {
			var gls = gridSize;
			var gr_ls = gls * scale;
			var xx = -gr_ls, xs = safe_mod(gr_x, gr_ls);
			var yy = -gr_ls, ys = safe_mod(gr_y, gr_ls);
			
			draw_set_color(gridColor);
			draw_set_alpha(gridAlpha);
			while(xx < bbox_w + gr_ls) {
				draw_line_width(xx + xs, 0, xx + xs, bbox_h, gridThick);
				xx += gr_ls;
			}
			
			while(yy < bbox_h + gr_ls) {
				draw_line_width(0, yy + ys, bbox_w, yy + ys, gridThick);
				yy += gr_ls;
			}
			
			draw_set_alpha(1);
		}
		
		for( var i = 0, n = array_length(allList); i < n; i++ )
			allList[i].preDraw(gr_x, gr_y, mx, my, scale);
		
		for( var i = 0, n = array_length(nodeList); i < n; i++ )
			if(nodeList[i].drawNodeBG) nodeList[i].drawNodeBG(gr_x, gr_y, mx, my, scale);
		
		#region draw conneciton
			surface_set_target(cs);
				DRAW_CLEAR
				if(wireEnable) {
					var _dparam = new connectionParameter();
					_dparam.setting = wireParam;
					_dparam.setPos(gr_x, gr_y, scale, mx, my);
					_dparam.setProp(1, false);
					_dparam.setDraw(connectAA, c_black);
					
					_dparam.show_dimension  = true;
					_dparam.show_compute    = true;
					_dparam.avoid_label     = true;
					_dparam.preview_scale   = 100;
					
					for( var i = 0, n = array_length(nodeList); i < n; i++ )
						nodeList[i].drawConnections(_dparam, true);
				}
			surface_reset_target();
			
			gpu_set_texfilter(true);
	        shader_set(sh_downsample);
	            shader_set_f( "down",       connectAA );
	            shader_set_f( "dimension",  bbox_w*connectAA, bbox_h*connectAA );
				shader_set_f( "cornerDis",  .5 );
				shader_set_f( "mixAmo",      1 );
				shader_set_i( "useUvMap",    0 );
				
	            draw_surface_ext(cs, 0, 0, 1, 1, 0, c_white, 1);
	        shader_reset();
	        gpu_set_texfilter(false);
			
		#endregion
			
		#region draw node
			for( var i = 0, n = array_length(nodeList); i < n; i++ )
				if(nodeList[i].drawNodeBehind) nodeList[i].drawNodeBehind(gr_x, gr_y, mx, my, scale);
			
			for( var i = 0, n = array_length(nodeList); i < n; i++ ) {
				var _n = nodeList[i];
				_n.drawNode(true, gr_x, gr_y, mx, my, scale);
				
            	var _xx = gr_x + _n.x * scale;
                var _yy = gr_y + _n.y * scale;
                
				if(juncEnable) {
					gpu_set_texfilter(true);
					
					if(juncEmpty) { // all
						if(!array_empty(_n.inputDisplayGroup)) 
		                	_n.drawJunctionGroups(_xx, _yy, mx, my, scale);
		                _n.drawJunctions(_xx, _yy, mx, my, scale);
		                
					} else {
						var jh = _n.junction_draw_hei_y;
						var jx = _xx;
						var jy = _yy + _n.junction_draw_pad_y * scale;
						var js = scale / (2 * THEME_SCALE);
						
						for(var j = 0, m = array_length(_n.inputDisplayList); j < m; j++) {
							var _jin = _n.inputDisplayList[j];
							if(!_jin.hasJunctionFrom()) continue;
							
							_jin.drawJunctionType(_jin.type, jx, jy, js, mx, my);
							jy += jh * scale;
						}
						
						var jx = _xx + _n.w * scale;
						var jy = _yy + _n.junction_draw_pad_y * scale;
						
						for(var j = 0, m = array_length(_n.outputDisplayList); j < m; j++) {
							var _jot = _n.outputDisplayList[j];
							if(!_jot.hasJunctionTo()) continue;
							
							_jot.drawJunctionType(_jot.type, jx, jy, js, mx, my);
							jy += jh * scale;
						}
					}
	                
	                gpu_set_texfilter(false);
				}
                
				if(_n.drawDimension) _n.drawDimension(_xx, _yy, scale);
			}
			
			for( var i = 0, n = array_length(nodeList); i < n; i++ )
				if(nodeList[i].drawNodeFG) nodeList[i].drawNodeFG(gr_x, gr_y, mx, my, scale, param);
		#endregion
		
	surface_reset_target();
	
	var _sg = surface_create(bbox_w + borderPad * 2, bbox_h + borderPad * 2);
	
	if(!borderEnable) {
		surface_set_target(_sg);
			DRAW_CLEAR
			
			if(bgEnable) {
				draw_clear(bgColor);
				gpu_set_colorwriteenable(1, 1, 1, 0);
			}
			
			BLEND_OVERRIDE
			draw_surface_safe(s);
			BLEND_NORMAL
			
			gpu_set_colorwriteenable(1, 1, 1, 1);
		surface_reset_target();
		
	} else {
		surface_set_target(_sg);
			DRAW_CLEAR
			
			if(bgEnable) {
				draw_clear(bgColor);
				gpu_set_colorwriteenable(1, 1, 1, 0);
			}
			
			BLEND_OVERRIDE
			draw_surface(s, borderPad, borderPad);
			
			BLEND_ALPHA_MULP
			draw_set_color(borderColor);
			draw_set_alpha(borderAlpha);
				var ofs = 1 + ((borderThick % 2) == 0) * 1;
				draw_rectangle_border(borderPad-ofs, borderPad-ofs, bbox_w + borderPad, bbox_h + borderPad, borderThick);
			draw_set_alpha(1);
			BLEND_NORMAL
			
			gpu_set_colorwriteenable(1, 1, 1, 1);
		surface_reset_target();
	}
	
	surface_free(cs);
	surface_free(s);
	
	return _sg;
}