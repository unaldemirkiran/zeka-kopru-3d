class_name HomeHero3D
extends Node3D

## ZekaKöprü 3D — Ana Menü Canlı Animasyonlu 3D Karakter & Ada Vitrini
## Seçili 3D karakteri ve mağaza aksesuarını neşeli animasyonlar, parıltılar ve dokunma tepkisiyle sergiler!

var character_id: String = "fox"
var accessory_id: String = "none"

var _world_env: WorldEnvironment
var _sky_mat: ProceduralSkyMaterial
var _camera: Camera3D
var _island_root: Node3D
var _hero_root: Node3D
var _hero_tail: Node3D
var _hero_ear_l: Node3D
var _hero_ear_r: Node3D
var _hero_wing_l: Node3D
var _hero_wing_r: Node3D
var _hero_arm_l: Node3D
var _hero_arm_r: Node3D
var _hero_eye_l: MeshInstance3D
var _hero_eye_r: MeshInstance3D
var _hero_acc_root: Node3D
var _hero_halo: Node3D
var _hero_cape: Node3D

var _clouds: Array[Dictionary] = []
var _floaters: Array[Dictionary] = []
var _butterfly: Node3D
var _particles_root: Node3D
var _particles: Array[Dictionary] = []

var _time: float = 0.0
var _jump_timer: float = 0.0
var _built_once: bool = false
var _sky_top_target: Color = Color("#12B886")
var _sky_hor_target: Color = Color("#C3FAE8")
var _grass_mat: StandardMaterial3D


func set_active(active: bool) -> void:
	set_process(active)


func _ready() -> void:
	_build_env()
	_build_island()
	_build_decor()
	_particles_root = Node3D.new()
	add_child(_particles_root)
	rebuild_hero(character_id, accessory_id)


func _build_env() -> void:
	_world_env = WorldEnvironment.new()
	var env := Environment.new()
	_sky_mat = ProceduralSkyMaterial.new()
	_sky_mat.sky_top_color = _sky_top_target
	_sky_mat.sky_horizon_color = _sky_hor_target
	_sky_mat.ground_horizon_color = _sky_hor_target
	_sky_mat.ground_bottom_color = _sky_top_target.darkened(0.25)
	var sky := Sky.new()
	sky.sky_material = _sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.98, 0.98, 1.0)
	env.ambient_light_energy = 0.88
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_world_env.environment = env
	add_child(_world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
	sun.light_color = Color(1.0, 0.98, 0.92)
	sun.light_energy = 1.15
	add_child(sun)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18.0, -140.0, 0.0)
	rim.light_color = Color(0.85, 0.95, 1.0)
	rim.light_energy = 0.42
	add_child(rim)

	_camera = Camera3D.new()
	_camera.fov = 44.0
	_camera.position = Vector3(0.0, 1.85, 4.55)
	_camera.current = true
	add_child(_camera)
	_camera.look_at(Vector3(0.0, 0.88, 0.0), Vector3.UP)


func _build_island() -> void:
	_island_root = Node3D.new()
	add_child(_island_root)

	# Floating rounded diorama pedestal
	var dirt := _add_cyl(_island_root, Vector3(0.0, -0.58, 0.0), 1.72, 1.15, 0.96, _mat(Color("#9C6644"), 0.85, 0.0))
	(dirt.mesh as CylinderMesh).radial_segments = 24
	_grass_mat = _mat(Color("#51CF66"), 0.65, 0.0)
	var top := _add_cyl(_island_root, Vector3(0.0, -0.08, 0.0), 1.84, 1.78, 0.24, _grass_mat)
	(top.mesh as CylinderMesh).radial_segments = 24

	# Cute mini flowers & golden star cubes around hero
	var flower_specs := [
		{"p": Vector3(-1.18, 0.04, 0.35), "c": Color("#FF6B8B")},
		{"p": Vector3(-0.92, 0.04, -0.62), "c": Color("#FFE066")},
		{"p": Vector3(1.15, 0.04, 0.28), "c": Color("#74C0FC")},
		{"p": Vector3(0.95, 0.04, -0.58), "c": Color("#DA77F2")}
	]
	for fs in flower_specs:
		var fn := Node3D.new()
		fn.position = fs["p"]
		_add_cyl(fn, Vector3(0, 0.12, 0), 0.03, 0.03, 0.24, _mat(Color("#2B8A3E"), 0.8, 0.0))
		_add_sphere(fn, Vector3(0, 0.26, 0), Vector3(0.14, 0.08, 0.14), _mat(fs["c"], 0.45, 0.0))
		_island_root.add_child(fn)

	# Mini floating Z-E-K-A colorful star blocks orbiting gently in background
	var orb_cols: Array[Color] = [Color("#FFE066"), Color("#FF6B8B"), Color("#4DABF7"), Color("#63E6BE")]
	for i in range(4):
		var fl := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.24, 0.24, 0.24)
		fl.mesh = bm
		fl.material_override = _unlit_mat(orb_cols[i])
		add_child(fl)
		_floaters.append({
			"node": fl,
			"angle": TAU * float(i) / 4.0,
			"rad": 2.05 + float(i % 2) * 0.25,
			"base_y": 1.15 + float(i % 2) * 0.45
		})


func _build_decor() -> void:
	# Soft drifting clouds
	var cloud_mat := _mat(Color(1.0, 1.0, 1.0, 0.94), 0.92, 0.0)
	for spec in [
		{"p": Vector3(-2.8, 2.35, -3.5), "s": 0.62, "spd": 0.28},
		{"p": Vector3(2.4, 2.60, -4.2), "s": 0.74, "spd": 0.22}
	]:
		var cn := Node3D.new()
		cn.position = spec["p"]
		cn.scale = Vector3.ONE * float(spec["s"])
		_add_sphere(cn, Vector3(-0.55, 0, 0), Vector3(0.48, 0.36, 0.42), cloud_mat)
		_add_sphere(cn, Vector3(0.0, 0.18, 0), Vector3(0.62, 0.48, 0.50), cloud_mat)
		_add_sphere(cn, Vector3(0.55, 0.02, 0), Vector3(0.45, 0.34, 0.40), cloud_mat)
		add_child(cn)
		_clouds.append({"node": cn, "spd": float(spec["spd"]), "by": spec["p"].y})

	# Playful butterfly
	_butterfly = Node3D.new()
	var bf_mat := _unlit_mat(Color("#FFE066"))
	for dir in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(0.24, 0.03, 0.18)
		wing.mesh = wm
		wing.position = Vector3(dir * 0.13, 0.0, 0.0)
		wing.material_override = bf_mat
		_butterfly.add_child(wing)
	add_child(_butterfly)


func set_palette(sky_top: Color, sky_horizon: Color, grass_col: Color) -> void:
	_sky_top_target = sky_top
	_sky_hor_target = sky_horizon
	if _grass_mat != null:
		_grass_mat.albedo_color = grass_col


func trigger_joy_jump() -> void:
	_jump_timer = 0.85
	var cols: Array[Color] = ShopData.get_trail_colors(SaveManager.equipped_trail)
	for i in range(18):
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * randf_range(0.10, 0.18)
		mi.mesh = bm
		mi.position = Vector3(0.0, 1.05, 0.0)
		mi.material_override = _unlit_mat(cols[i % cols.size()])
		_particles_root.add_child(mi)
		var a: float = TAU * float(i) / 18.0 + randf_range(-0.2, 0.2)
		var spd: float = randf_range(1.4, 3.0)
		_particles.append({
			"node": mi,
			"vel": Vector3(cos(a) * spd, randf_range(1.8, 3.8), sin(a) * spd * 0.7),
			"life": randf_range(0.55, 1.05),
			"spin": Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8))
		})


func rebuild_hero(new_char: String, new_acc: String) -> void:
	if _built_once and new_char == character_id and new_acc == accessory_id and _hero_root != null:
		return
	_built_once = true
	character_id = new_char
	accessory_id = new_acc
	if _hero_root != null:
		_hero_root.queue_free()
	_hero_tail = null
	_hero_ear_l = null
	_hero_ear_r = null
	_hero_wing_l = null
	_hero_wing_r = null
	_hero_arm_l = null
	_hero_arm_r = null
	_hero_eye_l = null
	_hero_eye_r = null
	_hero_halo = null
	_hero_cape = null

	_hero_root = Node3D.new()
	_hero_root.position = Vector3(0.0, 0.04, 0.0)
	_hero_root.scale = Vector3.ONE * 1.08
	add_child(_hero_root)

	match character_id:
		"panda": _build_panda(_hero_root)
		"bunny": _build_bunny(_hero_root)
		"owl": _build_owl(_hero_root)
		"penguin": _build_penguin(_hero_root)
		"cat": _build_cat(_hero_root)
		"robot": _build_robot(_hero_root)
		"dragon": _build_dragon(_hero_root)
		_: _build_fox(_hero_root)

	_add_hero_charm(_hero_root, character_id)
	_build_accessory()


func _get_head_y() -> float:
	match character_id:
		"owl": return 1.26
		"penguin": return 1.18
		"robot": return 1.44
		"dragon": return 1.48
		"panda": return 1.50
		_: return 1.44


func _build_accessory() -> void:
	_hero_acc_root = Node3D.new()
	_hero_root.add_child(_hero_acc_root)
	var hy: float = _get_head_y()
	match accessory_id:
		"crown":
			var gold := _mat(Color("#FFD43B"), 0.22, 0.72)
			var ruby := _unlit_mat(Color("#FF595E"))
			_add_cyl(_hero_acc_root, Vector3(0, hy + 0.05, 0), 0.26, 0.23, 0.16, gold)
			for i in range(4):
				var a: float = TAU * float(i) / 4.0 + PI * 0.25
				_add_cone(_hero_acc_root, Vector3(cos(a) * 0.20, hy + 0.20, sin(a) * 0.20), 0.08, 0.18, gold)
			_add_sphere(_hero_acc_root, Vector3(0, hy + 0.08, 0.24), Vector3(0.06, 0.06, 0.05), ruby)
		"wizard":
			var purp := _mat(Color("#5F3DC4"), 0.55, 0.08)
			var gold := _unlit_mat(Color("#FFE066"))
			_add_cyl(_hero_acc_root, Vector3(0, hy + 0.02, 0), 0.44, 0.44, 0.06, purp)
			_add_cyl(_hero_acc_root, Vector3(0, hy + 0.08, 0), 0.27, 0.28, 0.08, gold)
			_add_cone(_hero_acc_root, Vector3(0, hy + 0.36, 0), 0.27, 0.56, purp)
		"glasses":
			var ey: float = 0.96 if character_id == "owl" else (1.06 if character_id == "penguin" else 1.12)
			var ez: float = 0.41 if character_id == "dragon" else 0.38
			var frame := _mat(Color("#1F2D3D"), 0.3, 0.35)
			var lens := _unlit_mat(Color("#4DABF7"))
			for sx in [-0.16, 0.16]:
				var fr := MeshInstance3D.new()
				var fm := BoxMesh.new(); fm.size = Vector3(0.22, 0.14, 0.05)
				fr.mesh = fm; fr.position = Vector3(sx, ey, ez); fr.material_override = frame
				_hero_acc_root.add_child(fr)
				var ln := MeshInstance3D.new()
				var lm := BoxMesh.new(); lm.size = Vector3(0.17, 0.09, 0.06)
				ln.mesh = lm; ln.position = Vector3(sx, ey, ez + 0.01); ln.material_override = lens
				_hero_acc_root.add_child(ln)
		"cape":
			_hero_cape = Node3D.new()
			_hero_cape.position = Vector3(0, 0.78, -0.26)
			var cm := MeshInstance3D.new()
			var cbm := BoxMesh.new(); cbm.size = Vector3(0.68, 0.74, 0.08)
			cm.mesh = cbm; cm.position = Vector3(0, -0.34, -0.10); cm.rotation_degrees = Vector3(16.0, 0.0, 0.0)
			cm.material_override = _mat(Color("#E03131"), 0.55, 0.05)
			_hero_cape.add_child(cm)
			_hero_acc_root.add_child(_hero_cape)
		"grad_cap":
			var navy := _mat(Color("#1E293B"), 0.55, 0.05)
			var gold := _unlit_mat(Color("#FFD43B"))
			_add_cyl(_hero_acc_root, Vector3(0, hy + 0.04, 0), 0.26, 0.28, 0.14, navy)
			var board := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.64, 0.06, 0.64)
			board.mesh = bm; board.position = Vector3(0, hy + 0.14, 0); board.rotation_degrees = Vector3(0, 45, 0)
			board.material_override = navy
			_hero_acc_root.add_child(board)
			_add_cyl(_hero_acc_root, Vector3(0.28, hy + 0.02, 0.14), 0.03, 0.03, 0.24, gold)
		"halo":
			_hero_halo = Node3D.new()
			_hero_halo.position = Vector3(0, hy + 0.34, 0)
			var hm := MeshInstance3D.new()
			var tm := TorusMesh.new(); tm.inner_radius = 0.24; tm.outer_radius = 0.33
			hm.mesh = tm; hm.material_override = _unlit_mat(Color("#FFE066"))
			_hero_halo.add_child(hm)
			_hero_acc_root.add_child(_hero_halo)


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_time += dt

	if _sky_mat != null:
		_sky_mat.sky_top_color = _sky_mat.sky_top_color.lerp(_sky_top_target, minf(1.0, dt * 5.0))
		_sky_mat.sky_horizon_color = _sky_mat.sky_horizon_color.lerp(_sky_hor_target, minf(1.0, dt * 5.0))
		_sky_mat.ground_horizon_color = _sky_mat.sky_horizon_color
		_sky_mat.ground_bottom_color = _sky_mat.sky_top_color.darkened(0.22)

	for c in _clouds:
		var n: Node3D = c["node"]
		n.position.x += float(c["spd"]) * dt
		n.position.y = float(c["by"]) + sin(_time * 1.1 + n.position.z) * 0.08
		if n.position.x > 4.6:
			n.position.x = -4.6

	for fl in _floaters:
		var n: Node3D = fl["node"]
		var a: float = float(fl["angle"]) + _time * 0.55
		var rad: float = float(fl["rad"])
		n.position = Vector3(cos(a) * rad, float(fl["base_y"]) + sin(_time * 2.2 + a) * 0.14, -1.55 - absf(sin(a)) * 0.65)
		n.rotation = Vector3(_time * 0.9, _time * 1.4, 0.0)

	if _butterfly != null:
		_butterfly.position = Vector3(1.15 + sin(_time * 1.5) * 0.45, 1.85 + cos(_time * 2.8) * 0.18, -0.35 + cos(_time * 1.3) * 0.30)
		var flap: float = sin(_time * 20.0) * 0.65
		(_butterfly.get_child(0) as Node3D).rotation.z = flap
		(_butterfly.get_child(1) as Node3D).rotation.z = -flap

	if _hero_root != null:
		if _jump_timer > 0.0:
			_jump_timer = maxf(0.0, _jump_timer - dt)
			var u: float = 1.0 - (_jump_timer / 0.85)
			_hero_root.position.y = 0.04 + sin(u * PI) * 0.85
			_hero_root.rotation_degrees = Vector3(0.0, u * 360.0, 0.0)
			if u > 0.82:
				var sq: float = sin(((u - 0.82) / 0.18) * PI) * 0.14
				_hero_root.scale = Vector3(1.0 + sq, 1.0 - sq * 1.15, 1.0 + sq) * 1.08
			else:
				var st: float = sin(u * PI) * 0.12
				_hero_root.scale = Vector3(1.0 - st * 0.6, 1.0 + st, 1.0 - st * 0.6) * 1.08
		else:
			_hero_root.position.y = 0.04 + absf(sin(_time * 3.0)) * 0.10
			_hero_root.rotation_degrees = Vector3(0.0, sin(_time * 1.35) * 20.0, 0.0)
			var s_idle: float = sin(_time * 3.0) * 0.032
			_hero_root.scale = Vector3(1.0 - s_idle, 1.0 + s_idle * 1.35, 1.0 - s_idle) * 1.08

		if _hero_tail != null:
			_hero_tail.rotation.y = sin(_time * 7.0) * 0.42
		if _hero_wing_l != null and _hero_wing_r != null:
			var wf: float = sin(_time * (18.0 if _jump_timer > 0.0 else 4.2)) * (0.55 if _jump_timer > 0.0 else 0.18)
			_hero_wing_l.rotation.z = wf
			_hero_wing_r.rotation.z = -wf
		if _hero_arm_l != null and _hero_arm_r != null:
			if _jump_timer > 0.0:
				_hero_arm_l.rotation.z = -2.35 + sin(_time * 22.0) * 0.25
				_hero_arm_r.rotation.z = 2.35 - sin(_time * 22.0) * 0.25
			else:
				var wave_t: float = fmod(_time, 4.8)
				_hero_arm_l.rotation.z = -0.14 - sin(_time * 3.0) * 0.08
				if wave_t < 1.4:
					_hero_arm_r.rotation.z = 2.15 + sin(_time * 14.0) * 0.32
				else:
					_hero_arm_r.rotation.z = 0.14 + sin(_time * 3.0) * 0.08
		if _hero_ear_l != null and _hero_ear_r != null and character_id == "bunny":
			var eb: float = sin(_time * 5.8) * 0.12
			_hero_ear_l.rotation.x = eb
			_hero_ear_r.rotation.x = -eb
		if _hero_halo != null:
			_hero_halo.position.y = _get_head_y() + 0.34 + sin(_time * 4.2) * 0.06
			_hero_halo.rotation.y += dt * 1.8
		if _hero_cape != null:
			_hero_cape.rotation.x = sin(_time * 4.5) * 0.14
		var blink: bool = fmod(_time, 3.6) > 3.45
		if _hero_eye_l != null and _hero_eye_r != null:
			var sy: float = 0.015 if blink else (0.045 if character_id == "panda" else 0.075)
			_hero_eye_l.scale.y = sy
			_hero_eye_r.scale.y = sy

	for i in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[i]
		p["life"] = float(p["life"]) - dt
		var node: MeshInstance3D = p["node"]
		if float(p["life"]) <= 0.0:
			node.queue_free()
			_particles.remove_at(i)
			continue
		var vel: Vector3 = p["vel"]
		vel.y -= 6.5 * dt
		p["vel"] = vel
		node.position += vel * dt
		node.rotation += (p["spin"] as Vector3) * dt
		if float(p["life"]) < 0.3:
			node.scale = Vector3.ONE * maxf(0.01, float(p["life"]) / 0.3)


# ==================== 8 PROCEDURAL HERO MODELS ====================
func _build_fox(root: Node3D) -> void:
	var orange := _mat(Color("#F26419"), 0.62, 0.0)
	var cream := _mat(Color("#FFF5E6"), 0.72, 0.0)
	var dark := _mat(Color("#2B2D42"), 0.5, 0.0)
	var scarf := _mat(Color("#E63946"), 0.55, 0.0)
	_add_sphere(root, Vector3(0, 0.44, 0), Vector3(0.38, 0.44, 0.34), orange)
	_add_sphere(root, Vector3(0, 0.42, 0.14), Vector3(0.24, 0.28, 0.22), cream)
	_add_cyl(root, Vector3(0, 0.78, 0), 0.34, 0.36, 0.14, scarf)
	_add_sphere(root, Vector3(-0.16, 0.09, 0.06), Vector3(0.14, 0.09, 0.18), dark)
	_add_sphere(root, Vector3(0.16, 0.09, 0.06), Vector3(0.14, 0.09, 0.18), dark)
	_add_sphere(root, Vector3(0, 1.08, 0), Vector3(0.46, 0.38, 0.40), orange)
	_add_sphere(root, Vector3(-0.22, 0.98, 0.20), Vector3(0.22, 0.16, 0.18), cream)
	_add_sphere(root, Vector3(0.22, 0.98, 0.20), Vector3(0.22, 0.16, 0.18), cream)
	_add_sphere(root, Vector3(0, 0.99, 0.39), Vector3(0.08, 0.06, 0.07), dark)
	_hero_eye_l = _add_sphere(root, Vector3(-0.16, 1.12, 0.34), Vector3(0.065, 0.075, 0.05), dark)
	_hero_eye_r = _add_sphere(root, Vector3(0.16, 1.12, 0.34), Vector3(0.065, 0.075, 0.05), dark)
	_hero_ear_l = Node3D.new(); _hero_ear_l.position = Vector3(-0.28, 1.38, 0); _add_cone(_hero_ear_l, Vector3(0, 0.20, 0), 0.16, 0.42, orange); root.add_child(_hero_ear_l)
	_hero_ear_r = Node3D.new(); _hero_ear_r.position = Vector3(0.28, 1.38, 0); _add_cone(_hero_ear_r, Vector3(0, 0.20, 0), 0.16, 0.42, orange); root.add_child(_hero_ear_r)
	_hero_tail = Node3D.new(); _hero_tail.position = Vector3(0, 0.36, -0.32)
	_add_sphere(_hero_tail, Vector3(0, 0.16, -0.26), Vector3(0.18, 0.20, 0.36), orange)
	_add_sphere(_hero_tail, Vector3(0, 0.26, -0.52), Vector3(0.13, 0.13, 0.16), cream)
	root.add_child(_hero_tail)


func _build_panda(root: Node3D) -> void:
	var white := _mat(Color("#FFFFFF"), 0.72, 0.0)
	var black := _mat(Color("#2B2D42"), 0.55, 0.0)
	var green := _mat(Color("#40C057"), 0.55, 0.0)
	_add_sphere(root, Vector3(0, 0.45, 0), Vector3(0.42, 0.45, 0.38), white)
	_add_cyl(root, Vector3(0, 0.66, 0), 0.40, 0.42, 0.20, black)
	_add_cyl(root, Vector3(0, 0.80, 0), 0.35, 0.36, 0.12, green)
	_add_sphere(root, Vector3(-0.18, 0.10, 0.05), Vector3(0.15, 0.10, 0.18), black)
	_add_sphere(root, Vector3(0.18, 0.10, 0.05), Vector3(0.15, 0.10, 0.18), black)
	_add_sphere(root, Vector3(0, 1.10, 0), Vector3(0.48, 0.41, 0.42), white)
	_add_sphere(root, Vector3(-0.18, 1.14, 0.33), Vector3(0.13, 0.11, 0.06), black)
	_add_sphere(root, Vector3(0.18, 1.14, 0.33), Vector3(0.13, 0.11, 0.06), black)
	_hero_eye_l = _add_sphere(root, Vector3(-0.17, 1.14, 0.38), Vector3(0.045, 0.045, 0.03), white)
	_hero_eye_r = _add_sphere(root, Vector3(0.17, 1.14, 0.38), Vector3(0.045, 0.045, 0.03), white)
	_add_sphere(root, Vector3(0, 1.00, 0.40), Vector3(0.08, 0.06, 0.06), black)
	_hero_ear_l = Node3D.new(); _hero_ear_l.position = Vector3(-0.34, 1.44, 0); _add_sphere(_hero_ear_l, Vector3.ZERO, Vector3(0.16, 0.16, 0.12), black); root.add_child(_hero_ear_l)
	_hero_ear_r = Node3D.new(); _hero_ear_r.position = Vector3(0.34, 1.44, 0); _add_sphere(_hero_ear_r, Vector3.ZERO, Vector3(0.16, 0.16, 0.12), black); root.add_child(_hero_ear_r)


func _build_bunny(root: Node3D) -> void:
	var cream := _mat(Color("#FFF9F2"), 0.72, 0.0)
	var pink := _mat(Color("#FFA8C5"), 0.55, 0.0)
	var blue := _mat(Color("#339AF0"), 0.5, 0.0)
	var dark := _mat(Color("#2B2D42"), 0.45, 0.0)
	_add_sphere(root, Vector3(0, 0.42, 0), Vector3(0.36, 0.42, 0.34), cream)
	_add_sphere(root, Vector3(0, 0.25, -0.34), Vector3(0.16, 0.16, 0.16), _mat(Color("#FFFFFF"), 0.85, 0.0))
	_add_cyl(root, Vector3(0, 0.77, 0.22), 0.10, 0.10, 0.10, blue)
	_add_sphere(root, Vector3(-0.15, 0.09, 0.06), Vector3(0.14, 0.08, 0.20), pink)
	_add_sphere(root, Vector3(0.15, 0.09, 0.06), Vector3(0.14, 0.08, 0.20), pink)
	_add_sphere(root, Vector3(0, 1.06, 0), Vector3(0.44, 0.39, 0.39), cream)
	_hero_eye_l = _add_sphere(root, Vector3(-0.15, 1.11, 0.34), Vector3(0.06, 0.075, 0.05), dark)
	_hero_eye_r = _add_sphere(root, Vector3(0.15, 1.11, 0.34), Vector3(0.06, 0.075, 0.05), dark)
	_add_sphere(root, Vector3(0, 0.99, 0.38), Vector3(0.07, 0.055, 0.06), pink)
	_hero_ear_l = Node3D.new(); _hero_ear_l.position = Vector3(-0.19, 1.38, 0); _add_sphere(_hero_ear_l, Vector3(0, 0.32, 0), Vector3(0.13, 0.38, 0.10), cream); _add_sphere(_hero_ear_l, Vector3(0, 0.32, 0.06), Vector3(0.07, 0.27, 0.05), pink); root.add_child(_hero_ear_l)
	_hero_ear_r = Node3D.new(); _hero_ear_r.position = Vector3(0.19, 1.38, 0); _add_sphere(_hero_ear_r, Vector3(0, 0.32, 0), Vector3(0.13, 0.38, 0.10), cream); _add_sphere(_hero_ear_r, Vector3(0, 0.32, 0.06), Vector3(0.07, 0.27, 0.05), pink); root.add_child(_hero_ear_r)


func _build_owl(root: Node3D) -> void:
	var purple := _mat(Color("#7950F2"), 0.60, 0.0)
	var wing_m := _mat(Color("#5C3FD1"), 0.65, 0.0)
	var cream := _mat(Color("#F3F0FF"), 0.72, 0.0)
	var white := _mat(Color("#FFFFFF"), 0.55, 0.0)
	var dark := _mat(Color("#2B2D42"), 0.4, 0.0)
	var gold := _mat(Color("#FFB703"), 0.4, 0.2)
	_add_sphere(root, Vector3(0, 0.68, 0), Vector3(0.46, 0.60, 0.42), purple)
	_add_sphere(root, Vector3(0, 0.54, 0.22), Vector3(0.32, 0.34, 0.22), cream)
	_add_sphere(root, Vector3(-0.16, 0.08, 0.08), Vector3(0.13, 0.07, 0.16), gold)
	_add_sphere(root, Vector3(0.16, 0.08, 0.08), Vector3(0.13, 0.07, 0.16), gold)
	_add_sphere(root, Vector3(-0.17, 0.96, 0.34), Vector3(0.16, 0.16, 0.06), white)
	_add_sphere(root, Vector3(0.17, 0.96, 0.34), Vector3(0.16, 0.16, 0.06), white)
	_hero_eye_l = _add_sphere(root, Vector3(-0.16, 0.96, 0.39), Vector3(0.08, 0.08, 0.04), dark)
	_hero_eye_r = _add_sphere(root, Vector3(0.16, 0.96, 0.39), Vector3(0.08, 0.08, 0.04), dark)
	_add_cone(root, Vector3(0, 0.84, 0.43), 0.10, 0.20, gold).rotation_degrees = Vector3(90, 0, 0)
	_add_cone(root, Vector3(-0.28, 1.24, 0), 0.12, 0.28, wing_m)
	_add_cone(root, Vector3(0.28, 1.24, 0), 0.12, 0.28, wing_m)
	_hero_wing_l = Node3D.new(); _hero_wing_l.position = Vector3(-0.44, 0.78, 0); _add_sphere(_hero_wing_l, Vector3(-0.08, -0.14, 0), Vector3(0.14, 0.34, 0.24), wing_m); root.add_child(_hero_wing_l)
	_hero_wing_r = Node3D.new(); _hero_wing_r.position = Vector3(0.44, 0.78, 0); _add_sphere(_hero_wing_r, Vector3(0.08, -0.14, 0), Vector3(0.14, 0.34, 0.24), wing_m); root.add_child(_hero_wing_r)


func _build_penguin(root: Node3D) -> void:
	var navy := _mat(Color("#1D3557"), 0.55, 0.0)
	var white := _mat(Color("#FFFFFF"), 0.72, 0.0)
	var orange := _mat(Color("#FF922B"), 0.45, 0.0)
	var dark := _mat(Color("#0F172A"), 0.4, 0.0)
	var scarf := _mat(Color("#38B6FF"), 0.55, 0.0)
	_add_sphere(root, Vector3(0, 0.62, 0), Vector3(0.42, 0.56, 0.38), navy)
	_add_sphere(root, Vector3(0, 0.56, 0.18), Vector3(0.30, 0.42, 0.24), white)
	_add_cyl(root, Vector3(0, 0.90, 0), 0.36, 0.38, 0.12, scarf)
	_add_sphere(root, Vector3(-0.16, 0.08, 0.10), Vector3(0.15, 0.07, 0.20), orange)
	_add_sphere(root, Vector3(0.16, 0.08, 0.10), Vector3(0.15, 0.07, 0.20), orange)
	_hero_eye_l = _add_sphere(root, Vector3(-0.14, 1.06, 0.34), Vector3(0.06, 0.065, 0.04), dark)
	_hero_eye_r = _add_sphere(root, Vector3(0.14, 1.06, 0.34), Vector3(0.06, 0.065, 0.04), dark)
	_add_cone(root, Vector3(0, 0.95, 0.40), 0.10, 0.22, orange).rotation_degrees = Vector3(90, 0, 0)
	_hero_wing_l = Node3D.new(); _hero_wing_l.position = Vector3(-0.42, 0.72, 0); _add_sphere(_hero_wing_l, Vector3(-0.08, -0.15, 0), Vector3(0.11, 0.30, 0.20), navy); root.add_child(_hero_wing_l)
	_hero_wing_r = Node3D.new(); _hero_wing_r.position = Vector3(0.42, 0.72, 0); _add_sphere(_hero_wing_r, Vector3(0.08, -0.15, 0), Vector3(0.11, 0.30, 0.20), navy); root.add_child(_hero_wing_r)


func _build_cat(root: Node3D) -> void:
	var white := _mat(Color("#FFF5F8"), 0.68, 0.0)
	var pink := _mat(Color("#FF85A1"), 0.55, 0.0)
	var dark := _mat(Color("#2B2D42"), 0.45, 0.0)
	var collar := _mat(Color("#9775FA"), 0.5, 0.1)
	_add_sphere(root, Vector3(0, 0.44, 0), Vector3(0.36, 0.42, 0.34), white)
	_add_cyl(root, Vector3(0, 0.78, 0), 0.32, 0.34, 0.11, collar)
	_add_sphere(root, Vector3(-0.15, 0.09, 0.05), Vector3(0.13, 0.08, 0.17), pink)
	_add_sphere(root, Vector3(0.15, 0.09, 0.05), Vector3(0.13, 0.08, 0.17), pink)
	_add_sphere(root, Vector3(0, 1.07, 0), Vector3(0.44, 0.37, 0.38), white)
	_hero_eye_l = _add_sphere(root, Vector3(-0.16, 1.11, 0.33), Vector3(0.06, 0.075, 0.05), dark)
	_hero_eye_r = _add_sphere(root, Vector3(0.16, 1.11, 0.33), Vector3(0.06, 0.075, 0.05), dark)
	_add_sphere(root, Vector3(0, 0.99, 0.37), Vector3(0.07, 0.05, 0.06), pink)
	_hero_ear_l = Node3D.new(); _hero_ear_l.position = Vector3(-0.27, 1.37, 0); _add_cone(_hero_ear_l, Vector3(0, 0.18, 0), 0.14, 0.36, pink); root.add_child(_hero_ear_l)
	_hero_ear_r = Node3D.new(); _hero_ear_r.position = Vector3(0.27, 1.37, 0); _add_cone(_hero_ear_r, Vector3(0, 0.18, 0), 0.14, 0.36, pink); root.add_child(_hero_ear_r)
	_hero_tail = Node3D.new(); _hero_tail.position = Vector3(0, 0.34, -0.32); _add_sphere(_hero_tail, Vector3(0, 0.25, -0.22), Vector3(0.10, 0.28, 0.14), pink); root.add_child(_hero_tail)


func _build_robot(root: Node3D) -> void:
	var silver := _mat(Color("#CBD5E1"), 0.28, 0.65)
	var blue := _mat(Color("#38B6FF"), 0.35, 0.2)
	var screen := _unlit_mat(Color("#0B1026"))
	var glow := _unlit_mat(Color("#63E6BE"))
	var bm := BoxMesh.new(); bm.size = Vector3(0.68, 0.62, 0.52)
	var body := MeshInstance3D.new(); body.mesh = bm; body.position = Vector3(0, 0.50, 0); body.material_override = silver; root.add_child(body)
	var hm := BoxMesh.new(); hm.size = Vector3(0.76, 0.58, 0.62)
	var head := MeshInstance3D.new(); head.mesh = hm; head.position = Vector3(0, 1.12, 0); head.material_override = silver; root.add_child(head)
	var sm := BoxMesh.new(); sm.size = Vector3(0.58, 0.34, 0.08)
	var visor := MeshInstance3D.new(); visor.mesh = sm; visor.position = Vector3(0, 1.12, 0.30); visor.material_override = screen; root.add_child(visor)
	_hero_eye_l = _add_sphere(root, Vector3(-0.15, 1.12, 0.35), Vector3(0.065, 0.075, 0.03), glow)
	_hero_eye_r = _add_sphere(root, Vector3(0.15, 1.12, 0.35), Vector3(0.065, 0.075, 0.03), glow)
	_add_cyl(root, Vector3(0, 1.54, 0), 0.03, 0.03, 0.30, blue)
	_add_sphere(root, Vector3(0, 1.72, 0), Vector3(0.10, 0.10, 0.10), _unlit_mat(Color("#FFE066")))
	_add_sphere(root, Vector3(-0.18, 0.10, 0.04), Vector3(0.14, 0.10, 0.20), blue)
	_add_sphere(root, Vector3(0.18, 0.10, 0.04), Vector3(0.14, 0.10, 0.20), blue)


func _build_dragon(root: Node3D) -> void:
	var emerald := _mat(Color("#2B8A3E"), 0.50, 0.15)
	var gold := _mat(Color("#FFD43B"), 0.32, 0.45)
	var belly := _mat(Color("#FFE066"), 0.65, 0.0)
	var dark := _mat(Color("#1F2D3D"), 0.4, 0.0)
	var fire := _unlit_mat(Color("#FF6B35"))
	_add_sphere(root, Vector3(0, 0.52, 0), Vector3(0.42, 0.48, 0.38), emerald)
	_add_sphere(root, Vector3(0, 0.48, 0.18), Vector3(0.26, 0.32, 0.22), belly)
	_add_sphere(root, Vector3(-0.18, 0.09, 0.08), Vector3(0.14, 0.09, 0.20), emerald)
	_add_sphere(root, Vector3(0.18, 0.09, 0.08), Vector3(0.14, 0.09, 0.20), emerald)
	_add_sphere(root, Vector3(0, 1.12, 0.04), Vector3(0.44, 0.36, 0.42), emerald)
	_hero_eye_l = _add_sphere(root, Vector3(-0.16, 1.16, 0.38), Vector3(0.065, 0.075, 0.05), dark)
	_hero_eye_r = _add_sphere(root, Vector3(0.16, 1.16, 0.38), Vector3(0.065, 0.075, 0.05), dark)
	_add_cone(root, Vector3(-0.22, 1.48, -0.05), 0.10, 0.32, gold)
	_add_cone(root, Vector3(0.22, 1.48, -0.05), 0.10, 0.32, gold)
	_hero_wing_l = Node3D.new(); _hero_wing_l.position = Vector3(-0.40, 0.72, -0.10); _add_sphere(_hero_wing_l, Vector3(-0.22, 0.14, 0), Vector3(0.28, 0.18, 0.12), fire); root.add_child(_hero_wing_l)
	_hero_wing_r = Node3D.new(); _hero_wing_r.position = Vector3(0.40, 0.72, -0.10); _add_sphere(_hero_wing_r, Vector3(0.22, 0.14, 0), Vector3(0.28, 0.18, 0.12), fire); root.add_child(_hero_wing_r)
	_hero_tail = Node3D.new(); _hero_tail.position = Vector3(0, 0.34, -0.34); _add_sphere(_hero_tail, Vector3(0, 0.08, -0.28), Vector3(0.15, 0.14, 0.32), emerald); _add_cone(_hero_tail, Vector3(0, 0.16, -0.58), 0.10, 0.22, fire); root.add_child(_hero_tail)


func _add_hero_charm(root: Node3D, cid: String) -> void:
	# 1) Sparkling white eye catchlights (attached to eye meshes so they blink together)
	if cid != "panda" and _hero_eye_l != null and _hero_eye_r != null:
		var catch_mat: StandardMaterial3D = _unlit_mat(Color.WHITE)
		for eye_node in [_hero_eye_l, _hero_eye_r]:
			var cl := MeshInstance3D.new()
			var csm := SphereMesh.new()
			csm.radius = 1.0; csm.height = 2.0; csm.radial_segments = 8; csm.rings = 6
			cl.mesh = csm
			cl.position = Vector3(0.28, 0.30, 0.86)
			cl.scale = Vector3(0.34, 0.34, 0.26)
			cl.material_override = catch_mat
			(eye_node as MeshInstance3D).add_child(cl)

	# 2) Cute rosy blush cheeks
	var blush_mat: StandardMaterial3D = _unlit_mat(Color(1.0, 0.48, 0.66, 0.72), true)
	var bx: float = 0.25
	var by: float = 1.03
	var bz: float = 0.33
	match cid:
		"owl": bx = 0.25; by = 0.87; bz = 0.35
		"penguin": bx = 0.22; by = 0.98; bz = 0.33
		"robot": bx = 0.21; by = 1.04; bz = 0.35
		"dragon": bx = 0.24; by = 1.07; bz = 0.37
	_add_sphere(root, Vector3(-bx, by, bz), Vector3(0.068, 0.042, 0.032), blush_mat)
	_add_sphere(root, Vector3(bx, by, bz), Vector3(0.068, 0.042, 0.032), blush_mat)

	# 3) Articulated waving arms/paws for non-winged heroes
	if cid in ["fox", "panda", "bunny", "cat", "robot"]:
		var arm_col := Color("#F26419")
		var paw_col := Color("#2B2D42")
		var rough_v: float = 0.62
		var metal_v: float = 0.0
		match cid:
			"panda":
				arm_col = Color("#2B2D42"); paw_col = Color("#2B2D42"); rough_v = 0.55
			"bunny":
				arm_col = Color("#FFF9F2"); paw_col = Color("#FFA8C5"); rough_v = 0.70
			"cat":
				arm_col = Color("#FFF5F8"); paw_col = Color("#FF85A1"); rough_v = 0.66
			"robot":
				arm_col = Color("#CBD5E1"); paw_col = Color("#38B6FF"); rough_v = 0.28; metal_v = 0.60
		var arm_mat: StandardMaterial3D = _mat(arm_col, rough_v, metal_v)
		var paw_mat: StandardMaterial3D = _mat(paw_col, 0.50, metal_v * 0.5)
		var sx: float = 0.39 if cid == "robot" else 0.36
		_hero_arm_l = Node3D.new()
		_hero_arm_l.position = Vector3(-sx, 0.64, 0.05)
		_add_sphere(_hero_arm_l, Vector3(-0.07, -0.13, 0.04), Vector3(0.10, 0.20, 0.11), arm_mat)
		_add_sphere(_hero_arm_l, Vector3(-0.09, -0.26, 0.06), Vector3(0.085, 0.085, 0.095), paw_mat)
		root.add_child(_hero_arm_l)
		_hero_arm_r = Node3D.new()
		_hero_arm_r.position = Vector3(sx, 0.64, 0.05)
		_add_sphere(_hero_arm_r, Vector3(0.07, -0.13, 0.04), Vector3(0.10, 0.20, 0.11), arm_mat)
		_add_sphere(_hero_arm_r, Vector3(0.09, -0.26, 0.06), Vector3(0.085, 0.085, 0.095), paw_mat)
		root.add_child(_hero_arm_r)


func _add_sphere(parent: Node3D, pos: Vector3, radii: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 14; sm.rings = 8
	mi.mesh = sm; mi.position = pos; mi.scale = radii; mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, pos: Vector3, tr: float, br: float, h: float, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = tr; cm.bottom_radius = br; cm.height = h
	mi.mesh = cm; mi.position = pos; mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_cone(parent: Node3D, pos: Vector3, r: float, h: float, mat: StandardMaterial3D) -> MeshInstance3D:
	return _add_cyl(parent, pos, 0.0, r, h, mat)


func _mat(col: Color, roughness: float = 0.7, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.roughness = roughness; m.metallic = metallic
	if col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _unlit_mat(col: Color, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if transparent or col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m
