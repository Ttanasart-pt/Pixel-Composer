function __3dGizmoLineDashed(from, to, dash = 0.1, color = c_white, alpha = 1) : __3dGizmo() constructor {
	vbuff = vertex_create_buffer();
	
	static setPoint = function(f, t) {
		vertex_delete_buffer(vbuff);
		vbuff = vertex_create_buffer();
		
		vertex_begin(vbuff, VF);
		vertex_position_3d(vbuff, f.x, f.y, f.z); vertex_color(vbuff, c_white, 1);
		vertex_position_3d(vbuff, t.x, t.y, t.z); vertex_color(vbuff, c_white, 1);
		vertex_end(vbuff);
		
		VB = [vbuff];
	}
	
	setPoint(from, to);
}