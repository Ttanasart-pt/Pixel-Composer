#region global
	global.__rendering_popup_alpha = 0;
#endregion

function panel_rendering_popup() {
	var panw = ui(200);
	var panh = ui(72);
	
	var cx = WIN_W / 2
	var cy = WIN_H / 2

	var panx = cx - panw / 2;
	var pany = cy - panh / 2;
	
	HOTKEY_BLOCK = true;
	
	draw_sprite_stretched(THEME.dialog, 0, panx, pany, panw, panh);
	draw_sprite_stretched_add(THEME.dialog, 1, panx, pany, panw, panh, COLORS._main_icon, .2);
	
	draw_set_text(f_h5, fa_center, fa_top, COLORS._main_text);
	draw_text_add(cx, pany + ui(12), __txt("Rendering"));
	
	draw_set_text(f_p1, fa_center, fa_bottom, COLORS._main_text_sub);
	draw_text_add(cx, pany + panh - ui(12), __txt("Esc to Cancel"));
	
	if(key_press(vk_escape)) {
		PROJECT.animator.stop();
		PROJECT.animator.is_rendering = false;
		exportStop();
	}
}