extends Node

var music: AudioStreamPlayer
var heart: AudioStreamPlayer
var sfx: AudioStreamPlayer
var voice: AudioStreamPlayer
var prev_playing := false
var textured := false
var last_hp := 100.0
var chapter := 0
var voice_done := false
const OX := 60.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music = _mk("res://assets/aud/track_main.mp3", -15.0, true)
	heart = _mk("res://assets/aud/extra_th.mp3", -38.0, true)
	sfx = _mk("res://assets/aud/wolf_u.mp3", -3.0, false)
	voice = _mk("res://assets/aud/voice_v.mp3", -3.0, false)

func _mk(path: String, db: float, loop: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	if ResourceLoader.exists(path):
		var st: AudioStream = load(path)
		if st is AudioStreamMP3:
			(st as AudioStreamMP3).loop = loop
		p.stream = st
	p.volume_db = db
	add_child(p)
	return p

func _play(p: AudioStreamPlayer) -> void:
	if p.stream != null:
		p.play()

func _ld(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t = load(path)
		if t is Texture2D:
			return t
	return null

func _process(_delta: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	var st := ""
	if "state" in cur:
		st = str(cur.state)
	if st == "won" and chapter == 0:
		_enter_cellar(cur)
		st = "playing"
	if st == "playing":
		if not prev_playing:
			_play(music)
			_play(heart)
			if not voice_done:
				voice_done = true
				_play(voice)
			prev_playing = true
		if not textured:
			textured = true
			_walk(cur)
			_decorate(cur)
		var ppos := Vector3.ZERO
		var mpos := Vector3.ZERO
		var ok := false
		if "player" in cur and "moth" in cur:
			var pl = cur.player
			var mo = cur.moth
			if pl != null and mo != null:
				ppos = pl.global_position
				mpos = mo.position
				ok = true
		if ok:
			var d: float = ppos.distance_to(mpos)
			var k: float = clampf(1.0 - d / 14.0, 0.0, 1.0)
			heart.volume_db = lerpf(-40.0, -9.0, k)
		if "hp" in cur:
			var hpv: float = float(cur.hp)
			if hpv < last_hp - 0.5:
				_play(sfx)
			last_hp = hpv
	else:
		if prev_playing and st != "paused":
			prev_playing = false
			music.stop()
			heart.stop()
		if "hp" in cur:
			last_hp = float(cur.hp)

func _walk(n: Node) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			if mi.material_override is StandardMaterial3D:
				_tex_material(mi.material_override as StandardMaterial3D)
		_walk(c)

func _tex_material(m: StandardMaterial3D) -> void:
	if m.has_meta("tex_done"):
		return
	m.set_meta("tex_done", true)
	var c := m.albedo_color
	if c.r > 0.5 and c.g > 0.45 and c.b > 0.35:
		var wall := _ld("res://assets/tex/wall_c.jpg")
		var walln := _ld("res://assets/tex/wall_n.jpg")
		if wall != null:
			m.albedo_texture = wall
			m.uv1_scale = Vector3(8, 4, 8)
			m.roughness = 0.95
		if walln != null:
			m.normal_enabled = true
			m.normal_texture = walln
			m.normal_scale = 1.4
	elif c.r < 0.4 and c.g < 0.3:
		var wood := _ld("res://assets/tex/wood_c.jpg")
		var woodn := _ld("res://assets/tex/wood_n.jpg")
		if wood != null:
			m.albedo_texture = wood
			m.uv1_scale = Vector3(6, 6, 6)
			m.roughness = 0.7
		if woodn != null:
			m.normal_enabled = true
			m.normal_texture = woodn
			m.normal_scale = 1.0

func _decorate(cur: Node) -> void:
	if cur.has_meta("decor_done"):
		return
	cur.set_meta("decor_done", true)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.24, 0.15, 0.09)
	_tex_material(wood)
	var spots := [
		[Vector3(-12.9, 1.25, -7.0), Vector3(0.5, 2.5, 3.0), true],
		[Vector3(-12.9, 1.25, 3.0), Vector3(0.5, 2.5, 3.0), true],
		[Vector3(-12.9, 1.25, 10.2), Vector3(0.5, 2.5, 3.0), true],
		[Vector3(12.9, 1.25, -8.0), Vector3(0.5, 2.5, 3.0), false],
		[Vector3(12.9, 1.25, 6.5), Vector3(0.5, 2.5, 3.0), false],
		[Vector3(-4.0, 1.25, 13.2), Vector3(3.0, 2.5, 0.5), false],
		[Vector3(6.0, 1.25, 13.2), Vector3(3.0, 2.5, 0.5), false],
		[Vector3(0.0, 1.25, -13.2), Vector3(3.0, 2.5, 0.5), false]
	]
	_make_shelves(cur, spots, wood)

func _make_shelves(cur: Node, spots: Array, wood: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for sp in spots:
		var holder := Node3D.new()
		holder.position = sp[0]
		cur.add_child(holder)
		var frame := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = sp[1]
		frame.mesh = fm
		frame.material_override = wood
		holder.add_child(frame)
		var size: Vector3 = sp[1]
		var along_z := size.z > size.x
		for row in range(4):
			var y := -0.95 + row * 0.62
			for i in range(14):
				if rng.randf() < 0.2:
					continue
				var b := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.3, 0.46, 0.34) if along_z else Vector3(0.34, 0.46, 0.3)
				b.mesh = bm
				b.position = Vector3(0, y, 0)
				if along_z:
					b.position.z = -1.3 + i * 0.2
					b.position.x = (size.x * 0.5 + 0.02) * (1.0 if sp[0].x < 0 else -1.0)
				else:
					b.position.x = -1.3 + i * 0.2
					b.position.z = (size.z * 0.5 + 0.02) * (1.0 if sp[0].z > 0 else -1.0)
				var col := Color.from_hsv(rng.randf_range(0.02, 0.14), rng.randf_range(0.35, 0.6), rng.randf_range(0.25, 0.5))
				var m := StandardMaterial3D.new()
				m.albedo_color = col
				m.roughness = 0.85
				b.material_override = m
				holder.add_child(b)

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

func _enter_cellar(cur: Node) -> void:
	chapter = 1
	var holder := Node3D.new()
	holder.name = "Cellar"
	cur.add_child(holder)
	var floor_m := StandardMaterial3D.new()
	floor_m.albedo_color = Color(0.2, 0.2, 0.22)
	floor_m.roughness = 0.6
	var tile := _ld("res://assets/tex/tile_c.jpg")
	var tilen := _ld("res://assets/tex/tile_n.jpg")
	if tile != null:
		floor_m.albedo_texture = tile
		floor_m.uv1_scale = Vector3(6, 6, 6)
	if tilen != null:
		floor_m.normal_enabled = true
		floor_m.normal_texture = tilen
	floor_m.normal_scale = 1.2
	var wall_m := StandardMaterial3D.new()
	wall_m.albedo_color = Color(0.3, 0.29, 0.27)
	wall_m.roughness = 0.98
	var wc := _ld("res://assets/tex/wall_c.jpg")
	var wn := _ld("res://assets/tex/wall_n.jpg")
	if wc != null:
		wall_m.albedo_texture = wc
		wall_m.uv1_scale = Vector3(6, 3, 6)
		wall_m.albedo_color = Color(0.55, 0.53, 0.5)
	if wn != null:
		wall_m.normal_enabled = true
		wall_m.normal_texture = wn
		wall_m.normal_scale = 1.6
	var pillar_m := StandardMaterial3D.new()
	pillar_m.albedo_color = Color(0.3, 0.27, 0.24)
	pillar_m.roughness = 0.95
	if wc != null:
		pillar_m.albedo_texture = wc
		pillar_m.uv1_scale = Vector3(2, 3, 2)
	_solid(holder, Vector3(20, 0.3, 20), Vector3(OX, -0.15, 0), floor_m)
	_solid(holder, Vector3(20, 0.3, 20), Vector3(OX, 3.95, 0), wall_m)
	_solid(holder, Vector3(20, 4.1, 0.4), Vector3(OX, 1.9, -10), wall_m)
	_solid(holder, Vector3(20, 4.1, 0.4), Vector3(OX, 1.9, 10), wall_m)
	_solid(holder, Vector3(0.4, 4.1, 20), Vector3(OX - 10, 1.9, 0), wall_m)
	_solid(holder, Vector3(0.4, 4.1, 20), Vector3(OX + 10, 1.9, 0), wall_m)
	for pp in [Vector3(OX - 4, 1.8, 4), Vector3(OX + 4, 1.8, 4), Vector3(OX - 4, 1.8, -4), Vector3(OX + 4, 1.8, -4), Vector3(OX, 1.8, 0)]:
		_solid(holder, Vector3(1.3, 3.6, 1.3), pp, pillar_m)
	for lp in [Vector3(OX - 6, 2.9, 5), Vector3(OX + 6, 2.9, -5)]:
		var ol := OmniLight3D.new()
		ol.position = lp
		ol.light_color = Color(1.0, 0.62, 0.35)
		ol.light_energy = 1.5
		ol.omni_range = 9.0
		ol.omni_attenuation = 1.6
		ol.shadow_enabled = true
		holder.add_child(ol)
	var book_m := StandardMaterial3D.new()
	book_m.albedo_color = Color(0.7, 0.5, 0.25)
	book_m.emission_enabled = true
	book_m.emission = Color(1.0, 0.7, 0.3)
	book_m.emission_energy_multiplier = 2.2
	var bspots := [Vector3(OX + 7, 0.9, -7), Vector3(OX - 7, 0.9, 6), Vector3(OX + 7, 0.9, 7)]
	var arr = cur.book_nodes
	for bs in bspots:
		var bh := Node3D.new()
		bh.position = bs
		cur.add_child(bh)
		var bm2 := MeshInstance3D.new()
		var bx := BoxMesh.new()
		bx.size = Vector3(0.28, 0.36, 0.08)
		bm2.mesh = bx
		bm2.material_override = book_m
		bh.add_child(bm2)
		var gl := OmniLight3D.new()
		gl.light_color = Color(1.0, 0.7, 0.35)
		gl.light_energy = 1.4
		gl.omni_range = 3.2
		bh.add_child(gl)
		arr.append(bh)
	# new exit door
	var door := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(2.2, 3.2, 0.25)
	door.mesh = dm
	var em := cur.exit_mat
	em.emission_energy_multiplier = 0.0
	door.material_override = em
	door.position = Vector3(OX, 1.6, -9.6)
	cur.add_child(door)
	var el = cur.exit_light
	el.position = Vector3(OX, 2.2, -8.8)
	el.light_energy = 0.4
	cur.exit_pos = Vector3(OX, 0.0, -9.6)
	cur.books = 0
	cur.books_needed = 3
	cur.exit_open = false
	cur.hp = 100.0
	cur.battery = min(100.0, float(cur.battery) + 50.0)
	cur.torch_on = true
	cur.torch.visible = true
	cur.hit_cd = 0.0
	cur.flee_t = 0.0
	cur.player.position = Vector3(OX, 0.3, 8.5)
	cur.yaw = 0.0
	cur.pitch = 0.0
	cur.vel = Vector3.ZERO
	cur.moth.position = Vector3(OX - 6, 2.2, -6)
	cur.state = "playing"
	cur.end_layer.get_meta("dim").visible = false
	cur._update_obj()
	cur._say("Chapter 2 — The Cellar. Find the last three books.")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
