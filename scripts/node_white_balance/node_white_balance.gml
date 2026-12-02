function Node_White_Balance(_x, _y, _group = noone) : Node_Shader_Processor(_x, _y, _group) constructor {
	name   = "White Balance";
	shader = sh_white_balance;
	
	var i = shader_index;
	
	////- =White Point
	newInput(i+2, nodeValue_Bool(  "Use White Point", false )).setShaderProp("useWhite");
	newInput(i+3, nodeValue_Color( "White Point",  ca_white )).setShaderProp("whitePoint");
	
	////- =Color Temperature
	newInput(i+4, nodeValue_Bool(  "Use Temp",       false )).setShaderProp("useTemp");
	newInput(i+0, nodeValue_Float( "Base Temp (K)",   2700 )).setShaderProp("tempBase");
	newInput(i+1, nodeValue_Float( "Target Temp (K)", 2700 )).setShaderProp("tempTarg");
	// i+5
	
	array_append(input_display_list, [ 
		[ "White Point",       false, i+2 ], i+3, 
		[ "Color Temperature", false, i+4 ], i+0, i+1, 
	]);
	
	attribute_surface_depth();
}