extends Area3D

var player_in_range: Node3D = null

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if "fuel_cans" in body:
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
				player_in_range.fuel_cans += 1
				if player_in_range.has_method("hide_prompt"):
						player_in_range.hide_prompt()
				print("Fuel cans collected: ", player_in_range.fuel_cans, "/3")
				queue_free()
