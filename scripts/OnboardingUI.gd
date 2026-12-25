class_name OnboardingUI
extends Control

## ZekaKöprü 3D — Tek Ekranlı, Kaydırmasız (Zero-Scroll) Hızlı Başlangıç & Profil Kartı
## 960×540 yatay ekrana tek bakışta tam sığan 2 sütunlu sade kurulum.

signal onboarding_finished(profile: Dictionary)
signal onboarding_cancelled

const TIER_CHOICES: Array[Dictionary] = [
	{"id": "okul_oncesi", "icon": "🧸", "name": "Okul Öncesi", "sub": "4–6 Yaş", "color": "#FF5D8F", "dark": "#C2255C"},
	{"id": "ilkokul", "icon": "🎒", "name": "İlkokul", "sub": "1–4. Sınıf", "color": "#12B886", "dark": "#087F5B"},
	{"id": "ortaokul", "icon": "🧭", "name": "Ortaokul", "sub": "5–8. Sınıf", "color": "#228BE6", "dark": "#1864AB"},
	{"id": "lise", "icon": "🎓", "name": "Lise & Genel", "sub": "9–12+ Yaş", "color": "#7048E8", "dark": "#4B2BA8"}
]

const STARTER_BUDDIES: Array[Dictionary] = [
	{"id": "fox", "emoji": "🦊", "name": "Tilki Pati"},
	{"id": "panda", "emoji": "🐼", "name": "Panda"},
	{"id": "bunny", "emoji": "🐰", "name": "Tavşan"},
	{"id": "owl", "emoji": "🦉", "name": "Baykuş"},
	{"id": "robot", "emoji": "🤖", "name": "Robot"},
	{"id": "dragon", "emoji": "🐉", "name": "Ejderha"}
]

const SUBJECT_CHOICES: Array[Dictionary] = [
	{"id": "preschool", "icon": "🧸", "name": "Okul Öncesi", "color": "#FF5D8F", "dark": "#C2255C"},
	{"id": "logic", "icon": "🧠", "name": "Mantık & 3D", "color": "#12B886", "dark": "#087F5B"},
	{"id": "math", "icon": "🔢", "name": "Matematik", "color": "#228BE6", "dark": "#1864AB"},
	{"id": "word", "icon": "📝", "name": "Türkçe Kelime", "color": "#FF922B", "dark": "#D9480F"}
]

var _font_bold: Font
var _margin: MarginContainer
var _allow_cancel: bool = false
var _as_new_profile: bool = false
var _edit_current: bool = false

# Draft profile data
var _draft_name: String = ""
var _draft_tier: String = "ilkokul"
var _draft_char: String = "fox"
var _draft_subject: String = "logic"
var _tier_manually_picked_subj: bool = false

# UI refs
var _top_action_btn: Button
var _main_card: PanelContainer
var _name_edit: LineEdit
var _tier_btns: Dictionary = {}
var _buddy_btns: Dictionary = {}
var _subj_btns: Dictionary = {}
var _next_btn: Button


func setup(font_bold: Font, safe_top: int = 12, safe_bottom: int = 14) -> void:
	_font_bold = font_bold
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_shell(safe_top, safe_bottom)


func set_safe_margins(safe_top: int, safe_bottom: int) -> void:
	if _margin != null:
		_margin.add_theme_constant_override("margin_top", maxi(10, safe_top))
		_margin.add_theme_constant_override("margin_bottom", maxi(12, safe_bottom))


func can_cancel() -> bool:
	return _allow_cancel


func handle_back_pressed() -> bool:
	if _allow_cancel:
		SoundFX.play_ui_click()
		visible = false
		onboarding_cancelled.emit()
		return true
	return false


func open_wizard(allow_cancel: bool = false, as_new_profile: bool = false, edit_current: bool = false) -> void:
	_allow_cancel = allow_cancel
	_as_new_profile = as_new_profile
	_edit_current = edit_current

	if edit_current:
		var prof: Dictionary = SaveManager.get_active_profile()
		_draft_name = str(prof.get("name", ""))
		_draft_tier = str(prof.get("tier", "ilkokul"))
		if not (_draft_tier in ["okul_oncesi", "ilkokul", "ortaokul", "lise"]):
			_draft_tier = "ilkokul"
		_draft_char = str(prof.get("starter_char", SaveManager.selected_char))
		_draft_subject = str(prof.get("preferred_subject", "preschool" if _draft_tier == "okul_oncesi" else "logic"))
		if not (_draft_subject in ["preschool", "logic", "math", "word"]):
			_draft_subject = "preschool" if _draft_tier == "okul_oncesi" else "logic"
		_tier_manually_picked_subj = true
	else:
		_draft_name = ""
		_draft_tier = "ilkokul"
		_draft_char = "fox"
		_draft_subject = "logic"
		_tier_manually_picked_subj = false

	if _name_edit != null:
		_name_edit.text = _draft_name

	if _top_action_btn != null:
		if _allow_cancel:
			_top_action_btn.text = "✕ Kapat"
			_top_action_btn.add_theme_stylebox_override("normal", _style_box(Color(1, 1, 1, 0.94), 99, Color("#CBD5E1"), 3))
			_top_action_btn.add_theme_color_override("font_color", Color("#334155"))
		else:
			_top_action_btn.text = "Hızlı Geç →"
			_top_action_btn.add_theme_stylebox_override("normal", _style_box(Color(1, 1, 1, 0.95), 99, Color("#087F5B"), 3))
			_top_action_btn.add_theme_color_override("font_color", Color("#087F5B"))

	_next_btn.text = "✓ TERCİHLERİMİ KAYDET" if _edit_current else "🚀 MACERAYA BAŞLA! (+50 🪙)"
	_refresh_selections()
	visible = true
	if _main_card != null:
		_main_card.pivot_offset = _main_card.size * 0.5
		_main_card.scale = Vector2(0.94, 0.94)
		var tw: Tween = _main_card.create_tween()
		tw.tween_property(_main_card, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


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


func _make_btn(text: String, bg: Color, bottom: Color, text_col: Color, font_size: int = 15, radius: int = 16, min_h: int = 44) -> Button:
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
	b.add_theme_stylebox_override("normal", _style_box(bg, radius, bottom, 4))
	b.add_theme_stylebox_override("hover", _style_box(bg.lightened(0.05), radius, bottom, 4))
	b.add_theme_stylebox_override("pressed", _style_box(bg.darkened(0.08), radius, bottom, 1))
	CelebrationFX.attach_button_juice(b)
	return b


func _build_shell(safe_top: int, safe_bottom: int) -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = UITheme.BG_CANVAS
	add_child(bg)

	var top_sky := ColorRect.new()
	top_sky.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_sky.offset_bottom = 130
	top_sky.color = UITheme.PRIMARY
	add_child(top_sky)

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.add_theme_constant_override("margin_left", 16)
	_margin.add_theme_constant_override("margin_right", 16)
	_margin.add_theme_constant_override("margin_top", maxi(16, safe_top))
	_margin.add_theme_constant_override("margin_bottom", maxi(18, safe_bottom))
	add_child(_margin)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	_margin.add_child(root_vb)

	# Top bar: Title + Quick Skip / Close
	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(top_hb)

	var brand := Label.new()
	brand.text = "✨ ZekaKöprü 3D — Hızlı Başlangıç"
	brand.add_theme_font_size_override("font_size", 18)
	brand.add_theme_color_override("font_color", Color.WHITE)
	top_hb.add_child(brand)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(sp)

	_top_action_btn = _make_btn("Hızlı Geç →", Color(1, 1, 1, 0.95), Color("#087F5B"), Color("#087F5B"), 13, 99, 34)
	_top_action_btn.custom_minimum_size = Vector2(104, 34)
	_top_action_btn.pressed.connect(func():
		if _allow_cancel:
			SoundFX.play_ui_click()
			visible = false
			onboarding_cancelled.emit()
		else:
			_on_finish_pressed()
	)
	top_hb.add_child(_top_action_btn)

	# Single-screen white card (2 columns, zero scroll)
	_main_card = PanelContainer.new()
	_main_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_main_card.resized.connect(func(): _main_card.pivot_offset = _main_card.size * 0.5)
	var csb: StyleBoxFlat = _style_box(Color.WHITE, 22, Color("#D7E3EE"), 4, 1, 0.14)
	csb.content_margin_left = 18
	csb.content_margin_right = 18
	csb.content_margin_top = 14
	csb.content_margin_bottom = 14
	_main_card.add_theme_stylebox_override("panel", csb)
	root_vb.add_child(_main_card)

	var card_vb := VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 12)
	_main_card.add_child(card_vb)

	var cols := VBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 12)
	card_vb.add_child(cols)

	# ---------- LEFT COLUMN: Name + 2x2 Tier ----------
	var left_vb := VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.add_theme_constant_override("separation", 8)
	cols.add_child(left_vb)

	var nm_lbl := Label.new()
	nm_lbl.text = "1. Adın (İsteğe Bağlı)"
	nm_lbl.add_theme_font_size_override("font_size", 13)
	nm_lbl.add_theme_color_override("font_color", Color("#334155"))
	left_vb.add_child(nm_lbl)

	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "Örn: Elif, Mert (boş bırakabilirsin)"
	_name_edit.max_length = 16
	_name_edit.custom_minimum_size = Vector2(0, 40)
	if _font_bold != null:
		_name_edit.add_theme_font_override("font", _font_bold)
	_name_edit.add_theme_font_size_override("font_size", 15)
	_name_edit.add_theme_color_override("font_color", Color("#1F2D3D"))
	_name_edit.add_theme_color_override("font_placeholder_color", Color("#94A3B8"))
	_name_edit.add_theme_stylebox_override("normal", _style_box(Color("#F8FAFC"), 13, Color("#CBD5E1"), 3, 1))
	_name_edit.add_theme_stylebox_override("focus", _style_box(Color.WHITE, 13, Color("#12B886"), 3, 2))
	_name_edit.text_changed.connect(func(nt: String): _draft_name = nt)
	left_vb.add_child(_name_edit)

	var tr_lbl := Label.new()
	tr_lbl.text = "2. Yaş / Sınıf Seviyen"
	tr_lbl.add_theme_font_size_override("font_size", 13)
	tr_lbl.add_theme_color_override("font_color", Color("#334155"))
	left_vb.add_child(tr_lbl)

	var tr_grid := GridContainer.new()
	tr_grid.columns = 2
	tr_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr_grid.add_theme_constant_override("h_separation", 8)
	tr_grid.add_theme_constant_override("v_separation", 8)
	_tier_btns.clear()
	for tc in TIER_CHOICES:
		var tid: String = str(tc["id"])
		var btn: Button = _make_btn("", Color("#F8FAFC"), Color("#DCE6F0"), Color("#1F2D3D"), 13, 14, 64)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func():
			SoundFX.play_ui_click()
			_draft_tier = tid
			if not _tier_manually_picked_subj:
				_draft_subject = "preschool" if tid == "okul_oncesi" else "logic"
			_refresh_selections()
		)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 2)
		var t1 := Label.new()
		t1.name = "T1"
		t1.text = "%s %s" % [tc["icon"], tc["name"]]
		t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t1.add_theme_font_size_override("font_size", 15)
		var t2 := Label.new()
		t2.name = "T2"
		t2.text = str(tc["sub"])
		t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t2.add_theme_font_size_override("font_size", 12)
		vb.add_child(t1)
		vb.add_child(t2)
		btn.add_child(vb)
		tr_grid.add_child(btn)
		_tier_btns[tid] = {"btn": btn, "t1": t1, "t2": t2, "sub": str(tc["sub"]), "color": Color(str(tc["color"])), "dark": Color(str(tc["dark"]))}
	left_vb.add_child(tr_grid)

	# ---------- RIGHT COLUMN: 3x2 Buddies + 2x2 Subject ----------
	var right_vb := VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.add_theme_constant_override("separation", 8)
	cols.add_child(right_vb)

	var ch_lbl := Label.new()
	ch_lbl.text = "3. Ücretsiz 3D Arkadaşın"
	ch_lbl.add_theme_font_size_override("font_size", 13)
	ch_lbl.add_theme_color_override("font_color", Color("#334155"))
	right_vb.add_child(ch_lbl)

	var ch_grid := GridContainer.new()
	ch_grid.columns = 3
	ch_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ch_grid.add_theme_constant_override("h_separation", 7)
	ch_grid.add_theme_constant_override("v_separation", 7)
	_buddy_btns.clear()
	for bd in STARTER_BUDDIES:
		var cid: String = str(bd["id"])
		var b: Button = _make_btn("", Color("#F8FAFC"), Color("#DCE6F0"), Color("#1F2D3D"), 12, 14, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			SoundFX.play_hero_cheer()
			_draft_char = cid
			_refresh_selections()
		)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 1)
		var e_l := Label.new()
		e_l.text = str(bd["emoji"])
		e_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e_l.add_theme_font_size_override("font_size", 24)
		var n_l := Label.new()
		n_l.text = str(bd["name"])
		n_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n_l.add_theme_font_size_override("font_size", 11)
		vb.add_child(e_l)
		vb.add_child(n_l)
		b.add_child(vb)
		ch_grid.add_child(b)
		_buddy_btns[cid] = {"btn": b, "lbl": n_l, "name": str(bd["name"])}
	right_vb.add_child(ch_grid)

	var sub_lbl := Label.new()
	sub_lbl.text = "4. İlk Hangi Alanla Başlayalım?"
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color("#334155"))
	right_vb.add_child(sub_lbl)

	var sub_grid := GridContainer.new()
	sub_grid.columns = 2
	sub_grid.add_theme_constant_override("h_separation", 7)
	sub_grid.add_theme_constant_override("v_separation", 7)
	_subj_btns.clear()
	for sc in SUBJECT_CHOICES:
		var sid: String = str(sc["id"])
		var sb: Button = _make_btn("%s %s" % [sc["icon"], sc["name"]], Color("#F8FAFC"), Color("#DCE6F0"), Color("#1F2D3D"), 13, 13, 44)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.pressed.connect(func():
			SoundFX.play_tile_tap(1)
			_tier_manually_picked_subj = true
			_draft_subject = sid
			_refresh_selections()
		)
		sub_grid.add_child(sb)
		_subj_btns[sid] = {"btn": sb, "label": "%s %s" % [sc["icon"], sc["name"]], "color": Color(str(sc["color"])), "dark": Color(str(sc["dark"]))}
	right_vb.add_child(sub_grid)

	# Single primary CTA inside bottom of card
	_next_btn = _make_btn("🚀 MACERAYA BAŞLA! (+50 🪙)", UITheme.PRIMARY, UITheme.PRIMARY_DARK, Color.WHITE, 17, 999, 54)
	_next_btn.pressed.connect(_on_finish_pressed)
	card_vb.add_child(_next_btn)


func _refresh_selections() -> void:
	for tid in _tier_btns.keys():
		var d: Dictionary = _tier_btns[tid]
		var btn: Button = d["btn"]
		var t1: Label = d["t1"]
		var t2: Label = d["t2"]
		var sel: bool = (str(tid) == _draft_tier)
		var col: Color = d["color"]
		var dk: Color = d["dark"]
		btn.add_theme_stylebox_override("normal", _style_box(col if sel else Color("#F8FAFC"), 14, dk if sel else Color("#DCE6F0"), 4))
		btn.add_theme_stylebox_override("hover", _style_box(col.lightened(0.05) if sel else Color("#F1F5F9"), 14, dk if sel else Color("#CBD5E1"), 4))
		btn.add_theme_stylebox_override("pressed", _style_box(col.darkened(0.08) if sel else Color("#E2E8F0"), 14, dk if sel else Color("#CBD5E1"), 1))
		t1.add_theme_color_override("font_color", Color.WHITE if sel else Color("#1F2D3D"))
		t2.add_theme_color_override("font_color", Color(1, 1, 1, 0.94) if sel else Color("#64748B"))
		t2.text = ("✓ " if sel else "") + str(d["sub"])

	for cid in _buddy_btns.keys():
		var d: Dictionary = _buddy_btns[cid]
		var btn: Button = d["btn"]
		var lbl: Label = d["lbl"]
		var sel: bool = (str(cid) == _draft_char)
		btn.add_theme_stylebox_override("normal", _style_box(Color("#E6FCF5") if sel else Color("#F8FAFC"), 14, Color("#12B886") if sel else Color("#DCE6F0"), 4, 2 if sel else 0))
		btn.add_theme_stylebox_override("hover", _style_box(Color("#D3F9D8") if sel else Color("#F1F5F9"), 14, Color("#12B886") if sel else Color("#CBD5E1"), 4, 2 if sel else 0))
		lbl.text = str(d["name"]) + (" ✓" if sel else "")
		lbl.add_theme_color_override("font_color", Color("#087F5B") if sel else Color("#334155"))

	for sid in _subj_btns.keys():
		var d: Dictionary = _subj_btns[sid]
		var btn: Button = d["btn"]
		var sel: bool = (str(sid) == _draft_subject)
		var col: Color = d["color"]
		var dk: Color = d["dark"]
		var fg: Color = Color.WHITE if sel else Color("#1F2D3D")
		btn.text = ("✓ " if sel else "") + str(d["label"])
		btn.add_theme_stylebox_override("normal", _style_box(col if sel else Color("#F8FAFC"), 13, dk if sel else Color("#DCE6F0"), 4))
		btn.add_theme_stylebox_override("hover", _style_box(col.lightened(0.05) if sel else Color("#F1F5F9"), 13, dk if sel else Color("#CBD5E1"), 4))
		btn.add_theme_color_override("font_color", fg)
		btn.add_theme_color_override("font_hover_color", fg)
		btn.add_theme_color_override("font_pressed_color", fg)


func _on_finish_pressed() -> void:
	if _name_edit != null:
		_draft_name = _name_edit.text.strip_edges()
	var hobbies: Array[String] = []
	var talents: Array[String] = []
	match _draft_subject:
		"preschool":
			hobbies.append("hayvanlar")
			talents.append("match")
		"math":
			hobbies.append("uzay")
			talents.append("math")
		"word":
			hobbies.append("kitap")
			talents.append("word")
		_:
			hobbies.append("oyun")
			talents.append("logic")
			talents.append("spatial")
	var avatar_em: String = _get_buddy_emoji(_draft_char)
	SoundFX.play_level_win()
	var prof: Dictionary = SaveManager.apply_onboarding_profile(
		_draft_name,
		avatar_em,
		_draft_char,
		_draft_tier,
		hobbies,
		talents,
		_as_new_profile
	)
	prof["preferred_subject"] = _draft_subject
	visible = false
	onboarding_finished.emit(prof)


func _get_buddy_emoji(cid: String) -> String:
	for b in STARTER_BUDDIES:
		if str(b["id"]) == cid:
			return str(b["emoji"])
	return "🦊"
