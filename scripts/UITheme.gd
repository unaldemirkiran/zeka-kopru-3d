class_name UITheme
extends RefCounted

## ZekaKöprü 3D — BilsemPlus-Grade Unified Design System Tokens & Widget Factories

# Exact BilsemPlus Color Palette
const BG_CANVAS := Color("#F7F6FC")
const SURFACE_WHITE := Color("#FFFFFF")
const BORDER_LIGHT := Color("#EAE8F4")
const BORDER_SOFT := Color("#E2E0F0")
const SHADOW_COLOR := Color(0.28, 0.24, 0.52, 0.08)
const SHADOW_STRONG := Color(0.24, 0.20, 0.48, 0.14)

const PRIMARY := Color("#6C5CE7")
const PRIMARY_HOVER := Color("#7D6FF0")
const PRIMARY_PRESSED := Color("#5646D1")
const PRIMARY_DARK := Color("#4D3DC4")
const PRIMARY_SOFT := Color("#EFEAFF")

const TEXT_DARK := Color("#1A1926")
const TEXT_MUTED := Color("#767588")
const TEXT_SOFT := Color("#9A99AA")

# Pastel Badges
const PILL_LAVENDER_BG := Color("#EFEAFF")
const PILL_LAVENDER_FG := Color("#6C5CE7")
const PILL_BLUE_BG := Color("#EAEFFF")
const PILL_BLUE_FG := Color("#4E6CF0")
const PILL_MINT_BG := Color("#E4F8EE")
const PILL_MINT_FG := Color("#189A5B")
const PILL_GOLD_BG := Color("#FFF3CE")
const PILL_GOLD_FG := Color("#B45309")
const PILL_CORAL_BG := Color("#FFE8EC")
const PILL_CORAL_FG := Color("#E0314A")

# Accent Status
const STAR_GOLD := Color("#FFD43B")
const STAR_EMPTY := Color("#DCE3D6")
const SUCCESS_GREEN := Color("#28C76F")
const SUCCESS_BRIGHT := Color("#38D353")
const SUCCESS_BORDER := Color("#22B573")
const CORAL_RED := Color("#FF5A5F")
const TILE_BORDER := Color("#C2D3FA")
const TILE_BORDER_DARK := Color("#A8BDF5")

# Adventure Map Palette
const MAP_MEADOW := Color("#B5E895")
const MAP_ROAD := Color("#FAF3DC")
const MAP_EGG_LOCK := Color("#D4D6DF")

# Subject Stage Palettes (Level Intro & Active Gameplay)
const STAGE_PRESCHOOL_BG := Color("#C6E69D")
const STAGE_PRESCHOOL_INNER := Color("#E3F4CA")
const STAGE_PRESCHOOL_BORDER := Color("#B0D880")

const STAGE_LOGIC_BG := Color("#D9F3E7")
const STAGE_LOGIC_INNER := Color("#F0FBF6")
const STAGE_LOGIC_BORDER := Color("#A5E0C5")

const STAGE_MATH_BG := Color("#D9EEFF")
const STAGE_MATH_INNER := Color("#F2F9FF")
const STAGE_MATH_BORDER := Color("#A7D2FA")

const STAGE_WORD_BG := Color("#FDECD7")
const STAGE_WORD_INNER := Color("#FFF9F1")
const STAGE_WORD_BORDER := Color("#F4C892")

const STAGE_ARENA_BG := Color("#E9E4FF")
const STAGE_ARENA_INNER := Color("#F6F4FF")
const STAGE_ARENA_BORDER := Color("#C7BBFA")

const CIRCLE_SHADER_CODE := """
shader_type canvas_item;
uniform float ring_width : hint_range(0.0, 0.25) = 0.055;
uniform vec4 ring_color : source_color = vec4(1.0, 0.83, 0.23, 1.0);
uniform float softness : hint_range(0.001, 0.05) = 0.014;

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	float outer = 0.5;
	float inner = outer - ring_width;
	vec4 tex = texture(TEXTURE, UV);
	float outer_alpha = 1.0 - smoothstep(outer - softness, outer, dist);
	float ring_mask = smoothstep(inner - softness, inner + softness * 0.4, dist);
	vec3 col = mix(tex.rgb, ring_color.rgb, ring_mask * ring_color.a);
	COLOR = vec4(col, outer_alpha * max(tex.a, ring_mask * ring_color.a));
}
"""

static var _art_cache: Dictionary = {}
static var _circle_shader: Shader = null


static func load_art(filename: String) -> Texture2D:
	if _art_cache.has(filename):
		return _art_cache[filename]
	var res_path: String = "res://assets/art/" + filename
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		var loaded: Resource = load(res_path)
		if loaded is Texture2D:
			tex = loaded as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img := Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	if tex != null:
		_art_cache[filename] = tex
	return tex


static func get_stage_palette(subject: String, is_special: bool = false) -> Dictionary:
	if is_special:
		return {"bg": STAGE_ARENA_BG, "inner": STAGE_ARENA_INNER, "border": STAGE_ARENA_BORDER, "accent": PRIMARY}
	match subject:
		"preschool":
			return {"bg": STAGE_PRESCHOOL_BG, "inner": STAGE_PRESCHOOL_INNER, "border": STAGE_PRESCHOOL_BORDER, "accent": SUCCESS_GREEN}
		"math":
			return {"bg": STAGE_MATH_BG, "inner": STAGE_MATH_INNER, "border": STAGE_MATH_BORDER, "accent": Color("#228BE6")}
		"word":
			return {"bg": STAGE_WORD_BG, "inner": STAGE_WORD_INNER, "border": STAGE_WORD_BORDER, "accent": Color("#F08C00")}
		_:
			return {"bg": STAGE_LOGIC_BG, "inner": STAGE_LOGIC_INNER, "border": STAGE_LOGIC_BORDER, "accent": Color("#12B886")}


static func card_box(
	bg: Color = SURFACE_WHITE,
	radius: int = 24,
	border_col: Color = BORDER_LIGHT,
	border_w: int = 1,
	shadow_sz: int = 14,
	pad_x: int = 16,
	pad_y: int = 14,
	shadow_col: Color = SHADOW_COLOR
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = border_col
	if shadow_sz > 0:
		sb.shadow_color = shadow_col
		sb.shadow_size = shadow_sz
		sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func flat_pill(bg: Color, fg_border: Color = Color.TRANSPARENT, border_w: int = 0, pad_x: int = 12, pad_y: int = 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(999)
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = fg_border
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func make_avatar_widget(char_id_or_file: String, size_px: float, ring_color: Color = STAR_GOLD, ring_ratio: float = 0.065, show_edit_badge: bool = false) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(size_px, size_px)
	root.size = Vector2(size_px, size_px)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var fname: String = char_id_or_file
	if not fname.ends_with(".svg") and not fname.ends_with(".png") and not fname.ends_with(".jpg"):
		fname = SaveManager.get_avatar_art_for_char(char_id_or_file)

	var tex: Texture2D = load_art(fname)
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = tex

	if _circle_shader == null:
		_circle_shader = Shader.new()
		_circle_shader.code = CIRCLE_SHADER_CODE
	var mat := ShaderMaterial.new()
	mat.shader = _circle_shader
	mat.set_shader_parameter("ring_width", ring_ratio)
	mat.set_shader_parameter("ring_color", ring_color)
	mat.set_shader_parameter("softness", 0.016)
	tr.material = mat
	root.add_child(tr)

	if show_edit_badge:
		var badge_sz: float = maxf(22.0, size_px * 0.30)
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.size = Vector2(badge_sz, badge_sz)
		badge.custom_minimum_size = Vector2(badge_sz, badge_sz)
		badge.position = Vector2(size_px - badge_sz + 2.0, size_px - badge_sz + 2.0)
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = PRIMARY
		bsb.set_corner_radius_all(999)
		bsb.set_border_width_all(2)
		bsb.border_color = Color.WHITE
		bsb.content_margin_left = 4
		bsb.content_margin_right = 4
		bsb.content_margin_top = 4
		bsb.content_margin_bottom = 4
		badge.add_theme_stylebox_override("panel", bsb)
		var pencil := GlossyIcons.create("pencil", Vector2(badge_sz * 0.56, badge_sz * 0.56), Color.WHITE)
		badge.add_child(pencil)
		root.add_child(badge)

	return root


static func make_rounded_art(filename: String, radius: int = 20, min_size: Vector2 = Vector2(120, 120), bg_col: Color = Color("#EDE9FE")) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	panel.add_theme_stylebox_override("panel", sb)

	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = load_art(filename)
	panel.add_child(tr)
	return panel


static func make_pill(text: String, bg: Color, fg: Color, font_bold: Font, font_size: int = 12, icon_name: String = "", icon_sz: float = 14.0) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", flat_pill(bg, Color.TRANSPARENT, 0, 10, 4))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 5)
	if icon_name != "":
		hb.add_child(GlossyIcons.create(icon_name, Vector2(icon_sz, icon_sz), fg))
	var lbl := Label.new()
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if font_bold != null:
		lbl.add_theme_font_override("font", font_bold)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", fg)
	hb.add_child(lbl)
	pill.add_child(hb)
	return pill


static func make_primary_cta(text: String, font_bold: Font, min_h: int = 54, bg: Color = PRIMARY, fg: Color = Color.WHITE, font_size: int = 17, radius: int = 999) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_NONE
	if font_bold != null:
		b.add_theme_font_override("font", font_bold)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", Color("#8E8DA0"))

	var n_sb := StyleBoxFlat.new()
	n_sb.bg_color = bg
	n_sb.set_corner_radius_all(radius)
	n_sb.shadow_color = Color(bg.r, bg.g, bg.b, 0.28)
	n_sb.shadow_size = 10
	n_sb.shadow_offset = Vector2(0, 4)
	n_sb.content_margin_left = 18
	n_sb.content_margin_right = 18
	n_sb.content_margin_top = 8
	n_sb.content_margin_bottom = 8

	var h_sb: StyleBoxFlat = n_sb.duplicate()
	h_sb.bg_color = bg.lightened(0.06)

	var p_sb: StyleBoxFlat = n_sb.duplicate()
	p_sb.bg_color = bg.darkened(0.10)
	p_sb.shadow_size = 3
	p_sb.shadow_offset = Vector2(0, 1)

	var d_sb: StyleBoxFlat = n_sb.duplicate()
	d_sb.bg_color = Color("#E4E3EE")
	d_sb.shadow_size = 0

	b.add_theme_stylebox_override("normal", n_sb)
	b.add_theme_stylebox_override("hover", h_sb)
	b.add_theme_stylebox_override("pressed", p_sb)
	b.add_theme_stylebox_override("disabled", d_sb)
	CelebrationFX.attach_button_juice(b)
	return b


static func make_answer_tile(text: String, font_bold: Font, font_size: int = 26, min_h: int = 72, border_col: Color = TILE_BORDER, bg_col: Color = SURFACE_WHITE, fg_col: Color = TEXT_DARK) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_NONE
	if font_bold != null:
		b.add_theme_font_override("font", font_bold)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", fg_col)
	b.add_theme_color_override("font_hover_color", fg_col)
	b.add_theme_color_override("font_pressed_color", fg_col)
	b.add_theme_color_override("font_focus_color", fg_col)
	b.add_theme_color_override("font_disabled_color", Color("#9B9AAF"))

	var n_sb := StyleBoxFlat.new()
	n_sb.bg_color = bg_col
	n_sb.set_corner_radius_all(20)
	n_sb.set_border_width_all(3)
	n_sb.border_width_bottom = 5
	n_sb.border_color = border_col
	n_sb.shadow_color = Color(0.25, 0.30, 0.55, 0.08)
	n_sb.shadow_size = 8
	n_sb.shadow_offset = Vector2(0, 3)
	n_sb.content_margin_left = 10
	n_sb.content_margin_right = 10
	n_sb.content_margin_top = 8
	n_sb.content_margin_bottom = 8

	var h_sb: StyleBoxFlat = n_sb.duplicate()
	h_sb.bg_color = bg_col.lerp(Color("#F2F6FF"), 0.45)

	var p_sb: StyleBoxFlat = n_sb.duplicate()
	p_sb.border_width_bottom = 2
	p_sb.bg_color = Color("#F4F6FD")

	var d_sb: StyleBoxFlat = n_sb.duplicate()
	d_sb.bg_color = Color("#EFEFF6")
	d_sb.border_color = Color("#DDDCE8")
	d_sb.border_width_bottom = 3
	d_sb.shadow_size = 0

	b.add_theme_stylebox_override("normal", n_sb)
	b.add_theme_stylebox_override("hover", h_sb)
	b.add_theme_stylebox_override("pressed", p_sb)
	b.add_theme_stylebox_override("disabled", d_sb)
	CelebrationFX.attach_button_juice(b)
	return b


static func make_page_header(title: String, subtitle: String, left_icon_name: String, right_control: Control, font_bold: Font, font_reg: Font = null) -> PanelContainer:
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", card_box(SURFACE_WHITE, 999, BORDER_LIGHT, 1, 14, 18, 12))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	if left_icon_name != "":
		var ic_wrap := CenterContainer.new()
		ic_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic_wrap.add_child(GlossyIcons.create(left_icon_name, Vector2(36, 36)))
		hb.add_child(ic_wrap)

	var tvb := VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.alignment = BoxContainer.ALIGNMENT_CENTER
	tvb.add_theme_constant_override("separation", 1)
	var tl := Label.new()
	tl.text = title
	if font_bold != null:
		tl.add_theme_font_override("font", font_bold)
	tl.add_theme_font_size_override("font_size", 20)
	tl.add_theme_color_override("font_color", TEXT_DARK)
	var sl := Label.new()
	sl.text = subtitle
	if font_reg != null:
		sl.add_theme_font_override("font", font_reg)
	sl.add_theme_font_size_override("font_size", 12)
	sl.add_theme_color_override("font_color", TEXT_MUTED)
	sl.clip_text = true
	tvb.add_child(tl)
	if subtitle != "":
		tvb.add_child(sl)
	hb.add_child(tvb)

	if right_control != null:
		hb.add_child(right_control)

	header.add_child(hb)
	return header


static func make_segmented_bar(options: Array, active_id: String, on_change: Callable, font_bold: Font, min_h: int = 44) -> PanelContainer:
	var track := PanelContainer.new()
	track.add_theme_stylebox_override("panel", card_box(Color("#EFEEF6"), 999, BORDER_LIGHT, 1, 0, 4, 4))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	for opt in options:
		var oid: String = str(opt["id"])
		var lbl: String = str(opt["label"])
		var is_act: bool = (oid == active_id)
		var b := Button.new()
		b.text = lbl
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, min_h - 8)
		b.focus_mode = Control.FOCUS_NONE
		if font_bold != null:
			b.add_theme_font_override("font", font_bold)
		b.add_theme_font_size_override("font_size", 14)
		var fg: Color = TEXT_DARK if is_act else TEXT_MUTED
		b.add_theme_color_override("font_color", fg)
		b.add_theme_color_override("font_hover_color", fg)
		b.add_theme_color_override("font_pressed_color", fg)
		b.add_theme_color_override("font_focus_color", fg)
		if is_act:
			b.add_theme_stylebox_override("normal", card_box(SURFACE_WHITE, 999, Color.TRANSPARENT, 0, 6, 10, 4, Color(0.22, 0.20, 0.44, 0.08)))
			b.add_theme_stylebox_override("hover", card_box(SURFACE_WHITE, 999, Color.TRANSPARENT, 0, 6, 10, 4, Color(0.22, 0.20, 0.44, 0.08)))
			b.add_theme_stylebox_override("pressed", card_box(Color("#F6F5FB"), 999, Color.TRANSPARENT, 0, 2, 10, 4))
		else:
			b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			b.add_theme_stylebox_override("hover", card_box(Color(1, 1, 1, 0.45), 999, Color.TRANSPARENT, 0, 0, 10, 4))
			b.add_theme_stylebox_override("pressed", card_box(Color(1, 1, 1, 0.70), 999, Color.TRANSPARENT, 0, 0, 10, 4))
		b.pressed.connect(func():
			SoundFX.play_ui_click()
			on_change.call(oid)
		)
		hb.add_child(b)
	track.add_child(hb)
	return track


static func make_scroll_pass(node: Node) -> void:
	for ch in node.get_children():
		if ch is Control:
			var ctrl := ch as Control
			if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
				ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
		make_scroll_pass(ch)


static func make_icon_circle_btn(icon_name: String, sz: float = 42.0, bg: Color = Color("#F1F0F8"), icon_col: Color = TEXT_DARK, shadow_sz: int = 0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(sz, sz)
	b.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(999)
	if shadow_sz > 0:
		sb.shadow_color = SHADOW_COLOR
		sb.shadow_size = shadow_sz
		sb.shadow_offset = Vector2(0, 3)
	var hsb: StyleBoxFlat = sb.duplicate()
	hsb.bg_color = bg.darkened(0.04)
	var psb: StyleBoxFlat = sb.duplicate()
	psb.bg_color = bg.darkened(0.10)
	var dsb: StyleBoxFlat = sb.duplicate()
	dsb.bg_color = Color("#ECEBF4")
	dsb.shadow_size = 0
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hsb)
	b.add_theme_stylebox_override("pressed", psb)
	b.add_theme_stylebox_override("disabled", dsb)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(GlossyIcons.create(icon_name, Vector2(sz * 0.52, sz * 0.52), icon_col))
	b.add_child(cc)
	CelebrationFX.attach_button_juice(b)
	return b
