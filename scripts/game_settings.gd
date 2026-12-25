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




