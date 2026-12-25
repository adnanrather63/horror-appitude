extends StaticBody3D

 @export var open_height: float = 3.5 
@export var open_duration: float = 2.0 

var is_open: bool = false

func open_door() -> void:
		if is_open:
				return
		is_open = true 
		
		var target_pos = position + Vector3(0, open_height, 0)
		var tween = create_tween()
		tween.tween_property(self, "position", target_pos, open_duration).set_trans(Tween.TRANS_SINE)
