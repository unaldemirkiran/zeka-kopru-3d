extends Node

## Köprü Kur 3D — 1–12. Sınıf Matematik 4 İşlem Üreticisi (12 Dünya, 60 Bölüm, Tam Sayı Sonuçlar)

var MATH_WORLDS: Array[Dictionary] = []

const EXACT_SQUARES: Array[int] = [4, 9, 16, 25, 36, 49, 64, 81, 100, 121, 144]
const WORLD_META: Array[Dictionary] = [
	{"id": "m_orman", "grade": 1, "tier": "ilkokul", "name": "Sayı Ormanı", "subtitle": "1. Sınıf • Toplama & Çıkarma", "badge": "1–20", "icon": "🌲",
		"levels": [
			{"id": 101, "title": "10'a Kadar Topla", "kinds": ["g1_add10", "g1_add10", "g1_add10"]},
			{"id": 102, "title": "10'dan Çıkar", "kinds": ["g1_sub10", "g1_add10", "g1_sub10"]},
			{"id": 103, "title": "20'ye Yolculuk", "kinds": ["g1_add20", "g1_sub20", "g1_add20"]},
			{"id": 104, "title": "Eksik Sayı", "kinds": ["g1_add10", "g1_missing", "g1_sub20"]},
			{"id": 105, "title": "Orman Ustası", "kinds": ["g1_add20", "g1_sub20", "g1_missing", "g1_add20"]}
		]},
	{"id": "m_nehir", "grade": 2, "tier": "ilkokul", "name": "Çarpım Nehri", "subtitle": "2. Sınıf • 4 İşleme Giriş", "badge": "×2–5", "icon": "🌊",
		"levels": [
			{"id": 106, "title": "İki Basamaklı Topla", "kinds": ["g2_add99", "g2_sub99", "g2_add99"]},
			{"id": 107, "title": "Kolay Çarpma", "kinds": ["g2_mul_easy", "g2_mul_easy", "g2_add99"]},
			{"id": 108, "title": "Kolay Bölme", "kinds": ["g2_div_easy", "g2_mul_easy", "g2_div_easy"]},
			{"id": 109, "title": "Nehir Karışımı", "kinds": ["g2_sub99", "g2_mul_easy", "g2_div_easy", "g2_mix"]},
			{"id": 110, "title": "Nehir Şampiyonu", "kinds": ["g2_add99", "g2_mul_easy", "g2_div_easy", "g2_mix"]}
		]},
	{"id": "m_kumsal", "grade": 3, "tier": "ilkokul", "name": "Tablo Kumsalı", "subtitle": "3. Sınıf • Çarpım Tablosu", "badge": "× / ÷", "icon": "🏝️",
		"levels": [
			{"id": 111, "title": "Üç Basamaklılar", "kinds": ["g3_add3", "g3_sub3", "g3_add3"]},
			{"id": 112, "title": "Çarpım Tablosu", "kinds": ["g3_mul_tbl", "g3_mul_tbl", "g3_mul_tbl"]},
			{"id": 113, "title": "Tam Bölmeler", "kinds": ["g3_div_tbl", "g3_mul_tbl", "g3_div_tbl"]},
			{"id": 114, "title": "Bilinmeyen Çarpan", "kinds": ["g3_missing_mul", "g3_div_tbl", "g3_missing_mul"]},
			{"id": 115, "title": "Kumsal Ustası", "kinds": ["g3_add3", "g3_mul_tbl", "g3_div_tbl", "g3_missing_mul"]}
		]},
	{"id": "m_vadi", "grade": 4, "tier": "ilkokul", "name": "İşlem Vadisi", "subtitle": "4. Sınıf • 4 İşlem Ustası", "badge": "4 İşlem", "icon": "🌷",
		"levels": [
			{"id": 116, "title": "Büyük Toplamalar", "kinds": ["g4_add_big", "g4_sub_big", "g4_add_big"]},
			{"id": 117, "title": "İki Basamak Çarp", "kinds": ["g4_mul_2x1", "g4_mul_2x1", "g4_sub_big"]},
			{"id": 118, "title": "Bölme Köprüsü", "kinds": ["g4_div_2d", "g4_mul_2x1", "g4_div_2d"]},
			{"id": 119, "title": "Vadi Karması", "kinds": ["g4_add_big", "g4_mul_2x1", "g4_div_2d", "g4_mix4"]},
			{"id": 120, "title": "Vadi Finali", "kinds": ["g4_sub_big", "g4_mul_2x1", "g4_div_2d", "g4_mix4"]}
		]},
	{"id": "m_bulut", "grade": 5, "tier": "ortaokul", "name": "Parantez Bulutu", "subtitle": "5. Sınıf • Parantez & Öncelik", "badge": "( )", "icon": "☁️",
		"levels": [
			{"id": 121, "title": "Parantez İçi", "kinds": ["g5_paren", "g5_paren", "g5_mul_2x2"]},
			{"id": 122, "title": "2×2 Çarpma", "kinds": ["g5_mul_2x2", "g5_div_2d", "g5_mul_2x2"]},
			{"id": 123, "title": "İşlem Önceliği", "kinds": ["g5_order_intro", "g5_order_intro", "g5_paren"]},
			{"id": 124, "title": "Bulut Karması", "kinds": ["g5_paren", "g5_mul_2x2", "g5_order_intro", "g5_mix"]},
			{"id": 125, "title": "Bulut Zirvesi", "kinds": ["g5_div_2d", "g5_order_intro", "g5_paren", "g5_mix"]}
		]},
	{"id": "m_col", "grade": 6, "tier": "ortaokul", "name": "Üslü Çöl", "subtitle": "6. Sınıf • Öncelik & Üslü Sayı", "badge": "aⁿ & −", "icon": "🏜️",
		"levels": [
			{"id": 126, "title": "İşlem Sırası", "kinds": ["g6_order", "g6_paren_div", "g6_order"]},
			{"id": 127, "title": "Negatifle Tanış", "kinds": ["g6_neg_addsub", "g6_neg_addsub", "g6_order"]},
			{"id": 128, "title": "Üslü İfadeler", "kinds": ["g6_pow", "g6_pow", "g6_paren_div"]},
			{"id": 129, "title": "Çöl Karması", "kinds": ["g6_order", "g6_neg_addsub", "g6_pow", "g6_mix"]},
			{"id": 130, "title": "Vaha Ustası", "kinds": ["g6_paren_div", "g6_neg_addsub", "g6_pow", "g6_mix"]}
		]},
	{"id": "m_buzul", "grade": 7, "tier": "ortaokul", "name": "Tam Sayı Buzulu", "subtitle": "7. Sınıf • Tam Sayı & Denklem", "badge": "(−a) & ?", "icon": "❄️",
		"levels": [
			{"id": 131, "title": "Negatif Çarpım", "kinds": ["g7_int_mul", "g7_int_mul", "g7_int_addsub"]},
			{"id": 132, "title": "Negatif Bölüm", "kinds": ["g7_int_div", "g7_int_addsub", "g7_int_div"]},
			{"id": 133, "title": "İlk Denklem", "kinds": ["g7_eq1", "g7_eq1", "g7_int_mul"]},
			{"id": 134, "title": "Buzul Karması", "kinds": ["g7_int_mul", "g7_int_div", "g7_eq1", "g7_mix"]},
			{"id": 135, "title": "Kutup Zirvesi", "kinds": ["g7_int_addsub", "g7_int_div", "g7_eq1", "g7_mix"]}
		]},
	{"id": "m_volkan", "grade": 8, "tier": "ortaokul", "name": "Karekök Yanardağı", "subtitle": "8. Sınıf • LGS Hazırlık", "badge": "√ & aⁿ", "icon": "🌋",
		"levels": [
			{"id": 136, "title": "Karekök Köprüsü", "kinds": ["g8_sqrt", "g8_sqrt", "g8_pow_int"]},
			{"id": 137, "title": "Tam Sayı Üssü", "kinds": ["g8_pow_int", "g8_multi_int", "g8_pow_int"]},
			{"id": 138, "title": "Çoklu İşlem", "kinds": ["g8_multi_int", "g8_eq_neg", "g8_sqrt"]},
			{"id": 139, "title": "LGS Denemesi", "kinds": ["g8_sqrt", "g8_pow_int", "g8_eq_neg", "g8_lgs_mix"]},
			{"id": 140, "title": "Ateş Finali", "kinds": ["g8_multi_int", "g8_eq_neg", "g8_sqrt", "g8_lgs_mix"]}
		]},
	{"id": "m_kristal", "grade": 9, "tier": "lise", "name": "Mutlak Kanyon", "subtitle": "9. Sınıf • Mutlak Değer", "badge": "|x| & ?", "icon": "💎",
		"levels": [
			{"id": 141, "title": "Mutlak Değer", "kinds": ["g9_abs", "g9_abs", "g9_big_int"]},
			{"id": 142, "title": "Denklem Çöz", "kinds": ["g9_eq2", "g9_big_int", "g9_eq2"]},
			{"id": 143, "title": "Zor Öncelik", "kinds": ["g9_order_hard", "g9_abs", "g9_order_hard"]},
			{"id": 144, "title": "Kristal Karma", "kinds": ["g9_abs", "g9_eq2", "g9_order_hard", "g9_mix"]},
			{"id": 145, "title": "Elmas Finali", "kinds": ["g9_big_int", "g9_eq2", "g9_order_hard", "g9_mix"]}
		]},
	{"id": "m_kale", "grade": 10, "tier": "lise", "name": "Faktöriyel Kalesi", "subtitle": "10. Sınıf • n! & Üs", "badge": "n! & aⁿ", "icon": "🏰",
		"levels": [
			{"id": 146, "title": "Faktöriyel Giriş", "kinds": ["g10_fact", "g10_fact", "g10_pow_hard"]},
			{"id": 147, "title": "Büyük Üsler", "kinds": ["g10_pow_hard", "g10_chain", "g10_pow_hard"]},
			{"id": 148, "title": "Zincir İşlem", "kinds": ["g10_chain", "g10_eq_lin", "g10_fact"]},
			{"id": 149, "title": "Kale Karması", "kinds": ["g10_fact", "g10_pow_hard", "g10_eq_lin", "g10_mix"]},
			{"id": 150, "title": "Kale Tacı", "kinds": ["g10_chain", "g10_fact", "g10_eq_lin", "g10_mix"]}
		]},
	{"id": "m_uzay", "grade": 11, "tier": "lise", "name": "Galaksi Hesabı", "subtitle": "11. Sınıf • Hızlı & Pratik", "badge": "Zihinden", "icon": "🚀",
		"levels": [
			{"id": 151, "title": "Pratik Çarpım", "kinds": ["g11_mental", "g11_mental", "g11_sqrt_pow"]},
			{"id": 152, "title": "Kök ve Kuvvet", "kinds": ["g11_sqrt_pow", "g11_neg_chain", "g11_sqrt_pow"]},
			{"id": 153, "title": "Ters Denklem", "kinds": ["g11_inv_eq", "g11_mental", "g11_inv_eq"]},
			{"id": 154, "title": "Uzay Karması", "kinds": ["g11_mental", "g11_sqrt_pow", "g11_inv_eq", "g11_mix"]},
			{"id": 155, "title": "Galaksi Ustası", "kinds": ["g11_neg_chain", "g11_sqrt_pow", "g11_inv_eq", "g11_mix"]}
		]},
	{"id": "m_sampiyon", "grade": 12, "tier": "lise", "name": "YKS Şatosu", "subtitle": "12. Sınıf • Matematik Maratonu", "badge": "YKS", "icon": "👑",
		"levels": [
			{"id": 156, "title": "Faktöriyel & Kök", "kinds": ["g12_fact_sqrt", "g12_fact_sqrt", "g12_abs_pow"]},
			{"id": 157, "title": "Mutlak & Kuvvet", "kinds": ["g12_abs_pow", "g12_eq_div", "g12_abs_pow"]},
			{"id": 158, "title": "Kesirli Denklem", "kinds": ["g12_eq_div", "g12_yks_chain", "g12_fact_sqrt"]},
			{"id": 159, "title": "YKS Provası", "kinds": ["g12_fact_sqrt", "g12_abs_pow", "g12_eq_div", "g12_marathon"]},
			{"id": 160, "title": "Büyük Final", "kinds": ["g12_yks_chain", "g12_abs_pow", "g12_eq_div", "g12_marathon"]}
		]}
]


func _ready() -> void:
	_build_worlds()


func _build_worlds() -> void:
	MATH_WORLDS.clear()
	for meta in WORLD_META:
		var grade: int = int(meta["grade"])
		var theme_d: Dictionary = LevelData.WORLDS[clampi(grade - 1, 0, LevelData.WORLDS.size() - 1)]["theme"]
		var built_levels: Array[Dictionary] = []
		var raw_lvls: Array = meta["levels"]
		for lv in raw_lvls:
			var kinds: Array = lv["kinds"]
			var bridges: Array[Dictionary] = []
			for i in range(kinds.size()):
				var is_bonus: bool = (i == kinds.size() - 1 and kinds.size() >= 3)
				bridges.append({"kind": str(kinds[i]), "bonus": is_bonus})
			built_levels.append({
				"id": int(lv["id"]),
				"title": str(lv["title"]),
				"grade": grade,
				"bridges": bridges
			})
		MATH_WORLDS.append({
			"id": str(meta["id"]),
			"grade": grade,
			"tier": str(meta["tier"]),
			"name": str(meta["name"]),
			"subtitle": str(meta["subtitle"]),
			"badge": str(meta["badge"]),
			"icon": str(meta["icon"]),
			"theme": theme_d,
			"levels": built_levels
		})


func get_worlds_for_tier(tier_id: String) -> Array[Dictionary]:
	if MATH_WORLDS.is_empty():
		_build_worlds()
	var res: Array[Dictionary] = []
	for w in MATH_WORLDS:
		if str(w.get("tier", "ilkokul")) == tier_id:
			res.append(w)
	return res


func get_level_by_id(level_id: int) -> Dictionary:
	if MATH_WORLDS.is_empty():
		_build_worlds()
	for world in MATH_WORLDS:
		for level in world["levels"]:
			if int(level["id"]) == level_id:
				return {"world": world, "level": level}
	return {"world": MATH_WORLDS[0], "level": MATH_WORLDS[0]["levels"][0]}


func get_next_level_id(level_id: int) -> int:
	if MATH_WORLDS.is_empty():
		_build_worlds()
	var all_levels: Array[Dictionary] = []
	for world in MATH_WORLDS:
		for level in world["levels"]:
			all_levels.append(level)
	for i in range(all_levels.size()):
		if int(all_levels[i]["id"]) == level_id and i < all_levels.size() - 1:
			return int(all_levels[i + 1]["id"])
	return -1


func get_daily_math_level() -> Dictionary:
	if MATH_WORLDS.is_empty():
		_build_worlds()
	var date_str: String = Time.get_date_string_from_system()
	var s: int = abs(("math_" + date_str).hash())
	var w_idx: int = s % MATH_WORLDS.size()
	var world: Dictionary = MATH_WORLDS[w_idx]
	var pools: Array[String] = ["g2_mix", "g3_missing_mul", "g5_order_intro", "g6_pow", "g7_eq1", "g8_sqrt", "g9_abs", "g10_fact", "g12_fact_sqrt"]
	var k1: String = pools[s % pools.size()]
	var k2: String = pools[(s >> 3) % pools.size()]
	var k3: String = pools[(s >> 6) % pools.size()]
	return {
		"world": world,
		"level": {
			"id": -101,
			"title": "Günlük Matematik",
			"grade": int(world["grade"]),
			"bridges": [
				{"kind": k1, "bonus": false},
				{"kind": k2, "bonus": true},
				{"kind": k3, "bonus": true}
			]
		}
	}


func generate_endless_problem(streak: int) -> Dictionary:
	var pool: Array[String]
	if streak < 2:
		pool = ["g1_add10", "g1_sub10"]
	elif streak < 5:
		pool = ["g1_add20", "g1_sub20", "g2_mul_easy"]
	elif streak < 8:
		pool = ["g2_add99", "g2_div_easy", "g3_mul_tbl"]
	elif streak < 12:
		pool = ["g3_div_tbl", "g3_missing_mul", "g4_mul_2x1", "g4_div_2d"]
	elif streak < 16:
		pool = ["g5_paren", "g5_order_intro", "g6_pow", "g6_neg_addsub"]
	elif streak < 22:
		pool = ["g7_int_mul", "g7_int_div", "g7_eq1", "g8_sqrt"]
	elif streak < 28:
		pool = ["g8_pow_int", "g9_abs", "g10_fact", "g11_mental"]
	else:
		pool = ["g11_sqrt_pow", "g12_fact_sqrt", "g12_abs_pow", "g12_eq_div", "g12_yks_chain"]
	var bonus: bool = (streak > 0 and streak % 3 == 0)
	return generate_problem(pool[randi() % pool.size()], bonus)


func _r(lo: int, hi: int) -> int:
	return randi_range(lo, hi)


func _pick_sq() -> int:
	return EXACT_SQUARES[randi() % EXACT_SQUARES.size()]


func _build_result(tokens: Array[String], missing_idx: int, answer: int, allow_negative: bool, hint_step: String, bonus: bool) -> Dictionary:
	var ans_str: String = str(answer)
	var disp_parts: Array[String] = []
	var solved_parts: Array[String] = []
	for i in range(tokens.size()):
		if i == missing_idx:
			disp_parts.append("?")
			solved_parts.append(ans_str)
		else:
			disp_parts.append(tokens[i])
			solved_parts.append(tokens[i])

	var choices: Array[String] = _make_choices(answer, allow_negative)
	return {
		"tokens": tokens,
		"missing_idx": missing_idx,
		"answer": answer,
		"answer_str": ans_str,
		"allow_negative": allow_negative,
		"display_expr": " ".join(disp_parts),
		"solved_expr": " ".join(solved_parts),
		"hint_step": hint_step,
		"choices": choices,
		"bonus": bonus
	}


func _make_choices(answer: int, allow_negative: bool) -> Array[String]:
	var used: Dictionary = {answer: true}
	var vals: Array[int] = [answer]
	var offsets: Array[int] = [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 10, -10]
	if abs(answer) >= 40:
		offsets = [10, -10, 2, -2, 5, -5, 1, -1, 20, -20, 4, -4]
	offsets.shuffle()
	for off in offsets:
		if vals.size() >= 4:
			break
		var cand: int = answer + off
		if not allow_negative and cand < 0:
			cand = answer + abs(off)
		if not used.has(cand):
			used[cand] = true
			vals.append(cand)
	var step: int = 1
	while vals.size() < 4:
		var cand: int = answer + step
		if not used.has(cand):
			used[cand] = true
			vals.append(cand)
		step += 1
	vals.shuffle()
	var out: Array[String] = []
	for v in vals:
		out.append(str(v))
	return out


func generate_problem(kind: String, bonus: bool = false) -> Dictionary:
	match kind:
		# === 1. SINIF ===
		"g1_add10":
			var a: int = _r(1, 8)
			var b: int = _r(1, 10 - a)
			return _build_result([str(a), "+", str(b), "=", ""], 4, a + b, false, "%d'in üstüne %d say!" % [a, b], bonus)
		"g1_sub10":
			var a: int = _r(3, 10)
			var b: int = _r(1, a - 1)
			return _build_result([str(a), "−", str(b), "=", ""], 4, a - b, false, "%d'den %d geriye say!" % [a, b], bonus)
		"g1_add20":
			var a: int = _r(5, 14)
			var b: int = _r(2, 20 - a)
			return _build_result([str(a), "+", str(b), "=", ""], 4, a + b, false, "Önce 10'a tamamla, sonra kalanı ekle: %d + %d" % [a, b], bonus)
		"g1_sub20":
			var a: int = _r(11, 20)
			var b: int = _r(2, a - 1)
			return _build_result([str(a), "−", str(b), "=", ""], 4, a - b, false, "%d'den %d çıkarırsak kaç kalır?" % [a, b], bonus)
		"g1_missing":
			var a: int = _r(2, 11)
			var ans: int = _r(2, 19 - a)
			var c: int = a + ans
			return _build_result([str(a), "+", "", "=", str(c)], 2, ans, false, "%d'den %d'a kadar say: %d − %d" % [a, c, c, a], bonus)

		# === 2. SINIF ===
		"g2_add99":
			var a: int = _r(12, 58)
			var b: int = _r(11, 99 - a)
			return _build_result([str(a), "+", str(b), "=", ""], 4, a + b, false, "Önce onlukları, sonra birlikleri topla!", bonus)
		"g2_sub99":
			var a: int = _r(35, 96)
			var b: int = _r(11, a - 8)
			return _build_result([str(a), "−", str(b), "=", ""], 4, a - b, false, "%d − %d işleminde önce onluk çıkar." % [a, b], bonus)
		"g2_mul_easy":
			var a: int = _r(2, 5)
			var b: int = _r(2, 9)
			return _build_result([str(a), "×", str(b), "=", ""], 4, a * b, false, "%d tane %d topla!" % [a, b], bonus)
		"g2_div_easy":
			var d: int = _r(2, 5)
			var q: int = _r(2, 9)
			return _build_result([str(d * q), "÷", str(d), "=", ""], 4, q, false, "%d içinde kaç tane %d var?" % [d * q, d], bonus)
		"g2_mix":
			return generate_problem(["g2_add99", "g2_sub99", "g2_mul_easy", "g2_div_easy"][randi() % 4], bonus)

		# === 3. SINIF ===
		"g3_add3":
			var a: int = _r(105, 380)
			var b: int = _r(112, 420)
			return _build_result([str(a), "+", str(b), "=", ""], 4, a + b, false, "Yüzlük, onluk ve birlikleri sırayla topla!", bonus)
		"g3_sub3":
			var a: int = _r(280, 750)
			var b: int = _r(105, a - 60)
			return _build_result([str(a), "−", str(b), "=", ""], 4, a - b, false, "%d'den %d çıkar: önce yüzlükleri düş." % [a, b], bonus)
		"g3_mul_tbl":
			var a: int = _r(3, 9)
			var b: int = _r(3, 9)
			return _build_result([str(a), "×", str(b), "=", ""], 4, a * b, false, "%d'şer ritmik %d kere say!" % [b, a], bonus)
		"g3_div_tbl":
			var d: int = _r(2, 9)
			var q: int = _r(3, 9)
			return _build_result([str(d * q), "÷", str(d), "=", ""], 4, q, false, "%d × ? = %d düşün!" % [d, d * q], bonus)
		"g3_missing_mul":
			var a: int = _r(2, 9)
			var ans: int = _r(2, 9)
			var c: int = a * ans
			return _build_result([str(a), "×", "", "=", str(c)], 2, ans, false, "%d ÷ %d işlemini yap!" % [c, a], bonus)

		# === 4. SINIF ===
		"g4_add_big":
			var a: int = _r(215, 680)
			var b: int = _r(145, 590)
			return _build_result([str(a), "+", str(b), "=", ""], 4, a + b, false, "Birliklerden başlayıp eldeli topla!", bonus)
		"g4_sub_big":
			var a: int = _r(450, 980)
			var b: int = _r(140, a - 120)
			return _build_result([str(a), "−", str(b), "=", ""], 4, a - b, false, "Gerekirse onluk bozarak çıkar!", bonus)
		"g4_mul_2x1":
			var a: int = _r(12, 39)
			var b: int = _r(3, 8)
			var tens: int = (a / 10) * 10
			var ones: int = a % 10
			return _build_result([str(a), "×", str(b), "=", ""], 4, a * b, false, "(%d×%d) + (%d×%d) = %d + %d" % [tens, b, ones, b, tens * b, ones * b], bonus)
		"g4_div_2d":
			var d: int = _r(4, 12)
			var q: int = _r(6, 18)
			return _build_result([str(d * q), "÷", str(d), "=", ""], 4, q, false, "%d × ? = %d sayısını bul!" % [d, d * q], bonus)
		"g4_mix4":
			return generate_problem(["g4_add_big", "g4_sub_big", "g4_mul_2x1", "g4_div_2d"][randi() % 4], bonus)

		# === 5. SINIF ===
		"g5_paren":
			if randf() > 0.45:
				var a: int = _r(4, 14)
				var b: int = _r(3, 12)
				var c: int = _r(2, 8)
				return _build_result(["(%d+%d)" % [a, b], "×", str(c), "=", ""], 4, (a + b) * c, false, "Önce parantez içi: %d+%d = %d, sonra ×%d" % [a, b, a + b, c], bonus)
			else:
				var a: int = _r(11, 24)
				var b: int = _r(2, a - 3)
				var c: int = _r(2, 9)
				return _build_result(["(%d−%d)" % [a, b], "×", str(c), "=", ""], 4, (a - b) * c, false, "Önce parantez içi: %d−%d = %d, sonra ×%d" % [a, b, a - b, c], bonus)
		"g5_mul_2x2":
			var a: int = _r(11, 24)
			var b: int = _r(11, 16)
			return _build_result([str(a), "×", str(b), "=", ""], 4, a * b, false, "%d × 10 + %d × %d hesapla!" % [a, a, b - 10], bonus)
		"g5_div_2d":
			var d: int = _r(6, 15)
			var q: int = _r(8, 22)
			return _build_result([str(d * q), "÷", str(d), "=", ""], 4, q, false, "%d × 10 = %d üzerinden yaklaş!" % [d, d * 10], bonus)
		"g5_order_intro":
			var a: int = _r(3, 22)
			var b: int = _r(2, 9)
			var c: int = _r(2, 8)
			return _build_result([str(a), "+", str(b), "×", str(c), "=", ""], 6, a + b * c, false, "Önce çarpma! %d×%d = %d, sonra +%d" % [b, c, b * c, a], bonus)
		"g5_mix":
			return generate_problem(["g5_paren", "g5_mul_2x2", "g5_div_2d", "g5_order_intro"][randi() % 4], bonus)

		# === 6. SINIF ===
		"g6_order":
			if randf() > 0.5:
				var d: int = _r(2, 8)
				var q: int = _r(2, 9)
				var a: int = _r(q + 4, q + 28)
				return _build_result([str(a), "−", str(d * q), "÷", str(d), "=", ""], 6, a - q, false, "Önce bölme: %d÷%d = %d, sonra %d−%d" % [d * q, d, q, a, q], bonus)
			else:
				var a: int = _r(6, 30)
				var b: int = _r(3, 9)
				var c: int = _r(2, 9)
				return _build_result([str(a), "+", str(b), "×", str(c), "=", ""], 6, a + b * c, false, "Önce çarpma: %d×%d = %d" % [b, c, b * c], bonus)
		"g6_neg_addsub":
			var a: int = _r(4, 18)
			var b: int = _r(a + 3, a + 22)
			return _build_result([str(a), "−", str(b), "=", ""], 4, a - b, true, "Küçükten büyük çıkarsa sonuç negatiftir (−)!", bonus)
		"g6_pow":
			var opts := [
				{"tok": "2³", "val": 8}, {"tok": "2⁴", "val": 16},
				{"tok": "3²", "val": 9}, {"tok": "3³", "val": 27},
				{"tok": "4²", "val": 16}, {"tok": "5²", "val": 25}, {"tok": "6²", "val": 36}
			]
			var p: Dictionary = opts[randi() % opts.size()]
			var c: int = _r(3, 18)
			return _build_result([str(p["tok"]), "+", str(c), "=", ""], 4, int(p["val"]) + c, false, "%s = %d, üstüne %d ekle!" % [p["tok"], int(p["val"]), c], bonus)
		"g6_paren_div":
			var c: int = _r(2, 9)
			var total: int = c * _r(3, 12)
			var a: int = _r(2, total - 2)
			var b: int = total - a
			return _build_result(["(%d+%d)" % [a, b], "÷", str(c), "=", ""], 4, total / c, false, "Parantez içi %d, bunu %d'e böl!" % [total, c], bonus)
		"g6_mix":
			return generate_problem(["g6_order", "g6_neg_addsub", "g6_pow", "g6_paren_div"][randi() % 4], bonus)

		# === 7. SINIF ===
		"g7_int_mul":
			var a: int = _r(2, 12)
			var b: int = _r(2, 11)
			if randf() > 0.45:
				return _build_result(["(−%d)" % a, "×", str(b), "=", ""], 4, -a * b, true, "Eksi ile artının çarpımı eksidir (−)!", bonus)
			else:
				return _build_result(["(−%d)" % a, "×", "(−%d)" % b, "=", ""], 4, a * b, true, "Eksi ile eksinin çarpımı artıdır (+)!", bonus)
		"g7_int_div":
			var d: int = _r(2, 10)
			var q: int = _r(2, 12)
			if randf() > 0.45:
				return _build_result(["(−%d)" % (d * q), "÷", str(d), "=", ""], 4, -q, true, "Eksi ÷ artı = eksi!", bonus)
			else:
				return _build_result(["(−%d)" % (d * q), "÷", "(−%d)" % d, "=", ""], 4, q, true, "Eksi ÷ eksi = artı!", bonus)
		"g7_int_addsub":
			var a: int = _r(3, 20)
			var b: int = _r(3, 20)
			if randf() > 0.5:
				return _build_result(["(−%d)" % a, "+", "(−%d)" % b, "=", ""], 4, -a - b, true, "İki negatif sayıyı toplayıp başına (−) koy!", bonus)
			else:
				return _build_result(["(−%d)" % a, "−", "(−%d)" % b, "=", ""], 4, -a + b, true, "−(−%d) demek +%d demektir!" % [b, b], bonus)
		"g7_eq1":
			var a: int = _r(2, 8)
			var ans: int = _r(2, 10)
			var b: int = _r(2, 15)
			var c: int = a * ans + b
			return _build_result([str(a), "×", "", "+", str(b), "=", str(c)], 2, ans, false, "Önce %d−%d=%d, sonra ÷%d!" % [c, b, c - b, a], bonus)
		"g7_mix":
			return generate_problem(["g7_int_mul", "g7_int_div", "g7_int_addsub", "g7_eq1"][randi() % 4], bonus)

		# === 8. SINIF (LGS) ===
		"g8_sqrt":
			var sq: int = _pick_sq()
			var r_val: int = int(round(sqrt(float(sq))))
			var a: int = _r(2, 7)
			var b: int = _r(2, r_val * a - 1)
			return _build_result(["√%d" % sq, "×", str(a), "−", str(b), "=", ""], 6, r_val * a - b, false, "√%d = %d! Sonra %d×%d−%d" % [sq, r_val, r_val, a, b], bonus)
		"g8_pow_int":
			var a: int = _r(2, 7)
			var b: int = _r(2, 4)
			var p1: int = a * a
			var p2: int = b * b * b
			return _build_result(["(−%d)²" % a, "+", "%d³" % b, "=", ""], 4, p1 + p2, false, "(−%d)² = +%d ve %d³ = %d!" % [a, p1, b, p2], bonus)
		"g8_multi_int":
			var a: int = _r(2, 8)
			var b: int = _r(2, 7)
			var d: int = _r(2, 6)
			var q: int = _r(2, 8)
			return _build_result(["(−%d)×%d" % [a, b], "+", "%d÷%d" % [d * q, d], "=", ""], 4, -a * b + q, true, "İlk kısım −%d, ikinci kısım +%d!" % [a * b, q], bonus)
		"g8_eq_neg":
			var a: int = _r(2, 7)
			var ans: int = _r(-8, 9)
			if ans == 0:
				ans = 3
			var b: int = _r(3, 18)
			var c: int = a * ans - b
			return _build_result([str(a), "×", "", "−", str(b), "=", str(c)], 2, ans, true, "%d + %d = %d, sonra %d'e böl!" % [c, b, c + b, a], bonus)
		"g8_lgs_mix":
			return generate_problem(["g8_sqrt", "g8_pow_int", "g8_multi_int", "g8_eq_neg"][randi() % 4], bonus)

		# === 9. SINIF ===
		"g9_abs":
			var a: int = _r(6, 25)
			var b: int = _r(2, 9)
			var c: int = _r(2, 7)
			return _build_result(["|−%d|" % a, "+", "(−%d)" % b, "×", str(c), "=", ""], 6, a - b * c, true, "|−%d| = %d ve (−%d)×%d = −%d!" % [a, a, b, c, b * c], bonus)
		"g9_eq2":
			var a: int = _r(3, 9)
			var ans: int = _r(-10, 12)
			if ans == 0:
				ans = -4
			var b: int = _r(4, 24)
			var c: int = a * ans - b
			return _build_result([str(a), "×", "", "−", str(b), "=", str(c)], 2, ans, true, "Önce +%d ekle: %d, sonra ÷%d!" % [b, c + b, a], bonus)
		"g9_big_int":
			var a: int = _r(4, 15)
			var b: int = _r(3, 9)
			var c: int = _r(10, 60)
			return _build_result(["(−%d)" % a, "×", str(b), "+", str(c), "=", ""], 6, -a * b + c, true, "(−%d)×%d = −%d, sonra +%d!" % [a, b, a * b, c], bonus)
		"g9_order_hard":
			var c: int = _r(2, 8)
			var q: int = _r(3, 11)
			var diff: int = c * q
			var b: int = _r(4, 18)
			var a: int = b + diff
			var d: int = _r(5, 25)
			return _build_result(["(%d−%d)" % [a, b], "÷", "(−%d)" % c, "+", str(d), "=", ""], 6, -q + d, true, "Parantez %d ÷ (−%d) = −%d!" % [diff, c, q], bonus)
		"g9_mix":
			return generate_problem(["g9_abs", "g9_eq2", "g9_big_int", "g9_order_hard"][randi() % 4], bonus)

		# === 10. SINIF ===
		"g10_fact":
			if randf() > 0.45:
				var a: int = _r(2, 8)
				var b: int = _r(2, 7)
				return _build_result(["4!", "+", str(a), "×", str(b), "=", ""], 6, 24 + a * b, false, "4! = 4×3×2×1 = 24! Önce çarpma yap.", bonus)
			else:
				var divs := [2, 3, 4, 5, 6, 8, 10, 12]
				var d: int = divs[randi() % divs.size()]
				var b: int = _r(1, 9)
				return _build_result(["5!", "÷", str(d), "−", str(b), "=", ""], 6, 120 / d - b, true, "5! = 120! Önce 120÷%d = %d" % [d, 120 / d], bonus)
		"g10_pow_hard":
			var c: int = _r(4, 24)
			return _build_result(["2⁵", "−", "3³", "+", str(c), "=", ""], 6, 32 - 27 + c, false, "2⁵ = 32 ve 3³ = 27! (32−27=5)", bonus)
		"g10_chain":
			var a: int = _r(5, 12)
			var b: int = _r(3, 9)
			var d: int = _r(2, 8)
			var q: int = _r(2, 9)
			return _build_result(["%d×%d" % [a, b], "−", str(d * q), "÷", str(d), "=", ""], 6, a * b - q, false, "%d×%d=%d ve %d÷%d=%d!" % [a, b, a * b, d * q, d, q], bonus)
		"g10_eq_lin":
			var a: int = _r(3, 9)
			var ans: int = _r(-9, 14)
			if ans == 0:
				ans = 5
			var b: int = _r(5, 30)
			var c: int = b + a * ans
			return _build_result([str(b), "+", "%d×" % a, "", "=", str(c)], 3, ans, true, "%d − %d = %d, sonra ÷%d!" % [c, b, c - b, a], bonus)
		"g10_mix":
			return generate_problem(["g10_fact", "g10_pow_hard", "g10_chain", "g10_eq_lin"][randi() % 4], bonus)

		# === 11. SINIF ===
		"g11_mental":
			if randf() > 0.5:
				var a: int = _r(120, 480)
				return _build_result(["125", "×", "8", "−", str(a), "=", ""], 6, 1000 - a, false, "İpucu: 125 × 8 = 1000!", bonus)
			else:
				var b: int = _r(3, 12)
				var c: int = _r(25, 180)
				return _build_result(["25×4", "×", str(b), "−", str(c), "=", ""], 6, 100 * b - c, false, "İpucu: 25 × 4 = 100!", bonus)
		"g11_sqrt_pow":
			var sq: int = _pick_sq()
			var r_val: int = int(round(sqrt(float(sq))))
			var a: int = _r(3, 9)
			var b: int = _r(2, 6)
			return _build_result(["√%d" % sq, "×", str(a), "−", "%d²" % b, "=", ""], 6, r_val * a - b * b, true, "√%d = %d ve %d² = %d!" % [sq, r_val, b, b * b], bonus)
		"g11_inv_eq":
			var a: int = _r(4, 11)
			var ans: int = _r(-12, 12)
			if ans == 0:
				ans = -6
			var b: int = _r(6, 35)
			var c: int = a * ans - b
			return _build_result([str(a), "×", "", "−", str(b), "=", str(c)], 2, ans, true, "(%d + %d) ÷ %d hesapla!" % [c, b, a], bonus)
		"g11_neg_chain":
			var a: int = _r(2, 4)
			var a3: int = -a * a * a
			var d: int = _r(2, 9)
			var q: int = _r(3, 14)
			return _build_result(["(−%d)³" % a, "+", str(d * q), "÷", str(d), "=", ""], 6, a3 + q, true, "(−%d)³ = %d, %d÷%d = %d!" % [a, a3, d * q, d, q], bonus)
		"g11_mix":
			return generate_problem(["g11_mental", "g11_sqrt_pow", "g11_inv_eq", "g11_neg_chain"][randi() % 4], bonus)

		# === 12. SINIF (YKS) ===
		"g12_fact_sqrt":
			var divs := [4, 5, 6, 8, 10, 12]
			var d: int = divs[randi() % divs.size()]
			var sq: int = _pick_sq()
			var r_val: int = int(round(sqrt(float(sq))))
			var a: int = _r(2, 6)
			return _build_result(["5!÷%d" % d, "+", "√%d" % sq, "×", str(a), "=", ""], 6, 120 / d + r_val * a, false, "120÷%d = %d ve √%d×%d = %d!" % [d, 120 / d, sq, a, r_val * a], bonus)
		"g12_abs_pow":
			var d: int = _r(2, 8)
			var q: int = _r(3, 14)
			return _build_result(["|−%d|" % (d * q), "÷", str(d), "−", "(−2)⁴", "=", ""], 6, q - 16, true, "|−%d|÷%d = %d ve (−2)⁴ = 16!" % [d * q, d, q], bonus)
		"g12_eq_div":
			var d: int = _r(2, 9)
			var ans_q: int = _r(-8, 14)
			if ans_q == 0:
				ans_q = 7
			var ans: int = d * ans_q
			var b: int = _r(3, 20)
			var c: int = ans_q + b
			return _build_result(["", "÷", str(d), "+", str(b), "=", str(c)], 0, ans, true, "Önce %d−%d = %d, sonra ×%d!" % [c, b, c - b, d], bonus)
		"g12_yks_chain":
			var sq: int = _pick_sq()
			var r_val: int = int(round(sqrt(float(sq))))
			var a: int = _r(2, 5)
			var b: int = _r(8, 36)
			return _build_result(["(√%d+4!)" % sq, "×", str(a), "−", str(b), "=", ""], 6, (r_val + 24) * a - b, true, "Parantez: %d + 24 = %d!" % [r_val, r_val + 24], bonus)
		_:
			return generate_problem(["g12_fact_sqrt", "g12_abs_pow", "g12_eq_div", "g12_yks_chain"][randi() % 4], bonus)
