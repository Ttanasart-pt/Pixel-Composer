function Remote_Terminal_Settings(_addon) : PanelContent() constructor {
	title     = __txt("Remote Terminal");
	addonInst = _addon;
	auto_pin  = true;
	
	w = ui(320);
	h = ui(400);
	
	camo = 0;
	
	settings = [
		new Setting_Item( 
			__txt("Active"),
			new checkBox(function() /*=>*/ { if(addonInst.active) addonInst.deactivate(); else addonInst.activate(); }),
			function()    /*=>*/   {return addonInst.active},
			function(val) /*=>*/ { addonInst.active = val; },
		),
		
		new Setting_Item(
			__txt("Port"),
			textBox_Number(function(_p) /*=>*/ { addonInst.setPort(_p); }),
			function()    /*=>*/   {return addonInst.port},
			function(val) /*=>*/ { addonInst.port = val; },
			22400,
		),
		
	];
	
	sc_terminal_output = new scrollPane(0, 0, function(_y, _m) /*=>*/ {
		draw_clear_alpha(CDEF.main_dkblack, 1);
		
		var _w  = sc_terminal_output.surface_w;
		var _h  = sc_terminal_output.surface_h;
		
		var _rx = x + sc_terminal_output.x;
		var _ry = y + sc_terminal_output.y;
		
		var _hover = sc_terminal_output.hover;
		var _focus = sc_terminal_output.active;
		
		draw_set_text(f_code, fa_left, fa_top, COLORS._main_text);
		
		var _text = addonInst.outputLog;
		var _tamo = array_length(_text);
		
		var tx = ui(8);
		var ty = ui(6) + _y;
		var hh = ui(6);
		
		var ss = .85;
		var lh = line_get_height(f_code) * ss;
		
		BLEND_ADD
		gpu_set_texfilter(true);
		for( var i = 0; i < _tamo; i++ ) {
			
			var _outp = _text[i];
			var _time = _outp[0];  
			var _log  = _outp[1];  
			
			var cc  = string_starts_with(_log, ">")? COLORS._main_text : COLORS._main_text_sub;
			var ttx = tx;
			
			draw_set_color(COLORS._main_icon);
			draw_set_alpha(.5);
			draw_text_transformed(ttx, ty, _time, ss, ss, 0);
			draw_set_alpha(1);
			ttx += string_width(_time) * ss + ui(4);
			
			draw_set_color(cc);
			draw_text_transformed(ttx, ty, _log, ss, ss, 0);
			var th = string_height(_log) * ss;
			
			ty += th;
			hh += th;
		}
		gpu_set_texfilter(false);
		BLEND_NORMAL
		
		if(camo != _tamo) sc_terminal_output.setScroll(-max(0, hh - _h + lh));
		camo = _tamo;
		
		return hh + ui(6);
	});
	
	function drawContent() { 
		if(!instance_exists(addonInst)) { close(); return; }
		
		var pd = padding;
		var px = pd;
		var py = ui(4);
		var pw = w - pd * 2;
		var ph = h - pd - ui(4);
		
		for( var i = 0, n = array_length(settings); i < n; i++ ) {
			var sett = settings[i];
			
			var name = sett.name;
			var wdgt = sett.editWidget;
			var vall = sett.data();
			
			var wx = px;
			var wy = py;
			var ww = pw / 2;
			var wh = ui(24);
			
			draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text);
			draw_text_add(wx, wy + wh / 2, name);
			
			var wgx = w - pd - ww;
			wdgt.setFocusHover(pFOCUS, pHOVER);
			wdgt.drawParam(new widgetParam(wgx, wy, ww, wh, vall, [mx,my], x, y).setFont(f_p3));
			
			py += wh + ui(2);
			ph -= wh + ui(2);
		}
		
		py += ui(4);
		ph -= ui(4);
		
		var trmx = px - ui(4);
		var trmy = py;
		var trmw = pw + ui(8);
		var trmh = ph + ui(4);
		
		sc_terminal_output.setFocusHover(pFOCUS, pHOVER);
		sc_terminal_output.verify(trmw - ui(4), trmh);
		sc_terminal_output.drawOffset(trmx, trmy, mx, my);
		
		draw_sprite_stretched_ext(THEME.ui_panel, 1, trmx, trmy, trmw, trmh, COLORS._main_icon, .5);
	}
}