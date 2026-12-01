function Panel_Collections_Setting() : Panel_Linear_Setting() constructor {
	title = __txt("collection_settings", "Collection Settings");
	w = ui(380);
	
	properties = [
		new Setting_Item(
			__txt("View"),
			new buttonGroup(__txts([ "Grid", "List" ]), function(i) /*=>*/ { PANEL_COLLECTION.contentView = i; }),
			function() /*=>*/ {return PANEL_COLLECTION.contentView},
		),
		
		new Setting_Item_Pref(
			__txt("Show Label"),
			"collection_label",
			new checkBox(function() /*=>*/ { PREFERENCES.collection_label = !PREFERENCES.collection_label; PREF_SAVE(); }),
		),
		
		new Setting_Item_Pref(
			__txt("coll_animated", "Animated thumbnail"),
			"collection_animated",
			new checkBox(function() /*=>*/ { PREFERENCES.collection_animated = !PREFERENCES.collection_animated; PREF_SAVE(); }),
		),
		
		new Setting_Item_Pref(
			__txt("coll_animated_speed", "Animation speed"),
			"collection_preview_speed",
			new textBox(TEXTBOX_INPUT.number, function(val) /*=>*/ { PREFERENCES.collection_preview_speed = val; PREF_SAVE(); }),
		),
		
		new Setting_Item_Pref(
			__txt("coll_thumbnail_scale", "Thumbnail scale"),
			"collection_scale",
			slider(0, 1, 0.01, function(val) /*=>*/ { PREFERENCES.collection_scale = clamp(val, 0.1, 1); PREF_SAVE(); }),
		),
	];
	
	setHeight();
}