function Node_MK_Waveform(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "MK Waveform";
	
	newInput( 0, nodeValue_Dimension());
	newInput(24, nodeValue_Seed());
	
	////- =Function
	newInput(26, nodeValue_EScroll( "Input Type",    0, [ "Function", "Number Array", "Audio Data" ] ));
	newInput(27, nodeValue_Float(   "Number Array", []  )).setArrayDepth(1);
	newInput(28, nodeValue_AudioBit("Audio Data"        ));
	newInput( 1, nodeValue_EScroll( "Wave Function", 0, [ "Sine", "Circle", "Zigzag", "Square", "Curve" ] ));
	newInput(21, nodeValue_Curve(   "Wave",          CURVE_DEF_01  ));
	newInput(10, nodeValue_Float(   "Phase",         0  ));
	newInput( 2, nodeValue_Float(   "Frequency",     1  ));
	newInput( 3, nodeValue_Slider(  "Amplitude",    .5  ));
	newInput(11, nodeValue_Range(   "Range",      [0,1] ));
	
		////- =/Noise
	newInput(22, nodeValue_Bool(    "Use Noise",   false  ));
	newInput(25, nodeValue_EScroll( "Noise Mode",       0, [ "Add", "Multiply" ] ));
	newInput(23, nodeValue_Slider(  "Noise Amplitude", .2 ));
	
	////- =Shape
	newInput( 8, nodeValue_EScroll( "Draw Type",    0, [ "Smooth", "Shape", "Surface" ] ));
	newInput(18, nodeValue_EScroll( "Shape",        0, [ "Bar", "Shaded Bar", "Circle", "Shaded Circle" ] ));
	newInput( 9, nodeValue_Int(     "Resolution",  16    ));
	newInput(12, nodeValue_Float(   "Width",       .5    ));
	newInput(16, nodeValue_Bool(    "Scale Width", false ));
	newInput(15, nodeValue_Surface( "Surface"            ));
	
	////- =Transform
	newInput(19, nodeValue_Vec2(    "Position",     [.5,.5] )).useUnit().hideLabel();
	newInput(20, nodeValue_EButton( "Axis",           0, ["X","Y"] ));
	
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
	// 29
	
	newOutput( 0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ s_MKFX,   0, 24, 
		[ "Function",  false ], 26, 27, 28,  1, 21, 10,  2,  3, 11, 
			[ "/Noise",false, 22 ], 25, 23,
			
		[ "Shape",     false ],  8, 18,  9, 12, 16, 15, 
		[ "Transform", false ], 19, 20, 
		[ "Rendering", false ], 17, 
			[ "/Background", false ],  4,  5,  6,  
			[ "/Waveform",   false ],  7, 13, 14, 
	];
	
	////- Nodes
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) {
		drawOverlayInput(inputs[19].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my, 1));
	}
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _dim   = _data[ 0];
			var _seed  = _data[24];
			
			var _type  = _data[26];
			var _narr  = _data[27];
			var _audi  = _data[28];
			var _wfn   = _data[ 1];
			var _fncrv = _data[21];
			var _phs   = _data[10];
			var _freq  = _data[ 2];
			var _ampl  = _data[ 3];
			var _rang  = _data[11];
			
			var _nsUse = _data[22];
			var _nsMod = _data[25];
			var _nsAmp = _data[23];
			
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
			var _axis  = _data[20];
			
			var _blend = _data[17];
			
			var _colr  = _data[ 7];
			var _graL  = _data[13]; _graL.cache();
			var _graV  = _data[14]; _graV.cache();
			
			inputs[27].setVisible(_type == 1, _type == 1);
			inputs[28].setVisible(_type == 2, _type == 2);
			inputs[ 1].setVisible(_type == 0);
			inputs[21].setVisible(_type == 0 && _wfn == 4);
			inputs[10].setVisible(_type == 0);
			inputs[ 2].setVisible(_type == 0);
			
			inputs[18].setVisible(_shap == 1);
			inputs[12].setVisible(_shap == 1 || _shap == 2);
			inputs[16].setVisible(_shap == 1 || _shap == 2);
			inputs[15].setVisible(_shap == 2);
			
			inputs[ 5].setVisible(_bg == 2, _bg == 2);
			inputs[ 6].setVisible(_bg == 1);
		#endregion
		
		#region data
			random_set_seed(_seed);
			var _nlen = 1;
			
			var _vmin = 0;
			var _vmax = 1;
			
			switch(_type) {
				case 1 : 
					_nlen = array_length(_narr);
					_vmin = array_min(_narr);
					_vmax = array_max(_narr);
					_reso = min(_reso, _nlen);
					break;
					
				case 2 : if(!is(_audi, audioObject)) return _outSurf; 
					_nlen = array_length(_audi.soundMono[0]);
					_vmin = 0; // absolute
					_vmax = array_max(_audi.soundMono[0]);
					_reso = min(_reso, _nlen);
					break;
			}
			
			if(_reso <= 1) return _outSurf;
			
			var _waves = array_create(_reso);
			var rmin = _rang[0];
			var rmax = _rang[1];
			
			for( var i = 0; i < _reso; i++ ) {
				var t = i / (_reso - 1);
				var _wavVal = 0;
				
				switch(_type) {
					case 0 : 
						var u = pfract(t * _freq - _phs);
						switch(_wfn) {
							case 0 : _wavVal = sin(u * pi);              break;
							case 1 : _wavVal = sqrt(1 - sqr(u * 2 - 1)); break;
							case 2 : _wavVal = 1 - abs(u - .5) * 2.;     break;
							case 3 : _wavVal = u > .5;                   break;
							case 4 : _wavVal = eval_curve_x(_fncrv, u);  break;
						}
						break;
						
					case 1 : _wavVal = _narr[round(t * (_nlen-1))]; break;
					case 2 : _wavVal = _audi.soundMono[0][round(t * (_nlen-1))]; break;
					
				}
				
				_wavVal = (_wavVal - _vmin) / (_vmax - _vmin);
				_wavVal = lerp(rmin, rmax, abs(_wavVal));
				
				if(_nsUse) {
					     if(_nsMod == 0) _wavVal += random_range(-_nsAmp, _nsAmp);
					else if(_nsMod == 1) _wavVal *= 1 + random_range(-_nsAmp, _nsAmp);
				}
				
				_waves[i] = clamp(_wavVal, 0, 1);
			}
			
			var cx = _dim[0] / 2;
			var cy = _dim[1] / 2;
			
			var dx = _posi[0] - cx;
			var dy = _posi[1] - cy;
			
			var ax  = lengthdir_x(_dim[0] / 2, 0);
			var ay  = lengthdir_y(_dim[1] / 2, 0);
			
			var vx0 = cx - ax;
			var vy0 = cy - ay;
			
			var vx1 = cx + ax;
			var vy1 = cy + ay;
			
			var ax  = lengthdir_x(_dim[1], 90);
			var ay  = lengthdir_y(_dim[1], 90);
			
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
						
						if(_axis) {
							var _t = y0;
							y0 = x0; x0 = _t;
							
							var _t = y1;
							y1 = x1; x1 = _t;
						}
						
						x0 += dx; y0 += dy;
						x1 += dx; y1 += dy;
						
						var gv  = clamp((wv - rmin) / (rmax - rmin), 0, 1);
						var col = _colr;
						    col = colorMultiply(col, _graL.evalFast(t));
						    col = colorMultiply(col, _graV.evalFast(gv));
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
						
						if(_axis) {
							var _t = y0;
							y0 = x0; x0 = _t;
							
							var _t = y1;
							y1 = x1; x1 = _t;
						}
						
						x0 += dx; y0 += dy;
						x1 += dx; y1 += dy;
						
						var gv  = clamp((wv - rmin) / (rmax - rmin), 0, 1);
						var col = _colr;
						    col = colorMultiply(col, _graL.evalFast((t0+t1)/2));
						    col = colorMultiply(col, _graV.evalFast(gv));
						var aa  = _color_get_a(col);
						
						if(_shap == 2) {
							draw_surface_stretched_ext(_surf, x0, y0, x1 - x0, y1 - y0, col, aa);
							continue;
						}
						
						draw_set_color_alpha(col, aa);
						switch(_shag) {
							case 0 : draw_rectangle(x0, y0, x1, y1, false); break;
							case 1 : 
								if(_axis) {
									draw_rectangle_color(x0, y0, (x0+x1)/2, y1, c_black, col, col, c_black, false); 
									draw_rectangle_color((x0+x1)/2, y0, x1, y1, col, c_black, c_black, col, false); 
									
								} else {
									draw_rectangle_color(x0, y0, x1, (y0+y1)/2, c_black, c_black, col, col, false); 
									draw_rectangle_color(x0, (y0+y1)/2, x1, y1, col, col, c_black, c_black, false); 
								}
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