extends Node2D

signal pipe_passed
signal hazard_hit

@export var speed: float = 180.0
@export var gap_height: float = 180.0
@export var use_dynamic_gap: bool = true
@export var destroy_x; float = -260.0

var scored: bool = false
var crashed: bool = false

func _ready() -> void:
	for child in get_children(): 
		if child in Area2D:
			if child.name.to_lower().begins_with("scorezone"):
				if not child.body_entered.is_connected(_on_score_zone_entered):
					child.body_entered.connect(_on_score_zone_entered)
				else:
					if not child.body_entered.is_connected(_on_pillar_hit):
						child.body_entered.connect(_on_pillar_hit)

			if use_dynamic_gap:
				_apply_gap()

func configure(new_speed: float, new_gap: float) -> void:
	speed = new_speed
	gap_height = new_gap
	if is_node_ready() and use_dynamic_gap:
		_apply_gap()

func _apply_gap() -> void:
	var top_pillar := get_node_or_null("TopPillar") as Node2D
	var bottom_pillar := get_node_or_null("BottomPillar") as Node2D
	if top_pillar == null or bottom_pillar == null:
		return

	var top_col := top_pillar.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var bottom_col := bottom_pillar.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if top_col == null or bottom_col == null:
		return

	
