@tool
extends Node3D
@export var hint_text: String = "9 _ _ _":
		set(value):
				hint_text = value
				if is_node_ready():
						$Label3D.text = value
						
func _ready() -> void:
		$Label3D.text = hint_text
