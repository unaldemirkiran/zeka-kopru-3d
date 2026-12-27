extends Node

## ZekaKöprü 3D — Marimba SFX, 4 Katmanlı Neşeli 16 sn Fon Müziği (BGM), TTS Ses Kısma & Android Titreşim

const SAMPLE_RATE: int = 22050
const BGM_SAMPLE_RATE: int = 16000
const BGM_NORMAL_DB: float = -10.0
const BGM_DUCK_DB: float = -21.0
const POOL_SIZE: int = 6

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _streams: Dictionary = {}
var _bgm_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _voice_clip_cache: Dictionary = {}
var _tts_last_ms: int = 0
var _bgm_built: bool = false
var _bgm_generating: bool = false
var _bgm_task_id: int = -1
var _exiting: bool = false
var _duck_timer: float = 0.0
var _tr_voice_id: String = ""
var _tts_checked: bool = false


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = BGM_NORMAL_DB
	add_child(_bgm_player)
	_voice_player = AudioStreamPlayer.new()
	add_child(_voice_player)
	_build_sounds()
	call_deferred("_init_bgm")


func _process(delta: float) -> void:
	if _bgm_player == null:
		return
	if _duck_timer > 0.0:
		_duck_timer = maxf(0.0, _duck_timer - delta)
		_bgm_player.volume_db = lerpf(_bgm_player.volume_db, BGM_DUCK_DB, minf(1.0, delta * 10.0))
	else:
		_bgm_player.volume_db = lerpf(_bgm_player.volume_db, BGM_NORMAL_DB, minf(1.0, delta * 3.5))


func _exit_tree() -> void:
	_exiting = true
	if _bgm_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_bgm_task_id)
		_bgm_task_id = -1


func _init_bgm() -> void:
	if not _bgm_built and not _bgm_generating:
		_bgm_generating = true
		_bgm_task_id = WorkerThreadPool.add_task(Callable(self, "_generate_bgm_worker"))
	else:
		sync_bgm()


func _generate_bgm_worker() -> void:
	var result: Dictionary = _make_cheerful_bgm_pcm()
	if not _exiting:
		call_deferred("_on_bgm_pcm_ready", result["pcm"], int(result["sample_count"]))


func _on_bgm_pcm_ready(pcm: PackedByteArray, sample_count: int) -> void:
	if _bgm_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_bgm_task_id)
		_bgm_task_id = -1
	if _exiting:
		return
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = BGM_SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = sample_count
	wav.data = pcm
	if _bgm_player != null:
		_bgm_player.stream = wav
	_bgm_built = true
	_bgm_generating = false
	sync_bgm()


func sync_bgm() -> void:
	if _bgm_player == null or _bgm_player.stream == null:
		return
	if SaveManager.bgm_enabled and SaveManager.sound_enabled:
		if not _bgm_player.playing:
			_bgm_player.play()
	else:
		if _bgm_player.playing:
			_bgm_player.stop()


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

	_streams["rotate"] = _make_melody([
		{"f": 520.0, "f_end": 660.0, "t": 0.0, "d": 0.06, "v": 0.16, "overtone": 0.04}
	])

	_streams["tick"] = _make_melody([
		{"f": 880.0, "f_end": 820.0, "t": 0.0, "d": 0.05, "v": 0.22, "overtone": 0.03}
	])

	_streams["hero_cheer"] = _make_melody([
		{"f": 523.25, "f_end": 587.33, "t": 0.0, "d": 0.10, "v": 0.28, "overtone": 0.08},
		{"f": 659.25, "t": 0.08, "d": 0.11, "v": 0.28, "overtone": 0.08},
		{"f": 1046.5, "t": 0.16, "d": 0.24, "v": 0.30, "overtone": 0.09}
	])

	_streams["hint"] = _make_melody([
		{"f": 659.25, "t": 0.0, "d": 0.14, "v": 0.24, "overtone": 0.08},
		{"f": 880.0, "t": 0.08, "d": 0.18, "v": 0.26, "overtone": 0.08},
		{"f": 1174.66, "t": 0.16, "d": 0.24, "v": 0.24, "overtone": 0.06}
	])

	_streams["buy"] = _make_melody([
		{"f": 783.99, "t": 0.0, "d": 0.09, "v": 0.26, "overtone": 0.08},
		{"f": 1046.5, "t": 0.07, "d": 0.12, "v": 0.28, "overtone": 0.09},
		{"f": 1318.51, "t": 0.15, "d": 0.24, "v": 0.30, "overtone": 0.09}
	])

	_streams["achievement"] = _make_melody([
		{"f": 523.25, "t": 0.0, "d": 0.12, "v": 0.28, "overtone": 0.09},
		{"f": 659.25, "t": 0.08, "d": 0.12, "v": 0.28, "overtone": 0.09},
		{"f": 783.99, "t": 0.16, "d": 0.14, "v": 0.30, "overtone": 0.10},
		{"f": 1046.5, "t": 0.24, "d": 0.20, "v": 0.32, "overtone": 0.10},
		{"f": 1567.98, "t": 0.36, "d": 0.36, "v": 0.32, "overtone": 0.08}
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

	var balloon_freqs: Array[float] = [523.25, 659.25, 783.99, 1046.5]
	for i in range(balloon_freqs.size()):
		var base_f: float = balloon_freqs[i]
		_streams["balloon_%d" % i] = _make_melody([
			{"f": base_f * 0.55, "f_end": base_f * 1.45, "t": 0.0, "d": 0.065, "v": 0.32, "overtone": 0.12},
			{"f": base_f * 2.0, "t": 0.045, "d": 0.11, "v": 0.18, "overtone": 0.06}
		])

	_streams["star_0"] = _make_melody([
		{"f": 523.25, "t": 0.0, "d": 0.16, "v": 0.28, "overtone": 0.09},
		{"f": 1046.5, "t": 0.05, "d": 0.26, "v": 0.30, "overtone": 0.08}
	])
	_streams["star_1"] = _make_melody([
		{"f": 659.25, "t": 0.0, "d": 0.16, "v": 0.29, "overtone": 0.09},
		{"f": 1318.51, "t": 0.05, "d": 0.28, "v": 0.31, "overtone": 0.08}
	])
	_streams["star_2"] = _make_melody([
		{"f": 783.99, "t": 0.0, "d": 0.16, "v": 0.30, "overtone": 0.09},
		{"f": 1046.5, "t": 0.05, "d": 0.22, "v": 0.30, "overtone": 0.09},
		{"f": 1567.98, "t": 0.10, "d": 0.38, "v": 0.34, "overtone": 0.10}
	])


static func _add_synth_note(samples: PackedFloat32Array, sample_count: int, sr: int, start_t: float, dur: float, freq: float, vol: float, attack_s: float, decay_pow: float, h2: float, h3: float, trem_hz: float = 0.0) -> void:
	var start_idx: int = int(start_t * float(sr))
	var len_idx: int = int(dur * float(sr))
	if len_idx <= 0:
		return
	var att_idx: float = maxf(1.0, attack_s * float(sr))
	var inv_att: float = 1.0 / att_idx
	var inv_len: float = 1.0 / float(len_idx)
	var dphase: float = TAU * freq / float(sr)
	var cos_d: float = cos(dphase)
	var sin_d: float = sin(dphase)
	var s: float = 0.0
	var c: float = 1.0
	var use_trem: bool = trem_hz > 0.0
	var t_dphase: float = TAU * trem_hz / float(sr)
	var t_cos: float = cos(t_dphase)
	var t_sin: float = sin(t_dphase)
	var ts: float = 0.0
	var tc: float = 1.0
	var idx: int = start_idx % sample_count
	for j in range(len_idx):
		var u: float = float(j) * inv_len
		var ns: float = s * cos_d + c * sin_d
		c = c * cos_d - s * sin_d
		s = ns
		if (j & 511) == 511:
			var rn: float = 1.5 - 0.5 * (s * s + c * c)
			s *= rn
			c *= rn
		var om: float = 1.0 - u
		var dec: float = om * om if decay_pow >= 1.7 else om
		var env: float = (float(j) * inv_att if float(j) < att_idx else 1.0) * dec
		if use_trem:
			var nts: float = ts * t_cos + tc * t_sin
			tc = tc * t_cos - ts * t_sin
			ts = nts
			env *= (0.90 + 0.10 * ts)
		var sig: float = s
		if h2 != 0.0:
			sig += (2.0 * s * c) * h2
		if h3 != 0.0:
			sig += (s * (3.0 - 4.0 * s * s)) * h3
		var v: float = samples[idx] + sig * vol * env
		samples[idx] = 0.92 if v > 0.92 else (-0.92 if v < -0.92 else v)
		idx += 1
		if idx >= sample_count:
			idx = 0


static func _make_cheerful_bgm_pcm() -> Dictionary:
	# 16-second (8 bars at 120 BPM) bright, cozy Nintendo/Duolingo-style puzzle theme!
	# Layers: Warm Electric Piano Chords + Playful Marimba Melody + Bouncy Bass + Chime Sparkles
	var total_dur: float = 16.0
	var sample_count: int = int(total_dur * BGM_SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)

	# 1) Warm Electric Piano Pad Chords (8 bars, 2.0s each)
	# Cmaj7 -> Am7 -> Fmaj7 -> G6 -> Em7 -> Am7 -> Dm7 -> G7
	var chords: Array = [
		[261.63, 329.63, 392.00, 493.88],  # Bar 0: Cmaj7
		[220.00, 261.63, 329.63, 392.00],  # Bar 1: Am7
		[174.61, 220.00, 261.63, 329.63],  # Bar 2: Fmaj7
		[196.00, 246.94, 293.66, 329.63],  # Bar 3: G6
		[164.81, 246.94, 293.66, 392.00],  # Bar 4: Em7
		[220.00, 261.63, 329.63, 392.00],  # Bar 5: Am7
		[146.83, 220.00, 261.63, 349.23],  # Bar 6: Dm7
		[196.00, 246.94, 293.66, 349.23]   # Bar 7: G7
	]
	for b in range(8):
		var bt: float = float(b) * 2.0
		var ch_notes: Array = chords[b]
		for f in ch_notes:
			_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, bt, 1.95, float(f), 0.055, 0.08, 1.15, 0.16, 0.04, 3.2)

	# 2) Bouncy Warm Bass Groove (beat 1 & beat 3 + cute 5th pickup)
	var bass_roots: Array[float] = [130.81, 110.00, 87.31, 98.00, 164.81, 110.00, 146.83, 98.00]
	var bass_fifths: Array[float] = [196.00, 164.81, 130.81, 146.83, 123.47, 164.81, 110.00, 146.83]
	for b in range(8):
		var bt: float = float(b) * 2.0
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, bt + 0.00, 0.45, bass_roots[b], 0.14, 0.015, 1.9, 0.25, 0.0)
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, bt + 0.75, 0.30, bass_fifths[b], 0.10, 0.015, 2.0, 0.22, 0.0)
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, bt + 1.00, 0.45, bass_roots[b], 0.12, 0.015, 1.9, 0.25, 0.0)
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, bt + 1.50, 0.38, bass_fifths[b], 0.11, 0.015, 1.8, 0.20, 0.0)

	# 3) Catchy, Uplifting Marimba Lead Melody (8 bars, joyful question & answer phrasing!)
	# Note freqs: C5=523.25, D5=587.33, E5=659.25, F5=698.46, G5=783.99, A5=880.0, B5=987.77, C6=1046.5
	var melody: Array = [
		# Bar 0 (C): cheerful greeting motif
		[0.00, 0.38, 523.25], [0.25, 0.35, 659.25], [0.50, 0.45, 783.99], [1.00, 0.42, 659.25], [1.50, 0.42, 880.00], [1.75, 0.30, 783.99],
		# Bar 1 (Am): gentle playful answer
		[2.00, 0.45, 659.25], [2.50, 0.38, 523.25], [3.00, 0.45, 587.33], [3.50, 0.42, 659.25],
		# Bar 2 (F): uplifting leap
		[4.00, 0.40, 698.46], [4.25, 0.35, 783.99], [4.50, 0.48, 880.00], [5.00, 0.42, 783.99], [5.50, 0.42, 698.46],
		# Bar 3 (G): smiling turnaround
		[6.00, 0.42, 659.25], [6.50, 0.40, 587.33], [7.00, 0.55, 783.99], [7.50, 0.42, 587.33],
		# Bar 4 (Em): bright B-section sparkle
		[8.00, 0.38, 783.99], [8.25, 0.35, 880.00], [8.50, 0.48, 987.77], [9.00, 0.42, 783.99], [9.50, 0.42, 659.25],
		# Bar 5 (Am): joyful bounce high C
		[10.00, 0.42, 880.00], [10.50, 0.45, 1046.50], [11.00, 0.42, 880.00], [11.50, 0.42, 783.99],
		# Bar 6 (Dm): warm stepwise descent
		[12.00, 0.40, 698.46], [12.50, 0.38, 659.25], [13.00, 0.42, 587.33], [13.50, 0.42, 659.25],
		# Bar 7 (G): playful cadence home
		[14.00, 0.40, 783.99], [14.50, 0.38, 659.25], [15.00, 0.42, 587.33], [15.50, 0.42, 659.25]
	]
	for mn in melody:
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, float(mn[0]), float(mn[1]), float(mn[2]), 0.145, 0.010, 2.2, 0.24, 0.05)

	# 4) Delicate Bell Sparkles on key bar starts + Soft Wooden Click Pulse on off-beats
	var bells: Array = [[0.0, 1046.5], [4.0, 1318.51], [8.0, 1567.98], [12.0, 1174.66]]
	for bl in bells:
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, float(bl[0]), 0.65, float(bl[1]), 0.055, 0.006, 2.8, 0.10, 0.0)

	for step_i in range(32):
		var t_beat: float = float(step_i) * 0.5 + 0.25
		_add_synth_note(samples, sample_count, BGM_SAMPLE_RATE, t_beat, 0.045, 1480.0 if (step_i % 2 == 0) else 1240.0, 0.025, 0.003, 3.2, 0.0, 0.0)

	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	for i in range(sample_count):
		var s: int = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		pcm.encode_s16(i * 2, s)

	return {"pcm": pcm, "sample_count": sample_count}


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


func _vibrate(ms: int) -> void:
	if not SaveManager.haptics_enabled:
		return
	if OS.has_feature("android") or OS.has_feature("ios"):
		Input.vibrate_handheld(ms)


func play_tile_tap(slot_idx: int = 0) -> void:
	_play("tile_%d" % (slot_idx % 6))
	_vibrate(12)


func play_footstep(step_idx: int = 0) -> void:
	_play("step_%d" % (step_idx % 6))


func play_delete() -> void:
	_play("delete")
	_vibrate(10)


func play_ui_click() -> void:
	_play("click")


func play_rotate() -> void:
	_play("rotate")
	_vibrate(10)


func play_tick() -> void:
	_play("tick")


func play_hero_cheer() -> void:
	_play("hero_cheer")
	_vibrate(22)


func play_hint() -> void:
	_play("hint")
	_vibrate(18)


func play_buy() -> void:
	_play("buy")
	_vibrate(28)


func play_achievement() -> void:
	_play("achievement")
	_vibrate(40)


func play_wobble() -> void:
	_play("wobble")
	_vibrate(45)


func play_bridge_success() -> void:
	_play("success")
	_vibrate(25)


func play_combo(combo_level: int) -> void:
	var cl: int = clampi(combo_level, 2, 5)
	_play("combo_%d" % cl)
	_vibrate(30)


func play_bonus_coin() -> void:
	_play("bonus_coin")


func play_level_win() -> void:
	_play("win")
	_vibrate(45)


func play_balloon_pop(idx: int = 0) -> void:
	_play("balloon_%d" % posmod(idx, 4))
	_vibrate(16)


func play_star_pop(star_idx: int = 0) -> void:
	_play("star_%d" % clampi(star_idx, 0, 2))
	_vibrate(20)


static func _sanitize_tts_text(raw: String) -> String:
	var s: String = raw.replace("💰", " altın ").replace("🪙", " altın ").replace("•", ", ").replace("×", " çarpı ")
	s = s.replace("✓", "").replace("★", "").replace("☆", "")
	var out: String = ""
	for i in range(s.length()):
		var cp: int = s.unicode_at(i)
		if cp >= 0x2600 or cp == 0xFE0F or cp == 0x200D:
			continue
		out += s.substr(i, 1)
	while out.find("  ") != -1:
		out = out.replace("  ", " ")
	return out.strip_edges()


func speak_clip_or_tr(clip_id: String, fallback_text: String) -> void:
	if not SaveManager.voice_enabled:
		return
	if clip_id != "":
		var stream: AudioStream = null
		if _voice_clip_cache.has(clip_id):
			var cached: Variant = _voice_clip_cache[clip_id]
			if cached is AudioStream:
				stream = cached as AudioStream
		else:
			for ext in [".ogg", ".wav"]:
				var path: String = "res://assets/audio/voice/%s%s" % [clip_id, ext]
				if ResourceLoader.exists(path):
					var loaded: Resource = load(path)
					if loaded is AudioStream:
						stream = loaded as AudioStream
						break
			_voice_clip_cache[clip_id] = stream
		if stream != null and _voice_player != null:
			if DisplayServer.tts_is_speaking():
				DisplayServer.tts_stop()
			_duck_timer = maxf(1.6, stream.get_length() + 0.3)
			if SaveManager.sound_enabled:
				_voice_player.stream = stream
				_voice_player.play()
			return
	speak_tr(fallback_text)


func speak_tr(text: String) -> void:
	if not SaveManager.voice_enabled:
		return
	var clean: String = _sanitize_tts_text(text)
	if clean == "":
		return
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _tts_last_ms < 250:
		return
	_tts_last_ms = now_ms
	if not _tts_checked:
		_tts_checked = true
		_detect_tr_voice()
	if _tr_voice_id == "":
		return
	if _voice_player != null and _voice_player.playing:
		_voice_player.stop()
	_duck_timer = clampf(float(clean.length()) * 0.085, 1.4, 4.5)
	if DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()
	DisplayServer.tts_speak(clean, _tr_voice_id, 90, 1.08, 0.95, 0, false)
