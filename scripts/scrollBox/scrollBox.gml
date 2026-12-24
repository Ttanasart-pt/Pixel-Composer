function __enum_array_gen(arr, spr, col = COLORS._main_icon, ind = undefined) { 
	__spr = spr;
	__c   = col;
	__i   = ind;
	
	return array_map(arr, function(v,i) /*=>*/ {return new scrollItem(v, __spr, __i == undefined? i : __i[i]).setBlend(__c)}); 
}

function scrollItem(_name, _spr = noone, _spr_ind = 0, _spr_blend = COLORS._main_icon_light) constructor {
	name = _name;
	data = _name;
	sub  = false;
	
	textColor = COLORS._main_text;
	
	spr       = _spr;
	spr_ind   = _spr_ind;
	spr_blend = _spr_blend;
	spr_scale = true;
	
	surface   = noone;
	
	active  = true;
	tooltip = "";
	data    = undefined;
	
	static setSub         = function(s) /*=>*/ { sub       = true;  return self; }
	static setTextColor   = function(c) /*=>*/ { textColor = c;     return self; }
	
	static setSpriteScale = function( ) /*=>*/ { spr_scale = false; return self; }
	static setBlend       = function(c) /*=>*/ { spr_blend = c;     return self; }
	static setActive      = function(a) /*=>*/ { active    = a;     return self; }
	static setTooltip     = function(t) /*=>*/ { tooltip   = t;     return self; }
	static setData        = function(d) /*=>*/ { data      = d;     return self; }
	
	static setSurface     = function(s) /*=>*/ { surface   = s;     return self; }
}

function scrollBox(_data, _onModify, _update_hover = true) : widget() constructor {
	update_hover   = _update_hover;
	onModify       = _onModify;	
	data_list      = _data;
	data           = _data;
	curr_val       = -1;
	
	arrow_spr      = THEME.scroll_box_arrow;
	arrow_ind      = 0;
	
	open           = false;
	open_rx        = 0;
	open_ry        = 0;
	filter         = true;
	
	align          = fa_center;
	scrollAnchor   = ANCHOR.top;
	
	horizontal     = false;
	padding        = ui(8);
	padding_scroll = ui(8);
	item_pad       = ui(8);
	text_color     = COLORS._main_text;
	show_icon      = true;
	icon_padding   = ui(4)
	
	minWidth       = 0;
	type           = 0;
	hide           = 0;
	displayStr     = undefined;
	
	scrollDialog   = noone;
	useScissor     = true;
	
	static setStruct        = function(l) /*=>*/ { displayStr     = l; return self; }
	static setType          = function(l) /*=>*/ { type           = l; return self; }
	static setScrollAnchor  = function(l) /*=>*/ { scrollAnchor   = l; return self; }
	
	static setHorizontal    = function(l) /*=>*/ { horizontal     = l; return self; }
	static setAlign         = function(l) /*=>*/ { align          = l; return self; }
	static setTextColor     = function(l) /*=>*/ { text_color     = l; return self; }
	static setUpdateHover   = function(l) /*=>*/ { update_hover   = l; return self; }
	static setMinWidth      = function(l) /*=>*/ { minWidth       = l; return self; }
	static setFilter        = function(l) /*=>*/ { filter         = l; return self; }
	static setIconPadding   = function(l) /*=>*/ { icon_padding   = l; return self; }
	static setPadding       = function(l) /*=>*/ { padding        = l; return self; }
	static setPaddingItem   = function(l) /*=>*/ { item_pad       = l; return self; }
	static setPaddingScroll = function(l) /*=>*/ { padding_scroll = l; return self; }
	static setScissor       = function(l) /*=>*/ { useScissor     = l; return self; }
	
	static scroll = function(dir) /*=>*/ {
		if(!is_array(data_list) || array_empty(data_list)) return;
		
		var len = array_length(data_list);
		var ind = curr_val;
		
		if(is_numeric(ind)) {
			do ind = safe_mod(ind - dir + len, len);
			until(data_list[ind] != -1 || ind == curr_val);
			onModify(ind);
			
		} else {
			var nind = array_find(data_list, ind);
			var sind = curr_val;
			if(nind < 0) return;
			
			do nind = safe_mod(nind - dir + len, len);
			until(data_list[nind] != -1 || nind == sind);
			
			onModify(data_list[nind]);
			
		}
	}
	
	static trigger = function() {
		data = is_method(data_list)? data_list() : data_list;
		
		var ind = curr_val;
		
		FOCUS_BEFORE = FOCUS;
		var _object;
		
		switch(horizontal) {
			case 0 : _object = o_dialog_scrollbox;            break;
			case 1 : _object = o_dialog_scrollbox_horizontal; break;
			case 2 : _object = o_dialog_scrollbox_grid;       break;
		}
		
		var rx = x + open_rx;
		var ry = y + open_ry;
		if(scrollAnchor & ANCHOR.bottom)
			ry += h;
		
		scrollDialog = dialogCall(_object, rx, ry, { anchor: scrollAnchor });
		
		if(scrollDialog) {
			scrollDialog.initScroll(self, ind);
			open = true;
		}
	}
	
	static drawParam = function(params) {
		setParam(params);
		return draw(params.x, params.y, params.w, params.h, params.data, params.m, params.rx, params.ry);
	}
	
	static draw = function(_x, _y, _w, _h, _val, _m = mouse_ui, _rx = 0, _ry = 0) {
		x = _x;
		y = _y;
		w = _w;
		h = _h;
		
		open_rx = _rx;
		open_ry = _ry;
		
		var _f = font;
		if(horizontal == 2) h = ui(80);
		
		data = is_method(data_list)? data_list() : data_list;
		
		if(is_array(data) && array_empty(data)) {
			draw_sprite_stretched(THEME.textbox, 3, _x, _y, _w, h);
			
			if(type == 0) {
				draw_sprite_stretched_ext(THEME.textbox, 0, _x, _y, _w, h, c_white, 0.5);
				draw_set_text(f_p2, fa_center, fa_center, COLORS._main_text_sub);
				draw_text_add(_x + _w / 2, _y + h / 2, "no data");
			}
			return h;
		}
		
		var _selVal = _val;
		if(is_array(_val)) return 0;
		
		if(is_array(data) && is_numeric(_val)) {
			if(_val < 0) _selVal = "";
			else _selVal = array_safe_get_fast(data, _val);
			
		} if(has(displayStr, _val)) _selVal = displayStr[$ _val];
		curr_val = _val;
		
		var _text = is(_selVal, scrollItem)? _selVal.name : _selVal;
		if(is_string(_text)) _text = string_trim_start(_text, ["-", ">", " "]);
		
		draw_set_font(_f);
		var _txw = is_string(_text)? string_width(_text) : ui(32);
		if(type == 1) _w = _txw + padding * 2 + ui(24);
		
		var bs = min(h, ui(32));
		if(type == 0 && hide == 0) draw_sprite_stretched(THEME.scrollbox, 0, _x, _y, w, h);
		
		var _arr = h > ui(16);
		var _sps =  1;
		var _ars = .5;
		var _arw = _arr * (sprite_get_width(arrow_spr) * _ars + ui(8));
		var _offset = is(_selVal, scrollItem) && (_selVal.spr || _selVal.surface);
		
		if(side_button != noone) {
			var bx = _x + _w - bs;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx - _arw, _y, bs + _arw, _h, CDEF.main_mdwhite, 1);
			side_button.setFocusHover(active, hover);
			side_button.draw(bx, _y + h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			_w -= bs;
		}
		
		if(_w - bs > ui(64) && front_button) {
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, _x, _y, bs, _h, CDEF.main_mdwhite, 1);
			front_button.setFocusHover(active, hover);
			front_button.draw(_x, _y + h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			
			_x += bs;
			_w -= bs;
		}
		
		if(scrollDialog && !instance_exists(scrollDialog)) {
			scrollDialog = noone;
			open = false;
		}
		
		if(scrollDialog == undefined) open = false;
		if(open) { resetFocus(); return h; }
		
		var _hovering = hover && point_in_rectangle(_m[0], _m[1], _x, _y, _x + _w, _y + h);
		if(_hovering) {
			CURSOR = cr_handpoint;
			if(tooltip != "") setTOOLTIP(tooltip);
			
			if(mouse_lpress(active))
				trigger();
				
			setHOTKEY("Scroll Box", [ Key(mk_wheel,MOD_KEY.shift), "Switch Content" ]);
			if(MOUSE_WHEEL != 0 && key_mod_press(SHIFT)) 
				scroll(sign(MOUSE_WHEEL));
		}
		
		var _x0  = _x;
		var _x1  = _x + _w - _arw;
		var _yc  = _y + h / 2;
		var _tx1 = _x;
		
		if(useScissor) {
			var _sci = gpu_get_scissor();
			gpu_set_scissor(_x, _y, _w, h);
		}
		
		if(show_icon && horizontal == 2) {
			var _xc = (_x0 + _x1) / 2;
			
			if(_offset) {
				var _hh = h - ui(32);
				var _yy = _y + ui(4) + _hh / 2;
				
				if(_selVal.spr) {
					var _ss = _hh / sprite_get_height(_selVal.spr);
					gpu_set_tex_filter(filter);
					draw_sprite_uniform(_selVal.spr, _selVal.spr_ind, _xc, _yy, _ss, _selVal.spr_blend);
					gpu_set_tex_filter(false);
				}
			}
			
			draw_set_text(_f, fa_center, fa_bottom, text_color);
			draw_text_add(_xc, _y + h - ui(4), _text);
			
		} else {
			if(_offset) _x0 += ui(32);
			var _xc = (_x0 + _x1) / 2;
			
			draw_set_text(_f, align, fa_center, text_color);
			
			if(is_string(_text))  {
				draw_set_alpha(0.5 + 0.5 * interactable);
						 if(align == fa_center) { draw_text_add(_xc, _yc, _text, _sps);           _tx1 = _xc + _txw / 2;       }
					else if(align == fa_left)   { draw_text_add(_x0 + padding, _yc, _text, _sps); _tx1 = _x0 + padding + _txw; }
				draw_set_alpha(1);
				
			} else if(sprite_exists(_selVal)) {
				draw_sprite_ext(_selVal, _val, _xc, _yc);
			}
			
			if(show_icon && _offset) {
				if(_selVal.spr) {
					var _ss = (h - icon_padding) / sprite_get_height(_selVal.spr);
					gpu_set_tex_filter(filter);
					draw_sprite_uniform(_selVal.spr, _selVal.spr_ind, _x + h / 2, _yc, _ss, _selVal.spr_blend);
					gpu_set_tex_filter(false);
				}
				
				if(_selVal.surface) {
					var srf = _selVal.surface;
					var _sw = surface_get_width(srf);
					var _sh = surface_get_height(srf);
					var _ss = (h - icon_padding) / max(_sw, _sh);
					
					gpu_set_tex_filter(filter);
					draw_surface_ext(srf, _x + h/2, _yc - _sh*_ss/2, _ss, _ss, 0, c_white, 1);
					gpu_set_tex_filter(false);
				}
			}
		}
		
		if(_arr) {
			var cc = _hovering? COLORS._main_icon_light : COLORS._main_icon;
			var aa = .4 + .4 * interactable;
			
			if(type == 0) draw_sprite_ui_uniform(arrow_spr, arrow_ind, _x1 + _arw / 2, _yc, _ars, cc, aa);
			if(type == 1) draw_sprite_ui_uniform(arrow_spr, arrow_ind, _tx1 + ui(16),  _yc, _ars, cc, aa);
		}
		
		if(useScissor) gpu_set_scissor(_sci);
		
		if(hide == 0 && type == 0) {
			draw_sprite_stretched_ext(THEME.scrollbox, 2, x, y, w, h, c_white, .9);
			if(_hovering) {
				draw_sprite_stretched_add(THEME.scrollbox, 1, x, y, w, h, COLORS._main_icon, .1);
				draw_sprite_stretched_add(THEME.scrollbox, 2, x, y, w, h, COLORS._main_icon, .2);
			}
		}
		
		if(WIDGET_CURRENT == self)
			draw_sprite_stretched_ext(THEME.widget_selecting, 0, _x - ui(3), _y - ui(3), _w + ui(6), h + ui(6), COLORS._main_accent, 1);	
		
		resetFocus();
		
		return h;
	}
}

function scrollBoxFn(_fn, _onModify, _update_hover = true) : widget() constructor {
	update_hover = _update_hover;
	
	onModify    = _onModify;	
	data_getter = _fn;
	
	open      = false;
	open_rx   = 0;
	open_ry   = 0;
	filter    = true;
	
	align        = fa_center;
	scrollAnchor = ANCHOR.top;
	
	text_pad  = ui(8);
	item_pad  = ui(8);

	horizontal     = false;
	padding        = ui(8);
	padding_scroll = ui(8);
	item_pad       = ui(8);
	text_color     = COLORS._main_text;
	show_icon      = true;
	displayStr     = undefined;
	
	minWidth       = 0;
	hide           = 0;
	
	addItem        = undefined;
	onAdd          = undefined;
	
	static setUpdateHover   = function(l) /*=>*/ { update_hover = l; return self; }
	static setMinWidth      = function(l) /*=>*/ { minWidth     = l; return self; }
	static setScrollAnchor  = function(l) /*=>*/ { scrollAnchor = l; return self; }
	
	static setAddable       = function(t="Add",o=undefined) /*=>*/ { 
		addItem = new scrollItem(t, THEME.add_16, 0, COLORS._main_value_positive); 
		onAdd   = o;
		return self; 
	}
	
	static trigger = function() {
		data = data_getter();
		if(!is_array(data)) return;
		
		if(addItem != undefined) 
			array_push(data, addItem);
			
		FOCUS_BEFORE = FOCUS;
		var rx = x + open_rx;
		var ry = y + open_ry;
		if(scrollAnchor & ANCHOR.bottom)
			ry += h;
		
		scrollDialog = dialogCall(o_dialog_scrollbox, rx, ry, { anchor: scrollAnchor });
		if(scrollDialog) {
			scrollDialog.addItem = addItem;
			scrollDialog.onAdd   = onAdd;
			
			scrollDialog.initScroll(self, -1);
			open = true;
		}
	}
	
	static drawParam = function(params) {
		setParam(params);
		return draw(params.x, params.y, params.w, params.h, params.data, params.m, params.rx, params.ry);
	}
	
	static draw = function(_x, _y, _w, _h, _val, _m = mouse_ui, _rx = 0, _ry = 0) {
		x = _x;
		y = _y;
		w = _w;
		h = _h;
		
		open_rx = _rx;
		open_ry = _ry;
		
		if(horizontal == 2) h = ui(80);
		
		draw_set_font(font);
		var _txw = string_width(_val);
		
		var bs = min(h, ui(32));
		if(hide == 0) draw_sprite_stretched(THEME.scrollbox, 3, _x, _y, w, h);
		
		var _arr = h > ui(16);
		var _sps = min(1, (h - ui(4)) / line_get_height(font));
		var _ars = .5;
		var _arw = _arr * (sprite_get_width(THEME.scroll_box_arrow) * _ars + ui(8));
		
		if(side_button != noone) {
			var bx = _x + _w - bs;
			
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, bx - _arw, _y, bs + _arw, _h, CDEF.main_mdwhite, 1);
			side_button.setFocusHover(active, hover);
			side_button.draw(bx, _y + h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			_w -= bs;
		}
		
		if(_w - bs > ui(100) && front_button) {
			if(hide == 0) draw_sprite_stretched_ext(THEME.textbox, 3, _x, _y, bs, _h, CDEF.main_mdwhite, 1);
			front_button.setFocusHover(active, hover);
			front_button.draw(_x, _y + h / 2 - bs / 2, bs, bs, _m, THEME.button_hide_fill);
			
			_x += bs;
			_w -= bs;
		}
		
		if(open) { resetFocus(); return h; }
		
		var _hovering = hover && point_in_rectangle(_m[0], _m[1], _x, _y, _x + _w, _y + h);
		if(_hovering) {
			if(tooltip != "") setTOOLTIP(tooltip);
			
			CURSOR = cr_handpoint;
			if(mouse_lpress(active))
				trigger();
		}
		
		var _x0 = _x;
		var _x1 = _x + _w - _arw;
		var _xc = (_x0 + _x1) / 2;
		var _yc = _y + h / 2;
		
		var _sci = gpu_get_scissor();
		gpu_set_scissor(_x, _y, _w, h);
		
		draw_set_text(font, fa_center, fa_center, text_color, 0.5 + 0.5 * interactable);
		draw_text_add(_xc, _yc, _val, _sps);
		draw_set_alpha(1);
		
		if(_arr) {
			var cc = _hovering? COLORS._main_icon_light : COLORS._main_icon;
			var aa = .4 + .4 * interactable;
			
			draw_sprite_ui_uniform(THEME.scroll_box_arrow, 0, _x1 + _arw / 2, _yc, _ars, cc, aa);
		}
		
		gpu_set_scissor(_sci);
		
		if(hide == 0) {
			draw_sprite_stretched_ext(THEME.scrollbox, 2, _x, _y, w, h, c_white, .9);
			if(_hovering) {
				draw_sprite_stretched_add(THEME.scrollbox, 1, _x, _y, w, h, COLORS._main_icon, .1);
				draw_sprite_stretched_add(THEME.scrollbox, 2, _x, _y, w, h, COLORS._main_icon, .2);
			}
		}
		
		if(WIDGET_CURRENT == self)
			draw_sprite_stretched_ext(THEME.widget_selecting, 0, _x - ui(3), _y - ui(3), _w + ui(6), h + ui(6), COLORS._main_accent, 1);	
		
		resetFocus();
		
		return h;
	}
	
}