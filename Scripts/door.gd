extends Node3D

@export var required_key_id: String = "" # Leave empty "" if unlocked; set to e.g. "door_1" to lock
@export var open_anim_name: String = "open_door"

@onready var interact_area: Area3D = $InteractArea
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var player_nearby: Node = null
var is_open: bool = false

func _ready() -> void:
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)
		
func _unhandled_input(event: InputEvent) -> void:
		if player_nearby == null or is_open:
				return
		if event.is_action_pressed("interact"):
				try_open(player_nearby)
				
func try_open(player: Node) -> void:
	if required_key_id != "":
			var has_key := false
			if "keys" in player and player.keys is Array:
					has_key = required_key_id in player.keys
			if not has_key:
					print("Locked! Need key: ", required_key_id)
					return
			print("Unlocked door with key: ", required_key_id)
			
	is_open = true
	anim_player.play(open_anim_name)
	
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_nearby = body
				
func _on_body_exited(body: Node3D) -> void:
		if body == player_nearby:
				player_nearby = null
