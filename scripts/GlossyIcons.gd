class_name GlossyIcons
extends Control

## ZekaKöprü 3D — 4x-MSAA Razor-Sharp Glossy Vector Icons matching BilsemPlus Aesthetic

var icon_name: String = "star_gold"
var tint: Color = Color("#6C5CE7")


static func create(p_name: String, sz: Vector2 = Vector2(32, 32), p_tint: Color = Color("#6C5CE7")) -> GlossyIcons:
	var ic := GlossyIcons.new()
	ic.icon_name = p_name
	ic.tint = p_tint
	ic.custom_minimum_size = sz
	ic.size = sz
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return ic


func set_icon(p_name: String, p_tint: Color = tint) -> void:
	icon_name = p_name
	tint = p_tint
	queue_redraw()


func _star_poly(c: Vector2, r_out: float, r_in: float, pts_n: int = 5, rot: float = -PI * 0.5) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(pts_n * 2):
		var r: float = r_out if (i % 2 == 0) else r_in
		var a: float = rot + float(i) * PI / float(pts_n)
		out.append(c + Vector2(cos(a) * r, sin(a) * r))
	return out


func _rounded_rect(r: Rect2, rad: float, col: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(round(rad)))
	draw_style_box(sb, r)


func _rounded_rect_border(r: Rect2, rad: float, bg: Color, br: Color, bw: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(int(round(rad)))
	sb.set_border_width_all(int(round(bw)))
	sb.border_color = br
	draw_style_box(sb, r)


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	if s <= 1.0:
		return
	var c: Vector2 = size * 0.5
	var u: float = s / 48.0

	match icon_name:
		"nav_planet":
			# Glossy ringed planet icon for ZekaKöprü "Dünyalar & Gezegenler" tab!
			draw_arc(c + Vector2(0, 1 * u), 19 * u, 0.0, PI, 20, Color("#FFB84D"), 4.2 * u, true)
			draw_circle(c, 13.5 * u, Color("#56CCF2"))
			draw_circle(c + Vector2(-3 * u, -3.5 * u), 8.2 * u, Color("#9BE8FF"))
			draw_circle(c + Vector2(3 * u, 3.5 * u), 4.0 * u, Color("#2F80ED"))
			draw_arc(c + Vector2(0, 1 * u), 19 * u, PI * 0.08, PI * 0.92, 20, Color("#FFD43B"), 3.2 * u, true)
			draw_colored_polygon(_star_poly(Vector2(38, 11) * u, 5.2 * u, 2.3 * u), Color("#FFD43B"))

		"nav_map":
			# Pastel 3-fold map with coral-orange location pin
			var p1 := PackedVector2Array([Vector2(6, 15) * u, Vector2(18, 10) * u, Vector2(18, 36) * u, Vector2(6, 41) * u])
			var p2 := PackedVector2Array([Vector2(18, 10) * u, Vector2(30, 15) * u, Vector2(30, 41) * u, Vector2(18, 36) * u])
			var p3 := PackedVector2Array([Vector2(30, 15) * u, Vector2(42, 10) * u, Vector2(42, 36) * u, Vector2(30, 41) * u])
			draw_colored_polygon(p1, Color("#C3F284"))
			draw_colored_polygon(p2, Color("#E7FAAC"))
			draw_colored_polygon(p3, Color("#B4EA79"))
			# Pin shadow
			draw_circle(Vector2(28, 30) * u, 3.8 * u, Color(0.22, 0.55, 0.14, 0.28))
			# Location pin
			var pin_c := Vector2(28, 15) * u
			draw_colored_polygon(PackedVector2Array([Vector2(21, 18) * u, Vector2(35, 18) * u, Vector2(28, 29) * u]), Color("#FF6B2C"))
			draw_circle(pin_c, 7.6 * u, Color("#FF7D3A"))
			draw_circle(pin_c, 3.2 * u, Color("#FFF4E6"))

		"nav_book":
			# Sky-blue open book with soft cream top pages
			var l_cov := PackedVector2Array([Vector2(6, 14) * u, Vector2(23, 18) * u, Vector2(23, 39) * u, Vector2(6, 35) * u])
			var r_cov := PackedVector2Array([Vector2(42, 14) * u, Vector2(25, 18) * u, Vector2(25, 39) * u, Vector2(42, 35) * u])
			draw_colored_polygon(l_cov, Color("#8CE0F5"))
			draw_colored_polygon(r_cov, Color("#B2F2BB"))
			var l_pg := PackedVector2Array([Vector2(9, 12) * u, Vector2(22.5, 15.5) * u, Vector2(22.5, 35) * u, Vector2(9, 31.5) * u])
			var r_pg := PackedVector2Array([Vector2(39, 12) * u, Vector2(25.5, 15.5) * u, Vector2(25.5, 35) * u, Vector2(39, 31.5) * u])
			draw_colored_polygon(l_pg, Color("#C5F0FF"))
			draw_colored_polygon(r_pg, Color("#E3FAFC"))
			draw_rect(Rect2(Vector2(22.2, 15.5) * u, Vector2(3.6, 22.5) * u), Color("#67C5E8"))

		"nav_podium":
			# Warm golden 3-step podium with orange star on top
			_rounded_rect(Rect2(Vector2(5, 25) * u, Vector2(12, 16) * u), 3 * u, Color("#FFE082"))
			_rounded_rect(Rect2(Vector2(17, 17) * u, Vector2(14, 24) * u), 3 * u, Color("#FFD43B"))
			_rounded_rect(Rect2(Vector2(31, 29) * u, Vector2(12, 12) * u), 3 * u, Color("#FFECB3"))
			draw_colored_polygon(_star_poly(Vector2(24, 10) * u, 6.4 * u, 3.0 * u), Color("#FF8A2B"))

		"nav_clipboard":
			# Lavender clipboard with white sheet & pink heart
			_rounded_rect(Rect2(Vector2(9, 9) * u, Vector2(30, 34) * u), 6 * u, Color("#CBB2FA"))
			_rounded_rect(Rect2(Vector2(13, 13) * u, Vector2(22, 26) * u), 3.5 * u, Color("#FFFFFF"))
			_rounded_rect(Rect2(Vector2(17, 6) * u, Vector2(14, 7) * u), 3.5 * u, Color("#B292F5"))
			draw_line(Vector2(17, 19) * u, Vector2(31, 19) * u, Color("#E1D5FA"), 2.5 * u, true)
			draw_line(Vector2(17, 24) * u, Vector2(27, 24) * u, Color("#E1D5FA"), 2.5 * u, true)
			# Small pink heart
			var hc := Vector2(24, 32) * u
			draw_circle(hc + Vector2(-2.2, -1.6) * u, 2.7 * u, Color("#FF85A1"))
			draw_circle(hc + Vector2(2.2, -1.6) * u, 2.7 * u, Color("#FF85A1"))
			draw_colored_polygon(PackedVector2Array([hc + Vector2(-4.6, -0.5) * u, hc + Vector2(4.6, -0.5) * u, hc + Vector2(0, 4.4) * u]), Color("#FF85A1"))

		"star_gold":
			draw_colored_polygon(_star_poly(c + Vector2(0, 1.5 * u), 20 * u, 9.8 * u), Color("#E68A00"))
			draw_colored_polygon(_star_poly(c, 19 * u, 9.2 * u), Color("#FFD43B"))
			draw_colored_polygon(_star_poly(c + Vector2(-1 * u, -1.5 * u), 11 * u, 5.2 * u), Color("#FFF3A6"))

		"trophy_gold":
			# Handles
			draw_arc(Vector2(12, 18) * u, 7.5 * u, PI * 0.5, PI * 1.5, 16, Color("#F59F00"), 3.6 * u, true)
			draw_arc(Vector2(36, 18) * u, 7.5 * u, -PI * 0.5, PI * 0.5, 16, Color("#F59F00"), 3.6 * u, true)
			# Pedestal
			_rounded_rect(Rect2(Vector2(14, 36) * u, Vector2(20, 7) * u), 2.5 * u, Color("#8D5524"))
			draw_rect(Rect2(Vector2(21, 28) * u, Vector2(6, 9) * u), Color("#F59F00"))
			# Bowl
			draw_colored_polygon(PackedVector2Array([Vector2(12, 9) * u, Vector2(36, 9) * u, Vector2(32, 26) * u, Vector2(24, 30) * u, Vector2(16, 26) * u]), Color("#FFD43B"))
			_rounded_rect(Rect2(Vector2(10, 7) * u, Vector2(28, 5.5) * u), 2.5 * u, Color("#FFE066"))
			draw_colored_polygon(_star_poly(Vector2(24, 18.5) * u, 5.5 * u, 2.5 * u), Color("#FFF8D1"))

		"treasure_map":
			var f1 := PackedVector2Array([Vector2(6, 14) * u, Vector2(18, 9) * u, Vector2(18, 36) * u, Vector2(6, 40) * u])
			var f2 := PackedVector2Array([Vector2(18, 9) * u, Vector2(30, 14) * u, Vector2(30, 40) * u, Vector2(18, 36) * u])
			var f3 := PackedVector2Array([Vector2(30, 14) * u, Vector2(42, 9) * u, Vector2(42, 36) * u, Vector2(30, 40) * u])
			draw_colored_polygon(f1, Color("#E9C46A"))
			draw_colored_polygon(f2, Color("#A9DEF9"))
			draw_colored_polygon(f3, Color("#95D5B2"))
			draw_line(Vector2(12, 28) * u, Vector2(24, 22) * u, Color("#E76F51"), 2.4 * u, true)
			draw_line(Vector2(24, 22) * u, Vector2(34, 26) * u, Color("#E76F51"), 2.4 * u, true)
			draw_line(Vector2(33, 22) * u, Vector2(39, 28) * u, Color("#D62828"), 2.8 * u, true)
			draw_line(Vector2(39, 22) * u, Vector2(33, 28) * u, Color("#D62828"), 2.8 * u, true)

		"alarm_clock":
			# Twin bells
			draw_circle(Vector2(12, 12) * u, 6.2 * u, Color("#FFD43B"))
			draw_circle(Vector2(36, 12) * u, 6.2 * u, Color("#FFD43B"))
			draw_line(Vector2(14, 38) * u, Vector2(10, 43) * u, Color("#1C7ED6"), 3.6 * u, true)
			draw_line(Vector2(34, 38) * u, Vector2(38, 43) * u, Color("#1C7ED6"), 3.6 * u, true)
			draw_circle(Vector2(24, 26) * u, 16.5 * u, Color("#339AF0"))
			draw_circle(Vector2(24, 26) * u, 12.6 * u, Color("#FFFFFF"))
			draw_line(Vector2(24, 26) * u, Vector2(24, 17.5) * u, Color("#FF5A5F"), 2.6 * u, true)
			draw_line(Vector2(24, 26) * u, Vector2(31, 29) * u, Color("#1A1926"), 2.6 * u, true)
			draw_circle(Vector2(24, 26) * u, 2.2 * u, Color("#1A1926"))

		"gift_box":
			_rounded_rect(Rect2(Vector2(9, 20) * u, Vector2(30, 22) * u), 5 * u, Color("#FF6B6B"))
			_rounded_rect(Rect2(Vector2(7, 14) * u, Vector2(34, 9) * u), 4 * u, Color("#FF8787"))
			draw_rect(Rect2(Vector2(21, 14) * u, Vector2(6, 28) * u), Color("#FFD43B"))
			# Bow
			draw_circle(Vector2(19, 12) * u, 5 * u, Color("#FFD43B"))
			draw_circle(Vector2(29, 12) * u, 5 * u, Color("#FFD43B"))
			draw_colored_polygon(_star_poly(Vector2(24, 29) * u, 6.2 * u, 3.0 * u), Color("#FFF3BF"))

		"shield_check":
			var sh := PackedVector2Array([Vector2(24, 6) * u, Vector2(39, 12) * u, Vector2(37, 27) * u, Vector2(24, 42) * u, Vector2(11, 27) * u, Vector2(9, 12) * u])
			draw_colored_polygon(sh, Color("#28C76F"))
			var sh_in := PackedVector2Array([Vector2(24, 10) * u, Vector2(35, 14.5) * u, Vector2(33.5, 26) * u, Vector2(24, 37) * u, Vector2(14.5, 26) * u, Vector2(13, 14.5) * u])
			draw_colored_polygon(sh_in, Color("#4FE38B"))
			draw_polyline(PackedVector2Array([Vector2(17.5, 23.5) * u, Vector2(22.2, 28.5) * u, Vector2(31, 18.5) * u]), Color.WHITE, 4.0 * u, true)

		"check_green":
			draw_circle(c, 19 * u, Color("#28C76F"))
			draw_circle(c + Vector2(0, -1 * u), 15.5 * u, Color("#51DE84"))
			draw_polyline(PackedVector2Array([Vector2(15.5, 24.5) * u, Vector2(21.5, 30.5) * u, Vector2(33, 17.5) * u]), Color.WHITE, 5.0 * u, true)

		"cross_red":
			draw_circle(c, 19 * u, Color("#E03131"))
			draw_circle(c + Vector2(0, -1 * u), 15.5 * u, Color("#FF5A5F"))
			draw_line(Vector2(17, 17) * u, Vector2(31, 31) * u, Color.WHITE, 5.0 * u, true)
			draw_line(Vector2(31, 17) * u, Vector2(17, 31) * u, Color.WHITE, 5.0 * u, true)

		"chart_up":
			_rounded_rect(Rect2(Vector2(8, 28) * u, Vector2(7, 14) * u), 2.5 * u, Color("#4DABF7"))
			_rounded_rect(Rect2(Vector2(20, 22) * u, Vector2(7, 20) * u), 2.5 * u, Color("#FFD43B"))
			_rounded_rect(Rect2(Vector2(32, 15) * u, Vector2(7, 27) * u), 2.5 * u, Color("#FF6B6B"))
			draw_polyline(PackedVector2Array([Vector2(9, 23) * u, Vector2(22, 15) * u, Vector2(36, 9) * u]), Color("#28C76F"), 3.8 * u, true)
			draw_colored_polygon(PackedVector2Array([Vector2(30, 8) * u, Vector2(39, 7) * u, Vector2(37, 16) * u]), Color("#28C76F"))

		"bars_purple":
			_rounded_rect(Rect2(Vector2(8, 27) * u, Vector2(8, 13) * u), 4 * u, Color("#B197FC"))
			_rounded_rect(Rect2(Vector2(20, 19) * u, Vector2(8, 21) * u), 4 * u, Color("#8B6FF8"))
			_rounded_rect(Rect2(Vector2(32, 10) * u, Vector2(8, 30) * u), 4 * u, Color("#6C5CE7"))

		"gear":
			for i in range(8):
				var a: float = float(i) * PI * 0.25
				var p := c + Vector2(cos(a), sin(a)) * 13.5 * u
				draw_circle(p, 4.4 * u, tint)
			draw_circle(c, 13.2 * u, tint)
			draw_circle(c, 6.2 * u, Color.WHITE)

		"wrong_doc":
			draw_circle(c, 21 * u, Color("#FFE3E8"))
			_rounded_rect_border(Rect2(Vector2(14, 11) * u, Vector2(20, 26) * u), 4 * u, Color.WHITE, Color("#FF5A5F"), 2.5 * u)
			draw_line(Vector2(19, 17) * u, Vector2(29, 27) * u, Color("#FF5A5F"), 3.2 * u, true)
			draw_line(Vector2(29, 17) * u, Vector2(19, 27) * u, Color("#FF5A5F"), 3.2 * u, true)
			draw_line(Vector2(19, 32) * u, Vector2(29, 32) * u, Color("#FFC2C9"), 2.4 * u, true)

		"vs_emblem":
			draw_colored_polygon(_star_poly(c, 21 * u, 13.5 * u, 8, 0.2), Color("#7C5CF6"))
			draw_line(Vector2(10, 38) * u, Vector2(38, 10) * u, Color("#D0E2FF"), 5.5 * u, true)
			draw_line(Vector2(10, 10) * u, Vector2(38, 38) * u, Color("#D0E2FF"), 5.5 * u, true)
			draw_circle(c, 11 * u, Color("#FFD43B"))
			draw_circle(c, 7.5 * u, Color("#FF922B"))

		"shop_bag":
			_rounded_rect(Rect2(Vector2(9, 16) * u, Vector2(30, 24) * u), 6 * u, tint)
			draw_arc(Vector2(24, 16) * u, 8 * u, PI, TAU, 16, tint, 3.6 * u, true)
			draw_circle(Vector2(19, 26) * u, 2.5 * u, Color.WHITE)
			draw_circle(Vector2(29, 26) * u, 2.5 * u, Color.WHITE)

		"play_tri":
			draw_colored_polygon(PackedVector2Array([Vector2(14, 9) * u, Vector2(38, 24) * u, Vector2(14, 39) * u]), tint)

		"back_chevron":
			draw_polyline(PackedVector2Array([Vector2(30, 11) * u, Vector2(17, 24) * u, Vector2(30, 37) * u]), tint, 4.8 * u, true)

		"next_chevron":
			draw_polyline(PackedVector2Array([Vector2(18, 12) * u, Vector2(30, 24) * u, Vector2(18, 36) * u]), tint, 4.2 * u, true)

		"pencil":
			draw_line(Vector2(13, 35) * u, Vector2(33, 15) * u, tint, 6.2 * u, true)
			draw_colored_polygon(PackedVector2Array([Vector2(10, 38) * u, Vector2(15, 37) * u, Vector2(11, 33) * u]), tint)

		"flame_blue":
			draw_colored_polygon(PackedVector2Array([
				Vector2(24, 6) * u, Vector2(36, 22) * u, Vector2(36, 32) * u, Vector2(24, 42) * u, Vector2(12, 32) * u, Vector2(12, 22) * u
			]), tint)
			draw_circle(Vector2(24, 29) * u, 11 * u, tint)
			draw_circle(Vector2(24, 32) * u, 5.2 * u, Color(1, 1, 1, 0.35))

		"crown_mint":
			draw_colored_polygon(PackedVector2Array([
				Vector2(9, 34) * u, Vector2(11, 14) * u, Vector2(19, 24) * u, Vector2(24, 12) * u,
				Vector2(29, 24) * u, Vector2(37, 14) * u, Vector2(39, 34) * u
			]), tint)

		"book_open":
			_rounded_rect(Rect2(Vector2(8, 12) * u, Vector2(32, 26) * u), 5 * u, Color("#63E6BE"))
			draw_colored_polygon(PackedVector2Array([Vector2(11, 14) * u, Vector2(23, 17) * u, Vector2(23, 35) * u, Vector2(11, 32) * u]), Color("#FFFFFF"))
			draw_colored_polygon(PackedVector2Array([Vector2(37, 14) * u, Vector2(25, 17) * u, Vector2(25, 35) * u, Vector2(37, 32) * u]), Color("#FFF3BF"))

		"lock":
			draw_arc(Vector2(24, 18) * u, 8.5 * u, PI, TAU, 16, tint, 4.2 * u, true)
			_rounded_rect(Rect2(Vector2(12, 18) * u, Vector2(24, 22) * u), 6 * u, tint)
			draw_circle(Vector2(24, 28) * u, 3.2 * u, Color.WHITE)
			draw_rect(Rect2(Vector2(22.5, 29) * u, Vector2(3, 6) * u), Color.WHITE)

		"hint_bulb":
			draw_circle(Vector2(24, 20) * u, 12 * u, Color("#FFD43B"))
			_rounded_rect(Rect2(Vector2(19, 31) * u, Vector2(10, 7) * u), 3 * u, Color("#94A3B8"))
			draw_circle(Vector2(21, 16) * u, 4 * u, Color("#FFF9DB"))

		"pause":
			_rounded_rect(Rect2(Vector2(14, 11) * u, Vector2(7, 26) * u), 3.5 * u, tint)
			_rounded_rect(Rect2(Vector2(27, 11) * u, Vector2(7, 26) * u), 3.5 * u, tint)

		"sound_on":
			draw_colored_polygon(PackedVector2Array([Vector2(10, 19) * u, Vector2(18, 19) * u, Vector2(28, 11) * u, Vector2(28, 37) * u, Vector2(18, 29) * u, Vector2(10, 29) * u]), tint)
			draw_arc(Vector2(29, 24) * u, 6.5 * u, -0.7, 0.7, 10, tint, 3.2 * u, true)
			draw_arc(Vector2(29, 24) * u, 11.5 * u, -0.7, 0.7, 12, tint, 3.2 * u, true)

		"sound_off":
			draw_colored_polygon(PackedVector2Array([Vector2(10, 19) * u, Vector2(18, 19) * u, Vector2(28, 11) * u, Vector2(28, 37) * u, Vector2(18, 29) * u, Vector2(10, 29) * u]), tint)
			draw_line(Vector2(32, 18) * u, Vector2(40, 30) * u, Color("#FF5A5F"), 3.6 * u, true)
			draw_line(Vector2(40, 18) * u, Vector2(32, 30) * u, Color("#FF5A5F"), 3.6 * u, true)

		_:
			draw_colored_polygon(_star_poly(c, 18 * u, 8.8 * u), tint)
