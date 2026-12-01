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
		Input.mouse_mode = Input 
