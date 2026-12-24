/// @description main directory, parameter
// print("\n\n========== Game Start Begin ==========");
// var res = string_partial_match_res("transform 3d ", "3d transform");
// print(res);
// print("=========== Game Start End ===========\n\n");

#region directory
	globalvar APP_DIRECTORY, APP_LOCATION; 
	
	globalvar WORKING_DIRECTORY; WORKING_DIRECTORY = working_directory;
	globalvar ROAMING_DIRECTORY; ROAMING_DIRECTORY = "";
	globalvar DIRECTORY; DIRECTORY         = "";
	globalvar FS_PATH; FS_PATH           = "";
	globalvar PRESIST_PREF; PRESIST_PREF      = {};
	
	if(OS == os_linux) {
		APP_DIRECTORY = working_directory;
		DIRECTORY     = working_directory;
	    APP_LOCATION  = working_directory;
	    
		var perstPath = APP_DIRECTORY + "persistPreference.json"; 
		if(file_exists_empty(perstPath) && !PROGRAM_ARGUMENTS._nodir) {
			struct_override(PRESIST_PREF, json_load_struct(perstPath));
			PREF_VERSION = PRESIST_PREF[$ "preset"] ?? PREF_VERSION;
		}
		
		show_debug_message($"Preference Preset: {PREF_VERSION}");
		
	    var _user = string_trim(shell_execute("", "whoami"));
		DIRECTORY = $"/home/{_user}/PixelComposer/";
	    
	    show_debug_message($"working_directory = {working_directory}");
	    show_debug_message($"temp_directory = {temp_directory}");
	    show_debug_message($"program_directory = {program_directory}");
	    
		PREFERENCES_DIR = $"{DIRECTORY}Preferences/{PREF_VERSION}/";
		directory_verify($"{DIRECTORY}Cache");
		directory_verify($"{DIRECTORY}log");
		
		var fsPath = $"{APP_LOCATION}fs/fs.appimage";
		FS_PATH    = $"{DIRECTORY}fs.appimage";
		
		file_copy_override(fsPath, FS_PATH);
		shell_execute("", $"chmod +x \"{FS_PATH}\"");
		
	} else if(OS == os_macosx) {
		// copied from the libfilesystem extension.
		var exe_pname = string_trim(executable_get_directory()); // = "/Path/To/YourAppBundle.app/Contents/MacOS/";
		if(exe_pname == "/" || !directory_exists(exe_pname))
		    exe_pname = program_directory;
		
		var macos_dname     = filename_dir(exe_pname);           // = "/Path/To/YourAppBundle.app/Contents/MacOS";
		var macos_bname     = filename_name(macos_dname);        // = "MacOS";
		var contents_dname  = filename_dir(macos_dname);         // = "/Path/To/YourAppBundle.app/Contents";
		var contents_bname  = filename_name(contents_dname);     // = "Contents";
		var app_dname       = filename_dir(contents_dname);      // = "/Path/To/YourAppBundle.app";
		var app_ename       = filename_ext(app_dname);           // = ".app";
		var contents_pname  = filename_path(macos_dname);        // = "/Path/To/YourAppBundle.app/Contents/";
		var resources_pname = contents_pname + "Resources/";     // = "/Path/To/YourAppBundle.app/Contents/Resources/";
		
		printDebug($"===================== MACOS PATHS =====================\n");
    	printDebug($"exe_pname: {exe_pname}");
    	printDebug($"resources_pname: {resources_pname}");
		
		// if running from the IDE change working directory to:
		if (RUN_IDE) {
		    var _reszip = parameter_string(1);
		    var _resdir = filename_dir(_reszip);
		    zip_unzip(_reszip, _resdir);
		    
		    var wdir = filename_combine(_resdir, "assets"); // Also noted that most folders inside are doubled (e.g. pack/pack/)
		    directory_set_current_working(wdir); 
		    
		    printDebug($"wdir: {wdir}");
		} 
		
		// if "/Path/To/YourAppBundle.app/Contents/MacOS/YourExe" and "/Path/To/YourAppBundle.app/Contents/Resources/" exists
		else if (macos_bname == "MacOS" && contents_bname == "Contents" && app_ename == ".app" && directory_exists(resources_pname)) {
		  // set working directory to "/Path/To/YourAppBundle.app/Contents/Resources/" and allow loading normal included files
		  directory_set_current_working(resources_pname);
		}
		
		APP_DIRECTORY = working_directory;
	    APP_LOCATION  = working_directory;
		DIRECTORY     = string_replace(game_save_id, "com.yoyogames.macyoyorunner", "com.MakhamDev.PixelComposer");
	    
		var perstPath = APP_DIRECTORY + "persistPreference.json"; 
		if(file_exists_empty(perstPath) && !PROGRAM_ARGUMENTS._nodir) {
			struct_override(PRESIST_PREF, json_load_struct(perstPath));
			PREF_VERSION = PRESIST_PREF[$ "preset"] ?? PREF_VERSION;
		}
		
		show_debug_message($"Preference Preset: {PREF_VERSION}");
		
		PREFERENCES_DIR = $"{DIRECTORY}Preferences/{PREF_VERSION}/";
		
		directory_verify($"{DIRECTORY}Cache");
		directory_verify($"{DIRECTORY}log");
		
	} else {
		APP_DIRECTORY = env_user();
		APP_DIRECTORY = string_replace_all(APP_DIRECTORY, "\\", "/");
		ROAMING_DIRECTORY = string_replace(APP_DIRECTORY, "Local", "Roaming");
		show_debug_message($"App directory: {APP_DIRECTORY}");
		
		directory_verify(APP_DIRECTORY);
		
		var perstPath = APP_DIRECTORY + "persistPreference.json"; 
		if(file_exists_empty(perstPath) && !PROGRAM_ARGUMENTS._nodir) {
			struct_override(PRESIST_PREF, json_load_struct(perstPath));
			DIRECTORY    = PRESIST_PREF[$ "path"]   ?? "";
			PREF_VERSION = PRESIST_PREF[$ "preset"] ?? PREF_VERSION;
		}
		
		show_debug_message($"Persisted directory: {perstPath}");
		show_debug_message($"Preference Preset: {PREF_VERSION}");
		
		if(DIRECTORY != "") {
			var _ch = string_char_last(DIRECTORY);
			if(_ch != "\\" && _ch != "/") DIRECTORY += "/";
		
			show_debug_message($"Env directory: {DIRECTORY}");
			var dir_valid = DIRECTORY != "" && directory_exists(DIRECTORY);
			var tmp = file_text_open_write(DIRECTORY + "val_check.txt");
			
			if(tmp == -1) {
				dir_valid = false;
				show_message($"WARNING: Inaccessible main directory ({DIRECTORY}) this may be caused by non existing folder, or Pixel Composer has no permission to open the folder.");
			} else {
				file_text_close(tmp);
				file_delete($"{DIRECTORY}val_check.txt");
			}
			
			if(!dir_valid) {
				show_debug_message("Invalid directory revert back to default %APPDATA%");
				DIRECTORY = APP_DIRECTORY;
			}
		} else 
			DIRECTORY = APP_DIRECTORY;
		
		PREFERENCES_DIR = $"{DIRECTORY}Preferences/{PREF_VERSION}/";
		directory_verify(DIRECTORY);
		directory_verify($"{DIRECTORY}Cache");
		directory_verify($"{DIRECTORY}log");
		
		APP_LOCATION = working_directory;
		
		var _testdir = $"{DIRECTORY}test";
		directory_verify(_testdir);
		
		// if(RUN_IDE) {
			// APP_LOCATION = "D:/Project/MakhamDev/LTS-PixelComposer/PixelComposer/datafiles/";
		// }
	}
	
	if(!directory_exists(working_directory))
		show_message($"Cannot locate working directory at {working_directory}.\n\nPlease report this problem to Pixel Composer Discord.");
	
	log_clear();
	log_newline();
	
	printDebug($"===================== WORKING DIRECTORIES =====================\n");
    printDebug($"APP_DIRECTORY: {APP_DIRECTORY}");
    printDebug($"DIRECTORY: {DIRECTORY}");
    printDebug($"PREFERENCES_DIR: {PREFERENCES_DIR}");
    printDebug($"working_directory: {working_directory}");
    printDebug($"program_directory: {program_directory}");
    
    directory_verify(PREFERENCES_DIR);
#endregion

function __log_tr() {
	var _t = get_timer();
	var _r = getMemoryUsage(pid); 
	var _txt = $"complete in {(_t-__t)/1000}ms [{string_byte_format(_r-__r)}]";
	
	__t = _t;
	__r = _r; 
	return _txt;
}

function INIT_PREF() {
	__t = get_timer();
	__r = getMemoryUsage(pid); 
	_r0 = __r;
	
	printDebug($"- Setup IS_CMD:{IS_CMD}");
	PREF_INIT(); PREF_LOAD();             printDebug($"- init Preferences   | {__log_tr()}");
	if(!IS_CMD) { __initLocale();         printDebug($"- init Locale        | {__log_tr()}"); }
	if(!IS_CMD) { __initHotKey();         printDebug($"- init Hotkeys       | {__log_tr()}"); }
	
	printDebug("Begin");
	PREF_APPLY();
	
	var t0   = get_timer();
	var t    = get_timer();
	var _lua = !IS_CMD || PROGRAM_ARGUMENTS._lua;
	__r = getMemoryUsage(pid); 
	 
	if(!IS_CMD)   __initTheme(); else __initThemeEmpty(); printDebug($"- init Theme         | {__log_tr()}");
	if(!IS_CMD) { loadFonts();            printDebug($"- init Font          | {__log_tr()}"); }
	if(!IS_CMD) { __fnInit();             printDebug($"- init Functions     | {__log_tr()}"); }
	
	if(!IS_CMD) __initPanel(true);
	
	printDebug($"-- Initialization complete in {(get_timer()-t0)/1000}ms [{string_byte_format(getMemoryUsage(pid) - _r0)}]");
}

function INIT_DATA() {
	pid = ProcIdFromSelf();
	
	__t = get_timer();
	__r = getMemoryUsage(pid); 
	_r0 = __r;
	
	PREF_INIT(); PREF_LOAD(); if(!IS_CMD) printDebug($"- init Preferences   | {__log_tr()}");
	if(!IS_CMD) { __initLocale();         printDebug($"- init Locale        | {__log_tr()}"); }
	if(!IS_CMD) { __initHotKey();         printDebug($"- init Hotkeys       | {__log_tr()}"); }
	
	printDebug("Begin");
	PREF_APPLY();
	
	var t0   = get_timer();
	var t    = get_timer();
	var _lua = !IS_CMD || PROGRAM_ARGUMENTS._lua;
	__r = getMemoryUsage(pid); 
	
				  __initSurfaceFormat();  if(!IS_CMD) printDebug($"- init SurfaceFormat | {__log_tr()}"); 
	if(!IS_CMD) { __initUser();           printDebug($"- init User          | {__log_tr()}"); }
	if(!IS_CMD) { __initTheme();          printDebug($"- init Theme         | {__log_tr()}"); } else __initThemeEmpty();
	if(!IS_CMD) { loadFonts();            printDebug($"- init Font          | {__log_tr()}"); }
	              __initProject();
	              
	if(!IS_CMD) { __fnInit();             printDebug($"- init Functions     | {__log_tr()}"); }
	
	if(!IS_CMD) { __initCollection();     printDebug($"- init Collection    | {__log_tr()}"); }
	if(!IS_CMD) { __initAssets();         printDebug($"- init Assets        | {__log_tr()}"); }
	if(!IS_CMD) { __initPresets();        printDebug($"- init Presets       | {__log_tr()}"); }
	if(!IS_CMD) { __initFontFolder();     printDebug($"- init FontFolder    | {__log_tr()}"); }
	
	if(_lua)    { __initLua();            printDebug($"- init Lua           | {__log_tr()}"); }
	if(!IS_CMD) { __initNodeData();       printDebug($"- init NodeData      | {__log_tr()}"); }
	if(!IS_CMD) { __initNodes();          printDebug($"- init Node Registry | {__log_tr()}"); }
	if(!IS_CMD) { __initSteamUGC();       printDebug($"- init SteamUGC      | {__log_tr()}"); }
	if(!IS_CMD) { __initPen();            printDebug($"- init Pen           | {__log_tr()}"); }
	if(!IS_CMD) { __initAddon();          printDebug($"- init Addon         | {__log_tr()}"); }
	
	if(!IS_CMD) { LOAD_SAMPLE();          printDebug($"- init Sample        | {__log_tr()}"); }
	if(!IS_CMD) { INIT_FOLDERS();         printDebug($"- init Folders       | {__log_tr()}"); }
	if(!IS_CMD) { RECENT_LOAD();          printDebug($"- init Recents       | {__log_tr()}"); }
	
	if(!IS_CMD) __initPanel(true);
	
	if(!IS_CMD && file_exists_empty("icon.png"))
		file_copy("icon.png", DIRECTORY + "icon.png");
		
	printDebug($"-- Initialization complete in {(get_timer()-t0)/1000}ms [{string_byte_format(getMemoryUsage(pid) - _r0)}]");
	display_set_timing_method(tm_countvsyncs);
	
	if(RUN_IDE && !IS_CMD) PXC_HUB_debug();
}

INIT_DATA();

#region post init
	directory_set_current_working(DIRECTORY);
	
	if(PREFERENCES.video_mode)
		APP_SURF_OVERRIDE = true;
	
	ds_stack_clear(UNDO_STACK);
	ds_stack_clear(REDO_STACK);
#endregion