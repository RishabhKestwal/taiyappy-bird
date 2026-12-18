extends RigidBody2D

@export var max_speed: float = 650.0
var start_x: float

func _ready() -> void:
	start_x = position.x
	lock_rotation = true

func _physics_process(delta: float) -> void:
	linear_velocity.x = 0.0
	position.x = start_x

	linear_velocity.y = clamp(linear_velocity.y, -max_speed, max_speed)

	if position.y < 20.0 and linear_velocity.y < 0.0:
		position.y = 20.0
		linear_velocity.y = abs(linear_velocity.y) * 0.5

	var screen_height := get_viewport_rect().size.y
	if position.y > screen_height + 60.0:
		get_tree().reload_current_scene() 
  