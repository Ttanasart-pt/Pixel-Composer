function Node_Ribbon(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Draw Ribbon";
	dimension_index = 1;
	
	newInput(0, nodeValue_Seed());
	
	////- =Output
	newInput(1, nodeValue_Dimension());
	
	////- =Path
	newInput( 2, nodeValue_Path(     "Path"                  ));
	newInput(17, nodeValue_SliRange( "Range", [0,1]          ));
	newInput(21, nodeValue_Slider(   "Shift",  0, [-1,1,.01] ));
	newInput(11, nodeValue_Bool(     "Loop",   false         ));
	newInput( 3, nodeValue_Int(      "Sample", 64            ));
	newInput(10, nodeValue_Bool(     "Invert", false         ));
	
	////- =Ribbon
	newInput( 4, nodeValue_Float(    "Size",       8 )).setHotkey("S").setCurvable(8, CURVE_DEF_01);
	newInput(20, nodeValue_Slider(   "Position",   0, [-1,1,.01] ));
	newInput( 5, nodeValue_Rotation( "Direction", 90 ));
	newInput(15, nodeValue_Float(    "Thickness",  0 ));
	
	////- =Render
	newInput( 6, nodeValue_Gradient( "Color over Length", gra_white )).addShift(18);
	newInput( 7, nodeValue_Gradient( "Color Weight",      gra_white )).addShift(19);
	newInput(12, nodeValue_Surface(  "Texture",           noone     ));
	newInput(13, nodeValue_Vec2(     "Texture Position",  [0,0]     ));
	newInput(16, nodeValue_Rotation( "Texture Rotation",   0        ));
	newInput(14, nodeValue_Vec2(     "Texture Scale",     [1,1]     ));
	newInput( 9, nodeValue_Bool(     "Shade Side",        false     ));
	// 22
	
	newOutput( 0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone ));
	
	input_display_list = [  0, 
		[ "Output", false ],  1, 
		[ "Path",   false ],  2, 17, 21, 11,  3, 10, 
		[ "Ribbon", false ],  4,  8, 20,  5, 15, 
		[ "Render", false ], [6, true], 18, [7, true], 19, -1, 12, 13, 16, 14,  9, 
	];
	
	////- Nodes
	
	attribute_interpolation(true, true);
	
	sizeLenMap = new curveMap(undefined, 128);
	__p  = new PathPoint();
	__p0 = new PathPoint();
	__p1 = new PathPoint();
	
	temp_surface = array_create(8);
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		drawOverlayInput(inputs[2].drawOverlay(hover, active, _x, _y, _s, _mx, _my, _params));
		
		var _dim = getDimension(preview_index);
		var _cx = _x + _dim[0] / 2 * _s;
		var _cy = _y + _dim[1] / 2 * _s;
		
		drawOverlayInput(inputs[4].drawOverlay(w_hoverable, active, _cx, _cy, _s, _mx, _my));
		
	}
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _seed    = _data[0];
			var _dim     = _data[1];
			
			var _path    = _data[ 2];
			var _rang    = _data[17];
			var _shft    = _data[21];
			
			var _loop    = _data[11];
			var _samp    = _data[ 3]; _samp = max(2, _samp);
			var _invp    = _data[10];
			
			var _size    = _data[ 4];
			var _sizeLen = _data[ 8], _sizeLenUse = inputs[4].attributes.curved;
			var _offs    = _data[20];
			var _dirc    = _data[ 5];
			var _thck    = _data[15];
			
			var _colLen  = _data[ 6];
			var _colLenS = _data[18];
			var _colWei  = _data[ 7];
			var _colWeiS = _data[19];
			
			var _surface = _data[12]; var _texture = surface_get_texture_safe(_surface);
			var _textPos = _data[13];
			var _textRot = _data[16];
			var _textSca = _data[14];
			var _shdSid  = _data[ 9];
			
			if(_sizeLenUse) sizeLenMap.set(_sizeLen);
		#endregion
		
		if(!is_path(_path)) return _outSurf;
		
		for( var i = 0, n = array_length(temp_surface); i < n; i++ ) {
			temp_surface[i] = surface_verify(temp_surface[i], _dim[0], _dim[1]);
			surface_clear(temp_surface[i]);
		}
		
		var ox, oy, oc, ow, ot, odx, ody, odir; 
		var nx, ny, nc, nw, nt, ndx, ndy, ndir;
		var prg;
		
		var t = 1 / _samp;
		var _useThick = _thck > 1;
		
		var _u1 = 1 - (.5 / _dim[0]);
		var cap = [];
		var _st = .5 / _samp;
		
		var _surfs = [
			temp_surface[0],
			temp_surface[1],
			temp_surface[2],
			temp_surface[3],
		];
		
		if(!_useThick) surface_set_target(temp_surface[0]);
		shader_set(sh_draw_ribbon);
			shader_set_interpolation( _surface );
			shader_set_a("position",  _textPos );
			shader_set_a("scale",     _textSca );
			shader_set_f("rotation",  degtorad(_textRot) );
			
			shader_set_i( "shadeSide", _shdSid );
			shader_set_i( "useThickness",    0 );
			
			for( var i = 0; i <= _samp; i++ ) {
				prg = _invp? 1 - i * t : i * t;
				prg = lerp(_rang[0], _rang[1], prg) + _shft;
				
				_path.getPointRatio(_loop? pfract(prg) : clamp(prg, 0, .999), 0, __p );
				_path.getPointRatio(prg - _st, 0, __p0);
				_path.getPointRatio(prg + _st, 0, __p1);
				
				ndir = point_direction(__p0.x, __p0.y, __p1.x, __p1.y) + 90;
				
				nx = __p.x;
				ny = __p.y;
				nt = t * i;
				
				var _cLen = _colLen.eval(pfract(prg + _colLenS));
				var _cWei = _colWei.eval(pfract(__p.w + _colWeiS));
				nc = colorMultiply(_cLen, _cWei);
				
				nw  = _size;
				if(_sizeLenUse) nw *= sizeLenMap.get(prg);
				
				ndx = lengthdir_x(nw, _dirc);
				ndy = lengthdir_y(nw, _dirc);
				
				if(i) {
					var ox0 = ox  - odx + odx * _offs;
					var oy0 = oy  - ody + ody * _offs;
					var ox1 = ox0 + odx * 2;
					var oy1 = oy0 + ody * 2;
					
					var nx0 = nx  - ndx + ndx * _offs;
					var ny0 = ny  - ndy + ndy * _offs;
					var nx1 = nx0 + ndx * 2;
					var ny1 = ny0 + ndy * 2;
					
					if(!_useThick) {
						shader_set_i( "passes", 0 );
						
						draw_primitive_begin_texture(pr_trianglelist, _texture);
						draw_vertex_texture_color(ox0, oy0, 0, ot, oc, 1);
						draw_vertex_texture_color(ox1, oy1, 1, ot, oc, 1);
						draw_vertex_texture_color(nx0, ny0, 0, nt, nc, 1);
						
						draw_vertex_texture_color(ox1, oy1, 1, ot, oc, 1);
						draw_vertex_texture_color(nx0, ny0, 0, nt, nc, 1);
						draw_vertex_texture_color(nx1, ny1, 1, nt, nc, 1);
						draw_primitive_end(); 
						
					} else {
						var _odrx = lengthdir_x(_thck, odir);
						var _odry = lengthdir_y(_thck, odir);
						
						var _ndrx = lengthdir_x(_thck, ndir);
						var _ndry = lengthdir_y(_thck, ndir);
						
						surface_set_target_ext(0, temp_surface[0]);
						surface_set_target_ext(1, temp_surface[1]);
						surface_set_target_ext(2, temp_surface[2]);
						surface_set_target_ext(3, temp_surface[3]);
						shader_set_i("passes", 0 );
						shader_set_i("useThickness", 1 );
						
						draw_primitive_begin_texture(pr_trianglelist, _texture);
						draw_vertex_texture_color(ox0 + _odrx, oy0 + _odry, 0, ot, oc, 1);
						draw_vertex_texture_color(ox1 + _odrx, oy1 + _odry, 1, ot, oc, 1);
						draw_vertex_texture_color(nx0 + _ndrx, ny0 + _ndry, 0, nt, nc, 1);
						
						draw_vertex_texture_color(ox1 + _odrx, oy1 + _odry, 1, ot, oc, 1);
						draw_vertex_texture_color(nx0 + _ndrx, ny0 + _ndry, 0, nt, nc, 1);
						draw_vertex_texture_color(nx1 + _ndrx, ny1 + _ndry, 1, nt, nc, 1);
						draw_primitive_end(); 
						
						shader_set_i("passes", 1 );
						draw_primitive_begin_texture(pr_trianglelist, _texture);
						draw_vertex_texture_color(ox0 - _odrx, oy0 - _odry, 0, ot, oc, 1);
						draw_vertex_texture_color(ox1 - _odrx, oy1 - _odry, 1, ot, oc, 1);
						draw_vertex_texture_color(nx0 - _ndrx, ny0 - _ndry, 0, nt, nc, 1);
						
						draw_vertex_texture_color(ox1 - _odrx, oy1 - _odry, 1, ot, oc, 1);
						draw_vertex_texture_color(nx0 - _ndrx, ny0 - _ndry, 0, nt, nc, 1);
						draw_vertex_texture_color(nx1 - _ndrx, ny1 - _ndry, 1, nt, nc, 1);
						draw_primitive_end(); 
						surface_reset_target();
						
						surface_set_target_ext(0, temp_surface[4]);
						surface_set_target_ext(1, temp_surface[5]);
						shader_set_i("passes", 0 );
						shader_set_i("useThickness", 0 );
						
						draw_primitive_begin_texture(pr_trianglelist, _texture);
						draw_vertex_texture_color(ox0 - _odrx, oy0 - _odry, 0, ot, oc, 1);
						draw_vertex_texture_color(ox0 + _odrx, oy0 + _odry, 0, ot, oc, 1);
						draw_vertex_texture_color(nx0 - _ndrx, ny0 - _ndry, 0, nt, nc, 1);
						
						draw_vertex_texture_color(nx0 - _ndrx, ny0 - _ndry, 0, ot, oc, 1);
						draw_vertex_texture_color(ox0 + _odrx, oy0 + _odry, 0, ot, oc, 1);
						draw_vertex_texture_color(nx0 + _ndrx, ny0 + _ndry, 0, nt, nc, 1);
						draw_primitive_end(); 
						
						shader_set_i("passes", 1 );
						draw_primitive_begin_texture(pr_trianglelist, _texture);
						draw_vertex_texture_color(ox1 - _odrx, oy1 - _odry, _u1, ot, oc, 1);
						draw_vertex_texture_color(ox1 + _odrx, oy1 + _odry, _u1, ot, oc, 1);
						draw_vertex_texture_color(nx1 - _ndrx, ny1 - _ndry, _u1, nt, nc, 1);
						
						draw_vertex_texture_color(nx1 - _ndrx, ny1 - _ndry, _u1, ot, oc, 1);
						draw_vertex_texture_color(ox1 + _odrx, oy1 + _odry, _u1, ot, oc, 1);
						draw_vertex_texture_color(nx1 + _ndrx, ny1 + _ndry, _u1, nt, nc, 1);
						draw_primitive_end(); 
						surface_reset_target();
						
						if(i == 1) {
							cap[0] = [
								angle_difference(_dirc, odir) < 0,
								
								[ox0 - _odrx, oy0 - _odry, 0, ot, oc, 1], 
								[ox1 - _odrx, oy1 - _odry, 1, ot, oc, 1], 
								[ox0 + _odrx, oy0 + _odry, 0, ot, oc, 1], 
								
								[ox0 + _odrx, oy0 + _odry, 0, ot, oc, 1], 
								[ox1 - _odrx, oy1 - _odry, 1, ot, oc, 1], 
								[ox1 + _odrx, oy1 + _odry, 1, ot, oc, 1], 
							];
						}
						
						if(i == _samp) {
							cap[1] = [
								angle_difference(_dirc, ndir) > 0,
								
								[nx0 - _ndrx, ny0 - _ndry, 0, nt, nc, 1],
								[nx1 - _ndrx, ny1 - _ndry, 1, nt, nc, 1],
								[nx0 + _ndrx, ny0 + _ndry, 0, nt, nc, 1],
								
								[nx0 + _ndrx, ny0 + _ndry, 0, nt, nc, 1],
								[nx1 - _ndrx, ny1 - _ndry, 1, nt, nc, 1],
								[nx1 + _ndrx, ny1 + _ndry, 1, nt, nc, 1],
							];
						}
						
					}
				}
				
				ox  = nx;
				oy  = ny;
				odx = ndx;
				ody = ndy;
				
				oc = nc;
				ow = nw;
				ot = nt;
				
				odir = ndir;
			}
			
		shader_reset();
		if(!_useThick) surface_reset_target();
		
		if(_useThick) {
			surface_set_target(temp_surface[6]);
				DRAW_CLEAR
				var c = cap[0]; 
				
				draw_primitive_begin_texture(pr_trianglelist, _texture);
				for( var i = 1, n = array_length(c); i < n; i++ )
					draw_vertex_texture_color(c[i][0], c[i][1], c[i][2], c[i][3], c[i][4], c[i][5]);
				draw_primitive_end(); 
			surface_reset_target();
			
			surface_set_target(temp_surface[7]);
				DRAW_CLEAR
				var c = cap[1]; 
				
				draw_primitive_begin_texture(pr_trianglelist, _texture);
				for( var i = 1, n = array_length(c); i < n; i++ )
					draw_vertex_texture_color(c[i][0], c[i][1], c[i][2], c[i][3], c[i][4], c[i][5]);
				draw_primitive_end(); 
			surface_reset_target();
			
			// printSurface("surface0", temp_surface[0]);
			// printSurface("surface1", temp_surface[1]);
				
			surface_set_shader(_outSurf, noone, true, BLEND.normal);
				draw_surface(temp_surface[4], 0, 0);
				
				shader_set(sh_draw_ribbon_merge);
				shader_set_s("surface0", temp_surface[0]);
				shader_set_s("surface1", temp_surface[1]);
				shader_set_s("depth0",   temp_surface[2]);
				shader_set_s("depth1",   temp_surface[3]);
				draw_empty();
				shader_reset();
				
				draw_surface(temp_surface[5], 0, 0);
				if(!_loop) {
					if(cap[0][0]) draw_surface(temp_surface[6], 0, 0);
					if(cap[1][0]) draw_surface(temp_surface[7], 0, 0);
				}
				
			surface_reset_shader();
			
		} else {
			surface_set_shader(_outSurf);
				draw_surface(temp_surface[0], 0, 0);
			surface_reset_shader();
		}
		
		return _outSurf; 
	}
}