function Node_MK_Waveform(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "MK Waveform";
	
	newInput( 0, nodeValue_Dimension());
	
	////- =Function
	newInput( 1, nodeValue_EScroll( "Wave Function", 0, [ "Sine", "Circle", "Zigzag", "Square", "Curve" ] ));
	newInput(21, nodeValue_Curve(   "Wave",          CURVE_DEF_01  ));
	newInput(10, nodeValue_Float(   "Phase",         0  ));
	newInput( 2, nodeValue_Float(   "Frequency",     1  ));
	newInput( 3, nodeValue_Slider(  "Amplitude",    .5  ));
	newInput(11, nodeValue_Range(   "Range",      [0,1] ));
	
	////- =Shape
	newInput( 8, nodeValue_EScroll( "Draw Type",    0, [ "Smooth", "Shape", "Surface" ] ));
	newInput(18, nodeValue_EScroll( "Shape",        0, [ "Bar", "Shaded Bar", "Circle", "Shaded Circle" ] ));
	newInput( 9, nodeValue_Int(     "Resolution",  16    ));
	newInput(12, nodeValue_Float(   "Width",       .5    ));
	newInput(16, nodeValue_Bool(    "Scale Width", false ));
	newInput(15, nodeValue_Surface( "Surface"            ));
	
	////- =Transform
	newInput(19, nodeValue_Vec2( "Position",     [.5,.5] )).useUnit().hideLabel();
	newInput(20, nodeValue_Rot(  "Rotation",       0     )).hideLabel();
	
	////- =Rendering
	newInput(17, nodeValue_EScroll( "Blend Mode",    0, [ "Normal", "Additive", "Maximum" ] ));
	
		////- =/Background
	newInput( 4, nodeValue_EScroll( "Background",    0, [ "None", "Solid", "Surface" ] ));
	newInput( 5, nodeValue_Surface( "BG Surface"         ));
	newInput( 6, nodeValue_Color(   "BG Color", ca_black ));
	
		////- =/Waveform
	newInput( 7, nodeValue_Color(    "Color", ca_white ));
	newInput(13, nodeValue_Gradient( "Color over Length", gra_white ));
	newInput(14, nodeValue_Gradient( "Color over Value",  gra_white ));
	// 22
	
	newOutput( 0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ s_MKFX,  0, 
		[ "Function",  false ],  1, 21, 10,  2,  3, 11, 
		[ "Shape",     false ],  8, 18,  9, 12, 16, 15, 
		[ "Transform", false ], 19, 
		[ "Rendering", false ], 17, 
			[ "/Background", false ],  4,  5,  6,  
			[ "/Waveform",   false ],  7, 13, 14, 
	];
	
	////- Nodes
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) {
		var pos = getInputData(19);
		var cx  = _x + pos[0] * _s;
		var cy  = _y + pos[1] * _s;
		
		drawOverlayInput(inputs[19].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, 1));
		// drawOverlayInput(inputs[20].drawOverlay(w_hoverable, active, cx, cy, _s, _mx, _my));
	}
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _dim   = _data[ 0];
			
			var _wfn   = _data[ 1];
			var _fncrv = _data[21];
			var _phs   = _data[10];
			var _freq  = _data[ 2];
			var _ampl  = _data[ 3];
			var _rang  = _data[11];
			
			var _shap  = _data[ 8];
			var _shag  = _data[18];
			var _reso  = _data[ 9]; _reso = max(2,_reso);
			var _widt  = _data[12];
			var _unif  = _data[16];
			var _surf  = _data[15];
			
			var _bg    = _data[ 4];
			var _bgSuf = _data[ 5];
			var _bgCol = _data[ 6];
			
			var _posi  = _data[19];
			var _rota  = 0//_data[20];
			
			var _blend = _data[17];
			
			var _colr  = _data[ 7];
			var _graL  = _data[13]; _graL.cache();
			var _graV  = _data[14]; _graV.cache();
			
			inputs[21].setVisible(_wfn == 4);
			
			inputs[18].setVisible(_shap == 1);
			inputs[12].setVisible(_shap == 1 || _shap == 2);
			inputs[16].setVisible(_shap == 1 || _shap == 2);
			inputs[15].setVisible(_shap == 2);
			
			inputs[ 5].setVisible(_bg == 2, _bg == 2);
			inputs[ 6].setVisible(_bg == 1);
		#endregion
		
		#region data
			var _waves = array_create(_reso);
			
			for( var i = 0; i < _reso; i++ ) {
				var t = i / (_reso - 1);
				var u = pfract(t * _freq - _phs);
				
				var _wavVal = 0;
				
				switch(_wfn) {
					case 0 : _wavVal = sin(u * pi);              break;
					case 1 : _wavVal = sqrt(1 - sqr(u * 2 - 1)); break;
					case 2 : _wavVal = 1 - abs(u - .5) * 2.;     break;
					case 3 : _wavVal = u > .5;                   break;
					case 4 : _wavVal = eval_curve_x(_fncrv, u);  break;
				}
				
				_wavVal   = lerp(_rang[0], _rang[1], abs(_wavVal));
				_waves[i] = _wavVal;
			}
			
			var cx = _posi[0];
			var cy = _posi[1];
			
			var ax  = lengthdir_x(_dim[0] / 2, _rota);
			var ay  = lengthdir_y(_dim[1] / 2, _rota);
			
			var vx0 = cx - ax;
			var vy0 = cy - ay;
			
			var vx1 = cx + ax;
			var vy1 = cy + ay;
			
			var dir = _rota + 90;
			var ax  = lengthdir_x(_dim[1], dir);
			var ay  = lengthdir_y(_dim[1], dir);
			
			if(_shap == 2 && !is_surface(_surf)) {
				_shag = 0;
				_shap = 1;
			}
		#endregion
		
		surface_set_target(_outSurf);
			DRAW_CLEAR
			
			switch(_bg) {
				case 1 : draw_clear_alpha(_bgCol, _color_get_a(_bgCol)); break;
				case 2 : draw_surface_safe(_bgSuf); break;
			}
			
			switch(_blend) {
				case 0 : BLEND_NORMAL; break;
				case 1 : BLEND_ADD;    break;
				case 2 : BLEND_MAX;    break;
			}
			
			switch(_shap) {
				case 0 : // smooth
					draw_primitive_begin(pr_trianglestrip);
					for( var i = 0; i < _reso; i++ ) {
						var wv = _waves[i];
						var wd = wv * _ampl;
						var t  = i / (_reso - 1);
						var cx = lerp(vx0, vx1, t);
						var cy = lerp(vy0, vy1, t);
						
						var x0 = cx + ax * wd;
						var y0 = cy + ay * wd;
						
						var x1 = cx - ax * wd;
						var y1 = cy - ay * wd;
						
						var col = _colr;
						    col = colorMultiply(col, _graL.evalFast(t));
						    col = colorMultiply(col, _graV.evalFast(wv));
						var aa  = _color_get_a(col);
						
						draw_vertex_color(x0, y0, col, aa);
						draw_vertex_color(x1, y1, col, aa);
					}
					draw_primitive_end();
					break;
					
				case 1 : // bar
				case 2 : // surface
					for( var i = 0; i < _reso; i++ ) {
						var wv = _waves[i];
						var wd = wv * _ampl;
						
						var ww = _unif? _widt * wv : _widt;
						
						var t0 = (i+.5-ww) / _reso;
						var t1 = (i+.5+ww) / _reso;
						
						var cx0 = lerp(vx0, vx1, t0);
						var cy0 = lerp(vy0, vy1, t0);
						
						var cx1 = lerp(vx0, vx1, t1);
						var cy1 = lerp(vy0, vy1, t1);
						
						var x0 = cx0 + ax * wd;
						var y0 = cy0 + ay * wd;
						
						var x1 = cx1 - ax * wd;
						var y1 = cy1 - ay * wd;
						
						var col = _colr;
						    col = colorMultiply(col, _graL.evalFast((t0+t1)/2));
						    col = colorMultiply(col, _graV.evalFast(wv));
						var aa  = _color_get_a(col);
						
						if(_shap == 2) {
							draw_surface_stretched_ext(_surf, x0, y0, x1 - x0, y1 - y0, col, aa);
							continue;
						}
						
						draw_set_color_alpha(col, aa);
						switch(_shag) {
							case 0 : draw_rectangle(x0, y0, x1, y1, false); break;
							case 1 : 
								draw_rectangle_color(x0, y0, x1, cy, c_black, c_black, col, col, false); 
								draw_rectangle_color(x0, cy, x1, y1, col, col, c_black, c_black, false); 
								break;
							
							case 2 : draw_ellipse(x0, y0, x1, y1, false);                     break;
							case 3 : draw_ellipse_color(x0, y0, x1, y1, col, c_black, false); break;
						}
							
					}
					break;
			}
			
			BLEND_NORMAL
		surface_reset_target();
		
		return _outSurf; 
	}
}