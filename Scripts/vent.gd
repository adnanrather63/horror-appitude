extends StaticBody3D

@export var key_scene: PackedScene # Drag Key pickup scene here in inspector

func interact(player):
		if player.has_screwdriver:
				print("Vent opened!")
				# Spawn Key item inside?at vent location
				if key_scene:
						var key_instance = key_scene.instantiate()
						get_parent().add_child(key_instance)
						key_instance.global_position = global_position
				queue_free() # Remove vent cover
				else:
				print("It's locked tight. I need a screwdriver.")
