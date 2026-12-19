function Panel_Group_IO_Edit(_node, _type) : PanelContent() constructor {
	title = __txt("IO Editor");
	node  = _node;
	type  = _type;
	
	w = ui(320);
	h = ui(480);
	
	#region data
		dragging    = noone;
		drag_disp   = noone;
		drag_insert = 0;
		drag_shift  = 0;
		
		sep_editing = -1;
		tb_edit     = textBox_Text(function(str) /*=>*/ {
			if(sep_editing == -1) return;
			
			display_list[sep_editing][0] = str;
			sep_editing = -1;
			node.sortIO();
		}).setAlign(fa_left).setFont(f_p2);
		
		display_list  = type == CONNECT_TYPE.input? node.attributes.input_display_list : node.attributes.output_display_list;
		junction_list = type == CONNECT_TYPE.input? node.inputs : node.outputs;
	#endregion
	
	function addSection() {
		var _txt = "Separator";
		var _ind = 0;
		var _lst = node.attributes.input_display_list;
		
		var _keys = ds_map_create();
		for( var i = 0, n = array_length(_lst); i < n; i++ ) {
			if(is_array(_lst[i])) _keys[? array_safe_get(_lst[i], 0)] = 1;
		}
		
		while(ds_map_exists(_keys, $"{_txt}{_ind}")) _ind++;
		ds_map_destroy(_keys);
		
		array_push(node.attributes.input_display_list, [ $"{_txt}{_ind}", false ]);
		node.sortIO();
	}
	
	function addImage() {
		get_open_filename_compat("Image (.png)|.png", "", undefined, undefined, function(_path) /*=>*/ {
			if(!file_exists_empty(_path)) return;
			var _image = new Inspector_Sprite().setPath(_path);
			array_push(node.attributes.input_display_list, _image);
			node.sortIO();
		}); 
	}
	
	sp_content = new scrollPane(w - padding * 2, h - padding * 2, function(_y, _m) {
		draw_clear_alpha(CDEF.main_mdblack, 1);
		if(node == noone) return 0;
		
		var _h   = 0;
		var hovr = 0;
		var hg   = ui(28);
		var padd = ui(4);
		var bs   = ui(24);
		var _del = noone;
		
		var con_w = sp_content.surface_w;
		var hov = sp_content.hover;
		var foc = sp_content.active;
		
		for( var i = 0, n = array_length(display_list); i < n; i++ ) {
			var disp = display_list[i];
			
			var _y0   = _y;
			var _y1   = _y + hg + padd;
			
			if(dragging == noone) {
				var aa = 0.5;
				if(hov && point_in_rectangle(_m[0], _m[1], 0 + padd, _y + padd, hg - padd, _y + hg - padd)) {
					sp_content.hover_content = true;
					aa = 1;
					if(mouse_lpress(foc)) dragging = display_list[i];
				}
				
				draw_sprite_ui(THEME.hamburger_s, 0, hg / 2, _y + hg / 2,,,, COLORS._main_icon_light, aa);
				
			} else if(dragging == disp) {
				draw_sprite_ui(THEME.hamburger_s, 0, hg / 2, _y + hg / 2,,,, COLORS._main_accent, 1);
				draw_sprite_stretched_ext(THEME.button_hide_fill, 3, 0, _y0, con_w, hg, COLORS._main_icon, 1);
			}
			
			if((i == n - 1 && _m[1] > _y0) || (_m[1] > _y0 && _m[1] <= _y1) || (i == 0 && _m[1] < _y1))
				hovr = i;
			
			if(is_array(disp)) {
				var ed_x = hg + ui(4);
				var secw = con_w - ui(20);
				var seca = dragging == noone || dragging == disp? 1 : .5;
				
				if(hov && point_in_rectangle(_m[0], _m[1], ed_x, _y, secw - bs - ui(8), _y + hg)) {
					draw_sprite_stretched_ext(THEME.button_def, 1, ed_x, _y, secw - ed_x, hg, COLORS._main_icon_light, seca);
					
					if(sep_editing == -1 && mouse_lpress(foc)) {
						sep_editing = i;
						tb_edit._current_text = disp[0];
						tb_edit.activate();
					}
				} else
					draw_sprite_stretched_ext(THEME.button_def, 0, ed_x, _y, secw - ed_x, hg, COLORS._main_icon_light, seca);
				
				if(sep_editing == i) {
					tb_edit.activate();
					tb_edit.setFocusHover(foc, hov);
					tb_edit.draw(ed_x, _y, secw - ed_x, hg, disp[0], _m);
					
				} else {
					draw_set_text(f_p2, fa_left, fa_center, COLORS._main_text, seca);
					draw_text_add(ed_x + ui(8), _y + hg / 2 - 1, disp[0]);
					draw_set_alpha(1);
					
					var _dx = secw - ui(4) - bs;
					var _dy = _y + hg / 2 - bs / 2;
					
					if(buttonInstant(noone, _dx, _dy, bs, bs, _m, hov, foc, "", THEME.icon_delete, 0, CARRAY.button_negative) == 2)
						_del = i;
				}
				
			} else if(is(disp, Inspector_Sprite)) {
				var _spr = disp.getSpr();
				
				if(sprite_exists(_spr)) {
					var sx = hg + ui(8);
					var sy = _y + ui(4);
					var ss = (hg - ui(8)) / min(sprite_get_width(_spr), sprite_get_height(_spr));
					draw_sprite_ext(_spr, 0, sx, sy, ss, ss);
				}
				
				draw_set_text(f_p3, fa_left, fa_center, COLORS._main_text_sub);
				draw_text_add(hg + ui(8) + hg, _y + hg / 2 - 1, "Sprite");
				
			} else if(is_numeric(disp)) {
				var ind = junction_list[disp];
				draw_set_text(f_p2, fa_left, fa_center, ind.color_display);
				draw_text_add(hg + ui(8), _y + hg / 2 - 1, ind.name);
			}
			
			_y += hg + padd;
			_h += hg + padd;
		}
		
		if(_del != noone) {
			sp_content.hover_content = true;
			array_delete(display_list, _del, 1);
			node.sortIO();
		}
		
		if(dragging != noone) {
			sp_content.hover_content = true;
			array_remove(display_list, dragging);
			array_insert(display_list, hovr, dragging);
			
			if(mouse_lrelease()) {
				node.sortIO();
				dragging = noone;
			}
		}
		
		return _h;
	});
	
	function drawContent(panel) {
		draw_clear_alpha(COLORS.panel_bg_clear, 0);
		
		var px = padding;
		var py = padding;
		var pw = w - padding * 2;
		var ph = h - padding * 2;
		
		draw_sprite_stretched(THEME.ui_panel_bg,   1, px - ui(8), py - ui(8), pw + ui(16), ph + ui(16));
		
		sp_content.verify(pw, ph);
		sp_content.setToolRect(type == CONNECT_TYPE.input? 2 : 0)
    	sp_content.setFocusHover(pFOCUS, pHOVER);
    	sp_content.drawOffset(px, py, mx, my);
    	
    	var bb = THEME.button_hide_fill;
		var bs = ui(24);
		var bx = px + pw + ui(8) - bs;
		var by = py - ui(8);
		
		var mm = [mx,my];
		
		if(type == CONNECT_TYPE.input) { 
			var  bc  = COLORS._main_value_positive;
			var  bss = THEME.add;
			var _txt = __txt("Add separator");
			if(buttonInstant(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, _txt, bss, 1, bc, 1, .75) == 2)
				addSection();
			
			bx -= bs + ui(2);
			var  bc  = COLORS._main_icon;
			var  bss = THEME.image_20;
			var _txt = __txt("Add Image");
			if(buttonInstant(bb, bx, by, bs, bs, mm, pHOVER, pFOCUS, _txt, bss, 1, bc, 1, .75) == 2)
				addImage();
			
		}
	}
}