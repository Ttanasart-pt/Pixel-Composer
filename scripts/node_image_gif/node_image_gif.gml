function Node_create_Image_gif(_x, _y, _group = noone) {
	var path = "";
	if(NODE_NEW_MANUAL) {
		path = get_open_filename_compat("Animated Gif (.gif)|*.gif", "");
		key_release();
		if(path == "") return noone;
	}
	
	var node = new Node_Image_gif(_x, _y, _group);
	node.skipDefault();
	node.inputs[0].setValue(path);
	if(NODE_NEW_MANUAL) node.doUpdate();
	
	return node;
}

function Node_create_Image_gif_path(_x, _y, path) {
	if(!file_exists_empty(path)) return noone;
	
	var node = new Node_Image_gif(_x, _y, PANEL_GRAPH.getCurrentContext());
	node.skipDefault();
	node.inputs[0].setValue(path);
	node.doUpdate();
	
	return node;
}

function Node_Image_gif(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Image GIF";
	color = COLORS.node_blend_input;
	update_on_frame = true;
	requirePermission(PERM_TYPE.file_read);
	setAlwaysTimeline(new timelineItemNode_Image_gif(self));
	
	newInput( 8, nodeValue_Bool( "Edit in Timeline",   true  ));
	
	////- =Image
	newInput( 0, nodeValue_FPath("Path")).setDisplay(VALUE_DISPLAY.path_load, { filter: "Animated GIF (.gif)|*.gif" });
	detail = new Inspector_Label("Gif file");
	
	////- =Output
	newInput( 2, nodeValue_Bool( "Output as Array",    false ));
	
	////- =Animation
	/**/ newInput( 1, nodeValue_Trigger( "Match Animation Length" ));
	newInput(10, nodeValue_Bool(    "Stretch Animation", false ));
	newInput( 7, nodeValue_Float(   "Animation Speed",   1     ));
	
	newInput( 3, nodeValue_EScroll( "Loop Mode",         0, ["Loop", "Ping pong", "Hold last frame", "Hide"])).rejectArray();
	newInput( 4, nodeValue_Int(     "Start Frame",       1    ));
	newInput( 9, nodeValue_Bool(    "Draw Before Start", true ));
	
	////- =Custom Order
	newInput( 5, nodeValue_Bool( "Custom Frame Order", false ));
	newInput( 6, nodeValue_Int(  "Frame",              0     ));
	// 11
	
	newOutput(0, nodeValue_Output( "Surface Out", VALUE_TYPE.surface, noone ));
	newOutput(1, nodeValue_Output( "Path",        VALUE_TYPE.path,    ""    )).setVisible(true, true);
	newOutput(2, nodeValue_Output( "Dimension",   VALUE_TYPE.integer, [1,1] )).setDisplay(VALUE_DISPLAY.vector);
	
	b_match_len = button(function() /*=>*/ { if(!spr || !sprite_exists(spr)) return; TOTAL_FRAMES = sprite_get_number(spr); }).setText("Match Project Length");
	b_match_fps = button(function() /*=>*/ { if(!spr || !sprite_exists(spr)) return; FRAMERATE    = 100/gifData.delay;      }).setText("Match Project Framerate");
	
	input_display_list = [ trust_label, 8, 
		[ "Image",     false ],  0, detail, 
		[ "Output",    false ],  2, 
		[ "Animation", false ], 10,  7,  -2,  3,  4,  9, 
		[ "Actions",   false ], b_match_len, b_match_fps, 
		[ "Custom Frame Order", false, 5 ],   6,
	];
	
	////- Gif
	
	attribute_surface_depth();
	
	gif_builder	 = noone; 
	spr_builder	 = noone; 
	spr_buffer   = undefined;
	
	spr			 = noone;
	gifData      = {delay: 1};
	path_current = "";
	loading		 = 0;
	load_start_t = 0;
	surfaces	 = [];
	
	edit_time = 0;
	attributes.file_checker = true;
	array_push(attributeEditors, Node_Attribute("File Watcher", function() /*=>*/ {return attributes.file_checker}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("file_checker")})}));
	
	on_drop_file = function(path) {
		inputs[0].setValue(path);
		
		if(updatePaths(path)) { doUpdate(); return true; }
		return false;
	}
	
	insp1button = button(function() /*=>*/ { updatePaths(path_get(getInputData(0))); }).setTooltip(__txt("Refresh"))
		.setIcon(THEME.refresh_icon, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
		
	#region git reader
		function read_gif_init(path) {
			load_start_t = get_timer();
			
			var _gifCache = GifReadCache(path);
			if(_gifCache != undefined) {
				surface_array_free(surfaces);
				surfaces = [];
				spr      = _gifCache.sprite;
				gifData.delay = _gifCache.data.delay;
				
				print($"Load gif from cache finished in {(get_timer() - load_start_t) / 1_000} ms.")
				return;
			}
			
			spr_buffer  = buffer_load(path);
			gif_builder = new Gif(spr_buffer);
			loading     = 1;
			
			GIF_READING = true;
		}
		
		function read_gif_reading() {
			var _readComplete = gif_builder.reading();
			if(_readComplete) {
				spr_builder = new __gif_sprite_builder(gif_builder);
				loading = 2;
			}
		}
		
		function read_gif_building() {
			var _buildComplete = spr_builder.building();
			if(_buildComplete) read_gif_completed();
		}
		
		function read_gif_completed() {
			surface_array_free(surfaces);
				
			surfaces      = [];
			spr           = spr_builder._spr;
			gifData.delay = gif_builder.delay;
			GifCache(path_current, spr, gifData.delay);
			
			print($"Load gif finished in {(get_timer() - load_start_t) / 1_000} ms");
			
			triggerRender();
			loading = 0;
			
			gc_collect();
			
			buffer_delete(spr_buffer);
			GIF_READING = false;
			
			delete spr_builder;
			delete gif_builder;
		}
	#endregion
	
	static onPermissionAccepted = function() { 
		updatePaths();
		triggerRender(); 
	}
	
	function updatePaths(path = path_current) {
		if(path == -1) return false;
		if(!permissionCheck(path)) return noone;
		
		var ext   = string_lower(filename_ext(path));
		if(ext != ".gif") return false;
		
		var _name = string_replace(filename_name(path), filename_ext(path), "");
		
		if(!renamedManual) setDisplayName(_name, false, false);
		outputs[1].setValue(path);
		
		if(GIF_READING) return false;
		
		if(spr && sprite_exists(spr)) sprite_delete(spr);
		read_gif_init(path);
		
		if(path_current == "") first_update = true;
		path_current = path;
		edit_time    = max(edit_time, file_get_modify_s(path_current));	
		
		logNode($"Loaded file: {path}", false);
		return true;
	}
	
	////- Node
	
	static step = function() {
		switch(loading) {
			case 1 : read_gif_reading();  break;
			case 2 : read_gif_building(); break;
		}
		
		if(attributes.file_checker && file_exists_empty(path_current)) {
			var _modi = file_get_modify_s(path_current);
			
			if(_modi > edit_time) {
				edit_time = _modi;
				run_in(2, function() /*=>*/ { updatePaths(); triggerRender(); });
			}
		}
	}
	
	static update = function(frame = CURRENT_FRAME) {
		#region data
			var path = path_get(getInputData(0));
			if(path_current != path) updatePaths(path);
			
			var _edit = getInputData( 8);
			var _arr  = getInputData( 2);
			
			var _lop  = getInputData( 3);
			var _cus  = getInputData( 5);
			
			var _str  = getInputData(10);
			var _spd  = getInputData( 7);
			
			var _loop = getInputData( 3);
			var _strt = getInputData( 4);
			var _pbef = getInputData( 9);
			
			var _cust = getInputData( 5);
			var _cfrm = getInputData( 6);
			
			inputs[3].setVisible(!_arr);
			inputs[4].setVisible(!_cus);
			inputs[6].setVisible( _cus);
			inputs[7].setVisible(!_cus);
			
			parameters.timeline_override = _edit;
		#endregion
		
		detail.text = "";
		if(!spr || !sprite_exists(spr)) return;
		
		detail.text += $"{filename_name(path_current)}\n";
		detail.text += $"{sprite_get_number(spr)} frames, {gifData.delay*10} ms";
		
		b_match_len.setText($"Match Project Length [{sprite_get_number(spr)}]");
		b_match_fps.setText($"Match Project Framerate [{100/gifData.delay}]");
		
		var ww = sprite_get_width(spr);
		var hh = sprite_get_height(spr);
		
		var _outsurf = outputs[0].getValue();
		
		if(_arr) {
			var amo = sprite_get_number(spr);
			if(array_length(surfaces) == amo && is_surface(surfaces[0])) {
				outputs[0].setValue(surfaces);
				return;
			}
			
			surface_array_free(_outsurf);
			surfaces = array_create(amo);
			
			for( var i = 0; i < amo; i++ ) {
				surfaces[i] = surface_create_valid(ww, hh, attrDepth());
				
				surface_set_shader(surfaces[i]);
					draw_sprite(spr, i, 0, 0);
				surface_reset_shader();
			}
			
			outputs[0].setValue(surfaces);
			return;
		}
		
		var _len = sprite_get_number(spr);
		var _drw = true;
		var _frm = CURRENT_FRAME;
		
		if(_cust) _frm = _cfrm;
		else {
			if(_str) _frm = round(CURRENT_FRAME / TOTAL_FRAMES * _len * _spd) - (_strt - 1);
			else     _frm = CURRENT_FRAME * _spd - (_strt - 1);
		}
		
		if(!_pbef && _frm < 0) {
			surface_clear(_outsurf);
			return;
		}
		
		switch(_loop) {
			case ANIMATION_END.loop : 
				_frm = ((_frm % _len) + _len) % _len;
				break;
				
			case ANIMATION_END.ping :
				var plen = _len * 2 - 2;
				_frm = ((_frm % plen) + plen) % plen;
				
				if(_frm >= _len)
					_frm = plen - _frm;
				break;
				
			case ANIMATION_END.hold :
				_frm = clamp(_frm, 0, _len - 1);
				break;
				
			case ANIMATION_END.hide :	
				if(_frm < 0 || _frm >= _len) 
					_drw = false;
				break;
		}
		
		if(_frm < 0) _drw = false;
		
		_outsurf = surface_verify(_outsurf, ww, hh, attrDepth());
		outputs[0].setValue(_outsurf);
		outputs[2].setValue([ww, hh]);
		
		surface_set_shader(_outsurf);
			if(_drw) draw_sprite(spr, _frm, 0, 0);
		surface_reset_shader();
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		if(loading) draw_sprite_ui(THEME.loading, 0, xx + w * _s / 2, yy + h * _s / 2, _s, _s, current_time / 2, COLORS._main_icon, 1);
	}
	
	static onDestroy = function() {
		if(sprite_exists(spr)) sprite_flush(spr);
	}
	
	static dropPath = function(path) {
		if(is_array(path)) path = array_safe_get(path, 0);
		if(!file_exists_empty(path)) return;
		
		inputs[0].setValue(path);
	
	}
	
	timeline_content_dragging  = false;
	timeline_content_drag_type = 0;
	timeline_content_drag_sx   = 0;
	timeline_content_drag_mx   = 0;
	
	static drawTimeline = function(_x, _y, _s, _mx, _my, _panel) {
		if(!spr || !sprite_exists(spr)) return false;
		
		var _cust = getInputData( 5);
		if(_cust) return false;
		
		var _loop = getInputData( 3);
		var _strt = getInputData( 4);
		var _spd  = getInputData( 7);
		
		var _slen = sprite_get_number(spr);
		var _plen = _slen / _spd;
		
		var _ex0 = _x   + _strt * _s;
    	var _ex1 = _ex0 + _plen * _s;
    	var _ey0 = _y + ui(10) - ui(8);
    	var _ey1 = _y + ui(10) + ui(8);
    	
    	timeline_content_snap.points = [ _strt, _strt + _plen ];
    	
    	var _ew = _ex1 - _ex0;
    	var _eh = _ey1 - _ey0;
    	var _es = ui(4);
    	
    	var _hovC = _panel.pHOVER && point_in_rectangle(_mx, _my, _ex0, _ey0, _ex1, _ey1);
    	
    	var _hov = 0;
    	if(_hovC) _hov = 1;
    	
    	var baseC = getColor();
    	if(baseC == -1) baseC = CDEF.main_ltgrey;
    	
    	var _drg = timeline_content_dragging;
    	var _hlg = _hov || _drg;
    	draw_sprite_stretched_ext(THEME.box_r2, 0, _ex0, _ey0, _ew, _eh, baseC, .2 + _hlg * .3);
    	draw_sprite_stretched_add(THEME.box_r2, 1, _ex0, _ey0, _ew, _eh, baseC, .2);
    	
    	if(_drg) draw_sprite_stretched_ext(THEME.box_r2, 1, _ex0, _ey0, _ew, _eh, COLORS._main_accent, 1);
    	
    	draw_sprite_ui(THEME.gif_loop_type, _loop, _ex1 + ui(12), _y + ui(10), .7, .7, 0, COLORS._main_icon, .75);
    		
    	if(_hov && mouse_lpress(_panel.pFOCUS)) {
			timeline_content_dragging = true;
			
			timeline_content_drag_sx = _strt;
			timeline_content_drag_mx = _mx;
    	}
    	
    	if(timeline_content_dragging) {
    		var _shft = (_mx - timeline_content_drag_mx) / _s;
    		var _targ = round(timeline_content_drag_sx + _shft);
    		var _st   = _targ;
    		var _ed   = _targ + _plen;
    		
    		setHOTKEY(name, [Key(,MOD_KEY.ctrl), "Snap to Objects"]);
    		
    		if(!key_mod_press(KCONTROL)) {
	    		var _snaps = _panel.timeline_snap_points;
	    		var _sntr  = undefined;
	    		var _sntrP = undefined;
	    		
	    		for( var i = 0, n = array_length(_snaps); i < n; i++ ) {
	    			var _sn = _snaps[i];
	    			if(!is_struct(_sn))  continue;
	    			if(_sn.node == self) continue;
	    			
	    			for( var j = 0, m = array_length(_sn.points); j < m; j++ ) {
	    				var _p = _sn.points[j];
	    				
	    				if(abs(_p - _st) < 4/_s) { _sntr = _p;         _sntrP = _p; }
	    				if(abs(_p - _ed) < 4/_s) { _sntr = _p - _plen; _sntrP = _p; }
	    			}
	    		}
	    		
	    		if(_sntr != undefined) {
	    			_targ = _sntr;
	    			array_push(_panel.timeline_snap_line, _sntrP);
	    		}
    		}
    		
    		if(inputs[4].setValue(_targ))
    			UNDO_HOLDING = true;
    		
        	if(mouse_lrelease()) {
        		timeline_content_dragging = false;
        		UNDO_HOLDING = false;
        	}
    	}
    	
    	return _hov;
	}
	
	////- Serialize
	
	static postDeserialize = function( ) /*=>*/ {
		if(LOADING_VERSION < 1_20_07_5) {
			var _dat = load_map.inputs[4];
			
			if(has(_dat, "r") && has(_dat.r, "d"))
				_dat.r.d++;
		}
	}
}

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

function timelineItemNode_Image_gif(_node) : timelineItemNode(_node) constructor {
	
	static drawDopesheetOver = function(_x, _y, _s, _msx, _msy, _hover, _focus) {
		if(!is(node, Node_Image_gif))      return;
		if(!node.attributes.show_timeline) return;
		return;
		
		var _spr = node.spr;
		if(!sprite_exists(_spr)) return;
		
		var _rx, _ry;
		var _sw = sprite_get_width(_spr);
		var _sh = sprite_get_height(_spr);
		var _ss = h / max(_sw, _sh);
		
		var _hw = _sw * _ss / 2;
		var _hh = _sh * _ss / 2;
		var _aa;
		
		for (var i = 0, n = sprite_get_number(_spr); i < n; i++) {
			if(i >= NODE_TOTAL_FRAMES) break;
			
			_rx = _x + (i + 1) * _s;
			_ry = h / 2 + _y;
			
			_aa = .5 + .5 * (i == NODE_CURRENT_FRAME);
			draw_sprite_ext(_spr, i, _rx - _hw, _ry - _hh, _ss, _ss, 0, c_white, _aa);
		}
	}
	
	static onSerialize = function(_map) {
		_map.type = "timelineItemNode_Image_gif";
	}
	
}