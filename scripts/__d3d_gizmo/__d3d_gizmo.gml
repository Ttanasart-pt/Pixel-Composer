function __3dGizmo() : __3dObject() constructor {
	vertex = [];
	
	VF          = global.VF_POS_COL;
	render_type = pr_linelist;
	
	static submit    = function(_sc = noone, _sh = noone) { submitVertex(_sc, _sh); }
	static submitSel = function(_sc = noone, _sh = noone) { submitVertex(_sc, _sh); }
	
	static submitVertex = function(_sc = noone, _sh = noone, _selection = false) {
		shader_set(sh_d3d_wireframe);
		shader_set_c( "obj_color", ca_white );
		shader_set_c( "blend",     color    );
		
		transform.submitMatrix();
		matrix_set(matrix_world, matrix_stack_top());
		
		for( var i = 0, n = array_length(VB); i < n; i++ ) {
			if(VB[i] == noone) continue;
			var _matrix = array_safe_get_fast(VBM, i, undefined);
			if(is_array(_matrix)) { matrix_stack_push(_matrix); matrix_set(matrix_world, matrix_stack_top()); }
			vertex_submit(VB[i], render_type, -1);
			if(is_array(_matrix)) { matrix_stack_pop();         matrix_set(matrix_world, matrix_stack_top()); }
		}
		
		
		transform.clearMatrix();
		matrix_set(matrix_world, matrix_build_identity());
		
		shader_reset();
	}
}