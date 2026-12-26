function Node_Spectrogram(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Audio to Spectrogram";
	dimension_index = 1;
	
	////- =Audio
	newInput( 0, nodeValue_AudioBit( "Audio" )).setRequired();
	
	////- =Output
	newInput( 1, nodeValue_Dimension());
	
	////- =Rendering
	
	// 2
	
	newOutput(0, nodeValue_Output("Surface Out", VALUE_TYPE.surface, noone));
	
	input_display_list = [ 
		[ "Audio",     false ],  0, 
		[ "Output",    false ],  1, 
		[ "Rendering", false ],  
	];
	
	////- Nodes
	
	static processData = function(_outSurf, _data, _array_index = 0) { 
		#region data
			var _audio = _data[ 0];
			
			var _dim   = _data[ 1];
		#endregion
		
		// 
		
		return _outSurf; 
	}
}