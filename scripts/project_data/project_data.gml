#region global
	globalvar PROJECTS;
	globalvar PROJECT; PROJECT = noone;
	
	#macro DEF_SURF_W  PROJECT.attributes.surface_dimension[0]
	#macro DEF_SURF_H  PROJECT.attributes.surface_dimension[1]
	#macro DEF_SURF    PROJECT.attributes.surface_dimension
	#macro DEF_PALETTE PROJECT.attributes.palette
	
	#macro PROJ_SURF_W  project.attributes.surface_dimension[0]
	#macro PROJ_SURF_H  project.attributes.surface_dimension[1]
	#macro PROJ_SURF    project.attributes.surface_dimension
	#macro PROJ_PALETTE project.attributes.palette
	
	#macro NPROJ_SURF_W  node.project.attributes.surface_dimension[0]
	#macro NPROJ_SURF_H  node.project.attributes.surface_dimension[1]
	#macro NPROJ_SURF    node.project.attributes.surface_dimension
	#macro NPROJ_PALETTE node.project.attributes.palette
	
	function Layer() constructor {
		name  = "New Layer";
		nodes = [];
	}
	
	globalvar PROJECT_ATTRIBUTES; PROJECT_ATTRIBUTES = {
		strict            : false,
		surface_dimension : [ 32, 32 ],
		palette           : [ ca_white, ca_black ],
		palette_fix       : false,
		export_dir        : "",
		shader            : 0, 
		
		color_depth       : 1,
		interpolate       : 0,
		oversample        : 3,
		
		global_layer      : false, 
		slideshow_render_only : false, 
	}
	
	function __initProjectAttr() {
		var f = json_load_struct(PREFERENCES_DIR + "default_project.json");
		struct_override(PROJECT_ATTRIBUTES, f);
		PROJECT_ATTRIBUTES.surface_dimension = array_verify(PROJECT_ATTRIBUTES.surface_dimension, 2);
	}

	function __initProject() {
		refreshDefaultMeta();
		
		PROJECT  = new Project().setTrust(PREFERENCES.trust_level <= 1);
		PROJECTS = [ PROJECT ];
	}
#endregion

function Project() constructor {
	active	= true;
	
	seed        = seed_random(6);
	meta        = __getdefaultMetaData();	
	path	    = "";
	thumbnail   = "";													
	version     = SAVE_VERSION;
	versions    = VERSION_STRING;
	is_nightly  = NIGHTLY;
	freeze      = false;
	
	usage_timer = 0;
	
	modified    = false;
	readonly    = false;
	safeMode    = false;
	online      = false;
	
	allNodes    = [];
	nodes	    = [];
	nodeTopo    = [];
	nodeTree    = new NodeTreeItem();
	nodeMap	    = ds_map_create();
	nodeNameMap = ds_map_create();
	nodeTopoID  = "";
	pinnedNode  = [];
	
	pathInputs  = [];
	
	composer         = noone;
	animator	     = new AnimationManager(self);
	globalNode	     = new Node_Global().setProject(self);
	
	load_layout      = false;
	previewNode      = "";
	inspectingNode   = "";
	
	previewGrid      = variable_clone(PREFERENCES.project_previewGrid);
	previewSetting   = variable_clone(PREFERENCES.project_previewSetting);
	previewRuler     = [];
	
	graphGrid        = variable_clone(PREFERENCES.project_graphGrid);
	graphDisplay     = variable_clone(PREFERENCES.project_graphDisplay);
	graphConnection  = variable_clone(PREFERENCES.project_graphConnection);
	graphBGIndexData = undefined;
	graphBG          = undefined;
	
	animationDisplay = variable_clone(PREFERENCES.project_animationDisplay);
	
	onion_skin = {
		enabled : false,
		range   : [ -1, 1 ],
		step    : 1,
		color   : [ cola(c_red), cola(c_blue) ],
		alpha   : 0.5,
		on_top  : true,
	};
	
	addons = {};
	data   = {};
	
	timelines  = new timelineItemGroup();
	trackAnim  = new Process_Anim();
	randomizer = new Project_Randomizer();
	notes      = [];
	
	favoritedValues        = [];
	customPanels           = [];
	
	timelineMarkers        = [];
	timelineMarkersArray   = [];
	
	nodeStoredPosition     = {};
	
	#region ===================== TUNNEL =====================
		tunnels_in  = {};
		tunnels_out = {};
		tunnel_keys = [];
		
		static checkTunnels = function() /*=>*/ {
			tunnels_in  = {};
			tunnels_out = {};
			tunnel_keys = [];
			
			for( var i = 0, n = array_length(allNodes); i < n; i++ ) {
				var _n = allNodes[i];
				if(!_n.active) continue;
				
				if(is(_n, Node_Tunnel_In)) {
					var _key = _n.inputs[0].getValue();
					if(_key == "") continue;
					
					var _scp = _n.inputs[6].getValue();
					if(_scp == 1) _key = $"{getNodeID(_n.group)}|{_key}";
					_n.__key = _key;
					
					tunnels_in[$ _key] = _n;
					array_push(tunnel_keys, _key);
					
				} else if(is(_n, Node_Tunnel_Out)) {
					var _key = _n.inputs[0].getValue();
					_n.__key = _key;
					
					if(_key == "") continue;
					var _arr = tunnels_out[$ _key] ?? [];
					array_push(_arr, _n);
					
					tunnels_out[$ _key] = _arr;
					
				}
			}
		}
	#endregion
	
	#region ================== GLOBAL LAYER ==================
		globalLayer_surface   = noone;
		globalLayer_nodes     = [];
		globalLayer_node_disp = [];
		globalLayer_output    = [];
		
		temp_surface       = array_create(3,noone);
		blend_temp_surface = noone;
		outputNode         = noone;
		
		static getAttribute = function() /*=>*/ {return 0};
		
		static globalLayer_compose = function() /*=>*/ {
			var _dim = attributes.surface_dimension;
			
			globalLayer_surface = surface_verify(globalLayer_surface, _dim[0], _dim[1]);
			for( var i = 0, n = array_length(temp_surface); i < n; i++ ) temp_surface[i] = surface_verify(temp_surface[i], _dim[0], _dim[1]);
			
			blend_temp_surface = temp_surface[2];
			
			var _drawData = [];
			
			for( var i = 0, n = array_length(globalLayer_nodes); i < n; i++ ) {
				var _node = globalLayer_nodes[i];
				if(!_node.active)       continue;
				if(!_node.renderActive) continue;
				
				var _depth = _node.inputs[1].getValue();
				
				var _surf = _node.layer_surf;
				var _pos  = _node.layer_pos;
				var _anc  = _node.layer_anc;
				var _rot  = _node.layer_rot;
				var _sca  = _node.layer_sca;
				
				array_push(_drawData, {
					depth :   _depth,
					surface : _surf,
					
					pos : _pos,
					anc : _anc,
					rot : _rot,
					sca : _sca,
					
					node : _node,
				});
			}
			
			array_sort(_drawData, function(a,b) /*=>*/ {return b.depth - a.depth});
			globalLayer_node_disp = [];
			
			var _len = array_length(_drawData);
			for( var i = 0; i < _len; i++ ) globalLayer_node_disp[i] = _drawData[_len - i - 1].node;
			
			var _bg = 0;
			
			for( var i = 0, n = array_length(_drawData); i < n; i++ ) {
				var _data = _drawData[i];
				
				var _s   = _data.surface;
				var _pos = _data.pos;
				var _anc = _data.anc;
				var _rot = _data.rot;
				var _sca = _data.sca;
				
				if(!is_surface(_s)) continue;
				var _ww = surface_get_width_safe(_s);
				var _hh = surface_get_height_safe(_s);
				var _sw = _ww * _sca[0];
				var _sh = _hh * _sca[1];
				
				var _ax = _anc[0] * _sw;
				var _ay = _anc[1] * _sh;
				
				var _cx = _pos[0];
				var _cy = _pos[1];
				
				var _d0 = point_rotate(_cx - _ax, _cy - _ay, _cx, _cy, _rot);
				
				surface_set_shader(temp_surface[_bg], sh_sample, true, BLEND.over);
					try { draw_surface_blend_ext(temp_surface[!_bg], _s, _d0[0], _d0[1], _sca[0], _sca[1], _rot); }
					catch(e) { noti_warning(e); }
				surface_reset_shader();
				
				_bg = !_bg;
			}
			
			surface_set_shader(globalLayer_surface);
				draw_surface_safe(temp_surface[!_bg]);
			surface_reset_shader();
		};
		
		static getOutputSurface = function() {
			if(outputNode == noone || !outputNode.active || !outputNode.renderActive)  
				return globalLayer_surface;
			return outputNode.outputSurface;
		}
	#endregion
	
	#region ===================== BINDERS ====================
		bind_gamemaker = noone;
		bind_godot     = noone;
		
		gamemaker_editWidget = new gamemakerPathBox(self);
	#endregion
	
	#region =================== ATTRIBUTES ===================
		attributes = variable_clone(PROJECT_ATTRIBUTES);
		attributes.bind_gamemaker_path = "";
		attributes.bind_godot_path     = "";
		attributes.env_variables       = {
			"json_asset_dir": "-",
		};
			
		attributes.update_on_release   = false;
		attributes.autosave            = false;
		attributes.auto_organize       = false;
		attributes.render_topo         = false;
		attributes.use_unit_in_connect = true;
		
		static setAttribute = function(_k,_v) /*=>*/ {
			recordAction_variable_change(attributes, _k, variable_clone(attributes[$ _k])).setTrigger(function() /*=>*/ {return RenderAll()});
			
			attributes[$ _k]         = _v;
			PROJECT_ATTRIBUTES[$ _k] = _v;
			RenderAll(); 
			return true;
		}
		
		static toggleAttribute = function(_k) /*=>*/ {
			var _v = !attributes[$ _k];
			attributes[$ _k]         = _v;
			PROJECT_ATTRIBUTES[$ _k] = _v;
			RenderAll(); 
			return true;
		}
		
		static initEditor = function() /*=>*/ {
			attributeEditor = [
				[ "Dimension", "surface_dimension", new vectorBox(2, 
					function(val, index) /*=>*/ { 
						var _dim = [attributes.surface_dimension[0], attributes.surface_dimension[1]];
						    _dim[index] = round(val); 
						
						setAttribute("surface_dimension", _dim);
						return true; 
						
					}).setSlideInt().setLink(), 
					
					function(junc) /*=>*/ {
						if(!is(junc, NodeValue)) return;
						
						var _res = [ attributes.surface_dimension[0], attributes.surface_dimension[1] ];
						var _val = junc.getValue();
						
						switch(junc.type) {
							case VALUE_TYPE.float : 
							case VALUE_TYPE.integer : 
								if(is_real(_val)) 
									_res = [ _val, _val ];
								else if(is_array(_val) && array_length(_val) >= 2) {
									_res[0] = is_real(_val[0])? _val[0] : 1;
									_res[1] = is_real(_val[1])? _val[1] : 1;
								}
								break;
								
							case VALUE_TYPE.surface : 
								if(is_array(_val)) _val = array_safe_get_fast(_val, 0);
								if(is_surface(_val)) 
									_res = surface_get_dimension(_val);
								break;
						}
						
						setAttribute("surface_dimension", _res);
					} 
				],
				
				[ "Palette", "palette", new buttonPalette(function(pal) /*=>*/ { setPalette(pal); RenderAll(); return true; }), 
					function(junc) /*=>*/ {
						if(!is(junc, NodeValue)) return;
						if(junc.type != VALUE_TYPE.color || junc.display_type != VALUE_DISPLAY.palette) return;
						
						setPalette(junc.getValue());
					} 
				],
				
				[ "Color Depth", "color_depth", new scrollBox(array_copy_trim_start(global.SURFACE_FORMAT_NAME, 2), function(i) /*=>*/ {
					return setAttribute("color_depth", i);
					
				}).setFrontButton(button(function() /*=>*/ {
					var i = attributes.color_depth == 1? 4 : 1;
					return setAttribute("color_depth", i);
					
				}).setIcon(s_attr_colordepth, function() /*=>*/ {return attributes.color_depth >= 4}, COLORS._main_icon_light)).setUpdateHover(false) ], 
				
				[ "Interpolation", "interpolate", new scrollBox(array_copy_trim_start(global.SURFACE_INTERPOLATION, 1), function(i) /*=>*/ {
					return setAttribute("interpolate", i);
					
				}).setFrontButton(button(function() /*=>*/ {
					var i = !bool(attributes.interpolate);
					return setAttribute("interpolate", i);
					
				}).setIcon(s_attr_interpolate, function() /*=>*/ {return bool(attributes.interpolate)}, COLORS._main_icon_light)).setUpdateHover(false) ], 
				
				[ "Oversample", "oversample", new scrollBox(array_copy_trim_start(global.SURFACE_OVERSAMPLE, 1), function(i) /*=>*/ {
					return setAttribute("oversample", i);
					
				}).setFrontButton(button(function() /*=>*/ {
					var i = !bool(attributes.oversample) * 3;
					return setAttribute("oversample", i);
					
				}).setIcon(s_attr_oversample, function() /*=>*/ {return bool(attributes.oversample)}, COLORS._main_icon_light)).setUpdateHover(false) ], 
				
				[ "Shader", "shader", new scrollBox(["Phong", "PBR"], function(i) /*=>*/ {
					return setAttribute("shader", i);
					
				}).setFrontButton(button(function() /*=>*/ {
					var i = !bool(attributes.shader);
					return setAttribute("shader", i);
					
				}).setIcon(s_attr_shader, function() /*=>*/ {return bool(attributes.shader)}, COLORS._main_icon_light)).setUpdateHover(false) ], 
				
				-1, 
				
				[ "Export Directory", "export_dir", textBox_Text(function(str) /*=>*/ { attributes.export_dir = str; return true; })
					.setSideButton( button(function() /*=>*/ { 
						var _fpath = get_open_directory_compat(attributes.export_dir); key_release();
						if(_fpath != "") attributes.export_dir = _fpath;
					}).setIcon(THEME.button_path_icon, 0, COLORS._main_icon)
					) ],
				
				[ "Autosave",             "autosave",              new checkBox(function() /*=>*/ {return toggleAttribute("autosave")})              ],
				[ "Layers",               "global_layer",          new checkBox(function() /*=>*/ {return toggleAttribute("global_layer")})          ],
				[ "Render only in Slide", "slideshow_render_only", new checkBox(function() /*=>*/ {return toggleAttribute("slideshow_render_only")}) ],
				
			];
			
		} if(!IS_CMD) initEditor();
		
		static setPalette = function(pal = noone) { 
			if(pal != noone) {
				for (var i = 0, n = array_length(pal); i < n; i++) 
					pal[i] = cola(pal[i], _color_get_alpha(pal[i]));
				
				attributes.palette = pal; 
				PROJECT_ATTRIBUTES.palette = array_clone(pal);
			}
			
			palettes = paletteToArray(attributes.palette); 
		} setPalette();
	#endregion
	
	static stepBegin = function() { 
		if(useSlideShow && attributes.slideshow_render_only && slideShow_current != noone) {
			var x0 = slideShow_current.x - slideShow_current.slide_size[0];
			var y0 = slideShow_current.y - slideShow_current.slide_size[1];
			var x1 = slideShow_current.x + slideShow_current.slide_size[0];
			var y1 = slideShow_current.y + slideShow_current.slide_size[1];
			
			for( var i = 0, n = array_length(allNodes); i < n; i++ ) {
				var _n = allNodes[i];
				if(_n.is_controller) continue;
				
				_n.renderActive = point_in_rectangle(_n.x, _n.y, x0, y0, x1, y1);
			}
		}
		
		animator.is_simulating = array_any(allNodes, function(a,i) /*=>*/ {return a.is_simulation});
		array_foreach(allNodes, function(n,i) /*=>*/ { if(n.active) n.stepBegin(); return true; });
	}
	
	static step = function() {
		usage_timer += DELTA_TIME;
		slideShowPreStep();
			
		animator.step();
		globalNode.step();
		
		try {
			array_foreach(allNodes, function(n,_) /*=>*/ { 
				if(!n.active || !n.renderActive) return false; 
				if(n.step != undefined) n.step();
				return false;
			});
				
		} catch(e) {
			noti_warning("Node Step error: " + exception_print(e));
		}
	}
	
	static postStep = function() { slideShowPostStep(); }
	
	////- Trust
	
	trusted     = false;            
	
	static setTrust = function(t) /*=>*/ { 
		trusted = t; 
		if(!trusted && PREFERENCES.untrust_safe) safeMode = true;
		return self; 
	}
	
	static evalTrust = function(t) /*=>*/ { 
		if(trusted && t == false) noti_warning("Trust level re-evaluated.");
		setTrust(t);
		return self; 
	}
	
	static checkTrust = function() /*=>*/ { setTrust(meta.checkTrust()); }
	
	////- Data
	
	thumbnailSpr  = undefined;
	thumbnailPath = "";
	
	static getThumbnail = function() {
		if(thumbnailSpr != undefined) return thumbnailSpr;
		
		if(meta.file_id != 0) fetchWorkshopPreview();
		else thumbnailSpr = project_get_thumbnail(path);
		
		return thumbnailSpr;
	}
	
	static fetchWorkshopPreview = function() {
		var _pth = filename_combine(ROAMING_DIRECTORY, $"ugc\\{meta.file_id}");
		if(file_exists(_pth + ".png")) { thumbnailPath = _pth + ".png"; thumbnailSpr = sprite_add_center(thumbnailPath); return; }
		if(file_exists(_pth + ".gif")) { thumbnailPath = _pth + ".gif"; thumbnailSpr = sprite_add_gif(thumbnailPath);    return; }
		directory_verify(filename_dir(_pth));
		thumbnailPath  = _pth;
		
		thumbnailSpr = -1;
		asyncCallGroup("steam", steam_ugc_request_item_details(meta.file_id, 30), function(_params, _data) /*=>*/ {
			var _result = _data[? "result"];
			if(_result != ugc_result_success) {
				var errStr = steam_ugc_get_error(_result);
				noti_status($"UGC query error {_result}: {errStr}");
				return;
			}
			
			downloadPreview(_data);
		});
	}
	
	static downloadPreview = function(_data) {
		var _hpr = int64(_data[? "handle_preview_file"]);
		asyncCallGroup("steam", steam_ugc_download(_hpr, $"ugc\\{meta.file_id}"), function(_params, _data) /*=>*/ {
			var _result = _data[? "result"];
			var _type   = _data[? "event_type"];
			thumbnailSpr = -2;
			
			if(_result != ugc_result_success) {
				var errStr = steam_ugc_get_error(_result);
				noti_status($"UGC get thumbnail error {_result}: {errStr}");
				return;
			}
			
			var _pth = _data[? "original_filename"];
			var _dst = filename_combine(ROAMING_DIRECTORY, _data[? "dest_filename"]);
			var _ext = string_lower(filename_ext(_pth));
			thumbnailPath = filename_change_ext(thumbnailPath, _ext);
			file_rename(_dst, thumbnailPath);
			
			if(_ext == ".png") { thumbnailSpr = sprite_add_center(thumbnailPath); return; }
			if(_ext == ".gif") { thumbnailSpr = sprite_add_gif(thumbnailPath);    return; }
			
			noti_status($"UGC get thumbnail error: File not found {thumbnailPath}");
		});
	}
		
	////- Node
	
	static getNodeFromID = function(_id) { return ds_map_try_get(nodeMap, _id, noone); }
	
	static purgeAll = function() {
		for( var i = 0, n = array_length(allNodes); i < n; i++ ) 
			allNodes[i].purgeData();
	}
	
	static nodePinToggle = function(_n) /*=>*/ { array_toggle(      pinnedNode, _n.node_id ); return self; }
	static nodePinAdd    = function(_n) /*=>*/ { array_push_unique( pinnedNode, _n.node_id ); return self; }
	static nodePinRemove = function(_n) /*=>*/ { array_remove(      pinnedNode, _n.node_id ); return self; }
	
	////- Render
	
	static preRender = function() {
		globalNode.update();
		checkTunnels();
		
		array_foreach(allNodes, function(n) /*=>*/ { 
			if(!n.active) return; 
			n.projectPreUpdate();
			
			if(n.__mask_index != undefined)  n.checkMask();
			if(!array_empty(n.inputMappable)) n.checkMap();
		});
	}
	
	static postRender = function() {
		array_foreach(allNodes, function(n) /*=>*/ { 
			if(!n.active) return; 
			n.projectPostUpdate();
			
			if(n.postRender) n.postRender(); 
		});
		
		globalLayer_compose();
		if(attributes.auto_organize) node_auto_organize(nodes);
		
		graphBG = undefined;
		if(graphBGIndexData != undefined) {
			var _node = getNodeFromID(graphBGIndexData[0]);
			if(_node) {
				var _outp = _node.outputs[graphBGIndexData[1]];
				graphBG = _outp.getValue();
			}
		}
		
	}

	static onRenderingStart = function() {}
	static onRenderingEnd   = function() {
		array_foreach(allNodes, function(n) /*=>*/ { if(n.active && n.onAnimationEnd != undefined) n.onAnimationEnd(); });
	}

	////- Slideshow

	useSlideShow      = false;
	slideShow         = {};
	slideShow_keys    = [];
	slideShow_index   = 0;
	slideShow_amount  = 0;
	slideShow_current = noone;
	
	static slideShowPreStep = function() { slideShow = {}; }
	
	static slideShowPostStep = function() {
		slideShow_keys = variable_struct_get_names(slideShow);
		array_map_ext(slideShow_keys, function(s) /*=>*/ {return toNumber(s)});
		array_sort(slideShow_keys, true);
		
		slideShow_amount  = array_length(slideShow_keys);
		useSlideShow      = slideShow_amount > 0;
		slideShow_current = struct_try_get(slideShow, array_safe_get(slideShow_keys, slideShow_index, 0), noone);
	}
	
	static slideShowSet = function(index) { 
		slideShow_index   = index;
		slideShow_current = struct_try_get(slideShow, array_safe_get(slideShow_keys, slideShow_index, 0), noone);
		return slideShow_current;
	}
	
	////- Action
	
	autosave_ts = undefined;
	static setModified = function() {
		modified = true;
		
		if(path != "" && attributes.autosave) {
			if(autosave_ts && time_source_get_state(autosave_ts) == time_source_state_active)
				time_source_destroy(autosave_ts);
			autosave_ts = run_in_s(1, function(pr) /*=>*/ {return SAVE(pr)}, [self]);
		}
	}

	static cleanup = function() {
		array_foreach(allNodes, function(_n) /*=>*/ { 
			_n.active = false; 
			_n.cleanUp(); 
			delete _n;
		});
		
		ds_map_destroy(nodeMap);
		ds_map_destroy(nodeNameMap);
		
		run_in_s(1, function() /*=>*/ { gc_collect(); gc_enable(true); });
		
		ds_stack_clear(UNDO_STACK);
	}
		
	static toString = function() { return $"ProjectObject [{path}]"; }
	
	static getVar = function(key) { 
		if(has(attributes.env_variables, key))
			return attributes.env_variables[$ key];
			
		attributes.env_variables[$ key] = "";
		return "";
	}
	
	static markerUpdate = function() {
		var _len = array_length(timelineMarkers);
		timelineMarkersArray = array_verify(timelineMarkersArray, _len);
		for( var i = 0; i < _len; i++ )
			timelineMarkersArray[i] = timelineMarkers[i].frame;
	}
	
	////- Region
	
	animationRegions       = [];
	animationRegionDisplay = [];
	
	static addRegion = function(_reg, _update = true) {
		array_push(animationRegions, _reg);
    	if(_update) regionUpdate();
	}
	
	static regionUpdate = function() {
		for( var i = 0, n = array_length(animationRegions); i < n; i++ ) {
			var _r = animationRegions[i];
			var _min = min(_r.frameStart, _r.frameEnd);
			var _max = max(_r.frameStart, _r.frameEnd);
			
			_r.frameStart = _min;
			_r.frameEnd   = _max;
		}
		
		array_sort(animationRegions, function(a,b) /*=>*/ {return a.frameStart == b.frameStart? sign(a.frameEnd - b.frameEnd) : 
		                                                                    sign(a.frameStart - b.frameStart)});
		
		animationRegionDisplay = [];
		var _rmao = array_length(animationRegions);
		var _reg  = array_clone(animationRegions, 1);
		var _coll = array_create(_rmao, 0);
		
		var _line  = [];
		var _cur   = -infinity;
		var _total = 0;
		
		while(_total < _rmao) {
			_line = [];
			_cur  = -infinity;
				
			for( var i = 0, n = _rmao; i < n; i++ ) {
				var r = _reg[i];
				if(_coll[i] == 1) continue;
				
				if(r.frameStart > _cur - 1) {
					_coll[i] = 1;
					_total++;
					
					array_push(_line, r);
					_cur = r.frameEnd;
					
				} 
			}
			
			if(!array_empty(_line))
				array_push(animationRegionDisplay, _line);
		}
		
	}
	
	static getRegion = function(_name) {
		for( var i = 0, n = array_length(animationRegions); i < n; i++ ) {
			var _reg = animationRegions[i];
			if(_reg.label == _name) return _reg;
		}
		
		return undefined;
	}
	
	static setRegion = function(_name) {
		var _reg = getRegion(_name);
		if(_reg != undefined) 
			animator.region_selecting = _reg;
		return _reg;
	}
	
	static storeNodePosition = function(_name) {
		_pos = [];
		
		for( var i = 0, n = array_length(allNodes); i < n; i++ ) {
			var _node = allNodes[i];
			var _dat  = {
				ID: _node.node_id,
				x:  _node.x,
				y:  _node.y,
			}
			
			_pos[i] = _dat;
		}
		
		nodeStoredPosition[$ _name] = _pos;
	}
	
	static setNodePosition = function(_name) {
		var _pos = nodeStoredPosition[$ _name];
		if(_pos == undefined) return;
		
		for( var i = 0, n = array_length(_pos); i < n; i++ ) {
			var _p  = _pos[i];
			var _id = _p.ID;
			var _x  = _p.x;
			var _y  = _p.y;
			
			var _node = nodeMap[? _id];
			if(!is(_node, Node)) continue;
			
			_node.x = _x;
			_node.y = _y;
		}
		
		if(PANEL_GRAPH) {
			PANEL_GRAPH.fullView();
			PANEL_GRAPH.refreshDraw();
		}
		
		modified = true;
	}
	
	static regionGetKeyframe = function(_reg) {
		var _keys  = [];
		var _anims = [];
		
		var regS = _reg.frameStart - 1;
		var regE = _reg.frameEnd   - 1;
		
		for (var i = 0, n = array_length(allNodes); i < n; i++) {
            var _node = allNodes[i];
            if(!_node || !_node.active) continue;
            
            for(var j = 0, m = array_length(_node.inputs); j < m; j++) {
                var in = _node.inputs[j];
                if(!in.is_anim) continue;
                
                var _include = false;
                for(var k = 0, p = array_length(in.animator.values); k < p; k++) {
                    var t = in.animator.values[k];
                    if(t.time < regS || t.time > regE) continue;
                    
                	array_push(_keys, t);
                	if(!_include) {
                    	array_push(_anims, in.animator);
                    	_include = true;
                	}
                }
                
                if(!in.sep_axis) continue;
                
                var _anims = in.getAnimators();
                for(var l = 0, p = array_length(_anims); l < p; l++ ) {
                	var _anim    = _anims[l];
                	var _include = false;
                	
                    for(var k = 0, q = array_length(_anim.values); k < q; k++) {
                        var t = _anim.values[k];
                        if(t.time < regS || t.time > regE) continue;
                        
                    	array_push(_keys, t);
                    	if(!_include) {
                        	array_push(_anims, _anim);
                        	_include = true;
                    	}
                    }
                }
            }
        }
		
		return { keys: _keys, anim: _anims };
	}
	
	////- Migration
	
	migrationError = [];

	static addError = function(_txt, _ref, _spr = noone) { 
		var _err = new ProjectError(_txt, _ref); 
		array_push(migrationError, _err); 
		return _err; 
	}
	
	////- Serialize

	static serialize = function(_addon = true, _readonly = readonly) {
		var _map = {};
		_map.version    = SAVE_VERSION;
		_map.versions   = VERSION_STRING;
		
		_map.is_nightly = NIGHTLY;
		_map.readonly   = _readonly;
		_map.freeze     = freeze;
		_map.usage_timer= usage_timer;
		
		var _anim_map = {};
		_anim_map.frames_total = animator.frames_total;
		_anim_map.framerate    = animator.framerate;
		_anim_map.playback     = animator.playback;
		
		_anim_map.frame_range_start  = animator.frame_range_start;
		_anim_map.frame_range_end    = animator.frame_range_end;
		
		_map.animator		   = _anim_map;
		
		_map.metadata    = meta.serialize();
		_map.global_node = globalNode.serialize();
		_map.onion_skin  = onion_skin;
		
		var _prev_node = PANEL_PREVIEW? PANEL_PREVIEW.getNodePreview() : noone;
		_map.previewNode = _prev_node? _prev_node.node_id : noone;
		
		var _insp_node = PANEL_INSPECTOR? PANEL_INSPECTOR.getInspecting() : noone;
		_map.inspectingNode = _insp_node? _insp_node.node_id : noone;
		
		_map.pinnedNode      = array_clone(pinnedNode);
		
		_map.previewGrid     = variable_clone(previewGrid);
		_map.previewRuler    = array_clone(previewRuler);
		
		_map.graphGrid       = variable_clone(graphGrid);
		_map.graphConnection = variable_clone(graphConnection);
		_map.graph_display_parameter = graphDisplay;
		if(graphBGIndexData != undefined) _map.graphBGIndexData = graphBGIndexData;
		
		_map.animationDisplay = variable_clone(animationDisplay);
		
		_map.attributes      = variable_clone(attributes);
		_map.data            = variable_clone(data);
		
		_map.timelines   = timelines.serialize();
		_map.notes       = array_map(notes,  function(n,i) /*=>*/ {return n.serialize()} );
		_map.trackAnim   = trackAnim.serialize();
		_map.randomizer  = randomizer.serialize();
		
		_map.composer    = composer;
		_map.load_layout = load_layout;
		if(load_layout) _map.layout = panelSerialize(true);
		
		_map.favVal = [];
		for( var i = 0, n = array_length(favoritedValues); i < n; i++ ) {
			var _fa = favoritedValues[i];
			
			if(is_array(_fa)) {
				var _nid = _fa[0];
				var _ind = _fa[1];
				
				var _nod = PROJECT.nodeMap[? _nid];
				if(!is(_nod, Node) || !_nod.active) continue;
				
				var _inp = array_safe_get_fast(_nod.inputs, _ind);
				if(is(_inp, NodeValue))
					favoritedValues[i] = _inp;
				
				_fa = favoritedValues[i];
			}
			
			if(!is(_fa, NodeValue)) continue;
			if(!_fa.node.active)    continue;
			
			array_push(_map.favVal, [_fa.node.node_id, _fa.index]);
		}
		
		_map.cPanels = array_map(customPanels,     function(p,i) /*=>*/ {return p.serialize()});
		_map.tMarks  = array_map(timelineMarkers,  function(p,i) /*=>*/ {return p.serialize()});
		_map.aRegion = array_map(animationRegions, function(p,i) /*=>*/ {return p.serialize()});
		
		__node_list = [];
		array_foreach(allNodes, function(node,i) /*=>*/ { if(node.active) array_push(__node_list, node.serialize()); return true; })
		_map.nodes = __node_list;
		
		var prev = PANEL_PREVIEW.getNodePreviewSurface();
		if(!is_surface(prev)) _map.preview = "";
		else				  _map.preview = surface_encode(surface_size_lim(prev, 128, 128));
		
		_map.nodePosition = variable_clone(nodeStoredPosition);
		
		if(_addon) {
			__addon = {};
			with(_addon_custom) {
				try {
					var _ser = lua_call(thread, "serialize");
					other.__addon[$ name] = PREFERENCES.save_file_minify? json_stringify_minify(_ser) : json_stringify(_ser);
				} catch(e) { noti_warning($"Serialize error: {exception_print(e)}") }
			}
			_map.addon = __addon;
		}
		
		return _map;
	}
	
	static deserialize = function(_map) {
		if(!is_struct(_map)) return;
		
		if(has(_map, "animator")) {
			var _anim_map = _map.animator;
			animator.frames_total	= struct_try_get(_anim_map, "frames_total",   30);
			animator.framerate		= struct_try_get(_anim_map, "framerate",      30);
			animator.playback   	= struct_try_get(_anim_map, "playback",    ANIMATOR_END.loop);
			
			if(has(_anim_map, "frame_range")) {
				_anim_map.frame_range_start  = _anim_map.frame_range == noone? undefined : _anim_map.frame_range[0];
				_anim_map.frame_range_end    = _anim_map.frame_range == noone? undefined : _anim_map.frame_range[1];
				
			} else {
				_anim_map.frame_range_start  = animator.frame_range_start;
				_anim_map.frame_range_end    = animator.frame_range_end;
			}
			
		}
		
		#region VERSION
			version = _map[$ "version"] ?? version;
			
			if(has(_map, "versions"))
				versions = _map[$ "versions"];
			else {
				if(version <= 99_999) { // X.XX.XX
					var _major = floor(version / 10_000); // always 1
					var _minor = floor((version - _major * 10_000) / 100);
					var _patch = version % 100;
					
					print(version, _major, _minor, _patch)
					versions = $"{_major}.{_minor}.{_patch}";
					
				} else if(version <= 999_999) { // X.XX.XX.X [current]
					var _major = floor(version / 100_000); // always 1
					var _minor = floor((version - _major * 100_000) / 1_000);
					var _beta  = floor((version - _major * 100_000 - _minor * 1_000) / 10);
					var _patch = version % 10;
					versions = $"{_major}.{_minor}.{_beta}.{_patch}";
					
					
				}
			}
		#endregion
		
		readonly    = _map[$ "readonly"]    ?? readonly;
		usage_timer = _map[$ "usage_timer"] ?? usage_timer;
		
		if(has(_map, "metadata"))   meta.deserialize(_map.metadata);
		
		if(has(_map, "attributes")) struct_override(attributes, _map.attributes);
		if(has(_map, "composer"))   composer = _map.composer;
		if(has(_map, "freeze"))     freeze   = _map.freeze;
		if(has(_map, "data"))       data     = variable_clone(_map.data);
		
		if(PREFERENCES.save_preview_settings) {
			if(has(_map, "onion_skin"))      struct_override(onion_skin,      _map.onion_skin);
			if(has(_map, "previewGrid"))     struct_override(previewGrid,     _map.previewGrid);
		}
		
		if(has(_map, "previewRuler"))    previewRuler = _map.previewRuler;
		
		if(PREFERENCES.save_graph_settings) {
			if(has(_map, "graphGrid"))               struct_override(graphGrid,       _map.graphGrid);
			if(has(_map, "graphConnection"))         struct_override(graphConnection, _map.graphConnection);
			if(has(_map, "graph_display_parameter")) struct_override(graphDisplay,    _map.graph_display_parameter);
			if(has(_map, "graphBGIndexData"))        graphBGIndexData = _map.graphBGIndexData;
			
			if(has(_map, "animationDisplay"))        struct_override(animationDisplay, _map.animationDisplay);
		}
		
		is_nightly	= _map[$ "is_nightly"]  ?? is_nightly;
		load_layout	= _map[$ "load_layout"] ?? load_layout;
		
		setPalette();
		
		if(has(_map, "notes")) {
			notes = array_create(array_length(_map.notes));
			for( var i = 0, n = array_length(_map.notes); i < n; i++ )
				notes[i] = new Note().deserialize(_map.notes[i]);
		}
		
		if(has(_map, "trackAnim"))  trackAnim  = new Process_Anim().deserialize(_map.trackAnim);
		if(has(_map, "randomizer")) randomizer = new Project_Randomizer().deserialize(_map.randomizer);
		
		globalNode = new Node_Global();
		globalNode.project = self;
		
		     if(has(_map, "global"))      globalNode.deserialize(_map.global);
		else if(has(_map, "global_node")) globalNode.deserialize(_map.global_node);
		
		if(has(_map, "favVal")) {
			var _favVal = _map.favVal;
			favoritedValues = [];
			
			for( var i = 0, n = array_length(_favVal); i < n; i++ )
				favoritedValues[i] = _favVal[i];
		}
		
		if(has(_map, "addon")) {
			addons = _map.addon;
			struct_foreach(addons, function(_name, _value) /*=>*/ { loadAddon(_name, false); });
		}
		
		if(has(_map, "cPanels")) {
			customPanels = array_create(array_length(_map.cPanels));
			for( var i = 0, n = array_length(_map.cPanels); i < n; i++ )
				customPanels[i] = new Panel_Custom_Data().deserialize(_map.cPanels[i]);
		}
		
		if(has(_map, "tMarks")) {
			timelineMarkers = array_create(array_length(_map.tMarks));
			for( var i = 0, n = array_length(_map.tMarks); i < n; i++ )
				timelineMarkers[i] = new timelineMarker().deserialize(_map.tMarks[i]);
			markerUpdate();
		}
		
		if(has(_map, "aRegion")) {
			animationRegions = array_create(array_length(_map.aRegion));
			for( var i = 0, n = array_length(_map.aRegion); i < n; i++ )
				animationRegions[i] = new animationRegion().deserialize(_map.aRegion[i]);
			regionUpdate();
		}
		
		if(has(_map, "nodePosition")) nodeStoredPosition = variable_clone(_map.nodePosition);
		
		bind_gamemaker = Binder_Gamemaker(attributes.bind_gamemaker_path);
		if(bind_gamemaker == noone) attributes.bind_gamemaker_path = "";
		
		globalNode.update();
	}
	
	static postDeserialize = function(_map) {
		
		previewNode  	= struct_try_get(_map, "previewNode", noone);
		if(PANEL_PREVIEW && previewNode != "") {
			var _node = nodeMap[? previewNode];
			if(_node) PANEL_PREVIEW.setNodePreview(_node);
		}
		
		inspectingNode	= struct_try_get(_map, "inspectingNode", noone);
		if(PANEL_INSPECTOR && inspectingNode != "") {
			var _node = nodeMap[? inspectingNode];
			if(_node) PANEL_INSPECTOR.setInspecting(_node);
		}
		
		pinnedNode      = struct_try_get(_map, "pinnedNode", []);
		
		for( var i = 0, n = array_length(customPanels); i < n; i++ ) {
			var _p = customPanels[i];
			if(_p.open_start) dialogPanelCall(new Panel_Custom(_p));
		}
	}
}

function ProjectError(_txt, _ref, _fix = undefined) constructor {
	txt = _txt;
	ref = _ref;
	fix = _fix;   function setFix(s) { fix = s; return self; }
	spr = noone;  function setSpr(s) { spr = s; return self; }
}