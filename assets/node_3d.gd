extends CharacterBody3D


const SPEED = 4.0
const MOUSE_SENSITIVITY = 0.003

@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var raycast = $Head/RayCast3D

# Simple inventory flags
var has_screwdriver: bool = false
var has_key: bool = false
var crystals_collected: int = 0

func _ready():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
func _unhandled_input(event):
		if event is InputEventMouseMotion:
				rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
				head.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
				head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta):
		if not is_on_floor():
				velocity.y -= 9.8 * delta
				
		var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		if direction:
				velocity.x = direction.x * SPEED
				velocity.z = direction.z * SPEED
		else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				velocity.z = move_toward(velocity.z, 0, SPEED)
				
				move_and_slide()
				
				# Interaction system
				if Input.is_action_just_pressed("interact") and raycast.is_colliding():
						var target = raycast.get_collider()
						if target.has_method("interact"):
								target.interact(self)
