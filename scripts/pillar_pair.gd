extends Node2D

signal pipe_passed
signal hazard_hit

@export var speed: float = 180.0
@export var gap_height: float = 180.0
@export var use_dynamic_gap: bool = true
@export var destroy_x: float = -260.0

var scored: bool = false
var crashed: bool = false

func _ready() -> void:
	for child in get_children(): 
		if child is Area2D:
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
	if not(top_col.shape is RectangleShape2D and bottom_col.shape is RectangleShape2D):
		return

	var top_rect := top_col.shape as RectangleShape2D
	var bottom_rect := bottom_col.shape as RectangleShape2D

	var top_local_bottom: float = top_col.position.y + (top_rect.size.y * 0.5 * top_col.scale.y)
	top_pillar.position.y = -(gap_height * 0.5) - (top_local_bottom * top_pillar.scale.y)

	var bottom_local_top: float = bottom_col.position.y - (bottom_rect.size.y * 0.5 * bottom_col.scale.y)
	bottom_pillar.position.y = (gap_height * 0.5) - (bottom_local_top * bottom_pillar.scale.y)

func _process(delta: float) -> void:
	global_position.x -= speed * delta
	if global_position.x < destroy_x:
		queue_free()

func _on_pillar_hit(body: Node) -> void:
	if crashed:
		return 
	if body.is_in_group("bird") or body.is_in_group("taiyaki") or body is CharacterBody2D or body is RigidBody2D:
		crashed = true
		hazard_hit.emit()

func _on_score_zone_entered(body: Node) -> void:
	if scored:
		return
	if body.is_in_group("bird") or body is CharacterBody2D:
		scored = true
		pipe_passed.emit()
