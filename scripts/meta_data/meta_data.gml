#region tags
	globalvar META_TAGS; META_TAGS    = [ "3D", "Animation", "Disappear", "Effect", "Filter", "Generator", "Transform", "Transition", "Utility" ];
	globalvar DEFAULT_META; DEFAULT_META = undefined;
	
	globalvar VERSIONS; VERSIONS  = [];
	for( var i = 14; i <= VERSION_MAJOR_INT; i++ )
		array_insert(VERSIONS, 0, i);
		
	enum FILE_TYPE {
		project,
		collection,
		assets,
		others, 
	}
	
#endregion

function MetaDataManager() constructor {
	name		= "";
	description = "";
	author		= "";
	contact		= "";
	alias		= "";
	type		= FILE_TYPE.collection;
	isDefault   = false;
	thumbnail   = undefined;
	
	author_steam_id = 0;
	file_id     = 0;
	tags        = [];
	tagMap      = undefined;
	version     = SAVE_VERSION;
	versionStr  = VERSION_STRING;
	hidden      = false;
	deprecated  = false;
	
	preview_frames = 1;
	
	static displays = [
		[ "Description",  function(m) /*=>*/ {return m.description}, 5],
		[ "Author",       function(m) /*=>*/ {return m.author},      1],
		[ "Contact info", function(m) /*=>*/ {return m.contact},     1],
		[ "Alias",        function(m) /*=>*/ {return m.alias},       1],
		[ "Tags",         function(m) /*=>*/ {return m.tags},        1],
	];
	
	////- Trust
	
	static checkTrust = function() /*=>*/ {
		var _trusted = false;
		
		switch(PREFERENCES.trust_level) {
			case 0 : _trusted =  true; break;
			case 2 : _trusted = false; break;
			case 1 :
				var _trusted = true;
				
				if(author_steam_id != 0 && author_steam_id == STEAM_USER_ID)
					_trusted = false;
				
				if((DEFAULT_META.author != "" && author != DEFAULT_META.author) && !array_exists(PREFERENCES.whitelist_author, author))
					_trusted = false;
				
				break;
		}
		
		return _trusted;
	}
	
	////- Serialize
	
	static serialize = function() {
		var m = {
			description, 
			author, 
			contact, 
			alias, 
			file_id, 
			tags, 
			version, 
			isDefault, 
			preview_frames,
			deprecated,
		};
		
		m.aut_id = author_steam_id;
		
		return m;
	}
	
	static deserialize = function(m, readonly = false) {
		description     = m[$ "description"] ?? description;
		author          = m[$ "author"]      ?? author;
		contact         = m[$ "contact"]     ?? contact;
		alias           = m[$ "alias"]       ?? alias;
		author_steam_id = m[$ "aut_id"]      ?? author_steam_id;
		file_id         = m[$ "file_id"]     ?? file_id;
		tags            = m[$ "tags"]        ?? tags;
		version         = m[$ "version"]     ?? version;
		isDefault       = m[$ "isDefault"]   ?? isDefault;
		preview_frames  = m[$ "preview_frames"] ?? preview_frames;
		deprecated      = m[$ "deprecated"]  ?? deprecated;
		
		return self;
	}
	
	////- Action
	
	static getTagMap = function() {
		if(tagMap != undefined) return tagMap;
		tagMap = {};
		for( var i = 0, n = array_length(tags); i < n; i++ ) 
			tagMap[$ tags[i]] = tags[i];
		return tagMap;
	}
	
	static clone = function() {
		var m = new MetaDataManager();
		
		m.description	= description;
		m.author		= author;		
		m.contact		= contact;			
		m.alias			= alias;
		
		return m;
	}
	
	////- Draw
	
	static drawTooltip = function() {
		var _pdx = ui(10);
		var _pdy = ui(8);
		
		var ww = ui(320);
		var _w = 0;
		var _h = 0;
		
		if(type == FILE_TYPE.assets) {
			draw_set_font(f_p1);
			_h = string_height(name);
			_w = string_width(name);
			
			var tww = _w + _pdx * 2;
			var thh = _h + _pdy * 2;
			
			TOOLTIP_SURFACE = surface_verify(TOOLTIP_SURFACE, tww, thh);
			surface_set_shader(TOOLTIP_SURFACE);
			draw_sprite_stretched(THEME.tooltip, 0, 0, 0, tww, thh);
			
			draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text);
			draw_text_add(_pdx, _pdy, name);
			surface_reset_shader();
			return;
		}
		
		var _own = author_steam_id == STEAM_USER_ID;
		var _ont = "Your creation";
		var _aut = $"{__txt("By")} {author}";
		var _ver = floor(version) < floor(SAVE_VERSION)? __txt("meta_old_version", "Created on an older version") : 
		                                                 __txt("meta_new_version", "Created on a newer version");
		
		draw_set_font(f_h5);
		_h += string_height_ext(name, -1, ww) - ui(2);
		_w = max(_w, string_width_ext(name, -1, ww) + isDefault * ui(6 + 56));
		
		draw_set_font(f_p1);
		_h += string_height_ext(_aut, -1, ww);
		_w = max(_w, string_width_ext(_aut, -1, ww) + _own * (ui(24) + string_width(_ont)));
		
		if(contact != "") { 
			draw_set_font(f_p2);
			_h += string_height_ext(contact, -1, ww);
			_w = max(_w, string_width_ext(contact, -1, ww));
		}
		
		if(description != "") {
			draw_set_font(f_p1);
			_h += ui(8);
			_h += string_height_ext(description, -1, ww);
			_w = max(_w, string_width_ext(description, -1, ww));
		}
		
		if(alias != "") { 
			_h += ui(16);
			draw_set_font(f_p2);
			_h += string_height_ext(alias, -1, ww);
			_w = max(_w, string_width_ext(alias, -1, ww));
		}
		
		if(floor(version) != floor(SAVE_VERSION)) {
			draw_set_font(f_p2);
			_h += ui(8);
			_h += string_height_ext(_ver, -1, ww);
			_w = max(_w, string_width_ext(_ver, -1, ww));
		}
		
		if(array_length(tags)) {
			draw_set_font(f_p1);
			_h += ui(8);
			var tx = 0;
			var hh = line_get_height(f_p1, ui(4));
			var th = hh;
			for( var i = 0, n = array_length(tags); i < n; i++ ) {
				var ww = string_width(tags[i]) + ui(16);
				if(tx + ww + ui(2) > _w - ui(16)) {
					tx = 0;
					th += hh + ui(2);
				}
				tx += ww + ui(2);
			}
			_h += th;
		}
		
		var ww = _w + _pdx * 2
		var hh = _h + _pdy * 2
		
		TOOLTIP_SURFACE = surface_verify(TOOLTIP_SURFACE, ww, hh);
		surface_set_shader(TOOLTIP_SURFACE);
		
		////////////////////////////////////////////////////////////////////////////////////////////////////
		
		draw_sprite_stretched(THEME.textbox, 3, 0, 0, ww, hh);
		draw_sprite_stretched(THEME.textbox, 0, 0, 0, ww, hh);
		
		var tx = _pdx;
		var ty = ui(8);
		
		draw_set_text(f_h5, fa_left, fa_top, COLORS._main_text);
		draw_text_line(tx, ty, name, -1, _w);
		
		if(isDefault) {
			var _dx = tx + string_width(name) + ui(6);
			var _dy = ty + ui(6);
			
			draw_sprite_stretched_ext(THEME.box_r2, 0, _dx, _dy, ui(56), ui(20), COLORS._main_icon_dark, 1);
			draw_set_text(f_p3, fa_left, fa_top, COLORS._main_text_accent);
			draw_text_add(_dx + ui(4), _dy + ui(2), "Default");
			
			draw_set_font(f_h5);
		}
		
		ty += string_height_ext(name, -1, _w) - ui(2);
		
		draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text_sub);
		draw_text_line(tx, ty, _aut, -1, _w);
		if(_own) {
			var _owX = tx + string_width_ext(_aut, -1, _w) + ui(12);
			
			draw_set_font(f_p2);
			var _owW = string_width( _ont);
			var _owH = string_height(_ont);
			draw_sprite_stretched_ext(THEME.box_r2, 0, _owX - ui(4), ty + ui(1) - ui(2), _owW + ui(8), _owH + ui(4), COLORS._main_icon_dark, 1);
			
			draw_set_color(COLORS._main_text_accent);
			draw_text_line(_owX, ty + ui(1), _ont, -1, _w);
		}
		ty += string_height_ext(_aut, -1, _w);
		
		if(contact != "") {
			draw_set_text(f_p2, fa_left, fa_top, COLORS._main_text_sub);
			draw_text_line(tx, ty, contact, -1, _w);
			ty += string_height_ext(contact, -1, _w);
		}
		
		if(description != "") {
			ty += ui(8);
			draw_set_text(f_p1, fa_left, fa_top, COLORS._main_text);
			draw_text_line(tx, ty, description, -1, _w);
			ty += string_height_ext(description, -1, _w);
		}
		
		if(alias != "") { 
			ty += ui(16);
			draw_set_text(f_p2, fa_left, fa_top, COLORS._main_text_sub);
			draw_text_line(tx, ty, alias, -1, _w);
			ty += string_height_ext(alias, -1, _w);
		}
		
		if(floor(version) != floor(SAVE_VERSION)) {
			ty += ui(8);
			draw_set_text(f_p2, fa_left, fa_top, COLORS._main_accent);
			draw_text_line(tx, ty, _ver, -1, _w);
			ty += string_height_ext(_ver, -1, _w);
		}
		
		if(array_length(tags)) {
			draw_set_text(f_p1, fa_left, fa_center, COLORS._main_text);
			ty += ui(8);
			var tx = 0;
			var hh = line_get_height(f_p1, ui(4));
			
			for( var i = 0, n = array_length(tags); i < n; i++ ) {
				var ww = string_width(tags[i]) + ui(16);
				if(tx + ww + ui(2) > _w - ui(16)) {
					tx = 0;
					ty += hh + ui(2);
				}
				
				draw_sprite_stretched_ext(THEME.box_r5_clr, 0, ui(8) + tx, ty, ww, hh, COLORS._main_icon, 1);
				draw_text_add(ui(8) + tx + ui(8), ty + hh / 2, tags[i]);
			
				tx += ww + ui(2);
			}
		}
		
		surface_reset_shader();
	}
}

function __getdefaultMetaData() {
	var meta = new MetaDataManager();
	    meta.author = STEAM_USERNAME;
	
	var path = DIRECTORY + "meta.json";
	if(!file_exists_empty(path)) return meta;
	
	var over = json_load_struct(path);
	return meta.deserialize(over);
}

function refreshDefaultMeta() {
	DEFAULT_META = new MetaDataManager();
	var path = filename_combine(DIRECTORY, "meta.json");
	if(file_exists_empty(path)) DEFAULT_META.deserialize(json_load_struct(path));
}
