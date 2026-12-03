load_process = 0;
load_step    = 0;
load_total   = 0;
create_list  = [];

#region version
	var vv = 0;
	var vs = "";
	
	if(has(content, "version"))  { vs = content.version;  vv = content.version; }
	if(has(content, "versions"))   vs = content.versions;
	
	if(PREFERENCES.notify_load_version) {
		if(vv == 0) log_warning("LOAD", $"File version mismatch : loading old format to Pixel Composer {VERSION_STRING}");
		else if(floor(vv) != floor(SAVE_VERSION)) {
			var warn = $"File version mismatch : loading file version {vs} to Pixel Composer {VERSION_STRING}";
			log_warning("LOAD", warn);
		}
	}
	
	if(vv != 0) {
		PROJECT.version = vv;
		LOADING_VERSION = vv;
	}
#endregion

printIf(log, $" > Load meta : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
load_process = 1;
load_delay   = 50_000;
node_length  = 0;

load_noti = new notification(NOTI_TYPE.log, noti_status($"Loading {path}..."));
load_noti.progress = 0;
array_append(STATS_PROGRESS, load_noti);

PROJECT.deserialize(content);