extends RigidBody2D

@export var max_speed: float = 650.0
@export var bounce_velocity: float = -700.0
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
