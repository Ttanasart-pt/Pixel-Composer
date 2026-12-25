#region global
	global.VERLET_MESH_JUNC = {
		icon:  function() /*=>*/ {return THEME.node_junction_verlet},
		color: function() /*=>*/ {return COLORS.node_blend_verlet},
	}
	
#endregion

function Node_VerletSim_Inline(_x, _y, _group = noone) : Node_Collection_Inline(_x, _y, _group) constructor {
	name  = "VerletSim";
	color = COLORS.node_blend_verlet;
	icon  = THEME.verletSim;
	is_simulation = true;
	
	////- =Domain
	newInput( 2, nodeValue_Dimension());
	newInput( 3, nodeValue_Toggle( "Wall", 0b0000, [ "T", "B", "L", "R" ] ));
	
	////- =Animation
	newInput( 4, nodeValue_Bool(  "Animated",       true ));
	newInput( 5, nodeValue_Float( "Pre-Render",        0 ));
	
	////- =Simulation
	newInput( 0, nodeValue_Int(  "Substep",   8     ));
	newInput( 1, nodeValue_Vec2( "Gravity",  [0,.5] ));
	// 6
	
	newOutput( 0, nodeValue_Output("Mesh", VALUE_TYPE.mesh, noone)).setCustomData(global.VERLET_MESH_JUNC);
	
	input_display_list = [ 
		[ "Domain",     false ],  2,  3, 
		[ "Animation",  false ],  5, 
		[ "Simulation", false ],  0,  1, 
	];
	
	////- Node
	
	verlet_substep   = 8;
	verlet_gravity   = [0,0];
	verlet_dimension = [1,1];
	verlet_wall      = 0b0000;
	colliders        = [];
	
	if(NODE_NEW_MANUAL) {
		var _mesh   = nodeBuild(Node_VerletSim_Mesh_Grid, x,       y, self);
		var _render = nodeBuild(Node_VerletSim_Render,    x + 160, y, self);
		
		_render.inputs[0].setFrom(_mesh.outputs[0]);
		
		addNode(_mesh);
		addNode(_render);
	}
	
	static getDimension = function() /*=>*/ {return verlet_dimension};
	
	////- Verlet
	
	function verletPropagate(_mesh, _substep, _inv = false) {
		var _points = _mesh.points;
		
		var grav_x = verlet_gravity[0] / _substep / 10;
		var grav_y = verlet_gravity[1] / _substep / 10;
	 	var amo = array_length(_points);
	 	var i = _inv? amo - 1 : 0;
	 	var s = _inv? -1 : 1;
	 	
		repeat(amo) {
			var p = _points[i]; i += s;
			if(!is(p, __verlet_vec2) || p.rest || p.pin) continue;
			
			var _vx = p.x - p.px;
			var _vy = p.y - p.py;
			
			p.ppx = p.px;
			p.ppy = p.py;
			
			p.px = p.x;
			p.py = p.y;
			
			_vx += grav_x;
			_vy += grav_y;
			
			p.x += _vx;
			p.y += _vy;
			
			p.x = lerp(p.px, p.x, 1 - power(p.drag, 4));
			p.y = lerp(p.py, p.y, 1 - power(p.drag, 4));
		}
	}
	
	function verletCollide(_mesh, _substep, _inv = false) {
		var _points = _mesh.points;
	 	var amo = array_length(_points), i = 0;
	 	
	 	var vw = verlet_dimension[0];
	 	var vh = verlet_dimension[1];
	 	
	 	if(verlet_wall & 0b0001) repeat(amo) { // T
			var p = _points[i++];
			if(!is(p, __verlet_vec2) || p.rest) continue;
			if(p.y < 0) {
				p.rest = true;
				p.y = 0;
			}
	 	}
	 	
	 	if(verlet_wall & 0b0010) repeat(amo) { // B
			var p = _points[i++];
			if(!is(p, __verlet_vec2) || p.rest) continue;
			if(p.y > vh) {
				p.rest = true;
				p.y = vh;
			}
	 	}
	 	
	 	if(verlet_wall & 0b0100) repeat(amo) { // L
			var p = _points[i++];
			if(!is(p, __verlet_vec2) || p.rest) continue;
			if(p.x < 0) {
				p.rest = true;
				p.x = 0;
			}
	 	}
	 	
	 	if(verlet_wall & 0b1000) repeat(amo) { // R
			var p = _points[i++];
			if(!is(p, __verlet_vec2) || p.rest) continue;
			if(p.x > vw) {
				p.rest = true;
				p.x = vw;
			}
	 	}
	 	
	 	for( var i = 0, n = array_length(colliders); i < n; i++ ) {
	 		var _col  = colliders[i];
	 		var shape = _col.shape;
	 		var area  = _col.area;
	 		
	 		switch(shape) {
	 			case 0 : // rectangle
					var x0 = area[0] - area[2];
					var y0 = area[1] - area[3];
					var x1 = area[0] + area[2];
					var y1 = area[1] + area[3];
	 				
	 				repeat(amo) {
						var p = _points[i++];
						if(!is(p, __verlet_vec2) || p.rest) continue;
						
						if(point_in_rectangle(p.x, p.y, x0, y0, x1, y1)) {
							p.x = p.ppx;
							p.y = p.ppy;
						}
	 				}
	 				break;
	 			
	 			case 1 : // ellipse
	 				var cx = area[0];
	 				var cy = area[1];
	 				var cw = area[2];
	 				var ch = area[3];
	 				
	 				repeat(amo) {
						var p = _points[i++];
						if(!is(p, __verlet_vec2) || p.rest) continue;
						
						if(point_in_ellipse(p.x, p.y, cx, cy, cw, ch)) {
							p.x = p.ppx;
							p.y = p.ppy;
						}
	 				}
	 				break;
	 				
	 			
	 		}
	 	}
	}
	
	function verletConstrainEdge(_mesh, _substep, _inv = false) {
		var _edges  = _mesh.vedges;
		var amo = array_length(_edges);
	 	var i = _inv? amo - 1 : 0;
	 	var s = _inv? -1 : 1;
	 	
		repeat(amo) {
			var e = _edges[i]; i += s;
			if(!e.active) continue;
			
			var p0 = e.p0;
			var p1 = e.p1;
			
			if(!p0.active || !p1.active) {
				e.active = false;
				continue;
			}
			
			if((p0.pin || p0.rest) && (p1.pin || p1.rest)) {
				p0.x = p0.px; p0.y = p0.py;
				p1.x = p1.px; p1.y = p1.py;
				continue;
			}
			
			var odist = e.distance;
			var ndist = point_distance(p0.x, p0.y, p1.x, p1.y);
			var sdist = lerp(odist, ndist, e.k);
			var dirr  = point_direction(p0.x, p0.y, p1.x, p1.y);
			e.direction += angle_difference(dirr, e.direction) * (1 - e.angularDrag);
			
			if(p0.pin || p0.rest) {
				p0.x = p0.px; 
				p0.y = p0.py;

				p1.x = p0.x + lengthdir_x(sdist, e.direction);
				p1.y = p0.y + lengthdir_y(sdist, e.direction);
				
			} else if(p1.pin || p1.rest) {
				p0.x = p1.x - lengthdir_x(sdist, e.direction);
				p0.y = p1.y - lengthdir_y(sdist, e.direction);
				
				p1.x = p1.px; 
				p1.y = p1.py;
				
			} else {
				var cx = (p0.x + p1.x) / 2;
				var cy = (p0.y + p1.y) / 2;
				
				p0.x = cx - lengthdir_x(sdist / 2, e.direction);
				p0.y = cy - lengthdir_y(sdist / 2, e.direction);
				
				p1.x = cx + lengthdir_x(sdist / 2, e.direction);
				p1.y = cy + lengthdir_y(sdist / 2, e.direction);
				
			}
		}
	}
	
	function verletStep(_mesh, _substep = verlet_substep) {
		var inv = false;
		
		repeat(_substep) {
			verletPropagate(     _mesh, _substep, inv );
			verletCollide(       _mesh, _substep, inv );
			verletConstrainEdge( _mesh, _substep, inv );
			verletCollide(       _mesh, _substep, inv );
			inv = !inv;
		}
		
	}
	
	////- Nodes
	
	topoList = [];
	prerendering = false;
	
	static preRender = function(_frames = 0) {
		topoList     = NodeListSort(nodes, project);
		prerendering = true;
		
		var _frame = 0;
		repeat(_frames) {
			for( var i = 0, n = array_length(topoList); i < n; i++ ) {
				var node = topoList[i];
				if(!node[$ "verlet_updater"] || !node.active) continue;
				node.doUpdate(_frame);
			}
			
			_frame++;
		}
		
		prerendering = false;
	}
	
	static update = function() {
		#region data
			verlet_dimension = inputs[ 2].getValue();
			verlet_wall      = inputs[ 3].getValue();
			
			var _anim        = inputs[ 4].getValue();
			var _presim      = inputs[ 5].getValue();
			
			verlet_substep   = inputs[ 0].getValue();
			verlet_gravity   = inputs[ 1].getValue();
		#endregion
		
		is_simulation   = _anim;
		update_on_frame = _anim;
		colliders       = [];
		
		for( var i = 0, n = array_length(nodes); i < n; i++ )
			if(nodes[i][$ "verlet_updater"]) nodes[i].update_on_frame = _anim;
			
		if(IS_FIRST_FRAME && _presim > 0)
			preRender(_presim);
	}
	
}

