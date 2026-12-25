class_name WorldMapUI
extends Control

## ZekaKöprü 3D — Özgün "Dünyalar & Gezegenler" Dikey Macera Haritası
## Her dünya kendi pastel gezegen atmosferi, dev halkalı gezegeni, ay krateri kilitleri
## ve aktif ZekaKöprü kahramanımızla (Tilki Pati, Panda Pofuduk, Ejderha Alev, Robot Zeka...) canlanır!

signal level_selected(level_id: int, subject: String)
signal view_mode_changed(mode: String)
signal locked_step_tapped(prev_step_label: String)
signal burst_requested(global_pos: Vector2, count: int)

var _font_bold: Font
var _subject: String = "logic"
var _worlds: Array = []
var _academy_color: Color = Color("#6C5CE7")
var _selected_world_idx: int = 0
var _selected_world_id: String = ""

var _scroll: ScrollContainer
var _canvas: Control
var _space_bg: _PlanetOdysseyBg
var _buddy_bubble: Control
var _buddy_base_pos: Vector2 = Vector2.ZERO
var _last_buddy_char: String = ""
var _step_nodes: Array[Dictionary] = []
var _path_points: Array[Vector2] = []
var _canvas_height: float = 960.0
var _top_pad: float = 228.0
var _bottom_pad: float = 126.0
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _active_node_idx: int = 0

# Active world palette
var _sky_a: Color = Color("#D7F5E9")
var _sky_b: Color = Color("#BCE8FF")
var _planet_main: Color = Color("#2FA866")
var _planet_light: Color = Color("#8CE68A")
var _planet_ring: Color = Color("#FFD43B")
var _accent_col: Color = Color("#6C5CE7")
var _prop_type: String = "forest"


func setup(font_bold: Font) -> void:
	_font_bold = font_bold
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true

	_scroll = ScrollContainer.new()
	_scroll.scroll_deadzone = 8
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_scroll)

	_canvas = Control.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.custom_minimum_size = Vector2(540, 1080)
	_canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_canvas)

	_space_bg = _PlanetOdysseyBg.new()
	_space_bg.owner_map = self
	_space_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_space_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_space_bg)

	_buddy_bubble = Control.new()
	_buddy_bubble.size = Vector2(68, 68)
	_buddy_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_buddy_bubble)

	_scroll.resized.connect(_layout_path)
	set_process(false)


func set_top_bottom_padding(top_px: float, bottom_px: float) -> void:
	_top_pad = top_px
	_bottom_pad = bottom_px
	_layout_path()


func _apply_world_palette(w: Dictionary) -> void:
	var th: Dictionary = w.get("theme", {})
	_prop_type = str(th.get("prop_type", "forest"))
	_planet_main = th.get("card_color", Color("#2FA866"))
	_planet_light = th.get("cliff_highlight", _planet_main.lightened(0.35))
	_planet_ring = th.get("sun_color", Color("#FFD43B"))
	_accent_col = th.get("accent", UITheme.PRIMARY)

	match _prop_type:
		"forest":
			_sky_a = Color("#DDF7E8"); _sky_b = Color("#C2ECFF")
		"river":
			_sky_a = Color("#CCF0FF"); _sky_b = Color("#B8DEFF")
		"beach":
			_sky_a = Color("#FFF0D6"); _sky_b = Color("#FFD6B8")
		"meadow":
			_sky_a = Color("#E4F7DC"); _sky_b = Color("#F2E4FF")
		"clouds":
			_sky_a = Color("#ECE4FF"); _sky_b = Color("#D5C8FF")
		"desert":
			_sky_a = Color("#FFF3CF"); _sky_b = Color("#FFE0A8")
		"snow":
			_sky_a = Color("#E2F4FF"); _sky_b = Color("#C5E4FF")
		"volcano":
			_sky_a = Color("#FFE2DA"); _sky_b = Color("#E8D0FF")
		"crystal":
			_sky_a = Color("#D5FAF2"); _sky_b = Color("#D8DEFF")
		"castle":
			_sky_a = Color("#F4EEFF"); _sky_b = Color("#FFE8D1")
		"space":
			_sky_a = Color("#DDD6FF"); _sky_b = Color("#C2B8FF")
		"champion":
			_sky_a = Color("#FFF3CE"); _sky_b = Color("#E1D6FF")
		_:
			_sky_a = Color("#E4F2FF"); _sky_b = Color("#DCD4FF")


func set_worlds(subject: String, worlds: Array, academy_color: Color, keep_path_if_same: bool = false) -> void:
	var subj_changed: bool = (subject != _subject)
	_subject = subject
	_worlds = worlds.duplicate()
	_academy_color = academy_color
	if _worlds.is_empty():
		return

	var matched_idx: int = -1
	if keep_path_if_same and not subj_changed and _selected_world_id != "":
		for i in range(_worlds.size()):
			if str((_worlds[i] as Dictionary).get("id", "")) == _selected_world_id:
				matched_idx = i
				break

	if matched_idx >= 0:
		_selected_world_idx = matched_idx
	else:
		var next_id: int = SaveManager.get_next_playable_level_id_for(_subject)
		_selected_world_idx = 0
		for i in range(_worlds.size()):
			var lvls: Array = (_worlds[i] as Dictionary).get("levels", [])
			for lv in lvls:
				if int((lv as Dictionary)["id"]) == next_id:
					_selected_world_idx = i
					break
		_selected_world_id = str((_worlds[_selected_world_idx] as Dictionary).get("id", ""))

	_apply_world_palette(_worlds[_selected_world_idx])
	_rebuild_nodes()
	view_mode_changed.emit("path")
	call_deferred("_layout_path")
	call_deferred("_scroll_to_active_step")
	set_process(is_visible_in_tree())


func select_world_delta(delta: int) -> void:
	if _worlds.is_empty():
		return
	var next_idx: int = clampi(_selected_world_idx + delta, 0, _worlds.size() - 1)
	if next_idx == _selected_world_idx:
		return
	open_world_path(next_idx)


func get_current_world_index() -> int:
	return _selected_world_idx


func get_world_count() -> int:
	return _worlds.size()


func get_current_world() -> Dictionary:
	if _worlds.is_empty():
		return {}
	return _worlds[clampi(_selected_world_idx, 0, _worlds.size() - 1)]


func open_planets_view() -> void:
	view_mode_changed.emit("path")


func open_world_path(world_idx: int) -> void:
	if _worlds.is_empty():
		return
	_selected_world_idx = clampi(world_idx, 0, _worlds.size() - 1)
	_selected_world_id = str((_worlds[_selected_world_idx] as Dictionary).get("id", ""))
	_apply_world_palette(_worlds[_selected_world_idx])
	_rebuild_nodes()
	call_deferred("_layout_path")
	call_deferred("_scroll_to_active_step")
	set_process(is_visible_in_tree())


func is_in_path_view() -> bool:
	return true


func refresh_buddy() -> void:
	_last_buddy_char = ""
	_rebuild_buddy_avatar()


func refresh_current() -> void:
	if not _worlds.is_empty():
		_apply_world_palette(_worlds[clampi(_selected_world_idx, 0, _worlds.size() - 1)])
	_rebuild_nodes()
	call_deferred("_layout_path")
	call_deferred("_scroll_to_active_step")


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		set_process(is_visible_in_tree())


func _process(delta: float) -> void:
	_time += delta
	if _buddy_bubble != null and _buddy_bubble.visible:
		_buddy_bubble.position = _buddy_base_pos + Vector2(0.0, sin(_time * 2.8) * 5.0)
	_redraw_accum += delta
	if _space_bg != null and _redraw_accum >= 0.14:
		_redraw_accum = 0.0
		_space_bg.queue_redraw()


func _rebuild_buddy_avatar() -> void:
	if _buddy_bubble == null:
		return
	var cid: String = SaveManager.selected_char
	if cid == _last_buddy_char and _buddy_bubble.get_child_count() > 0:
		return
	_last_buddy_char = cid
	for c in _buddy_bubble.get_children():
		c.queue_free()
	var av: Control = UITheme.make_avatar_widget(cid, 66.0, UITheme.STAR_GOLD, 0.08)
	_buddy_bubble.add_child(av)


func _rebuild_nodes() -> void:
	for s in _step_nodes:
		var h: Control = s["holder"]
		h.queue_free()
	_step_nodes.clear()
	_active_node_idx = 0

	if _worlds.is_empty():
		return
	var w: Dictionary = _worlds[_selected_world_idx]
	var lvls: Array = w.get("levels", [])
	var count: int = lvls.size()
	if count == 0:
		return

	var unlocked_flags: Array[bool] = []
	var first_open_uncompleted: int = -1
	for i in range(count):
		var lv: Dictionary = lvls[i]
		var lid: int = int(lv["id"])
		var st: int = SaveManager.get_level_stars(lid)
		var is_unl: bool = (i == 0) or (st > 0)
		if not is_unl:
			var prev_id: int = int((lvls[i - 1] as Dictionary)["id"])
			if SaveManager.get_level_stars(prev_id) > 0:
				is_unl = true
		unlocked_flags.append(is_unl)
		if is_unl and st == 0 and first_open_uncompleted == -1:
			first_open_uncompleted = i
	if first_open_uncompleted == -1:
		first_open_uncompleted = maxi(0, count - 1)
	_active_node_idx = first_open_uncompleted

	for i in range(count):
		var lv: Dictionary = lvls[i]
		var lid: int = int(lv["id"])
		var st: int = SaveManager.get_level_stars(lid)
		var unlocked: bool = unlocked_flags[i]
		var is_active: bool = (i == first_open_uncompleted and st == 0)
		var disp_num: int = i + 1
		if _subject == "math":
			disp_num = lid - 100
		elif _subject == "logic":
			disp_num = lid - 300
		elif _subject == "preschool":
			disp_num = lid - 200
		else:
			disp_num = lid

		var holder := Control.new()
		holder.size = Vector2(148, 128)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_canvas.add_child(holder)

		var hit_btn := Button.new()
		hit_btn.flat = true
		hit_btn.focus_mode = Control.FOCUS_NONE
		hit_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		hit_btn.size = Vector2(96, 96)
		hit_btn.position = Vector2(26, 16)
		hit_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		hit_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		hit_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		hit_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		CelebrationFX.attach_button_juice(hit_btn)

		var lid_cap: int = lid
		var subj_cap: String = _subject
		var prev_lbl: String = "%d. adım" % i
		var unl_cap: bool = unlocked
		hit_btn.pressed.connect(func():
			if unl_cap:
				SoundFX.play_ui_click()
				burst_requested.emit(hit_btn.get_global_rect().get_center(), 14)
				level_selected.emit(lid_cap, subj_cap)
			else:
				SoundFX.play_wobble()
				_shake_holder(holder)
				locked_step_tapped.emit(prev_lbl)
		)
		holder.add_child(hit_btn)

		if is_active:
			var title_pill := PanelContainer.new()
			title_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tpsb := UITheme.card_box(Color(1, 1, 1, 0.96), 999, UITheme.BORDER_LIGHT, 1, 8, 12, 4)
			title_pill.add_theme_stylebox_override("panel", tpsb)
			var tlbl := Label.new()
			tlbl.text = str(lv.get("title", "Bölüm %d" % disp_num))
			tlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if _font_bold != null:
				tlbl.add_theme_font_override("font", _font_bold)
			tlbl.add_theme_font_size_override("font_size", 11)
			tlbl.add_theme_color_override("font_color", UITheme.PRIMARY)
			title_pill.add_child(tlbl)
			title_pill.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
			title_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
			title_pill.offset_top = -14
			title_pill.offset_bottom = 12
			holder.add_child(title_pill)

		_step_nodes.append({
			"holder": holder,
			"hit_btn": hit_btn,
			"center": Vector2.ZERO,
			"stars": st,
			"unlocked": unlocked,
			"is_active": is_active,
			"is_done": st > 0,
			"disp_num": disp_num,
			"title": str(lv.get("title", "")),
			"phase": float(i) * 1.1
		})

	_rebuild_buddy_avatar()
	_canvas.move_child(_buddy_bubble, _canvas.get_child_count() - 1)
	_layout_path()
	UITheme.make_scroll_pass(_canvas)


func _shake_holder(h: Control) -> void:
	var orig_x: float = h.position.x
	var tw: Tween = h.create_tween()
	tw.tween_property(h, "position:x", orig_x - 8.0, 0.05)
	tw.tween_property(h, "position:x", orig_x + 8.0, 0.06)
	tw.tween_property(h, "position:x", orig_x - 4.0, 0.05)
	tw.tween_property(h, "position:x", orig_x, 0.05)


func _layout_path() -> void:
	var w: float = _scroll.size.x if _scroll.size.x > 60.0 else 540.0
	var count: int = _step_nodes.size()
	var step_gap: float = 128.0
	var planet_space: float = 166.0
	_canvas_height = maxf(960.0, _top_pad + planet_space + float(maxi(0, count - 1)) * step_gap + 150.0 + _bottom_pad)
	_canvas.custom_minimum_size = Vector2(w, _canvas_height)
	_canvas.size = Vector2(w, _canvas_height)

	_path_points.clear()
	var cx: float = w * 0.50
	var offsets: Array[float] = [-28.0, 44.0, -34.0, 32.0, -18.0]
	for i in range(count):
		var offset_x: float = offsets[i % offsets.size()] * (w / 540.0)
		var px: float = cx + offset_x
		var py: float = _top_pad + planet_space + float(i) * step_gap
		_path_points.append(Vector2(px, py))
		var nd: Dictionary = _step_nodes[i]
		nd["center"] = Vector2(px, py)
		var holder: Control = nd["holder"]
		holder.position = Vector2(px - 74.0, py - 64.0)

	# Place our own hero companion floating beside the active planet node!
	if not _path_points.is_empty():
		var ap: Vector2 = _path_points[clampi(_active_node_idx, 0, _path_points.size() - 1)]
		var go_right: bool = (ap.x <= cx + 8.0)
		var bx: float = (ap.x + 86.0) if go_right else (ap.x - 154.0)
		bx = clampf(bx, 18.0, w - 86.0)
		_buddy_base_pos = Vector2(bx, ap.y - 36.0)
		_buddy_bubble.position = _buddy_base_pos
		_buddy_bubble.visible = true
	else:
		_buddy_bubble.visible = false

	if _space_bg != null:
		_space_bg.queue_redraw()


func _scroll_to_active_step() -> void:
	if _step_nodes.is_empty() or _scroll == null:
		return
	var idx: int = clampi(_active_node_idx, 0, _step_nodes.size() - 1)
	var cy: float = (_step_nodes[idx]["center"] as Vector2).y
	var target_y: int = maxi(0, int(cy - _scroll.size.y * 0.52))
	_scroll.scroll_vertical = mini(target_y, maxi(0, int(_canvas_height - _scroll.size.y)))


# ==================== ORIGINAL COSMIC PLANETS & ORBITS RENDERER ====================
class _PlanetOdysseyBg extends Control:
	var owner_map: WorldMapUI

	func _star_pts(c: Vector2, r_out: float, r_in: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in range(10):
			var r: float = r_out if (i % 2 == 0) else r_in
			var a: float = -PI * 0.5 + float(i) * PI / 5.0
			pts.append(c + Vector2(cos(a) * r, sin(a) * r))
		return pts

	func _draw_sparkle(pos: Vector2, r: float, col: Color) -> void:
		draw_colored_polygon(_star_pts(pos, r, r * 0.30), col)

	func _draw_ringed_planet(center: Vector2, radius: float, body_col: Color, hi_col: Color, ring_col: Color, tilt_rad: float = -0.24) -> void:
		# Soft ambient glow halo
		draw_circle(center, radius * 1.48, Color(hi_col.r, hi_col.g, hi_col.b, 0.20))
		draw_circle(center + Vector2(0, 8), radius * 1.05, Color(0.18, 0.20, 0.40, 0.14))
		# Back half of planetary ring
		var back_pts := PackedVector2Array()
		for i in range(25):
			var a: float = PI + float(i) * PI / 24.0
			var rx: float = radius * 1.82 * cos(a)
			var ry: float = radius * 0.46 * sin(a)
			back_pts.append(center + Vector2(rx * cos(tilt_rad) - ry * sin(tilt_rad), rx * sin(tilt_rad) + ry * cos(tilt_rad)))
		draw_polyline(back_pts, Color(ring_col.r, ring_col.g, ring_col.b, 0.60), maxf(5.0, radius * 0.22), true)
		# Planet sphere
		draw_circle(center, radius, body_col)
		draw_circle(center + Vector2(-radius * 0.24, -radius * 0.24), radius * 0.58, Color(hi_col.r, hi_col.g, hi_col.b, 0.50))
		# Stylized surface bands
		draw_line(center + Vector2(-radius * 0.72, -radius * 0.08), center + Vector2(radius * 0.72, -radius * 0.22), Color(1, 1, 1, 0.28), maxf(4.0, radius * 0.18), true)
		draw_line(center + Vector2(-radius * 0.58, radius * 0.28), center + Vector2(radius * 0.56, radius * 0.14), Color(0, 0, 0, 0.10), maxf(3.0, radius * 0.14), true)
		# Specular rim glint
		draw_circle(center + Vector2(-radius * 0.36, -radius * 0.38), radius * 0.16, Color(1, 1, 1, 0.62))
		# Front half of planetary ring
		var front_pts := PackedVector2Array()
		for i in range(25):
			var a: float = float(i) * PI / 24.0
			var rx: float = radius * 1.82 * cos(a)
			var ry: float = radius * 0.46 * sin(a)
			front_pts.append(center + Vector2(rx * cos(tilt_rad) - ry * sin(tilt_rad), rx * sin(tilt_rad) + ry * cos(tilt_rad)))
		draw_polyline(front_pts, ring_col, maxf(5.0, radius * 0.22), true)
		draw_polyline(front_pts, Color(1, 1, 1, 0.45), maxf(2.0, radius * 0.07), true)

	func _draw_moon_lock(center: Vector2) -> void:
		# Sculpted Silver Moon-Crater Locked Planet (completely original!)
		draw_circle(center + Vector2(0, 6), 31.0, Color(0.22, 0.22, 0.42, 0.16))
		draw_circle(center, 31.0, Color("#D6D8E6"))
		draw_circle(center + Vector2(-6, -7), 22.0, Color("#E7E9F4"))
		# Cute moon craters
		draw_circle(center + Vector2(-14, 10), 6.5, Color("#C0C3D4"))
		draw_circle(center + Vector2(16, -12), 5.2, Color("#C0C3D4"))
		draw_circle(center + Vector2(14, 14), 4.0, Color("#C0C3D4"))
		# Crisp lock icon
		draw_arc(center + Vector2(0, -3), 7.5, PI, TAU, 14, Color("#686B82"), 3.6, true)
		var lsb := StyleBoxFlat.new()
		lsb.bg_color = Color("#747890")
		lsb.set_corner_radius_all(5)
		draw_style_box(lsb, Rect2(center + Vector2(-10, -3), Vector2(20, 16)))
		draw_circle(center + Vector2(0, 4.5), 2.8, Color("#EAEBF4"))

	func _draw_star_crystal(pos: Vector2, sc: float, col: Color) -> void:
		draw_circle(pos, 18 * sc, Color(col.r, col.g, col.b, 0.18))
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0, -24 * sc), pos + Vector2(14 * sc, -4 * sc),
			pos + Vector2(0, 22 * sc), pos + Vector2(-14 * sc, -4 * sc)
		]), col)
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0, -24 * sc), pos + Vector2(5 * sc, -4 * sc), pos + Vector2(0, 22 * sc), pos + Vector2(-14 * sc, -4 * sc)
		]), Color(1, 1, 1, 0.32))

	func _draw() -> void:
		if owner_map == null:
			return
		var w: float = size.x
		var h: float = size.y
		var t: float = owner_map._time
		var base_y: float = owner_map._top_pad

		# Smooth vertical sky-gradient painted in soft horizontal bands
		var bands: int = 18
		for bi in range(bands):
			var f0: float = float(bi) / float(bands)
			var col: Color = owner_map._sky_a.lerp(owner_map._sky_b, f0)
			draw_rect(Rect2(0, h * f0, w, h / float(bands) + 2.0), col)

		# Large soft nebula aura circles + orbital guide rings
		draw_circle(Vector2(w * 0.18, base_y + 200), 170, Color(1, 1, 1, 0.22))
		draw_circle(Vector2(w * 0.84, base_y + 440), 195, Color(1, 1, 1, 0.20))
		draw_circle(Vector2(w * 0.24, base_y + 720), 160, Color(1, 1, 1, 0.18))
		draw_arc(Vector2(w * 0.50, base_y + 52), 185, 0.0, TAU, 48, Color(1, 1, 1, 0.38), 2.5, true)
		draw_arc(Vector2(w * 0.50, base_y + 380), 235, 0.0, TAU, 56, Color(1, 1, 1, 0.30), 2.0, true)

		# Twinkling pastel stars
		for i in range(26):
			var sx: float = fmod(float(i) * 197.3 + 42.0, w - 36.0) + 18.0
			var sy: float = fmod(float(i) * 143.7 + base_y + 20.0, h - base_y - 40.0) + base_y
			var tw: float = 0.5 + 0.5 * sin(t * 2.4 + float(i) * 1.1)
			if i % 3 == 0:
				_draw_sparkle(Vector2(sx, sy), 5.5 + tw * 3.5, Color(1, 1, 1, 0.65 + tw * 0.30))
			else:
				draw_circle(Vector2(sx, sy), 2.5 + tw * 1.8, Color(1, 1, 1, 0.55 + tw * 0.35))

		# Giant World Planet centerpiece at top of the stardust bridge!
		var hero_planet_c := Vector2(w * 0.50, base_y + 56.0)
		_draw_ringed_planet(hero_planet_c, 58.0, owner_map._planet_main, owner_map._planet_light, owner_map._planet_ring, -0.22)
		# Two tiny orbiting moons
		var m1_a: float = t * 0.75
		var m1_pos := hero_planet_c + Vector2(cos(m1_a) * 116.0, sin(m1_a) * 28.0)
		draw_circle(m1_pos, 10.0, Color("#FFFFFF"))
		draw_circle(m1_pos + Vector2(-3, -3), 4.0, Color("#E9ECEF"))

		# Flanking Mini Planets & Star Crystals (100% original Worlds & Planets aesthetic!)
		_draw_ringed_planet(Vector2(w * 0.16, base_y + 240), 28.0, Color("#FF8FAB"), Color("#FFD6E0"), Color("#FFE066"), 0.25)
		_draw_ringed_planet(Vector2(w * 0.84, base_y + 260), 24.0, Color("#56CCF2"), Color("#D0F4FF"), Color("#FFFFFF"), -0.32)
		_draw_star_crystal(Vector2(w * 0.88, base_y + 150), 0.9, Color("#74C0FC"))
		_draw_star_crystal(Vector2(w * 0.10, base_y + 420), 1.0, Color("#B197FC"))
		_draw_ringed_planet(Vector2(w * 0.82, base_y + 590), 30.0, Color("#FFA94D"), Color("#FFE8CC"), Color("#FFFFFF"), 0.18)
		_draw_star_crystal(Vector2(w * 0.18, base_y + 660), 0.95, Color("#63E6BE"))

		# Stardust Orbital Bridge Path connecting Planet -> every level node
		if not owner_map._path_points.is_empty():
			var pts := PackedVector2Array()
			pts.append(hero_planet_c + Vector2(0, 56))
			for i in range(owner_map._path_points.size()):
				var p1: Vector2 = owner_map._path_points[i]
				var p0: Vector2 = pts[pts.size() - 1]
				for s in range(1, 13):
					var f: float = float(s) / 12.0
					var sy: float = lerpf(p0.y, p1.y, f)
					var sx: float = lerpf(p0.x, p1.x, 0.5 - 0.5 * cos(f * PI))
					pts.append(Vector2(sx, sy))
			var last_pt: Vector2 = owner_map._path_points[owner_map._path_points.size() - 1]
			pts.append(last_pt + Vector2(6, 125))

			# Glowing soft orbital ribbon
			draw_polyline(pts, Color(1, 1, 1, 0.45), 44.0, true)
			draw_polyline(pts, Color("#FFF7E0"), 32.0, true)
			draw_polyline(pts, Color("#FFFFFF"), 12.0, true)

		# Level Planet Nodes along the Stardust Path
		for nd in owner_map._step_nodes:
			var center: Vector2 = nd["center"]
			var is_done: bool = bool(nd["is_done"])
			var is_active: bool = bool(nd["is_active"])
			var unlocked: bool = bool(nd["unlocked"])
			var stars: int = int(nd["stars"])

			if is_done:
				draw_circle(center + Vector2(0, 5), 37.0, Color(0.18, 0.36, 0.28, 0.18))
				draw_circle(center, 37.0, UITheme.SUCCESS_GREEN)
				draw_circle(center, 31.0, Color.WHITE)
				draw_colored_polygon(PackedVector2Array([
					center + Vector2(-9, -14), center + Vector2(15, 0), center + Vector2(-9, 14)
				]), Color("#1D8F52"))
				var star_offs: Array[Vector2] = [Vector2(-24, -36), Vector2(0, -46), Vector2(24, -36)]
				for si in range(3):
					var sp := center + star_offs[si]
					if si < stars:
						draw_colored_polygon(_star_pts(sp + Vector2(0, 1.5), 11.5, 5.5), Color("#E69200"))
						draw_colored_polygon(_star_pts(sp, 11.0, 5.2), UITheme.STAR_GOLD)
					else:
						draw_colored_polygon(_star_pts(sp, 10.0, 4.8), UITheme.STAR_EMPTY)

			elif is_active:
				# Pulsing Saturn-Ringed Purple Active Planet Node!
				var pulse: float = 0.5 + 0.5 * sin(t * 3.8)
				draw_circle(center, 54.0 + pulse * 6.0, Color(0.42, 0.36, 0.91, 0.14 + pulse * 0.08))
				# Back tilted gold ring
				var b_ring := PackedVector2Array()
				var f_ring := PackedVector2Array()
				for ri in range(21):
					var ang_b: float = PI + float(ri) * PI / 20.0
					var ang_f: float = float(ri) * PI / 20.0
					b_ring.append(center + Vector2(cos(ang_b) * 58.0 * cos(-0.2) - sin(ang_b) * 16.0 * sin(-0.2), cos(ang_b) * 58.0 * sin(-0.2) + sin(ang_b) * 16.0 * cos(-0.2)))
					f_ring.append(center + Vector2(cos(ang_f) * 58.0 * cos(-0.2) - sin(ang_f) * 16.0 * sin(-0.2), cos(ang_f) * 58.0 * sin(-0.2) + sin(ang_f) * 16.0 * cos(-0.2)))
				draw_polyline(b_ring, Color(1.0, 0.83, 0.23, 0.55), 8.0, true)
				draw_circle(center + Vector2(0, 5), 39.0, Color(0.24, 0.18, 0.56, 0.22))
				draw_circle(center, 39.0, UITheme.PRIMARY)
				draw_circle(center, 33.0, Color.WHITE)
				draw_polyline(f_ring, UITheme.STAR_GOLD, 6.5, true)
				if owner_map._font_bold != null:
					var txt: String = str(nd["disp_num"])
					var fsz: int = 28 if txt.length() <= 2 else 22
					var tsz: Vector2 = owner_map._font_bold.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
					draw_string(owner_map._font_bold, center + Vector2(-tsz.x * 0.5, fsz * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, UITheme.PRIMARY)

			elif unlocked:
				draw_circle(center + Vector2(0, 4), 34.0, Color(0.20, 0.24, 0.44, 0.16))
				draw_circle(center, 34.0, Color("#B4C9FF"))
				draw_circle(center, 29.0, Color.WHITE)
				if owner_map._font_bold != null:
					var txt2: String = str(nd["disp_num"])
					var fsz2: int = 24 if txt2.length() <= 2 else 19
					var tsz2: Vector2 = owner_map._font_bold.get_string_size(txt2, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz2)
					draw_string(owner_map._font_bold, center + Vector2(-tsz2.x * 0.5, fsz2 * 0.36), txt2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz2, UITheme.TEXT_DARK)
			else:
				_draw_moon_lock(center)
