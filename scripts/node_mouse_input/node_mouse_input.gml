function Node_Mouse_Input(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "Mouse Input";
	setDimension(96, 48);
	setDrawIcon();
	
	newInput( 0, nodeValue_EButton( "Update", 0, [ "Always", "On Event", "On Frame" ] ));
	
	////- =Pen
	newInput( 1, nodeValue_Range(   "Pressure Range", [0,1024]     )).setWindows();
	newInput( 2, nodeValue_Curve(   "Pressure Curve", CURVE_DEF_01 )).setWindows();
	// 3
	
	newOutput( 0, nodeValue_Output( "Window Position",  VALUE_TYPE.float,   [0,0]  )).setDisplay(VALUE_DISPLAY.vector);
	newOutput( 1, nodeValue_Output( "Preview Position", VALUE_TYPE.float,   [0,0]  )).setDisplay(VALUE_DISPLAY.vector);
	newOutput( 2, nodeValue_Output( "Left Button",      VALUE_TYPE.integer,  0     ));
	newOutput( 3, nodeValue_Output( "Right Button",     VALUE_TYPE.integer,  0     ));
	newOutput( 4, nodeValue_Output( "Middle Button",    VALUE_TYPE.integer,  0     ));
	newOutput( 5, nodeValue_Output( "Pen Mode",         VALUE_TYPE.boolean,  false )).setWindows();
	newOutput( 6, nodeValue_Output( "Pen Pressure",     VALUE_TYPE.float,    0     )).setWindows();
	
	input_display_list  = [ 0, 
		[ "Pen", false ],  1,  2, 
	];
	
	output_display_list = OS == os_windows? [ 0, 1, 2, 3, 4, -2, 5, 6 ] : [ 0, 1, 2, 3, 4 ];
	
	////- Nodes
	
	live_update  = false;
	
	mouse_left   = 0;
	mouse_right  = 0;
	mouse_middle = 0;
	
	static step = function() {
		LIVE_UPDATE |= live_update == 0;
		
		if(live_update == 1) {
			var _event = mouse_click(mb_any) || mouse_release(mb_any);
			if(_event) triggerRender();
		}
	}
	
	static update = function() {
		live_update     = inputs[ 0].getValue();
		var pres_range  = inputs[ 1].getValue();
		var pres_curve  = inputs[ 2].getValue();
		
		#region mouse
			update_on_frame = live_update == 2;
			
			var _mouse_lstat = 0;
			var _mouse_rstat = 0;
			var _mouse_mstat = 0;
			
			var _mouse_left   = mouse_lclick();
			var _mouse_right  = mouse_rclick();
			var _mouse_middle = mouse_click(mb_middle);
			
			if(!_mouse_left) {
				if(mouse_left)  _mouse_lstat = -1;
				else            _mouse_lstat =  0;
				
			} else {
				if(!mouse_left) _mouse_lstat =  2;
				else            _mouse_lstat =  1;
			}
			
			if(!_mouse_right) {
				if(mouse_right)  _mouse_rstat = -1;
				else             _mouse_rstat =  0;
				
			} else {
				if(!mouse_right) _mouse_rstat =  2;
				else             _mouse_rstat =  1;
			}
			
			if(!_mouse_middle) {
				if(mouse_middle)  _mouse_mstat = -1;
				else              _mouse_mstat =  0;
				
			} else {
				if(!mouse_middle) _mouse_mstat =  2;
				else              _mouse_mstat =  1;
			}
			
			mouse_left   = _mouse_left;
			mouse_right  = _mouse_right;
			mouse_middle = _mouse_middle;
			
			var px = PANEL_PREVIEW.canvas_mx;
			var py = PANEL_PREVIEW.canvas_my;
			
			outputs[0].setValue([mouse_x, mouse_y]);
			outputs[1].setValue([px, py]);
			
			outputs[2].setValue(_mouse_lstat);
			outputs[3].setValue(_mouse_rstat);
			outputs[4].setValue(_mouse_mstat);
		#endregion
		
		var _pres = PEN_PRESSURE;
		_pres = (_pres - pres_range[0]) / (pres_range[1] - pres_range[0]);
		_pres = eval_curve_x(pres_curve, _pres)
		
		outputs[5].setValue(PEN_USE);
		outputs[6].setValue(_pres);
	}
}
