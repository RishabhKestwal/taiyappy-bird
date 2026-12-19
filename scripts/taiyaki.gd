extends RigidBody2D

@export var max_speed: float = 650.0
@export var bounce_velocity: float = -540.0
@export var bird_recoil_velocity: float = 160.0
@export var x_offset_from_bird: float = 0.0
@export var hit_width: float = 90.0
@export var hit_height: float = 78.0
@export var bounce_cooldown_time: float = 0.16

var lock_x: float = 0.0
var bird: CharacterBody2D = null
var bounce_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("taiyaki")
	lock_x = global_position.x
	rotation = 0.0
	lock_rotation = true
	can_sleep = false
	call_deferred("_setup_bird")


func _setup_bird() -> void:
	var scene_root := get_tree().current_scene
	if scene_root != null:
		var birds := scene_root.find_children("*", "CharacterBody2D", true, false)
		if birds.size() > 0:
			bird = birds[0] as CharacterBody2D

	if bird == null and get_parent() != null:



	linear_velocity.x = 0.0
	position.x = start_x

	linear_velocity.y = clamp(linear_velocity.y, -max_speed, max_speed)

	if position.y < 20.0 and linear_velocity.y < 0.0:
		position.y = 20.0
		linear_velocity.y = abs(linear_velocity.y) * 0.5


	var screen_height := get_viewport_rect().size.y
	if position.y > screen_height + 60.0:
		get_tree().reload_current_scene() 
  