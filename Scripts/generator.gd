extends StaticBody3D

@export var door: Node3D
@export var shake_intensity: float = 0.03
@export var key_scene: PackedScene

@onready var mesh: Node3D = $GeneratorMesh
@onready var interact_zone: Area3D = $InteractZone
@onready var engine_sound: AudioStreamPlayer3D = $EngineSound
@onready var key_spawn_point: Marker3D = $KeySpawnPoint

var player_in_range: Node3D = null
var is_running: bool = false
var fuel_added: int = 0
var required_fuel: int = 3
var original_mesh_pos: Vector3

func _ready() -> void:
		original_mesh_pos = mesh.position
		interact_zone.body_entered.connect(_on_body_entered)
		interact_zone.body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if body.has_method("consume_held_item"):
				player_in_range = body
				update_prompt()
				
func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				if body.has_method("hide_prompt"):
						body.hide_prompt()
				player_in_range = null
				
func update_prompt() -> void:
		if player_in_range == null or not player_in_range.has_method("show_prompt"):
				return
				
		if fuel_added >= required_fuel:
				player_in_range.show_prompt("FUEL CANS (3/3)")
		elif player_in_range.held_item != null and player_in_range.held_item.is_in_group("fuel_can"):
				player_in_range.show_prompt("PRESS E TO INSERT FUEL CANS (%d/%d)" % [fuel_added, required_fuel])
		else:
				player_in_range.show_prompt("FUEL CANS (%d/%d)" % [fuel_added, required_fuel])
				
func _process(_delta: float) -> void:
		if player_in_range and fuel_added < required_fuel and Input.is_action_just_pressed("interact"):
				if player_in_range.held_item != null and player_in_range.held_item.is_in_group("fuel_can"):
					player_in_range.consume_held_item()
					fuel_added += 1
					update_prompt()
				
					if fuel_added >= required_fuel:
							start_generator()
				else:
					update_prompt()
						
		if is_running:
				var random_offset = Vector3(
						randf_range(-shake_intensity, shake_intensity),
						randf_range(-shake_intensity, shake_intensity),
						randf_range(-shake_intensity, shake_intensity)
				)
				mesh.position = original_mesh_pos + random_offset
				
func start_generator() -> void:
		is_running = true
		engine_sound.play()
		print("Generator started!")
		
		if door and door.has_method("open_door"):
				door.open_door()
				
		await get_tree().create_timer(8.0).timeout
		is_running = false
		mesh.position = original_mesh_pos
		engine_sound.stop()
		print("Generator stopped!")
		drop_key()
		
func drop_key() -> void:
		if key_scene == null:
				push_warning("Key Scene is not assigned in the Generator Inspector")
				return
				
		var key_instance = key_scene.instantiate()
		get_tree().current_scene.add_child(key_instance)
		
		key_instance.global_position = key_spawn_point.global_position + Vector3(0, 0.6, 0)
		var tween = create_tween()
		tween.tween_property(key_instance, "global_position", key_spawn_point.global_position, 0.4).set_ease(Tween.EASE_OUT)
