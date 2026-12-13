extends Node3D

@export var slide_height: float = 3.5 
@export var slide_duration: float = 1.5
@export var required_key_id: String = ""

@onready var door_model: Node3D = $DoorModel
@onready var interact_area: Area3D = $InteractArea
@onready var open_sound: AudioStreamPlayer3D = $OpenSound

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
				if not ("keys" in player and required_key_id in player.keys):
						print("Locked! Need key: ", required_key_id)
						return
						
		is_open = true
		
		if open_sound.stream:
				open_sound.play()
				
		var target_y := door_model.position.y + slide_height
		var tween := create_tween()
		tween.tween_property(door_model, "position:y", target_y, slide_duration)\
				.set_trans(Tween.TRANS_SINE)\
				.set_ease(Tween.EASE_IN_OUT)
				
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_nearby = body
func _on_body_exited(body: Node3D) -> void:
		if body == player_nearby:
				player_nearby = null
