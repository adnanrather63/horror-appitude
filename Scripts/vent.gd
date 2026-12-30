extends Node3D

@export var open_duration: float = 0.8
@export var drop_distance: float = 1.2
@export var consume_screwdriver: bool = false

@onready var vent_cover: StaticBody3D = $VentCover
@onready var vent_collision: CollisionShape3D = $VentCover/CollisionShape3D
@onready var prompt_label: Label = $CanvasLayer/PromptLabel
@onready var open_sound: AudioStreamPlayer3D = $OpenSound

var player: Node3D = null
var player_in_range: bool = false
var is_open: bool = false

func _ready() -> void:
		prompt_label.visible = false
		
func _process(_delta: float) -> void:
		if is_open or not player_in_range:
				return
				
		if _is_holding_screwdriver():
				prompt_label.text = "PRESS E TO USE THE VENT"
				prompt_label.visible = true
				
				if Input.is_action_just_pressed("interact"):
						_open_vent()
						
		else:
				prompt_label.text = "NEED SCREWDRIVER"
				prompt_label.visible = true
				
func _is_holding_screwdriver() -> bool:
		if player == null:
				return false
				
		if "held_item" in player and player.held_item != null:
				if player.held_item.is_in_group("screwdriver") or "screwdriver" in player.held_item.name.to_lower():
						return true
						
		var hand = player.find_child("Hand", true, false)
		if hand:
				for child in hand.get_children():
						if child.is_in_group("screwdriver") or "screwdriver" in child.name.to_lower():
								return true
								
		return false
		
func _open_vent() -> void:
		is_open = true
		prompt_label.visible = false
		vent_collision.disabled = true
		
		if open_sound and open_sound.stream:
				open_sound.play()
				
		if consume_screwdriver:
				_remove_screwdriver()
				
		var tween = create_tween().set_parallel(true)
		tween.tween_property(
				vent_cover,
				"position",
				vent_cover.position + Vector3(0, -drop_distance, 0.4),
				open_duration
		).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		
		tween.tween_property(
				vent_cover,
				"rotation_degrees:x",
				vent_cover.rotation_degrees.x + 85.0,
				open_duration
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		
func _remove_screwdriver() -> void:
		if "held_item" in player and player.held_item != null:
				player.held_item.queue_free()
				player.held_item = null
						
func _on_interact_area_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") or body is CharacterBody3D:
				player = body
				player_in_range = true
						
func _on_interact_area_body_exited(body: Node3D) -> void:
		if body == player:
				player_in_range = false
				player = null
				prompt_label.visible = false
