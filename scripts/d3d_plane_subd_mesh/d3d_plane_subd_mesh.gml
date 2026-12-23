function __3dPlane_Sub(_normal = 0, _two_side = false) : __3dObject() constructor {
	VF = global.VF_POS_NORM_TEX_COL;
	render_type = pr_trianglelist;
	
	subdivision = [1,1]
	normal   = _normal;
	two_side = _two_side;
	
	static initModel = function() {
		object_counts = 1 + two_side;
		
		var nx = 0, ny = 0, nz = 0;
		var vx = 0, vy = 0, vz = 0;
		
		var subw = subdivision[0];
		var subh = subdivision[1];
		
		switch(normal) {
			case 0 : 
				nx = 1; ny = 0; nz = 0;
				vx = 0; vy = 1; vz = 1;
				break;
			
			case 1 : 
				nx = 0; ny = 1; nz = 0;
				vx = 1; vy = 0; vz = 1;
				break;
			
			case 2 : 
				nx = 0; ny = 0; nz = 1;
				vx = 1; vy = 1; vz = 0;
				break;
				
		}
		
		var _vt = array_create(subw * subh * 6);
		var _ed = array_create(subw * subh * 4);
		
		var vx0, vy0, vz0;
		var vx1, vy1, vz1;
		var vx2, vy2, vz2;
		var vx3, vy3, vz3;

		for( var _y = 0; _y < subh; _y++ ) 
		for( var _x = 0; _x < subw; _x++ ) {
			var u0 = (_x+0) / subw;
			var u1 = (_x+1) / subw;
			
			var v0 = (_y+0) / subh;
			var v1 = (_y+1) / subh;
				
			var a0 = lerp(-.5, .5, u0);
			var b0 = lerp(-.5, .5, v0);
			
			var a1 = lerp(-.5, .5, u1);
			var b1 = lerp(-.5, .5, v1);
			
			switch(normal) {
				case 0 : 
					vx0 = vx; vy0 = a0 * vy; vz0 = b0 * vz;
					vx1 = vx; vy1 = a1 * vy; vz1 = b0 * vz;
					vx2 = vx; vy2 = a0 * vy; vz2 = b1 * vz;
					vx3 = vx; vy3 = a1 * vy; vz3 = b1 * vz;
					break;
				
				case 1 : 
					vx0 = a0 * vx; vy0 = vy; vz0 = b0 * vz;
					vx1 = a1 * vx; vy1 = vy; vz1 = b0 * vz;
					vx2 = a0 * vx; vy2 = vy; vz2 = b1 * vz;
					vx3 = a1 * vx; vy3 = vy; vz3 = b1 * vz;
					break;
				
				case 2 : 
					vx0 = a0 * vx; vy0 = b0 * vy; vz0 = vz;
					vx1 = a1 * vx; vy1 = b0 * vy; vz1 = vz;
					vx2 = a0 * vx; vy2 = b1 * vy; vz2 = vz;
					vx3 = a1 * vx; vy3 = b1 * vy; vz3 = vz;
					break;
					
			}
			
			var vi = (_y * subw + _x) * 6;
			_vt[vi++] = new __vertex(vx0, vy0, vz0).setNormal(nx, ny, nz).setUV(u0, v1);
			_vt[vi++] = new __vertex(vx2, vy2, vz2).setNormal(nx, ny, nz).setUV(u1, v1);
			_vt[vi++] = new __vertex(vx1, vy1, vz1).setNormal(nx, ny, nz).setUV(u1, v0);
			
			_vt[vi++] = new __vertex(vx1, vy1, vz1).setNormal(nx, ny, nz).setUV(u0, v1);
			_vt[vi++] = new __vertex(vx2, vy2, vz2).setNormal(nx, ny, nz).setUV(u0, v0);
			_vt[vi++] = new __vertex(vx3, vy3, vz3).setNormal(nx, ny, nz).setUV(u1, v0);
			
			var ei = (_y * subw + _x) * 4;
			_ed[ei++] = new __3dObject_Edge([vx0, vy0, vz0], [vx1, vy1, vz1]);
			_ed[ei++] = new __3dObject_Edge([vx1, vy1, vz1], [vx2, vy2, vz2]);
			_ed[ei++] = new __3dObject_Edge([vx2, vy2, vz2], [vx3, vy3, vz3]);
			_ed[ei++] = new __3dObject_Edge([vx3, vy3, vz3], [vx0, vy0, vz0]);
		}
		
		vertex = [_vt];
		if(two_side) {
			var _vamo = array_length(_vt);
			vertex[1] = array_create(_vamo);
			
			for( var i = 0; i < _vamo; i++ ) {
				var _v0 = _vt[_vamo - 1 - i];
				vertex[1][i] = new __vertex(_v0.x, _v0.y, _v0.z).setNormal(-_v0.nx, -_v0.ny, -_v0.nz).setUV(_v0.u, _v0.v);
			}
		}
		
		setEdgeData([_ed]);
		VB = build();
	} initModel();
	
	onParameterUpdate = initModel;
}