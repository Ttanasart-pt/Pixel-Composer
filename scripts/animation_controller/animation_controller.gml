#region global
	enum ANIMATOR_END {
		loop,
		stop,
		pingpong,
	}
	
	#macro GLOBAL_IS_PLAYING        PROJECT.animator.is_playing
	#macro GLOBAL_IS_PROGRESS       PROJECT.animator.frame_progress
	#macro GLOBAL_IS_RENDERING      PROJECT.animator.is_rendering
	#macro GLOBAL_CURRENT_FRAME     PROJECT.animator.current_frame
	
	#macro GLOBAL_TOTAL_FRAMES      PROJECT.animator.frames_total
	#macro GLOBAL_FRAME_RANGE_START PROJECT.animator.frame_range_start
	#macro GLOBAL_FRAME_RANGE_END   PROJECT.animator.frame_range_end
	
	#macro GLOBAL_FIRST_FRAME       PROJECT.animator.getFirstFrame()
	#macro GLOBAL_LAST_FRAME        PROJECT.animator.getLastFrame()
	
	#macro GLOBAL_IS_FIRST_FRAME    PROJECT.animator.isFirstFrame()
	#macro GLOBAL_IS_LAST_FRAME     PROJECT.animator.isLastFrame()
	
	#macro NODE_IS_PLAYING          node.project.animator.is_playing
	#macro NODE_CURRENT_FRAME       node.project.animator.current_frame
	#macro NODE_TOTAL_FRAMES        node.project.animator.frames_total
	
	#macro IS_PLAYING               project.animator.is_playing
	#macro IS_FRAME_PROGRESS        project.animator.frame_progress
	#macro IS_RENDERING             project.animator.is_rendering
	#macro CURRENT_FRAME            project.animator.current_frame
	
	#macro TOTAL_FRAMES             project.animator.frames_total
	#macro FRAMERATE                project.animator.framerate
	
	#macro FIRST_FRAME              project.animator.getFirstFrame()
	#macro LAST_FRAME               project.animator.getLastFrame()
	
	#macro IS_FIRST_FRAME           project.animator.isFirstFrame()
	#macro IS_LAST_FRAME            project.animator.isLastFrame()
#endregion

function AnimationManager(_project = PROJECT) constructor {
	project       = _project;
	
	has_animation = false;
	is_animated   = false;
	
	frames_total  = PREFERENCES.project_animation_duration;
	current_frame = 0;
	real_frame    = 0;
	real_time     = 0;
	last_time     = 0;
	
	framerate		= PREFERENCES.project_animation_framerate;
	is_playing		= false;
	is_rendering	= false;
	frame_progress	= false;
	
	frame_range_start = undefined;
	frame_range_end   = undefined;
	
	play_speed      = 1;
	play_direction  = 1;
	is_simulating   = false;
	
	region_selecting = undefined;
	
	__debug_animator_counter = 0;
	
	playback  = ANIMATOR_END.loop;
	
	static isAnimated = function() /*=>*/ {return has_animation || is_animated};
	
	static setFrame = function(_frame, _round = true) {
		var _c        = current_frame;
		real_frame    = _frame;
		current_frame = _round? round(_frame) : _frame;
		
		frame_progress = _c != current_frame;
		
		if(frame_progress) {
			if(!IS_CMD) PANEL_ANIMATION.previous_move = current_frame - _c;
			last_time = 0;
			RenderAll();
		}
	}
	
	static getFirstFrame = function(r=true) /*=>*/ {
		if(r) {
			if(frame_range_start != undefined) return frame_range_start - 1;
			if(region_selecting  != undefined) return region_selecting.frameStart - 1;
		}
		
		return 0;
	}
	
	static getLastFrame  = function(r=true) /*=>*/ {
		if(r) {
			if(frame_range_end  != undefined) return frame_range_end - 1;
			if(region_selecting != undefined) return region_selecting.frameEnd - 1;
		}
		
		return frames_total - 1;
	}
	
	static firstFrame    = function(r=true) /*=>*/ {return setFrame(getFirstFrame(r))};
	static lastFrame     = function(r=true) /*=>*/ {return setFrame(getLastFrame(r))};
	
	static previousFrame = function() /*=>*/ {return setFrame( max(real_frame - 1, 0)                )};
	static nextFrame     = function() /*=>*/ {return setFrame( min(real_frame + 1, frames_total - 1) )}; 
	
	static isFirstFrame  = function() /*=>*/ {return current_frame == getFirstFrame()};
	static isLastFrame   = function() /*=>*/ {return current_frame == getLastFrame()};
	
	static animationStart = function() /*=>*/ {return array_foreach(PROJECT.allNodes, function(n,i) /*=>*/ {return n.onAnimationStart()})};
	
	static useRange = function() /*=>*/ {return frame_range_start != undefined && frame_range_end != undefined};
	
	////- Playback
	
	static toggle = function() {
		is_playing     = !is_playing;
		frame_progress = true;
		last_time      = 0;
		play_direction = 1;
	}
	
	static pause  = function() {
		is_playing     = false;
		frame_progress = true;
		last_time      = 0;
		play_direction = 1;
	}
	
	static play   = function() {
		// if(!isAnimated()) return;
		
		if(is_simulating)	setFrame(0);
		else				firstFrame();
		
		animationStart();
		is_playing     = true;
		frame_progress = true;
		last_time      = 0;
		real_time      = 0;
		play_direction = 1;
		
		RenderAll();
	}
	
	static render = function() {
		// if(!isAnimated()) return;
		
		if(is_simulating)	setFrame(0);
		else				firstFrame();
		
		is_playing     = true;
		is_rendering   = true;
		frame_progress = true;
		last_time      = 0;
		real_time      = 0;
		play_direction = 1;
		
		PROJECT.onRenderingStart();
	}
	
	static resume = function() {
		is_playing     = true;
		frame_progress = true;
		last_time      = 0;
		play_direction = 1;
	}
	
	static stop   = function() {
		firstFrame();
		
		is_playing     = false;
		last_time      = 0;
		play_direction = 1;
	}
	
	static step   = function() {
		if(frame_range_start || frame_range_end) {
			var fr0 = frame_range_start ?? 0;
			var fr1 = frame_range_end   ?? frames_total;
			
			if(fr0 == fr1) {
				frame_range_start = undefined;
				frame_range_end   = undefined;
				
			} else {
				frame_range_start = max(min(fr0, fr1), 0);
				frame_range_end   = min(max(fr0, fr1), frames_total);
			}
		}
		
		if(!is_playing) return;
		
		var _frTime = PREFERENCES.export_max_speed && is_rendering? 0 : 1 / framerate;
		last_time += DELTA_TIME * play_speed;
		real_time += delta_time * play_speed;
		
		if(last_time < _frTime) return;
		
		var dt = last_time - _frTime;
		setFrame(real_frame + play_direction);
		last_time = dt;
		
		var _lastFrame = getLastFrame();
		if(current_frame >= _lastFrame + 1) {
			
			if(playback == ANIMATOR_END.stop || is_rendering) {
				setFrame(max(0, _lastFrame));
				is_playing   = false;
				is_rendering = false;
				last_time    = 0;
				project.onRenderingEnd();
				
			} else if(playback == ANIMATOR_END.pingpong) {
				setFrame(max(0, _lastFrame - 1));
				play_direction = -1;
				
			} else {
				firstFrame();
				animationStart();
			}
			
		} else if(current_frame <= 0) {
			if(playback == ANIMATOR_END.pingpong) {
				setFrame(0);
				play_direction = 1;
			}
		}
	}
	
	////- Serialize
	
	static serialize = function() {
		var _map = {};
		
		_map.is_animated  = is_animated;
		_map.frames_total = frames_total;
		_map.framerate    = framerate;
		_map.playback     = playback;
		
		_map.frame_range_start  = frame_range_start;
		_map.frame_range_end    = frame_range_end;
		
		return _map;
	}

	static deserialize = function(_map) {
		is_animated  = _map[$ "is_animated"]  ?? is_animated;
		frames_total = _map[$ "frames_total"] ?? frames_total;
		framerate    = _map[$ "framerate"]    ?? framerate;
		playback     = _map[$ "playback"]     ?? playback;
		
		if(has(_map, "frame_range")) {
			frame_range_start  = _map.frame_range == noone? undefined : _map.frame_range[0];
			frame_range_end    = _map.frame_range == noone? undefined : _map.frame_range[1];
			
		} else if(has(_map, "frame_range_start")) {
			frame_range_start = _map.frame_range_start;
			frame_range_end   = _map.frame_range_end;
		}
	}

	////- Actions
	
	static play_pause   = function() /*=>*/ { 
		if(is_rendering) return; 
		if(frames_total <= 1) { 
			is_playing = false; 
			return; 
		} 
		
		if(is_playing) pause();
		else play();   
	}
		
	static resume_pause = function() /*=>*/ { 
		if(is_rendering) return; 
		if(frames_total <= 1) { 
			is_playing = false; 
			return; 
		} 
		
		if(is_playing) pause();
		else resume(); 
	}
		
}