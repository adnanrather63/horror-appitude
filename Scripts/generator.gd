extends StaticBody3D

@export var door: Node3D
@export var shake_intensity: float = 0.03

@onready var mesh: Node3D = $GeneratorMesh
@onready var interact_zone: Area3D = $InteractZone
@onready var engine_sound: AudioStreamPlayer3D = $EngineSound

var player_in_range: Node3D = null
var is_running: bool = false
var original_mesh_pos: Vector3

func _ready() -> void:
		original_mesh_pos = mesh.position
		interact_zone.body_entered.connect(_on_body_entered)
		interact_zone.body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if "fuel_cans" in body:
				player_in_range = body
				print("Press E to start generator (Need 3 fuel cans)")
				
func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				player_in_range = null
				
func _process(_delta: float) -> void:
		if player_in_range and not is_running and Input.is_action_just_pressed("interact"):
				if player_in_range.fuel_cans >= 3:
						start_generator()
				else:
						print("Not enough fuel! You have ", player_in_range.fuel_cans, "/3")
						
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
