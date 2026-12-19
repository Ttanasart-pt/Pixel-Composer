function draw_sprite_fit(spr, ind, xx, yy, w, h, color = c_white, alpha = 1) {
	var ss = min(w / sprite_get_width(spr), h / sprite_get_height(spr));
	draw_sprite_ext(spr, ind, xx, yy, ss, ss, 0, color, alpha);
}

function draw_sprite_fit_offset(spr, ind, xx, yy, w, h, color = c_white, alpha = 1) {
	var pw = sprite_get_width(spr);
	var ph = sprite_get_height(spr);
	
	var ss = min(w / pw, h / ph);
	
	var ox = sprite_get_xoffset(spr) - pw / 2;
	var oy = sprite_get_yoffset(spr) - ph / 2;
	
	draw_sprite_ext(spr, ind, xx + ox*ss, yy + oy*ss, ss, ss, 0, color, alpha);
}

function draw_surface_fit(surf, xx, yy, w, h, color = c_white, alpha = 1) {
	if(!is_just_surface(surf)) return;
	var sw = surface_get_width(surf);
	var sh = surface_get_height(surf);
	
	var ss = min(w / sw, h / sh);
	draw_surface_ext_safe(surf, xx - sw * ss / 2, yy - sh * ss / 2, ss, ss,, color, alpha);
}

function draw_surface_stretch_fit(surf, xx, yy, w, h, sw = 1, sh = 1) {
	var ss = min(w / sw, h / sh);
	draw_surface_stretched_safe(surf, xx - sw * ss / 2, yy - sh * ss / 2, sw * ss, sh * ss);
}

function draw_surface_bbox(surf, bbox, color = c_white, alpha = 1) {
	if(!surface_exists(surf)) return;
	draw_surface_fit(surf, bbox.xc, bbox.yc, bbox.w, bbox.h, color, alpha);
}