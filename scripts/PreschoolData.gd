extends Node

## Köprü Kur 3D — Okul Öncesi (4–6 Yaş) Eşleştirme, İlişki, Karşılaştırma, Örüntü ve Sayma

var PRESCHOOL_WORLDS: Array[Dictionary] = []

const WORLD_META: Array[Dictionary] = [
	{"id": "p_renk", "theme_idx": 3, "name": "Renk & Şekil Bahçesi", "subtitle": "Eşleştirme Oyunları", "badge": "Eşleştirme", "icon": "🎨",
		"levels": [
			{"id": 201, "title": "Renkleri Eşle", "icon": "🔴", "kinds": ["match_color", "match_color", "match_color"]},
			{"id": 202, "title": "Şekilleri Bul", "icon": "🔺", "kinds": ["match_shape", "match_color", "match_shape"]},
			{"id": 203, "title": "Aynısını Bul", "icon": "👀", "kinds": ["match_object", "match_object", "match_shape"]},
			{"id": 204, "title": "Karışık Eşle", "icon": "✨", "kinds": ["match_color", "match_shape", "match_object"]},
			{"id": 205, "title": "Bahçe Şampiyonu", "icon": "🏆", "boss": true, "kinds": ["match_color", "match_shape", "match_object", "match_object"]}
		]},
	{"id": "p_hayvan", "theme_idx": 0, "name": "Hayvan & Doğa Çiftliği", "subtitle": "İlişki & Farklıyı Bul", "badge": "İlişki", "icon": "🐾",
		"levels": [
			{"id": 206, "title": "Kim Ne Yer?", "icon": "🥕", "kinds": ["relation_food", "relation_food", "relation_food"]},
			{"id": 207, "title": "Kimin Yuvası?", "icon": "🏠", "kinds": ["relation_home", "relation_food", "relation_home"]},
			{"id": 208, "title": "Hangisi Uyar?", "icon": "☂️", "kinds": ["relation_daily", "relation_daily", "relation_home"]},
			{"id": 209, "title": "Farklıyı Bul!", "icon": "🔍", "kinds": ["odd_one", "odd_one", "relation_food"]},
			{"id": 210, "title": "Çiftlik Ustası", "icon": "🏆", "boss": true, "kinds": ["relation_food", "relation_home", "relation_daily", "odd_one"]}
		]},
	{"id": "p_karsilastir", "theme_idx": 2, "name": "Az–Çok & Büyük–Küçük", "subtitle": "Karşılaştırma Oyunları", "badge": "Karşılaştır", "icon": "⚖️",
		"levels": [
			{"id": 211, "title": "Daha Çok", "icon": "🍎", "kinds": ["compare_more", "compare_more", "compare_more"]},
			{"id": 212, "title": "Daha Az", "icon": "🫐", "kinds": ["compare_less", "compare_more", "compare_less"]},
			{"id": 213, "title": "Büyük / Küçük", "icon": "🐘", "kinds": ["compare_size", "compare_size", "compare_size"]},
			{"id": 214, "title": "Hızlı / Sıcak", "icon": "🚀", "kinds": ["compare_attr", "compare_attr", "compare_size"]},
			{"id": 215, "title": "Kumsal Ustası", "icon": "🏆", "boss": true, "kinds": ["compare_more", "compare_less", "compare_size", "compare_attr"]}
		]},
	{"id": "p_oruntu", "theme_idx": 4, "name": "Örüntü & Sayı Parkı", "subtitle": "Örüntü & Sayma (1–9)", "badge": "Sayı & Örüntü", "icon": "🧩",
		"levels": [
			{"id": 216, "title": "Renk Örüntüsü", "icon": "🌈", "kinds": ["pattern_ab", "pattern_ab", "pattern_ab"]},
			{"id": 217, "title": "Sayalım (1–5)", "icon": "✋", "kinds": ["count_1_5", "count_1_5", "pattern_ab"]},
			{"id": 218, "title": "Şekil Örüntüsü", "icon": "🧩", "kinds": ["pattern_mix", "pattern_ab", "pattern_mix"]},
			{"id": 219, "title": "Sayalım (5–9)", "icon": "🔢", "kinds": ["count_5_9", "count_1_5", "count_5_9"]},
			{"id": 220, "title": "Park Şampiyonu", "icon": "🏆", "boss": true, "kinds": ["pattern_ab", "count_1_5", "pattern_mix", "count_5_9"]}
		]}
]

const COLOR_ITEMS: Array[Dictionary] = [
	{"color_name": "KIRMIZI", "dot": "🔴", "hex": "#FF6B6B", "examples": [
		{"icon": "🍎", "label": "Elma"}, {"icon": "🍓", "label": "Çilek"}, {"icon": "🍒", "label": "Kiraz"}, {"icon": "🌹", "label": "Gül"}
	]},
	{"color_name": "SARI", "dot": "🟡", "hex": "#FFD43B", "examples": [
		{"icon": "🍌", "label": "Muz"}, {"icon": "🍋", "label": "Limon"}, {"icon": "☀️", "label": "Güneş"}, {"icon": "🌻", "label": "Ayçiçeği"}
	]},
	{"color_name": "YEŞİL", "dot": "🟢", "hex": "#51CF66", "examples": [
		{"icon": "🐸", "label": "Kurbağa"}, {"icon": "🍀", "label": "Yonca"}, {"icon": "🥦", "label": "Brokoli"}, {"icon": "🐢", "label": "Kaplumbağa"}
	]},
	{"color_name": "MAVİ", "dot": "🔵", "hex": "#4DABF7", "examples": [
		{"icon": "🐳", "label": "Balina"}, {"icon": "💧", "label": "Damla"}, {"icon": "🦋", "label": "Kelebek"}, {"icon": "🫐", "label": "Yaban M."}
	]},
	{"color_name": "TURUNCU", "dot": "🟠", "hex": "#FF922B", "examples": [
		{"icon": "🍊", "label": "Portakal"}, {"icon": "🥕", "label": "Havuç"}, {"icon": "🎃", "label": "Balkabağı"}, {"icon": "🦊", "label": "Tilki"}
	]},
	{"color_name": "MOR", "dot": "🟣", "hex": "#B197FC", "examples": [
		{"icon": "🍇", "label": "Üzüm"}, {"icon": "🍆", "label": "Patlıcan"}, {"icon": "☂️", "label": "Şemsiye"}, {"icon": "🪻", "label": "Sümbül"}
	]}
]

const SHAPE_ITEMS: Array[Dictionary] = [
	{"icon": "🔴", "label": "Daire", "hex": "#FF6B6B"},
	{"icon": "🟦", "label": "Kare", "hex": "#4DABF7"},
	{"icon": "🔺", "label": "Üçgen", "hex": "#FFA94D"},
	{"icon": "⭐", "label": "Yıldız", "hex": "#FFD43B"},
	{"icon": "💚", "label": "Kalp", "hex": "#51CF66"},
	{"icon": "🔶", "label": "Elmas", "hex": "#FF922B"}
]

const OBJECT_ITEMS: Array[Dictionary] = [
	{"icon": "🍎", "label": "Elma"}, {"icon": "🍌", "label": "Muz"},
	{"icon": "🚗", "label": "Araba"}, {"icon": "🚀", "label": "Roket"},
	{"icon": "🐶", "label": "Köpek"}, {"icon": "🐱", "label": "Kedi"},
	{"icon": "🐰", "label": "Tavşan"}, {"icon": "🐼", "label": "Panda"},
	{"icon": "⚽", "label": "Top"}, {"icon": "🎈", "label": "Balon"},
	{"icon": "🌻", "label": "Çiçek"}, {"icon": "🌙", "label": "Ay"},
	{"icon": "🚂", "label": "Tren"}, {"icon": "🍦", "label": "Dondurma"},
	{"icon": "🎁", "label": "Hediye"}, {"icon": "🦋", "label": "Kelebek"}
]

const RELATION_FOOD: Array[Dictionary] = [
	{"left": "🐰", "right": "🥕", "l_name": "Tavşan", "r_name": "Havuç", "q": "Tavşan en çok ne yer?"},
	{"left": "🐒", "right": "🍌", "l_name": "Maymun", "r_name": "Muz", "q": "Maymun en çok ne yer?"},
	{"left": "🐝", "right": "🍯", "l_name": "Arı", "r_name": "Bal", "q": "Arı ne yapar?"},
	{"left": "🐱", "right": "🐟", "l_name": "Kedi", "r_name": "Balık", "q": "Kedi en çok ne sever?"},
	{"left": "🐶", "right": "🦴", "l_name": "Köpek", "r_name": "Kemik", "q": "Köpek en çok ne ister?"},
	{"left": "🐼", "right": "🎋", "l_name": "Panda", "r_name": "Bambu", "q": "Panda en çok ne yer?"},
	{"left": "🐭", "right": "🧀", "l_name": "Fare", "r_name": "Peynir", "q": "Fare neyi çok sever?"},
	{"left": "🐮", "right": "🌿", "l_name": "İnek", "r_name": "Ot", "q": "İnek en çok ne yer?"},
	{"left": "🐿️", "right": "🌰", "l_name": "Sincap", "r_name": "Fındık", "q": "Sincap ne toplar?"}
]

const RELATION_HOME: Array[Dictionary] = [
	{"left": "🐟", "right": "🌊", "l_name": "Balık", "r_name": "Deniz", "q": "Balık nerede yaşar?"},
	{"left": "🐦", "right": "🌳", "l_name": "Kuş", "r_name": "Ağaç", "q": "Kuş yuvasını nereye yapar?"},
	{"left": "🐧", "right": "❄️", "l_name": "Penguen", "r_name": "Buz", "q": "Penguen nerede yaşar?"},
	{"left": "🐫", "right": "🏜️", "l_name": "Deve", "r_name": "Çöl", "q": "Deve nerede yaşar?"},
	{"left": "🐸", "right": "💧", "l_name": "Kurbağa", "r_name": "Göl", "q": "Kurbağa nerede yüzer?"},
	{"left": "🦇", "right": "🌙", "l_name": "Yarasa", "r_name": "Gece", "q": "Yarasa ne zaman uçar?"},
	{"left": "🐻", "right": "⛰️", "l_name": "Ayı", "r_name": "Mağara", "q": "Ayı nerede uyur?"}
]

const RELATION_DAILY: Array[Dictionary] = [
	{"left": "🌧️", "right": "☂️", "l_name": "Yağmur", "r_name": "Şemsiye", "q": "Yağmurda ne açarız?"},
	{"left": "☀️", "right": "🕶️", "l_name": "Güneş", "r_name": "Gözlük", "q": "Güneşli günde ne takarız?"},
	{"left": "❄️", "right": "🧣", "l_name": "Kar", "r_name": "Atkı", "q": "Soğukta boynumuza ne takarız?"},
	{"left": "🪥", "right": "🦷", "l_name": "Fırça", "r_name": "Diş", "q": "Fırçayla neyi temizleriz?"},
	{"left": "🔑", "right": "🔒", "l_name": "Anahtar", "r_name": "Kilit", "q": "Anahtar neyi açar?"},
	{"left": "✏️", "right": "📓", "l_name": "Kalem", "r_name": "Defter", "q": "Kalemle nereye yazarız?"},
	{"left": "🐔", "right": "🥚", "l_name": "Tavuk", "r_name": "Yumurta", "q": "Tavuk bize ne verir?"},
	{"left": "🐄", "right": "🥛", "l_name": "İnek", "r_name": "Süt", "q": "İnek bize ne verir?"},
	{"left": "🌙", "right": "⭐", "l_name": "Ay", "r_name": "Yıldız", "q": "Gece gökyüzünde Ay ile ne parlar?"}
]

const ODD_GROUPS: Array[Dictionary] = [
	{"same": [{"icon": "🍎", "label": "Elma"}, {"icon": "🍌", "label": "Muz"}], "odd": {"icon": "🚗", "label": "Araba"}, "hint": "İkisi meyve, biri taşıt!"},
	{"same": [{"icon": "🐶", "label": "Köpek"}, {"icon": "🐱", "label": "Kedi"}], "odd": {"icon": "⚽", "label": "Top"}, "hint": "İkisi hayvan, biri oyuncak!"},
	{"same": [{"icon": "🚗", "label": "Araba"}, {"icon": "🚌", "label": "Otobüs"}], "odd": {"icon": "🌸", "label": "Çiçek"}, "hint": "İkisi taşıt, biri bitki!"},
	{"same": [{"icon": "🍓", "label": "Çilek"}, {"icon": "🍇", "label": "Üzüm"}], "odd": {"icon": "📚", "label": "Kitap"}, "hint": "İkisi meyve, biri okul eşyası!"},
	{"same": [{"icon": "🐟", "label": "Balık"}, {"icon": "🐳", "label": "Balina"}], "odd": {"icon": "✈️", "label": "Uçak"}, "hint": "İkisi denizde yaşar, biri uçar!"},
	{"same": [{"icon": "☀️", "label": "Güneş"}, {"icon": "⭐", "label": "Yıldız"}], "odd": {"icon": "🥕", "label": "Havuç"}, "hint": "İkisi gökyüzünde, biri sebze!"},
	{"same": [{"icon": "✏️", "label": "Kalem"}, {"icon": "📓", "label": "Defter"}], "odd": {"icon": "🍦", "label": "Dondurma"}, "hint": "İkisi okul eşyası, biri yiyecek!"},
	{"same": [{"icon": "🐻", "label": "Ayı"}, {"icon": "🐼", "label": "Panda"}], "odd": {"icon": "🎈", "label": "Balon"}, "hint": "İkisi hayvan, biri balon!"},
	{"same": [{"icon": "🌻", "label": "Ayçiçeği"}, {"icon": "🌷", "label": "Lale"}], "odd": {"icon": "🐸", "label": "Kurbağa"}, "hint": "İkisi çiçek, biri hayvan!"},
	{"same": [{"icon": "🚂", "label": "Tren"}, {"icon": "🚲", "label": "Bisiklet"}], "odd": {"icon": "🍋", "label": "Limon"}, "hint": "İkisi araç, biri meyve!"}
]

const COMPARE_SIZE_PAIRS: Array[Dictionary] = [
	{"big": {"icon": "🐘", "label": "Fil"}, "small": {"icon": "🐜", "label": "Karınca"}},
	{"big": {"icon": "🐳", "label": "Balina"}, "small": {"icon": "🐝", "label": "Arı"}},
	{"big": {"icon": "🚌", "label": "Otobüs"}, "small": {"icon": "🚲", "label": "Bisiklet"}},
	{"big": {"icon": "🌳", "label": "Ağaç"}, "small": {"icon": "🌱", "label": "Filiz"}},
	{"big": {"icon": "🐻", "label": "Ayı"}, "small": {"icon": "🐭", "label": "Fare"}},
	{"big": {"icon": "🏠", "label": "Ev"}, "small": {"icon": "⛺", "label": "Çadır"}}
]

const COMPARE_ATTR_PAIRS: Array[Dictionary] = [
	{"q": "Hangisi DAHA HIZLI?", "hint": "Hızlı koşan ya da uçanı seç!", "a": {"icon": "🚀", "label": "Roket"}, "b": {"icon": "🐢", "label": "Kaplumbağa"}, "ans": 0},
	{"q": "Hangisi DAHA YAVAŞ?", "hint": "Yavaş yürüyeni seç!", "a": {"icon": "🐆", "label": "Çita"}, "b": {"icon": "🐌", "label": "Salyangoz"}, "ans": 1},
	{"q": "Hangisi DAHA AĞIR?", "hint": "Taşıması zor olanı seç!", "a": {"icon": "🚚", "label": "Kamyon"}, "b": {"icon": "🪶", "label": "Tüy"}, "ans": 0},
	{"q": "Hangisi DAHA HAFİF?", "hint": "Rüzgarda uçabilen hafif şeyi seç!", "a": {"icon": "🐘", "label": "Fil"}, "b": {"icon": "🎈", "label": "Balon"}, "ans": 1},
	{"q": "Hangisi DAHA SICAK?", "hint": "Isıtan şeyi seç!", "a": {"icon": "☀️", "label": "Güneş"}, "b": {"icon": "☃️", "label": "Kardan Adam"}, "ans": 0},
	{"q": "Hangisi DAHA SOĞUK?", "hint": "Buz gibi olanı seç!", "a": {"icon": "🔥", "label": "Ateş"}, "b": {"icon": "🍦", "label": "Dondurma"}, "ans": 1},
	{"q": "Hangisi DAHA UZUN?", "hint": "Boyu çok uzun olanı seç!", "a": {"icon": "🦒", "label": "Zürafa"}, "b": {"icon": "🐥", "label": "Civciv"}, "ans": 0},
	{"q": "Hangisi DAHA KISA?", "hint": "Boyu kısa olanı seç!", "a": {"icon": "🚂", "label": "Tren"}, "b": {"icon": "✏️", "label": "Kalem"}, "ans": 1}
]

const PATTERN_PAIRS: Array[Dictionary] = [
	{"a": "🔴", "b": "🔵", "an": "Kırmızı", "bn": "Mavi", "ca": "#FF6B6B", "cb": "#4DABF7"},
	{"a": "⭐", "b": "🌙", "an": "Yıldız", "bn": "Ay", "ca": "#FFD43B", "cb": "#748FFC"},
	{"a": "🍎", "b": "🍌", "an": "Elma", "bn": "Muz", "ca": "#FF6B6B", "cb": "#FFE066"},
	{"a": "🔺", "b": "🟦", "an": "Üçgen", "bn": "Kare", "ca": "#FF922B", "cb": "#4DABF7"},
	{"a": "🌻", "b": "🌷", "an": "Ayçiçeği", "bn": "Lale", "ca": "#FFD43B", "cb": "#F783AC"},
	{"a": "🟢", "b": "🟣", "an": "Yeşil", "bn": "Mor", "ca": "#51CF66", "cb": "#B197FC"}
]

const COUNT_EMOJIS: Array[String] = ["🍎", "⭐", "🎈", "🦋", "🍓", "🐟", "🌻", "🦆"]


func _ready() -> void:
	_build_worlds()


func _build_worlds() -> void:
	PRESCHOOL_WORLDS.clear()
	for meta in WORLD_META:
		var t_idx: int = clampi(int(meta["theme_idx"]), 0, LevelData.WORLDS.size() - 1)
		var theme_d: Dictionary = LevelData.WORLDS[t_idx]["theme"]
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
				"icon": str(lv.get("icon", "⭐")),
				"boss": bool(lv.get("boss", false)),
				"bridges": bridges
			})
		PRESCHOOL_WORLDS.append({
			"id": str(meta["id"]),
			"theme": theme_d,
			"name": str(meta["name"]),
			"subtitle": str(meta["subtitle"]),
			"badge": str(meta["badge"]),
			"icon": str(meta["icon"]),
			"levels": built_levels
		})


func get_level_by_id(level_id: int) -> Dictionary:
	if PRESCHOOL_WORLDS.is_empty():
		_build_worlds()
	for world in PRESCHOOL_WORLDS:
		for level in world["levels"]:
			if int(level["id"]) == level_id:
				return {"world": world, "level": level}
	return {"world": PRESCHOOL_WORLDS[0], "level": PRESCHOOL_WORLDS[0]["levels"][0]}


func get_next_level_id(level_id: int) -> int:
	if PRESCHOOL_WORLDS.is_empty():
		_build_worlds()
	var all_levels: Array[Dictionary] = []
	for world in PRESCHOOL_WORLDS:
		for level in world["levels"]:
			all_levels.append(level)
	for i in range(all_levels.size()):
		if int(all_levels[i]["id"]) == level_id and i < all_levels.size() - 1:
			return int(all_levels[i + 1]["id"])
	return -1


func generate_endless_puzzle(streak: int, avoid_keys: Dictionary = {}) -> Dictionary:
	var pool: Array[String] = [
		"match_color", "match_shape", "match_object",
		"relation_food", "relation_home", "relation_daily", "odd_one",
		"compare_more", "compare_less", "compare_size", "compare_attr",
		"pattern_ab", "pattern_mix", "count_1_5", "count_5_9"
	]
	var bonus: bool = (streak > 0 and streak % 3 == 0)
	return generate_puzzle(pool[randi() % pool.size()], bonus, avoid_keys)


func _opt(icon: String, label: String, icon_size: int = 38, bg: String = "#FFFFFF", border: String = "#CBD5E1") -> Dictionary:
	return {
		"icon": icon,
		"label": label,
		"icon_size": icon_size,
		"bg": Color(bg),
		"border": Color(border)
	}


func _pick_other_indices(total: int, exclude_idx: int, count: int) -> Array[int]:
	var arr: Array[int] = []
	for i in range(total):
		if i != exclude_idx:
			arr.append(i)
	arr.shuffle()
	var res: Array[int] = []
	for i in range(mini(count, arr.size())):
		res.append(arr[i])
	return res


func _shuffle_options_tracking_answer(raw_opts: Array[Dictionary], ans_idx: int) -> Dictionary:
	var tagged: Array[Dictionary] = []
	for i in range(raw_opts.size()):
		var copy: Dictionary = raw_opts[i].duplicate()
		copy["_is_ans"] = (i == ans_idx)
		tagged.append(copy)
	tagged.shuffle()
	var new_ans: int = 0
	var clean_opts: Array[Dictionary] = []
	for i in range(tagged.size()):
		if bool(tagged[i]["_is_ans"]):
			new_ans = i
		tagged[i].erase("_is_ans")
		clean_opts.append(tagged[i])
	return {"options": clean_opts, "answer_idx": new_ans}


func generate_puzzle(kind: String, bonus: bool = false, avoid_keys: Dictionary = {}) -> Dictionary:
	for _try in range(6):
		var p: Dictionary = _gen_once(kind, bonus)
		if not avoid_keys.has(str(p.get("puzzle_key", ""))):
			return p
	return _gen_once(kind, bonus)


func _gen_once(kind: String, bonus: bool) -> Dictionary:
	match kind:
		"match_color":
			var ci: int = randi() % COLOR_ITEMS.size()
			var cobj: Dictionary = COLOR_ITEMS[ci]
			var ex_list: Array = cobj["examples"]
			var target_ex: Dictionary = ex_list[randi() % ex_list.size()]
			var raw_opts: Array[Dictionary] = [_opt(str(target_ex["icon"]), str(target_ex["label"]), 42)]
			for oi in _pick_other_indices(COLOR_ITEMS.size(), ci, 2):
				var other_c: Dictionary = COLOR_ITEMS[oi]
				var o_ex: Dictionary = other_c["examples"][randi() % other_c["examples"].size()]
				raw_opts.append(_opt(str(o_ex["icon"]), str(o_ex["label"]), 42))
			var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 0)
			var col_hex: Color = Color(str(cobj["hex"]))
			return {
				"puzzle_key": "mc_%s_%s" % [cobj["color_name"], target_ex["label"]],
				"kind": kind,
				"layout": "cards3",
				"question": "%s renginde olanı seç!" % cobj["color_name"],
				"speak_text": "%s renginde olanı seç!" % WordDB.to_tr_lower(str(cobj["color_name"])),
				"visual_prompt": "",
				"bridge_tokens": [str(cobj["dot"]), "=", ""],
				"bridge_colors": {0: col_hex, 2: col_hex},
				"missing_idx": 2,
				"answer_bridge_token": str(target_ex["icon"]),
				"answer_idx": sh["answer_idx"],
				"hint_text": "%s rengi bulmaya çalış!" % cobj["color_name"],
				"options": sh["options"],
				"bonus": bonus
			}

		"match_shape":
			var si: int = randi() % SHAPE_ITEMS.size()
			var s_obj: Dictionary = SHAPE_ITEMS[si]
			var raw_opts: Array[Dictionary] = [_opt(str(s_obj["icon"]), str(s_obj["label"]), 42)]
			for oi in _pick_other_indices(SHAPE_ITEMS.size(), si, 2):
				var o_s: Dictionary = SHAPE_ITEMS[oi]
				raw_opts.append(_opt(str(o_s["icon"]), str(o_s["label"]), 42))
			var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 0)
			var s_col: Color = Color(str(s_obj["hex"]))
			return {
				"puzzle_key": "ms_%s" % s_obj["label"],
				"kind": kind,
				"layout": "cards3",
				"question": "Aynı şekli eşleştir: %s" % s_obj["label"],
				"speak_text": "%s şeklinin aynısını bul!" % WordDB.to_tr_lower(str(s_obj["label"])),
				"visual_prompt": "",
				"bridge_tokens": [str(s_obj["icon"]), "=", ""],
				"bridge_colors": {0: s_col, 2: s_col},
				"missing_idx": 2,
				"answer_bridge_token": str(s_obj["icon"]),
				"answer_idx": sh["answer_idx"],
				"hint_text": "Köprüdeki şeklin aynısına dokun!",
				"options": sh["options"],
				"bonus": bonus
			}

		"match_object":
			var ti: int = randi() % OBJECT_ITEMS.size()
			var t_obj: Dictionary = OBJECT_ITEMS[ti]
			var raw_opts: Array[Dictionary] = [_opt(str(t_obj["icon"]), str(t_obj["label"]), 44)]
			for oi in _pick_other_indices(OBJECT_ITEMS.size(), ti, 2):
				var o: Dictionary = OBJECT_ITEMS[oi]
				raw_opts.append(_opt(str(o["icon"]), str(o["label"]), 44))
			var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 0)
			return {
				"puzzle_key": "mo_%s" % t_obj["label"],
				"kind": kind,
				"layout": "cards3",
				"question": "%s resminin aynısını bul!" % t_obj["label"],
				"speak_text": "%s resminin aynısını bul!" % WordDB.to_tr_lower(str(t_obj["label"])),
				"visual_prompt": "",
				"bridge_tokens": [str(t_obj["icon"]), "=", ""],
				"bridge_colors": {},
				"missing_idx": 2,
				"answer_bridge_token": str(t_obj["icon"]),
				"answer_idx": sh["answer_idx"],
				"hint_text": "Köprüdeki %s resmine çok dikkat et!" % t_obj["label"],
				"options": sh["options"],
				"bonus": bonus
			}

		"relation_food":
			return _gen_relation(RELATION_FOOD, kind, "rf", bonus)
		"relation_home":
			return _gen_relation(RELATION_HOME, kind, "rh", bonus)
		"relation_daily":
			return _gen_relation(RELATION_DAILY, kind, "rd", bonus)

		"odd_one":
			var gi: int = randi() % ODD_GROUPS.size()
			var grp: Dictionary = ODD_GROUPS[gi]
			var s0: Dictionary = grp["same"][0]
			var s1: Dictionary = grp["same"][1]
			var odd: Dictionary = grp["odd"]
			var raw_opts: Array[Dictionary] = [
				_opt(str(s0["icon"]), str(s0["label"]), 42),
				_opt(str(s1["icon"]), str(s1["label"]), 42),
				_opt(str(odd["icon"]), str(odd["label"]), 42)
			]
			var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 2)
			return {
				"puzzle_key": "odd_%d" % gi,
				"kind": kind,
				"layout": "cards3",
				"question": "Hangisi diğerlerinden FARKLI?",
				"speak_text": "Hangisi diğerlerinden farklı?",
				"visual_prompt": "",
				"bridge_tokens": [str(s0["icon"]), str(s1["icon"]), ""],
				"bridge_colors": {2: Color("#FFE066")},
				"missing_idx": 2,
				"answer_bridge_token": str(odd["icon"]),
				"answer_idx": sh["answer_idx"],
				"hint_text": str(grp["hint"]),
				"options": sh["options"],
				"bonus": bonus
			}

		"compare_more", "compare_less":
			var is_more: bool = (kind == "compare_more")
			var em: String = COUNT_EMOJIS[randi() % COUNT_EMOJIS.size()]
			var n1: int = randi_range(1, 4)
			var n2: int = randi_range(n1 + 2, mini(6, n1 + 3))
			if randf() > 0.5:
				var tmp: int = n1
				n1 = n2
				n2 = tmp
			var left_s: String = em.repeat(n1)
			var right_s: String = em.repeat(n2)
			var ans_idx: int = (0 if n1 > n2 else 1) if is_more else (0 if n1 < n2 else 1)
			var sym: String = ">" if n1 > n2 else "<"
			var q_txt: String = "Hangisi DAHA ÇOK?" if is_more else "Hangisi DAHA AZ?"
			var raw_opts: Array[Dictionary] = [
				_opt(left_s, "%d tane" % n1, 28, "#FFFDF5", "#F59F00"),
				_opt(right_s, "%d tane" % n2, 28, "#F0F9FF", "#339AF0")
			]
			return {
				"puzzle_key": "%s_%s_%d_%d" % [kind, em, n1, n2],
				"kind": kind,
				"layout": "compare2",
				"question": q_txt,
				"speak_text": q_txt,
				"visual_prompt": "",
				"bridge_tokens": [str(n1), "", str(n2)],
				"bridge_colors": {0: Color("#FFE066"), 2: Color("#74C0FC")},
				"missing_idx": 1,
				"answer_bridge_token": sym,
				"answer_idx": ans_idx,
				"hint_text": "Sayıları say: %d ve %d!" % [n1, n2],
				"options": raw_opts,
				"bonus": bonus
			}

		"compare_size":
			var pi: int = randi() % COMPARE_SIZE_PAIRS.size()
			var pair: Dictionary = COMPARE_SIZE_PAIRS[pi]
			var ask_big: bool = randf() > 0.45
			var big: Dictionary = pair["big"]
			var small: Dictionary = pair["small"]
			var left_is_big: bool = randf() > 0.5
			var opt_l: Dictionary = _opt(str(big["icon"]), str(big["label"]), 58) if left_is_big else _opt(str(small["icon"]), str(small["label"]), 28)
			var opt_r: Dictionary = _opt(str(small["icon"]), str(small["label"]), 28) if left_is_big else _opt(str(big["icon"]), str(big["label"]), 58)
			var ans_idx: int = (0 if left_is_big else 1) if ask_big else (1 if left_is_big else 0)
			var ans_obj: Dictionary = big if ask_big else small
			var q_txt: String = "Hangisi DAHA BÜYÜK?" if ask_big else "Hangisi DAHA KÜÇÜK?"
			return {
				"puzzle_key": "cs_%d_%s" % [pi, "b" if ask_big else "s"],
				"kind": kind,
				"layout": "compare2",
				"question": q_txt,
				"speak_text": q_txt,
				"visual_prompt": "",
				"bridge_tokens": [str(big["icon"]) if left_is_big else str(small["icon"]), "", str(small["icon"]) if left_is_big else str(big["icon"])],
				"bridge_colors": {},
				"missing_idx": 1,
				"answer_bridge_token": "✓",
				"answer_idx": ans_idx,
				"hint_text": "%s olanı seç!" % ("Büyük" if ask_big else "Küçük"),
				"options": [opt_l, opt_r],
				"bonus": bonus,
				"win_chip": str(ans_obj["label"])
			}

		"compare_attr":
			var ai: int = randi() % COMPARE_ATTR_PAIRS.size()
			var p: Dictionary = COMPARE_ATTR_PAIRS[ai]
			var a_d: Dictionary = p["a"]
			var b_d: Dictionary = p["b"]
			var ans_idx: int = int(p["ans"])
			var opts: Array[Dictionary] = [
				_opt(str(a_d["icon"]), str(a_d["label"]), 48),
				_opt(str(b_d["icon"]), str(b_d["label"]), 48)
			]
			return {
				"puzzle_key": "ca_%d" % ai,
				"kind": kind,
				"layout": "compare2",
				"question": str(p["q"]),
				"speak_text": str(p["q"]),
				"visual_prompt": "",
				"bridge_tokens": [str(a_d["icon"]), "", str(b_d["icon"])],
				"bridge_colors": {},
				"missing_idx": 1,
				"answer_bridge_token": "✓",
				"answer_idx": ans_idx,
				"hint_text": str(p["hint"]),
				"options": opts,
				"bonus": bonus
			}

		"pattern_ab", "pattern_mix":
			var p_idx: int = randi() % PATTERN_PAIRS.size()
			var pp: Dictionary = PATTERN_PAIRS[p_idx]
			var a_em: String = str(pp["a"])
			var b_em: String = str(pp["b"])
			var ca: Color = Color(str(pp["ca"]))
			var cb: Color = Color(str(pp["cb"]))
			var extra_idx: int = (p_idx + 1) % PATTERN_PAIRS.size()
			var extra_em: String = str(PATTERN_PAIRS[extra_idx]["a"])
			var extra_n: String = str(PATTERN_PAIRS[extra_idx]["an"])
			var b_tokens: Array[String]
			var b_cols: Dictionary
			var ans_em: String
			var ans_n: String
			if kind == "pattern_ab":
				# A, B, A, ? -> B
				b_tokens = [a_em, b_em, a_em, ""]
				b_cols = {0: ca, 1: cb, 2: ca, 3: cb}
				ans_em = b_em
				ans_n = str(pp["bn"])
			else:
				# A, A, B, A, ? -> A
				b_tokens = [a_em, a_em, b_em, a_em, ""]
				b_cols = {0: ca, 1: ca, 2: cb, 3: ca, 4: ca}
				ans_em = a_em
				ans_n = str(pp["an"])
			var other_em: String = a_em if ans_em == b_em else b_em
			var other_n: String = str(pp["an"]) if ans_em == b_em else str(pp["bn"])
			var raw_opts: Array[Dictionary] = [
				_opt(ans_em, ans_n, 42),
				_opt(other_em, other_n, 42),
				_opt(extra_em, extra_n, 42)
			]
			var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 0)
			return {
				"puzzle_key": "pat_%s_%d" % [kind, p_idx],
				"kind": kind,
				"layout": "cards3",
				"question": "Sırada hangisi gelmeli?",
				"speak_text": "Sırada hangi şekil gelmeli?",
				"visual_prompt": "",
				"bridge_tokens": b_tokens,
				"bridge_colors": b_cols,
				"missing_idx": b_tokens.size() - 1,
				"answer_bridge_token": ans_em,
				"answer_idx": sh["answer_idx"],
				"hint_text": "Sırayı sesli söyle, sıradaki kendiliğinden gelir!",
				"options": sh["options"],
				"bonus": bonus
			}

		_: # count_1_5 or count_5_9
			var lo: int = 1 if kind == "count_1_5" else 5
			var hi: int = 5 if kind == "count_1_5" else 9
			var n: int = randi_range(lo, hi)
			var em: String = COUNT_EMOJIS[randi() % COUNT_EMOJIS.size()]
			var line_txt: String = em.repeat(n)
			if n >= 6:
				var top_n: int = int(ceil(float(n) * 0.5))
				line_txt = em.repeat(top_n) + "\n" + em.repeat(n - top_n)
			var nums: Array[int] = [n]
			var candidates: Array[int] = [n - 1, n + 1, n - 2, n + 2]
			candidates.shuffle()
			for c in candidates:
				if nums.size() >= 3:
					break
				if c >= 1 and c <= 10 and not nums.has(c):
					nums.append(c)
			var raw_opts: Array[Dictionary] = []
			for val in nums:
				raw_opts.append(_opt(str(val), "%d tane" % val, 40))
			var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 0)
			return {
				"puzzle_key": "cnt_%s_%d" % [em, n],
				"kind": kind,
				"layout": "cards3",
				"question": "Kaç tane var? Sayalım!",
				"speak_text": "Burada kaç tane var? Birlikte sayalım!",
				"visual_prompt": line_txt,
				"bridge_tokens": [em, "=", ""],
				"bridge_colors": {0: Color("#FFE066")},
				"missing_idx": 2,
				"answer_bridge_token": str(n),
				"answer_idx": sh["answer_idx"],
				"hint_text": "Parmaklarınla tek tek say!",
				"options": sh["options"],
				"bonus": bonus
			}


func _gen_relation(pool: Array[Dictionary], kind: String, prefix: String, bonus: bool) -> Dictionary:
	var ri: int = randi() % pool.size()
	var item: Dictionary = pool[ri]
	var raw_opts: Array[Dictionary] = [_opt(str(item["right"]), str(item["r_name"]), 42)]
	for oi in _pick_other_indices(pool.size(), ri, 2):
		var other: Dictionary = pool[oi]
		raw_opts.append(_opt(str(other["right"]), str(other["r_name"]), 42))
	var sh: Dictionary = _shuffle_options_tracking_answer(raw_opts, 0)
	return {
		"puzzle_key": "%s_%d" % [prefix, ri],
		"kind": kind,
		"layout": "cards3",
		"question": str(item["q"]),
		"speak_text": str(item["q"]),
		"visual_prompt": "",
		"bridge_tokens": [str(item["left"]), "→", ""],
		"bridge_colors": {0: Color("#FFE066")},
		"missing_idx": 2,
		"answer_bridge_token": str(item["right"]),
		"answer_idx": sh["answer_idx"],
		"hint_text": "%s ile hangisi eşleşir?" % item["l_name"],
		"options": sh["options"],
		"bonus": bonus
	}
