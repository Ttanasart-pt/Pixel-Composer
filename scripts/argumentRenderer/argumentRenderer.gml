#region global
	globalvar PRIM_ARG_NAMES; PRIM_ARG_NAMES = [ "Number", "String", "Surface", "Struct" ];
	globalvar PRIM_ARG_TYPES; PRIM_ARG_TYPES = [ VALUE_TYPE.float, VALUE_TYPE.text, VALUE_TYPE.surface, VALUE_TYPE.struct ];
	
	globalvar PRIM_FN_NAMES; PRIM_FN_NAMES = [ "Number", "String", "Struct" ];
	globalvar PRIM_FN_TYPES; PRIM_FN_TYPES = [ VALUE_TYPE.float, VALUE_TYPE.text, VALUE_TYPE.struct ];
	
#endregion

function argumentRenderer(_prop = undefined) {
	argument_renderer_prop = _prop;
	
	argument_renderer = new Inspector_Custom_Renderer(function(_x, _y, _w, _m, _hover, _focus, _panel = noone) {
		argument_renderer.x = _x;
		argument_renderer.y = _y;
		argument_renderer.w = _w;
		
		var rx = argument_renderer.rx;
		var ry = argument_renderer.ry;
		
		var spc = _panel.viewMode == INSP_VIEW_MODE.spacious;
		var tx  = _x;
		var ty  = _y + ui(4);
		var hh  = ui(4);
		
		var _fn = spc? f_p2 : f_p3;
		var _th = line_get_height(_fn, 6);
		var  w1 = ui(128), wh = 0;
		var _tv = __txt("Value");
		
		var bs = _th;
		var bc = [COLORS._main_icon, COLORS._main_value_negative];
		
		var toDel = undefined;
		var vAmo  = (array_length(inputs) - input_fix_len) / data_length;
		
		for( var i = 0; i < vAmo; i++ ) {
			var _ind  = input_fix_len + i * data_length;
			var _jNam = inputs[_ind+0];
			var _jTyp = inputs[_ind+1];
			var _jVal = inputs[_ind+2];
			
			var _vNam = _jNam.showValue();
			
			var _wNam = has(_jNam, "__inspWidget")? _jNam.__inspWidget : _jNam.getEditWidget().clone(); _jNam.__inspWidget = _wNam;
			var _wTyp = has(_jTyp, "__inspWidget")? _jTyp.__inspWidget : _jTyp.getEditWidget().clone(); _jTyp.__inspWidget = _wTyp;
			
			_wNam.boxColor = _vNam == ""? COLORS._main_value_negative : c_white;
			
			_wTyp.setFocusHover(_focus, _hover);
			_wNam.setFocusHover(_focus, _hover);
			
			_wTyp.setFont(_fn);
			_wNam.setFont(_fn);
			
			var ts  = _jTyp.display_data.data[_jTyp.showValue()];
			var wh0 = _wNam.draw(tx + w1 + ui(4), ty, _w - w1 - ui(4 + 4) - bs, _th, _vNam, _m, _jNam.display_type);
			var wh1 = _wTyp.draw(tx, ty, w1, wh0, ts, _m, argument_renderer.rx, argument_renderer.ry);
			
			////////////////////////////
			
			var bb = THEME.button_hide_fill;
			var bx = _x + _w - bs;
			var by = ty;
			
			if(buttonInstant_Pad(bb, bx, by, bs, bs, _m, _hover, _focus, "", THEME.minus_16, 0, bc, 1, ui(6)) == 2)
				toDel = i;
			 
			////////////////////////////
			
			var wh = max(wh0, wh1);
			var _h = max(wh, _th) + ui(4);
			hh += _h;
			ty += _h;
			
			var _wVal = _jVal[$ "__inspWidget"];
			if(_wVal == undefined || instanceof(_wVal) != instanceof(_jVal.getEditWidget())) {
				_wVal = _jVal.getEditWidget().clone();
				_jVal.__inspWidget = _wVal;
			}
			
			draw_set_font(f_p3);
			var _tw  = string_width(_tv) + ui(24);
			var parw = _w - _tw;
			
			if(argument_renderer.showValue && _wVal != undefined) {
				draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
				draw_text_add(_x + ui(8), ty + _th / 2, _tv);
				
				var params = new widgetParam(tx + _tw, ty, _w - _tw, _th, _jVal.showValue(), _m, rx, ry);
				    params.setFont(_fn);
				
				_wVal.setFocusHover(_focus, _hover);
				var _h = _wVal.drawParam(params);
				hh += _h;
				ty += _h;
			}
			
			var argument_renderer_prop_disp = false;
			if(argument_renderer_prop != undefined) {
				for( var j = 0, m = array_length(argument_renderer_prop); j < m; j++ ) {
					var _prop = argument_renderer_prop[j];
					var _junc = inputs[_ind + _prop.input];
					if(_junc.show_in_inspector) argument_renderer_prop_disp = true;
				}
			}
			
			if(argument_renderer_prop_disp) {
				hh += ui(4);
				ty += ui(4);
				
				var ph = 0;
				for( var j = 0, m = array_length(argument_renderer_prop); j < m; j++ ) {
					var _prop = argument_renderer_prop[j];
					var _junc = inputs[_ind + _prop.input];
					if(!_junc.show_in_inspector) continue;
					
					var _jx = _prop.x;
					var _jy = _prop.y;
					var _jw = _prop.w;
					
					var _pl = _prop.padl;
					var _pr = _prop.padr;
					
					var _widg = _junc.getEditWidget();
					var _wdx  = tx + _tw + _jx * parw + _pr;
					var _wdy  = ty + _jy;
					var _wdw  = _jw * parw - _pl;
					var _wdh  = _th;
					
					var params = new widgetParam(_wdx, _wdy, _wdw, _wdh, _junc.showValue(), _m, rx, ry);
					    params.setFont(_fn);
					
					_widg.setFocusHover(_focus, _hover);
					var _h = _widg.drawParam(params);
					
					ph = max(ph, _h);
				}
				
				hh += ph;
				ty += ph;
			}
			
			if(i < vAmo - 1) {
				hh += ui(8);
				ty += ui(8);
			}
		}
		
		hh += ui(4);
		ty += ui(4);
		
		if(toDel != undefined) deleteArgument(toDel);
		
		argument_renderer.h = hh;
		return hh;
	});
	
	argument_renderer.register = function(parent = noone) {
		for( var i = input_fix_len; i < array_length(inputs); i += data_length ) {
			var edt0 = inputs[i + 0].getEditWidget();
			var edt1 = inputs[i + 1].getEditWidget();
			var edt2 = inputs[i + 2].getEditWidget();
			
			edt1.register(parent);
			edt0.register(parent);
			if(edt2 != noone) edt2.register(parent);
		}
	}
	
	argument_renderer.showValue = true;
	
	function deleteArgument(ind) {
		var _ind = input_fix_len + ind * data_length;
		array_delete(inputs, _ind, data_length);
		
		refreshDynamicInput();
		refreshNodeDisplay();
		triggerRender();
	}
	
	b_argAdd = button(function() /*=>*/ {return createNewInput()}).setIcon(THEME.add_16, 0, COLORS._main_value_positive).setTooltip(__txt("Add argument"));
	
}