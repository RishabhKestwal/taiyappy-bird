extends CharacterBody2D

@export var jump_velocity: float = -350.0
@export var gravity: float = 980.0
@export var bump_impulse: Vector2 = Vector2(220.0, -320.0)

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta

#JUMP USING SPACEBAR
	if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.is_action_just_pressed("ui_select"):