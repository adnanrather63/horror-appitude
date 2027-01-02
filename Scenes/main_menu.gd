extends Control

@export var game_scene: PackedScene
var is_loading := false

func _ready() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		$LoadingLayer.hide()
		
func _on_play_button_pressed() -> void:
		if is_loading or not game_scene:
				return
		is_loading = true
		
		$LoadingLayer.show()
		$LoadingLayer/LoadingScreen.show()
		
		await get_tree().process_frame
		await get_tree().process_frame
		
		var level := game_scene.instantiate()
		get_tree().root.add_child(level)
		
		await get_tree().process_frame
		await get_tree().process_frame
		
		get_tree().current_scene = level
		queue_free()
				
func _on_quit_button_pressed() -> void:
		get_tree().quit()
