extends Control

const GAME_SCENE_PATH: String = "res://main.tscn"
const DIFFICULTIES := ["easy", "normal", "hard"]

@onready var best_label: Label = $BestLabel
@onready var play_btn: BaseButton = $PlayButton
@onready var settings_panel: Control = $SettingsButton  
@onready var howto_panel: Control = $HowToPanel  

@onready var diff_option: OptionButton = $SettingsPanel/VBox/DifficultyOption
@onready var goal_spin: SpinBox = $SettingsPanel/VBox/GoalSpin  
@onready var bird_safe_chk: CheckButton = $SettingsPanel/VBox/BirdSafeCheck
@onready var fish_crash_chk: CheckButton = $SettingsPanel/VBox/FishCrashCheck
@onready var volume_slider: HSlider = $SettingsPanel/VBox/volume_slider
@onready var mute_chk: CheckButton = $SettingsPanel/VBox/MuteCheck  

var t := 0.0
var hovered := false

func _ready() -> void:
	diff_option.clear()
	diff_option.add_item("Easy")
	diff_option.add_item("Normal")
	diff_option.add_item("Hard")