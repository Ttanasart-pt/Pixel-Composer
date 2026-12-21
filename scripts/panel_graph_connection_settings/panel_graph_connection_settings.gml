function Panel_Graph_Connection_Setting() : Panel_Linear_Setting() constructor {
	title = __txt("graph_connection_settings", "Connection Settings");
	project         = PANEL_GRAPH.project;
	graphConnection = project.graphConnection;
	
	setting_extends = new Setting_Item(
		__txt("dialog_connection_extends", "Extends"),
		textBox_Number(function(str) /*=>*/ { graphConnection.line_extend = max(0, real(str)); }),
		function( ) /*=>*/   {return graphConnection.line_extend},
		function(v) /*=>*/ { graphConnection.line_extend = v; },
		PREFERENCES.project_graphConnection.line_extend,
		noone,
		"project_graphConnection.line_extend",
	);
	
	properties = [
		new Setting_Item(
			__txt("Type"), 
			new buttonGroup(array_create(4, THEME.icon_curve_connection), function(val) /*=>*/ { graphConnection.type = val; }), 
			function( ) /*=>*/   {return graphConnection.type},
			function(v) /*=>*/ { graphConnection.type = v; },
			PREFERENCES.project_graphConnection.type,
			noone,
			"project_graphConnection.type",
		),
		
		new Setting_Item(
			__txt("dialog_connection_thickness", "Line thickness"),
			textBox_Number(function(str) /*=>*/ { graphConnection.line_width = max(0.5, real(str)); }),
			function( ) /*=>*/   {return graphConnection.line_width},
			function(v) /*=>*/ { graphConnection.line_width = v; },
			PREFERENCES.project_graphConnection.line_width,
			noone,
			"project_graphConnection.line_width",
		),
		
		new Setting_Item(
			__txt("dialog_connection_radius", "Corner radius"),
			textBox_Number(function(str) /*=>*/ { graphConnection.line_corner = max(0, real(str)); }),
			function( ) /*=>*/   {return graphConnection.line_corner},
			function(v) /*=>*/ { graphConnection.line_corner = v; },
			PREFERENCES.project_graphConnection.line_corner,
			noone,
			"project_graphConnection.line_corner",
		),
		
		setting_extends,
		
		new Setting_Item(
			__txt("pref_connection_quality", "Render quality"),
			textBox_Number(function(str) /*=>*/ { graphConnection.line_aa = clamp(real(str), 1, 4); }),
			function( ) /*=>*/   {return graphConnection.line_aa},
			function(v) /*=>*/ { graphConnection.line_aa = v; },
			PREFERENCES.project_graphConnection.line_aa,
			noone,
			"project_graphConnection.line_aa",
		),
		
		new Setting_Item(
			__txt("pref_connection_highlight", "Highlight connection"),
			new buttonGroup(__txts([ "None", "ALT", "Always" ]), function(val) /*=>*/ { graphConnection.line_highlight = val; }), 
			function( ) /*=>*/   {return graphConnection.line_highlight},
			function(v) /*=>*/ { graphConnection.line_highlight = v; },
			PREFERENCES.project_graphConnection.line_highlight,
			noone,
			"project_graphConnection.line_highlight",
		),
		
		new Setting_Item(
			__txt("pref_connection_highlight_fade", "Fade connection"),
			slider(0, 1, 0.05, function(val) /*=>*/ { graphConnection.line_highlight_fade = val; }),
			function( ) /*=>*/   {return graphConnection.line_highlight_fade},
			function(v) /*=>*/ { graphConnection.line_highlight_fade = v; },
			PREFERENCES.project_graphConnection.line_highlight_fade,
			noone,
			"project_graphConnection.line_highlight_fade",
		),
		
		new Setting_Item(
			__txt("pref_connection_highlight_all", "Highlight all"),
			new checkBox(function() /*=>*/ { graphConnection.line_highlight_all = !graphConnection.line_highlight_all; }),
			function( ) /*=>*/   {return graphConnection.line_highlight_all},
			function(v) /*=>*/ { graphConnection.line_highlight_all = v; },
			PREFERENCES.project_graphConnection.line_highlight_all,
			noone,
			"project_graphConnection.line_highlight_all",
		),
		
		-1, 
		
		new Setting_Item(
			__txt("pref_connection_auto_connect", "Auto Connect"),
			new checkBox(function() /*=>*/ { graphConnection.connect_on_create = !graphConnection.connect_on_create; }),
			function( ) /*=>*/   {return graphConnection.connect_on_create},
			function(v) /*=>*/ { graphConnection.connect_on_create = v; },
			PREFERENCES.project_graphConnection.connect_on_create,
			noone,
			"project_graphConnection.connect_on_create",
		),
		
	];
	
	setHeight();
	
	static onDraw = function() {
		setting_extends.active = graphConnection.type == 0;
	}
	
}