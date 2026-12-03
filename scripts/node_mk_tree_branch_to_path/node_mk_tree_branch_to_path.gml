function Node_MK_Tree_Branch_To_Path(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name  = "Branch to Path";
	color = COLORS.node_blend_mktree;
	icon  = THEME.mkTree;
	update_on_frame = true;
	parameters.inline_draw_output = true;
	setDrawIcon();
	setDimension(96, 48);
	
	newInput( 0, nodeValue_Struct("Branch", noone)).setVisible(true, true).setCustomData(global.MKTREE_JUNC);
	
	newOutput(0, nodeValue_Output("Path", VALUE_TYPE.pathnode, noone));
	
	input_display_list = [ s_MKFX, 0, 
		// [ "Branches", false ], 
	];
	
	////- Nodes
	
	static getDimension = function() /*=>*/ {return is(inline_context, Node_MK_Tree_Inline)? inline_context.getDimension() : DEF_SURF};
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		var _resT = inputs[0].getValue();
		if(is_array(_resT)) 
		for( var i = 0, n = array_length(_resT); i < n; i++ ) {
			var _t = _resT[i];
			if(is(_t, __MK_Tree)) _t.drawOverlay(_x, _y, _s);
		}
	}
	
	static update = function() {
		if(!is(inline_context, Node_MK_Tree_Inline)) return;
		
		var _outPath = outputs[0].getValue();
		if(!is(_outPath, PathSegment))
			_outPath = new PathSegment(self);
		outputs[0].setValue(_outPath);
		
		var _tree = getInputData(0);
		var _ancs = [];
		
		if(!is_array(_tree)) return;
		
		for( var i = 0, n = array_length(_tree); i < n; i++ )
			_ancs[i]  = _tree[i].segments;
		
		_outPath.setSegment(_ancs);
		print(_outPath.boundary);
	}
	
}