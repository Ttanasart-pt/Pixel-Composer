function Node_Palette_Visualize(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Visualize Palette";
	
	////- Palette
	newInput( 0, nodeValue_Palette( "Palette" )).setVisible(true, true).setRequired();
	newInput( 2, nodeValue_EScroll( "Grouping",  1, [ "Grid", "Value Ramp", "Hue Group" ] ));
	newInput( 3, nodeValue_Int(     "Column",    4 ));
	newInput( 7, nodeValue_Int(     "Max Group", 4 ));
	
	////- Rendering
	newInput( 4, nodeValue_Surface( "Texture"            ));
	newInput( 1, nodeValue_Int(     "Size",     1        ));
	newInput( 5, nodeValue_Padding( "Padding", [0,0,0,0] ));
	newInput( 6, nodeValue_Vec2(    "Spacing", [0,0]     ));
	// 8
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 
		[ "Palette",   false ],  0,  2,  3,  7, 
		[ "Rendering", false ],  4,  1,  5,  6, 
	];
	
	////- Nodes
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _palt  = _data[ 0];
			var _grop  = _data[ 2];
			var _colm  = _data[ 3];
			var _maxg  = _data[ 7];
			
			var _text  = _data[ 4], useText = is_surface(_text);
			var _scal  = _data[ 1];
			var _padd  = _data[ 5];
			var _spac  = _data[ 6];
			
			inputs[ 3].setVisible(_grop == 0);
			inputs[ 7].setVisible(_grop == 2);
		#endregion
		
		var pamo = array_length(_palt);
		var pw   = 1;
		var ph   = 1;
		var colr = [];
		
		switch(_grop) {
			case 0 :
				pw = min(pamo, _colm);
				ph = ceil(pamo / _colm);
				
				for( var i = 0; i < pamo; i++ ) {
					var _p = _palt[i];
					var _c = i % _colm;
					var _r = floor(i / _colm);
					
					array_push(colr, { x: _c, y: _r, color:_p });
				}
				break;
				
			case 1 : 
				var _allGrp  = [];
				var _currGrp = [];
				
				var _prevVal = undefined;
				var _valDirr = 0;
				
				for( var i = 0, n = array_length(_palt); i < n; i++ ) {
					var _p = _palt[i];	
					var _h = _color_get_h(_p);
					var _v = _color_get_light(_p);
					var _s = i? sign(_v - _prevVal) : 0;
					
					if(i == 0) {
						_valDirr = 0;
						
					} else if(_valDirr == 0) {
						_valDirr = _s;
						
					} else if(_valDirr != _s) {
						if(!array_empty(_currGrp))	
							array_push(_allGrp, _currGrp);
						
						_valDirr = 0;
						_currGrp = [];
						
					}
					
					_prevVal = _v;	
					array_push(_currGrp, _p);
				}
				
				if(!array_empty(_currGrp))
					array_push(_allGrp, _currGrp);
				
				ph = array_length(_allGrp);
				pw = 0;
				
				for( var i = 0, n = array_length(_allGrp); i < n; i++ ) {
					var _grp = _allGrp[i];
					pw = max(pw, array_length(_grp));
					
					for( var j = 0, m = array_length(_grp); j < m; j++ )
						array_push(colr, { x: j, y: i, color:_grp[j] });
					
				}
				break;
				
			case 2 :
				_maxg = max(2, _maxg);
				
				var _hues   = [];
				var _hgrps  = array_create(_maxg);
				
				for( var i = 0; i < _maxg; i++ ) _hgrps[i] = i / (_maxg-1);
				
				for( var i = 0; i < pamo; i++ )
					_hues[i] = {color: _palt[i], hue: _color_get_h(_palt[i]), group: 0};
				
				var _itr = 8;
				var _upd = 0;
				
				repeat(_itr) {
					var grpUpdate = false;
					
					for( var i = 0; i < pamo; i++ ) {
						var h = _hues[i];
						
						var _mindist = infinity;
						var _mingrp  = 0;
						
						for( var j = 0; j < _maxg; j++ ) {
							var gh = _hgrps[j];
							var dt = abs(gh - h.hue);
							if(dt < _mindist) {
								_mindist = dt;
								_mingrp  = j;
							}
						}
						
						if(_mingrp == h.group) continue;
						
						h.group   = _mingrp;
						grpUpdate = true;
					}
					
					for( var j = 0; j < _maxg; j++ ) {
						var sumH = 0;
						var conH = 0;
						
						for( var i = 0; i < pamo; i++ ) {
							var h = _hues[i];
							if(h.group != j) continue;
							
							sumH += h.hue;
							conH++;
						}
						
						_hgrps[j] = conH? sumH / conH : 0;
					}
					
					if(grpUpdate) _upd = 0;
					else _upd++;
					if(_upd >= 2) break;
				}
				
				var _allGrp = array_create_ext(_maxg, function(_) /*=>*/ {return []});
				for( var i = 0; i < pamo; i++ ) {
					var h = _hues[i];
					array_push(_allGrp[h.group], h.color);
				}
				
				_allGrp = array_filter(_allGrp, function(a,_) /*=>*/ {return !array_empty(a)});
				
				ph = array_length(_allGrp);
				pw = 0;
				
				for( var i = 0, n = array_length(_allGrp); i < n; i++ ) {
					var _grp = _allGrp[i];
					pw = max(pw, array_length(_grp));
					
					for( var j = 0, m = array_length(_grp); j < m; j++ )
						array_push(colr, { x: j, y: i, color:_grp[j] });
					
				}
				break;
		}
		
		var cw = useText? surface_get_width(_text)  * _scal : _scal;
		var ch = useText? surface_get_height(_text) * _scal : _scal;
		
		var sw = (pw * cw) + (max(0, pw-1) * _spac[0]) + _padd[0] + _padd[2];
		var sh = (ph * ch) + (max(0, ph-1) * _spac[1]) + _padd[1] + _padd[3];
		
		_outSurf = surface_verify(_outSurf, sw, sh);
		
		surface_set_shader(_outSurf, sh_sample, true, BLEND.normal);
			for( var i = 0, n = array_length(colr); i < n; i++ ) {
				var _dat = colr[i];
				
				var _color = _dat.color;
				var _alpha = _color_get_a(_color);
				var _colx  = _dat.x;
				var _coly  = _dat.y;
				
				var dx = _padd[2] + _colx * cw + _colx * _spac[0];
				var dy = _padd[1] + _coly * ch + _coly * _spac[1];
				
				if(useText) draw_surface_stretched_ext(_text,        dx, dy, cw, ch, _color, _alpha);
				else        draw_sprite_stretched_ext(s_fx_pixel, 0, dx, dy, cw, ch, _color, _alpha);
			}
		surface_reset_shader();
		
		return _outSurf;
	}
	
}