extends Node

## ZekaKöprü 3D — Yerel Kayıt Sistemi (Çoklu Profil, Yıldız, Altın, Mağaza, Rozetler, Gerçek Günlük Seri & Beceri Analizi)

const LEGACY_SAVE_PATH: String = "user://kopru_kur_3d_save.json"
const PROFILES_META_PATH: String = "user://kopru_kur_3d_profiles.json"

const PROFILE_AVATARS: Array[String] = ["🦊", "🐼", "🐰", "🦉", "🐧", "🐱", "🤖", "🐉", "🦁", "🦄", "🚀", "🌟"]

const HOBBY_OPTIONS: Array[Dictionary] = [
	{"id": "uzay", "icon": "🚀", "name": "Uzay & Bilim", "weights": {"logic": 2, "math": 2}, "char": "robot"},
	{"id": "hayvanlar", "icon": "🐾", "name": "Hayvanlar & Doğa", "weights": {"preschool": 2, "word": 1, "logic": 1}, "char": "fox"},
	{"id": "sanat", "icon": "🎨", "name": "Resim & Renkler", "weights": {"preschool": 2, "logic": 1, "word": 1}, "char": "bunny"},
	{"id": "oyun", "icon": "🧩", "name": "Bulmaca & Strateji", "weights": {"logic": 3, "math": 1}, "char": "owl"},
	{"id": "kitap", "icon": "📚", "name": "Hikâye & Kitap", "weights": {"word": 3}, "char": "cat"},
	{"id": "spor", "icon": "⚡", "name": "Spor & Hız", "weights": {"math": 2, "logic": 1}, "char": "dragon"}
]

const TALENT_OPTIONS: Array[Dictionary] = [
	{"id": "spatial", "icon": "🧊", "name": "3D Küp & Şekiller", "subject": "logic", "desc": "Görsel & 3D mekânsal zeka"},
	{"id": "logic", "icon": "🧠", "name": "Mantık & Şifre", "subject": "logic", "desc": "Sudoku, örüntü & akıl yürütme"},
	{"id": "math", "icon": "🔢", "name": "Sayılar & Hesap", "subject": "math", "desc": "4 işlem & hızlı matematik"},
	{"id": "word", "icon": "📝", "name": "Kelime & Bilmece", "subject": "word", "desc": "Harf köprüsü & kelime hazinesi"},
	{"id": "match", "icon": "🎈", "name": "Eşleştirme & Renk", "subject": "preschool", "desc": "Şekil, hayvan & sayı eşleme"}
]

const SKILL_META: Array[Dictionary] = [
	{"id": "seq", "name": "Sayı Dizileri", "icon": "📈", "subject": "logic", "kinds": ["seq_easy", "seq_mid", "seq_fib_sq", "seq_step2"]},
	{"id": "matrix", "name": "Matris & Sudoku", "icon": "🔲", "subject": "logic", "kinds": ["matrix_2x2", "matrix_3x3_latin", "matrix_num_sum", "sudoku_4x4"]},
	{"id": "scale", "name": "Terazi & Denklem", "icon": "⚖️", "subject": "logic", "kinds": ["scale_easy", "scale_mid", "scale_hard", "scale_yks"]},
	{"id": "crypto", "name": "Şifre & Analoji", "icon": "🔐", "subject": "logic", "kinds": ["code_easy", "code_func", "analogy_easy", "analogy_mid"]},
	{"id": "riddle", "name": "Mantık & Çıkarım", "icon": "🧠", "subject": "logic", "kinds": ["riddle_ilkokul", "riddle_ortaokul", "riddle_lise", "op_puzzle"]},
	{"id": "spatial3d", "name": "3D Küp & BİLSEM", "icon": "🧊", "subject": "logic", "kinds": ["cubes_count_easy", "cubes_count_mid", "cubes_missing", "cubes_top_view"]},
	{"id": "math", "name": "4 İşlem Matematik", "icon": "🔢", "subject": "math", "kinds": ["g2_mix", "g3_mul_tbl", "g4_mix4", "g5_order_intro"]},
	{"id": "word", "name": "Türkçe Kelime", "icon": "📝", "subject": "word", "kinds": []},
	{"id": "preschool", "name": "Okul Öncesi", "icon": "🧸", "subject": "preschool", "kinds": ["match_color", "relation_food", "compare_more", "pattern_ab"]}
]

# Multi-Profile Registry
var profiles: Array[Dictionary] = []
var active_profile_id: String = "p1"
var onboarding_completed: bool = false
var _save_dirty: bool = false
var _profiles_need_save: bool = false

# Core Progress State
var stars_by_level: Dictionary = {}
var discovered_words: Array[String] = []
var best_endless: int = 0
var best_endless_math: int = 0
var best_endless_preschool: int = 0
var best_endless_logic: int = 0
var best_blitz_logic: int = 0
var best_blitz_math: int = 0
var best_blitz_word: int = 0
var total_score: int = 0
var coins: int = 0
var trophies: int = 0
var study_seconds: float = 0.0
var daily_activities_date: String = ""
var daily_activities_count: int = 0
var daily_gift_claimed_date: String = ""
var last_iq_score: int = 0
var last_iq_label: String = ""
var arena_wins: int = 0
var arena_draws: int = 0
var arena_losses: int = 0
var best_combo: int = 0
var math_solved_count: int = 0
var preschool_solved_count: int = 0
var logic_solved_count: int = 0
var spatial_solved_count: int = 0
var flawless_levels_count: int = 0

# Preferences
var selected_char: String = "fox"
var unlocked_chars: Array[String] = ["fox"]
var selected_tier: String = "ilkokul"
var selected_subject: String = "logic"  # "logic" | "math" | "word" | "preschool"
var math_mode: String = "keypad"         # "keypad" | "choices"
var mode: String = "free"                # "free" | "tiles"
var kb_layout: String = "abc"            # "abc" | "q"
var lowercase_mode: bool = false
var sound_enabled: bool = true
var voice_enabled: bool = true
var bgm_enabled: bool = true
var haptics_enabled: bool = true

# Daily & Streak State
var daily_completed_date: String = ""
var daily_math_completed_date: String = ""
var daily_logic_completed_date: String = ""
var last_streak_date: String = ""
var daily_streak: int = 0
var streak_freezes: int = 0
var mistake_shields: int = 0
var last_streak_saved_by_freeze: bool = false

# Shop & Cosmetics
var owned_accessories: Array[String] = ["none"]
var owned_bridges: Array[String] = ["wood"]
var owned_trails: Array[String] = ["classic"]
var equipped_accessory: String = "none"
var equipped_bridge: String = "wood"
var equipped_trail: String = "classic"

# Achievements & Skill Analytics
var unlocked_achievements: Array[String] = []
var skill_stats: Dictionary = {}


func _ready() -> void:
	_load_profiles_meta()
	load_data()


# ==================== MULTI-PROFILE SYSTEM ====================
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _save_dirty:
			save_data()


func _legacy_save_has_progress() -> bool:
	if not FileAccess.file_exists(LEGACY_SAVE_PATH):
		return false
	var f := FileAccess.open(LEGACY_SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var st: Variant = parsed.get("stars_by_level", {})
	var has_stars: bool = (typeof(st) == TYPE_DICTIONARY and not (st as Dictionary).is_empty())
	var has_score: bool = int(parsed.get("total_score", 0)) > 0
	var has_coins: bool = int(parsed.get("coins", 0)) > 0
	return has_stars or has_score or has_coins


func _generate_uuid_v4() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var b: PackedByteArray = []
	b.resize(16)
	for i in range(16):
		b[i] = rng.randi_range(0, 255)
	b[6] = (b[6] & 0x0F) | 0x40
	b[8] = (b[8] & 0x3F) | 0x80
	var h: String = b.hex_encode()
	return "%s-%s-%s-%s-%s" % [h.substr(0, 8), h.substr(8, 4), h.substr(12, 4), h.substr(16, 4), h.substr(20, 12)]


func _generate_secret_hex() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var b: PackedByteArray = []
	b.resize(16)
	for i in range(16):
		b[i] = rng.randi_range(0, 255)
	return b.hex_encode()


func _normalize_profile_dict(item: Dictionary) -> Dictionary:
	var hobbies_arr: Array[String] = []
	var raw_h: Variant = item.get("hobbies", [])
	if typeof(raw_h) == TYPE_ARRAY:
		for h in raw_h:
			var hs: String = str(h)
			if hs != "" and not hobbies_arr.has(hs):
				hobbies_arr.append(hs)
	var talents_arr: Array[String] = []
	var raw_t: Variant = item.get("talents", [])
	if typeof(raw_t) == TYPE_ARRAY:
		for t in raw_t:
			var ts: String = str(t)
			if ts != "" and not talents_arr.has(ts):
				talents_arr.append(ts)
	var ord_arr: Array[String] = []
	var raw_o: Variant = item.get("ordered_subjects", [])
	if typeof(raw_o) == TYPE_ARRAY:
		for o in raw_o:
			var os: String = str(o)
			if os != "" and not ord_arr.has(os):
				ord_arr.append(os)
	var net_id: String = str(item.get("net_id", "")).strip_edges()
	var net_secret: String = str(item.get("net_secret", "")).strip_edges()
	if net_id.length() < 32 or net_id.find("-") == -1:
		net_id = _generate_uuid_v4()
		_profiles_need_save = true
	if net_secret.length() < 16:
		net_secret = _generate_secret_hex()
		_profiles_need_save = true
	return {
		"id": str(item.get("id", "p1")),
		"name": str(item.get("name", "Kaşif")),
		"avatar": str(item.get("avatar", "🦊")),
		"tier": str(item.get("tier", "ilkokul")),
		"starter_char": str(item.get("starter_char", "fox")),
		"hobbies": hobbies_arr,
		"talents": talents_arr,
		"preferred_subject": str(item.get("preferred_subject", "")),
		"ordered_subjects": ord_arr,
		"persona_title": str(item.get("persona_title", "")),
		"net_id": net_id,
		"net_secret": net_secret
	}


func _load_profiles_meta() -> void:
	profiles.clear()
	var has_explicit_onboarding: bool = false
	if FileAccess.file_exists(PROFILES_META_PATH):
		var f := FileAccess.open(PROFILES_META_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				active_profile_id = str(parsed.get("active_profile_id", "p1"))
				if (parsed as Dictionary).has("onboarding_completed"):
					onboarding_completed = bool(parsed.get("onboarding_completed", false))
					has_explicit_onboarding = true
				var raw_p: Variant = parsed.get("profiles", [])
				if typeof(raw_p) == TYPE_ARRAY:
					for item in raw_p:
						if typeof(item) == TYPE_DICTIONARY and str(item.get("id", "")) != "":
							profiles.append(_normalize_profile_dict(item))
	if not has_explicit_onboarding:
		onboarding_completed = _legacy_save_has_progress()
	if profiles.is_empty():
		profiles.append(_normalize_profile_dict({"id": "p1", "name": "Kaşif 1", "avatar": "🦊", "tier": "ilkokul"}))
		active_profile_id = "p1"
		_save_profiles_meta()
	elif not has_explicit_onboarding and onboarding_completed:
		_save_profiles_meta()
	var found_active: bool = false
	for p in profiles:
		if str(p["id"]) == active_profile_id:
			found_active = true
			break
	if not found_active:
		active_profile_id = str(profiles[0]["id"])
		_profiles_need_save = true
	if _profiles_need_save:
		_profiles_need_save = false
		_save_profiles_meta()


func _save_profiles_meta() -> void:
	var f := FileAccess.open(PROFILES_META_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"active_profile_id": active_profile_id,
		"onboarding_completed": onboarding_completed,
		"profiles": profiles
	}))
	f.close()


func compute_recommendations(tier: String, hobbies: Array, talents: Array) -> Dictionary:
	var scores: Dictionary = {"logic": 0, "math": 0, "word": 0, "preschool": 0}
	var first_hobby_icon: String = "🌟"
	var first_hobby_word: String = "Zeka"
	var hobby_name_map: Dictionary = {
		"uzay": "Uzay",
		"hayvanlar": "Doğa",
		"sanat": "Sanat",
		"oyun": "Strateji",
		"kitap": "Hikâye",
		"spor": "Hız"
	}
	var first_h_set: bool = false
	for hid in hobbies:
		var hs: String = str(hid)
		for ho in HOBBY_OPTIONS:
			if str(ho["id"]) == hs:
				if not first_h_set:
					first_hobby_icon = str(ho["icon"])
					first_hobby_word = str(hobby_name_map.get(hs, "Zeka"))
					first_h_set = true
				var ws: Dictionary = ho["weights"]
				for wk in ws.keys():
					scores[wk] = int(scores.get(wk, 0)) + int(ws[wk])
				break

	var talent_title_map: Dictionary = {
		"spatial": "3D Küp Kaşifi",
		"logic": "Mantık Dehası",
		"math": "Sayı Ustası",
		"word": "Kelime Bilgesi",
		"match": "Renk & Şekil Dostu"
	}
	var first_talent_title: String = "Köprü Kaşifi"
	var first_t_set: bool = false
	for tid in talents:
		var ts: String = str(tid)
		for to in TALENT_OPTIONS:
			if str(to["id"]) == ts:
				if not first_t_set:
					first_talent_title = str(talent_title_map.get(ts, "Köprü Kaşifi"))
					first_t_set = true
				var s_id: String = str(to["subject"])
				scores[s_id] = int(scores.get(s_id, 0)) + 5
				break

	if tier == "okul_oncesi":
		scores["preschool"] = int(scores["preschool"]) + 10
	elif not (talents.size() == 1 and str(talents[0]) == "match"):
		scores["preschool"] = int(scores["preschool"]) - 3

	var ordered: Array[String] = ["logic", "math", "word", "preschool"]
	if tier == "okul_oncesi":
		ordered = ["preschool", "logic", "math", "word"]
	ordered.sort_custom(func(a: String, b: String) -> bool:
		return int(scores[a]) > int(scores[b])
	)
	var pref: String = ordered[0]
	var persona: String = "%s %s & %s" % [first_hobby_icon, first_hobby_word, first_talent_title]
	return {
		"preferred_subject": pref,
		"ordered_subjects": ordered,
		"persona_title": persona
	}


func apply_onboarding_profile(p_name: String, avatar: String, char_id: String, tier: String, hobbies: Array, talents: Array, as_new_profile: bool = false) -> Dictionary:
	var clean_name: String = p_name.strip_edges()
	if clean_name == "":
		clean_name = "Kaşif" if not as_new_profile else ("Kaşif %d" % (profiles.size() + 1))
	clean_name = clean_name.substr(0, 16)
	var clean_avatar: String = avatar if avatar != "" else "🦊"
	var clean_char: String = char_id if char_id != "" else "fox"
	var clean_tier: String = tier if tier in ["okul_oncesi", "ilkokul", "ortaokul", "lise"] else "ilkokul"

	var h_arr: Array[String] = []
	for h in hobbies:
		var hs: String = str(h)
		if hs != "" and not h_arr.has(hs):
			h_arr.append(hs)
	var t_arr: Array[String] = []
	for t in talents:
		var ts: String = str(t)
		if ts != "" and not t_arr.has(ts):
			t_arr.append(ts)

	var rec: Dictionary = compute_recommendations(clean_tier, h_arr, t_arr)

	if as_new_profile and profiles.size() < 4:
		var new_id: String = "p%d" % (int(Time.get_unix_time_from_system()) % 100000 + profiles.size() + 2)
		profiles.append(_normalize_profile_dict({
			"id": new_id,
			"name": clean_name,
			"avatar": clean_avatar,
			"tier": clean_tier,
			"starter_char": clean_char,
			"hobbies": h_arr,
			"talents": t_arr,
			"preferred_subject": rec["preferred_subject"],
			"ordered_subjects": rec["ordered_subjects"],
			"persona_title": rec["persona_title"]
		}))
		_save_profiles_meta()
		switch_profile(new_id)
	else:
		var updated_found: bool = false
		for i in range(profiles.size()):
			if str(profiles[i]["id"]) == active_profile_id:
				profiles[i] = _normalize_profile_dict({
					"id": active_profile_id,
					"name": clean_name,
					"avatar": clean_avatar,
					"tier": clean_tier,
					"starter_char": clean_char,
					"hobbies": h_arr,
					"talents": t_arr,
					"preferred_subject": rec["preferred_subject"],
					"ordered_subjects": rec["ordered_subjects"],
					"persona_title": rec["persona_title"]
				})
				updated_found = true
				break
		if not updated_found:
			profiles.append(_normalize_profile_dict({
				"id": active_profile_id,
				"name": clean_name,
				"avatar": clean_avatar,
				"tier": clean_tier,
				"starter_char": clean_char,
				"hobbies": h_arr,
				"talents": t_arr,
				"preferred_subject": rec["preferred_subject"],
				"ordered_subjects": rec["ordered_subjects"],
				"persona_title": rec["persona_title"]
			}))

	if not unlocked_chars.has(clean_char):
		unlocked_chars.append(clean_char)
	selected_char = clean_char
	selected_subject = str(rec["preferred_subject"])
	selected_tier = "ilkokul" if clean_tier == "okul_oncesi" else clean_tier
	math_mode = "choices" if (clean_tier in ["okul_oncesi", "ilkokul"] or h_arr.has("sanat")) else "keypad"
	mode = "tiles" if (clean_tier in ["okul_oncesi", "ilkokul"] or h_arr.has("oyun")) else "free"
	if coins == 0 and get_total_stars() == 0:
		coins = 50
	onboarding_completed = true
	_save_profiles_meta()
	save_data()
	return get_active_profile()


func is_character_unlocked(char_id: String, stars_req: int) -> bool:
	return get_total_stars() >= stars_req or unlocked_chars.has(char_id)


func get_active_profile() -> Dictionary:
	for p in profiles:
		if str(p["id"]) == active_profile_id:
			return p
	return profiles[0] if not profiles.is_empty() else {"id": "p1", "name": "Kaşif 1", "avatar": "🦊", "tier": "ilkokul"}


func _get_save_path_for(pid: String) -> String:
	if pid == "p1":
		return LEGACY_SAVE_PATH
	return "user://kopru_kur_3d_save_%s.json" % pid


func switch_profile(pid: String) -> void:
	if pid == active_profile_id:
		return
	var exists: bool = false
	for p in profiles:
		if str(p["id"]) == pid:
			exists = true
			break
	if not exists:
		return
	save_data()
	active_profile_id = pid
	_save_profiles_meta()
	_reset_in_memory_state()
	load_data()


func create_profile(p_name: String, avatar: String, tier: String = "ilkokul") -> String:
	if profiles.size() >= 4:
		return ""
	var clean_name: String = p_name.strip_edges()
	if clean_name == "":
		clean_name = "Kaşif %d" % (profiles.size() + 1)
	var new_id: String = "p%d" % (int(Time.get_unix_time_from_system()) % 100000 + profiles.size() + 2)
	profiles.append({
		"id": new_id,
		"name": clean_name.substr(0, 16),
		"avatar": avatar if avatar != "" else "🐼",
		"tier": tier
	})
	_save_profiles_meta()
	switch_profile(new_id)
	if tier == "okul_oncesi":
		selected_subject = "preschool"
		selected_tier = "ilkokul"
	else:
		selected_tier = tier
		selected_subject = "logic"
	save_data()
	return new_id


func rename_active_profile(new_name: String, new_avatar: String = "") -> void:
	var clean: String = new_name.strip_edges()
	for p in profiles:
		if str(p["id"]) == active_profile_id:
			if clean != "":
				p["name"] = clean.substr(0, 16)
			if new_avatar != "":
				p["avatar"] = new_avatar
			break
	_save_profiles_meta()


func _reset_in_memory_state() -> void:
	stars_by_level = {}
	discovered_words.clear()
	best_endless = 0
	best_endless_math = 0
	best_endless_preschool = 0
	best_endless_logic = 0
	best_blitz_logic = 0
	best_blitz_math = 0
	best_blitz_word = 0
	total_score = 0
	coins = 0
	trophies = 0
	study_seconds = 0.0
	daily_activities_date = ""
	daily_activities_count = 0
	daily_gift_claimed_date = ""
	last_iq_score = 0
	last_iq_label = ""
	arena_wins = 0
	arena_draws = 0
	arena_losses = 0
	best_combo = 0
	math_solved_count = 0
	preschool_solved_count = 0
	logic_solved_count = 0
	spatial_solved_count = 0
	flawless_levels_count = 0
	selected_char = "fox"
	unlocked_chars = ["fox"]
	selected_tier = "ilkokul"
	selected_subject = "logic"
	math_mode = "keypad"
	mode = "free"
	kb_layout = "abc"
	lowercase_mode = false
	sound_enabled = true
	voice_enabled = true
	bgm_enabled = true
	haptics_enabled = true
	daily_completed_date = ""
	daily_math_completed_date = ""
	daily_logic_completed_date = ""
	last_streak_date = ""
	daily_streak = 0
	streak_freezes = 0
	mistake_shields = 0
	last_streak_saved_by_freeze = false
	owned_accessories = ["none"]
	owned_bridges = ["wood"]
	owned_trails = ["classic"]
	equipped_accessory = "none"
	equipped_bridge = "wood"
	equipped_trail = "classic"
	unlocked_achievements.clear()
	skill_stats = {}


# ==================== LOAD & SAVE ====================
func load_data() -> void:
	_reset_in_memory_state()
	var path: String = _get_save_path_for(active_profile_id)
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	var raw_stars: Variant = parsed.get("stars_by_level", {})
	if typeof(raw_stars) == TYPE_DICTIONARY:
		stars_by_level = {}
		for k in raw_stars.keys():
			stars_by_level[str(k)] = int(raw_stars[k])

	discovered_words.clear()
	var raw_words: Variant = parsed.get("discovered_words", [])
	if typeof(raw_words) == TYPE_ARRAY:
		for w in raw_words:
			var uw: String = WordDB.to_tr_upper(str(w))
			if uw != "" and not discovered_words.has(uw):
				discovered_words.append(uw)

	best_endless = int(parsed.get("best_endless", 0))
	best_endless_math = int(parsed.get("best_endless_math", 0))
	best_endless_preschool = int(parsed.get("best_endless_preschool", 0))
	best_endless_logic = int(parsed.get("best_endless_logic", 0))
	best_blitz_logic = int(parsed.get("best_blitz_logic", 0))
	best_blitz_math = int(parsed.get("best_blitz_math", 0))
	best_blitz_word = int(parsed.get("best_blitz_word", 0))
	total_score = int(parsed.get("total_score", 0))
	coins = int(parsed.get("coins", 0))
	trophies = int(parsed.get("trophies", 0))
	study_seconds = float(parsed.get("study_seconds", 0.0))
	daily_activities_date = str(parsed.get("daily_activities_date", ""))
	daily_activities_count = int(parsed.get("daily_activities_count", 0))
	daily_gift_claimed_date = str(parsed.get("daily_gift_claimed_date", ""))
	last_iq_score = int(parsed.get("last_iq_score", 0))
	last_iq_label = str(parsed.get("last_iq_label", ""))
	arena_wins = int(parsed.get("arena_wins", 0))
	arena_draws = int(parsed.get("arena_draws", 0))
	arena_losses = int(parsed.get("arena_losses", 0))
	best_combo = int(parsed.get("best_combo", 0))
	if trophies <= 0 and (total_score > 0 or get_total_stars() > 0):
		trophies = int(total_score / 4) + get_total_stars() * 12
	math_solved_count = int(parsed.get("math_solved_count", 0))
	preschool_solved_count = int(parsed.get("preschool_solved_count", 0))
	logic_solved_count = int(parsed.get("logic_solved_count", 0))
	spatial_solved_count = int(parsed.get("spatial_solved_count", 0))
	flawless_levels_count = int(parsed.get("flawless_levels_count", 0))

	selected_char = str(parsed.get("selected_char", "fox"))
	unlocked_chars = _parse_str_array(parsed.get("unlocked_chars", ["fox"]), "fox")
	var act_starter: String = str(get_active_profile().get("starter_char", "fox"))
	if act_starter != "" and not unlocked_chars.has(act_starter):
		unlocked_chars.append(act_starter)
	selected_tier = str(parsed.get("selected_tier", "ilkokul"))
	selected_subject = str(parsed.get("selected_subject", "logic"))
	math_mode = str(parsed.get("math_mode", "keypad"))
	mode = str(parsed.get("mode", "free"))
	kb_layout = str(parsed.get("kb_layout", "abc"))
	lowercase_mode = bool(parsed.get("lowercase_mode", false))
	sound_enabled = bool(parsed.get("sound_enabled", true))
	voice_enabled = bool(parsed.get("voice_enabled", true))
	bgm_enabled = bool(parsed.get("bgm_enabled", true))
	haptics_enabled = bool(parsed.get("haptics_enabled", true))

	daily_completed_date = str(parsed.get("daily_completed_date", ""))
	daily_math_completed_date = str(parsed.get("daily_math_completed_date", ""))
	daily_logic_completed_date = str(parsed.get("daily_logic_completed_date", ""))
	last_streak_date = str(parsed.get("last_streak_date", ""))
	daily_streak = int(parsed.get("daily_streak", 0))
	streak_freezes = int(parsed.get("streak_freezes", 0))
	mistake_shields = int(parsed.get("mistake_shields", 0))

	owned_accessories = _parse_str_array(parsed.get("owned_accessories", ["none"]), "none")
	owned_bridges = _parse_str_array(parsed.get("owned_bridges", ["wood"]), "wood")
	owned_trails = _parse_str_array(parsed.get("owned_trails", ["classic"]), "classic")
	equipped_accessory = str(parsed.get("equipped_accessory", "none"))
	equipped_bridge = str(parsed.get("equipped_bridge", "wood"))
	equipped_trail = str(parsed.get("equipped_trail", "classic"))
	if not owned_accessories.has(equipped_accessory):
		equipped_accessory = "none"
	if not owned_bridges.has(equipped_bridge):
		equipped_bridge = "wood"
	if not owned_trails.has(equipped_trail):
		equipped_trail = "classic"

	unlocked_achievements.clear()
	var raw_ach: Variant = parsed.get("unlocked_achievements", [])
	if typeof(raw_ach) == TYPE_ARRAY:
		for a in raw_ach:
			var sa: String = str(a)
			if sa != "" and not unlocked_achievements.has(sa):
				unlocked_achievements.append(sa)

	skill_stats = {}
	var raw_sk: Variant = parsed.get("skill_stats", {})
	if typeof(raw_sk) == TYPE_DICTIONARY:
		for k in raw_sk.keys():
			var entry: Variant = raw_sk[k]
			if typeof(entry) == TYPE_DICTIONARY:
				skill_stats[str(k)] = {
					"ok": int(entry.get("ok", 0)),
					"wrong": int(entry.get("wrong", 0))
				}

	_validate_active_streak_on_load()


func _parse_str_array(raw: Variant, required_default: String) -> Array[String]:
	var out: Array[String] = []
	if typeof(raw) == TYPE_ARRAY:
		for it in raw:
			var s: String = str(it)
			if s != "" and not out.has(s):
				out.append(s)
	if required_default != "" and not out.has(required_default):
		out.insert(0, required_default)
	return out


func save_data_deferred() -> void:
	if not _save_dirty:
		_save_dirty = true
		call_deferred("_flush_deferred_save")


func _flush_deferred_save() -> void:
	if _save_dirty:
		_save_dirty = false
		save_data()


func save_data() -> void:
	_save_dirty = false
	var data: Dictionary = {
		"stars_by_level": stars_by_level,
		"discovered_words": discovered_words,
		"best_endless": best_endless,
		"best_endless_math": best_endless_math,
		"best_endless_preschool": best_endless_preschool,
		"best_endless_logic": best_endless_logic,
		"best_blitz_logic": best_blitz_logic,
		"best_blitz_math": best_blitz_math,
		"best_blitz_word": best_blitz_word,
		"total_score": total_score,
		"coins": coins,
		"trophies": trophies,
		"study_seconds": study_seconds,
		"daily_activities_date": daily_activities_date,
		"daily_activities_count": daily_activities_count,
		"daily_gift_claimed_date": daily_gift_claimed_date,
		"last_iq_score": last_iq_score,
		"last_iq_label": last_iq_label,
		"arena_wins": arena_wins,
		"arena_draws": arena_draws,
		"arena_losses": arena_losses,
		"best_combo": best_combo,
		"math_solved_count": math_solved_count,
		"preschool_solved_count": preschool_solved_count,
		"logic_solved_count": logic_solved_count,
		"spatial_solved_count": spatial_solved_count,
		"flawless_levels_count": flawless_levels_count,
		"selected_char": selected_char,
		"unlocked_chars": unlocked_chars,
		"selected_tier": selected_tier,
		"selected_subject": selected_subject,
		"math_mode": math_mode,
		"mode": mode,
		"kb_layout": kb_layout,
		"lowercase_mode": lowercase_mode,
		"sound_enabled": sound_enabled,
		"voice_enabled": voice_enabled,
		"bgm_enabled": bgm_enabled,
		"haptics_enabled": haptics_enabled,
		"daily_completed_date": daily_completed_date,
		"daily_math_completed_date": daily_math_completed_date,
		"daily_logic_completed_date": daily_logic_completed_date,
		"last_streak_date": last_streak_date,
		"daily_streak": daily_streak,
		"streak_freezes": streak_freezes,
		"mistake_shields": mistake_shields,
		"owned_accessories": owned_accessories,
		"owned_bridges": owned_bridges,
		"owned_trails": owned_trails,
		"equipped_accessory": equipped_accessory,
		"equipped_bridge": equipped_bridge,
		"equipped_trail": equipped_trail,
		"unlocked_achievements": unlocked_achievements,
		"skill_stats": skill_stats
	}
	var file := FileAccess.open(_get_save_path_for(active_profile_id), FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()


# ==================== REAL CALENDAR DAILY STREAK ====================
func _date_diff_days(older_iso: String, newer_iso: String) -> int:
	if older_iso == "" or newer_iso == "":
		return 999
	var t1: int = Time.get_unix_time_from_datetime_string(older_iso + "T00:00:00")
	var t2: int = Time.get_unix_time_from_datetime_string(newer_iso + "T00:00:00")
	if t1 <= 0 or t2 <= 0:
		return 999
	return int(round(float(t2 - t1) / 86400.0))


func _validate_active_streak_on_load() -> void:
	if daily_streak <= 0:
		return
	# Migrate old saves that didn't store last_streak_date
	if last_streak_date == "":
		var latest: String = ""
		for d in [daily_logic_completed_date, daily_math_completed_date, daily_completed_date]:
			if d > latest:
				latest = d
		last_streak_date = latest
	if last_streak_date == "":
		return
	var today: String = Time.get_date_string_from_system()
	var diff: int = _date_diff_days(last_streak_date, today)
	if diff > 2 or (diff == 2 and streak_freezes <= 0):
		daily_streak = 0


func _advance_daily_streak_once_today() -> void:
	var today: String = Time.get_date_string_from_system()
	last_streak_saved_by_freeze = false
	if last_streak_date == today:
		return
	var diff: int = _date_diff_days(last_streak_date, today)
	if diff == 1:
		daily_streak += 1
	elif diff == 2 and streak_freezes > 0 and daily_streak > 0:
		streak_freezes -= 1
		daily_streak += 1
		last_streak_saved_by_freeze = true
	else:
		daily_streak = 1
	last_streak_date = today


func is_daily_logic_done_today() -> bool:
	return daily_logic_completed_date == Time.get_date_string_from_system()


func mark_daily_logic_completed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_logic_completed_date != today:
		daily_logic_completed_date = today
		_advance_daily_streak_once_today()
		coins += 50
		total_score += 200
		save_data()


func is_daily_done_today() -> bool:
	return daily_completed_date == Time.get_date_string_from_system()


func mark_daily_completed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_completed_date != today:
		daily_completed_date = today
		_advance_daily_streak_once_today()
		coins += 50
		total_score += 200
		save_data()


func is_daily_math_done_today() -> bool:
	return daily_math_completed_date == Time.get_date_string_from_system()


func mark_daily_math_completed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_math_completed_date != today:
		daily_math_completed_date = today
		_advance_daily_streak_once_today()
		coins += 50
		total_score += 200
		save_data()


# ==================== SHOP & COSMETICS ====================
func is_item_owned(cat: String, item_id: String) -> bool:
	match cat:
		"accessory": return owned_accessories.has(item_id)
		"bridge": return owned_bridges.has(item_id)
		"trail": return owned_trails.has(item_id)
		_: return false


func is_item_equipped(cat: String, item_id: String) -> bool:
	match cat:
		"accessory": return equipped_accessory == item_id
		"bridge": return equipped_bridge == item_id
		"trail": return equipped_trail == item_id
		_: return false


func buy_item(cat: String, item_id: String, price: int) -> bool:
	if coins < price:
		return false
	if cat == "booster":
		if item_id == "streak_freeze":
			coins -= price
			streak_freezes += 1
			save_data()
			return true
		elif item_id == "mistake_shield":
			coins -= price
			mistake_shields += 1
			save_data()
			return true
		return false
	if is_item_owned(cat, item_id):
		return false
	coins -= price
	match cat:
		"accessory":
			owned_accessories.append(item_id)
			equipped_accessory = item_id
		"bridge":
			owned_bridges.append(item_id)
			equipped_bridge = item_id
		"trail":
			owned_trails.append(item_id)
			equipped_trail = item_id
	save_data()
	return true


func equip_item(cat: String, item_id: String) -> bool:
	if not is_item_owned(cat, item_id):
		return false
	match cat:
		"accessory": equipped_accessory = item_id
		"bridge": equipped_bridge = item_id
		"trail": equipped_trail = item_id
		_: return false
	save_data()
	return true


func get_purchased_items_count() -> int:
	var cnt: int = maxi(0, owned_accessories.size() - 1) + maxi(0, owned_bridges.size() - 1) + maxi(0, owned_trails.size() - 1)
	if streak_freezes > 0:
		cnt += 1
	if mistake_shields > 0:
		cnt += 1
	return cnt


func consume_mistake_shield() -> bool:
	if mistake_shields > 0:
		mistake_shields -= 1
		save_data_deferred()
		return true
	return false


func apply_wrong_penalty(coin_loss: int, xp_loss: int, trophy_loss: int) -> Dictionary:
	var c_lost: int = mini(coins, maxi(0, coin_loss))
	var x_lost: int = mini(total_score, maxi(0, xp_loss))
	var t_lost: int = mini(trophies, maxi(0, trophy_loss))
	coins -= c_lost
	total_score -= x_lost
	trophies -= t_lost
	save_data_deferred()
	return {"coins": c_lost, "xp": x_lost, "trophies": t_lost}


# ==================== ACHIEVEMENTS ====================
func has_achievement(ach_id: String) -> bool:
	return unlocked_achievements.has(ach_id)


func unlock_achievement(ach_id: String, reward_coins: int) -> void:
	if unlocked_achievements.has(ach_id):
		return
	unlocked_achievements.append(ach_id)
	coins += maxi(0, reward_coins)
	total_score += maxi(0, reward_coins) * 2
	save_data()


# ==================== SKILL ANALYTICS & ADAPTIVE ====================
func record_skill_attempt(cat: String, is_correct: bool) -> void:
	if cat == "":
		return
	if not skill_stats.has(cat):
		skill_stats[cat] = {"ok": 0, "wrong": 0}
	if is_correct:
		skill_stats[cat]["ok"] = int(skill_stats[cat]["ok"]) + 1
	else:
		skill_stats[cat]["wrong"] = int(skill_stats[cat]["wrong"]) + 1
	save_data()


func get_skill_accuracy(cat: String) -> int:
	if not skill_stats.has(cat):
		return -1
	var ok: int = int(skill_stats[cat].get("ok", 0))
	var wr: int = int(skill_stats[cat].get("wrong", 0))
	var tot: int = ok + wr
	if tot <= 0:
		return -1
	return int(round(100.0 * float(ok) / float(tot)))


func get_skill_total(cat: String) -> int:
	if not skill_stats.has(cat):
		return 0
	return int(skill_stats[cat].get("ok", 0)) + int(skill_stats[cat].get("wrong", 0))


func get_weakest_skill_meta() -> Dictionary:
	var weakest: Dictionary = {}
	var lowest_score: float = 999.0
	for meta in SKILL_META:
		var cid: String = str(meta["id"])
		var tot: int = get_skill_total(cid)
		if tot > 0:
			var acc: float = float(get_skill_accuracy(cid))
			if acc < lowest_score:
				lowest_score = acc
				weakest = meta
	if weakest.is_empty():
		return SKILL_META[5]  # Default: 3D Küp & BİLSEM!
	return weakest


# ==================== PROGRESS RECORDERS ====================
func get_level_stars(level_id: int) -> int:
	return int(stars_by_level.get(str(level_id), 0))


func record_level_stars(level_id: int, stars: int) -> void:
	if level_id <= 0:
		return
	var key: String = str(level_id)
	var prev: int = int(stars_by_level.get(key, 0))
	if stars > prev:
		stars_by_level[key] = stars
		save_data()


func record_flawless_level() -> void:
	flawless_levels_count += 1
	save_data()


func record_word(word: String) -> bool:
	var uw: String = WordDB.to_tr_upper(word)
	if not discovered_words.has(uw):
		discovered_words.append(uw)
		save_data()
		return true
	return false


func add_score_and_coins(pts: int, gained_coins: int, combo: int) -> void:
	total_score += maxi(0, pts)
	coins += maxi(0, gained_coins)
	if combo > best_combo:
		best_combo = combo
	save_data()


func record_endless_best(streak: int) -> void:
	if streak > best_endless:
		best_endless = streak
		save_data()


func record_endless_best_for(subject: String, streak: int) -> void:
	if subject == "logic":
		if streak > best_endless_logic:
			best_endless_logic = streak
			save_data()
	elif subject == "math":
		if streak > best_endless_math:
			best_endless_math = streak
			save_data()
	elif subject == "preschool":
		if streak > best_endless_preschool:
			best_endless_preschool = streak
			save_data()
	else:
		record_endless_best(streak)


func record_blitz_best(subject: String, solved_count: int) -> void:
	if subject == "logic" and solved_count > best_blitz_logic:
		best_blitz_logic = solved_count
		save_data()
	elif subject == "math" and solved_count > best_blitz_math:
		best_blitz_math = solved_count
		save_data()
	elif subject == "word" and solved_count > best_blitz_word:
		best_blitz_word = solved_count
		save_data()


func get_blitz_best_for(subject: String) -> int:
	if subject == "logic":
		return best_blitz_logic
	elif subject == "math":
		return best_blitz_math
	elif subject == "word":
		return best_blitz_word
	return 0


func get_best_blitz_overall() -> int:
	return maxi(best_blitz_logic, maxi(best_blitz_math, best_blitz_word))


func record_logic_solved(is_spatial: bool = false) -> void:
	logic_solved_count += 1
	if is_spatial:
		spatial_solved_count += 1
	save_data()


func record_math_solved() -> void:
	math_solved_count += 1
	save_data()


func record_preschool_solved() -> void:
	preschool_solved_count += 1
	save_data()


func get_brain_rank() -> Dictionary:
	var xp: int = get_total_stars() + discovered_words.size() + math_solved_count + logic_solved_count + preschool_solved_count + spatial_solved_count * 2
	if xp < 10:
		return {"emoji": "🌱", "title": "Meraklı Kaşif", "xp": xp, "next": 10}
	elif xp < 30:
		return {"emoji": "🧭", "title": "Mantık Çırağı", "xp": xp, "next": 30}
	elif xp < 75:
		return {"emoji": "🦉", "title": "Bilge Gezgin", "xp": xp, "next": 75}
	elif xp < 150:
		return {"emoji": "⚡", "title": "Zeka Ustası", "xp": xp, "next": 150}
	elif xp < 300:
		return {"emoji": "👑", "title": "Büyük Dahi", "xp": xp, "next": 300}
	return {"emoji": "🌌", "title": "Evrensel Bilge", "xp": xp, "next": xp}


func get_total_stars() -> int:
	var total: int = 0
	for v in stars_by_level.values():
		total += int(v)
	return total


func get_subject_stars(subject: String) -> int:
	var total: int = 0
	var worlds: Array
	if subject == "logic":
		worlds = LogicData.LOGIC_WORLDS
	elif subject == "math":
		worlds = MathGenerator.MATH_WORLDS
	elif subject == "preschool":
		worlds = PreschoolData.PRESCHOOL_WORLDS
	else:
		worlds = LevelData.WORLDS
	for world in worlds:
		for lvl in world["levels"]:
			total += get_level_stars(int(lvl["id"]))
	return total


func get_next_playable_level_id() -> int:
	return get_next_playable_level_id_for("logic")


func get_next_playable_level_id_for(subject: String) -> int:
	var worlds: Array
	var fallback_id: int = 1
	if subject == "logic":
		worlds = LogicData.LOGIC_WORLDS
		fallback_id = 301
	elif subject == "math":
		worlds = MathGenerator.MATH_WORLDS
		fallback_id = 101
	elif subject == "preschool":
		worlds = PreschoolData.PRESCHOOL_WORLDS
		fallback_id = 201
	else:
		worlds = LevelData.WORLDS
	for world in worlds:
		for lvl in world["levels"]:
			if get_level_stars(int(lvl["id"])) == 0:
				return int(lvl["id"])
	return fallback_id


# ==================== BILSEMPLUS PROGRESSION, TROPHIES, GOALS & LEAGUE ====================
func add_trophies(delta: int) -> void:
	trophies = maxi(0, trophies + delta)
	save_data_deferred()


func add_study_seconds(sec: float) -> void:
	if sec > 0.0 and sec < 10.0:
		study_seconds += sec


func get_study_minutes() -> int:
	var mins: int = int(study_seconds / 60.0)
	if mins <= 0 and (get_total_stars() > 0 or total_score > 0):
		return 1
	return mins


func get_daily_goal_progress() -> int:
	var today: String = Time.get_date_string_from_system()
	if daily_activities_date != today:
		return 0
	return clampi(daily_activities_count, 0, 3)


func is_daily_gift_claimed() -> bool:
	return daily_gift_claimed_date == Time.get_date_string_from_system()


func record_daily_activity() -> int:
	var today: String = Time.get_date_string_from_system()
	if daily_activities_date != today:
		daily_activities_date = today
		daily_activities_count = 0
	if daily_activities_count < 3:
		daily_activities_count += 1
	_advance_daily_streak_once_today()
	save_data()
	return daily_activities_count


func claim_daily_gift() -> bool:
	var today: String = Time.get_date_string_from_system()
	if get_daily_goal_progress() < 3 or is_daily_gift_claimed():
		return false
	daily_gift_claimed_date = today
	coins += 50
	trophies += 30
	total_score += 120
	save_data()
	return true


func record_iq_result(score: int, label: String) -> void:
	last_iq_score = score
	last_iq_label = label
	save_data()


func record_arena_result(outcome: String) -> void:
	if outcome == "win":
		arena_wins += 1
		add_trophies(30)
		coins += 40
		total_score += 180
	elif outcome == "draw":
		arena_draws += 1
		add_trophies(8)
		coins += 15
		total_score += 80
	else:
		arena_losses += 1
		add_trophies(-15)
		coins += 5
		total_score += 30
	record_daily_activity()
	save_data()


func get_completed_levels_count() -> int:
	var c: int = 0
	for v in stars_by_level.values():
		if int(v) > 0:
			c += 1
	return c


func get_total_correct(filter_subject: String = "all") -> int:
	var total: int = 0
	for meta in SKILL_META:
		if filter_subject != "all" and str(meta["subject"]) != filter_subject:
			continue
		var cid: String = str(meta["id"])
		if skill_stats.has(cid):
			total += int(skill_stats[cid].get("ok", 0))
	return total


func get_total_wrong(filter_subject: String = "all") -> int:
	var total: int = 0
	for meta in SKILL_META:
		if filter_subject != "all" and str(meta["subject"]) != filter_subject:
			continue
		var cid: String = str(meta["id"])
		if skill_stats.has(cid):
			total += int(skill_stats[cid].get("wrong", 0))
	return total


func get_overall_accuracy(filter_subject: String = "all") -> int:
	var ok: int = get_total_correct(filter_subject)
	var wr: int = get_total_wrong(filter_subject)
	var tot: int = ok + wr
	if tot <= 0:
		return 0
	return int(round(100.0 * float(ok) / float(tot)))


func get_league_info() -> Dictionary:
	if trophies >= 3000:
		return {"name": "Galaksi Efsanesi", "tier": "En üst lig", "next": 0, "color": "#6C5CE7"}
	elif trophies >= 1500:
		return {"name": "Süpernova Ligi", "tier": "Sonraki: 3000 kupa", "next": 3000, "color": "#0EA5E9"}
	elif trophies >= 700:
		return {"name": "Gezegen Ligi", "tier": "Sonraki: 1500 kupa", "next": 1500, "color": "#12B886"}
	elif trophies >= 250:
		return {"name": "Yıldız Ligi", "tier": "Sonraki: 700 kupa", "next": 700, "color": "#F59F00"}
	return {"name": "Kâşif Ligi", "tier": "Sonraki: 250 kupa", "next": 250, "color": "#64748B"}


func get_avatar_art_for_char(char_id: String) -> String:
	match char_id:
		"fox": return "avatar_fox.svg"
		"panda": return "avatar_panda.svg"
		"bunny": return "avatar_bunny.svg"
		"owl": return "avatar_owl.svg"
		"penguin": return "avatar_penguin.svg"
		"cat": return "avatar_cat.svg"
		"robot": return "avatar_robot.svg"
		"dragon": return "avatar_dragon.svg"
		_: return "avatar_fox.svg"


func get_network_identity() -> Dictionary:
	var prof: Dictionary = get_active_profile()
	var net_id: String = str(prof.get("net_id", ""))
	var net_secret: String = str(prof.get("net_secret", ""))
	if net_id.length() < 32 or net_secret.length() < 16:
		net_id = _generate_uuid_v4()
		net_secret = _generate_secret_hex()
		for i in range(profiles.size()):
			if str(profiles[i].get("id", "")) == active_profile_id:
				profiles[i]["net_id"] = net_id
				profiles[i]["net_secret"] = net_secret
				break
		_save_profiles_meta()
	var tier_clean: String = str(prof.get("tier", selected_tier))
	if not (tier_clean in ["okul_oncesi", "ilkokul", "ortaokul", "lise"]):
		tier_clean = "ilkokul"
	var avatar_clean: String = selected_char if selected_char in ["fox", "panda", "bunny", "owl", "penguin", "cat", "robot", "dragon"] else "fox"
	return {
		"player_id": net_id,
		"secret": net_secret,
		"name": str(prof.get("name", "Kaşif")).strip_edges().substr(0, 20),
		"avatar": avatar_clean,
		"tier": tier_clean,
		"trophies": trophies,
		"wins": arena_wins,
		"draws": arena_draws,
		"losses": arena_losses
	}
