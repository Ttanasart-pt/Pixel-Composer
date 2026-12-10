load_process = 0;
load_step    = 0;
load_total   = 0;
create_list  = [];

#region version
	var vv = 0;
	var vs = "";
	
	if(has(content, "version"))  { vs = content.version;  vv = content.version; }
	if(has(content, "versions"))   vs = content.versions;
	
	version_conflict = floor(vv) != floor(SAVE_VERSION);
	if(vv != 0) LOADING_VERSION = vv;
#endregion

printIf(log, $" > Load meta : {(get_timer() - t1) / 1000} ms"); t1 = get_timer();
load_process = 1;
load_delay   = 50_000;
node_length  = 0;

load_noti = new notification(NOTI_TYPE.log, noti_status($"Loading {path}..."));
load_noti.progress = 0;
array_append(STATS_PROGRESS, load_noti);

PROJECT.deserialize(content);

if(PREFERENCES.trust_level >= 1 && PROJECT.meta.author_steam_id != 0)
	PROJECT.setTrust(PROJECT.meta.author_steam_id == STEAM_USER_ID);