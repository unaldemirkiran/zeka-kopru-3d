class_name ExtraModals
extends Control

## ZekaKöprü 3D — Modüler Ek Modallar: Altın Mağazası, Başarımlar & Rozetler, Çoklu Profil & Beceri Analizi

signal cosmetics_changed
signal profile_changed
signal adaptive_training_requested(skill_meta: Dictionary)
signal achievements_unlocked(list: Array)
signal new_profile_wizard_requested
signal edit_preferences_requested

var _font_bold: Font
var _modal_shop: Control
var _shop_coins_lbl: Label
var _shop_tab_btns: Dictionary = {}
var _shop_grid: GridContainer
var _active_shop_cat: String = "accessory"

var _modal_ach: Control
var _ach_summary_lbl: Label
var _ach_vbox: VBoxContainer

var _modal_profile: Control
var _prof_tab: String = "skills" # "skills" | "profiles" | "words"
var _prof_tab_btns: Dictionary = {}
var _prof_content_vbox: VBoxContainer
var _new_prof_name_edit: LineEdit
var _new_prof_draft_name: String = ""
var _new_prof_avatar_idx: int = 1
var _new_prof_tier: String = "ilkokul"


func setup(font_bold: Font) -> void:
	_font_bold = font_bold
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_shop_modal()
	_build_ach_modal()
	_build_profile_modal()


func _make_scroll_children_pass(node: Node) -> void:
	for ch in node.get_children():
		if ch is Control:
			var ctrl := ch as Control
			if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
				ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
		_make_scroll_children_pass(ch)


func is_any_open() -> bool:
	return (_modal_shop != null and _modal_shop.visible) \
		or (_modal_ach != null and _modal_ach.visible) \
		or (_modal_profile != null and _modal_profile.visible)


func close_all() -> void:
	if _modal_shop != null:
		_modal_shop.visible = false
	if _modal_ach != null:
		_modal_ach.visible = false
	if _modal_profile != null:
		_modal_profile.visible = false


# ==================== SHARED STYLING ====================
func _style_box(bg: Color, radius: int = 16, border_col: Color = Color(0, 0, 0, 0), b_bottom: int = 0, b_all: int = 0, shadow_a: float = 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if b_all > 0:
		sb.set_border_width_all(b_all)
		sb.border_color = border_col
	if b_bottom > 0:
		sb.border_width_bottom = b_bottom
		sb.border_color = border_col
	if shadow_a > 0.0:
		sb.shadow_color = Color(0, 0, 0, shadow_a)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0, 3)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _make_btn(text: String, bg: Color, bottom: Color, text_col: Color, font_size: int = 14, radius: int = 14, min_h: int = 44) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_NONE
	if _font_bold != null:
		b.add_theme_font_override("font", _font_bold)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_focus_color", text_col)
	b.add_theme_color_override("font_disabled_color", Color("#64748B"))
	b.add_theme_stylebox_override("normal", _style_box(bg, radius, bottom, 4))
	b.add_theme_stylebox_override("hover", _style_box(bg.lightened(0.05), radius, bottom, 4))
	b.add_theme_stylebox_override("pressed", _style_box(bg.darkened(0.08), radius, bottom, 1))
	b.add_theme_stylebox_override("disabled", _style_box(Color("#E2E8F0"), radius, Color("#CBD5E1"), 3))
	CelebrationFX.attach_button_juice(b)
	return b


func _make_overlay() -> Control:
	var ov := Control.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.visible = false
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.09, 0.16, 0.60)
	ov.add_child(dim)
	add_child(ov)
	return ov


func _pop_open(ov: Control) -> void:
	ov.visible = true
	ov.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(ov, "modulate:a", 1.0, 0.16)


# ==================== 1. ALTIN MAĞAZASI (SHOP) ====================
func _build_shop_modal() -> void:
	_modal_shop = _make_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_shop.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(468, 630)
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 26, Color("#DCE6F0"), 4, 0, 0.25))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hd := HBoxContainer.new()
	hd.add_theme_constant_override("separation", 8)
	var title := Label.new()
	title.text = "🛒 Altın Mağazası"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#1F2D3D"))

	var coin_pill := PanelContainer.new()
	coin_pill.add_theme_stylebox_override("panel", _style_box(Color("#FFF9DB"), 99, Color("#FFD43B"), 0, 2))
	_shop_coins_lbl = Label.new()
	_shop_coins_lbl.text = "🪙 0"
	_shop_coins_lbl.add_theme_font_size_override("font_size", 14)
	_shop_coins_lbl.add_theme_color_override("font_color", Color("#92400E"))
	coin_pill.add_child(_shop_coins_lbl)

	var cl := _make_btn("✕", Color("#EDF2F7"), Color("#CBD5E1"), Color("#475569"), 16, 10, 38)
	cl.custom_minimum_size = Vector2(40, 38)
	cl.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_shop.visible = false
	)
	hd.add_child(title)
	hd.add_child(coin_pill)
	hd.add_child(cl)
	vb.add_child(hd)

	# Category tabs
	var tabs_panel := PanelContainer.new()
	tabs_panel.add_theme_stylebox_override("panel", _style_box(Color("#E8F1F8"), 14))
	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 4)
	for spec in [
		{"id": "accessory", "lbl": "👑 Aksesuar"},
		{"id": "bridge", "lbl": "🌉 Köprü"},
		{"id": "trail", "lbl": "✨ İz"},
		{"id": "booster", "lbl": "🧊 Güç"}
	]:
		var cid: String = str(spec["id"])
		var tb := _make_btn(str(spec["lbl"]), Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 12, 10, 38)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.pressed.connect(func():
			SoundFX.play_ui_click()
			_active_shop_cat = cid
			_render_shop()
		)
		thb.add_child(tb)
		_shop_tab_btns[cid] = tb
	tabs_panel.add_child(thb)
	vb.add_child(tabs_panel)

	var sc := ScrollContainer.new()
	sc.scroll_deadzone = 8
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	_shop_grid = GridContainer.new()
	_shop_grid.columns = 2
	_shop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_grid.add_theme_constant_override("h_separation", 10)
	_shop_grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(_shop_grid)


func open_shop() -> void:
	_render_shop()
	_pop_open(_modal_shop)


func _render_shop() -> void:
	_shop_coins_lbl.text = "🪙 %d" % SaveManager.coins
	for cid in _shop_tab_btns.keys():
		var tb: Button = _shop_tab_btns[cid]
		var act: bool = (str(cid) == _active_shop_cat)
		tb.add_theme_stylebox_override("normal", _style_box(Color("#0CA678") if act else Color.WHITE, 10, Color("#087F5B") if act else Color("#CBD5E1"), 3 if act else 2))
		tb.add_theme_color_override("font_color", Color.WHITE if act else Color("#334155"))
		tb.add_theme_color_override("font_hover_color", Color.WHITE if act else Color("#334155"))
		tb.add_theme_color_override("font_pressed_color", Color.WHITE if act else Color("#334155"))

	for c in _shop_grid.get_children():
		c.queue_free()

	var items: Array[Dictionary] = ShopData.get_items_for_category(_active_shop_cat)
	for item in items:
		var iid: String = str(item["id"])
		var price: int = int(item["price"])
		var is_booster: bool = (_active_shop_cat == "booster")
		var owned: bool = (not is_booster) and SaveManager.is_item_owned(_active_shop_cat, iid)
		var equipped: bool = (not is_booster) and SaveManager.is_item_equipped(_active_shop_cat, iid)
		var can_afford: bool = SaveManager.coins >= price

		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c_bg: Color = Color("#E6FCF5") if equipped else Color("#F8FAFC")
		var c_br: Color = Color("#20C997") if equipped else Color("#DCE6F0")
		cell.add_theme_stylebox_override("panel", _style_box(c_bg, 16, c_br, 3, 2))

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER

		var ico := Label.new()
		ico.text = str(item["icon"])
		ico.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ico.add_theme_font_size_override("font_size", 32)

		var nm := Label.new()
		nm.text = str(item["name"])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", Color("#1F2D3D"))

		var ds := Label.new()
		ds.text = str(item["desc"])
		ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.add_theme_font_size_override("font_size", 11)
		ds.add_theme_color_override("font_color", Color("#5C6F82"))

		var act_btn: Button
		if is_booster:
			var extra_lbl := Label.new()
			extra_lbl.text = "Sende: %d adet" % SaveManager.streak_freezes
			extra_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			extra_lbl.add_theme_font_size_override("font_size", 12)
			extra_lbl.add_theme_color_override("font_color", Color("#0B7285"))
			cv.add_child(ico)
			cv.add_child(nm)
			cv.add_child(ds)
			cv.add_child(extra_lbl)
			act_btn = _make_btn("🪙 %d Satın Al" % price, Color("#FF9F1C") if can_afford else Color("#CBD5E1"), Color("#C85A00") if can_afford else Color("#94A3B8"), Color.WHITE, 13, 12, 38)
			act_btn.disabled = not can_afford
			act_btn.pressed.connect(func(): _on_shop_action(_active_shop_cat, iid, price))
		else:
			cv.add_child(ico)
			cv.add_child(nm)
			cv.add_child(ds)
			if equipped:
				act_btn = _make_btn("✓ Kuşanıldı", Color("#2ECC71"), Color("#1E8449"), Color.WHITE, 13, 12, 38)
				act_btn.disabled = true
			elif owned:
				act_btn = _make_btn("Kuşan", Color("#228BE6"), Color("#1864AB"), Color.WHITE, 13, 12, 38)
				act_btn.pressed.connect(func(): _on_shop_action(_active_shop_cat, iid, 0))
			else:
				act_btn = _make_btn("🪙 %d Al" % price, Color("#FF9F1C") if can_afford else Color("#CBD5E1"), Color("#C85A00") if can_afford else Color("#94A3B8"), Color.WHITE, 13, 12, 38)
				act_btn.disabled = not can_afford
				act_btn.pressed.connect(func(): _on_shop_action(_active_shop_cat, iid, price))

		cv.add_child(act_btn)
		cell.add_child(cv)
		_shop_grid.add_child(cell)
	_make_scroll_children_pass(_shop_grid)


func _on_shop_action(cat: String, item_id: String, price: int) -> void:
	if cat == "booster" or not SaveManager.is_item_owned(cat, item_id):
		if SaveManager.buy_item(cat, item_id, price):
			SoundFX.play_buy()
			cosmetics_changed.emit()
			var unlocked: Array[Dictionary] = AchievementData.check_and_unlock_all()
			if not unlocked.is_empty():
				achievements_unlocked.emit(unlocked)
		else:
			SoundFX.play_wobble()
	else:
		if SaveManager.equip_item(cat, item_id):
			SoundFX.play_hint()
			cosmetics_changed.emit()
	_render_shop()


# ==================== 2. BAŞARIMLAR & ROZETLER ====================
func _build_ach_modal() -> void:
	_modal_ach = _make_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_ach.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(468, 620)
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 26, Color("#DCE6F0"), 4, 0, 0.25))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hd := HBoxContainer.new()
	var title := Label.new()
	title.text = "🏆 Başarımlar & Rozetler"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#1F2D3D"))
	var cl := _make_btn("✕", Color("#EDF2F7"), Color("#CBD5E1"), Color("#475569"), 16, 10, 38)
	cl.custom_minimum_size = Vector2(40, 38)
	cl.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_ach.visible = false
	)
	hd.add_child(title)
	hd.add_child(cl)
	vb.add_child(hd)

	_ach_summary_lbl = Label.new()
	_ach_summary_lbl.add_theme_font_size_override("font_size", 13)
	_ach_summary_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	vb.add_child(_ach_summary_lbl)

	var sc := ScrollContainer.new()
	sc.scroll_deadzone = 8
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	_ach_vbox = VBoxContainer.new()
	_ach_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_vbox.add_theme_constant_override("separation", 8)
	sc.add_child(_ach_vbox)


func open_achievements() -> void:
	var newly: Array[Dictionary] = AchievementData.check_and_unlock_all()
	if not newly.is_empty():
		achievements_unlocked.emit(newly)
	_render_achievements()
	_make_scroll_children_pass(_ach_vbox)
	_pop_open(_modal_ach)


func _render_achievements() -> void:
	for c in _ach_vbox.get_children():
		c.queue_free()
	var unlocked_cnt: int = SaveManager.unlocked_achievements.size()
	var total_cnt: int = AchievementData.ACHIEVEMENTS.size()
	_ach_summary_lbl.text = "Açılan Rozet: %d / %d  •  Her rozet sana ekstra altın kazandırır!" % [unlocked_cnt, total_cnt]

	for ach in AchievementData.ACHIEVEMENTS:
		var aid: String = str(ach["id"])
		var done: bool = SaveManager.has_achievement(aid)
		var goal: int = maxi(1, int(ach["goal"]))
		var prog: int = mini(goal, AchievementData.get_progress(aid))

		var row_card := PanelContainer.new()
		row_card.add_theme_stylebox_override("panel", _style_box(Color("#FFF9DB") if done else Color("#F8FAFC"), 16, Color("#FFD43B") if done else Color("#DCE6F0"), 3, 2))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)

		var ico := Label.new()
		ico.text = str(ach["icon"])
		ico.add_theme_font_size_override("font_size", 28)
		ico.modulate = Color.WHITE if done else Color(1, 1, 1, 0.45)

		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.add_theme_constant_override("separation", 3)

		var tl := Label.new()
		tl.text = "%s%s" % [str(ach["title"]), "  ✓" if done else ""]
		tl.add_theme_font_size_override("font_size", 15)
		tl.add_theme_color_override("font_color", Color("#92400E") if done else Color("#1F2D3D"))

		var dl := Label.new()
		dl.text = str(ach["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", Color("#5C6F82"))

		var pb := ProgressBar.new()
		pb.min_value = 0
		pb.max_value = goal
		pb.value = goal if done else prog
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 10)
		pb.add_theme_stylebox_override("background", _style_box(Color("#E2E8F0"), 99))
		pb.add_theme_stylebox_override("fill", _style_box(Color("#2ECC71") if done else Color("#339AF0"), 99))

		mid.add_child(tl)
		mid.add_child(dl)
		mid.add_child(pb)

		var right_vb := VBoxContainer.new()
		right_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		var rw := Label.new()
		rw.text = "+%d 🪙" % int(ach["reward"])
		rw.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rw.add_theme_font_size_override("font_size", 13)
		rw.add_theme_color_override("font_color", Color("#B45309") if done else Color("#64748B"))
		var pl := Label.new()
		pl.text = "%d/%d" % [goal if done else prog, goal]
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pl.add_theme_font_size_override("font_size", 11)
		pl.add_theme_color_override("font_color", Color("#64748B"))
		right_vb.add_child(rw)
		right_vb.add_child(pl)

		hb.add_child(ico)
		hb.add_child(mid)
		hb.add_child(right_vb)
		row_card.add_child(hb)
		_ach_vbox.add_child(row_card)


# ==================== 3. GELİŞMİŞ PROFİL, BECERİ ANALİZİ & ÇOKLU PROFİL ====================
func _build_profile_modal() -> void:
	_modal_profile = _make_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_profile.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(468, 640)
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 26, Color("#DCE6F0"), 4, 0, 0.25))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hd := HBoxContainer.new()
	var title := Label.new()
	title.text = "📊 Profil, Beceri & Defter"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#1F2D3D"))
	var cl := _make_btn("✕", Color("#EDF2F7"), Color("#CBD5E1"), Color("#475569"), 16, 10, 38)
	cl.custom_minimum_size = Vector2(40, 38)
	cl.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_profile.visible = false
	)
	hd.add_child(title)
	hd.add_child(cl)
	vb.add_child(hd)

	# 3 sub-tabs: Beceri Analizi | Profiller (Aile) | Kelime Defterim
	var tabs_p := PanelContainer.new()
	tabs_p.add_theme_stylebox_override("panel", _style_box(Color("#E8F1F8"), 14))
	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 5)
	for sp in [
		{"id": "skills", "lbl": "📈 Beceri & Rapor"},
		{"id": "profiles", "lbl": "👨‍👩‍👧‍👦 Profiller"},
		{"id": "words", "lbl": "📝 Kelimeler"}
	]:
		var tid: String = str(sp["id"])
		var tb := _make_btn(str(sp["lbl"]), Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 12, 10, 38)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.pressed.connect(func():
			SoundFX.play_ui_click()
			_prof_tab = tid
			_render_profile_modal()
		)
		thb.add_child(tb)
		_prof_tab_btns[tid] = tb
	tabs_p.add_child(thb)
	vb.add_child(tabs_p)

	var sc := ScrollContainer.new()
	sc.scroll_deadzone = 8
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	_prof_content_vbox = VBoxContainer.new()
	_prof_content_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prof_content_vbox.add_theme_constant_override("separation", 10)
	sc.add_child(_prof_content_vbox)


func open_profile(initial_tab: String = "skills") -> void:
	_prof_tab = initial_tab
	_render_profile_modal()
	_pop_open(_modal_profile)


func _render_profile_modal() -> void:
	for tid in _prof_tab_btns.keys():
		var tb: Button = _prof_tab_btns[tid]
		var act: bool = (str(tid) == _prof_tab)
		tb.add_theme_stylebox_override("normal", _style_box(Color("#1C7ED6") if act else Color.WHITE, 10, Color("#1864AB") if act else Color("#CBD5E1"), 3 if act else 2))
		tb.add_theme_color_override("font_color", Color.WHITE if act else Color("#334155"))
		tb.add_theme_color_override("font_hover_color", Color.WHITE if act else Color("#334155"))
		tb.add_theme_color_override("font_pressed_color", Color.WHITE if act else Color("#334155"))

	for c in _prof_content_vbox.get_children():
		c.queue_free()

	if _prof_tab == "skills":
		_render_skills_tab()
	elif _prof_tab == "profiles":
		_render_profiles_tab()
	else:
		_render_words_tab()
	_make_scroll_children_pass(_prof_content_vbox)


func _render_skills_tab() -> void:
	var act_p: Dictionary = SaveManager.get_active_profile()
	var rank: Dictionary = SaveManager.get_brain_rank()

	var rank_card := PanelContainer.new()
	rank_card.add_theme_stylebox_override("panel", _style_box(Color("#E6FCF5"), 16, Color("#20C997"), 2, 2))
	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 4)
	var rt := Label.new()
	rt.text = "%s %s  •  %s %s (%d XP)" % [act_p["avatar"], act_p["name"], rank["emoji"], rank["title"], int(rank["xp"])]
	rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.add_theme_font_size_override("font_size", 16)
	rt.add_theme_color_override("font_color", Color("#087F5B"))

	var rs := Label.new()
	rs.text = "Seri: %d gün (🧊%d)  •  Kombo: x%d  •  Hız Rekoru: %d" % [
		SaveManager.daily_streak, SaveManager.streak_freezes,
		maxi(1, SaveManager.best_combo), SaveManager.get_best_blitz_overall()
	]
	rs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rs.add_theme_font_size_override("font_size", 12)
	rs.add_theme_color_override("font_color", Color("#1F2D3D"))
	rvb.add_child(rt)
	rvb.add_child(rs)
	var persona: String = str(act_p.get("persona_title", ""))
	if persona != "":
		var pl_lbl := Label.new()
		pl_lbl.text = "🎭 Profilin: %s" % persona
		pl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pl_lbl.add_theme_font_size_override("font_size", 12)
		pl_lbl.add_theme_color_override("font_color", Color("#0B7285"))
		rvb.add_child(pl_lbl)
	var edit_pref_btn := _make_btn("✨ Hobilerimi & Tercihlerimi Düzenle", Color.WHITE, Color("#20C997"), Color("#087F5B"), 12, 12, 36)
	edit_pref_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_profile.visible = false
		edit_preferences_requested.emit()
	)
	rvb.add_child(edit_pref_btn)
	rank_card.add_child(rvb)
	_prof_content_vbox.add_child(rank_card)

	# Adaptive Training CTA card
	var weakest: Dictionary = SaveManager.get_weakest_skill_meta()
	var w_acc: int = SaveManager.get_skill_accuracy(str(weakest["id"]))
	var adapt_card := PanelContainer.new()
	adapt_card.add_theme_stylebox_override("panel", _style_box(Color("#F3F0FF"), 16, Color("#9775FA"), 3, 2))
	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 6)
	var at := Label.new()
	at.text = "🎯 Kişisel Zeka Antrenmanı Önerisi"
	at.add_theme_font_size_override("font_size", 14)
	at.add_theme_color_override("font_color", Color("#5F3DC4"))
	var asub := Label.new()
	if w_acc >= 0:
		asub.text = "%s %s alanında doğruluk %%%d — 4 soruluk özel antrenmanla güçlendir! (+30 🪙)" % [weakest["icon"], weakest["name"], w_acc]
	else:
		asub.text = "%s %s ile kişisel gelişim antrenmanına başla! (+30 🪙)" % [weakest["icon"], weakest["name"]]
	asub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	asub.add_theme_font_size_override("font_size", 12)
	asub.add_theme_color_override("font_color", Color("#334155"))
	var abtn := _make_btn("▶  %s ANTRENMANI BAŞLAT" % str(weakest["name"]).to_upper(), Color("#7048E8"), Color("#4B2BA8"), Color.WHITE, 14, 14, 44)
	abtn.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_profile.visible = false
		adaptive_training_requested.emit(weakest)
	)
	avb.add_child(at)
	avb.add_child(asub)
	avb.add_child(abtn)
	adapt_card.add_child(avb)
	_prof_content_vbox.add_child(adapt_card)

	# 4 Academy Summary Cards
	var stats_grid := GridContainer.new()
	stats_grid.columns = 2
	stats_grid.add_theme_constant_override("h_separation", 8)
	stats_grid.add_theme_constant_override("v_separation", 8)
	for st_item in [
		{"t": "🧠 Mantık & 3D", "v": "%d (%d 🧊)" % [SaveManager.logic_solved_count, SaveManager.spatial_solved_count], "bg": "#E6FCF5", "fg": "#087F5B"},
		{"t": "🔢 Matematik", "v": "%d işlem" % SaveManager.math_solved_count, "bg": "#E7F5FF", "fg": "#1864AB"},
		{"t": "📝 Kelime", "v": "%d kelime" % SaveManager.discovered_words.size(), "bg": "#FFF4E6", "fg": "#C85A00"},
		{"t": "🧸 Okul Öncesi", "v": "%d oyun" % SaveManager.preschool_solved_count, "bg": "#FFF0F6", "fg": "#A61E4D"}
	]:
		var sp := PanelContainer.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.add_theme_stylebox_override("panel", _style_box(Color(st_item["bg"]), 12, Color(st_item["fg"]), 0, 1))
		var svb := VBoxContainer.new()
		var sl1 := Label.new()
		sl1.text = str(st_item["t"])
		sl1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl1.add_theme_font_size_override("font_size", 13)
		sl1.add_theme_color_override("font_color", Color(st_item["fg"]))
		var sl2 := Label.new()
		sl2.text = str(st_item["v"])
		sl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl2.add_theme_font_size_override("font_size", 14)
		sl2.add_theme_color_override("font_color", Color("#1F2D3D"))
		svb.add_child(sl1)
		svb.add_child(sl2)
		sp.add_child(svb)
		stats_grid.add_child(sp)
	_prof_content_vbox.add_child(stats_grid)

	# Visual Skill Accuracy Bars (Veli / Öğrenci Gelişim Raporu)
	var sk_hd := Label.new()
	sk_hd.text = "Veli / Öğrenci Beceri Analizi"
	sk_hd.add_theme_font_size_override("font_size", 15)
	sk_hd.add_theme_color_override("font_color", Color("#1B3B6F"))
	_prof_content_vbox.add_child(sk_hd)

	for meta in SaveManager.SKILL_META:
		var cid: String = str(meta["id"])
		var acc: int = SaveManager.get_skill_accuracy(cid)
		var tot: int = SaveManager.get_skill_total(cid)
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		var top := HBoxContainer.new()
		var nl := Label.new()
		nl.text = "%s %s" % [meta["icon"], meta["name"]]
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.add_theme_font_size_override("font_size", 13)
		nl.add_theme_color_override("font_color", Color("#1F2D3D"))
		var vl := Label.new()
		vl.text = "%%%d (%d deneme)" % [acc, tot] if acc >= 0 else "Henüz denenmedi"
		vl.add_theme_font_size_override("font_size", 12)
		vl.add_theme_color_override("font_color", Color("#2B8A3E") if acc >= 80 else (Color("#D97706") if acc >= 55 else Color("#64748B")))
		top.add_child(nl)
		top.add_child(vl)
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 100
		bar.value = maxi(0, acc)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 10)
		var fcol: Color = Color("#2ECC71") if acc >= 80 else (Color("#FF9F1C") if acc >= 55 else Color("#FF6B6B"))
		bar.add_theme_stylebox_override("background", _style_box(Color("#E2E8F0"), 99))
		bar.add_theme_stylebox_override("fill", _style_box(fcol if acc >= 0 else Color("#CBD5E1"), 99))
		row.add_child(top)
		row.add_child(bar)
		_prof_content_vbox.add_child(row)


func _render_profiles_tab() -> void:
	var info := Label.new()
	info.text = "Evdeki her kardeş için ayrı profil açabilirsin (en fazla 4 profil). Her profilin yıldızları, altınları ve mağaza eşyaları ayrı saklanır!"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 12)
	info.add_theme_color_override("font_color", Color("#5C6F82"))
	_prof_content_vbox.add_child(info)

	for p in SaveManager.profiles:
		var pid: String = str(p["id"])
		var is_act: bool = (pid == SaveManager.active_profile_id)
		var pcard := PanelContainer.new()
		pcard.add_theme_stylebox_override("panel", _style_box(Color("#E6FCF5") if is_act else Color("#F8FAFC"), 16, Color("#20C997") if is_act else Color("#DCE6F0"), 3, 2))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		var av := Label.new()
		av.text = str(p["avatar"])
		av.add_theme_font_size_override("font_size", 28)
		var nm_vb := VBoxContainer.new()
		nm_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nl := Label.new()
		nl.text = str(p["name"])
		nl.add_theme_font_size_override("font_size", 16)
		nl.add_theme_color_override("font_color", Color("#1F2D3D"))
		var tl := Label.new()
		var p_persona: String = str(p.get("persona_title", ""))
		if is_act:
			tl.text = "Aktif Profil ✓" + ((" • " + p_persona) if p_persona != "" else "")
		else:
			tl.text = (p_persona if p_persona != "" else ("Seviye: %s" % str(p.get("tier", "ilkokul")).capitalize()))
		tl.add_theme_font_size_override("font_size", 12)
		tl.add_theme_color_override("font_color", Color("#087F5B") if is_act else Color("#64748B"))
		nm_vb.add_child(nl)
		nm_vb.add_child(tl)
		hb.add_child(av)
		hb.add_child(nm_vb)
		if not is_act:
			var sw := _make_btn("Geçiş Yap", Color("#228BE6"), Color("#1864AB"), Color.WHITE, 13, 12, 38)
			sw.custom_minimum_size = Vector2(96, 38)
			sw.pressed.connect(func():
				SoundFX.play_hint()
				SaveManager.switch_profile(pid)
				profile_changed.emit()
				_render_profile_modal()
			)
			hb.add_child(sw)
		pcard.add_child(hb)
		_prof_content_vbox.add_child(pcard)

	# New profile creation form (if < 4)
	if SaveManager.profiles.size() < 4:
		var form_card := PanelContainer.new()
		form_card.add_theme_stylebox_override("panel", _style_box(Color("#FFF9DB"), 16, Color("#FFD43B"), 3, 2))
		var fv := VBoxContainer.new()
		fv.add_theme_constant_override("separation", 8)
		var ft := Label.new()
		ft.text = "➕ Yeni Profil Ekle (%d/4)" % SaveManager.profiles.size()
		ft.add_theme_font_size_override("font_size", 15)
		ft.add_theme_color_override("font_color", Color("#92400E"))
		fv.add_child(ft)

		var wiz_btn := _make_btn("✨ Sihirbazla Kişisel Profil Oluştur", Color("#7048E8"), Color("#4B2BA8"), Color.WHITE, 13, 12, 42)
		wiz_btn.pressed.connect(func():
			SoundFX.play_ui_click()
			_modal_profile.visible = false
			new_profile_wizard_requested.emit()
		)
		fv.add_child(wiz_btn)

		_new_prof_name_edit = LineEdit.new()
		_new_prof_name_edit.placeholder_text = "Öğrenci adı (ör. Elif, Mert)..."
		_new_prof_name_edit.text = _new_prof_draft_name
		_new_prof_name_edit.max_length = 16
		_new_prof_name_edit.custom_minimum_size = Vector2(0, 42)
		_new_prof_name_edit.add_theme_stylebox_override("normal", _style_box(Color.WHITE, 12, Color("#CBD5E1"), 2, 1))
		_new_prof_name_edit.add_theme_color_override("font_color", Color("#1F2D3D"))
		_new_prof_name_edit.text_changed.connect(func(new_t: String): _new_prof_draft_name = new_t)
		fv.add_child(_new_prof_name_edit)

		# Avatar quick picker
		var av_row := HFlowContainer.new()
		av_row.add_theme_constant_override("h_separation", 6)
		av_row.add_theme_constant_override("v_separation", 6)
		for i in range(mini(8, SaveManager.PROFILE_AVATARS.size())):
			var em: String = SaveManager.PROFILE_AVATARS[i]
			var sel: bool = (i == _new_prof_avatar_idx)
			var ab := _make_btn(em, Color("#E6FCF5") if sel else Color.WHITE, Color("#20C997") if sel else Color("#CBD5E1"), Color("#1F2D3D"), 20, 12, 42)
			ab.custom_minimum_size = Vector2(46, 42)
			ab.pressed.connect(func():
				SoundFX.play_ui_click()
				_new_prof_avatar_idx = i
				_render_profile_modal()
			)
			av_row.add_child(ab)
		fv.add_child(av_row)

		# Tier picker
		var tr_row := HBoxContainer.new()
		tr_row.add_theme_constant_override("separation", 5)
		for tsp in [
			{"id": "okul_oncesi", "l": "Okul Ön."},
			{"id": "ilkokul", "l": "İlkokul"},
			{"id": "ortaokul", "l": "Ortaokul"},
			{"id": "lise", "l": "Lise"}
		]:
			var tid: String = str(tsp["id"])
			var tsel: bool = (tid == _new_prof_tier)
			var tb := _make_btn(str(tsp["l"]), Color("#0CA678") if tsel else Color.WHITE, Color("#087F5B") if tsel else Color("#CBD5E1"), Color.WHITE if tsel else Color("#334155"), 11, 10, 34)
			tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tb.pressed.connect(func():
				SoundFX.play_ui_click()
				_new_prof_tier = tid
				_render_profile_modal()
			)
			tr_row.add_child(tb)
		fv.add_child(tr_row)

		var add_btn := _make_btn("PROFİL OLUŞTUR VE GEÇ", Color("#2ECC71"), Color("#1E8449"), Color.WHITE, 14, 14, 44)
		add_btn.pressed.connect(func():
			var nm: String = _new_prof_draft_name
			var av_em: String = SaveManager.PROFILE_AVATARS[_new_prof_avatar_idx % SaveManager.PROFILE_AVATARS.size()]
			SoundFX.play_buy()
			_new_prof_draft_name = ""
			SaveManager.create_profile(nm, av_em, _new_prof_tier)
			profile_changed.emit()
			_render_profile_modal()
		)
		fv.add_child(add_btn)
		form_card.add_child(fv)
		_prof_content_vbox.add_child(form_card)

	# Preferences toggle: Titreşim (Haptics) & Fon Müziği (BGM)
	var pref_card := PanelContainer.new()
	pref_card.add_theme_stylebox_override("panel", _style_box(Color("#F1F5F9"), 16, Color("#CBD5E1"), 2, 1))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	var pt := Label.new()
	pt.text = "⚙️ Deneyim Ayarları"
	pt.add_theme_font_size_override("font_size", 14)
	pt.add_theme_color_override("font_color", Color("#1F2D3D"))
	pv.add_child(pt)
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 8)
	var bgm_b := _make_btn("🎵 Müzik: %s" % ("Açık" if SaveManager.bgm_enabled else "Kapalı"), Color("#E6FCF5") if SaveManager.bgm_enabled else Color.WHITE, Color("#20C997") if SaveManager.bgm_enabled else Color("#CBD5E1"), Color("#1F2D3D"), 12, 12, 38)
	bgm_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bgm_b.pressed.connect(func():
		SaveManager.bgm_enabled = not SaveManager.bgm_enabled
		SaveManager.save_data()
		SoundFX.sync_bgm()
		SoundFX.play_ui_click()
		profile_changed.emit()
		_render_profile_modal()
	)
	var hap_b := _make_btn("📳 Titreşim: %s" % ("Açık" if SaveManager.haptics_enabled else "Kapalı"), Color("#E7F5FF") if SaveManager.haptics_enabled else Color.WHITE, Color("#339AF0") if SaveManager.haptics_enabled else Color("#CBD5E1"), Color("#1F2D3D"), 12, 12, 38)
	hap_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hap_b.pressed.connect(func():
		SaveManager.haptics_enabled = not SaveManager.haptics_enabled
		SaveManager.save_data()
		SoundFX.play_ui_click()
		_render_profile_modal()
	)
	pr.add_child(bgm_b)
	pr.add_child(hap_b)
	pv.add_child(pr)
	pref_card.add_child(pv)
	_prof_content_vbox.add_child(pref_card)


func _render_words_tab() -> void:
	var words: Array[String] = SaveManager.discovered_words
	var sum := Label.new()
	sum.text = "Keşfedilen Türkçe Kelime: %d (Sesli dinlemek için kelimeye dokun!)" % words.size()
	sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sum.add_theme_font_size_override("font_size", 13)
	sum.add_theme_color_override("font_color", Color("#5C6F82"))
	_prof_content_vbox.add_child(sum)

	if words.is_empty():
		var emp := Label.new()
		emp.text = "Henüz kelime keşfetmedin. Türkçe Kelime akademisinde ilk köprünü kur!"
		emp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		emp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		emp.add_theme_font_size_override("font_size", 14)
		emp.add_theme_color_override("font_color", Color("#64748B"))
		_prof_content_vbox.add_child(emp)
		return

	for ln in range(2, 10):
		var grp: Array[String] = []
		for w in words:
			if w.length() == ln:
				grp.append(w)
		if grp.is_empty():
			continue
		grp.sort()
		var gt := Label.new()
		gt.text = "%d Harfli Kelimeler (%d)" % [ln, grp.size()]
		gt.add_theme_font_size_override("font_size", 15)
		gt.add_theme_color_override("font_color", Color("#1B3B6F"))
		_prof_content_vbox.add_child(gt)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		for w in grp:
			var chip := _make_btn(w, Color("#F7BE60"), Color("#B06A1E"), Color.WHITE, 14, 99, 34)
			chip.pressed.connect(func():
				SoundFX.play_ui_click()
				SoundFX.speak_tr(WordDB.to_tr_lower(w))
			)
			flow.add_child(chip)
		_prof_content_vbox.add_child(flow)
