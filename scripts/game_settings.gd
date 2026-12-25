extends Node

const SAVE_PATH: String = "user://settings.cfg"

var difficulty: String = "normal"
var target_pipes: int = 24
var bird_safe_on_pillars: bool = true
var taiyaki_pillar_game_over: bool = true
var master_volume: float = 0.8
var muted: bool = false
var best_pipes: int = 0

func _ready() -> void:
	load_settings()
	apply_audio()

func get_gap_size() -> float:
	match difficulty:
		"easy": 
			return 215.0

		"hard": 
			return 158.0
		_:
			return 185.0 

func get_pipe_speed_multiplier() -> float:
	match difficulty:
		"easy":
			return 0.8
		"hard":
			return 1.22
		_:
			return 1.0

func get_fish_gravity() -> float:
	match difficulty:
		"easy":
			return 430.0
		"hard":
			return 610.0
		_:
			return 520.0 

func get_fish_hop() -> float:
	match difficulty:
		"easy":
			return -400.0
		"hard":
			return -450.0
		_:
			return -420.0

func record_progress(pipes: int) -> void:
	if pipes > best_pipes:
		best_pipes = pipes
		save_settings()

func apply_audio() -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx <0:
		return
	AudioServer.set_bus_mute(bus_idx, muted or master_volume <= 0.001)
	if master_volume > 0.001:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(clampf(master_volume, 0.001, 1.0)))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gameplay", "difficulty", difficulty)
	cfg.set_value("gameplay", "target_pipes", target_pipes)
	cfg.set_value("gameplay", "bird_safe_on_pillars", bird_safe_on_pillars)
	cfg.set_value("gameplay", "taiyaki_pillar_game_over", taiyaki_pillar_game_over)
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "muted", muted)
	cfg.set_value("stats", "best_pipes", best_pipes)
	cfg.save(SAVE_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	difficulty = str(cfg.get_value("gameplay", "difficulty", "normal"))
	target_pipes = int((cfg.get_value("gameplay", "target_pipes", 24)))
	bird_safe_on_pillars = bool(cfg.get_value("gameplay", "bird_safe_on_pillars", true))
	taiyaki_pillar_game_over = bool(cfg.get_value("gameplay", "taiyaki_pillar_game_over", true))
	master_volume = float(cfg.get_value("audio", "master_volume", 0.8))
	muted = bool(cfg.get_value("audio", "muted", false))
	best_pipes = int(cfg.get_value("stats", "best_pipes", 0))
