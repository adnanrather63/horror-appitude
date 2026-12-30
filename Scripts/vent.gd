extends Node3D

@export var interact_distance:float = 2.5
@export var open_duration: float = 0.8
@export var drop_distance: float = 1.2
@export var consume_screwdriver: bool = false

@onready var vent_cover: StaticBody3D = $VentCover
@onready var vent_collision: CollisionShape3D = $VentCover/CollisionShape3D
@onready var prompt_label: Label = $CanvasLayer/PromptLabel
@onready var open_sound: AudioStreamPlayer3D = $OpenSound

var player: Node3D = null
var is_open: bool = false

func _ready() -> void:
		prompt_label.visible = false
		_find_player()
		
func _find_player() -> void:
		player = get_tree().get_first_node_in_group("player")
		if player!= null:
			return
		player = get_tree().get_first_node_in_group("player") as Node3D
		if player != null:
				return
			
		var root:= get_tree().current_scene
		if not root:
				return
				
		var bodies : Array[Node] = root.find_children("*", "CharacterBody3D", true, false)
		for node in bodies:
				if "player" in node.name.to_lower():
						player = node as Node3D
						return
		if bodies.size() > 0:
				player = bodies[0] as Node3D
				
func _get_vent_center() -> Vector3:
		var best_pos: Vector3 = vent_cover.global_position
		var best_size: float = -1.0
		for node in vent_cover.find_children("*","MeshInstance3D", true, false):
				var m := node as MeshInstance3D
				if m != null and m.mesh != null:
						var aabb: AABB = m.get_aabb()
						var size_sq: float = (aabb.size * m.global_basis.get_scale().abs()).length_squared()
						if size_sq > best_size:
								best_size = size_sq
								best_pos = m.global_transform * aabb.get_center()
		return best_pos
		
func _process(_delta: float) -> void:
		if is_open:
				prompt_label.visible = false
				return
				
		if not is_instance_valid(player):
				_find_player()
				return
				
		var dist: float = _get_vent_center().distance_to(player.global_position)
		if dist > interact_distance:
				prompt_label.visible = false
				return
				
		if _is_holding_screwdriver():
				prompt_label.text = "PRESS E TO USE THE VENT"
				prompt_label.visible = true
				if Input.is_action_just_pressed("interact"):
						_open_vent()
		else:
				prompt_label.text = "need screwdriver!"
				prompt_label.visible = true
				
func _is_holding_screwdriver() -> bool:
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
				
		if consume_screwdriver and "held_item" in player and player.held_item != null:
				player.held_item.queue_free()
				player.held_item = null
				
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
						
func _on_interact_area_body_entered(body: Node3D) -> void:
		pass
						
func _on_interact_area_body_exited(body: Node3D) -> void:
		pass
