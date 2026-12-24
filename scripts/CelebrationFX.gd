class_name CelebrationFX
extends Control

## ZekaKöprü 3D — 2D Kutlama Efektleri, Konfeti/Yıldız Patlamaları, Patlatılabilir Balonlar & Buton Juice

signal balloon_popped(screen_pos: Vector2)

const PARTY_COLORS: Array[Color] = [
	Color("#FF5D8F"),
	Color("#FFD43B"),
	Color("#12B886"),
	Color("#339AF0"),
	Color("#FF922B"),
	Color("#9775FA"),
	Color("#51CF66")
]

var _font_bold: Font
var _particles: Array[Dictionary] = []
var _balloons: Array[Dictionary] = []
var _float_texts: Array[Dictionary] = []

var _exclude_card: Control = null
var _victory_active: bool = false
var _pop_combo: int = 0
var _balloons_spawned: int = 0
var _balloon_spawn_cd: float = 0.0
var _time: float = 0.0


func setup(font_bold: Font) -> void:
	_font_bold = font_bold
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 60
	set_process(false)


static func attach_button_juice(b: Button) -> void:
	if b == null or b.has_meta("_juice_wired"):
		return
	b.set_meta("_juice_wired", true)
	b.resized.connect(func():
		b.pivot_offset = b.size * 0.5
	)
	b.button_down.connect(func():
		if b.disabled:
			return
		b.set_meta("_pressed_down", true)
		b.pivot_offset = b.size * 0.5
		if b.has_meta("_jtw"):
			var old_tw: Variant = b.get_meta("_jtw")
			if old_tw is Tween and (old_tw as Tween).is_valid():
				(old_tw as Tween).kill()
		var tw: Tween = b.create_tween()
		b.set_meta("_jtw", tw)
		tw.tween_property(b, "scale", Vector2(0.93, 0.93), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	b.button_up.connect(func():
		b.set_meta("_pressed_down", false)
		b.pivot_offset = b.size * 0.5
		if b.has_meta("_jtw"):
			var old_tw: Variant = b.get_meta("_jtw")
			if old_tw is Tween and (old_tw as Tween).is_valid():
				(old_tw as Tween).kill()
		var tw: Tween = b.create_tween()
		b.set_meta("_jtw", tw)
		tw.tween_property(b, "scale", Vector2(1.05, 1.05), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	)
	b.mouse_exited.connect(func():
		b.set_meta("_pressed_down", false)
		if b.has_meta("_jtw"):
			var old_tw: Variant = b.get_meta("_jtw")
			if old_tw is Tween and (old_tw as Tween).is_valid():
				(old_tw as Tween).kill()
		if b.scale != Vector2.ONE:
			var tw: Tween = b.create_tween()
			b.set_meta("_jtw", tw)
			tw.tween_property(b, "scale", Vector2.ONE, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)


func spawn_burst(center: Vector2, count: int = 20, palette: Array[Color] = []) -> void:
	var cols: Array[Color] = palette if not palette.is_empty() else PARTY_COLORS
	for i in range(count):
		var angle: float = (TAU * float(i) / float(maxi(1, count))) + randf_range(-0.28, 0.28)
		var speed: float = randf_range(130.0, 360.0)
		var vel := Vector2(cos(angle) * speed, sin(angle) * speed - randf_range(70.0, 180.0))
		var is_star: bool = (i % 2 == 0)
		var life: float = randf_range(0.55, 1.05)
		_particles.append({
			"kind": "star" if is_star else "ribbon",
			"pos": center + Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0)),
			"vel": vel,
			"gravity": 520.0 if is_star else 420.0,
			"drag": 0.96,
			"size": randf_range(7.0, 13.0) if is_star else randf_range(8.0, 15.0),
			"rot": randf_range(0.0, TAU),
			"spin": randf_range(-9.0, 9.0),
			"flip_phase": randf_range(0.0, TAU),
			"life": life,
			"max_life": life,
			"color": cols[i % cols.size()]
		})
	set_process(true)
	queue_redraw()


func start_victory(exclude_card: Control = null) -> void:
	_exclude_card = exclude_card
	_victory_active = true
	_pop_combo = 0
	_balloons_spawned = 0
	_balloon_spawn_cd = 0.55

	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x < 10.0 or vp_size.y < 10.0:
		vp_size = Vector2(540.0, 960.0)

	# Full-screen top confetti & star shower
	for i in range(52):
		var is_star: bool = (i % 3 == 0)
		var life: float = randf_range(2.0, 3.6)
		_particles.append({
			"kind": "star" if is_star else "ribbon",
			"pos": Vector2(randf_range(12.0, vp_size.x - 12.0), randf_range(-160.0, 20.0)),
			"vel": Vector2(randf_range(-95.0, 95.0), randf_range(90.0, 260.0)),
			"gravity": 135.0,
			"drag": 0.992,
			"size": randf_range(8.0, 14.0),
			"rot": randf_range(0.0, TAU),
			"spin": randf_range(-6.0, 6.0),
			"flip_phase": randf_range(0.0, TAU),
			"life": life,
			"max_life": life,
			"color": PARTY_COLORS[i % PARTY_COLORS.size()]
		})

	for i in range(8):
		_spawn_one_balloon(true, vp_size, i)

	set_process(true)
	queue_redraw()


func _spawn_one_balloon(initial: bool, vp_size: Vector2, slot_idx: int = -1) -> void:
	var r: float = randf_range(28.0, 37.0)
	var x_pos: float = 0.0
	var band: int = slot_idx % 3 if slot_idx >= 0 else randi() % 3
	if band == 0:
		x_pos = randf_range(r + 8.0, maxf(r + 12.0, vp_size.x * 0.20))
	elif band == 1:
		x_pos = randf_range(minf(vp_size.x - r - 12.0, vp_size.x * 0.80), vp_size.x - r - 8.0)
	else:
		x_pos = randf_range(r + 14.0, maxf(r + 18.0, vp_size.x - r - 14.0))

	var y_start: float = randf_range(vp_size.y * 0.52, vp_size.y + 90.0) if initial else (vp_size.y + r + randf_range(12.0, 75.0))
	var col: Color = PARTY_COLORS[_balloons_spawned % PARTY_COLORS.size()]
	_balloons_spawned += 1
	_balloons.append({
		"pos": Vector2(x_pos, y_start),
		"base_x": x_pos,
		"r": r,
		"speed": randf_range(76.0, 128.0),
		"sway_amp": randf_range(14.0, 28.0),
		"sway_freq": randf_range(1.4, 2.5),
		"phase": randf_range(0.0, TAU),
		"string_len": randf_range(44.0, 62.0),
		"color": col
	})


func clear_all() -> void:
	_victory_active = false
	_exclude_card = null
	_particles.clear()
	_balloons.clear()
	_float_texts.clear()
	_pop_combo = 0
	_balloons_spawned = 0
	_balloon_spawn_cd = 0.0
	queue_redraw()
	set_process(false)


func _input(event: InputEvent) -> void:
	if not _victory_active or _balloons.is_empty():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var tap_pos: Vector2 = event.position
		if _exclude_card != null and _exclude_card.is_visible_in_tree() and _exclude_card.get_global_rect().has_point(tap_pos):
			return
		for i in range(_balloons.size() - 1, -1, -1):
			var b: Dictionary = _balloons[i]
			var b_pos: Vector2 = b["pos"]
			var b_r: float = float(b["r"])
			if tap_pos.distance_to(b_pos) <= b_r * 1.28:
				var b_col: Color = b["color"]
				_balloons.remove_at(i)
				SoundFX.play_balloon_pop(_pop_combo)
				_pop_combo += 1
				var burst_cols: Array[Color] = [b_col, Color("#FFD43B"), Color.WHITE, b_col.lightened(0.32)]
				spawn_burst(b_pos, 16, burst_cols)
				_float_texts.append({
					"pos": b_pos,
					"text": "+1 🪙",
					"life": 0.70,
					"max_life": 0.70,
					"color": Color("#FFD43B")
				})
				balloon_popped.emit(b_pos)
				get_viewport().set_input_as_handled()
				queue_redraw()
				return


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_time += dt

	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x < 10.0 or vp_size.y < 10.0:
		vp_size = Vector2(540.0, 960.0)

	# Update particles
	for i in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[i]
		var life: float = float(p["life"]) - dt
		if life <= 0.0:
			_particles.remove_at(i)
			continue
		p["life"] = life
		var vel: Vector2 = p["vel"]
		vel.y += float(p["gravity"]) * dt
		var drag: float = float(p["drag"])
		vel *= drag
		var pos: Vector2 = p["pos"]
		pos += vel * dt
		p["vel"] = vel
		p["pos"] = pos
		p["rot"] = float(p["rot"]) + float(p["spin"]) * dt
		p["flip_phase"] = float(p["flip_phase"]) + dt * 9.5

	# Update balloons
	for i in range(_balloons.size() - 1, -1, -1):
		var b: Dictionary = _balloons[i]
		var r: float = float(b["r"])
		var pos: Vector2 = b["pos"]
		pos.y -= float(b["speed"]) * dt
		pos.x = float(b["base_x"]) + sin(_time * float(b["sway_freq"]) + float(b["phase"])) * float(b["sway_amp"])
		b["pos"] = pos
		if pos.y < -r * 2.2 - float(b["string_len"]):
			_balloons.remove_at(i)

	if _victory_active and _balloons.size() < 6 and _balloons_spawned < 18:
		_balloon_spawn_cd -= dt
		if _balloon_spawn_cd <= 0.0:
			_balloon_spawn_cd = 0.75
			_spawn_one_balloon(false, vp_size)

	# Update floating texts
	for i in range(_float_texts.size() - 1, -1, -1):
		var ft: Dictionary = _float_texts[i]
		var life: float = float(ft["life"]) - dt
		if life <= 0.0:
			_float_texts.remove_at(i)
			continue
		ft["life"] = life
		var pos: Vector2 = ft["pos"]
		pos.y -= 68.0 * dt
		ft["pos"] = pos

	queue_redraw()

	if _particles.is_empty() and _balloons.is_empty() and _float_texts.is_empty() and (not _victory_active or _balloons_spawned >= 18):
		set_process(false)


func _draw() -> void:
	# 1) Balloons
	for b in _balloons:
		var pos: Vector2 = b["pos"]
		var r: float = float(b["r"])
		var col: Color = b["color"]
		var s_len: float = float(b["string_len"])
		var phase: float = float(b["phase"])
		var tilt: float = sin(_time * float(b["sway_freq"]) + phase) * 0.14

		# Curvy white string
		var knot_pt := pos + Vector2(0.0, r * 1.16)
		var pts := PackedVector2Array()
		for s in range(6):
			var u: float = float(s) / 5.0
			var sx: float = sin(_time * 4.2 + phase + u * 4.2) * (5.0 * u)
			pts.append(knot_pt + Vector2(sx, u * s_len))
		draw_polyline(pts, Color(1.0, 1.0, 1.0, 0.78), 2.2, true)

		# Knot triangle
		var knot_poly := PackedVector2Array([
			knot_pt + Vector2(-5.5, 4.5),
			knot_pt + Vector2(5.5, 4.5),
			knot_pt + Vector2(0.0, -3.5)
		])
		draw_colored_polygon(knot_poly, col.darkened(0.18))

		# Elliptic cartoon balloon body + highlight sheen
		draw_set_transform(pos, tilt, Vector2(1.0, 1.16))
		draw_circle(Vector2.ZERO, r + 2.0, col.darkened(0.16))
		draw_circle(Vector2.ZERO, r, col)
		draw_circle(Vector2(-r * 0.32, -r * 0.32), r * 0.22, Color(1.0, 1.0, 1.0, 0.45))
		draw_circle(Vector2(-r * 0.16, -r * 0.50), r * 0.09, Color(1.0, 1.0, 1.0, 0.58))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 2) Confetti ribbons & 5-point stars
	for p in _particles:
		var pos: Vector2 = p["pos"]
		var sz: float = float(p["size"])
		var rot: float = float(p["rot"])
		var life: float = float(p["life"])
		var max_life: float = maxf(0.01, float(p["max_life"]))
		var alpha: float = clampf(life / minf(0.40, max_life), 0.0, 1.0)
		var col: Color = p["color"]
		col.a *= alpha
		var kind: String = str(p["kind"])
		if kind == "star":
			_draw_star_poly(pos, sz, rot, col)
		else:
			var w_flip: float = maxf(0.18, absf(cos(float(p["flip_phase"]))))
			draw_set_transform(pos, rot, Vector2(w_flip, 1.0))
			draw_rect(Rect2(-sz * 0.55, -sz * 0.28, sz * 1.1, sz * 0.56), col, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3) Floating "+1 🪙" pop texts
	if _font_bold != null:
		for ft in _float_texts:
			var pos: Vector2 = ft["pos"]
			var txt: String = str(ft["text"])
			var life: float = float(ft["life"])
			var max_life: float = maxf(0.01, float(ft["max_life"]))
			var alpha: float = clampf(life / (max_life * 0.45), 0.0, 1.0)
			var col: Color = ft["color"]
			col.a = alpha
			var outline_col := Color(0.24, 0.14, 0.02, alpha)
			var draw_pos := pos + Vector2(-34.0, 0.0)
			draw_string_outline(_font_bold, draw_pos, txt, HORIZONTAL_ALIGNMENT_CENTER, 68.0, 22, 6, outline_col)
			draw_string(_font_bold, draw_pos, txt, HORIZONTAL_ALIGNMENT_CENTER, 68.0, 22, col)


func _draw_star_poly(center: Vector2, outer_r: float, rot: float, col: Color) -> void:
	var inner_r: float = outer_r * 0.46
	var pts := PackedVector2Array()
	for i in range(10):
		var a: float = rot + (PI * float(i) / 5.0) - PI * 0.5
		var rad: float = outer_r if (i % 2 == 0) else inner_r
		pts.append(center + Vector2(cos(a) * rad, sin(a) * rad))
	draw_colored_polygon(pts, col)
