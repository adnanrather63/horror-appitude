extends Node3D

@export var required_key_scene: PackedScene
@export var required_key_name: String = "GATE KEY"
@export var open_height: float = 3.5
@export var open_duration: float = 2.0
@export var remove_key_on_use: bool = true

@onready var gate_body: StaticBody3D = $GateBody
@onready var interact_area: Area3D = $InteractArea
@onready var prompt_label: Label = get_node_or_null("CanvasLayer/PromptLabel")
@onready var open_sound: AudioStreamPlayer3D = get_node_or_null("OpenSound")

var player_in_range: Node = null
var is_open: bool = false

func _ready() -> void:
		if prompt_label != null:
				prompt_label.visible = false
				prompt_label.text = ""
		else:
				push_warning("LockedGate: Add a CanvasLayer with a child Label named PromptLabel.")
				
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if body.name == "Player" or body.is_in_group("player"):
				player_in_range = body
				
func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				player_in_range = null
				_hide_prompt()
				
func _process(_delta: float) -> void:
		if is_open or player_in_range == null:
				_hide_prompt()
				return
				
		if _get_held_key(player_in_range) != null:
				_show_prompt("PRESS E TO OPEN")
		else:
				_show_prompt("need gate key!")
				
func _unhandled_input(event: InputEvent) -> void:
		if is_open or player_in_range == null:
				return
				
		var pressed_e: bool = false
		if InputMap.has_action("interact") and event.is_action_pressed("interact"):
				pressed_e = true
		elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
				pressed_e = true
				
		if pressed_e:
				var held_key: Node = _get_held_key(player_in_range)
				if held_key != null:
						_unlock_and_open(held_key)
						get_viewport().set_input_as_handled()
						
func _get_held_key(player: Node) -> Node:
		if "held_item" in player and player.held_item != null:
				var item = player.held_item
				if typeof(item) == TYPE_OBJECT and is_instance_valid(item) and item is Node:
						if typeof(item) == TYPE_OBJECT and is_instance_valid(item) and item is Node:
								if _is_my_key(item):
										return item
										
		var hand: Node = player.find_child("Hand", true, false)
		if hand != null:
				for child in hand.get_children():
						if _is_my_key(child):
								return child
								
		return null
		
func _is_my_key(item: Node) -> bool:
		if required_key_scene != null and item.scene_file_path == required_key_scene.resource_path:
				return true
				
		if "item_name" in item and str(item.item_name).strip_edges() == required_key_name.strip_edges().to_upper():
				return true
				
		return false
		
func _unlock_and_open(held_key: Node) -> void:
		is_open = true
		_hide_prompt()
		
		if remove_key_on_use and is_instance_valid(held_key):
				if player_in_range != null and "held_item" in player_in_range and player_in_range.held_item == held_key and player_in_range.has_method("consume_held_item"):
						player_in_range.consume_held_item()
				else:
						if player_in_range != null and "held_item" in player_in_range and player_in_range.held_item == held_key:
								player_in_range.held_item = null
						if held_key.get_parent() != null:
								held_key.get_parent().remove_child(held_key)
						held_key.queue_free()
						if player_in_range != null and player_in_range.has_method("hide_prompt"):
								player_in_range.hide_prompt()
								
		if open_sound!= null and open_sound.stream != null:
				open_sound.play()
		else:
				push_warning("LockedGate: OpenSound node is missing or has no audio Stream assigned.")
								
		var target_pos: Vector3 = gate_body.position + Vector3(0.0, open_height, 0.0)
		var tween: Tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(gate_body, "position", target_pos, open_duration)
		
func _show_prompt(msg: String) -> void:
		if prompt_label != null:
				prompt_label.text = msg
				prompt_label.visible = true
				
func _hide_prompt() -> void:
		if prompt_label != null and prompt_label.visible:
				prompt_label.visible = false
				prompt_label.text = ""
