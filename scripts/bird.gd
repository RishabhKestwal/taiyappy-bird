extends CharacterBody2D

@export var jump_velocity: float= -350.0
@export var gravity: float= 980.0

var start_x: float = 0.0

func _ready() -> void:
	add_to_group("bird")
	start_x = global_position.x
	collision_layer = 1 
	collision_mask = 0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		velocity.y = jump_velocity
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		velocity.y = jump_velocity

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	velocity.x = 0.0
	move_and_slide()
	global_position.x = start_x

	var screen_size := get_viewport_rect().size
	if global_position.y < 0.0:
		global_position.y = 0.0
		velocity.y = 0.0

	if global_position.y > screen_size.y + 50.0:
		get_tree().call_deferred("reload_current_scene")
