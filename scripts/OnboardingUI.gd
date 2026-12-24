class_name OnboardingUI
extends Control

## ZekaKöprü 3D — İlk Kurulum & Kişiselleştirilmiş Profil Sihirbazı (3 Adım)
## İsim + Yaş/Sınıf + Ücretsiz 3D Yol Arkadaşı -> Hobiler -> Yetenek Alanları -> Kişisel Sayfaya Yönlendirme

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

const SUBJECT_NAMES: Dictionary = {
	"preschool": "🧸 Okul Öncesi",
	"logic": "🧠 Mantık & Zeka",
	"math": "🔢 Matematik",
	"word": "📝 Türkçe Kelime"
}

const SUBJECT_COLORS: Dictionary = {
	"preschool": "#FF5D8F",
	"logic": "#12B886",
	"math": "#228BE6",
	"word": "#FF922B"
}

var _font_bold: Font
var _margin: MarginContainer
var _step: int = 0
var _allow_cancel: bool = false
var _as_new_profile: bool = false
var _edit_current: bool = false

# Draft profile data
var _draft_name: String = ""
var _draft_tier: String = "ilkokul"
var _draft_char: String = "fox"
var _draft_hobbies: Array[String] = []
var _draft_talents: Array[String] = []

# UI refs
var _close_btn: Button
var _step_pills: Array[PanelContainer] = []
var _step_pill_lbls: Array[Label] = []
var _title_lbl: Label
var _sub_lbl: Label
var _scroll: ScrollContainer
var _content_vbox: VBoxContainer
var _back_btn: Button
var _next_btn: Button
var _name_edit: LineEdit
var _preview_title_lbl: Label
var _preview_sub_lbl: Label


func setup(font_bold: Font, safe_top: int = 16, safe_bottom: int = 24) -> void:
	_font_bold = font_bold
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_shell(safe_top, safe_bottom)


func set_safe_margins(safe_top: int, safe_bottom: int) -> void:
	if _margin != null:
		_margin.add_theme_constant_override("margin_top", safe_top)
		_margin.add_theme_constant_override("margin_bottom", safe_bottom)


func can_cancel() -> bool:
	return _allow_cancel


func handle_back_pressed() -> bool:
	if _step > 0:
		SoundFX.play_ui_click()
		_step -= 1
		_render_step()
		return true
	if _allow_cancel:
		SoundFX.play_ui_click()
		visible = false
		onboarding_cancelled.emit()
		return true
	return false


func _make_scroll_children_pass(node: Node) -> void:
	for ch in node.get_children():
		if ch is Control:
			var ctrl := ch as Control
			if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
				ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
		_make_scroll_children_pass(ch)


func open_wizard(allow_cancel: bool = false, as_new_profile: bool = false, edit_current: bool = false) -> void:
	_allow_cancel = allow_cancel
	_as_new_profile = as_new_profile
	_edit_current = edit_current
	_step = 0

	if edit_current:
		var prof: Dictionary = SaveManager.get_active_profile()
		_draft_name = str(prof.get("name", ""))
		_draft_tier = str(prof.get("tier", "ilkokul"))
		if not (_draft_tier in ["okul_oncesi", "ilkokul", "ortaokul", "lise"]):
			_draft_tier = "ilkokul"
		_draft_char = str(prof.get("starter_char", SaveManager.selected_char))
		_draft_hobbies.clear()
		for h in prof.get("hobbies", []):
			_draft_hobbies.append(str(h))
		_draft_talents.clear()
		for t in prof.get("talents", []):
			_draft_talents.append(str(t))
	else:
		_draft_name = ""
		_draft_tier = "ilkokul"
		_draft_char = "fox"
		_draft_hobbies.clear()
		_draft_talents.clear()

	_close_btn.visible = _allow_cancel
	visible = true
	_render_step()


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
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _make_btn(text: String, bg: Color, bottom: Color, text_col: Color, font_size: int = 15, radius: int = 16, min_h: int = 48) -> Button:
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
	b.add_theme_stylebox_override("normal", _style_box(bg, radius, bottom, 5))
	b.add_theme_stylebox_override("hover", _style_box(bg.lightened(0.05), radius, bottom, 5))
	b.add_theme_stylebox_override("pressed", _style_box(bg.darkened(0.08), radius, bottom, 1))
	CelebrationFX.attach_button_juice(b)
	return b


func _build_shell(safe_top: int, safe_bottom: int) -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#EEF9F6")
	add_child(bg)

	var top_sky := ColorRect.new()
	top_sky.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_sky.offset_bottom = 110
	top_sky.color = Color("#12B886")
	add_child(top_sky)

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.add_theme_constant_override("margin_left", 72)
	_margin.add_theme_constant_override("margin_right", 72)
	_margin.add_theme_constant_override("margin_top", safe_top)
	_margin.add_theme_constant_override("margin_bottom", safe_bottom)
	add_child(_margin)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	_margin.add_child(root_vb)

	# Top bar: Step pills + optional close
	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 6)
	root_vb.add_child(top_hb)

	var brand := Label.new()
	brand.text = "✨ ZekaKöprü"
	brand.add_theme_font_size_override("font_size", 17)
	brand.add_theme_color_override("font_color", Color.WHITE)
	top_hb.add_child(brand)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(sp)

	_close_btn = _make_btn("✕", Color(1, 1, 1, 0.92), Color("#CBD5E1"), Color("#334155"), 15, 99, 36)
	_close_btn.custom_minimum_size = Vector2(38, 36)
	_close_btn.visible = false
	_close_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		visible = false
		onboarding_cancelled.emit()
	)
	top_hb.add_child(_close_btn)

	# Step progress indicators
	var steps_hb := HBoxContainer.new()
	steps_hb.add_theme_constant_override("separation", 6)
	root_vb.add_child(steps_hb)
	_step_pills.clear()
	_step_pill_lbls.clear()
	for lbl_txt in ["1. Tanışalım", "2. Hobilerin", "3. Yeteneklerin"]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var psb := _style_box(Color(1, 1, 1, 0.28), 99)
		psb.content_margin_top = 5
		psb.content_margin_bottom = 5
		psb.content_margin_left = 6
		psb.content_margin_right = 6
		p.add_theme_stylebox_override("panel", psb)
		var l := Label.new()
		l.text = lbl_txt
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", Color.WHITE)
		p.add_child(l)
		steps_hb.add_child(p)
		_step_pills.append(p)
		_step_pill_lbls.append(l)

	# Header Card inside bright white frame
	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var csb := _style_box(Color.WHITE, 20, Color("#D7E3EE"), 4, 1, 0.14)
	csb.content_margin_left = 14
	csb.content_margin_right = 14
	csb.content_margin_top = 10
	csb.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", csb)
	root_vb.add_child(card)

	var card_vb := VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 6)
	card.add_child(card_vb)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_lbl.add_theme_font_size_override("font_size", 22)
	_title_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	card_vb.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_lbl.add_theme_font_size_override("font_size", 13)
	_sub_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	card_vb.add_child(_sub_lbl)

	_scroll = ScrollContainer.new()
	_scroll.scroll_deadzone = 8
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	card_vb.add_child(_scroll)

	_content_vbox = VBoxContainer.new()
	_content_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_vbox.add_theme_constant_override("separation", 10)
	_scroll.add_child(_content_vbox)

	# Bottom navigation buttons
	var nav_hb := HBoxContainer.new()
	nav_hb.add_theme_constant_override("separation", 10)
	root_vb.add_child(nav_hb)

	_back_btn = _make_btn("← Geri", Color.WHITE, Color("#CBD5E1"), Color("#334155"), 15, 16, 52)
	_back_btn.custom_minimum_size = Vector2(106, 52)
	_back_btn.pressed.connect(func():
		if _step > 0:
			SoundFX.play_ui_click()
			_step -= 1
			_render_step()
	)
	nav_hb.add_child(_back_btn)

	_next_btn = _make_btn("İleri →", Color("#12B886"), Color("#087F5B"), Color.WHITE, 16, 16, 52)
	_next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_btn.pressed.connect(_on_next_pressed)
	nav_hb.add_child(_next_btn)


func _on_next_pressed() -> void:
	SoundFX.play_ui_click()
	if _step == 0:
		if _name_edit != null:
			_draft_name = _name_edit.text.strip_edges()
		if _draft_hobbies.is_empty():
			# Pre-select a friendly starter hobby matching buddy or tier
			if _draft_tier == "okul_oncesi":
				_draft_hobbies.append("hayvanlar")
			elif _draft_char == "robot":
				_draft_hobbies.append("uzay")
			elif _draft_char == "owl":
				_draft_hobbies.append("oyun")
		_step = 1
		_render_step()
	elif _step == 1:
		if _draft_hobbies.is_empty():
			_draft_hobbies.append("oyun")
		if _draft_talents.is_empty():
			if _draft_tier == "okul_oncesi":
				_draft_talents.append("match")
			elif _draft_hobbies.has("kitap"):
				_draft_talents.append("word")
			elif _draft_hobbies.has("uzay"):
				_draft_talents.append("spatial")
			else:
				_draft_talents.append("logic")
		_step = 2
		_render_step()
	else:
		if _draft_talents.is_empty():
			_draft_talents.append("match" if _draft_tier == "okul_oncesi" else "logic")
		var avatar_em: String = _get_buddy_emoji(_draft_char)
		SoundFX.play_level_win()
		var prof: Dictionary = SaveManager.apply_onboarding_profile(
			_draft_name,
			avatar_em,
			_draft_char,
			_draft_tier,
			_draft_hobbies,
			_draft_talents,
			_as_new_profile
		)
		visible = false
		onboarding_finished.emit(prof)


func _get_buddy_emoji(cid: String) -> String:
	for b in STARTER_BUDDIES:
		if str(b["id"]) == cid:
			return str(b["emoji"])
	return "🦊"


func _render_step() -> void:
	for i in range(3):
		var active: bool = (i == _step)
		var done: bool = (i < _step)
		var bg_c: Color = Color.WHITE if active else (Color("#FFE066") if done else Color(1, 1, 1, 0.25))
		var fg_c: Color = Color("#087F5B") if active else (Color("#7C4700") if done else Color(1, 1, 1, 0.92))
		var sb := _style_box(bg_c, 99)
		sb.content_margin_top = 5
		sb.content_margin_bottom = 5
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		_step_pills[i].add_theme_stylebox_override("panel", sb)
		_step_pill_lbls[i].add_theme_color_override("font_color", fg_c)

	for c in _content_vbox.get_children():
		c.queue_free()

	_scroll.scroll_vertical = 0
	_back_btn.visible = (_step > 0)
	_back_btn.custom_minimum_size = Vector2(118, 52)
	_next_btn.custom_minimum_size = Vector2(0, 52)
	var nav_parent := _back_btn.get_parent() as Container
	if nav_parent != null:
		nav_parent.call_deferred("queue_sort")

	if _step == 0:
		_title_lbl.text = "👋 Merhaba! Seni Tanıyalım"
		_sub_lbl.text = "Sana özel oyun alanı ve başlangıç kahramanını seçelim."
		_next_btn.text = "Hobilerimi Seç →"
		_next_btn.add_theme_stylebox_override("normal", _style_box(Color("#12B886"), 16, Color("#087F5B"), 5))
		_build_step1_identity()
	elif _step == 1:
		_title_lbl.text = "🎨 Hobilerin Neler?"
		_sub_lbl.text = "En sevdiğin alanları işaretle (1 veya daha fazla seçebilirsin)."
		_next_btn.text = "Yeteneklerimi Seç →"
		_next_btn.add_theme_stylebox_override("normal", _style_box(Color("#228BE6"), 16, Color("#1864AB"), 5))
		_build_step2_hobbies()
	else:
		_title_lbl.text = "🌟 Hangi Alanları Seviyorsun?"
		_sub_lbl.text = "Seçimine göre seni doğrudan sana en uygun sayfayla karşılayalım!"
		_next_btn.text = "✓ TERCİHLERİMİ KAYDET" if _edit_current else "🚀 DÜNYAMI KUR! (+50 🪙)"
		_next_btn.add_theme_stylebox_override("normal", _style_box(Color("#FF922B"), 16, Color("#D9480F"), 5))
		_build_step3_talents()
	_make_scroll_children_pass(_scroll)


func _build_step1_identity() -> void:
	var nm_lbl := Label.new()
	nm_lbl.text = "Adın Nedir?"
	nm_lbl.add_theme_font_size_override("font_size", 14)
	nm_lbl.add_theme_color_override("font_color", Color("#334155"))
	_content_vbox.add_child(nm_lbl)

	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "Örn: Elif, Mert, Zeynep..."
	_name_edit.text = _draft_name
	_name_edit.max_length = 16
	_name_edit.custom_minimum_size = Vector2(0, 40)
	if _font_bold != null:
		_name_edit.add_theme_font_override("font", _font_bold)
	_name_edit.add_theme_font_size_override("font_size", 16)
	_name_edit.add_theme_color_override("font_color", Color("#1F2D3D"))
	_name_edit.add_theme_color_override("font_placeholder_color", Color("#94A3B8"))
	_name_edit.add_theme_stylebox_override("normal", _style_box(Color("#F8FAFC"), 14, Color("#CBD5E1"), 3, 1))
	_name_edit.add_theme_stylebox_override("focus", _style_box(Color.WHITE, 14, Color("#12B886"), 3, 2))
	_name_edit.text_changed.connect(func(nt: String): _draft_name = nt)
	_content_vbox.add_child(_name_edit)

	var tr_lbl := Label.new()
	tr_lbl.text = "Yaş / Sınıf Seviyen"
	tr_lbl.add_theme_font_size_override("font_size", 14)
	tr_lbl.add_theme_color_override("font_color", Color("#334155"))
	_content_vbox.add_child(tr_lbl)

	var tr_grid := GridContainer.new()
	tr_grid.columns = 4
	tr_grid.add_theme_constant_override("h_separation", 8)
	tr_grid.add_theme_constant_override("v_separation", 6)
	for tc in TIER_CHOICES:
		var tid: String = str(tc["id"])
		var sel: bool = (_draft_tier == tid)
		var col: Color = Color(str(tc["color"]))
		var dk: Color = Color(str(tc["dark"]))
		var btn := _make_btn("", col if sel else Color("#F8FAFC"), dk if sel else Color("#DCE6F0"), Color.WHITE if sel else Color("#1F2D3D"), 13, 14, 52)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func():
			SoundFX.play_ui_click()
			_draft_tier = tid
			_render_step()
		)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 1)
		var t1 := Label.new()
		t1.text = "%s %s" % [tc["icon"], tc["name"]]
		t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t1.add_theme_font_size_override("font_size", 15)
		t1.add_theme_color_override("font_color", Color.WHITE if sel else Color("#1F2D3D"))
		var t2 := Label.new()
		t2.text = ("✓ " if sel else "") + str(tc["sub"])
		t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t2.add_theme_font_size_override("font_size", 11)
		t2.add_theme_color_override("font_color", Color(1, 1, 1, 0.92) if sel else Color("#64748B"))
		vb.add_child(t1)
		vb.add_child(t2)
		btn.add_child(vb)
		tr_grid.add_child(btn)
	_content_vbox.add_child(tr_grid)

	var ch_lbl := Label.new()
	ch_lbl.text = "3D Yol Arkadaşın (Hemen ücretsiz açılır!)"
	ch_lbl.add_theme_font_size_override("font_size", 14)
	ch_lbl.add_theme_color_override("font_color", Color("#334155"))
	_content_vbox.add_child(ch_lbl)

	var ch_grid := GridContainer.new()
	ch_grid.columns = 6
	ch_grid.add_theme_constant_override("h_separation", 6)
	ch_grid.add_theme_constant_override("v_separation", 6)
	for bd in STARTER_BUDDIES:
		var cid: String = str(bd["id"])
		var sel: bool = (_draft_char == cid)
		var b := _make_btn("", Color("#E6FCF5") if sel else Color("#F8FAFC"), Color("#12B886") if sel else Color("#DCE6F0"), Color("#1F2D3D"), 12, 14, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			SoundFX.play_hero_cheer()
			_draft_char = cid
			_render_step()
		)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 1)
		var e_l := Label.new()
		e_l.text = str(bd["emoji"])
		e_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e_l.add_theme_font_size_override("font_size", 26)
		var n_l := Label.new()
		n_l.text = str(bd["name"]) + (" ✓" if sel else "")
		n_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n_l.add_theme_font_size_override("font_size", 11)
		n_l.add_theme_color_override("font_color", Color("#087F5B") if sel else Color("#334155"))
		vb.add_child(e_l)
		vb.add_child(n_l)
		b.add_child(vb)
		ch_grid.add_child(b)
	_content_vbox.add_child(ch_grid)


func _build_step2_hobbies() -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for ho in SaveManager.HOBBY_OPTIONS:
		var hid: String = str(ho["id"])
		var sel: bool = _draft_hobbies.has(hid)
		var btn := _make_btn("", Color("#E7F5FF") if sel else Color("#F8FAFC"), Color("#228BE6") if sel else Color("#DCE6F0"), Color("#1864AB") if sel else Color("#1F2D3D"), 14, 18, 108)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func():
			SoundFX.play_tile_tap(_draft_hobbies.size())
			if _draft_hobbies.has(hid):
				if _draft_hobbies.size() > 1:
					_draft_hobbies.erase(hid)
			else:
				_draft_hobbies.append(hid)
			_render_step()
		)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 4)
		var ic := Label.new()
		ic.text = str(ho["icon"])
		ic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ic.add_theme_font_size_override("font_size", 32)
		var nm := Label.new()
		nm.text = ("✓ " if sel else "") + str(ho["name"])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.add_theme_font_size_override("font_size", 13)
		nm.add_theme_color_override("font_color", Color("#1864AB") if sel else Color("#1F2D3D"))
		vb.add_child(ic)
		vb.add_child(nm)
		btn.add_child(vb)
		grid.add_child(btn)
	_content_vbox.add_child(grid)

	var tip := PanelContainer.new()
	tip.add_theme_stylebox_override("panel", _style_box(Color("#FFF9DB"), 14, Color("#FFD43B"), 0, 1))
	var tip_l := Label.new()
	tip_l.text = "💡 Hobilerine göre sana önerilen oyunlar ve maskot mesajları özelleşir."
	tip_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip_l.add_theme_font_size_override("font_size", 12)
	tip_l.add_theme_color_override("font_color", Color("#92400E"))
	tip.add_child(tip_l)
	_content_vbox.add_child(tip)


func _build_step3_talents() -> void:
	for to in SaveManager.TALENT_OPTIONS:
		var tid: String = str(to["id"])
		var sel: bool = _draft_talents.has(tid)
		var s_col: Color = Color(str(SUBJECT_COLORS.get(str(to["subject"]), "#12B886")))
		var b := _make_btn("", s_col.lightened(0.84) if sel else Color("#F8FAFC"), s_col if sel else Color("#DCE6F0"), Color("#1F2D3D"), 14, 16, 62)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			SoundFX.play_tile_tap(_draft_talents.size())
			if _draft_talents.has(tid):
				if _draft_talents.size() > 1:
					_draft_talents.erase(tid)
			else:
				_draft_talents.append(tid)
			_render_step()
		)
		var hb := HBoxContainer.new()
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 10)
		var pm := MarginContainer.new()
		pm.set_anchors_preset(Control.PRESET_FULL_RECT)
		pm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pm.add_theme_constant_override("margin_left", 12)
		pm.add_theme_constant_override("margin_right", 12)
		var ic := Label.new()
		ic.text = str(to["icon"])
		ic.add_theme_font_size_override("font_size", 28)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 1)
		var n := Label.new()
		n.text = str(to["name"])
		n.add_theme_font_size_override("font_size", 15)
		n.add_theme_color_override("font_color", s_col.darkened(0.28) if sel else Color("#1F2D3D"))
		var d := Label.new()
		d.text = str(to["desc"])
		d.add_theme_font_size_override("font_size", 11)
		d.add_theme_color_override("font_color", Color("#64748B"))
		vb.add_child(n)
		vb.add_child(d)
		var chk := Label.new()
		chk.text = "✓" if sel else "○"
		chk.add_theme_font_size_override("font_size", 20)
		chk.add_theme_color_override("font_color", s_col if sel else Color("#CBD5E1"))
		hb.add_child(ic)
		hb.add_child(vb)
		hb.add_child(chk)
		pm.add_child(hb)
		b.add_child(pm)
		_content_vbox.add_child(b)

	# Live personalized profile preview card
	var rec: Dictionary = SaveManager.compute_recommendations(_draft_tier, _draft_hobbies, _draft_talents)
	var pref_id: String = str(rec["preferred_subject"])
	var pref_col: Color = Color(str(SUBJECT_COLORS.get(pref_id, "#12B886")))
	var preview := PanelContainer.new()
	preview.add_theme_stylebox_override("panel", _style_box(pref_col.lightened(0.86), 18, pref_col, 3, 2))
	var pvb := VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 3)
	var p_name: String = _draft_name if _draft_name.strip_edges() != "" else "Kaşif"
	_preview_title_lbl = Label.new()
	_preview_title_lbl.text = "%s %s  •  %s" % [_get_buddy_emoji(_draft_char), p_name, str(rec["persona_title"])]
	_preview_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preview_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_title_lbl.add_theme_font_size_override("font_size", 15)
	_preview_title_lbl.add_theme_color_override("font_color", pref_col.darkened(0.30))
	_preview_sub_lbl = Label.new()
	_preview_sub_lbl.text = "🎯 Başlangıç Sayfan: %s" % str(SUBJECT_NAMES.get(pref_id, "Mantık & Zeka"))
	_preview_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preview_sub_lbl.add_theme_font_size_override("font_size", 13)
	_preview_sub_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	pvb.add_child(_preview_title_lbl)
	pvb.add_child(_preview_sub_lbl)
	preview.add_child(pvb)
	_content_vbox.add_child(preview)
