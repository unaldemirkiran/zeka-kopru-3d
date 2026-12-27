class_name HomeTabsUI
extends Control

## ZekaKöprü 3D — BilsemPlus Tarzı Tab 2 (Denemeler), Tab 3 (Yarışmalar), Tab 4 (Bilişsel Testler), Tab 5 (Profil & Analiz)

signal open_level_intro(payload: Dictionary)
signal start_daily
signal start_adaptive
signal start_arena
signal start_blitz
signal start_iq_test
signal start_cognitive_game(game_id: String)
signal start_endless(subject: String)
signal switch_map_academy(subject: String)
signal open_shop
signal open_chars
signal open_achievements
signal open_profiles
signal open_settings
signal open_words

var _font_bold: Font
var _font_reg: Font
var _safe_top: int = 16
var _safe_bottom: int = 18
var _bottom_nav_h: int = 86

var _pages: Array[ScrollContainer] = []
var _page_vboxes: Array[VBoxContainer] = []
var _active_page_idx: int = -1

# Profil analysis tab state
var _analysis_main_tab: String = "general"  # "general" | "skills"
var _analysis_filter: String = "all"        # "all" | "logic" | "math"
var _leaderboard_box: VBoxContainer


func setup(font_bold: Font, font_reg: Font, safe_top: int = 16, safe_bottom: int = 18) -> void:
	_font_bold = font_bold
	_font_reg = font_reg
	_safe_top = safe_top
	_safe_bottom = safe_bottom
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not ArenaNetwork.leaderboard_loaded.is_connected(_on_leaderboard_loaded):
		ArenaNetwork.leaderboard_loaded.connect(_on_leaderboard_loaded)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = UITheme.BG_CANVAS
	add_child(bg)

	for i in range(4):
		var sc := ScrollContainer.new()
		sc.scroll_deadzone = 8
		sc.set_anchors_preset(Control.PRESET_FULL_RECT)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		sc.visible = false
		add_child(sc)

		var mg := MarginContainer.new()
		mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mg.add_theme_constant_override("margin_left", 16)
		mg.add_theme_constant_override("margin_right", 16)
		mg.add_theme_constant_override("margin_top", _safe_top + 10)
		mg.add_theme_constant_override("margin_bottom", _bottom_nav_h + _safe_bottom + 14)
		sc.add_child(mg)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 14)
		mg.add_child(vb)

		_pages.append(sc)
		_page_vboxes.append(vb)


func set_safe_area(safe_top: int, safe_bottom: int, bottom_nav_h: int = 86) -> void:
	_safe_top = safe_top
	_safe_bottom = safe_bottom
	_bottom_nav_h = bottom_nav_h
	for sc in _pages:
		if sc.get_child_count() > 0:
			var mg: MarginContainer = sc.get_child(0) as MarginContainer
			mg.add_theme_constant_override("margin_top", _safe_top + 10)
			mg.add_theme_constant_override("margin_bottom", _bottom_nav_h + _safe_bottom + 24)


func show_tab(tab_index: int) -> void:
	# tab_index: 1=Denemeler, 2=Yarışmalar, 3=Bilişsel, 4=Profil
	var page_i: int = tab_index - 1
	_active_page_idx = page_i
	for i in range(_pages.size()):
		_pages[i].visible = (i == page_i)
	if page_i >= 0 and page_i < _pages.size():
		refresh_active_tab()


func refresh_active_tab() -> void:
	if _active_page_idx < 0 or _active_page_idx >= _page_vboxes.size():
		return
	match _active_page_idx:
		0: _build_denemeler(_page_vboxes[0])
		1: _build_yarismalar(_page_vboxes[1])
		2: _build_bilissel(_page_vboxes[2])
		3: _build_profil(_page_vboxes[3])
	UITheme.make_scroll_pass(_page_vboxes[_active_page_idx])


func _clear(vb: VBoxContainer) -> void:
	for c in vb.get_children():
		c.queue_free()


func _make_label(txt: String, fsz: int, col: Color = UITheme.TEXT_DARK, bold: bool = true, align: int = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = align as HorizontalAlignment
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bold and _font_bold != null:
		l.add_theme_font_override("font", _font_bold)
	elif not bold and _font_reg != null:
		l.add_theme_font_override("font", _font_reg)
	l.add_theme_font_size_override("font_size", fsz)
	l.add_theme_color_override("font_color", col)
	return l


func _make_row_card(icon_node: Control, title: String, subtitle: String, trailing: Control, on_tap: Callable, border_col: Color = UITheme.BORDER_LIGHT) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 74)
	btn.add_theme_stylebox_override("normal", UITheme.card_box(UITheme.SURFACE_WHITE, 22, border_col, 1, 10, 14, 10))
	btn.add_theme_stylebox_override("hover", UITheme.card_box(Color("#FCFBFF"), 22, UITheme.PRIMARY_SOFT, 2, 10, 14, 10))
	btn.add_theme_stylebox_override("pressed", UITheme.card_box(Color("#F3F2FA"), 22, border_col, 1, 4, 14, 10))
	CelebrationFX.attach_button_juice(btn)
	btn.pressed.connect(func():
		SoundFX.play_ui_click()
		on_tap.call()
	)

	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mg.add_theme_constant_override("margin_left", 14)
	mg.add_theme_constant_override("margin_right", 14)
	mg.add_theme_constant_override("margin_top", 10)
	mg.add_theme_constant_override("margin_bottom", 10)
	btn.add_child(mg)

	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 12)
	if icon_node != null:
		hb.add_child(icon_node)
	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.alignment = BoxContainer.ALIGNMENT_CENTER
	tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tvb.add_theme_constant_override("separation", 2)
	tvb.add_child(_make_label(title, 16, UITheme.TEXT_DARK, true))
	if subtitle != "":
		tvb.add_child(_make_label(subtitle, 12, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true))
	hb.add_child(tvb)
	if trailing != null:
		hb.add_child(trailing)
	mg.add_child(hb)
	return btn


# ==================== TAB 2: DENEMELER (Image 4) ====================
func _build_denemeler(vb: VBoxContainer) -> void:
	_clear(vb)

	var hdr := _make_label("Keşif & Deneme", 28, UITheme.TEXT_DARK, true)
	vb.add_child(hdr)

	# Hero Gradient Card: Galaktik Zeka Denemesi
	var hero := UITheme.make_rounded_art("deneme_hero.svg", 26, Vector2(0, 296), Color("#5D4BF0"))
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h_pad := MarginContainer.new()
	h_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	h_pad.add_theme_constant_override("margin_left", 18)
	h_pad.add_theme_constant_override("margin_right", 18)
	h_pad.add_theme_constant_override("margin_top", 16)
	h_pad.add_theme_constant_override("margin_bottom", 16)
	hero.add_child(h_pad)

	var hvb := VBoxContainer.new()
	hvb.add_theme_constant_override("separation", 10)
	h_pad.add_child(hvb)

	var time_pill_row := HBoxContainer.new()
	var tp_lbl := UITheme.make_pill(
		"✓ Bugün tamamlandı" if SaveManager.is_daily_logic_done_today() else "Günlük Deneme • Bugün aktif",
		Color(1, 1, 1, 0.22), Color.WHITE, _font_bold, 11, "alarm_clock", 14.0
	)
	time_pill_row.add_child(tp_lbl)
	hvb.add_child(time_pill_row)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 2)
	var t_line1 := _make_label("Galaktik Zeka", 26, Color.WHITE, true)
	var t_line2 := _make_label("Denemesi", 26, Color("#FFE066"), true)
	var t_sub := _make_label("5 soru · yaklaşık 4 dakika · +50 Altın", 13, Color(1, 1, 1, 0.90), false)
	title_box.add_child(t_line1)
	title_box.add_child(t_line2)
	title_box.add_child(t_sub)
	hvb.add_child(title_box)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hvb.add_child(sp)

	# 2 Frosted mini stat tiles
	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 10)
	for spec in [
		{"ico": "star_gold", "lbl": "En iyi skorun", "val": "5/5" if SaveManager.is_daily_logic_done_today() else "0/5"},
		{"ico": "trophy_gold", "lbl": "Kupan", "val": str(SaveManager.trophies)}
	]:
		var stp := PanelContainer.new()
		stp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var stsb := UITheme.card_box(Color(0.20, 0.14, 0.48, 0.44), 18, Color(1, 1, 1, 0.34), 1, 0, 12, 9)
		stp.add_theme_stylebox_override("panel", stsb)
		var shb := HBoxContainer.new()
		shb.add_theme_constant_override("separation", 8)
		shb.add_child(GlossyIcons.create(str(spec["ico"]), Vector2(28, 28)))
		var svb := VBoxContainer.new()
		svb.add_theme_constant_override("separation", 0)
		svb.add_child(_make_label(str(spec["lbl"]), 11, Color(1, 1, 1, 0.88), false))
		svb.add_child(_make_label(str(spec["val"]), 19, Color.WHITE, true))
		shb.add_child(svb)
		stp.add_child(shb)
		stats_row.add_child(stp)
	hvb.add_child(stats_row)

	var start_btn := UITheme.make_primary_cta("▶  Başla", _font_bold, 54, Color.WHITE, UITheme.PRIMARY_DARK, 19)
	start_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		start_daily.emit()
	)
	hvb.add_child(start_btn)
	vb.add_child(hero)

	# Kişisel Antrenman (Image 4's Yanlışlarım bordered pill card!)
	var weakest: Dictionary = SaveManager.get_weakest_skill_meta()
	var w_card := _make_row_card(
		GlossyIcons.create("wrong_doc", Vector2(44, 44)),
		"Hedef Odaklı Antrenman • " + str(weakest["name"]),
		"Zayıf konularını güçlendir ve yıldız topla.",
		GlossyIcons.create("next_chevron", Vector2(18, 18), UITheme.TEXT_MUTED),
		func(): start_adaptive.emit(),
		Color("#D5D0F8")
	)
	vb.add_child(w_card)

	# Section: Galaksi Akademileri
	var sec_hb := HBoxContainer.new()
	var s_lbl := _make_label("Galaksi Akademileri", 19, UITheme.TEXT_DARK, true)
	s_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec_hb.add_child(s_lbl)
	sec_hb.add_child(_make_label("4 gezegen", 13, UITheme.TEXT_MUTED, false))
	vb.add_child(sec_hb)

	# Vibrant Blue Hero Banner Card (Image 4 bottom card!)
	var logic_banner := UITheme.make_rounded_art("course_banner_blue.svg", 24, Vector2(0, 148), Color("#2582F6"))
	logic_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lb_btn := Button.new()
	lb_btn.flat = true
	lb_btn.focus_mode = Control.FOCUS_NONE
	lb_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	lb_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	lb_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		switch_map_academy.emit("logic")
	)
	CelebrationFX.attach_button_juice(lb_btn)
	var lb_mg := MarginContainer.new()
	lb_mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	lb_mg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb_mg.add_theme_constant_override("margin_left", 18)
	lb_mg.add_theme_constant_override("margin_right", 18)
	lb_mg.add_theme_constant_override("margin_top", 16)
	lb_mg.add_theme_constant_override("margin_bottom", 16)
	var lb_vb := VBoxContainer.new()
	lb_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb_vb.add_theme_constant_override("separation", 6)
	var pill_row := HBoxContainer.new()
	pill_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill_row.add_child(UITheme.make_pill("60 bölüm • ★ %d/180" % SaveManager.get_subject_stars("logic"), Color(1, 1, 1, 0.22), Color.WHITE, _font_bold, 11))
	lb_vb.add_child(pill_row)
	var l_t := _make_label("Mantık & 3D Küp Gezegeni", 21, Color.WHITE, true)
	var l_s := _make_label("Sudoku, Matris, Terazi & 3D Küp", 13, Color(1, 1, 1, 0.90), false)
	lb_vb.add_child(l_t)
	lb_vb.add_child(l_s)
	lb_mg.add_child(lb_vb)
	logic_banner.add_child(lb_mg)
	logic_banner.add_child(lb_btn)
	vb.add_child(logic_banner)

	# Other 3 academies in vibrant rounded cards
	var other_acads := [
		{"id": "math", "name": "Matematik Yörüngesi", "sub": "60 bölüm · Hızlı hesap & denklem", "bg": "#12B886", "dark": "#087F5B", "max": 180},
		{"id": "word", "name": "Türkçe Kelime Köprüsü", "sub": "44.500+ kelime · Harf macerası", "bg": "#FF922B", "dark": "#D9480F", "max": 180},
		{"id": "preschool", "name": "Okul Öncesi Gezegeni", "sub": "20 eğlenceli oyun · 4–6 Yaş", "bg": "#FF5D8F", "dark": "#C2255C", "max": 60}
	]
	for ac in other_acads:
		var aid: String = str(ac["id"])
		var stars_have: int = SaveManager.get_subject_stars(aid)
		var card_b := Button.new()
		card_b.focus_mode = Control.FOCUS_NONE
		card_b.custom_minimum_size = Vector2(0, 82)
		card_b.add_theme_stylebox_override("normal", UITheme.card_box(Color(str(ac["bg"])), 22, Color(str(ac["dark"])), 0, 10, 16, 12))
		card_b.add_theme_stylebox_override("hover", UITheme.card_box(Color(str(ac["bg"])).lightened(0.05), 22, Color.TRANSPARENT, 0, 10, 16, 12))
		card_b.add_theme_stylebox_override("pressed", UITheme.card_box(Color(str(ac["bg"])).darkened(0.08), 22, Color.TRANSPARENT, 0, 4, 16, 12))
		CelebrationFX.attach_button_juice(card_b)
		card_b.pressed.connect(func():
			SoundFX.play_ui_click()
			switch_map_academy.emit(aid)
		)
		var c_mg := MarginContainer.new()
		c_mg.set_anchors_preset(Control.PRESET_FULL_RECT)
		c_mg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c_mg.add_theme_constant_override("margin_left", 16)
		c_mg.add_theme_constant_override("margin_right", 16)
		c_mg.add_theme_constant_override("margin_top", 10)
		c_mg.add_theme_constant_override("margin_bottom", 10)
		var chb := HBoxContainer.new()
		chb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chb.alignment = BoxContainer.ALIGNMENT_CENTER
		var cvb := VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvb.add_theme_constant_override("separation", 2)
		cvb.add_child(_make_label(str(ac["name"]), 18, Color.WHITE, true))
		cvb.add_child(_make_label(str(ac["sub"]), 12, Color(1, 1, 1, 0.90), false))
		chb.add_child(cvb)
		var st_pill := UITheme.make_pill("★ %d/%d" % [stars_have, int(ac["max"])], Color(1, 1, 1, 0.26), Color.WHITE, _font_bold, 12)
		st_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chb.add_child(st_pill)
		c_mg.add_child(chb)
		card_b.add_child(c_mg)
		vb.add_child(card_b)

	vb.add_child(_make_row_card(
		GlossyIcons.create("star_gold", Vector2(36, 36)),
		"Sonsuz Yörünge Modu",
		"Sınırsız soru serisi • Rekor: %d" % maxi(SaveManager.best_endless_logic, SaveManager.best_endless_math),
		GlossyIcons.create("next_chevron", Vector2(18, 18), UITheme.TEXT_MUTED),
		func(): start_endless.emit(SaveManager.selected_subject)
	))
	vb.add_child(_make_row_card(
		GlossyIcons.create("book_open", Vector2(36, 36)),
		"Kelime Defterim",
		"Keşfedilen Türkçe kelime: %d" % SaveManager.discovered_words.size(),
		GlossyIcons.create("next_chevron", Vector2(18, 18), UITheme.TEXT_MUTED),
		func(): open_words.emit()
	))


# ==================== TAB 3: YARIŞMALAR (Image 3) ====================
func _build_yarismalar(vb: VBoxContainer) -> void:
	_clear(vb)

	var prof: Dictionary = SaveManager.get_active_profile()
	var league: Dictionary = SaveManager.get_league_info()

	vb.add_child(UITheme.make_page_header(
		"Köprü Arenası",
		"%d kupa · 1v1 gezegen düellosu ve galaksi ligi" % SaveManager.trophies,
		"nav_podium", null, _font_bold, _font_reg
	))

	# Main White 1v1 Gezegen Düellosu Card
	var arena_card := PanelContainer.new()
	arena_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 28, UITheme.BORDER_LIGHT, 1, 14, 16, 16))
	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 12)

	var a_top := HBoxContainer.new()
	a_top.add_theme_constant_override("separation", 10)
	a_top.add_child(GlossyIcons.create("vs_emblem", Vector2(40, 40)))
	var atvb := VBoxContainer.new()
	atvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	atvb.add_theme_constant_override("separation", 1)
	atvb.add_child(_make_label("1v1 Gezegen Düellosu", 19, UITheme.TEXT_DARK, true))
	atvb.add_child(_make_label("Gerçek oyuncularla canlı 1v1 zeka düellosu!", 12, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true))
	a_top.add_child(atvb)
	avb.add_child(a_top)

	# Illustrated Arena Banner with overlaid Player & Opponent Circular Avatars!
	var banner := UITheme.make_rounded_art("arena_banner.svg", 22, Vector2(0, 198), Color("#62B9FF"))
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(overlay)

	# Left Player Avatar + Name Pill
	var left_wrap := VBoxContainer.new()
	left_wrap.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	left_wrap.offset_left = 34
	left_wrap.offset_right = 142
	left_wrap.offset_top = -54
	left_wrap.offset_bottom = 66
	left_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	left_wrap.add_theme_constant_override("separation", 8)
	left_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p_av_cc := CenterContainer.new()
	p_av_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_av_cc.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 80.0, UITheme.PRIMARY, 0.08))
	var p_name_cc := CenterContainer.new()
	p_name_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_name_cc.add_child(UITheme.make_pill(str(prof.get("name", "Sen")), Color(1, 1, 1, 0.96), UITheme.TEXT_DARK, _font_bold, 12))
	left_wrap.add_child(p_av_cc)
	left_wrap.add_child(p_name_cc)
	overlay.add_child(left_wrap)

	# Right Opponent Avatar + Name Pill
	var right_wrap := VBoxContainer.new()
	right_wrap.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	right_wrap.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right_wrap.offset_left = -142
	right_wrap.offset_right = -34
	right_wrap.offset_top = -54
	right_wrap.offset_bottom = 66
	right_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	right_wrap.add_theme_constant_override("separation", 8)
	right_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var o_av_cc := CenterContainer.new()
	o_av_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var opp_char: String = "robot" if SaveManager.selected_char == "owl" else "owl"
	var opp_name: String = "Robot Zeka" if opp_char == "robot" else "Baykuş Bilge"
	o_av_cc.add_child(UITheme.make_avatar_widget(opp_char, 80.0, Color("#28C76F"), 0.08))
	var o_name_cc := CenterContainer.new()
	o_name_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	o_name_cc.add_child(UITheme.make_pill(opp_name, Color(1, 1, 1, 0.96), UITheme.TEXT_DARK, _font_bold, 11))
	right_wrap.add_child(o_av_cc)
	right_wrap.add_child(o_name_cc)
	overlay.add_child(right_wrap)

	avb.add_child(banner)

	# 3 Mini Reward Stat Cards (+30 Kazan / +8 Berabere / -15 Kaybet)
	var rew_row := HBoxContainer.new()
	rew_row.add_theme_constant_override("separation", 10)
	for rs in [
		{"ico": "trophy_gold", "val": "+30", "lbl": "Kazan"},
		{"ico": "shield_check", "val": "+8", "lbl": "Berabere"},
		{"ico": "cross_red", "val": "−15", "lbl": "Kaybet"}
	]:
		var rc := PanelContainer.new()
		rc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rc.add_theme_stylebox_override("panel", UITheme.card_box(Color("#FDFCFE"), 20, UITheme.BORDER_LIGHT, 1, 6, 8, 12))
		var rvb := VBoxContainer.new()
		rvb.alignment = BoxContainer.ALIGNMENT_CENTER
		rvb.add_theme_constant_override("separation", 4)
		var ic_c := CenterContainer.new()
		ic_c.add_child(GlossyIcons.create(str(rs["ico"]), Vector2(36, 36)))
		rvb.add_child(ic_c)
		rvb.add_child(_make_label(str(rs["val"]), 21, UITheme.TEXT_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))
		rvb.add_child(_make_label(str(rs["lbl"]), 12, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER))
		rc.add_child(rvb)
		rew_row.add_child(rc)
	avb.add_child(rew_row)

	var find_btn := UITheme.make_primary_cta("▶   Rakip Bul", _font_bold, 56, UITheme.PRIMARY, Color.WHITE, 18)
	find_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		start_arena.emit()
	)
	avb.add_child(find_btn)
	arena_card.add_child(avb)
	vb.add_child(arena_card)

	# 60 sn Yıldız Hızı (Blitz) Card
	var blitz_pill := UITheme.make_pill("Oyna >", UITheme.PILL_LAVENDER_BG, UITheme.PRIMARY, _font_bold, 12)
	blitz_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vb.add_child(_make_row_card(
		GlossyIcons.create("alarm_clock", Vector2(40, 40)),
		"60 sn Yıldız Hızı (Blitz)",
		"Rekor: %d soru • Komboda +3 sn bonus!" % SaveManager.get_best_blitz_overall(),
		blitz_pill,
		func(): start_blitz.emit()
	))

	# Galaksi Ligi Section
	vb.add_child(_make_label("Galaksi Ligi", 20, UITheme.TEXT_DARK, true))
	var league_card := PanelContainer.new()
	league_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 26, UITheme.BORDER_LIGHT, 1, 12, 16, 14))
	var lhb := HBoxContainer.new()
	lhb.alignment = BoxContainer.ALIGNMENT_CENTER
	lhb.add_theme_constant_override("separation", 14)
	var sh_rect := TextureRect.new()
	sh_rect.custom_minimum_size = Vector2(72, 72)
	sh_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sh_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sh_rect.texture = UITheme.load_art("league_shield.svg")
	lhb.add_child(sh_rect)
	var lvb := VBoxContainer.new()
	lvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvb.add_theme_constant_override("separation", 2)
	lvb.add_child(_make_label(str(league["name"]), 20, UITheme.TEXT_DARK, true))
	lvb.add_child(_make_label("%d kupa" % SaveManager.trophies, 14, UITheme.TEXT_MUTED, false))
	lvb.add_child(_make_label(str(league["tier"]), 13, UITheme.PRIMARY, true))
	lhb.add_child(lvb)
	league_card.add_child(lhb)
	vb.add_child(league_card)

	# Canlı Sıralama (Gerçek Oyuncular)
	vb.add_child(_make_label("Canlı Sıralama (İlk 5)", 18, UITheme.TEXT_DARK, true))
	var lb_card := PanelContainer.new()
	lb_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 24, UITheme.BORDER_LIGHT, 1, 10, 14, 12))
	_leaderboard_box = VBoxContainer.new()
	_leaderboard_box.add_theme_constant_override("separation", 8)
	_leaderboard_box.add_child(_make_label("Çevrimiçi sıralama yükleniyor…", 13, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER))
	lb_card.add_child(_leaderboard_box)
	vb.add_child(lb_card)
	ArenaNetwork.fetch_leaderboard(5)

	vb.add_child(_make_row_card(
		GlossyIcons.create("trophy_gold", Vector2(36, 36)),
		"Başarımlar & Rozetler",
		"%d / %d rozet açıldı • Ekstra altın ödülleri" % [SaveManager.unlocked_achievements.size(), AchievementData.ACHIEVEMENTS.size()],
		GlossyIcons.create("next_chevron", Vector2(18, 18), UITheme.TEXT_MUTED),
		func(): open_achievements.emit()
	))


func _on_leaderboard_loaded(entries: Array) -> void:
	if _leaderboard_box == null or not is_instance_valid(_leaderboard_box):
		return
	_clear(_leaderboard_box)
	if entries.is_empty():
		_leaderboard_box.add_child(_make_label("Henüz sıralama verisi yok — ilk maçını oyna!", 13, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER, true))
		return
	for i in range(entries.size()):
		var it: Variant = entries[i]
		if typeof(it) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = it
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		var rank_s: String = "🥇" if i == 0 else ("🥈" if i == 1 else ("🥉" if i == 2 else "#%d" % (i + 1)))
		var rk := _make_label(rank_s, 16 if i < 3 else 13, UITheme.TEXT_DARK if i >= 3 else UITheme.STAR_GOLD, true, HORIZONTAL_ALIGNMENT_CENTER)
		rk.custom_minimum_size = Vector2(30, 0)
		row.add_child(rk)
		row.add_child(UITheme.make_avatar_widget(str(d.get("avatar", "fox")), 34.0, UITheme.PRIMARY if i == 0 else UITheme.BORDER_LIGHT, 0.07))
		var nm_vb := VBoxContainer.new()
		nm_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_vb.add_theme_constant_override("separation", 0)
		nm_vb.add_child(_make_label(str(d.get("name", "Kaşif")), 14, UITheme.TEXT_DARK, true))
		nm_vb.add_child(_make_label("%dG · %dB · %dM" % [int(d.get("wins", 0)), int(d.get("draws", 0)), int(d.get("losses", 0))], 11, UITheme.TEXT_MUTED, false))
		row.add_child(nm_vb)
		row.add_child(UITheme.make_pill("🏆 %d" % int(d.get("trophies", 0)), UITheme.PILL_GOLD_BG, UITheme.PILL_GOLD_FG, _font_bold, 12))
		_leaderboard_box.add_child(row)


# ==================== TAB 4: BİLİŞSEL TESTLER & OYUNLAR (Image 6) ====================
func _build_bilissel(vb: VBoxContainer) -> void:
	_clear(vb)

	vb.add_child(UITheme.make_page_header(
		"Zeka Laboratuvarı",
		"%d/%d rozet · Potansiyelini keşfet" % [SaveManager.unlocked_achievements.size(), AchievementData.ACHIEVEMENTS.size()],
		"nav_clipboard", null, _font_bold, _font_reg
	))

	# Featured IQ Test Hero Card starring Baykuş Bilge!
	var iq_card := UITheme.make_rounded_art("iq_hero.svg", 26, Vector2(0, 236), Color("#FBF9F4"))
	iq_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var iq_mg := MarginContainer.new()
	iq_mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	iq_mg.add_theme_constant_override("margin_left", 18)
	iq_mg.add_theme_constant_override("margin_right", 18)
	iq_mg.add_theme_constant_override("margin_top", 18)
	iq_mg.add_theme_constant_override("margin_bottom", 18)
	iq_card.add_child(iq_mg)

	var iq_vb := VBoxContainer.new()
	iq_vb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	iq_vb.add_theme_constant_override("separation", 8)
	var pop_row := HBoxContainer.new()
	pop_row.add_child(UITheme.make_pill("Öne Çıkan", UITheme.PILL_GOLD_BG, UITheme.PILL_GOLD_FG, _font_bold, 11, "star_gold", 14.0))
	iq_vb.add_child(pop_row)
	iq_vb.add_child(_make_label("ZekaKöprü\nPotansiyel &\nBİLSEM Testi", 22, Color("#1D254F"), true))
	var iq_sub: String
	var iq_cta: String
	if SaveManager.last_iq_score > 0:
		iq_sub = "Son sonuç: IQ %d · %s" % [SaveManager.last_iq_score, SaveManager.last_iq_label]
		iq_cta = "Tekrar Çöz  >"
	else:
		iq_sub = "8 soru · Matris, Dizi & 3D Küp"
		iq_cta = "Teste Başla  >"
	iq_vb.add_child(_make_label(iq_sub, 12, Color("#4D4F6A"), false, HORIZONTAL_ALIGNMENT_LEFT, true))
	var iq_sp := Control.new()
	iq_sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	iq_vb.add_child(iq_sp)
	var iq_btn := UITheme.make_primary_cta(iq_cta, _font_bold, 44, UITheme.PRIMARY, Color.WHITE, 14)
	iq_btn.custom_minimum_size = Vector2(156, 44)
	iq_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		start_iq_test.emit()
	)
	iq_vb.add_child(iq_btn)
	iq_mg.add_child(iq_vb)
	vb.add_child(iq_card)

	# Section Header with purple vertical accent bar (Image 6!)
	var sec_row := HBoxContainer.new()
	sec_row.add_theme_constant_override("separation", 10)
	var bar := Panel.new()
	bar.custom_minimum_size = Vector2(6, 40)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = UITheme.PRIMARY
	bsb.set_corner_radius_all(99)
	bar.add_theme_stylebox_override("panel", bsb)
	sec_row.add_child(bar)
	var stvb := VBoxContainer.new()
	stvb.add_theme_constant_override("separation", 1)
	stvb.add_child(_make_label("Gezegen Oyunları", 20, UITheme.TEXT_DARK, true))
	stvb.add_child(_make_label("Kahramanlarımızla puanlı zekâ ve keşif oyunları", 12, UITheme.TEXT_MUTED, false))
	sec_row.add_child(stvb)
	vb.add_child(sec_row)

	# 2-Column Rich Illustrated Cards Grid (6 original hero-starring games!)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 14)
	var games := [
		{"id": "dikkat", "title": "Gözlem Yıldızı", "meta": "Tilki Pati • 5 soru", "art": "game_attention.svg", "new": false},
		{"id": "hafiza", "title": "Hafıza Gezegeni", "meta": "Kedi Pamuk • 5 soru", "art": "game_memory.svg", "new": false},
		{"id": "kup3d", "title": "3D Küp Uzayı", "meta": "Robot Zeka • 5 soru", "art": "game_cubes3d.svg", "new": true},
		{"id": "kelime", "title": "Kelime Galaksisi", "meta": "Tavşan Zıpzıp • 5 soru", "art": "game_words.svg", "new": true},
		{"id": "matematik", "title": "Sayı Yörüngesi", "meta": "Penguen Buzul • 5 soru", "art": "game_math.svg", "new": false},
		{"id": "matris", "title": "Ejderha Matrisi", "meta": "Ejderha Alev • 5 soru", "art": "game_matrix.svg", "new": false}
	]
	for g in games:
		var gid: String = str(g["id"])
		var g_btn := Button.new()
		g_btn.flat = true
		g_btn.focus_mode = Control.FOCUS_NONE
		g_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_btn.custom_minimum_size = Vector2(0, 198)
		g_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		g_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		g_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		CelebrationFX.attach_button_juice(g_btn)
		g_btn.pressed.connect(func():
			SoundFX.play_ui_click()
			start_cognitive_game.emit(gid)
		)

		var gvb := VBoxContainer.new()
		gvb.set_anchors_preset(Control.PRESET_FULL_RECT)
		gvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gvb.add_theme_constant_override("separation", 6)

		var art_wrap := Control.new()
		art_wrap.custom_minimum_size = Vector2(0, 142)
		art_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		art_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art_box := UITheme.make_rounded_art(str(g["art"]), 20, Vector2(0, 142))
		art_box.set_anchors_preset(Control.PRESET_FULL_RECT)
		art_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_wrap.add_child(art_box)
		if bool(g["new"]):
			var n_pill := UITheme.make_pill("Yeni", Color("#FFFFFF"), UITheme.TEXT_DARK, _font_bold, 11)
			n_pill.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			n_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			n_pill.offset_top = 8
			n_pill.offset_right = -8
			art_wrap.add_child(n_pill)
		gvb.add_child(art_wrap)
		gvb.add_child(_make_label(str(g["title"]), 15, UITheme.TEXT_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))
		gvb.add_child(_make_label(str(g["meta"]), 12, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER))
		g_btn.add_child(gvb)
		grid.add_child(g_btn)
	vb.add_child(grid)


# ==================== TAB 5: PROFIL & ANALİZ (Images 1 & 2) ====================
func _build_profil(vb: VBoxContainer) -> void:
	_clear(vb)

	var prof: Dictionary = SaveManager.get_active_profile()
	var league: Dictionary = SaveManager.get_league_info()
	var tier_label: String = str(prof.get("tier", "ilkokul")).capitalize()
	match str(prof.get("tier", "ilkokul")):
		"okul_oncesi": tier_label = "Okul Öncesi"
		"ilkokul": tier_label = "İlkokul"
		"ortaokul": tier_label = "Ortaokul"
		"lise": tier_label = "Lise"

	var gear_btn := UITheme.make_icon_circle_btn("gear", 42.0, Color("#F2F1F8"), UITheme.TEXT_DARK)
	gear_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		open_settings.emit()
	)
	vb.add_child(UITheme.make_page_header("Kaşif Profili", "İlerleme, kahramanlar ve beceri analizi", "", gear_btn, _font_bold, _font_reg))

	# Profile Identity Card
	var pcard := PanelContainer.new()
	pcard.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 26, UITheme.BORDER_LIGHT, 1, 12, 16, 16))
	var phb := HBoxContainer.new()
	phb.alignment = BoxContainer.ALIGNMENT_CENTER
	phb.add_theme_constant_override("separation", 16)

	var av_btn := Button.new()
	av_btn.flat = true
	av_btn.focus_mode = Control.FOCUS_NONE
	av_btn.custom_minimum_size = Vector2(92, 92)
	av_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	av_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	av_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	av_btn.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 90.0, UITheme.STAR_GOLD, 0.068, true))
	av_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		open_chars.emit()
	)
	CelebrationFX.attach_button_juice(av_btn)
	phb.add_child(av_btn)

	var pinfo := VBoxContainer.new()
	pinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pinfo.add_theme_constant_override("separation", 5)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 6)
	name_row.add_child(_make_label(str(prof.get("name", "Kaşif 1")), 21, UITheme.TEXT_DARK, true))
	var edit_b := Button.new()
	edit_b.flat = true
	edit_b.focus_mode = Control.FOCUS_NONE
	edit_b.custom_minimum_size = Vector2(26, 26)
	edit_b.add_child(GlossyIcons.create("pencil", Vector2(18, 18), UITheme.TEXT_MUTED))
	edit_b.pressed.connect(func():
		SoundFX.play_ui_click()
		open_profiles.emit()
	)
	name_row.add_child(edit_b)
	pinfo.add_child(name_row)
	pinfo.add_child(_make_label("%s · %s" % [tier_label, str(league["name"])], 13, UITheme.TEXT_MUTED, false))

	var badges_flow := HFlowContainer.new()
	badges_flow.add_theme_constant_override("h_separation", 6)
	badges_flow.add_theme_constant_override("v_separation", 6)
	badges_flow.add_child(UITheme.make_pill("%d kupa" % SaveManager.trophies, UITheme.PILL_LAVENDER_BG, UITheme.PILL_LAVENDER_FG, _font_bold, 11, "trophy_gold", 13.0))
	badges_flow.add_child(UITheme.make_pill("%d gün seri" % SaveManager.daily_streak, UITheme.PILL_BLUE_BG, UITheme.PILL_BLUE_FG, _font_bold, 11, "flame_blue", 12.0))
	badges_flow.add_child(UITheme.make_pill("%d Altın" % SaveManager.coins, UITheme.PILL_MINT_BG, UITheme.PILL_MINT_FG, _font_bold, 11, "crown_mint", 13.0))
	pinfo.add_child(badges_flow)
	phb.add_child(pinfo)
	pcard.add_child(phb)
	vb.add_child(pcard)

	# 3-Column Square Stat Cards Row
	var kpi_row := HBoxContainer.new()
	kpi_row.add_theme_constant_override("separation", 10)
	for kp in [
		{"ico": "star_gold", "val": str(SaveManager.total_score), "lbl": "Toplam XP"},
		{"ico": "treasure_map", "val": str(SaveManager.get_completed_levels_count()), "lbl": "Keşfedilen"},
		{"ico": "alarm_clock", "val": "%d dk" % SaveManager.get_study_minutes(), "lbl": "Uçuş süresi"}
	]:
		var kc := PanelContainer.new()
		kc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kc.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 22, UITheme.BORDER_LIGHT, 1, 10, 10, 14))
		var kvb := VBoxContainer.new()
		kvb.add_theme_constant_override("separation", 6)
		kvb.add_child(GlossyIcons.create(str(kp["ico"]), Vector2(38, 38)))
		kvb.add_child(_make_label(str(kp["val"]), 21, UITheme.TEXT_DARK, true))
		kvb.add_child(_make_label(str(kp["lbl"]), 11, UITheme.TEXT_MUTED, false))
		kc.add_child(kvb)
		kpi_row.add_child(kc)
	vb.add_child(kpi_row)

	# Section: KAHRAMAN & MAĞAZA
	vb.add_child(_make_label("KAHRAMAN & MAĞAZA", 12, UITheme.TEXT_MUTED, true))
	var shop_ico := PanelContainer.new()
	shop_ico.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_MINT_BG, 14, Color.TRANSPARENT, 0, 0, 9, 9))
	shop_ico.add_child(GlossyIcons.create("shop_bag", Vector2(24, 24), UITheme.PILL_MINT_FG))
	vb.add_child(_make_row_card(
		shop_ico,
		"Altın Mağazası & 3D Eşyalar",
		"Aksesuar, köprü kaplaması ve 8 karakter",
		GlossyIcons.create("next_chevron", Vector2(18, 18), UITheme.TEXT_MUTED),
		func(): open_shop.emit()
	))

	# Analiz Section (Images 1 & 2!)
	var an_hd := HBoxContainer.new()
	an_hd.add_theme_constant_override("separation", 10)
	an_hd.add_child(GlossyIcons.create("bars_purple", Vector2(34, 34)))
	var atvb := VBoxContainer.new()
	atvb.add_theme_constant_override("separation", 1)
	atvb.add_child(_make_label("Analiz", 21, UITheme.TEXT_DARK, true))
	atvb.add_child(_make_label("Güçlü yönler, gelişime açık alanlar ve öneriler", 12, UITheme.TEXT_MUTED, false))
	an_hd.add_child(atvb)
	vb.add_child(an_hd)

	vb.add_child(UITheme.make_segmented_bar(
		[{"id": "general", "label": "Genel"}, {"id": "skills", "label": "Beceriler"}],
		_analysis_main_tab,
		func(nid: String):
			_analysis_main_tab = nid
			refresh_active_tab(),
		_font_bold
	))

	vb.add_child(UITheme.make_segmented_bar(
		[{"id": "all", "label": "Tümü"}, {"id": "logic", "label": "Mantık"}, {"id": "math", "label": "Matematik"}],
		_analysis_filter,
		func(nid: String):
			_analysis_filter = nid
			refresh_active_tab(),
		_font_bold
	))

	var ok_cnt: int = SaveManager.get_total_correct(_analysis_filter)
	var wr_cnt: int = SaveManager.get_total_wrong(_analysis_filter)
	var acc_pct: int = SaveManager.get_overall_accuracy(_analysis_filter)
	vb.add_child(_make_label("Toplam · %d aktivite" % (ok_cnt + wr_cnt), 13, UITheme.TEXT_MUTED, false))

	var metric_row := HBoxContainer.new()
	metric_row.add_theme_constant_override("separation", 10)
	for m in [
		{"ico": "check_green", "val": str(ok_cnt), "lbl": "Doğru"},
		{"ico": "cross_red", "val": str(wr_cnt), "lbl": "Yanlış"},
		{"ico": "chart_up", "val": "%%%d" % acc_pct, "lbl": "Başarı"}
	]:
		var mc := PanelContainer.new()
		mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mc.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 22, UITheme.BORDER_LIGHT, 1, 10, 10, 12))
		var mvb := VBoxContainer.new()
		mvb.alignment = BoxContainer.ALIGNMENT_CENTER
		mvb.add_theme_constant_override("separation", 4)
		var mic := CenterContainer.new()
		mic.add_child(GlossyIcons.create(str(m["ico"]), Vector2(36, 36)))
		mvb.add_child(mic)
		mvb.add_child(_make_label(str(m["val"]), 20, UITheme.TEXT_DARK, true, HORIZONTAL_ALIGNMENT_CENTER))
		mvb.add_child(_make_label(str(m["lbl"]), 12, UITheme.TEXT_MUTED, false, HORIZONTAL_ALIGNMENT_CENTER))
		mc.add_child(mvb)
		metric_row.add_child(mc)
	vb.add_child(metric_row)

	if _analysis_main_tab == "skills":
		var sk_card := PanelContainer.new()
		sk_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 24, UITheme.BORDER_LIGHT, 1, 10, 16, 14))
		var svb := VBoxContainer.new()
		svb.add_theme_constant_override("separation", 10)
		for meta in SaveManager.SKILL_META:
			if _analysis_filter != "all" and str(meta["subject"]) != _analysis_filter:
				continue
			var cid: String = str(meta["id"])
			var acc: int = SaveManager.get_skill_accuracy(cid)
			var tot: int = SaveManager.get_skill_total(cid)
			var row_v := VBoxContainer.new()
			row_v.add_theme_constant_override("separation", 4)
			var thb := HBoxContainer.new()
			var nl := _make_label("%s %s" % [meta["icon"], meta["name"]], 13, UITheme.TEXT_DARK, true)
			nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			thb.add_child(nl)
			var val_col: Color = UITheme.SUCCESS_GREEN if acc >= 80 else (Color("#D97706") if acc >= 55 else (UITheme.CORAL_RED if acc >= 0 else UITheme.TEXT_SOFT))
			thb.add_child(_make_label("%%%d · %d" % [acc, tot] if acc >= 0 else "Henüz yok", 12, val_col, true))
			var pb := ProgressBar.new()
			pb.min_value = 0
			pb.max_value = 100
			pb.value = maxi(0, acc)
			pb.show_percentage = false
			pb.custom_minimum_size = Vector2(0, 8)
			pb.add_theme_stylebox_override("background", UITheme.flat_pill(Color("#EFEEF6")))
			var fcol: Color = UITheme.SUCCESS_GREEN if acc >= 80 else (Color("#FFA928") if acc >= 55 else UITheme.CORAL_RED)
			pb.add_theme_stylebox_override("fill", UITheme.flat_pill(fcol if acc >= 0 else Color("#DAD8EA")))
			row_v.add_child(thb)
			row_v.add_child(pb)
			svb.add_child(row_v)
		sk_card.add_child(svb)
		vb.add_child(sk_card)

	var train_btn := UITheme.make_primary_cta("🎯  Kişisel Antrenmana Başla", _font_bold, 52, UITheme.PRIMARY, Color.WHITE, 16)
	train_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		start_adaptive.emit()
	)
	vb.add_child(train_btn)
