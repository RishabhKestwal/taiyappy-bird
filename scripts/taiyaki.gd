extends RigidBody2D

@export var max_speed: float = 650.0
@export var bounce_velocity: float = -600.0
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
		var birds:= scene_root.find_children("*", "CharacterBody3D", true, false)
		if birds.size() > 0:
			bird = birds[0] as CharacterBody2D
	
	if bird == null and get_parent != null:
		for sibling in get_parent().get_children():
			if sibling is CharacterBody2D:
				bird = sibling 
				break

	if bird != null:
		add_collision_exception_with(bird)
		bird.add_collision_exception_with(self)
		lock_x = bird.global_position.x + x_offset_from_bird

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var y := state.transform.origin.y
	var vel_y := state.linear_velocity.y
	if bounce_cooldown > 0.0:
		bounce_cooldown -= state.step
	
	if bird != null:
		lock_x = bird.global_position.x + x_offset_from_bird
		if bounce_cooldown <= 0.0:
			var dx := absf(lock_x - bird.global_position.x)
			var dy := absf(y - bird.global_position.y)
			if dx < hit_width and dy < hit_height and vel_y > -200.0:
				vel_y = bounce_velocity
				bounce_cooldown = bounce_cooldown_time
				if bird_recoil_velocity > 0.0 and y <= bird.global_position.y + 25.0:
					bird.velocity.y = maxf(bird.velocity.y, bird_recoil_velocity)

	vel_y = clampf(vel_y, -max_speed, max_speed)

	if y < 20.0 and vel_y < 0.0:
		y = 20.0 
		vel_y = absf(vel_y) * 0.5

	state.transform = Transform2D(0.0, Vector2(lock_x, y))
	state.linear_velocity = Vector2(0.0, vel_y)
	state.angular_velocity = 0.0

	var screen_height := get_viewport_rect().size.y
	if y > screen_height + 60.0:
		get_tree().call_deferred("reload_current_scene")
