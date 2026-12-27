extends StaticBody3D

@export var open_height: float = 1.5 
@export var open_duration: float = 2.0 

@onready var interact_zone: Area3D = $InteractZone

var is_open: bool = false
var player_in_range: Node3D = null

func _ready() -> void:
		interact_zone.body_entered.connect(_on_interact_zone_body_entered)
		interact_zone.body_exited.connect(_on_interact_zone_body_exited)
		
func open_door() -> void:
		if is_open:
				return
		is_open = true
		
		if player_in_range and player_in_range.has_method("hide_prompt"):
				player_in_range.hide_prompt()
		player_in_range = null
		interact_zone.set_deferred("monitoring", false)
		
		var target_pos = position + Vector3(0, open_height, 0)
		var tween = create_tween()
		tween.tween_property(self, "position", target_pos, open_duration).set_trans(Tween.TRANS_SINE)
		
func _on_interact_zone_body_entered(body:Node3D) -> void:
		if is_open:
				return
		if body.has_method("show_prompt"):
				player_in_range = body
				body.show_prompt("START THE GENERATOR FIRST")
				
func _on_interact_zone_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				if not is_open and body.has_method("hide_prompt"):
						body.hide_prompt()
				player_in_range = null
