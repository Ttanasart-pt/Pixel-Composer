if(!active) return;

var _port  = async_load[? "port"];
if(port != _port) exit;

var type = async_load[? "type"];
var cip  = async_load[? "ip"];
var sock = async_load[? "socket"];

switch(type) {
	case network_type_connect :    
		log($"Remote terminal connected {cip}",    noone, self); 
		array_push(connected_sockets, sock);
		connected_device++; 
		break;
		
	case network_type_disconnect : 
		log($"Remote terminal disconnected {cip}", noone, self); 
		array_remove(connected_sockets, sock);
		connected_device--; 
		break;
		
	case network_type_non_blocking_connect :
	case network_type_data :
		var _buffer = async_load[? "buffer"];
		var _sock   = async_load[? "id"];
		var data    = buffer_get_string(_buffer);
		
		submitCommand(data, _sock);
		break;
}