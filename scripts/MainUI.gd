extends Control

## ZekaKöprü 3D — LogicLike Tarzı Mantık, Zeka, Matematik, Kelime ve Okul Öncesi Beyin Egzersizi (Okul Öncesi – 12. Sınıf)

const KB_ROWS_ABC: Array = [
	["A", "B", "C", "Ç", "D", "E", "F", "G", "Ğ", "H"],
	["I", "İ", "J", "K", "L", "M", "N", "O", "Ö", "P"],
	["R", "S", "Ş", "T", "U", "Ü", "V", "Y", "Z", "BACK"]
]

const KB_ROWS_Q: Array = [
	["E", "R", "T", "Y", "U", "I", "O", "P", "Ğ", "Ü"],
	["A", "S", "D", "F", "G", "H", "J", "K", "L", "Ş", "İ"],
	["Z", "C", "V", "B", "N", "M", "Ö", "Ç", "BACK"]
]

const PRAISE_WORDS: Array[String] = [
	"Harika!", "Süpersin!", "Muhteşem!", "Aferin sana!", "Çok zekice!", "Şahane!"
]

const ACADEMY_CARDS: Array[Dictionary] = [
	{"id": "logic", "icon": "🧠", "name": "Mantık & Zeka", "max_stars": 180, "color": "#0CA678", "tint": "#E6FCF5"},
	{"id": "math", "icon": "🔢", "name": "Matematik", "max_stars": 180, "color": "#1C7ED6", "tint": "#E7F5FF"},
	{"id": "word", "icon": "📝", "name": "Türkçe Kelime", "max_stars": 180, "color": "#F08C00", "tint": "#FFF4E6"},
	{"id": "preschool", "icon": "🧸", "name": "Okul Öncesi", "max_stars": 60, "color": "#E64980", "tint": "#FFF0F6"}
]

# Subject & Session State
var active_subject: String = "logic"   # "logic" | "math" | "word" | "preschool"
var is_endless: bool = false
var is_daily: bool = false
var is_bonus_bridge: bool = false
var current_world: Dictionary = {}
var current_level: Dictionary = {}
var bridge_index: int = 0
var gap_count: int = 2
var slot_letters: Array[String] = []
var locked_slots: Dictionary = {}
var player_fill_order: Array[int] = []
var slot_to_tile_id: Dictionary = {}
var used_words_session: Dictionary = {}
var level_words_built: Array[String] = []
var hints_used_in_level: int = 0
var current_hint: Dictionary = {}
var tile_bank: Array[Dictionary] = []
var is_busy: bool = false
var endless_streak: int = 0
var combo_count: int = 0
var session_score: int = 0
var session_coins: int = 0
var banner_timer: float = 0.0

# Math State
var current_math_problem: Dictionary = {}
var math_input_str: String = ""
var math_missing_idx: int = 4
var math_hint_shown: bool = false
var math_eliminated: Dictionary = {}

# Preschool State
var current_preschool_puzzle: Dictionary = {}
var preschool_hint_stage: int = 0
var preschool_eliminated: Dictionary = {}
var preschool_highlight_idx: int = -1
var used_preschool_keys: Dictionary = {}

# Logic State
var current_logic_puzzle: Dictionary = {}
var logic_hint_shown: bool = false
var logic_eliminated: Dictionary = {}
var used_logic_keys: Dictionary = {}

# Theme / Fonts
var _font_bold: Font
var _font_reg: Font
var _app_theme: Theme

# Screens & Key Controls
var _safe_pad_top: int = 0
var _safe_pad_bottom: int = 0
var _home_screen: Control
var _game_screen: Control
var _home_rank_lbl: Label
var _home_stars_lbl: Label
var _home_coins_lbl: Label
var _home_char_lbl: Label
var _home_voice_btn: Button
var _home_sound_btn: Button
var _academy_grid: GridContainer
var _mode_panel: PanelContainer
var _tab_mode_a_btn: Button
var _tab_mode_b_btn: Button
var _mode_hint_lbl: Label
var _quick_play_btn: Button
var _endless_btn: Button
var _endless_best_lbl: Label
var _daily_btn: Button
var _daily_title_lbl: Label
var _daily_sub_lbl: Label
var _sec_title_lbl: Label
var _sec_sub_lbl: Label
var _tier_panel: PanelContainer
var _tier_btns: Dictionary = {}
var _worlds_vbox: VBoxContainer
var _wb_btn: Button

var _stage_holder: Control
var _hud_title_lbl: Label
var _hud_dots_hbox: HBoxContainer
var _case_btn: Button
var _layout_btn: Button
var _math_mode_btn: Button
var _speak_hud_btn: Button
var _game_sound_btn: Button
var _subvp_container: SubViewportContainer
var _subvp: SubViewport
var _bridge_world: Node3D
var _count_pill_panel: PanelContainer
var _count_pill_lbl: Label
var _score_pill_lbl: Label
var _combo_pill_panel: PanelContainer
var _combo_pill_lbl: Label
var _banner_panel: PanelContainer
var _banner_emoji_lbl: Label
var _banner_text_lbl: Label
var _hint_btn: Button
var _build_btn: Button
var _clear_btn: Button
var _keyboard_box: VBoxContainer
var _tilebank_box: VBoxContainer
var _math_keypad_box: VBoxContainer
var _math_choices_box: VBoxContainer
var _preschool_box: VBoxContainer
var _logic_box: VBoxContainer
var _key_buttons: Dictionary = {}

# Modals
var _modal_win: Control
var _win_title_lbl: Label
var _win_sub_lbl: Label
var _win_stars_lbl: Label
var _win_reward_lbl: Label
var _win_list_title_lbl: Label
var _win_words_flow: HFlowContainer
var _win_next_btn: Button

var _modal_wordbook: Control
var _wb_summary_lbl: Label
var _wb_content_vbox: VBoxContainer

var _modal_chars: Control
var _chars_grid: GridContainer


func _ready() -> void:
	_setup_theme()
	_compute_safe_area()
	_build_home_screen()
	_build_game_screen()
	_build_win_modal()
	_build_wordbook_modal()
	_build_chars_modal()
	_show_screen("home")


func _process(delta: float) -> void:
	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0 and _banner_panel != null:
			_banner_panel.visible = false


func _unhandled_key_input(event: InputEvent) -> void:
	if _game_screen == null or not _game_screen.visible or is_busy:
		return
	if _modal_win.visible or _modal_wordbook.visible or _modal_chars.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if active_subject == "word":
			if event.keycode == KEY_BACKSPACE:
				_on_backspace()
			elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_on_submit_bridge()
			elif event.keycode == KEY_ESCAPE:
				_on_clear_all()
			elif SaveManager.mode == "free" and event.unicode > 0:
				var ch: String = WordDB.to_tr_upper(char(event.unicode))
				if WordDB.TR_ALPHABET_UPPER.has(ch):
					_on_letter_input(ch)
		elif active_subject == "math" and SaveManager.math_mode == "keypad":
			if event.keycode == KEY_BACKSPACE:
				_on_math_backspace()
			elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_on_submit_bridge()
			elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
				_on_math_toggle_sign()
			elif event.unicode >= 48 and event.unicode <= 57:
				_on_math_digit(char(event.unicode))


func _setup_theme() -> void:
	_font_bold = load("res://assets/fonts/Nunito-ExtraBold.ttf")
	_font_reg = load("res://assets/fonts/Nunito-Bold.ttf")

	var emoji_font := SystemFont.new()
	emoji_font.font_names = PackedStringArray(["Noto Color Emoji", "Segoe UI Emoji", "Apple Color Emoji", "DejaVu Sans"])

	if _font_bold is FontFile:
		(_font_bold as FontFile).fallbacks = [emoji_font]
	if _font_reg is FontFile:
		(_font_reg as FontFile).fallbacks = [emoji_font]

	_app_theme = Theme.new()
	_app_theme.default_font = _font_bold
	_app_theme.default_font_size = 16
	self.theme = _app_theme


func _compute_safe_area() -> void:
	_safe_pad_top = 12
	_safe_pad_bottom = 12
	if OS.has_feature("android") or OS.has_feature("ios"):
		var win_size: Vector2i = DisplayServer.window_get_size()
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		if win_size.y > 0 and safe.size.y > 0:
			var scale_y: float = 960.0 / float(win_size.y)
			_safe_pad_top = maxi(14, int(float(safe.position.y) * scale_y) + 6)
			var bot_px: int = win_size.y - (safe.position.y + safe.size.y)
			_safe_pad_bottom = maxi(12, int(float(bot_px) * scale_y) + 6)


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


func _style_seg_btn(b: Button, is_active: bool, active_text: Color = Color("#1B3B6F"), inactive_text: Color = Color("#4A607A"), border_col: Color = Color("#CBD5E1"), font_size: int = 13) -> void:
	var bg_col: Color = Color.WHITE if is_active else Color.TRANSPARENT
	var b_col: Color = border_col if is_active else Color.TRANSPARENT
	var t_col: Color = active_text if is_active else inactive_text
	b.add_theme_stylebox_override("normal", _style_box(bg_col, 11, b_col, 3 if is_active else 0))
	b.add_theme_stylebox_override("hover", _style_box(Color.WHITE if is_active else Color(1, 1, 1, 0.65), 11, b_col, 3 if is_active else 0))
	b.add_theme_stylebox_override("pressed", _style_box(Color("#EEF5FC"), 11, b_col, 1))
	b.add_theme_color_override("font_color", t_col)
	b.add_theme_color_override("font_hover_color", t_col)
	b.add_theme_color_override("font_pressed_color", t_col)
	b.add_theme_color_override("font_focus_color", t_col)
	b.add_theme_font_size_override("font_size", font_size)


func _make_3d_button(text: String, bg: Color, bottom: Color, text_col: Color, font_size: int = 17, radius: int = 16, min_h: int = 48) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _font_bold)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_focus_color", text_col)
	b.add_theme_color_override("font_disabled_color", Color("#64748B"))

	var normal := _style_box(bg, radius, bottom, 5)
	var pressed := _style_box(bg.darkened(0.08), radius, bottom, 1)
	var hover := _style_box(bg.lightened(0.05), radius, bottom, 5)
	var disabled := _style_box(Color("#CBD5E1"), radius, Color("#94A3B8"), 4)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	return b


# ==================== HOME SCREEN (LogicLike Academy Hub) ====================
func _build_home_screen() -> void:
	_home_screen = Control.new()
	_home_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_home_screen)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#EDF7FA")
	_home_screen.add_child(bg)

	var top_sky := ColorRect.new()
	top_sky.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_sky.offset_bottom = 265
	top_sky.color = Color("#0CA678")
	_home_screen.add_child(top_sky)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", _safe_pad_top)
	margin.add_theme_constant_override("margin_bottom", _safe_pad_bottom)
	_home_screen.add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 8)
	margin.add_child(root_vbox)

	# Header bar: Brain Rank | Stars | Coins | Voice | Sound
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 5)
	root_vbox.add_child(header)

	var rank_pill := PanelContainer.new()
	rank_pill.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.95), 99, Color(0, 0, 0, 0), 0, 0, 0.10))
	_home_rank_lbl = Label.new()
	_home_rank_lbl.text = "🌱 Kaşif"
	_home_rank_lbl.add_theme_font_size_override("font_size", 12)
	_home_rank_lbl.add_theme_color_override("font_color", Color("#087F5B"))
	rank_pill.add_child(_home_rank_lbl)
	header.add_child(rank_pill)

	var star_pill := PanelContainer.new()
	star_pill.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.95), 99, Color(0, 0, 0, 0), 0, 0, 0.10))
	_home_stars_lbl = Label.new()
	_home_stars_lbl.text = "★ 0/600"
	_home_stars_lbl.add_theme_color_override("font_color", Color("#B45309"))
	_home_stars_lbl.add_theme_font_size_override("font_size", 12)
	star_pill.add_child(_home_stars_lbl)
	header.add_child(star_pill)

	var coin_pill := PanelContainer.new()
	coin_pill.add_theme_stylebox_override("panel", _style_box(Color("#FFF9DB"), 99, Color("#FFD43B"), 0, 1, 0.08))
	_home_coins_lbl = Label.new()
	_home_coins_lbl.text = "🪙 0"
	_home_coins_lbl.add_theme_color_override("font_color", Color("#92400E"))
	_home_coins_lbl.add_theme_font_size_override("font_size", 12)
	coin_pill.add_child(_home_coins_lbl)
	header.add_child(coin_pill)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	_home_voice_btn = _make_3d_button("SESLİ", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 11, 11, 34)
	_home_voice_btn.custom_minimum_size = Vector2(54, 34)
	_home_voice_btn.pressed.connect(_on_toggle_voice)
	header.add_child(_home_voice_btn)

	_home_sound_btn = _make_3d_button("SES", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 11, 11, 34)
	_home_sound_btn.custom_minimum_size = Vector2(46, 34)
	_home_sound_btn.pressed.connect(_on_toggle_sound)
	header.add_child(_home_sound_btn)

	# Scrollable body
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 9)
	scroll.add_child(body)

	# Brand Hero: Z E K A cubes + ZekaKöprü 3D
	var hero := VBoxContainer.new()
	hero.add_theme_constant_override("separation", 4)
	hero.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(hero)

	var cubes_row := HBoxContainer.new()
	cubes_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cubes_row.add_theme_constant_override("separation", 6)
	var cube_specs := [
		{"ch": "Z", "bg": "#12B886", "dk": "#087F5B"},
		{"ch": "E", "bg": "#7950F2", "dk": "#5F3DC4"},
		{"ch": "K", "bg": "#FAB005", "dk": "#D97706"},
		{"ch": "A", "bg": "#228BE6", "dk": "#1864AB"}
	]
	for cs in cube_specs:
		var mp := PanelContainer.new()
		mp.custom_minimum_size = Vector2(42, 42)
		mp.add_theme_stylebox_override("panel", _style_box(Color(cs["bg"]), 12, Color(cs["dk"]), 5, 0, 0.14))
		var l := Label.new()
		l.text = str(cs["ch"])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 22)
		l.add_theme_color_override("font_color", Color.WHITE)
		mp.add_child(l)
		cubes_row.add_child(mp)
	hero.add_child(cubes_row)

	var title := Label.new()
	title.text = "ZekaKöprü 3D"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color.WHITE)
	hero.add_child(title)

	_home_char_lbl = Label.new()
	_home_char_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_home_char_lbl.add_theme_font_size_override("font_size", 13)
	_home_char_lbl.add_theme_color_override("font_color", Color("#E6FCF5"))
	_home_char_lbl.text = "Mantık, Matematik, Kelime & Okul Öncesi • 200 Bölüm"
	hero.add_child(_home_char_lbl)

	# 2x2 LogicLike Academy Selector Grid
	_academy_grid = GridContainer.new()
	_academy_grid.columns = 2
	_academy_grid.add_theme_constant_override("h_separation", 8)
	_academy_grid.add_theme_constant_override("v_separation", 8)
	body.add_child(_academy_grid)

	# Sub-mode switcher (Word / Math)
	_mode_panel = PanelContainer.new()
	_mode_panel.add_theme_stylebox_override("panel", _style_box(Color("#DCECF7"), 14))
	var mode_hbox := HBoxContainer.new()
	mode_hbox.add_theme_constant_override("separation", 6)
	_tab_mode_a_btn = Button.new()
	_tab_mode_a_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_mode_a_btn.focus_mode = Control.FOCUS_NONE
	_tab_mode_a_btn.custom_minimum_size = Vector2(0, 38)
	_tab_mode_a_btn.pressed.connect(_on_submode_a)

	_tab_mode_b_btn = Button.new()
	_tab_mode_b_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_mode_b_btn.focus_mode = Control.FOCUS_NONE
	_tab_mode_b_btn.custom_minimum_size = Vector2(0, 38)
	_tab_mode_b_btn.pressed.connect(_on_submode_b)

	mode_hbox.add_child(_tab_mode_a_btn)
	mode_hbox.add_child(_tab_mode_b_btn)
	_mode_panel.add_child(mode_hbox)
	body.add_child(_mode_panel)

	_mode_hint_lbl = Label.new()
	_mode_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mode_hint_lbl.add_theme_font_size_override("font_size", 12)
	_mode_hint_lbl.add_theme_color_override("font_color", Color("#4A607A"))
	body.add_child(_mode_hint_lbl)

	# Primary CTA
	_quick_play_btn = _make_3d_button("▶  ZEKÂ MACERASI", Color("#0CA678"), Color("#087F5B"), Color.WHITE, 18, 16, 52)
	_quick_play_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		var subj: String = SaveManager.selected_subject
		_start_level(SaveManager.get_next_playable_level_id_for(subj), subj)
	)
	body.add_child(_quick_play_btn)

	# 2-column row: Sonsuz | Günlük Egzersiz
	var modes_row := HBoxContainer.new()
	modes_row.add_theme_constant_override("separation", 8)
	body.add_child(modes_row)

	_endless_btn = _make_3d_button("", Color("#FF9F1C"), Color("#C85A00"), Color.WHITE, 15, 16, 52)
	_endless_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var eb_vb := VBoxContainer.new()
	eb_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	eb_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	eb_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vb.add_theme_constant_override("separation", 1)
	var eb_title := Label.new()
	eb_title.text = "∞  Sonsuz Mod"
	eb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eb_title.add_theme_font_size_override("font_size", 14)
	eb_title.add_theme_color_override("font_color", Color.WHITE)
	_endless_best_lbl = Label.new()
	_endless_best_lbl.text = "Rekor: 0"
	_endless_best_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_endless_best_lbl.add_theme_font_size_override("font_size", 12)
	_endless_best_lbl.add_theme_color_override("font_color", Color("#FFF3D6"))
	eb_vb.add_child(eb_title)
	eb_vb.add_child(_endless_best_lbl)
	_endless_btn.add_child(eb_vb)
	_endless_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_start_endless(SaveManager.selected_subject)
	)
	modes_row.add_child(_endless_btn)

	_daily_btn = _make_3d_button("", Color("#7048E8"), Color("#4B2BA8"), Color.WHITE, 15, 16, 52)
	_daily_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var db_vb := VBoxContainer.new()
	db_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	db_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	db_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	db_vb.add_theme_constant_override("separation", 1)
	_daily_title_lbl = Label.new()
	_daily_title_lbl.text = "🎯 Günlük Egzersiz"
	_daily_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_daily_title_lbl.add_theme_font_size_override("font_size", 14)
	_daily_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_daily_sub_lbl = Label.new()
	_daily_sub_lbl.text = "+50 🪙 Ödül"
	_daily_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_daily_sub_lbl.add_theme_font_size_override("font_size", 12)
	_daily_sub_lbl.add_theme_color_override("font_color", Color("#F3F0FF"))
	db_vb.add_child(_daily_title_lbl)
	db_vb.add_child(_daily_sub_lbl)
	_daily_btn.add_child(db_vb)
	_daily_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_start_daily(SaveManager.selected_subject)
	)
	modes_row.add_child(_daily_btn)

	# Section header
	var sec_hbox := HBoxContainer.new()
	_sec_title_lbl = Label.new()
	_sec_title_lbl.text = "Mantık & Zeka Dünyaları"
	_sec_title_lbl.add_theme_font_size_override("font_size", 18)
	_sec_title_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	_sec_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sec_sub_lbl = Label.new()
	_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"
	_sec_sub_lbl.add_theme_font_size_override("font_size", 12)
	_sec_sub_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	sec_hbox.add_child(_sec_title_lbl)
	sec_hbox.add_child(_sec_sub_lbl)
	body.add_child(sec_hbox)

	# School tier tabs
	_tier_panel = PanelContainer.new()
	_tier_panel.add_theme_stylebox_override("panel", _style_box(Color("#D4E6F5"), 14))
	var tier_hbox := HBoxContainer.new()
	tier_hbox.add_theme_constant_override("separation", 5)
	_tier_btns.clear()
	for tier in LevelData.SCHOOL_TIERS:
		var tid: String = str(tier["id"])
		var label_txt: String = "%s\n(%s)" % [tier["name"], str(tier["range"]).replace(". Sınıf", "")]
		var tb := Button.new()
		tb.text = label_txt
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.focus_mode = Control.FOCUS_NONE
		tb.custom_minimum_size = Vector2(0, 44)
		tb.add_theme_font_override("font", _font_bold)
		tb.pressed.connect(func(): _set_school_tier(tid))
		tier_hbox.add_child(tb)
		_tier_btns[tid] = tb
	_tier_panel.add_child(tier_hbox)
	body.add_child(_tier_panel)

	_worlds_vbox = VBoxContainer.new()
	_worlds_vbox.add_theme_constant_override("separation", 10)
	body.add_child(_worlds_vbox)

	# Bottom navigation buttons
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 10)
	root_vbox.add_child(nav)

	_wb_btn = _make_3d_button("📊 Profil & Defter", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 14, 16, 46)
	_wb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wb_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_open_wordbook()
	)
	nav.add_child(_wb_btn)

	var ch_btn := _make_3d_button("Karakterler (%d)" % LevelData.CHARACTERS.size(), Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 14, 16, 46)
	ch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_open_chars_modal()
	)
	nav.add_child(ch_btn)


func _render_home() -> void:
	_sync_audio_buttons()
	var subj: String = SaveManager.selected_subject
	if not (subj in ["logic", "math", "word", "preschool"]):
		subj = "logic"
		SaveManager.selected_subject = "logic"

	var rank: Dictionary = SaveManager.get_brain_rank()
	_home_rank_lbl.text = "%s %s" % [rank["emoji"], rank["title"]]
	var total_stars: int = SaveManager.get_total_stars()
	var max_stars: int = (LogicData.LOGIC_WORLDS.size() + LevelData.WORLDS.size() + MathGenerator.MATH_WORLDS.size() + PreschoolData.PRESCHOOL_WORLDS.size()) * 5 * 3
	_home_stars_lbl.text = "★ %d/%d" % [total_stars, max_stars]
	_home_coins_lbl.text = "🪙 %d" % SaveManager.coins

	var ch: Dictionary = LevelData.get_character(SaveManager.selected_char)
	_home_char_lbl.text = "%s %s ile Beyin Egzersizi • 40 Dünya, 200 Bölüm" % [ch["emoji"], ch["name"]]

	# Rebuild 2x2 Academy Cards
	for c in _academy_grid.get_children():
		c.queue_free()
	for ac in ACADEMY_CARDS:
		var aid: String = str(ac["id"])
		var is_act: bool = (aid == subj)
		var col: Color = Color(str(ac["color"]))
		var tint: Color = Color(str(ac["tint"]))
		var st_have: int = SaveManager.get_subject_stars(aid)
		var st_max: int = int(ac["max_stars"])

		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 62)
		btn.focus_mode = Control.FOCUS_NONE
		var bg_c: Color = tint if is_act else Color.WHITE
		var br_c: Color = col if is_act else Color("#DCE6F0")
		btn.add_theme_stylebox_override("normal", _style_box(bg_c, 15, br_c, 4, 2 if is_act else 1, 0.08))
		btn.add_theme_stylebox_override("hover", _style_box(tint if is_act else Color("#F8FAFC"), 15, col if is_act else Color("#CBD5E1"), 4, 2 if is_act else 1, 0.08))
		btn.add_theme_stylebox_override("pressed", _style_box(tint, 15, col, 2, 2, 0.04))
		btn.pressed.connect(func(): _set_subject(aid))

		var hb := HBoxContainer.new()
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_theme_constant_override("separation", 8)

		var ico := Label.new()
		ico.text = str(ac["icon"])
		ico.add_theme_font_size_override("font_size", 24)
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 0)
		var nm := Label.new()
		nm.text = str(ac["name"])
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", col.darkened(0.18) if is_act else Color("#1F2D3D"))
		var st_l := Label.new()
		st_l.text = "★ %d / %d" % [st_have, st_max]
		st_l.add_theme_font_size_override("font_size", 11)
		st_l.add_theme_color_override("font_color", Color("#5C6F82"))
		vb.add_child(nm)
		vb.add_child(st_l)
		hb.add_child(ico)
		hb.add_child(vb)
		btn.add_child(hb)
		_academy_grid.add_child(btn)

	# Clear world cards
	for c in _worlds_vbox.get_children():
		c.queue_free()

	if subj == "logic":
		_mode_panel.visible = false
		_mode_hint_lbl.visible = true
		_mode_hint_lbl.text = "Sayı dizileri, emoji teraziler, 2×2 & 3×3 matrisler, şifreler ve bilmeceler!"
		_daily_btn.visible = true
		_tier_panel.visible = true
		_sec_title_lbl.text = "Mantık & Zeka Dünyaları"
		_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"

		var next_l: int = SaveManager.get_next_playable_level_id_for("logic")
		_quick_play_btn.text = "▶  ZEKÂ MACERASI" if next_l == 301 else "▶  DEVAM ET (BÖLÜM %d)" % (next_l - 300)
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#0CA678"), 16, Color("#087F5B"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#12B886"), 16, Color("#087F5B"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#099268"), 16, Color("#087F5B"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless_logic

		var l_done: bool = SaveManager.is_daily_logic_done_today()
		_daily_title_lbl.text = "🎯 Günlük Zeka"
		_style_daily_btn(l_done, "✓ Bugün Tamam!" if l_done else "+50 🪙 • Seri: %d" % SaveManager.daily_streak, Color("#7048E8"), Color("#4B2BA8"))

		_render_tier_tabs(Color("#087F5B"))
		_render_world_cards(LogicData.get_worlds_for_tier(SaveManager.selected_tier), "logic")

	elif subj == "math":
		_mode_panel.visible = true
		_mode_hint_lbl.visible = true
		_daily_btn.visible = true
		_tier_panel.visible = true
		_sec_title_lbl.text = "Matematik 4 İşlem"
		_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"

		var is_choices: bool = (SaveManager.math_mode == "choices")
		_tab_mode_a_btn.text = "Sayı Klavyesi"
		_tab_mode_b_btn.text = "Şıklı Mod (4 Şık)"
		_style_seg_btn(_tab_mode_a_btn, not is_choices, Color("#0B7285"), Color("#5C6F82"), Color("#3BC9DB"), 14)
		_style_seg_btn(_tab_mode_b_btn, is_choices, Color("#0B7285"), Color("#5C6F82"), Color("#3BC9DB"), 14)
		_mode_hint_lbl.text = "4 şıktan doğru sayıyı seç ve köprüyü hemen kur!" if is_choices else "Doğru sonucu sayı klavyesiyle yaz ve köprüden geç!"

		var next_m: int = SaveManager.get_next_playable_level_id_for("math")
		_quick_play_btn.text = "▶  MATEMATİK BAŞLA" if next_m == 101 else "▶  DEVAM ET (BÖLÜM %d)" % (next_m - 100)
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#1C7ED6"), 16, Color("#1864AB"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#228BE6"), 16, Color("#1864AB"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#1971C2"), 16, Color("#1864AB"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless_math

		var m_done: bool = SaveManager.is_daily_math_done_today()
		_daily_title_lbl.text = "🎯 Günlük Mat."
		_style_daily_btn(m_done, "✓ Bugün Tamam!" if m_done else "+50 🪙 Ödül", Color("#0CA678"), Color("#087F5B"))

		_render_tier_tabs(Color("#1864AB"))
		_render_world_cards(MathGenerator.get_worlds_for_tier(SaveManager.selected_tier), "math")

	elif subj == "word":
		_mode_panel.visible = true
		_mode_hint_lbl.visible = true
		_daily_btn.visible = true
		_tier_panel.visible = true
		_sec_title_lbl.text = "Türkçe Kelime Dünyaları"
		_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"

		var is_tiles: bool = (SaveManager.mode == "tiles")
		_tab_mode_a_btn.text = "Serbest Yaz"
		_tab_mode_b_btn.text = "Harf Kutusu"
		_style_seg_btn(_tab_mode_a_btn, not is_tiles, Color("#D9480F"), Color("#5C6F82"), Color("#FFA94D"), 14)
		_style_seg_btn(_tab_mode_b_btn, is_tiles, Color("#D9480F"), Color("#5C6F82"), Color("#FFA94D"), 14)
		_mode_hint_lbl.text = "Resimli bilmece ve ahşap harf taşlarıyla kolayca köprü kur!" if is_tiles else "Boşluk kaç kutuysa o kadar harfli istediğin Türkçe kelimeyi yaz!"

		var next_w: int = SaveManager.get_next_playable_level_id_for("word")
		_quick_play_btn.text = "▶  KELİME BAŞLA" if next_w == 1 else "▶  DEVAM ET (BÖLÜM %d)" % next_w
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#2ECC71"), 16, Color("#1E8449"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#38D9A9"), 16, Color("#1E8449"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#27AE60"), 16, Color("#1E8449"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless

		var w_done: bool = SaveManager.is_daily_done_today()
		_daily_title_lbl.text = "🎯 Günlük Kelime"
		_style_daily_btn(w_done, "✓ Bugün Tamam!" if w_done else "+50 🪙 • Seri: %d" % SaveManager.daily_streak, Color("#F08C00"), Color("#C85A00"))

		_render_tier_tabs(Color("#C85A00"))
		_render_world_cards(LevelData.get_worlds_for_tier(SaveManager.selected_tier), "word")

	else: # preschool
		_mode_panel.visible = false
		_mode_hint_lbl.visible = true
		_mode_hint_lbl.text = "4–6 Yaş: Renk, şekil, ilişki, az–çok, büyük–küçük, örüntü ve sayma!"
		_daily_btn.visible = false
		_tier_panel.visible = false
		_sec_title_lbl.text = "Okul Öncesi Oyun Parkı"
		_sec_sub_lbl.text = "4 Dünya • 20 Bölüm"

		var next_p: int = SaveManager.get_next_playable_level_id_for("preschool")
		_quick_play_btn.text = "▶  OYUNA BAŞLA" if next_p == 201 else "▶  DEVAM ET (BÖLÜM %d)" % (next_p - 200)
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#E64980"), 16, Color("#A61E4D"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#F06595"), 16, Color("#A61E4D"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#D6336C"), 16, Color("#A61E4D"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless_preschool

		_render_world_cards(PreschoolData.PRESCHOOL_WORLDS, "preschool")


func _style_daily_btn(done: bool, sub_txt: String, col_normal: Color, col_dark: Color) -> void:
	if done:
		_daily_btn.add_theme_stylebox_override("normal", _style_box(Color("#2FA866"), 16, Color("#1E7B48"), 5))
		_daily_btn.add_theme_stylebox_override("hover", _style_box(Color("#36B871"), 16, Color("#1E7B48"), 5))
		_daily_btn.add_theme_stylebox_override("pressed", _style_box(Color("#279156"), 16, Color("#1E7B48"), 1))
	else:
		_daily_btn.add_theme_stylebox_override("normal", _style_box(col_normal, 16, col_dark, 5))
		_daily_btn.add_theme_stylebox_override("hover", _style_box(col_normal.lightened(0.06), 16, col_dark, 5))
		_daily_btn.add_theme_stylebox_override("pressed", _style_box(col_normal.darkened(0.08), 16, col_dark, 1))
	_daily_sub_lbl.text = sub_txt


func _render_tier_tabs(accent: Color) -> void:
	var active_tier: String = SaveManager.selected_tier
	for tid in _tier_btns.keys():
		var tb: Button = _tier_btns[tid]
		_style_seg_btn(tb, str(tid) == active_tier, accent, Color("#4A607A"), accent, 13)


func _render_world_cards(worlds: Array, subj: String) -> void:
	for world in worlds:
		var theme_d: Dictionary = world["theme"]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style_box(theme_d["card_color"], 18, theme_d["card_dark"], 5))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 8)

		var top := HBoxContainer.new()
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var wn := Label.new()
		wn.text = "%s  %s" % [world.get("icon", ""), world["name"]]
		wn.add_theme_font_size_override("font_size", 17)
		wn.add_theme_color_override("font_color", Color.WHITE)
		var ws := Label.new()
		ws.text = "%s" % world["subtitle"]
		ws.add_theme_font_size_override("font_size", 12)
		ws.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
		info.add_child(wn)
		info.add_child(ws)
		top.add_child(info)

		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.24), 99))
		var bl := Label.new()
		bl.text = str(world["badge"])
		bl.add_theme_font_size_override("font_size", 11)
		bl.add_theme_color_override("font_color", Color.WHITE)
		badge.add_child(bl)
		top.add_child(badge)
		cv.add_child(top)

		var pills := HBoxContainer.new()
		pills.add_theme_constant_override("separation", 6)
		var lvls: Array = world["levels"]
		for idx in range(lvls.size()):
			var lvl: Dictionary = lvls[idx]
			var lid: int = int(lvl["id"])
			var disp_num: int = lid
			if subj == "math":
				disp_num = lid - 100
			elif subj == "preschool":
				disp_num = lid - 200
			elif subj == "logic":
				disp_num = lid - 300
			var st: int = SaveManager.get_level_stars(lid)
			var st_txt: String = ("★".repeat(st)) + ("☆".repeat(3 - st))
			var pb := _make_3d_button("%d\n%s" % [disp_num, st_txt], Color("#FEF9E7") if st > 0 else Color.WHITE, Color("#D9C98E") if st > 0 else Color("#CBD5E1"), Color("#1F2D3D"), 13, 12, 48)
			pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pb.pressed.connect(func():
				SoundFX.play_ui_click()
				_start_level(lid, subj)
			)
			pills.add_child(pb)
		cv.add_child(pills)
		card.add_child(cv)
		_worlds_vbox.add_child(card)


# ==================== GAME SCREEN ====================
func _build_game_screen() -> void:
	_game_screen = Control.new()
	_game_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_screen.visible = false
	add_child(_game_screen)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#E8F1F8")
	_game_screen.add_child(bg)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 0)
	_game_screen.add_child(root_vbox)

	# Top HUD
	var hud_panel := PanelContainer.new()
	var hud_sb := _style_box(Color.WHITE, 0, Color("#DCE6F0"), 2)
	hud_sb.content_margin_top = _safe_pad_top
	hud_sb.content_margin_bottom = 8
	hud_sb.content_margin_left = 10
	hud_sb.content_margin_right = 10
	hud_panel.add_theme_stylebox_override("panel", hud_sb)
	root_vbox.add_child(hud_panel)

	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 6)
	hud_panel.add_child(hud)

	var back_btn := _make_3d_button("←", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 20, 11, 40)
	back_btn.custom_minimum_size = Vector2(44, 40)
	back_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_show_screen("home")
	)
	hud.add_child(back_btn)

	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 3)
	_hud_title_lbl = Label.new()
	_hud_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_title_lbl.clip_text = true
	_hud_title_lbl.add_theme_font_size_override("font_size", 14)
	_hud_title_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	_hud_dots_hbox = HBoxContainer.new()
	_hud_dots_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_hud_dots_hbox.add_theme_constant_override("separation", 5)
	center.add_child(_hud_title_lbl)
	center.add_child(_hud_dots_hbox)
	hud.add_child(center)

	_case_btn = _make_3d_button("Aa", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 12, 10, 40)
	_case_btn.custom_minimum_size = Vector2(42, 40)
	_case_btn.pressed.connect(_on_toggle_case)
	hud.add_child(_case_btn)

	_layout_btn = _make_3d_button("ABC", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 11, 10, 40)
	_layout_btn.custom_minimum_size = Vector2(42, 40)
	_layout_btn.pressed.connect(_on_toggle_layout)
	hud.add_child(_layout_btn)

	_math_mode_btn = _make_3d_button("4 ŞIK", Color("#E3FAFC"), Color("#66D9E8"), Color("#0B7285"), 11, 10, 40)
	_math_mode_btn.custom_minimum_size = Vector2(54, 40)
	_math_mode_btn.visible = false
	_math_mode_btn.pressed.connect(_on_toggle_math_mode)
	hud.add_child(_math_mode_btn)

	_speak_hud_btn = _make_3d_button("🔊", Color("#E6FCF5"), Color("#63E6BE"), Color("#087F5B"), 16, 10, 40)
	_speak_hud_btn.custom_minimum_size = Vector2(44, 40)
	_speak_hud_btn.visible = false
	_speak_hud_btn.pressed.connect(_on_speak_current_question)
	hud.add_child(_speak_hud_btn)

	_game_sound_btn = _make_3d_button("SES", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 11, 10, 40)
	_game_sound_btn.custom_minimum_size = Vector2(42, 40)
	_game_sound_btn.pressed.connect(_on_toggle_sound)
	hud.add_child(_game_sound_btn)

	# 3D STAGE
	_stage_holder = Control.new()
	_stage_holder.custom_minimum_size = Vector2(0, 260)
	_stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_holder.size_flags_stretch_ratio = 1.38
	_stage_holder.clip_contents = true
	root_vbox.add_child(_stage_holder)

	_subvp_container = SubViewportContainer.new()
	_subvp_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_subvp_container.stretch = true
	_subvp_container.gui_input.connect(_on_stage_gui_input)
	_stage_holder.add_child(_subvp_container)

	_subvp = SubViewport.new()
	_subvp.own_world_3d = true
	_subvp.handle_input_locally = false
	_subvp.msaa_3d = Viewport.MSAA_DISABLED
	_subvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_subvp_container.add_child(_subvp)

	var bw_scene: PackedScene = load("res://scenes/BridgeWorld3D.tscn")
	_bridge_world = bw_scene.instantiate()
	_subvp.add_child(_bridge_world)
	_bridge_world.slot_tapped.connect(_on_3d_slot_tapped)

	# Floating top strip: Score (left) | Rule (dead center) | Combo (right)
	var top_strip := Control.new()
	top_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_strip.offset_left = 10
	top_strip.offset_right = -10
	top_strip.offset_top = 10
	top_strip.offset_bottom = 48
	top_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_holder.add_child(top_strip)

	var score_pill := PanelContainer.new()
	score_pill.set_anchors_preset(Control.PRESET_TOP_LEFT)
	score_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	score_pill.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.92), 99, Color(0, 0, 0, 0), 0, 0, 0.12))
	_score_pill_lbl = Label.new()
	_score_pill_lbl.text = "🪙 0"
	_score_pill_lbl.add_theme_font_size_override("font_size", 13)
	_score_pill_lbl.add_theme_color_override("font_color", Color("#92400E"))
	score_pill.add_child(_score_pill_lbl)
	top_strip.add_child(score_pill)

	_count_pill_panel = PanelContainer.new()
	_count_pill_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_count_pill_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_count_pill_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.94), 99, Color(0, 0, 0, 0), 0, 0, 0.14))
	_count_pill_lbl = Label.new()
	_count_pill_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count_pill_lbl.add_theme_font_size_override("font_size", 14)
	_count_pill_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	_count_pill_panel.add_child(_count_pill_lbl)
	top_strip.add_child(_count_pill_panel)

	_combo_pill_panel = PanelContainer.new()
	_combo_pill_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_combo_pill_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_combo_pill_panel.visible = false
	_combo_pill_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FF6B35"), 99, Color("#C92A2A"), 0, 1, 0.14))
	_combo_pill_lbl = Label.new()
	_combo_pill_lbl.text = "🔥 x2"
	_combo_pill_lbl.add_theme_font_size_override("font_size", 13)
	_combo_pill_lbl.add_theme_color_override("font_color", Color.WHITE)
	_combo_pill_panel.add_child(_combo_pill_lbl)
	top_strip.add_child(_combo_pill_panel)

	# Floating feedback / explanation banner
	_banner_panel = PanelContainer.new()
	_banner_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_banner_panel.offset_left = 12
	_banner_panel.offset_right = -12
	_banner_panel.offset_top = 52
	_banner_panel.visible = false
	_banner_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFFDF0"), 16, Color("#FFD43B"), 0, 2, 0.14))
	var b_hbox := HBoxContainer.new()
	b_hbox.add_theme_constant_override("separation", 8)
	_banner_emoji_lbl = Label.new()
	_banner_emoji_lbl.add_theme_font_size_override("font_size", 22)
	_banner_text_lbl = Label.new()
	_banner_text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banner_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_text_lbl.add_theme_font_size_override("font_size", 13)
	_banner_text_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	var speak_btn := _make_3d_button("OKU", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1B3B6F"), 11, 10, 32)
	speak_btn.custom_minimum_size = Vector2(50, 32)
	speak_btn.pressed.connect(func(): SoundFX.speak_tr(_banner_text_lbl.text))
	b_hbox.add_child(_banner_emoji_lbl)
	b_hbox.add_child(_banner_text_lbl)
	b_hbox.add_child(speak_btn)
	_banner_panel.add_child(b_hbox)
	_stage_holder.add_child(_banner_panel)

	# Action bar
	var act_panel := PanelContainer.new()
	act_panel.add_theme_stylebox_override("panel", _style_box(Color("#EDF3F8"), 0, Color("#D1DFEC"), 2))
	root_vbox.add_child(act_panel)

	var act_hbox := HBoxContainer.new()
	act_hbox.add_theme_constant_override("separation", 8)
	act_panel.add_child(act_hbox)

	_hint_btn = _make_3d_button("İpucu", Color("#FFD43B"), Color("#D99B00"), Color("#5C3D00"), 15, 14, 48)
	_hint_btn.custom_minimum_size = Vector2(92, 48)
	_hint_btn.pressed.connect(_on_hint)
	act_hbox.add_child(_hint_btn)

	_build_btn = _make_3d_button("2 HARF YAZ", Color("#2ECC71"), Color("#1E8449"), Color.WHITE, 17, 14, 48)
	_build_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build_btn.pressed.connect(_on_submit_bridge)
	act_hbox.add_child(_build_btn)

	_clear_btn = _make_3d_button("SİL", Color.WHITE, Color("#CBD5E1"), Color("#475569"), 13, 14, 48)
	_clear_btn.custom_minimum_size = Vector2(56, 48)
	_clear_btn.pressed.connect(_on_clear_all)
	act_hbox.add_child(_clear_btn)

	# Bottom Input Dock
	var dock := PanelContainer.new()
	var dsb := _style_box(Color("#E3EEF5"), 0)
	dsb.content_margin_left = 8
	dsb.content_margin_right = 8
	dsb.content_margin_top = 8
	dsb.content_margin_bottom = _safe_pad_bottom + 8
	dock.add_theme_stylebox_override("panel", dsb)
	root_vbox.add_child(dock)

	var dock_stack := VBoxContainer.new()
	dock.add_child(dock_stack)

	_keyboard_box = VBoxContainer.new()
	_keyboard_box.add_theme_constant_override("separation", 7)
	dock_stack.add_child(_keyboard_box)

	_tilebank_box = VBoxContainer.new()
	_tilebank_box.add_theme_constant_override("separation", 8)
	_tilebank_box.visible = false
	dock_stack.add_child(_tilebank_box)

	_math_keypad_box = VBoxContainer.new()
	_math_keypad_box.add_theme_constant_override("separation", 8)
	_math_keypad_box.visible = false
	dock_stack.add_child(_math_keypad_box)

	_math_choices_box = VBoxContainer.new()
	_math_choices_box.add_theme_constant_override("separation", 10)
	_math_choices_box.visible = false
	dock_stack.add_child(_math_choices_box)

	_preschool_box = VBoxContainer.new()
	_preschool_box.add_theme_constant_override("separation", 10)
	_preschool_box.visible = false
	dock_stack.add_child(_preschool_box)

	_logic_box = VBoxContainer.new()
	_logic_box.add_theme_constant_override("separation", 8)
	_logic_box.visible = false
	dock_stack.add_child(_logic_box)


func _on_stage_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_bridge_world.handle_screen_tap(event.position)


func _on_3d_slot_tapped(slot_idx: int) -> void:
	if is_busy or active_subject != "word":
		return
	if slot_idx < 0 or slot_idx >= gap_count:
		return
	if locked_slots.has(slot_idx) or slot_letters[slot_idx] == "":
		return
	_clear_slot_at(slot_idx)
	SoundFX.play_delete()
	_bridge_world.set_slot_letters(slot_letters, slot_idx, false)
	_update_build_button()


# ==================== NAVIGATION & LEVEL START ====================
func _show_screen(name_id: String) -> void:
	_home_screen.visible = (name_id == "home")
	_game_screen.visible = (name_id == "game")
	if name_id == "home":
		_render_home()


func _start_level(level_id: int, subject: String = "logic") -> void:
	active_subject = subject
	is_endless = false
	is_daily = false
	var found: Dictionary
	if subject == "logic":
		found = LogicData.get_level_by_id(level_id)
	elif subject == "math":
		found = MathGenerator.get_level_by_id(level_id)
	elif subject == "preschool":
		found = PreschoolData.get_level_by_id(level_id)
	else:
		found = LevelData.get_level_by_id(level_id)

	current_world = found["world"]
	current_level = found["level"]
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_daily(subject: String = "logic") -> void:
	active_subject = subject
	is_endless = false
	is_daily = true
	var daily: Dictionary
	if subject == "logic":
		daily = LogicData.get_daily_logic_level()
	elif subject == "math":
		daily = MathGenerator.get_daily_math_level()
	else:
		daily = LevelData.get_daily_challenge_level()
	current_world = daily["world"]
	current_level = daily["level"]
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_endless(subject: String = "logic") -> void:
	active_subject = subject
	is_endless = true
	is_daily = false
	endless_streak = 0
	if subject == "logic":
		current_world = LogicData.LOGIC_WORLDS[0]
		current_level = {"id": 0, "title": "Sonsuz Zeka", "bridges": []}
	elif subject == "math":
		current_world = MathGenerator.MATH_WORLDS[0]
		current_level = {"id": 0, "title": "Sonsuz Matematik", "bridges": []}
	elif subject == "preschool":
		current_world = PreschoolData.PRESCHOOL_WORLDS[0]
		current_level = {"id": 0, "title": "Sonsuz Oyun", "bridges": []}
	else:
		current_world = LevelData.WORLDS[0]
		current_level = {"id": 0, "title": "Sonsuz Köprü", "gaps": [2]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _reset_session_vars() -> void:
	bridge_index = 0
	used_words_session.clear()
	used_preschool_keys.clear()
	used_logic_keys.clear()
	level_words_built.clear()
	hints_used_in_level = 0
	combo_count = 0
	session_score = 0
	session_coins = 0
	is_busy = false
	_stage_holder.size_flags_stretch_ratio = 1.05 if active_subject == "logic" else 1.38
	_bridge_world.set_theme(current_world["theme"])
	_bridge_world.set_character(SaveManager.selected_char)
	_bridge_world.set_lowercase_mode(SaveManager.lowercase_mode)


func _setup_current_bridge() -> void:
	is_busy = false
	locked_slots = {}
	current_hint = {}
	player_fill_order.clear()
	slot_to_tile_id.clear()
	tile_bank.clear()
	_hide_banner()

	if active_subject == "logic":
		_setup_logic_bridge()
	elif active_subject == "math":
		_setup_math_bridge()
	elif active_subject == "preschool":
		_setup_preschool_bridge()
	else:
		_setup_word_bridge()


# ==================== LOGIC BRIDGE SETUP ====================
func _setup_logic_bridge() -> void:
	if is_endless:
		var wi: int = (endless_streak / 3) % LogicData.LOGIC_WORLDS.size()
		current_world = LogicData.LOGIC_WORLDS[wi]
		_bridge_world.set_theme(current_world["theme"])
		current_logic_puzzle = LogicData.generate_endless_puzzle(endless_streak, used_logic_keys)
	else:
		var bridges: Array = current_level["bridges"]
		var b_spec: Dictionary = bridges[bridge_index]
		current_logic_puzzle = LogicData.generate_puzzle(str(b_spec["kind"]), bool(b_spec.get("bonus", false)), used_logic_keys)

	used_logic_keys[str(current_logic_puzzle.get("puzzle_key", ""))] = true
	is_bonus_bridge = bool(current_logic_puzzle.get("bonus", false))
	var b_tokens: Array = current_logic_puzzle["bridge_tokens"]
	var b_colors: Dictionary = current_logic_puzzle.get("bridge_colors", {})
	var m_idx: int = int(current_logic_puzzle["missing_idx"])
	gap_count = b_tokens.size()
	logic_hint_shown = false
	logic_eliminated.clear()

	slot_letters.resize(gap_count)
	for i in range(gap_count):
		var tok: String = str(b_tokens[i])
		if i == m_idx:
			slot_letters[i] = ""
		else:
			slot_letters[i] = tok
			locked_slots[i] = tok

	var is_final: bool = (not is_endless) and (bridge_index == current_level["bridges"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, b_colors, false)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	_render_hud()
	_render_input_area()
	_update_build_button()

	if is_bonus_bridge:
		_show_banner("★", "2× Bonus Zeka Sorusu! Çift puan ve altın kazan!", "info", false)


# ==================== WORD BRIDGE SETUP ====================
func _setup_word_bridge() -> void:
	var spec: Dictionary
	if is_endless:
		spec = LevelData.get_endless_gap_spec(endless_streak)
		var wi: int = (endless_streak / 3) % LevelData.WORLDS.size()
		current_world = LevelData.WORLDS[wi]
		_bridge_world.set_theme(current_world["theme"])
	else:
		var gaps: Array = current_level["gaps"]
		spec = LevelData.parse_gap_spec(gaps[bridge_index])

	gap_count = int(spec["len"])
	var locked_count: int = int(spec["locked"])
	is_bonus_bridge = bool(spec["bonus"])

	if locked_count > 0 or SaveManager.mode == "tiles":
		var puzzle: Dictionary = WordDB.pick_bridge_puzzle(gap_count, locked_count, used_words_session)
		locked_slots = puzzle["locked_slots"]
		if SaveManager.mode == "tiles":
			current_hint = puzzle["hint"]

	slot_letters.resize(gap_count)
	for i in range(gap_count):
		slot_letters[i] = str(locked_slots[i]) if locked_slots.has(i) else ""

	var is_final: bool = (not is_endless) and (bridge_index == current_level["gaps"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, {}, true)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	_render_hud()
	if SaveManager.mode == "tiles":
		_prepare_tilebank_mode()
	_render_input_area()
	_update_build_button()

	if SaveManager.mode != "tiles":
		if is_bonus_bridge and locked_count > 0:
			_show_banner("★", "2× Bonus Köprü! Altın harfler sabit, kalan kutuları doldur!", "info", false)
		elif is_bonus_bridge:
			_show_banner("★", "2× Bonus Köprü! Bu kelime çift puan ve altın kazandırır!", "info", false)
		elif locked_count > 0:
			_show_banner("🔒", "Altın harf sabit! Kalan kutuları doldurup köprüyü kur.", "info", false)
		elif bridge_index == 0 and not is_endless and not is_daily and int(current_level["id"]) == 1:
			_show_banner("💡", "%d kutu var! %d harfli bir kelime yaz!" % [gap_count, gap_count], "info", false)


# ==================== MATH BRIDGE SETUP ====================
func _setup_math_bridge() -> void:
	if is_endless:
		var wi: int = (endless_streak / 3) % MathGenerator.MATH_WORLDS.size()
		current_world = MathGenerator.MATH_WORLDS[wi]
		_bridge_world.set_theme(current_world["theme"])
		current_math_problem = MathGenerator.generate_endless_problem(endless_streak)
	else:
		var bridges: Array = current_level["bridges"]
		var b_spec: Dictionary = bridges[bridge_index]
		current_math_problem = MathGenerator.generate_problem(str(b_spec["kind"]), bool(b_spec.get("bonus", false)))

	is_bonus_bridge = bool(current_math_problem.get("bonus", false))
	var tokens: Array = current_math_problem["tokens"]
	gap_count = tokens.size()
	math_missing_idx = int(current_math_problem["missing_idx"])
	math_input_str = ""
	math_hint_shown = false
	math_eliminated.clear()

	var tints: Dictionary = {}
	var ops: Array[String] = ["+", "−", "×", "÷", "="]
	slot_letters.resize(gap_count)
	for i in range(gap_count):
		var tok: String = str(tokens[i])
		if i == math_missing_idx:
			slot_letters[i] = ""
		else:
			slot_letters[i] = tok
			locked_slots[i] = tok
			tints[i] = Color("#74C0FC") if ops.has(tok) else Color("#FFE066")

	var is_final: bool = (not is_endless) and (bridge_index == current_level["bridges"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, tints, false)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	_render_hud()
	_render_input_area()
	_update_build_button()

	if is_bonus_bridge:
		_show_banner("★", "2× Bonus İşlem! Çift puan ve altın kazan!", "info", false)
	elif bridge_index == 0 and not is_endless and not is_daily and int(current_level["id"]) == 101:
		_show_banner("💡", "İşlemin sonucunu bul, köprüden geç!", "info", false)


# ==================== PRESCHOOL BRIDGE SETUP ====================
func _setup_preschool_bridge() -> void:
	if is_endless:
		var wi: int = (endless_streak / 3) % PreschoolData.PRESCHOOL_WORLDS.size()
		current_world = PreschoolData.PRESCHOOL_WORLDS[wi]
		_bridge_world.set_theme(current_world["theme"])
		current_preschool_puzzle = PreschoolData.generate_endless_puzzle(endless_streak, used_preschool_keys)
	else:
		var bridges: Array = current_level["bridges"]
		var b_spec: Dictionary = bridges[bridge_index]
		current_preschool_puzzle = PreschoolData.generate_puzzle(str(b_spec["kind"]), bool(b_spec.get("bonus", false)), used_preschool_keys)

	used_preschool_keys[str(current_preschool_puzzle.get("puzzle_key", ""))] = true
	is_bonus_bridge = bool(current_preschool_puzzle.get("bonus", false))
	var b_tokens: Array = current_preschool_puzzle["bridge_tokens"]
	var b_colors: Dictionary = current_preschool_puzzle.get("bridge_colors", {})
	var m_idx: int = int(current_preschool_puzzle["missing_idx"])
	gap_count = b_tokens.size()
	preschool_hint_stage = 0
	preschool_eliminated.clear()
	preschool_highlight_idx = -1

	slot_letters.resize(gap_count)
	for i in range(gap_count):
		var tok: String = str(b_tokens[i])
		if i == m_idx:
			slot_letters[i] = ""
		else:
			slot_letters[i] = tok
			locked_slots[i] = tok

	var is_final: bool = (not is_endless) and (bridge_index == current_level["bridges"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, b_colors, false)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	_render_hud()
	_render_input_area()
	_update_build_button()
	SoundFX.speak_tr(str(current_preschool_puzzle.get("speak_text", current_preschool_puzzle.get("question", ""))))


func _prepare_tilebank_mode() -> void:
	if current_hint.is_empty():
		current_hint = WordDB.find_matching_hint(gap_count, locked_slots, used_words_session)
	var target: String = str(current_hint.get("word", ""))
	if target.length() != gap_count:
		target = "EV".rpad(gap_count, "A")

	var chars: Array[String] = []
	for i in range(target.length()):
		if not locked_slots.has(i):
			chars.append(target.substr(i, 1))

	var extras_pool: Array[String] = []
	for c in WordDB.TR_ALPHABET_UPPER:
		if not chars.has(c):
			extras_pool.append(c)
	extras_pool.shuffle()
	for i in range(2):
		if i < extras_pool.size():
			chars.append(extras_pool[i])
	chars.shuffle()

	tile_bank.clear()
	for i in range(chars.size()):
		tile_bank.append({"id": i, "letter": chars[i], "used": false})


# ==================== HUD & INPUT RENDERING ====================
func _render_hud() -> void:
	for c in _hud_dots_hbox.get_children():
		c.queue_free()

	if is_endless:
		var prefix: String = "Sonsuz Zeka" if active_subject == "logic" else ("Sonsuz Mat." if active_subject == "math" else ("Sonsuz Oyun" if active_subject == "preschool" else "Sonsuz"))
		_hud_title_lbl.text = "%s • %s" % [prefix, current_world["name"]]
		var sp := Label.new()
		sp.text = "Seri: %d" % endless_streak
		sp.add_theme_font_size_override("font_size", 12)
		sp.add_theme_color_override("font_color", Color("#D97706"))
		_hud_dots_hbox.add_child(sp)
	else:
		_hud_title_lbl.text = "%s • %s" % [current_world["name"], current_level["title"]]
		var total_b: int = current_level["gaps"].size() if active_subject == "word" else current_level["bridges"].size()
		var cur_col: Color = Color("#7048E8") if is_daily else (Color("#0CA678") if active_subject in ["logic", "math"] else (Color("#E64980") if active_subject == "preschool" else Color("#FF9F1C")))
		for i in range(total_b):
			var dot := Panel.new()
			var col: Color = Color("#2ECC71") if i < bridge_index else (cur_col if i == bridge_index else Color("#DCE4EE"))
			dot.custom_minimum_size = Vector2(28 if i == bridge_index else 20, 8)
			dot.add_theme_stylebox_override("panel", _style_box(col, 99))
			_hud_dots_hbox.add_child(dot)

	_score_pill_lbl.text = "🪙 %d" % SaveManager.coins
	if combo_count >= 2:
		_combo_pill_panel.visible = true
		_combo_pill_lbl.text = "🔥 x%d" % mini(combo_count, 5)
	else:
		_combo_pill_panel.visible = false

	_case_btn.visible = (active_subject == "word")
	_case_btn.text = "aa" if SaveManager.lowercase_mode else "Aa"
	_layout_btn.visible = (active_subject == "word" and SaveManager.mode == "free")
	_layout_btn.text = "ABC" if SaveManager.kb_layout == "abc" else "Q"
	_math_mode_btn.visible = (active_subject == "math")
	_math_mode_btn.text = "KLAVYE" if SaveManager.math_mode == "choices" else "4 ŞIK"
	_speak_hud_btn.visible = (active_subject in ["preschool", "logic"])
	_sync_audio_buttons()


func _sync_audio_buttons() -> void:
	if _home_sound_btn != null:
		_home_sound_btn.text = "SES" if SaveManager.sound_enabled else "YOK"
		_home_sound_btn.modulate = Color.WHITE if SaveManager.sound_enabled else Color(1, 1, 1, 0.55)
	if _game_sound_btn != null:
		_game_sound_btn.text = "SES" if SaveManager.sound_enabled else "YOK"
		_game_sound_btn.modulate = Color.WHITE if SaveManager.sound_enabled else Color(1, 1, 1, 0.55)
	if _home_voice_btn != null:
		_home_voice_btn.text = "SESLİ" if SaveManager.voice_enabled else "SESSİZ"
		_home_voice_btn.modulate = Color.WHITE if SaveManager.voice_enabled else Color(1, 1, 1, 0.55)


func _on_speak_current_question() -> void:
	SoundFX.play_ui_click()
	if active_subject == "logic":
		SoundFX.speak_tr(str(current_logic_puzzle.get("speak_text", current_logic_puzzle.get("question", ""))))
	elif active_subject == "preschool":
		SoundFX.speak_tr(str(current_preschool_puzzle.get("speak_text", current_preschool_puzzle.get("question", ""))))


func _render_input_area() -> void:
	_keyboard_box.visible = false
	_tilebank_box.visible = false
	_math_keypad_box.visible = false
	_math_choices_box.visible = false
	_preschool_box.visible = false
	_logic_box.visible = false

	if active_subject == "logic":
		_build_btn.visible = false
		_clear_btn.visible = false
		_hint_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_logic_box.visible = true
		_render_logic_ui()
	elif active_subject == "word":
		_build_btn.visible = true
		_clear_btn.visible = true
		_hint_btn.size_flags_horizontal = Control.SIZE_FILL
		_hint_btn.custom_minimum_size = Vector2(92, 48)
		if SaveManager.mode == "tiles":
			_tilebank_box.visible = true
			_render_tilebank()
		else:
			_keyboard_box.visible = true
			_render_keyboard()
	elif active_subject == "math":
		if SaveManager.math_mode == "choices":
			_build_btn.visible = false
			_clear_btn.visible = false
			_hint_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_math_choices_box.visible = true
			_render_math_choices()
		else:
			_build_btn.visible = true
			_clear_btn.visible = true
			_hint_btn.size_flags_horizontal = Control.SIZE_FILL
			_hint_btn.custom_minimum_size = Vector2(92, 48)
			_math_keypad_box.visible = true
			_render_math_keypad()
	else:
		_build_btn.visible = false
		_clear_btn.visible = false
		_hint_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_preschool_box.visible = true
		_render_preschool_ui()


func _render_logic_ui() -> void:
	for c in _logic_box.get_children():
		c.queue_free()

	# Elevated LogicLike Visual Puzzle Card
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 18, Color("#20C997"), 3, 2, 0.10))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)

	var qlbl := Label.new()
	qlbl.text = str(current_logic_puzzle.get("question", ""))
	qlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	qlbl.add_theme_font_size_override("font_size", 16 if qlbl.text.length() <= 58 else 14)
	qlbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	cv.add_child(qlbl)

	var vtype: String = str(current_logic_puzzle.get("visual_type", "none"))
	if vtype == "equations":
		var eqs: Array = current_logic_puzzle.get("equations", [])
		var eq_fs: int = 19 if eqs.size() >= 4 else 21
		var eq_vb := VBoxContainer.new()
		eq_vb.add_theme_constant_override("separation", 4)
		for eq_s in eqs:
			var pill := PanelContainer.new()
			pill.add_theme_stylebox_override("panel", _style_box(Color("#F0FAF7"), 10, Color("#C3FAE8"), 0, 1))
			var el := Label.new()
			el.text = str(eq_s)
			el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el.add_theme_font_size_override("font_size", eq_fs)
			el.add_theme_color_override("font_color", Color("#1B3B6F"))
			pill.add_child(el)
			eq_vb.add_child(pill)
		cv.add_child(eq_vb)

	elif vtype == "matrix":
		var cols: int = maxi(2, int(current_logic_puzzle.get("matrix_cols", 2)))
		var cells: Array = current_logic_puzzle.get("matrix_cells", [])
		var cell_sz: int = 50 if cols >= 3 else 64
		var cell_fs: int = 22 if cols >= 3 else 28
		var cc := CenterContainer.new()
		var mg := GridContainer.new()
		mg.columns = cols
		mg.add_theme_constant_override("h_separation", 6)
		mg.add_theme_constant_override("v_separation", 6)
		for cell_val in cells:
			var txt: String = str(cell_val)
			var is_q: bool = (txt == "?")
			var cp := PanelContainer.new()
			cp.custom_minimum_size = Vector2(cell_sz, cell_sz)
			cp.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF") if is_q else Color("#F1F5F9"), 12, Color("#F59F00") if is_q else Color("#CBD5E1"), 2, 2))
			var cl := Label.new()
			cl.text = txt
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cl.add_theme_font_size_override("font_size", cell_fs)
			cl.add_theme_color_override("font_color", Color("#B45309") if is_q else Color("#1B3B6F"))
			cp.add_child(cl)
			mg.add_child(cp)
		cc.add_child(mg)
		cv.add_child(cc)

	elif vtype == "rule_box" or vtype == "riddle":
		var rt: String = str(current_logic_puzzle.get("rule_text", ""))
		if rt != "":
			var rpill := PanelContainer.new()
			var rbg: Color = Color("#F3F0FF") if vtype == "riddle" else Color("#E7F5FF")
			var rbr: Color = Color("#D0BFFF") if vtype == "riddle" else Color("#A5D8FF")
			rpill.add_theme_stylebox_override("panel", _style_box(rbg, 12, rbr, 0, 1))
			var rl := Label.new()
			rl.text = rt
			rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rl.add_theme_font_size_override("font_size", 15 if vtype == "riddle" else 17)
			rl.add_theme_color_override("font_color", Color("#1B3B6F"))
			rpill.add_child(rl)
			cv.add_child(rpill)

	card.add_child(cv)
	_logic_box.add_child(card)

	# 2x2 Answer Choices Grid
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var opts: Array = current_logic_puzzle.get("options", [])
	for i in range(opts.size()):
		var txt: String = str(opts[i])
		var elim: bool = logic_eliminated.has(i)
		var fsize: int = 24 if txt.length() <= 3 else (18 if txt.length() <= 10 else 14)
		var btn := _make_3d_button(txt, Color.WHITE if not elim else Color("#E2E8F0"), Color("#20C997") if not elim else Color("#CBD5E1"), Color("#1B3B6F"), fsize, 15, 62)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = elim
		if elim:
			btn.modulate = Color(1, 1, 1, 0.35)
		btn.pressed.connect(func(): _on_logic_option_tap(i))
		grid.add_child(btn)
	_logic_box.add_child(grid)


func _on_logic_option_tap(idx: int) -> void:
	if is_busy or logic_eliminated.has(idx):
		return
	var ans_idx: int = int(current_logic_puzzle["answer_idx"])
	var m_idx: int = int(current_logic_puzzle["missing_idx"])
	if idx == ans_idx:
		is_busy = true
		var tok: String = str(current_logic_puzzle["answer_bridge_token"])
		slot_letters[m_idx] = tok
		_bridge_world.set_slot_letters(slot_letters, m_idx, true)
		var chip_txt: String = str(current_logic_puzzle.get("win_chip", tok))
		level_words_built.append(chip_txt)
		SaveManager.record_logic_solved()
		var grade: int = int(current_world.get("grade", 1))
		var exp_txt: String = str(current_logic_puzzle.get("explain_text", "Mükemmel!"))
		_award_and_cross(exp_txt, 110 + grade * 14, 10 + grade, "Harika!")
	else:
		logic_eliminated[idx] = true
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("🤔", "Bu değil! Kurala bir daha bak veya İpucu al.", "warn", true)
		_render_logic_ui()


func _render_keyboard() -> void:
	for c in _keyboard_box.get_children():
		c.queue_free()
	_key_buttons.clear()

	var rows: Array = KB_ROWS_Q if SaveManager.kb_layout == "q" else KB_ROWS_ABC
	for row in rows:
		var rbox := HBoxContainer.new()
		rbox.add_theme_constant_override("separation", 4)
		for key_str in row:
			var k: String = str(key_str)
			if k == "BACK":
				var back := _make_3d_button("⌫", Color("#FFE3E3"), Color("#FFA8A8"), Color("#C92A2A"), 22, 10, 56)
				back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				back.size_flags_stretch_ratio = 1.45
				back.pressed.connect(_on_backspace)
				rbox.add_child(back)
			else:
				var is_v: bool = WordDB.is_vowel(k)
				var bg: Color = Color("#FFF0D4") if is_v else Color.WHITE
				var btm: Color = Color("#F5B971") if is_v else Color("#CBD5E1")
				var tc: Color = Color("#A84A00") if is_v else Color("#1F2D3D")
				var disp: String = WordDB.format_letter(k, SaveManager.lowercase_mode)
				var kb := _make_3d_button(disp, bg, btm, tc, 20, 10, 56)
				kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				kb.pressed.connect(func(): _on_letter_input(k))
				rbox.add_child(kb)
				_key_buttons[k] = kb
		_keyboard_box.add_child(rbox)

	var leg := Label.new()
	leg.text = "Turuncu: Ünlü Harfler  •  Beyaz: Ünsüz Harfler"
	leg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leg.add_theme_font_size_override("font_size", 12)
	leg.add_theme_color_override("font_color", Color("#5C6F82"))
	_keyboard_box.add_child(leg)


func _render_tilebank() -> void:
	for c in _tilebank_box.get_children():
		c.queue_free()

	if not current_hint.is_empty():
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 16, Color(0, 0, 0, 0), 0, 0, 0.08))
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		var em := Label.new()
		em.text = str(current_hint.get("emoji", "💡"))
		em.add_theme_font_size_override("font_size", 26)
		var cl := Label.new()
		cl.text = str(current_hint.get("clue", ""))
		cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl.add_theme_font_size_override("font_size", 14)
		cl.add_theme_color_override("font_color", Color("#1F2D3D"))
		hbox.add_child(em)
		hbox.add_child(cl)
		card.add_child(hbox)
		_tilebank_box.add_child(card)

	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	var compact: bool = tile_bank.size() > 7
	var tile_sz: int = 50 if compact else 60
	var tile_font: int = 22 if compact else 26
	var sep: int = 7 if compact else 10
	flow.add_theme_constant_override("h_separation", sep)
	flow.add_theme_constant_override("v_separation", sep)

	for tile in tile_bank:
		var tid: int = int(tile["id"])
		var used: bool = bool(tile["used"])
		var disp: String = WordDB.format_letter(str(tile["letter"]), SaveManager.lowercase_mode)
		var btn := _make_3d_button(disp, Color("#FFE08A"), Color("#BA7216"), Color("#5C2E00"), tile_font, 13, tile_sz)
		btn.custom_minimum_size = Vector2(tile_sz, tile_sz)
		btn.disabled = used
		if used:
			btn.modulate = Color(1, 1, 1, 0.28)
		btn.pressed.connect(func(): _on_tile_tap(tid))
		flow.add_child(btn)

	var back := _make_3d_button("⌫", Color("#FFE3E3"), Color("#FFA8A8"), Color("#C92A2A"), 22, 13, tile_sz)
	back.custom_minimum_size = Vector2(tile_sz, tile_sz)
	back.pressed.connect(_on_backspace)
	flow.add_child(back)
	_tilebank_box.add_child(flow)


func _build_math_expr_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 16, Color("#74C0FC"), 3, 2, 0.08))
	var lbl := Label.new()
	var parts: Array[String] = []
	var tokens: Array = current_math_problem.get("tokens", [])
	for i in range(tokens.size()):
		if i == math_missing_idx:
			parts.append(math_input_str if math_input_str != "" else "?")
		else:
			parts.append(str(tokens[i]))
	lbl.text = "  ".join(parts)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 26 if lbl.text.length() <= 18 else 21)
	lbl.add_theme_color_override("font_color", Color("#0B7285"))
	card.add_child(lbl)
	return card


func _render_math_keypad() -> void:
	for c in _math_keypad_box.get_children():
		c.queue_free()
	_math_keypad_box.add_child(_build_math_expr_card())
	var rows := [["1", "2", "3", "4", "5"], ["6", "7", "8", "9", "0"], ["SIGN", "BACK"]]
	for row in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		for k in row:
			if k == "SIGN":
				var sb := _make_3d_button("± Eksi / Artı", Color("#FFF0D4"), Color("#F5B971"), Color("#A84A00"), 16, 12, 52)
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.pressed.connect(_on_math_toggle_sign)
				hb.add_child(sb)
			elif k == "BACK":
				var bk := _make_3d_button("⌫ Sil", Color("#FFE3E3"), Color("#FFA8A8"), Color("#C92A2A"), 18, 12, 52)
				bk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				bk.pressed.connect(_on_math_backspace)
				hb.add_child(bk)
			else:
				var d: String = str(k)
				var db := _make_3d_button(d, Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 24, 12, 56)
				db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				db.pressed.connect(func(): _on_math_digit(d))
				hb.add_child(db)
		_math_keypad_box.add_child(hb)


func _render_math_choices() -> void:
	for c in _math_choices_box.get_children():
		c.queue_free()
	_math_choices_box.add_child(_build_math_expr_card())
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var choices: Array = current_math_problem.get("choices", [])
	for i in range(choices.size()):
		var val: String = str(choices[i])
		var eliminated: bool = math_eliminated.has(i)
		var btn := _make_3d_button(val, Color("#FFF9DB") if not eliminated else Color("#E2E8F0"), Color("#F59F00") if not eliminated else Color("#CBD5E1"), Color("#1B3B6F"), 28, 18, 78)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = eliminated
		if eliminated:
			btn.modulate = Color(1, 1, 1, 0.35)
		btn.pressed.connect(func(): _on_math_choice_tap(i, val))
		grid.add_child(btn)
	_math_choices_box.add_child(grid)


func _render_preschool_ui() -> void:
	for c in _preschool_box.get_children():
		c.queue_free()

	var qcard := PanelContainer.new()
	qcard.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 18, Color("#FCC2D7"), 3, 2, 0.10))
	var qvb := VBoxContainer.new()
	qvb.add_theme_constant_override("separation", 6)

	var qlbl := Label.new()
	qlbl.text = str(current_preschool_puzzle.get("question", ""))
	qlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	qlbl.add_theme_font_size_override("font_size", 20)
	qlbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	qvb.add_child(qlbl)

	var vp: String = str(current_preschool_puzzle.get("visual_prompt", ""))
	if vp != "":
		var vpl := Label.new()
		vpl.text = vp
		vpl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vpl.add_theme_font_size_override("font_size", 32 if vp.length() <= 6 else 26)
		qvb.add_child(vpl)
	qcard.add_child(qvb)
	_preschool_box.add_child(qcard)

	var layout_type: String = str(current_preschool_puzzle.get("layout", "cards3"))
	var opts: Array = current_preschool_puzzle.get("options", [])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var min_h: int = 152 if layout_type == "compare2" else 134
	for i in range(opts.size()):
		var o: Dictionary = opts[i]
		var elim: bool = preschool_eliminated.has(i)
		var is_hl: bool = (i == preschool_highlight_idx)
		var bg_col: Color = Color("#EBFBEE") if is_hl else (Color("#E2E8F0") if elim else o.get("bg", Color.WHITE))
		var b_col: Color = Color("#2ECC71") if is_hl else (Color("#CBD5E1") if elim else o.get("border", Color("#CBD5E1")))
		var btn := _make_3d_button("", bg_col, b_col, Color("#1F2D3D"), 18, 20, min_h)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = elim
		if elim:
			btn.modulate = Color(1, 1, 1, 0.30)

		var cv := VBoxContainer.new()
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_theme_constant_override("separation", 4)

		var icon_txt: String = str(o.get("icon", ""))
		if current_preschool_puzzle.get("kind", "") in ["compare_more", "compare_less"] and icon_txt.length() >= 4:
			var half: int = int(ceil(float(icon_txt.length()) * 0.5))
			icon_txt = icon_txt.substr(0, half) + "\n" + icon_txt.substr(half)

		var ic := Label.new()
		ic.text = icon_txt
		ic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ic.add_theme_font_size_override("font_size", int(o.get("icon_size", 42)))
		ic.add_theme_color_override("font_color", Color("#1B3B6F"))
		var lb := Label.new()
		lb.text = str(o.get("label", ""))
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.add_theme_font_size_override("font_size", 15)
		lb.add_theme_color_override("font_color", Color("#1F2D3D"))
		cv.add_child(ic)
		cv.add_child(lb)
		btn.add_child(cv)
		btn.pressed.connect(func(): _on_preschool_option_tap(i))
		row.add_child(btn)

	_preschool_box.add_child(row)


# ==================== INPUT HANDLERS ====================
func _find_first_empty_slot() -> int:
	for i in range(gap_count):
		if slot_letters[i] == "":
			return i
	return -1


func _count_empty_slots() -> int:
	var c: int = 0
	for i in range(gap_count):
		if slot_letters[i] == "":
			c += 1
	return c


func _clear_slot_at(slot_idx: int) -> void:
	if locked_slots.has(slot_idx):
		return
	slot_letters[slot_idx] = ""
	var ord_idx: int = player_fill_order.rfind(slot_idx)
	if ord_idx >= 0:
		player_fill_order.remove_at(ord_idx)
	if slot_to_tile_id.has(slot_idx):
		var tid: int = int(slot_to_tile_id[slot_idx])
		slot_to_tile_id.erase(slot_idx)
		for t in tile_bank:
			if int(t["id"]) == tid:
				t["used"] = false
		if SaveManager.mode == "tiles":
			_render_tilebank()


func _on_letter_input(upper_ch: String) -> void:
	if is_busy or active_subject != "word":
		return
	var idx: int = _find_first_empty_slot()
	if idx < 0:
		SoundFX.play_wobble()
		return
	slot_letters[idx] = upper_ch
	player_fill_order.append(idx)
	SoundFX.play_tile_tap(idx)
	_bridge_world.set_slot_letters(slot_letters, idx, true)
	_update_build_button()


func _on_tile_tap(tile_id: int) -> void:
	if is_busy or active_subject != "word":
		return
	var idx: int = _find_first_empty_slot()
	if idx < 0:
		SoundFX.play_wobble()
		return
	for t in tile_bank:
		if int(t["id"]) == tile_id and not bool(t["used"]):
			t["used"] = true
			slot_to_tile_id[idx] = tile_id
			slot_letters[idx] = str(t["letter"])
			player_fill_order.append(idx)
			SoundFX.play_tile_tap(idx)
			_bridge_world.set_slot_letters(slot_letters, idx, true)
			_render_tilebank()
			_update_build_button()
			return


func _on_backspace() -> void:
	if is_busy:
		return
	if active_subject == "math":
		_on_math_backspace()
		return
	if active_subject != "word" or player_fill_order.is_empty():
		return
	var last_idx: int = player_fill_order.pop_back()
	while locked_slots.has(last_idx) and not player_fill_order.is_empty():
		last_idx = player_fill_order.pop_back()
	if locked_slots.has(last_idx):
		return
	_clear_slot_at(last_idx)
	SoundFX.play_delete()
	_bridge_world.set_slot_letters(slot_letters, last_idx, false)
	_update_build_button()


func _on_clear_all() -> void:
	if is_busy:
		return
	if active_subject == "math":
		if math_input_str == "":
			return
		math_input_str = ""
		slot_letters[math_missing_idx] = ""
		SoundFX.play_delete()
		_bridge_world.set_slot_letters(slot_letters, math_missing_idx, false)
		if SaveManager.math_mode == "keypad":
			_render_math_keypad()
		_update_build_button()
		return
	if active_subject != "word":
		return
	var had_any: bool = false
	for i in range(gap_count):
		if not locked_slots.has(i) and slot_letters[i] != "":
			slot_letters[i] = ""
			had_any = true
	if not had_any:
		return
	player_fill_order.clear()
	slot_to_tile_id.clear()
	if SaveManager.mode == "tiles":
		for t in tile_bank:
			t["used"] = false
		_render_tilebank()
	SoundFX.play_delete()
	_bridge_world.set_slot_letters(slot_letters, -1, false)
	_update_build_button()


func _on_math_digit(d: String) -> void:
	if is_busy or active_subject != "math":
		return
	if math_input_str.length() >= 5:
		SoundFX.play_wobble()
		return
	if math_input_str == "0":
		math_input_str = d
	elif math_input_str == "-0":
		math_input_str = "-" + d
	else:
		math_input_str += d
	slot_letters[math_missing_idx] = math_input_str
	SoundFX.play_tile_tap(math_input_str.length())
	_bridge_world.set_slot_letters(slot_letters, math_missing_idx, true)
	_render_math_keypad()
	_update_build_button()


func _on_math_toggle_sign() -> void:
	if is_busy or active_subject != "math":
		return
	math_input_str = math_input_str.substr(1) if math_input_str.begins_with("-") else "-" + math_input_str
	slot_letters[math_missing_idx] = math_input_str
	SoundFX.play_ui_click()
	_bridge_world.set_slot_letters(slot_letters, math_missing_idx, math_input_str != "")
	_render_math_keypad()
	_update_build_button()


func _on_math_backspace() -> void:
	if is_busy or math_input_str == "":
		return
	math_input_str = math_input_str.substr(0, math_input_str.length() - 1)
	slot_letters[math_missing_idx] = math_input_str
	SoundFX.play_delete()
	_bridge_world.set_slot_letters(slot_letters, math_missing_idx, false)
	_render_math_keypad()
	_update_build_button()


func _on_math_choice_tap(idx: int, val: String) -> void:
	if is_busy or math_eliminated.has(idx):
		return
	math_input_str = val
	slot_letters[math_missing_idx] = val
	_bridge_world.set_slot_letters(slot_letters, math_missing_idx, true)
	if val == str(current_math_problem["answer_str"]):
		_complete_math_success()
	else:
		math_eliminated[idx] = true
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("?", "%s değil! Bir daha dene veya İpucu al!" % val, "warn", true)
		_render_math_choices()


func _on_preschool_option_tap(idx: int) -> void:
	if is_busy or preschool_eliminated.has(idx):
		return
	var ans_idx: int = int(current_preschool_puzzle["answer_idx"])
	var m_idx: int = int(current_preschool_puzzle["missing_idx"])
	var opts: Array = current_preschool_puzzle["options"]
	if idx == ans_idx:
		is_busy = true
		var tok: String = str(current_preschool_puzzle["answer_bridge_token"])
		slot_letters[m_idx] = tok
		_bridge_world.set_slot_letters(slot_letters, m_idx, true)
		var chip_txt: String = str(current_preschool_puzzle.get("win_chip", opts[idx].get("label", tok)))
		level_words_built.append(chip_txt)
		SaveManager.record_preschool_solved()
		_award_and_cross(chip_txt, 100, 10, str(opts[idx].get("label", "")))
	else:
		preschool_eliminated[idx] = true
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("💡", "Bir daha bakalım! Başka bir kart seç.", "warn", true)
		_render_preschool_ui()


func _update_build_button() -> void:
	if active_subject == "logic":
		if is_bonus_bridge:
			_count_pill_lbl.text = "2× BONUS • ZEKA"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#92400E"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 99, Color("#F59F00"), 0, 2, 0.14))
		else:
			_count_pill_lbl.text = "MANTIK & ZEKA"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#087F5B"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#E6FCF5"), 99, Color("#20C997"), 0, 1, 0.12))
		return

	if active_subject == "math":
		var valid_num: bool = (math_input_str != "" and math_input_str != "-")
		_build_btn.disabled = not valid_num
		_build_btn.text = "CEVABI KONTROL ET! ✓" if valid_num else "CEVABI YAZ"
		if is_bonus_bridge:
			_count_pill_lbl.text = "2× BONUS • MATEMATİK"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#92400E"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 99, Color("#F59F00"), 0, 2, 0.14))
		else:
			_count_pill_lbl.text = "4 İŞLEM KÖPRÜSÜ"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#0B7285"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#E3FAFC"), 99, Color("#66D9E8"), 0, 1, 0.12))
		return

	if active_subject == "preschool":
		if is_bonus_bridge:
			_count_pill_lbl.text = "2× BONUS OYUN"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#92400E"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 99, Color("#F59F00"), 0, 2, 0.14))
		else:
			_count_pill_lbl.text = "EŞLE & KARŞILAŞTIR"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#A61E4D"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF0F6"), 99, Color("#FCC2D7"), 0, 1, 0.12))
		return

	var rem: int = _count_empty_slots()
	if rem <= 0:
		_build_btn.disabled = false
		_build_btn.text = "KÖPRÜYÜ KUR! ✓"
		_count_pill_lbl.text = "%d HARF TAMAM!" % gap_count
		_count_pill_lbl.add_theme_color_override("font_color", Color("#1E8449"))
		_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#EBFBEE"), 99, Color("#40C057"), 0, 2, 0.14))
	else:
		_build_btn.disabled = true
		var editable_total: int = gap_count - locked_slots.size()
		_build_btn.text = "%d HARF YAZ" % rem if rem == editable_total else "%d KUTU KALDI" % rem
		if is_bonus_bridge:
			_count_pill_lbl.text = "2× BONUS • %d HARF" % gap_count
			_count_pill_lbl.add_theme_color_override("font_color", Color("#92400E"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 99, Color("#F59F00"), 0, 2, 0.14))
		else:
			_count_pill_lbl.text = "%d KUTU = %d HARF" % [gap_count, gap_count]
			_count_pill_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.94), 99, Color(0, 0, 0, 0), 0, 0, 0.14))


func _on_submit_bridge() -> void:
	if is_busy:
		return
	if active_subject == "math":
		if math_input_str == "" or math_input_str == "-":
			return
		if math_input_str == str(current_math_problem["answer_str"]):
			_complete_math_success()
		else:
			combo_count = 0
			_render_hud()
			SoundFX.play_wobble()
			_bridge_world.trigger_wobble()
			_show_banner("?", "%s değil! Tekrar hesapla veya İpucu al." % math_input_str, "warn", true)
		return

	if active_subject != "word" or _count_empty_slots() > 0:
		return
	var word: String = WordDB.to_tr_upper("".join(slot_letters))
	if not WordDB.matches_locked(word, locked_slots):
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("!", "Altın kilitli harfleri korumalısın!", "warn", true)
		return
	if used_words_session.has(word):
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("!", "\"%s\" kelimesini az önce kullandın! Başka %d harfli kelime dene." % [word, gap_count], "warn", true)
		return
	if not WordDB.is_valid_word(word, gap_count):
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("?", "\"%s\" sözlüğümde yok. Başka kelime dene veya İpucu al!" % word, "warn", true)
		return

	is_busy = true
	used_words_session[word] = true
	level_words_built.append(word)
	SaveManager.record_word(word)
	var rare_count: int = WordDB.count_rare_letters(word)
	_award_and_cross(word, gap_count * 20 + rare_count * 15, gap_count * 2 + rare_count, WordDB.to_tr_lower(word))


func _complete_math_success() -> void:
	is_busy = true
	var solved: String = str(current_math_problem["solved_expr"])
	level_words_built.append(solved)
	SaveManager.record_math_solved()
	var grade: int = int(current_world.get("grade", 1))
	_award_and_cross(solved, 80 + grade * 12, 8 + grade, str(current_math_problem["answer_str"]))


func _award_and_cross(label_txt: String, base_pts: int, base_coins: int, speak_word: String) -> void:
	combo_count += 1
	var bonus_mult: int = 2 if is_bonus_bridge else 1
	var combo_mult: int = mini(combo_count, 5)
	var pts: int = base_pts * bonus_mult * combo_mult
	var gained_coins: int = base_coins * bonus_mult + (2 if combo_count >= 2 else 0)
	session_score += pts
	session_coins += gained_coins
	SaveManager.add_score_and_coins(pts, gained_coins, combo_count)
	_render_hud()

	var praise: String = PRAISE_WORDS[randi() % PRAISE_WORDS.size()]
	var extra_tag: String = ""
	if is_bonus_bridge:
		extra_tag += " • 2× BONUS!"
	if combo_count >= 2:
		extra_tag += " • x%d KOMBO!" % combo_mult
		SoundFX.play_combo(combo_count)
	else:
		SoundFX.play_bridge_success()
	if is_bonus_bridge:
		SoundFX.play_bonus_coin()

	_show_banner("★", "%s (+%d puan, +%d 🪙)%s" % [label_txt, pts, gained_coins, extra_tag], "success", false)
	SoundFX.speak_tr("%s! %s" % [speak_word, praise])

	_bridge_world.trigger_crossing(
		func(step_idx: int): SoundFX.play_footstep(step_idx),
		func(): _on_bridge_crossed(),
		combo_count >= 2
	)


func _on_bridge_crossed() -> void:
	if is_endless:
		endless_streak += 1
		SaveManager.record_endless_best_for(active_subject, endless_streak)
		await get_tree().create_timer(0.42).timeout
		_bridge_world.trigger_pan_next(func(): _setup_current_bridge())
		return

	var total_b: int = current_level["gaps"].size() if active_subject == "word" else current_level["bridges"].size()
	if bridge_index < total_b - 1:
		bridge_index += 1
		await get_tree().create_timer(0.45).timeout
		_bridge_world.trigger_pan_next(func(): _setup_current_bridge())
	else:
		_bridge_world.trigger_celebration()
		SoundFX.play_level_win()
		var stars: int = 3 if hints_used_in_level <= 1 else (2 if hints_used_in_level <= 3 else 1)
		if is_daily:
			var already_done: bool = false
			if active_subject == "logic":
				already_done = SaveManager.is_daily_logic_done_today()
				SaveManager.mark_daily_logic_completed()
			elif active_subject == "math":
				already_done = SaveManager.is_daily_math_done_today()
				SaveManager.mark_daily_math_completed()
			else:
				already_done = SaveManager.is_daily_done_today()
				SaveManager.mark_daily_completed()
			if not already_done:
				session_score += 200
				session_coins += 50
		else:
			SaveManager.record_level_stars(int(current_level["id"]), stars)
		await get_tree().create_timer(0.95).timeout
		_open_win_modal(stars)


func _on_hint() -> void:
	if is_busy:
		return
	SoundFX.play_hint()

	if active_subject == "logic":
		hints_used_in_level += 1
		if not logic_hint_shown:
			logic_hint_shown = true
			var ht: String = str(current_logic_puzzle.get("hint_text", ""))
			_show_banner("💡", ht, "info", false)
			SoundFX.speak_tr(ht)
			return
		var opts: Array = current_logic_puzzle.get("options", [])
		var ans_idx: int = int(current_logic_puzzle["answer_idx"])
		var removed: int = 0
		for i in range(opts.size()):
			if i != ans_idx and not logic_eliminated.has(i):
				logic_eliminated[i] = true
				removed += 1
				if removed >= 2:
					break
		_render_logic_ui()
		_show_banner("💡", "İki yanlış şık elendi!", "info", true)
		return

	if active_subject == "math":
		hints_used_in_level += 1
		if not math_hint_shown:
			math_hint_shown = true
			var step_txt: String = str(current_math_problem.get("hint_step", ""))
			_show_banner("💡", step_txt, "info", false)
			SoundFX.speak_tr(step_txt)
			return
		if SaveManager.math_mode == "choices":
			var choices: Array = current_math_problem.get("choices", [])
			var ans_str: String = str(current_math_problem["answer_str"])
			var removed: int = 0
			for i in range(choices.size()):
				if str(choices[i]) != ans_str and not math_eliminated.has(i):
					math_eliminated[i] = true
					removed += 1
					if removed >= 2:
						break
			_render_math_choices()
			_show_banner("💡", "İki yanlış şık elendi!", "info", true)
		else:
			math_input_str = str(current_math_problem["answer_str"])
			slot_letters[math_missing_idx] = math_input_str
			_bridge_world.set_slot_letters(slot_letters, math_missing_idx, true)
			_render_math_keypad()
			_update_build_button()
			_show_banner("💡", "Doğru cevap: %s" % math_input_str, "info", false)
		return

	if active_subject == "preschool":
		hints_used_in_level += 1
		var ans_idx: int = int(current_preschool_puzzle["answer_idx"])
		var opts: Array = current_preschool_puzzle["options"]
		if preschool_hint_stage == 0:
			preschool_hint_stage = 1
			var ht: String = str(current_preschool_puzzle.get("hint_text", ""))
			_show_banner("💡", ht, "info", false)
			SoundFX.speak_tr(ht)
			return
		if opts.size() == 3:
			var dimmed_one: bool = false
			for i in range(opts.size()):
				if i != ans_idx and not preschool_eliminated.has(i):
					preschool_eliminated[i] = true
					dimmed_one = true
					break
			if not dimmed_one:
				preschool_highlight_idx = ans_idx
		else:
			preschool_highlight_idx = ans_idx
		_render_preschool_ui()
		return

	# Word mode hint
	if current_hint.is_empty():
		current_hint = WordDB.find_matching_hint(gap_count, locked_slots, used_words_session)
		hints_used_in_level += 1
		var clue: String = str(current_hint.get("clue", ""))
		_show_banner(str(current_hint.get("emoji", "💡")), "%s (%d harf)" % [clue, gap_count], "info", false)
		SoundFX.speak_tr(clue)
		return

	var target: String = str(current_hint.get("word", ""))
	if target.length() != gap_count:
		return
	var fill_idx: int = -1
	for i in range(gap_count):
		if not locked_slots.has(i) and slot_letters[i] != target.substr(i, 1):
			fill_idx = i
			break
	if fill_idx < 0:
		return
	hints_used_in_level += 1
	var needed_ch: String = target.substr(fill_idx, 1)
	if SaveManager.mode == "tiles":
		if slot_letters[fill_idx] != "":
			_clear_slot_at(fill_idx)
		var picked_tile: Dictionary = {}
		for t in tile_bank:
			if not bool(t["used"]) and str(t["letter"]) == needed_ch:
				picked_tile = t
				break
		if picked_tile.is_empty():
			for j in range(fill_idx + 1, gap_count):
				if not locked_slots.has(j) and slot_letters[j] == needed_ch and slot_to_tile_id.has(j):
					var steal_tid: int = int(slot_to_tile_id[j])
					_clear_slot_at(j)
					for t in tile_bank:
						if int(t["id"]) == steal_tid:
							picked_tile = t
							break
					break
		if not picked_tile.is_empty():
			picked_tile["used"] = true
			slot_to_tile_id[fill_idx] = int(picked_tile["id"])
			slot_letters[fill_idx] = needed_ch
			player_fill_order.append(fill_idx)
		else:
			slot_letters[fill_idx] = needed_ch
			player_fill_order.append(fill_idx)
		_render_tilebank()
	else:
		slot_letters[fill_idx] = needed_ch
		var ord_idx: int = player_fill_order.rfind(fill_idx)
		if ord_idx >= 0:
			player_fill_order.remove_at(ord_idx)
		player_fill_order.append(fill_idx)

	_bridge_world.set_slot_letters(slot_letters, fill_idx, true)
	_update_build_button()
	_show_banner(str(current_hint.get("emoji", "💡")), str(current_hint.get("clue", "")), "info", false)


func _show_banner(emoji: String, text: String, variant: String, auto_hide: bool) -> void:
	_banner_emoji_lbl.text = emoji
	_banner_text_lbl.text = text
	var bg: Color = Color("#EBFBEE") if variant == "success" else (Color("#FFF9DB") if variant == "warn" else Color("#FFFDF5"))
	var br: Color = Color("#40C057") if variant == "success" else (Color("#FFA94D") if variant == "warn" else Color("#FFD43B"))
	_banner_panel.add_theme_stylebox_override("panel", _style_box(bg, 16, br, 0, 2, 0.14))
	_banner_panel.visible = true
	banner_timer = 3.2 if auto_hide else 0.0


func _hide_banner() -> void:
	banner_timer = 0.0
	_banner_panel.visible = false


# ==================== SETTINGS TOGGLES ====================
func _set_subject(subj: String) -> void:
	SoundFX.play_ui_click()
	SaveManager.selected_subject = subj
	SaveManager.save_data()
	_render_home()


func _on_submode_a() -> void:
	SoundFX.play_ui_click()
	if SaveManager.selected_subject == "math":
		SaveManager.math_mode = "keypad"
	else:
		SaveManager.mode = "free"
	SaveManager.save_data()
	_render_home()


func _on_submode_b() -> void:
	SoundFX.play_ui_click()
	if SaveManager.selected_subject == "math":
		SaveManager.math_mode = "choices"
	else:
		SaveManager.mode = "tiles"
	SaveManager.save_data()
	_render_home()


func _set_school_tier(tier_id: String) -> void:
	SoundFX.play_ui_click()
	SaveManager.selected_tier = tier_id
	SaveManager.save_data()
	_render_home()


func _on_toggle_sound() -> void:
	SaveManager.sound_enabled = not SaveManager.sound_enabled
	SaveManager.save_data()
	_sync_audio_buttons()
	if SaveManager.sound_enabled:
		SoundFX.play_ui_click()


func _on_toggle_voice() -> void:
	SaveManager.voice_enabled = not SaveManager.voice_enabled
	SaveManager.save_data()
	_sync_audio_buttons()
	SoundFX.play_ui_click()
	if SaveManager.voice_enabled:
		SoundFX.speak_tr("Sesli okuma açık!")


func _on_toggle_case() -> void:
	SoundFX.play_ui_click()
	SaveManager.lowercase_mode = not SaveManager.lowercase_mode
	SaveManager.save_data()
	_bridge_world.set_lowercase_mode(SaveManager.lowercase_mode)
	_render_hud()
	_render_input_area()


func _on_toggle_layout() -> void:
	SoundFX.play_ui_click()
	SaveManager.kb_layout = "q" if SaveManager.kb_layout == "abc" else "abc"
	SaveManager.save_data()
	_render_hud()
	_render_keyboard()


func _on_toggle_math_mode() -> void:
	if is_busy:
		return
	SoundFX.play_ui_click()
	SaveManager.math_mode = "choices" if SaveManager.math_mode == "keypad" else "keypad"
	SaveManager.save_data()
	_render_hud()
	_render_input_area()
	_update_build_button()


# ==================== MODALS ====================
func _make_modal_overlay() -> Control:
	var ov := Control.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.visible = false
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.09, 0.16, 0.58)
	ov.add_child(dim)
	add_child(ov)
	return ov


func _get_next_id_for_active() -> int:
	if active_subject == "logic":
		return LogicData.get_next_level_id(int(current_level["id"]))
	elif active_subject == "math":
		return MathGenerator.get_next_level_id(int(current_level["id"]))
	elif active_subject == "preschool":
		return PreschoolData.get_next_level_id(int(current_level["id"]))
	return LevelData.get_next_level_id(int(current_level["id"]))


func _build_win_modal() -> void:
	_modal_win = _make_modal_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_win.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(440, 0)
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 26, Color("#DCE6F0"), 4, 0, 0.25))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	_win_title_lbl = Label.new()
	_win_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_title_lbl.add_theme_font_size_override("font_size", 26)
	_win_title_lbl.add_theme_color_override("font_color", Color("#1B3B6F"))
	vb.add_child(_win_title_lbl)

	_win_sub_lbl = Label.new()
	_win_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_sub_lbl.add_theme_font_size_override("font_size", 14)
	_win_sub_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	vb.add_child(_win_sub_lbl)

	_win_stars_lbl = Label.new()
	_win_stars_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_stars_lbl.add_theme_font_size_override("font_size", 44)
	_win_stars_lbl.add_theme_color_override("font_color", Color("#F59F00"))
	vb.add_child(_win_stars_lbl)

	_win_reward_lbl = Label.new()
	_win_reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_reward_lbl.add_theme_font_size_override("font_size", 15)
	_win_reward_lbl.add_theme_color_override("font_color", Color("#B45309"))
	vb.add_child(_win_reward_lbl)

	var words_box := PanelContainer.new()
	words_box.add_theme_stylebox_override("panel", _style_box(Color("#F4F8FC"), 16))
	var wb_vb := VBoxContainer.new()
	wb_vb.add_theme_constant_override("separation", 8)
	_win_list_title_lbl = Label.new()
	_win_list_title_lbl.text = "Kurduğun Kelimeler:"
	_win_list_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_list_title_lbl.add_theme_font_size_override("font_size", 13)
	_win_list_title_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	_win_words_flow = HFlowContainer.new()
	_win_words_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	_win_words_flow.add_theme_constant_override("h_separation", 8)
	_win_words_flow.add_theme_constant_override("v_separation", 8)
	wb_vb.add_child(_win_list_title_lbl)
	wb_vb.add_child(_win_words_flow)
	words_box.add_child(wb_vb)
	vb.add_child(words_box)

	_win_next_btn = _make_3d_button("SONRAKİ BÖLÜM →", Color("#0CA678"), Color("#087F5B"), Color.WHITE, 18, 16, 54)
	_win_next_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_win.visible = false
		var nid: int = _get_next_id_for_active()
		if nid > 0:
			_start_level(nid, active_subject)
		else:
			_show_screen("home")
	)
	vb.add_child(_win_next_btn)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var rep := _make_3d_button("Tekrar Oyna", Color.WHITE, Color("#CBD5E1"), Color("#334155"), 15, 14, 46)
	rep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rep.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_win.visible = false
		if is_daily:
			_start_daily(active_subject)
		else:
			_start_level(int(current_level["id"]), active_subject)
	)
	var home := _make_3d_button("Ana Menü", Color.WHITE, Color("#CBD5E1"), Color("#334155"), 15, 14, 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_win.visible = false
		_show_screen("home")
	)
	row.add_child(rep)
	row.add_child(home)
	vb.add_child(row)


func _open_win_modal(stars: int) -> void:
	_win_title_lbl.text = "Günlük Egzersiz Tamam!" if is_daily else "%s Tamam!" % current_level["title"]
	_win_sub_lbl.text = "%s köprülerini başarıyla geçtin!" % current_world["name"]
	_win_stars_lbl.text = ("★".repeat(stars)) + ("☆".repeat(3 - stars))
	_win_reward_lbl.text = "+%d Puan  •  +%d 🪙 Altın" % [session_score, session_coins]
	_win_list_title_lbl.text = "Çözdüğün Bulmacalar:" if active_subject == "logic" else ("Çözdüğün İşlemler:" if active_subject == "math" else ("Başardığın Görevler:" if active_subject == "preschool" else "Kurduğun Kelimeler:"))
	for c in _win_words_flow.get_children():
		c.queue_free()
	var chip_bg: Color = Color("#12B886") if active_subject == "logic" else (Color("#3BC9DB") if active_subject == "math" else (Color("#F783AC") if active_subject == "preschool" else Color("#F7BE60")))
	var chip_btm: Color = Color("#087F5B") if active_subject == "logic" else (Color("#0B7285") if active_subject == "math" else (Color("#A61E4D") if active_subject == "preschool" else Color("#B06A1E")))
	for w in level_words_built:
		var disp: String = WordDB.format_letter(w, SaveManager.lowercase_mode) if active_subject == "word" else w
		var chip := _make_3d_button(disp, chip_bg, chip_btm, Color.WHITE, 14, 99, 34)
		if active_subject == "word":
			chip.pressed.connect(func(): SoundFX.speak_tr(WordDB.to_tr_lower(w)))
		_win_words_flow.add_child(chip)
	_win_next_btn.visible = (not is_daily) and (_get_next_id_for_active() > 0)
	_modal_win.visible = true


func _build_wordbook_modal() -> void:
	_modal_wordbook = _make_modal_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_wordbook.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 580)
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 26, Color("#DCE6F0"), 4, 0, 0.25))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hd := HBoxContainer.new()
	var t := Label.new()
	t.text = "📊 Profil & Kelime Defterim"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", Color("#1F2D3D"))
	var cl := _make_3d_button("✕", Color("#EDF2F7"), Color("#CBD5E1"), Color("#475569"), 16, 10, 38)
	cl.custom_minimum_size = Vector2(40, 38)
	cl.pressed.connect(func(): _modal_wordbook.visible = false)
	hd.add_child(t)
	hd.add_child(cl)
	vb.add_child(hd)

	_wb_summary_lbl = Label.new()
	_wb_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wb_summary_lbl.add_theme_font_size_override("font_size", 13)
	_wb_summary_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	vb.add_child(_wb_summary_lbl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)

	_wb_content_vbox = VBoxContainer.new()
	_wb_content_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wb_content_vbox.add_theme_constant_override("separation", 10)
	sc.add_child(_wb_content_vbox)


func _open_wordbook() -> void:
	for c in _wb_content_vbox.get_children():
		c.queue_free()

	var rank: Dictionary = SaveManager.get_brain_rank()
	var rank_card := PanelContainer.new()
	rank_card.add_theme_stylebox_override("panel", _style_box(Color("#E6FCF5"), 16, Color("#20C997"), 2, 2))
	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 4)
	var rt := Label.new()
	rt.text = "%s  %s  (%d XP)" % [rank["emoji"], rank["title"], int(rank["xp"])]
	rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rt.add_theme_font_size_override("font_size", 18)
	rt.add_theme_color_override("font_color", Color("#087F5B"))
	var rs := Label.new()
	rs.text = "En İyi Kombo: x%d  •  Günlük Seri: %d  •  Toplam Puan: %d" % [maxi(1, SaveManager.best_combo), SaveManager.daily_streak, SaveManager.total_score]
	rs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rs.add_theme_font_size_override("font_size", 12)
	rs.add_theme_color_override("font_color", Color("#1F2D3D"))
	rvb.add_child(rt)
	rvb.add_child(rs)
	rank_card.add_child(rvb)
	_wb_content_vbox.add_child(rank_card)

	var stats_grid := GridContainer.new()
	stats_grid.columns = 2
	stats_grid.add_theme_constant_override("h_separation", 8)
	stats_grid.add_theme_constant_override("v_separation", 8)
	for st_item in [
		{"t": "🧠 Mantık", "v": "%d bulmaca" % SaveManager.logic_solved_count, "bg": "#E6FCF5", "fg": "#087F5B"},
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
		sl2.add_theme_font_size_override("font_size", 15)
		sl2.add_theme_color_override("font_color", Color("#1F2D3D"))
		svb.add_child(sl1)
		svb.add_child(sl2)
		sp.add_child(svb)
		stats_grid.add_child(sp)
	_wb_content_vbox.add_child(stats_grid)

	var words: Array[String] = SaveManager.discovered_words
	_wb_summary_lbl.text = "Tüm ZekaKöprü ilerlemen ve keşfettiğin kelimeler burada saklanır!"
	if not words.is_empty():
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
			_wb_content_vbox.add_child(gt)
			var flow := HFlowContainer.new()
			flow.add_theme_constant_override("h_separation", 8)
			flow.add_theme_constant_override("v_separation", 8)
			for w in grp:
				var chip := _make_3d_button(w, Color("#F7BE60"), Color("#B06A1E"), Color.WHITE, 14, 99, 34)
				chip.pressed.connect(func():
					SoundFX.play_ui_click()
					SoundFX.speak_tr(WordDB.to_tr_lower(w))
				)
				flow.add_child(chip)
			_wb_content_vbox.add_child(flow)

	_modal_wordbook.visible = true


func _build_chars_modal() -> void:
	_modal_chars = _make_modal_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_chars.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 0)
	card.add_theme_stylebox_override("panel", _style_box(Color.WHITE, 26, Color("#DCE6F0"), 4, 0, 0.25))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hd := HBoxContainer.new()
	var t := Label.new()
	t.text = "3D Karakterini Seç (%d)" % LevelData.CHARACTERS.size()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_font_size_override("font_size", 21)
	t.add_theme_color_override("font_color", Color("#1F2D3D"))
	var cl := _make_3d_button("✕", Color("#EDF2F7"), Color("#CBD5E1"), Color("#475569"), 16, 10, 38)
	cl.custom_minimum_size = Vector2(40, 38)
	cl.pressed.connect(func(): _modal_chars.visible = false)
	hd.add_child(t)
	hd.add_child(cl)
	vb.add_child(hd)

	var desc := Label.new()
	desc.text = "4 akademiden topladığın yıldızlarla yeni 3D arkadaşlarını aç!"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", Color("#5C6F82"))
	vb.add_child(desc)

	var chars_scroll := ScrollContainer.new()
	chars_scroll.custom_minimum_size = Vector2(436, 560)
	chars_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(chars_scroll)

	_chars_grid = GridContainer.new()
	_chars_grid.columns = 2
	_chars_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chars_grid.add_theme_constant_override("h_separation", 10)
	_chars_grid.add_theme_constant_override("v_separation", 10)
	chars_scroll.add_child(_chars_grid)


func _open_chars_modal() -> void:
	for c in _chars_grid.get_children():
		c.queue_free()
	var total_stars: int = SaveManager.get_total_stars()
	for ch in LevelData.CHARACTERS:
		var cid: String = str(ch["id"])
		var req: int = int(ch["stars_required"])
		var unlocked: bool = total_stars >= req
		var selected: bool = SaveManager.selected_char == cid
		var bg: Color = Color("#EBFBEE") if selected else (Color.WHITE if unlocked else Color("#F1F5F9"))
		var bcol: Color = Color("#2ECC71") if selected else Color("#CBD5E1")
		var status: String = "✓ Seçili" if selected else ("Seç" if unlocked else "Kilitli (%d ★)" % req)
		var btn := _make_3d_button("%s %s\n%s\n%s" % [ch["emoji"], ch["name"], ch["desc"], status], bg, bcol, Color("#1F2D3D"), 13, 16, 122)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = not unlocked
		if unlocked:
			btn.pressed.connect(func():
				SoundFX.play_hint()
				SaveManager.selected_char = cid
				SaveManager.save_data()
				_bridge_world.set_character(cid)
				_render_home()
				_open_chars_modal()
			)
		_chars_grid.add_child(btn)
	_modal_chars.visible = true
