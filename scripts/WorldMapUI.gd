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
var _hero_planet_pos: Vector2 = Vector2(270.0, 290.0)
var _next_portal_pos: Vector2 = Vector2.ZERO
var _prev_portal_pos: Vector2 = Vector2.ZERO
var _has_next_portal: bool = false
var _has_prev_portal: bool = false
var _next_portal_color: Color = Color("#38BDF8")
var _prev_portal_color: Color = Color("#A78BFA")
var _world_title_pill: PanelContainer
var _world_title_lbl: Label
var _next_portal_holder: Control
var _next_portal_btn: Button
var _next_portal_pill: PanelContainer
var _next_portal_lbl: Label
var _prev_portal_holder: Control
var _prev_portal_btn: Button
var _prev_portal_pill: PanelContainer
var _prev_portal_lbl: Label
var _canvas_height: float = 960.0
var _top_pad: float = 228.0
var _bottom_pad: float = 126.0
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _active_node_idx: int = 0

# Active world palette (Rich Deep Galaxy)
var _sky_a: Color = Color("#0B1333")
var _sky_mid: Color = Color("#182962")
var _sky_b: Color = Color("#123B5E")
var _nebula_a: Color = Color("#2ED573")
var _nebula_b: Color = Color("#7C5CFF")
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

	# Integrated cosmic world title badge (replaces old top floating bar)
	_world_title_pill = PanelContainer.new()
	_world_title_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_title_pill.add_theme_stylebox_override("panel", UITheme.card_box(Color(0.08, 0.11, 0.28, 0.88), 999, Color(0.75, 0.82, 1.0, 0.50), 2, 10, 18, 6))
	_world_title_lbl = Label.new()
	_world_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_bold != null:
		_world_title_lbl.add_theme_font_override("font", _font_bold)
	_world_title_lbl.add_theme_font_size_override("font_size", 15)
	_world_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_world_title_pill.add_child(_world_title_lbl)
	_canvas.add_child(_world_title_pill)

	# Top Previous-Universe Return Portal (shown on worlds 2..12)
	_prev_portal_holder = Control.new()
	_prev_portal_holder.size = Vector2(220, 118)
	_prev_portal_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prev_portal_holder.visible = false
	_prev_portal_btn = Button.new()
	_prev_portal_btn.flat = true
	_prev_portal_btn.focus_mode = Control.FOCUS_NONE
	_prev_portal_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	_prev_portal_btn.size = Vector2(104, 92)
	_prev_portal_btn.position = Vector2(58, 0)
	_prev_portal_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_prev_portal_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_prev_portal_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	_prev_portal_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_prev_portal_btn.pressed.connect(func():
		if _has_prev_portal:
			SoundFX.play_ui_click()
			burst_requested.emit(_prev_portal_btn.get_global_rect().get_center(), 18)
			open_world_path(_selected_world_idx - 1, true)
	)
	CelebrationFX.attach_button_juice(_prev_portal_btn)
	_prev_portal_holder.add_child(_prev_portal_btn)
	_prev_portal_pill = PanelContainer.new()
	_prev_portal_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prev_portal_pill.add_theme_stylebox_override("panel", UITheme.card_box(Color(0.10, 0.12, 0.30, 0.90), 999, Color(0.75, 0.80, 1.0, 0.55), 1, 6, 12, 4))
	_prev_portal_lbl = Label.new()
	_prev_portal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prev_portal_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_bold != null:
		_prev_portal_lbl.add_theme_font_override("font", _font_bold)
	_prev_portal_lbl.add_theme_font_size_override("font_size", 12)
	_prev_portal_lbl.add_theme_color_override("font_color", Color("#E9ECFF"))
	_prev_portal_pill.add_child(_prev_portal_lbl)
	_prev_portal_pill.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prev_portal_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prev_portal_pill.offset_top = -30
	_prev_portal_pill.offset_bottom = -2
	_prev_portal_holder.add_child(_prev_portal_pill)
	_canvas.add_child(_prev_portal_holder)

	# Bottom Next-Universe Portal ("Evren Kapısı") seamlessly continuing the path
	_next_portal_holder = Control.new()
	_next_portal_holder.size = Vector2(300, 168)
	_next_portal_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_next_portal_btn = Button.new()
	_next_portal_btn.flat = true
	_next_portal_btn.focus_mode = Control.FOCUS_NONE
	_next_portal_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	_next_portal_btn.size = Vector2(138, 126)
	_next_portal_btn.position = Vector2(81, 0)
	_next_portal_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_next_portal_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_next_portal_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	_next_portal_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_next_portal_btn.pressed.connect(func():
		if _has_next_portal:
			SoundFX.play_hero_cheer()
			burst_requested.emit(_next_portal_btn.get_global_rect().get_center(), 24)
			open_world_path(_selected_world_idx + 1, true)
		else:
			SoundFX.play_hero_cheer()
			burst_requested.emit(_next_portal_btn.get_global_rect().get_center(), 32)
	)
	CelebrationFX.attach_button_juice(_next_portal_btn)
	_next_portal_holder.add_child(_next_portal_btn)
	_next_portal_pill = PanelContainer.new()
	_next_portal_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_next_portal_pill.add_theme_stylebox_override("panel", UITheme.card_box(Color(0.11, 0.08, 0.30, 0.94), 999, UITheme.STAR_GOLD, 2, 12, 16, 7))
	_next_portal_lbl = Label.new()
	_next_portal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_next_portal_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_bold != null:
		_next_portal_lbl.add_theme_font_override("font", _font_bold)
	_next_portal_lbl.add_theme_font_size_override("font_size", 13)
	_next_portal_lbl.add_theme_color_override("font_color", Color("#FFF8DB"))
	_next_portal_pill.add_child(_next_portal_lbl)
	_next_portal_pill.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_next_portal_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_next_portal_pill.offset_top = -38
	_next_portal_pill.offset_bottom = 0
	_next_portal_holder.add_child(_next_portal_pill)
	_canvas.add_child(_next_portal_holder)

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
			_sky_a = Color("#0B1333"); _sky_mid = Color("#182962"); _sky_b = Color("#123B5E")
			_nebula_a = Color("#2ED573"); _nebula_b = Color("#7C5CFF")
		"river":
			_sky_a = Color("#081633"); _sky_mid = Color("#113068"); _sky_b = Color("#164F7D")
			_nebula_a = Color("#38D9FF"); _nebula_b = Color("#6C5CE7")
		"beach":
			_sky_a = Color("#1A0E38"); _sky_mid = Color("#371D63"); _sky_b = Color("#5A2C68")
			_nebula_a = Color("#FF8A5B"); _nebula_b = Color("#FFD166")
		"meadow":
			_sky_a = Color("#111138"); _sky_mid = Color("#271D63"); _sky_b = Color("#1E4468")
			_nebula_a = Color("#69DB7C"); _nebula_b = Color("#E879F9")
		"clouds":
			_sky_a = Color("#140F3D"); _sky_mid = Color("#2D1F6E"); _sky_b = Color("#452A82")
			_nebula_a = Color("#A78BFA"); _nebula_b = Color("#60A5FA")
		"desert":
			_sky_a = Color("#1C1030"); _sky_mid = Color("#422056"); _sky_b = Color("#633158")
			_nebula_a = Color("#FFB703"); _nebula_b = Color("#FF6B6B")
		"snow":
			_sky_a = Color("#0B1838"); _sky_mid = Color("#18356E"); _sky_b = Color("#244F8C")
			_nebula_a = Color("#74C0FC"); _nebula_b = Color("#C084FC")
		"volcano":
			_sky_a = Color("#1E0A26"); _sky_mid = Color("#47143A"); _sky_b = Color("#691F38")
			_nebula_a = Color("#FF6B35"); _nebula_b = Color("#D946EF")
		"crystal":
			_sky_a = Color("#0A1A36"); _sky_mid = Color("#183466"); _sky_b = Color("#262D72")
			_nebula_a = Color("#2DD4BF"); _nebula_b = Color("#818CF8")
		"castle":
			_sky_a = Color("#140D34"); _sky_mid = Color("#2E1B5E"); _sky_b = Color("#48256E")
			_nebula_a = Color("#F59E0B"); _nebula_b = Color("#A855F7")
		"space":
			_sky_a = Color("#070A21"); _sky_mid = Color("#17134A"); _sky_b = Color("#2B1B68")
			_nebula_a = Color("#38BDF8"); _nebula_b = Color("#F472B6")
		"champion":
			_sky_a = Color("#130D36"); _sky_mid = Color("#2D1C66"); _sky_b = Color("#47287D")
			_nebula_a = Color("#FACC15"); _nebula_b = Color("#A78BFA")
		_:
			_sky_a = Color("#0D1538"); _sky_mid = Color("#1D2766"); _sky_b = Color("#2B2A70")
			_nebula_a = Color("#60A5FA"); _nebula_b = Color("#C084FC")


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


func open_world_path(world_idx: int, scroll_to_top: bool = false) -> void:
	if _worlds.is_empty():
		return
	_selected_world_idx = clampi(world_idx, 0, _worlds.size() - 1)
	_selected_world_id = str((_worlds[_selected_world_idx] as Dictionary).get("id", ""))
	_apply_world_palette(_worlds[_selected_world_idx])
	_rebuild_nodes()
	call_deferred("_layout_path")
	if scroll_to_top:
		call_deferred("_scroll_to_top")
	else:
		call_deferred("_scroll_to_active_step")
	set_process(is_visible_in_tree())


func _scroll_to_top() -> void:
	if _scroll != null:
		_scroll.scroll_vertical = 0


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
	if _world_title_pill != null:
		_canvas.move_child(_world_title_pill, _canvas.get_child_count() - 1)
	if _prev_portal_holder != null:
		_canvas.move_child(_prev_portal_holder, _canvas.get_child_count() - 1)
	if _next_portal_holder != null:
		_canvas.move_child(_next_portal_holder, _canvas.get_child_count() - 1)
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
	var step_gap: float = 138.0
	var cx: float = w * 0.50

	_has_prev_portal = (_selected_world_idx > 0 and _worlds.size() > 1)
	_has_next_portal = (_selected_world_idx < _worlds.size() - 1 and _worlds.size() > 1)

	if _has_prev_portal:
		var pw: Dictionary = _worlds[_selected_world_idx - 1]
		var pth: Dictionary = pw.get("theme", {})
		_prev_portal_color = pth.get("card_color", Color("#A78BFA"))
		_prev_portal_pos = Vector2(cx, _top_pad + 48.0)
		_hero_planet_pos = Vector2(cx, _top_pad + 206.0)
	else:
		_prev_portal_pos = Vector2.ZERO
		_hero_planet_pos = Vector2(cx, _top_pad + 78.0)

	if _has_next_portal:
		var nw: Dictionary = _worlds[_selected_world_idx + 1]
		var nth: Dictionary = nw.get("theme", {})
		_next_portal_color = nth.get("card_color", Color("#38BDF8"))
	else:
		_next_portal_color = UITheme.STAR_GOLD

	# Update integrated world title badge just below the hero planet
	if _world_title_pill != null and not _worlds.is_empty():
		var cw: Dictionary = _worlds[clampi(_selected_world_idx, 0, _worlds.size() - 1)]
		_world_title_lbl.text = "%s %s  •  %d/%d" % [str(cw.get("icon", "🌍")), str(cw.get("name", "")), _selected_world_idx + 1, _worlds.size()]
		var psz: Vector2 = _world_title_pill.get_combined_minimum_size()
		_world_title_pill.size = psz
		_world_title_pill.position = Vector2(cx - psz.x * 0.5, _hero_planet_pos.y + 72.0)
		_world_title_pill.visible = true

	var first_node_y: float = _hero_planet_pos.y + 178.0
	_path_points.clear()
	for i in range(count):
		var offset_x: float = sin(float(i) * 1.08 - 0.55) * 58.0 * (w / 540.0)
		var px: float = cx + offset_x
		var py: float = first_node_y + float(i) * step_gap
		_path_points.append(Vector2(px, py))
		var nd: Dictionary = _step_nodes[i]
		nd["center"] = Vector2(px, py)
		var holder: Control = nd["holder"]
		holder.position = Vector2(px - 74.0, py - 64.0)

	# Bottom Evren Kapısı positioned seamlessly along the sinusoidal path curve
	var portal_x: float = cx + sin(float(count) * 1.08 - 0.55) * 44.0 * (w / 540.0)
	var last_y: float = _path_points[_path_points.size() - 1].y if not _path_points.is_empty() else first_node_y
	_next_portal_pos = Vector2(portal_x, last_y + 168.0)

	if _prev_portal_holder != null:
		_prev_portal_holder.visible = _has_prev_portal
		if _has_prev_portal:
			var pw2: Dictionary = _worlds[_selected_world_idx - 1]
			_prev_portal_lbl.text = "← %s %s (%d/%d)" % [str(pw2.get("icon", "🌍")), str(pw2.get("name", "")), _selected_world_idx, _worlds.size()]
			_prev_portal_holder.position = Vector2(_prev_portal_pos.x - 110.0, _prev_portal_pos.y - 42.0)

	if _next_portal_holder != null:
		_next_portal_holder.visible = true
		if _has_next_portal:
			var nw2: Dictionary = _worlds[_selected_world_idx + 1]
			_next_portal_lbl.text = "🌀 Evren Kapısı  →  %s %s (%d/%d)" % [str(nw2.get("icon", "🌍")), str(nw2.get("name", "")), _selected_world_idx + 2, _worlds.size()]
		else:
			_next_portal_lbl.text = "👑 Galaksi Zirvesi • Tüm Evrenler"
		_next_portal_holder.position = Vector2(_next_portal_pos.x - 150.0, _next_portal_pos.y - 58.0)

	_canvas_height = maxf(960.0, _next_portal_pos.y + 150.0 + _bottom_pad)
	_canvas.custom_minimum_size = Vector2(w, _canvas_height)
	_canvas.size = Vector2(w, _canvas_height)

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

	func _catmull_rom(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, u: float) -> Vector2:
		var u2: float = u * u
		var u3: float = u2 * u
		return 0.5 * (
			(2.0 * p1) +
			(-p0 + p2) * u +
			(2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 +
			(-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
		)

	func _draw_nebula_cloud(center: Vector2, spread: float, col: Color) -> void:
		draw_circle(center, spread * 1.15, Color(col.r, col.g, col.b, 0.06))
		draw_circle(center + Vector2(-spread * 0.45, spread * 0.18), spread * 0.82, Color(col.r, col.g, col.b, 0.09))
		draw_circle(center + Vector2(spread * 0.42, -spread * 0.22), spread * 0.76, Color(col.r, col.g, col.b, 0.10))
		draw_circle(center + Vector2(spread * 0.08, spread * 0.06), spread * 0.54, Color(col.r, col.g, col.b, 0.11))

	func _draw_shooting_star(head: Vector2, dir: Vector2, length_px: float, col: Color) -> void:
		var tail: Vector2 = head - dir.normalized() * length_px
		for si in range(6):
			var f0: float = float(si) / 6.0
			var f1: float = float(si + 1) / 6.0
			var p0: Vector2 = head.lerp(tail, f0)
			var p1: Vector2 = head.lerp(tail, f1)
			var alpha: float = (1.0 - f0) * 0.65
			draw_line(p0, p1, Color(col.r, col.g, col.b, alpha), maxf(1.2, (1.0 - f0) * 3.8), true)
		_draw_sparkle(head, 5.5, Color(1.0, 1.0, 1.0, 0.92))

	func _draw_ringed_planet(center: Vector2, radius: float, body_col: Color, hi_col: Color, ring_col: Color, tilt_rad: float = -0.24) -> void:
		# Layered cosmic atmospheric glow
		draw_circle(center, radius * 1.72, Color(body_col.r, body_col.g, body_col.b, 0.11))
		draw_circle(center, radius * 1.38, Color(hi_col.r, hi_col.g, hi_col.b, 0.18))
		draw_circle(center, radius * 1.15, Color(hi_col.r, hi_col.g, hi_col.b, 0.24))
		# Back half of planetary ring (glow + main)
		var back_pts := PackedVector2Array()
		for i in range(29):
			var a: float = PI + float(i) * PI / 28.0
			var rx: float = radius * 1.88 * cos(a)
			var ry: float = radius * 0.48 * sin(a)
			back_pts.append(center + Vector2(rx * cos(tilt_rad) - ry * sin(tilt_rad), rx * sin(tilt_rad) + ry * cos(tilt_rad)))
		var ring_w: float = maxf(6.0, radius * 0.23)
		draw_polyline(back_pts, Color(ring_col.r, ring_col.g, ring_col.b, 0.30), ring_w * 1.65, true)
		draw_polyline(back_pts, Color(ring_col.r, ring_col.g, ring_col.b, 0.72), ring_w, true)
		# Vivid 3D shaded planet sphere
		draw_circle(center, radius, body_col.darkened(0.28))
		draw_circle(center + Vector2(-radius * 0.12, -radius * 0.12), radius * 0.88, body_col)
		draw_circle(center + Vector2(-radius * 0.28, -radius * 0.28), radius * 0.56, Color(hi_col.r, hi_col.g, hi_col.b, 0.62))
		# Stylized glowing atmospheric bands
		draw_line(center + Vector2(-radius * 0.72, -radius * 0.08), center + Vector2(radius * 0.72, -radius * 0.22), Color(1, 1, 1, 0.30), maxf(4.0, radius * 0.16), true)
		draw_line(center + Vector2(-radius * 0.58, radius * 0.28), center + Vector2(radius * 0.54, radius * 0.14), Color(0, 0, 0, 0.18), maxf(3.0, radius * 0.13), true)
		# Bright top-left specular glint
		draw_circle(center + Vector2(-radius * 0.36, -radius * 0.38), radius * 0.17, Color(1, 1, 1, 0.78))
		draw_circle(center + Vector2(-radius * 0.18, -radius * 0.54), radius * 0.07, Color(1, 1, 1, 0.55))
		# Luminous rim outline so planet pops crisply against deep space
		draw_arc(center, radius, 0.0, TAU, 48, Color(hi_col.lightened(0.28).r, hi_col.lightened(0.28).g, hi_col.lightened(0.28).b, 0.68), maxf(2.0, radius * 0.045), true)
		# Front half of planetary ring (glow + main + specular edge)
		var front_pts := PackedVector2Array()
		for i in range(29):
			var a: float = float(i) * PI / 28.0
			var rx: float = radius * 1.88 * cos(a)
			var ry: float = radius * 0.48 * sin(a)
			front_pts.append(center + Vector2(rx * cos(tilt_rad) - ry * sin(tilt_rad), rx * sin(tilt_rad) + ry * cos(tilt_rad)))
		draw_polyline(front_pts, Color(ring_col.r, ring_col.g, ring_col.b, 0.34), ring_w * 1.65, true)
		draw_polyline(front_pts, ring_col, ring_w, true)
		draw_polyline(front_pts, Color(1, 1, 1, 0.62), maxf(2.0, radius * 0.075), true)

	func _draw_moon_lock(center: Vector2) -> void:
		# Luminous Silver Moon-Crater Locked Planet (high contrast on deep galaxy!)
		draw_circle(center, 40.0, Color(0.75, 0.82, 1.0, 0.20))
		draw_circle(center + Vector2(0, 5), 32.0, Color(0.05, 0.06, 0.16, 0.35))
		draw_circle(center, 31.5, Color("#CBD2E8"))
		draw_circle(center + Vector2(-5, -6), 23.0, Color("#EEF1FA"))
		draw_arc(center, 31.5, 0.0, TAU, 36, Color(1, 1, 1, 0.55), 1.8, true)
		# Cute moon craters
		draw_circle(center + Vector2(-14, 10), 6.2, Color("#B4BCD6"))
		draw_circle(center + Vector2(15, -11), 5.0, Color("#B4BCD6"))
		draw_circle(center + Vector2(13, 14), 4.0, Color("#B4BCD6"))
		# Crisp dark lock icon
		draw_arc(center + Vector2(0, -3), 7.5, PI, TAU, 14, Color("#4B4F75"), 3.8, true)
		var lsb := StyleBoxFlat.new()
		lsb.bg_color = Color("#4B4F75")
		lsb.set_corner_radius_all(5)
		draw_style_box(lsb, Rect2(center + Vector2(-10, -3), Vector2(20, 16)))
		draw_circle(center + Vector2(0, 4.5), 2.8, Color("#F4F6FF"))

	func _draw_universe_portal(center: Vector2, radius: float, core_col: Color, accent_col: Color, t: float, is_summit: bool) -> void:
		var pulse: float = 0.5 + 0.5 * sin(t * 3.2)
		# Multi-layer vortex outer aura
		draw_circle(center, radius * (1.85 + pulse * 0.12), Color(core_col.r, core_col.g, core_col.b, 0.12))
		draw_circle(center, radius * (1.48 + pulse * 0.08), Color(accent_col.r, accent_col.g, accent_col.b, 0.20))
		draw_circle(center, radius * 1.18, Color(core_col.r, core_col.g, core_col.b, 0.30))

		# Outer counter-rotating energy arcs
		for ai in range(4):
			var a0: float = t * 1.35 + float(ai) * (TAU / 4.0)
			draw_arc(center, radius * 1.24, a0, a0 + 0.95, 16, Color(accent_col.r, accent_col.g, accent_col.b, 0.78), 4.5, true)
			var b0: float = -t * 1.85 + float(ai) * (TAU / 4.0) + 0.35
			draw_arc(center, radius * 1.06, b0, b0 + 0.72, 14, Color(1, 1, 1, 0.72), 3.2, true)

		# Deep swirling wormhole disc tinted with destination world color
		draw_circle(center, radius, core_col.darkened(0.55))
		draw_circle(center, radius * 0.84, core_col.darkened(0.20))
		draw_circle(center, radius * 0.62, core_col)
		draw_circle(center, radius * 0.38, core_col.lightened(0.42))
		draw_circle(center, radius * 0.18, Color(1, 1, 1, 0.92))

		# Golden/luminous portal frame ring
		draw_arc(center, radius, 0.0, TAU, 48, accent_col, maxf(4.0, radius * 0.11), true)
		draw_arc(center, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.62), 2.0, true)

		# Center sparkle or summit crown
		if is_summit:
			draw_colored_polygon(_star_pts(center, radius * 0.44, radius * 0.21), Color("#FFD43B"))
			draw_colored_polygon(_star_pts(center, radius * 0.24, radius * 0.11), Color("#FFF9DB"))
		else:
			_draw_sparkle(center, radius * 0.32 + pulse * 3.0, Color.WHITE)

		# Two orbiting portal sparks
		for oi in range(2):
			var oa: float = t * (2.2 if oi == 0 else -1.7) + float(oi) * PI
			var op: Vector2 = center + Vector2(cos(oa) * (radius * 1.38), sin(oa) * (radius * 1.38))
			_draw_sparkle(op, 6.0 if oi == 0 else 4.5, Color("#FFF3BF") if oi == 0 else Color("#A5F3FC"))

	func _draw_star_crystal(pos: Vector2, sc: float, col: Color) -> void:
		draw_circle(pos, 26.0 * sc, Color(col.r, col.g, col.b, 0.18))
		draw_circle(pos, 18.0 * sc, Color(col.r, col.g, col.b, 0.28))
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0, -24 * sc), pos + Vector2(14 * sc, -4 * sc),
			pos + Vector2(0, 22 * sc), pos + Vector2(-14 * sc, -4 * sc)
		]), col)
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0, -24 * sc), pos + Vector2(5 * sc, -4 * sc), pos + Vector2(0, 22 * sc), pos + Vector2(-14 * sc, -4 * sc)
		]), Color(1, 1, 1, 0.42))

	func _draw() -> void:
		if owner_map == null:
			return
		var w: float = size.x
		var h: float = size.y
		var t: float = owner_map._time
		var base_y: float = owner_map._top_pad

		# Smooth 3-stop deep galaxy vertical gradient (28 bands)
		var bands: int = 28
		for bi in range(bands):
			var f0: float = float(bi) / float(bands)
			var col: Color
			if f0 < 0.5:
				col = owner_map._sky_a.lerp(owner_map._sky_mid, f0 * 2.0)
			else:
				col = owner_map._sky_mid.lerp(owner_map._sky_b, (f0 - 0.5) * 2.0)
			draw_rect(Rect2(0, h * f0, w, h / float(bands) + 2.0), col)

		# Diagonal Milky Way nebula clouds & cosmic dust
		_draw_nebula_cloud(Vector2(w * 0.22, base_y + 160.0), 155.0, owner_map._nebula_a)
		_draw_nebula_cloud(Vector2(w * 0.78, base_y + 380.0), 175.0, owner_map._nebula_b)
		_draw_nebula_cloud(Vector2(w * 0.28, base_y + 620.0), 160.0, owner_map._nebula_b.lightened(0.18))
		_draw_nebula_cloud(Vector2(w * 0.72, base_y + 840.0), 150.0, owner_map._nebula_a.lightened(0.12))
		_draw_nebula_cloud(Vector2(w * 0.50, base_y + 290.0), 190.0, Color("#7C9EFF"))

		# Delicate starry orbital guide rings
		draw_arc(Vector2(w * 0.50, base_y + 64.0), 195.0, 0.0, TAU, 56, Color(0.78, 0.85, 1.0, 0.16), 2.0, true)
		draw_arc(Vector2(w * 0.50, base_y + 420.0), 255.0, 0.0, TAU, 64, Color(0.78, 0.85, 1.0, 0.13), 1.8, true)

		# Dense colorful twinkling starfield (76 stars)
		var star_cols: Array[Color] = [Color.WHITE, Color("#FFF3BF"), Color("#A5F3FC"), Color("#FFD6EC")]
		for i in range(76):
			var sx: float = fmod(float(i) * 197.3 + 31.0, maxf(1.0, w - 20.0)) + 10.0
			var sy: float = fmod(float(i) * 143.7 + 19.0, maxf(1.0, h - 24.0)) + 12.0
			var tw: float = 0.5 + 0.5 * sin(t * (1.8 + float(i % 4) * 0.45) + float(i) * 1.17)
			var base_sc: Color = star_cols[i % star_cols.size()]
			var scol := Color(base_sc.r, base_sc.g, base_sc.b, 0.35 + tw * 0.62)
			if i % 9 == 0:
				_draw_sparkle(Vector2(sx, sy), 6.2 + tw * 3.8, scol)
			elif i % 13 == 0:
				draw_colored_polygon(_star_pts(Vector2(sx, sy), 4.6 + tw * 2.2, 2.0 + tw * 0.9), scol)
			else:
				draw_circle(Vector2(sx, sy), 1.3 + float(i % 3) * 0.65 + tw * 0.8, scol)

		# Two subtle animated shooting stars
		var sh1_phase: float = fmod(t * 0.16, 1.0)
		var sh1_pos := Vector2(w * (0.12 + sh1_phase * 0.85), base_y + 70.0 + sh1_phase * 220.0)
		_draw_shooting_star(sh1_pos, Vector2(0.86, 0.50), 68.0, Color("#FFF3BF"))
		var sh2_phase: float = fmod(t * 0.11 + 0.48, 1.0)
		var sh2_pos := Vector2(w * (0.90 - sh2_phase * 0.78), base_y + 470.0 + sh2_phase * 180.0)
		_draw_shooting_star(sh2_pos, Vector2(-0.88, 0.46), 54.0, Color("#A5F3FC"))

		# Giant World Planet anchor
		var hero_planet_c: Vector2 = owner_map._hero_planet_pos

		# Prominent flanking planets & glowing star crystals
		_draw_ringed_planet(Vector2(w * 0.15, hero_planet_c.y + 205.0), 36.0, Color("#FF5C8A"), Color("#FFB3C6"), Color("#FFE066"), 0.24)
		_draw_ringed_planet(Vector2(w * 0.85, hero_planet_c.y + 235.0), 32.0, Color("#22B8CF"), Color("#99E9F2"), Color("#E3FAFC"), -0.30)
		_draw_star_crystal(Vector2(w * 0.87, hero_planet_c.y + 100.0), 0.95, Color("#74C0FC"))
		_draw_ringed_planet(Vector2(w * 0.14, hero_planet_c.y + 470.0), 30.0, Color("#845EF7"), Color("#D0BFFF"), Color("#FFF3BF"), -0.18)
		_draw_ringed_planet(Vector2(w * 0.84, hero_planet_c.y + 600.0), 38.0, Color("#FF922B"), Color("#FFD8A8"), Color("#FFF9DB"), 0.20)
		_draw_star_crystal(Vector2(w * 0.19, hero_planet_c.y + 695.0), 1.0, Color("#63E6BE"))

		# Silky Catmull-Rom Curved Starlight Path (drawn behind Hero Planet & Portals!)
		if not owner_map._path_points.is_empty():
			var ctrl: Array[Vector2] = []
			if owner_map._has_prev_portal:
				ctrl.append(owner_map._prev_portal_pos)
			ctrl.append(hero_planet_c + Vector2(0.0, 20.0))
			for pt in owner_map._path_points:
				ctrl.append(pt)
			ctrl.append(owner_map._next_portal_pos)

			var pts := PackedVector2Array()
			var seg_count: int = ctrl.size() - 1
			for si in range(seg_count):
				var p1: Vector2 = ctrl[si]
				var p2: Vector2 = ctrl[si + 1]
				var p0: Vector2 = ctrl[si - 1] if si > 0 else (p1 - (p2 - p1) * 0.6)
				var p3: Vector2 = ctrl[si + 2] if (si + 2 < ctrl.size()) else (p2 + (p2 - p1) * 0.6)
				var sub_n: int = 20
				for s in range(sub_n):
					if si > 0 and s == 0:
						continue
					var u: float = float(s) / float(sub_n)
					pts.append(_catmull_rom(p0, p1, p2, p3, u))
			pts.append(ctrl[ctrl.size() - 1])

			# 4-layer soft luminous cosmic ribbon
			draw_polyline(pts, Color(0.68, 0.62, 1.0, 0.22), 50.0, true)
			draw_polyline(pts, Color(1.0, 0.94, 0.78, 0.42), 34.0, true)
			draw_polyline(pts, Color("#FFF6E5"), 22.0, true)
			draw_polyline(pts, Color(1.0, 1.0, 1.0, 0.88), 8.0, true)

			# Shimmering stardust sparkles along the ribbon
			for di in range(2, pts.size() - 2, 5):
				var dp: Vector2 = pts[di]
				var dtw: float = 0.5 + 0.5 * sin(t * 3.0 + float(di) * 0.7)
				draw_circle(dp, 2.2 + dtw * 1.4, Color(1.0, 0.95, 0.72, 0.45 + dtw * 0.40))

		# Giant World Planet drawn ABOVE the path so path flows seamlessly behind/through it
		_draw_ringed_planet(hero_planet_c, 66.0, owner_map._planet_main, owner_map._planet_light, owner_map._planet_ring, -0.22)
		var m1_a: float = t * 0.75
		var m1_pos := hero_planet_c + Vector2(cos(m1_a) * 126.0, sin(m1_a) * 32.0)
		draw_circle(m1_pos, 17.0, Color(1, 1, 1, 0.22))
		draw_circle(m1_pos, 11.0, Color("#FFFFFF"))
		draw_circle(m1_pos + Vector2(-3, -3), 4.2, Color("#D0EBFF"))

		# Swirling Universe Portals connecting directly to the ends of the path!
		if owner_map._has_prev_portal:
			_draw_universe_portal(owner_map._prev_portal_pos, 38.0, owner_map._prev_portal_color, Color("#A5D8FF"), t, false)
		_draw_universe_portal(owner_map._next_portal_pos, 54.0, owner_map._next_portal_color, UITheme.STAR_GOLD, t, not owner_map._has_next_portal)

		# Subtle golden halo behind the floating hero avatar
		if owner_map._buddy_bubble != null and owner_map._buddy_bubble.visible:
			var bc: Vector2 = owner_map._buddy_bubble.position + Vector2(33.0, 33.0)
			draw_circle(bc, 48.0, Color(1.0, 0.84, 0.28, 0.18))
			draw_circle(bc, 38.0, Color(1.0, 0.92, 0.55, 0.24))

		# Level Planet Nodes along the Starlight Path
		for nd in owner_map._step_nodes:
			var center: Vector2 = nd["center"]
			var is_done: bool = bool(nd["is_done"])
			var is_active: bool = bool(nd["is_active"])
			var unlocked: bool = bool(nd["unlocked"])
			var stars: int = int(nd["stars"])

			if is_done:
				draw_circle(center, 48.0, Color(0.24, 0.86, 0.54, 0.26))
				draw_circle(center + Vector2(0, 5), 37.0, Color(0.05, 0.14, 0.10, 0.32))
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
						draw_colored_polygon(_star_pts(sp, 10.0, 4.8), Color("#636A88"))

			elif is_active:
				# Pulsing Saturn-Ringed Purple Active Planet Node!
				var pulse: float = 0.5 + 0.5 * sin(t * 3.8)
				draw_circle(center, 60.0 + pulse * 8.0, Color(0.54, 0.45, 1.0, 0.26 + pulse * 0.14))
				draw_circle(center, 48.0 + pulse * 4.0, Color(1.0, 0.85, 0.32, 0.22))
				var b_ring := PackedVector2Array()
				var f_ring := PackedVector2Array()
				for ri in range(25):
					var ang_b: float = PI + float(ri) * PI / 24.0
					var ang_f: float = float(ri) * PI / 24.0
					b_ring.append(center + Vector2(cos(ang_b) * 58.0 * cos(-0.2) - sin(ang_b) * 16.0 * sin(-0.2), cos(ang_b) * 58.0 * sin(-0.2) + sin(ang_b) * 16.0 * cos(-0.2)))
					f_ring.append(center + Vector2(cos(ang_f) * 58.0 * cos(-0.2) - sin(ang_f) * 16.0 * sin(-0.2), cos(ang_f) * 58.0 * sin(-0.2) + sin(ang_f) * 16.0 * cos(-0.2)))
				draw_polyline(b_ring, Color(1.0, 0.83, 0.23, 0.68), 8.5, true)
				draw_circle(center + Vector2(0, 5), 39.0, Color(0.10, 0.08, 0.28, 0.35))
				draw_circle(center, 39.0, UITheme.PRIMARY)
				draw_circle(center, 33.0, Color.WHITE)
				draw_polyline(f_ring, UITheme.STAR_GOLD, 7.0, true)
				draw_polyline(f_ring, Color(1, 1, 1, 0.55), 2.0, true)
				if owner_map._font_bold != null:
					var txt: String = str(nd["disp_num"])
					var fsz: int = 28 if txt.length() <= 2 else 22
					var tsz: Vector2 = owner_map._font_bold.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
					draw_string(owner_map._font_bold, center + Vector2(-tsz.x * 0.5, fsz * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, UITheme.PRIMARY)

			elif unlocked:
				draw_circle(center, 42.0, Color(0.65, 0.78, 1.0, 0.24))
				draw_circle(center + Vector2(0, 4), 34.0, Color(0.08, 0.10, 0.24, 0.30))
				draw_circle(center, 34.0, Color("#B4C9FF"))
				draw_circle(center, 29.0, Color.WHITE)
				if owner_map._font_bold != null:
					var txt2: String = str(nd["disp_num"])
					var fsz2: int = 24 if txt2.length() <= 2 else 19
					var tsz2: Vector2 = owner_map._font_bold.get_string_size(txt2, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz2)
					draw_string(owner_map._font_bold, center + Vector2(-tsz2.x * 0.5, fsz2 * 0.36), txt2, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz2, UITheme.TEXT_DARK)
			else:
				_draw_moon_lock(center)
