extends Area3D

enum ItemType { CRYSTALS, SCREWDRUVER, KEY }
@export var item_type: ItemType = ItemType.CRYSTALS

func interact(player):
		if item_type == ItemType.CRYSTALS:
				player.crystals_clleceted += 1
				print("Crystals collected: ", player.crystals_colleceted, "/5")
		elif item_type == ItemType.SCREWDRUVER:
				player.has_screwdriver = true
				print("Picked up Screwdriver!")
		elif item_type == ItemType.KEY:
				player.has_key = true
				print("Picked up Gate Key!")
				
		queue_free() #Remove object from room 
	
