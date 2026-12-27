extends Control

## ZekaKöprü 3D — BilsemPlus-Grade 5-Tab Portrait Mobile App (Okul Öncesi – 12. Sınıf)
## Preserves 100% of existing engines: LogicData, MathGenerator, WordDB, PreschoolData,
## Spatial3DData, BridgeWorld3D, ShopData, AchievementData, SoundFX, CelebrationFX, SaveManager.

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

const PRAISE_CLIP_IDS: Array[String] = [
	"harika", "supersin", "muhtesem", "aferin_sana", "cok_zekice", "sahane"
]

const ACADEMY_SHORT: Array[Dictionary] = [
	{"id": "logic", "label": "Mantık", "color": "#6C5CE7"},
	{"id": "math", "label": "Mat.", "color": "#12B886"},
	{"id": "word", "label": "Kelime", "color": "#F08C00"},
	{"id": "preschool", "label": "Okul Ö.", "color": "#FF5D8F"}
]

const ARENA_OPPONENTS: Array[Dictionary] = [
	{"id": "owl", "name": "Baykuş Bilge", "avatar": "avatar_owl.svg"},
	{"id": "fox", "name": "Tilki Pati", "avatar": "avatar_fox.svg"},
	{"id": "panda", "name": "Panda Pofuduk", "avatar": "avatar_panda.svg"},
	{"id": "bunny", "name": "Tavşan Zıpzıp", "avatar": "avatar_bunny.svg"},
	{"id": "penguin", "name": "Penguen Buzul", "avatar": "avatar_penguin.svg"},
	{"id": "cat", "name": "Kedi Pamuk", "avatar": "avatar_cat.svg"},
	{"id": "robot", "name": "Robot Zeka", "avatar": "avatar_robot.svg"},
	{"id": "dragon", "name": "Ejderha Alev", "avatar": "avatar_dragon.svg"}
]

# Session State
var active_subject: String = "logic"   # "logic" | "math" | "word" | "preschool"
var is_endless: bool = false
var is_daily: bool = false
var is_blitz: bool = false
var is_adaptive: bool = false
var is_spatial_session: bool = false
var is_arena: bool = false
var is_iq_test: bool = false
var is_cognitive_game: bool = false
var active_cog_id: String = ""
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
var correct_in_session: int = 0
var current_hint: Dictionary = {}
var tile_bank: Array[Dictionary] = []
var is_busy: bool = false
var endless_streak: int = 0
var blitz_time_left: float = 60.0
var blitz_solved: int = 0
var blitz_last_sec: int = 60
var session_timer_left: float = 0.0
var session_timer_total: float = 0.0
var combo_count: int = 0
var question_mistakes: int = 0
var session_score: int = 0
var session_coins: int = 0
var session_trophies: int = 0
var session_penalty_coins: int = 0
var session_penalty_xp: int = 0
var session_penalty_trophies: int = 0
var banner_timer: float = 0.0
var _toast_timer: float = 0.0
var _drag_active: bool = false
var _study_flush_timer: float = 0.0

# Arena 1v1 Duel State
var arena_mode: String = "bot" # "live" | "ghost" | "bot"
var arena_match_id: String = ""
var arena_match_seed: int = 0
var arena_pregen_puzzles: Array[Dictionary] = []
var arena_start_ms: int = 0
var arena_step_times_ms: Array[int] = []
var arena_ghost_times: Array[int] = []
var arena_ghost_next_idx: int = 0
var arena_opp_done: bool = false
var arena_opp_trophies: int = 0
var arena_player_score: int = 0
var arena_opp_score: int = 0
var arena_opp_name: String = "Baykuş Bilge"
var arena_opp_avatar: String = "avatar_owl.svg"
var arena_opp_timer: float = 8.5
var _arena_session_token: int = 0

# Subject Puzzle States
var current_math_problem: Dictionary = {}
var math_input_str: String = ""
var math_missing_idx: int = 4
var math_hint_shown: bool = false
var math_eliminated: Dictionary = {}

var current_preschool_puzzle: Dictionary = {}
var preschool_hint_stage: int = 0
var preschool_eliminated: Dictionary = {}
var preschool_highlight_idx: int = -1
var used_preschool_keys: Dictionary = {}

var current_logic_puzzle: Dictionary = {}
var logic_hint_shown: bool = false
var logic_eliminated: Dictionary = {}
var used_logic_keys: Dictionary = {}

# Theme & Safe Area
var _font_bold: Font
var _font_reg: Font
var _app_theme: Theme
var _safe_pad_top: int = 16
var _safe_pad_bottom: int = 18
var _safe_pad_left: int = 14
var _safe_pad_right: int = 14
var _bottom_nav_h: int = 96
var _last_back_ticks_ms: int = 0
var _ui_pulse_time: float = 0.0
var _last_wrong_choice_idx: int = -1
var _stars_revision: int = 0

# Shell Screens
var _home_screen: Control
var _active_tab: int = 0  # 0=Harita, 1=Denemeler, 2=Yarışmalar, 3=Bilişsel, 4=Profil
var _map_page: Control
var _world_map_ui: WorldMapUI
var _map_top_overlay: VBoxContainer
var _map_avatar_holder: Control
var _map_name_lbl: Label
var _map_tier_lbl: Label
var _map_stars_lbl: Label
var _map_trophy_lbl: Label
var _map_coins_lbl: Label
var _goal_count_lbl: Label
var _goal_sub_lbl: Label
var _goal_segs: Array[Panel] = []
var _goal_gift_btn: Button
var _map_acad_btns: Dictionary = {}

var _home_tabs_ui: HomeTabsUI
var _bottom_nav_panel: PanelContainer
var _nav_items: Array[Dictionary] = []
var _nav_avatar_holder: Control
var _level_intro_ui: LevelIntroUI

# Game Screen (Image 8 Portrait Aesthetic)
var _game_screen: Control
var _game_bg_rect: ColorRect
var _game_margin: MarginContainer
var _game_progress_bar: ProgressBar
var _game_timer_lbl: Label
var _game_dots_hbox: HBoxContainer
var _game_hud_title_lbl: Label
var _game_sound_btn: Button
var _game_hint_btn: Button
var _game_speak_btn: Button
var _game_case_btn: Button
var _game_layout_btn: Button
var _game_math_mode_btn: Button
var _arena_bar: PanelContainer
var _arena_bar_progress: ProgressBar
var _arena_p_lbl: Label
var _arena_o_lbl: Label
var _stage_frame: PanelContainer
var _stage_world_chip: PanelContainer
var _stage_world_chip_lbl: Label
var _subvp_container: SubViewportContainer
var _subvp: SubViewport
var _bridge_world: Node3D
var _combo_pill_panel: PanelContainer
var _combo_pill_lbl: Label
var _banner_panel: PanelContainer
var _banner_emoji_lbl: Label
var _banner_text_lbl: Label
var _act_panel: PanelContainer
var _build_btn: Button
var _clear_btn: Button
var _dock_panel: PanelContainer
var _dock_stack: VBoxContainer
var _keyboard_box: VBoxContainer
var _tilebank_box: VBoxContainer
var _math_keypad_box: VBoxContainer
var _math_choices_box: VBoxContainer
var _preschool_box: VBoxContainer
var _logic_box: VBoxContainer

# Modals
var _extra_modals: ExtraModals
var _onboarding_ui: OnboardingUI
var _celebration_fx: CelebrationFX
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _match_overlay: Control
var _match_title_lbl: Label
var _match_badge_lbl: Label
var _match_me_av_holder: Control
var _match_opp_lbl: Label
var _match_opp_av_holder: Control
var _match_cancel_btn: Button

var _modal_win: Control
var _win_card: PanelContainer
var _win_title_lbl: Label
var _win_sub_lbl: Label
var _win_star_panels: Array[PanelContainer] = []
var _win_star_lbls: Array[Label] = []
var _win_balloon_hint_lbl: Label
var _win_reward_lbl: Label
var _win_summary_pill: PanelContainer
var _win_summary_lbl: Label
var _win_list_title_lbl: Label
var _win_words_flow: HFlowContainer
var _win_next_btn: Button
var _win_share_btn: Button
var _win_shop_btn: Button

var _modal_chars: Control
var _chars_grid: GridContainer

var _modal_settings: Control
var _settings_vbox: VBoxContainer


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)
	_setup_theme()
	_compute_safe_area()
	_build_home_screen()
	_build_game_screen()
	_build_matchmaking_overlay()
	_build_win_modal()
	_build_chars_modal()
	_build_settings_modal()

	_level_intro_ui = LevelIntroUI.new()
	_level_intro_ui.setup(_font_bold, _font_reg, _safe_pad_top, _safe_pad_bottom)
	_level_intro_ui.start_pressed.connect(_on_level_intro_start)
	_level_intro_ui.back_pressed.connect(func(): _sync_3d_viewports())
	add_child(_level_intro_ui)

	_extra_modals = ExtraModals.new()
	_extra_modals.setup(_font_bold, _font_reg, _safe_pad_top, _safe_pad_bottom)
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

	ArenaNetwork.match_status_changed.connect(_on_arena_status_changed)
	ArenaNetwork.match_found.connect(_on_arena_match_found)
	ArenaNetwork.opponent_updated.connect(_on_arena_opponent_updated)
	ArenaNetwork.match_cancelled.connect(_on_arena_match_cancelled)

	_celebration_fx = CelebrationFX.new()
	_celebration_fx.setup(_font_bold)
	_celebration_fx.balloon_popped.connect(_on_celebration_balloon_popped)
	add_child(_celebration_fx)

	_sync_world_cosmetics()
	if get_viewport() != null:
		get_viewport().size_changed.connect(_on_viewport_resized)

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
		_switch_home_tab(0)
		_show_screen("home")

	call_deferred("_on_viewport_resized")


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
	elif _modal_settings != null and _modal_settings.visible:
		_modal_settings.visible = false
		SoundFX.play_ui_click()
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
	elif _level_intro_ui != null and _level_intro_ui.visible:
		_level_intro_ui.visible = false
		SoundFX.play_ui_click()
	elif _match_overlay != null and _match_overlay.visible:
		if ArenaNetwork.is_searching():
			ArenaNetwork.cancel_matchmaking()
		SoundFX.play_ui_click()
	elif _game_screen != null and _game_screen.visible:
		_cancel_active_game()
		SoundFX.play_ui_click()
	elif _active_tab != 0:
		_switch_home_tab(0)
		SoundFX.play_ui_click()
	else:
		get_tree().quit()


func _process(delta: float) -> void:
	_ui_pulse_time += delta
	_pulse_cta_button(_build_btn, _game_screen != null and _game_screen.visible and _build_btn != null and _build_btn.visible and not _build_btn.disabled and not is_busy, 0.022, delta)
	_pulse_cta_button(_win_next_btn, _modal_win != null and _modal_win.visible and _win_next_btn != null and _win_next_btn.visible, 0.020, delta)

	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0 and _banner_panel != null:
			_banner_panel.visible = false

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false

	var in_game: bool = (_game_screen != null and _game_screen.visible and not _modal_win.visible and (_match_overlay == null or not _match_overlay.visible))
	if in_game:
		SaveManager.add_study_seconds(delta)
		_study_flush_timer += delta
		if _study_flush_timer >= 15.0:
			_study_flush_timer = 0.0
			SaveManager.save_data_deferred()

	if in_game and is_blitz:
		blitz_time_left = maxf(0.0, blitz_time_left - delta)
		var sec_i: int = int(ceil(blitz_time_left))
		if sec_i != blitz_last_sec:
			blitz_last_sec = sec_i
			if sec_i <= 5 and sec_i > 0:
				SoundFX.play_tick()
		if _game_progress_bar != null:
			_game_progress_bar.max_value = 60.0
			_game_progress_bar.value = blitz_time_left
		if _game_timer_lbl != null:
			_game_timer_lbl.text = "⏱ %02d:%02d" % [sec_i / 60, sec_i % 60]
		if blitz_time_left <= 0.0:
			_finish_blitz()

	elif in_game and session_timer_total > 0.0 and not is_busy:
		session_timer_left = maxf(0.0, session_timer_left - delta)
		var s_left: int = int(ceil(session_timer_left))
		if _game_progress_bar != null:
			_game_progress_bar.max_value = session_timer_total
			_game_progress_bar.value = session_timer_left
		if _game_timer_lbl != null:
			_game_timer_lbl.text = "⏱ %02d:%02d" % [s_left / 60, s_left % 60]

	if in_game and is_arena:
		if arena_mode == "ghost":
			var elapsed_now: int = Time.get_ticks_msec() - arena_start_ms
			while arena_ghost_next_idx < arena_ghost_times.size() and elapsed_now >= arena_ghost_times[arena_ghost_next_idx]:
				arena_ghost_next_idx += 1
				arena_opp_score = mini(5, arena_opp_score + 1)
				_update_arena_bar()
				_show_banner("👻", "%s puan aldı! Hızlan!" % arena_opp_name, "warn", true)
				SoundFX.play_wobble()
		elif arena_mode == "bot" and not is_busy:
			arena_opp_timer -= delta
			if arena_opp_timer <= 0.0:
				arena_opp_timer = randf_range(7.2, 10.8)
				if randf() < 0.72:
					arena_opp_score += 1
					_update_arena_bar()
					_show_banner("🤖", "%s hızlı davrandı! Sıradaki soruyu kap!" % arena_opp_name, "warn", true)
					SoundFX.play_wobble()


func _unhandled_key_input(event: InputEvent) -> void:
	if _game_screen == null or not _game_screen.visible or is_busy:
		return
	if _modal_win.visible or _modal_chars.visible or _modal_settings.visible or (_extra_modals != null and _extra_modals.is_any_open()):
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
	_safe_pad_top = 14
	_safe_pad_bottom = 12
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
		if win_size.x > 0 and safe.size.x > 0:
			var sx: float = vp_w / float(win_size.x)
			_safe_pad_left = maxi(14, int(float(safe.position.x) * sx) + 4)
			_safe_pad_right = maxi(14, int(float(win_size.x - (safe.position.x + safe.size.x)) * sx) + 4)
		if win_size.y > 0:
			var sy: float = vp_h / float(win_size.y)
			var top_px: int = maxi(safe.position.y if safe.size.y > 0 else 0, usable.position.y if usable.size.y > 0 else 0)
			_safe_pad_top = maxi(18, int(float(top_px) * sy) + 6)
			var bot_safe_px: int = (win_size.y - (safe.position.y + safe.size.y)) if safe.size.y > 0 else 0
			var bot_usable_px: int = 0
			if screen_size.y > 0 and usable.size.y > 0 and win_size.y >= screen_size.y - 4:
				bot_usable_px = screen_size.y - (usable.position.y + usable.size.y)
			var bot_px: int = maxi(bot_safe_px, bot_usable_px)
			_safe_pad_bottom = maxi(16, int(float(bot_px) * sy) + 8)


func _on_viewport_resized() -> void:
	_compute_safe_area()
	if _map_top_overlay != null:
		_map_top_overlay.offset_top = _safe_pad_top + 6
		_map_top_overlay.offset_left = maxi(14, _safe_pad_left)
		_map_top_overlay.offset_right = -maxi(14, _safe_pad_right)
	if _world_map_ui != null:
		_world_map_ui.set_top_bottom_padding(float(_safe_pad_top + 230), float(_bottom_nav_h + _safe_pad_bottom + 24))
	if _home_tabs_ui != null:
		_home_tabs_ui.set_safe_area(_safe_pad_top, _safe_pad_bottom, _bottom_nav_h)
	if _level_intro_ui != null:
		_level_intro_ui.set_safe_area(_safe_pad_top, _safe_pad_bottom)
	if _bottom_nav_panel != null:
		var bsb: StyleBoxFlat = _bottom_nav_panel.get_theme_stylebox("panel") as StyleBoxFlat
		if bsb != null:
			bsb.content_margin_bottom = maxi(8, _safe_pad_bottom)
	if _game_margin != null:
		_game_margin.add_theme_constant_override("margin_top", _safe_pad_top + 6)
		_game_margin.add_theme_constant_override("margin_bottom", _safe_pad_bottom + 10)
	if _bridge_world != null:
		_bridge_world.update_camera_for_viewport()


func _pulse_cta_button(btn: Button, should_pulse: bool, amp: float, delta: float) -> void:
	if btn == null or bool(btn.get_meta("_pressed_down", false)):
		return
	if should_pulse and btn.is_visible_in_tree():
		btn.pivot_offset = btn.size * 0.5
		btn.scale = Vector2.ONE * (1.0 + sin(_ui_pulse_time * 3.4) * amp)
	elif btn.scale != Vector2.ONE:
		btn.scale = btn.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))


func _pop_control(ctrl: Control, start_sc: float = 0.90, overshoot: float = 1.05) -> void:
	if ctrl == null:
		return
	ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.scale = Vector2(start_sc, start_sc)
	var tw: Tween = ctrl.create_tween()
	tw.tween_property(ctrl, "scale", Vector2(overshoot, overshoot), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _animate_choice_card(btn: Button, idx: int, is_fresh: bool, is_just_wrong: bool) -> void:
	btn.resized.connect(func(): btn.pivot_offset = btn.size * 0.5)
	btn.pivot_offset = btn.size * 0.5
	if is_fresh:
		btn.scale = Vector2(0.86, 0.86)
		var tw: Tween = btn.create_tween()
		tw.tween_interval(float(idx) * 0.04)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif is_just_wrong:
		var tw: Tween = btn.create_tween()
		tw.tween_property(btn, "rotation", -0.045, 0.05)
		tw.tween_property(btn, "rotation", 0.045, 0.06)
		tw.tween_property(btn, "rotation", -0.022, 0.05)
		tw.tween_property(btn, "rotation", 0.0, 0.05)


func _make_3d_button(text: String, bg: Color, bottom: Color, text_col: Color, font_size: int = 16, radius: int = 16, min_h: int = 46) -> Button:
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
	b.add_theme_color_override("font_disabled_color", Color("#8E8DA0"))
	var nsb := UITheme.card_box(bg, radius, bottom, 1, 4, 10, 6)
	nsb.border_width_bottom = 3
	var hsb: StyleBoxFlat = nsb.duplicate()
	hsb.bg_color = bg.lightened(0.05)
	var psb: StyleBoxFlat = nsb.duplicate()
	psb.bg_color = bg.darkened(0.07)
	psb.border_width_bottom = 1
	var dsb: StyleBoxFlat = nsb.duplicate()
	dsb.bg_color = Color("#ECEBF4")
	dsb.border_color = Color("#D8D6E6")
	dsb.shadow_size = 0
	b.add_theme_stylebox_override("normal", nsb)
	b.add_theme_stylebox_override("hover", hsb)
	b.add_theme_stylebox_override("pressed", psb)
	b.add_theme_stylebox_override("disabled", dsb)
	CelebrationFX.attach_button_juice(b)
	return b


# ==================== HOME SHELL: 5 TABS + PERSISTENT BOTTOM NAV ====================
func _build_home_screen() -> void:
	_home_screen = Control.new()
	_home_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_home_screen)

	# TAB 0: Lush Full-Bleed Vertical Adventure Map (Image 5!)
	_map_page = Control.new()
	_map_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	_home_screen.add_child(_map_page)

	_world_map_ui = WorldMapUI.new()
	_world_map_ui.setup(_font_bold)
	_world_map_ui.set_top_bottom_padding(float(_safe_pad_top + 230), float(_bottom_nav_h + _safe_pad_bottom + 24))
	_world_map_ui.level_selected.connect(_on_map_level_tapped)
	_world_map_ui.locked_step_tapped.connect(_on_locked_step_tapped)
	_world_map_ui.burst_requested.connect(func(pos: Vector2, cnt: int):
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(pos, cnt)
	)
	_map_page.add_child(_world_map_ui)

	# Floating Overlays on top of Tab 0 Map
	_map_top_overlay = VBoxContainer.new()
	_map_top_overlay.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_map_top_overlay.offset_left = maxi(14, _safe_pad_left)
	_map_top_overlay.offset_right = -maxi(14, _safe_pad_right)
	_map_top_overlay.offset_top = _safe_pad_top + 6
	_map_top_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_top_overlay.add_theme_constant_override("separation", 10)
	_map_page.add_child(_map_top_overlay)

	# 1) Floating White Top Status Pill (Image 5 top bar!)
	var status_pill := PanelContainer.new()
	status_pill.add_theme_stylebox_override("panel", UITheme.card_box(Color(1, 1, 1, 0.96), 999, UITheme.BORDER_LIGHT, 1, 14, 14, 9))
	var shb := HBoxContainer.new()
	shb.alignment = BoxContainer.ALIGNMENT_CENTER
	shb.add_theme_constant_override("separation", 10)

	var av_tap := Button.new()
	av_tap.flat = true
	av_tap.focus_mode = Control.FOCUS_NONE
	av_tap.custom_minimum_size = Vector2(44, 44)
	av_tap.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	av_tap.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	av_tap.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	av_tap.pressed.connect(func():
		SoundFX.play_ui_click()
		_switch_home_tab(4)
	)
	_map_avatar_holder = Control.new()
	_map_avatar_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_avatar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	av_tap.add_child(_map_avatar_holder)
	shb.add_child(av_tap)

	var name_vb := VBoxContainer.new()
	name_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_vb.add_theme_constant_override("separation", 0)
	_map_name_lbl = Label.new()
	_map_name_lbl.clip_text = true
	_map_name_lbl.add_theme_font_override("font", _font_bold)
	_map_name_lbl.add_theme_font_size_override("font_size", 16)
	_map_name_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	_map_tier_lbl = Label.new()
	_map_tier_lbl.add_theme_font_override("font", _font_reg)
	_map_tier_lbl.add_theme_font_size_override("font_size", 12)
	_map_tier_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	name_vb.add_child(_map_name_lbl)
	name_vb.add_child(_map_tier_lbl)
	shb.add_child(name_vb)

	# Metric 1: Stars
	var m_st := HBoxContainer.new()
	m_st.add_theme_constant_override("separation", 4)
	m_st.add_child(GlossyIcons.create("star_gold", Vector2(22, 22)))
	_map_stars_lbl = Label.new()
	_map_stars_lbl.add_theme_font_override("font", _font_bold)
	_map_stars_lbl.add_theme_font_size_override("font_size", 15)
	_map_stars_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	m_st.add_child(_map_stars_lbl)
	shb.add_child(m_st)

	# Metric 2: Trophies
	var m_tr := HBoxContainer.new()
	m_tr.add_theme_constant_override("separation", 4)
	m_tr.add_child(GlossyIcons.create("trophy_gold", Vector2(22, 22)))
	_map_trophy_lbl = Label.new()
	_map_trophy_lbl.add_theme_font_override("font", _font_bold)
	_map_trophy_lbl.add_theme_font_size_override("font_size", 15)
	_map_trophy_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	m_tr.add_child(_map_trophy_lbl)
	shb.add_child(m_tr)

	# Metric 3: Coins (tappable to open Shop)
	var c_btn := Button.new()
	c_btn.flat = true
	c_btn.focus_mode = Control.FOCUS_NONE
	c_btn.custom_minimum_size = Vector2(56, 34)
	c_btn.add_theme_stylebox_override("normal", UITheme.flat_pill(UITheme.PILL_GOLD_BG, Color.TRANSPARENT, 0, 8, 4))
	c_btn.add_theme_stylebox_override("hover", UITheme.flat_pill(Color("#FFE8A3"), Color.TRANSPARENT, 0, 8, 4))
	c_btn.add_theme_stylebox_override("pressed", UITheme.flat_pill(Color("#FFE082"), Color.TRANSPARENT, 0, 8, 4))
	c_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_extra_modals.open_shop()
	)
	_map_coins_lbl = Label.new()
	_map_coins_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_coins_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_coins_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_map_coins_lbl.add_theme_font_override("font", _font_bold)
	_map_coins_lbl.add_theme_font_size_override("font_size", 12)
	_map_coins_lbl.add_theme_color_override("font_color", UITheme.PILL_GOLD_FG)
	c_btn.add_child(_map_coins_lbl)
	shb.add_child(c_btn)

	status_pill.add_child(shb)
	_map_top_overlay.add_child(status_pill)

	# 2) Floating White "Günlük hedef" Card (Image 5!)
	var goal_card := PanelContainer.new()
	goal_card.add_theme_stylebox_override("panel", UITheme.card_box(Color("#FFFBF0"), 24, Color("#EFE8D8"), 1, 14, 14, 12))
	var ghb := HBoxContainer.new()
	ghb.alignment = BoxContainer.ALIGNMENT_CENTER
	ghb.add_theme_constant_override("separation", 12)

	var mascot_wrap := CenterContainer.new()
	mascot_wrap.add_child(GlossyIcons.create("star_gold", Vector2(40, 40)))
	ghb.add_child(mascot_wrap)

	var gvb := VBoxContainer.new()
	gvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gvb.add_theme_constant_override("separation", 5)
	var g_top := HBoxContainer.new()
	var gt := Label.new()
	gt.text = "✨ Günlük hedef"
	gt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gt.add_theme_font_override("font", _font_bold)
	gt.add_theme_font_size_override("font_size", 16)
	gt.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	_goal_count_lbl = Label.new()
	_goal_count_lbl.text = "0/3"
	_goal_count_lbl.add_theme_font_override("font", _font_reg)
	_goal_count_lbl.add_theme_font_size_override("font_size", 14)
	_goal_count_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	g_top.add_child(gt)
	g_top.add_child(_goal_count_lbl)
	gvb.add_child(g_top)

	var seg_row := HBoxContainer.new()
	seg_row.add_theme_constant_override("separation", 4)
	_goal_segs.clear()
	for si in range(3):
		var sp := Panel.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.custom_minimum_size = Vector2(0, 10)
		sp.add_theme_stylebox_override("panel", UITheme.flat_pill(Color("#EAE3D2")))
		seg_row.add_child(sp)
		_goal_segs.append(sp)
	gvb.add_child(seg_row)

	_goal_sub_lbl = Label.new()
	_goal_sub_lbl.text = "3 etkinlik daha bitir, hediyeni aç."
	_goal_sub_lbl.add_theme_font_override("font", _font_reg)
	_goal_sub_lbl.add_theme_font_size_override("font_size", 12)
	_goal_sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	gvb.add_child(_goal_sub_lbl)
	ghb.add_child(gvb)

	_goal_gift_btn = Button.new()
	_goal_gift_btn.flat = true
	_goal_gift_btn.focus_mode = Control.FOCUS_NONE
	_goal_gift_btn.custom_minimum_size = Vector2(48, 48)
	_goal_gift_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_goal_gift_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_goal_gift_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	_goal_gift_btn.add_child(GlossyIcons.create("gift_box", Vector2(44, 44)))
	_goal_gift_btn.pressed.connect(_on_claim_daily_gift)
	CelebrationFX.attach_button_juice(_goal_gift_btn)
	ghb.add_child(_goal_gift_btn)

	goal_card.add_child(ghb)
	_map_top_overlay.add_child(goal_card)

	# 3) Floating Academy & World Switcher Controls (Bold, Large & Tactile)
	var ctrl_row := HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	_map_acad_btns.clear()
	for ac in ACADEMY_SHORT:
		var aid: String = str(ac["id"])
		var ab := Button.new()
		ab.text = str(ac["label"])
		ab.focus_mode = Control.FOCUS_NONE
		ab.custom_minimum_size = Vector2(0, 44)
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.add_theme_font_override("font", _font_bold)
		ab.add_theme_font_size_override("font_size", 15)
		ab.pressed.connect(func():
			SoundFX.play_ui_click()
			SaveManager.selected_subject = aid
			SaveManager.save_data_deferred()
			_render_map_tab()
		)
		CelebrationFX.attach_button_juice(ab)
		ctrl_row.add_child(ab)
		_map_acad_btns[aid] = ab
	_map_top_overlay.add_child(ctrl_row)

	# TABS 1–4: HomeTabsUI
	_home_tabs_ui = HomeTabsUI.new()
	_home_tabs_ui.setup(_font_bold, _font_reg, _safe_pad_top, _safe_pad_bottom)
	_home_tabs_ui.start_daily.connect(func(): _open_special_intro("daily"))
	_home_tabs_ui.start_adaptive.connect(func(): _open_special_intro("adaptive"))
	_home_tabs_ui.start_arena.connect(func(): _start_arena())
	_home_tabs_ui.start_blitz.connect(func(): _start_blitz(SaveManager.selected_subject))
	_home_tabs_ui.start_iq_test.connect(func(): _open_special_intro("iq"))
	_home_tabs_ui.start_cognitive_game.connect(func(gid: String): _open_cognitive_intro(gid))
	_home_tabs_ui.start_endless.connect(func(subj: String): _start_endless(subj))
	_home_tabs_ui.switch_map_academy.connect(func(subj: String):
		SaveManager.selected_subject = subj
		SaveManager.save_data_deferred()
		_switch_home_tab(0)
	)
	_home_tabs_ui.open_shop.connect(func(): _extra_modals.open_shop())
	_home_tabs_ui.open_chars.connect(func(): _open_chars_modal())
	_home_tabs_ui.open_achievements.connect(func(): _extra_modals.open_achievements())
	_home_tabs_ui.open_profiles.connect(func(): _extra_modals.open_profile("profiles"))
	_home_tabs_ui.open_settings.connect(func(): _open_settings_modal())
	_home_tabs_ui.open_words.connect(func(): _extra_modals.open_profile("words"))
	_home_screen.add_child(_home_tabs_ui)

	# Persistent White Floating Rounded-Top Bottom Navigation Bar (5 Tabs!)
	_bottom_nav_panel = PanelContainer.new()
	_bottom_nav_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom_nav_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var bnsb := StyleBoxFlat.new()
	bnsb.bg_color = UITheme.SURFACE_WHITE
	bnsb.corner_radius_top_left = 26
	bnsb.corner_radius_top_right = 26
	bnsb.border_width_top = 1
	bnsb.border_color = Color("#E8E6F4")
	bnsb.shadow_color = Color(0.24, 0.20, 0.45, 0.14)
	bnsb.shadow_size = 18
	bnsb.shadow_offset = Vector2(0, -4)
	bnsb.content_margin_left = 8
	bnsb.content_margin_right = 8
	bnsb.content_margin_top = 8
	bnsb.content_margin_bottom = maxi(10, _safe_pad_bottom)
	_bottom_nav_panel.add_theme_stylebox_override("panel", bnsb)
	_home_screen.add_child(_bottom_nav_panel)

	var nav_hb := HBoxContainer.new()
	nav_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_hb.add_theme_constant_override("separation", 4)
	_bottom_nav_panel.add_child(nav_hb)

	_nav_items.clear()
	var nav_icons: Array[String] = ["nav_planet", "nav_book", "nav_podium", "nav_clipboard", "avatar"]
	var nav_labels: Array[String] = ["Harita", "Deneme", "Arena", "Testler", "Profil"]
	for i in range(5):
		var tab_i: int = i
		var nb := Button.new()
		nb.flat = false
		nb.focus_mode = Control.FOCUS_NONE
		nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nb.custom_minimum_size = Vector2(0, 74)
		nb.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		nb.add_theme_stylebox_override("hover", UITheme.card_box(Color("#F6F4FF"), 18, Color.TRANSPARENT, 0, 0, 2, 4))
		nb.add_theme_stylebox_override("pressed", UITheme.card_box(Color("#EBE6FF"), 18, Color.TRANSPARENT, 0, 0, 2, 4))
		nb.pressed.connect(func():
			SoundFX.play_ui_click()
			_switch_home_tab(tab_i)
		)
		CelebrationFX.attach_button_juice(nb)

		var nvb := VBoxContainer.new()
		nvb.set_anchors_preset(Control.PRESET_FULL_RECT)
		nvb.alignment = BoxContainer.ALIGNMENT_CENTER
		nvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nvb.add_theme_constant_override("separation", 2)

		var ic_cc := CenterContainer.new()
		ic_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if i < 4:
			var ic := GlossyIcons.create(nav_icons[i], Vector2(44, 44))
			ic_cc.add_child(ic)
		else:
			_nav_avatar_holder = Control.new()
			_nav_avatar_holder.custom_minimum_size = Vector2(46, 46)
			_nav_avatar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ic_cc.add_child(_nav_avatar_holder)
		nvb.add_child(ic_cc)

		var lbl := Label.new()
		lbl.text = nav_labels[i]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_font_override("font", _font_bold)
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", UITheme.PRIMARY if i == 0 else Color("#5E5D78"))
		nvb.add_child(lbl)

		var ind_cc := CenterContainer.new()
		ind_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ind := Panel.new()
		ind.custom_minimum_size = Vector2(30, 4)
		ind.add_theme_stylebox_override("panel", UITheme.flat_pill(UITheme.PRIMARY))
		ind.visible = (i == 0)
		ind_cc.add_child(ind)
		nvb.add_child(ind_cc)

		nb.add_child(nvb)
		nav_hb.add_child(nb)
		_nav_items.append({"btn": nb, "ind": ind, "cc": ic_cc, "lbl": lbl})


func _switch_home_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, 0, 4)
	_map_page.visible = (_active_tab == 0)
	_home_tabs_ui.visible = (_active_tab != 0)
	var act_bg := UITheme.card_box(Color("#F1EEFF"), 18, Color("#DFD9FB"), 1, 0, 2, 4)
	for i in range(_nav_items.size()):
		var is_act: bool = (i == _active_tab)
		var nb: Button = _nav_items[i]["btn"]
		var ind: Panel = _nav_items[i]["ind"]
		var cc: Control = _nav_items[i]["cc"]
		var lbl: Label = _nav_items[i]["lbl"]
		nb.add_theme_stylebox_override("normal", act_bg if is_act else StyleBoxEmpty.new())
		ind.visible = is_act
		cc.modulate = Color.WHITE if is_act else Color(1, 1, 1, 0.94)
		lbl.add_theme_color_override("font_color", UITheme.PRIMARY if is_act else Color("#5E5D78"))
	_refresh_nav_avatar()
	if _active_tab == 0:
		_render_map_tab()
	else:
		_home_tabs_ui.show_tab(_active_tab)


func _refresh_nav_avatar() -> void:
	if _nav_avatar_holder != null:
		for c in _nav_avatar_holder.get_children():
			c.queue_free()
		_nav_avatar_holder.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 46.0, UITheme.STAR_GOLD, 0.075))


func _render_home() -> void:
	_refresh_nav_avatar()
	if _active_tab == 0:
		_render_map_tab()
	else:
		_home_tabs_ui.refresh_active_tab()


func _render_map_tab() -> void:
	var subj: String = SaveManager.selected_subject
	if not (subj in ["logic", "math", "word", "preschool"]):
		subj = "logic"
		SaveManager.selected_subject = "logic"

	var prof: Dictionary = SaveManager.get_active_profile()
	if _map_avatar_holder != null:
		for c in _map_avatar_holder.get_children():
			c.queue_free()
		_map_avatar_holder.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 44.0, UITheme.STAR_GOLD, 0.07))

	var nm: String = str(prof.get("name", "Kaşif"))
	_map_name_lbl.text = nm
	var t_name: String = "İlkokul"
	match str(prof.get("tier", "ilkokul")):
		"okul_oncesi": t_name = "Okul Öncesi"
		"ortaokul": t_name = "Ortaokul"
		"lise": t_name = "Lise"
	_map_tier_lbl.text = t_name
	_map_stars_lbl.text = str(SaveManager.get_total_stars())
	_map_trophy_lbl.text = str(SaveManager.trophies)
	_map_coins_lbl.text = "💰 %d" % SaveManager.coins

	# Daily Goal progress (0/3)
	var gp: int = SaveManager.get_daily_goal_progress()
	var claimed: bool = SaveManager.is_daily_gift_claimed()
	_goal_count_lbl.text = "%d/3" % gp
	for i in range(_goal_segs.size()):
		var fill_col: Color = UITheme.SUCCESS_GREEN if i < gp else Color("#EAE3D2")
		_goal_segs[i].add_theme_stylebox_override("panel", UITheme.flat_pill(fill_col))
	if claimed:
		_goal_sub_lbl.text = "✓ Bugünkü hediyeni açtın! Harikasın!"
		_goal_gift_btn.modulate = Color(1, 1, 1, 0.55)
	elif gp >= 3:
		_goal_sub_lbl.text = "🎉 Hedef tamam! Hediye kutusuna dokun!"
		_goal_gift_btn.modulate = Color.WHITE
	else:
		_goal_sub_lbl.text = "%d etkinlik daha bitir, hediyeni aç." % (3 - gp)
		_goal_gift_btn.modulate = Color.WHITE

	# Academy pill colors (tactile 3D pills with crisp borders)
	for ac in ACADEMY_SHORT:
		var aid: String = str(ac["id"])
		var btn: Button = _map_acad_btns[aid]
		var act: bool = (aid == subj)
		var ac_col: Color = Color(str(ac["color"]))
		var bg: Color = ac_col if act else Color.WHITE
		var border_col: Color = ac_col.darkened(0.22) if act else Color("#D8D6EC")
		var fg: Color = Color.WHITE if act else UITheme.TEXT_DARK
		var nsb := UITheme.card_box(bg, 999, border_col, 2, 8 if act else 6, 8, 6)
		nsb.border_width_bottom = 4
		var hsb: StyleBoxFlat = nsb.duplicate()
		hsb.bg_color = bg.lightened(0.05) if act else Color("#F8F7FC")
		var psb: StyleBoxFlat = nsb.duplicate()
		psb.bg_color = bg.darkened(0.08)
		psb.border_width_bottom = 2
		btn.add_theme_stylebox_override("normal", nsb)
		btn.add_theme_stylebox_override("hover", hsb)
		btn.add_theme_stylebox_override("pressed", psb)
		btn.add_theme_color_override("font_color", fg)
		btn.add_theme_color_override("font_hover_color", fg)
		btn.add_theme_color_override("font_pressed_color", fg)

	var worlds: Array
	match subj:
		"preschool": worlds = PreschoolData.PRESCHOOL_WORLDS
		"math": worlds = MathGenerator.MATH_WORLDS
		"word": worlds = LevelData.WORLDS
		_: worlds = LogicData.LOGIC_WORLDS

	_world_map_ui.set_worlds(subj, worlds, UITheme.PRIMARY, true)


func _on_claim_daily_gift() -> void:
	if SaveManager.claim_daily_gift():
		SoundFX.play_level_win()
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(_goal_gift_btn.get_global_rect().get_center(), 28)
		_show_toast("🎁 Günlük Hediye Açıldı! +50 💰 Altın ve +30 🏆 Kupa!")
		_render_map_tab()
	else:
		SoundFX.play_ui_click()
		var rem: int = maxi(0, 3 - SaveManager.get_daily_goal_progress())
		if SaveManager.is_daily_gift_claimed():
			_show_toast("✓ Bugünkü hediyeni zaten aldın! Yarın yeni hediye seni bekliyor.")
		else:
			_show_toast("🎁 Hediyeyi açmak için %d etkinlik daha tamamla!" % rem)


func _on_locked_step_tapped(prev_label: String) -> void:
	_show_toast("🔒 Önce %s bölümünü tamamla!" % prev_label)


func _on_map_level_tapped(level_id: int, subject: String) -> void:
	var found: Dictionary
	if subject == "logic":
		found = LogicData.get_level_by_id(level_id)
	elif subject == "math":
		found = MathGenerator.get_level_by_id(level_id)
	elif subject == "preschool":
		found = PreschoolData.get_level_by_id(level_id)
	else:
		found = LevelData.get_level_by_id(level_id)

	var w: Dictionary = found["world"]
	var lv: Dictionary = found["level"]
	var q_count: int = lv["gaps"].size() if subject == "word" else lv["bridges"].size()
	var payload := {
		"mode": "level",
		"level_id": level_id,
		"subject": subject,
		"title": str(lv.get("title", "Bölüm")),
		"subtitle": "%s • %s" % [str(w.get("name", "")), str(w.get("subtitle", ""))],
		"time_label": "Süresiz",
		"count_label": "%d soru" % q_count,
		"badge": "Meydan okuma",
		"badge_note": "Bu bölüm seni bir sonraki seviyeye taşır."
	}
	match subject:
		"preschool":
			payload["prompt_pill"] = "🪐 = ?"
			payload["example_text"] = "🪐   🪐\n   🪐"
			payload["sample_options"] = ["3", "1", "5"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Gezegene bak, doğruyu seç"
			payload["goal_desc"] = "Şekilleri dikkatle incele, eşleştir veya say ve doğru karta dokun."
		"math":
			payload["prompt_pill"] = "4 + 5 = ?"
			payload["example_text"] = "4  +  5  =  ❓"
			payload["example_size"] = 30
			payload["sample_options"] = ["9", "7", "10"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Hızlı hesapla, köprüyü kur"
			payload["goal_desc"] = "İşlemin doğru sonucunu bularak 3D kahramanını karşıya geçir."
		"word":
			payload["prompt_pill"] = "E _ M _"
			payload["example_text"] = "🍎  E  L  M  A"
			payload["example_size"] = 28
			payload["sample_options"] = ["ELMA", "MASA", "KEDİ"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Harfleri birleştir, kelimeyi bul"
			payload["goal_desc"] = "Kilitli harfleri koruyarak boş kutulara anlamlı Türkçe kelimeler yaz."
		_:
			payload["prompt_pill"] = "🧊 3D = ?"
			payload["example_text"] = "2  →  4  →  6  →  ?"
			payload["example_size"] = 26
			payload["sample_options"] = ["8", "7", "9"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Kuralı keşfet, zekanı parlat"
			payload["goal_desc"] = "Örüntü, matris veya 3D küp yapısını incele ve doğru seçeneğe dokun."

	_level_intro_ui.open_preview(payload)


func _open_special_intro(kind: String) -> void:
	var payload: Dictionary = {"mode": kind, "is_special": true, "subject": "logic"}
	match kind:
		"daily":
			payload["title"] = "Türkiye Geneli Deneme"
			payload["subtitle"] = "Günlük Karma Zeka Sınavı"
			payload["prompt_pill"] = "🏆 = ?"
			payload["example_text"] = "Mantık  •  Matris  •  3D Küp"
			payload["example_size"] = 20
			payload["sample_options"] = ["+30 🏆", "+50 💰", "★ 3"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Günün denemesini tamamla"
			payload["goal_desc"] = "5 özenle seçilmiş soruyu çöz, kupa ve günlük seri ödülünü kap."
			payload["time_label"] = "4 dk"
			payload["count_label"] = "5 soru"
		"adaptive":
			var wk: Dictionary = SaveManager.get_weakest_skill_meta()
			payload["title"] = "Kişisel Antrenman"
			payload["subtitle"] = str(wk["name"])
			payload["subject"] = str(wk["subject"])
			payload["skill_meta"] = wk
			payload["prompt_pill"] = str(wk["icon"]) + " Güçlen"
			payload["example_text"] = str(wk["name"]) + " Egzersizi"
			payload["example_size"] = 22
			payload["sample_options"] = ["%100", "+30 💰", "4 soru"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Gelişime açık alanını güçlendir"
			payload["goal_desc"] = "Sana özel seçilmiş 4 soruyla hızını ve doğruluğunu artır."
			payload["time_label"] = "Süresiz"
			payload["count_label"] = "4 soru"
		"iq":
			payload["title"] = "BİLSEM & IQ Testi"
			payload["subtitle"] = "8 Soruluk Potansiyel Keşfi"
			payload["prompt_pill"] = "🧠 IQ = ?"
			payload["example_text"] = "▲  ■  ●\n■  ●  ?"
			payload["example_size"] = 28
			payload["sample_options"] = ["▲", "■", "●"]
			payload["sample_answer_idx"] = 0
			payload["goal_title"] = "Potansiyelini keşfet"
			payload["goal_desc"] = "Örüntü, matris, 3D küp ve analoji sorularını çözerek IQ rozeti kazan."
			payload["time_label"] = "6 dk"
			payload["count_label"] = "8 soru"
	_level_intro_ui.open_preview(payload)


func _open_cognitive_intro(game_id: String) -> void:
	var meta: Dictionary = _get_cog_game_meta(game_id)
	_level_intro_ui.open_preview({
		"mode": "cognitive",
		"cog_id": game_id,
		"subject": str(meta["subject"]),
		"is_special": (game_id == "kup3d" or game_id == "matris"),
		"title": str(meta["title"]),
		"subtitle": "Bilişsel Beceri Oyunu",
		"prompt_pill": str(meta["pill"]),
		"example_text": str(meta["example"]),
		"example_size": 24,
		"sample_options": meta["opts"],
		"sample_answer_idx": 0,
		"badge": "Puanlı oyun",
		"badge_note": "Günlük hedefe +1 etkinlik ekler!",
		"goal_title": str(meta["goal_title"]),
		"goal_desc": str(meta["goal_desc"]),
		"time_label": str(meta["time"]),
		"count_label": "5 soru"
	})


func _get_cog_game_meta(game_id: String) -> Dictionary:
	match game_id:
		"dikkat":
			return {"title": "Gözlem Yıldızı", "subject": "preschool", "pill": "⭐ = ?", "example": "🔴  🔴  🟢  🔴", "opts": ["🟢", "🔴", "🔵"], "goal_title": "Tilki Pati ile farklıyı yakala", "goal_desc": "Keskin gözlerinle gezegendeki gizli şekil ve renkleri keşfet.", "time": "5 dk"}
		"hafiza":
			return {"title": "Hafıza Gezegeni", "subject": "preschool", "pill": "✨ Örüntü", "example": "⭐  🪐  ⭐  ?", "opts": ["🪐", "⭐", "🌙"], "goal_title": "Kedi Pamuk ile sırayı tamamla", "goal_desc": "Yıldız ve gezegen örüntülerini dikkatle izleyip eşleştir.", "time": "5 dk"}
		"kup3d":
			return {"title": "3D Küp Uzayı", "subject": "logic", "pill": "🧊 3D = ?", "example": "Sürükle • Döndür • Say", "opts": ["6", "4", "8"], "goal_title": "Robot Zeka ile küpleri say", "goal_desc": "3D yapıları parmağınla çevirip gizli destek küplerini bul.", "time": "6 dk"}
		"kelime":
			return {"title": "Kelime Galaksisi", "subject": "word", "pill": "📚 Harfler", "example": "G  E  Z  _  G  E  N", "opts": ["E", "A", "İ"], "goal_title": "Tavşan Zıpzıp ile köprü kur", "goal_desc": "44.500+ kelimelik Türkçe hazinenle gezegenleri birleştir.", "time": "5 dk"}
		"matematik":
			return {"title": "Sayı Yörüngesi", "subject": "math", "pill": "🔢 4 İşlem", "example": "6  ×  3  =  ?", "opts": ["18", "15", "21"], "goal_title": "Penguen Buzul ile hızlı hesapla", "goal_desc": "Toplama, çıkarma, çarpma ve bölme yörüngelerini aş.", "time": "5 dk"}
		_:
			return {"title": "Ejderha Matrisi", "subject": "logic", "pill": "🔲 Matris", "example": "1  2  3\n2  3  ?", "opts": ["1", "4", "2"], "goal_title": "Ejderha Alev ile kuralı çöz", "goal_desc": "Eksik hücreyi bularak kozmik matris ve sudoku köprüsünü tamamla.", "time": "6 dk"}


func _on_level_intro_start(payload: Dictionary) -> void:
	var m: String = str(payload.get("mode", "level"))
	match m:
		"daily": _start_daily("logic")
		"adaptive": _on_adaptive_training_requested(payload.get("skill_meta", SaveManager.get_weakest_skill_meta()))
		"iq": _start_iq_test()
		"cognitive": _start_cognitive_game(str(payload.get("cog_id", "kup3d")))
		_: _start_level(int(payload.get("level_id", 301)), str(payload.get("subject", "logic")))


# ==================== GAME SCREEN (Image 8 Portrait Aesthetic + 3D Stage) ====================
func _build_game_screen() -> void:
	_game_screen = Control.new()
	_game_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_screen.visible = false
	add_child(_game_screen)

	_game_bg_rect = ColorRect.new()
	_game_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_bg_rect.color = UITheme.STAGE_PRESCHOOL_BG
	_game_screen.add_child(_game_bg_rect)

	_game_margin = MarginContainer.new()
	_game_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_margin.add_theme_constant_override("margin_left", 16)
	_game_margin.add_theme_constant_override("margin_right", 16)
	_game_margin.add_theme_constant_override("margin_top", _safe_pad_top + 6)
	_game_margin.add_theme_constant_override("margin_bottom", _safe_pad_bottom + 10)
	_game_screen.add_child(_game_margin)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 10)
	_game_margin.add_child(root_vb)

	# 1) Top HUD Row (Image 8: blue circular pause button | green pill bar | timer/coins!)
	var hud_hb := HBoxContainer.new()
	hud_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hud_hb.add_theme_constant_override("separation", 10)

	var back_btn := UITheme.make_icon_circle_btn("pause", 42.0, Color("#4D8BFF"), Color.WHITE, 6)
	back_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		_cancel_active_game()
	)
	hud_hb.add_child(back_btn)

	_game_progress_bar = ProgressBar.new()
	_game_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_progress_bar.custom_minimum_size = Vector2(0, 14)
	_game_progress_bar.show_percentage = false
	_game_progress_bar.min_value = 0
	_game_progress_bar.max_value = 100
	_game_progress_bar.value = 100
	_game_progress_bar.add_theme_stylebox_override("background", UITheme.flat_pill(Color.WHITE))
	_game_progress_bar.add_theme_stylebox_override("fill", UITheme.flat_pill(UITheme.SUCCESS_BRIGHT))
	hud_hb.add_child(_game_progress_bar)

	var timer_pill := PanelContainer.new()
	timer_pill.add_theme_stylebox_override("panel", UITheme.flat_pill(Color(1, 1, 1, 0.85), Color.TRANSPARENT, 0, 10, 5))
	_game_timer_lbl = Label.new()
	_game_timer_lbl.text = "💰 0"
	_game_timer_lbl.add_theme_font_override("font", _font_bold)
	_game_timer_lbl.add_theme_font_size_override("font_size", 14)
	_game_timer_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	timer_pill.add_child(_game_timer_lbl)
	hud_hb.add_child(timer_pill)
	root_vb.add_child(hud_hb)

	# 2) Segmented Question Dots Row + Title & Quick Utility Pills
	var dots_row := HBoxContainer.new()
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 6)
	_game_dots_hbox = HBoxContainer.new()
	_game_dots_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_dots_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_game_dots_hbox.add_theme_constant_override("separation", 7)
	dots_row.add_child(_game_dots_hbox)
	root_vb.add_child(dots_row)

	var sub_row := HBoxContainer.new()
	sub_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sub_row.add_theme_constant_override("separation", 6)
	_game_hud_title_lbl = Label.new()
	_game_hud_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_hud_title_lbl.clip_text = true
	_game_hud_title_lbl.add_theme_font_override("font", _font_bold)
	_game_hud_title_lbl.add_theme_font_size_override("font_size", 13)
	_game_hud_title_lbl.add_theme_color_override("font_color", Color("#2B313B"))
	sub_row.add_child(_game_hud_title_lbl)

	_combo_pill_panel = UITheme.make_pill("🔥 x2", Color("#FF6B35"), Color.WHITE, _font_bold, 11)
	_combo_pill_panel.visible = false
	_combo_pill_lbl = _combo_pill_panel.get_child(0).get_child(0) as Label
	sub_row.add_child(_combo_pill_panel)

	_game_case_btn = _make_3d_button("Aa", Color.WHITE, Color("#CBD5E1"), UITheme.TEXT_DARK, 12, 99, 30)
	_game_case_btn.custom_minimum_size = Vector2(36, 30)
	_game_case_btn.pressed.connect(_on_toggle_case)
	sub_row.add_child(_game_case_btn)

	_game_layout_btn = _make_3d_button("ABC", Color.WHITE, Color("#CBD5E1"), UITheme.TEXT_DARK, 11, 99, 30)
	_game_layout_btn.custom_minimum_size = Vector2(40, 30)
	_game_layout_btn.pressed.connect(_on_toggle_layout)
	sub_row.add_child(_game_layout_btn)

	_game_math_mode_btn = _make_3d_button("4 ŞIK", Color.WHITE, Color("#A5D8FF"), Color("#1864AB"), 11, 99, 30)
	_game_math_mode_btn.custom_minimum_size = Vector2(52, 30)
	_game_math_mode_btn.pressed.connect(_on_toggle_math_mode)
	sub_row.add_child(_game_math_mode_btn)

	_game_speak_btn = UITheme.make_icon_circle_btn("sound_on", 32.0, Color.WHITE, UITheme.PRIMARY)
	_game_speak_btn.pressed.connect(_on_speak_current_question)
	sub_row.add_child(_game_speak_btn)

	_game_hint_btn = _make_3d_button("💡 İpucu", Color("#FFF3CE"), Color("#F5C14A"), UITheme.PILL_GOLD_FG, 12, 99, 30)
	_game_hint_btn.custom_minimum_size = Vector2(74, 30)
	_game_hint_btn.pressed.connect(_on_hint)
	sub_row.add_child(_game_hint_btn)

	_game_sound_btn = UITheme.make_icon_circle_btn("sound_on", 32.0, Color.WHITE, UITheme.TEXT_DARK)
	_game_sound_btn.pressed.connect(_on_toggle_sound)
	sub_row.add_child(_game_sound_btn)
	root_vb.add_child(sub_row)

	# Optional Arena Tug-of-War Bar
	_arena_bar = PanelContainer.new()
	_arena_bar.visible = false
	_arena_bar.add_theme_stylebox_override("panel", UITheme.card_box(Color.WHITE, 999, UITheme.BORDER_LIGHT, 1, 8, 12, 7))
	var ar_hb := HBoxContainer.new()
	ar_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	ar_hb.add_theme_constant_override("separation", 8)
	_arena_p_lbl = Label.new()
	_arena_p_lbl.text = "Sen: 0"
	_arena_p_lbl.add_theme_font_override("font", _font_bold)
	_arena_p_lbl.add_theme_font_size_override("font_size", 12)
	_arena_p_lbl.add_theme_color_override("font_color", UITheme.PRIMARY)
	_arena_bar_progress = ProgressBar.new()
	_arena_bar_progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_arena_bar_progress.custom_minimum_size = Vector2(0, 12)
	_arena_bar_progress.show_percentage = false
	_arena_bar_progress.min_value = -5
	_arena_bar_progress.max_value = 5
	_arena_bar_progress.value = 0
	_arena_bar_progress.add_theme_stylebox_override("background", UITheme.flat_pill(Color("#FFE3E8")))
	_arena_bar_progress.add_theme_stylebox_override("fill", UITheme.flat_pill(UITheme.PRIMARY))
	_arena_o_lbl = Label.new()
	_arena_o_lbl.text = "Rakip: 0"
	_arena_o_lbl.add_theme_font_override("font", _font_bold)
	_arena_o_lbl.add_theme_font_size_override("font_size", 12)
	_arena_o_lbl.add_theme_color_override("font_color", UITheme.CORAL_RED)
	ar_hb.add_child(_arena_p_lbl)
	ar_hb.add_child(_arena_bar_progress)
	ar_hb.add_child(_arena_o_lbl)
	_arena_bar.add_child(ar_hb)
	root_vb.add_child(_arena_bar)

	# 3) Clean Framed 3D Stage Viewport (BridgeWorld3D & Rotatable 3D BİLSEM Cubes)
	var stage_shadow := PanelContainer.new()
	stage_shadow.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_shadow.size_flags_stretch_ratio = 0.88
	stage_shadow.custom_minimum_size = Vector2(0, 232)
	var sssb := StyleBoxFlat.new()
	sssb.bg_color = Color("#4FC3F7")
	sssb.set_corner_radius_all(26)
	sssb.set_border_width_all(3)
	sssb.border_color = Color(1.0, 1.0, 1.0, 0.90)
	sssb.content_margin_left = 0
	sssb.content_margin_right = 0
	sssb.content_margin_top = 0
	sssb.content_margin_bottom = 0
	sssb.shadow_color = UITheme.SHADOW_COLOR
	sssb.shadow_size = 16
	sssb.shadow_offset = Vector2(0, 6)
	stage_shadow.add_theme_stylebox_override("panel", sssb)
	root_vb.add_child(stage_shadow)

	var stage_overlay := Control.new()
	stage_overlay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_overlay.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_shadow.add_child(stage_overlay)

	_stage_frame = PanelContainer.new()
	_stage_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage_frame.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var sfsb := StyleBoxFlat.new()
	sfsb.bg_color = Color.WHITE
	sfsb.set_corner_radius_all(26)
	sfsb.content_margin_left = 0
	sfsb.content_margin_right = 0
	sfsb.content_margin_top = 0
	sfsb.content_margin_bottom = 0
	_stage_frame.add_theme_stylebox_override("panel", sfsb)
	stage_overlay.add_child(_stage_frame)

	_subvp_container = SubViewportContainer.new()
	_subvp_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_subvp_container.stretch = true
	_subvp_container.gui_input.connect(_on_stage_gui_input)
	_stage_frame.add_child(_subvp_container)
	_subvp_container.mouse_filter = Control.MOUSE_FILTER_STOP

	_subvp = SubViewport.new()
	_subvp.own_world_3d = true
	_subvp.transparent_bg = false
	_subvp.handle_input_locally = false
	_subvp.msaa_3d = Viewport.MSAA_DISABLED
	_subvp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_subvp_container.add_child(_subvp)

	var bw_scene: PackedScene = load("res://scenes/BridgeWorld3D.tscn")
	_bridge_world = bw_scene.instantiate()
	_subvp.add_child(_bridge_world)
	_bridge_world.slot_tapped.connect(_on_3d_slot_tapped)
	_bridge_world.hero_tapped.connect(_on_game_hero_tapped)

	# Floating feedback banner inside top of 3D stage frame
	_banner_panel = PanelContainer.new()
	_banner_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_banner_panel.offset_left = 12
	_banner_panel.offset_right = -12
	_banner_panel.offset_top = 10
	_banner_panel.visible = false
	_banner_panel.add_theme_stylebox_override("panel", UITheme.card_box(Color(1, 1, 1, 0.96), 16, UITheme.STAR_GOLD, 2, 8, 12, 8))
	var bhb := HBoxContainer.new()
	bhb.add_theme_constant_override("separation", 8)
	_banner_emoji_lbl = Label.new()
	_banner_emoji_lbl.add_theme_font_size_override("font_size", 18)
	_banner_text_lbl = Label.new()
	_banner_text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banner_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_text_lbl.add_theme_font_override("font", _font_bold)
	_banner_text_lbl.add_theme_font_size_override("font_size", 13)
	_banner_text_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	bhb.add_child(_banner_emoji_lbl)
	bhb.add_child(_banner_text_lbl)
	_banner_panel.add_child(bhb)
	stage_overlay.add_child(_banner_panel)

	# Compact frosted-glass World & Progress chip at bottom-left of 3D stage
	_stage_world_chip = PanelContainer.new()
	_stage_world_chip.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_stage_world_chip.offset_left = 12
	_stage_world_chip.offset_bottom = -10
	_stage_world_chip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_stage_world_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_world_chip.add_theme_stylebox_override("panel", UITheme.card_box(Color(0.07, 0.11, 0.22, 0.56), 999, Color(1.0, 1.0, 1.0, 0.30), 1, 0, 12, 5))
	_stage_world_chip_lbl = Label.new()
	_stage_world_chip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_world_chip_lbl.add_theme_font_override("font", _font_bold)
	_stage_world_chip_lbl.add_theme_font_size_override("font_size", 12)
	_stage_world_chip_lbl.add_theme_color_override("font_color", Color.WHITE)
	_stage_world_chip.add_child(_stage_world_chip_lbl)
	stage_overlay.add_child(_stage_world_chip)

	# 4) Portrait Vertical Question & Answer Dock (Image 8!)
	_dock_panel = PanelContainer.new()
	_dock_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_panel.size_flags_stretch_ratio = 1.0
	var dsb := StyleBoxFlat.new()
	dsb.bg_color = Color.TRANSPARENT
	dsb.content_margin_left = 0
	dsb.content_margin_right = 0
	dsb.content_margin_top = 2
	dsb.content_margin_bottom = 0
	_dock_panel.add_theme_stylebox_override("panel", dsb)
	root_vb.add_child(_dock_panel)

	var dock_vb := VBoxContainer.new()
	dock_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dock_vb.add_theme_constant_override("separation", 8)
	_dock_panel.add_child(dock_vb)

	_dock_stack = VBoxContainer.new()
	_dock_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_stack.add_theme_constant_override("separation", 8)
	dock_vb.add_child(_dock_stack)

	_keyboard_box = VBoxContainer.new()
	_keyboard_box.add_theme_constant_override("separation", 6)
	_dock_stack.add_child(_keyboard_box)

	_tilebank_box = VBoxContainer.new()
	_tilebank_box.add_theme_constant_override("separation", 8)
	_tilebank_box.visible = false
	_dock_stack.add_child(_tilebank_box)

	_math_keypad_box = VBoxContainer.new()
	_math_keypad_box.add_theme_constant_override("separation", 6)
	_math_keypad_box.visible = false
	_dock_stack.add_child(_math_keypad_box)

	_math_choices_box = VBoxContainer.new()
	_math_choices_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_math_choices_box.add_theme_constant_override("separation", 10)
	_math_choices_box.visible = false
	_dock_stack.add_child(_math_choices_box)

	_preschool_box = VBoxContainer.new()
	_preschool_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preschool_box.add_theme_constant_override("separation", 10)
	_preschool_box.visible = false
	_dock_stack.add_child(_preschool_box)

	_logic_box = VBoxContainer.new()
	_logic_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_logic_box.add_theme_constant_override("separation", 10)
	_logic_box.visible = false
	_dock_stack.add_child(_logic_box)

	# Action bar for Word & Math Keypad
	_act_panel = PanelContainer.new()
	_act_panel.add_theme_stylebox_override("panel", UITheme.card_box(Color(1, 1, 1, 0.85), 999, UITheme.BORDER_LIGHT, 1, 6, 8, 6))
	var ahb := HBoxContainer.new()
	ahb.add_theme_constant_override("separation", 8)
	_clear_btn = _make_3d_button("Temizle", Color("#F4F3FA"), Color("#DCD9EE"), UITheme.TEXT_MUTED, 13, 999, 44)
	_clear_btn.custom_minimum_size = Vector2(96, 44)
	_clear_btn.pressed.connect(_on_clear_all)
	_build_btn = UITheme.make_primary_cta("KÖPRÜYÜ KUR ✓", _font_bold, 44, UITheme.PRIMARY, Color.WHITE, 15)
	_build_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build_btn.pressed.connect(_on_submit_bridge)
	ahb.add_child(_clear_btn)
	ahb.add_child(_build_btn)
	_act_panel.add_child(ahb)
	dock_vb.add_child(_act_panel)


func _build_matchmaking_overlay() -> void:
	_match_overlay = Control.new()
	_match_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_overlay.visible = false
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color("#1D1842")
	dim.modulate.a = 0.86
	_match_overlay.add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_overlay.add_child(cc)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(420, 320)
	card.add_theme_stylebox_override("panel", UITheme.card_box(Color.WHITE, 28, UITheme.BORDER_LIGHT, 1, 20, 22, 22))
	cc.add_child(card)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)

	_match_title_lbl = Label.new()
	_match_title_lbl.text = "🌐 Gerçek Rakip Aranıyor…"
	_match_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_match_title_lbl.add_theme_font_override("font", _font_bold)
	_match_title_lbl.add_theme_font_size_override("font_size", 22)
	_match_title_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	vb.add_child(_match_title_lbl)

	var vs_row := HBoxContainer.new()
	vs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vs_row.add_theme_constant_override("separation", 20)
	_match_me_av_holder = Control.new()
	_match_me_av_holder.custom_minimum_size = Vector2(84, 84)
	vs_row.add_child(_match_me_av_holder)
	vs_row.add_child(GlossyIcons.create("vs_emblem", Vector2(48, 48)))
	_match_opp_av_holder = Control.new()
	_match_opp_av_holder.custom_minimum_size = Vector2(84, 84)
	vs_row.add_child(_match_opp_av_holder)
	vb.add_child(vs_row)

	_match_badge_lbl = Label.new()
	_match_badge_lbl.text = "Kalan süre: 12 sn"
	_match_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_match_badge_lbl.add_theme_font_override("font", _font_bold)
	_match_badge_lbl.add_theme_font_size_override("font_size", 14)
	_match_badge_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	vb.add_child(_match_badge_lbl)

	_match_opp_lbl = Label.new()
	_match_opp_lbl.text = "Çevrimiçi oyuncular aranıyor…"
	_match_opp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_match_opp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_match_opp_lbl.add_theme_font_override("font", _font_reg)
	_match_opp_lbl.add_theme_font_size_override("font_size", 15)
	_match_opp_lbl.add_theme_color_override("font_color", UITheme.PRIMARY)
	vb.add_child(_match_opp_lbl)

	_match_cancel_btn = _make_3d_button("İptal", Color("#F2F1F8"), Color("#DAD8EC"), UITheme.TEXT_DARK, 15, 999, 44)
	_match_cancel_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		ArenaNetwork.cancel_matchmaking()
	)
	vb.add_child(_match_cancel_btn)

	card.add_child(vb)
	add_child(_match_overlay)


func _on_stage_gui_input(event: InputEvent) -> void:
	if _bridge_world.is_spatial_active():
		if event is InputEventScreenDrag:
			_bridge_world.rotate_spatial_cubes(event.relative)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_drag_active = event.pressed
		elif event is InputEventMouseMotion and _drag_active:
			_bridge_world.rotate_spatial_cubes(event.relative)
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_bridge_world.handle_screen_tap(event.position)


func _on_3d_slot_tapped(slot_idx: int) -> void:
	if is_busy or active_subject != "word" or slot_idx < 0 or slot_idx >= gap_count:
		return
	if locked_slots.has(slot_idx) or slot_letters[slot_idx] == "":
		return
	_clear_slot_at(slot_idx)
	SoundFX.play_delete()
	_bridge_world.set_slot_letters(slot_letters, slot_idx, false)
	_update_build_button()


func _on_game_hero_tapped() -> void:
	SoundFX.play_hero_cheer()
	var ch: Dictionary = LevelData.get_character(SaveManager.selected_char)
	_show_banner(str(ch.get("emoji", "🦊")), "%s: Harika gidiyorsun!" % str(ch.get("name", "Kahraman")), "info", true)


func _sync_3d_viewports() -> void:
	var onb_open: bool = (_onboarding_ui != null and _onboarding_ui.visible)
	var game_active: bool = (not onb_open) and (_game_screen != null and _game_screen.visible)
	if _subvp != null:
		_subvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if game_active else SubViewport.UPDATE_DISABLED
	if _bridge_world != null:
		_bridge_world.set_active(game_active)
		if game_active:
			_bridge_world.call_deferred("update_camera_for_viewport")


func _show_screen(name_id: String) -> void:
	_home_screen.visible = (name_id == "home")
	_game_screen.visible = (name_id == "game")
	if name_id == "home":
		if _celebration_fx != null:
			_celebration_fx.clear_all()
		_render_home()
	_sync_3d_viewports()


func _cancel_active_game() -> void:
	_arena_session_token += 1
	ArenaNetwork.stop_live_polling()
	if ArenaNetwork.is_searching():
		ArenaNetwork.cancel_matchmaking()
	is_blitz = false
	is_arena = false
	is_iq_test = false
	is_cognitive_game = false
	session_timer_total = 0.0
	_show_screen("home")


# ==================== SESSION LAUNCHERS ====================
func _start_level(level_id: int, subject: String = "logic") -> void:
	active_subject = subject
	_clear_mode_flags()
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
	_clear_mode_flags()
	is_daily = true
	session_timer_total = 240.0
	session_timer_left = 240.0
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
	_clear_mode_flags()
	is_spatial_session = true
	var sess: Dictionary = LogicData.get_spatial_3d_session(SaveManager.selected_tier)
	current_world = sess["world"]
	current_level = sess["level"]
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_arena() -> void:
	_arena_session_token += 1
	ArenaNetwork.stop_live_polling()
	if _match_me_av_holder != null:
		for c in _match_me_av_holder.get_children():
			c.queue_free()
		_match_me_av_holder.add_child(UITheme.make_avatar_widget(SaveManager.selected_char, 84.0, UITheme.PRIMARY, 0.08))
	if _match_opp_av_holder != null:
		for c in _match_opp_av_holder.get_children():
			c.queue_free()
		var q_panel := PanelContainer.new()
		q_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		q_panel.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_LAVENDER_BG, 999, UITheme.PRIMARY, 3, 0, 0, 0))
		var q_lbl := Label.new()
		q_lbl.text = "?"
		q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q_lbl.add_theme_font_override("font", _font_bold)
		q_lbl.add_theme_font_size_override("font_size", 42)
		q_lbl.add_theme_color_override("font_color", UITheme.PRIMARY)
		q_panel.add_child(q_lbl)
		_match_opp_av_holder.add_child(q_panel)
	_match_title_lbl.text = "🌐 Gerçek Rakip Aranıyor…"
	_match_badge_lbl.text = "Kalan süre: 12 sn"
	_match_opp_lbl.text = "Sunucuya bağlanılıyor…"
	_match_cancel_btn.visible = true
	_match_overlay.visible = true
	ArenaNetwork.start_matchmaking(str(SaveManager.get_network_identity()["tier"]))


func _on_arena_status_changed(text: String, remaining_sec: int) -> void:
	if _match_overlay == null or not _match_overlay.visible:
		return
	_match_opp_lbl.text = text
	if remaining_sec > 0:
		_match_badge_lbl.text = "Kalan süre: %d sn" % remaining_sec
	else:
		_match_badge_lbl.text = "Son kontrol…"


func _on_arena_match_cancelled() -> void:
	if _match_overlay != null:
		_match_overlay.visible = false


func _on_arena_match_found(info: Dictionary) -> void:
	_arena_session_token += 1
	var my_token: int = _arena_session_token
	active_subject = "logic"
	_clear_mode_flags()
	is_arena = true
	arena_mode = str(info.get("mode", "bot"))
	arena_match_id = str(info.get("match_id", ""))
	arena_match_seed = int(info.get("seed", 123456))
	var tier_s: String = str(info.get("tier", SaveManager.selected_tier))
	arena_player_score = 0
	arena_opp_score = 0
	arena_opp_done = false
	arena_opp_name = str(info.get("opp_name", "Baykuş Bilge"))
	arena_opp_avatar = str(info.get("opp_avatar", "avatar_owl.svg"))
	arena_opp_trophies = int(info.get("opp_trophies", 0))
	arena_step_times_ms.clear()
	arena_ghost_times.clear()
	var raw_gt: Variant = info.get("ghost_step_times", [])
	if typeof(raw_gt) == TYPE_ARRAY:
		for t in raw_gt:
			arena_ghost_times.append(int(t))
	arena_ghost_next_idx = 0
	arena_opp_timer = randf_range(7.5, 10.5)
	session_timer_total = 90.0
	session_timer_left = 90.0

	arena_pregen_puzzles = LogicData.generate_arena_puzzles(arena_match_seed, tier_s)
	var arena_bridges: Array[Dictionary] = []
	for p in arena_pregen_puzzles:
		arena_bridges.append({"kind": str(p.get("kind", "seq_easy")), "bonus": bool(p.get("bonus", false))})

	var mode_tag: String = "Canlı" if arena_mode == "live" else ("Kayıtlı" if arena_mode == "ghost" else "Pratik")
	current_world = LogicData.LOGIC_WORLDS[0]
	current_level = {"id": -501, "title": "1v1 %s • %s" % [mode_tag, arena_opp_name], "bridges": arena_bridges}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()
	_update_arena_bar()

	# Show opponent card on overlay before duel begins
	for c in _match_opp_av_holder.get_children():
		c.queue_free()
	_match_opp_av_holder.add_child(UITheme.make_avatar_widget(arena_opp_avatar, 84.0, UITheme.SUCCESS_GREEN, 0.08))
	if arena_mode == "live":
		_match_title_lbl.text = "⚔️ Gerçek Rakip Bulundu!"
		_match_badge_lbl.text = "🏆 %d kupa • CANLI EŞLEŞME" % arena_opp_trophies
	elif arena_mode == "ghost":
		_match_title_lbl.text = "👻 Oyuncu Kaydı Bulundu!"
		_match_badge_lbl.text = "🏆 %d kupa • Gerçek oyuncu hızı" % arena_opp_trophies
	else:
		_match_title_lbl.text = "🤖 Pratik Rakibi Hazır!"
		_match_badge_lbl.text = "Şu an çevrimiçi rakip yok"
	_match_opp_lbl.text = "%s ile aynı 5 soruluk düello başlıyor!" % arena_opp_name
	_match_cancel_btn.visible = false
	_match_overlay.visible = true
	SoundFX.play_hero_cheer()
	get_tree().create_timer(1.2).timeout.connect(func():
		if my_token != _arena_session_token:
			return
		if _match_overlay != null:
			_match_overlay.visible = false
		arena_start_ms = Time.get_ticks_msec()
		if arena_mode == "live":
			ArenaNetwork.start_live_polling()
	)


func _on_arena_opponent_updated(opp_score: int, _opp_progress: int, opp_done: bool, _match_status: String) -> void:
	if not is_arena or arena_mode != "live":
		return
	var gained: bool = (opp_score > arena_opp_score)
	arena_opp_score = maxi(arena_opp_score, opp_score)
	arena_opp_done = opp_done
	_update_arena_bar()
	if gained:
		_show_banner("⚔️", "%s bir soru bildi! Hızlan!" % arena_opp_name, "warn", true)
		SoundFX.play_wobble()


func _update_arena_bar() -> void:
	if _arena_bar == null:
		return
	_arena_p_lbl.text = "Sen: %d" % arena_player_score
	_arena_o_lbl.text = "%s: %d" % [arena_opp_name, arena_opp_score]
	_arena_bar_progress.value = clampi(arena_player_score - arena_opp_score, -5, 5)


func _start_iq_test() -> void:
	active_subject = "logic"
	_clear_mode_flags()
	is_iq_test = true
	session_timer_total = 360.0
	session_timer_left = 360.0
	var iq_bridges: Array[Dictionary] = [
		{"kind": "seq_easy", "bonus": false},
		{"kind": "matrix_2x2", "bonus": false},
		{"kind": "cubes_count_easy", "bonus": false},
		{"kind": "analogy_easy", "bonus": false},
		{"kind": "scale_easy", "bonus": false},
		{"kind": "matrix_3x3_latin", "bonus": false},
		{"kind": "cubes_count_mid", "bonus": false},
		{"kind": "seq_mid", "bonus": true}
	]
	current_world = LogicData.LOGIC_WORLDS[1]
	current_level = {"id": -520, "title": "BİLSEM & IQ Testi", "bridges": iq_bridges}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_cognitive_game(game_id: String) -> void:
	_clear_mode_flags()
	is_cognitive_game = true
	active_cog_id = game_id
	session_timer_total = 300.0
	session_timer_left = 300.0
	match game_id:
		"dikkat":
			active_subject = "preschool"
			current_world = PreschoolData.PRESCHOOL_WORLDS[1]
			current_level = {"id": -531, "title": "Dikkat Dedektifi", "bridges": [
				{"kind": "odd_one_out", "bonus": false}, {"kind": "match_color", "bonus": false},
				{"kind": "match_shape", "bonus": false}, {"kind": "odd_one_out", "bonus": false}, {"kind": "count_items", "bonus": true}
			]}
		"hafiza":
			active_subject = "preschool"
			current_world = PreschoolData.PRESCHOOL_WORLDS[0]
			current_level = {"id": -532, "title": "Hafıza Sandığım", "bridges": [
				{"kind": "pattern_ab", "bonus": false}, {"kind": "relation_food", "bonus": false},
				{"kind": "compare_more", "bonus": false}, {"kind": "pattern_ab", "bonus": false}, {"kind": "relation_home", "bonus": true}
			]}
		"kup3d":
			active_subject = "logic"
			is_spatial_session = true
			var s3d: Dictionary = LogicData.get_spatial_3d_session(SaveManager.selected_tier)
			current_world = s3d["world"]
			current_level = s3d["level"]
		"kelime":
			active_subject = "word"
			current_world = LevelData.WORLDS[1]
			current_level = {"id": -534, "title": "Kelime Kütüphanesi", "gaps": [3, 4, {"len": 4, "locked": 1}, 5, {"len": 5, "bonus": true}]}
		"matematik":
			active_subject = "math"
			current_world = MathGenerator.MATH_WORLDS[1]
			current_level = {"id": -535, "title": "Sayı Bahçesi", "bridges": [
				{"kind": "g1_add", "bonus": false}, {"kind": "g2_mix", "bonus": false},
				{"kind": "g3_mul_tbl", "bonus": false}, {"kind": "g2_mix", "bonus": false}, {"kind": "g4_mix4", "bonus": true}
			]}
		_:
			active_subject = "logic"
			current_world = LogicData.LOGIC_WORLDS[1]
			current_level = {"id": -536, "title": "Mantık Matrisi", "bridges": [
				{"kind": "matrix_2x2", "bonus": false}, {"kind": "matrix_3x3_latin", "bonus": false},
				{"kind": "matrix_num_sum", "bonus": false}, {"kind": "sudoku_4x4", "bonus": false}, {"kind": "matrix_2x2", "bonus": true}
			]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_blitz(subject: String = "logic") -> void:
	if subject == "preschool":
		subject = "logic"
	active_subject = subject
	_clear_mode_flags()
	is_blitz = true
	blitz_time_left = 60.0
	blitz_solved = 0
	blitz_last_sec = 60
	current_world = LogicData.LOGIC_WORLDS[0] if subject == "logic" else (MathGenerator.MATH_WORLDS[0] if subject == "math" else LevelData.WORLDS[0])
	current_level = {"id": -401, "title": "60 sn Hız Turu", "bridges": [], "gaps": [3]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _on_adaptive_training_requested(skill_meta: Dictionary) -> void:
	_adaptive_skill_meta = skill_meta
	var subj: String = str(skill_meta.get("subject", "logic"))
	active_subject = subj
	_clear_mode_flags()
	is_adaptive = true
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
		current_level = {"id": -361, "title": "Matematik Antrenmanı", "grade": 4, "bridges": m_bridges}
	elif subj == "preschool":
		var kinds: Array = skill_meta.get("kinds", ["match_color", "relation_food", "compare_more", "pattern_ab"])
		var p_bridges: Array[Dictionary] = []
		for i in range(4):
			p_bridges.append({"kind": str(kinds[i % kinds.size()]), "bonus": i == 3})
		current_world = PreschoolData.PRESCHOOL_WORLDS[0]
		current_level = {"id": -362, "title": "Oyun Antrenmanı", "bridges": p_bridges}
	else:
		current_world = LevelData.WORLDS[2]
		current_level = {"id": -363, "title": "Kelime Antrenmanı", "gaps": [4, 5, {"len": 5, "locked": 1}, {"len": 6, "bonus": true}]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _start_endless(subject: String = "logic") -> void:
	active_subject = subject
	_clear_mode_flags()
	is_endless = true
	endless_streak = 0
	current_world = LogicData.LOGIC_WORLDS[0] if subject == "logic" else (MathGenerator.MATH_WORLDS[0] if subject == "math" else (PreschoolData.PRESCHOOL_WORLDS[0] if subject == "preschool" else LevelData.WORLDS[0]))
	current_level = {"id": 0, "title": "Sonsuz Macera", "bridges": [], "gaps": [2]}
	_reset_session_vars()
	_show_screen("game")
	_setup_current_bridge()


func _clear_mode_flags() -> void:
	is_endless = false
	is_daily = false
	is_blitz = false
	is_adaptive = false
	is_spatial_session = false
	is_arena = false
	is_iq_test = false
	is_cognitive_game = false
	session_timer_total = 0.0
	session_timer_left = 0.0


func _reset_session_vars() -> void:
	bridge_index = 0
	used_words_session.clear()
	used_preschool_keys.clear()
	used_logic_keys.clear()
	level_words_built.clear()
	hints_used_in_level = 0
	mistakes_in_level = 0
	correct_in_session = 0
	combo_count = 0
	question_mistakes = 0
	session_score = 0
	session_coins = 0
	session_trophies = 0
	session_penalty_coins = 0
	session_penalty_xp = 0
	session_penalty_trophies = 0
	is_busy = false
	_drag_active = false
	_last_wrong_choice_idx = -1

	var pal: Dictionary = UITheme.get_stage_palette(active_subject, is_arena or is_iq_test)
	_game_bg_rect.color = pal["bg"]
	_arena_bar.visible = is_arena

	_bridge_world.set_theme(current_world["theme"])
	_bridge_world.set_character(SaveManager.selected_char)
	_sync_world_cosmetics()
	_bridge_world.set_lowercase_mode(SaveManager.lowercase_mode)


func _setup_current_bridge() -> void:
	is_busy = false
	question_mistakes = 0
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
	elif is_arena and bridge_index < arena_pregen_puzzles.size():
		current_logic_puzzle = arena_pregen_puzzles[bridge_index]
	else:
		var bridges: Array = current_level["bridges"]
		var b_spec: Dictionary = bridges[clampi(bridge_index, 0, bridges.size() - 1)]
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
	if is_spatial:
		_bridge_world.show_spatial_cubes(
			current_logic_puzzle.get("spatial_voxels", []),
			int(current_logic_puzzle.get("spatial_cols", 3)),
			int(current_logic_puzzle.get("spatial_rows", 3))
		)
	_render_hud()
	_render_input_area()


func _setup_word_bridge() -> void:
	var spec: Dictionary
	if is_blitz:
		spec = LevelData.get_endless_gap_spec(mini(blitz_solved + 2, 10))
	elif is_endless:
		spec = LevelData.get_endless_gap_spec(endless_streak)
	else:
		var gaps: Array = current_level["gaps"]
		spec = LevelData.parse_gap_spec(gaps[clampi(bridge_index, 0, gaps.size() - 1)])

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


func _setup_math_bridge() -> void:
	if is_blitz:
		current_math_problem = MathGenerator.generate_endless_problem(blitz_solved)
	elif is_endless:
		current_math_problem = MathGenerator.generate_endless_problem(endless_streak)
	else:
		var bridges: Array = current_level["bridges"]
		var b_spec: Dictionary = bridges[clampi(bridge_index, 0, bridges.size() - 1)]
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


func _setup_preschool_bridge() -> void:
	if is_endless:
		current_preschool_puzzle = PreschoolData.generate_endless_puzzle(endless_streak, used_preschool_keys)
	else:
		var bridges: Array = current_level["bridges"]
		var b_spec: Dictionary = bridges[clampi(bridge_index, 0, bridges.size() - 1)]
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


# ==================== HUD & PORTRAIT INPUT RENDERING ====================
func _render_hud() -> void:
	for c in _game_dots_hbox.get_children():
		c.queue_free()

	_game_hud_title_lbl.text = "%s • %s" % [str(current_world.get("name", "")), str(current_level.get("title", ""))]
	if _stage_world_chip != null and _stage_world_chip_lbl != null:
		var w_icon: String = str(current_world.get("icon", "🌍"))
		var w_name: String = str(current_world.get("name", ""))
		if is_arena:
			var a_tot: int = maxi(1, arena_pregen_puzzles.size())
			_stage_world_chip_lbl.text = "⚔️ 1v1 Arena • %d/%d" % [mini(bridge_index + 1, a_tot), a_tot]
		elif is_blitz:
			_stage_world_chip_lbl.text = "⚡ Hız Turu • %d" % (blitz_solved + 1)
		elif is_endless:
			_stage_world_chip_lbl.text = "%s %s • Seri %d" % [w_icon, w_name, endless_streak + 1]
		else:
			var tot_b: int = current_level["gaps"].size() if active_subject == "word" else current_level["bridges"].size()
			_stage_world_chip_lbl.text = "%s %s • %d/%d" % [w_icon, w_name, mini(bridge_index + 1, maxi(1, tot_b)), maxi(1, tot_b)]
		_stage_world_chip.visible = true
	if is_blitz:
		var s: int = int(ceil(blitz_time_left))
		_game_timer_lbl.text = "⏱ %02d:%02d" % [s / 60, s % 60]
		_game_progress_bar.max_value = 60.0
		_game_progress_bar.value = blitz_time_left
	elif is_endless:
		_game_timer_lbl.text = "Seri: %d" % endless_streak
		_game_progress_bar.max_value = 10.0
		_game_progress_bar.value = float(endless_streak % 10 + 1)
	else:
		var total_b: int = current_level["gaps"].size() if active_subject == "word" else current_level["bridges"].size()
		if session_timer_total <= 0.0:
			_game_timer_lbl.text = "💰 %d" % SaveManager.coins
			_game_progress_bar.max_value = maxf(1.0, float(total_b))
			_game_progress_bar.value = float(bridge_index + 1)
		for i in range(total_b):
			var dot := Panel.new()
			var col: Color = UITheme.SUCCESS_GREEN if i < bridge_index else (UITheme.PRIMARY if i == bridge_index else Color.WHITE)
			dot.custom_minimum_size = Vector2(34 if i == bridge_index else 24, 9)
			dot.add_theme_stylebox_override("panel", UITheme.flat_pill(col))
			_game_dots_hbox.add_child(dot)

	if combo_count >= 2:
		_combo_pill_panel.visible = true
		_combo_pill_lbl.text = "🔥 x%d" % mini(combo_count, 5)
	else:
		_combo_pill_panel.visible = false

	_game_case_btn.visible = (active_subject == "word")
	_game_case_btn.text = "aa" if SaveManager.lowercase_mode else "Aa"
	_game_layout_btn.visible = (active_subject == "word" and SaveManager.mode == "free")
	_game_layout_btn.text = "ABC" if SaveManager.kb_layout == "abc" else "Q"
	_game_math_mode_btn.visible = (active_subject == "math")
	_game_math_mode_btn.text = "KLAVYE" if SaveManager.math_mode == "choices" else "4 ŞIK"
	_game_speak_btn.visible = (active_subject in ["preschool", "logic"])
	_sync_audio_buttons()


func _sync_audio_buttons() -> void:
	if _game_sound_btn != null and _game_sound_btn.get_child_count() > 0:
		var cc := _game_sound_btn.get_child(0)
		if cc.get_child_count() > 0 and cc.get_child(0) is GlossyIcons:
			(cc.get_child(0) as GlossyIcons).set_icon("sound_on" if SaveManager.sound_enabled else "sound_off")


func _render_input_area() -> void:
	_keyboard_box.visible = false
	_tilebank_box.visible = false
	_math_keypad_box.visible = false
	_math_choices_box.visible = false
	_preschool_box.visible = false
	_logic_box.visible = false

	var uses_act: bool = (active_subject == "word") or (active_subject == "math" and SaveManager.math_mode == "keypad")
	_act_panel.visible = uses_act

	if active_subject == "logic":
		_logic_box.visible = true
		_render_logic_ui()
	elif active_subject == "math":
		if SaveManager.math_mode == "choices":
			_math_choices_box.visible = true
			_render_math_choices()
		else:
			_math_keypad_box.visible = true
			_render_math_keypad()
	elif active_subject == "preschool":
		_preschool_box.visible = true
		_render_preschool_ui()
	else:
		if SaveManager.mode == "tiles":
			_tilebank_box.visible = true
			_render_tilebank()
		else:
			_keyboard_box.visible = true
			_render_keyboard()


func _render_logic_ui() -> void:
	for c in _logic_box.get_children():
		c.queue_free()

	var pal: Dictionary = UITheme.get_stage_palette("logic", is_arena or is_iq_test)

	var q_card := PanelContainer.new()
	q_card.add_theme_stylebox_override("panel", UITheme.card_box(Color(1, 1, 1, 0.94), 18, pal["border"], 2, 4, 14, 8))
	var qlbl := Label.new()
	var q_raw: String = str(current_logic_puzzle.get("question", ""))
	qlbl.text = "🧩  " + q_raw
	qlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	qlbl.add_theme_font_override("font", _font_bold)
	qlbl.add_theme_font_size_override("font_size", 17 if q_raw.length() <= 52 else 14)
	qlbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	q_card.add_child(qlbl)
	_logic_box.add_child(q_card)

	# Visual inner board (Image 8 rounded lighter board!)
	var vtype: String = str(current_logic_puzzle.get("visual_type", "none"))
	if vtype != "none":
		var board := PanelContainer.new()
		board.size_flags_vertical = Control.SIZE_EXPAND_FILL
		board.add_theme_stylebox_override("panel", UITheme.card_box(pal["inner"], 24, pal["border"], 2, 0, 14, 12))
		var bvb := VBoxContainer.new()
		bvb.alignment = BoxContainer.ALIGNMENT_CENTER
		bvb.add_theme_constant_override("separation", 6)

		if vtype == "equations":
			var eqs: Array = current_logic_puzzle.get("equations", [])
			for eq_s in eqs:
				var el := Label.new()
				el.text = str(eq_s)
				el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				el.add_theme_font_override("font", _font_bold)
				el.add_theme_font_size_override("font_size", 19 if eqs.size() <= 3 else 16)
				el.add_theme_color_override("font_color", UITheme.TEXT_DARK)
				bvb.add_child(el)
		elif vtype == "matrix":
			var cols: int = maxi(2, int(current_logic_puzzle.get("matrix_cols", 2)))
			var cells: Array = current_logic_puzzle.get("matrix_cells", [])
			var cc := CenterContainer.new()
			var mg := GridContainer.new()
			mg.columns = cols
			mg.add_theme_constant_override("h_separation", 8)
			mg.add_theme_constant_override("v_separation", 8)
			var csz: int = 38 if cols >= 4 else (48 if cols == 3 else 56)
			for cv in cells:
				var txt: String = str(cv)
				var is_q: bool = (txt == "?")
				var cp := PanelContainer.new()
				cp.custom_minimum_size = Vector2(csz, csz)
				cp.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_GOLD_BG if is_q else Color.WHITE, 12, UITheme.STAR_GOLD if is_q else UITheme.TILE_BORDER, 2, 0, 4, 2))
				var cl := Label.new()
				cl.text = txt
				cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				cl.add_theme_font_override("font", _font_bold)
				cl.add_theme_font_size_override("font_size", 20 if cols <= 2 else 17)
				cl.add_theme_color_override("font_color", UITheme.PILL_GOLD_FG if is_q else UITheme.TEXT_DARK)
				cp.add_child(cl)
				mg.add_child(cp)
			cc.add_child(mg)
			bvb.add_child(cc)
		elif vtype == "spatial_cubes":
			var note := Label.new()
			note.text = str(current_logic_puzzle.get("spatial_note", "👆 3D küpü döndürerek incele!"))
			note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			note.add_theme_font_override("font", _font_reg)
			note.add_theme_font_size_override("font_size", 13)
			note.add_theme_color_override("font_color", UITheme.PRIMARY)
			bvb.add_child(note)
			var ctrl_row := HBoxContainer.new()
			ctrl_row.add_theme_constant_override("separation", 8)
			for spec in [
				{"lbl": "🔄 90°", "mode": "rotate90"},
				{"lbl": "👁 Üstten", "mode": "top"},
				{"lbl": "📐 3D Açı", "mode": "iso"}
			]:
				var md: String = str(spec["mode"])
				var cb := _make_3d_button(str(spec["lbl"]), Color.WHITE, UITheme.TILE_BORDER, UITheme.TEXT_DARK, 13, 999, 36)
				cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				cb.pressed.connect(func():
					SoundFX.play_rotate()
					_bridge_world.snap_spatial_view(md)
				)
				ctrl_row.add_child(cb)
			bvb.add_child(ctrl_row)
		else:
			var rt: String = str(current_logic_puzzle.get("rule_text", ""))
			var rl := Label.new()
			rl.text = rt
			rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rl.add_theme_font_override("font", _font_bold)
			rl.add_theme_font_size_override("font_size", 20 if vtype == "rule_box" else 16)
			rl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
			bvb.add_child(rl)

		board.add_child(bvb)
		_logic_box.add_child(board)

	# Big 2x2 Pure-White Tactile Answer Tiles (Image 8!)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	var opts: Array = current_logic_puzzle.get("options", [])
	var is_multi: bool = (str(current_logic_puzzle.get("kind", "")) == "cubes_top_view")
	for i in range(opts.size()):
		var txt: String = str(opts[i])
		var elim: bool = logic_eliminated.has(i)
		var fsz: int = 13 if is_multi else (28 if txt.length() <= 3 else (19 if txt.length() <= 10 else 14))
		var b := UITheme.make_answer_tile(txt, _font_bold, fsz, 74 if is_multi else 68, UITheme.CORAL_RED if elim else UITheme.TILE_BORDER)
		b.autowrap_mode = TextServer.AUTOWRAP_OFF if is_multi else TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = elim
		if elim:
			b.modulate = Color(1, 1, 1, 0.35)
		b.pressed.connect(func(): _on_logic_option_tap(i))
		grid.add_child(b)
		_animate_choice_card(b, i, logic_eliminated.is_empty(), i == _last_wrong_choice_idx)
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
		correct_in_session += 1
		if is_arena:
			arena_player_score += 1
			var el_ms: int = maxi(500, Time.get_ticks_msec() - arena_start_ms)
			arena_step_times_ms.append(el_ms)
			if arena_mode == "live":
				ArenaNetwork.report_progress(arena_player_score, bridge_index + 1, bridge_index >= arena_pregen_puzzles.size() - 1, el_ms)
			_update_arena_bar()
		if _celebration_fx != null:
			_celebration_fx.spawn_burst(get_global_mouse_position(), 22)
		if is_spatial:
			_bridge_world.hide_spatial_cubes(true)
		var tok: String = str(current_logic_puzzle["answer_bridge_token"])
		slot_letters[m_idx] = tok
		_bridge_world.set_slot_letters(slot_letters, m_idx, true)
		level_words_built.append(str(current_logic_puzzle.get("win_chip", tok)))
		SaveManager.record_logic_solved(is_spatial)
		SaveManager.record_skill_attempt(sk_cat, true)
		var grade: int = int(current_world.get("grade", 1))
		_award_and_cross(str(current_logic_puzzle.get("explain_text", "Mükemmel!")), 110 + grade * 12, 10 + grade, "Harika!")
	else:
		logic_eliminated[idx] = true
		_last_wrong_choice_idx = idx
		_apply_wrong_answer_penalty(sk_cat, "Yanlış cevap! Kurala tekrar bak.")
		_render_logic_ui()


func _render_preschool_ui() -> void:
	for c in _preschool_box.get_children():
		c.queue_free()

	var q_card := PanelContainer.new()
	q_card.add_theme_stylebox_override("panel", UITheme.card_box(Color(1, 1, 1, 0.94), 18, UITheme.STAGE_PRESCHOOL_BORDER, 2, 4, 14, 8))
	var qlbl := Label.new()
	qlbl.text = "✨  " + str(current_preschool_puzzle.get("question", ""))
	qlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	qlbl.add_theme_font_override("font", _font_bold)
	qlbl.add_theme_font_size_override("font_size", 18)
	qlbl.add_theme_color_override("font_color", Color("#262D1F"))
	q_card.add_child(qlbl)
	_preschool_box.add_child(q_card)

	var vp: String = str(current_preschool_puzzle.get("visual_prompt", ""))
	if vp != "":
		var pill_c := CenterContainer.new()
		var vpill := PanelContainer.new()
		vpill.add_theme_stylebox_override("panel", UITheme.flat_pill(Color.WHITE, Color.TRANSPARENT, 0, 26, 8))
		var vpl := Label.new()
		vpl.text = vp
		vpl.add_theme_font_override("font", _font_bold)
		vpl.add_theme_font_size_override("font_size", 28 if vp.length() <= 6 else 22)
		vpl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		vpill.add_child(vpl)
		pill_c.add_child(vpill)
		_preschool_box.add_child(pill_c)

	# Soft inner rounded board (Image 8 center card!)
	var board := PanelContainer.new()
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.STAGE_PRESCHOOL_INNER, 26, UITheme.STAGE_PRESCHOOL_BORDER, 2, 0, 14, 14))
	var b_info := Label.new()
	var opts: Array = current_preschool_puzzle.get("options", [])
	b_info.text = str(current_preschool_puzzle.get("hint_text", "Doğru seçeneğe dokun!"))
	b_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_info.add_theme_font_override("font", _font_bold)
	b_info.add_theme_font_size_override("font_size", 16)
	b_info.add_theme_color_override("font_color", Color("#404B35"))
	board.add_child(b_info)
	_preschool_box.add_child(board)

	# Big pure-white rounded answer tiles row (Image 8!)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	for i in range(opts.size()):
		var o: Dictionary = opts[i]
		var elim: bool = preschool_eliminated.has(i)
		var is_hl: bool = (i == preschool_highlight_idx)
		var bcol: Color = UITheme.SUCCESS_BORDER if is_hl else (UITheme.CORAL_RED if elim else UITheme.TILE_BORDER)
		var btn := UITheme.make_answer_tile("", _font_bold, 20, 92, bcol)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = elim
		if elim:
			btn.modulate = Color(1, 1, 1, 0.30)
		var cv := VBoxContainer.new()
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_theme_constant_override("separation", 2)
		var ic := Label.new()
		ic.text = str(o.get("icon", ""))
		ic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ic.add_theme_font_size_override("font_size", mini(36, int(o.get("icon_size", 34))))
		var lb := Label.new()
		lb.text = str(o.get("label", ""))
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.add_theme_font_override("font", _font_bold)
		lb.add_theme_font_size_override("font_size", 14)
		lb.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		cv.add_child(ic)
		cv.add_child(lb)
		btn.add_child(cv)
		btn.pressed.connect(func(): _on_preschool_option_tap(i))
		row.add_child(btn)
		_animate_choice_card(btn, i, preschool_eliminated.is_empty(), i == _last_wrong_choice_idx)
	_last_wrong_choice_idx = -1
	_preschool_box.add_child(row)


func _on_preschool_option_tap(idx: int) -> void:
	if is_busy or preschool_eliminated.has(idx):
		return
	var ans_idx: int = int(current_preschool_puzzle["answer_idx"])
	var m_idx: int = int(current_preschool_puzzle["missing_idx"])
	var opts: Array = current_preschool_puzzle["options"]
	if idx == ans_idx:
		is_busy = true
		correct_in_session += 1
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
		_apply_wrong_answer_penalty("preschool", "Başka bir kart deneyelim!")
		SoundFX.speak_clip_or_tr("bir_daha_deneyelim", "Bir daha deneyelim!")
		_render_preschool_ui()


func _build_math_expr_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.card_box(Color.WHITE, 22, UITheme.STAGE_MATH_BORDER, 2, 6, 18, 12))
	var lbl := Label.new()
	var parts: Array[String] = []
	var tokens: Array = current_math_problem.get("tokens", [])
	for i in range(tokens.size()):
		parts.append((math_input_str if math_input_str != "" else "?") if i == math_missing_idx else str(tokens[i]))
	lbl.text = "  ".join(parts)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", _font_bold)
	lbl.add_theme_font_size_override("font_size", 28 if lbl.text.length() <= 16 else 22)
	lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	card.add_child(lbl)
	return card


func _render_math_choices() -> void:
	for c in _math_choices_box.get_children():
		c.queue_free()
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_math_choices_box.add_child(sp)
	_math_choices_box.add_child(_build_math_expr_card())
	var sp2 := Control.new()
	sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_math_choices_box.add_child(sp2)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	var choices: Array = current_math_problem.get("choices", [])
	for i in range(choices.size()):
		var val: String = str(choices[i])
		var elim: bool = math_eliminated.has(i)
		var btn := UITheme.make_answer_tile(val, _font_bold, 30, 78, UITheme.CORAL_RED if elim else UITheme.TILE_BORDER)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = elim
		if elim:
			btn.modulate = Color(1, 1, 1, 0.35)
		btn.pressed.connect(func(): _on_math_choice_tap(i, val))
		grid.add_child(btn)
		_animate_choice_card(btn, i, math_eliminated.is_empty(), i == _last_wrong_choice_idx)
	_last_wrong_choice_idx = -1
	_math_choices_box.add_child(grid)


func _render_math_keypad() -> void:
	for c in _math_keypad_box.get_children():
		c.queue_free()
	_math_keypad_box.add_child(_build_math_expr_card())
	var rows := [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["SIGN", "0", "BACK"]]
	for row in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		for k in row:
			if k == "SIGN":
				var sb := UITheme.make_answer_tile("±", _font_bold, 24, 52, UITheme.STAR_GOLD, UITheme.PILL_GOLD_BG, UITheme.PILL_GOLD_FG)
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.pressed.connect(_on_math_toggle_sign)
				hb.add_child(sb)
			elif k == "BACK":
				var bk := UITheme.make_answer_tile("⌫", _font_bold, 22, 52, UITheme.CORAL_RED, UITheme.PILL_CORAL_BG, UITheme.PILL_CORAL_FG)
				bk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				bk.pressed.connect(_on_math_backspace)
				hb.add_child(bk)
			else:
				var d: String = str(k)
				var db := UITheme.make_answer_tile(d, _font_bold, 24, 52, UITheme.TILE_BORDER)
				db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				db.pressed.connect(func(): _on_math_digit(d))
				hb.add_child(db)
		_math_keypad_box.add_child(hb)


func _render_keyboard() -> void:
	for c in _keyboard_box.get_children():
		c.queue_free()
	var rows: Array = KB_ROWS_Q if SaveManager.kb_layout == "q" else KB_ROWS_ABC
	for row in rows:
		var rbox := HBoxContainer.new()
		rbox.add_theme_constant_override("separation", 4)
		for key_str in row:
			var k: String = str(key_str)
			if k == "BACK":
				var back := _make_3d_button("⌫", UITheme.PILL_CORAL_BG, UITheme.CORAL_RED, UITheme.PILL_CORAL_FG, 18, 12, 46)
				back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				back.size_flags_stretch_ratio = 1.4
				back.pressed.connect(_on_backspace)
				rbox.add_child(back)
			else:
				var is_v: bool = WordDB.is_vowel(k)
				var disp: String = WordDB.format_letter(k, SaveManager.lowercase_mode)
				var kb := _make_3d_button(disp, Color("#FFF4E0") if is_v else Color.WHITE, Color("#F5C17B") if is_v else UITheme.TILE_BORDER, Color("#9C4A00") if is_v else UITheme.TEXT_DARK, 17, 11, 46)
				kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				kb.pressed.connect(func(): _on_letter_input(k))
				rbox.add_child(kb)
		_keyboard_box.add_child(rbox)


func _render_tilebank() -> void:
	for c in _tilebank_box.get_children():
		c.queue_free()
	if not current_hint.is_empty():
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.card_box(Color.WHITE, 18, UITheme.STAGE_WORD_BORDER, 2, 6, 12, 10))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		var em := Label.new()
		em.text = str(current_hint.get("emoji", "💡"))
		em.add_theme_font_size_override("font_size", 26)
		var cl := Label.new()
		cl.text = str(current_hint.get("clue", ""))
		cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl.add_theme_font_override("font", _font_bold)
		cl.add_theme_font_size_override("font_size", 14)
		cl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		hb.add_child(em)
		hb.add_child(cl)
		card.add_child(hb)
		_tilebank_box.add_child(card)
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	for tile in tile_bank:
		var tid: int = int(tile["id"])
		var used: bool = bool(tile["used"])
		var disp: String = WordDB.format_letter(str(tile["letter"]), SaveManager.lowercase_mode)
		var btn := UITheme.make_answer_tile(disp, _font_bold, 24, 58, UITheme.STAGE_WORD_BORDER)
		btn.custom_minimum_size = Vector2(58, 58)
		btn.disabled = used
		if used:
			btn.modulate = Color(1, 1, 1, 0.28)
		btn.pressed.connect(func(): _on_tile_tap(tid))
		flow.add_child(btn)
	var back := UITheme.make_answer_tile("⌫", _font_bold, 22, 58, UITheme.CORAL_RED, UITheme.PILL_CORAL_BG, UITheme.PILL_CORAL_FG)
	back.custom_minimum_size = Vector2(58, 58)
	back.pressed.connect(_on_backspace)
	flow.add_child(back)
	_tilebank_box.add_child(flow)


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
	for i in range(gap_count):
		if not locked_slots.has(i):
			slot_letters[i] = ""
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
	if is_busy or active_subject != "math" or math_input_str.length() >= 5:
		return
	math_input_str = d if math_input_str == "0" else (("-" + d) if math_input_str == "-0" else math_input_str + d)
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
		_apply_wrong_answer_penalty("math", "%s değil! Tekrar dene." % val)
		_render_math_choices()

func _update_build_button() -> void:
	if _build_btn == null:
		return
	if active_subject == "math":
		var valid: bool = (math_input_str != "" and math_input_str != "-")
		_build_btn.disabled = not valid
		_build_btn.text = "CEVABI KONTROL ET ✓" if valid else "CEVABI YAZ"
	elif active_subject == "word":
		var rem: int = _count_empty_slots()
		_build_btn.disabled = (rem > 0)
		_build_btn.text = "KÖPRÜYÜ KUR ✓" if rem <= 0 else "%d HARF KALDI" % rem

func _on_submit_bridge() -> void:
	if is_busy:
		return
	if active_subject == "math":
		if math_input_str == str(current_math_problem["answer_str"]):
			_complete_math_success()
		else:
			_apply_wrong_answer_penalty("math", "%s değil! Tekrar hesapla." % math_input_str)
		return
	if active_subject != "word" or _count_empty_slots() > 0:
		return
	var word: String = WordDB.to_tr_upper("".join(slot_letters))
	if not WordDB.matches_locked(word, locked_slots):
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("!", "Altın kilitli harfleri korumalısın!", "warn", true)
		return
	if used_words_session.has(word):
		SoundFX.play_wobble()
		_bridge_world.trigger_wobble()
		_show_banner("!", "\"%s\" kelimesini zaten kullandın!" % word, "warn", true)
		return
	if not WordDB.is_valid_word(word, gap_count):
		_apply_wrong_answer_penalty("word", "\"%s\" sözlükte yok!" % word)
		return
	is_busy = true
	correct_in_session += 1
	used_words_session[word] = true
	level_words_built.append(word)
	SaveManager.record_word(word)
	SaveManager.record_skill_attempt("word", true)
	var rare_c: int = WordDB.count_rare_letters(word)
	_award_and_cross(word, gap_count * 20 + rare_c * 15, gap_count * 2 + rare_c, WordDB.to_tr_lower(word))

func _complete_math_success() -> void:
	is_busy = true
	correct_in_session += 1
	var solved: String = str(current_math_problem["solved_expr"])
	level_words_built.append(solved)
	SaveManager.record_math_solved()
	SaveManager.record_skill_attempt("math", true)
	var grade: int = int(current_world.get("grade", 1))
	_award_and_cross(solved, 80 + grade * 12, 8 + grade, str(current_math_problem["answer_str"]))

func _apply_wrong_answer_penalty(skill_cat: String, base_msg: String) -> void:
	SaveManager.record_skill_attempt(skill_cat, false)
	if SaveManager.consume_mistake_shield():
		SoundFX.play_ui_click()
		_bridge_world.trigger_wobble()
		_show_banner("🛡️", "Hata Kalkanı seni korudu! Kesinti yok (Kalan: %d)" % SaveManager.mistake_shields, "info", true)
		return
	mistakes_in_level += 1
	question_mistakes += 1
	combo_count = 0
	var coin_pen: int = 4
	var xp_pen: int = 20
	var trophy_pen: int = 3
	if active_subject == "preschool":
		coin_pen = 2; xp_pen = 10; trophy_pen = 1
	elif is_arena or is_daily or is_iq_test:
		coin_pen = 5; xp_pen = 25; trophy_pen = 4
	SaveManager.apply_wrong_penalty(coin_pen, xp_pen, trophy_pen)
	session_penalty_coins += coin_pen
	session_penalty_xp += xp_pen
	session_penalty_trophies += trophy_pen
	session_coins -= coin_pen
	session_score -= xp_pen
	session_trophies -= trophy_pen
	_render_hud()
	if _game_timer_lbl != null:
		_game_timer_lbl.add_theme_color_override("font_color", Color("#E03131"))
		var ftw: Tween = _game_timer_lbl.create_tween()
		ftw.tween_interval(0.35)
		ftw.tween_callback(func():
			if is_instance_valid(_game_timer_lbl):
				_game_timer_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		)
	SoundFX.play_wobble()
	_bridge_world.trigger_wobble()
	_show_banner("⚠️", "%s  (−%d 💰, −%d XP, −%d 🏆)" % [base_msg, coin_pen, xp_pen, trophy_pen], "error", true)


func _award_and_cross(label_txt: String, base_pts: int, base_coins: int, speak_word: String) -> void:
	combo_count += 1
	var bonus_mult: int = 2 if is_bonus_bridge else 1
	var combo_mult: int = mini(combo_count, 5)
	var q_mult: float = 1.0 if question_mistakes == 0 else (0.70 if question_mistakes == 1 else (0.45 if question_mistakes == 2 else 0.25))
	var pts: int = maxi(10, int(round(float(base_pts * bonus_mult * combo_mult) * q_mult)))
	var gained_coins: int = maxi(2, int(round(float(base_coins * bonus_mult + (2 if combo_count >= 2 else 0)) * q_mult)))
	var gained_trophies: int = maxi(2, int(round(float(8 * bonus_mult) * q_mult)))
	session_score += pts
	session_coins += gained_coins
	session_trophies += gained_trophies
	SaveManager.add_score_and_coins(pts, gained_coins, combo_count)
	SaveManager.add_trophies(gained_trophies)

	if is_blitz:
		blitz_solved += 1
		if combo_count >= 3:
			blitz_time_left += 3.0
	_render_hud()
	var p_idx: int = randi() % PRAISE_WORDS.size()
	if combo_count >= 2:
		SoundFX.play_combo(combo_count)
	else:
		SoundFX.play_bridge_success()
	if question_mistakes == 0:
		_show_banner("★", "%s (+%d XP, +%d 💰, +%d 🏆)" % [label_txt, pts, gained_coins, gained_trophies], "success", false)
	else:
		_show_banner("✓", "%s (+%d XP, +%d 💰 • %d hata kesintisi)" % [label_txt, pts, gained_coins, question_mistakes], "success", false)
	_check_achievements()

	if is_blitz:
		await get_tree().create_timer(0.36).timeout
		if is_blitz and blitz_time_left > 0.0 and _game_screen.visible:
			_setup_current_bridge()
		return

	SoundFX.speak_clip_or_tr(PRAISE_CLIP_IDS[p_idx], PRAISE_WORDS[p_idx] if (speak_word == "" or speak_word == "Harika!") else ("%s! %s" % [speak_word, PRAISE_WORDS[p_idx]]))
	_bridge_world.trigger_crossing(
		func(step_idx: int): SoundFX.play_footstep(step_idx),
		func(): _on_bridge_crossed(),
		combo_count >= 2
	)

func _finish_blitz() -> void:
	is_blitz = false
	is_busy = true
	SaveManager.record_blitz_best(active_subject, blitz_solved)
	SaveManager.record_daily_activity()
	_check_achievements()
	SoundFX.play_level_win()
	_open_win_modal(3 if blitz_solved >= 10 else (2 if blitz_solved >= 5 else 1), true)

func _on_bridge_crossed() -> void:
	if is_endless:
		endless_streak += 1
		SaveManager.record_endless_best_for(active_subject, endless_streak)
		_check_achievements()
		await get_tree().create_timer(0.38).timeout
		_bridge_world.trigger_pan_next(func(): _setup_current_bridge())
		return

	var total_b: int = current_level["gaps"].size() if active_subject == "word" else current_level["bridges"].size()
	if bridge_index < total_b - 1:
		bridge_index += 1
		await get_tree().create_timer(0.42).timeout
		_bridge_world.trigger_pan_next(func(): _setup_current_bridge())
	else:
		_bridge_world.trigger_celebration()
		SoundFX.play_level_win()
		var penalty: int = mistakes_in_level + hints_used_in_level
		var stars: int = 3 if penalty == 0 else (2 if penalty <= 2 else 1)
		SaveManager.record_daily_activity()

		if is_arena:
			ArenaNetwork.stop_live_polling()
			var outcome: String = "win" if arena_player_score > arena_opp_score else ("draw" if arena_player_score == arena_opp_score else "loss")
			SaveManager.record_arena_result(outcome)
			session_trophies += 30 if outcome == "win" else (8 if outcome == "draw" else -15)
			ArenaNetwork.submit_finished_run(str(SaveManager.get_network_identity()["tier"]), arena_player_score, arena_step_times_ms)
		elif is_iq_test:
			var iq_est: int = clampi(98 + correct_in_session * 5 - mistakes_in_level * 2, 95, 138)
			var iq_lbl: String = "Üstün Yetenekli" if iq_est >= 128 else ("Çok Parlak" if iq_est >= 118 else "Güçlü Potansiyel")
			SaveManager.record_iq_result(iq_est, iq_lbl)
			SaveManager.add_trophies(40)
			SaveManager.add_score_and_coins(160, 40, combo_count)
			session_coins += 40
			session_score += 160
			session_trophies += 40
		elif is_daily:
			var already_done: bool = SaveManager.is_daily_logic_done_today() if active_subject == "logic" else (SaveManager.is_daily_math_done_today() if active_subject == "math" else SaveManager.is_daily_done_today())
			if active_subject == "logic": SaveManager.mark_daily_logic_completed()
			elif active_subject == "math": SaveManager.mark_daily_math_completed()
			else: SaveManager.mark_daily_completed()
			if not already_done:
				session_coins += 50
				session_score += 200
		elif is_adaptive or is_spatial_session or is_cognitive_game:
			SaveManager.add_score_and_coins(120, 30, combo_count)
			session_coins += 30
			session_score += 120
		else:
			SaveManager.record_level_stars(int(current_level["id"]), stars)
			_stars_revision += 1
			if mistakes_in_level == 0 and hints_used_in_level == 0:
				SaveManager.record_flawless_level()
				SaveManager.add_score_and_coins(60, 20, combo_count)
				SaveManager.add_trophies(12)
				session_coins += 20
				session_score += 60
				session_trophies += 12
		_check_achievements()
		await get_tree().create_timer(0.85).timeout
		_open_win_modal(stars, false)


func _on_hint() -> void:
	if is_busy:
		return
	SoundFX.play_hint()
	hints_used_in_level += 1
	if active_subject == "logic":
		if not logic_hint_shown:
			logic_hint_shown = true
			var ht: String = str(current_logic_puzzle.get("hint_text", ""))
			_show_banner("💡", ht, "info", false)
			SoundFX.speak_tr(ht)
			return
		var opts: Array = current_logic_puzzle.get("options", [])
		var ans_idx: int = int(current_logic_puzzle["answer_idx"])
		var rm: int = 0
		for i in range(opts.size()):
			if i != ans_idx and not logic_eliminated.has(i):
				logic_eliminated[i] = true
				rm += 1
				if rm >= 2: break
		_render_logic_ui()
	elif active_subject == "math":
		if not math_hint_shown:
			math_hint_shown = true
			_show_banner("💡", str(current_math_problem.get("hint_step", "")), "info", false)
			return
		if SaveManager.math_mode == "choices":
			var chs: Array = current_math_problem.get("choices", [])
			var ans_s: String = str(current_math_problem["answer_str"])
			var rm: int = 0
			for i in range(chs.size()):
				if str(chs[i]) != ans_s and not math_eliminated.has(i):
					math_eliminated[i] = true
					rm += 1
					if rm >= 2: break
			_render_math_choices()
		else:
			math_input_str = str(current_math_problem["answer_str"])
			slot_letters[math_missing_idx] = math_input_str
			_bridge_world.set_slot_letters(slot_letters, math_missing_idx, true)
			_render_math_keypad()
			_update_build_button()
	elif active_subject == "preschool":
		var ans_idx: int = int(current_preschool_puzzle["answer_idx"])
		if preschool_hint_stage == 0:
			preschool_hint_stage = 1
			_show_banner("💡", str(current_preschool_puzzle.get("hint_text", "")), "info", false)
		else:
			preschool_highlight_idx = ans_idx
			_render_preschool_ui()
	else:
		if current_hint.is_empty():
			current_hint = WordDB.find_matching_hint(gap_count, locked_slots, used_words_session)
			_show_banner(str(current_hint.get("emoji", "💡")), "%s (%d harf)" % [str(current_hint.get("clue", "")), gap_count], "info", false)
			return
		var target: String = str(current_hint.get("word", ""))
		for i in range(gap_count):
			if not locked_slots.has(i) and slot_letters[i] != target.substr(i, 1):
				slot_letters[i] = target.substr(i, 1)
				player_fill_order.append(i)
				_bridge_world.set_slot_letters(slot_letters, i, true)
				_update_build_button()
				break


func _on_speak_current_question() -> void:
	SoundFX.play_ui_click()
	if active_subject == "logic":
		SoundFX.speak_tr(str(current_logic_puzzle.get("speak_text", current_logic_puzzle.get("question", ""))))
	elif active_subject == "preschool":
		SoundFX.speak_tr(str(current_preschool_puzzle.get("speak_text", current_preschool_puzzle.get("question", ""))))

func _show_banner(emoji: String, text: String, variant: String, auto_hide: bool) -> void:
	_banner_emoji_lbl.text = emoji
	_banner_text_lbl.text = text
	var bg: Color = Color("#FFF5F5") if variant == "error" else Color(1, 1, 1, 0.96)
	var br: Color = UITheme.CORAL_RED if variant == "error" else (UITheme.SUCCESS_GREEN if variant == "success" else (UITheme.STAR_GOLD if variant == "warn" else UITheme.PRIMARY))
	_banner_panel.add_theme_stylebox_override("panel", UITheme.card_box(bg, 16, br, 2, 8, 12, 8))
	_banner_panel.visible = true
	_pop_control(_banner_panel, 0.92, 1.03)
	banner_timer = 3.0 if auto_hide else 0.0

func _hide_banner() -> void:
	banner_timer = 0.0
	if _banner_panel != null:
		_banner_panel.visible = false

func _show_toast(txt: String) -> void:
	if _toast_panel == null:
		return
	_toast_lbl.text = txt
	_toast_panel.visible = true
	_toast_panel.modulate = Color(1, 1, 1, 0)
	var tw: Tween = create_tween()
	tw.tween_property(_toast_panel, "modulate:a", 1.0, 0.16)
	_toast_timer = 3.2

func _build_achievement_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_toast_panel.offset_left = 18
	_toast_panel.offset_right = -18
	_toast_panel.offset_top = _safe_pad_top + 16
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_GOLD_BG, 20, UITheme.STAR_GOLD, 2, 12, 14, 10))
	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_lbl.add_theme_font_override("font", _font_bold)
	_toast_lbl.add_theme_font_size_override("font_size", 14)
	_toast_lbl.add_theme_color_override("font_color", UITheme.PILL_GOLD_FG)
	_toast_panel.add_child(_toast_lbl)
	add_child(_toast_panel)

func _check_achievements() -> void:
	var unlocked: Array[Dictionary] = AchievementData.check_and_unlock_all()
	if not unlocked.is_empty():
		_show_achievement_toast_list(unlocked)

func _show_achievement_toast_list(list: Array) -> void:
	if list.is_empty():
		return
	var first: Dictionary = list[0]
	_show_toast("🏆 Rozet Açıldı: %s %s (+%d 💰)" % [first["icon"], first["title"], int(first["reward"])])
	SoundFX.play_achievement()
	if _home_screen != null and _home_screen.visible:
		_render_home()

# ==================== SETTINGS TOGGLES & CALLBACKS ====================
func _on_toggle_sound() -> void:
	SaveManager.sound_enabled = not SaveManager.sound_enabled
	SaveManager.save_data_deferred()
	SoundFX.sync_bgm()
	_sync_audio_buttons()
	if SaveManager.sound_enabled: SoundFX.play_ui_click()

func _on_toggle_case() -> void:
	SaveManager.lowercase_mode = not SaveManager.lowercase_mode
	SaveManager.save_data_deferred()
	_bridge_world.set_lowercase_mode(SaveManager.lowercase_mode)
	_render_hud()
	_render_input_area()

func _on_toggle_layout() -> void:
	SaveManager.kb_layout = "q" if SaveManager.kb_layout == "abc" else "abc"
	SaveManager.save_data_deferred()
	_render_hud()
	_render_keyboard()

func _on_toggle_math_mode() -> void:
	if is_busy: return
	SaveManager.math_mode = "choices" if SaveManager.math_mode == "keypad" else "keypad"
	SaveManager.save_data_deferred()
	_render_hud()
	_render_input_area()
	_update_build_button()

func _sync_world_cosmetics() -> void:
	if _bridge_world != null:
		_bridge_world.set_cosmetics(SaveManager.equipped_accessory, SaveManager.equipped_bridge, SaveManager.equipped_trail)

func _on_cosmetics_changed() -> void:
	_sync_world_cosmetics()
	_render_home()

func _on_profile_changed() -> void:
	_stars_revision += 1
	SoundFX.sync_bgm()
	if _bridge_world != null:
		_bridge_world.set_character(SaveManager.selected_char)
		_sync_world_cosmetics()
	_render_home()

func _on_onboarding_finished(prof: Dictionary) -> void:
	_onboarding_ui.visible = false
	_stars_revision += 1
	SoundFX.sync_bgm()
	if _bridge_world != null:
		_bridge_world.set_character(SaveManager.selected_char)
		_sync_world_cosmetics()
	var pref: String = str(prof.get("preferred_subject", "logic"))
	if pref in ["preschool", "logic", "math", "word"]:
		SaveManager.selected_subject = pref
	_switch_home_tab(0)
	_show_screen("home")
	_show_toast("🎉 Hoş geldin %s! Maceran başlıyor!" % str(prof.get("name", "Kaşif")))

func _on_onboarding_cancelled() -> void:
	_show_screen("home")

func _fmt_signed(val: int) -> String:
	return ("+%d" % val) if val >= 0 else ("−%d" % abs(val))

func _update_win_reward_label() -> void:
	if _win_reward_lbl != null:
		_win_reward_lbl.text = "%s XP  •  %s 💰 Altın  •  %s 🏆 Kupa" % [_fmt_signed(session_score), _fmt_signed(session_coins), _fmt_signed(session_trophies)]

func _on_celebration_balloon_popped(_pos: Vector2) -> void:
	SaveManager.add_score_and_coins(5, 1, 1)
	session_score += 5
	session_coins += 1
	_update_win_reward_label()

# ==================== PORTRAIT MODALS (WIN, CHARACTERS, SETTINGS) ====================
func _make_modal_overlay() -> Control:
	var ov := Control.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.visible = false
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.10, 0.08, 0.22, 0.56)
	ov.add_child(dim)
	add_child(ov)
	return ov

func _get_next_id_for_active() -> int:
	if is_arena or is_iq_test or is_cognitive_game or is_daily or is_adaptive or is_spatial_session:
		return -1
	if active_subject == "logic": return LogicData.get_next_level_id(int(current_level["id"]))
	elif active_subject == "math": return MathGenerator.get_next_level_id(int(current_level["id"]))
	elif active_subject == "preschool": return PreschoolData.get_next_level_id(int(current_level["id"]))
	return LevelData.get_next_level_id(int(current_level["id"]))

func _build_win_modal() -> void:
	_modal_win = _make_modal_overlay()
	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mg.add_theme_constant_override("margin_left", 22)
	mg.add_theme_constant_override("margin_right", 22)
	var cc := CenterContainer.new()
	cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mg.add_child(cc)
	_modal_win.add_child(mg)

	var card := PanelContainer.new()
	_win_card = card
	card.resized.connect(func(): card.pivot_offset = card.size * 0.5)
	card.custom_minimum_size = Vector2(468, 0)
	card.add_theme_stylebox_override("panel", UITheme.card_box(Color.WHITE, 28, UITheme.BORDER_LIGHT, 1, 20, 20, 22))
	cc.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	_win_title_lbl = Label.new()
	_win_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_win_title_lbl.add_theme_font_override("font", _font_bold)
	_win_title_lbl.add_theme_font_size_override("font_size", 24)
	_win_title_lbl.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	vb.add_child(_win_title_lbl)

	_win_sub_lbl = Label.new()
	_win_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_win_sub_lbl.add_theme_font_override("font", _font_reg)
	_win_sub_lbl.add_theme_font_size_override("font_size", 13)
	_win_sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	vb.add_child(_win_sub_lbl)

	_win_star_panels.clear()
	_win_star_lbls.clear()
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 14)
	for si in range(3):
		var sp := PanelContainer.new()
		sp.custom_minimum_size = Vector2(68, 68)
		sp.resized.connect(func(): sp.pivot_offset = sp.size * 0.5)
		sp.add_theme_stylebox_override("panel", UITheme.card_box(Color("#F3F2FA"), 22, UITheme.BORDER_LIGHT, 2, 0, 0, 0))
		var sl := Label.new()
		sl.text = "☆"
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sl.add_theme_font_size_override("font_size", 38)
		sl.add_theme_color_override("font_color", UITheme.TEXT_SOFT)
		sp.add_child(sl)
		srow.add_child(sp)
		_win_star_panels.append(sp)
		_win_star_lbls.append(sl)
	vb.add_child(srow)

	_win_balloon_hint_lbl = Label.new()
	_win_balloon_hint_lbl.text = "🎈 Balonlara dokunup patlat, +1 💰 kazan!"
	_win_balloon_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_balloon_hint_lbl.add_theme_font_override("font", _font_reg)
	_win_balloon_hint_lbl.add_theme_font_size_override("font_size", 12)
	_win_balloon_hint_lbl.add_theme_color_override("font_color", UITheme.SUCCESS_GREEN)
	vb.add_child(_win_balloon_hint_lbl)

	_win_reward_lbl = Label.new()
	_win_reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_reward_lbl.add_theme_font_override("font", _font_bold)
	_win_reward_lbl.add_theme_font_size_override("font_size", 16)
	_win_reward_lbl.add_theme_color_override("font_color", UITheme.PILL_GOLD_FG)
	vb.add_child(_win_reward_lbl)

	_win_summary_pill = PanelContainer.new()
	_win_summary_pill.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_MINT_BG, 14, Color.TRANSPARENT, 0, 0, 12, 7))
	_win_summary_lbl = Label.new()
	_win_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_win_summary_lbl.add_theme_font_override("font", _font_bold)
	_win_summary_lbl.add_theme_font_size_override("font_size", 12)
	_win_summary_lbl.add_theme_color_override("font_color", UITheme.PILL_MINT_FG)
	_win_summary_pill.add_child(_win_summary_lbl)
	vb.add_child(_win_summary_pill)

	var wb := PanelContainer.new()
	wb.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.BG_CANVAS, 18, UITheme.BORDER_LIGHT, 1, 0, 10, 10))
	var wb_v := VBoxContainer.new()
	wb_v.add_theme_constant_override("separation", 6)
	_win_list_title_lbl = Label.new()
	_win_list_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_list_title_lbl.add_theme_font_override("font", _font_reg)
	_win_list_title_lbl.add_theme_font_size_override("font_size", 12)
	_win_list_title_lbl.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	_win_words_flow = HFlowContainer.new()
	_win_words_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	_win_words_flow.add_theme_constant_override("h_separation", 6)
	_win_words_flow.add_theme_constant_override("v_separation", 6)
	wb_v.add_child(_win_list_title_lbl)
	wb_v.add_child(_win_words_flow)
	wb.add_child(wb_v)
	vb.add_child(wb)

	_win_next_btn = UITheme.make_primary_cta("SONRAKİ BÖLÜM →", _font_bold, 54, UITheme.PRIMARY, Color.WHITE, 17)
	_win_next_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		if _celebration_fx != null: _celebration_fx.clear_all()
		_modal_win.visible = false
		var nid: int = _get_next_id_for_active()
		if nid > 0: _start_level(nid, active_subject)
		else: _show_screen("home")
	)
	vb.add_child(_win_next_btn)

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	var home_b := _make_3d_button("Ana Menü", Color("#F2F1F8"), Color("#DAD8EC"), UITheme.TEXT_DARK, 14, 999, 44)
	home_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_b.pressed.connect(func():
		SoundFX.play_ui_click()
		if _celebration_fx != null: _celebration_fx.clear_all()
		_modal_win.visible = false
		_show_screen("home")
	)
	_win_share_btn = _make_3d_button("📋 Paylaş", UITheme.PILL_LAVENDER_BG, Color("#CFC6F8"), UITheme.PRIMARY, 14, 999, 44)
	_win_share_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_win_share_btn.pressed.connect(func():
		DisplayServer.clipboard_set("🧠 ZekaKöprü 3D\n%s\n🏆 %d kupa | 🔥 Seri: %d gün" % [_win_title_lbl.text, SaveManager.trophies, SaveManager.daily_streak])
		_win_share_btn.text = "✓ Kopyalandı!"
	)
	_win_shop_btn = _make_3d_button("🛍️ Mağaza", UITheme.PILL_GOLD_BG, UITheme.STAR_GOLD, UITheme.PILL_GOLD_FG, 14, 999, 44)
	_win_shop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_win_shop_btn.pressed.connect(func():
		SoundFX.play_ui_click()
		if _celebration_fx != null: _celebration_fx.clear_all()
		_modal_win.visible = false
		_show_screen("home")
		_extra_modals.open_shop()
	)
	brow.add_child(home_b)
	brow.add_child(_win_shop_btn)
	brow.add_child(_win_share_btn)
	vb.add_child(brow)

func _open_win_modal(stars: int, was_blitz: bool = false) -> void:
	_win_share_btn.text = "📋 Paylaş"
	if was_blitz:
		_win_title_lbl.text = "⚡ %d Soru Çözdün!" % blitz_solved
		_win_sub_lbl.text = "Hız Turu Rekorun: %d" % SaveManager.get_blitz_best_for(active_subject)
	elif is_arena:
		var res_t: String = "🏆 Düello Galibiyeti! (+30 kupa)" if arena_player_score > arena_opp_score else ("🤝 Berabere! (+8 kupa)" if arena_player_score == arena_opp_score else "💪 İyi Yarıştı! (−15 kupa)")
		_win_title_lbl.text = res_t
		_win_sub_lbl.text = "Sen %d — %d %s" % [arena_player_score, arena_opp_score, arena_opp_name]
	elif is_iq_test:
		_win_title_lbl.text = "🧠 IQ %d!" % SaveManager.last_iq_score
		_win_sub_lbl.text = "%s • %d/8 doğru yanıt!" % [SaveManager.last_iq_label, correct_in_session]
	else:
		_win_title_lbl.text = "%s Tamam!" % str(current_level.get("title", "Bölüm"))
		_win_sub_lbl.text = "%s köprülerini başarıyla geçtin!" % str(current_world.get("name", ""))

	_update_win_reward_label()
	if _win_summary_pill != null and _win_summary_lbl != null:
		if mistakes_in_level == 0 and hints_used_in_level == 0:
			_win_summary_pill.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_MINT_BG, 14, Color.TRANSPARENT, 0, 0, 12, 7))
			_win_summary_lbl.add_theme_color_override("font_color", UITheme.PILL_MINT_FG)
			if is_arena or is_iq_test or is_daily or is_adaptive or is_spatial_session or is_cognitive_game or was_blitz:
				_win_summary_lbl.text = "🌟 Kusursuz! 0 hata ile tamamladın!"
			else:
				_win_summary_lbl.text = "🌟 Kusursuz! 0 hata → +20 💰, +12 🏆 bonus kazandın!"
		elif mistakes_in_level > 0:
			_win_summary_pill.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_CORAL_BG, 14, Color.TRANSPARENT, 0, 0, 12, 7))
			_win_summary_lbl.add_theme_color_override("font_color", UITheme.PILL_CORAL_FG)
			_win_summary_lbl.text = "❌ %d yanlış cevap → −%d 💰, −%d XP, −%d 🏆 kesildi" % [mistakes_in_level, session_penalty_coins, session_penalty_xp, session_penalty_trophies]
		else:
			_win_summary_pill.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_GOLD_BG, 14, Color.TRANSPARENT, 0, 0, 12, 7))
			_win_summary_lbl.add_theme_color_override("font_color", UITheme.PILL_GOLD_FG)
			_win_summary_lbl.text = "💡 %d ipucu kullanıldı • 3★ için ipuçsuz çöz!" % hints_used_in_level
	_win_list_title_lbl.text = "Tamamladıkların:"
	for c in _win_words_flow.get_children():
		c.queue_free()
	for w in level_words_built:
		_win_words_flow.add_child(UITheme.make_pill(w, UITheme.PILL_MINT_BG, UITheme.PILL_MINT_FG, _font_bold, 12))
	_win_next_btn.visible = (_get_next_id_for_active() > 0)
	_modal_win.visible = true
	_modal_win.modulate = Color(1, 1, 1, 0)
	var tw: Tween = create_tween()
	tw.tween_property(_modal_win, "modulate:a", 1.0, 0.18)
	if _win_card != null:
		_win_card.pivot_offset = _win_card.size * 0.5
		_win_card.scale = Vector2(0.76, 0.76)
		_win_card.create_tween().tween_property(_win_card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in range(_win_star_panels.size()):
		var sp: PanelContainer = _win_star_panels[i]
		var sl: Label = _win_star_lbls[i]
		var earned: bool = (i < stars)
		sp.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.PILL_GOLD_BG if earned else Color("#F3F2FA"), 22, UITheme.STAR_GOLD if earned else UITheme.BORDER_LIGHT, 2, 0, 0, 0))
		sl.text = "★" if earned else "☆"
		sl.add_theme_color_override("font_color", UITheme.STAR_GOLD if earned else UITheme.TEXT_SOFT)
	if _celebration_fx != null:
		_celebration_fx.clear_all()
		_celebration_fx.start_victory(_win_card)

func _build_chars_modal() -> void:
	_modal_chars = _make_modal_overlay()
	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mg.add_theme_constant_override("margin_left", 16)
	mg.add_theme_constant_override("margin_right", 16)
	mg.add_theme_constant_override("margin_top", 50)
	mg.add_theme_constant_override("margin_bottom", 50)
	_modal_chars.add_child(mg)
	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.card_box(Color.WHITE, 26, UITheme.BORDER_LIGHT, 1, 18, 16, 16))
	mg.add_child(card)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)
	var hd := HBoxContainer.new()
	var t := Label.new()
	t.text = "Kahraman & Avatar Seç"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_font_override("font", _font_bold)
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	var cl := UITheme.make_icon_circle_btn("cross_red", 36.0, Color("#F4F3FA"), UITheme.TEXT_DARK)
	cl.pressed.connect(func(): _modal_chars.visible = false)
	hd.add_child(t)
	hd.add_child(cl)
	vb.add_child(hd)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	vb.add_child(sc)
	_chars_grid = GridContainer.new()
	_chars_grid.columns = 2
	_chars_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chars_grid.add_theme_constant_override("h_separation", 12)
	_chars_grid.add_theme_constant_override("v_separation", 12)
	sc.add_child(_chars_grid)

func _open_chars_modal() -> void:
	for c in _chars_grid.get_children():
		c.queue_free()
	for ch in LevelData.CHARACTERS:
		var cid: String = str(ch["id"])
		var req: int = int(ch["stars_required"])
		var unlocked: bool = SaveManager.is_character_unlocked(cid, req)
		var selected: bool = (SaveManager.selected_char == cid)
		var btn := UITheme.make_answer_tile("", _font_bold, 14, 144, UITheme.PRIMARY if selected else UITheme.BORDER_LIGHT, UITheme.PILL_LAVENDER_BG if selected else Color.WHITE)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = not unlocked
		var cv := VBoxContainer.new()
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_theme_constant_override("separation", 6)
		var av_cc := CenterContainer.new()
		av_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		av_cc.add_child(UITheme.make_avatar_widget(cid, 66.0, UITheme.PRIMARY if selected else UITheme.STAR_GOLD, 0.07))
		cv.add_child(av_cc)
		var nm := Label.new()
		nm.text = str(ch["name"])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_override("font", _font_bold)
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", UITheme.TEXT_DARK if unlocked else UITheme.TEXT_MUTED)
		var st := Label.new()
		st.text = "✓ Seçili" if selected else ("Seç" if unlocked else "🔒 %d ★" % req)
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st.add_theme_font_override("font", _font_reg)
		st.add_theme_font_size_override("font_size", 12)
		st.add_theme_color_override("font_color", UITheme.PRIMARY if selected else UITheme.TEXT_MUTED)
		cv.add_child(nm)
		cv.add_child(st)
		btn.add_child(cv)
		if unlocked:
			btn.pressed.connect(func():
				SoundFX.play_hero_cheer()
				SaveManager.selected_char = cid
				SaveManager.save_data()
				_bridge_world.set_character(cid)
				if _world_map_ui != null:
					_world_map_ui.refresh_buddy()
				_render_home()
				_open_chars_modal()
			)
		_chars_grid.add_child(btn)
	UITheme.make_scroll_pass(_chars_grid)
	_modal_chars.visible = true

func _build_settings_modal() -> void:
	_modal_settings = _make_modal_overlay()
	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	mg.add_theme_constant_override("margin_left", 22)
	mg.add_theme_constant_override("margin_right", 22)
	var cc := CenterContainer.new()
	cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mg.add_child(cc)
	_modal_settings.add_child(mg)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(456, 0)
	card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.BG_CANVAS, 28, UITheme.BORDER_LIGHT, 1, 20, 18, 18, UITheme.SHADOW_STRONG))
	cc.add_child(card)
	_settings_vbox = VBoxContainer.new()
	_settings_vbox.add_theme_constant_override("separation", 12)
	card.add_child(_settings_vbox)

func _open_settings_modal() -> void:
	for c in _settings_vbox.get_children():
		c.queue_free()
	var hd := HBoxContainer.new()
	hd.alignment = BoxContainer.ALIGNMENT_CENTER
	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 1)
	var t := Label.new()
	t.text = "Ayarlar"
	t.add_theme_font_override("font", _font_bold)
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	var st := Label.new()
	st.text = "Ses, titreşim ve profil tercihleri"
	st.add_theme_font_override("font", _font_reg)
	st.add_theme_font_size_override("font_size", 12)
	st.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	tvb.add_child(t)
	tvb.add_child(st)
	var cl := UITheme.make_icon_circle_btn("cross_red", 38.0, Color("#ECEBF5"), UITheme.TEXT_DARK)
	cl.pressed.connect(func():
		SoundFX.play_ui_click()
		_modal_settings.visible = false
	)
	hd.add_child(tvb)
	hd.add_child(cl)
	_settings_vbox.add_child(hd)

	var grp_card := PanelContainer.new()
	grp_card.add_theme_stylebox_override("panel", UITheme.card_box(UITheme.SURFACE_WHITE, 22, UITheme.BORDER_LIGHT, 1, 10, 16, 12))
	var gvb := VBoxContainer.new()
	gvb.add_theme_constant_override("separation", 10)
	var specs := [
		{"lbl": "Ses Efektleri", "desc": "Buton, doğru ve yanlış sesleri", "on": SaveManager.sound_enabled, "cb": func():
			SaveManager.sound_enabled = not SaveManager.sound_enabled
			SaveManager.save_data()
			SoundFX.sync_bgm()
			_open_settings_modal()},
		{"lbl": "Fon Müziği", "desc": "Arka planda hafif melodi", "on": SaveManager.bgm_enabled, "cb": func():
			SaveManager.bgm_enabled = not SaveManager.bgm_enabled
			SaveManager.save_data()
			SoundFX.sync_bgm()
			_open_settings_modal()},
		{"lbl": "Sesli Okuma", "desc": "Soruları ve kelimeleri seslendir", "on": SaveManager.voice_enabled, "cb": func():
			SaveManager.voice_enabled = not SaveManager.voice_enabled
			SaveManager.save_data()
			_open_settings_modal()},
		{"lbl": "Titreşim", "desc": "Dokunuş geri bildirimi", "on": SaveManager.haptics_enabled, "cb": func():
			SaveManager.haptics_enabled = not SaveManager.haptics_enabled
			SaveManager.save_data()
			_open_settings_modal()}
	]
	for si in range(specs.size()):
		if si > 0:
			var sep := HSeparator.new()
			var ls := StyleBoxLine.new()
			ls.color = Color("#EFEEF6")
			ls.thickness = 1
			sep.add_theme_stylebox_override("separator", ls)
			sep.add_theme_constant_override("separation", 1)
			gvb.add_child(sep)
		var sp: Dictionary = specs[si]
		var is_on: bool = bool(sp["on"])
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		var lvb := VBoxContainer.new()
		lvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lvb.add_theme_constant_override("separation", 1)
		var lb := Label.new()
		lb.text = str(sp["lbl"])
		lb.add_theme_font_override("font", _font_bold)
		lb.add_theme_font_size_override("font_size", 14)
		lb.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		var dlb := Label.new()
		dlb.text = str(sp["desc"])
		dlb.add_theme_font_override("font", _font_reg)
		dlb.add_theme_font_size_override("font_size", 11)
		dlb.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		lvb.add_child(lb)
		lvb.add_child(dlb)
		var sw_bg: Color = UITheme.PILL_MINT_BG if is_on else Color("#EFEEF6")
		var sw_fg: Color = UITheme.PILL_MINT_FG if is_on else UITheme.TEXT_MUTED
		var sw := Button.new()
		sw.text = "Açık" if is_on else "Kapalı"
		sw.custom_minimum_size = Vector2(74, 34)
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sw.focus_mode = Control.FOCUS_NONE
		sw.add_theme_font_override("font", _font_bold)
		sw.add_theme_font_size_override("font_size", 12)
		sw.add_theme_color_override("font_color", sw_fg)
		sw.add_theme_color_override("font_hover_color", sw_fg)
		sw.add_theme_color_override("font_pressed_color", sw_fg)
		sw.add_theme_stylebox_override("normal", UITheme.flat_pill(sw_bg, Color.TRANSPARENT, 0, 14, 6))
		sw.add_theme_stylebox_override("hover", UITheme.flat_pill(sw_bg.darkened(0.04), Color.TRANSPARENT, 0, 14, 6))
		sw.add_theme_stylebox_override("pressed", UITheme.flat_pill(sw_bg.darkened(0.10), Color.TRANSPARENT, 0, 14, 6))
		CelebrationFX.attach_button_juice(sw)
		var cb: Callable = sp["cb"]
		sw.pressed.connect(func():
			SoundFX.play_ui_click()
			cb.call()
		)
		row.add_child(lvb)
		row.add_child(sw)
		gvb.add_child(row)
	grp_card.add_child(gvb)
	_settings_vbox.add_child(grp_card)

	var edit_p := UITheme.make_primary_cta("Profil & Tercihleri Düzenle", _font_bold, 50, UITheme.PRIMARY, Color.WHITE, 15)
	edit_p.pressed.connect(func():
		_modal_settings.visible = false
		_home_screen.visible = false
		_onboarding_ui.open_wizard(true, false, true)
		_sync_3d_viewports()
	)
	_settings_vbox.add_child(edit_p)
	_modal_settings.visible = true
