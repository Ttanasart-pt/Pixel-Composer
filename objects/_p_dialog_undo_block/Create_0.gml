/// @description init
event_inherited();

#region undo
	undoStack    = ds_stack_create();
	redoStack    = ds_stack_create();
	undo_holding = false;
	
	function undo() { }
	function redo() { }
#endregion