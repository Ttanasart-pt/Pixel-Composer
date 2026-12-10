/// @description init
event_inherited();

#region data
	dialog_w = ui(560);
	dialog_h = ui(140);
	padding  = ui(8);
	
	node  = noone;
	
	title    = "";
	subtitle = "";
	cmd      = "";
	desc     = "";
	action   = "Run";
	
	ctxt = [];
	
	function setData(_node, _cmd) {
		node  = _node;
		cmd   = _cmd;
		
		switch(node.permission_type) {
			case PERM_TYPE.shell : 
				title    = "Running Shell Script";
				subtitle = $"Do you want the [{node.name}] node to run shell command:"; 
				desc     = $"Running unknown shell script can cause damage to your computer. Make sure you trust the author of the node before running it.";
				action   = "Run";
				break;
				
			case PERM_TYPE.http  : 
				title    = "Connecting to the Internet";
				subtitle = $"Do you want the [{node.name}] node to connect to:"; 
				desc     = $"Connecting to the internet can leads to security issues. Make sure you trust the author of the node before running it.";
				action   = "Connect this Session";
				break;
				
			case PERM_TYPE.monitor  : 
				title    = "Recording Monitor";
				subtitle = $"Do you want the [{node.name}] node to record monitor(s)"; 
				desc     = $"";
				action   = "Allow";
				break;
				
			case PERM_TYPE.file_read  : 
				title    = "File Read Permission";
				subtitle = $"Do you want the [{node.name}] node to read file from:"; 
				desc     = $"";
				action   = "Allow this Session";
				break;
				
			case PERM_TYPE.file_write  : 
				title    = "File Write Permission";
				subtitle = $"Do you want the [{node.name}] node to write file to:"; 
				desc     = $"";
				action   = "Allow this Session";
				break;
				
		}
		
		
		var _hh  = ui(20 + 16);
		
		draw_set_font(f_sdf);  _hh += line_get_height(noone, 8) * .5;;
		draw_set_font(f_p1);   _hh += string_height_ext(subtitle, -1, dialog_w - ui(48)) + ui(16);
		draw_set_font(f_code); _hh += string_height_ext_override(cmd, -1, dialog_w - ui(64), true) + ui(16);
		draw_set_font(f_p1);   _hh += string_height_ext(desc, -1, dialog_w - ui(48));
		
		dialog_h = _hh + ui(16) + BUTTON_HEIGHT;
		dialog_y = WIN_H / 2 - dialog_h / 2;
	}
#endregion