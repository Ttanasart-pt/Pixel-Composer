/// @description init
event_inherited();

UNDO_HOLDING = false;
ds_stack_destroy(undoStack);
ds_stack_destroy(redoStack);
