extends CharacterBody3D

var keys: Array[String] = []
var fuel_cans: int = 0 #
@export var speed: float = 6.0
@export var crouch_speed: float = 4
@export var crouch_height: float = 1.0
@export var crouch_transition_speed: float = 10
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var camera_pivot: Node3D = $CameraPivot
@onready var hand: Marker3D = $CameraPivot/Camera3D/Hand
@onready var prompt_label: Label = $CanvasLayer/PromptLabel
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var ceiling_check: ShapeCast3D = $CeilingCheck

var held_item: Node3D = null
var held_item_original_scale: Vector3 = Vector3.ONE
var pickup_msg_id: int = 0
var is_showing_item_name: bool = false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var is_crouching: bool = false
var stand_up_timer: float = 0.0
var standing_height: float = 2.0
var active_crouch_height: float = 1.0
var standing_col_y: float = 0.0
var standing_cam_y: float = 0.0
var crouch_cam_y: float = 0.0

func _ready() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		prompt_label.visible = false
		standing_cam_y = camera_pivot.position.y
		standing_col_y = collision_shape.position.y
		collision_shape.shape = collision_shape.shape.duplicate()
		
		if collision_shape.shape is CapsuleShape3D:
				var cap:= collision_shape.shape as CapsuleShape3D
				standing_height = cap.height
				active_crouch_height = clampf(crouch_height, cap.radius * 2.0, standing_height)
		elif collision_shape.shape is CylinderShape3D:
				var cyl := collision_shape.shape as CylinderShape3D
				standing_height = cyl.height
				active_crouch_height = clampf(crouch_height, 0.2, standing_height)
		elif collision_shape.shape is BoxShape3D:
				var box := collision_shape.shape as BoxShape3D
				standing_height = box.size.y
				active_crouch_height = clampf(crouch_height, 0.2, standing_height)
				
		var bottom_y: float = standing_col_y - standing_height * 0.5
		crouch_cam_y = maxf(standing_cam_y - (standing_height - active_crouch_height), bottom_y + 0.25)
		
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
				
		if Input.is_action_pressed("crouch"):
				stand_up_timer = 0.0
				if not is_crouching:
						_set_crouch(true)
		elif is_crouching:
				ceiling_check.force_shapecast_update()
				if _can_stand_up() and not ceiling_check.is_colliding():
						stand_up_timer += delta
						if stand_up_timer >= 0.15:
								_set_crouch(false)
								stand_up_timer = 0.0
				else:
						stand_up_timer = 0
				
		var target_cam_y: float = crouch_cam_y if is_crouching else standing_cam_y
		camera_pivot.position.y = lerpf(camera_pivot.position.y, target_cam_y, clampf(crouch_transition_speed * delta, 0.0, 1.0))
		
		if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_crouching:
					velocity.y = jump_velocity
					
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
		var current_speed: float = crouch_speed if is_crouching else speed
			
		if direction:
				velocity.x = direction.x * current_speed
				velocity.z = direction.z * current_speed
		else:
				velocity.x = move_toward(velocity.x, 0.0, current_speed)
				velocity.z = move_toward(velocity.z, 0.0, current_speed)
		move_and_slide()
		
func _set_crouch(crouching: bool) -> void:
		is_crouching = crouching
		var target_height: float = active_crouch_height if crouching else standing_height
		var bottom_y: float = standing_col_y - standing_height * 0.5
		
		if collision_shape.shape is CapsuleShape3D:
				(collision_shape.shape as CapsuleShape3D).height = target_height
		elif collision_shape.shape is CylinderShape3D:
				(collision_shape.shape as CylinderShape3D).height = target_height
		elif collision_shape.shape is BoxShape3D:
				(collision_shape.shape as BoxShape3D).size.y = target_height
				
		collision_shape.position.y = bottom_y + target_height * 0.5
		
func _can_stand_up() -> bool:
		var diff: float = standing_height - active_crouch_height
		if diff <= 0.01:
				return true
		return not test_move(global_transform, Vector3.UP * (diff + 0.1))
		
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
