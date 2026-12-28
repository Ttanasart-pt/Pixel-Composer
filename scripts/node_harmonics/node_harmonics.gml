function Node_Harmonics(_x, _y, _group = noone) : Node_Processor(_x, _y, _group) constructor {
	name = "Harmonics";
	always_pad = true;
	setDimension(96, 48);
	
	////- =Harmonics
	newInput( 0, nodeValue_Float( "Frequency", [] )).setArrayDepth(1);
	
	////- =Audio
	newInput( 1, nodeValue_Float( "Duration (s)", -1    ));
	newInput( 2, nodeValue_Float( "Sample Rate",  22400 ));
	// 3
	
	newOutput( 0, nodeValue_Output( "Raw Array",  VALUE_TYPE.float,    noone ));
	newOutput( 1, nodeValue_Output( "Audio Data", VALUE_TYPE.audioBit, noone ));
	
	input_display_list = [  
		[ "Harmonics", false ],  0, 
		[ "Audio",     false ],  1,  2, 
	];
	
	////- Node
	
	curr_typ = undefined;
	
	static processData = function(_outData, _data, _array_index) {
		#region data
			var freq = _data[ 0];
			
			var dura = _data[ 1];
			var bits = _data[ 2];
		#endregion
		
		if(!is(_outData[1], audioObject))
			_outData[1] = new audioObject();
		
		var pack = dura * bits;
		var _rawData = array_verify(_outData[0], pack);
		
		
		
		var _audData = _outData[1];
		_audData.mono       = true;
		_audData.sound      = [_rawData];
		_audData.soundMono  = _rawData;
		
		_audData.duration   = dura;
		_audData.packet     = pack;
		
		_audData.bit_depth  = 2;
		_audData.bit_sample = 16;
		_audData.bit_range  = power(2, _audData.bit_sample - 1);
		
		return _outData;
	}
	
}