function Node_Project_Data(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name       = "Project Data";
	always_pad = true;
	setDimension(96, 48);
	
	newOutput( 0, nodeValue_Output( "Name",         VALUE_TYPE.text, "" )).setVisible(false);
	newOutput( 1, nodeValue_Output( "Description",  VALUE_TYPE.text, "" )).setVisible(false);
	newOutput( 2, nodeValue_Output( "Author",       VALUE_TYPE.text, "" )).setVisible(false);
	newOutput( 3, nodeValue_Output( "Contact",      VALUE_TYPE.text, "" )).setVisible(false);
	newOutput( 4, nodeValue_Output( "Path",         VALUE_TYPE.path, "" )).setVisible(false);
	
	newOutput( 5, nodeValue_Output( "Total Frames", VALUE_TYPE.float,   0 )).setVisible(false);
	newOutput( 6, nodeValue_Output( "Framerate",    VALUE_TYPE.float,   0 )).setVisible(false);
	
	////- Node
	
	static update = function() { 
		var _anim = project.animator;
		
		outputs[ 0].setValue(filename_name_only(project.path));
		outputs[ 1].setValue(project.meta.description);
		outputs[ 2].setValue(project.meta.author);
		outputs[ 3].setValue(project.meta.contact);
		outputs[ 4].setValue(project.path);
		
		outputs[ 5].setValue(_anim.frames_total);
		outputs[ 6].setValue(_anim.framerate);
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		var txt  = outputs[0].getValue();
		
		if(txt == "") {
			draw_set_text(f_p0, fa_center, fa_center, COLORS._main_text_sub);
			draw_text_bbox(bbox, "untitled");
			
		} else {
			draw_set_text(f_p0, fa_center, fa_center, COLORS._main_text);
			draw_text_bbox(bbox, txt);
		}
	}
}