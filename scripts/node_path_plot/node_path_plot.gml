function Node_Path_Plot(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name   = "Plot Path";
	length = 0;
	setDimension(96, 48);
	setDrawIcon();
	
	eq_type_car = [ "x function", "y function", "parametric" ];
	eq_type_pol = [ "r function", "O function", "parametric" ];
	
	////- =Variable
	newInput( 5, nodeValue_Vec2( "Origin",       [ PROJ_SURF_W / 2, PROJ_SURF_H / 2 ] )).setHotkey("G");
	newInput( 7, nodeValue_Vec2( "Input Range",  [ 1, 1 ] ));
	newInput( 8, nodeValue_Vec2( "Input Shift",  [ 0, 0 ] ));
	newInput( 0, nodeValue_Vec2( "Output Scale", [ 8, 8 ] ));
	
	////- =Equation
	newInput( 1, nodeValue_EScroll( "Coordinate", 0, [ 
		new scrollItem("Cartesian", s_node_axis_type, 0), 
	    new scrollItem("Polar",     s_node_axis_type, 1) 
    ]));
    
	newInput( 2, nodeValue_EScroll(  "Equation Type", 0, eq_type_car ));
	newInput( 3, nodeValue_Text(     "0 Function" ));
	newInput( 4, nodeValue_Text(     "1 Function" ));
	newInput( 6, nodeValue_SliRange( "Range", [0,1], { range: [ -1, 1, 0.01 ] }));
	
	////- =Weight
	newInput( 9, nodeValue_Bool( "Use Weight", false ));
	newInput(10, nodeValue_Text( "w(x)"              ));
	
	////- =3D
	newInput(12, nodeValue_Bool( "3D", false         ));
	newInput(11, nodeValue_Text( "z(x)"              ));
	
	newOutput(0, nodeValue_Output("Path", VALUE_TYPE.pathnode, noone ));
	
	input_display_list = [
		[ "Variable",  false     ],  5,  7,  8,  0, 
		[ "Equation",  false     ],  1,  2,  3,  4,  6, 
		[ "Weight",    false,  9 ], 10, 
		[ "3D",        false, 12 ], 11, 
	];
	
	////- Draw
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
		drawOverlayInput(inputs[ 5].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
		drawOverlayInput(outputs[0].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
		return w_hovering;
	}
	
	////- Path
	
	function _pathPlot(_node) : Path(_node) constructor {
		origin    = [0,0];
		range_in  = [0,0];
		shift     = [0,0];
		scale     = [0,0];
		
		coord     = 0;
		equat     = 0;
		range_out = [0,0];
		is_d3d    = false;
		
		useweig   = false;
		
		fn0 = undefined;
		fn1 = undefined;
		fn2 = undefined;
		fnw = undefined;
		
		_a = new PathPoint();
		_param = { x:0, y:0, t:0, r:0, O:0 };
		
		previewPoints = [];
		
		static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) { 
			var ox, oy, nx, ny;
			
			draw_set_color(COLORS._main_icon);
			for( var i = 0, n = array_length(previewPoints); i < n; i++ ) {
				nx = _x + previewPoints[i][0] * _s;
				ny = _y + previewPoints[i][1] * _s;
				
				if(i) draw_line(ox, oy, nx, ny);
				
				ox = nx;
				oy = ny;
			}
		}
		
		static getLineCount		= function() /*=>*/ {return 1};
		static getSegmentCount	= function() /*=>*/ {return 1};
		static getLength		= function() /*=>*/ {return length};
		static getAccuLength	= function() /*=>*/ {return [ length ]};
		static getBoundary		= function() /*=>*/ {return boundary};
		
		static getPointRatio = function(_rat, ind = 0, out = undefined) {
			if(!is(out, PathPoint)) out = new PathPoint(); else out.reset();
			
			_rat = range_out[0] + (_rat * (range_out[1] - range_out[0]));
			
			switch(coord) {
				case 0 :
					switch(equat) {
						case 0 : 
							_param.x = _rat * range_in[0] + shift[0];
							
							out.x = _rat * range_in[0] + shift[0];
							out.y = fn0.eval(_param);
							
							if(useweig) {
								_param.x = _rat;
								out.w = fnw.eval(_param);
							}
							break;
							
						case 1 : 
							_param.y = _rat * range_in[1] + shift[1];
							
							out.x = fn0.eval(_param);
							out.y = _rat * range_in[1] + shift[1];
							
							if(useweig) {
								_param.y = _rat;
								out.w = fnw.eval(_param);
							}
							break;
							
						case 2 : 
							_param.t = _rat * range_in[0] + shift[0];
							out.x = fn0.eval(_param);
							
							_param.t = _rat * range_in[1] + shift[1];
							out.y = fn1.eval(_param);
							
							if(is_d3d) {
								_param.t = _rat;
								out.z = fn2.eval(_param);
							}
							
							if(useweig) {
								_param.t = _rat;
								out.w = fnw.eval(_param);
							}
							break;
					}
					break;
					
				case 1 :
					var _ax = 0, _ay = 0;
					
					switch(equat) {
						case 0 : 
							_param.r = _rat * range_in[0] + shift[0];
							
							_ax = _rat * range_in[0] + shift[0];
							_ay = fn0.eval(_param);
							
							if(useweig) {
								_param.r = _rat;
								out.w = fnw.eval(_param);
							}
							break;
							
						case 1 : 
							_param.O = _rat * range_in[1] + shift[1];
							
							_ax = fn0.eval(_param);
							_ay = _rat * range_in[1] + shift[1];
							
							if(useweig) {
								_param.O = _rat;
								out.w = fnw.eval(_param);
							}
							break;
							
						case 2 : 
							_param.t = _rat * range_in[0] + shift[0];
							_ax = fn0.eval(_param);
							
							_param.t = _rat * range_in[1] + shift[1];
							_ay = fn1.eval(_param);
							
							if(is_d3d) {
								_param.t = _rat;
								out.z = fn2.eval(_param);
							}
							
							if(useweig) {
								_param.t = _rat;
								out.w = fnw.eval(_param);
							}
							break;
					}
					
					out.x =  cos(_ay) * _ax;
					out.y = -sin(_ay) * _ax;
					break;
			}
			
			out.x =  out.x * scale[0] + origin[0];
			out.y = -out.y * scale[1] + origin[1];
			
			return out;
		}
		
		static getPointDistance = function(_dist, ind = 0, out = undefined) { return getPointRatio(_dist / getLength(ind), ind, out); }
		
		static updateFn = function() {
			previewPoints = [];
			boundary = new BoundingBox(0,0,1,1);
			length   = 0;
			
			var sample = 64;
			var op, np;
			
			for( var i = 0; i <= sample; i++ ) {
				np = getPointRatio(i / sample);
				previewPoints[i] = [np.x, np.y];
				boundary.addPoint(np.x, np.y);
				if(i) length += point_distance(op.x, op.y, np.x, np.y);
				
				op = np;
			}
		}
		
	}
	
	////- Update
	
	static update = function() { 
		#region data
			var _orig = getInputData( 5);
			var _iran = getInputData( 7);
			var _shf  = getInputData( 8);
			var _sca  = getInputData( 0);
			
			var _cord = getInputData( 1);
			var _eqa  = getInputData( 2);
			var _eq0  = getInputData( 3);
			var _eq1  = getInputData( 4);
			var _oran = getInputData( 6);
			
			var _usew = getInputData( 9);
			var _wgfn = getInputData(10);
			
			var _eq2  = getInputData(11);
			var _d3d  = getInputData(12);
		
			inputs[ 2].getEditWidget().data_list = _cord? eq_type_pol : eq_type_car;
			inputs[ 4].setVisible(_eqa == 2);
			
			switch(_cord) {
				case 0 :
					switch(_eqa) {
						case 0 : 
							inputs[ 3].name = "f(x) = ";
							inputs[ 6].name = "x range";
							inputs[10].name = "w(x) = ";
							break;
							
						case 1 : 
							inputs[ 3].name = "f(y) = ";
							inputs[ 6].name = "y range";
							inputs[10].name = "w(y) = ";
							break;
							
						case 2 : 
							inputs[ 3].name = "x(t) = ";
							inputs[ 4].name = "y(t) = ";
							inputs[ 6].name = "t range";
							inputs[10].name = "w(t) = ";
							break;
					}
					break;
					
				case 1 :
					switch(_eqa) {
						case 0 : 
							inputs[ 3].name = "f(r) = ";
							inputs[ 6].name = "r range";
							inputs[10].name = "w(r) = ";
							break;
							
						case 1 : 
							inputs[ 3].name = "f(O) = ";
							inputs[ 6].name = "O range";
							inputs[10].name = "w(O) = ";
							break;
							
						case 2 : 
							inputs[ 3].name = "r(t) = ";
							inputs[ 4].name = "O(t) = ";
							inputs[ 6].name = "t range";
							inputs[10].name = "w(t) = ";
							break;
					}
					break;
			}
		#endregion
		
		var _outPath = outputs[0].getValue();
		if(!is(_outPath, _pathPlot))
			_outPath = new _pathPlot();
		
		_outPath.origin    = _orig;
		_outPath.range_in  = _iran;
		_outPath.shift     = _shf;
		_outPath.scale     = _sca;
		
		_outPath.coord     = _cord;
		_outPath.equat     = _eqa;
		_outPath.range_out = _oran;
		
		_outPath.useweig   = _usew;
		_outPath.is_d3d    = _d3d;
		
		_outPath.fn0 = evaluateFunctionList(_eq0);
		_outPath.fn1 = evaluateFunctionList(_eq1);
		_outPath.fn2 = evaluateFunctionList(_eq2);
		_outPath.fnw = evaluateFunctionList(_wgfn);
		
		_outPath.updateFn();
		outputs[0].setValue(_outPath);
		
	}
	
}