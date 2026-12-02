extends CharacterBody3D

@export var speed: float = 3.2
@onready var nav_agent = $NavigationAgent3D
var player = null

func _ready():
		#Finds the player node in the scene automatically
		player = get_tree().get_first_node_in_group("Player")
		
func _physics_process(_delta):
		if player:
				nav_agent.target_position = player.global_postion
				
				if not nav_agent.is_navigation_finished():
						var next_position = nav_agent.get_next_path_position()
						var direction = (next_position - global_position).normalized()
						
						velocity.x = direction.x * speed
						velocity.z = direction.z * speed
						look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z))
						move_and_slide
						
# Connect KillZone Area3D body_entered signal
func _on_kill_zone_body_entered(body):
		if body.is_in_group("Player"):
				print("GAME OVER! Monster caught you.")
				get_tree().reload_current_scene()
