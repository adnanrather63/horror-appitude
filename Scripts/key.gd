extends Area3D

@export var key_id: String = "door_1"

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player"):
				if "keys" in body:
						body.keys.append(key_id)
				queue_free()
