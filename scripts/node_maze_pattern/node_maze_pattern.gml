function Node_Maze_Pattern(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Maze Pattern";
	
	newInput( 3, nodeValue_Seed());
	newInput(12, nodeValue_Bool( "Incremental", true ));
	
	////- =Output
	newInput( 0, nodeValue_Dimension());
	newInput( 1, nodeValue_Surface( "Mask" ));
	
	////- =Maze
	newInput( 2, nodeValue_EScroll( "Algorithm",      0, [ "Backtrack", "Prim" ] ));
	newInput( 4, nodeValue_Int(     "Max Iteration", -1 )).setPieMenu();
	newInput( 5, nodeValue_Vec2(    "Origin",   [.5,.5] )).useUnit();
	newInput( 9, nodeValue_EButton( "Bias",           0, [ "None", "X", "Y" ] ));
	newInput(10, nodeValue_Slider(  "Bias Weight",   .5 ));
	
	////- =Rendering
	newInput( 6, nodeValue_Color(    "BG Color",       ca_black  ));
	newInput( 7, nodeValue_Gradient( "Path Color",     gra_white )).addShift(11);
	newInput( 8, nodeValue_Int(      "Path Iteration", 100       ));
	// 12
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 3, 12, 
		[ "Output",    false ],  0,  1, 
		[ "Maze",      false ],  2,  4,  5,  9, 10, 
		[ "Rendering", false ],  6, [7, true],  11, -1,  8, 
	];
	
	////- Nodes
	
	mask_samp = new Surface_Sampler_Grey();
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		drawOverlayInput(inputs[5].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
	}
	
	////- Maze
	
	mazeGens   = [];
	generating = false;
	
	function mazeGenerator() constructor {
		completed = false;
		mask_samp = undefined;
		
		seed = 0;
		dim  = [1,1];
		
		algo = 0;
		iter = 0;
		orig = [1,1];
		bias = 0;
		wigh = 0;
		
		cbg  = 0;
		cwal = 0;
		cshf = 0;
		psca = 0;
		
		itr  = 0;
		
		static init = function() /*=>*/ {
			ww = max(1, ceil(dim[0]));
			hh = max(1, ceil(dim[1]));
			
			ox = clamp(floor(orig[0]), 0, ww - 1);
			oy = clamp(floor(orig[1]), 0, hh - 1);
			
			surface_set_target(outSurf);
			draw_clear(cbg, color_get_alpha(cbg));
			surface_reset_target();
			
			switch(algo) {
				case 0 :
					path = ds_stack_create();
					grid = ds_grid_create(ww, hh);
					ds_stack_push(path, [ ox, oy, -1, 0 ]);
					break;
					
				case 1 :
					path = ds_list_create();
					grid = ds_grid_create(ww, hh);
					ds_list_add(path, [ ox, oy, -1, 0 ]);
					break;
					
			}
		}
		
		static step = function(max_time = 0) /*=>*/ {
			random_set_seed(seed++);
			surface_set_target(outSurf);
			var _t = get_timer();
			
			switch(algo) {
				case 0 : // Backtrack
					while(!ds_stack_empty(path)) {
						if(iter > -1 && itr >= iter) break;
						
						var _curr_pos = ds_stack_pop(path);
						var _x = _curr_pos[0];
						var _y = _curr_pos[1];
						var _d = _curr_pos[2];
						var _p = _curr_pos[3];
						
						grid[# _x, _y] = 1;
						
						if(mask_samp.active) {
							var _weig = mask_samp.getPixelDirect(_x, _y);
							if(random(1) > _weig) {
								grid[# _x, _y] = -1;
								continue;
							}
						}
						
						draw_set_color(cwal.evalFast(pfract(cshf + _p / psca)));
						
						switch(_d) {
							case 0 : draw_point(_x, _y + 1); break;
							case 1 : draw_point(_x - 1, _y); break;
							case 2 : draw_point(_x, _y - 1); break;
							case 3 : draw_point(_x + 1, _y); break;
						}
						
						draw_point(_x, _y);
						
						var _dir = _d;
						switch(bias) {
							case 0 : _dir = (_d + choose(3, 4, 5)) % 4; break;
							case 1 : _dir = choose_weight(wigh, choose(1, 3), irandom(3)); break;
							case 2 : _dir = choose_weight(wigh, choose(0, 2), irandom(3)); break;
						}
						
						var _dirr  = choose(-1, 1);
						var _add   = 1;
						var _moved = false;
						_curr_pos[3]++;
						
						repeat(4 - bool(bias)) {
							switch(_dir) {
								case 0 : if(_y >= 2 && grid[# _x, _y - 2] == 0) {
									ds_stack_push(path, _curr_pos);
									ds_stack_push(path, [ _x, _y - 2, _dir, _p + 1 ]);
									_moved = true;
								} break;
	
								case 1 : if(_x < ww - 2 && grid[# _x + 2, _y] == 0) {
									ds_stack_push(path, _curr_pos);
									ds_stack_push(path, [ _x + 2, _y, _dir, _p + 1 ]);
									_moved = true;
								} break;
	
								case 2 : if(_y < hh - 2 && grid[# _x, _y + 2] == 0) {
									ds_stack_push(path, _curr_pos);
									ds_stack_push(path, [ _x, _y + 2, _dir, _p + 1 ]);
									_moved = true;
								} break;
	
								case 3 : if(_x >= 2 && grid[# _x - 2, _y] == 0) {
									ds_stack_push(path, _curr_pos);
									ds_stack_push(path, [ _x - 2, _y, _dir, _p + 1 ]);
									_moved = true;
								} break;
							}
							
							if(_moved) { itr++; break; }
							_dir = (_dir + (1 + _add) * _dirr + 4) % 4;
							_add = !_add;
						}
						
						if((get_timer() - _t) / 1000000 > max_time) { surface_reset_target(); return; }
					}
					break;
					
				case 1 : // Prim's Algorithm
					while(!ds_list_empty(path)) {
						if(iter > -1 && itr >= iter) break;
						
						var _indx = irandom(ds_list_size(path) - 1);
						var _curr_pos = path[| _indx];
						ds_list_delete(path, _indx);
						
						var _x = _curr_pos[0];
						var _y = _curr_pos[1];
						var _d = _curr_pos[2];
						var _p = _curr_pos[3];
						
						grid[# _x, _y] = 1;
						
						if(mask_samp.active) {
							var _weig = mask_samp.getPixelDirect(_x, _y);
							if(random(1) > _weig) {
								grid[# _x, _y] = -1;
								continue;
							}
						}
						
						draw_set_color(cwal.evalFast(pfract(cshf + _p / psca)));
						
						switch(_d) {
							case 0 : draw_point(_x, _y + 1); break;
							case 1 : draw_point(_x - 1, _y); break;
							case 2 : draw_point(_x, _y - 1); break;
							case 3 : draw_point(_x + 1, _y); break;
						}
						
						draw_point(_x, _y);
						
						var _dir = _d;
						switch(bias) {
							case 0 : _dir = (_d + choose(3, 4, 5)) % 4; break;
							case 1 : _dir = choose_weight(wigh, choose(1, 3), irandom(3)); break;
							case 2 : _dir = choose_weight(wigh, choose(0, 2), irandom(3)); break;
						}
						
						var _dirr  = choose(-1, 1);
						var _add   = 1;
						var _moved = false;
						_curr_pos[3]++;
						
						repeat(4 - bool(bias)) {
							switch(_dir) {
								case 0 : if(_y >= 2 && grid[# _x, _y - 2] == 0) {
									grid[# _x, _y - 2] = 1;
									ds_list_add(path, _curr_pos);
									ds_list_add(path, [ _x, _y - 2, _dir, _p + 1 ]);
									_moved = true;
								} break;
	
								case 1 : if(_x < ww - 2 && grid[# _x + 2, _y] == 0) {
									grid[# _x + 2, _y] = 1;
									ds_list_add(path, _curr_pos);
									ds_list_add(path, [ _x + 2, _y, _dir, _p + 1 ]);
									_moved = true;
								} break;
	
								case 2 : if(_y < hh - 2 && grid[# _x, _y + 2] == 0) {
									grid[# _x, _y + 2] = 1;
									ds_list_add(path, _curr_pos);
									ds_list_add(path, [ _x, _y + 2, _dir, _p + 1 ]);
									_moved = true;
								} break;
	
								case 3 : if(_x >= 2 && grid[# _x - 2, _y] == 0) {
									grid[# _x - 2, _y] = 1;
									ds_list_add(path, _curr_pos);
									ds_list_add(path, [ _x - 2, _y, _dir, _p + 1 ]);
									_moved = true;
								} break;
							}
							
							if(_moved) { itr++; break; }
							_dir = (_dir + (1 + _add) * _dirr + 4) % 4;
							_add = !_add;
						}
						
						if((get_timer() - _t) / 1000000 > max_time) { surface_reset_target(); return; }
					}
					break;
					
			}
			
			surface_reset_target();
			
			switch(algo) {
				case 0 : ds_grid_destroy(grid); ds_stack_destroy(path); break;
				case 1 : ds_grid_destroy(grid); ds_list_destroy(path);  break;
			}
			
			completed = true;
		}
		
	}
	
	////- Update
	
	generating = false;
	inc_update = false;
	b_gen = button(function() /*=>*/ { inc_update = true; triggerRender(); }).setTooltip(__txt("Generate"))
		.setIcon(THEME.refresh_icon, 0, COLORS._main_value_positive).iconPad(ui(6)).setBaseSprite(THEME.button_hide_fill);
	
	static step = function() {
		generating = false;
		
		var _completed = true;
		for( var i = 0, n = array_length(mazeGens); i < n; i++ ) {
			var _maze = mazeGens[i];
			if(is(_maze, mazeGenerator)) {
				_maze.step(1/30);
				generating  = true;
				_completed  &= _maze.completed;
			}
		}
		
		if(generating && _completed) {
			mazeGens = [];
			triggerRender();
		}
	}
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		
		#region data
			var _seed = _data[ 3];
			
			var _dim  = _data[ 0];
			var _mask = _data[ 1]; if(_mask != mask_samp.surfaceBase || inputs[1].isAnimated()) mask_samp.setSurface(_mask);
			
			var _algo = _data[ 2];
			var _iter = _data[ 4];
			var _orig = _data[ 5];
			var _bias = _data[ 9];
			var _wigh = _data[10];
			
			var _cbg  = _data[ 6];
			var _cwal = _data[ 7]; _cwal.cache();
			var _cshf = _data[11];
			var _psca = _data[ 8]; _psca = max(1, _psca);
			
			var pxAmo = _dim[0] * _dim[1];
			var pxInc = pxAmo > 10000;
			
			inputs[12].setVisible(pxInc);
			inputs[10].setVisible(_bias > 0);
		#endregion
		
		var _incc   = pxInc && _data[12];
		insp1button = _incc? b_gen : undefined;
		
		if(_incc && !inc_update)
			return _outSurf; 
		
		var _maze = array_safe_get(mazeGens, _array_index);
		if(!is(_maze, mazeGenerator)) {
			_maze = new mazeGenerator();
			
			_maze.seed = _seed;
			
			_maze.dim  = _dim;
			
			_maze.algo = _algo;
			_maze.iter = _iter;
			_maze.orig = _orig;
			_maze.bias = _bias;
			_maze.wigh = _wigh;
			
			_maze.cbg  = _cbg;
			_maze.cwal = _cwal;
			_maze.cshf = _cshf;
			_maze.psca = _psca;
			
			_maze.mask_samp = mask_samp;
			_maze.outSurf   = _outSurf;
			
			_maze.init();
		}
		
		_maze.step(_incc? 1/30 : infinity);
		mazeGens[_array_index] = _maze.completed? 0 : _maze;
		
		return _outSurf; 
	}
	
	static postProcess = function() /*=>*/ {
		inc_update = false;
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		if(generating) draw_sprite_ui(THEME.loading, 0, xx + w * _s / 2, yy + h * _s / 2, _s, _s, current_time / 2, COLORS._main_icon, 1);
	}
	
}