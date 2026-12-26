extends Area3D

var player_in_range: Node3D = null

func _ready() -> void:
		add_to_group("fuel_can")
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if body.has_method("pick_up_item"):
				player_in_range = body
				if body.has_method("show_prompt"):
						body.show_prompt("Press E to collect")
						
func _on_body_exited(body: Node3D) -> void:
				if body == player_in_range:
						if body.has_method("hide_prompt"):
								body.hide_prompt()
						player_in_range = null
						
func _process(_delta: float) -> void:
		if player_in_range and Input.is_action_just_pressed("interact"):
				if player_in_range.pick_up_item(self):
						player_in_range = null
