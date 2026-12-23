extends Node

## Köprü Kur 3D — Önceden Üretilmiş Marimba WAV Ses Efektleri + Kombo & Bonus + Türkçe TTS

const SAMPLE_RATE: int = 22050
const POOL_SIZE: int = 6

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _streams: Dictionary = {}
var _tr_voice_id: String = ""
var _tts_checked: bool = false


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_build_sounds()


func _detect_tr_voice() -> void:
	var voices: PackedStringArray = DisplayServer.tts_get_voices_for_language("tr")
	if voices.size() > 0:
		_tr_voice_id = voices[0]


func _build_sounds() -> void:
	var tile_freqs: Array[float] = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
	for i in range(tile_freqs.size()):
		_streams["tile_%d" % i] = _make_melody([
			{"f": tile_freqs[i], "t": 0.0, "d": 0.14, "v": 0.34, "overtone": 0.10}
		])

	var step_freqs: Array[float] = [440.0, 493.88, 523.25, 587.33, 659.25, 783.99]
	for i in range(step_freqs.size()):
		_streams["step_%d" % i] = _make_melody([
			{"f": step_freqs[i], "f_end": step_freqs[i] * 1.14, "t": 0.0, "d": 0.09, "v": 0.25, "overtone": 0.05}
		])

	_streams["delete"] = _make_melody([
		{"f": 340.0, "f_end": 205.0, "t": 0.0, "d": 0.09, "v": 0.26, "overtone": 0.04}
	])

	_streams["click"] = _make_melody([
		{"f": 620.0, "f_end": 750.0, "t": 0.0, "d": 0.055, "v": 0.18, "overtone": 0.04}
	])

	_streams["hint"] = _make_melody([
		{"f": 659.25, "t": 0.0, "d": 0.14, "v": 0.24, "overtone": 0.08},
		{"f": 880.0, "t": 0.08, "d": 0.18, "v": 0.26, "overtone": 0.08},
		{"f": 1174.66, "t": 0.16, "d": 0.24, "v": 0.24, "overtone": 0.06}
	])

	_streams["wobble"] = _make_melody([
		{"f": 270.0, "f_end": 195.0, "t": 0.0, "d": 0.13, "v": 0.28, "overtone": 0.05},
		{"f": 220.0, "f_end": 168.0, "t": 0.11, "d": 0.17, "v": 0.24, "overtone": 0.05}
	])

	_streams["success"] = _make_melody([
		{"f": 523.25, "t": 0.0, "d": 0.16, "v": 0.28, "overtone": 0.09},
		{"f": 659.25, "t": 0.06, "d": 0.18, "v": 0.28, "overtone": 0.09},
		{"f": 783.99, "t": 0.12, "d": 0.22, "v": 0.30, "overtone": 0.09},
		{"f": 1046.5, "t": 0.19, "d": 0.34, "v": 0.30, "overtone": 0.08}
	])

	# Kombo yükselen akorları (x2..x5)
	for lvl in range(2, 6):
		var mult: float = pow(1.06, float(lvl - 2))
		_streams["combo_%d" % lvl] = _make_melody([
			{"f": 587.33 * mult, "t": 0.0, "d": 0.12, "v": 0.28, "overtone": 0.10},
			{"f": 783.99 * mult, "t": 0.07, "d": 0.14, "v": 0.28, "overtone": 0.10},
			{"f": 1046.5 * mult, "t": 0.14, "d": 0.20, "v": 0.30, "overtone": 0.10},
			{"f": 1318.5 * mult, "t": 0.22, "d": 0.34, "v": 0.32, "overtone": 0.09}
		])

	_streams["bonus_coin"] = _make_melody([
		{"f": 987.77, "t": 0.0, "d": 0.08, "v": 0.26, "overtone": 0.08},
		{"f": 1318.51, "t": 0.06, "d": 0.24, "v": 0.28, "overtone": 0.08}
	])

	_streams["win"] = _make_melody([
		{"f": 523.25, "t": 0.0, "d": 0.14, "v": 0.28, "overtone": 0.09},
		{"f": 659.25, "t": 0.10, "d": 0.14, "v": 0.28, "overtone": 0.09},
		{"f": 783.99, "t": 0.20, "d": 0.14, "v": 0.30, "overtone": 0.09},
		{"f": 1046.5, "t": 0.31, "d": 0.26, "v": 0.32, "overtone": 0.10},
		{"f": 880.0, "t": 0.48, "d": 0.13, "v": 0.28, "overtone": 0.08},
		{"f": 1046.5, "t": 0.61, "d": 0.44, "v": 0.34, "overtone": 0.10}
	])


func _make_melody(notes: Array) -> AudioStreamWAV:
	var max_end: float = 0.0
	for n in notes:
		var end_t: float = float(n["t"]) + float(n["d"])
		if end_t > max_end:
			max_end = end_t
	var sample_count: int = int(ceil((max_end + 0.04) * SAMPLE_RATE))
	var samples := PackedFloat32Array()
	samples.resize(sample_count)

	for n in notes:
		var start_idx: int = int(float(n["t"]) * SAMPLE_RATE)
		var dur: float = float(n["d"])
		var len_idx: int = int(dur * SAMPLE_RATE)
		var f0: float = float(n["f"])
		var f1: float = float(n.get("f_end", f0))
		var vol: float = float(n.get("v", 0.25))
		var overtone: float = float(n.get("overtone", 0.06))
		var phase: float = 0.0
		for j in range(len_idx):
			var idx: int = start_idx + j
			if idx >= sample_count:
				break
			var u: float = float(j) / float(max(1, len_idx))
			var freq: float = lerpf(f0, f1, u)
			phase += TAU * freq / float(SAMPLE_RATE)
			var attack: float = minf(1.0, float(j) / (0.008 * SAMPLE_RATE))
			var decay: float = pow(maxf(0.0, 1.0 - u), 1.8)
			var env: float = attack * decay
			var sig: float = sin(phase) * vol + sin(phase * 2.0) * overtone
			samples[idx] = clampf(samples[idx] + sig * env, -0.95, 0.95)

	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	for i in range(sample_count):
		var s: int = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		pcm.encode_s16(i * 2, s)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = pcm
	return wav


func _play(key: String) -> void:
	if not SaveManager.sound_enabled or not _streams.has(key):
		return
	var p: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % POOL_SIZE
	p.stream = _streams[key]
	p.play()


func play_tile_tap(slot_idx: int = 0) -> void:
	_play("tile_%d" % (slot_idx % 6))


func play_footstep(step_idx: int = 0) -> void:
	_play("step_%d" % (step_idx % 6))


func play_delete() -> void:
	_play("delete")


func play_ui_click() -> void:
	_play("click")


func play_hint() -> void:
	_play("hint")


func play_wobble() -> void:
	_play("wobble")


func play_bridge_success() -> void:
	_play("success")


func play_combo(combo_level: int) -> void:
	var cl: int = clampi(combo_level, 2, 5)
	_play("combo_%d" % cl)


func play_bonus_coin() -> void:
	_play("bonus_coin")


func play_level_win() -> void:
	_play("win")


func speak_tr(text: String) -> void:
	if not SaveManager.voice_enabled:
		return
	if not _tts_checked:
		_tts_checked = true
		_detect_tr_voice()
	if _tr_voice_id == "":
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, _tr_voice_id, 90, 1.08, 0.95, 0, false)
