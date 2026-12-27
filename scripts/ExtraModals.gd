class_name ExtraModals
extends Control

## ZekaKöprü 3D — Modern UITheme Tabanlı Modallar: Mağaza, Başarımlar, Rapor, Profiller & Kelimeler

signal cosmetics_changed
signal profile_changed
signal adaptive_training_requested(skill_meta: Dictionary)
signal achievements_unlocked(list: Array)
signal new_profile_wizard_requested
signal edit_preferences_requested

var _font_bold: Font
var _font_reg: Font
var _safe_top: int = 36
var _safe_bottom: int = 36

var _modal_shop: Control
var _shop_coins_lbl: Label
var _shop_tabs_host: VBoxContainer
var _shop_grid: GridContainer
var _active_shop_cat: String = "accessory"

var _modal_ach: Control
var _ach_sub_lbl: Label
var _ach_vbox: VBoxContainer

var _modal_profile: Control
var _prof_tab: String = "skills" # "skills" | "profiles" | "words"
var _prof_tabs_host: VBoxContainer
var _prof_content_vbox: VBoxContainer


func setup(font_bold: Font, font_reg: Font = null, safe_top: int = 36, safe_bottom: int = 36) -> void:
	_font_bold = font_bold
	_font_reg = font_reg if font_reg != null else font_bold
	_safe_top = safe_top
	_safe_bottom = safe_bottom
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_shop_modal()
	_build_ach_modal()
	_build_profile_modal()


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


# ==================== SHARED MODERN HELPERS ====================
func _make_overlay() -> Control:
	var ov := Control.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.visible = false
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.10, 0.09, 0.20, 0.56)
	ov.add_child(dim)
	add_child(ov)
	return ov


func _pop_open(ov: Control) -> void:
	ov.visible = true
	ov.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(ov, "modulate:a", 1.0, 0.16)


func _make_lbl(
	text: String,
	sz: int,
	col: Color,
	bold: bool = false,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	wrap: bool = false
) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var f: Font = _font_bold if bold else _font_reg
	if f != null:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l


func _make_soft_pill_btn(
	text: String,
	bg: Color,
	fg: Color,
	font_size: int = 13,
	min_h: int = 36,
	min_w: int = 0
) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, min_h)
	b.focus_mode = Control.FOCUS_NONE
	if _font_bold != null:
		b.add_theme_font_override("font", _font_bold)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", UITheme.TEXT_SOFT)

	var n_sb := UITheme.flat_pill(bg, Color.TRANSPARENT, 0, 14, 6)
	var h_sb := UITheme.flat_pill(bg.darkened(0.04), Color.TRANSPARENT, 0, 14, 6)
	var p_sb := UITheme.flat_pill(bg.darkened(0.10), Color.TRANSPARENT, 0, 14, 6)
	var d_sb := UITheme.flat_pill(Color("#EFEEF6"), Color.TRANSPARENT, 0, 14, 6)
	b.add_theme_stylebox_override("normal", n_sb)
	b.add_theme_stylebox_override("hover", h_sb)
	b.add_theme_stylebox_override("pressed", p_sb)
	b.add_theme_stylebox_override("disabled", d_sb)
	CelebrationFX.attach_button_juice(b)
	return b


func _make_divider() -> HSeparator:
	var sep := HSeparator.new()
	var ls := StyleBoxLine.new()
	ls.color = Color("#EFEEF6")
	ls.thickness = 1
	ls.grow_begin = 0
	ls.grow_end = 0
	sep.add_theme_stylebox_override("separator", ls)
	sep.add_theme_constant_override("separation", 1)
	return sep


func _make_toggle_row(label_text: String, desc_text: String, is_on: bool, on_toggle: Callable) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER

	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 1)
	tvb.add_child(_make_lbl(label_text, 14, UITheme.TEXT_DARK, true))
	if desc_text != "":
		tvb.add_child(_make_lbl(desc_text, 11, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true))
	hb.add_child(tvb)

	var sw_bg: Color = UITheme.PILL_MINT_BG if is_on else Color("#EFEEF6")
	var sw_fg: Color = UITheme.PILL_MINT_FG if is_on else UITheme.TEXT_MUTED
	var sw_btn := _make_soft_pill_btn("Açık" if is_on else "Kapalı", sw_bg, sw_fg, 12, 34, 72)
	sw_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw_btn.pressed.connect(func():
		on_toggle.call()
	)
	hb.add_child(sw_btn)
	return hb


func _make_icon_well(text_emoji: String, bg: Color, sz: float = 42.0, font_sz: int = 20) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(sz, sz)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(999)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	p.add_theme_stylebox_override("panel", sb)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := Label.new()
	lbl.text = text_emoji
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_sz)
	cc.add_child(lbl)
	p.add_child(cc)
	return p


func _make_sheet_modal(title_text: String, subtitle_text: String, right_extra: Control = null) -> Dictionary:
	var ov := _make_overlay()
	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mg.add_theme_constant_override("margin_left", 14)
	mg.add_theme_constant_override("margin_right", 14)
	mg.add_theme_constant_override("margin_top", maxi(36, _safe_top + 14))
	mg.add_theme_constant_override("margin_bottom", maxi(28, _safe_bottom + 14))
	ov.add_child(mg)

	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.BG_CANVAS, 28, UITheme.BORDER_LIGHT, 1, 20, 18, 18, UITheme.SHADOW_STRONG))
	mg.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var hd := HBoxContainer.new()
	hd.add_theme_constant_override("separation", 10)
	hd.alignment = BoxContainer.ALIGNMENT_CENTER

	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 1)
	var title_lbl := _make_lbl(title_text, 20, UITheme.TEXT_DARK, true)
	var sub_lbl := _make_lbl(subtitle_text, 12, UITheme.TEXT_MUTED, false)
	sub_lbl.clip_text = true
	tvb.add_child(title_lbl)
	tvb.add_child(sub_lbl)
	hd.add_child(tvb)

	if right_extra != null:
		hd.add_child(right_extra)

	var cl := UITheme.make_icon_circle_btn("cross_red", 38.0, Color("#ECEBF5"), UITheme.TEXT_DARK)
	cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cl.pressed.connect(func():
		SoundFX.play_ui_click()
		ov.visible = false
	)
	hd.add_child(cl)
	vb.add_child(hd)

	return {"overlay": ov, "vb": vb, "sub_lbl": sub_lbl}


func _resolve_char_id_for_profile(prof: Dictionary) -> String:
	var pid: String = str(prof.get("id", ""))
	if pid == SaveManager.active_profile_id:
		return SaveManager.selected_char
	var sc: String = str(prof.get("starter_char", ""))
	if sc != "":
		return sc
	var av: String = str(prof.get("avatar", ""))
	for ch in LevelData.CHARACTERS:
		if str(ch.get("emoji", "")) == av:
			return str(ch.get("id", "fox"))
	return "fox"


func _make_scroll_box() -> Dictionary:
	var sc := ScrollContainer.new()
	sc.scroll_deadzone = 8
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	sc.add_child(content)
	return {"scroll": sc, "content": content}


# ==================== 1. MAĞAZA (SHOP) ====================
func _build_shop_modal() -> void:
	var coin_pill := PanelContainer.new()
	coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_pill.add_theme_stylebox_override("panel", UITheme.flat_pill(UITheme.PILL_GOLD_BG, Color.TRANSPARENT, 0, 12, 6))
	_shop_coins_lbl = _make_lbl("💰 0", 13, UITheme.PILL_GOLD_FG, true)
	coin_pill.add_child(_shop_coins_lbl)

	var sheet := _make_sheet_modal("Mağaza", "Karakter aksesuarları ve güçlendirmeler", coin_pill)
	_modal_shop = sheet["overlay"]
	var vb: VBoxContainer = sheet["vb"]

	_shop_tabs_host = VBoxContainer.new()
	vb.add_child(_shop_tabs_host)

	var sc := ScrollContainer.new()
	sc.scroll_deadzone = 8
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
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
	_shop_coins_lbl.text = "💰 %d" % SaveManager.coins

	for c in _shop_tabs_host.get_children():
		c.queue_free()
	_shop_tabs_host.add_child(UITheme.make_segmented_bar(
		[
			{"id": "accessory", "label": "Aksesuar"},
			{"id": "bridge", "label": "Köprü"},
			{"id": "trail", "label": "İz"},
			{"id": "booster", "label": "Güç"}
		],
		_active_shop_cat,
		func(nid: String):
			_active_shop_cat = nid
			_render_shop(),
		_font_bold,
		42
	))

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
		var c_br: Color = UITheme.PRIMARY if equipped else UITheme.BORDER_LIGHT
		var c_bw: int = 2 if equipped else 1
		cell.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 20, c_br, c_bw, 8, 12, 14))

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER

		var well_cc := CenterContainer.new()
		var well_bg: Color = UITheme.PILL_LAVENDER_BG if equipped else (UITheme.PILL_GOLD_BG if is_booster else Color("#F3F2FA"))
		well_cc.add_child(_make_icon_well(str(item["icon"]), well_bg, 52.0, 26))
		cv.add_child(well_cc)

		cv.add_child(_make_lbl(str(item["name"]), 14, UITheme.TEXT_DARK, true, HORIZONTAL_ALIGNMENT_CENTER, true))
		cv.add_child(_make_lbl(str(item["desc"]), 11, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER, true))

		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_child(spacer)

		var act_btn: Button
		if is_booster:
			var b_cnt: int = SaveManager.mistake_shields if iid == "mistake_shield" else SaveManager.streak_freezes
			var cnt_cc := CenterContainer.new()
			cnt_cc.add_child(UITheme.make_pill("Sende: %d" % b_cnt, UITheme.PILL_BLUE_BG, UITheme.PILL_BLUE_FG, _font_bold, 11))
			cv.add_child(cnt_cc)
			act_btn = _make_soft_pill_btn("💰 %d Al" % price, UITheme.PRIMARY if can_afford else Color("#EFEEF6"), Color.WHITE if can_afford else UITheme.TEXT_SOFT, 13, 38)
			act_btn.disabled = not can_afford
			act_btn.pressed.connect(func(): _on_shop_action(_active_shop_cat, iid, price))
		else:
			if equipped:
				act_btn = _make_soft_pill_btn("✓ Kuşanıldı", UITheme.PILL_MINT_BG, UITheme.PILL_MINT_FG, 12, 38)
				act_btn.disabled = true
				act_btn.add_theme_color_override("font_disabled_color", UITheme.PILL_MINT_FG)
				act_btn.add_theme_stylebox_override("disabled", UITheme.flat_pill(UITheme.PILL_MINT_BG, Color.TRANSPARENT, 0, 14, 6))
			elif owned:
				act_btn = _make_soft_pill_btn("Kuşan", UITheme.PILL_LAVENDER_BG, UITheme.PRIMARY_DARK, 13, 38)
				act_btn.pressed.connect(func(): _on_shop_action(_active_shop_cat, iid, 0))
			else:
				act_btn = _make_soft_pill_btn("💰 %d Al" % price, UITheme.PRIMARY if can_afford else Color("#EFEEF6"), Color.WHITE if can_afford else UITheme.TEXT_SOFT, 13, 38)
				act_btn.disabled = not can_afford
				act_btn.pressed.connect(func(): _on_shop_action(_active_shop_cat, iid, price))

		cv.add_child(act_btn)
		cell.add_child(cv)
		_shop_grid.add_child(cell)
	UITheme.make_scroll_pass(_shop_grid)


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
	var sheet := _make_sheet_modal("Başarımlar", "0 / 0 rozet açıldı")
	_modal_ach = sheet["overlay"]
	_ach_sub_lbl = sheet["sub_lbl"]
	var vb: VBoxContainer = sheet["vb"]

	var sb := _make_scroll_box()
	vb.add_child(sb["scroll"])
	_ach_vbox = sb["content"]
	_ach_vbox.add_theme_constant_override("separation", 10)


func open_achievements() -> void:
	var newly: Array[Dictionary] = AchievementData.check_and_unlock_all()
	if not newly.is_empty():
		achievements_unlocked.emit(newly)
	_render_achievements()
	UITheme.make_scroll_pass(_ach_vbox)
	_pop_open(_modal_ach)


func _render_achievements() -> void:
	for c in _ach_vbox.get_children():
		c.queue_free()
	var unlocked_cnt: int = SaveManager.unlocked_achievements.size()
	var total_cnt: int = AchievementData.ACHIEVEMENTS.size()
	_ach_sub_lbl.text = "%d / %d rozet açıldı · Her rozet ekstra altın verir" % [unlocked_cnt, total_cnt]

	for ach in AchievementData.ACHIEVEMENTS:
		var aid: String = str(ach["id"])
		var done: bool = SaveManager.has_achievement(aid)
		var goal: int = maxi(1, int(ach["goal"]))
		var prog: int = mini(goal, AchievementData.get_progress(aid))

		var row_card := PanelContainer.new()
		var br: Color = UITheme.STAR_GOLD if done else UITheme.BORDER_LIGHT
		row_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 20, br, 2 if done else 1, 8, 14, 12))

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER

		var well_bg: Color = UITheme.PILL_GOLD_BG if done else Color("#F3F2FA")
		var well := _make_icon_well(str(ach["icon"]), well_bg, 46.0, 22)
		if not done:
			well.modulate = Color(1, 1, 1, 0.72)

		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.add_theme_constant_override("separation", 4)
		mid.add_child(_make_lbl("%s%s" % [str(ach["title"]), "  ✓" if done else ""], 14, UITheme.TEXT_DARK, true))
		mid.add_child(_make_lbl(str(ach["desc"]), 11, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true))

		var pb := ProgressBar.new()
		pb.min_value = 0
		pb.max_value = goal
		pb.value = goal if done else prog
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 8)
		pb.add_theme_stylebox_override("background", UITheme.flat_pill(Color("#EFEEF6")))
		pb.add_theme_stylebox_override("fill", UITheme.flat_pill(UITheme.SUCCESS_GREEN if done else UITheme.PRIMARY))
		mid.add_child(pb)

		var right_vb := VBoxContainer.new()
		right_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		right_vb.add_theme_constant_override("separation", 4)
		right_vb.add_child(UITheme.make_pill(
			"+%d 💰" % int(ach["reward"]),
			UITheme.PILL_GOLD_BG if done else Color("#F3F2FA"),
			UITheme.PILL_GOLD_FG if done else UITheme.TEXT_MUTED,
			_font_bold, 11
		))
		right_vb.add_child(_make_lbl("%d/%d" % [goal if done else prog, goal], 11, UITheme.TEXT_SOFT, true, HORIZONTAL_ALIGNMENT_RIGHT))

		hb.add_child(well)
		hb.add_child(mid)
		hb.add_child(right_vb)
		row_card.add_child(hb)
		_ach_vbox.add_child(row_card)


# ==================== 3. PROFİL & RAPOR (SKILLS / PROFILES / WORDS) ====================
func _build_profile_modal() -> void:
	var sheet := _make_sheet_modal("Profil & Rapor", "Gelişim analizi, aile profilleri ve kelimeler")
	_modal_profile = sheet["overlay"]
	var vb: VBoxContainer = sheet["vb"]

	_prof_tabs_host = VBoxContainer.new()
	vb.add_child(_prof_tabs_host)

	var sb := _make_scroll_box()
	vb.add_child(sb["scroll"])
	_prof_content_vbox = sb["content"]


func open_profile(initial_tab: String = "skills") -> void:
	_prof_tab = initial_tab
	_render_profile_modal()
	_pop_open(_modal_profile)


func _render_profile_modal() -> void:
	for c in _prof_tabs_host.get_children():
		c.queue_free()
	_prof_tabs_host.add_child(UITheme.make_segmented_bar(
		[
			{"id": "skills", "label": "Rapor"},
			{"id": "profiles", "label": "Profiller"},
			{"id": "words", "label": "Kelimeler"}
		],
		_prof_tab,
		func(nid: String):
			_prof_tab = nid
			_render_profile_modal(),
		_font_bold,
		44
	))

	for c in _prof_content_vbox.get_children():
		c.queue_free()

	if _prof_tab == "skills":
		_render_skills_tab()
	elif _prof_tab == "profiles":
		_render_profiles_tab()
	else:
		_render_words_tab()
	UITheme.make_scroll_pass(_prof_content_vbox)


func _render_skills_tab() -> void:
	var act_p: Dictionary = SaveManager.get_active_profile()
	var rank: Dictionary = SaveManager.get_brain_rank()

	# 1) Clean White Identity Card
	var id_card := PanelContainer.new()
	id_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 22, UITheme.BORDER_LIGHT, 1, 10, 14, 14))
	var id_hb := HBoxContainer.new()
	id_hb.add_theme_constant_override("separation", 12)
	id_hb.alignment = BoxContainer.ALIGNMENT_CENTER

	id_hb.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 56.0, UITheme.STAR_GOLD, 0.07))

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 3)
	info_vb.add_child(_make_lbl(str(act_p.get("name", "Kaşif")), 17, UITheme.TEXT_DARK, true))
	info_vb.add_child(_make_lbl("%s %s · %d XP" % [rank["emoji"], rank["title"], int(rank["xp"])], 12, UITheme.TEXT_MUTED, false))

	var pills := HFlowContainer.new()
	pills.add_theme_constant_override("h_separation", 6)
	pills.add_theme_constant_override("v_separation", 4)
	pills.add_child(UITheme.make_pill("%d gün seri" % SaveManager.daily_streak, UITheme.PILL_BLUE_BG, UITheme.PILL_BLUE_FG, _font_bold, 11))
	pills.add_child(UITheme.make_pill("x%d kombo" % maxi(1, SaveManager.best_combo), UITheme.PILL_GOLD_BG, UITheme.PILL_GOLD_FG, _font_bold, 11))
	pills.add_child(UITheme.make_pill("Hız %d" % SaveManager.get_best_blitz_overall(), UITheme.PILL_MINT_BG, UITheme.PILL_MINT_FG, _font_bold, 11))
	info_vb.add_child(pills)
	id_hb.add_child(info_vb)

	var edit_btn := _make_soft_pill_btn("Düzenle", UITheme.PILL_LAVENDER_BG, UITheme.PRIMARY_DARK, 12, 34)
	edit_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	edit_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_profile.visible = false
		edit_preferences_requested.emit()
	)
	id_hb.add_child(edit_btn)
	id_card.add_child(id_hb)
	_prof_content_vbox.add_child(id_card)

	# 2) Soft Lavender Recommended Training Card
	var weakest: Dictionary = SaveManager.get_weakest_skill_meta()
	var w_acc: int = SaveManager.get_skill_accuracy(str(weakest["id"]))
	var adapt_card := PanelContainer.new()
	adapt_card.add_theme_stylebox_override("panel", UITheme.card_box(Color("#F3F0FF"), 22, Color("#DDD6FE"), 1, 8, 16, 14))
	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 8)

	var eb_hb := HBoxContainer.new()
	eb_hb.add_child(UITheme.make_pill("ÖNERİLEN ANTRENMAN", Color("#E4DDFF"), UITheme.PRIMARY_DARK, _font_bold, 10))
	avb.add_child(eb_hb)

	var rec_txt: String
	if w_acc >= 0:
		rec_txt = "%s %s — Doğruluk %%%d · +30 💰" % [weakest["icon"], weakest["name"], w_acc]
	else:
		rec_txt = "%s %s ile 4 soruluk özel antrenmana başla · +30 💰" % [weakest["icon"], weakest["name"]]
	avb.add_child(_make_lbl(rec_txt, 14, UITheme.TEXT_DARK, true, HORIZONTAL_ALIGNMENT_LEFT, true))

	var abtn := UITheme.make_primary_cta("Antrenmana Başla", _font_bold, 46, UITheme.PRIMARY, Color.WHITE, 15)
	abtn.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_profile.visible = false
		adaptive_training_requested.emit(weakest)
	)
	avb.add_child(abtn)
	adapt_card.add_child(avb)
	_prof_content_vbox.add_child(adapt_card)

	# 3) Minimal 2x2 Pure-White Stat Grid
	var stats_grid := GridContainer.new()
	stats_grid.columns = 2
	stats_grid.add_theme_constant_override("h_separation", 10)
	stats_grid.add_theme_constant_override("v_separation", 10)
	for st_item in [
		{"ico": "🧠", "val": str(SaveManager.logic_solved_count), "lbl": "Mantık & 3D", "bg": UITheme.PILL_MINT_BG},
		{"ico": "🔢", "val": str(SaveManager.math_solved_count), "lbl": "Matematik", "bg": UITheme.PILL_BLUE_BG},
		{"ico": "📝", "val": str(SaveManager.discovered_words.size()), "lbl": "Kelime", "bg": UITheme.PILL_GOLD_BG},
		{"ico": "🧸", "val": str(SaveManager.preschool_solved_count), "lbl": "Okul Öncesi", "bg": UITheme.PILL_CORAL_BG}
	]:
		var sp := PanelContainer.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 18, UITheme.BORDER_LIGHT, 1, 8, 12, 12))
		var shb := HBoxContainer.new()
		shb.add_theme_constant_override("separation", 10)
		shb.alignment = BoxContainer.ALIGNMENT_CENTER
		shb.add_child(_make_icon_well(str(st_item["ico"]), st_item["bg"], 40.0, 19))
		var svb := VBoxContainer.new()
		svb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		svb.add_theme_constant_override("separation", 0)
		svb.add_child(_make_lbl(str(st_item["val"]), 18, UITheme.TEXT_DARK, true))
		svb.add_child(_make_lbl(str(st_item["lbl"]), 12, UITheme.TEXT_MUTED, false))
		shb.add_child(svb)
		sp.add_child(shb)
		stats_grid.add_child(sp)
	_prof_content_vbox.add_child(stats_grid)

	# 4) Grouped Pure-White Skill Analysis Card
	_prof_content_vbox.add_child(_make_lbl("BECERİ ANALİZİ", 11, UITheme.TEXT_MUTED, true))

	var sk_card := PanelContainer.new()
	sk_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 22, UITheme.BORDER_LIGHT, 1, 10, 16, 16))
	var sk_vb := VBoxContainer.new()
	sk_vb.add_theme_constant_override("separation", 12)
	for meta in SaveManager.SKILL_META:
		var cid: String = str(meta["id"])
		var acc: int = SaveManager.get_skill_accuracy(cid)
		var tot: int = SaveManager.get_skill_total(cid)
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 5)

		var top := HBoxContainer.new()
		var nl := _make_lbl("%s %s" % [meta["icon"], meta["name"]], 13, UITheme.TEXT_DARK, true)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var val_txt: String = "%%%d · %d" % [acc, tot] if acc >= 0 else "Henüz yok"
		var val_col: Color = UITheme.SUCCESS_GREEN if acc >= 80 else (Color("#D97706") if acc >= 55 else (UITheme.CORAL_RED if acc >= 0 else UITheme.TEXT_SOFT))
		top.add_child(nl)
		top.add_child(_make_lbl(val_txt, 12, val_col, true))

		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 100
		bar.value = maxi(0, acc)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 8)
		var fcol: Color = UITheme.SUCCESS_GREEN if acc >= 80 else (Color("#FFA928") if acc >= 55 else UITheme.CORAL_RED)
		bar.add_theme_stylebox_override("background", UITheme.flat_pill(Color("#EFEEF6")))
		bar.add_theme_stylebox_override("fill", UITheme.flat_pill(fcol if acc >= 0 else Color("#DAD8EA")))

		row.add_child(top)
		row.add_child(bar)
		sk_vb.add_child(row)
	sk_card.add_child(sk_vb)
	_prof_content_vbox.add_child(sk_card)


func _render_profiles_tab() -> void:
	_prof_content_vbox.add_child(_make_lbl("AİLE PROFİLLERİ (%d/4)" % SaveManager.profiles.size(), 11, UITheme.TEXT_MUTED, true))
	_prof_content_vbox.add_child(_make_lbl("Her profilin ilerlemesi, yıldızları ve mağaza eşyaları ayrı saklanır.", 12, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true))

	for p in SaveManager.profiles:
		var pid: String = str(p["id"])
		var is_act: bool = (pid == SaveManager.active_profile_id)
		var pcard := PanelContainer.new()
		pcard.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 20, UITheme.PRIMARY if is_act else UITheme.BORDER_LIGHT, 2 if is_act else 1, 8, 14, 12))

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER

		var char_id: String = _resolve_char_id_for_profile(p)
		hb.add_child(UITheme.make_avatar_widget(char_id, 48.0, UITheme.PRIMARY if is_act else UITheme.STAR_GOLD, 0.07))

		var nm_vb := VBoxContainer.new()
		nm_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_vb.add_theme_constant_override("separation", 2)
		nm_vb.add_child(_make_lbl(str(p["name"]), 16, UITheme.TEXT_DARK, true))
		var p_persona: String = str(p.get("persona_title", ""))
		var sub_txt: String = p_persona if p_persona != "" else ("Seviye: %s" % str(p.get("tier", "ilkokul")).capitalize())
		nm_vb.add_child(_make_lbl(sub_txt, 12, UITheme.TEXT_MUTED, false))
		hb.add_child(nm_vb)

		if is_act:
			var act_pill := UITheme.make_pill("Aktif ✓", UITheme.PILL_MINT_BG, UITheme.PILL_MINT_FG, _font_bold, 12)
			act_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hb.add_child(act_pill)
		else:
			var sw := _make_soft_pill_btn("Geçiş Yap", UITheme.PILL_LAVENDER_BG, UITheme.PRIMARY_DARK, 12, 34, 88)
			sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sw.pressed.connect(func():
				SoundFX.play_hint()
				SaveManager.switch_profile(pid)
				profile_changed.emit()
				_render_profile_modal()
			)
			hb.add_child(sw)

		pcard.add_child(hb)
		_prof_content_vbox.add_child(pcard)

	if SaveManager.profiles.size() < 4:
		var wiz_btn := UITheme.make_primary_cta("+ Yeni Profil Ekle (%d/4)" % SaveManager.profiles.size(), _font_bold, 48, UITheme.PRIMARY, Color.WHITE, 15)
		wiz_btn.pressed.connect(func():
			SoundFX.play_ui_click()
			_modal_profile.visible = false
			new_profile_wizard_requested.emit()
		)
		_prof_content_vbox.add_child(wiz_btn)

	_prof_content_vbox.add_child(_make_lbl("DENEYİM AYARLARI", 11, UITheme.TEXT_MUTED, true))

	var pref_card := PanelContainer.new()
	pref_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 20, UITheme.BORDER_LIGHT, 1, 8, 16, 12))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	pv.add_child(_make_toggle_row("Fon Müziği", "Menü ve oyun içi hafif arka plan müziği", SaveManager.bgm_enabled, func():
		SaveManager.bgm_enabled = not SaveManager.bgm_enabled
		SaveManager.save_data()
		SoundFX.sync_bgm()
		SoundFX.play_ui_click()
		profile_changed.emit()
		_render_profile_modal()
	))
	pv.add_child(_make_divider())
	pv.add_child(_make_toggle_row("Titreşim", "Dokunuş ve doğru cevap geri bildirimi", SaveManager.haptics_enabled, func():
		SaveManager.haptics_enabled = not SaveManager.haptics_enabled
		SaveManager.save_data()
		SoundFX.play_ui_click()
		_render_profile_modal()
	))
	pref_card.add_child(pv)
	_prof_content_vbox.add_child(pref_card)


func _render_words_tab() -> void:
	var words: Array[String] = SaveManager.discovered_words
	if words.is_empty():
		var emp_card := PanelContainer.new()
		emp_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 24, UITheme.BORDER_LIGHT, 1, 10, 24, 30))
		var evb := VBoxContainer.new()
		evb.alignment = BoxContainer.ALIGNMENT_CENTER
		evb.add_theme_constant_override("separation", 12)
		var well_cc := CenterContainer.new()
		well_cc.add_child(_make_icon_well("📝", UITheme.PILL_LAVENDER_BG, 68.0, 32))
		evb.add_child(well_cc)
		evb.add_child(_make_lbl("Kelime Defterin Henüz Boş", 17, UITheme.TEXT_DARK, true, HORIZONTAL_ALIGNMENT_CENTER, true))
		evb.add_child(_make_lbl("Kelime Akademisi'nde köprü kurdukça keşfettiğin kelimeler burada toplanır. Dokunarak telaffuzlarını dinleyebilirsin.", 13, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER, true))
		emp_card.add_child(evb)
		_prof_content_vbox.add_child(emp_card)
		return

	var sum_hb := HBoxContainer.new()
	sum_hb.add_child(UITheme.make_pill("%d kelime keşfedildi · Dinlemek için dokun" % words.size(), UITheme.PILL_LAVENDER_BG, UITheme.PRIMARY_DARK, _font_bold, 12))
	_prof_content_vbox.add_child(sum_hb)

	for ln in range(2, 10):
		var grp: Array[String] = []
		for w in words:
			if w.length() == ln:
				grp.append(w)
		if grp.is_empty():
			continue
		grp.sort()
		var gcard := PanelContainer.new()
		gcard.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 20, UITheme.BORDER_LIGHT, 1, 8, 14, 14))
		var gvb := VBoxContainer.new()
		gvb.add_theme_constant_override("separation", 10)
		var ghd := HBoxContainer.new()
		var glbl := _make_lbl("%d Harfli Kelimeler" % ln, 14, UITheme.TEXT_DARK, true)
		glbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ghd.add_child(glbl)
		ghd.add_child(UITheme.make_pill(str(grp.size()), UITheme.PILL_GOLD_BG, UITheme.PILL_GOLD_FG, _font_bold, 11))
		gvb.add_child(ghd)

		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		for w in grp:
			var chip := _make_soft_pill_btn(w, UITheme.PILL_LAVENDER_BG, UITheme.PRIMARY_DARK, 13, 36)
			chip.pressed.connect(func():
				SoundFX.play_ui_click()
				SoundFX.speak_tr(WordDB.to_tr_lower(w))
			)
			flow.add_child(chip)
		gvb.add_child(flow)
		gcard.add_child(gvb)
		_prof_content_vbox.add_child(gcard)
