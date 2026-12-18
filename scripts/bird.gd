extends CharacterBody2D

@export var jump_velocity: float= -350.0
@export var gravity: float= 980.0
@export var bump_impulse: Vector2 = Vector2(220.0, 320.0)

func _ready() -> void:
    start_x = position.x

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
 
    var start_x: float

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
		velocity.y = jump_velocity

#Restart if the bird falls below the bottom of the screen
	if position.y >screen_size.y + 50.0:
		get_tree().reload_current_scene() 
	
#To bump the taiyaki upon collision
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody2D and collider.is_in_group("taiyaki"):
			collider.linear_velocity.y = 0.0
			collider.apply_central_impulse(bump_impulse)