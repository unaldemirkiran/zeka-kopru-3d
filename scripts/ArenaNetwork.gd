extends Node

## ZekaKöprü 3D — Gerçek Zamanlı 1v1 Arena Eşleştirme & Sıralama İstemcisi (Supabase REST RPC)
## Sadece genel (publishable) anahtar kullanılır; tüm tablo işlemleri RLS + secret_hash doğrulamalı RPC üzerinden yürür.

const SUPABASE_URL: String = "https://nrmaeuubzvywjzpscgwa.supabase.co"
const SUPABASE_PUBLISHABLE_KEY: String = "sb_publishable_X3NBjnvJ3BTyv6326QUNNA_skiUimGE"

const SEARCH_TIMEOUT_SEC: float = 12.0
const POLL_INTERVAL_SEC: float = 1.2

signal match_status_changed(text: String, remaining_sec: int)
signal match_found(match_info: Dictionary)
signal opponent_updated(opp_score: int, opp_progress: int, opp_done: bool, match_status: String)
signal match_cancelled
signal leaderboard_loaded(entries: Array)

const BOT_FALLBACKS: Array[Dictionary] = [
	{"id": "owl", "name": "Baykuş Bilge"},
	{"id": "fox", "name": "Tilki Pati"},
	{"id": "panda", "name": "Panda Pofuduk"},
	{"id": "bunny", "name": "Tavşan Zıpzıp"},
	{"id": "penguin", "name": "Penguen Buzul"},
	{"id": "cat", "name": "Kedi Pamuk"},
	{"id": "robot", "name": "Robot Zeka"},
	{"id": "dragon", "name": "Ejderha Alev"}
]

var _req_action: HTTPRequest
var _req_poll: HTTPRequest
var _req_progress: HTTPRequest
var _req_bg: HTTPRequest

var _state: String = "idle" # idle | searching_init | waiting | active | fetching_ghost
var _action_tag: String = ""
var _bg_tag: String = ""
var _progress_in_flight: bool = false
var _pending_progress: Dictionary = {}
var _poll_in_flight: bool = false

var _match_id: String = ""
var _match_seed: int = 123456
var _match_tier: String = "ilkokul"
var _search_elapsed: float = 0.0
var _search_last_sec: int = -1
var _poll_timer: float = 0.0
var _search_generation: int = 0
var _bg_queue: Array[Dictionary] = []


func _ready() -> void:
	_req_action = _make_http("ReqAction", _on_action_completed)
	_req_poll = _make_http("ReqPoll", _on_poll_completed)
	_req_progress = _make_http("ReqProgress", _on_progress_completed)
	_req_bg = _make_http("ReqBg", _on_bg_completed)


func _make_http(node_name: String, cb: Callable) -> HTTPRequest:
	var r := HTTPRequest.new()
	r.name = node_name
	r.timeout = 8.0
	add_child(r)
	r.request_completed.connect(cb)
	return r


func _headers() -> PackedStringArray:
	return PackedStringArray([
		"Content-Type: application/json",
		"apikey: " + SUPABASE_PUBLISHABLE_KEY,
		"Authorization: Bearer " + SUPABASE_PUBLISHABLE_KEY
	])


func _post_rpc(req: HTTPRequest, fn_name: String, payload: Dictionary) -> Error:
	var url: String = "%s/rest/v1/rpc/%s" % [SUPABASE_URL, fn_name]
	var body: String = JSON.stringify(payload)
	return req.request(url, _headers(), HTTPClient.METHOD_POST, body)


func _parse_json_body(response_code: int, body: PackedByteArray) -> Variant:
	if response_code < 200 or response_code >= 300:
		return null
	var txt: String = body.get_string_from_utf8()
	if txt == "":
		return null
	return JSON.parse_string(txt)


func _process(delta: float) -> void:
	if _state == "waiting":
		_search_elapsed += delta
		var rem: int = maxi(0, int(ceil(SEARCH_TIMEOUT_SEC - _search_elapsed)))
		if rem != _search_last_sec:
			_search_last_sec = rem
			match_status_changed.emit("Çevrimiçi oyuncular aranıyor…", rem)
		if _search_elapsed >= SEARCH_TIMEOUT_SEC:
			_begin_ghost_fallback()
			return
		_poll_timer += delta
		if _poll_timer >= POLL_INTERVAL_SEC and not _poll_in_flight:
			_poll_timer = 0.0
			_poll_current_match()
	elif _state == "active":
		_poll_timer += delta
		if _poll_timer >= POLL_INTERVAL_SEC and not _poll_in_flight:
			_poll_timer = 0.0
			_poll_current_match()


# ==================== PUBLIC API ====================
func is_searching() -> bool:
	return _state in ["searching_init", "waiting", "fetching_ghost"]


func start_matchmaking(tier: String) -> void:
	_search_generation += 1
	_state = "searching_init"
	_match_id = ""
	_match_tier = tier if tier in ["okul_oncesi", "ilkokul", "ortaokul", "lise"] else "ilkokul"
	_match_seed = randi_range(1000, 2000000000)
	_search_elapsed = 0.0
	_search_last_sec = int(SEARCH_TIMEOUT_SEC)
	_poll_timer = 0.0
	_poll_in_flight = false
	_pending_progress.clear()
	_req_action.cancel_request()
	_req_poll.cancel_request()

	match_status_changed.emit("Sunucuya bağlanılıyor…", int(SEARCH_TIMEOUT_SEC))
	var id: Dictionary = SaveManager.get_network_identity()
	_action_tag = "find"
	var err: Error = _post_rpc(_req_action, "arena_find_or_create_match", {
		"p_player_id": id["player_id"],
		"p_secret": id["secret"],
		"p_name": id["name"],
		"p_avatar": id["avatar"],
		"p_tier": _match_tier,
		"p_trophies": int(id["trophies"])
	})
	if err != OK:
		_emit_bot_fallback()


func cancel_matchmaking() -> void:
	_search_generation += 1
	var old_id: String = _match_id
	var was_waiting: bool = (_state == "waiting" and old_id != "")
	_state = "idle"
	_match_id = ""
	_poll_in_flight = false
	_req_action.cancel_request()
	_req_poll.cancel_request()
	if was_waiting:
		var id: Dictionary = SaveManager.get_network_identity()
		_enqueue_bg("cancel", "arena_cancel_match", {
			"p_match_id": old_id,
			"p_player_id": id["player_id"],
			"p_secret": id["secret"]
		})
	match_cancelled.emit()


func start_live_polling() -> void:
	if _match_id == "":
		return
	_state = "active"
	_poll_timer = 0.4
	_poll_in_flight = false


func stop_live_polling() -> void:
	if _state == "active":
		_state = "idle"
	_poll_in_flight = false
	_pending_progress.clear()
	_req_poll.cancel_request()


func report_progress(score: int, progress: int, done: bool, elapsed_ms: int) -> void:
	if _match_id == "":
		return
	var id: Dictionary = SaveManager.get_network_identity()
	var payload: Dictionary = {
		"p_match_id": _match_id,
		"p_player_id": id["player_id"],
		"p_secret": id["secret"],
		"p_score": clampi(score, 0, 5),
		"p_progress": clampi(progress, 0, 5),
		"p_done": done,
		"p_elapsed_ms": clampi(elapsed_ms, 0, 300000)
	}
	if _progress_in_flight:
		_pending_progress = payload
		return
	_send_progress_payload(payload)


func _send_progress_payload(payload: Dictionary) -> void:
	_progress_in_flight = true
	var err: Error = _post_rpc(_req_progress, "arena_update_progress", payload)
	if err != OK:
		_progress_in_flight = false


func submit_finished_run(tier: String, total_score: int, step_times_ms: Array) -> void:
	var id: Dictionary = SaveManager.get_network_identity()
	var clean_tier: String = tier if tier in ["okul_oncesi", "ilkokul", "ortaokul", "lise"] else "ilkokul"
	_enqueue_bg("sync", "arena_sync_player", {
		"p_player_id": id["player_id"],
		"p_secret": id["secret"],
		"p_name": id["name"],
		"p_avatar": id["avatar"],
		"p_tier": clean_tier,
		"p_trophies": int(id["trophies"]),
		"p_wins": int(id["wins"]),
		"p_draws": int(id["draws"]),
		"p_losses": int(id["losses"])
	})
	var clamped_steps: Array[int] = []
	for t in step_times_ms:
		if clamped_steps.size() >= 5:
			break
		clamped_steps.append(clampi(int(t), 500, 120000))
	_enqueue_bg("save_ghost", "arena_save_ghost", {
		"p_player_id": id["player_id"],
		"p_secret": id["secret"],
		"p_tier": clean_tier,
		"p_total_score": clampi(total_score, 0, 5),
		"p_step_times_ms": clamped_steps
	})


func sync_player_profile() -> void:
	var id: Dictionary = SaveManager.get_network_identity()
	_enqueue_bg("sync", "arena_sync_player", {
		"p_player_id": id["player_id"],
		"p_secret": id["secret"],
		"p_name": id["name"],
		"p_avatar": id["avatar"],
		"p_tier": id["tier"],
		"p_trophies": int(id["trophies"]),
		"p_wins": int(id["wins"]),
		"p_draws": int(id["draws"]),
		"p_losses": int(id["losses"])
	})


func fetch_leaderboard(limit: int = 5) -> void:
	_enqueue_bg("leaderboard", "arena_get_leaderboard", {
		"p_limit": clampi(limit, 1, 25)
	})


# ==================== INTERNAL HTTP HANDLERS ====================
func _poll_current_match() -> void:
	if _match_id == "":
		return
	var id: Dictionary = SaveManager.get_network_identity()
	_poll_in_flight = true
	var err: Error = _post_rpc(_req_poll, "arena_get_match", {
		"p_match_id": _match_id,
		"p_player_id": id["player_id"],
		"p_secret": id["secret"]
	})
	if err != OK:
		_poll_in_flight = false


func _begin_ghost_fallback() -> void:
	var old_id: String = _match_id
	_state = "fetching_ghost"
	_match_id = ""
	_poll_in_flight = false
	_req_poll.cancel_request()
	var id: Dictionary = SaveManager.get_network_identity()
	if old_id != "":
		_enqueue_bg("cancel", "arena_cancel_match", {
			"p_match_id": old_id,
			"p_player_id": id["player_id"],
			"p_secret": id["secret"]
		})
	match_status_changed.emit("Kayıtlı oyuncu eşleştiriliyor…", 0)
	_action_tag = "ghost"
	var err: Error = _post_rpc(_req_action, "arena_get_ghost", {
		"p_player_id": id["player_id"],
		"p_tier": _match_tier
	})
	if err != OK:
		_emit_bot_fallback()


func _emit_live_match(data: Dictionary) -> void:
	var opp: Variant = data.get("opponent", null)
	if typeof(opp) != TYPE_DICTIONARY:
		return
	_match_id = str(data.get("match_id", _match_id))
	_match_seed = int(data.get("seed", _match_seed))
	_match_tier = str(data.get("tier", _match_tier))
	_state = "active"
	_poll_timer = 0.6
	var opp_d: Dictionary = opp
	var opp_av: String = str(opp_d.get("avatar", "owl"))
	match_found.emit({
		"mode": "live",
		"match_id": _match_id,
		"seed": _match_seed,
		"tier": _match_tier,
		"opp_char": opp_av,
		"opp_name": str(opp_d.get("name", "Oyuncu")),
		"opp_avatar": SaveManager.get_avatar_art_for_char(opp_av),
		"opp_trophies": int(opp_d.get("trophies", 0)),
		"ghost_step_times": []
	})


func _emit_bot_fallback() -> void:
	_state = "idle"
	_match_id = ""
	var pool: Array[Dictionary] = []
	for op in BOT_FALLBACKS:
		if str(op["id"]) != SaveManager.selected_char:
			pool.append(op)
	var pick: Dictionary = pool[randi() % pool.size()] if not pool.is_empty() else BOT_FALLBACKS[0]
	var cid: String = str(pick["id"])
	match_found.emit({
		"mode": "bot",
		"match_id": "",
		"seed": randi_range(1000, 2000000000),
		"tier": _match_tier,
		"opp_char": cid,
		"opp_name": str(pick["name"]),
		"opp_avatar": SaveManager.get_avatar_art_for_char(cid),
		"opp_trophies": maxi(0, SaveManager.trophies + randi_range(-60, 60)),
		"ghost_step_times": []
	})


func _on_action_completed(_result: int, response_code: int, _headers_res: PackedStringArray, body: PackedByteArray) -> void:
	var tag: String = _action_tag
	_action_tag = ""
	var parsed: Variant = _parse_json_body(response_code, body)

	if tag == "find":
		if _state != "searching_init":
			return
		if typeof(parsed) != TYPE_DICTIONARY or not bool((parsed as Dictionary).get("ok", false)):
			_emit_bot_fallback()
			return
		var d: Dictionary = parsed
		_match_id = str(d.get("match_id", ""))
		_match_seed = int(d.get("seed", _match_seed))
		_match_tier = str(d.get("tier", _match_tier))
		if str(d.get("status", "")) == "active":
			_emit_live_match(d)
		else:
			_state = "waiting"
			_search_elapsed = 0.0
			_search_last_sec = int(SEARCH_TIMEOUT_SEC)
			_poll_timer = 0.4
			match_status_changed.emit("Çevrimiçi oyuncular aranıyor…", int(SEARCH_TIMEOUT_SEC))
	elif tag == "ghost":
		if _state != "fetching_ghost":
			return
		if typeof(parsed) == TYPE_DICTIONARY and bool((parsed as Dictionary).get("found", false)):
			var gd: Dictionary = parsed
			var g_av: String = str(gd.get("avatar", "owl"))
			var times_out: Array[int] = []
			var raw_times: Variant = gd.get("step_times_ms", [])
			if typeof(raw_times) == TYPE_ARRAY:
				for t in raw_times:
					times_out.append(int(t))
			_state = "idle"
			match_found.emit({
				"mode": "ghost",
				"match_id": "",
				"seed": randi_range(1000, 2000000000),
				"tier": _match_tier,
				"opp_char": g_av,
				"opp_name": str(gd.get("name", "Kaşif")),
				"opp_avatar": SaveManager.get_avatar_art_for_char(g_av),
				"opp_trophies": int(gd.get("trophies", 0)),
				"ghost_step_times": times_out
			})
		else:
			_emit_bot_fallback()


func _on_poll_completed(_result: int, response_code: int, _headers_res: PackedStringArray, body: PackedByteArray) -> void:
	_poll_in_flight = false
	var parsed: Variant = _parse_json_body(response_code, body)
	if typeof(parsed) != TYPE_DICTIONARY or not bool((parsed as Dictionary).get("ok", false)):
		return
	var d: Dictionary = parsed
	var st: String = str(d.get("status", ""))

	if _state == "waiting":
		if st == "active" and d.get("opponent", null) != null:
			_emit_live_match(d)
	elif _state == "active":
		opponent_updated.emit(
			int(d.get("opp_score", 0)),
			int(d.get("opp_progress", 0)),
			bool(d.get("opp_done", false)),
			st
		)


func _on_progress_completed(_result: int, response_code: int, _headers_res: PackedStringArray, body: PackedByteArray) -> void:
	_progress_in_flight = false
	var parsed: Variant = _parse_json_body(response_code, body)
	if _state == "active" and typeof(parsed) == TYPE_DICTIONARY and bool((parsed as Dictionary).get("ok", false)):
		var d: Dictionary = parsed
		opponent_updated.emit(
			int(d.get("opp_score", 0)),
			int(d.get("opp_progress", 0)),
			bool(d.get("opp_done", false)),
			str(d.get("status", "active"))
		)
	if not _pending_progress.is_empty():
		var next_p: Dictionary = _pending_progress.duplicate()
		_pending_progress.clear()
		_send_progress_payload(next_p)


func _enqueue_bg(tag: String, fn_name: String, payload: Dictionary) -> void:
	# Deduplicate leaderboard fetches
	if tag == "leaderboard":
		for item in _bg_queue:
			if str(item["tag"]) == "leaderboard":
				return
	_bg_queue.append({"tag": tag, "fn": fn_name, "payload": payload})
	_pump_bg_queue()


func _pump_bg_queue() -> void:
	if _bg_tag != "" or _bg_queue.is_empty():
		return
	var item: Dictionary = _bg_queue.pop_front()
	_bg_tag = str(item["tag"])
	var err: Error = _post_rpc(_req_bg, str(item["fn"]), item["payload"])
	if err != OK:
		var failed_tag: String = _bg_tag
		_bg_tag = ""
		if failed_tag == "leaderboard":
			leaderboard_loaded.emit([])
		_pump_bg_queue()


func _on_bg_completed(_result: int, response_code: int, _headers_res: PackedStringArray, body: PackedByteArray) -> void:
	var tag: String = _bg_tag
	_bg_tag = ""
	if tag == "leaderboard":
		var parsed: Variant = _parse_json_body(response_code, body)
		if typeof(parsed) == TYPE_ARRAY:
			leaderboard_loaded.emit(parsed as Array)
		else:
			leaderboard_loaded.emit([])
	_pump_bg_queue()
