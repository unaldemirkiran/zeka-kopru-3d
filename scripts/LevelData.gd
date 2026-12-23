extends Node

## Köprü Kur 3D — 1. Sınıftan 12. Sınıfa 12 Dünya, 60 Bölüm, 8 3D Karakter ve Günlük Görev

var SCHOOL_TIERS: Array[Dictionary] = [
	{"id": "ilkokul", "name": "İlkokul", "range": "1–4. Sınıf"},
	{"id": "ortaokul", "name": "Ortaokul", "range": "5–8. Sınıf"},
	{"id": "lise", "name": "Lise", "range": "9–12. Sınıf"}
]

var WORLDS: Array[Dictionary] = [
	# ==================== İLKOKUL (1–4. SINIF) ====================
	{
		"id": "orman", "grade": 1, "tier": "ilkokul",
		"name": "Yeşil Orman", "subtitle": "1. Sınıf", "badge": "2–3 Harf", "icon": "🌲",
		"theme": {
			"sky_top": Color("#4FC3F7"), "sky_horizon": Color("#D4F4FF"), "sun_color": Color("#FFE066"),
			"cliff_top": Color("#58B947"), "cliff_highlight": Color("#7CE063"),
			"cliff_body": Color("#8C6239"), "cliff_shadow": Color("#6B4626"),
			"water_color": Color("#1EA7E1"), "water_deep": Color("#0B7285"),
			"accent": Color("#2D9C5A"), "card_color": Color("#2FA866"), "card_dark": Color("#1E7B48"),
			"prop_type": "forest"
		},
		"levels": [
			{"id": 1, "title": "İlk Adım", "gaps": [2, 2, 2]},
			{"id": 2, "title": "Kısa Köprü", "gaps": [2, 2, 3]},
			{"id": 3, "title": "Kuş Yuvası", "gaps": [2, 3, {"len": 3, "bonus": true}]},
			{"id": 4, "title": "Orman Patikası", "gaps": [3, 3, 3]},
			{"id": 5, "title": "Ağaç Evi", "gaps": [2, 3, 3, {"len": 3, "locked": 1, "bonus": true}]}
		]
	},
	{
		"id": "nehir", "grade": 2, "tier": "ilkokul",
		"name": "Mavi Nehir", "subtitle": "2. Sınıf", "badge": "3–4 Harf", "icon": "🌊",
		"theme": {
			"sky_top": Color("#38A3F1"), "sky_horizon": Color("#DCF5FF"), "sun_color": Color("#FFD166"),
			"cliff_top": Color("#68C456"), "cliff_highlight": Color("#8EE078"),
			"cliff_body": Color("#9B7653"), "cliff_shadow": Color("#735339"),
			"water_color": Color("#00B4D8"), "water_deep": Color("#005F99"),
			"accent": Color("#0088CC"), "card_color": Color("#1E96CF"), "card_dark": Color("#126C99"),
			"prop_type": "river"
		},
		"levels": [
			{"id": 6, "title": "Dere Kenarı", "gaps": [3, 3, 4]},
			{"id": 7, "title": "Taş Köprü", "gaps": [3, 4, {"len": 4, "bonus": true}]},
			{"id": 8, "title": "Ördek Gölü", "gaps": [4, 4, 4]},
			{"id": 9, "title": "Şelale Yolu", "gaps": [3, 4, {"len": 4, "locked": 1}, 4]},
			{"id": 10, "title": "Nehir Adası", "gaps": [4, 3, 4, {"len": 4, "locked": 1, "bonus": true}]}
		]
	},
	{
		"id": "kumsal", "grade": 3, "tier": "ilkokul",
		"name": "Güneşli Kumsal", "subtitle": "3. Sınıf", "badge": "4–5 Harf", "icon": "🏝️",
		"theme": {
			"sky_top": Color("#FF9457"), "sky_horizon": Color("#FFF0C4"), "sun_color": Color("#FFD43B"),
			"cliff_top": Color("#F4D35E"), "cliff_highlight": Color("#FFF099"),
			"cliff_body": Color("#C98A4B"), "cliff_shadow": Color("#9B6530"),
			"water_color": Color("#2EC4B6"), "water_deep": Color("#0B7A75"),
			"accent": Color("#E67E22"), "card_color": Color("#F08C2B"), "card_dark": Color("#C06210"),
			"prop_type": "beach"
		},
		"levels": [
			{"id": 11, "title": "Palmiye Koyu", "gaps": [4, 4, 5]},
			{"id": 12, "title": "Deniz Kabuğu", "gaps": [4, 5, {"len": 5, "bonus": true}]},
			{"id": 13, "title": "Yunus Geçidi", "gaps": [5, 5, 5]},
			{"id": 14, "title": "Kum Kalesi", "gaps": [4, 5, {"len": 5, "locked": 1}, 5]},
			{"id": 15, "title": "Hazine Adası", "gaps": [5, 5, {"len": 5, "locked": 1}, {"len": 5, "bonus": true}]}
		]
	},
	{
		"id": "vadi", "grade": 4, "tier": "ilkokul",
		"name": "Çiçekli Vadi", "subtitle": "4. Sınıf", "badge": "4–6 Harf", "icon": "🌷",
		"theme": {
			"sky_top": Color("#64D2A3"), "sky_horizon": Color("#E9FCEB"), "sun_color": Color("#FFE066"),
			"cliff_top": Color("#70C95A"), "cliff_highlight": Color("#A3E68A"),
			"cliff_body": Color("#8B6E58"), "cliff_shadow": Color("#634C3B"),
			"water_color": Color("#48CAE4"), "water_deep": Color("#0096C7"),
			"accent": Color("#E85D75"), "card_color": Color("#E05A7A"), "card_dark": Color("#B03D58"),
			"prop_type": "meadow"
		},
		"levels": [
			{"id": 16, "title": "Lale Bahçesi", "gaps": [4, 5, 5]},
			{"id": 17, "title": "Papatya Yolu", "gaps": [5, 5, {"len": 6, "bonus": true}]},
			{"id": 18, "title": "Kelebek Vadisi", "gaps": [5, 6, 6]},
			{"id": 19, "title": "Arı Çayırı", "gaps": [4, 5, {"len": 6, "locked": 1}, 6]},
			{"id": 20, "title": "Gül Tepesi", "gaps": [5, 6, {"len": 6, "locked": 1, "bonus": true}, 6]}
		]
	},

	# ==================== ORTAOKUL (5–8. SINIF) ====================
	{
		"id": "bulut", "grade": 5, "tier": "ortaokul",
		"name": "Bulutlar Ülkesi", "subtitle": "5. Sınıf", "badge": "5–6 Harf", "icon": "☁️",
		"theme": {
			"sky_top": Color("#7963F2"), "sky_horizon": Color("#EAD9FF"), "sun_color": Color("#FFF3B0"),
			"cliff_top": Color("#98E8C7"), "cliff_highlight": Color("#D0F8E7"),
			"cliff_body": Color("#7D6FA3"), "cliff_shadow": Color("#5B4E80"),
			"water_color": Color("#DFC9FA"), "water_deep": Color("#B695F5"),
			"accent": Color("#7048E8"), "card_color": Color("#7F5EF2"), "card_dark": Color("#5838C4"),
			"prop_type": "clouds"
		},
		"levels": [
			{"id": 21, "title": "Gökkuşağı", "gaps": [5, 5, 6]},
			{"id": 22, "title": "Pamuk Bulut", "gaps": [5, 6, {"len": 6, "bonus": true}]},
			{"id": 23, "title": "Yıldız Yolu", "gaps": [6, 6, {"len": 6, "locked": 1}]},
			{"id": 24, "title": "Rüzgar Kulesi", "gaps": [5, 6, 6, {"len": 6, "locked": 1}]},
			{"id": 25, "title": "Bulut Şatosu", "gaps": [6, {"len": 6, "locked": 1}, 6, {"len": 6, "bonus": true}]}
		]
	},
	{
		"id": "col", "grade": 6, "tier": "ortaokul",
		"name": "Altın Çöl", "subtitle": "6. Sınıf", "badge": "5–7 Harf", "icon": "🏜️",
		"theme": {
			"sky_top": Color("#F59F00"), "sky_horizon": Color("#FFF3BF"), "sun_color": Color("#FFF099"),
			"cliff_top": Color("#E9C46A"), "cliff_highlight": Color("#FFE08A"),
			"cliff_body": Color("#BC6C25"), "cliff_shadow": Color("#8B4C18"),
			"water_color": Color("#F4A261"), "water_deep": Color("#C9783B"),
			"accent": Color("#D97706"), "card_color": Color("#D9822B"), "card_dark": Color("#A35B16"),
			"prop_type": "desert"
		},
		"levels": [
			{"id": 26, "title": "Kum Tepesi", "gaps": [5, 6, 7]},
			{"id": 27, "title": "Vaha Geçidi", "gaps": [6, 6, {"len": 7, "bonus": true}]},
			{"id": 28, "title": "Piramit Yolu", "gaps": [6, 7, {"len": 7, "locked": 1}]},
			{"id": 29, "title": "Kervan Yolu", "gaps": [5, 6, 7, {"len": 7, "locked": 1}]},
			{"id": 30, "title": "Firavun Hazinesi", "gaps": [6, 7, {"len": 7, "locked": 1, "bonus": true}, 7]}
		]
	},
	{
		"id": "buzul", "grade": 7, "tier": "ortaokul",
		"name": "Buzul Dağları", "subtitle": "7. Sınıf", "badge": "6–7 Harf", "icon": "❄️",
		"theme": {
			"sky_top": Color("#4DABF7"), "sky_horizon": Color("#E7F5FF"), "sun_color": Color("#FFFFFF"),
			"cliff_top": Color("#F1F8FF"), "cliff_highlight": Color("#FFFFFF"),
			"cliff_body": Color("#74A2C2"), "cliff_shadow": Color("#4C7999"),
			"water_color": Color("#228BE6"), "water_deep": Color("#1864AB"),
			"accent": Color("#1971C2"), "card_color": Color("#339AF0"), "card_dark": Color("#1C7ED6"),
			"prop_type": "snow"
		},
		"levels": [
			{"id": 31, "title": "Kar Vadisi", "gaps": [6, 6, 7]},
			{"id": 32, "title": "Buz Köprüsü", "gaps": [6, 7, {"len": 7, "bonus": true}]},
			{"id": 33, "title": "Kardan Adam", "gaps": [7, 7, {"len": 7, "locked": 1}]},
			{"id": 34, "title": "Kutup Işığı", "gaps": [6, 7, {"len": 7, "locked": 1}, 7]},
			{"id": 35, "title": "Zirve Kampı", "gaps": [7, {"len": 7, "locked": 1}, 7, {"len": 7, "locked": 2, "bonus": true}]}
		]
	},
	{
		"id": "volkan", "grade": 8, "tier": "ortaokul",
		"name": "Yanardağ Geçidi", "subtitle": "8. Sınıf • LGS", "badge": "6–8 Harf", "icon": "🌋",
		"theme": {
			"sky_top": Color("#6B2D3E"), "sky_horizon": Color("#FF9E70"), "sun_color": Color("#FFD166"),
			"cliff_top": Color("#5C5258"), "cliff_highlight": Color("#8A7B84"),
			"cliff_body": Color("#3A3238"), "cliff_shadow": Color("#251F24"),
			"water_color": Color("#FF6B35"), "water_deep": Color("#B83214"),
			"accent": Color("#E8590C"), "card_color": Color("#D9480F"), "card_dark": Color("#A03208"),
			"prop_type": "volcano"
		},
		"levels": [
			{"id": 36, "title": "Köz Patikası", "gaps": [6, 7, 7]},
			{"id": 37, "title": "Lav Nehri", "gaps": [6, 7, {"len": 8, "bonus": true}]},
			{"id": 38, "title": "Bazalt Duvarı", "gaps": [7, 8, {"len": 8, "locked": 1}]},
			{"id": 39, "title": "Krater Kenarı", "gaps": [6, 7, {"len": 8, "locked": 1}, 8]},
			{"id": 40, "title": "Ateş Zirvesi", "gaps": [7, 8, {"len": 8, "locked": 1, "bonus": true}, {"len": 8, "locked": 2, "bonus": true}]}
		]
	},

	# ==================== LİSE (9–12. SINIF) ====================
	{
		"id": "kristal", "grade": 9, "tier": "lise",
		"name": "Kristal Kanyon", "subtitle": "9. Sınıf", "badge": "6–8 Harf", "icon": "💎",
		"theme": {
			"sky_top": Color("#2B6CB0"), "sky_horizon": Color("#C3F0FA"), "sun_color": Color("#A5F3FC"),
			"cliff_top": Color("#63E6BE"), "cliff_highlight": Color("#B2F2BB"),
			"cliff_body": Color("#3B5BDB"), "cliff_shadow": Color("#273FA3"),
			"water_color": Color("#15AABF"), "water_deep": Color("#0B7285"),
			"accent": Color("#0CA678"), "card_color": Color("#0CA678"), "card_dark": Color("#087F5B"),
			"prop_type": "crystal"
		},
		"levels": [
			{"id": 41, "title": "Zümrüt Giriş", "gaps": [6, 7, 8]},
			{"id": 42, "title": "Safir Kemer", "gaps": [7, 7, {"len": 8, "bonus": true}]},
			{"id": 43, "title": "Elmas Sırtı", "gaps": [7, 8, {"len": 8, "locked": 1}]},
			{"id": 44, "title": "Işık Mağarası", "gaps": [6, 8, {"len": 8, "locked": 1}, 8]},
			{"id": 45, "title": "Kristal Kalp", "gaps": [7, {"len": 8, "locked": 1}, 8, {"len": 8, "locked": 2, "bonus": true}]}
		]
	},
	{
		"id": "kale", "grade": 10, "tier": "lise",
		"name": "Antik Kale", "subtitle": "10. Sınıf", "badge": "7–8 Harf", "icon": "🏰",
		"theme": {
			"sky_top": Color("#495057"), "sky_horizon": Color("#FFE8CC"), "sun_color": Color("#FFD43B"),
			"cliff_top": Color("#99B87A"), "cliff_highlight": Color("#C0D8A3"),
			"cliff_body": Color("#6C757D"), "cliff_shadow": Color("#495057"),
			"water_color": Color("#4DABF7"), "water_deep": Color("#1C7ED6"),
			"accent": Color("#B07D4F"), "card_color": Color("#796654"), "card_dark": Color("#544538"),
			"prop_type": "castle"
		},
		"levels": [
			{"id": 46, "title": "Taş Surlar", "gaps": [7, 7, 8]},
			{"id": 47, "title": "Kule Yolu", "gaps": [7, 8, {"len": 8, "bonus": true}]},
			{"id": 48, "title": "Avlu Kapısı", "gaps": [8, 8, {"len": 8, "locked": 1}]},
			{"id": 49, "title": "Şövalye Köprüsü", "gaps": [7, 8, {"len": 8, "locked": 1}, 8]},
			{"id": 50, "title": "Kale Tacı", "gaps": [8, {"len": 8, "locked": 1}, 8, {"len": 8, "locked": 2, "bonus": true}]}
		]
	},
	{
		"id": "uzay", "grade": 11, "tier": "lise",
		"name": "Yıldızlar Uzayı", "subtitle": "11. Sınıf", "badge": "7–9 Harf", "icon": "🚀",
		"theme": {
			"sky_top": Color("#0B1026"), "sky_horizon": Color("#2E3192"), "sun_color": Color("#FFE066"),
			"cliff_top": Color("#B197FC"), "cliff_highlight": Color("#E5DBFF"),
			"cliff_body": Color("#4C3F7D"), "cliff_shadow": Color("#2E2552"),
			"water_color": Color("#1A1F4A"), "water_deep": Color("#090C24"),
			"accent": Color("#5F3DC4"), "card_color": Color("#3B3B98"), "card_dark": Color("#25256E"),
			"prop_type": "space"
		},
		"levels": [
			{"id": 51, "title": "Ay Yörüngesi", "gaps": [7, 8, 8]},
			{"id": 52, "title": "Mars Üssü", "gaps": [7, 8, {"len": 9, "bonus": true}]},
			{"id": 53, "title": "Satürn Halkası", "gaps": [8, 8, {"len": 9, "locked": 1}]},
			{"id": 54, "title": "Kuyruklu Yıldız", "gaps": [7, 8, {"len": 9, "locked": 1}, 9]},
			{"id": 55, "title": "Galaksi Kapısı", "gaps": [8, 9, {"len": 9, "locked": 1, "bonus": true}, {"len": 9, "locked": 2, "bonus": true}]}
		]
	},
	{
		"id": "sampiyon", "grade": 12, "tier": "lise",
		"name": "Şampiyonlar Şatosu", "subtitle": "12. Sınıf • YKS", "badge": "7–9 Harf", "icon": "👑",
		"theme": {
			"sky_top": Color("#7048E8"), "sky_horizon": Color("#FFF3BF"), "sun_color": Color("#FFE066"),
			"cliff_top": Color("#FFD43B"), "cliff_highlight": Color("#FFF3B0"),
			"cliff_body": Color("#9C6644"), "cliff_shadow": Color("#6F4518"),
			"water_color": Color("#4DABF7"), "water_deep": Color("#1864AB"),
			"accent": Color("#F59F00"), "card_color": Color("#D99B00"), "card_dark": Color("#9F6E00"),
			"prop_type": "champion"
		},
		"levels": [
			{"id": 56, "title": "Altın Kemer", "gaps": [7, 8, 9]},
			{"id": 57, "title": "Bilge Yolu", "gaps": [8, 8, {"len": 9, "locked": 1, "bonus": true}]},
			{"id": 58, "title": "Ustalık Köprüsü", "gaps": [8, 9, {"len": 9, "locked": 1}]},
			{"id": 59, "title": "Final Sınavı", "gaps": [7, {"len": 8, "locked": 1}, {"len": 9, "locked": 1}, {"len": 9, "locked": 2, "bonus": true}]},
			{"id": 60, "title": "Büyük Mezuniyet", "gaps": [8, {"len": 9, "locked": 1}, {"len": 9, "locked": 2, "bonus": true}, {"len": 9, "locked": 2, "bonus": true}]}
		]
	}
]

var CHARACTERS: Array[Dictionary] = [
	{"id": "fox", "name": "Tilki Pati", "emoji": "🦊", "stars_required": 0, "desc": "Macerayı çok seven sevimli tilki!"},
	{"id": "panda", "name": "Panda Pofuduk", "emoji": "🐼", "stars_required": 6, "desc": "Yumuşacık, neşeli bambu dostu!"},
	{"id": "bunny", "name": "Tavşan Zıpzıp", "emoji": "🐰", "stars_required": 15, "desc": "Köprülerden zıp zıp atlayan tavşan!"},
	{"id": "owl", "name": "Baykuş Bilge", "emoji": "🦉", "stars_required": 25, "desc": "Kelimelerin ustası akıllı baykuş!"},
	{"id": "penguin", "name": "Penguen Buzul", "emoji": "🐧", "stars_required": 40, "desc": "Buzul dağlarından neşeli gezgin!"},
	{"id": "cat", "name": "Kedi Pamuk", "emoji": "🐱", "stars_required": 60, "desc": "Mırıl mırıl meraklı kelime dostu!"},
	{"id": "robot", "name": "Robot Zeka", "emoji": "🤖", "stars_required": 90, "desc": "Uzay çağının akıllı kahramanı!"},
	{"id": "dragon", "name": "Ejderha Alev", "emoji": "🐉", "stars_required": 125, "desc": "Şampiyonlar şatosunun efsanesi!"}
]


func parse_gap_spec(entry: Variant) -> Dictionary:
	if typeof(entry) == TYPE_DICTIONARY:
		return {
			"len": int(entry.get("len", 3)),
			"locked": int(entry.get("locked", 0)),
			"bonus": bool(entry.get("bonus", false))
		}
	return {"len": int(entry), "locked": 0, "bonus": false}


func get_worlds_for_tier(tier_id: String) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	for w in WORLDS:
		if str(w.get("tier", "ilkokul")) == tier_id:
			res.append(w)
	return res


func get_level_by_id(level_id: int) -> Dictionary:
	for world in WORLDS:
		for level in world["levels"]:
			if int(level["id"]) == level_id:
				return {"world": world, "level": level}
	return {"world": WORLDS[0], "level": WORLDS[0]["levels"][0]}


func get_next_level_id(level_id: int) -> int:
	var all_levels: Array[Dictionary] = []
	for world in WORLDS:
		for level in world["levels"]:
			all_levels.append(level)
	for i in range(all_levels.size()):
		if int(all_levels[i]["id"]) == level_id and i < all_levels.size() - 1:
			return int(all_levels[i + 1]["id"])
	return -1


func get_character(char_id: String) -> Dictionary:
	for ch in CHARACTERS:
		if ch["id"] == char_id:
			return ch
	return CHARACTERS[0]


func get_endless_gap_spec(streak: int) -> Dictionary:
	var ln: int = 2
	var locked: int = 0
	var bonus: bool = (streak > 0 and streak % 3 == 0)
	if streak < 2:
		ln = 2
	elif streak < 4:
		ln = 3
	elif streak < 7:
		ln = 4 if randf() > 0.35 else 3
	elif streak < 10:
		ln = 5 if randf() > 0.4 else 4
	elif streak < 14:
		ln = [5, 6, 6][randi() % 3]
	elif streak < 18:
		ln = [6, 7, 7][randi() % 3]
		locked = 1 if bonus else 0
	elif streak < 24:
		ln = [7, 8, 8][randi() % 3]
		locked = 1
	else:
		ln = [7, 8, 9, 9][randi() % 4]
		locked = 2 if ln == 9 else 1
	return {"len": ln, "locked": locked, "bonus": bonus}


func get_daily_challenge_level() -> Dictionary:
	var date_str: String = Time.get_date_string_from_system()
	var seed_val: int = date_str.hash()
	var world_idx: int = absi(seed_val) % WORLDS.size()
	var world: Dictionary = WORLDS[world_idx]
	var g1: int = 4 + (absi(seed_val >> 2) % 3) # 4..6
	var g2: int = 5 + (absi(seed_val >> 4) % 3) # 5..7
	var g3: int = 6 + (absi(seed_val >> 6) % 4) # 6..9
	return {
		"world": world,
		"level": {
			"id": -1,
			"title": "Günlük Görev (%s)" % date_str,
			"gaps": [
				g1,
				{"len": g2, "locked": 1, "bonus": true},
				{"len": g3, "locked": 1 if g3 < 9 else 2, "bonus": true}
			]
		}
	}
