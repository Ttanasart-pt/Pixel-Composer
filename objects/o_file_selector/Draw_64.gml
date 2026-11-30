DIALOG_DRAW_BG
draw_sprite_stretched_ext( THEME.ui_panel, 0, _dialog_x, _dialog_y, dialog_w, dialog_h, COLORS.bg );

var pd  = ui(4);

var x0 = _dialog_x;
var y0 = _dialog_y;

var x1 = _dialog_x + dialog_w;
var y1 = _dialog_y + dialog_h;

#region address
	var ax0 = x0;
	var ay0 = y0;
	
	var ax1 = x1;
	var ay1 = y0 + address_h;
	
	ax0 += pd;
	ay0 += pd;
	
	ax1 -= pd;
	ay1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, ax0, ay0, ax1 - ax0, ay1 - ay0);
#endregion

#region bookmark
	var bx0 = x0;
	var by0 = ay1;
	
	var bx1 = x0 + bookmark_w;
	var by1 = y1;
	
	bx0 += pd;
	by0 += pd;
	
	bx1 -= pd;
	by1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, bx0, by0, bx1 - bx0, by1 - by0);
#endregion

#region action
	var tx0 = bx1;
	var ty0 = y1 - action_h;
	
	var tx1 = x1;
	var ty1 = y1;
	
	tx0 += pd;
	ty0 += pd;
	
	tx1 -= pd;
	ty1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, tx0, ty0, tx1 - tx0, ty1 - ty0);
#endregion

#region content
	var cx0 = bx1;
	var cy0 = ay1;
	
	var cx1 = x1;
	var cy1 = ty0;
	
	cx0 += pd;
	cy0 += pd;
	
	cx1 -= pd;
	cy1 -= pd;
	
	draw_sprite_stretched(THEME.ui_panel_bg, 3, cx0, cy0, cx1 - cx0, cy1 - cy0);
#endregion

DIALOG_DRAW_FOCUS