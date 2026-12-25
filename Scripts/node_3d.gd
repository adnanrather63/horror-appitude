extends CharacterBody3D

var keys: Array[String] = []
var fuel_cans: int = 0 #
@export var speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var camera_pivot: Node3D = $CameraPivot

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		call_deferred("_find_bad_scales", get_tree().root)
func _find_bad_scales(node: Node) -> void:
		if node is StaticBody3D:
				var s = node.global_basis.get_scale()
				if abs(s.x - 0.09429) < 0.01 and abs(s.y - 0.10959) < 0.01:
						print("BAD SCALE FOUND: ", node.get_path(), " | Scale: ", s)
		for child in node.get_children():
				_find_bad_scales(child)
				
func _unhandled_input(event: InputEvent) -> void:
			if event.is_action_pressed("ui_cancel"):
					get_tree().quit()
					
			if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
					rotate_y(-event.relative.x * mouse_sensitivity)
					camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
					camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))
					
func _physics_process(delta: float) -> void:
		if not is_on_floor():
				velocity.y -= gravity * delta
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
					velocity.y = jump_velocity
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
			
		if direction:
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
		else:
				velocity.x = move_toward(velocity.x, 0.0, speed)
				velocity.z = move_toward(velocity.z, 0.0, speed)
		move_and_slide()
