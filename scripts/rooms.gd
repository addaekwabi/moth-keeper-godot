extends Node

var count := 0
const OXK := 180.0
const OXB := 240.0
var fx: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fx = get_node_or_null("/root/Fx")

func _process(_delta: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	if not ("state" in cur):
		return
	if str(cur.state) != "won":
		return
	if count == 0:
		count = 1
		_enter(cur, 1)
	elif count == 1:
		count = 2
		_enter(cur, 2)

func _ld(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t = load(path)
		if t is Texture2D:
			return t
	return null

func _mat(col: Color, rough: float, tex: String, uv: Vector3, nrm: String, metal := 0.0, emit := Color(0, 0, 0), emit_e := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if tex != "":
		var t := _ld("res://assets/tex/" + tex)
		var nn := _ld("res://assets/tex/" + nrm)
		if t != null:
			m.albedo_texture = t
			m.uv1_scale = uv
		if nn != null:
			m.normal_enabled = true
			m.normal_texture = nn
			m.normal_scale = 1.1
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m

func _solid(parent: Node, size: Vector3, pos: Vector3, m: Material) -> void:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	sb.add_child(mi)
	sb.position = pos
	parent.add_child(sb)

func _prop(parent: Node, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi

func _cyl(parent: Node, r: float, h: float, pos: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	mi.mesh = cm
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

func _lamp(holder: Node, pos: Vector3, col: Color, energy: float, rng: float) -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	ol.light_color = col
	ol.light_energy = energy
	ol.omni_range = rng
	ol.omni_attenuation = 1.5
	ol.shadow_enabled = true
	holder.add_child(ol)
	if fx != null:
		fx.lamps.append([ol, energy, randf() * 6.28])

func _enter(cur: Node, which: int) -> void:
	var ox: float = OXK if which == 1 else OXB
	var holder := Node3D.new()
	holder.name = "Chapter%d" % (which + 3)
	cur.add_child(holder)
	if which == 1:
		_build_kitchen(holder, ox, cur)
	else:
		_build_bath(holder, ox, cur)
	var door := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(2.2, 3.2, 0.25)
	door.mesh = dm
	var em = cur.exit_mat
	em.emission_energy_multiplier = 0.0
	door.material_override = em
	var dz: float = -5.6 if which == 1 else -3.6
	var sx: float = 5.2 if which == 1 else 3.4
	door.position = Vector3(ox, 1.6, dz)
	cur.add_child(door)
	var el = cur.exit_light
	el.position = Vector3(ox, 2.2, dz + 0.8)
	el.light_energy = 0.4
	cur.exit_pos = Vector3(ox, 0.0, dz)
	cur.books = 0
	cur.books_needed = 3
	cur.exit_open = false
	cur.hp = 100.0
	cur.battery = min(100.0, float(cur.battery) + 50.0)
	cur.torch_on = true
	cur.torch.visible = true
	cur.hit_cd = 0.0
	cur.flee_t = 0.0
	cur.player.position = Vector3(ox, 0.3, sx)
	cur.yaw = 0.0
	cur.pitch = 0.0
	cur.vel = Vector3.ZERO
	if cur.moth != null:
		cur.moth.position = Vector3(ox - 4, 2.2, -3)
	cur.state = "playing"
	cur.end_layer.get_meta("dim").visible = false
	cur._update_obj()
	if which == 1:
		cur._say("Chapter 4 — The Kitchen. She knows you are here.")
	else:
		cur._say("Chapter 5 — The Bathroom. Find the last three and run.")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_kitchen(holder: Node, ox: float, mc: Node) -> void:
	var floor_m := _mat(Color(0.62, 0.62, 0.64), 0.55, "tile_c.jpg", Vector3(6, 6, 6), "tile_n.jpg")
	var wall_m := _mat(Color(0.62, 0.58, 0.5), 0.55, "wall_c.jpg", Vector3(7, 3, 7), "wall_n.jpg")
	var cab_m := _mat(Color(0.3, 0.4, 0.36), 0.6, "", Vector3.ONE, "", 0.0)
	var top_m := _mat(Color(0.16, 0.16, 0.18), 0.35, "", Vector3.ONE, "", 0.1)
	var steel := _mat(Color(0.62, 0.64, 0.68), 0.3, "", Vector3.ONE, "", 0.8)
	var white := _mat(Color(0.82, 0.82, 0.8), 0.45, "", Vector3.ONE, "")
	var dark := _mat(Color(0.05, 0.05, 0.06), 0.7, "", Vector3.ONE, "", 0.0)
	_solid(holder, Vector3(16, 0.3, 12), Vector3(ox, -0.15, 0), floor_m)
	_solid(holder, Vector3(16, 0.3, 12), Vector3(ox, 3.35, 0), wall_m)
	_solid(holder, Vector3(16, 3.5, 0.4), Vector3(ox, 1.6, -6), wall_m)
	_solid(holder, Vector3(16, 3.5, 0.4), Vector3(ox, 1.6, 6), wall_m)
	_solid(holder, Vector3(0.4, 3.5, 12), Vector3(ox - 8, 1.6, 0), wall_m)
	_solid(holder, Vector3(0.4, 3.5, 12), Vector3(ox + 8, 1.6, 0), wall_m)
	# counters along the left wall
	_solid(holder, Vector3(0.7, 0.9, 7.0), Vector3(ox - 7.4, 0.45, -1.0), cab_m)
	_solid(holder, Vector3(0.78, 0.08, 7.0), Vector3(ox - 7.36, 0.94, -1.0), top_m)
	# upper cabinets
	_prop(holder, Vector3(0.4, 0.75, 7.0), Vector3(ox - 7.6, 2.2, -1.0), cab_m)
	# sink + faucet
	_prop(holder, Vector3(0.5, 0.06, 1.1), Vector3(ox - 7.36, 0.95, -2.0), steel)
	_cyl(holder, 0.03, 0.3, Vector3(ox - 7.5, 1.1, -2.0), steel)
	_cyl(holder, 0.02, 0.18, Vector3(ox - 7.42, 1.24, -2.0), steel, Vector3(0, 0, 75))
	# stove with four burners
	_solid(holder, Vector3(0.7, 0.9, 1.4), Vector3(ox - 7.4, 0.45, 3.0), steel)
	for bx in [-0.17, 0.17]:
		for bz in [-0.35, 0.35]:
			_cyl(holder, 0.11, 0.02, Vector3(ox - 7.4 + bx, 0.92, 3.0 + bz), dark)
	# fridge
	_solid(holder, Vector3(0.85, 1.95, 0.95), Vector3(ox - 7.35, 0.98, 5.1), white)
	_prop(holder, Vector3(0.05, 0.5, 0.05), Vector3(ox - 6.9, 1.35, 4.75), steel)
	# island table with chairs
	_solid(holder, Vector3(2.6, 0.1, 1.2), Vector3(ox, 0.92, 3.0), top_m)
	for tx in [-1.1, 1.1]:
		for tz in [-0.45, 0.45]:
			_solid(holder, Vector3(0.1, 0.88, 0.1), Vector3(ox + tx, 0.44, 3.0 + tz), cab_m)
	for cx in [-0.7, 0.7]:
		_prop(holder, Vector3(0.5, 0.06, 0.5), Vector3(ox + cx, 0.5, 4.0), cab_m)
		_prop(holder, Vector3(0.5, 0.55, 0.06), Vector3(ox + cx, 0.78, 4.25), cab_m)
		for lx in [-0.2, 0.2]:
			for lz in [-0.2, 0.2]:
				_prop(holder, Vector3(0.05, 0.48, 0.05), Vector3(ox + cx + lx, 0.24, 4.0 + lz), cab_m)
	# hanging pot rack line
	_cyl(holder, 0.015, 5.0, Vector3(ox, 2.6, 0.0), steel, Vector3(0, 0, 90))
	for i in range(4):
		_cyl(holder, 0.16, 0.1, Vector3(ox - 1.8 + i * 1.2, 2.35, 0.0), steel)
	_lamp(holder, Vector3(ox, 2.8, 1.5), Color(1.0, 0.82, 0.55), 1.4, 8.0)
	_lamp(holder, Vector3(ox - 5.5, 2.5, 3.5), Color(1.0, 0.75, 0.45), 1.2, 7.0)
	var bm = fx._book_mat()
	for bs in [Vector3(ox - 7.3, 1.05, 3.0), Vector3(ox, 1.12, 3.0), Vector3(ox + 6.5, 0.9, 4.8)]:
		fx._add_book(mc, bs, bm)
	fx._add_battery(mc, Vector3(ox + 6.5, 1.05, 0.0))

func _build_bath(holder: Node, ox: float, mc: Node) -> void:
	var floor_m := _mat(Color(0.66, 0.68, 0.68), 0.5, "tile_c.jpg", Vector3(5, 5, 5), "tile_n.jpg")
	var wall_m := _mat(Color(0.7, 0.72, 0.68), 0.45, "tile_c.jpg", Vector3(4, 3, 4), "tile_n.jpg")
	var white := _mat(Color(0.85, 0.86, 0.84), 0.35, "", Vector3.ONE, "")
	var steel := _mat(Color(0.62, 0.65, 0.68), 0.3, "", Vector3.ONE, "", 0.85)
	var mirror := _mat(Color(0.6, 0.7, 0.78), 0.1, "", Vector3.ONE, "", 0.3, Color(0.35, 0.42, 0.5), 0.4)
	_solid(holder, Vector3(10, 0.3, 8), Vector3(ox, -0.15, 0), floor_m)
	_solid(holder, Vector3(10, 0.3, 8), Vector3(ox, 3.15, 0), wall_m)
	_solid(holder, Vector3(10, 3.3, 0.4), Vector3(ox, 1.5, -4), wall_m)
	_solid(holder, Vector3(10, 3.3, 0.4), Vector3(ox, 1.5, 4), wall_m)
	_solid(holder, Vector3(0.4, 3.3, 8), Vector3(ox - 5, 1.5, 0), wall_m)
	_solid(holder, Vector3(0.4, 3.3, 8), Vector3(ox + 5, 1.5, 0), wall_m)
	# bathtub against the back wall
	_solid(holder, Vector3(2.6, 0.62, 1.0), Vector3(ox - 1.8, 0.31, -3.2), white)
	_prop(holder, Vector3(2.2, 0.1, 0.7), Vector3(ox - 1.8, 0.6, -3.2), _mat(Color(0.25, 0.32, 0.38), 0.15, "", Vector3.ONE, "", 0.2))
	_cyl(holder, 0.03, 0.35, Vector3(ox - 0.35, 0.75, -3.2), steel)
	_cyl(holder, 0.02, 0.2, Vector3(ox - 0.45, 0.92, -3.2), steel, Vector3(0, 0, 70))
	# shower curtain rail
	_cyl(holder, 0.02, 2.4, Vector3(ox - 1.8, 2.2, -2.6), steel, Vector3(0, 0, 90))
	# toilet
	_prop(holder, Vector3(0.55, 0.8, 0.24), Vector3(ox + 3.6, 0.85, -3.55), white)
	_cyl(holder, 0.24, 0.45, Vector3(ox + 3.6, 0.22, -3.15), white)
	_prop(holder, Vector3(0.5, 0.08, 0.66), Vector3(ox + 3.6, 0.48, -3.05), white)
	# pedestal sink + mirror on the right wall
	_cyl(holder, 0.12, 0.8, Vector3(ox + 4.45, 0.4, 0.8), white)
	_prop(holder, Vector3(0.6, 0.18, 0.9), Vector3(ox + 4.45, 0.86, 0.8), white)
	_cyl(holder, 0.03, 0.25, Vector3(ox + 4.6, 0.98, 0.8), steel)
	_prop(holder, Vector3(0.06, 1.0, 0.8), Vector3(ox + 4.82, 1.75, 0.8), mirror)
	# towel rack
	_cyl(holder, 0.02, 1.4, Vector3(ox + 4.7, 1.5, -1.6), steel, Vector3(0, 0, 90))
	_prop(holder, Vector3(0.08, 0.7, 0.45), Vector3(ox + 4.68, 1.2, -1.9), _mat(Color(0.55, 0.25, 0.25), 0.9, "", Vector3.ONE, ""))
	_prop(holder, Vector3(0.08, 0.65, 0.45), Vector3(ox + 4.68, 1.22, -1.35), _mat(Color(0.3, 0.36, 0.46), 0.9, "", Vector3.ONE, ""))
	_lamp(holder, Vector3(ox, 2.7, 0.6), Color(0.85, 0.92, 1.0), 1.1, 7.0)
	_lamp(holder, Vector3(ox + 3.6, 2.4, -2.6), Color(1.0, 0.85, 0.6), 0.9, 6.0)
	var bm = fx._book_mat()
	for bs in [Vector3(ox - 1.8, 0.85, -3.2), Vector3(ox + 4.3, 1.1, 0.8), Vector3(ox - 4.2, 0.9, 2.4)]:
		fx._add_book(mc, bs, bm)
	fx._add_battery(mc, Vector3(ox - 3.8, 1.05, 3.0))
