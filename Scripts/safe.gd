extends StaticBody3D

@export var correct_code: String = "9652"
@export var door_node: Node3D
@export var open_angle_degrees: float = -110.0
@export var reward_scene: PackedScene

@onready var interact_area: Area3D = $InteractArea
@onready var reward_spawn: Marker3D = $RewardSpawn
@onready var prompt_label: Label = $CanvasLayer/PromptLabel
@onready var keypad_ui: Panel = $CanvasLayer/KeypadUI
@onready var code_display: Label = $CanvasLayer/KeypadUI/VBoxContainer/CodeDisplay
@onready var grid: GridContainer = $CanvasLayer/KeypadUI/VBoxContainer/GridContainer

var player_in_range: bool = false
var is_unlocked: bool = false
var is_ui_open: bool = false
var current_input: String = ""

func _ready() -> void:
		prompt_label.visible = false
		keypad_ui.visible = false
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)
		
		for btn in grid.get_children():
				if btn is Button:
						btn.pressed.connect(_on_button_pressed.bind(btn.text))
						
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and not is_unlocked:
				player_in_range = true
				prompt_label.visible = true
								
func _on_body_exited(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_in_range = false
				prompt_label.visible = false
				if is_ui_open:
						_close_keypad()
						
func _unhandled_input(event: InputEvent) -> void:
		if player_in_range and not is_unlocked and event.is_action_pressed("interact"):
				if is_ui_open:
						_close_keypad()
				else:
						_open_keypad()
		elif is_ui_open and event.is_action_pressed("ui_cancel"):
				_close_keypad()
				
func _open_keypad() -> void:
		is_ui_open = true
		keypad_ui.visible = true
		prompt_label.visible = false
		current_input = ""
		code_display.text = "____"
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
func _close_keypad() -> void:
		is_ui_open = false
		keypad_ui.visible = false
		if player_in_range and not is_unlocked:
				prompt_label.visible = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
func _on_button_pressed(label_text: String) -> void:
		if label_text == "C":
				current_input = ""
				code_display.text = "____"
				return
		if label_text == "X":
				_close_keypad()
				return
				
		if current_input.length() < 4:
				current_input += label_text
				code_display.text = current_input.rpad(4, "_")
				
		if current_input.length() == 4:
				if current_input == correct_code:
						_unlock_safe()
				else:
						code_display.text = "ERR"
						current_input = ""
						
func _unlock_safe() -> void:
		is_unlocked = true
		_close_keypad()
		prompt_label.visible = false
		
		if door_node:
				var tween = create_tween()
				tween.tween_property(door_node, "rotation_degrees:y", open_angle_degrees, 1.0)\
						.set_trans(Tween.TRANS_CUBIC)\
						.set_ease(Tween.EASE_OUT)
						
		if reward_scene:
				var item = reward_scene.instantiate()
				get_parent().add_child(item)
				item.global_position = reward_spawn.global_position
