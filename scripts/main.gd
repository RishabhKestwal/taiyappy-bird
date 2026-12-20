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
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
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


	if pillar_pair_scene == null:
		return

	var screen := get_viewport_rect().size
	var gap := get_current_gap()

	var min_y := (gap * 0.5) + 70.0
	var max_y := screen.y - (gap * 0.5) - 70.0
	var raw_y := last_gap_y + randf_range(-175.0, 175.0)
	var chosen_y := clampf(raw_y, min_y, max_y)
	last_gap_y = chosen_y

	var pipe := pillar_pair_scene.instantiate()
	pipe.configure(get_current_speed(), gap)
	pipe.position = Vector2(screen.x + 80.0, chosen_y)
	pipe.pipe_passed.connect(_on_pipe_passed)
	pipe.hazard_hit.connect(_on_player_crashed)
	add_child(pipe)   

	pipes_spawned += 1
	spawn_timer.wait_time = clampf(420.0 / get_current_speed(), 1.55, 2.1)

func _on_pipe_passed() -> void:
	if game_over or japan_arrived:
		return

	pipes_passed += 1
	update_hud()

	if pipes_passed >= target_pipes:
		trigger_japan_arrival()
		
func trigger_japan_arrival() -> void:
	japan_arrived = true
	spawn_timer.stop()

#This si for when the player reached Japan, not when the game ends
	status_label.text = "YOU DODGED EVERYTHING WARRIOR,
	 WELCOME TO HACKCLUB JAPAN"
	status_label.visible = true
	
	await get_tree().create_timer(1.5).timeout
	status_label.visible = false


	if japan_goal_scene != null:
		var screen := get_viewport_rect().size
		var goal := japan_goal_scene.instantiate()
		goal.position = Vector2(screen.x + 120.0, screen.y * 0.72)
		add_child(goal)

func _on_player_crashed() -> void:
	if game_over:
		return
	game_over = true
	get_tree().reload_current_scene()

#This is for when the gamer or the evaluater actually wins the game, than just reaching
func win_game() -> void:
	if game_over:
		return
	game_over = true
	status_label.text = "TAIYAKI "

func update_hud() -> void:
	pipe_label.text = "Taiyaki Japan by HackClub distance: %d/%d" % [pipes_passed, target_pipes]
