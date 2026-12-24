extends Node

## ZekaKöprü 3D — BİLSEM Tarzı 3D Küp Sayma & Mekânsal Zeka Bulmaca Üreticisi
## Her yapı yerçekimine uygun (altta destekli) 3D voksel koordinatları (Vector3i) olarak üretilir!

const LAYER_NAMES: Array[String] = ["Turuncu", "Mavi", "Yeşil", "Sarı"]


func _make_supported_structure(cols: int, rows: int, max_h: int, target_min: int, target_max: int) -> Dictionary:
	# Generate a gravity-supported heightmap (heights[x][z] in 0..max_h)
	# with descending stair bias so back/hidden cubes are cleanly structured like BİLSEM!
	var heights: Array = []
	var total: int = 0
	for _attempt in range(18):
		heights.clear()
		total = 0
		for x in range(cols):
			var col_arr: Array[int] = []
			for z in range(rows):
				col_arr.append(0)
			heights.append(col_arr)

		# Always seed back-left corner high for clear 3D perspective
		heights[0][0] = randi_range(maxi(1, max_h - 1), max_h)
		total += heights[0][0]

		for x in range(cols):
			for z in range(rows):
				if x == 0 and z == 0:
					continue
				var neighbor_max: int = 0
				if x > 0:
					neighbor_max = maxi(neighbor_max, heights[x - 1][z])
				if z > 0:
					neighbor_max = maxi(neighbor_max, heights[x][z - 1])
				if neighbor_max == 0:
					heights[x][z] = 0
					continue
				var hi: int = mini(max_h, neighbor_max)
				var h: int = randi_range(0, hi)
				# Slight bias toward connected structures
				if h == 0 and randf() < 0.45:
					h = 1
				heights[x][z] = h
				total += h

		if total >= target_min and total <= target_max:
			break

	# Clamp/pad if still outside bounds
	if total < target_min:
		for x in range(cols):
			for z in range(rows):
				if total >= target_min:
					break
				if heights[x][z] < max_h:
					heights[x][z] += 1
					total += 1
	elif total > target_max:
		for x in range(cols - 1, -1, -1):
			for z in range(rows - 1, -1, -1):
				if total <= target_max:
					break
				if heights[x][z] > 0 and not (x == 0 and z == 0 and heights[x][z] == 1):
					heights[x][z] -= 1
					total -= 1

	var voxels: Array[Vector3i] = []
	var layer_counts: Array[int] = [0, 0, 0, 0]
	var actual_max_h: int = 0
	for x in range(cols):
		for z in range(rows):
			var h: int = int(heights[x][z])
			if h > actual_max_h:
				actual_max_h = h
			for y in range(h):
				voxels.append(Vector3i(x, y, z))
				if y < layer_counts.size():
					layer_counts[y] += 1

	var footprint: int = 0
	for x in range(cols):
		for z in range(rows):
			if int(heights[x][z]) > 0:
				footprint += 1

	return {
		"voxels": voxels,
		"heights": heights,
		"cols": cols,
		"rows": rows,
		"max_h": actual_max_h,
		"total": voxels.size(),
		"layer_counts": layer_counts,
		"footprint": footprint
	}


func _shuffle_opts(raw_opts: Array[String], ans_idx: int) -> Dictionary:
	var tagged: Array[Dictionary] = []
	for i in range(raw_opts.size()):
		tagged.append({"t": raw_opts[i], "ok": i == ans_idx})
	tagged.shuffle()
	var out: Array[String] = []
	var new_ans: int = 0
	for i in range(tagged.size()):
		if bool(tagged[i]["ok"]):
			new_ans = i
		out.append(str(tagged[i]["t"]))
	return {"options": out, "answer_idx": new_ans}


func _make_num_choices(ans: int) -> Dictionary:
	var used: Dictionary = {ans: true}
	var raw: Array[String] = [str(ans)]
	var deltas: Array[int] = [1, -1, 2, -2, 3, -3, 4]
	deltas.shuffle()
	for d in deltas:
		if raw.size() >= 4:
			break
		var c: int = ans + d
		if c >= 1 and not used.has(c):
			used[c] = true
			raw.append(str(c))
	var step: int = 1
	while raw.size() < 4:
		if not used.has(ans + step):
			used[ans + step] = true
			raw.append(str(ans + step))
		step += 1
	return _shuffle_opts(raw, 0)


func _format_layer_breakdown(layer_counts: Array[int]) -> String:
	var parts: Array[String] = []
	for i in range(layer_counts.size()):
		if layer_counts[i] > 0:
			parts.append("%d. kat: %d" % [i + 1, layer_counts[i]])
	return " + ".join(parts)


func _build_top_view_grid_text(heights: Array, cols: int, rows: int) -> String:
	var lines: Array[String] = []
	for z in range(rows):
		var row_s: String = ""
		for x in range(cols):
			row_s += "🟦" if int(heights[x][z]) > 0 else "⬜"
		lines.append(row_s)
	return "\n".join(lines)


func _mutate_grid(heights: Array, cols: int, rows: int) -> Array:
	var copy: Array = []
	for x in range(cols):
		var c: Array[int] = []
		for z in range(rows):
			c.append(int(heights[x][z]))
		copy.append(c)
	var flips: int = randi_range(1, 2)
	for _i in range(flips):
		var rx: int = randi() % cols
		var rz: int = randi() % rows
		copy[rx][rz] = 0 if int(copy[rx][rz]) > 0 else 1
	return copy


func generate_puzzle(kind: String, bonus: bool = false) -> Dictionary:
	match kind:
		"cubes_count_easy":
			var st: Dictionary = _make_supported_structure(2, 2, 2, 4, 7)
			var ans: int = int(st["total"])
			var ch: Dictionary = _make_num_choices(ans)
			var brk: String = _format_layer_breakdown(st["layer_counts"])
			return {
				"puzzle_key": "c3e_%d_%d" % [ans, st["footprint"]],
				"kind": kind, "skill_cat": "spatial3d", "visual_type": "spatial_cubes",
				"question": "3D yapıyı döndür! Toplam kaç küp var?",
				"speak_text": "Üç boyutlu yapıyı parmağınla döndür. Toplam kaç küp var?",
				"spatial_voxels": st["voxels"],
				"spatial_cols": st["cols"], "spatial_rows": st["rows"],
				"spatial_note": "👆 3D sahneyi parmağınla sürükleyerek döndürebilirsin!",
				"equations": [], "matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": ["🧊", "×", ""],
				"bridge_colors": {0: Color("#74C0FC"), 1: Color("#FFE066")},
				"missing_idx": 2, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "Alt katta %d küp var, üst katları da ekle!" % int(st["layer_counts"][0]),
				"explain_text": "Katmanlar: %s → Toplam %d küp!" % [brk, ans],
				"win_chip": "3D: %d küp" % ans, "bonus": bonus
			}

		"cubes_count_mid":
			var st: Dictionary = _make_supported_structure(3, 3, 3, 8, 15)
			var ans: int = int(st["total"])
			var ch: Dictionary = _make_num_choices(ans)
			var brk: String = _format_layer_breakdown(st["layer_counts"])
			return {
				"puzzle_key": "c3m_%d_%d_%d" % [ans, st["footprint"], st["max_h"]],
				"kind": kind, "skill_cat": "spatial3d", "visual_type": "spatial_cubes",
				"question": "Arkada gizlenenler dahil toplam kaç küp var?",
				"speak_text": "Arkada gizlenenler dahil toplam kaç küp var?",
				"spatial_voxels": st["voxels"],
				"spatial_cols": st["cols"], "spatial_rows": st["rows"],
				"spatial_note": "👆 Döndürerek gizli destek küplerini kontrol et!",
				"equations": [], "matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": ["🧊", "?", ""],
				"bridge_colors": {0: Color("#63E6BE"), 1: Color("#74C0FC")},
				"missing_idx": 2, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "1. katta (taban) %d, 2. katta %d küp var!" % [int(st["layer_counts"][0]), int(st["layer_counts"][1])],
				"explain_text": "Katmanlar: %s → Toplam %d küp!" % [brk, ans],
				"win_chip": "3D: %d küp" % ans, "bonus": bonus
			}

		"cubes_missing":
			# BİLSEM favorite: How many cubes are needed to complete a solid rectangular box?
			var cols: int = 3
			var rows: int = 2
			var target_h: int = 2
			var full_vol: int = cols * rows * target_h  # 12
			var st: Dictionary = _make_supported_structure(cols, rows, target_h, 5, 10)
			var present: int = int(st["total"])
			var ans: int = full_vol - present
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "c3x_%d_%d" % [present, ans],
				"kind": kind, "skill_cat": "spatial3d", "visual_type": "spatial_cubes",
				"question": "Tam 3×2×2'lik dolu blok için KAÇ küp eksik?",
				"speak_text": "Tam 3 çarpı 2 çarpı 2'lik dolu blok için kaç küp daha gerekir?",
				"spatial_voxels": st["voxels"],
				"spatial_cols": cols, "spatial_rows": rows,
				"spatial_note": "🎯 Hedef: 3×2×2 = 12 küplük tam dikdörtgen prizma!",
				"equations": [], "matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": [str(present), "+", "", "=", "12"],
				"bridge_colors": {0: Color("#74C0FC"), 1: Color("#FFE066"), 4: Color("#63E6BE")},
				"missing_idx": 2, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "Şu an %d küp var. 12'ye tamamlamak için çıkar!" % present,
				"explain_text": "Tam blok 12 küp − mevcut %d küp = %d eksik küp!" % [present, ans],
				"win_chip": "Eksik: %d" % ans, "bonus": bonus
			}

		"cubes_top_view":
			var cols: int = 3
			var rows: int = 3
			var st: Dictionary = _make_supported_structure(cols, rows, 3, 7, 14)
			var ans_grid: String = _build_top_view_grid_text(st["heights"], cols, rows)
			var raw: Array[String] = [ans_grid]
			var used: Dictionary = {ans_grid: true}
			for _tries in range(30):
				if raw.size() >= 4:
					break
				var mut: Array = _mutate_grid(st["heights"], cols, rows)
				var s: String = _build_top_view_grid_text(mut, cols, rows)
				if not used.has(s):
					used[s] = true
					raw.append(s)
			var fb_idx: int = 0
			var fb_masks: Array[String] = [
				"🟦🟦⬜\n🟦⬜⬜\n⬜⬜🟦",
				"🟦⬜🟦\n🟦🟦⬜\n⬜⬜⬜",
				"🟦🟦🟦\n⬜🟦⬜\n⬜⬜⬜",
				"🟦⬜⬜\n🟦🟦🟦\n⬜⬜🟦"
			]
			while raw.size() < 4 and fb_idx < fb_masks.size():
				var fb: String = fb_masks[fb_idx]
				fb_idx += 1
				if not used.has(fb):
					used[fb] = true
					raw.append(fb)
			var sh: Dictionary = _shuffle_opts(raw, 0)
			return {
				"puzzle_key": "c3t_%d_%d" % [st["total"], st["footprint"]],
				"kind": kind, "skill_cat": "spatial3d", "visual_type": "spatial_cubes",
				"question": "Bu 3D yapının ÜSTTEN görünümü hangisidir?",
				"speak_text": "Bu üç boyutlu yapının üstten görünümü hangisidir?",
				"spatial_voxels": st["voxels"],
				"spatial_cols": cols, "spatial_rows": rows,
				"spatial_note": "🔍 Yukarıdan baktığında dolu kareler 🟦, boşlar ⬜ görünür!",
				"equations": [], "matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": ["🧊", "👁️", ""],
				"bridge_colors": {0: Color("#74C0FC"), 1: Color("#B197FC")},
				"missing_idx": 2, "answer_bridge_token": "✓",
				"options": sh["options"], "answer_idx": sh["answer_idx"],
				"hint_text": "Üstten bakınca toplam %d mavi kare görünmeli! (Üstten Bak tuşunu dene)" % int(st["footprint"]),
				"explain_text": "Tabanda %d dolu sütun olduğu için üstten %d mavi kare görünür!" % [int(st["footprint"]), int(st["footprint"])],
				"win_chip": "Üst Görünüm ✓", "bonus": bonus
			}

		_: # cubes_count_hard
			var st: Dictionary = _make_supported_structure(3, 3, 4, 14, 22)
			var ans: int = int(st["total"])
			var ch: Dictionary = _make_num_choices(ans)
			var brk: String = _format_layer_breakdown(st["layer_counts"])
			return {
				"puzzle_key": "c3h_%d_%d_%d" % [ans, st["footprint"], st["max_h"]],
				"kind": "cubes_count_hard", "skill_cat": "spatial3d", "visual_type": "spatial_cubes",
				"question": "BİLSEM Uzman: Bu 3D kulede toplam kaç küp var?",
				"speak_text": "Bu üç boyutlu kulede toplam kaç küp var?",
				"spatial_voxels": st["voxels"],
				"spatial_cols": st["cols"], "spatial_rows": st["rows"],
				"spatial_note": "👆 4 kata kadar çıkabilir! Kat kat sayıp topla.",
				"equations": [], "matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": ["🧊", "∑", ""],
				"bridge_colors": {0: Color("#FFA94D"), 1: Color("#B197FC")},
				"missing_idx": 2, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "Tabanda %d küp var, en yüksek kule %d katlı!" % [int(st["layer_counts"][0]), int(st["max_h"])],
				"explain_text": "Katmanlar: %s → Toplam %d küp!" % [brk, ans],
				"win_chip": "3D Kule: %d" % ans, "bonus": bonus
			}


func generate_random_spatial(difficulty: int = 1, bonus: bool = false) -> Dictionary:
	var pool: Array[String]
	if difficulty <= 1:
		pool = ["cubes_count_easy", "cubes_missing"]
	elif difficulty == 2:
		pool = ["cubes_count_mid", "cubes_missing", "cubes_top_view"]
	else:
		pool = ["cubes_count_hard", "cubes_top_view", "cubes_missing"]
	return generate_puzzle(pool[randi() % pool.size()], bonus)
