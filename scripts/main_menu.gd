extends Control

const GAME_SCENE_PATH: String = "res://main.tscn"
const COL_BROWN := Color("#4A2511")
const COL_CREAM := Color("#FFF7E6")
const COLD_GOLD := Color("#FFD24C")
const COL_GOLD_HOVER := Color("#FFE066")
const COL_GOLD_PRESS := Color("#F0B020")
const COL_MINT := Color("#74D6C8")
const COL_PINK := Color("#FFA6B8")
const COL_CORAL := Color("#FF8A7A")
const COL_TAN := Color("#F2DEC0")

class SakuraLayer extends Control:
	var petals: Array[Dictionary]

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var vp: Vector2 = get_viewport_rect().size
		for i in range(26):
			var is_sparkle: bool = i % 4 == 0
			petals.append({
				"pos": Vector2(rng.randf_range(0.0, vp.x), rng.randf_range(0.0, vp.y)),
				"speed": Vector2(rng.randf_range(-34.0, -14.0), rng.randf_range(16.0, 42.0)),
				"size": rng.randf_range(3.5, 5.5) if is_sparkle else rng.randf_range(6.0, 11.0),
				"rot": rng.randf_range(0.0, TAU),
				"spin": rng.randf_range(-1.8, 1.8),
				"sway": rng.randf_range(0.0, TAU),
				"sparkle": is_sparkle,
				"color": Color(1.0, 0.94, 0.62, 0.8) if is_sparkle else Color(1.0, 0.72, 0.82, rng.randf_range(0.55, 0.85))
			})

	func _process(delta: float) -> void:
		var vp: Vector2 = get_viewport_rect().size
		for p in petals:
			var sway: float = float(p["sway"]) + delta * 1.9
			p["sway"] = sway
			var pos: Vector2 = p["pos"]
			var spd: Vector2 = p["speed"]
			pos.x += (spd.x + sin(sway) * 14.0) *delta
			pos.y += spd.y * delta
			p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
			if pos.y > vp.y + 20.0:
				pos.y = -20.0
				pos.x = randf_range(0.0, vp.x + 120.0)
			if pos.x < -30.0:
				pos.x = vp.x + 30.0
			p["pos"] = pos
		queue_redraw()

	func _draw() -> void:
		for p in petals:
			var pos: Vector2 = p["pos"]
			var r: float = float(p["size"])
			var col: Color = p["color"]
			if bool(p["sparkle"]):
				draw_circle(pos, r, col)  
				draw_circle(pos, r * 0.45, Color(1.0, 1.0, 1.0, 0.9))
			else:
				draw_set_transform(pos, float(p["rot"]), Vector2(1.0, 0.62))
				draw_circle(Vector2.ZERO, r, col)  
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

class HappyFace extends Control:
	var is_hovered: bool = false

	func set_hovered(val: bool) -> void:
		if is_hovered != val:
			is_hovered = val
			queue_redraw()
		
	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var ink := Color("#4A2511")
		var cheek := Color("#FF7A8A", 0.72)

		draw_circle(c + Vector2(-17.0, 7.0), 6.2, cheek)
		draw_circle(c + Vector2(17.0, 7.0), 6.2, cheek)

		if is_hovered:
			draw_arc(c + Vector2(-12.0, -2.0), 6.2, PI + 0.35, TAU - 0.35, 12, ink, 3.6, true )
			draw_arc(c + Vector2(17.0, -2.0), 6.2, PI + 0.35, TAU - 0.35, 12, ink, 3.6, true)
			draw_arc(c + Vector2(0.0, 2.0), 11.5, 0.2, PI - 0.2, 16, ink, 4.2, true)  
		else:
			draw_circle(c + Vector2(-12.0, -5.0), 5.0, ink)
			draw_circle(c + Vector2(12.0, -5.0), 5.0, ink)
			draw_circle(c + Vector2(-13.5, -6.5), 1.8, Color.WHITE)
			draw_circle(c + Vector2(10.5, -6.5), 1.8, Color.WHITE)
			draw_arc(c + Vector2(0.0, 1.0), 10.0, 0.25, PI - 0.25, 16, ink, 3.8, true)

		var time_acc: float = 0.0
		var fading: bool = false
		var play_hovered: bool = false
		var play_pressed: bool = false

		var title_label: Label
		var best_badge: Label
		var play_btn: Button 
		var happy_face: HappyFace
		var mascot_bird: TextureRect
		var mascot_taiyaki: TextureRect
		var settings_overlay: ColorRect
		var howto_overlay: ColorRect
		var fade_rect: ColorRect
		var volume_label: Label

		var diff_buttons: Dictionary = {}
		var goal_buttons: Dictionary = {}

	func _ready() -> void:
		set_anchor_and_offsets_preset(Control.PRESET_FULL_RECT)
		_build_background()
		_build_mascots()
		_build_center_menu()
		_build_settings_overlay()
		_build_how_to_overlay()
		_build_fade()
		_refresh_best_badge()
		_refresh_settings_styles()

		fade_rect.color = Color(1.0, 0.96, 0.88, 1.0)
		var tw := create_tween()
		tw.tween_property(fade_rect, "color: a", 0.0, 0.35)

	func _process(delta: float) -> void:
		time_acc += delta

		if is_instance_valid(title_label):
			title_label.pivot_offset = title_label.size * 0.5
			var t_scale: float = 1.0 + sin(time_acc * 2.4) * 0.028
			title_label.scale = Vector2(t_scale, t_scale)  
			title_label.rotation = sin(time_acc * 1.4) * 0.018

		if is_instance_valid(play_btn):
			play_btn.pivot_offset = play_btn.size * 0.5
			var target_s : float = 1.0 + sin(time_acc * 3.1) * 0.032
			var target_r : float = 0.0
			if play_pressed:
				target_s = 0.94
			elif play_hovered:
				target_s = 1.07
				target_r = sin(time_acc * 11.0) * 0.032
			play_btn.scale = play_btn.scale.lerp(Vector2(target_s, target_s), minf(1.0, delta * 12.0))
			play_btn.rotation = lerpf(play_btn.rotation, target_r, minf(1.0, delta * 12.0))

			_animate_mascots()

	func _load_tex_safe(candidates: Array[String]) -> Texture2D:
		for path in candidates:
			if ResourceLoader.exists(path):
				return load(path) as Texture2D
			return null

