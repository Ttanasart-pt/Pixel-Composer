function Node_Gabor_Noise(_x, _y, _group = noone) : Node_Shader_Generator(_x, _y, _group) constructor {
	name   = "Gabor Noise";
	shader = sh_noise_gabor;
	
	newInput( 3, nodeValue_Seed()).setShaderProp("seed");
	
	newInput(14, nodeValue_Surface( "UV Map"     ));
	newInput(15, nodeValue_Slider(  "UV Mix", 1  ));
	newInput(13, nodeValue_Surface( "Mask"       ));
	
	////- =Noise
	newInput(20, nodeValue_EScroll(  "Pattern",     0, [ "Linear", "Circular" ] )).setShaderProp("pattern");
	newInput( 4, nodeValue_Slider(   "Density",     2, [ 0, 4, 0.01 ] )).setShaderProp("alignment").setMappable(9).setPieMenu();
	newInput( 7, nodeValue_Rotation( "Phase",       0                 )).setShaderProp("rotation").setMappable(11).setPieMenu();
	newInput( 5, nodeValue_Slider(   "Sharpness",   4, [ 0, 5, 0.01 ] )).setShaderProp("sharpness").setMappable(10);
	newInput( 6, nodeValue_Vec2(     "Augment",    [11,31]            )).setShaderProp("augment");
	
	////- =/Randomness
	newInput(18, nodeValue_Slider(   "Cell Random", 1                 )).setShaderProp("randomCell");
	newInput(19, nodeValue_Slider(   "Patt Random", 1                 )).setShaderProp("randomAng");
	
	////- =Transform
	newInput( 1, nodeValue_Vec2(     "Position",  [0,0] )).setHotkey("G").setShaderProp("pPosition").setUnitSimple().setPieMenu();
	newInput(12, nodeValue_Rotation( "Rotation",   0    )).setHotkey("R").setShaderProp("trRotation").setPieMenu();
	newInput( 2, nodeValue_Vec2(     "Scale",     [4,4] )).setHotkey("S").setShaderProp("pScale").setMappable(8).setPieMenu();
	
	////- =Rendering
	newInput(16, nodeValue_SliRange( "Level In",   [0,1] )).setShaderProp("levelIn");
	newInput(17, nodeValue_SliRange( "Level Out",  [0,1] )).setShaderProp("levelOut");
	// 21
	
	input_display_list = [ 3, 
		[ "Output",           true ],  0, 14, 15, 13, 
		[ "Noise",           false ], 20,  4,  9,  7, 11,  5, 10,  6, 
			[ "/Randomness", false ], 18, 19, 
			
		[ "Transform",       false ],  1, 12,  2,  8, 
		[ "Rendering",       false ], 16, 17, 
	];
	
	////- Node
	
	static drawOverlay = function(hover, active, _x, _y, _s, _mx, _my, _params) {
		var _pos = getInputSingle(1);
		var  px  = _x + _pos[0] * _s;
		var  py  = _y + _pos[1] * _s;
		
		drawOverlayInput(inputs[ 1].drawOverlay(w_hoverable, active, _x, _y, _s, _mx, _my));
		drawOverlayInput(inputs[12].drawOverlay(w_hoverable, active, px, py, _s, _mx, _my));
		drawOverlayInput(inputs[ 2].drawOverlay(w_hoverable, active, px, py, _s, _mx, _my));
		
		return w_hovering;
	}
	
}