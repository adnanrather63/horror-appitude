extends CharacterBody3D

var keys: Array[String] = []
var fuel_cans: int = 0 #
@export var speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var camera_pivot: Node3D = $CameraPivot
@onready var hand: Marker3D = $CameraPivot/Camera3D/Hand
@onready var prompt_label: Label = $CanvasLayer/PromptLabel

var held_item: Node3D = null
var held_item_original_scale: Vector3 = Vector3.ONE
var pickup_msg_id: int = 0
var is_showing_item_name: bool = false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		prompt_label.visible = false #
		
#
func show_prompt(text: String) -> void:
		is_showing_item_name = false
		prompt_label.text = text
		prompt_label.visible = true
		
func hide_prompt() -> void:
		if held_item != null:
				if not is_showing_item_name:
					prompt_label.text = "PRESS Q TO DROP"
				prompt_label.visible = true
		else:
				is_showing_item_name = false
				prompt_label.visible = false
#
				
func _unhandled_input(event: InputEvent) -> void:
			if event.is_action_pressed("ui_cancel"):
					get_tree().quit()
					
			if event.is_action_pressed("drop") and held_item != null:
					drop_item()
					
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
		
func pick_up_item(item: Node3D) -> bool:
		if held_item != null:
				show_prompt("Hands are full! Press Q to drop")
				return false
				
		held_item = item
		held_item_original_scale = item.scale
		
		if item is Area3D:
				item.monitoring = false
				item.monitorable = false
				
		item.reparent(hand)
		item.position = Vector3.ZERO
		item.rotation = Vector3.ZERO
		item.scale = held_item_original_scale * 0.4
		
		pickup_msg_id += 1
		if "item_name" in item and item and item.item_name != "":
				is_showing_item_name = true
				prompt_label.text = item.item_name + "\nPRESS Q TO DROP"
				prompt_label.visible = true
				_hide_item_name_later(pickup_msg_id)
		else:
				is_showing_item_name = false
				prompt_label.text = "PRESS Q TO DROP"
				prompt_label.visible = true
				
		return true
		
func _hide_item_name_later(msg_id: int) -> void:
		await get_tree().create_timer(3.0).timeout
		if msg_id == pickup_msg_id and held_item != null and is_showing_item_name:
				is_showing_item_name = false
				prompt_label.text = "PRESS Q TO DROP"
				prompt_label.visible = true
				
func drop_item() -> void:
		if held_item == null:
				return
				
		var item = held_item
		held_item = null
		pickup_msg_id += 1
		is_showing_item_name = false
		
		item.reparent(get_tree().current_scene)
		item.scale = held_item_original_scale
		item.rotation = Vector3(0, rotation.y, 0)
		
		var drop_pos = global_position + (-global_transform.basis.z * 1.5)
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(drop_pos + Vector3.UP * 1.0, drop_pos + Vector3.DOWN * 10.0)
		var result = space_state.intersect_ray(query)
		
		if result:
				var y_offset: float = 0.6
				if "drop_height" in item:
						y_offset = item.drop_height
				elif item.is_in_group("key"):
						y_offset = 0.05
				item.global_position = result.position + Vector3(0, y_offset, 0)
		else:
				item.global_position = drop_pos
				
		if item is Area3D:
				item.monitoring = true
				item.monitorable = true
				
		hide_prompt()
		
func consume_held_item() -> void:
		if held_item != null:
				pickup_msg_id += 1
				is_showing_item_name = false
				held_item.queue_free()
				held_item = null
				hide_prompt()
