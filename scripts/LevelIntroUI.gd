class_name LevelIntroUI
extends Control

## ZekaKöprü 3D — BilsemPlus Tarzı Bölüm Önizleme Ekranı (Image 7)

signal start_pressed(payload: Dictionary)
signal back_pressed

var _font_bold: Font
var _font_reg: Font
var _safe_top: int = 16
var _safe_bottom: int = 20
var _margin: MarginContainer
var _root_vb: VBoxContainer
var _payload: Dictionary = {}


func setup(font_bold: Font, font_reg: Font, safe_top: int = 16, safe_bottom: int = 20) -> void:
	_font_bold = font_bold
	_font_reg = font_reg
	_safe_top = safe_top
	_safe_bottom = safe_bottom
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = UITheme.BG_CANVAS
	add_child(bg)

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.add_theme_constant_override("margin_left", 16)
	_margin.add_theme_constant_override("margin_right", 16)
	_margin.add_theme_constant_override("margin_top", _safe_top + 10)
	_margin.add_theme_constant_override("margin_bottom", _safe_bottom + 14)
	add_child(_margin)

	_root_vb = VBoxContainer.new()
	_root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_root_vb.add_theme_constant_override("separation", 14)
	_margin.add_child(_root_vb)


func set_safe_area(safe_top: int, safe_bottom: int) -> void:
	_safe_top = safe_top
	_safe_bottom = safe_bottom
	if _margin != null:
		_margin.add_theme_constant_override("margin_top", _safe_top + 10)
		_margin.add_theme_constant_override("margin_bottom", _safe_bottom + 14)


func open_preview(payload: Dictionary) -> void:
	_payload = payload.duplicate()
	for c in _root_vb.get_children():
		c.queue_free()

	var title: String = str(payload.get("title", "Bölüm Önizleme"))
	var subtitle: String = str(payload.get("subtitle", "1. seviye"))
	var subject: String = str(payload.get("subject", "logic"))
	var is_special: bool = bool(payload.get("is_special", false))
	var pal: Dictionary = UITheme.get_stage_palette(subject, is_special)

	var bg_col: Color = pal["bg"]
	var inner_col: Color = pal["inner"]
	var border_col: Color = pal["border"]

	# Floating White Header Pill with Circular Back Button
	var back_btn := UITheme.make_icon_circle_btn("back_chevron", 42.0, Color("#F2F1F8"), UITheme.TEXT_DARK)
	back_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		visible = false
		back_pressed.emit()
	)
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 999, UITheme.BORDER_LIGHT, 1, 12, 12, 10))
	var hhb := HBoxContainer.new()
	hhb.add_theme_constant_override("separation", 12)
	hhb.add_child(back_btn)
	var htvb := VBoxContainer.new()
	htvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	htvb.alignment = BoxContainer.ALIGNMENT_CENTER
	htvb.add_theme_constant_override("separation", 1)
	var ht := Label.new()
	ht.text = title
	ht.add_theme_font_override("font", _font_bold)
	ht.add_theme_font_size_override("font_size", 20)
	ht.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	var hs := Label.new()
	hs.text = subtitle
	if _font_reg != null:
		hs.add_theme_font_override("font", _font_reg)
	hs.add_theme_font_size_override("font_size", 12)
	hs.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	htvb.add_child(ht)
	htvb.add_child(hs)
	hhb.add_child(htvb)
	header.add_child(hhb)
	_root_vb.add_child(header)

	# Large Pastel Preview Card (Image 7!)
	var pcard := PanelContainer.new()
	pcard.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pcard.add_theme_stylebox_override("panel", UITheme.card_box(bg_col, 28, border_col, 1, 10, 20, 18))
	var pvb := VBoxContainer.new()
	pvb.alignment = BoxContainer.ALIGNMENT_CENTER
	pvb.add_theme_constant_override("separation", 14)

	# Top Badge row: Active Hero Avatar + Formula Pill
	var pill_wrap := CenterContainer.new()
	var top_hb := HBoxContainer.new()
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hb.add_theme_constant_override("separation", 12)
	top_hb.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 54.0, UITheme.STAR_GOLD, 0.08))
	var f_pill := PanelContainer.new()
	f_pill.add_theme_stylebox_override("panel", UITheme.flat_pill(Color.WHITE, Color.TRANSPARENT, 0, 24, 10))
	var f_lbl := Label.new()
	f_lbl.text = str(payload.get("prompt_pill", "⭐ = ?"))
	f_lbl.add_theme_font_override("font", _font_bold)
	f_lbl.add_theme_font_size_override("font_size", 26)
	f_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	f_pill.add_child(f_lbl)
	top_hb.add_child(f_pill)
	pill_wrap.add_child(top_hb)
	pvb.add_child(pill_wrap)

	# Inner Lighter Board
	var board := PanelContainer.new()
	board.custom_minimum_size = Vector2(0, 190)
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.add_theme_stylebox_override("panel", UITheme.card_box(inner_col, 24, border_col, 2, 0, 16, 16))
	var b_lbl := Label.new()
	b_lbl.text = str(payload.get("example_text", "🍊  🍊\n   🍊"))
	b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_lbl.add_theme_font_override("font", _font_bold)
	b_lbl.add_theme_font_size_override("font_size", int(payload.get("example_size", 42)))
	b_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	board.add_child(b_lbl)
	pvb.add_child(board)

	# 3 Sample Answer Tiles with Green Highlight on Correct Example!
	var opts: Array = payload.get("sample_options", ["3", "1", "5"])
	var ans_i: int = int(payload.get("sample_answer_idx", 0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	for i in range(opts.size()):
		var is_ok: bool = (i == ans_i)
		var tile := UITheme.make_answer_tile(
			str(opts[i]), _font_bold, 30 if str(opts[i]).length() <= 3 else 18, 86,
			UITheme.SUCCESS_BORDER if is_ok else UITheme.TILE_BORDER
		)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_ok:
			var tap_lbl := Label.new()
			tap_lbl.text = "👆"
			tap_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			tap_lbl.offset_left = -36
			tap_lbl.offset_top = -34
			tap_lbl.add_theme_font_size_override("font_size", 28)
			tile.add_child(tap_lbl)
		row.add_child(tile)
	pvb.add_child(row)

	# Cream Badge + Description
	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 10)
	badge_row.add_child(UITheme.make_pill(str(payload.get("badge", "Meydan okuma")), UITheme.PILL_GOLD_BG, UITheme.TEXT_DARK, _font_bold, 12))
	var bn := Label.new()
	bn.text = str(payload.get("badge_note", "Bu bölüm seni güçlendirecek."))
	bn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _font_reg != null:
		bn.add_theme_font_override("font", _font_reg)
	bn.add_theme_font_size_override("font_size", 12)
	bn.add_theme_color_override("font_color", Color("#323B2D"))
	badge_row.add_child(bn)
	pvb.add_child(badge_row)

	var ins_title := Label.new()
	ins_title.text = str(payload.get("goal_title", "Dikkatle bak, doğruyu bul"))
	ins_title.add_theme_font_override("font", _font_bold)
	ins_title.add_theme_font_size_override("font_size", 20)
	ins_title.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	pvb.add_child(ins_title)

	var ins_desc := Label.new()
	ins_desc.text = str(payload.get("goal_desc", "Yukarıdaki ipucuna dikkatle bak ve doğru seçeneğe dokunarak köprüyü tamamla."))
	ins_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font_reg != null:
		ins_desc.add_theme_font_override("font", _font_reg)
	ins_desc.add_theme_font_size_override("font_size", 14)
	ins_desc.add_theme_color_override("font_color", Color("#3A3F38"))
	pvb.add_child(ins_desc)

	pcard.add_child(pvb)
	_root_vb.add_child(pcard)

	# 2 White Bottom Stat Cards (Süre & Bölüm)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 12)
	for st in [
		{"ico": "alarm_clock", "val": str(payload.get("time_label", "Süresiz")), "lbl": "Süre"},
		{"ico": "book_open", "val": str(payload.get("count_label", "5 soru")), "lbl": "Bölüm"}
	]:
		var sc := PanelContainer.new()
		sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 22, UITheme.BORDER_LIGHT, 1, 10, 14, 12))
		var svb := VBoxContainer.new()
		svb.add_theme_constant_override("separation", 4)
		svb.add_child(GlossyIcons.create(str(st["ico"]), Vector2(36, 36)))
		var vl := Label.new()
		vl.text = str(st["val"])
		vl.add_theme_font_override("font", _font_bold)
		vl.add_theme_font_size_override("font_size", 20)
		vl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		var ll := Label.new()
		ll.text = str(st["lbl"])
		if _font_reg != null:
			ll.add_theme_font_override("font", _font_reg)
		ll.add_theme_font_size_override("font_size", 12)
		ll.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		svb.add_child(vl)
		svb.add_child(ll)
		sc.add_child(svb)
		srow.add_child(sc)
	_root_vb.add_child(srow)

	# Stadium Purple Start CTA
	var cta := UITheme.make_primary_cta("▶   Göreve Başla", _font_bold, 56, UITheme.PRIMARY, Color.WHITE, 18)
	cta.pressed.connect(func():
		SoundFX.play_ui_click()
		visible = false
		start_pressed.emit(_payload)
	)
	_root_vb.add_child(cta)

	visible = true
	modulate = Color(1, 1, 1, 0.0)
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.16)
