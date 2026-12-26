function Node_Audio_Window(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Audio Window";
	
	newInput( 0, nodeValue_AudioBit( "Audio data" )).setVisible(true, true);
	
	////- =Window
	newInput( 1, nodeValue_Int(   "Width",          4096 )).setTooltip("Amount of bits to extract.");
	newInput( 5, nodeValue_Bool(  "Match timeline", true )).setTooltip("Set window cursor to match animation timeline.");
	newInput( 2, nodeValue_Float( "Location",       0    ))
		.setDisplay(VALUE_DISPLAY._default, { side_button: button(function() /*=>*/ { 
				inputs[2].attributes.unit = (inputs[2].attributes.unit + 1) % 3; 
				update();
			}).setTooltip( new tooltipSelector("Unit", [ "Bit", "Second", "Progress" ]) ) 
			  .setIcon( THEME.unit_audio, [ function() /*=>*/ {return inputs[2].attributes.unit} ], COLORS._main_icon )
		});
	inputs[2].attributes.unit = 0;
	
	newInput( 3, nodeValue_EButton( "Cursor Anchor",  1, [ "Start", "Middle", "End" ] ));
	
	////- =Sampling
	newInput( 6, nodeValue_EScroll( "Sampling Mode", 0, [ "Single", "Average" ] ));
	newInput( 4, nodeValue_Int(     "Step Size",     16 ));
	
	////- =Post-Process
	newInput( 7, nodeValue_EScroll( "Post Fn", 0, [ "None", "Sine", "Quadratic", "Spherical" ] ));
	// 8
	
	newOutput(0, nodeValue_Output("Bit Array", VALUE_TYPE.float, []))
		.setArrayDepth(1);
		
	input_display_list = [  0, 
		[ "Window",       false ],  1,  5,  2,  3,  
		[ "Sampling",     false ],  6,  4, 
		[ "Post-Process", false ],  7, 
	];
	
	////- Node
	
	preview_cr = 0;
	preview_st = 0;
	preview_ed = 0;
	
	static update = function(frame = CURRENT_FRAME) {
		#region data
			inputs[2].display_data.side_button.tooltip.index = inputs[2].attributes.unit; 
			
			var _aud = getInputData(0);
			
			var _wid  = getInputData(1);
			var _loc  = getInputData(2);
			var _cloc = getInputData(3);
			var _anim = getInputData(5);
			
			var _mode = getInputData(6);
			var _stp  = getInputData(4); _stp = max(1, _stp);
			
			var _post = getInputData(7);
			
			inputs[2].setVisible(!_anim);
			update_on_frame = _anim;
			
			if(!is(_aud, audioObject)) return;
		#endregion
		
		#region position
			var _unit = inputs[2].attributes.unit;
			var off = 0, st = 0, ed = 1, len = 1;
			var _ch = _aud.getChannel();
			
			if(_anim) off = frame / PROJECT.animator.framerate * _aud.sample;
			else {
				switch(_unit) {
					case 0 : off = _loc;								break;
					case 1 : off = _loc * _aud.sample;					break;
					case 2 : off = _loc * _aud.duration * _aud.sample;	break;
				}
			}
			
			switch(_cloc) {
				case 0 : st = off;					 break;
				case 1 : st = off - round(_wid / 2); break;
				case 2 : st = off - _wid;			 break;
			}
			
			st = clamp(st, 0, _aud.packet - 1);
			
			ed = clamp(st + _wid, 0, _aud.packet - 1);
			st = clamp(ed - _wid, 0, _aud.packet - 1);
			len = (ed - st) / _stp;
		#endregion
		
		var _outData = outputs[0].getValue();
		
		preview_cr = off / _aud.packet;
		preview_st = st / _aud.packet;
		preview_ed = ed / _aud.packet;
		
		_outData = array_verify(_outData, _ch);
		var dat  = _aud.getData();
		
		for( var i = 0; i < _ch; i++ ) {
			var _rawDat = dat[i];
			_outData[i] = array_verify(_outData[i], len);
			
			var _ind = 0;
			switch(_mode) {
				case 0 :
					for(var j = st; j < ed; j += _stp)
						_outData[i][_ind++] = _rawDat[j];
					break;
				
				case 1 :
					var _sum = 0;
					var _cnt = 0;
					
					for(var j = st; j < ed; j++) {
						_sum += _rawDat[j];
						_cnt++;
						
						if(_cnt % _stp == 0) {
							_outData[i][_ind++] = _sum / _cnt;
							_sum = 0;
							_cnt = 0;
						}
					}
					
					if(_cnt > 0)
						_outData[i][_ind++] = _sum / _cnt;
					break;
					
			}
		
			switch(_post) {
				case 1 : // Sine
					for( var j = 0; j < _ind; j++ )
						_outData[i][j] *= .5 + .5 * sin((j / (_ind - 1)) * 2 * pi - pi / 2);
					break;
				
				case 2 : // Quadratic
					for( var j = 0; j < _ind; j++ )
						_outData[i][j] *= 1 - sqr(2 * (j / (_ind - 1)) - 1);
					break;
					
				case 3 : // Spherical
					for( var j = 0; j < _ind; j++ )
						_outData[i][j] *= sqrt(1 - sqr(2 * (j / (_ind - 1)) - 1));
					break;
					
			}
		}
		
		outputs[0].setValue(_outData);
	}
	
	////- Draw
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var _aud = getInputData(0);
		if(!is(_aud, audioObject)) return;
		
		var bbox = draw_bbox;
		var surf = _aud.checkPreview(320, 128);
		
		if(!is_surface(surf)) return;
		
		var sw = surface_get_width_safe(surf);
		var sh = surface_get_height_safe(surf);
		var ss = min(bbox.w / sw, bbox.h / sh);
		
		var dx = bbox.xc - sw * ss / 2;
		var dy = bbox.yc - sh * ss / 2;
		draw_surface_ext_safe(surf, dx, dy, ss, ss,,, 0.50);
				
		var st = clamp(preview_st, 0, 1) * sw;
		var ed = clamp(preview_ed, 0, 1) * sw;
		var cr = clamp(preview_cr, 0, 1) * sw;
		
		draw_surface_part_ext_safe(surf, st, 0, ed - st, sh, dx + st * ss, dy, ss, ss,, COLORS._main_accent);
		
		draw_set_color(COLORS._main_accent);
		draw_line(dx + cr * ss, bbox.yc - 16 * _s, dx + cr * ss, bbox.yc + 16 * _s);
	}
	
}