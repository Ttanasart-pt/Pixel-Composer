function Node_create_ASE_File_Read(_x, _y, _group = noone) { 
	var path = "";
	if(NODE_NEW_MANUAL) {
		path = get_open_filename_compat("Aseprite File (*.aseprite, *.ase)|*.aseprite;*.ase", "");
		key_release();
		if(path == "") return noone;
	}
	
	var node = new Node_ASE_File_Read(_x, _y, _group);
	node.skipDefault();
	node.inputs[0].setValue(path);
	if(NODE_NEW_MANUAL) node.doUpdate();
	
	return node;
} 

function Node_create_ASE_File_Read_path(_x, _y, path) { 
	if(!file_exists_empty(path)) return noone;
	
	var node = new Node_ASE_File_Read(_x, _y, PANEL_GRAPH.getCurrentContext());
	node.skipDefault();
	node.inputs[0].setValue(path);
	
	return node;	
} 

function Node_ASE_File_Read(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "ASE File In";
	w    = 128;
	update_on_frame = false;
	requirePermission(PERM_TYPE.file_read);
	
	newInput( 0, nodeValue_FPath(   "Path" )).setDisplay(VALUE_DISPLAY.path_load, { filter: "Aseprite File (.ase, .aseprite)|*.ase;*.aseprite" });
	newInput( 1, nodeValue_Trigger( "Generate Layers" ));
	
	////- =Layers
	newInput( 3, nodeValue_Bool(    "Use cel Dimension", false ));
	
	////- =Tag
	newInput( 2, nodeValue_Text(    "Current Tag"     ));
	// 4
	
	newOutput( 0, nodeValue_Output( "Output",       VALUE_TYPE.surface, noone ));
	newOutput( 1, nodeValue_Output( "Content",      VALUE_TYPE.object,  self  )).setIcon(THEME.junc_aseprite, c_white);
	newOutput( 2, nodeValue_Output( "Path",         VALUE_TYPE.path,    ""    )).setVisible(false);
	newOutput( 3, nodeValue_Output( "Palette",      VALUE_TYPE.color,   []    )).setDisplay(VALUE_DISPLAY.palette).setVisible(false);
	newOutput( 4, nodeValue_Output( "Layers",       VALUE_TYPE.text,    []    )).setVisible(false);
	newOutput( 5, nodeValue_Output( "Tags",         VALUE_TYPE.text,    []    )).setVisible(false);
	newOutput( 8, nodeValue_Output( "Tilesets",     VALUE_TYPE.struct,  []    )).setVisible(false);
	newOutput( 6, nodeValue_Output( "Raw data",     VALUE_TYPE.struct,  {}    )).setVisible(false);
	newOutput( 7, nodeValue_Output( "Frame Amount", VALUE_TYPE.integer, 1     )).setVisible(false);
	// outputs 9
	
	b_set_frame  = button(function() /*=>*/ {return setFrames()}).setText("Match Animation Length")
	b_gen_layer  = button(function() /*=>*/ {return refreshLayers()}).setIcon(THEME.generate_layers).iconPad().setTooltip("Generate Layers");
	b_tag_import = button(function() /*=>*/ {return importTags(!key_mod_press(SHIFT))}).setIcon(THEME.tag_24).iconPad()
		.setTooltip(function() /*=>*/ {return key_mod_press(SHIFT)? "Import Tags as new Regions" : "Import Tags as Regions (match name)"});
	
	hold_visibility = true;
	hold_loop       = true;
	
	static drawLayer = function(_layer, _x, _y, _m, _hover, _focus, _depth = 0) {
		var _vis = attributes.layer_visible;
		var _lop = attributes.layer_loop;
		
		var  hh = ui(24);
		var  bs = ui(16);
		var _bx = _x + ui(24);
		var _tx = _bx + ui(16 * 2 + 4);
		var _index = _layer.index;
		
		if(_layer.type == 0) {
			var vis = array_safe_get_fast(_vis, _index, true);
			if(point_in_circle(_m[0], _m[1], _bx, _y + hh / 2, ui(8))) {
				draw_sprite_ui_uniform(THEME.junc_visible, vis, _bx, _y + hh / 2, 1, c_white);
				
				if(mouse_lpress(_focus))
					hold_visibility = !_vis[_index];
					
				if(mouse_lclick(_focus) && _vis[_index] != hold_visibility) {
					_vis[@ _index] = hold_visibility;
					triggerRender();
				}
			} else 
				draw_sprite_ui_uniform(THEME.junc_visible, vis, _bx, _y + hh / 2, 1, COLORS._main_icon, .5 + .5 * vis);
			_bx += bs + ui(4);
			
			var lop = array_safe_get_fast(_lop, _index, true);
			if(point_in_circle(_m[0], _m[1], _bx, _y + hh / 2, ui(8))) {
				draw_sprite_ui_uniform(THEME.prop_on_end, lop, _bx, _y + hh / 2, 1, c_white);
				
				if(mouse_lpress(_focus))
					hold_loop = !_lop[_index];
					
				if(mouse_lclick(_focus) && _lop[_index] != hold_loop) {
					_lop[@ _index] = hold_loop;
					triggerRender();
				}
			} else 
				draw_sprite_ui_uniform(THEME.prop_on_end, lop, _bx, _y + hh / 2, 1, COLORS._main_icon, .5 + .5 * lop);
			_bx += bs + ui(4);
			
		} else if(_layer.type == 1) {
			_bx += bs + ui(4);
			
			if(point_in_circle(_m[0], _m[1], _bx, _y + hh / 2, ui(8))) {
				draw_sprite_ui_uniform(THEME.folder_16, _layer.expand, _bx, _y + hh / 2, 1, c_white, 1);
				
				if(mouse_lpress(_focus))
					_layer.expand = !_layer.expand;
					
			} else 
				draw_sprite_ui_uniform(THEME.folder_16, _layer.expand, _bx, _y + hh / 2, 1, COLORS._main_icon, 1);
			_bx += bs + ui(4);
			
		} else if(_layer.type == 2) {
			var vis = array_safe_get_fast(_vis, _index, true);
			if(point_in_circle(_m[0], _m[1], _bx, _y + hh / 2, ui(8))) {
				draw_sprite_ui_uniform(THEME.junc_visible, vis, _bx, _y + hh / 2, 1, c_white);
				
				if(mouse_lpress(_focus))
					hold_visibility = !_vis[_index];
					
				if(mouse_lclick(_focus) && _vis[_index] != hold_visibility) {
					_vis[@ _index] = hold_visibility;
					triggerRender();
				}
			} else 
				draw_sprite_ui_uniform(THEME.junc_visible, vis, _bx, _y + hh / 2, 1, COLORS._main_icon, 0.5 + 0.5 * vis);
			_bx += bs + ui(4);
			
			draw_sprite_ui_uniform(THEME.tileset, 0, _bx, _y + hh / 2, .75, COLORS._main_icon, .5);
			_bx += bs + ui(4);
			
		}
		
		draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
		draw_text_add(_tx + _depth * ui(16), _y + hh / 2, _layer.name);
		
		var ch  = hh;
		    _y += hh;
		
		if(_layer.expand)
		for( var i = array_length(_layer.contents) - 1; i >= 0; i-- ) {
			var ly = _layer.contents[i];
			var lh = drawLayer(ly, _x, _y, _m, _hover, _focus, _depth + 1);
			
			_y += lh;
			ch += lh;
		}
		
		return ch;
	}
	
	layer_renderer_height = undefined;
	layer_renderer  = new Inspector_Custom_Renderer(function(_x, _y, _w, _m, _hover, _focus) { 
		var _h  = layer_renderer_height ?? 0;
		var _yy = _y + ui(8);
		var _hh = ui(16);
		
		draw_sprite_stretched_ext(THEME.ui_panel_bg, 1, _x, _y, _w, _h, COLORS.node_composite_bg_blend, 1);
		
		for( var i = array_length(layerGraph.contents) - 1; i >= 0; i-- ) {
			var _layer = layerGraph.contents[i];
			var lh = drawLayer(_layer, _x, _yy, _m, _hover, _focus);
			
			_yy += lh;
			_hh += lh;
		}
		
		layer_renderer_height = _hh;
		return _hh;
	}); 
	
	tag_renderer    = new Inspector_Custom_Renderer(function(_x, _y, _w, _m, _hover, _focus) { 
		var current_tag = getInputData(2);
		var amo = array_length(tags);
		var abx = ui(24);
		
		var by = _y;
		var hh = ui(32);
		var _h = hh * amo + ui(8);
		
		draw_sprite_stretched_ext(THEME.ui_panel_bg, 1, _x, by, _w, _h, COLORS.node_composite_bg_blend, 1);
		
		for( var i = 0, n = array_length(tags); i < n; i++ ) {
			var _yy = by + ui(4) + i * hh;
			var tag = tags[i];
			
			var _tagName = tag[$ "Name"];
			var cc = tag[$ "Color"];
			var st = tag[$ "Frame start"];
			var ed = tag[$ "Frame end"];
			var rn = ed - st + 1;
			
			var progFr = safe_mod(CURRENT_FRAME - _tag_delay, rn) + 1;
			var prog   = progFr / rn;
			var txt    = "";
			
			var _tgy = _yy + ui(2);
			var _tgh = hh  - ui(4);
			
			var _x1 = _x + ui(8);
			var _tw = _w - ui(16);
			
			if(tag[$ "Name"] == current_tag) {
				draw_sprite_stretched_ext(THEME.ui_panel, 0, _x1, _tgy, _tw, _tgh, cc, 0.5);
				
				draw_sprite_stretched_ext(THEME.ui_panel, 0, _x1, _tgy, _tw * prog, _tgh, cc, 0.85);
				draw_sprite_stretched_add(THEME.ui_panel, 1, _x1, _tgy, _tw * prog, _tgh, c_white, 0.1);
				
				txt = $"{progFr}/{rn}";
				
			} else {
				draw_sprite_stretched_ext(THEME.ui_panel, 0, _x1, _tgy, ui(10), _tgh, cc, 0.85);
				draw_sprite_stretched_add(THEME.ui_panel, 1, _x1, _tgy, ui(10), _tgh, c_white, 0.1);
				
				txt = $"{rn}";
			}
			
			if(_hover && point_in_rectangle(_m[0], _m[1], _x1, _yy, _x + _w - ui(8), _yy + hh)) {
				draw_sprite_stretched_add(THEME.ui_panel, 0, _x1, _tgy, _tw, _tgh, c_white, 0.1);
				
				if(mouse_lpress(_focus))
					inputs[2].setValue(current_tag == _tagName? "" : _tagName);
			}
			
			draw_set_text(f_p1, fa_left, fa_center, COLORS._main_text);
			draw_set_alpha(1);
			draw_text_add(_x + ui(28), _yy + hh / 2, tag[$ "Name"]);
			
			draw_set_halign(fa_right);
			draw_set_alpha(0.4);
			draw_text_add(_x + _w - ui(20), _yy + hh / 2, txt);
			
			draw_set_alpha(1);
		}
		
		tag_renderer.h = _h;
		return _h;
	}); 
	
	tile_renderer   = new Inspector_Custom_Renderer(function(_x, _y, _w, _m, _hover, _focus) { 
		var by = _y;
		var _h = ui(8);
		
		var tsize = ui(32);
		var tcol  = floor((_w - ui(8)) / tsize);
		
		draw_sprite_stretched_ext(THEME.ui_panel_bg, 1, _x, by, _w, tile_renderer.h, COLORS.node_composite_bg_blend, 1);
		by += ui(4);
		
		for( var i = 0, n = array_length(tilesets); i < n; i++ ) {
			var  tile = tilesets[i];
			var _name = tile.name;
			var  hh   = ui(24);
			
			var hv = _hover && point_in_rectangle(_m[0], _m[1], _x, by, _x + _w, by + hh);
			draw_sprite_ui(THEME.arrow, tile.expand * 3, _x + ui(16), by + hh / 2 + ui(2), 1, 1, 0, hv? COLORS._main_icon_light : COLORS._main_icon);
			draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text);
			draw_text_add(_x + ui(16 + 12), by + hh / 2, _name);
			
			if(hv && mouse_lpress(_focus)) tile.expand = !tile.expand;
			
			if(!tile.expand) {
				by += hh;
				_h += hh;
				continue;
			}
			
			var _c = 0;
			var ty = by + hh + ui(4);
			hh += tsize + ui(4);
			
			for( var j = 0; j < tile.tileAmount; j++ ) {
				var tx = _x + ui(4) + _c * tsize;
				
				var _tspr = tile.getTile(j);
				if(!is_surface(_tspr)) continue;
				
				draw_surface_fit(_tspr, tx+tsize/2, ty+tsize/2, tsize, tsize);
				draw_sprite_stretched_add(THEME.box_r2, 1, tx, ty, tsize, tsize, c_white, .2);
				
				_c++;
				if(_c >= tcol) {
					_c = 0;
					ty += tsize;
					hh += tsize;
				}
			}
			
			by += hh;
			_h += hh;
		}
		
		tile_renderer.h = _h;
		return _h;
	}); 
	
	input_display_list = [ trust_label, 0, b_set_frame, 
		[ "Layers",   false, noone, b_gen_layer  ], 3, layer_renderer, 
		[ "Tags",     false, noone, b_tag_import ], 2, tag_renderer,
		[ "Tilesets", false                      ], tile_renderer, 
	];
	
	output_display_list = [ 0, 1, 2, 3, 4, 5, 8, 6, 7 ];
	
	////- Nodes
	
	temp_surface = [ noone, noone, noone ];
	blend_temp_surface = noone;
	
	attributes.layer_visible = [];
	attributes.layer_loop    = [];
	attributes.interpolate   = 1;
	attributes.oversample    = 1;
	
	edit_time = 0;
	attributes.file_checker = true;
	array_push(attributeEditors, Node_Attribute("File Watcher", function() /*=>*/ {return attributes.file_checker}, function() /*=>*/ {return new checkBox(function() /*=>*/ {return toggleAttribute("file_checker")})}));
	
	path_current = "";
	first_update = false;
	
	content      = noone;
	
	tags         = [];
	_tag_delay   = 0;
	
	layers       = [];
	layerGraph   = new ase_layer("global", {});
	layerMap     = {};
	
	tilesets     = [];
	tilesetMap   = {};
	
	insp1button = button(function() /*=>*/ { updatePaths(path_get(getInputData(0))); triggerRender(); }).setTooltip(__txt("Refresh"))
		.setIcon(THEME.refresh_icon, 1, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	function refreshLayers() { 
		var _nh = 64;
		var nx = x + w + 32;
		var nh = (array_length(layers) - 1) / 2 * _nh;
		var ny = y - nh;
		
		var use_cel = getInputData(3);
		
		var lvs = [];
		for( var i = 0, n = array_length(layers); i < n; i++ ) {
			var _layer = layers[i];
			if(_layer.type != 0) continue;
			
			var _name  = _layer.name;
			var _node  = noone;
			
			for( var j = 0; j < array_length(outputs[1].value_to); j++ ) {
				var _targNode = outputs[1].value_to[j].node;
				if(!_targNode.active) continue;
				
				if(_targNode.display_name == _name) {
					_node = _targNode;
					break;
				}
			}
			
			if(_node == noone) {
				_node = nodeBuild("Node_ASE_layer", nx, ny + i * _nh);
				_node.skipDefault();
			}
			
			_node.inputs[0].setFrom(outputs[1]);
			_node.inputs[1].setValue(use_cel);
			_node.inputs[2].setValue(_name);
			_node.inputs[3].setValue(attributes.layer_loop[i]);
			if(!_node.renamedManual) _node.setDisplayName(_name, false, false);
			
			lvs[i] = _node;
		}
	} 
	
	function setFrames() {
		if(content == noone) return;
		var _frm = content[$ "Frame amount"];
		TOTAL_FRAMES = _frm;
		triggerRender();
	}
	
	function importTags(_matchName = false) {
		var _reg = PROJECT.animationRegions;
		
		for( var i = 0, n = array_length(tags); i < n; i++ ) {
			var _t = tags[i];
			var _region = undefined;
			var tName   = _t[$ "Name"] ?? "region";
			
			if(_matchName)
			for( var j = 0, m = array_length(_reg); j < m; j++ )
				if(_reg[j].label == tName) _region = _reg[j];
    		
    		if(_region == undefined) {
    			_region = new animationRegion();
    			PROJECT.addRegion(_region, false);
    		}
    		
	    	_region.label      = tName;
			_region.color      =  _t[$ "Color"] ?? c_white;
			_region.frameStart = (_t[$ "Frame start"] ?? 0) + 1;
			_region.frameEnd   = (_t[$ "Frame end"]   ?? 0) + 1;
		}
		
		PROJECT.regionUpdate();
	}
	
	static onPermissionAccepted = function() { 
		updatePaths();
		triggerRender(); 
	}
	
	function updatePaths(path = path_current) { 
		if(!active)    return false;
		if(path == -1) return false;
		if(!file_exists_empty(path)) { noti_warning("File not exist.", noone, self); return false; }
		if(!permissionCheck(path)) return noone;
		
		edit_time = max(edit_time, file_get_modify_s(path));
		
		// File
		path_current = path;
		var ext = string_lower(filename_ext(path));
		if(ext != ".ase" && ext != ".aseprite") return false;
		
		content = read_ase(path);
		if(content == noone) return false;
		
		update_on_frame = false;
		tags       = [];
		
		layers     = [];
		layerGraph = new ase_layer("global", {});
		layerMap   = {};
		
		tilesets   = [];
		tilesetMap = {};
		
		content.layerMap   = layerMap;
		content.tilesetMap = tilesetMap;
		
		var vis    = attributes.layer_visible;
		var lop    = attributes.layer_loop;
		var frames = content[$ "Frames"];
		if(array_empty(frames)) return false;
		
		// Process Data
		for( var i = 0, n = array_length(frames); i < n; i++ ) {
			var frame  = frames[i];
			var chunks = frame[$ "Chunks"];
			
			for( var j = 0; j < array_length(chunks); j++ ) {
				var chunk = chunks[j];
				
				switch(chunk[$ "Type"]) {
					case 0x2019: //palette
						var pals = chunk[$ "Palette"];
						var pamo = array_length(pals)
						var plt  = array_create(pamo);
						var par  = array_create(pamo);
						
						for( var k = 0; k < pamo; k++ ) {
							var _clr = pals[k];
							var _r   = _clr[$ "Red"]   ?? 0;
							var _g   = _clr[$ "Green"] ?? 0;
							var _b   = _clr[$ "Blue"]  ?? 0;
							var _a   = _clr[$ "Alpha"] ?? 0;
							
							plt[k] = [ _r, _g, _b, _a ];
							par[k] = make_color_rgba(_r, _g, _b, _a);
						}
						
						content[$ "Palette"] = plt;
						outputs[3].setValue(par);
						break;
						
					case 0x2004: //layer
						var name = chunk[$ "Name"];
						var type = chunk[$ "Layer type"];
						var chid = chunk[$ "Child level"];
						
						var _layer = new ase_layer(name, chunk, type, self);
						_layer.index = array_length(layers);
						array_push(layers, _layer);
						layerMap[$ name] = _layer;
						
						var _group = layerGraph;
						repeat(chid) _group = array_empty(_group.contents)? _group : array_last(_group.contents);
						array_push(_group.contents, _layer);
						
						array_push(vis, true);
						array_push(lop, true);
						break;
						
					case 0x2005: //cel
						var _layer = chunk[$ "Layer index"];
						var cel	= new ase_cel(layers[_layer], chunk, content);
						
						layers[_layer].setFrameCel(i, cel);
						if(i > 0) lop[_layer] = false;
						break;
						
					case 0x2023: //tileset
						var _name = chunk[$ "Name"];
						if(_name == "") _name = "Tileset";
						var _tile = new ase_tileset(_name, chunk);
						
						array_push(tilesets, _tile);
						tilesetMap[$ _name] = _tile;
						break;
				}
			}
		}
		
		// Tags
		var chunks = frames[0][$ "Chunks"];
		for( var j = 0; j < array_length(chunks); j++ ) {
			var chunk = chunks[j];
			if(chunk[$ "Type"] != 0x2018) continue;
			tags = chunk[$ "Tags"];
		}
		
		var _names = {};
		for( var i = 0, n = array_length(tags); i < n; i++ ) {
			var _t = tags[i];
			var _n = _t[$ "Name"];
			
			if(struct_has(_names, _n)) {
				_names[$ _n]++;
				_t[$ "Name"] += $"_{_names[$ _n]}"
				
			} else
				_names[$ _n] = 0;
		}
		
		// Layers
		var _names = {};
		for( var i = 0, n = array_length(layers); i < n; i++ ) {
			var _l = layers[i];
			var _n = _l[$ "name"];
			
			if(struct_has(_names, _n)) {
				_names[$ _n]++;
				_l[$ "name"] += $"_{_names[$ _n]}"
				
			} else
				_names[$ _n] = 0;
			
			if(!struct_has(_l, "cels")) continue;
			var cel = _l.cels;
			
			if(array_length(cel) > 1) 
				update_on_frame = true;
		}
		
		logNode($"Loaded file: {path}", false);
		return true;
	} 
	
	static step = function() { 
		if(!attributes.file_checker) return;
		if(!file_exists_empty(path_current)) return;
		
		if(file_get_modify_s(path_current) > edit_time) 
			run_in_s(PREFERENCES.file_watcher_delay, function() /*=>*/ { updatePaths(); triggerRender(); });
	}
	
	static update = function(frame = CURRENT_FRAME) { 
		var path = path_get(getInputData(0));
		var current_tag = getInputData(2);
		
		outputs[2].setValue(path);
		outputs[6].setValue(content);
		outputs[8].setValue(tilesets);
		
		if(!update_on_frame) frame = 0;
		if(path_current != path) updatePaths(path);
		if(content == noone) return;
		
		var tag = noone;
		var tagNames = array_create(array_length(tags));
		for( var i = 0, n = array_length(tags); i < n; i++ ) {
			tagNames[i] = tags[i][$ "Name"];
			if(tags[i][$ "Name"] == current_tag) {
				tag = tags[i];
				break;
			}
		}
		
		outputs[5].setValue(tagNames);
		outputs[7].setValue(content[$ "Frame amount"]);
		
		_tag_delay = 0;
		for( var i = 0; i < array_length(inputs[2].animator.values); i++ ) {
			var kf = inputs[2].animator.values[i];
			if(kf.time > frame) break;
			_tag_delay = kf.time;
		}
		
		var vis = attributes.layer_visible;
		var lop = attributes.layer_loop;
		var ww  = content[$ "Width"];
		var hh  = content[$ "Height"];
		
		var surf = outputs[0].getValue();
		    surf = surface_verify(surf, ww, hh);
		outputs[0].setValue(surf);
		
		for (var i = 0, n = array_length(temp_surface); i < n; i++) {
			temp_surface[i] = surface_verify(temp_surface[i], ww, hh);
			surface_clear(temp_surface[i]);
		}
		
		var _bg = 0;
		var _layerNames = array_create(array_length(layers));
		blend_temp_surface = temp_surface[2];
		
		for( var i = 0, n = array_length(layers); i < n; i++ ) {
			var _layer = layers[i];
			
			_layerNames[i] = _layer.name;
			_layer.tag = tag;
			
			var _v  = array_safe_get_fast(vis, i, true);
			var _l  = array_safe_get_fast(lop, i, false);
			if(!_v) continue;
			
			var cel = _layer.getCel(frame - _tag_delay, _l);
			if(!cel) continue;
			
			var alp = _layer.alpha * cel.alpha;
			var _inSurf = cel.getSurface();
			if(!is_surface(_inSurf)) continue;
			
			var xx = cel.data[$ "X"] ?? 0;
			var yy = cel.data[$ "Y"] ?? 0;
			
			surface_set_shader(temp_surface[_bg], sh_sample, true, BLEND.over);
				draw_surface_blend_ext(temp_surface[!_bg], _inSurf, xx, yy, 1, 1, 0, c_white, alp);
			surface_reset_shader();
			
			_bg = !_bg;
		}
		
		outputs[4].setValue(_layerNames);
		surface_set_shader(surf);
			draw_surface_safe(temp_surface[!_bg]);
		surface_reset_shader();
	} 
	
	////- Serialize
	
	static attributeDeserialize = function(attr) { 
		attributeDeserializeBase(attr);
		if(has(attr, "layer_visible")) attributes.layer_visible = attr.layer_visible;
	} 
	
	////- Actions
	
	static on_drop_file = function(path) { 
		inputs[0].setValue(path); 
		doUpdate(); 
		return true; 
	} 
	
	static dropPath = function(path) { 
		if(is_array(path)) path = array_safe_get(path, 0);
		if(!file_exists_empty(path)) return;
		
		inputs[0].setValue(path); 
		check_directory_redirector(path);
	}
}