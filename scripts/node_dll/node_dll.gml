function Node_DLL(_x, _y, _group = noone) : Node(_x, _y, _group) constructor {
	name = "DLL";
	always_pad = true;
	setDimension(96, 48);
	
	newInput( 0, nodeValue_FPath( "DLL File" )).setDisplay(VALUE_DISPLAY.path_load, { filter: "Dynamic-link Library (.dll)|*.dll" }).setVisible(true, false);
	// 1
	
	attributes.size      =  0;
	attributes.functions = []; // { name, fn = undef, oType, params }
	
	paramTypes  = [ VALUE_TYPE.float, VALUE_TYPE.buffer ];
	outputTypes = [ VALUE_TYPE.float, VALUE_TYPE.text   ];
	
	dllEditor = new Inspector_Custom_Renderer(function(_x, _y, _w, _m, _hover, _focus) {
		var _h = ui(48);
		
		return _h;
	});
	
	input_display_list = [ 
		[ "DLL",       false ],  0, 
		[ "Functions", false ], dllEditor, 
	]
	
	////- Node
	
	curr_path = undefined;
	
	static refreshDLL = function() {
		for( var i = 0, n = array_length(attributes.functions); i < n; i++ ) {
			var _fns = attributes.functions[i];
			
			var fName = _fns.name;
			var fType = _fns.oType;
			var fPar  = _fns.params;
			var fn = undefined;
			
			switch(array_length(fPar)) {
				case  0 : fn = external_define(curr_path, fName, dll_cdecl, fType,  0); break;
				case  1 : fn = external_define(curr_path, fName, dll_cdecl, fType,  1, fPar[0]); break;
				case  2 : fn = external_define(curr_path, fName, dll_cdecl, fType,  2, fPar[0],fPar[1]); break;
				case  3 : fn = external_define(curr_path, fName, dll_cdecl, fType,  3, fPar[0],fPar[1],fPar[2]); break;
				case  4 : fn = external_define(curr_path, fName, dll_cdecl, fType,  4, fPar[0],fPar[1],fPar[2],fPar[3]); break;
				case  5 : fn = external_define(curr_path, fName, dll_cdecl, fType,  5, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4]); break;
				case  6 : fn = external_define(curr_path, fName, dll_cdecl, fType,  6, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5]); break;
				case  7 : fn = external_define(curr_path, fName, dll_cdecl, fType,  7, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6]); break;
				case  8 : fn = external_define(curr_path, fName, dll_cdecl, fType,  8, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7]); break;
				case  9 : fn = external_define(curr_path, fName, dll_cdecl, fType,  9, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8]); break;
				case 10 : fn = external_define(curr_path, fName, dll_cdecl, fType, 10, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9]); break;
				case 11 : fn = external_define(curr_path, fName, dll_cdecl, fType, 11, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9],fPar[10]); break;
				case 12 : fn = external_define(curr_path, fName, dll_cdecl, fType, 12, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9],fPar[10],fPar[11]); break;
				case 13 : fn = external_define(curr_path, fName, dll_cdecl, fType, 13, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9],fPar[10],fPar[11],fPar[12]); break;
				case 14 : fn = external_define(curr_path, fName, dll_cdecl, fType, 14, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9],fPar[10],fPar[11],fPar[12],fPar[13]); break;
				case 15 : fn = external_define(curr_path, fName, dll_cdecl, fType, 15, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9],fPar[10],fPar[11],fPar[12],fPar[13],fPar[14]); break;
				case 16 : fn = external_define(curr_path, fName, dll_cdecl, fType, 16, fPar[0],fPar[1],fPar[2],fPar[3],fPar[4],fPar[5],fPar[6],fPar[7],fPar[8],fPar[9],fPar[10],fPar[11],fPar[12],fPar[13],fPar[14],fPar[15]); break;
			}
			
			_fns.fn = fn;
		}
		
	}
	
	static update = function() { 
		var _path = getInputData(0);
		if(!file_exists_empty(_path)) return;
		
		if(curr_path != _path) {
			curr_path = _path;
			refreshDLL();
		}
	}
	
	static onDrawNode = function(xx, yy, _mx, _my, _s, _hover, _focus) {
		var bbox = draw_bbox;
		var _fn  = filename_name_only(curr_path);
		
		draw_set_text(f_sdf, fa_center, fa_center, COLORS._main_text);
		draw_text_bbox(bbox, _fn);
	}
}