function audioObject(_sample = 8, _channel = 2) constructor {
	path       = "";
	gain       = 1;
	
	sound      = [];
	soundMono  = [];
	sample     = _sample;
	channels   = _channel;
	duration   = 0;
	packet     = 0;
	mono       = false;
	
	bit_depth  = 32;
	bit_sample = 16;
	bit_range  = 1;
	
	playback_loop  = false;
	playback_start = 0;

	preview_surface = noone;
	
	preview_sound          = undefined;
	preview_sound_buffer   = undefined;
	
	static checkPreview = function(w, h, force = false) {	
		if(!force && is_surface(preview_surface)) return preview_surface;
		
		print($"--- Creating preview surface [{w}, {h}] ---");
		
		var ch = channels;
		if(ch == 0) return;
		
		if(array_length(sound) < 1) return;
		
		var len = array_length(sound[0]);
		if(len == 0) return;
		
		var spc = min(w, len);
		var stp = len / spc;
		
		preview_surface = surface_verify(preview_surface, w, h);
		surface_set_target(preview_surface);
			draw_clear_alpha(c_white, 0);
			draw_set_color(c_white);
			
			var ox, oy, nx, ny;
			
			for( var i = 0; i < len; i += stp ) {
				nx = i / len * 320;
				ny = h / 2 + sound[0][i] * h;
				
				if(i) draw_line_width(ox, oy, nx, ny, ui(2));
				
				ox = nx;
				oy = ny;
			}
		surface_reset_target();
		
		return preview_surface;
	}
	
	////- Get
	
	static getChannel = function() { return mono? 1 : channels; }
	static getData    = function() { return mono? soundMono : sound; }
	
	////- Audio
	
	static generateAudio = function() {
		if(preview_sound != undefined) {
			audio_free_buffer_sound(preview_sound);
			buffer_delete_safe(preview_sound_buffer);
		}
		
		preview_sound_buffer = buffer_create(packet * 2, buffer_fixed, 1);
		buffer_seek(preview_sound_buffer, buffer_seek_start, 0);
		
		var val_to_write = 1, i = 0;
		var bf_type  = buffer_s16;
		var bf_limit = 32_768;
		
		repeat(packet) buffer_write(preview_sound_buffer, bf_type, round(sound[0][i++] / 2 * bf_limit));
		preview_audio = audio_create_buffer_sound(preview_sound_buffer, bf_type, sample, 0, packet * 2, audio_mono);
	}
	
	////- Action
	
	static toString = function() { return $"\{duration:{duration}, channels:{channels}\}"; }
}