#region create
	function Node_create_Blend(_x, _y, _group = noone, _param = {}) {
		var node = new Node_Blend(_x, _y, _group);
		var quer = _param[$ "query"]; var query = (is_struct(quer) && quer[$ "type"] == "alias"? quer[$ "value"] : "") ?? "";
		
		var ind  = array_find(global.node_blend_keys, query);
		
		if(ind >= 0) node.inputs[2].skipDefault().setValue(ind);
		return node;
	}
	
	enum NODE_BLEND_OUTPUT {
		background,
		foreground,
		mask,
		maximum,
		constant
	}
	
	enum NODE_BLEND_FILL {
		none,
		stretch,
		tile
	}
	
	FN_NODE_CONTEXT_INVOKE {
		addHotkey("Node_Blend", "Blend mode > Multiply",  "M", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue(array_find(BLEND_TYPES, "Multiply")); });
        addHotkey("Node_Blend", "Blend mode > Add",       "A", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue(array_find(BLEND_TYPES, "Add"));      });
        addHotkey("Node_Blend", "Blend mode > Screen",    "C", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue(array_find(BLEND_TYPES, "Screen"));   });
        addHotkey("Node_Blend", "Blend mode > Subtract",  "S", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[2].setValue(array_find(BLEND_TYPES, "Subtract")); });
        addHotkey("Node_Blend", "Preserve alpha > Toggle","P", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS _n.inputs[9].setValue(!_n.inputs[9].getValue()); });
        
        addHotkey("Node_Blend", "Inputs > Swap", "Q", MOD_KEY.none, function() /*=>*/ { GRAPH_FOCUS 
        	var _i0 = _n.inputs[0].value_from;
        	var _i1 = _n.inputs[1].value_from;
        	if(_i0 == _i1) return;
        	
        	_n.inputs[1].setFrom(_i0);
        	_n.inputs[0].setFrom(_i1);
        });
	});
	
#endregion

function Node_Blend(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Blend";
	manage_atlas = false;
	preview_select_surface = false;
	
	newActiveInput(8);
	newInput(16, nodeValue_Toggle("Channel", 0b1111, { data: array_create(4, THEME.inspector_channel) }));
	
	////- =Surfaces
	newInput( 0, nodeValue_Surface( "Background"                       )).setRequired();
	newInput( 1, nodeValue_Surface( "Foreground"                       ));
	newInput( 4, nodeValue_Surface( "Mask"                             ));
	newInput(15, nodeValue_Bool(    "Swap",               false        ));
	newInput(12, nodeValue_Bool(    "Invert mask",        false        ));
	newInput(13, nodeValue_Slider(  "Mask feather",       1, [1,16,.1] ));
	newInput( 6, nodeValue_EScroll( "Output dimension",   0, [ "Background", "Foreground", "Mask", "Maximum", "Constant" ])).rejectArray();
	newInput( 7, nodeValue_Vec2(    "Constant dimension", PROJ_SURF    ));
	
	////- =Blend
	newInput( 2, nodeValue_EScroll( "Blend mode",     0, BLEND_TYPES ))
		.setHistory([ BLEND_TYPES, { cond: function() /*=>*/ {return LOADING_VERSION < 1_18_00_0}, list: global.BLEND_TYPES_18 } ]).setPieMenu();
	newInput( 3, nodeValue_Slider(  "Opacity",        1     )).setPieMenu();
	newInput( 9, nodeValue_EScroll( "Alpha Source",   0, [ "Blended", "Background", "Foreground" ] )).setPieMenu();
	
	////- =Transform
	newInput( 5, nodeValue_EScroll( "Fill mode",         0, [ "None", "Stretch", "Tile" ] ));
	newInput(14, nodeValue_Vec2(    "Position",        [.5,.5] )).useUnit();
	newInput(10, nodeValue_EButton( "Horizontal Align",  0, array_create(3, THEME.inspector_surface_halign) ));
	newInput(11, nodeValue_EButton( "Vertical Align",    0, array_create(3, THEME.inspector_surface_valign) ));
	// 17
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 8, 16, 
		[ "Surfaces",   true ],  0,  1,  4, 15, 12, 13,  6,  7,
		[ "Blend",     false ],  2,  3,  9,
		[ "Transform", false ],  5, 14, 
	]
	
	input_display_deco = function(_x, _y, _w, _m, _hover, _focus, _panel) /*=>*/ {
		if(_panel.viewMode != INSP_VIEW_MODE.compact) return;
		
		var c1 = inputs[0];
		var c2 = inputs[1];
		if(!c1.visible_in_inspector || !c2.visible_in_inspector) return;
		
		var bs = ui(20);
		
		var y1 = c1.inspector_y;
		var y2 = c2.inspector_y + c2.inspector_h;
		
		var bx = c1.inspector_x - ui(4) - bs;
		var by = (y1 + y2) / 2 - bs / 2;
		
		if(buttonInstant_Pad(THEME.button_hide, bx, by, bs, bs, _m, _hover, _focus, "Swap", THEME.swap_vert, 0,, 1, ui(6)) == 2)
			juncSwap(c1, c2);
	};
	
	////- Nodes
	
	__init_mask_simple();
	attribute_surface_depth();
	attribute_interpolation(false, true);
	
	temp_surface	   = [ noone, noone, noone ];
	blend_temp_surface = temp_surface[1];
	__mask_surface     = noone;
	
	dragging = false;
	drag_sx  = 0;
	drag_sy  = 0;
	drag_mx  = 0;
	drag_my  = 0;
	
	fg_transforms = [];
	
	////- Draw
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _surf = outputs[0].getValue();
		if(is_array(_surf)) _surf = array_safe_get_fast(_surf, preview_index);
		if(is_struct(_surf))       return false;
		if(!surface_exists(_surf)) return false;
		
		var _fore = getInputData( 1);
		var _fill = getInputData( 5);
		var _posi = getInputData(14);
		if(_fill) return;
		
		var hovering = false;
		var sw = surface_get_width_safe( _surf);
		var sh = surface_get_height_safe(_surf);
		var fw = is_surface(_fore)? surface_get_width_safe( _fore) : sw;
		var fh = is_surface(_fore)? surface_get_height_safe(_fore) : sh;
		
		var _rx = _posi[0] - fw / 2;
		var _ry = _posi[1] - fh / 2;
		    _rx = _x + _rx * _s;
			_ry = _y + _ry * _s;
		var _rw = fw * _s;
		var _rh = fh * _s;
		
		if(dragging) {
			var px = drag_sx + (_mx - drag_mx) / _s;
			var py = drag_sy + (_my - drag_my) / _s;
			
			if(inputs[14].setValue([ px, py ]))
				UNDO_HOLDING = true;
			
			if(mouse_lrelease()) {
				UNDO_HOLDING = false;
				dragging     = false;
			}
		} 
		
		draw_set_color(COLORS._main_accent);
		if(hover && point_in_rectangle(_mx, _my, _rx, _ry, _rx + _rw, _ry + _rh)) {
			hovering = true;
			
			if(mouse_lpress(active)) {
				dragging = true;
				drag_sx  = _posi[0];
				drag_sy  = _posi[1];
				drag_mx  = _mx;
				drag_my  = _my;
			}
		}
		
		if(dragging || hovering) 
			 draw_rectangle_width(_rx, _ry, _rx + _rw, _ry + _rh, 2);
		else draw_rectangle(_rx, _ry, _rx + _rw, _ry + _rh, true);
		
		return hovering || dragging;
	} 
	
	static drawOverlayTransform = function(_node) { 
		if(_node == inputs[1].getNodeFrom())
			return array_safe_get(fg_transforms, preview_index, noone);
		return noone;
	}
	
	////- Process
	
	static getDimension = function(_arr = 0) {
		var _swap    = getInputData(15,, _arr);
		var _back	 = getInputData( 0,, _arr);
		var _fore	 = getInputData( 1,, _arr);
		var _mask	 = getInputData( 4,, _arr);
		var _outp	 = getInputData( 6,, _arr);
		var _out_dim = getInputData( 7,, _arr);
		
		if(_swap) {
			var _temp = _fore;
			_fore = _back;
			_back = _temp;
		}
		
		var ww = 1;
		var hh = 1;
		
		switch(_outp) {
			case NODE_BLEND_OUTPUT.background :
				ww = surface_get_width_safe(_back);
				hh = surface_get_height_safe(_back);
				break;
				
			case NODE_BLEND_OUTPUT.foreground :
				ww = surface_get_width_safe(_fore);
				hh = surface_get_height_safe(_fore);
				break;
				
			case NODE_BLEND_OUTPUT.mask :
				ww = surface_get_width_safe(_mask);
				hh = surface_get_height_safe(_mask);
				break;
				
			case NODE_BLEND_OUTPUT.maximum :
				ww = max(surface_get_width_safe(_back),  surface_get_width_safe(_fore),  surface_get_width_safe(_mask));
				hh = max(surface_get_height_safe(_back), surface_get_height_safe(_fore), surface_get_height_safe(_mask));
				break;
				
			case NODE_BLEND_OUTPUT.constant :
				ww = _out_dim[0];
				hh = _out_dim[1];
				break;
		}
		
		return [ww,hh];
	}
	
	static processData_prebatch  = function() {
		var _back = getInputData(0);
		var _fore = getInputData(1);
		var _fill = getInputData(5);
		var _outp = getInputData(6);
		
		var _atlas  = is(_fore, SurfaceAtlas);
		
		inputs[5].setVisible(!_atlas);
		inputs[6].getEditWidget().data_list = _atlas? [ "Background", "Foreground" ] : [ "Background", "Foreground", "Mask", "Maximum", "Constant" ];
		inputs[7].setVisible(_outp == 4);
		
		inputs[14].setVisible(_fill == 0 && !_atlas);
	}
	
	static processData = function(_outSurf, _data, _array_index) {
		#region data
			var _swap    = _data[15];
			var _back	 = _swap? _data[ 1] : _data[ 0];
			var _fore	 = _swap? _data[ 0] : _data[ 1];
			var _mask	 = _data[ 4];
			
			var _mskInv  = _data[12];
			var _mskFea  = _data[13];
			var _outp	 = _data[ 6];
			var _out_dim = _data[ 7];
			
			var _type	 = _data[ 2];
			var _opacity = _data[ 3];
			var _pre_alp = _data[ 9];
			
			var _fill	 = _data[ 5];
			var _posit   = _data[14];
			var _halign  = _data[10];
			var _valign  = _data[11];
			
			var cDep     = attrDepth();
		#endregion
		
		if(!is_surface(_fore)) {
			var bw = surface_get_width_safe(_back);
			var bh = surface_get_height_safe(_back);
			
			temp_surface[2] = surface_verify(temp_surface[2], bw, bh);
			surface_set_target(temp_surface[2]);
				DRAW_CLEAR
				switch(_type) {
					case BLEND_MODE.subtract : 
						draw_clear(c_white); 
						break;
				}
			surface_reset_target();
			
			_fore = temp_surface[2];
		}
		
		var _atlas = is(_fore, SurfaceAtlas);
		var _dim   = getDimension(_array_index);
		var  ww    = _dim[0];
		var  hh    = _dim[1];
		
		temp_surface[0] = surface_verify(temp_surface[0], ww, hh, cDep);
		temp_surface[1] = surface_verify(temp_surface[1], ww, hh, cDep);
		
		var _backDraw = temp_surface[0];
		var _foreDraw = temp_surface[1];
		fg_transforms[_array_index] = [ 0, 0, 1 ];
		
		surface_set_shader(_backDraw, noone, true, BLEND.over);
			draw_surface_stretched_safe(_back, 0, 0, ww, hh);
		surface_reset_shader();
		
		if(_fill == NODE_BLEND_FILL.none || _atlas) {
			if(_atlas) {
				if(_outp == NODE_BLEND_OUTPUT.background) {
					surface_set_shader(_foreDraw, noone,, BLEND.over);
						draw_surface_safe(_fore.getSurface(), _fore.x, _fore.y);
					surface_reset_shader();
					
					_backDraw = _back;
					
				} else if(_outp == NODE_BLEND_OUTPUT.foreground) {
					surface_set_shader(_foreDraw, noone,, BLEND.over);
						draw_surface_safe(_fore);
					surface_reset_shader();
					
					surface_set_shader(_backDraw, noone,, BLEND.over);
						draw_surface_safe(_back, -_fore.x, -_fore.y);
					surface_reset_shader();
				}
				
			} else if(is_surface(_fore)) {
				var sx = 0;
				var sy = 0;
			
				var fw = surface_get_width_safe(_fore);
				var fh = surface_get_height_safe(_fore);
			
				var px = _posit[0];
				var py = _posit[1];
				
				surface_set_shader(_foreDraw, noone,, BLEND.over);
					draw_surface_safe(_fore, px - fw / 2, py - fh / 2);
				surface_reset_shader();
				
				fg_transforms[_array_index] = [ px - fw / 2, py - fh / 2, 1, 1, 0 ];
				_backDraw = _back;
			}
			
		} else if(_fill == NODE_BLEND_FILL.stretch) {
			surface_set_shader(_foreDraw, sh_sample,, BLEND.over);
				shader_set_interpolation(_fore)
				draw_surface_stretched_safe(_fore, 0, 0, ww, hh);
			surface_reset_shader();
			
		} else if(_fill == NODE_BLEND_FILL.tile) {
			surface_set_shader(_foreDraw, noone,, BLEND.over);
				draw_surface_tiled_safe(_fore);
			surface_reset_shader();
		}
		
		var _oatl   = is(_outSurf, SurfaceAtlas);
		var _osurf  = _oatl? _outSurf.getSurface() : _outSurf;
		var _output = surface_verify(_osurf, ww, hh, cDep);
		
		_mask = mask_modify(_mask, _mskInv, _mskFea, inputs[4].attributes.mask_alpha_only);
		
		surface_set_shader(_output, noone);
			if(!is_surface(_fore)) draw_surface_safe(_backDraw);
			else {
				try { draw_surface_blend(_backDraw, _foreDraw, _type, _opacity, _pre_alp, _mask, 0, inputs[4].attributes.mask_alpha_only); }
				catch(e) { log_warning("Atlas Draw", e, noone, self); }
			}
		surface_reset_shader();
		
		if(_atlas) {
			var _newAtl = _fore.clone();
			
			if(_outp == NODE_BLEND_OUTPUT.background) {
				_newAtl.x = 0;
				_newAtl.y = 0;
			}
			
			_newAtl.setSurface(_output);
			return _newAtl;
		}
		
		if(_oatl) _outSurf.setSurface(_output);
		else      _outSurf = _output;
		_outSurf = channel_apply(_back, _outSurf, _data[16]);
		
		return _outSurf;
	}

}