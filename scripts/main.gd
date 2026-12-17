extends Node2D

@export var pillar_pair_scene: PackedScene
@export var japan_goal_scene: PackedScene
@export var target_pipes: int = 25

var pipes_spawned: int = 0
var pipes_passed: int = 0
var last_gap_y: float = 0.0
var japan_arrived: bool = false
var game_over: bool = false

var spawn_timer: Timer
var pipe_label: Label
var status_label: Label 

func _ready() -> void:
	var screen := get_viewport_rect().size
	last_gap_y = screen.y * 0.5

	var hud := CanvasLayer.new()
	add_child(hud)

	pipe_label = Label.new()
	pipe_label.position = Vector2(20, 20)
	pipe_label.add_theme_font_size_override("font_size", 24)
	hud.add_child(pipe_label)

	status_label = Label.new()
	status_label.position = Vector2(screen.x * 0.25, screen.y * 0.42)
	status_label.add_theme_font_size_override("font_size", 24)
	status_label.visible = false
	hud.add_child(status_label)

	update_hud()

	spawn_timer = Timer.new()
	spawn_timer.wait_time = 2.1
	spawn_timer.tiemout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	spawn_timer.start()

func get_current_speed() -> float:
	if pipes_passed < 7:
		return 200.0
	elif pipes_passed < 15:
		return 225.0
	else:
		return 250.0

func get_current_gap() -> float:
	if pipes_passed < 7:
		return 180.0
	elif pipes_passed < 15:
		return 160.0
	else:
		return 145.0

func _on_spawn_timer_timeout() -> void:
	if game_over or pipes_spawned >= target_pipes:
		spawn_timer.stop()
		return





