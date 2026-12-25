function Node_Noise_Gaussian(_x, _y, _group = noone) : Node_Shader_Generator(_x, _y, _group) constructor {
	name   = "Gaussian Noise";
	shader = sh_noise_gaussian;
	
	newInput( 1, nodeValue_Seed()).setShaderProp("seed");
	
	////- =Noise
	newInput( 2, nodeValue_Vec2(    "Position", [0,0] )).setShaderProp("position").useUnit();
	newInput( 3, nodeValue_Rotation("Rotation",  0    )).setShaderProp("rotation");
	newInput( 4, nodeValue_Vec2(    "Scale",    [1,1] )).setShaderProp("scale");
	
	newInput( 6, nodeValue_Slider(  "Mean",      .5   )).setShaderProp("mean");
	newInput( 7, nodeValue_Slider(  "Varience",  .5   )).setShaderProp("varience");
	
	////- =Conversion
	newInput( 8, nodeValue_Bool(    "Use Conversion", false )).setShaderProp("convertMode");
	newInput( 9, nodeValue_Surface( "Conv. Surf 1"          )).setShaderProp("convertSurface1");
	newInput(10, nodeValue_Surface( "Conv. Surf 2"          )).setShaderProp("convertSurface2");
	
	////- =Rendering
	newInput( 5, nodeValue_SliRange( "Level In",   [0,1] )).setShaderProp("levelIn");
	newInput(11, nodeValue_SliRange( "Level Out",  [0,1] )).setShaderProp("levelOut");
	// 12
	
	input_display_list = [ 1, 
		[ "Output",      true    ],  0,
		[ "Noise",      false    ],  2,  3,  4,  6,  7,  
		[ "Conversion", false, 8 ],  9, 10, 
		[ "Rendering",  false    ],  5, 11, 
	];
	
	////- Nodes
	
	attribute_surface_depth();
	
	static onProcessData = function(_outSurf, _data, _array_index) {
		
	}
	
}