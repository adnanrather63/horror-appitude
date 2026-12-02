extends StaticBody3D

func interact(player):
		if player.has_key and player.crystals_collected >= 5:
				print("YOU ESCAPED! VICTORY")
				get_tree().quit() # Or change scene to win screen
		else:
				print("Locked! Needs 5 crystals and the Main Key to open.")
