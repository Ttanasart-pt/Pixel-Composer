#region global
	globalvar HOTKEY_CURRENT; HOTKEY_CURRENT      = {};
	globalvar HOTKEY_CURRENT_CAT; HOTKEY_CURRENT_CAT  = [];
	globalvar HOTKEY_BAR_POSITION; HOTKEY_BAR_POSITION = 0;
	
	function setHOTKEY(_title, _keys) {
    	if(!has(HOTKEY_CURRENT, _title)) {
    		array_push(HOTKEY_CURRENT_CAT, _title);
    		HOTKEY_CURRENT[$ _title] = [];
    	}
		
		for(var i = 1; i < argument_count; i++)
			array_push(HOTKEY_CURRENT[$ _title], argument[i]);
    }
    
	function setHOTKEYS(_title, _keyArr) {
    	if(!has(HOTKEY_CURRENT, _title)) {
    		array_push(HOTKEY_CURRENT_CAT, _title);
    		HOTKEY_CURRENT[$ _title] = [];
    	}
    		
		array_append(HOTKEY_CURRENT[$ _title], _keyArr);
    }
    
#endregion

function drawGlobalHotkeys() {
	var _over = HOTKEY_CURRENT_CAT;
	var  pd   = ui(5);
	var _tx   = pd + HOTKEY_BAR_POSITION;
	var _ty   = WIN_SH - HOTKEY_HEIGHT / 2;
	var  lh   = HOTKEY_HEIGHT - pd * 2;
	
	draw_set_text(f_p4, fa_left, fa_center);
	var sepW  = string_width(" > ");
	
	for( var j = 0, m = array_length(_over); j < m; j++ ) {
		var _title = _over[j];
    	var _keys  = HOTKEY_CURRENT[$ _title];
    	if(array_empty(_keys)) continue;
    	
    	_title = _title + ":";
    	_tx += ui(4);
    	draw_set_color(COLORS._main_text_sub);
		draw_text_add(_tx, _ty, _title);
		_tx += string_width(_title) + ui(4);
    	
		for( var i = 0, n = array_length(_keys); i < n; i++ ) {
			var _key = _keys[i][0];
			var _act = _keys[i][1];
			
			var _kstr = _key;
			var _pres = false;
			var _pressing = 0;
			
			if(is(_key, KeyCombination)) {
				_kstr = _key.getKeyName();
				_pres = _key.isPressing(true);
				
				if(_pres) _key.pressing = 2;
				else      _key.pressing = lerp_float(_key.pressing, 0, 5, .001);
				_pressing = min(1, _key.pressing);
			}
			
			var w0 = string_width(_kstr);
			var w1 = string_width(_act);
			
			var lx = _tx;
			var ly = _ty - lh / 2;
			var lw = ui(6) + w0 + ui(8) + w1 + ui(6);
			
			draw_sprite_stretched_add(THEME.box_r2, 0, lx, ly, lw, lh, COLORS._main_icon_dark, .5);
			
			_tx += ui(6);
			draw_set_color(merge_color(COLORS._main_text_sub, COLORS._main_text_accent, _pressing));
			draw_text_add(_tx, _ty, _kstr);
			_tx += w0 + ui(8);
			
			draw_set_color(COLORS._main_text);
			
			if(string_pos(" > ", _act)) {
				var _spl = string_split(_act, " > ");
				draw_text_add(_tx, _ty, _spl[0]);
				_tx += string_width(_spl[0]);
				
				draw_sprite_ui_uniform(THEME.arrow, 0, _tx + sepW / 2, _ty + ui(1), .75, COLORS._main_icon, 1);
				_tx += sepW;
				
				draw_text_add(_tx, _ty, _spl[1]);
				_tx += string_width(_spl[1]) + ui(6 + 4);
				
			} else {
				draw_text_add(_tx, _ty, _act);
				_tx += w1 + ui(6 + 4);
			}
		}
		
	}
	
	draw_set_alpha(1);
	HOTKEY_CURRENT     = {};
	HOTKEY_CURRENT_CAT = [];
}