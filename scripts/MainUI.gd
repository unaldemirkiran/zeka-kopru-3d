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
	{"id": "preschool", "icon": "🧸", "name": "Okul Öncesi", "desc": "4–6 Yaş • Renk, Şekil & Sayı", "max_stars": 60, "color": "#FF5D8F", "dark": "#C2255C", "tint": "#FFF0F6", "sky_top": "#FF6B9D", "sky_hor": "#FFE3EC", "bg": "#FFF6F9", "grass": "#69DB7C"},
	{"id": "logic", "icon": "🧠", "name": "Mantık & Zeka", "desc": "3D Küp, Sudoku & Bilmece", "max_stars": 180, "color": "#12B886", "dark": "#087F5B", "tint": "#E6FCF5", "sky_top": "#12B886", "sky_hor": "#C3FAE8", "bg": "#EDF9F6", "grass": "#51CF66"},
	{"id": "math", "icon": "🔢", "name": "Matematik", "desc": "4 İşlem & Hızlı Hesap", "max_stars": 180, "color": "#228BE6", "dark": "#1864AB", "tint": "#E7F5FF", "sky_top": "#228BE6", "sky_hor": "#D0EBFF", "bg": "#EFF7FF", "grass": "#63E6BE"},
	{"id": "word", "icon": "📝", "name": "Türkçe Kelime", "desc": "44.500+ Kelime Köprüsü", "max_stars": 180, "color": "#FF922B", "dark": "#D9480F", "tint": "#FFF4E6", "sky_top": "#FF922B", "sky_hor": "#FFE8CC", "bg": "#FFF9F0", "grass": "#8CE99A"}
]

const HERO_GREETINGS: Array[String] = [
	"Merhaba! Bugün hangi maceraya çıkalım? ✨",
	"Harikasın! Haydi yeni yıldızlar toplayalım! ⭐",
	"Seninle köprü kurmak çok eğlenceli! 🌉",
	"Dokunduğun için teşekkürler! Hazır mısın? 🎉",
	"Bugün süper zekice bir gün olacak! 🧠",
	"Birlikte her bulmacayı çözebiliriz! 💪"
]

const HERO_GREETINGS_SPOKEN: Array[String] = [
	"Merhaba! Bugün hangi maceraya çıkalım?",
	"Harikasın! Haydi yeni yıldızlar toplayalım!",
	"Seninle köprü kurmak çok eğlenceli!",
	"Hazır mısın? Haydi başlayalım!",
	"Bugün süper zekice bir gün olacak!",
	"Birlikte her bulmacayı çözebiliriz!"
]

# Subject & Session State
var active_subject: String = "logic"   # "logic" | "math" | "word" | "preschool"
var is_endless: bool = false
var is_daily: bool = false
var is_blitz: bool = false
var is_adaptive: bool = false
var is_spatial_session: bool = false
var is_bonus_bridge: bool = false
var current_world: Dictionary = {}
var current_level: Dictionary = {}
var _adaptive_skill_meta: Dictionary = {}
var bridge_index: int = 0
var gap_count: int = 2
var slot_letters: Array[String] = []
var locked_slots: Dictionary = {}
var player_fill_order: Array[int] = []
var slot_to_tile_id: Dictionary = {}
var used_words_session: Dictionary = {}
var level_words_built: Array[String] = []
var hints_used_in_level: int = 0
var mistakes_in_level: int = 0
var current_hint: Dictionary = {}
var tile_bank: Array[Dictionary] = []
var is_busy: bool = false
var endless_streak: int = 0
var blitz_time_left: float = 60.0
var blitz_solved: int = 0
var blitz_last_sec: int = 60
var combo_count: int = 0
var session_score: int = 0
var session_coins: int = 0
var banner_timer: float = 0.0
var _toast_timer: float = 0.0
var _drag_active: bool = false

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
var _safe_pad_left: int = 14
var _safe_pad_right: int = 14
var _is_landscape: bool = false
var _home_margin: MarginContainer
var _game_hud_sb: StyleBoxFlat
var _game_dock_sb: StyleBoxFlat
var _home_screen: Control
var _game_screen: Control
var _home_page: String = "hub" # "hub" | "academy"
var _home_bg_rect: ColorRect
var _home_top_sky: ColorRect
var _home_back_btn: Button
var _home_profile_btn: Button
var _home_stars_pill: PanelContainer
var _home_stars_lbl: Label
var _home_coins_btn: Button
var _home_rotate_btn: Button
var _home_bgm_btn: Button
var _home_voice_btn: Button
var _home_sound_btn: Button

var _hub_view: BoxContainer
var _hub_hero_frame: PanelContainer
var _hub_right_vbox: VBoxContainer
var _game_body_box: BoxContainer
var _game_play_panel: VBoxContainer
var _game_dock_panel: PanelContainer
var _rotate_game_btn: Button
var _hero_vp: SubViewport
var _home_hero_3d: HomeHero3D
var _hero_speech_pill: PanelContainer
var _hero_speech_lbl: Label
var _hero_greet_idx: int = 0
var _academy_grid: GridContainer
var _hub_grid_sig: String = ""
var _home_tw: Tween

var _academy_scroll: ScrollContainer
var _scroll_tw: Tween
var _last_back_ticks_ms: int = 0
var _academy_body: VBoxContainer
var _acad_banner_card: PanelContainer
var _acad_icon_lbl: Label
var _acad_title_lbl: Label
var _acad_sub_lbl: Label
var _acad_progress_bar: ProgressBar
var _acad_stars_lbl: Label
var _acad_persona_pill: PanelContainer
var _acad_persona_lbl: Label
var _mode_panel: PanelContainer
var _tab_mode_a_btn: Button
var _tab_mode_b_btn: Button
var _mode_hint_lbl: Label
var _quick_play_btn: Button
var _modes_row: HBoxContainer
var _endless_btn: Button
var _endless_best_lbl: Label
var _daily_btn: Button
var _daily_title_lbl: Label
var _daily_sub_lbl: Label
var _special_row: HBoxContainer
var _spatial_btn: Button
var _spatial_title_lbl: Label
var _blitz_btn: Button
var _blitz_best_lbl: Label
var _sec_title_lbl: Label
var _sec_sub_lbl: Label
var _tier_panel: PanelContainer
var _tier_btns: Dictionary = {}
var _worlds_vbox: VBoxContainer
var _world_group_cache: Dictionary = {}
var _cached_stars_version: Dictionary = {}
var _stars_revision: int = 0
var _onboarding_ui: OnboardingUI
var _wb_btn: Button
var _ach_nav_btn: Button
var _blitz_timer_lbl: Label
var _extra_modals: ExtraModals
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _celebration_fx: CelebrationFX
var _win_share_btn: Button
var _ui_pulse_time: float = 0.0
var _last_wrong_choice_idx: int = -1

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
var _score_pill_panel: PanelContainer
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
var _win_card: PanelContainer
var _win_title_lbl: Label
var _win_sub_lbl: Label
var _win_star_panels: Array[PanelContainer] = []
var _win_star_lbls: Array[Label] = []
var _win_balloon_hint_lbl: Label
var _win_reward_lbl: Label
var _win_list_title_lbl: Label
var _win_words_flow: HFlowContainer
var _win_next_btn: Button

var _modal_chars: Control
var _chars_grid: GridContainer


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)
	_setup_theme()
	_compute_safe_area()
	_build_home_screen()
	_build_game_screen()
	_build_win_modal()
	_build_chars_modal()
	get_viewport().size_changed.connect(_on_viewport_resized)
	_apply_orientation_layout()
	_extra_modals = ExtraModals.new()
	_extra_modals.setup(_font_bold)
	add_child(_extra_modals)
	_extra_modals.cosmetics_changed.connect(_on_cosmetics_changed)
	_extra_modals.profile_changed.connect(_on_profile_changed)
	_extra_modals.adaptive_training_requested.connect(_on_adaptive_training_requested)
	_extra_modals.achievements_unlocked.connect(_show_achievement_toast_list)
	_extra_modals.new_profile_wizard_requested.connect(func():
		_home_screen.visible = false
		_onboarding_ui.open_wizard(true, true, false)
		_sync_3d_viewports()
	)
	_extra_modals.edit_preferences_requested.connect(func():
		_home_screen.visible = false
		_onboarding_ui.open_wizard(true, false, true)
		_sync_3d_viewports()
	)
	_onboarding_ui = OnboardingUI.new()
	_onboarding_ui.setup(_font_bold, _safe_pad_top, _safe_pad_bottom)
	_onboarding_ui.onboarding_finished.connect(_on_onboarding_finished)
	_onboarding_ui.onboarding_cancelled.connect(_on_onboarding_cancelled)
	add_child(_onboarding_ui)
	_build_achievement_toast()
	_celebration_fx = CelebrationFX.new()
	_celebration_fx.setup(_font_bold)
	_celebration_fx.balloon_popped.connect(_on_celebration_balloon_popped)
	add_child(_celebration_fx)
	_sync_world_cosmetics()
	if not SaveManager.onboarding_completed:
		_home_screen.visible = false
		_game_screen.visible = false
		_onboarding_ui.open_wizard(false, false, false)
		_sync_3d_viewports()
	else:
		var prof: Dictionary = SaveManager.get_active_profile()
		var pref_subj: String = str(prof.get("preferred_subject", ""))
		if pref_subj in ["preschool", "logic", "math", "word"]:
			SaveManager.selected_subject = pref_subj
			_home_page = "academy"
		else:
			_home_page = "hub"
		_show_screen("home")
	if get_viewport() != null:
		get_viewport().size_changed.connect(_on_safe_area_changed)
	call_deferred("_on_safe_area_changed")
	get_tree().create_timer(0.4).timeout.connect(_on_safe_area_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_back_navigation()


func _handle_back_navigation() -> void:
	var now_ms: int = Time.get_ticks_msec()
	if _last_back_ticks_ms > 0 and now_ms - _last_back_ticks_ms < 160:
		return
	_last_back_ticks_ms = now_ms
	if _onboarding_ui != null and _onboarding_ui.visible:
		if not _onboarding_ui.handle_back_pressed():
			get_tree().quit()
	elif _extra_modals != null and _extra_modals.is_any_open():
		_extra_modals.close_all()
		SoundFX.play_ui_click()
	elif _modal_win != null and _modal_win.visible:
		if _celebration_fx != null:
			_celebration_fx.clear_all()
		_modal_win.visible = false
		_show_screen("home")
		SoundFX.play_ui_click()
	elif _modal_chars != null and _modal_chars.visible:
		_modal_chars.visible = false
		SoundFX.play_ui_click()
	elif _game_screen != null and _game_screen.visible:
		is_blitz = false
		_show_screen("home")
		SoundFX.play_ui_click()
	elif _home_page == "academy":
		_home_page = "hub"
		_render_home()
		_animate_home_transition(_hub_view)
		SoundFX.play_ui_click()
	else:
		get_tree().quit()


func _make_scroll_children_pass(node: Node) -> void:
	for ch in node.get_children():
		if ch is Control:
			var ctrl := ch as Control
			if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
				ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
		_make_scroll_children_pass(ch)


func _process(delta: float) -> void:
	_ui_pulse_time += delta

	_pulse_cta_button(_quick_play_btn, _home_screen != null and _home_screen.visible and _home_page == "academy", 0.022, delta)
	_pulse_cta_button(_build_btn, _game_screen != null and _game_screen.visible and _build_btn.visible and not _build_btn.disabled and not is_busy, 0.026, delta)
	_pulse_cta_button(_win_next_btn, _modal_win != null and _modal_win.visible and _win_next_btn.visible, 0.024, delta)

	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0 and _banner_panel != null:
			_banner_panel.visible = false

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false

	if is_blitz and _game_screen != null and _game_screen.visible and not _modal_win.visible:
		blitz_time_left = maxf(0.0, blitz_time_left - delta)
		var sec_i: int = int(ceil(blitz_time_left))
		if sec_i != blitz_last_sec:
			blitz_last_sec = sec_i
			if sec_i <= 5 and sec_i > 0:
				SoundFX.play_tick()
		if _blitz_timer_lbl != null:
			_blitz_timer_lbl.text = "⚡ %02d sn  •  ✓ %d" % [sec_i, blitz_solved]
			var col: Color = Color("#E03131") if sec_i <= 7 else (Color("#E8590C") if sec_i <= 15 else Color("#0B7285"))
			_blitz_timer_lbl.add_theme_color_override("font_color", col)
		if blitz_time_left <= 0.0:
			_finish_blitz()


func _unhandled_key_input(event: InputEvent) -> void:
	if _game_screen == null or not _game_screen.visible or is_busy:
		return
	if _modal_win.visible or _modal_chars.visible or (_extra_modals != null and _extra_modals.is_any_open()):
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
	_safe_pad_bottom = 16
	_safe_pad_left = 14
	_safe_pad_right = 14
	if OS.has_feature("android") or OS.has_feature("ios"):
		var win_size: Vector2i = DisplayServer.window_get_size()
		var screen_size: Vector2i = DisplayServer.screen_get_size()
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var usable: Rect2i = DisplayServer.screen_get_usable_rect()
		var vp_sz: Vector2 = get_viewport_rect().size
		var vp_w: float = vp_sz.x if vp_sz.x > 0.0 else 540.0
		var vp_h: float = vp_sz.y if vp_sz.y > 0.0 else 960.0
		var land: bool = (win_size.x > win_size.y)
		if win_size.x > 0 and safe.size.x > 0:
			var scale_x: float = vp_w / float(win_size.x)
			var l_px: int = safe.position.x
			var r_px: int = win_size.x - (safe.position.x + safe.size.x)
			_safe_pad_left = maxi(14, int(float(l_px) * scale_x) + 8)
			_safe_pad_right = maxi(14, int(float(r_px) * scale_x) + 8)
		if win_size.y > 0:
			var scale_y: float = vp_h / float(win_size.y)
			var top_safe_px: int = safe.position.y if safe.size.y > 0 else 0
			var top_usable_px: int = usable.position.y if usable.size.y > 0 else 0
			var top_px: int = maxi(top_safe_px, top_usable_px)
			_safe_pad_top = maxi(14 if land else 18, int(float(top_px) * scale_y) + 6)

			var bot_safe_px: int = (win_size.y - (safe.position.y + safe.size.y)) if safe.size.y > 0 else 0
			var bot_usable_px: int = 0
			if screen_size.y > 0 and usable.size.y > 0 and win_size.y >= screen_size.y - 4:
				bot_usable_px = screen_size.y - (usable.position.y + usable.size.y)
			var bot_px: int = maxi(bot_safe_px, bot_usable_px)

			if bot_px > 0:
				_safe_pad_bottom = maxi(20 if land else 32, int(float(bot_px) * scale_y) + (14 if land else 24))
			elif land:
				_safe_pad_bottom = 18
			elif screen_size.y > 0 and win_size.y >= screen_size.y - 4:
				_safe_pad_bottom = 82
			else:
				_safe_pad_bottom = 32


func _on_viewport_resized() -> void:
	_compute_safe_area()
	_apply_orientation_layout()


func _apply_orientation_layout() -> void:
	var vp_sz: Vector2 = get_viewport_rect().size
	var land: bool = (vp_sz.x > vp_sz.y and vp_sz.x > 0.0)
	_is_landscape = land

	if _home_rotate_btn != null:
		_home_rotate_btn.visible = false
	if _rotate_game_btn != null:
		_rotate_game_btn.visible = false
	if _home_margin != null:
		var side_pad: int = 16
		_home_margin.add_theme_constant_override("margin_left", maxi(side_pad, _safe_pad_left))
		_home_margin.add_theme_constant_override("margin_right", maxi(side_pad, _safe_pad_right))
		_home_margin.add_theme_constant_override("margin_top", _safe_pad_top)
		_home_margin.add_theme_constant_override("margin_bottom", _safe_pad_bottom)
	if _home_top_sky != null:
		_home_top_sky.offset_bottom = 120
	if _hub_view != null:
		_hub_view.vertical = false
	if _hub_hero_frame != null:
		_hub_hero_frame.custom_minimum_size = Vector2(260, 0)
		_hub_hero_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_hub_hero_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_hub_hero_frame.size_flags_stretch_ratio = 0.80
	if _hub_right_vbox != null:
		_hub_right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_hub_right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_hub_right_vbox.size_flags_stretch_ratio = 1.20
	if _game_body_box != null:
		_game_body_box.vertical = false
	if _stage_holder != null:
		_stage_holder.custom_minimum_size = Vector2(0, 0)
		_stage_holder.size_flags_stretch_ratio = 1.15
	if _game_play_panel != null:
		_game_play_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_game_play_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_game_play_panel.size_flags_stretch_ratio = 0.85
	if _game_dock_panel != null:
		_game_dock_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if _game_hud_sb != null:
		_game_hud_sb.content_margin_top = _safe_pad_top
		_game_hud_sb.content_margin_left = maxi(10, _safe_pad_left)
		_game_hud_sb.content_margin_right = maxi(10, _safe_pad_right)
	if _game_dock_sb != null:
		_game_dock_sb.content_margin_bottom = _safe_pad_bottom + (6 if land else 10)
		_game_dock_sb.content_margin_right = maxi(8, _safe_pad_right)
	if _toast_panel != null:
		_toast_panel.offset_top = _safe_pad_top + 50
		_toast_panel.offset_left = maxi(18, _safe_pad_left + (180 if _is_landscape else 18))
		_toast_panel.offset_right = -maxi(18, _safe_pad_right + (180 if _is_landscape else 18))
	if _onboarding_ui != null:
		_onboarding_ui.set_safe_margins(_safe_pad_top, _safe_pad_bottom)
	if _bridge_world != null:
		_bridge_world.update_camera_for_viewport()


func _on_toggle_orientation() -> void:
	SoundFX.play_ui_click()
	if not OS.has_feature("android") and not OS.has_feature("ios"):
		# Desktop preview: toggle window size between portrait & landscape
		var cur: Vector2i = DisplayServer.window_get_size()
		DisplayServer.window_set_size(Vector2i(cur.y, cur.x))
		return
	var cur_ori: int = DisplayServer.screen_get_orientation()
	if cur_ori == DisplayServer.SCREEN_LANDSCAPE or cur_ori == DisplayServer.SCREEN_REVERSE_LANDSCAPE or _is_landscape:
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	else:
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)


func _on_safe_area_changed() -> void:
	var prev_top: int = _safe_pad_top
	var prev_bot: int = _safe_pad_bottom
	_compute_safe_area()
	if _safe_pad_top == prev_top and _safe_pad_bottom == prev_bot:
		return
	if _home_margin != null:
		_home_margin.add_theme_constant_override("margin_top", _safe_pad_top)
		_home_margin.add_theme_constant_override("margin_bottom", _safe_pad_bottom)
	if _game_hud_sb != null:
		_game_hud_sb.content_margin_top = _safe_pad_top
	if _game_dock_sb != null:
		_game_dock_sb.content_margin_bottom = _safe_pad_bottom + 10
	if _toast_panel != null:
		_toast_panel.offset_top = _safe_pad_top + 50
		_toast_panel.offset_left = maxi(18, _safe_pad_left + (180 if _is_landscape else 18))
		_toast_panel.offset_right = -maxi(18, _safe_pad_right + (180 if _is_landscape else 18))
	if _onboarding_ui != null:
		_onboarding_ui.set_safe_margins(_safe_pad_top, _safe_pad_bottom)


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
	CelebrationFX.attach_button_juice(b)
	return b


# ==================== HOME SCREEN (Clean 2-Stage Hub & Academy View) ====================
func _build_home_screen() -> void:
	_home_screen = Control.new()
	_home_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_home_screen)

	_home_bg_rect = ColorRect.new()
	_home_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_home_bg_rect.color = Color("#EDF9F6")
	_home_screen.add_child(_home_bg_rect)

	_home_top_sky = ColorRect.new()
	_home_top_sky.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_home_top_sky.offset_bottom = 250
	_home_top_sky.color = Color("#12B886")
	_home_screen.add_child(_home_top_sky)

	_home_margin = MarginContainer.new()
	_home_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_home_margin.add_theme_constant_override("margin_left", 14)
	_home_margin.add_theme_constant_override("margin_right", 14)
	_home_margin.add_theme_constant_override("margin_top", _safe_pad_top)
	_home_margin.add_theme_constant_override("margin_bottom", _safe_pad_bottom)
	_home_screen.add_child(_home_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	_home_margin.add_child(root_vbox)

	# Compact Clean Header Bar
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	root_vbox.add_child(header)

	_home_back_btn = _make_3d_button("← Ana Menü", Color(1, 1, 1, 0.96), Color("#CBD5E1"), Color("#1F2D3D"), 13, 99, 36)
	_home_back_btn.visible = false
	_home_back_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_home_page = "hub"
		_render_home()
		_animate_home_transition(_hub_view)
	)
	header.add_child(_home_back_btn)

	_home_profile_btn = _make_3d_button("🦊 Kaşif 1", Color(1, 1, 1, 0.96), Color("#CBD5E1"), Color("#087F5B"), 12, 99, 36)
	_home_profile_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_extra_modals.open_profile("profiles")
	)
	header.add_child(_home_profile_btn)

	_home_stars_pill = PanelContainer.new()
	_home_stars_pill.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.95), 99, Color(0, 0, 0, 0), 0, 0, 0.10))
	_home_stars_lbl = Label.new()
	_home_stars_lbl.text = "★ 0/600"
	_home_stars_lbl.add_theme_color_override("font_color", Color("#B45309"))
	_home_stars_lbl.add_theme_font_size_override("font_size", 12)
	_home_stars_pill.add_child(_home_stars_lbl)
	header.add_child(_home_stars_pill)

	_home_coins_btn = _make_3d_button("🪙 0", Color("#FFF9DB"), Color("#F59F00"), Color("#92400E"), 12, 99, 36)
	_home_coins_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_extra_modals.open_shop()
	)
	header.add_child(_home_coins_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	_home_rotate_btn = _make_3d_button("↻", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 15, 11, 36)
	_home_rotate_btn.custom_minimum_size = Vector2(36, 36)
	_home_rotate_btn.visible = false
	_home_rotate_btn.pressed.connect(_on_toggle_orientation)
	header.add_child(_home_rotate_btn)

	_home_bgm_btn = _make_3d_button("🎵", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 15, 11, 36)
	_home_bgm_btn.custom_minimum_size = Vector2(38, 36)
	_home_bgm_btn.pressed.connect(_on_toggle_bgm)
	header.add_child(_home_bgm_btn)

	_home_voice_btn = _make_3d_button("🔊", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 14, 11, 36)
	_home_voice_btn.custom_minimum_size = Vector2(38, 36)
	_home_voice_btn.pressed.connect(_on_toggle_voice)
	header.add_child(_home_voice_btn)

	_home_sound_btn = _make_3d_button("SES", Color.WHITE, Color("#CBD5E1"), Color("#1B3B6F"), 11, 11, 36)
	_home_sound_btn.custom_minimum_size = Vector2(44, 36)
	_home_sound_btn.pressed.connect(_on_toggle_sound)
	header.add_child(_home_sound_btn)

	# ==================== PAGE 1: CLEAN MAIN HUB ====================
	_hub_view = BoxContainer.new()
	_hub_view.vertical = false
	_hub_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hub_view.add_theme_constant_override("separation", 12)
	root_vbox.add_child(_hub_view)

	# Live Animated 3D Hero Showcase Card (Interactive — tap to make hero jump & cheer!)
	var hero_frame := PanelContainer.new()
	_hub_hero_frame = hero_frame
	hero_frame.custom_minimum_size = Vector2(0, 232)
	hero_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_frame.size_flags_stretch_ratio = 0.85
	var hsb := _style_box(Color("#12B886"), 24, Color("#087F5B"), 5, 2, 0.16)
	hsb.content_margin_left = 0
	hsb.content_margin_right = 0
	hsb.content_margin_top = 0
	hsb.content_margin_bottom = 0
	hero_frame.add_theme_stylebox_override("panel", hsb)
	hero_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_hub_view.add_child(hero_frame)

	var hero_stage := Control.new()
	hero_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	hero_frame.add_child(hero_stage)

	var hero_vp_cont := SubViewportContainer.new()
	hero_vp_cont.set_anchors_preset(Control.PRESET_FULL_RECT)
	hero_vp_cont.stretch = true
	hero_vp_cont.gui_input.connect(_on_home_hero_tap)
	hero_stage.add_child(hero_vp_cont)

	_hero_vp = SubViewport.new()
	_hero_vp.own_world_3d = true
	_hero_vp.handle_input_locally = false
	_hero_vp.msaa_3d = Viewport.MSAA_DISABLED
	_hero_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hero_vp_cont.add_child(_hero_vp)

	_home_hero_3d = HomeHero3D.new()
	_hero_vp.add_child(_home_hero_3d)

	# Floating Brand Pill on Top of 3D Stage
	var brand_pill := PanelContainer.new()
	brand_pill.set_anchors_preset(Control.PRESET_CENTER_TOP)
	brand_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
	brand_pill.offset_top = 10
	brand_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand_pill.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.90), 99, Color(0, 0, 0, 0), 0, 0, 0.10))
	var brand_lbl := Label.new()
	brand_lbl.text = "✨ ZekaKöprü 3D"
	brand_lbl.add_theme_font_size_override("font_size", 16)
	brand_lbl.add_theme_color_override("font_color", Color("#087F5B"))
	brand_pill.add_child(brand_lbl)
	hero_stage.add_child(brand_pill)

	# Cheerful Speech Bubble at Bottom of 3D Stage
	var speech_pill := PanelContainer.new()
	_hero_speech_pill = speech_pill
	speech_pill.resized.connect(func(): speech_pill.pivot_offset = speech_pill.size * 0.5)
	speech_pill.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	speech_pill.offset_left = 14
	speech_pill.offset_right = -14
	speech_pill.offset_top = -46
	speech_pill.offset_bottom = -10
	speech_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_pill.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.94), 16, Color("#FFE066"), 0, 2, 0.10))
	_hero_speech_lbl = Label.new()
	_hero_speech_lbl.text = HERO_GREETINGS[0]
	_hero_speech_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_speech_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hero_speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_speech_lbl.add_theme_font_size_override("font_size", 13)
	_hero_speech_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	speech_pill.add_child(_hero_speech_lbl)
	hero_stage.add_child(speech_pill)

	_hub_right_vbox = VBoxContainer.new()
	_hub_right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hub_right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hub_right_vbox.size_flags_stretch_ratio = 1.15
	_hub_right_vbox.add_theme_constant_override("separation", 10)
	_hub_view.add_child(_hub_right_vbox)

	# Prompt Header for the 4 Big Academy Cards
	var pick_lbl := Label.new()
	pick_lbl.text = "Bir Oyun Alanı Seç 👇"
	pick_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pick_lbl.add_theme_font_size_override("font_size", 18)
	pick_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	_hub_right_vbox.add_child(pick_lbl)

	# 2x2 Big Joyful Colorful Academy Cards
	_academy_grid = GridContainer.new()
	_academy_grid.columns = 2
	_academy_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_academy_grid.add_theme_constant_override("h_separation", 10)
	_academy_grid.add_theme_constant_override("v_separation", 10)
	_hub_right_vbox.add_child(_academy_grid)

	# ==================== PAGE 2: SELECTED ACADEMY SUB-SCREEN ====================
	_academy_scroll = ScrollContainer.new()
	_academy_scroll.scroll_deadzone = 8
	_academy_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_academy_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_academy_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_academy_scroll.visible = false
	_academy_scroll.gui_input.connect(func(ev: InputEvent):
		if (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.pressed):
			if _scroll_tw != null and _scroll_tw.is_valid():
				_scroll_tw.kill()
	)
	root_vbox.add_child(_academy_scroll)

	var acad_pad := MarginContainer.new()
	acad_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acad_pad.add_theme_constant_override("margin_left", 2)
	acad_pad.add_theme_constant_override("margin_right", 2)
	acad_pad.add_theme_constant_override("margin_top", 2)
	acad_pad.add_theme_constant_override("margin_bottom", 12)
	_academy_scroll.add_child(acad_pad)

	_academy_body = VBoxContainer.new()
	_academy_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_academy_body.add_theme_constant_override("separation", 10)
	acad_pad.add_child(_academy_body)

	# Academy Theme Banner Card
	_acad_banner_card = PanelContainer.new()
	_acad_banner_card.add_theme_stylebox_override("panel", _style_box(Color("#12B886"), 20, Color("#087F5B"), 5, 0, 0.14))
	var ab_hb := HBoxContainer.new()
	ab_hb.add_theme_constant_override("separation", 12)
	_acad_icon_lbl = Label.new()
	_acad_icon_lbl.text = "🧸"
	_acad_icon_lbl.add_theme_font_size_override("font_size", 42)
	var ab_vb := VBoxContainer.new()
	ab_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ab_vb.add_theme_constant_override("separation", 3)
	_acad_title_lbl = Label.new()
	_acad_title_lbl.text = "Okul Öncesi"
	_acad_title_lbl.add_theme_font_size_override("font_size", 22)
	_acad_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_acad_sub_lbl = Label.new()
	_acad_sub_lbl.text = "4–6 Yaş • Renk, Şekil, Hayvan ve Sayı"
	_acad_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_acad_sub_lbl.add_theme_font_size_override("font_size", 12)
	_acad_sub_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.94))
	var pr_row := HBoxContainer.new()
	pr_row.add_theme_constant_override("separation", 8)
	_acad_progress_bar = ProgressBar.new()
	_acad_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_acad_progress_bar.custom_minimum_size = Vector2(0, 10)
	_acad_progress_bar.show_percentage = false
	_acad_progress_bar.add_theme_stylebox_override("background", _style_box(Color(1, 1, 1, 0.30), 99))
	_acad_progress_bar.add_theme_stylebox_override("fill", _style_box(Color("#FFE066"), 99))
	_acad_stars_lbl = Label.new()
	_acad_stars_lbl.text = "★ 0/60"
	_acad_stars_lbl.add_theme_font_size_override("font_size", 12)
	_acad_stars_lbl.add_theme_color_override("font_color", Color("#FFF9DB"))
	pr_row.add_child(_acad_progress_bar)
	pr_row.add_child(_acad_stars_lbl)
	ab_vb.add_child(_acad_title_lbl)
	ab_vb.add_child(_acad_sub_lbl)
	ab_vb.add_child(pr_row)
	ab_hb.add_child(_acad_icon_lbl)
	ab_hb.add_child(ab_vb)
	_acad_banner_card.add_child(ab_hb)
	_academy_body.add_child(_acad_banner_card)

	# Personalized recommendation banner pill (shown when profile matches this academy)
	_acad_persona_pill = PanelContainer.new()
	_acad_persona_pill.visible = false
	var ap_sb := _style_box(Color("#FFF9DB"), 14, Color("#FFD43B"), 2, 1)
	ap_sb.content_margin_left = 10
	ap_sb.content_margin_right = 10
	ap_sb.content_margin_top = 5
	ap_sb.content_margin_bottom = 5
	_acad_persona_pill.add_theme_stylebox_override("panel", ap_sb)
	_acad_persona_lbl = Label.new()
	_acad_persona_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_acad_persona_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_acad_persona_lbl.add_theme_font_size_override("font_size", 12)
	_acad_persona_lbl.add_theme_color_override("font_color", Color("#92400E"))
	_acad_persona_pill.add_child(_acad_persona_lbl)
	_academy_body.add_child(_acad_persona_pill)

	# Primary CTA
	_quick_play_btn = _make_3d_button("▶  OYUNA DEVAM ET", Color("#0CA678"), Color("#087F5B"), Color.WHITE, 18, 18, 56)
	_quick_play_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		var subj: String = SaveManager.selected_subject
		_start_level(SaveManager.get_next_playable_level_id_for(subj), subj)
	)
	_academy_body.add_child(_quick_play_btn)

	# Sub-mode switcher (only visible for Math / Word)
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
	_academy_body.add_child(_mode_panel)

	_mode_hint_lbl = Label.new()
	_mode_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mode_hint_lbl.add_theme_font_size_override("font_size", 12)
	_mode_hint_lbl.add_theme_color_override("font_color", Color("#4A607A"))
	_academy_body.add_child(_mode_hint_lbl)

	# Academy-specific Quick Modes Row 1: Endless | Daily
	_modes_row = HBoxContainer.new()
	_modes_row.add_theme_constant_override("separation", 8)
	_academy_body.add_child(_modes_row)

	_endless_btn = _make_3d_button("", Color("#FF9F1C"), Color("#C85A00"), Color.WHITE, 14, 16, 52)
	_endless_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var eb_vb := VBoxContainer.new()
	eb_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	eb_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	eb_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vb.add_theme_constant_override("separation", 1)
	var eb_title := Label.new()
	eb_title.text = "∞  Sonsuz Oyun"
	eb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eb_title.add_theme_font_size_override("font_size", 14)
	eb_title.add_theme_color_override("font_color", Color.WHITE)
	_endless_best_lbl = Label.new()
	_endless_best_lbl.text = "Rekor: 0"
	_endless_best_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_endless_best_lbl.add_theme_font_size_override("font_size", 11)
	_endless_best_lbl.add_theme_color_override("font_color", Color("#FFF3D6"))
	eb_vb.add_child(eb_title)
	eb_vb.add_child(_endless_best_lbl)
	_endless_btn.add_child(eb_vb)
	_endless_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_start_endless(SaveManager.selected_subject)
	)
	_modes_row.add_child(_endless_btn)

	_daily_btn = _make_3d_button("", Color("#7048E8"), Color("#4B2BA8"), Color.WHITE, 14, 16, 52)
	_daily_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var db_vb := VBoxContainer.new()
	db_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	db_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	db_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	db_vb.add_theme_constant_override("separation", 1)
	_daily_title_lbl = Label.new()
	_daily_title_lbl.text = "🎯 Günlük Görev"
	_daily_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_daily_title_lbl.add_theme_font_size_override("font_size", 14)
	_daily_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_daily_sub_lbl = Label.new()
	_daily_sub_lbl.text = "+50 🪙 Ödül"
	_daily_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_daily_sub_lbl.add_theme_font_size_override("font_size", 11)
	_daily_sub_lbl.add_theme_color_override("font_color", Color("#F3F0FF"))
	db_vb.add_child(_daily_title_lbl)
	db_vb.add_child(_daily_sub_lbl)
	_daily_btn.add_child(db_vb)
	_daily_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_start_daily(SaveManager.selected_subject)
	)
	_modes_row.add_child(_daily_btn)

	# Academy-specific Special Row 2: 3D Küp & BİLSEM (Logic) | 60 sn Hız Turu (Logic/Math/Word)
	_special_row = HBoxContainer.new()
	_special_row.add_theme_constant_override("separation", 8)
	_academy_body.add_child(_special_row)

	_spatial_btn = _make_3d_button("", Color("#00A8E8"), Color("#0077B6"), Color.WHITE, 14, 16, 52)
	_spatial_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sp_vb := VBoxContainer.new()
	sp_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	sp_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	sp_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp_vb.add_theme_constant_override("separation", 1)
	_spatial_title_lbl = Label.new()
	_spatial_title_lbl.text = "🧊 3D Küp & BİLSEM"
	_spatial_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_spatial_title_lbl.add_theme_font_size_override("font_size", 14)
	_spatial_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	var sp_s := Label.new()
	sp_s.text = "Döndür & Say • +30 🪙"
	sp_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sp_s.add_theme_font_size_override("font_size", 11)
	sp_s.add_theme_color_override("font_color", Color("#E3FAFC"))
	sp_vb.add_child(_spatial_title_lbl)
	sp_vb.add_child(sp_s)
	_spatial_btn.add_child(sp_vb)
	_spatial_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_start_spatial_3d()
	)
	_special_row.add_child(_spatial_btn)

	_blitz_btn = _make_3d_button("", Color("#FA5252"), Color("#C92A2A"), Color.WHITE, 14, 16, 52)
	_blitz_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bl_vb := VBoxContainer.new()
	bl_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	bl_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	bl_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl_vb.add_theme_constant_override("separation", 1)
	var bl_t := Label.new()
	bl_t.text = "⚡ 60 sn Hız Turu"
	bl_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl_t.add_theme_font_size_override("font_size", 14)
	bl_t.add_theme_color_override("font_color", Color.WHITE)
	_blitz_best_lbl = Label.new()
	_blitz_best_lbl.text = "Rekor: 0"
	_blitz_best_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_blitz_best_lbl.add_theme_font_size_override("font_size", 11)
	_blitz_best_lbl.add_theme_color_override("font_color", Color("#FFE3E3"))
	bl_vb.add_child(bl_t)
	bl_vb.add_child(_blitz_best_lbl)
	_blitz_btn.add_child(bl_vb)
	_blitz_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_start_blitz(SaveManager.selected_subject)
	)
	_special_row.add_child(_blitz_btn)

	# Section header for Sub-Categories / Worlds
	var sec_hbox := HBoxContainer.new()
	_sec_title_lbl = Label.new()
	_sec_title_lbl.text = "Alt Başlıklar"
	_sec_title_lbl.add_theme_font_size_override("font_size", 18)
	_sec_title_lbl.add_theme_color_override("font_color", Color("#1F2D3D"))
	_sec_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sec_sub_lbl = Label.new()
	_sec_sub_lbl.text = ""
	_sec_sub_lbl.add_theme_font_size_override("font_size", 12)
	_sec_sub_lbl.add_theme_color_override("font_color", Color("#5C6F82"))
	sec_hbox.add_child(_sec_title_lbl)
	sec_hbox.add_child(_sec_sub_lbl)
	_academy_body.add_child(sec_hbox)

	# School tier tabs (only for 1-12 academies)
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
	_academy_body.add_child(_tier_panel)

	_worlds_vbox = VBoxContainer.new()
	_worlds_vbox.add_theme_constant_override("separation", 10)
	_academy_body.add_child(_worlds_vbox)
	_make_scroll_children_pass(_academy_scroll)

	# Bottom navigation buttons (raised clean white pill dock)
	var nav_dock := PanelContainer.new()
	var nsb := _style_box(Color(1, 1, 1, 0.96), 20, Color("#D7E3EE"), 2, 1, 0.10)
	nsb.content_margin_left = 6
	nsb.content_margin_right = 6
	nsb.content_margin_top = 6
	nsb.content_margin_bottom = 6
	nav_dock.add_theme_stylebox_override("panel", nsb)
	root_vbox.add_child(nav_dock)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	nav_dock.add_child(nav)

	_wb_btn = _make_3d_button("📊 Profil", Color("#F8FAFC"), Color("#CBD5E1"), Color("#1B3B6F"), 13, 14, 46)
	_wb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wb_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_extra_modals.open_profile("skills")
	)
	nav.add_child(_wb_btn)

	var shop_btn := _make_3d_button("🛒 Mağaza", Color("#FFF3BF"), Color("#F59F00"), Color("#92400E"), 13, 14, 46)
	shop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_extra_modals.open_shop()
	)
	nav.add_child(shop_btn)

	_ach_nav_btn = _make_3d_button("🏆 0/12", Color("#F8FAFC"), Color("#CBD5E1"), Color("#1B3B6F"), 13, 14, 46)
	_ach_nav_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_nav_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_extra_modals.open_achievements()
	)
	nav.add_child(_ach_nav_btn)

	var ch_btn := _make_3d_button("🦊 Kahraman", Color("#F8FAFC"), Color("#CBD5E1"), Color("#1B3B6F"), 13, 14, 46)
	ch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_open_chars_modal()
	)
	nav.add_child(ch_btn)


func _on_home_hero_tap(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		SoundFX.play_hero_cheer()
		if _home_hero_3d != null:
			_home_hero_3d.trigger_joy_jump()
		_hero_greet_idx = (_hero_greet_idx + 1) % HERO_GREETINGS.size()
		_hero_speech_lbl.text = HERO_GREETINGS[_hero_greet_idx]
		_pop_control(_hero_speech_pill, 0.92, 1.04)
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(get_global_mouse_position(), 16)
		SoundFX.speak_tr(HERO_GREETINGS_SPOKEN[_hero_greet_idx % HERO_GREETINGS_SPOKEN.size()])


func _on_game_hero_tapped() -> void:
	SoundFX.play_hero_cheer()
	var ch: Dictionary = LevelData.get_character(SaveManager.selected_char)
	_show_banner(str(ch.get("emoji", "🦊")), "%s: Harika gidiyorsun, başarabilirsin! ✨" % str(ch.get("name", "Kahraman")), "info", true)


func _on_celebration_balloon_popped(_pos: Vector2) -> void:
	SaveManager.add_score_and_coins(5, 1, 1)
	session_score += 5
	session_coins += 1
	if _win_reward_lbl != null:
		_win_reward_lbl.text = "+%d Puan  •  +%d 🪙 Altın" % [session_score, session_coins]
	if _score_pill_lbl != null:
		_score_pill_lbl.text = "🪙 %d" % SaveManager.coins
	if _home_coins_btn != null:
		_home_coins_btn.text = "🪙 %d" % SaveManager.coins


func _pulse_cta_button(btn: Button, should_pulse: bool, amp: float, delta: float) -> void:
	if btn == null:
		return
	if bool(btn.get_meta("_pressed_down", false)):
		return
	if should_pulse and btn.is_visible_in_tree():
		btn.pivot_offset = btn.size * 0.5
		btn.scale = Vector2.ONE * (1.0 + sin(_ui_pulse_time * 3.6) * amp)
	elif btn.scale != Vector2.ONE:
		btn.scale = btn.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))


func _pop_control(ctrl: Control, start_sc: float = 0.90, overshoot: float = 1.06) -> void:
	if ctrl == null:
		return
	ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.scale = Vector2(start_sc, start_sc)
	var tw: Tween = ctrl.create_tween()
	tw.tween_property(ctrl, "scale", Vector2(overshoot, overshoot), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _animate_choice_card(btn: Button, idx: int, is_fresh: bool, is_just_wrong: bool) -> void:
	btn.resized.connect(func():
		btn.pivot_offset = btn.size * 0.5
	)
	btn.pivot_offset = btn.size * 0.5
	if is_fresh:
		btn.scale = Vector2(0.84, 0.84)
		var tw: Tween = btn.create_tween()
		tw.tween_interval(float(idx) * 0.04)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif is_just_wrong:
		var tw: Tween = btn.create_tween()
		tw.tween_property(btn, "rotation", -0.055, 0.05)
		tw.tween_property(btn, "rotation", 0.055, 0.07)
		tw.tween_property(btn, "rotation", -0.028, 0.06)
		tw.tween_property(btn, "rotation", 0.0, 0.05)


func _animate_home_transition(target: Control) -> void:
	if target == null:
		return
	if _home_tw != null and _home_tw.is_valid():
		_home_tw.kill()
	target.modulate = Color(1, 1, 1, 0.80)
	_home_tw = create_tween()
	_home_tw.tween_property(target, "modulate:a", 1.0, 0.07)


func _sync_3d_viewports() -> void:
	var onb_open: bool = (_onboarding_ui != null and _onboarding_ui.visible)
	var hero_active: bool = (not onb_open) and (_home_screen != null and _home_screen.visible and _home_page == "hub")
	var game_active: bool = (not onb_open) and (_game_screen != null and _game_screen.visible)
	if _hero_vp != null:
		_hero_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if hero_active else SubViewport.UPDATE_DISABLED
	if _home_hero_3d != null:
		_home_hero_3d.set_active(hero_active)
	if _subvp != null:
		_subvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if game_active else SubViewport.UPDATE_DISABLED
	if _bridge_world != null:
		_bridge_world.set_active(game_active)


func _on_onboarding_finished(prof: Dictionary) -> void:
	if _onboarding_ui != null:
		_onboarding_ui.visible = false
	_stars_revision += 1
	_hub_grid_sig = ""
	SoundFX.sync_bgm()
	if _bridge_world != null:
		_bridge_world.set_character(SaveManager.selected_char)
		_sync_world_cosmetics()
	if _home_hero_3d != null:
		_home_hero_3d.rebuild_hero(SaveManager.selected_char, SaveManager.equipped_accessory)
	var pref_subj: String = str(prof.get("preferred_subject", SaveManager.selected_subject))
	if pref_subj in ["preschool", "logic", "math", "word"]:
		SaveManager.selected_subject = pref_subj
	_home_page = "academy"
	_hero_greet_idx = 0
	_show_screen("home")
	if _toast_panel != null:
		var persona: String = str(prof.get("persona_title", ""))
		_toast_lbl.text = "🎉 Hoş geldin %s! %s profilin hazır!" % [str(prof.get("name", "Kaşif")), persona]
		_toast_panel.visible = true
		_toast_panel.modulate = Color(1, 1, 1, 0)
		var tw := create_tween()
		tw.tween_property(_toast_panel, "modulate:a", 1.0, 0.16)
		_toast_timer = 3.8


func _on_onboarding_cancelled() -> void:
	_show_screen("home")


func _get_academy_card_meta(subj_id: String) -> Dictionary:
	for ac in ACADEMY_CARDS:
		if str(ac["id"]) == subj_id:
			return ac
	return ACADEMY_CARDS[1]


func _open_academy_page(subj_id: String) -> void:
	SoundFX.play_ui_click()
	SaveManager.selected_subject = subj_id
	SaveManager.save_data_deferred()
	_home_page = "academy"
	_render_home()
	_academy_scroll.scroll_vertical = 0
	_animate_home_transition(_academy_scroll)


func _render_home() -> void:
	_sync_audio_buttons()
	_apply_orientation_layout()
	var subj: String = SaveManager.selected_subject
	if not (subj in ["logic", "math", "word", "preschool"]):
		subj = "logic"
		SaveManager.selected_subject = "logic"

	var prof: Dictionary = SaveManager.get_active_profile()
	var rank: Dictionary = SaveManager.get_brain_rank()
	_home_profile_btn.text = "%s %s" % [prof["avatar"], prof["name"]]
	var total_stars: int = SaveManager.get_total_stars()
	var max_stars: int = (LogicData.LOGIC_WORLDS.size() + LevelData.WORLDS.size() + MathGenerator.MATH_WORLDS.size() + PreschoolData.PRESCHOOL_WORLDS.size()) * 5 * 3
	_home_stars_lbl.text = "★ %d/%d" % [total_stars, max_stars]
	_home_coins_btn.text = "🪙 %d" % SaveManager.coins
	_ach_nav_btn.text = "🏆 %d/%d" % [SaveManager.unlocked_achievements.size(), AchievementData.ACHIEVEMENTS.size()]

	var is_hub: bool = (_home_page == "hub")
	_hub_view.visible = is_hub
	_academy_scroll.visible = not is_hub
	_home_back_btn.visible = not is_hub
	_home_profile_btn.visible = is_hub
	_home_stars_pill.visible = is_hub
	_sync_3d_viewports()

	var ac_meta: Dictionary = _get_academy_card_meta(subj)
	var pref_subj: String = str(prof.get("preferred_subject", ""))
	var persona_txt: String = str(prof.get("persona_title", ""))

	if is_hub:
		# Vibrant, cheerful main Hub palette
		_home_top_sky.color = Color("#12B886")
		_home_top_sky.offset_bottom = 220
		_home_bg_rect.color = Color("#EEF9F6")
		if _home_hero_3d != null:
			_home_hero_3d.set_palette(Color("#12B886"), Color("#C3FAE8"), Color("#51CF66"))
			_home_hero_3d.rebuild_hero(SaveManager.selected_char, SaveManager.equipped_accessory)
		var ch_info: Dictionary = LevelData.get_character(SaveManager.selected_char)
		if _hero_greet_idx == 0:
			var tag_s: String = persona_txt if persona_txt != "" else ("%s %s" % [rank["emoji"], rank["title"]])
			_hero_speech_lbl.text = "%s %s: Merhaba %s! (%s) ✨" % [ch_info["emoji"], ch_info["name"], prof["name"], tag_s]

		# Order ACADEMY_CARDS by user's personalized ordered_subjects
		var ordered_cards: Array[Dictionary] = []
		var ord_ids: Array = prof.get("ordered_subjects", [])
		for oid in ord_ids:
			var os: String = str(oid)
			for ac_i in ACADEMY_CARDS:
				if str(ac_i["id"]) == os and not ordered_cards.has(ac_i):
					ordered_cards.append(ac_i)
		for ac_i in ACADEMY_CARDS:
			if not ordered_cards.has(ac_i):
				ordered_cards.append(ac_i)

		var new_sig: String = "%s|%d|%s" % [str(ord_ids), _stars_revision, pref_subj]
		if new_sig != _hub_grid_sig or _academy_grid.get_child_count() == 0:
			_hub_grid_sig = new_sig
			for c in _academy_grid.get_children():
				c.queue_free()
			for ac in ordered_cards:
				var aid: String = str(ac["id"])
				var col: Color = Color(str(ac["color"]))
				var dk: Color = Color(str(ac["dark"]))
				var st_have: int = SaveManager.get_subject_stars(aid)
				var st_max: int = int(ac["max_stars"])
				var is_rec: bool = (aid == pref_subj and pref_subj != "")

				var btn := Button.new()
				btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
				btn.custom_minimum_size = Vector2(0, 108)
				btn.focus_mode = Control.FOCUS_NONE
				btn.add_theme_stylebox_override("normal", _style_box(col, 22, dk, 6, 0, 0.14))
				btn.add_theme_stylebox_override("hover", _style_box(col.lightened(0.06), 22, dk, 6, 0, 0.14))
				btn.add_theme_stylebox_override("pressed", _style_box(col.darkened(0.08), 22, dk, 2, 0, 0.06))
				btn.pressed.connect(func(): _open_academy_page(aid))

				var pad := MarginContainer.new()
				pad.set_anchors_preset(Control.PRESET_FULL_RECT)
				pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
				pad.add_theme_constant_override("margin_left", 10)
				pad.add_theme_constant_override("margin_right", 10)
				pad.add_theme_constant_override("margin_top", 8)
				pad.add_theme_constant_override("margin_bottom", 10)
				btn.add_child(pad)

				var vb := VBoxContainer.new()
				vb.alignment = BoxContainer.ALIGNMENT_CENTER
				vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				vb.add_theme_constant_override("separation", 4)

				var ico_badge := PanelContainer.new()
				ico_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				ico_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ico_badge.add_theme_stylebox_override("panel", _style_box(Color(1, 1, 1, 0.24), 99))
				var ico := Label.new()
				ico.text = str(ac["icon"])
				ico.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				ico.add_theme_font_size_override("font_size", 36)
				ico_badge.add_child(ico)

				var nm := Label.new()
				nm.text = str(ac["name"])
				nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				nm.add_theme_font_size_override("font_size", 17)
				nm.add_theme_color_override("font_color", Color.WHITE)

				var ds := Label.new()
				ds.text = str(ac["desc"])
				ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ds.add_theme_font_size_override("font_size", 11)
				ds.add_theme_color_override("font_color", Color(1, 1, 1, 0.94))

				var st_bar := ProgressBar.new()
				st_bar.min_value = 0
				st_bar.max_value = st_max
				st_bar.value = st_have
				st_bar.show_percentage = false
				st_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
				st_bar.custom_minimum_size = Vector2(0, 7)
				st_bar.add_theme_stylebox_override("background", _style_box(Color(0, 0, 0, 0.18), 99))
				st_bar.add_theme_stylebox_override("fill", _style_box(Color("#FFE066"), 99))

				var st_l := Label.new()
				st_l.text = "★ %d / %d" % [st_have, st_max]
				st_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				st_l.add_theme_font_size_override("font_size", 11)
				st_l.add_theme_color_override("font_color", Color("#FFF9DB"))

				vb.add_child(ico_badge)
				vb.add_child(nm)
				vb.add_child(ds)
				vb.add_child(st_bar)
				vb.add_child(st_l)
				pad.add_child(vb)

				if is_rec:
					var rec_pill := PanelContainer.new()
					rec_pill.set_anchors_preset(Control.PRESET_CENTER_TOP)
					rec_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
					rec_pill.offset_top = 8
					rec_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
					var rpsb := _style_box(Color("#FFE066"), 99)
					rpsb.content_margin_left = 8
					rpsb.content_margin_right = 8
					rpsb.content_margin_top = 2
					rpsb.content_margin_bottom = 2
					rec_pill.add_theme_stylebox_override("panel", rpsb)
					var rl := Label.new()
					rl.text = "⭐ SANA ÖZEL"
					rl.add_theme_font_size_override("font_size", 10)
					rl.add_theme_color_override("font_color", Color("#7C4700"))
					rec_pill.add_child(rl)
					btn.add_child(rec_pill)

				_academy_grid.add_child(btn)
		return

	# ==================== PAGE 2: ACADEMY-SPECIFIC SUB-PAGE ====================
	var col_a: Color = Color(str(ac_meta["color"]))
	var dk_a: Color = Color(str(ac_meta["dark"]))
	_home_top_sky.color = col_a
	_home_top_sky.offset_bottom = 0
	_home_bg_rect.color = Color(str(ac_meta["bg"]))

	var st_have_a: int = SaveManager.get_subject_stars(subj)
	var st_max_a: int = int(ac_meta["max_stars"])
	_acad_banner_card.add_theme_stylebox_override("panel", _style_box(col_a, 20, dk_a, 5, 0, 0.14))
	_acad_icon_lbl.text = str(ac_meta["icon"])
	_acad_title_lbl.text = str(ac_meta["name"])
	_acad_sub_lbl.text = str(ac_meta["desc"])
	_acad_progress_bar.max_value = st_max_a
	_acad_progress_bar.value = st_have_a
	_acad_stars_lbl.text = "★ %d/%d" % [st_have_a, st_max_a]

	if subj == pref_subj and persona_txt != "":
		_acad_persona_pill.visible = true
		_acad_persona_lbl.text = "⭐ %s • Tercihlerine göre senin için önerilen alan!" % persona_txt
	else:
		_acad_persona_pill.visible = false

	_blitz_best_lbl.text = "Rekor: %d soru" % SaveManager.get_blitz_best_for(subj)

	var prof_talents: Array = prof.get("talents", [])
	if _spatial_title_lbl != null:
		_spatial_title_lbl.text = "⭐ 3D Küp (Sana Özel!)" if prof_talents.has("spatial") else "🧊 3D Küp & BİLSEM"

	if subj == "preschool":
		# Okul Öncesi: 4–6 yaşa özel sade, iri ikonlu, simetrik ve neşeli oyun kartları
		_mode_panel.visible = false
		_mode_hint_lbl.visible = false
		_daily_btn.visible = false
		_special_row.visible = false
		_tier_panel.visible = false
		_sec_title_lbl.text = "🎈 Oyun Parkı"
		_sec_sub_lbl.text = "4 Kategori • 20 Oyun"

		var next_p: int = SaveManager.get_next_playable_level_id_for("preschool")
		_quick_play_btn.text = "▶  OYUNA BAŞLA!" if next_p == 201 else "▶  DEVAM ET (OYUN %d)" % (next_p - 200)
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#2ECC71"), 18, Color("#1E8449"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#38D9A9"), 18, Color("#1E8449"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#27AE60"), 18, Color("#1E8449"), 1))
		_endless_best_lbl.text = "Karışık Sürpriz • Rekor: %d" % SaveManager.best_endless_preschool

		_show_cached_world_cards("preschool", "all", PreschoolData.PRESCHOOL_WORLDS)

	elif subj == "logic":
		_mode_panel.visible = false
		_mode_hint_lbl.visible = false
		_daily_btn.visible = true
		_special_row.visible = true
		_spatial_btn.visible = true
		_blitz_btn.visible = true
		_tier_panel.visible = true
		_sec_title_lbl.text = "🧠 Mantık Dünyaları"
		_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"

		var next_l: int = SaveManager.get_next_playable_level_id_for("logic")
		_quick_play_btn.text = "▶  ZEKÂ MACERASINA BAŞLA" if next_l == 301 else "▶  DEVAM ET (BÖLÜM %d)" % (next_l - 300)
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#12B886"), 18, Color("#087F5B"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#20C997"), 18, Color("#087F5B"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#0CA678"), 18, Color("#087F5B"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless_logic

		var l_done: bool = SaveManager.is_daily_logic_done_today()
		_daily_title_lbl.text = "🎯 Günlük Zeka"
		_style_daily_btn(l_done, "✓ Bugün Tamam!" if l_done else "+50 🪙 • Seri: %d" % SaveManager.daily_streak, Color("#7048E8"), Color("#4B2BA8"))

		_render_tier_tabs(Color("#087F5B"))
		_show_cached_world_cards("logic", SaveManager.selected_tier, LogicData.get_worlds_for_tier(SaveManager.selected_tier))

	elif subj == "math":
		_mode_panel.visible = true
		_mode_hint_lbl.visible = true
		_daily_btn.visible = true
		_special_row.visible = true
		_spatial_btn.visible = false
		_blitz_btn.visible = true
		_tier_panel.visible = true
		_sec_title_lbl.text = "🔢 Matematik Dünyaları"
		_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"

		var is_choices: bool = (SaveManager.math_mode == "choices")
		_tab_mode_a_btn.text = "Sayı Klavyesi"
		_tab_mode_b_btn.text = "4 Şıklı Mod"
		_style_seg_btn(_tab_mode_a_btn, not is_choices, Color("#0B7285"), Color("#5C6F82"), Color("#3BC9DB"), 14)
		_style_seg_btn(_tab_mode_b_btn, is_choices, Color("#0B7285"), Color("#5C6F82"), Color("#3BC9DB"), 14)
		_mode_hint_lbl.text = "4 şıktan doğru sayıyı seç ve köprüyü kur!" if is_choices else "Doğru sonucu sayı klavyesiyle yaz ve köprüden geç!"

		var next_m: int = SaveManager.get_next_playable_level_id_for("math")
		_quick_play_btn.text = "▶  MATEMATİĞE BAŞLA" if next_m == 101 else "▶  DEVAM ET (BÖLÜM %d)" % (next_m - 100)
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#228BE6"), 18, Color("#1864AB"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#339AF0"), 18, Color("#1864AB"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#1C7ED6"), 18, Color("#1864AB"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless_math

		var m_done: bool = SaveManager.is_daily_math_done_today()
		_daily_title_lbl.text = "🎯 Günlük Mat."
		_style_daily_btn(m_done, "✓ Bugün Tamam!" if m_done else "+50 🪙 • Seri: %d" % SaveManager.daily_streak, Color("#0CA678"), Color("#087F5B"))

		_render_tier_tabs(Color("#1864AB"))
		_show_cached_world_cards("math", SaveManager.selected_tier, MathGenerator.get_worlds_for_tier(SaveManager.selected_tier))

	else: # word
		_mode_panel.visible = true
		_mode_hint_lbl.visible = true
		_daily_btn.visible = true
		_special_row.visible = true
		_spatial_btn.visible = false
		_blitz_btn.visible = true
		_tier_panel.visible = true
		_sec_title_lbl.text = "📝 Kelime Dünyaları"
		_sec_sub_lbl.text = "12 Dünya • 60 Bölüm"

		var is_tiles: bool = (SaveManager.mode == "tiles")
		_tab_mode_a_btn.text = "Serbest Yaz"
		_tab_mode_b_btn.text = "Harf Kutusu"
		_style_seg_btn(_tab_mode_a_btn, not is_tiles, Color("#D9480F"), Color("#5C6F82"), Color("#FFA94D"), 14)
		_style_seg_btn(_tab_mode_b_btn, is_tiles, Color("#D9480F"), Color("#5C6F82"), Color("#FFA94D"), 14)
		_mode_hint_lbl.text = "Resimli bilmece ve harf taşlarıyla köprü kur!" if is_tiles else "Kutular kadar harfli istediğin Türkçe kelimeyi yaz!"

		var next_w: int = SaveManager.get_next_playable_level_id_for("word")
		_quick_play_btn.text = "▶  KELİMEYE BAŞLA" if next_w == 1 else "▶  DEVAM ET (BÖLÜM %d)" % next_w
		_quick_play_btn.add_theme_stylebox_override("normal", _style_box(Color("#FF922B"), 18, Color("#D9480F"), 5))
		_quick_play_btn.add_theme_stylebox_override("hover", _style_box(Color("#FFA94D"), 18, Color("#D9480F"), 5))
		_quick_play_btn.add_theme_stylebox_override("pressed", _style_box(Color("#F76707"), 18, Color("#D9480F"), 1))
		_endless_best_lbl.text = "Rekor: %d" % SaveManager.best_endless

		var w_done: bool = SaveManager.is_daily_done_today()
		_daily_title_lbl.text = "🎯 Günlük Kelime"
		_style_daily_btn(w_done, "✓ Bugün Tamam!" if w_done else "+50 🪙 • Seri: %d" % SaveManager.daily_streak, Color("#F08C00"), Color("#C85A00"))

		_render_tier_tabs(Color("#C85A00"))
		_show_cached_world_cards("word", SaveManager.selected_tier, LevelData.get_worlds_for_tier(SaveManager.selected_tier))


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


func _show_cached_world_cards(subj: String, tier_key: String, worlds: Array) -> void:
	var cache_key: String = "%s:%s" % [subj, tier_key]
	for k in _world_group_cache.keys():
		var gb: Control = _world_group_cache[k]
		gb.visible = (k == cache_key)
	if _world_group_cache.has(cache_key):
		if int(_cached_stars_version.get(cache_key, -1)) != _stars_revision:
			_populate_world_cards_into(_world_group_cache[cache_key], worlds, subj)
			_cached_stars_version[cache_key] = _stars_revision
		return
	var group_box := GridContainer.new()
	group_box.columns = 2
	group_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	group_box.add_theme_constant_override("h_separation", 10)
	group_box.add_theme_constant_override("v_separation", 10)
	_worlds_vbox.add_child(group_box)
	_world_group_cache[cache_key] = group_box
	_populate_world_cards_into(group_box, worlds, subj)
	_cached_stars_version[cache_key] = _stars_revision


func _populate_world_cards_into(target_box: Container, worlds: Array, subj: String) -> void:
	for old_c in target_box.get_children():
		old_c.queue_free()
	for world in worlds:
		var theme_d: Dictionary = world["theme"]
		var lvls: Array = world["levels"]
		var w_stars: int = 0
		var w_max: int = lvls.size() * 3
		for lv_s in lvls:
			w_stars += SaveManager.get_level_stars(int(lv_s["id"]))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _style_box(theme_d["card_color"], 20, theme_d["card_dark"], 5, 0, 0.12))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 9)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 1)
		var wn := Label.new()
		wn.text = "%s  %s" % [world.get("icon", ""), world["name"]]
		wn.add_theme_font_size_override("font_size", 17)
		wn.add_theme_color_override("font_color", Color.WHITE)
		var ws := Label.new()
		ws.text = "%s" % world["subtitle"]
		ws.add_theme_font_size_override("font_size", 12)
		ws.add_theme_color_override("font_color", Color(1, 1, 1, 0.90))
		info.add_child(wn)
		info.add_child(ws)
		top.add_child(info)

		var star_badge := PanelContainer.new()
		star_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var b_sb := _style_box(Color(1, 1, 1, 0.24), 99)
		b_sb.content_margin_left = 10
		b_sb.content_margin_right = 10
		b_sb.content_margin_top = 4
		b_sb.content_margin_bottom = 4
		star_badge.add_theme_stylebox_override("panel", b_sb)
		var bl := Label.new()
		bl.text = "★ %d/%d" % [w_stars, w_max]
		bl.add_theme_font_size_override("font_size", 12)
		bl.add_theme_color_override("font_color", Color("#FFF9DB"))
		star_badge.add_child(bl)
		top.add_child(star_badge)
		cv.add_child(top)

		if subj == "preschool":
			# Balanced 2x2 visual emoji grid + full-width golden Trophy Finale card (NO empty gap!)
			var pgrid := GridContainer.new()
			pgrid.columns = 2
			pgrid.add_theme_constant_override("h_separation", 8)
			pgrid.add_theme_constant_override("v_separation", 8)
			var boss_lvl: Dictionary = {}

			for idx in range(lvls.size()):
				var lvl: Dictionary = lvls[idx]
				if bool(lvl.get("boss", false)) or (idx == lvls.size() - 1 and lvls.size() == 5):
					boss_lvl = lvl
					continue
				var lid: int = int(lvl["id"])
				var st: int = SaveManager.get_level_stars(lid)
				var st_txt: String = ("★".repeat(st)) + ("☆".repeat(3 - st))
				var bg_c: Color = Color("#FFF9DB") if st > 0 else Color.WHITE
				var dk_c: Color = Color("#F59F00") if st > 0 else Color("#DCE6F0")

				var pb := _make_3d_button("", bg_c, dk_c, Color("#1F2D3D"), 13, 15, 76)
				pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				pb.pressed.connect(func():
					SoundFX.play_ui_click()
					_start_level(lid, subj)
				)
				var ivb := VBoxContainer.new()
				ivb.set_anchors_preset(Control.PRESET_FULL_RECT)
				ivb.alignment = BoxContainer.ALIGNMENT_CENTER
				ivb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ivb.add_theme_constant_override("separation", 1)

				var ic_l := Label.new()
				ic_l.text = str(lvl.get("icon", "⭐"))
				ic_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				ic_l.add_theme_font_size_override("font_size", 24)
				var tl_l := Label.new()
				tl_l.text = str(lvl["title"])
				tl_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tl_l.add_theme_font_size_override("font_size", 13)
				tl_l.add_theme_color_override("font_color", Color("#1F2D3D"))
				var sl_l := Label.new()
				sl_l.text = st_txt
				sl_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				sl_l.add_theme_font_size_override("font_size", 12)
				sl_l.add_theme_color_override("font_color", Color("#F59F00") if st > 0 else Color("#94A3B8"))
				ivb.add_child(ic_l)
				ivb.add_child(tl_l)
				ivb.add_child(sl_l)
				pb.add_child(ivb)
				pgrid.add_child(pb)
			cv.add_child(pgrid)

			if not boss_lvl.is_empty():
				var blid: int = int(boss_lvl["id"])
				var bst: int = SaveManager.get_level_stars(blid)
				var bst_txt: String = ("★".repeat(bst)) + ("☆".repeat(3 - bst))
				var b_bg: Color = Color("#FFE066") if bst > 0 else Color("#FFF3BF")
				var b_dk: Color = Color("#D97706") if bst > 0 else Color("#F59F00")
				var bbtn := _make_3d_button("", b_bg, b_dk, Color("#5C2E00"), 14, 15, 50)
				bbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				bbtn.pressed.connect(func():
					SoundFX.play_ui_click()
					_start_level(blid, subj)
				)
				var bhb := HBoxContainer.new()
				bhb.set_anchors_preset(Control.PRESET_FULL_RECT)
				bhb.alignment = BoxContainer.ALIGNMENT_CENTER
				bhb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				bhb.add_theme_constant_override("separation", 10)
				var bi := Label.new()
				bi.text = "🏆"
				bi.add_theme_font_size_override("font_size", 22)
				var bt := Label.new()
				bt.text = str(boss_lvl["title"])
				bt.add_theme_font_size_override("font_size", 15)
				bt.add_theme_color_override("font_color", Color("#7C4700"))
				var bs := Label.new()
				bs.text = bst_txt
				bs.add_theme_font_size_override("font_size", 14)
				bs.add_theme_color_override("font_color", Color("#B45309") if bst > 0 else Color("#C28A2B"))
				bhb.add_child(bi)
				bhb.add_child(bt)
				bhb.add_child(bs)
				bbtn.add_child(bhb)
				cv.add_child(bbtn)
		else:
			var pills := HBoxContainer.new()
			pills.add_theme_constant_override("separation", 6)
			for idx in range(lvls.size()):
				var lvl: Dictionary = lvls[idx]
				var lid: int = int(lvl["id"])
				var disp_num: int = lid
				if subj == "math":
					disp_num = lid - 100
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
		target_box.add_child(card)
	_make_scroll_children_pass(target_box)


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
	_game_hud_sb = _style_box(Color.WHITE, 0, Color("#DCE6F0"), 2)
	_game_hud_sb.content_margin_top = _safe_pad_top
	_game_hud_sb.content_margin_bottom = 8
	_game_hud_sb.content_margin_left = 10
	_game_hud_sb.content_margin_right = 10
	hud_panel.add_theme_stylebox_override("panel", _game_hud_sb)
	root_vbox.add_child(hud_panel)

	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 6)
	hud_panel.add_child(hud)

	var back_btn := _make_3d_button("←", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 20, 11, 40)
	back_btn.custom_minimum_size = Vector2(44, 40)
	back_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		is_blitz = false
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

	_rotate_game_btn = _make_3d_button("↻", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 15, 10, 40)
	_rotate_game_btn.custom_minimum_size = Vector2(40, 40)
	_rotate_game_btn.visible = false
	_rotate_game_btn.pressed.connect(_on_toggle_orientation)
	hud.add_child(_rotate_game_btn)

	_game_sound_btn = _make_3d_button("SES", Color("#EDF2F7"), Color("#CBD5E1"), Color("#1F2D3D"), 11, 10, 40)
	_game_sound_btn.custom_minimum_size = Vector2(42, 40)
	_game_sound_btn.pressed.connect(_on_toggle_sound)
	hud.add_child(_game_sound_btn)

	# BODY: Vertical in Portrait (3D Stage on top, Dock below) / Horizontal in Landscape (3D Left, Dock Right!)
	_game_body_box = BoxContainer.new()
	_game_body_box.vertical = false
	_game_body_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_game_body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_body_box.add_theme_constant_override("separation", 0)
	root_vbox.add_child(_game_body_box)

	# 3D STAGE
	_stage_holder = Control.new()
	_stage_holder.custom_minimum_size = Vector2(0, 0)
	_stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_holder.size_flags_stretch_ratio = 1.15
	_stage_holder.clip_contents = true
	_game_body_box.add_child(_stage_holder)

	_subvp_container = SubViewportContainer.new()
	_subvp_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_subvp_container.stretch = true
	_subvp_container.gui_input.connect(_on_stage_gui_input)
	_stage_holder.add_child(_subvp_container)

	_subvp = SubViewport.new()
	_subvp.own_world_3d = true
	_subvp.handle_input_locally = false
	_subvp.msaa_3d = Viewport.MSAA_DISABLED
	_subvp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_subvp_container.add_child(_subvp)

	var bw_scene: PackedScene = load("res://scenes/BridgeWorld3D.tscn")
	_bridge_world = bw_scene.instantiate()
	_subvp.add_child(_bridge_world)
	_bridge_world.slot_tapped.connect(_on_3d_slot_tapped)
	_bridge_world.hero_tapped.connect(_on_game_hero_tapped)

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
	_score_pill_panel = score_pill
	score_pill.resized.connect(func(): score_pill.pivot_offset = score_pill.size * 0.5)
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
	_combo_pill_panel.resized.connect(func(): _combo_pill_panel.pivot_offset = _combo_pill_panel.size * 0.5)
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
	_banner_panel.resized.connect(func(): _banner_panel.pivot_offset = _banner_panel.size * 0.5)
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

	# Play Panel (Action Bar + Input Dock)
	_game_play_panel = VBoxContainer.new()
	_game_play_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_play_panel.add_theme_constant_override("separation", 0)
	_game_body_box.add_child(_game_play_panel)

	# Action bar
	var act_panel := PanelContainer.new()
	act_panel.add_theme_stylebox_override("panel", _style_box(Color("#EDF3F8"), 0, Color("#D1DFEC"), 2))
	_game_play_panel.add_child(act_panel)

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
	_game_dock_panel = dock
	_game_dock_sb = _style_box(Color("#E3EEF5"), 0)
	_game_dock_sb.content_margin_left = 8
	_game_dock_sb.content_margin_right = 8
	_game_dock_sb.content_margin_top = 8
	_game_dock_sb.content_margin_bottom = _safe_pad_bottom + 10
	dock.add_theme_stylebox_override("panel", _game_dock_sb)
	_game_play_panel.add_child(dock)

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
	if _bridge_world.is_spatial_active():
		if event is InputEventScreenDrag:
			_bridge_world.rotate_spatial_cubes(event.relative)
			return
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_drag_active = event.pressed
			return
		elif event is InputEventMouseMotion and _drag_active:
			_bridge_world.rotate_spatial_cubes(event.relative)
			return
		return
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
		if _celebration_fx != null:
			_celebration_fx.clear_all()
		_render_home()
	else:
		_sync_3d_viewports()


func _start_level(level_id: int, subject: String = "logic") -> void:
	active_subject = subject
	is_endless = false
	is_daily = false
	is_blitz = false
	is_adaptive = false
	is_spatial_session = false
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
	is_blitz = false
	is_adaptive = false
	is_spatial_session = false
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


func _start_spatial_3d() -> void:
	active_subject = "logic"
	is_endless = false
	is_daily = false
	is_blitz = false
	is_adaptive = false
	is_spatial_session = true
	var sess: Dictionary = LogicData.get_spatial_3d_session(SaveManager.selected_tier)
	current_world = sess["world"]
	current_level = sess["level"]
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_blitz(subject: String = "logic") -> void:
	if subject == "preschool":
		subject = "logic"
	active_subject = subject
	is_endless = false
	is_daily = false
	is_blitz = true
	is_adaptive = false
	is_spatial_session = false
	blitz_time_left = 60.0
	blitz_solved = 0
	blitz_last_sec = 60
	if subject == "logic":
		current_world = LogicData.LOGIC_WORLDS[0]
		current_level = {"id": -401, "title": "60 sn Zeka Hız Turu", "bridges": []}
	elif subject == "math":
		current_world = MathGenerator.MATH_WORLDS[0]
		current_level = {"id": -402, "title": "60 sn Matematik Hız Turu", "bridges": []}
	else:
		current_world = LevelData.WORLDS[0]
		current_level = {"id": -403, "title": "60 sn Kelime Hız Turu", "gaps": [3]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _on_adaptive_training_requested(skill_meta: Dictionary) -> void:
	_adaptive_skill_meta = skill_meta
	var subj: String = str(skill_meta.get("subject", "logic"))
	active_subject = subj
	is_endless = false
	is_daily = false
	is_blitz = false
	is_adaptive = true
	is_spatial_session = false
	if subj == "logic":
		var sess: Dictionary = LogicData.get_adaptive_training_level(skill_meta)
		current_world = sess["world"]
		current_level = sess["level"]
	elif subj == "math":
		var kinds: Array = skill_meta.get("kinds", ["g2_mix", "g3_mul_tbl", "g4_mix4", "g5_order_intro"])
		var m_bridges: Array[Dictionary] = []
		for i in range(4):
			m_bridges.append({"kind": str(kinds[i % kinds.size()]), "bonus": i == 3})
		current_world = MathGenerator.MATH_WORLDS[mini(3, MathGenerator.MATH_WORLDS.size() - 1)]
		current_level = {"id": -361, "title": "🎯 Matematik Antrenmanı", "grade": 4, "bridges": m_bridges}
	elif subj == "preschool":
		var kinds: Array = skill_meta.get("kinds", ["match_color", "relation_food", "compare_more", "pattern_ab"])
		var p_bridges: Array[Dictionary] = []
		for i in range(4):
			p_bridges.append({"kind": str(kinds[i % kinds.size()]), "bonus": i == 3})
		current_world = PreschoolData.PRESCHOOL_WORLDS[0]
		current_level = {"id": -362, "title": "🎯 Oyun Antrenmanı", "bridges": p_bridges}
	else:
		current_world = LevelData.WORLDS[2]
		current_level = {"id": -363, "title": "🎯 Kelime Antrenmanı", "gaps": [4, 5, {"len": 5, "locked": 1}, {"len": 6, "bonus": true}]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_endless(subject: String = "logic") -> void:
	active_subject = subject
	is_endless = true
	is_daily = false
	is_blitz = false
	is_adaptive = false
	is_spatial_session = false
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
	mistakes_in_level = 0
	combo_count = 0
	session_score = 0
	session_coins = 0
	is_busy = false
	_drag_active = false
	_last_wrong_choice_idx = -1
	_stage_holder.size_flags_stretch_ratio = 1.15
	_bridge_world.set_theme(current_world["theme"])
	_bridge_world.set_character(SaveManager.selected_char)
	_sync_world_cosmetics()
	_bridge_world.set_lowercase_mode(SaveManager.lowercase_mode)


func _setup_current_bridge() -> void:
	is_busy = false
	_last_wrong_choice_idx = -1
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
	if is_blitz:
		var wi_b: int = (blitz_solved / 3) % LogicData.LOGIC_WORLDS.size()
		current_world = LogicData.LOGIC_WORLDS[wi_b]
		_bridge_world.set_theme(current_world["theme"])
		current_logic_puzzle = LogicData.generate_blitz_puzzle(blitz_solved, used_logic_keys)
	elif is_endless:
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

	var is_final: bool = (not is_endless) and (not is_blitz) and (bridge_index == current_level["bridges"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, b_colors, false)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	var is_spatial: bool = (str(current_logic_puzzle.get("visual_type", "")) == "spatial_cubes")
	_stage_holder.size_flags_stretch_ratio = 1.25 if is_spatial else 1.15
	if is_spatial:
		_bridge_world.show_spatial_cubes(
			current_logic_puzzle.get("spatial_voxels", []),
			int(current_logic_puzzle.get("spatial_cols", 3)),
			int(current_logic_puzzle.get("spatial_rows", 3))
		)

	_render_hud()
	_render_input_area()
	_update_build_button()

	if is_bonus_bridge and not is_blitz:
		_show_banner("★", "2× Bonus Zeka Sorusu! Çift puan ve altın kazan!", "info", false)


# ==================== WORD BRIDGE SETUP ====================
func _setup_word_bridge() -> void:
	var spec: Dictionary
	if is_blitz:
		spec = LevelData.get_endless_gap_spec(mini(blitz_solved + 2, 10))
		var wi_b: int = (blitz_solved / 3) % LevelData.WORLDS.size()
		current_world = LevelData.WORLDS[wi_b]
		_bridge_world.set_theme(current_world["theme"])
	elif is_endless:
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

	var is_final: bool = (not is_endless) and (not is_blitz) and (bridge_index == current_level["gaps"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, {}, true)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	_render_hud()
	if SaveManager.mode == "tiles":
		_prepare_tilebank_mode()
	_render_input_area()
	_update_build_button()

	if SaveManager.mode != "tiles" and not is_blitz:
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
	if is_blitz:
		var wi_b: int = (blitz_solved / 3) % MathGenerator.MATH_WORLDS.size()
		current_world = MathGenerator.MATH_WORLDS[wi_b]
		_bridge_world.set_theme(current_world["theme"])
		current_math_problem = MathGenerator.generate_endless_problem(blitz_solved)
	elif is_endless:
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

	var is_final: bool = (not is_endless) and (not is_blitz) and (bridge_index == current_level["bridges"].size() - 1)
	_bridge_world.setup_bridge(gap_count, is_final, locked_slots, is_bonus_bridge, tints, false)
	_bridge_world.set_slot_letters(slot_letters, -1, false)

	_render_hud()
	_render_input_area()
	_update_build_button()

	if is_bonus_bridge and not is_blitz:
		_show_banner("★", "2× Bonus İşlem! Çift puan ve altın kazan!", "info", false)
	elif bridge_index == 0 and not is_endless and not is_daily and not is_blitz and int(current_level["id"]) == 101:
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
	_blitz_timer_lbl = null

	if is_blitz:
		_hud_title_lbl.text = str(current_level["title"])
		_blitz_timer_lbl = Label.new()
		_blitz_timer_lbl.text = "⚡ %02d sn  •  ✓ %d" % [int(ceil(blitz_time_left)), blitz_solved]
		_blitz_timer_lbl.add_theme_font_size_override("font_size", 13)
		_blitz_timer_lbl.add_theme_color_override("font_color", Color("#0B7285"))
		_hud_dots_hbox.add_child(_blitz_timer_lbl)
	elif is_endless:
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
		var cur_col: Color = Color("#7048E8") if (is_daily or is_adaptive) else (Color("#00A8E8") if is_spatial_session else (Color("#0CA678") if active_subject in ["logic", "math"] else (Color("#E64980") if active_subject == "preschool" else Color("#FF9F1C"))))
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
		_home_voice_btn.text = "🔊" if SaveManager.voice_enabled else "🔇"
		_home_voice_btn.modulate = Color.WHITE if SaveManager.voice_enabled else Color(1, 1, 1, 0.48)
	if _home_bgm_btn != null:
		var bgm_on: bool = SaveManager.bgm_enabled and SaveManager.sound_enabled
		_home_bgm_btn.modulate = Color.WHITE if bgm_on else Color(1, 1, 1, 0.45)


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

	# Elevated LogicLike Visual Puzzle Card (tap to read aloud!)
	var card := PanelContainer.new()
	card.resized.connect(func(): card.pivot_offset = card.size * 0.5)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_pop_control(card, 0.96, 1.02)
			_on_speak_current_question()
	)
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
		var cell_sz: int = 42 if cols >= 4 else (50 if cols == 3 else 64)
		var cell_fs: int = 19 if cols >= 4 else (22 if cols == 3 else 28)
		var cc := CenterContainer.new()
		var mg := GridContainer.new()
		mg.columns = cols
		mg.add_theme_constant_override("h_separation", 5 if cols >= 4 else 6)
		mg.add_theme_constant_override("v_separation", 5 if cols >= 4 else 6)
		for cell_val in cells:
			var txt: String = str(cell_val)
			var is_q: bool = (txt == "?")
			var cp := PanelContainer.new()
			cp.custom_minimum_size = Vector2(cell_sz, cell_sz)
			cp.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF") if is_q else Color("#F1F5F9"), 11, Color("#F59F00") if is_q else Color("#CBD5E1"), 2, 2))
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

	elif vtype == "spatial_cubes":
		var note := Label.new()
		note.text = str(current_logic_puzzle.get("spatial_note", "👆 3D yapıyı döndürerek incele!"))
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_font_size_override("font_size", 12)
		note.add_theme_color_override("font_color", Color("#0B7285"))
		cv.add_child(note)

		var ctrl_row := HBoxContainer.new()
		ctrl_row.add_theme_constant_override("separation", 6)
		var rot_btn := _make_3d_button("🔄 90° Döndür", Color("#E3FAFC"), Color("#3BC9DB"), Color("#0B7285"), 12, 11, 36)
		rot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rot_btn.pressed.connect(func():
			SoundFX.play_rotate()
			_bridge_world.snap_spatial_view("rotate90")
		)
		var top_btn := _make_3d_button("👁️ Üstten Bak", Color("#E7F5FF"), Color("#74C0FC"), Color("#1864AB"), 12, 11, 36)
		top_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_btn.pressed.connect(func():
			SoundFX.play_rotate()
			_bridge_world.snap_spatial_view("top")
		)
		var iso_btn := _make_3d_button("📐 3D Açı", Color("#F3F0FF"), Color("#B197FC"), Color("#5F3DC4"), 12, 11, 36)
		iso_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		iso_btn.pressed.connect(func():
			SoundFX.play_rotate()
			_bridge_world.snap_spatial_view("iso")
		)
		ctrl_row.add_child(rot_btn)
		ctrl_row.add_child(top_btn)
		ctrl_row.add_child(iso_btn)
		cv.add_child(ctrl_row)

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
	var is_multiline_grid: bool = (str(current_logic_puzzle.get("kind", "")) == "cubes_top_view")
	for i in range(opts.size()):
		var txt: String = str(opts[i])
		var elim: bool = logic_eliminated.has(i)
		var fsize: int = 15 if is_multiline_grid else (24 if txt.length() <= 3 else (18 if txt.length() <= 10 else 14))
		var min_h: int = 84 if is_multiline_grid else 62
		var btn := _make_3d_button(txt, Color.WHITE if not elim else Color("#E2E8F0"), Color("#20C997") if not elim else Color("#CBD5E1"), Color("#1B3B6F"), fsize, 15, min_h)
		btn.autowrap_mode = TextServer.AUTOWRAP_OFF if is_multiline_grid else TextServer.AUTOWRAP_WORD_SMART
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = elim
		if elim:
			btn.modulate = Color(1, 1, 1, 0.35)
		btn.pressed.connect(func(): _on_logic_option_tap(i))
		grid.add_child(btn)
		_animate_choice_card(btn, i, logic_eliminated.is_empty(), i == _last_wrong_choice_idx)
	_last_wrong_choice_idx = -1
	_logic_box.add_child(grid)


func _on_logic_option_tap(idx: int) -> void:
	if is_busy or logic_eliminated.has(idx):
		return
	var ans_idx: int = int(current_logic_puzzle["answer_idx"])
	var m_idx: int = int(current_logic_puzzle["missing_idx"])
	var sk_cat: String = str(current_logic_puzzle.get("skill_cat", "riddle"))
	var is_spatial: bool = (str(current_logic_puzzle.get("visual_type", "")) == "spatial_cubes")
	if idx == ans_idx:
		is_busy = true
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(get_global_mouse_position(), 22)
		if is_spatial:
			_bridge_world.hide_spatial_cubes(true)
		var tok: String = str(current_logic_puzzle["answer_bridge_token"])
		slot_letters[m_idx] = tok
		_bridge_world.set_slot_letters(slot_letters, m_idx, true)
		var chip_txt: String = str(current_logic_puzzle.get("win_chip", tok))
		level_words_built.append(chip_txt)
		SaveManager.record_logic_solved(is_spatial)
		SaveManager.record_skill_attempt(sk_cat, true)
		var grade: int = int(current_world.get("grade", 1))
		var exp_txt: String = str(current_logic_puzzle.get("explain_text", "Mükemmel!"))
		_award_and_cross(exp_txt, 110 + grade * 14, 10 + grade, "Harika!")
	else:
		logic_eliminated[idx] = true
		_last_wrong_choice_idx = idx
		mistakes_in_level += 1
		SaveManager.record_skill_attempt(sk_cat, false)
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
		_animate_choice_card(btn, i, math_eliminated.is_empty(), i == _last_wrong_choice_idx)
	_last_wrong_choice_idx = -1
	_math_choices_box.add_child(grid)


func _render_preschool_ui() -> void:
	for c in _preschool_box.get_children():
		c.queue_free()

	var qcard := PanelContainer.new()
	qcard.resized.connect(func(): qcard.pivot_offset = qcard.size * 0.5)
	qcard.mouse_filter = Control.MOUSE_FILTER_STOP
	qcard.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_pop_control(qcard, 0.96, 1.02)
			_on_speak_current_question()
	)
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

	var listen_hint := Label.new()
	listen_hint.text = "🔊 Dokun ve Dinle"
	listen_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	listen_hint.add_theme_font_size_override("font_size", 11)
	listen_hint.add_theme_color_override("font_color", Color("#D6336C"))
	qvb.add_child(listen_hint)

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
		_animate_choice_card(btn, i, preschool_eliminated.is_empty(), i == _last_wrong_choice_idx)

	_last_wrong_choice_idx = -1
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
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(get_global_mouse_position(), 22)
		_complete_math_success()
	else:
		math_eliminated[idx] = true
		_last_wrong_choice_idx = idx
		mistakes_in_level += 1
		SaveManager.record_skill_attempt("math", false)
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
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(get_global_mouse_position(), 22)
		var tok: String = str(current_preschool_puzzle["answer_bridge_token"])
		slot_letters[m_idx] = tok
		_bridge_world.set_slot_letters(slot_letters, m_idx, true)
		var chip_txt: String = str(current_preschool_puzzle.get("win_chip", opts[idx].get("label", tok)))
		level_words_built.append(chip_txt)
		SaveManager.record_preschool_solved()
		SaveManager.record_skill_attempt("preschool", true)
		_award_and_cross(chip_txt, 100, 10, str(opts[idx].get("label", "")))
	else:
		preschool_eliminated[idx] = true
		_last_wrong_choice_idx = idx
		mistakes_in_level += 1
		SaveManager.record_skill_attempt("preschool", false)
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("🌟", "Çok yaklaştın! Başka bir kart deneyelim!", "warn", true)
		SoundFX.speak_tr("Bir daha deneyelim!")
		_render_preschool_ui()


func _update_build_button() -> void:
	if active_subject == "logic":
		var is_sp: bool = (str(current_logic_puzzle.get("visual_type", "")) == "spatial_cubes")
		if is_bonus_bridge:
			_count_pill_lbl.text = "2× BONUS • 3D BİLSEM" if is_sp else "2× BONUS • ZEKA"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#92400E"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 99, Color("#F59F00"), 0, 2, 0.14))
		elif is_sp:
			_count_pill_lbl.text = "🧊 3D KÜP • SÜRÜKLE DÖNDÜR"
			_count_pill_lbl.add_theme_color_override("font_color", Color("#0B7285"))
			_count_pill_panel.add_theme_stylebox_override("panel", _style_box(Color("#E3FAFC"), 99, Color("#3BC9DB"), 0, 1, 0.12))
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
			if _celebration_fx != null and _stage_holder != null:
				_celebration_fx.spawn_burst(_stage_holder.get_global_rect().get_center(), 24)
			_complete_math_success()
		else:
			mistakes_in_level += 1
			SaveManager.record_skill_attempt("math", false)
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
		mistakes_in_level += 1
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
		mistakes_in_level += 1
		SaveManager.record_skill_attempt("word", false)
		combo_count = 0
		_render_hud()
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("?", "\"%s\" sözlüğümde yok. Başka kelime dene veya İpucu al!" % word, "warn", true)
		return

	is_busy = true
	if _celebration_fx != null and _stage_holder != null:
		_celebration_fx.spawn_burst(_stage_holder.get_global_rect().get_center(), 24)
	used_words_session[word] = true
	level_words_built.append(word)
	SaveManager.record_word(word)
	SaveManager.record_skill_attempt("word", true)
	var rare_count: int = WordDB.count_rare_letters(word)
	_award_and_cross(word, gap_count * 20 + rare_count * 15, gap_count * 2 + rare_count, WordDB.to_tr_lower(word))


func _complete_math_success() -> void:
	is_busy = true
	var solved: String = str(current_math_problem["solved_expr"])
	level_words_built.append(solved)
	SaveManager.record_math_solved()
	SaveManager.record_skill_attempt("math", true)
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

	var extra_tag: String = ""
	if is_blitz:
		blitz_solved += 1
		if combo_count >= 3:
			blitz_time_left += 3.0
			extra_tag += " • +3 sn!"
	_render_hud()
	_pop_control(_score_pill_panel, 0.92, 1.18)
	if combo_count >= 2:
		_pop_control(_combo_pill_panel, 0.85, 1.20)

	var praise: String = PRAISE_WORDS[randi() % PRAISE_WORDS.size()]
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
	_check_achievements()

	if is_blitz:
		await get_tree().create_timer(0.38).timeout
		if is_blitz and blitz_time_left > 0.0 and _game_screen.visible:
			_setup_current_bridge()
		return

	SoundFX.speak_tr("%s! %s" % [speak_word, praise])

	_bridge_world.trigger_crossing(
		func(step_idx: int): SoundFX.play_footstep(step_idx),
		func(): _on_bridge_crossed(),
		combo_count >= 2
	)


func _finish_blitz() -> void:
	is_blitz = false
	is_busy = true
	SaveManager.record_blitz_best(active_subject, blitz_solved)
	_check_achievements()
	SoundFX.play_level_win()
	var stars: int = 3 if blitz_solved >= 10 else (2 if blitz_solved >= 5 else 1)
	_open_win_modal(stars, true)


func _on_bridge_crossed() -> void:
	if is_endless:
		endless_streak += 1
		SaveManager.record_endless_best_for(active_subject, endless_streak)
		_check_achievements()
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
		var penalty: int = mistakes_in_level + hints_used_in_level
		var stars: int = 3 if penalty <= 2 else (2 if penalty <= 5 else 1)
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
		elif is_adaptive or is_spatial_session:
			SaveManager.add_score_and_coins(120, 30, combo_count)
			session_score += 120
			session_coins += 30
		else:
			SaveManager.record_level_stars(int(current_level["id"]), stars)
			_stars_revision += 1
			if mistakes_in_level == 0 and hints_used_in_level == 0:
				SaveManager.record_flawless_level()
				SaveManager.add_score_and_coins(50, 15, combo_count)
				session_score += 50
				session_coins += 15
		_check_achievements()
		await get_tree().create_timer(0.95).timeout
		_open_win_modal(stars, false)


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
	_pop_control(_banner_panel, 0.92, 1.03)
	banner_timer = 3.2 if auto_hide else 0.0


func _hide_banner() -> void:
	banner_timer = 0.0
	_banner_panel.visible = false


# ==================== SETTINGS TOGGLES ====================
func _set_subject(subj: String) -> void:
	SoundFX.play_ui_click()
	SaveManager.selected_subject = subj
	SaveManager.save_data_deferred()
	_render_home()


func _on_submode_a() -> void:
	SoundFX.play_ui_click()
	if SaveManager.selected_subject == "math":
		SaveManager.math_mode = "keypad"
	else:
		SaveManager.mode = "free"
	SaveManager.save_data_deferred()
	_render_home()


func _on_submode_b() -> void:
	SoundFX.play_ui_click()
	if SaveManager.selected_subject == "math":
		SaveManager.math_mode = "choices"
	else:
		SaveManager.mode = "tiles"
	SaveManager.save_data_deferred()
	_render_home()


func _set_school_tier(tier_id: String) -> void:
	SoundFX.play_ui_click()
	SaveManager.selected_tier = tier_id
	SaveManager.save_data_deferred()
	_render_home()
	call_deferred("_reveal_tier_worlds")


func _reveal_tier_worlds() -> void:
	if _academy_scroll == null or not _academy_scroll.visible:
		return
	if _academy_scroll.scroll_vertical < 150:
		if _scroll_tw != null and _scroll_tw.is_valid():
			_scroll_tw.kill()
		_scroll_tw = create_tween()
		_scroll_tw.tween_property(_academy_scroll, "scroll_vertical", 175, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_toggle_sound() -> void:
	SaveManager.sound_enabled = not SaveManager.sound_enabled
	SaveManager.save_data_deferred()
	SoundFX.sync_bgm()
	_sync_audio_buttons()
	if SaveManager.sound_enabled:
		SoundFX.play_ui_click()


func _on_toggle_bgm() -> void:
	SaveManager.bgm_enabled = not SaveManager.bgm_enabled
	SaveManager.save_data_deferred()
	SoundFX.sync_bgm()
	_sync_audio_buttons()
	SoundFX.play_ui_click()


func _sync_world_cosmetics() -> void:
	if _bridge_world != null:
		_bridge_world.set_cosmetics(SaveManager.equipped_accessory, SaveManager.equipped_bridge, SaveManager.equipped_trail)


func _on_cosmetics_changed() -> void:
	_sync_world_cosmetics()
	if _home_hero_3d != null:
		_home_hero_3d.rebuild_hero(SaveManager.selected_char, SaveManager.equipped_accessory)
		_home_hero_3d.trigger_joy_jump()
	_render_home()


func _on_profile_changed() -> void:
	_stars_revision += 1
	_hub_grid_sig = ""
	SoundFX.sync_bgm()
	if _bridge_world != null:
		_bridge_world.set_character(SaveManager.selected_char)
		_sync_world_cosmetics()
	if _home_hero_3d != null:
		_home_hero_3d.rebuild_hero(SaveManager.selected_char, SaveManager.equipped_accessory)
		_home_hero_3d.trigger_joy_jump()
	var prof: Dictionary = SaveManager.get_active_profile()
	var pref_subj: String = str(prof.get("preferred_subject", ""))
	if pref_subj in ["preschool", "logic", "math", "word"]:
		SaveManager.selected_subject = pref_subj
		_home_page = "academy"
	_hero_greet_idx = 0
	_render_home()


func _build_achievement_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_toast_panel.offset_left = 18
	_toast_panel.offset_right = -18
	_toast_panel.offset_top = _safe_pad_top + 50
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 16, Color("#F59F00"), 4, 2, 0.25))
	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_lbl.add_theme_font_size_override("font_size", 14)
	_toast_lbl.add_theme_color_override("font_color", Color("#92400E"))
	_toast_panel.add_child(_toast_lbl)
	add_child(_toast_panel)


func _check_achievements() -> void:
	var unlocked: Array[Dictionary] = AchievementData.check_and_unlock_all()
	if not unlocked.is_empty():
		_show_achievement_toast_list(unlocked)


func _show_achievement_toast_list(list: Array) -> void:
	if list.is_empty() or _toast_panel == null:
		return
	var first: Dictionary = list[0]
	var extra_txt: String = " (+%d rozet daha!)" % (list.size() - 1) if list.size() > 1 else ""
	_toast_lbl.text = "🏆 Başarım Açıldı: %s %s (+%d 🪙)%s" % [first["icon"], first["title"], int(first["reward"]), extra_txt]
	_toast_panel.visible = true
	_toast_panel.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_toast_panel, "modulate:a", 1.0, 0.22)
	_toast_timer = 3.6
	SoundFX.play_achievement()
	if _home_screen != null and _home_screen.visible:
		_render_home()


func _on_toggle_voice() -> void:
	SaveManager.voice_enabled = not SaveManager.voice_enabled
	SaveManager.save_data_deferred()
	_sync_audio_buttons()
	SoundFX.play_ui_click()
	if SaveManager.voice_enabled:
		SoundFX.speak_tr("Sesli okuma açık!")


func _on_toggle_case() -> void:
	SoundFX.play_ui_click()
	SaveManager.lowercase_mode = not SaveManager.lowercase_mode
	SaveManager.save_data_deferred()
	_bridge_world.set_lowercase_mode(SaveManager.lowercase_mode)
	_render_hud()
	_render_input_area()


func _on_toggle_layout() -> void:
	SoundFX.play_ui_click()
	SaveManager.kb_layout = "q" if SaveManager.kb_layout == "abc" else "abc"
	SaveManager.save_data_deferred()
	_render_hud()
	_render_keyboard()


func _on_toggle_math_mode() -> void:
	if is_busy:
		return
	SoundFX.play_ui_click()
	SaveManager.math_mode = "choices" if SaveManager.math_mode == "keypad" else "keypad"
	SaveManager.save_data_deferred()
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
	_win_card = card
	card.resized.connect(func(): card.pivot_offset = card.size * 0.5)
	card.custom_minimum_size = Vector2(520, 0)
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

	_win_star_panels.clear()
	_win_star_lbls.clear()
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 14)
	for si in range(3):
		var sp := PanelContainer.new()
		sp.custom_minimum_size = Vector2(72, 72)
		sp.resized.connect(func(): sp.pivot_offset = sp.size * 0.5)
		sp.add_theme_stylebox_override("panel", _style_box(Color("#F1F5F9"), 22, Color("#CBD5E1"), 4, 2, 0.12))
		var sl := Label.new()
		sl.text = "☆"
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sl.add_theme_font_size_override("font_size", 42)
		sl.add_theme_color_override("font_color", Color("#94A3B8"))
		sp.add_child(sl)
		stars_row.add_child(sp)
		_win_star_panels.append(sp)
		_win_star_lbls.append(sl)
	vb.add_child(stars_row)

	_win_balloon_hint_lbl = Label.new()
	_win_balloon_hint_lbl.text = "🎈 Balonlara dokunup patlat, ekstra +1 🪙 kazan!"
	_win_balloon_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_balloon_hint_lbl.add_theme_font_size_override("font_size", 12)
	_win_balloon_hint_lbl.add_theme_color_override("font_color", Color("#0CA678"))
	vb.add_child(_win_balloon_hint_lbl)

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

	_win_share_btn = _make_3d_button("📋 Skoru Kopyala & Paylaş", Color("#E7F5FF"), Color("#74C0FC"), Color("#1864AB"), 14, 14, 42)
	_win_share_btn.pressed.connect(_on_share_win_card)
	vb.add_child(_win_share_btn)

	_win_next_btn = _make_3d_button("SONRAKİ BÖLÜM →", Color("#0CA678"), Color("#087F5B"), Color.WHITE, 18, 16, 54)
	_win_next_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		if _celebration_fx != null:
			_celebration_fx.clear_all()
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
		if _celebration_fx != null:
			_celebration_fx.clear_all()
		_modal_win.visible = false
		if int(current_level.get("id", 0)) <= -400:
			_start_blitz(active_subject)
		elif is_spatial_session:
			_start_spatial_3d()
		elif is_adaptive:
			_on_adaptive_training_requested(_adaptive_skill_meta)
		elif is_daily:
			_start_daily(active_subject)
		else:
			_start_level(int(current_level["id"]), active_subject)
	)
	var home := _make_3d_button("Ana Menü", Color.WHITE, Color("#CBD5E1"), Color("#334155"), 15, 14, 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(func():
		SoundFX.play_ui_click()
		if _celebration_fx != null:
			_celebration_fx.clear_all()
		_modal_win.visible = false
		_show_screen("home")
	)
	row.add_child(rep)
	row.add_child(home)
	vb.add_child(row)


func _on_share_win_card() -> void:
	SoundFX.play_ui_click()
	var date_s: String = Time.get_date_string_from_system()
	var blocks: String = "🟩".repeat(mini(level_words_built.size(), 10))
	if blocks == "":
		blocks = "🌉"
	var card_txt: String = "🧠 ZekaKöprü 3D (%s)\n%s\n%s | 🔥 Seri: %d gün | 🪙 +%d" % [
		date_s,
		_win_title_lbl.text,
		blocks,
		SaveManager.daily_streak,
		session_coins
	]
	DisplayServer.clipboard_set(card_txt)
	_win_share_btn.text = "✓ Panoya Kopyalandı!"


func _open_win_modal(stars: int, was_blitz: bool = false) -> void:
	_win_share_btn.text = "📋 Skoru Kopyala & Paylaş"
	if was_blitz:
		_win_title_lbl.text = "⚡ Süre Doldu! %d Soru Çözdün!" % blitz_solved
		_win_sub_lbl.text = "Hız Turu Rekorun: %d soru" % SaveManager.get_blitz_best_for(active_subject)
	elif is_daily:
		_win_title_lbl.text = "Günlük Egzersiz Tamam!"
		var fz_note: String = " • 🧊 Seri Koruyucu aktif oldu!" if SaveManager.last_streak_saved_by_freeze else ""
		_win_sub_lbl.text = "Günlük Seri: %d gün%s" % [SaveManager.daily_streak, fz_note]
	elif is_spatial_session:
		_win_title_lbl.text = "🧊 3D BİLSEM Turu Tamam!"
		_win_sub_lbl.text = "3D mekânsal zeka antrenmanı +30 🪙 bonus!"
	elif is_adaptive:
		_win_title_lbl.text = "🎯 Kişisel Antrenman Tamam!"
		_win_sub_lbl.text = "Zayıf konun güçlendi +30 🪙 bonus!"
	else:
		_win_title_lbl.text = "%s Tamam!" % current_level["title"]
		var flaw_txt: String = " • 💎 Kusursuz (+15 🪙)!" if (mistakes_in_level == 0 and hints_used_in_level == 0) else ""
		_win_sub_lbl.text = "%s köprülerini geçtin!%s" % [current_world["name"], flaw_txt]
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
	_win_next_btn.visible = (not is_daily) and (not was_blitz) and (not is_adaptive) and (not is_spatial_session) and (_get_next_id_for_active() > 0)
	_modal_win.visible = true
	_modal_win.modulate = Color(1, 1, 1, 0)
	var tw: Tween = create_tween()
	tw.tween_property(_modal_win, "modulate:a", 1.0, 0.18)

	# Elastic win card pop-in
	if _win_card != null:
		_win_card.pivot_offset = _win_card.size * 0.5
		_win_card.scale = Vector2(0.74, 0.74)
		var ctw: Tween = _win_card.create_tween()
		ctw.tween_property(_win_card, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Reset 3 star badges to unlit state, then reveal sequentially with chimes & bursts
	var empty_sb: StyleBoxFlat = _style_box(Color("#F1F5F9"), 22, Color("#CBD5E1"), 4, 2, 0.10)
	for i in range(_win_star_panels.size()):
		var sp: PanelContainer = _win_star_panels[i]
		var sl: Label = _win_star_lbls[i]
		sp.add_theme_stylebox_override("panel", empty_sb)
		sl.text = "☆"
		sl.add_theme_color_override("font_color", Color("#94A3B8"))
		sp.pivot_offset = sp.size * 0.5
		sp.scale = Vector2(0.35, 0.35)
		var is_earned: bool = (i < stars)
		var stw: Tween = sp.create_tween()
		stw.tween_interval(0.16 + float(i) * 0.22)
		stw.tween_callback(func():
			if not _modal_win.visible:
				return
			sp.pivot_offset = sp.size * 0.5
			if is_earned:
				sp.add_theme_stylebox_override("panel", _style_box(Color("#FFF3BF"), 22, Color("#F59F00"), 4, 2, 0.18))
				sl.text = "★"
				sl.add_theme_color_override("font_color", Color("#F59F00"))
				SoundFX.play_star_pop(i)
				if _celebration_fx != null:
					_celebration_fx.spawn_burst(sp.get_global_rect().get_center(), 14)
		)
		if is_earned:
			stw.tween_property(sp, "scale", Vector2(1.26, 1.26), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			stw.tween_property(sp, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			stw.tween_property(sp, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Full-screen confetti shower & poppable celebration balloons
	if _celebration_fx != null:
		_celebration_fx.clear_all()
		_celebration_fx.start_victory(_win_card)

	# Warm Turkish voice praise (no emojis for TTS)
	if stars >= 3:
		SoundFX.speak_tr("Yaşasın! Üç yıldız kazandın! Harikasın!")
	elif stars == 2:
		SoundFX.speak_tr("Aferin sana! Bölümü başarıyla tamamladın!")
	else:
		SoundFX.speak_tr("Tebrikler! Köprüleri geçtin!")


func _build_chars_modal() -> void:
	_modal_chars = _make_modal_overlay()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_chars.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(760, 440)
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
	chars_scroll.scroll_deadzone = 8
	chars_scroll.custom_minimum_size = Vector2(720, 340)
	chars_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(chars_scroll)

	_chars_grid = GridContainer.new()
	_chars_grid.columns = 4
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
		var unlocked: bool = SaveManager.is_character_unlocked(cid, req)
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
				SoundFX.play_hero_cheer()
				SaveManager.selected_char = cid
				SaveManager.save_data()
				_bridge_world.set_character(cid)
				if _home_hero_3d != null:
					_home_hero_3d.rebuild_hero(cid, SaveManager.equipped_accessory)
					_home_hero_3d.trigger_joy_jump()
				_render_home()
				_open_chars_modal()
			)
		_chars_grid.add_child(btn)
	_make_scroll_children_pass(_chars_grid)
	_modal_chars.visible = true
	_modal_chars.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_modal_chars, "modulate:a", 1.0, 0.16)
