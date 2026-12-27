extends Node3D

## Köprü Kur 3D — 1–12. Sınıf Gelişmiş 3D Diorama Köprü Sahnesi
## 2–9 harfli köprüler, altın kilitli harfler, 2× bonus kristali, 12 dünya teması ve 8 eklemli 3D karakter!

signal slot_tapped(slot_index: int)
signal hero_tapped

var theme: Dictionary = {}
var character_id: String = "fox"
var accessory_id: String = "none"
var bridge_skin_id: String = "wood"
var trail_id: String = "classic"
var lowercase_mode: bool = false
var gap_count: int = 2
var letters: Array[String] = []
var locked_slots: Dictionary = {}
var _slot_tints: Dictionary = {}
var _format_case_enabled: bool = true
var _base_lbl_px: float = 0.0074
var is_final_bridge: bool = false
var is_bonus_bridge: bool = false

# Camera & environment
var _world_env: WorldEnvironment
var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _sun_light: DirectionalLight3D
var _rim_light: DirectionalLight3D
var _camera: Camera3D
var _cam_target_pos: Vector3 = Vector3(0.0, 2.75, 8.2)
var _cam_look_at: Vector3 = Vector3(0.0, -0.82, 0.0)

# Scene containers
var _bg_scenery_root: Node3D
var _foam_rings: Array[MeshInstance3D] = []
var _diorama_root: Node3D
var _left_island: Node3D
var _right_island: Node3D
var _props_root: Node3D
var _goal_root: Node3D
var _chest_lid: Node3D
var _chest_star: MeshInstance3D
var _flag_cloth: MeshInstance3D
var _flag_segs: Array[Node3D] = []
var _bridge_root: Node3D
var _bonus_crystal: Node3D
var _water_mesh: MeshInstance3D
var _water_shader_mat: ShaderMaterial
var _water_ripples: Array[MeshInstance3D] = []
var _clouds: Array[Dictionary] = []
var _sun_orb: Node3D
var _sun_rays: Node3D
var _sun_halos: Array[MeshInstance3D] = []
var _sky_planet: Node3D
var _sky_planet_ring: MeshInstance3D
var _lantern_halos: Array[MeshInstance3D] = []
var _sway_nodes: Array[Dictionary] = []
var _rainbow_node: Node3D
var _butterfly: Node3D
var _stars_node: Node3D
var _particles_root: Node3D
var _particles: Array[Dictionary] = []
var _weather_root: Node3D
var _weather_items: Array[Dictionary] = []
var _weather_mode: String = "none"
var _blob_shadow_mat: StandardMaterial3D
var _hero_shadow: MeshInstance3D

# Interactive 3D Spatial Cube Showcase (BİLSEM)
var _spatial_root: Node3D
var _spatial_pivot: Node3D
var _spatial_active: bool = false
var _spatial_yaw: float = 0.62
var _spatial_pitch: float = 0.48
var _spatial_target_yaw: float = 0.62
var _spatial_target_pitch: float = 0.48
var _spatial_auto_spin: bool = true

# Slot tracking
var _slots: Array[Dictionary] = []
var _slot_spacing: float = 1.50
var _plank_w: float = 1.25
var _cliff_edge_x: float = 2.0
var _deck_y: float = 0.0

# Hero rig
var _hero_root: Node3D
var _hero_tail: Node3D
var _hero_ear_l: Node3D
var _hero_ear_r: Node3D
var _hero_wing_l: Node3D
var _hero_wing_r: Node3D
var _hero_arm_l: Node3D
var _hero_arm_r: Node3D
var _hero_eye_l: Node3D
var _hero_eye_r: Node3D
var _hero_head_y: float = 1.44
var _hero_accessory_root: Node3D
var _hero_halo: Node3D
var _hero_cape: Node3D
var _hero_q_bubble: Node3D
var _hero_state: String = "idle" # idle | curious | crossing | celebrate
var _left_hero_pos: Vector3 = Vector3(-2.6, 0.0, 0.0)
var _right_hero_pos: Vector3 = Vector3(2.6, 0.0, 0.0)

# Animations
var _time: float = 0.0
var _wobble_timer: float = 0.0
var _celebrate_timer: float = 0.0
var _tap_cheer_timer: float = 0.0
var _cross_progress: float = 0.0
var _cross_waypoints: Array[Vector3] = []
var _last_stepped_plank: int = -1
var _on_step_cb: Callable = Callable()
var _on_cross_done_cb: Callable = Callable()
var _is_panning: bool = false
var _pan_t: float = 0.0
var _on_pan_done_cb: Callable = Callable()

var _last_prop_type: String = ""
# Fonts
var _font_bold: Font


func _ready() -> void:
	_font_bold = load("res://assets/fonts/Nunito-ExtraBold.ttf")
	if _font_bold is FontFile and (_font_bold as FontFile).fallbacks.is_empty():
		var emoji_font := SystemFont.new()
		emoji_font.font_names = PackedStringArray(["Noto Color Emoji", "Segoe UI Emoji", "Apple Color Emoji", "DejaVu Sans"])
		(_font_bold as FontFile).fallbacks = [emoji_font]
	theme = LevelData.WORLDS[0]["theme"]
	_build_blob_shadow_mat()
	_build_environment()
	_build_sky_decor()
	_build_water()

	_bg_scenery_root = Node3D.new()
	add_child(_bg_scenery_root)
	_rebuild_bg_scenery()

	_diorama_root = Node3D.new()
	add_child(_diorama_root)

	_left_island = Node3D.new()
	_right_island = Node3D.new()
	_props_root = Node3D.new()
	_goal_root = Node3D.new()
	_bridge_root = Node3D.new()
	_particles_root = Node3D.new()
	_weather_root = Node3D.new()
	_spatial_root = Node3D.new()
	_spatial_root.visible = false
	_spatial_pivot = Node3D.new()
	_spatial_root.add_child(_spatial_pivot)

	_diorama_root.add_child(_left_island)
	_diorama_root.add_child(_right_island)
	_diorama_root.add_child(_props_root)
	_diorama_root.add_child(_goal_root)
	_diorama_root.add_child(_bridge_root)
	_hero_shadow = _add_blob_shadow(_diorama_root, Vector3(-2.6, _deck_y, 0.0), 0.56, 0.48)
	add_child(_particles_root)
	add_child(_weather_root)
	add_child(_spatial_root)

	_rebuild_hero()
	setup_bridge(2, false, {}, false)
	set_process(false)


func _build_environment() -> void:
	_world_env = WorldEnvironment.new()
	_env = Environment.new()
	_sky_mat = ProceduralSkyMaterial.new()
	_sky_mat.sky_top_color = theme["sky_top"]
	_sky_mat.sky_horizon_color = theme["sky_horizon"]
	_sky_mat.sky_curve = 0.28
	_sky_mat.sky_energy_multiplier = 1.04
	_sky_mat.ground_horizon_color = theme["sky_horizon"]
	_sky_mat.ground_bottom_color = theme["water_deep"]
	_sky_mat.ground_curve = 0.14
	_sky_mat.sun_angle_max = 18.0

	var sky := Sky.new()
	sky.sky_material = _sky_mat
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.76, 0.84, 0.96)
	_env.ambient_light_energy = 0.16
	_env.fog_enabled = true
	_env.fog_light_color = theme["sky_horizon"]
	_env.fog_density = 0.0018
	_env.fog_sky_affect = 0.0
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_exposure = 0.72
	_world_env.environment = _env
	add_child(_world_env)

	_sun_light = DirectionalLight3D.new()
	_sun_light.position = Vector3(6.5, 11.5, 7.5)
	_sun_light.rotation_degrees = Vector3(-46.0, 32.0, 0.0)
	_sun_light.light_color = Color(1.0, 0.94, 0.82)
	_sun_light.light_energy = 0.72
	_sun_light.shadow_enabled = not (OS.has_feature("android") or OS.has_feature("ios"))
	_sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun_light.shadow_bias = 0.04
	_sun_light.shadow_normal_bias = 0.8
	_sun_light.directional_shadow_max_distance = 45.0
	add_child(_sun_light)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, -145.0, 0.0)
	fill.light_color = Color(0.76, 0.88, 1.0)
	fill.light_energy = 0.22
	fill.shadow_enabled = false
	add_child(fill)

	_rim_light = DirectionalLight3D.new()
	_rim_light.rotation_degrees = Vector3(-24.0, 152.0, 0.0)
	_rim_light.light_color = Color(1.0, 0.94, 0.80)
	_rim_light.light_energy = 0.26
	_rim_light.shadow_enabled = false
	add_child(_rim_light)

	_camera = Camera3D.new()
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.fov = 56.0
	_camera.near = 0.1
	_camera.far = 200.0
	_camera.current = true
	add_child(_camera)
	_camera.position = _cam_target_pos
	_camera.look_at(_cam_look_at, Vector3.UP)


func _build_sky_decor() -> void:
	# Glowing 3D Sun / Moon Orb with soft concentric halos & rotating ray bars
	_sun_halos.clear()
	_sun_orb = Node3D.new()
	_sun_orb.position = Vector3(5.6, 5.9, -18.5)
	var sun_mesh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.25
	sm.height = 2.5
	sm.radial_segments = 20
	sm.rings = 12
	sun_mesh.mesh = sm
	sun_mesh.material_override = _unlit_mat(Color("#FFE066"))
	_sun_orb.add_child(sun_mesh)

	for h_spec in [
		{"r": 1.72, "a": 0.26},
		{"r": 2.45, "a": 0.11}
	]:
		var hm := MeshInstance3D.new()
		var hsm := SphereMesh.new()
		var hr: float = float(h_spec["r"])
		hsm.radius = hr
		hsm.height = hr * 2.0
		hsm.radial_segments = 18
		hsm.rings = 10
		hm.mesh = hsm
		hm.material_override = _unlit_mat(Color(1.0, 0.92, 0.58, float(h_spec["a"])), true)
		_sun_orb.add_child(hm)
		_sun_halos.append(hm)

	_sun_rays = Node3D.new()
	var ray_mat := _unlit_mat(Color(1.0, 0.93, 0.52, 0.72), true)
	for i in range(12):
		var a: float = TAU * float(i) / 12.0
		var r := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.04
		cm.bottom_radius = 0.18
		cm.height = 0.85 if i % 2 == 0 else 0.56
		r.mesh = cm
		r.material_override = ray_mat
		var dist: float = 2.15 if i % 2 == 0 else 1.98
		r.position = Vector3(cos(a) * dist, sin(a) * dist, 0.0)
		r.rotation.z = a - PI * 0.5
		_sun_rays.add_child(r)
	_sun_orb.add_child(_sun_rays)
	add_child(_sun_orb)

	# Atmospheric distant ringed planet ("Dünyalar & Gezegenler" signature)
	_sky_planet = Node3D.new()
	_sky_planet.position = Vector3(-7.6, 5.9, -20.5)
	var p_body := MeshInstance3D.new()
	var psm := SphereMesh.new()
	psm.radius = 1.55
	psm.height = 3.10
	psm.radial_segments = 24
	psm.rings = 14
	p_body.mesh = psm
	p_body.material_override = _mat(Color("#74C0FC").lerp(theme["sky_horizon"], 0.36), 0.72, 0.0, 0.32)
	_sky_planet.add_child(p_body)

	var p_glow := MeshInstance3D.new()
	var pgsm := SphereMesh.new()
	pgsm.radius = 1.88
	pgsm.height = 3.76
	pgsm.radial_segments = 18
	pgsm.rings = 10
	p_glow.mesh = pgsm
	p_glow.material_override = _unlit_mat(Color(1.0, 1.0, 1.0, 0.16), true)
	_sky_planet.add_child(p_glow)

	_sky_planet_ring = MeshInstance3D.new()
	var ptm := TorusMesh.new()
	ptm.inner_radius = 2.02
	ptm.outer_radius = 2.48
	ptm.rings = 28
	ptm.ring_segments = 10
	_sky_planet_ring.mesh = ptm
	_sky_planet_ring.scale = Vector3(1.0, 0.18, 1.0)
	_sky_planet_ring.rotation_degrees = Vector3(22.0, 0.0, -18.0)
	_sky_planet_ring.material_override = _unlit_mat(Color(1.0, 0.94, 0.72, 0.56), true)
	_sky_planet.add_child(_sky_planet_ring)
	add_child(_sky_planet)

	# Floating 3D puffy clouds (4 staggered layers)
	var cloud_specs := [
		{"pos": Vector3(-8.5, 5.1, -15.0), "scale": 1.05, "speed": 0.38},
		{"pos": Vector3(-1.4, 5.8, -17.5), "scale": 1.38, "speed": 0.25},
		{"pos": Vector3(4.2, 4.9, -15.8), "scale": 0.92, "speed": 0.44},
		{"pos": Vector3(9.5, 5.5, -16.8), "scale": 1.18, "speed": 0.32}
	]
	for spec in cloud_specs:
		var cnode := _create_cloud_3d()
		cnode.position = spec["pos"]
		cnode.scale = Vector3.ONE * float(spec["scale"])
		add_child(cnode)
		_clouds.append({"node": cnode, "speed": float(spec["speed"]), "base_y": spec["pos"].y})

	# Rainbow semicircle arch (clouds, meadow & champion) — stays cleanly above water!
	_rainbow_node = Node3D.new()
	_rainbow_node.position = Vector3(0.0, -0.4, -12.5)
	var rb_colors: Array[Color] = [
		Color("#FF6B6B"), Color("#FFA94D"), Color("#FFE066"),
		Color("#69DB7C"), Color("#4DABF7")
	]
	var arc_segs: int = 18
	for i in range(rb_colors.size()):
		var rad: float = 8.4 - float(i) * 0.40
		var col: Color = rb_colors[i]
		col.a = 0.62
		var mat_rb := _unlit_mat(col, true)
		var seg_len: float = (PI * rad / float(arc_segs)) * 1.12
		for s in range(arc_segs):
			var a: float = PI * (float(s) + 0.5) / float(arc_segs)
			var seg := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(seg_len, 0.36, 0.12)
			seg.mesh = bm
			seg.position = Vector3(cos(a) * rad, sin(a) * rad, 0.0)
			seg.rotation.z = a - PI * 0.5
			seg.material_override = mat_rb
			_rainbow_node.add_child(seg)
	_rainbow_node.visible = false
	add_child(_rainbow_node)

	# Starfield for space world
	_stars_node = Node3D.new()
	var st_mat := _unlit_mat(Color("#FFF3B0"))
	for i in range(36):
		var star := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * randf_range(0.12, 0.24)
		star.mesh = bm
		star.position = Vector3(randf_range(-16.0, 16.0), randf_range(2.0, 11.5), randf_range(-16.0, -9.0))
		star.rotation_degrees = Vector3(45, 45, 0)
		star.material_override = st_mat
		_stars_node.add_child(star)
	_stars_node.visible = false
	add_child(_stars_node)

	# Butterfly
	_butterfly = Node3D.new()
	var bf_mat := _unlit_mat(Color("#FFD166"))
	for dir in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(0.28, 0.03, 0.22)
		wing.mesh = wm
		wing.position = Vector3(dir * 0.16, 0.0, 0.0)
		wing.material_override = bf_mat
		_butterfly.add_child(wing)
	add_child(_butterfly)


func _create_cloud_3d() -> Node3D:
	var n := Node3D.new()
	var mat_top := _mat(Color(1.0, 1.0, 1.0, 0.96), 0.88, 0.0, 0.18)
	var mat_bot := _mat(Color(0.88, 0.94, 1.0, 0.94), 0.92, 0.0, 0.08)
	var puffs := [
		{"p": Vector3(-0.78, -0.02, 0.0), "r": 0.50, "bot": true},
		{"p": Vector3(-0.24, 0.22, 0.04), "r": 0.62, "bot": false},
		{"p": Vector3(0.28, 0.30, -0.04), "r": 0.66, "bot": false},
		{"p": Vector3(0.82, 0.0, 0.06), "r": 0.48, "bot": true},
		{"p": Vector3(0.08, -0.08, 0.28), "r": 0.46, "bot": true}
	]
	for pf in puffs:
		var mi := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = float(pf["r"])
		s.height = float(pf["r"]) * 1.55
		s.radial_segments = 16
		s.rings = 10
		mi.mesh = s
		mi.position = pf["p"]
		mi.material_override = mat_bot if bool(pf["bot"]) else mat_top
		n.add_child(mi)
	return n


func _build_water() -> void:
	_water_mesh = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(240.0, 190.0)
	pm.subdivide_width = 28
	pm.subdivide_depth = 28
	_water_mesh.mesh = pm
	_water_mesh.position = Vector3(0.0, -2.35, -60.0)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx;

uniform vec4 shallow_col : source_color = vec4(0.12, 0.65, 0.88, 1.0);
uniform vec4 deep_col : source_color = vec4(0.04, 0.38, 0.56, 1.0);
uniform vec4 horizon_col : source_color = vec4(0.75, 0.91, 1.0, 1.0);
uniform float wave_speed = 1.35;
uniform float wave_amp = 0.09;
uniform float surface_roughness = 0.18;
uniform float island_x = 4.4;

varying float v_dist;
varying vec3 v_wpos;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(wp.x * 0.42 + TIME * wave_speed) * cos(wp.z * 0.34 + TIME * wave_speed * 0.82);
	float w2 = sin((wp.x * 0.25 - wp.z * 0.38) + TIME * wave_speed * 0.65) * 0.45;
	VERTEX.y += (w + w2) * wave_amp;
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_dist = length(v_wpos.xz);
}

void fragment() {
	float d_l = length(v_wpos.xz - vec2(-island_x, -0.15));
	float d_r = length(v_wpos.xz - vec2(island_x, -0.15));
	float d_isl = min(d_l, d_r);

	// Turquoise shallow glow around islands transitioning to vibrant deep sea
	float shallow_zone = 1.0 - smoothstep(2.4, 7.2, d_isl);
	vec3 base_col = mix(deep_col.rgb * 0.84, shallow_col.rgb * 0.92, shallow_zone * 0.78 + clamp((-v_wpos.z + 2.0) / 38.0, 0.0, 0.24));

	// World-space organic animated caustic ribbons
	vec2 p = v_wpos.xz * 0.52;
	float t = TIME * wave_speed * 0.42;
	float c1 = sin(p.x * 2.1 + sin(p.y * 1.7 + t) + t);
	float c2 = cos(p.y * 2.3 + cos(p.x * 1.5 - t * 0.85) - t * 0.7);
	float caustic = pow(clamp(1.0 - abs(c1 + c2) * 0.62, 0.0, 1.0), 4.5);
	float caustic_mask = 1.0 - smoothstep(14.0, 42.0, v_dist);
	base_col += vec3(0.45, 0.82, 0.96) * caustic * 0.14 * caustic_mask;

	// Subtle animated shoreline foam halo near each island
	float foam_wave = sin(d_isl * 5.2 - TIME * wave_speed * 2.0) * 0.5 + 0.5;
	float shore_foam = (1.0 - smoothstep(2.35, 3.25, d_isl)) * smoothstep(2.0, 2.5, d_isl) * foam_wave;
	base_col = mix(base_col, vec3(0.92, 0.98, 1.0), clamp(shore_foam * 0.36, 0.0, 0.36));

	// Smooth distant atmospheric horizon blend matching sky horizon seamlessly
	float h_blend = smoothstep(32.0, 95.0, v_dist);
	ALBEDO = mix(base_col, horizon_col.rgb, h_blend * 0.86);
	ROUGHNESS = max(surface_roughness, 0.38);
	METALLIC = 0.02;
	SPECULAR = 0.18;
}
"""
	_water_shader_mat = ShaderMaterial.new()
	_water_shader_mat.shader = sh
	_water_shader_mat.set_shader_parameter("shallow_col", theme["water_color"])
	_water_shader_mat.set_shader_parameter("deep_col", theme["water_deep"])
	_water_shader_mat.set_shader_parameter("horizon_col", theme["sky_horizon"])
	_water_shader_mat.set_shader_parameter("island_x", _cliff_edge_x + 2.4)
	_water_mesh.material_override = _water_shader_mat
	add_child(_water_mesh)
	_water_ripples.clear()


# ==================== PUBLIC API ====================
func set_theme(new_theme: Dictionary) -> void:
	theme = new_theme
	var pt: String = str(theme.get("prop_type", "forest"))
	if _sky_mat != null:
		_sky_mat.sky_top_color = theme["sky_top"]
		_sky_mat.sky_horizon_color = theme["sky_horizon"]
		_sky_mat.ground_horizon_color = theme["sky_horizon"]
		_sky_mat.ground_bottom_color = theme["water_color"]
	if _env != null:
		_env.fog_light_color = theme["sky_horizon"]
		_env.ambient_light_energy = 0.30 if pt in ["space", "volcano"] else 0.16
	if _sky_mat != null:
		_sky_mat.ground_bottom_color = theme["water_deep"]
	if _rim_light != null:
		_rim_light.light_color = Color("#A5F3FC") if pt in ["snow", "crystal", "space"] else Color("#FFEFC2")
	if _water_shader_mat != null:
		_water_shader_mat.set_shader_parameter("shallow_col", theme["water_color"])
		_water_shader_mat.set_shader_parameter("deep_col", theme["water_deep"])
		_water_shader_mat.set_shader_parameter("horizon_col", theme["sky_horizon"])
		_water_shader_mat.set_shader_parameter("wave_speed", 0.25 if pt == "desert" else (1.9 if pt == "volcano" else 1.35))
		_water_shader_mat.set_shader_parameter("wave_amp", 0.02 if pt == "desert" else 0.08)
		_water_shader_mat.set_shader_parameter("surface_roughness", 0.82 if pt == "desert" else 0.42)
	if _sun_orb != null:
		var sun_c: Color = theme["sun_color"]
		(_sun_orb.get_child(0) as MeshInstance3D).material_override = _unlit_mat(sun_c)
		for hi in range(_sun_halos.size()):
			var ha: float = 0.26 if hi == 0 else 0.11
			_sun_halos[hi].material_override = _unlit_mat(Color(sun_c.r, sun_c.g, sun_c.b, ha), true)
		_sun_rays.visible = (pt != "space")
	if _sky_planet != null:
		var accent_c: Color = theme.get("accent", Color("#74C0FC"))
		var horiz_c: Color = theme.get("sky_horizon", Color("#D4F4FF"))
		var pl_col: Color = accent_c.lerp(horiz_c, 0.22 if pt == "space" else 0.42)
		(_sky_planet.get_child(0) as MeshInstance3D).material_override = _mat(pl_col, 0.68, 0.0, 0.34)
		if _sky_planet_ring != null:
			var r_col: Color = theme.get("sun_color", Color("#FFE066")).lerp(horiz_c, 0.25)
			r_col.a = 0.68 if pt == "space" else 0.50
			_sky_planet_ring.material_override = _unlit_mat(r_col, true)
	if _rainbow_node != null:
		_rainbow_node.visible = (pt in ["clouds", "meadow", "champion"])
	if _stars_node != null:
		_stars_node.visible = (pt == "space")
	for c in _clouds:
		(c["node"] as Node3D).visible = (pt != "space")
	if _butterfly != null:
		_butterfly.visible = (pt in ["forest", "river", "meadow"])
	if pt != _last_prop_type:
		_last_prop_type = pt
		_rebuild_weather(pt)
		_rebuild_bg_scenery()


func set_active(active: bool) -> void:
	set_process(active)


func set_character(char_id: String) -> void:
	if char_id == character_id and _hero_root != null:
		return
	character_id = char_id
	_rebuild_hero()


func set_cosmetics(new_acc: String, new_bridge: String, new_trail: String) -> void:
	var acc_changed: bool = (new_acc != accessory_id)
	accessory_id = new_acc
	bridge_skin_id = new_bridge
	trail_id = new_trail
	if acc_changed:
		_rebuild_hero_accessory()


func is_spatial_active() -> bool:
	return _spatial_active


func show_spatial_cubes(voxels: Array, cols: int, rows: int) -> void:
	_clear_children(_spatial_pivot)
	_spatial_active = true
	_spatial_root.visible = true
	_diorama_root.visible = false
	_spatial_yaw = 0.62
	_spatial_pitch = 0.50
	_spatial_target_yaw = 0.62
	_spatial_target_pitch = 0.50
	_spatial_auto_spin = true

	var cube_sz: float = 0.92
	var step: float = 0.98
	var offset_x: float = float(cols - 1) * 0.5
	var offset_z: float = float(rows - 1) * 0.5

	# Pedestal base plate
	var plate_w: float = float(cols) * step + 0.65
	var plate_d: float = float(rows) * step + 0.65
	var ped := MeshInstance3D.new()
	var pbm := BoxMesh.new()
	pbm.size = Vector3(plate_w, 0.24, plate_d)
	ped.mesh = pbm
	ped.position = Vector3(0.0, -0.14, 0.0)
	ped.material_override = _mat(Color("#E2E8F0"), 0.55, 0.12)
	_spatial_pivot.add_child(ped)

	var trim := MeshInstance3D.new()
	var tbm := BoxMesh.new()
	tbm.size = Vector3(plate_w + 0.14, 0.10, plate_d + 0.14)
	trim.mesh = tbm
	trim.position = Vector3(0.0, -0.26, 0.0)
	trim.material_override = _mat(Color("#20C997"), 0.35, 0.25)
	_spatial_pivot.add_child(trim)

	# Subtle grid cell tiles on top of pedestal so footprints are unmistakable
	var cell_mat := _mat(Color("#CBD5E1"), 0.72, 0.0)
	for gx in range(cols):
		for gz in range(rows):
			var tile := MeshInstance3D.new()
			var tlm := BoxMesh.new()
			tlm.size = Vector3(0.84, 0.03, 0.84)
			tile.mesh = tlm
			tile.position = Vector3((float(gx) - offset_x) * step, -0.01, (float(gz) - offset_z) * step)
			tile.material_override = cell_mat
			_spatial_pivot.add_child(tile)

	# Distinct vibrant colors per height layer (y = 0..3)
	var layer_colors: Array[Color] = [
		Color("#FF7675"),  # Layer 1: Coral
		Color("#4DABF7"),  # Layer 2: Sky Blue
		Color("#51CF66"),  # Layer 3: Emerald
		Color("#FFD43B")   # Layer 4: Sun Gold
	]
	var max_y: int = 0
	for v in voxels:
		var vi: Vector3i = v
		if vi.y > max_y:
			max_y = vi.y
		var col: Color = layer_colors[vi.y % layer_colors.size()]
		var cube := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(cube_sz, cube_sz, cube_sz)
		cube.mesh = cm
		cube.position = Vector3(
			(float(vi.x) - offset_x) * step,
			float(vi.y) * step + cube_sz * 0.5,
			(float(vi.z) - offset_z) * step
		)
		cube.material_override = _mat(col, 0.34, 0.08)
		_spatial_pivot.add_child(cube)

		# Crisp top highlight bevel cap on each cube for visual separation
		var cap := MeshInstance3D.new()
		var capm := BoxMesh.new()
		capm.size = Vector3(cube_sz * 0.78, 0.05, cube_sz * 0.78)
		cap.mesh = capm
		cap.position = Vector3(0.0, cube_sz * 0.5 + 0.015, 0.0)
		cap.material_override = _mat(col.lightened(0.24), 0.25, 0.05)
		cube.add_child(cap)

	var center_y: float = float(max_y + 1) * step * 0.42
	_spatial_root.position = Vector3(0.0, 0.15 - center_y * 0.35, 0.0)
	_cam_target_pos = Vector3(0.0, 2.25, 6.4 + float(maxi(cols, rows) - 2) * 1.10)
	_cam_look_at = Vector3(0.0, -0.35, 0.0)
	_spawn_sparkles(Vector3(0.0, 1.0, 0.0), 14, _get_active_trail_colors())


func _compute_bridge_camera() -> void:
	if _camera == null:
		return
	var vps: Vector2 = _camera.get_viewport().get_visible_rect().size
	var asp: float = (vps.x / vps.y) if vps.y > 0.0 else 0.6
	if asp > 1.0:
		_camera.keep_aspect = Camera3D.KEEP_HEIGHT
		var cam_z: float = (7.4 + float(max(0, gap_count - 2)) * 0.98) * clampf(1.16 - (asp - 1.0) * 0.14, 0.92, 1.16)
		var cam_y: float = 2.75 + float(max(0, gap_count - 2)) * 0.20
		_cam_target_pos = Vector3(0.0, cam_y, cam_z)
		_cam_look_at = Vector3(0.0, -0.82, 0.0)
	else:
		_camera.keep_aspect = Camera3D.KEEP_WIDTH
		var cam_z_p: float = 8.1 + float(max(0, gap_count - 2)) * 1.12
		var cam_y_p: float = 3.0 + float(max(0, gap_count - 2)) * 0.24
		_cam_target_pos = Vector3(0.0, cam_y_p, cam_z_p)
		_cam_look_at = Vector3(0.0, -0.25, 0.0)


func hide_spatial_cubes(with_burst: bool = false) -> void:
	if _spatial_active and with_burst:
		_spawn_confetti(Vector3(0.0, 1.2, 0.0), 26)
	_spatial_active = false
	_spatial_root.visible = false
	_diorama_root.visible = true
	_compute_bridge_camera()


func rotate_spatial_cubes(drag_delta: Vector2) -> void:
	if not _spatial_active:
		return
	_spatial_auto_spin = false
	_spatial_target_yaw += drag_delta.x * 0.012
	_spatial_target_pitch = clampf(_spatial_target_pitch + drag_delta.y * 0.010, 0.12, 1.48)


func snap_spatial_view(view_mode: String) -> void:
	if not _spatial_active:
		return
	_spatial_auto_spin = false
	match view_mode:
		"top":
			_spatial_target_yaw = 0.0
			_spatial_target_pitch = 1.48
		"rotate90":
			_spatial_target_yaw += PI * 0.5
			if _spatial_target_pitch > 1.2:
				_spatial_target_pitch = 0.50
		_: # "iso"
			_spatial_target_yaw = 0.62
			_spatial_target_pitch = 0.50
			_spatial_auto_spin = true


func _rebuild_weather(prop_type: String) -> void:
	_clear_children(_weather_root)
	_weather_items.clear()
	_weather_mode = prop_type
	var count: int = 20
	var col_pool: Array[Color]
	var sz: Vector3 = Vector3(0.11, 0.11, 0.11)
	match prop_type:
		"snow":
			col_pool = [Color("#FFFFFF"), Color("#E7F5FF")]
			sz = Vector3(0.12, 0.12, 0.12)
		"volcano":
			col_pool = [Color("#FF6B35"), Color("#FFD43B"), Color("#FA5252")]
			sz = Vector3(0.10, 0.10, 0.10)
		"space":
			col_pool = [Color("#FFF3BF"), Color("#A5F3FC"), Color("#D0BFFF")]
			sz = Vector3(0.09, 0.09, 0.09)
		"crystal", "champion":
			col_pool = [Color("#FFE066"), Color("#63E6BE"), Color("#FFFFFF")]
			sz = Vector3(0.11, 0.11, 0.11)
		"meadow", "forest":
			col_pool = [Color("#FFD166"), Color("#FF85A1"), Color("#B2F2BB")]
			sz = Vector3(0.13, 0.04, 0.10)
		_:
			count = 10
			col_pool = [Color(1.0, 1.0, 1.0, 0.55)]
			sz = Vector3(0.09, 0.09, 0.09)

	for i in range(count):
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = sz * randf_range(0.75, 1.35)
		mi.mesh = bm
		mi.material_override = _unlit_mat(col_pool[i % col_pool.size()], true)
		mi.position = Vector3(randf_range(-9.0, 9.0), randf_range(-1.0, 7.5), randf_range(-7.5, 3.0))
		_weather_root.add_child(mi)
		_weather_items.append({
			"node": mi,
			"speed": randf_range(0.45, 1.25),
			"phase": randf_range(0.0, TAU),
			"drift": randf_range(0.3, 0.9)
		})


func _get_active_trail_colors() -> Array[Color]:
	return ShopData.get_trail_colors(trail_id)


func set_lowercase_mode(is_lower: bool) -> void:
	lowercase_mode = is_lower
	for s in _slots:
		var ch: String = str(s["letter"])
		if ch != "":
			_apply_slot_label(s, ch, bool(s["pre_locked"]))


func setup_bridge(new_gap_count: int, final_bridge: bool, new_locked_slots: Dictionary = {}, bonus_bridge: bool = false, slot_tints: Dictionary = {}, format_case: bool = true) -> void:
	gap_count = new_gap_count
	is_final_bridge = final_bridge
	is_bonus_bridge = bonus_bridge
	_slot_tints = slot_tints.duplicate()
	_format_case_enabled = format_case
	locked_slots = new_locked_slots.duplicate()
	letters.resize(gap_count)
	for i in range(gap_count):
		letters[i] = str(locked_slots[i]) if locked_slots.has(i) else ""

	_hero_state = "idle"
	_wobble_timer = 0.0
	_celebrate_timer = 0.0
	_last_stepped_plank = -1
	_is_panning = false
	_diorama_root.position = Vector3.ZERO

	# Responsive plank widths & spacing for 2..9 letters
	match gap_count:
		2: _plank_w = 1.25; _slot_spacing = 1.50
		3: _plank_w = 1.12; _slot_spacing = 1.32
		4: _plank_w = 1.00; _slot_spacing = 1.18
		5: _plank_w = 0.94; _slot_spacing = 1.09
		6: _plank_w = 0.88; _slot_spacing = 1.02
		7: _plank_w = 0.84; _slot_spacing = 0.97
		8: _plank_w = 0.80; _slot_spacing = 0.92
		_: _plank_w = 0.78; _slot_spacing = 0.89

	var total_gap_w: float = float(gap_count) * _slot_spacing + 0.60
	_cliff_edge_x = total_gap_w * 0.5
	_left_hero_pos = Vector3(-_cliff_edge_x - 1.0, _deck_y, 0.0)
	_right_hero_pos = Vector3(_cliff_edge_x + 1.0, _deck_y, 0.0)
	if _water_shader_mat != null:
		_water_shader_mat.set_shader_parameter("island_x", _cliff_edge_x + 2.4)

	# Keep full 2..9 letter bridge + both islands + character + goal crisply framed above the bottom dock!
	_spatial_active = false
	if _spatial_root != null:
		_spatial_root.visible = false
	_diorama_root.visible = true
	_compute_bridge_camera()

	_rebuild_islands()
	_rebuild_props_and_goal()
	_rebuild_bridge_slots()
	set_slot_letters(letters, -1, false)

	if _hero_root != null:
		_hero_root.position = _left_hero_pos
		_hero_root.rotation_degrees = Vector3(0.0, 72.0, 0.0)
		_hero_q_bubble.visible = false


func update_camera_for_viewport() -> void:
	if _camera == null:
		return
	var vps: Vector2 = _camera.get_viewport().get_visible_rect().size
	var asp: float = (vps.x / vps.y) if vps.y > 0.0 else 0.6
	if _spatial_active:
		_camera.keep_aspect = Camera3D.KEEP_HEIGHT if asp > 1.0 else Camera3D.KEEP_WIDTH
		return
	_compute_bridge_camera()


func set_slot_letters(new_slot_letters: Array[String], changed_idx: int = -1, added: bool = false) -> void:
	letters = new_slot_letters.duplicate()
	while letters.size() < gap_count:
		letters.append("")

	var first_empty: int = -1
	for j in range(gap_count):
		if letters[j] == "":
			first_empty = j
			break

	for i in range(_slots.size()):
		var s: Dictionary = _slots[i]
		var ch: String = letters[i] if i < letters.size() else ""
		s["letter"] = ch
		s["is_first_empty"] = (i == first_empty)
		var has_ch: bool = (ch != "")
		(s["empty_frame"] as Node3D).visible = not has_ch
		if s.has("empty_ring"):
			(s["empty_ring"] as Node3D).visible = not has_ch
		(s["empty_num"] as Label3D).visible = not has_ch
		(s["plank"] as Node3D).visible = has_ch
		if has_ch:
			_apply_slot_label(s, ch, bool(s["pre_locked"]))
		if i == changed_idx and added and has_ch:
			s["scale_cur"] = 0.28
			s["drop_y"] = 0.65
			s["glow"] = 1.0
			_spawn_sparkles(s["base_pos"] + Vector3(0.0, 0.55, 0.0), 12, _get_active_trail_colors())

	if _hero_state == "curious":
		_hero_state = "idle"
		if _hero_q_bubble != null:
			_hero_q_bubble.visible = false


func trigger_wobble() -> void:
	_wobble_timer = 0.65
	_hero_state = "curious"
	if _hero_q_bubble != null:
		_hero_q_bubble.visible = true
	for s in _slots:
		if str(s["letter"]) != "" and not bool(s["pre_locked"]):
			_set_plank_tint(s, Color("#FF6B6B"), Color("#C92A2A"))


func trigger_crossing(on_step: Callable, on_done: Callable, is_combo_boost: bool = false) -> void:
	if _spatial_active:
		hide_spatial_cubes(true)
	_on_step_cb = on_step
	_on_cross_done_cb = on_done
	_hero_state = "crossing"
	_cross_progress = 0.0
	_last_stepped_plank = -1
	if _hero_q_bubble != null:
		_hero_q_bubble.visible = false

	_cross_waypoints.clear()
	_cross_waypoints.append(_left_hero_pos)
	for i in range(_slots.size()):
		var s: Dictionary = _slots[i]
		s["locked"] = true
		s["glow"] = 1.0
		if bool(s["pre_locked"]) or is_bonus_bridge:
			_set_plank_tint(s, Color("#FFE066"), Color("#B8860B"))
		else:
			_set_plank_tint(s, Color("#51CF66"), Color("#2B8A3E"))
		var p: Vector3 = s["base_pos"]
		_cross_waypoints.append(Vector3(p.x, _deck_y, 0.0))
		_spawn_sparkles(p + Vector3(0.0, 0.4, 0.0), 7, [Color("#FFE066"), Color("#69DB7C"), Color("#FFFFFF")])
	_cross_waypoints.append(_right_hero_pos)

	if is_bonus_bridge or is_combo_boost:
		_spawn_confetti(Vector3(0.0, 2.2, 0.0), 28)
		if _bonus_crystal != null:
			_bonus_crystal.visible = false


func trigger_celebration() -> void:
	_hero_state = "celebrate"
	_celebrate_timer = 2.8
	_spawn_confetti(_right_hero_pos + Vector3(0.3, 1.4, 0.0), 48)
	_spawn_confetti(Vector3(0.0, 2.8, 0.0), 28)


func trigger_pan_next(on_done: Callable) -> void:
	_is_panning = true
	_pan_t = 0.0
	_on_pan_done_cb = on_done


func handle_screen_tap(screen_pos: Vector2) -> void:
	if _spatial_active or _camera == null or _hero_state != "idle":
		return
	var from: Vector3 = _camera.project_ray_origin(screen_pos)
	var dir: Vector3 = _camera.project_ray_normal(screen_pos)
	var hero_center: Vector3 = _left_hero_pos + Vector3(0.0, 0.78, 0.0)
	var proj_t: float = (hero_center - from).dot(dir)
	if proj_t > 0.0 and (from + dir * proj_t).distance_to(hero_center) <= 1.05:
		trigger_hero_tap_cheer()
		hero_tapped.emit()
		return
	if absf(dir.y) < 0.001:
		return
	var t: float = (_deck_y - from.y) / dir.y
	if t <= 0.0:
		return
	var hit: Vector3 = from + dir * t
	for i in range(_slots.size()):
		var p: Vector3 = _slots[i]["base_pos"]
		if absf(hit.x - p.x) <= _plank_w * 0.62 and absf(hit.z - p.z) <= 1.25:
			slot_tapped.emit(i)
			return


func trigger_hero_tap_cheer() -> void:
	_tap_cheer_timer = 0.68
	_spawn_sparkles(_left_hero_pos + Vector3(0.0, 1.25, 0.0), 14, _get_active_trail_colors())


# ==================== SCENE BUILDERS ====================
func _clear_children(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func _rebuild_bg_scenery() -> void:
	if _bg_scenery_root == null:
		return
	_clear_children(_bg_scenery_root)
	var pt: String = str(theme.get("prop_type", "forest"))
	var horiz: Color = theme.get("sky_horizon", Color("#BDE0FE"))
	var base_top: Color = theme.get("cliff_top", Color("#51CF66"))
	var base_body: Color = theme.get("cliff_body", Color("#8D6E63"))
	var tint_hill: Color = base_top.lerp(horiz, 0.16)
	var tint_rock: Color = base_body.lerp(horiz, 0.18)
	var hill_mat := _mat(tint_hill, 0.88, 0.0)
	var rock_mat := _mat(tint_rock, 0.90, 0.0)

	var spots: Array = [
		{"pos": Vector3(-20.5, -2.0, -25.0), "sx": 4.6, "sy": 2.9, "sz": 3.5},
		{"pos": Vector3(-11.8, -2.0, -20.5), "sx": 3.2, "sy": 2.1, "sz": 2.6},
		{"pos": Vector3(-3.8, -2.0, -31.0), "sx": 5.4, "sy": 3.6, "sz": 3.8},
		{"pos": Vector3(5.6, -2.0, -27.5), "sx": 4.0, "sy": 2.4, "sz": 3.0},
		{"pos": Vector3(13.2, -2.0, -21.0), "sx": 3.3, "sy": 2.2, "sz": 2.7},
		{"pos": Vector3(20.5, -2.0, -26.5), "sx": 4.8, "sy": 3.3, "sz": 3.6}
	]

	match pt:
		"snow":
			var snow_cap_mat := _mat(Color.WHITE.lerp(horiz, 0.22), 0.72, 0.0, 0.26)
			for i in range(spots.size()):
				var sp: Dictionary = spots[i]
				var pos: Vector3 = sp["pos"]
				var h: float = float(sp["sy"]) * (2.9 if i % 2 == 0 else 2.2)
				var r: float = float(sp["sx"]) * 0.95
				var m := _add_cone(_bg_scenery_root, pos + Vector3(0.0, h * 0.45, 0.0), r, h, rock_mat)
				(m.mesh as CylinderMesh).radial_segments = 8
				var cap := _add_cone(_bg_scenery_root, pos + Vector3(0.0, h * 0.76, 0.0), r * 0.44, h * 0.44, snow_cap_mat)
				(cap.mesh as CylinderMesh).radial_segments = 8
		"desert":
			var dune_mat := _mat(Color("#E6B85C").lerp(horiz, 0.36), 0.86, 0.0, 0.20)
			for i in range(spots.size()):
				var sp: Dictionary = spots[i]
				var pos: Vector3 = sp["pos"]
				_add_sphere(_bg_scenery_root, pos, Vector3(float(sp["sx"]) * 1.4, float(sp["sy"]) * 0.85, float(sp["sz"])), dune_mat)
				if i == 1 or i == 4:
					var pyr := _add_cone(_bg_scenery_root, pos + Vector3(0.0, 2.2, 1.4), 2.5, 4.6, dune_mat)
					(pyr.mesh as CylinderMesh).radial_segments = 4
					pyr.rotation_degrees.y = 45.0
		"volcano":
			var lava_mat := _unlit_mat(Color("#FF6B35").lerp(horiz, 0.20))
			var vrock_mat := _mat(Color("#3A2E39").lerp(horiz, 0.38), 0.92, 0.0, 0.16)
			for i in range(spots.size()):
				var sp: Dictionary = spots[i]
				var pos: Vector3 = sp["pos"]
				var h: float = float(sp["sy"]) * 2.5
				var r: float = float(sp["sx"]) * 0.92
				var peak := _add_cyl(_bg_scenery_root, pos + Vector3(0.0, h * 0.44, 0.0), r * 0.22, r, h, vrock_mat)
				(peak.mesh as CylinderMesh).radial_segments = 8
				if i % 2 == 0:
					_add_sphere(_bg_scenery_root, pos + Vector3(0.0, h * 0.90, 0.0), Vector3(r * 0.24, 0.35, r * 0.24), lava_mat)
		"space":
			var p_cols: Array[Color] = [Color("#74C0FC"), Color("#FF922B"), Color("#B197FC")]
			var p_pos: Array[Vector3] = [Vector3(-13.5, 4.6, -24.0), Vector3(0.5, 5.8, -30.0), Vector3(14.0, 3.8, -22.5)]
			var p_rad: Array[float] = [1.85, 2.35, 1.45]
			for i in range(3):
				var pl := Node3D.new()
				pl.position = p_pos[i]
				_add_sphere(pl, Vector3.ZERO, Vector3.ONE * p_rad[i], _mat(p_cols[i].lerp(horiz, 0.24), 0.62, 0.05, 0.36))
				if i == 1:
					var ring := MeshInstance3D.new()
					var tm := TorusMesh.new()
					tm.inner_radius = p_rad[i] * 1.28
					tm.outer_radius = p_rad[i] * 1.62
					ring.mesh = tm
					ring.rotation_degrees = Vector3(72.0, 0.0, -18.0)
					ring.material_override = _unlit_mat(Color("#FFE066").lerp(horiz, 0.24))
					pl.add_child(ring)
				_bg_scenery_root.add_child(pl)
		"castle", "crystal", "champion":
			var spire_col: Color = Color("#63E6BE") if pt == "crystal" else (Color("#FFD43B") if pt == "champion" else Color("#94A3B8"))
			var spire_mat := _mat(spire_col.lerp(horiz, 0.34), 0.45, 0.22, 0.30)
			for i in range(spots.size()):
				var sp: Dictionary = spots[i]
				var pos: Vector3 = sp["pos"]
				_add_sphere(_bg_scenery_root, pos, Vector3(float(sp["sx"]), float(sp["sy"]), float(sp["sz"])), hill_mat)
				var spire_h: float = float(sp["sy"]) * 1.35
				var spire := _add_cone(_bg_scenery_root, pos + Vector3(0.0, float(sp["sy"]) * 0.85, 0.0), 0.72, spire_h, spire_mat)
				(spire.mesh as CylinderMesh).radial_segments = 6 if pt == "crystal" else 8
		"beach":
			var sand_mat := _mat(Color("#F4D35E").lerp(horiz, 0.28), 0.82, 0.0, 0.22)
			var leaf_mat := _mat(Color("#2ECC71").lerp(horiz, 0.36), 0.72, 0.0, 0.20)
			var trunk_mat := _mat(Color("#A06B3B").lerp(horiz, 0.32), 0.88, 0.0, 0.14)
			for i in range(spots.size()):
				var sp: Dictionary = spots[i]
				var pos: Vector3 = sp["pos"]
				var r: float = float(sp["sx"]) * 0.92
				_add_cyl(_bg_scenery_root, pos + Vector3(0.0, 0.45, 0.0), r * 0.88, r * 1.05, 1.4, sand_mat)
				if i % 2 == 1:
					_add_cyl(_bg_scenery_root, pos + Vector3(0.0, 2.0, 0.0), 0.12, 0.20, 2.1, trunk_mat)
					_add_sphere(_bg_scenery_root, pos + Vector3(0.0, 3.05, 0.0), Vector3(1.15, 0.45, 1.15), leaf_mat)
		_:
			# Layered lush rolling hills & archipelagos (no giant white cones or flowerpots!)
			var far_mtn_mat := _mat(theme.get("accent", Color("#2D9C5A")).lerp(horiz, 0.28), 0.90, 0.0, 0.08)
			var mtn_specs := [
				{"x": -22.0, "z": -38.0, "sx": 9.8, "sy": 4.2, "sz": 5.5},
				{"x": -5.5, "z": -42.0, "sx": 12.2, "sy": 5.1, "sz": 6.0},
				{"x": 11.8, "z": -40.0, "sx": 10.6, "sy": 4.4, "sz": 5.5},
				{"x": 26.0, "z": -38.0, "sx": 9.2, "sy": 3.8, "sz": 5.2}
			]
			for ms in mtn_specs:
				_add_sphere(_bg_scenery_root, Vector3(float(ms["x"]), -2.4, float(ms["z"])), Vector3(float(ms["sx"]), float(ms["sy"]), float(ms["sz"])), far_mtn_mat)
			var pine_mat := _mat(Color("#2D8A4E").lerp(horiz, 0.30), 0.82, 0.0, 0.16)
			var pine_top_mat := _mat(Color("#40C057").lerp(horiz, 0.28), 0.78, 0.0, 0.18)
			var wf_mat := _unlit_mat(Color(0.68, 0.93, 1.0, 0.58), true)
			for i in range(spots.size()):
				var sp: Dictionary = spots[i]
				var pos: Vector3 = sp["pos"]
				var r: float = float(sp["sx"]) * 0.92
				var h: float = float(sp["sy"]) * (0.78 + float(i % 3) * 0.20)
				# Gentle organic rounded cliff + plush overhanging hill dome
				var cliff := _add_cyl(_bg_scenery_root, pos + Vector3(0.0, h * 0.24, 0.0), r * 0.98, r * 1.18, h * 0.72, rock_mat)
				(cliff.mesh as CylinderMesh).radial_segments = 16
				_add_sphere(_bg_scenery_root, pos + Vector3(0.0, h * 0.58, 0.0), Vector3(r * 1.05, h * 0.42, r * 0.88), hill_mat)
				var crown_y: float = pos.y + h * 0.92
				# Pine cluster silhouettes
				var tree_offsets: Array = [Vector3(-r * 0.34, 0.0, 0.2), Vector3(r * 0.28, 0.0, -0.15)]
				if i % 2 == 0:
					tree_offsets.append(Vector3(0.02, 0.0, -0.40))
				for ti in range(tree_offsets.size()):
					var off: Vector3 = tree_offsets[ti]
					var th: float = 1.45 + float(ti % 2) * 0.55
					var tr: float = 0.58 + float(ti % 2) * 0.14
					var t1 := _add_cone(_bg_scenery_root, Vector3(pos.x + off.x, crown_y + th * 0.32, pos.z + off.z), tr, th, pine_mat)
					(t1.mesh as CylinderMesh).radial_segments = 8
					var t2 := _add_cone(_bg_scenery_root, Vector3(pos.x + off.x, crown_y + th * 0.72, pos.z + off.z), tr * 0.68, th * 0.72, pine_top_mat)
					(t2.mesh as CylinderMesh).radial_segments = 8
				# Shimmering cyan waterfall strip on two mid-ground cliff faces
				if (pt == "forest" or pt == "river") and (i == 1 or i == 4):
					var wf := MeshInstance3D.new()
					var wfm := BoxMesh.new()
					wfm.size = Vector3(0.48, h * 0.72, 0.16)
					wf.mesh = wfm
					wf.position = Vector3(pos.x + (0.25 if i == 1 else -0.25), pos.y + h * 0.26, pos.z + r * 0.96)
					wf.material_override = wf_mat
					_bg_scenery_root.add_child(wf)


func _rebuild_islands() -> void:
	_clear_children(_left_island)
	_clear_children(_right_island)
	_foam_rings.clear()
	_lantern_halos.clear()
	_build_island_into(_left_island, -_cliff_edge_x - 2.4, -1.0)
	_build_island_into(_right_island, _cliff_edge_x + 2.4, 1.0)


func _build_island_into(target: Node3D, center_x: float, side_sign: float) -> void:
	# Multi-tier sculpted rounded stylized island (smooth 24-segment curves)
	var body := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 2.45
	bm.bottom_radius = 1.90
	bm.height = 3.2
	bm.radial_segments = 24
	body.mesh = bm
	body.position = Vector3(center_x, -1.92, -0.15)
	body.scale = Vector3(1.12, 1.0, 0.90)
	body.material_override = _mat(theme["cliff_body"], 0.80, 0.0, 0.16)
	target.add_child(body)

	var skirt := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 2.02
	sm.bottom_radius = 1.65
	sm.height = 1.4
	sm.radial_segments = 24
	skirt.mesh = sm
	skirt.position = Vector3(center_x, -3.05, -0.15)
	skirt.scale = Vector3(1.12, 1.0, 0.90)
	skirt.material_override = _mat(theme["cliff_shadow"], 0.90, 0.0, 0.10)
	target.add_child(skirt)

	# Stylized geological cliff strata bands + subtle flush angular rock facets
	var strata_a := _add_cyl(target, Vector3(center_x, -1.05, -0.15), 2.34, 2.22, 0.34, _mat((theme["cliff_body"] as Color).darkened(0.14), 0.88, 0.0, 0.10))
	(strata_a.mesh as CylinderMesh).radial_segments = 24
	strata_a.scale = Vector3(1.12, 1.0, 0.90)
	var strata_b := _add_cyl(target, Vector3(center_x, -1.78, -0.15), 2.16, 2.04, 0.28, _mat((theme["cliff_shadow"] as Color).lightened(0.08), 0.90, 0.0, 0.08))
	(strata_b.mesh as CylinderMesh).radial_segments = 24
	strata_b.scale = Vector3(1.12, 1.0, 0.90)
	var rock_mat := _mat((theme["cliff_shadow"] as Color).darkened(0.04), 0.88, 0.0, 0.12)
	for ri in range(4):
		var ang: float = 0.28 + float(ri) * 0.84
		var rx: float = cos(ang) * 2.05 * 1.12
		var rz: float = sin(ang) * 1.98 * 0.90
		var rblk := _add_cyl(target, Vector3(center_x + rx, -1.45 - float(ri % 2) * 0.36, -0.15 + rz), 0.28, 0.38, 0.72, rock_mat)
		(rblk.mesh as CylinderMesh).radial_segments = 6
		rblk.rotation = Vector3(0.08, ang, (0.12 if ri % 2 == 0 else -0.10))

	var cap := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 2.54
	cm.bottom_radius = 2.70
	cm.height = 0.44
	cm.radial_segments = 24
	cap.mesh = cm
	cap.position = Vector3(center_x, -0.22, -0.15)
	cap.scale = Vector3(1.13, 1.0, 0.92)
	cap.material_override = _mat(theme["cliff_top"], 0.62, 0.0, 0.24)
	target.add_child(cap)

	# Plush overhanging grass lip bevel
	var lip := MeshInstance3D.new()
	var ltm := TorusMesh.new()
	ltm.inner_radius = 2.18
	ltm.outer_radius = 2.66
	ltm.rings = 28
	ltm.ring_segments = 10
	lip.mesh = ltm
	lip.position = Vector3(center_x, -0.06, -0.15)
	lip.scale = Vector3(1.13, 0.38, 0.92)
	lip.material_override = _mat(theme["cliff_top"], 0.60, 0.0, 0.26)
	target.add_child(lip)

	var strip := MeshInstance3D.new()
	var stm := CylinderMesh.new()
	stm.top_radius = 2.28
	stm.bottom_radius = 2.38
	stm.height = 0.08
	stm.radial_segments = 24
	strip.mesh = stm
	strip.position = Vector3(center_x, 0.02, -0.15)
	strip.scale = Vector3(1.11, 1.0, 0.90)
	strip.material_override = _mat((theme["cliff_top"] as Color).darkened(0.10), 0.68, 0.0, 0.14)
	target.add_child(strip)

	# Subtle stepping stones leading toward the bridge entrance
	var stone_mat := _mat(Color("#E2E8F0").lerp(theme["cliff_highlight"], 0.16), 0.72, 0.0, 0.20)
	for si in range(3):
		var st_x: float = center_x - side_sign * (0.45 + float(si) * 0.72)
		var st_z: float = sin(float(si) * 1.4) * 0.16
		var stone := _add_cyl(target, Vector3(st_x, 0.055, st_z), 0.30 - float(si % 2) * 0.05, 0.34, 0.06, stone_mat)
		(stone.mesh as CylinderMesh).radial_segments = 10

	# Small grass tuft clusters near edges for tactile detail
	var tuft_mat := _mat(theme["cliff_highlight"], 0.55, 0.0, 0.26)
	var tuft_positions: Array[Vector3] = [
		Vector3(center_x + side_sign * 1.25, 0.05, 0.92),
		Vector3(center_x + side_sign * 0.25, 0.05, 1.28),
		Vector3(center_x - side_sign * 0.95, 0.05, -1.18),
		Vector3(center_x + side_sign * 1.55, 0.05, -0.58)
	]
	for tp in tuft_positions:
		for bi in range(3):
			var ba: float = float(bi) * 2.1
			var blade := _add_cone(target, tp + Vector3(cos(ba) * 0.10, 0.12, sin(ba) * 0.10), 0.065, 0.28, tuft_mat)
			blade.rotation = Vector3(sin(ba) * 0.28, 0.0, -cos(ba) * 0.28)
			(blade.mesh as CylinderMesh).radial_segments = 6

	# Single crisp hugging animated water foam shoreline ring
	var foam := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 2.02
	tm.outer_radius = 2.34
	tm.rings = 28
	tm.ring_segments = 8
	foam.mesh = tm
	foam.position = Vector3(center_x, -2.02, -0.15)
	foam.scale = Vector3(1.13, 0.18, 0.92)
	foam.material_override = _unlit_mat(Color(1.0, 1.0, 1.0, 0.42), true)
	target.add_child(foam)
	_foam_rings.append(foam)

	# Modernized bridge anchor posts with brass collars, blob shadows & glowing warm lanterns
	var post_x: float = center_x - side_sign * 2.38
	var post_mat := _mat(Color("#7F4F24"), 0.72, 0.0, 0.18)
	var brass_mat := _mat(Color("#F4C430"), 0.28, 0.60, 0.30, 0.45)
	var glow_mat := _unlit_mat(Color("#FFF6CC"))
	var iron_mat := _mat(Color("#4A3728"), 0.50, 0.38, 0.20)
	for pz in [-0.72, 0.72]:
		_add_blob_shadow(target, Vector3(post_x, 0.05, pz), 0.30, 0.30)
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.12
		pm.bottom_radius = 0.16
		pm.height = 1.08
		post.mesh = pm
		post.position = Vector3(post_x, 0.44, pz)
		post.material_override = post_mat
		target.add_child(post)

		_add_cyl(target, Vector3(post_x, 0.94, pz), 0.145, 0.145, 0.10, brass_mat)
		_add_sphere(target, Vector3(post_x, 1.11, pz), Vector3(0.15, 0.16, 0.15), glow_mat)
		_add_cyl(target, Vector3(post_x, 1.28, pz), 0.02, 0.19, 0.13, iron_mat)
		# Soft warm lantern aura halo (pulsed in _process)
		var lh := _add_sphere(target, Vector3(post_x, 1.11, pz), Vector3(0.32, 0.32, 0.32), _unlit_mat(Color(1.0, 0.90, 0.52, 0.32), true))
		_lantern_halos.append(lh)


func _rebuild_props_and_goal() -> void:
	_clear_children(_props_root)
	_clear_children(_goal_root)
	_sway_nodes.clear()
	_flag_segs.clear()
	_chest_lid = null
	_chest_star = null
	_flag_cloth = null

	var pt: String = str(theme.get("prop_type", "forest"))
	var lx: float = -_cliff_edge_x - 2.2
	var rx: float = _cliff_edge_x + 2.4

	match pt:
		"forest":
			_props_root.add_child(_make_pine(Vector3(lx - 0.3, 0, -1.25), 1.05, Color("#2D8A4E"), Color("#40B366")))
			_props_root.add_child(_make_pine(Vector3(lx + 0.55, 0, -1.45), 0.78, Color("#2D8A4E"), Color("#40B366")))
			_props_root.add_child(_make_pine(Vector3(rx + 0.1, 0, -1.35), 0.92, Color("#2D8A4E"), Color("#40B366")))
			_props_root.add_child(_make_mushroom(Vector3(lx - 0.55, 0, 0.95)))
			_props_root.add_child(_make_flower(Vector3(lx + 0.6, 0, 1.05), Color("#FF758F")))
			_props_root.add_child(_make_flower(Vector3(rx - 0.5, 0, 1.0), Color("#FFE066")))
		"river":
			_props_root.add_child(_make_pine(Vector3(lx - 0.2, 0, -1.3), 0.95, Color("#2D8A4E"), Color("#40B366")))
			_props_root.add_child(_make_rock(Vector3(lx + 0.65, 0, -1.05), 0.48, Color("#94A3B8")))
			_props_root.add_child(_make_rock(Vector3(rx - 0.15, 0, -1.2), 0.55, Color("#94A3B8")))
			_props_root.add_child(_make_flower(Vector3(lx - 0.4, 0, 1.0), Color("#74C0FC")))
			_props_root.add_child(_make_flower(Vector3(rx + 0.2, 0, 0.95), Color("#FFD166")))
		"beach":
			_props_root.add_child(_make_palm(Vector3(lx - 0.25, 0, -1.15), 1.0))
			_props_root.add_child(_make_palm(Vector3(rx + 0.25, 0, -1.2), 0.85))
			_props_root.add_child(_make_rock(Vector3(lx + 0.6, 0, 1.05), 0.36, Color("#CBD5E1")))
		"meadow":
			_props_root.add_child(_make_pine(Vector3(lx - 0.4, 0, -1.3), 0.95, Color("#37B24D"), Color("#69DB7C")))
			_props_root.add_child(_make_flower(Vector3(lx + 0.4, 0, 1.0), Color("#FF6B6B")))
			_props_root.add_child(_make_flower(Vector3(lx - 0.1, 0, 1.25), Color("#FFE066")))
			_props_root.add_child(_make_flower(Vector3(lx - 0.7, 0, 0.95), Color("#DA77F2")))
			_props_root.add_child(_make_flower(Vector3(rx - 0.5, 0, 1.05), Color("#FF8787")))
			_props_root.add_child(_make_flower(Vector3(rx + 0.1, 0, 1.2), Color("#74C0FC")))
		"desert":
			_props_root.add_child(_make_cactus(Vector3(lx - 0.3, 0, -1.15)))
			_props_root.add_child(_make_pyramid(Vector3(lx + 0.65, 0, -1.3), 1.15))
			_props_root.add_child(_make_pyramid(Vector3(rx + 0.2, 0, -1.25), 0.95))
		"snow":
			_props_root.add_child(_make_pine(Vector3(lx - 0.35, 0, -1.25), 1.05, Color("#3B8C88"), Color("#E7F5FF")))
			_props_root.add_child(_make_snowman(Vector3(lx + 0.55, 0, 0.95)))
			_props_root.add_child(_make_pine(Vector3(rx + 0.2, 0, -1.3), 0.90, Color("#3B8C88"), Color("#E7F5FF")))
		"volcano":
			_props_root.add_child(_make_crystal(Vector3(lx - 0.35, 0, -1.2), Color("#FF6B35"), 1.35))
			_props_root.add_child(_make_rock(Vector3(lx + 0.55, 0, -1.15), 0.52, Color("#2B2D42")))
			_props_root.add_child(_make_crystal(Vector3(rx + 0.2, 0, -1.2), Color("#FFA94D"), 1.2))
		"crystal":
			_props_root.add_child(_make_crystal(Vector3(lx - 0.35, 0, -1.2), Color("#38D9A9"), 1.55))
			_props_root.add_child(_make_crystal(Vector3(lx + 0.5, 0, -1.1), Color("#74C0FC"), 1.05))
			_props_root.add_child(_make_crystal(Vector3(rx + 0.2, 0, -1.2), Color("#DA77F2"), 1.45))
		"castle":
			_props_root.add_child(_make_tower(Vector3(lx - 0.4, 0, -1.25), Color("#868E96")))
			_props_root.add_child(_make_torch(Vector3(lx + 0.65, 0, 0.95)))
			_props_root.add_child(_make_tower(Vector3(rx + 0.25, 0, -1.25), Color("#868E96")))
		"space":
			_props_root.add_child(_make_planet(Vector3(lx - 0.1, 1.55, -1.7)))
			_props_root.add_child(_make_star_pillar(Vector3(lx + 0.65, 0, 0.95)))
			_props_root.add_child(_make_star_pillar(Vector3(rx + 0.25, 0, -1.15)))
		"champion":
			_props_root.add_child(_make_tower(Vector3(lx - 0.4, 0, -1.25), Color("#FFD43B")))
			_props_root.add_child(_make_star_pillar(Vector3(lx + 0.6, 0, 1.0)))
			_props_root.add_child(_make_tower(Vector3(rx + 0.25, 0, -1.25), Color("#FFD43B")))
		_:
			_props_root.add_child(_make_star_pillar(Vector3(lx - 0.2, 0, -1.2)))
			_props_root.add_child(_make_star_pillar(Vector3(rx + 0.2, 0, -1.25)))

	var goal_pos := Vector3(_cliff_edge_x + 1.9, 0.0, -0.05)
	if is_final_bridge:
		_build_treasure_chest(goal_pos)
	else:
		_build_flag(goal_pos)


func _make_pine(pos: Vector3, sc: float, col1: Color, col2: Color) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.scale = Vector3.ONE * sc
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.72, 0.66)
	_add_cyl(n, Vector3(0, 0.36, 0), 0.14, 0.19, 0.72, _mat(Color("#6F4518"), 0.88, 0.0, 0.14))
	var crown := Node3D.new()
	crown.position = Vector3(0, 0.56, 0)
	_add_cone(crown, Vector3(0, 0.42, 0), 0.84, 1.05, _mat(col1.darkened(0.10), 0.72, 0.0, 0.22))
	_add_cone(crown, Vector3(0, 0.96, 0), 0.66, 0.96, _mat(col1, 0.68, 0.0, 0.25))
	_add_cone(crown, Vector3(0, 1.44, 0), 0.46, 0.84, _mat(col2, 0.64, 0.0, 0.28))
	n.add_child(crown)
	_sway_nodes.append({"node": crown, "phase": pos.x * 0.7, "amp": 0.045, "speed": 1.8})
	return n


func _make_palm(pos: Vector3, sc: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.scale = Vector3.ONE * sc
	_add_blob_shadow(n, Vector3(0.1, 0.05, 0), 0.72, 0.62)
	for i in range(4):
		var seg := _add_cyl(n, Vector3(float(i) * 0.09, 0.25 + float(i) * 0.45, 0.0), 0.13 - float(i) * 0.015, 0.16 - float(i) * 0.015, 0.55, _mat(Color("#A06B3B"), 0.85, 0.0, 0.16))
		seg.rotation.z = -0.15
	var top := Node3D.new()
	top.position = Vector3(0.32, 1.92, 0.0)
	var leaf_mat := _mat(Color("#2ECC71"), 0.62, 0.0, 0.26)
	for i in range(5):
		var a: float = TAU * float(i) / 5.0
		var leaf := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.95, 0.07, 0.28)
		leaf.mesh = bm
		leaf.position = Vector3(cos(a) * 0.46, -0.05, sin(a) * 0.46)
		leaf.rotation = Vector3(0.0, -a, -0.32)
		leaf.material_override = leaf_mat
		top.add_child(leaf)
	n.add_child(top)
	_sway_nodes.append({"node": top, "phase": pos.x * 0.6, "amp": 0.055, "speed": 1.6})
	return n


func _make_cactus(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.45, 0.42)
	var cm := _mat(Color("#2F9E44"), 0.72, 0.0, 0.24)
	_add_cyl(n, Vector3(0, 0.85, 0), 0.18, 0.20, 1.7, cm)
	_add_cyl(n, Vector3(-0.34, 1.0, 0), 0.11, 0.11, 0.55, cm).rotation.z = 0.55
	_add_cyl(n, Vector3(0.34, 0.78, 0), 0.11, 0.11, 0.5, cm).rotation.z = -0.55
	return n


func _make_pyramid(pos: Vector3, sc: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), sc * 0.85, sc * 0.85)
	var p := _add_cone(n, Vector3(0, sc * 0.55, 0), sc * 0.78, sc * 1.1, _mat(Color("#E6B85C"), 0.78, 0.0, 0.22))
	(p.mesh as CylinderMesh).radial_segments = 4
	p.rotation_degrees.y = 45.0
	return n


func _make_snowman(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.46, 0.46)
	var snow := _mat(Color("#FFFFFF"), 0.70, 0.0, 0.28)
	_add_sphere(n, Vector3(0, 0.32, 0), Vector3(0.34, 0.30, 0.34), snow)
	_add_sphere(n, Vector3(0, 0.76, 0), Vector3(0.24, 0.22, 0.24), snow)
	_add_cyl(n, Vector3(0, 0.56, 0), 0.22, 0.22, 0.09, _mat(Color("#FF595E"), 0.55, 0.0, 0.24))
	_add_cone(n, Vector3(0, 0.76, 0.26), 0.05, 0.20, _mat(Color("#FF922B"), 0.5, 0.0, 0.24)).rotation_degrees.x = 90.0
	return n


func _make_crystal(pos: Vector3, col: Color, h: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.48, 0.48)
	var mat := _mat(col, 0.18, 0.30, 0.38, 0.75)
	var main := _add_cone(n, Vector3(0, h * 0.5, 0), 0.32, h, mat)
	(main.mesh as CylinderMesh).radial_segments = 6
	var side := _add_cone(n, Vector3(0.32, h * 0.32, 0.12), 0.20, h * 0.68, mat)
	side.rotation.z = -0.35
	(side.mesh as CylinderMesh).radial_segments = 6
	return n


func _make_tower(pos: Vector3, stone_col: Color) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.68, 0.68)
	_add_cyl(n, Vector3(0, 0.95, 0), 0.45, 0.50, 1.9, _mat(stone_col, 0.68, 0.12, 0.24))
	_add_cone(n, Vector3(0, 2.25, 0), 0.60, 0.85, _mat(Color("#E63946"), 0.50, 0.0, 0.28))
	return n


func _make_torch(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.26, 0.26)
	_add_cyl(n, Vector3(0, 0.45, 0), 0.08, 0.10, 0.9, _mat(Color("#5C4033"), 0.82, 0.0, 0.14))
	_add_sphere(n, Vector3(0, 0.98, 0), Vector3(0.18, 0.24, 0.18), _unlit_mat(Color("#FF922B")))
	_add_sphere(n, Vector3(0, 0.98, 0), Vector3(0.32, 0.36, 0.32), _unlit_mat(Color(1.0, 0.62, 0.22, 0.30), true))
	return n


func _make_planet(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_sphere(n, Vector3.ZERO, Vector3(0.55, 0.55, 0.55), _mat(Color("#FF9F1C"), 0.44, 0.10, 0.34, 0.35))
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.72
	tm.outer_radius = 0.92
	ring.mesh = tm
	ring.rotation_degrees = Vector3(72, 0, 20)
	ring.material_override = _unlit_mat(Color("#FFE066"))
	n.add_child(ring)
	return n


func _make_mushroom(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.34, 0.32)
	_add_cyl(n, Vector3(0, 0.14, 0), 0.09, 0.12, 0.28, _mat(Color("#FFF3E0"), 0.76, 0.0, 0.18))
	_add_sphere(n, Vector3(0, 0.31, 0), Vector3(0.25, 0.15, 0.25), _mat(Color("#FF595E"), 0.38, 0.0, 0.30, 0.45))
	var spot_mat := _mat(Color("#FFFFFF"), 0.55, 0.0, 0.15)
	for sp in [Vector3(-0.11, 0.41, 0.10), Vector3(0.11, 0.40, 0.08), Vector3(0.0, 0.43, -0.10)]:
		_add_sphere(n, sp, Vector3(0.055, 0.032, 0.055), spot_mat)
	return n


func _make_flower(pos: Vector3, petal_col: Color) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.32, 0.30)
	var stem_mat := _mat(Color("#2D9C5A"), 0.78, 0.0, 0.18)
	var petal_mat := _mat(petal_col, 0.40, 0.0, 0.28, 0.25)
	var center_mat := _mat(Color("#FFE066"), 0.42, 0.0, 0.20)
	var cluster: Array = [
		{"off": Vector3(0.0, 0.0, 0.0), "h": 0.28, "r": 0.13},
		{"off": Vector3(-0.17, 0.0, 0.10), "h": 0.21, "r": 0.10},
		{"off": Vector3(0.16, 0.0, -0.06), "h": 0.24, "r": 0.11}
	]
	for fl in cluster:
		var o: Vector3 = fl["off"]
		var h: float = float(fl["h"])
		var r: float = float(fl["r"])
		_add_cyl(n, Vector3(o.x, h * 0.5, o.z), 0.025, 0.03, h, stem_mat)
		_add_sphere(n, Vector3(o.x, h + 0.02, o.z), Vector3(r, 0.065, r), petal_mat)
		_add_sphere(n, Vector3(o.x, h + 0.06, o.z), Vector3(r * 0.42, 0.04, r * 0.42), center_mat)
	_sway_nodes.append({"node": n, "phase": pos.x * 1.1, "amp": 0.06, "speed": 2.4})
	return n


func _make_rock(pos: Vector3, r: float, col: Color) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), r * 1.12, r * 1.05)
	_add_sphere(n, Vector3(0, r * 0.32, 0), Vector3(r, r * 0.65, r), _mat(col, 0.86, 0.0, 0.18))
	return n


func _make_star_pillar(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_add_blob_shadow(n, Vector3(0, 0.05, 0), 0.32, 0.32)
	_add_cyl(n, Vector3(0, 0.5, 0), 0.14, 0.18, 1.0, _mat(Color("#F3F0FF"), 0.62, 0.0, 0.24))
	var gem := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.4, 0.4, 0.4)
	gem.mesh = gm
	gem.position.y = 1.35
	gem.rotation_degrees = Vector3(45, 45, 0)
	gem.material_override = _unlit_mat(Color("#FFE066"))
	n.add_child(gem)
	return n


func _build_flag(pos: Vector3) -> void:
	var fg := Node3D.new()
	fg.position = pos
	_add_blob_shadow(fg, Vector3(0, 0.05, 0), 0.32, 0.32)
	_add_cyl(fg, Vector3(0, 1.0, 0), 0.055, 0.068, 2.0, _mat(Color("#5C4033"), 0.78, 0.0, 0.18))
	_add_sphere(fg, Vector3(0, 2.06, 0), Vector3(0.13, 0.13, 0.13), _mat(Color("#FFE066"), 0.25, 0.62, 0.30, 0.5))
	# 3-segment hinged waving flag cloth with bright gold star emblem
	var cloth_mat := _mat(Color("#FF595E"), 0.48, 0.0, 0.28, 0.18)
	var parent_seg: Node3D = fg
	var seg_w: float = 0.36
	for si in range(3):
		var pivot := Node3D.new()
		pivot.position = Vector3(0.05 if si == 0 else seg_w, 1.66 if si == 0 else 0.0, 0.0)
		var seg := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(seg_w + 0.02, 0.56 - float(si) * 0.03, 0.055)
		seg.mesh = fm
		seg.position = Vector3(seg_w * 0.5, 0.0, 0.0)
		seg.material_override = cloth_mat
		pivot.add_child(seg)
		if si == 0:
			_flag_cloth = seg
		if si == 1:
			var emb := _add_sphere(pivot, Vector3(seg_w * 0.5, 0.0, 0.036), Vector3(0.10, 0.10, 0.02), _unlit_mat(Color("#FFE066")))
			emb.name = "StarEmblem"
		parent_seg.add_child(pivot)
		_flag_segs.append(pivot)
		parent_seg = pivot
	_goal_root.add_child(fg)


func _build_treasure_chest(pos: Vector3) -> void:
	var ch := Node3D.new()
	ch.position = pos
	_add_blob_shadow(ch, Vector3(0, 0.05, 0), 0.85, 0.65)
	var wood_mat := _mat(Color("#A0522D"), 0.70, 0.05, 0.18)
	var gold_mat := _mat(Color("#FFD166"), 0.24, 0.78, 0.30, 0.55)

	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.15, 0.68, 0.80)
	base.mesh = bm
	base.position.y = 0.34
	base.material_override = wood_mat
	ch.add_child(base)

	var trim := MeshInstance3D.new()
	var trm := BoxMesh.new()
	trm.size = Vector3(1.19, 0.12, 0.84)
	trim.mesh = trm
	trim.position.y = 0.60
	trim.material_override = gold_mat
	ch.add_child(trim)

	var lock := MeshInstance3D.new()
	var lkm := BoxMesh.new()
	lkm.size = Vector3(0.22, 0.24, 0.10)
	lock.mesh = lkm
	lock.position = Vector3(0.0, 0.56, 0.43)
	lock.material_override = gold_mat
	ch.add_child(lock)

	_chest_lid = Node3D.new()
	_chest_lid.position = Vector3(0.0, 0.68, -0.40)
	var lid_mesh := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(1.17, 0.32, 0.82)
	lid_mesh.mesh = lm
	lid_mesh.position = Vector3(0.0, 0.16, 0.40)
	lid_mesh.material_override = _mat(Color("#C06C38"), 0.64, 0.05, 0.20)
	_chest_lid.add_child(lid_mesh)
	ch.add_child(_chest_lid)

	_chest_star = MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.46, 0.46, 0.46)
	_chest_star.mesh = sm
	_chest_star.position = Vector3(0.0, 1.65, 0.0)
	_chest_star.rotation_degrees = Vector3(45, 45, 0)
	_chest_star.material_override = _unlit_mat(Color("#FFE066"))
	_add_sphere(_chest_star, Vector3.ZERO, Vector3(0.48, 0.48, 0.48), _unlit_mat(Color(1.0, 0.88, 0.35, 0.30), true))
	ch.add_child(_chest_star)

	_goal_root.add_child(ch)


func _rebuild_bridge_slots() -> void:
	_clear_children(_bridge_root)
	_slots.clear()
	_bonus_crystal = null

	# Two catenary bridge ropes (tinted by active Bridge Skin)
	var bskin: Dictionary = ShopData.get_bridge_skin(bridge_skin_id)
	var rope_col: Color = Color("#F59F00") if is_bonus_bridge else bskin.get("rope", Color("#7F4F24"))
	var rope_mat := _mat(rope_col, 0.62 if is_bonus_bridge else 0.82, 0.18 if is_bonus_bridge else float(bskin.get("metallic", 0.0)))
	var left_x: float = -_cliff_edge_x
	var right_x: float = _cliff_edge_x
	for rz in [-0.72, 0.72]:
		var segs: int = 14
		for i in range(segs):
			var u0: float = float(i) / float(segs)
			var u1: float = float(i + 1) / float(segs)
			var p0 := Vector3(lerpf(left_x, right_x, u0), 0.50 - sin(u0 * PI) * 0.16, rz)
			var p1 := Vector3(lerpf(left_x, right_x, u1), 0.50 - sin(u1 * PI) * 0.16, rz)
			var seg := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.042
			cm.bottom_radius = 0.042
			cm.height = p0.distance_to(p1)
			seg.mesh = cm
			seg.position = (p0 + p1) * 0.5
			seg.quaternion = Quaternion(Vector3.UP, (p1 - p0).normalized())
			seg.material_override = rope_mat
			_bridge_root.add_child(seg)

	# Floating 3D Bonus Crystal above bonus bridges!
	if is_bonus_bridge:
		_bonus_crystal = Node3D.new()
		_bonus_crystal.position = Vector3(0.0, 2.35, 0.0)
		var cm := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.38, 0.38, 0.38)
		cm.mesh = bm
		cm.rotation_degrees = Vector3(45, 45, 0)
		cm.material_override = _unlit_mat(Color("#FFC300"))
		_bonus_crystal.add_child(cm)
		var lbl_b := Label3D.new()
		lbl_b.text = "2×"
		lbl_b.font = _font_bold
		lbl_b.font_size = 96
		lbl_b.pixel_size = 0.0066
		lbl_b.modulate = Color("#FFE066")
		lbl_b.outline_modulate = Color("#1B2A4A")
		lbl_b.outline_size = 24
		lbl_b.position = Vector3(0.0, 0.62, 0.0)
		lbl_b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl_b.no_depth_test = true
		_bonus_crystal.add_child(lbl_b)
		_bridge_root.add_child(_bonus_crystal)

	# Adjust Label3D size gently for 7..9 letter bridges so letters & numbers pop clearly on phones
	var lbl_px: float = 0.0080 if gap_count <= 5 else (0.0072 if gap_count <= 7 else 0.0064)
	_base_lbl_px = lbl_px
	var num_px: float = 0.0078 if gap_count <= 6 else 0.0064

	var start_x: float = -float(gap_count - 1) * _slot_spacing * 0.5
	for i in range(gap_count):
		var is_pre_locked: bool = locked_slots.has(i)
		var slot_pos := Vector3(start_x + float(i) * _slot_spacing, _deck_y - 0.14, 0.0)
		var slot_root := Node3D.new()
		slot_root.position = slot_pos
		_bridge_root.add_child(slot_root)

		var empty_frame := MeshInstance3D.new()
		var efm := BoxMesh.new()
		efm.size = Vector3(_plank_w, 0.22, 1.16)
		empty_frame.mesh = efm
		var empty_mat: StandardMaterial3D = _unlit_mat(Color("#FFBE0B", 0.52), true)
		empty_frame.material_override = empty_mat
		slot_root.add_child(empty_frame)

		# Hovering glowing portal ring above empty slots
		var empty_ring := MeshInstance3D.new()
		var ertm := TorusMesh.new()
		ertm.inner_radius = _plank_w * 0.34
		ertm.outer_radius = _plank_w * 0.44
		ertm.rings = 24
		ertm.ring_segments = 8
		empty_ring.mesh = ertm
		empty_ring.position = Vector3(0.0, 0.42, 0.0)
		var empty_ring_mat: StandardMaterial3D = _unlit_mat(Color("#FFE066", 0.85), true)
		empty_ring.material_override = empty_ring_mat
		slot_root.add_child(empty_ring)

		var empty_num := Label3D.new()
		empty_num.text = str(i + 1) if _format_case_enabled else "?"
		empty_num.font = _font_bold
		empty_num.font_size = 112
		empty_num.pixel_size = num_px
		empty_num.modulate = Color("#FFD43B") if not _format_case_enabled else Color("#FFFFFF")
		empty_num.outline_modulate = Color("#1B2A4A")
		empty_num.outline_size = 26
		empty_num.position = Vector3(0.0, 1.05, 0.0)
		empty_num.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		empty_num.no_depth_test = true
		slot_root.add_child(empty_num)

		var plank := Node3D.new()
		plank.visible = is_pre_locked
		slot_root.add_child(plank)

		var skin_top: Color = bskin.get("top", Color("#F7BE60"))
		var skin_base: Color = bskin.get("base", Color("#B06A1E"))
		if bool(bskin.get("rainbow", false)):
			var rb_cols: Array[Color] = [Color("#FF6B6B"), Color("#FFA94D"), Color("#FFD43B"), Color("#51CF66"), Color("#4DABF7"), Color("#B197FC")]
			skin_top = rb_cols[i % rb_cols.size()]
			skin_base = skin_top.darkened(0.28)
		var top_col: Color = Color("#FFE066") if is_pre_locked else skin_top
		var base_col: Color = Color("#B8860B") if is_pre_locked else skin_base
		var rough_v: float = 0.36 if is_pre_locked else float(bskin.get("roughness", 0.52))
		var metal_v: float = 0.35 if is_pre_locked else float(bskin.get("metallic", 0.05))
		if _slot_tints.has(i):
			top_col = _slot_tints[i]
			base_col = top_col.darkened(0.28)

		var plank_base := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(_plank_w, 0.30, 1.24)
		plank_base.mesh = pbm
		plank_base.position.y = -0.06
		plank_base.material_override = _mat(base_col, minf(0.9, rough_v + 0.18), metal_v * 0.8)
		plank.add_child(plank_base)

		var plank_top := MeshInstance3D.new()
		var ptm := BoxMesh.new()
		ptm.size = Vector3(_plank_w - 0.04, 0.16, 1.16)
		plank_top.mesh = ptm
		plank_top.position.y = 0.09
		var top_mat: StandardMaterial3D = _mat(top_col, rough_v, metal_v)
		top_mat.clearcoat_enabled = true
		top_mat.clearcoat = 0.35
		top_mat.clearcoat_roughness = 0.25
		plank_top.material_override = top_mat
		plank.add_child(plank_top)

		# Sleek brass/wood side trim strips for modern depth
		var trim_mat := _mat(Color("#D4A33A") if is_pre_locked else base_col.darkened(0.18), 0.40, 0.35)
		for sz in [-0.61, 0.61]:
			var trim := MeshInstance3D.new()
			var trbm := BoxMesh.new()
			trbm.size = Vector3(_plank_w, 0.08, 0.08)
			trim.mesh = trbm
			trim.position = Vector3(0.0, 0.04, sz)
			trim.material_override = trim_mat
			plank.add_child(trim)

		var bolt_mat := _mat(Color("#FFFFFF") if is_pre_locked else Color("#F4C430"), 0.30, 0.55)
		for bx in [-1.0, 1.0]:
			for bz in [-1.0, 1.0]:
				var bolt := _add_cyl(plank, Vector3(bx * (_plank_w * 0.35), 0.17, bz * 0.42), 0.042, 0.042, 0.06, bolt_mat)
				bolt.name = "Bolt"

		var vr_mat := _mat(Color("#E9C46A"), 0.45, 0.35)
		for rz in [-0.60, 0.60]:
			_add_cyl(plank, Vector3(0.0, 0.42, rz), 0.025, 0.025, 0.68, vr_mat)

		# Subtle circular medallion pedestal disc on top of plank for 3D tokens
		var ped_r: float = minf(_plank_w * 0.38, 0.44)
		var ped_disc := _add_cyl(plank, Vector3(0.0, 0.185, 0.0), ped_r, ped_r * 1.06, 0.045, _mat(top_col.lightened(0.28), 0.28, 0.18, 0.30, 0.55))
		(ped_disc.mesh as CylinderMesh).radial_segments = 20

		# Real sculpted 3D geometric token container (used instead of flat 2D emojis)
		var token_3d_root := Node3D.new()
		token_3d_root.position = Vector3(0.0, 0.88, 0.0)
		var tok_sc: float = clampf(_plank_w / 0.95, 0.78, 1.18)
		token_3d_root.scale = Vector3.ONE * tok_sc
		token_3d_root.visible = false
		plank.add_child(token_3d_root)

		var lbl := Label3D.new()
		lbl.font = _font_bold
		lbl.font_size = 128
		lbl.pixel_size = lbl_px
		lbl.modulate = Color("#FFFFFF")
		lbl.outline_modulate = Color("#1B2A4A")
		lbl.outline_size = 28
		lbl.position = Vector3(0.0, 0.96, 0.0)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.no_depth_test = true
		plank.add_child(lbl)

		var slot_dict: Dictionary = {
			"root": slot_root,
			"empty_frame": empty_frame,
			"empty_mat": empty_mat,
			"empty_ring": empty_ring,
			"empty_ring_mat": empty_ring_mat,
			"empty_num": empty_num,
			"plank": plank,
			"plank_base": plank_base,
			"plank_top": plank_top,
			"token_3d_root": token_3d_root,
			"token_base_scale": tok_sc,
			"label": lbl,
			"letter": str(locked_slots[i]) if is_pre_locked else "",
			"pre_locked": is_pre_locked,
			"is_first_empty": false,
			"base_pos": slot_pos,
			"scale_cur": 1.0,
			"drop_y": 0.0,
			"dip": 0.0,
			"glow": 0.0,
			"locked": is_pre_locked
		}
		if is_pre_locked:
			_apply_slot_label(slot_dict, str(locked_slots[i]), true)
		_slots.append(slot_dict)


func _build_3d_token_for_symbol(parent: Node3D, raw_text: String) -> bool:
	_clear_children(parent)
	var tok: String = raw_text.strip_edges()
	if tok == "":
		return false

	# 1) Glossy 3D Spheres
	var sphere_map := {
		"🔴": Color("#E63946"), "🔵": Color("#2563EB"), "🟡": Color("#F5B800"),
		"🟢": Color("#2FB344"), "🟣": Color("#7950F2"), "🟠": Color("#F76707"),
		"⚪": Color("#E9ECEF"), "⚫": Color("#212529")
	}
	if sphere_map.has(tok):
		var col: Color = sphere_map[tok]
		var mat := _mat(col, 0.22, 0.08, 0.34, 0.72)
		_add_sphere(parent, Vector3.ZERO, Vector3(0.35, 0.35, 0.35), mat)
		_add_sphere(parent, Vector3(-0.11, 0.14, 0.29), Vector3(0.075, 0.055, 0.04), _unlit_mat(Color(1.0, 1.0, 1.0, 0.72), true))
		return true

	# 2) Beveled Tilted 3D Toy Cubes
	var cube_map := {
		"🟦": Color("#2563EB"), "🟥": Color("#E63946"), "🟨": Color("#F5B800"),
		"🟩": Color("#2FB344"), "🟪": Color("#7950F2"), "🟧": Color("#F76707"),
		"⬛": Color("#212529"), "⬜": Color("#E9ECEF")
	}
	if cube_map.has(tok):
		var col: Color = cube_map[tok]
		var croot := Node3D.new()
		croot.rotation_degrees = Vector3(12.0, 22.0, 0.0)
		var main := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.56, 0.56, 0.56)
		main.mesh = bm
		main.material_override = _mat(col, 0.22, 0.08, 0.35, 0.72)
		croot.add_child(main)
		var bevel_mat := _mat(col.lightened(0.22), 0.18, 0.08, 0.30, 0.80)
		var top_cap := MeshInstance3D.new()
		var tbm := BoxMesh.new()
		tbm.size = Vector3(0.46, 0.06, 0.46)
		top_cap.mesh = tbm
		top_cap.position = Vector3(0.0, 0.28, 0.0)
		top_cap.material_override = bevel_mat
		croot.add_child(top_cap)
		var front_cap := MeshInstance3D.new()
		var fbm := BoxMesh.new()
		fbm.size = Vector3(0.46, 0.46, 0.06)
		front_cap.mesh = fbm
		front_cap.position = Vector3(0.0, 0.0, 0.28)
		front_cap.material_override = bevel_mat
		croot.add_child(front_cap)
		parent.add_child(croot)
		return true

	# 3) 3D Glossy Pyramids
	if tok == "🔺" or tok == "🔻":
		var proot := Node3D.new()
		var p_mat := _mat(Color("#FF595E"), 0.22, 0.10, 0.36, 0.72)
		var pyr := _add_cone(proot, Vector3.ZERO, 0.40, 0.64, p_mat)
		(pyr.mesh as CylinderMesh).radial_segments = 4
		pyr.rotation_degrees.y = 45.0
		if tok == "🔻":
			pyr.rotation_degrees.x = 180.0
		else:
			var rim := _add_cyl(proot, Vector3(0.0, -0.32, 0.0), 0.41, 0.41, 0.06, _mat(Color("#FFD43B"), 0.25, 0.55, 0.30, 0.50))
			(rim.mesh as CylinderMesh).radial_segments = 4
			rim.rotation_degrees.y = 45.0
		parent.add_child(proot)
		return true

	# 4) 3D Faceted Crystals / Diamonds
	var gem_map := {
		"💎": Color("#38D9A9"), "🔶": Color("#FF922B"), "🔷": Color("#339AF0")
	}
	if gem_map.has(tok):
		var gcol: Color = gem_map[tok]
		var groot := Node3D.new()
		var gmat := _mat(gcol, 0.14, 0.28, 0.42, 0.85)
		var top_c := _add_cone(groot, Vector3(0.0, 0.20, 0.0), 0.34, 0.40, gmat)
		(top_c.mesh as CylinderMesh).radial_segments = 6
		var bot_c := _add_cone(groot, Vector3(0.0, -0.20, 0.0), 0.34, 0.40, _mat(gcol.darkened(0.14), 0.18, 0.28, 0.35, 0.80))
		(bot_c.mesh as CylinderMesh).radial_segments = 6
		bot_c.rotation_degrees.x = 180.0
		_add_sphere(groot, Vector3(-0.08, 0.16, 0.18), Vector3(0.07, 0.05, 0.04), _unlit_mat(Color(1.0, 1.0, 1.0, 0.82), true))
		parent.add_child(groot)
		return true

	# 5) 3D Golden Star
	if tok == "⭐":
		var sroot := Node3D.new()
		var smat := _mat(Color("#FFD43B"), 0.22, 0.38, 0.38, 0.75)
		_add_sphere(sroot, Vector3.ZERO, Vector3(0.19, 0.19, 0.13), smat)
		for si in range(5):
			var a: float = PI * 0.5 + TAU * float(si) / 5.0
			var ray := _add_cone(sroot, Vector3(cos(a) * 0.24, sin(a) * 0.24, 0.0), 0.11, 0.30, smat)
			ray.rotation.z = a - PI * 0.5
			(ray.mesh as CylinderMesh).radial_segments = 4
		parent.add_child(sroot)
		return true

	# 6) 3D Solid Puffy Crescent Moon (classic C-curve, great from every angle!)
	if tok == "🌙":
		var mroot := Node3D.new()
		var moon_mat := _mat(Color("#FFD43B"), 0.22, 0.25, 0.38, 0.70)
		var segs: int = 11
		for mi in range(segs):
			var u: float = float(mi) / float(segs - 1)
			var ang: float = lerpf(-1.92, 1.92, u)
			var rad: float = 0.068 + sin(u * PI) * 0.105
			_add_sphere(mroot, Vector3(-cos(ang) * 0.24 + 0.08, sin(ang) * 0.26, 0.0), Vector3(rad, rad, rad * 0.76), moon_mat)
		mroot.rotation_degrees = Vector3(0.0, 0.0, -18.0)
		parent.add_child(mroot)
		return true

	# 7) 3D Radiant Sun
	if tok == "☀️" or tok == "☀":
		var sroot := Node3D.new()
		var smat := _unlit_mat(Color("#FFD43B"))
		_add_sphere(sroot, Vector3.ZERO, Vector3(0.24, 0.24, 0.24), smat)
		for ri in range(8):
			var a: float = TAU * float(ri) / 8.0
			var ray := _add_cone(sroot, Vector3(cos(a) * 0.34, sin(a) * 0.34, 0.0), 0.06, 0.18, _mat(Color("#FFA94D"), 0.30, 0.15, 0.35, 0.55))
			ray.rotation.z = a - PI * 0.5
		parent.add_child(sroot)
		return true

	# 8) 3D Plump Heart
	if tok == "❤️" or tok == "❤":
		var hroot := Node3D.new()
		var hmat := _mat(Color("#FF4D6D"), 0.22, 0.06, 0.38, 0.75)
		_add_sphere(hroot, Vector3(-0.15, 0.12, 0.0), Vector3(0.19, 0.19, 0.16), hmat)
		_add_sphere(hroot, Vector3(0.15, 0.12, 0.0), Vector3(0.19, 0.19, 0.16), hmat)
		var bot := _add_cone(hroot, Vector3(0.0, -0.10, 0.0), 0.29, 0.40, hmat)
		bot.rotation_degrees.x = 180.0
		bot.scale = Vector3(1.06, 1.0, 0.58)
		parent.add_child(hroot)
		return true

	# 9) 3D Clover
	if tok == "🍀":
		var croot := Node3D.new()
		var cmat := _mat(Color("#40C057"), 0.24, 0.05, 0.34, 0.65)
		for ci in range(4):
			var a: float = PI * 0.25 + TAU * float(ci) / 4.0
			_add_sphere(croot, Vector3(cos(a) * 0.16, sin(a) * 0.16 + 0.04, 0.0), Vector3(0.15, 0.15, 0.10), cmat)
		_add_cyl(croot, Vector3(0.04, -0.24, 0.0), 0.03, 0.035, 0.26, _mat(Color("#2B8A3E"), 0.6, 0.0, 0.20)).rotation.z = 0.2
		parent.add_child(croot)
		return true

	return false


func _apply_slot_label(s: Dictionary, raw_text: String, is_pre_locked: bool) -> void:
	var lbl: Label3D = s["label"]
	var t_root: Node3D = s["token_3d_root"]
	var is_3d: bool = _build_3d_token_for_symbol(t_root, raw_text)
	t_root.visible = is_3d
	lbl.visible = not is_3d
	if is_3d:
		return
	var disp: String = WordDB.format_letter(raw_text, lowercase_mode) if _format_case_enabled else raw_text
	lbl.text = disp
	var ln: int = disp.length()
	var scale_f: float = 1.0
	if ln == 2:
		scale_f = 0.84
	elif ln == 3:
		scale_f = 0.68
	elif ln == 4:
		scale_f = 0.56
	elif ln >= 5:
		scale_f = 0.48
	lbl.pixel_size = _base_lbl_px * scale_f
	var first_cp: int = disp.unicode_at(0) if ln > 0 else 0
	if first_cp > 0x2600:
		lbl.outline_size = 0
		lbl.modulate = Color.WHITE
	else:
		lbl.outline_size = 28
		lbl.outline_modulate = Color("#1B2A4A")
		lbl.modulate = Color("#FFF3BF") if is_pre_locked else Color("#FFFFFF")


func _set_plank_tint(s: Dictionary, top_col: Color, base_col: Color) -> void:
	var tm: StandardMaterial3D = _mat(top_col, 0.44, 0.12)
	tm.clearcoat_enabled = true
	tm.clearcoat = 0.35
	tm.clearcoat_roughness = 0.25
	(s["plank_top"] as MeshInstance3D).material_override = tm
	(s["plank_base"] as MeshInstance3D).material_override = _mat(base_col, 0.66, 0.06)


# ==================== 8 ARTICULATED 3D CHARACTERS ====================
func _rebuild_hero() -> void:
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

	_hero_root = Node3D.new()
	_hero_root.position = _left_hero_pos
	_hero_root.rotation_degrees = Vector3(0.0, 72.0, 0.0)
	_diorama_root.add_child(_hero_root)

	var rig: Dictionary = CharacterModels3D.build_character(_hero_root, character_id)
	_hero_tail = rig["tail"]
	_hero_ear_l = rig["ear_l"]
	_hero_ear_r = rig["ear_r"]
	_hero_wing_l = rig["wing_l"]
	_hero_wing_r = rig["wing_r"]
	_hero_arm_l = rig["arm_l"]
	_hero_arm_r = rig["arm_r"]
	_hero_eye_l = rig["eye_l"]
	_hero_eye_r = rig["eye_r"]
	_hero_head_y = float(rig["head_y"])

	_hero_q_bubble = Node3D.new()
	_hero_q_bubble.position = Vector3(0.0, 2.05, 0.0)
	var ql := Label3D.new()
	ql.text = "?"
	ql.font = _font_bold
	ql.font_size = 112
	ql.pixel_size = 0.0068
	ql.modulate = Color("#FF9F1C")
	ql.outline_modulate = Color("#FFFFFF")
	ql.outline_size = 20
	ql.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ql.no_depth_test = true
	_hero_q_bubble.add_child(ql)
	_hero_q_bubble.visible = false
	_hero_root.add_child(_hero_q_bubble)
	_rebuild_hero_accessory()


func _get_hero_head_y() -> float:
	return _hero_head_y


func _rebuild_hero_accessory() -> void:
	if _hero_root == null:
		return
	if _hero_accessory_root != null:
		_hero_accessory_root.queue_free()
	_hero_halo = null
	_hero_cape = null
	_hero_accessory_root = Node3D.new()
	_hero_root.add_child(_hero_accessory_root)

	var hy: float = _get_hero_head_y()
	match accessory_id:
		"crown":
			var gold := _mat(Color("#FFD43B"), 0.22, 0.72)
			var ruby := _unlit_mat(Color("#FF595E"))
			_add_cyl(_hero_accessory_root, Vector3(0, hy + 0.05, 0), 0.26, 0.23, 0.16, gold)
			for i in range(4):
				var a: float = TAU * float(i) / 4.0 + PI * 0.25
				_add_cone(_hero_accessory_root, Vector3(cos(a) * 0.20, hy + 0.20, sin(a) * 0.20), 0.08, 0.18, gold)
			_add_sphere(_hero_accessory_root, Vector3(0, hy + 0.08, 0.24), Vector3(0.06, 0.06, 0.05), ruby)
		"wizard":
			var purp := _mat(Color("#5F3DC4"), 0.55, 0.08)
			var gold := _unlit_mat(Color("#FFE066"))
			_add_cyl(_hero_accessory_root, Vector3(0, hy + 0.02, 0), 0.44, 0.44, 0.06, purp)
			_add_cyl(_hero_accessory_root, Vector3(0, hy + 0.08, 0), 0.27, 0.28, 0.08, gold)
			_add_cone(_hero_accessory_root, Vector3(0, hy + 0.36, 0), 0.27, 0.56, purp)
		"glasses":
			var ey: float = 0.96 if character_id == "owl" else (1.06 if character_id == "penguin" else 1.12)
			var ez: float = 0.41 if character_id == "dragon" else 0.38
			var frame := _mat(Color("#1F2D3D"), 0.3, 0.35)
			var lens := _unlit_mat(Color("#4DABF7"))
			for sx in [-0.16, 0.16]:
				var fr := MeshInstance3D.new()
				var fm := BoxMesh.new(); fm.size = Vector3(0.22, 0.14, 0.05)
				fr.mesh = fm; fr.position = Vector3(sx, ey, ez); fr.material_override = frame
				_hero_accessory_root.add_child(fr)
				var ln := MeshInstance3D.new()
				var lm := BoxMesh.new(); lm.size = Vector3(0.17, 0.09, 0.06)
				ln.mesh = lm; ln.position = Vector3(sx, ey, ez + 0.01); ln.material_override = lens
				_hero_accessory_root.add_child(ln)
			var bridge := MeshInstance3D.new()
			var brm := BoxMesh.new(); brm.size = Vector3(0.12, 0.04, 0.05)
			bridge.mesh = brm; bridge.position = Vector3(0, ey + 0.02, ez); bridge.material_override = frame
			_hero_accessory_root.add_child(bridge)
		"cape":
			_hero_cape = Node3D.new()
			_hero_cape.position = Vector3(0, 0.78, -0.26)
			var cm := MeshInstance3D.new()
			var cbm := BoxMesh.new(); cbm.size = Vector3(0.68, 0.74, 0.08)
			cm.mesh = cbm; cm.position = Vector3(0, -0.34, -0.10); cm.rotation_degrees = Vector3(16.0, 0.0, 0.0)
			cm.material_override = _mat(Color("#E03131"), 0.55, 0.05)
			_hero_cape.add_child(cm)
			_hero_accessory_root.add_child(_hero_cape)
		"grad_cap":
			var navy := _mat(Color("#1E293B"), 0.55, 0.05)
			var gold := _unlit_mat(Color("#FFD43B"))
			_add_cyl(_hero_accessory_root, Vector3(0, hy + 0.04, 0), 0.26, 0.28, 0.14, navy)
			var board := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.64, 0.06, 0.64)
			board.mesh = bm; board.position = Vector3(0, hy + 0.14, 0); board.rotation_degrees = Vector3(0, 45, 0)
			board.material_override = navy
			_hero_accessory_root.add_child(board)
			_add_cyl(_hero_accessory_root, Vector3(0.28, hy + 0.02, 0.14), 0.03, 0.03, 0.24, gold)
		"halo":
			_hero_halo = Node3D.new()
			_hero_halo.position = Vector3(0, hy + 0.34, 0)
			var hm := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.24
			tm.outer_radius = 0.33
			hm.mesh = tm
			hm.material_override = _unlit_mat(Color("#FFE066"))
			_hero_halo.add_child(hm)
			_hero_accessory_root.add_child(_hero_halo)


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
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 14
	sm.rings = 8
	mi.mesh = sm
	mi.position = pos
	mi.scale = radii
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, pos: Vector3, tr: float, br: float, h: float, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = tr
	cm.bottom_radius = br
	cm.height = h
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_cone(parent: Node3D, pos: Vector3, r: float, h: float, mat: StandardMaterial3D) -> MeshInstance3D:
	return _add_cyl(parent, pos, 0.0, r, h, mat)


# ==================== PARTICLES ====================
func _spawn_sparkles(pos: Vector3, count: int, colors: Array[Color]) -> void:
	for i in range(count):
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * randf_range(0.12, 0.22)
		mi.mesh = bm
		mi.position = pos
		mi.material_override = _unlit_mat(colors[i % colors.size()])
		_particles_root.add_child(mi)
		var a: float = TAU * float(i) / float(count) + randf_range(-0.3, 0.3)
		var spd: float = randf_range(1.8, 3.6)
		_particles.append({
			"node": mi,
			"vel": Vector3(cos(a) * spd, randf_range(1.8, 3.8), sin(a) * spd * 0.7),
			"life": randf_range(0.45, 0.80),
			"spin": Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8)),
			"gravity": 7.5
		})


func _spawn_confetti(pos: Vector3, count: int) -> void:
	var cols: Array[Color] = [
		Color("#FF6B6B"), Color("#FFD93D"), Color("#6BCB77"),
		Color("#4D96FF"), Color("#FF9FF3"), Color("#FFA94D")
	]
	for i in range(count):
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.24, 0.06, 0.16)
		mi.mesh = bm
		mi.position = pos + Vector3(randf_range(-0.6, 0.6), randf_range(-0.1, 0.4), randf_range(-0.4, 0.4))
		mi.material_override = _unlit_mat(cols[i % cols.size()])
		_particles_root.add_child(mi)
		_particles.append({
			"node": mi,
			"vel": Vector3(randf_range(-3.6, 3.6), randf_range(3.8, 7.2), randf_range(-2.6, 2.6)),
			"life": randf_range(1.4, 2.4),
			"spin": Vector3(randf_range(-10, 10), randf_range(-10, 10), randf_range(-10, 10)),
			"gravity": 6.8
		})


# ==================== ANIMATION LOOP ====================
func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_time += dt

	var cam_sway := Vector3.ZERO
	if not _is_panning and not _spatial_active:
		cam_sway = Vector3(sin(_time * 0.45) * 0.12, cos(_time * 0.60) * 0.05, 0.0)
	_camera.position = _camera.position.lerp(_cam_target_pos + cam_sway, minf(1.0, dt * 6.0))
	_camera.look_at(_cam_look_at, Vector3.UP)

	if _sun_rays != null:
		_sun_rays.rotation.z = _time * 0.28
	for hi in range(_sun_halos.size()):
		var hp: float = 1.0 + sin(_time * 1.4 + float(hi) * 1.2) * 0.045
		_sun_halos[hi].scale = Vector3.ONE * hp
	if _sky_planet_ring != null:
		_sky_planet_ring.rotation.y += dt * 0.12
	for lhi in range(_lantern_halos.size()):
		var lp: float = 0.92 + 0.14 * sin(_time * 3.1 + float(lhi) * 1.4)
		_lantern_halos[lhi].scale = Vector3.ONE * lp * 0.32
	for sn in _sway_nodes:
		var snode: Node3D = sn["node"]
		if is_instance_valid(snode):
			snode.rotation.z = sin(_time * float(sn["speed"]) + float(sn["phase"])) * float(sn["amp"])

	for c in _clouds:
		var node: Node3D = c["node"]
		node.position.x += float(c["speed"]) * dt
		node.position.y = float(c["base_y"]) + sin(_time * 0.9 + node.position.z) * 0.14
		if node.position.x > 12.5:
			node.position.x = -12.5

	for i in range(_foam_rings.size()):
		var fr: MeshInstance3D = _foam_rings[i]
		var fp: float = 1.0 + sin(_time * 2.2 + float(i) * 1.1) * 0.038
		fr.scale = Vector3(1.13 * fp, 0.22, 0.92 * fp)

	if _butterfly != null and _butterfly.visible:
		_butterfly.position = Vector3(-1.5 + sin(_time * 0.9) * 2.6, 2.6 + cos(_time * 2.6) * 0.35, -1.8)
		var flap: float = sin(_time * 18.0) * 0.65
		(_butterfly.get_child(0) as Node3D).rotation.z = flap
		(_butterfly.get_child(1) as Node3D).rotation.z = -flap

	# Ambient weather drift
	for w in _weather_items:
		var wn: MeshInstance3D = w["node"]
		var spd: float = float(w["speed"])
		var ph: float = float(w["phase"])
		if _weather_mode == "volcano":
			wn.position.y += spd * 1.4 * dt
			wn.position.x += sin(_time * 2.2 + ph) * 0.4 * dt
			if wn.position.y > 7.5:
				wn.position.y = -1.6
		elif _weather_mode == "space":
			wn.rotation += Vector3(0.6, 0.9, 0.3) * dt
			wn.position.x += spd * 0.35 * dt
			if wn.position.x > 9.5:
				wn.position.x = -9.5
		else:
			wn.position.y -= spd * 0.95 * dt
			wn.position.x += sin(_time * 1.4 + ph) * float(w["drift"]) * dt
			wn.rotation.z += dt * 1.2
			if wn.position.y < -1.8:
				wn.position.y = 7.4
				wn.position.x = randf_range(-9.0, 9.0)

	# Interactive 3D Spatial Cube rotation
	if _spatial_active and _spatial_pivot != null:
		if _spatial_auto_spin:
			_spatial_target_yaw += dt * 0.35
		_spatial_yaw = lerpf(_spatial_yaw, _spatial_target_yaw, minf(1.0, dt * 10.0))
		_spatial_pitch = lerpf(_spatial_pitch, _spatial_target_pitch, minf(1.0, dt * 10.0))
		_spatial_pivot.rotation = Vector3(_spatial_pitch, _spatial_yaw, 0.0)
		_spatial_pivot.position.y = sin(_time * 2.2) * 0.06

	if _bonus_crystal != null and _bonus_crystal.visible:
		_bonus_crystal.position.y = 2.35 + sin(_time * 3.8) * 0.22
		(_bonus_crystal.get_child(0) as Node3D).rotation.y += dt * 2.4

	if not _flag_segs.is_empty():
		for fi in range(_flag_segs.size()):
			var fseg: Node3D = _flag_segs[fi]
			if is_instance_valid(fseg):
				fseg.rotation.y = sin(_time * 4.8 - float(fi) * 1.15) * (0.14 + float(fi) * 0.08)
	elif _flag_cloth != null:
		_flag_cloth.rotation.y = sin(_time * 5.0) * 0.22
	if _chest_star != null:
		_chest_star.rotation.y += dt * 1.8
		_chest_star.position.y = 1.65 + sin(_time * 3.5) * 0.15
	if _chest_lid != null:
		var target_rx: float = -1.15 if _hero_state == "celebrate" else 0.0
		_chest_lid.rotation.x = lerpf(_chest_lid.rotation.x, target_rx, minf(1.0, dt * 8.0))

	var wobble_x: float = 0.0
	if _wobble_timer > 0.0:
		_wobble_timer = maxf(0.0, _wobble_timer - dt)
		wobble_x = sin(_wobble_timer * 38.0) * 0.24 * (_wobble_timer / 0.65)
		if _wobble_timer == 0.0:
			_hero_state = "idle"
			if _hero_q_bubble != null:
				_hero_q_bubble.visible = false
			for i in range(_slots.size()):
				var s: Dictionary = _slots[i]
				if str(s["letter"]) != "" and not bool(s["locked"]) and not bool(s["pre_locked"]):
					var bsk: Dictionary = ShopData.get_bridge_skin(bridge_skin_id)
					var sk_top: Color = bsk.get("top", Color("#F7BE60"))
					var sk_base: Color = bsk.get("base", Color("#B06A1E"))
					if bool(bsk.get("rainbow", false)):
						var rbs: Array[Color] = [Color("#FF6B6B"), Color("#FFA94D"), Color("#FFD43B"), Color("#51CF66"), Color("#4DABF7"), Color("#B197FC")]
						sk_top = rbs[i % rbs.size()]
						sk_base = sk_top.darkened(0.28)
					var tc: Color = _slot_tints[i] if _slot_tints.has(i) else sk_top
					var bc: Color = tc.darkened(0.28) if _slot_tints.has(i) else sk_base
					_set_plank_tint(s, tc, bc)

	for i in range(_slots.size()):
		var s: Dictionary = _slots[i]
		var root: Node3D = s["root"]
		s["scale_cur"] = lerpf(float(s["scale_cur"]), 1.0, minf(1.0, dt * 14.0))
		s["drop_y"] = lerpf(float(s.get("drop_y", 0.0)), 0.0, minf(1.0, dt * 11.0))
		s["dip"] = maxf(0.0, float(s["dip"]) - dt * 1.6)
		s["glow"] = maxf(0.0, float(s["glow"]) - dt * 1.5)

		var bp: Vector3 = s["base_pos"]
		var is_wobble_target: bool = (str(s["letter"]) != "" and not bool(s["pre_locked"]))
		var wx: float = wobble_x * (1.0 if i % 2 == 0 else -0.8) if is_wobble_target else 0.0
		root.position = Vector3(bp.x + wx, bp.y + float(s.get("drop_y", 0.0)) - float(s["dip"]), bp.z)
		root.scale = Vector3.ONE * float(s["scale_cur"])

		var t_root: Node3D = s.get("token_3d_root", null)
		if t_root != null and t_root.visible:
			t_root.position.y = 0.84 + sin(_time * 2.8 + float(i) * 0.9) * 0.06
			t_root.rotation.y = sin(_time * 1.4 + float(i) * 0.7) * 0.35

		if str(s["letter"]) == "":
			var ef: MeshInstance3D = s["empty_frame"]
			var emat: StandardMaterial3D = s["empty_mat"]
			var er: MeshInstance3D = s.get("empty_ring", null)
			var erm: StandardMaterial3D = s.get("empty_ring_mat", null)
			var en: Label3D = s["empty_num"]
			var is_next: bool = (bool(s["is_first_empty"]) and _hero_state == "idle")
			if is_next:
				var pulse: float = 0.5 + 0.5 * sin(_time * 5.2)
				emat.albedo_color = Color(1.0, 0.80, 0.28, 0.42 + pulse * 0.24)
				en.modulate = Color("#FFE066")
				ef.scale = Vector3.ONE * (1.0 + pulse * 0.05)
				if er != null and erm != null:
					er.rotation.y += dt * 1.8
					er.scale = Vector3.ONE * (1.0 + pulse * 0.12)
					erm.albedo_color = Color(1.0, 0.90, 0.38, 0.72 + pulse * 0.26)
			else:
				emat.albedo_color = Color(1.0, 1.0, 1.0, 0.32)
				en.modulate = Color("#FFFFFF")
				ef.scale = Vector3.ONE
				if er != null and erm != null:
					er.rotation.y += dt * 0.7
					er.scale = Vector3.ONE * 0.92
					erm.albedo_color = Color(1.0, 1.0, 1.0, 0.38)

	_update_hero_anim(dt)

	if _is_panning:
		_pan_t += dt * 1.55
		var ease_t: float = _pan_t * _pan_t * (3.0 - 2.0 * _pan_t)
		_diorama_root.position.x = -ease_t * (16.0 + float(gap_count) * 1.5)
		if _pan_t >= 1.0:
			_is_panning = false
			_diorama_root.position.x = 0.0
			if _on_pan_done_cb.is_valid():
				var cb := _on_pan_done_cb
				_on_pan_done_cb = Callable()
				cb.call()

	for i in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[i]
		p["life"] = float(p["life"]) - dt
		var node: MeshInstance3D = p["node"]
		if float(p["life"]) <= 0.0:
			node.queue_free()
			_particles.remove_at(i)
			continue
		var vel: Vector3 = p["vel"]
		vel.y -= float(p["gravity"]) * dt
		p["vel"] = vel
		node.position += vel * dt
		var sp: Vector3 = p["spin"]
		node.rotation += sp * dt
		if float(p["life"]) < 0.35:
			node.scale = Vector3.ONE * maxf(0.01, float(p["life"]) / 0.35)


func _update_hero_anim(dt: float) -> void:
	if _hero_root == null:
		return

	_tap_cheer_timer = maxf(0.0, _tap_cheer_timer - dt)

	if _hero_tail != null:
		_hero_tail.rotation.y = sin(_time * 6.5) * 0.35
	if _hero_wing_l != null and _hero_wing_r != null:
		var fl: float = sin(_time * 18.0) * 0.55 if (_hero_state == "celebrate" or _tap_cheer_timer > 0.0) else sin(_time * 3.0) * 0.10
		_hero_wing_l.rotation.z = fl
		_hero_wing_r.rotation.z = -fl
	if _hero_arm_l != null and _hero_arm_r != null:
		if _hero_state == "celebrate" or _tap_cheer_timer > 0.0:
			_hero_arm_l.rotation.x = 0.0
			_hero_arm_r.rotation.x = 0.0
			_hero_arm_l.rotation.z = -2.35 + sin(_time * 20.0) * 0.26
			_hero_arm_r.rotation.z = 2.35 - sin(_time * 20.0) * 0.26
		elif _hero_state == "crossing":
			var sw: float = sin(_cross_progress * PI * 2.0) * 0.55
			_hero_arm_l.rotation.x = sw
			_hero_arm_r.rotation.x = -sw
			_hero_arm_l.rotation.z = -0.22
			_hero_arm_r.rotation.z = 0.22
		elif _hero_state == "curious":
			_hero_arm_l.rotation.x = 0.0
			_hero_arm_r.rotation.x = 0.0
			_hero_arm_l.rotation.z = -0.62
			_hero_arm_r.rotation.z = 0.62
		else:
			_hero_arm_l.rotation.x = 0.0
			_hero_arm_r.rotation.x = 0.0
			var wave_t: float = fmod(_time, 5.2)
			_hero_arm_l.rotation.z = -0.14 - sin(_time * 3.0) * 0.08
			if wave_t < 1.35:
				_hero_arm_r.rotation.z = 2.10 + sin(_time * 14.0) * 0.30
			else:
				_hero_arm_r.rotation.z = 0.14 + sin(_time * 3.0) * 0.08
	if _hero_ear_l != null and _hero_ear_r != null and character_id == "bunny":
		var eb: float = sin(_time * 6.0) * 0.10
		_hero_ear_l.rotation.x = eb
		_hero_ear_r.rotation.x = -eb
	if _hero_halo != null:
		_hero_halo.position.y = _get_hero_head_y() + 0.34 + sin(_time * 4.0) * 0.06
		_hero_halo.rotation.y += dt * 1.6
	if _hero_cape != null:
		_hero_cape.rotation.x = sin(_time * (14.0 if _hero_state == "crossing" else 4.0)) * 0.14

	var blink: bool = fmod(_time, 3.8) > 3.65
	if _hero_eye_l != null and _hero_eye_r != null:
		var sy: float = 0.14 if blink else 1.0
		_hero_eye_l.scale.y = sy
		_hero_eye_r.scale.y = sy

	if _hero_state == "crossing" and _cross_waypoints.size() >= 2:
		var segs: int = _cross_waypoints.size() - 1
		var step_dur: float = 0.24 if gap_count >= 7 else 0.30
		_cross_progress += dt / step_dur
		var seg_idx: int = mini(segs - 1, int(floor(_cross_progress)))
		var local_t: float = clampf(_cross_progress - float(seg_idx), 0.0, 1.0)
		var p0: Vector3 = _cross_waypoints[seg_idx]
		var p1: Vector3 = _cross_waypoints[seg_idx + 1]
		var pos: Vector3 = p0.lerp(p1, local_t)
		pos.y += sin(local_t * PI) * 0.72
		_hero_root.position = pos
		_hero_root.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		var cst: float = sin(local_t * PI) * 0.14 - (0.10 if (local_t < 0.12 or local_t > 0.88) else 0.0)
		_hero_root.scale = Vector3(1.0 - cst * 0.55, 1.0 + cst, 1.0 - cst * 0.55)

		if seg_idx > 0 and seg_idx <= _slots.size() and _last_stepped_plank < seg_idx - 1:
			_last_stepped_plank = seg_idx - 1
			_slots[_last_stepped_plank]["dip"] = 0.24
			_spawn_sparkles(_slots[_last_stepped_plank]["base_pos"] + Vector3(0, 0.25, 0), 7, _get_active_trail_colors())
			if _on_step_cb.is_valid():
				_on_step_cb.call(_last_stepped_plank)

		if _cross_progress >= float(segs):
			_hero_root.position = _cross_waypoints[_cross_waypoints.size() - 1]
			_hero_root.rotation_degrees = Vector3(0.0, 0.0, 0.0)
			_hero_root.scale = Vector3.ONE
			_hero_state = "celebrate"
			_celebrate_timer = 0.75
			if _on_cross_done_cb.is_valid():
				var cb := _on_cross_done_cb
				_on_cross_done_cb = Callable()
				cb.call()

	elif _hero_state == "celebrate":
		_celebrate_timer = maxf(0.0, _celebrate_timer - dt)
		var hop_s: float = absf(sin(_time * 9.0))
		var hop: float = hop_s * 0.56
		_hero_root.position = Vector3(_right_hero_pos.x, _right_hero_pos.y + hop, _right_hero_pos.z)
		_hero_root.rotation_degrees = Vector3(0.0, fmod(_time * 320.0, 360.0), 0.0)
		var csq: float = (hop_s - 0.35) * 0.14
		_hero_root.scale = Vector3(1.0 - csq * 0.6, 1.0 + csq, 1.0 - csq * 0.6)

	elif _hero_state == "curious":
		_hero_root.position = _left_hero_pos
		_hero_root.rotation_degrees = Vector3(0.0, 35.0, sin(_time * 12.0) * 12.0)
		_hero_root.scale = Vector3(1.03, 0.96, 1.03)

	elif _tap_cheer_timer > 0.0:
		var u: float = 1.0 - (_tap_cheer_timer / 0.68)
		_hero_root.position = Vector3(_left_hero_pos.x, _left_hero_pos.y + sin(u * PI) * 0.68, _left_hero_pos.z)
		_hero_root.rotation_degrees = Vector3(0.0, 72.0 + u * 360.0, 0.0)
		if u > 0.80:
			var sq: float = sin(((u - 0.80) / 0.20) * PI) * 0.14
			_hero_root.scale = Vector3(1.0 + sq, 1.0 - sq * 1.15, 1.0 + sq)
		else:
			var st: float = sin(u * PI) * 0.12
			_hero_root.scale = Vector3(1.0 - st * 0.6, 1.0 + st, 1.0 - st * 0.6)

	else:
		var bob: float = absf(sin(_time * 3.1)) * 0.08
		_hero_root.position = Vector3(_left_hero_pos.x, _left_hero_pos.y + bob, _left_hero_pos.z)
		_hero_root.rotation_degrees = Vector3(0.0, 72.0, 0.0)
		var s_idle: float = sin(_time * 3.1) * 0.032
		_hero_root.scale = Vector3(1.0 - s_idle, 1.0 + s_idle * 1.35, 1.0 - s_idle)

	if _hero_shadow != null and _hero_root != null:
		var jump_h: float = maxf(0.0, _hero_root.position.y - _deck_y)
		var ss: float = clampf(1.0 - jump_h * 0.45, 0.45, 1.0)
		_hero_shadow.position = Vector3(_hero_root.position.x, _deck_y + 0.055, _hero_root.position.z)
		_hero_shadow.scale = Vector3(0.56 * ss, 1.0, 0.48 * ss)


# ==================== MATERIAL & SHADOW HELPERS ====================
func _build_blob_shadow_mat() -> void:
	var sz: int = 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var dx: float = (float(x) + 0.5 - half) / half
			var dy: float = (float(y) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var a: float = pow(clampf(1.0 - r, 0.0, 1.0), 1.8) * 0.44
			img.set_pixel(x, y, Color(0.06, 0.09, 0.16, a))
	var tex := ImageTexture.create_from_image(img)
	_blob_shadow_mat = StandardMaterial3D.new()
	_blob_shadow_mat.albedo_texture = tex
	_blob_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_blob_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_blob_shadow_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED


func _add_blob_shadow(parent: Node3D, pos: Vector3, rx: float, rz: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.0, 2.0)
	mi.mesh = pm
	mi.position = pos + Vector3(0.0, 0.025, 0.0)
	mi.scale = Vector3(rx, 1.0, rz)
	mi.material_override = _blob_shadow_mat
	parent.add_child(mi)
	return mi


func _mat(col: Color, roughness: float = 0.65, metallic: float = 0.0, rim_amt: float = 0.22, clearcoat_amt: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = roughness
	m.metallic = metallic
	if rim_amt > 0.0:
		m.rim_enabled = true
		m.rim = rim_amt
		m.rim_tint = 0.48
	if clearcoat_amt > 0.0:
		m.clearcoat_enabled = true
		m.clearcoat = clearcoat_amt
		m.clearcoat_roughness = 0.22
	if col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _unlit_mat(col: Color, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if transparent or col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m
