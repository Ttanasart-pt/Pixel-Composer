/// @description init
event_inherited();
if(edited) UNDO_HOLDING = true;
if !ready exit;

#region destroy
	selector.interactable = interactable;
	if(selector.dropper_active) exit;
	if(sHOVER && !point_in_rectangle(mouse_mx, mouse_my, dialog_x, dialog_y, dialog_x + dialog_w, dialog_y + dialog_h)) {
		if(destroy_on_click_out && mouse_lpress())
			instance_destroy(self);
	}
	doDrag();
	
	if(sFOCUS && WIDGET_CURRENT_PREV == undefined) {
		if(KEYBOARD_ENTER) {
			onModify(gradient);
			instance_destroy();
		}
		
		if(keyboard_check_pressed(vk_escape)) {
			onModify(previous_gradient);
			instance_destroy();
		}
	}
#endregion