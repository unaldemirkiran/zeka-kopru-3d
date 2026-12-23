extends Node

## Köprü Kur 3D — Yerel Kayıt Sistemi (Yıldız, Puan, Altın, Kombo, Günlük Görev, Kelime Defteri)

const SAVE_PATH: String = "user://kopru_kur_3d_save.json"

var stars_by_level: Dictionary = {}
var discovered_words: Array[String] = []
var best_endless: int = 0
var best_endless_math: int = 0
var best_endless_preschool: int = 0
var best_endless_logic: int = 0
var total_score: int = 0
var coins: int = 0
var best_combo: int = 0
var math_solved_count: int = 0
var preschool_solved_count: int = 0
var logic_solved_count: int = 0
var selected_char: String = "fox"
var selected_tier: String = "ilkokul"
var selected_subject: String = "logic"  # "logic" | "math" | "word" | "preschool"
var math_mode: String = "keypad"         # "keypad" | "choices"
var mode: String = "free"                # "free" | "tiles"
var kb_layout: String = "abc"            # "abc" | "q"
var lowercase_mode: bool = false
var sound_enabled: bool = true
var voice_enabled: bool = true
var daily_completed_date: String = ""
var daily_math_completed_date: String = ""
var daily_logic_completed_date: String = ""
var daily_streak: int = 0


func _ready() -> void:
	load_data()


func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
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
	total_score = int(parsed.get("total_score", 0))
	coins = int(parsed.get("coins", 0))
	best_combo = int(parsed.get("best_combo", 0))
	math_solved_count = int(parsed.get("math_solved_count", 0))
	preschool_solved_count = int(parsed.get("preschool_solved_count", 0))
	logic_solved_count = int(parsed.get("logic_solved_count", 0))
	selected_char = str(parsed.get("selected_char", "fox"))
	selected_tier = str(parsed.get("selected_tier", "ilkokul"))
	selected_subject = str(parsed.get("selected_subject", "logic"))
	math_mode = str(parsed.get("math_mode", "keypad"))
	mode = str(parsed.get("mode", "free"))
	kb_layout = str(parsed.get("kb_layout", "abc"))
	lowercase_mode = bool(parsed.get("lowercase_mode", false))
	sound_enabled = bool(parsed.get("sound_enabled", true))
	voice_enabled = bool(parsed.get("voice_enabled", true))
	daily_completed_date = str(parsed.get("daily_completed_date", ""))
	daily_math_completed_date = str(parsed.get("daily_math_completed_date", ""))
	daily_logic_completed_date = str(parsed.get("daily_logic_completed_date", ""))
	daily_streak = int(parsed.get("daily_streak", 0))


func save_data() -> void:
	var data: Dictionary = {
		"stars_by_level": stars_by_level,
		"discovered_words": discovered_words,
		"best_endless": best_endless,
		"best_endless_math": best_endless_math,
		"best_endless_preschool": best_endless_preschool,
		"best_endless_logic": best_endless_logic,
		"total_score": total_score,
		"coins": coins,
		"best_combo": best_combo,
		"math_solved_count": math_solved_count,
		"preschool_solved_count": preschool_solved_count,
		"logic_solved_count": logic_solved_count,
		"selected_char": selected_char,
		"selected_tier": selected_tier,
		"selected_subject": selected_subject,
		"math_mode": math_mode,
		"mode": mode,
		"kb_layout": kb_layout,
		"lowercase_mode": lowercase_mode,
		"sound_enabled": sound_enabled,
		"voice_enabled": voice_enabled,
		"daily_completed_date": daily_completed_date,
		"daily_math_completed_date": daily_math_completed_date,
		"daily_logic_completed_date": daily_logic_completed_date,
		"daily_streak": daily_streak
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()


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


func record_logic_solved() -> void:
	logic_solved_count += 1
	save_data()


func record_math_solved() -> void:
	math_solved_count += 1
	save_data()


func record_preschool_solved() -> void:
	preschool_solved_count += 1
	save_data()


func is_daily_logic_done_today() -> bool:
	return daily_logic_completed_date == Time.get_date_string_from_system()


func mark_daily_logic_completed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_logic_completed_date != today:
		daily_logic_completed_date = today
		daily_streak += 1
		coins += 50
		total_score += 200
		save_data()


func get_brain_rank() -> Dictionary:
	var xp: int = get_total_stars() + discovered_words.size() + math_solved_count + logic_solved_count + preschool_solved_count
	if xp < 10:
		return {"emoji": "🌱", "title": "Meraklı Kaşif", "xp": xp, "next": 10}
	elif xp < 30:
		return {"emoji": "🧭", "title": "Mantık Çırağı", "xp": xp, "next": 30}
	elif xp < 75:
		return {"emoji": "🦉", "title": "Bilge Gezgin", "xp": xp, "next": 75}
	elif xp < 150:
		return {"emoji": "⚡", "title": "Zeka Ustası", "xp": xp, "next": 150}
	return {"emoji": "👑", "title": "Büyük Dahi", "xp": xp, "next": xp}


func is_daily_done_today() -> bool:
	return daily_completed_date == Time.get_date_string_from_system()


func mark_daily_completed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_completed_date != today:
		daily_completed_date = today
		daily_streak += 1
		coins += 50
		total_score += 200
		save_data()


func is_daily_math_done_today() -> bool:
	return daily_math_completed_date == Time.get_date_string_from_system()


func mark_daily_math_completed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_math_completed_date != today:
		daily_math_completed_date = today
		coins += 50
		total_score += 200
		save_data()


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
