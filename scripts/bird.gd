extends CharacterBody2D

@export var jump_velocity: float= -350.0
@export var gravity: float= 980.0

var start_x: float = 0.0

func _ready() -> void:
	add_to_group("bird")
	starr_x = global-position.x

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		velocity.y = jump_velocity
	elif event is InputEventMouseButton and 

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta

#JUMP USING SPACEBAR
	if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.is_action_just_pressed("ui_select"):
		velocity.y = jump_velocity

	velocity.x = 0.0
	move_and_slide()
	position.x = start_x
	
#KEEP THE BIRD AWAY FROM THE ROOF TO STOP IT FROM FLYING DIRECTLY INTO IT
	var screen_size := get_viewport_rect().size
	if position.y < 0.0:
		position.y = 0.0
		velocity.y = 0.0

#Restart if the bird falls below the bottom of the screen
	if position.y > screen_size.y + 50.0:
		get_tree().reload_current_scene() 
	
#To bump the taiyaki upon collision
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody2D and collider.is_in_group("taiyaki"):
			collider.linear_velocity.y = 0.0
			collider.apply_central_impulse(bump_impulse)
