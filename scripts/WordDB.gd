extends Node

## Köprü Kur 3D — 1–12. Sınıf Türkçe Kelime Sözlüğü (44.500+ TDK Kelimesi, 2–9 Harf)

const TR_ALPHABET_UPPER: Array[String] = [
	"A", "B", "C", "Ç", "D", "E", "F", "G", "Ğ", "H",
	"I", "İ", "J", "K", "L", "M", "N", "O", "Ö", "P",
	"R", "S", "Ş", "T", "U", "Ü", "V", "Y", "Z"
]

const TR_VOWELS: Dictionary = {
	"A": true, "E": true, "I": true, "İ": true,
	"O": true, "Ö": true, "U": true, "Ü": true
}

const RARE_LETTERS: Dictionary = {
	"Ç": true, "Ğ": true, "J": true, "Ö": true, "Ş": true,
	"Ü": true, "Z": true, "V": true, "F": true
}

const BACK_VOWELS: Dictionary = {"A": true, "I": true, "O": true, "U": true}
const FRONT_VOWELS: Dictionary = {"E": true, "İ": true, "Ö": true, "Ü": true}
const HARD_CONSONANTS: Dictionary = {
	"F": true, "S": true, "T": true, "K": true,
	"Ç": true, "Ş": true, "H": true, "P": true
}

const _LOWER_TO_UPPER: Dictionary = {
	"a": "A", "b": "B", "c": "C", "ç": "Ç", "d": "D", "e": "E", "f": "F",
	"g": "G", "ğ": "Ğ", "h": "H", "ı": "I", "i": "İ", "j": "J", "k": "K",
	"l": "L", "m": "M", "n": "N", "o": "O", "ö": "Ö", "p": "P", "r": "R",
	"s": "S", "ş": "Ş", "t": "T", "u": "U", "ü": "Ü", "v": "V", "y": "Y", "z": "Z",
	"â": "A", "Â": "A", "î": "İ", "Î": "İ", "û": "U", "Û": "U"
}

const _UPPER_TO_LOWER: Dictionary = {
	"A": "a", "B": "b", "C": "c", "Ç": "ç", "D": "d", "E": "e", "F": "f",
	"G": "g", "Ğ": "ğ", "H": "h", "I": "ı", "İ": "i", "J": "j", "K": "k",
	"L": "l", "M": "m", "N": "n", "O": "o", "Ö": "ö", "P": "p", "R": "r",
	"S": "s", "Ş": "ş", "T": "t", "U": "u", "Ü": "ü", "V": "v", "Y": "y", "Z": "z"
}

var dict_by_len: Dictionary = {2: {}, 3: {}, 4: {}, 5: {}, 6: {}, 7: {}, 8: {}, 9: {}}
var hints_by_len: Dictionary = {2: [], 3: [], 4: [], 5: [], 6: [], 7: [], 8: [], 9: []}
var total_word_count: int = 0


func _ready() -> void:
	_load_database()


func _load_database() -> void:
	var path: String = "res://assets/data/turkish_words.json"
	if not FileAccess.file_exists(path):
		push_error("WordDB: turkish_words.json bulunamadı: " + path)
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("WordDB: turkish_words.json açılamadı!")
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("WordDB: JSON ayrıştırılamadı!")
		return

	var words_obj: Dictionary = parsed.get("words", {})
	var hints_obj: Dictionary = parsed.get("hints", {})
	total_word_count = 0

	for ln in range(2, 10):
		var key: String = str(ln)
		var set_dict: Dictionary = {}
		var arr: Array = words_obj.get(key, [])
		for w in arr:
			var uw: String = to_tr_upper(str(w))
			if uw.length() == ln:
				set_dict[uw] = true
		dict_by_len[ln] = set_dict
		total_word_count += set_dict.size()
		hints_by_len[ln] = hints_obj.get(key, [])


func to_tr_upper(s: String) -> String:
	var out: String = ""
	for i in range(s.length()):
		var ch: String = s.substr(i, 1)
		if _LOWER_TO_UPPER.has(ch):
			out += _LOWER_TO_UPPER[ch]
		else:
			out += ch.to_upper()
	return out


func to_tr_lower(s: String) -> String:
	var out: String = ""
	for i in range(s.length()):
		var ch: String = s.substr(i, 1)
		if _UPPER_TO_LOWER.has(ch):
			out += _UPPER_TO_LOWER[ch]
		else:
			out += ch.to_lower()
	return out


func format_letter(ch: String, lowercase_mode: bool) -> String:
	return to_tr_lower(ch) if lowercase_mode else to_tr_upper(ch)


func is_vowel(ch: String) -> bool:
	return TR_VOWELS.has(to_tr_upper(ch))


func count_rare_letters(word: String) -> int:
	var uw: String = to_tr_upper(word)
	var cnt: int = 0
	for i in range(uw.length()):
		if RARE_LETTERS.has(uw.substr(i, 1)):
			cnt += 1
	return cnt


func _get_last_vowel(word: String) -> String:
	for i in range(word.length() - 1, -1, -1):
		var ch: String = word.substr(i, 1)
		if TR_VOWELS.has(ch):
			return ch
	return ""


func _harmonic_narrow(vowel: String) -> String:
	match vowel:
		"A", "I": return "I"
		"E", "İ": return "İ"
		"O", "U": return "U"
		"Ö", "Ü": return "Ü"
		_: return ""


func _harmonic_wide(vowel: String) -> String:
	if BACK_VOWELS.has(vowel):
		return "A"
	if FRONT_VOWELS.has(vowel):
		return "E"
	return ""


func _is_known_root(stem: String) -> bool:
	var ln: int = stem.length()
	if ln < 2 or ln > 8:
		return false
	return dict_by_len[ln].has(stem)


func _restore_softened_roots(stem: String) -> Array[String]:
	var cands: Array[String] = [stem]
	if stem.length() < 2:
		return cands
	var last_ch: String = stem.substr(stem.length() - 1, 1)
	var base: String = stem.substr(0, stem.length() - 1)
	if last_ch == "B":
		cands.append(base + "P")
	elif last_ch == "C":
		cands.append(base + "Ç")
	elif last_ch == "D":
		cands.append(base + "T")
	elif last_ch == "Ğ":
		cands.append(base + "K")
	return cands


func _is_valid_inflected(word: String) -> bool:
	var ln: int = word.length()
	if ln < 3 or ln > 9:
		return false

	# 1) Çoğul (-LAR / -LER)
	if word.ends_with("LAR") or word.ends_with("LER"):
		var stem: String = word.substr(0, ln - 3)
		var suf_v: String = word.substr(ln - 2, 1)
		if _is_known_root(stem):
			var lv: String = _get_last_vowel(stem)
			if lv != "" and _harmonic_wide(lv) == suf_v:
				return true

	# 2) Bulunma (-DA/-DE/-TA/-TE) ve Ayrılma (-DAN/-DEN/-TAN/-TEN)
	for suf_len in [2, 3]:
		if ln - suf_len >= 2:
			var suf: String = word.substr(ln - suf_len, suf_len)
			var stem: String = word.substr(0, ln - suf_len)
			var valid_loc: bool = suf_len == 2 and suf in ["DA", "DE", "TA", "TE"]
			var valid_abl: bool = suf_len == 3 and suf in ["DAN", "DEN", "TAN", "TEN"]
			if (valid_loc or valid_abl) and _is_known_root(stem):
				var lv: String = _get_last_vowel(stem)
				var last_ch: String = stem.substr(stem.length() - 1, 1)
				var wants_hard: bool = HARD_CONSONANTS.has(last_ch)
				var starts_hard: bool = suf.substr(0, 1) == "T"
				if lv != "" and _harmonic_wide(lv) == suf.substr(1, 1) and wants_hard == starts_hard:
					return true

	# 3) -LI/-Lİ/-LU/-LÜ, -CI/-Cİ/-ÇI/-Çİ, -DI/-Dİ/-TI/-Tİ
	if ln >= 4:
		var suf2: String = word.substr(ln - 2, 2)
		var stem: String = word.substr(0, ln - 2)
		var first: String = suf2.substr(0, 1)
		var second: String = suf2.substr(1, 1)
		if TR_VOWELS.has(second) and first in ["L", "D", "T", "C", "Ç"] and _is_known_root(stem):
			var lv: String = _get_last_vowel(stem)
			var last_ch: String = stem.substr(stem.length() - 1, 1)
			var wants_hard: bool = HARD_CONSONANTS.has(last_ch)
			if lv != "" and _harmonic_narrow(lv) == second:
				if first == "L":
					return true
				if (first == "T" or first == "Ç") and wants_hard:
					return true
				if (first == "D" or first == "C") and not wants_hard:
					return true

	# 4) Ünlüyle biten kök + -M / -N (KEDİM, ANNEM)
	var end_ch: String = word.substr(ln - 1, 1)
	if (end_ch == "M" or end_ch == "N") and ln >= 3:
		var stem: String = word.substr(0, ln - 1)
		var stem_end: String = stem.substr(stem.length() - 1, 1)
		if TR_VOWELS.has(stem_end) and _is_known_root(stem):
			return true

	# 5) -IM/-İM/-UM/-ÜM, -IN/-İN/-UN/-ÜN
	if ln >= 4:
		var suf2: String = word.substr(ln - 2, 2)
		if suf2 in ["IM", "İM", "UM", "ÜM", "IN", "İN", "UN", "ÜN"]:
			var raw_stem: String = word.substr(0, ln - 2)
			var rs_end: String = raw_stem.substr(raw_stem.length() - 1, 1)
			if not TR_VOWELS.has(rs_end):
				for cand in _restore_softened_roots(raw_stem):
					if _is_known_root(cand):
						var lv: String = _get_last_vowel(cand)
						if lv != "" and _harmonic_narrow(lv) == suf2.substr(0, 1):
							return true

	# 6) Tek ünlü hal/iyelik eki (-I/-İ/-U/-Ü, -A/-E; yumuşamalı: KİTABI, KÖPEĞİ)
	if TR_VOWELS.has(end_ch) and ln >= 3:
		var raw_stem: String = word.substr(0, ln - 1)
		var rs_end: String = raw_stem.substr(raw_stem.length() - 1, 1)
		if not TR_VOWELS.has(rs_end):
			for cand in _restore_softened_roots(raw_stem):
				if _is_known_root(cand):
					var lv: String = _get_last_vowel(cand)
					if lv != "" and (_harmonic_narrow(lv) == end_ch or _harmonic_wide(lv) == end_ch):
						return true

	# 7) Geniş zaman (-AR/-ER/-IR/-İR/-UR/-ÜR)
	if end_ch == "R" and ln >= 4:
		var v: String = word.substr(ln - 2, 1)
		var raw_stem: String = word.substr(0, ln - 2)
		var rs_end: String = raw_stem.substr(raw_stem.length() - 1, 1)
		if TR_VOWELS.has(v) and not TR_VOWELS.has(rs_end):
			for cand in _restore_softened_roots(raw_stem):
				if _is_known_root(cand):
					var lv: String = _get_last_vowel(cand)
					if lv != "" and (_harmonic_wide(lv) == v or _harmonic_narrow(lv) == v):
						return true

	return false


func is_valid_word(raw_word: String, expected_len: int = 0) -> bool:
	var word: String = to_tr_upper(raw_word)
	if expected_len > 0 and word.length() != expected_len:
		return false
	var ln: int = word.length()
	if ln < 2 or ln > 9:
		return false
	if dict_by_len[ln].has(word):
		return true
	return _is_valid_inflected(word)


func matches_locked(word: String, locked_slots: Dictionary) -> bool:
	for k in locked_slots.keys():
		var idx: int = int(k)
		if idx < 0 or idx >= word.length():
			return false
		if word.substr(idx, 1) != str(locked_slots[k]):
			return false
	return true


func pick_hint(length: int, used_words: Dictionary = {}, avoid_word: String = "") -> Dictionary:
	var list: Array = hints_by_len.get(length, hints_by_len[3])
	if list.is_empty():
		return {"word": "EV", "emoji": "🏠", "clue": "İçinde yaşadığımız sıcak yuva"}
	var fresh: Array = []
	for item in list:
		var w: String = item.get("word", "")
		if not used_words.has(w) and w != avoid_word:
			fresh.append(item)
	var pool: Array = fresh if not fresh.is_empty() else list
	return pool[randi() % pool.size()]


func pick_bridge_puzzle(length: int, locked_count: int, used_words: Dictionary = {}) -> Dictionary:
	var hint: Dictionary = pick_hint(length, used_words)
	var target: String = str(hint.get("word", ""))
	var locked_slots: Dictionary = {}
	if locked_count > 0 and target.length() == length:
		var indices: Array[int] = [0]
		if locked_count >= 2 and length >= 4:
			indices.append(int(length / 2))
		if locked_count >= 3 and length >= 7:
			indices.append(length - 1)
		for idx in indices:
			if locked_slots.size() < locked_count:
				locked_slots[idx] = target.substr(idx, 1)
	return {"hint": hint, "locked_slots": locked_slots}


func find_matching_hint(length: int, locked_slots: Dictionary, used_words: Dictionary = {}) -> Dictionary:
	if locked_slots.is_empty():
		return pick_hint(length, used_words)

	var list: Array = hints_by_len.get(length, [])
	var fresh: Array = []
	var fallback: Array = []
	for item in list:
		var w: String = str(item.get("word", ""))
		if matches_locked(w, locked_slots):
			if not used_words.has(w):
				fresh.append(item)
			else:
				fallback.append(item)
	if not fresh.is_empty():
		return fresh[randi() % fresh.size()]
	if not fallback.is_empty():
		return fallback[randi() % fallback.size()]

	# Fallback: scan full dictionary for any word matching locked slots
	var dset: Dictionary = dict_by_len.get(length, {})
	for w in dset.keys():
		var ws: String = str(w)
		if matches_locked(ws, locked_slots) and not used_words.has(ws):
			return {"word": ws, "emoji": "💡", "clue": "Altın harflere uyan %d harfli kelime!" % length}
	return pick_hint(length, used_words)
