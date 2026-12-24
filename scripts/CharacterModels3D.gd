class_name CharacterModels3D
extends RefCounted

## ZekaKöprü 3D — Yüksek Kaliteli (Pixar / Oyuncak Figür Tarzı) 8 Eklemli 3D Karakter Fabrikası
## Hem HomeHero3D hem BridgeWorld3D tarafından ortak kullanılır.


static func build_character(root: Node3D, char_id: String) -> Dictionary:
	var rig: Dictionary = {
		"tail": null,
		"ear_l": null,
		"ear_r": null,
		"wing_l": null,
		"wing_r": null,
		"arm_l": null,
		"arm_r": null,
		"eye_l": null,
		"eye_r": null,
		"head_y": 1.44
	}
	match char_id:
		"panda":
			_build_panda(root, rig)
			rig["head_y"] = 1.50
		"bunny":
			_build_bunny(root, rig)
			rig["head_y"] = 1.44
		"owl":
			_build_owl(root, rig)
			rig["head_y"] = 1.28
		"penguin":
			_build_penguin(root, rig)
			rig["head_y"] = 1.22
		"cat":
			_build_cat(root, rig)
			rig["head_y"] = 1.43
		"robot":
			_build_robot(root, rig)
			rig["head_y"] = 1.46
		"dragon":
			_build_dragon(root, rig)
			rig["head_y"] = 1.49
		_:
			_build_fox(root, rig)
			rig["head_y"] = 1.44
	return rig


# ==================== MATERIAL HELPERS ====================
static func _toy_mat(col: Color, roughness: float = 0.56, metallic: float = 0.0, clearcoat: float = 0.14, rim_str: float = 0.24) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = roughness
	m.metallic = metallic
	if clearcoat > 0.0:
		m.clearcoat_enabled = true
		m.clearcoat = clearcoat
		m.clearcoat_roughness = 0.26
	if rim_str > 0.0:
		m.rim_enabled = true
		m.rim = rim_str
		m.rim_tint = 0.55
	if col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


static func _gloss_mat(col: Color, roughness: float = 0.12, metallic: float = 0.08) -> StandardMaterial3D:
	return _toy_mat(col, roughness, metallic, 0.85, 0.30)


static func _unlit_mat(col: Color, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if transparent or col.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


# ==================== GEOMETRY HELPERS ====================
static func _sphere(parent: Node3D, pos: Vector3, radii: Vector3, mat: StandardMaterial3D, segs: int = 24, rings: int = 16) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = segs
	sm.rings = rings
	mi.mesh = sm
	mi.position = pos
	mi.scale = radii
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _capsule(parent: Node3D, pos: Vector3, r: float, h: float, mat: StandardMaterial3D, segs: int = 20) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(h, r * 2.02)
	cm.radial_segments = segs
	cm.rings = 6
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _cyl(parent: Node3D, pos: Vector3, tr: float, br: float, h: float, mat: StandardMaterial3D, segs: int = 24) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = tr
	cm.bottom_radius = br
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _cone(parent: Node3D, pos: Vector3, r: float, h: float, mat: StandardMaterial3D, segs: int = 22) -> MeshInstance3D:
	return _cyl(parent, pos, 0.012, r, h, mat, segs)


static func _torus(parent: Node3D, pos: Vector3, inner_r: float, outer_r: float, mat: StandardMaterial3D, rings: int = 28) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	tm.rings = rings
	tm.ring_segments = 14
	mi.mesh = tm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _box(parent: Node3D, pos: Vector3, sz: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


# ==================== EXPRESSIVE FACE & LIMB HELPERS ====================
static func _make_eye(parent: Node3D, pos: Vector3, radius: float, iris_col: Color, pupil_col: Color = Color("#121629")) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	parent.add_child(g)
	# Crisp white sclera
	_sphere(g, Vector3.ZERO, Vector3(radius, radius * 1.10, radius * 0.60), _gloss_mat(Color("#FFFFFF"), 0.14, 0.0), 18, 12)
	# Colored glossy iris
	_sphere(g, Vector3(0, -radius * 0.04, radius * 0.32), Vector3(radius * 0.78, radius * 0.86, radius * 0.42), _gloss_mat(iris_col, 0.10, 0.05), 18, 12)
	# Deep dark pupil
	_sphere(g, Vector3(0, -radius * 0.04, radius * 0.50), Vector3(radius * 0.48, radius * 0.54, radius * 0.30), _gloss_mat(pupil_col, 0.06, 0.0), 16, 10)
	# Dual sparkle catchlights
	_sphere(g, Vector3(radius * 0.24, radius * 0.28, radius * 0.66), Vector3(radius * 0.24, radius * 0.24, radius * 0.14), _unlit_mat(Color.WHITE), 12, 8)
	_sphere(g, Vector3(-radius * 0.22, -radius * 0.26, radius * 0.63), Vector3(radius * 0.12, radius * 0.12, radius * 0.08), _unlit_mat(Color.WHITE), 10, 6)
	return g


static func _add_brow(parent: Node3D, pos: Vector3, rot_z_deg: float, col: Color, length: float = 0.13) -> void:
	var b := _capsule(parent, pos, 0.022, length, _toy_mat(col, 0.62, 0.0, 0.05, 0.10), 12)
	b.rotation_degrees = Vector3(0.0, 0.0, rot_z_deg)


static func _add_blush(parent: Node3D, x: float, y: float, z: float, col: Color = Color(1.0, 0.46, 0.64, 0.68)) -> void:
	var bm := _unlit_mat(col, true)
	_sphere(parent, Vector3(-x, y, z), Vector3(0.072, 0.042, 0.032), bm, 14, 10)
	_sphere(parent, Vector3(x, y, z), Vector3(0.072, 0.042, 0.032), bm, 14, 10)


static func _add_nose(parent: Node3D, pos: Vector3, col: Color, sz: Vector3 = Vector3(0.075, 0.055, 0.065)) -> void:
	_sphere(parent, pos, sz, _gloss_mat(col, 0.14, 0.05), 16, 12)
	_sphere(parent, pos + Vector3(sz.x * 0.28, sz.y * 0.28, sz.z * 0.72), Vector3(0.020, 0.014, 0.010), _unlit_mat(Color(1, 1, 1, 0.90), true), 10, 6)


static func _add_smile(parent: Node3D, pos: Vector3, col: Color = Color("#4A2C2A")) -> void:
	var sm := _toy_mat(col, 0.5, 0.0, 0.0, 0.0)
	var a := _capsule(parent, pos + Vector3(-0.042, 0.0, 0.0), 0.013, 0.075, sm, 10)
	a.rotation_degrees = Vector3(0, 0, 122)
	var b := _capsule(parent, pos + Vector3(0.042, 0.0, 0.0), 0.013, 0.075, sm, 10)
	b.rotation_degrees = Vector3(0, 0, -122)


static func _add_whiskers(parent: Node3D, y: float, z: float, col: Color = Color("#FFFDF5")) -> void:
	var wm := _toy_mat(col, 0.45, 0.0, 0.0, 0.0)
	for sx in [-1.0, 1.0]:
		for i in range(2):
			var w := _capsule(parent, Vector3(sx * 0.34, y - float(i) * 0.045, z), 0.009, 0.20, wm, 8)
			w.rotation_degrees = Vector3(0, sx * -14.0, 90.0 + sx * (float(i) * 14.0 - 7.0))


static func _add_arm(root: Node3D, side: float, sx: float, sy: float, sz: float, arm_mat: StandardMaterial3D, paw_mat: StandardMaterial3D, pad_mat: StandardMaterial3D = null) -> Node3D:
	var arm := Node3D.new()
	arm.position = Vector3(side * sx, sy, sz)
	_capsule(arm, Vector3(side * 0.06, -0.14, 0.03), 0.095, 0.30, arm_mat, 18)
	_sphere(arm, Vector3(side * 0.09, -0.28, 0.05), Vector3(0.095, 0.092, 0.105), paw_mat, 18, 12)
	if pad_mat != null:
		_sphere(arm, Vector3(side * 0.09, -0.29, 0.135), Vector3(0.045, 0.042, 0.025), pad_mat, 12, 8)
	root.add_child(arm)
	return arm


static func _add_foot(root: Node3D, x: float, foot_mat: StandardMaterial3D, toe_mat: StandardMaterial3D, z: float = 0.07) -> void:
	_sphere(root, Vector3(x, 0.095, z), Vector3(0.145, 0.095, 0.205), foot_mat, 20, 14)
	for tx in [-0.065, 0.0, 0.065]:
		_sphere(root, Vector3(x + tx, 0.068, z + 0.175), Vector3(0.040, 0.036, 0.045), toe_mat, 12, 8)


# ==================== 1. TİLKİ PATİ ====================
static func _build_fox(root: Node3D, rig: Dictionary) -> void:
	var orange := _toy_mat(Color("#F46922"), 0.56, 0.0, 0.12, 0.28)
	var deep_orange := _toy_mat(Color("#D94E14"), 0.62, 0.0, 0.08, 0.20)
	var cream := _toy_mat(Color("#FFF6E9"), 0.66, 0.0, 0.06, 0.18)
	var dark := _toy_mat(Color("#26293D"), 0.44, 0.0, 0.25, 0.15)
	var scarf := _toy_mat(Color("#E63946"), 0.62, 0.0, 0.06, 0.22)
	var scarf_stripe := _toy_mat(Color("#FFD166"), 0.55, 0.0, 0.10, 0.18)

	# Plump torso + fluffy cream chest fur
	_sphere(root, Vector3(0, 0.45, 0), Vector3(0.39, 0.44, 0.35), orange)
	_sphere(root, Vector3(0, 0.44, 0.16), Vector3(0.25, 0.30, 0.22), cream)
	_sphere(root, Vector3(0, 0.62, 0.22), Vector3(0.18, 0.14, 0.16), cream)
	# Layered knitted scarf with stripe + dangling fringed tail
	_torus(root, Vector3(0, 0.78, 0.02), 0.23, 0.39, scarf, 28)
	_torus(root, Vector3(0, 0.80, 0.02), 0.26, 0.40, scarf_stripe, 28).scale = Vector3(1, 0.45, 1)
	var s_tail := _capsule(root, Vector3(0.22, 0.56, 0.30), 0.068, 0.36, scarf, 16)
	s_tail.rotation_degrees = Vector3(-18, 12, -20)
	var s_tip := _box(root, Vector3(0.28, 0.39, 0.36), Vector3(0.12, 0.055, 0.06), scarf_stripe)
	s_tip.rotation_degrees = Vector3(-18, 12, -20)

	# Feet & cute toe beans
	_add_foot(root, -0.17, dark, cream, 0.07)
	_add_foot(root, 0.17, dark, cream, 0.07)

	# Sculpted fox head + cheek tufts + soft muzzle
	_sphere(root, Vector3(0, 1.09, 0), Vector3(0.47, 0.38, 0.41), orange)
	_sphere(root, Vector3(-0.30, 0.99, 0.16), Vector3(0.22, 0.15, 0.18), cream)
	_sphere(root, Vector3(0.30, 0.99, 0.16), Vector3(0.22, 0.15, 0.18), cream)
	_sphere(root, Vector3(0, 0.98, 0.29), Vector3(0.18, 0.13, 0.21), cream)
	_add_nose(root, Vector3(0, 1.02, 0.46), Color("#1E2030"))
	_add_smile(root, Vector3(0, 0.94, 0.43), Color("#4A2C2A"))
	_add_whiskers(root, 0.99, 0.34, Color("#FFF9F0"))

	# Expressive glossy amber eyes + brows + blush
	rig["eye_l"] = _make_eye(root, Vector3(-0.17, 1.14, 0.34), 0.088, Color("#B45309"))
	rig["eye_r"] = _make_eye(root, Vector3(0.17, 1.14, 0.34), 0.088, Color("#B45309"))
	_add_brow(root, Vector3(-0.19, 1.28, 0.31), -12, Color("#B33F0A"))
	_add_brow(root, Vector3(0.19, 1.28, 0.31), 12, Color("#B33F0A"))
	_add_blush(root, 0.28, 1.03, 0.34)

	# Dual-layer pointed fox ears with dark tips
	for sx in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(sx * 0.29, 1.38, -0.02)
		ear.rotation_degrees = Vector3(0, 0, sx * -14)
		_cone(ear, Vector3(0, 0.21, 0), 0.165, 0.44, orange)
		_cone(ear, Vector3(0, 0.18, 0.065), 0.105, 0.30, cream)
		_cone(ear, Vector3(0, 0.38, 0.0), 0.068, 0.14, dark)
		root.add_child(ear)
		if sx < 0:
			rig["ear_l"] = ear
		else:
			rig["ear_r"] = ear

	# Fluffy arched two-tone fox tail
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.38, -0.30)
	_sphere(tail, Vector3(0, 0.18, -0.28), Vector3(0.20, 0.22, 0.40), orange)
	_sphere(tail, Vector3(0, 0.29, -0.54), Vector3(0.17, 0.17, 0.24), deep_orange)
	_sphere(tail, Vector3(0, 0.34, -0.68), Vector3(0.135, 0.135, 0.17), cream)
	root.add_child(tail)
	rig["tail"] = tail

	# Articulated arms
	rig["arm_l"] = _add_arm(root, -1.0, 0.36, 0.65, 0.04, orange, dark, cream)
	rig["arm_r"] = _add_arm(root, 1.0, 0.36, 0.65, 0.04, orange, dark, cream)


# ==================== 2. PANDA POFUDUK ====================
static func _build_panda(root: Node3D, rig: Dictionary) -> void:
	var white := _toy_mat(Color("#FFFDF9"), 0.64, 0.0, 0.10, 0.22)
	var black := _toy_mat(Color("#25293A"), 0.50, 0.0, 0.20, 0.20)
	var green := _toy_mat(Color("#2F9E44"), 0.52, 0.0, 0.16, 0.22)
	var gold := _gloss_mat(Color("#FFD43B"), 0.22, 0.65)
	var pink := _toy_mat(Color("#FFADC6"), 0.60, 0.0, 0.08, 0.10)

	# Plump belly + shoulder band + bamboo belt & gold buckle
	_sphere(root, Vector3(0, 0.46, 0), Vector3(0.43, 0.46, 0.39), white)
	_torus(root, Vector3(0, 0.72, 0), 0.24, 0.41, black, 28)
	_torus(root, Vector3(0, 0.44, 0), 0.32, 0.45, green, 28).scale = Vector3(1, 0.52, 1)
	_box(root, Vector3(0, 0.44, 0.41), Vector3(0.16, 0.12, 0.06), gold)

	# Feet & cute pink paw pads
	_add_foot(root, -0.19, black, pink, 0.06)
	_add_foot(root, 0.19, black, pink, 0.06)

	# Head + soft eye patches + glossy eyes
	_sphere(root, Vector3(0, 1.12, 0), Vector3(0.49, 0.42, 0.43), white)
	_sphere(root, Vector3(0, 1.00, 0.30), Vector3(0.20, 0.14, 0.16), white)
	for sx in [-1.0, 1.0]:
		var patch := _sphere(root, Vector3(sx * 0.19, 1.15, 0.32), Vector3(0.145, 0.125, 0.065), black)
		patch.rotation_degrees = Vector3(0, 0, sx * -16)
	rig["eye_l"] = _make_eye(root, Vector3(-0.18, 1.15, 0.38), 0.072, Color("#4E342E"))
	rig["eye_r"] = _make_eye(root, Vector3(0.18, 1.15, 0.38), 0.072, Color("#4E342E"))
	_add_nose(root, Vector3(0, 1.02, 0.46), Color("#1C1E2B"), Vector3(0.088, 0.060, 0.065))
	_add_smile(root, Vector3(0, 0.94, 0.43), Color("#2B2D42"))
	_add_blush(root, 0.29, 1.03, 0.34)

	# Rounded velvet panda ears
	for sx in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(sx * 0.35, 1.46, 0)
		_sphere(ear, Vector3.ZERO, Vector3(0.165, 0.165, 0.11), black)
		_sphere(ear, Vector3(0, 0, 0.055), Vector3(0.095, 0.095, 0.06), _toy_mat(Color("#475569"), 0.6))
		root.add_child(ear)
		if sx < 0:
			rig["ear_l"] = ear
		else:
			rig["ear_r"] = ear

	# Fluffy round tail
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.30, -0.36)
	_sphere(tail, Vector3(0, 0, -0.05), Vector3(0.14, 0.14, 0.14), black)
	root.add_child(tail)
	rig["tail"] = tail

	# Articulated arms + cute little bamboo stalk on right paw!
	rig["arm_l"] = _add_arm(root, -1.0, 0.37, 0.66, 0.05, black, black, pink)
	var arm_r: Node3D = _add_arm(root, 1.0, 0.37, 0.66, 0.05, black, black, pink)
	var bamboo := _cyl(arm_r, Vector3(0.15, -0.18, 0.12), 0.032, 0.036, 0.44, green, 12)
	bamboo.rotation_degrees = Vector3(14, 0, -18)
	var leaf := _sphere(arm_r, Vector3(0.24, 0.02, 0.16), Vector3(0.09, 0.032, 0.045), _toy_mat(Color("#51CF66"), 0.5))
	leaf.rotation_degrees = Vector3(0, 20, 28)
	rig["arm_r"] = arm_r


# ==================== 3. TAVŞAN ZIPZIP ====================
static func _build_bunny(root: Node3D, rig: Dictionary) -> void:
	var cream := _toy_mat(Color("#FFF8F2"), 0.66, 0.0, 0.10, 0.24)
	var pink := _toy_mat(Color("#FF99B8"), 0.55, 0.0, 0.12, 0.20)
	var sky := _toy_mat(Color("#339AF0"), 0.45, 0.0, 0.22, 0.24)
	var white := _toy_mat(Color("#FFFFFF"), 0.80, 0.0, 0.05, 0.18)

	_sphere(root, Vector3(0, 0.43, 0), Vector3(0.37, 0.43, 0.35), cream)
	_sphere(root, Vector3(0, 0.42, 0.17), Vector3(0.24, 0.28, 0.20), white)

	# Dapper sky-blue bow tie
	_sphere(root, Vector3(0, 0.78, 0.26), Vector3(0.075, 0.068, 0.068), sky)
	var bow_l := _sphere(root, Vector3(-0.13, 0.78, 0.24), Vector3(0.11, 0.072, 0.055), sky)
	bow_l.rotation_degrees = Vector3(0, 0, 14)
	var bow_r := _sphere(root, Vector3(0.13, 0.78, 0.24), Vector3(0.11, 0.072, 0.055), sky)
	bow_r.rotation_degrees = Vector3(0, 0, -14)

	# Fluffy cotton tail
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.27, -0.34)
	_sphere(tail, Vector3(0, 0, -0.04), Vector3(0.17, 0.17, 0.17), white)
	root.add_child(tail)
	rig["tail"] = tail

	# Feet
	_add_foot(root, -0.16, cream, pink, 0.09)
	_add_foot(root, 0.16, cream, pink, 0.09)

	# Head + cute bucktooth smile
	_sphere(root, Vector3(0, 1.07, 0), Vector3(0.45, 0.39, 0.40), cream)
	_sphere(root, Vector3(0, 0.98, 0.29), Vector3(0.18, 0.12, 0.17), white)
	rig["eye_l"] = _make_eye(root, Vector3(-0.16, 1.13, 0.34), 0.088, Color("#339AF0"))
	rig["eye_r"] = _make_eye(root, Vector3(0.16, 1.13, 0.34), 0.088, Color("#339AF0"))
	_add_brow(root, Vector3(-0.17, 1.27, 0.30), -10, Color("#C49A8E"))
	_add_brow(root, Vector3(0.17, 1.27, 0.30), 10, Color("#C49A8E"))
	_add_nose(root, Vector3(0, 1.01, 0.44), Color("#FF759F"), Vector3(0.070, 0.052, 0.058))
	_add_smile(root, Vector3(0, 0.94, 0.42), Color("#7A5156"))
	_box(root, Vector3(-0.022, 0.92, 0.425), Vector3(0.036, 0.044, 0.020), white)
	_box(root, Vector3(0.022, 0.92, 0.425), Vector3(0.036, 0.044, 0.020), white)
	_add_blush(root, 0.27, 1.02, 0.34)
	_add_whiskers(root, 0.99, 0.34, Color("#E5D5CE"))

	# Tall curved double-layer bunny ears
	for sx in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(sx * 0.20, 1.38, -0.02)
		ear.rotation_degrees = Vector3(4, 0, sx * -10)
		_capsule(ear, Vector3(0, 0.34, 0), 0.125, 0.72, cream, 20)
		_capsule(ear, Vector3(0, 0.32, 0.068), 0.072, 0.52, pink, 16)
		root.add_child(ear)
		if sx < 0:
			rig["ear_l"] = ear
		else:
			rig["ear_r"] = ear

	rig["arm_l"] = _add_arm(root, -1.0, 0.35, 0.64, 0.04, cream, cream, pink)
	rig["arm_r"] = _add_arm(root, 1.0, 0.35, 0.64, 0.04, cream, cream, pink)


# ==================== 4. BAYKUŞ BİLGE ====================
static func _build_owl(root: Node3D, rig: Dictionary) -> void:
	var purple := _toy_mat(Color("#7950F2"), 0.56, 0.0, 0.16, 0.28)
	var deep_p := _toy_mat(Color("#5433C4"), 0.60, 0.0, 0.12, 0.22)
	var cream := _toy_mat(Color("#F4F0FF"), 0.68, 0.0, 0.06, 0.18)
	var gold := _gloss_mat(Color("#FFB703"), 0.26, 0.30)
	var glass_rim := _gloss_mat(Color("#FFD43B"), 0.22, 0.68)

	# Plump owl body + scalloped belly feather tufts
	_sphere(root, Vector3(0, 0.69, 0), Vector3(0.46, 0.60, 0.43), purple)
	_sphere(root, Vector3(0, 0.55, 0.22), Vector3(0.32, 0.35, 0.22), cream)
	for row in range(3):
		var cy: float = 0.68 - float(row) * 0.12
		var cnt: int = 3 - (row % 2)
		for j in range(cnt):
			var fx: float = (float(j) - float(cnt - 1) * 0.5) * 0.14
			_sphere(root, Vector3(fx, cy, 0.405), Vector3(0.068, 0.045, 0.032), _toy_mat(Color("#DDD6FE"), 0.65), 12, 8)

	# Talons
	_add_foot(root, -0.17, gold, gold, 0.08)
	_add_foot(root, 0.17, gold, gold, 0.08)

	# Scholarly golden eye frames + expressive wise golden eyes + brow tufts
	for sx in [-1.0, 1.0]:
		var disc := _torus(root, Vector3(sx * 0.175, 0.96, 0.34), 0.135, 0.178, glass_rim, 24)
		disc.rotation_degrees = Vector3(90, 0, 0)
		_sphere(root, Vector3(sx * 0.175, 0.96, 0.31), Vector3(0.16, 0.16, 0.06), _toy_mat(Color("#FFFFFF"), 0.5), 18, 12)
	_box(root, Vector3(0, 0.97, 0.365), Vector3(0.09, 0.035, 0.04), glass_rim)
	rig["eye_l"] = _make_eye(root, Vector3(-0.175, 0.96, 0.37), 0.092, Color("#F59F00"))
	rig["eye_r"] = _make_eye(root, Vector3(0.175, 0.96, 0.37), 0.092, Color("#F59F00"))

	# Sculpted beak
	var beak := _cone(root, Vector3(0, 0.84, 0.44), 0.098, 0.22, gold)
	beak.rotation_degrees = Vector3(96, 0, 0)
	_add_blush(root, 0.27, 0.85, 0.35)

	# Ear/brow feather tufts
	for sx in [-1.0, 1.0]:
		var tuft := _cone(root, Vector3(sx * 0.29, 1.25, 0.02), 0.12, 0.28, deep_p)
		tuft.rotation_degrees = Vector3(0, 0, sx * -18)

	# Layered flapping wings with feather scallops
	for sx in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(sx * 0.44, 0.80, 0)
		_sphere(w, Vector3(sx * 0.09, -0.15, 0), Vector3(0.14, 0.36, 0.25), deep_p)
		for fi in range(3):
			_sphere(w, Vector3(sx * 0.14, -0.34 + float(fi) * 0.07, 0.06 - float(fi) * 0.08), Vector3(0.06, 0.12, 0.08), purple, 12, 8)
		root.add_child(w)
		if sx < 0:
			rig["wing_l"] = w
		else:
			rig["wing_r"] = w


# ==================== 5. PENGUEN BUZUL ====================
static func _build_penguin(root: Node3D, rig: Dictionary) -> void:
	var navy := _toy_mat(Color("#1A3558"), 0.42, 0.05, 0.28, 0.30)
	var white := _toy_mat(Color("#FFFFFF"), 0.60, 0.0, 0.12, 0.22)
	var orange := _gloss_mat(Color("#FF922B"), 0.28, 0.05)
	var scarf := _toy_mat(Color("#38B6FF"), 0.56, 0.0, 0.12, 0.22)
	var scarf_w := _toy_mat(Color("#E7F5FF"), 0.62, 0.0, 0.08, 0.16)

	_sphere(root, Vector3(0, 0.63, 0), Vector3(0.43, 0.57, 0.39), navy)
	# Heart-shaped crisp white belly & cheeks
	_sphere(root, Vector3(0, 0.55, 0.19), Vector3(0.30, 0.42, 0.23), white)
	_sphere(root, Vector3(-0.14, 1.03, 0.20), Vector3(0.18, 0.17, 0.20), white)
	_sphere(root, Vector3(0.14, 1.03, 0.20), Vector3(0.18, 0.17, 0.20), white)

	# Cozy striped winter scarf
	_torus(root, Vector3(0, 0.88, 0.01), 0.24, 0.39, scarf, 28)
	_torus(root, Vector3(0, 0.90, 0.01), 0.26, 0.40, scarf_w, 28).scale = Vector3(1, 0.42, 1)
	var s_end := _capsule(root, Vector3(-0.22, 0.68, 0.31), 0.064, 0.30, scarf, 16)
	s_end.rotation_degrees = Vector3(-16, -12, 18)

	# Little head feather crest
	_cone(root, Vector3(-0.04, 1.24, 0.02), 0.055, 0.16, navy).rotation_degrees = Vector3(0, 0, 18)
	_cone(root, Vector3(0.05, 1.23, -0.02), 0.048, 0.14, navy).rotation_degrees = Vector3(0, 0, -22)

	# Webbed orange feet
	_add_foot(root, -0.17, orange, orange, 0.10)
	_add_foot(root, 0.17, orange, orange, 0.10)

	# Glossy eyes, rosy cheeks, curved beak
	rig["eye_l"] = _make_eye(root, Vector3(-0.15, 1.06, 0.35), 0.078, Color("#1D3557"))
	rig["eye_r"] = _make_eye(root, Vector3(0.15, 1.06, 0.35), 0.078, Color("#1D3557"))
	_add_blush(root, 0.24, 0.98, 0.33)
	var beak := _cone(root, Vector3(0, 0.95, 0.42), 0.105, 0.23, orange)
	beak.rotation_degrees = Vector3(95, 0, 0)

	# Sleek penguin flippers
	for sx in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(sx * 0.41, 0.74, 0)
		_capsule(w, Vector3(sx * 0.09, -0.16, 0.02), 0.095, 0.44, navy, 18).rotation_degrees = Vector3(0, 0, sx * 16)
		root.add_child(w)
		if sx < 0:
			rig["wing_l"] = w
		else:
			rig["wing_r"] = w


# ==================== 6. KEDİ PAMUK ====================
static func _build_cat(root: Node3D, rig: Dictionary) -> void:
	var white := _toy_mat(Color("#FFF6FA"), 0.62, 0.0, 0.12, 0.26)
	var pink := _toy_mat(Color("#FF85A1"), 0.52, 0.0, 0.14, 0.22)
	var collar := _toy_mat(Color("#9775FA"), 0.46, 0.08, 0.24, 0.22)
	var gold := _gloss_mat(Color("#FFD43B"), 0.18, 0.78)

	_sphere(root, Vector3(0, 0.45, 0), Vector3(0.36, 0.43, 0.34), white)
	_sphere(root, Vector3(0, 0.43, 0.16), Vector3(0.22, 0.28, 0.18), _toy_mat(Color("#FFFFFF"), 0.70))

	# Collar with shiny golden bell!
	_torus(root, Vector3(0, 0.78, 0.01), 0.22, 0.34, collar, 28)
	_sphere(root, Vector3(0, 0.70, 0.34), Vector3(0.085, 0.085, 0.085), gold, 18, 12)
	_box(root, Vector3(0, 0.67, 0.40), Vector3(0.075, 0.018, 0.03), _toy_mat(Color("#7C4700"), 0.5))

	# Cute feet
	_add_foot(root, -0.15, white, pink, 0.06)
	_add_foot(root, 0.15, white, pink, 0.06)

	# Head + soft stripes + whiskers + emerald eyes
	_sphere(root, Vector3(0, 1.08, 0), Vector3(0.45, 0.38, 0.39), white)
	for sx in [-0.09, 0.0, 0.09]:
		_capsule(root, Vector3(sx, 1.38, 0.16), 0.022, 0.12, pink, 10).rotation_degrees = Vector3(52, 0, 0)
	rig["eye_l"] = _make_eye(root, Vector3(-0.165, 1.12, 0.34), 0.088, Color("#0CA678"))
	rig["eye_r"] = _make_eye(root, Vector3(0.165, 1.12, 0.34), 0.088, Color("#0CA678"))
	_add_nose(root, Vector3(0, 1.00, 0.39), Color("#FF759F"), Vector3(0.068, 0.050, 0.058))
	_add_smile(root, Vector3(0, 0.93, 0.38), Color("#7A5156"))
	_add_blush(root, 0.27, 1.02, 0.33)
	_add_whiskers(root, 1.00, 0.32, Color("#D8B4C4"))

	# Dual-tone pointed cat ears
	for sx in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(sx * 0.28, 1.37, -0.01)
		ear.rotation_degrees = Vector3(0, 0, sx * -15)
		_cone(ear, Vector3(0, 0.19, 0), 0.145, 0.38, white)
		_cone(ear, Vector3(0, 0.16, 0.058), 0.090, 0.25, pink)
		root.add_child(ear)
		if sx < 0:
			rig["ear_l"] = ear
		else:
			rig["ear_r"] = ear

	# Graceful curled cat tail
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.34, -0.31)
	var t1 := _capsule(tail, Vector3(0, 0.18, -0.18), 0.072, 0.42, white, 16)
	t1.rotation_degrees = Vector3(36, 0, 0)
	_sphere(tail, Vector3(0, 0.38, -0.30), Vector3(0.082, 0.082, 0.082), pink, 16, 12)
	root.add_child(tail)
	rig["tail"] = tail

	rig["arm_l"] = _add_arm(root, -1.0, 0.34, 0.65, 0.04, white, white, pink)
	rig["arm_r"] = _add_arm(root, 1.0, 0.34, 0.65, 0.04, white, white, pink)


# ==================== 7. ROBOT ZEKA ====================
static func _build_robot(root: Node3D, rig: Dictionary) -> void:
	var silver := _gloss_mat(Color("#E2E8F0"), 0.24, 0.58)
	var dark_m := _toy_mat(Color("#334155"), 0.36, 0.55, 0.30, 0.22)
	var blue := _gloss_mat(Color("#228BE6"), 0.26, 0.32)
	var screen := _unlit_mat(Color("#090E21"))
	var cyan := _unlit_mat(Color("#63E6BE"))
	var gold := _unlit_mat(Color("#FFE066"))

	# Rounded metallic torso + chest energy core
	_capsule(root, Vector3(0, 0.51, 0), 0.33, 0.72, silver, 24).scale = Vector3(1.06, 1.0, 0.84)
	_torus(root, Vector3(0, 0.54, 0.27), 0.095, 0.145, dark_m, 22).rotation_degrees = Vector3(90, 0, 0)
	_sphere(root, Vector3(0, 0.54, 0.29), Vector3(0.095, 0.095, 0.05), cyan, 18, 12)
	_torus(root, Vector3(0, 0.27, 0), 0.24, 0.36, blue, 24).scale = Vector3(1.05, 0.45, 0.85)

	# Thruster boots
	_add_foot(root, -0.18, blue, silver, 0.06)
	_add_foot(root, 0.18, blue, silver, 0.06)

	# Rounded helmet head + recessed visor + glowing happy eyes
	_capsule(root, Vector3(0, 1.13, 0), 0.34, 0.76, silver, 24).scale = Vector3(1.14, 0.90, 0.94)
	_box(root, Vector3(0, 1.13, 0.28), Vector3(0.58, 0.34, 0.10), screen)
	_torus(root, Vector3(0, 1.13, 0.26), 0.25, 0.30, dark_m, 28).scale = Vector3(1.16, 0.68, 0.35)

	# Glowing LED eyes (Node3D so blinking scales cleanly!)
	for sx in [-1.0, 1.0]:
		var eg := Node3D.new()
		eg.position = Vector3(sx * 0.155, 1.14, 0.35)
		_sphere(eg, Vector3.ZERO, Vector3(0.072, 0.088, 0.032), cyan, 16, 10)
		_sphere(eg, Vector3(0.02, 0.025, 0.026), Vector3(0.024, 0.024, 0.015), _unlit_mat(Color.WHITE), 10, 6)
		root.add_child(eg)
		if sx < 0:
			rig["eye_l"] = eg
		else:
			rig["eye_r"] = eg
	# Cute pixel smile
	_add_smile(root, Vector3(0, 1.04, 0.345), Color("#63E6BE"))

	# Ear-dish headphones + glowing rings
	for sx in [-1.0, 1.0]:
		var dish := _cyl(root, Vector3(sx * 0.41, 1.13, 0), 0.145, 0.145, 0.09, blue, 20)
		dish.rotation_degrees = Vector3(0, 0, 90)
		var ring := _cyl(root, Vector3(sx * 0.46, 1.13, 0), 0.085, 0.085, 0.04, cyan, 16)
		ring.rotation_degrees = Vector3(0, 0, 90)

	# Antenna with collar rings & glowing gold orb
	_cyl(root, Vector3(0, 1.56, 0), 0.032, 0.038, 0.32, blue, 16)
	_torus(root, Vector3(0, 1.48, 0), 0.045, 0.082, dark_m, 18)
	_sphere(root, Vector3(0, 1.75, 0), Vector3(0.11, 0.11, 0.11), gold, 18, 12)

	# Shoulder pauldrons + articulated mechanical arms
	for sx in [-1.0, 1.0]:
		_sphere(root, Vector3(sx * 0.39, 0.69, 0), Vector3(0.13, 0.12, 0.13), blue, 16, 12)
	rig["arm_l"] = _add_arm(root, -1.0, 0.40, 0.64, 0.04, silver, blue, cyan)
	rig["arm_r"] = _add_arm(root, 1.0, 0.40, 0.64, 0.04, silver, blue, cyan)


# ==================== 8. EJDERHA ALEV ====================
static func _build_dragon(root: Node3D, rig: Dictionary) -> void:
	var emerald := _toy_mat(Color("#2B8A3E"), 0.44, 0.14, 0.30, 0.30)
	var deep_em := _toy_mat(Color("#1B5E28"), 0.52, 0.12, 0.18, 0.22)
	var belly := _toy_mat(Color("#FFE066"), 0.58, 0.05, 0.15, 0.20)
	var gold := _gloss_mat(Color("#FFD43B"), 0.24, 0.55)
	var fire := _unlit_mat(Color("#FF6B35"))
	var wing_m := _toy_mat(Color("#FF8811"), 0.48, 0.05, 0.18, 0.30)

	# Muscular cute chibi dragon torso + ribbed golden belly plates
	_sphere(root, Vector3(0, 0.52, 0), Vector3(0.42, 0.48, 0.38), emerald)
	_sphere(root, Vector3(0, 0.48, 0.19), Vector3(0.26, 0.32, 0.22), belly)
	for i in range(4):
		var by: float = 0.32 + float(i) * 0.105
		_box(root, Vector3(0, by, 0.375), Vector3(0.32 - float(i) * 0.03, 0.024, 0.05), _toy_mat(Color("#E6A800"), 0.5))

	# Dorsal spine spikes down back
	for i in range(3):
		var sp := _cone(root, Vector3(0, 0.78 - float(i) * 0.18, -0.34), 0.068, 0.18, gold)
		sp.rotation_degrees = Vector3(-55, 0, 0)

	# Clawed sturdy feet
	_add_foot(root, -0.19, emerald, gold, 0.08)
	_add_foot(root, 0.19, emerald, gold, 0.08)

	# Sculpted dragon head + snout + nostrils + golden horns & brow crests
	_sphere(root, Vector3(0, 1.12, 0.03), Vector3(0.45, 0.37, 0.42), emerald)
	_sphere(root, Vector3(0, 1.04, 0.31), Vector3(0.22, 0.16, 0.20), emerald)
	_sphere(root, Vector3(-0.075, 1.08, 0.46), Vector3(0.032, 0.026, 0.022), deep_em, 12, 8)
	_sphere(root, Vector3(0.075, 1.08, 0.46), Vector3(0.032, 0.026, 0.022), deep_em, 12, 8)
	_add_smile(root, Vector3(0, 0.96, 0.44), Color("#143B1B"))

	rig["eye_l"] = _make_eye(root, Vector3(-0.18, 1.17, 0.37), 0.088, Color("#FF922B"))
	rig["eye_r"] = _make_eye(root, Vector3(0.18, 1.17, 0.37), 0.088, Color("#FF922B"))
	_add_brow(root, Vector3(-0.20, 1.31, 0.32), -16, Color("#1B5E28"), 0.15)
	_add_brow(root, Vector3(0.20, 1.31, 0.32), 16, Color("#1B5E28"), 0.15)
	_add_blush(root, 0.29, 1.06, 0.35, Color(1.0, 0.56, 0.32, 0.55))

	# Curved ribbed golden horns
	for sx in [-1.0, 1.0]:
		var horn := Node3D.new()
		horn.position = Vector3(sx * 0.23, 1.40, -0.06)
		horn.rotation_degrees = Vector3(-16, 0, sx * -16)
		_cone(horn, Vector3(0, 0.18, 0), 0.095, 0.38, gold)
		_torus(horn, Vector3(0, 0.08, 0), 0.055, 0.092, _toy_mat(Color("#D97706"), 0.4), 16)
		_torus(horn, Vector3(0, 0.18, 0), 0.036, 0.068, _toy_mat(Color("#D97706"), 0.4), 16)
		root.add_child(horn)

	# Double-layered bat-style dragon wings (emerald frame + warm orange membrane)
	for sx in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(sx * 0.38, 0.74, -0.10)
		_capsule(w, Vector3(sx * 0.22, 0.18, 0.0), 0.048, 0.48, deep_em, 14).rotation_degrees = Vector3(0, 0, sx * 54)
		_sphere(w, Vector3(sx * 0.28, 0.08, -0.03), Vector3(0.28, 0.18, 0.08), wing_m, 18, 12)
		_sphere(w, Vector3(sx * 0.44, 0.18, -0.03), Vector3(0.16, 0.12, 0.06), fire, 14, 10)
		root.add_child(w)
		if sx < 0:
			rig["wing_l"] = w
		else:
			rig["wing_r"] = w

	# Articulated dragon tail with spine ridge & glowing flame tip!
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.34, -0.32)
	_capsule(tail, Vector3(0, 0.10, -0.26), 0.135, 0.56, emerald, 18).rotation_degrees = Vector3(72, 0, 0)
	_cone(tail, Vector3(0, 0.24, -0.32), 0.055, 0.16, gold)
	_sphere(tail, Vector3(0, 0.20, -0.56), Vector3(0.12, 0.14, 0.14), fire, 16, 12)
	_cone(tail, Vector3(0, 0.32, -0.58), 0.085, 0.22, _unlit_mat(Color("#FFE066")))
	root.add_child(tail)
	rig["tail"] = tail
