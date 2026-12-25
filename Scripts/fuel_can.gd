extends Area3D

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		
func _on_body_entered(body: Node3D) -> void:
		if "fuel_cans" in body:
				body.fuel_cans += 1
				print("Fuel cans collected: ", body.fuel_cans, "/3")
				queue_free()
