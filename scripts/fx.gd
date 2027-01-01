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
var moth_done := false
var moth_t := 0.0
var rig: Array = []
var picks: Array = []
var lamps: Array = []
var lit_done := false
var bob_t := 0.0
const OX := 60.0
const OX2 := 120.0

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

func _process(delta: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	var st := ""
	if "state" in cur:
		st = str(cur.state)
	if st == "won" and chapter < 2:
		chapter += 1
		_enter(cur, chapter)
		st = "playing"
	if st == "playing":
		if not prev_playing:
			_play(music)
			_play(heart)
			if not voice_done:
				voice_done = true
				_play(voice)
			prev_playing = true
		if not lit_done:
			lit_done = true
			_lighting(cur)
		if not textured:
			textured = true
			_walk(cur)
			_decorate(cur)
		if not moth_done:
			moth_done = true
			_upgrade_moth(cur)
		_animate_moth(delta)
		_flicker(delta)
		_head_bob(cur, delta)
		_pickups(cur)
		_boost_moth(cur, delta)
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

func _lighting(cur: Node) -> void:
	for c in cur.get_children():
		if c is WorldEnvironment:
			var env: Environment = (c as WorldEnvironment).environment
			env.tonemap_mode = Environment.TONE_MAPPER_ACES
			env.tonemap_exposure = 1.08
			env.ambient_light_energy = 0.18
			env.ambient_light_color = Color(0.16, 0.17, 0.28)
			env.fog_enabled = true
			env.fog_light_color = Color(0.035, 0.03, 0.055)
			env.fog_density = 0.045
			env.glow_enabled = true
			env.glow_intensity = 0.9
			env.glow_bloom = 0.15
			env.glow_strength = 1.1
			env.adjustment_enabled = true
			env.adjustment_contrast = 1.08
			env.adjustment_saturation = 1.05
		elif c is OmniLight3D:
			lamps.append([c, (c as OmniLight3D).light_energy, randf() * 6.28])

func _flicker(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for e in lamps:
		var l = e[0]
		if not is_instance_valid(l):
			continue
		var base: float = e[1]
		var ph: float = e[2]
		var f: float = 0.86 + 0.1 * sin(t * 9.0 + ph) + 0.05 * sin(t * 23.0 + ph * 2.0)
		(l as OmniLight3D).light_energy = base * f

func _head_bob(cur: Node, delta: float) -> void:
	if not ("cam" in cur and "player" in cur):
		return
	var cam = cur.cam
	var pl = cur.player
	if cam == null or pl == null:
		return
	var v: Vector3 = pl.velocity
	if Vector2(v.x, v.z).length() > 0.6:
		bob_t += delta * 9.0
		(cam as Camera3D).position.y = 1.62 + sin(bob_t) * 0.035
	else:
		(cam as Camera3D).position.y = lerpf((cam as Camera3D).position.y, 1.62, clampf(delta * 6.0, 0.0, 1.0))

func _boost_moth(cur: Node, delta: float) -> void:
	if chapter < 1:
		return
	if not ("player" in cur and "moth" in cur):
		return
	var pl = cur.player
	var mo = cur.moth
	if pl == null or mo == null:
		return
	if float(cur.flee_t) > 0.0:
		return
	var target: Vector3 = pl.global_position + Vector3(0, 1.3, 0)
	var to: Vector3 = target - mo.position
	var d: float = to.length()
	if d > 22.0 or d < 0.1:
		return
	var boost: float = 0.4 * float(chapter)
	if float(cur.stamina) < 99.0:
		boost += 1.1
	mo.position += to.normalized() * boost * delta

func _pickups(cur: Node) -> void:
	if picks.is_empty() or not ("player" in cur):
		return
	var pl = cur.player
	if pl == null:
		return
	for i in range(picks.size() - 1, -1, -1):
		var n = picks[i]
		if not is_instance_valid(n):
			picks.remove_at(i)
			continue
		var d: float = (n as Node3D).position.distance_to(pl.global_position)
		if d < 1.4:
			cur.battery = min(100.0, float(cur.battery) + 40.0)
			cur._say("Torch battery recovered.")
			cur.torch_on = true
			cur.torch.visible = true
			(n as Node3D).queue_free()
			picks.remove_at(i)

func _add_battery(cur: Node, pos: Vector3) -> void:
	var h := Node3D.new()
	h.position = pos
	cur.add_child(h)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.07
	cm.bottom_radius = 0.07
	cm.height = 0.24
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.8, 0.9)
	m.emission_enabled = true
	m.emission = Color(0.25, 0.85, 1.0)
	m.emission_energy_multiplier = 2.5
	mi.material_override = m
	h.add_child(mi)
	var gl := OmniLight3D.new()
	gl.light_color = Color(0.3, 0.85, 1.0)
	gl.light_energy = 1.1
	gl.omni_range = 2.8
	h.add_child(gl)
	picks.append(h)

func _animate_moth(delta: float) -> void:
	if rig.is_empty():
		return
	moth_t += delta
	var rf = rig[0]
	var lf = rig[1]
	var rh = rig[2]
	var lh = rig[3]
	var head = rig[4]
	var al = rig[5]
	var ar = rig[6]
	var root = rig[7]
	if not is_instance_valid(rf):
		return
	var t := moth_t
	var flap: float = 0.25 + sin(t * 9.0) * 0.55
	var flap2: float = 0.2 + sin(t * 9.0 - 0.7) * 0.45
	(rf as Node3D).rotation.z = -flap
	(lf as Node3D).rotation.z = flap
	(rh as Node3D).rotation.z = -flap2
	(lh as Node3D).rotation.z = flap2
	(head as Node3D).rotation.y = sin(t * 1.3) * 0.18
	(al as Node3D).rotation.x = sin(t * 2.1) * 0.18
	(ar as Node3D).rotation.x = sin(t * 2.1 + 0.6) * 0.18
	(root as Node3D).position.y = sin(t * 2.4) * 0.06

func _wing_tex(fore: bool) -> ImageTexture:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for py in range(n):
		for px in range(n):
			var x: float = float(px) / float(n)
			var y: float = 1.0 - float(py) / float(n)
			var d := 9.0
			if fore:
				var cx: float = 0.45
				var cy: float = 0.42 + 0.2 * x
				d = sqrt(pow((x - cx) / 0.56, 2.0) + pow((y - cy) / 0.5, 2.0))
			else:
				var cx2: float = 0.42
				var cy2: float = 0.3 - 0.15 * x
				d = sqrt(pow((x - cx2) / 0.46, 2.0) + pow((y - cy2) / 0.46, 2.0))
			if d >= 1.0 or x < 0.03:
				img.set_pixel(px, py, Color(0, 0, 0, 0))
				continue
			var r := 0.88
			var g := 0.82
			var b := 0.68
			var h: float = abs(sin(x * 91.7 + y * 173.3) * 43758.5)
			h = h - floor(h)
			var sp := (h - 0.5) * 0.1
			r += sp
			g += sp
			b += sp
			var ang: float = atan2(y - 0.08, x + 0.05)
			var vein: float = abs(sin(ang * 7.5))
			if vein < 0.14 and x > 0.12:
				r = lerpf(r, 0.33, 0.8)
				g = lerpf(g, 0.25, 0.8)
				b = lerpf(b, 0.18, 0.8)
			if d > 0.78:
				var k: float = (d - 0.78) / 0.22
				r = lerpf(r, 0.24, k * 0.85)
				g = lerpf(g, 0.17, k * 0.85)
				b = lerpf(b, 0.12, k * 0.85)
			if fore:
				var ed: float = sqrt(pow(x - 0.68, 2.0) + pow(y - 0.52, 2.0))
				if ed < 0.13:
					if ed < 0.05:
						r = 0.07
						g = 0.05
						b = 0.06
					else:
						r = 0.95
						g = 0.55
						b = 0.16
			var a: float = clampf((1.0 - d) * 12.0, 0.0, 1.0)
			img.set_pixel(px, py, Color(clampf(r, 0.0, 1.0), clampf(g, 0.0, 1.0), clampf(b, 0.0, 1.0), a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _upgrade_moth(cur: Node) -> void:
	if not ("moth" in cur):
		return
	var mo = cur.moth
	if mo == null:
		return
	for c in mo.get_children():
		c.queue_free()
	if "wing_pivots" in cur:
		cur.wing_pivots.clear()
	var root := Node3D.new()
	root.name = "Rig"
	(mo as Node3D).add_child(root)
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.62, 0.55, 0.44)
	fur.roughness = 0.95
	fur.emission_enabled = true
	fur.emission = Color(0.35, 0.3, 0.22)
	fur.emission_energy_multiplier = 0.4
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.13
	cap.height = 1.0
	body.mesh = cap
	body.material_override = fur
	body.rotation_degrees = Vector3(-90, 0, 0)
	body.position = Vector3(0, 0.1, 0.1)
	root.add_child(body)
	var thorax := MeshInstance3D.new()
	var ts := SphereMesh.new()
	ts.radius = 0.21
	ts.height = 0.42
	thorax.mesh = ts
	thorax.material_override = fur
	thorax.position = Vector3(0, 0.12, -0.22)
	root.add_child(thorax)
	var head_pivot := Node3D.new()
	head_pivot.position = Vector3(0, 0.15, -0.45)
	root.add_child(head_pivot)
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.14
	hs.height = 0.28
	head.mesh = hs
	head.material_override = fur
	(head_pivot as Node3D).add_child(head)
	var eye_m := StandardMaterial3D.new()
	eye_m.albedo_color = Color(1.0, 0.62, 0.2)
	eye_m.emission_enabled = true
	eye_m.emission = Color(1.0, 0.58, 0.16)
	eye_m.emission_energy_multiplier = 5.0
	for s in [-1, 1]:
		var eye := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.05
		es.height = 0.1
		eye.mesh = es
		eye.material_override = eye_m
		eye.position = Vector3(s * 0.085, 0.03, -0.1)
		head_pivot.add_child(eye)
	var ant_m := StandardMaterial3D.new()
	ant_m.albedo_color = Color(0.3, 0.24, 0.18)
	ant_m.roughness = 0.9
	var ant_nodes: Array = []
	for s in [-1, 1]:
		var ap := Node3D.new()
		ap.position = Vector3(s * 0.06, 0.12, -0.08)
		ap.rotation_degrees = Vector3(-35, 0, s * 22)
		head_pivot.add_child(ap)
		var a := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.006
		cyl.bottom_radius = 0.02
		cyl.height = 0.42
		a.mesh = cyl
		a.material_override = ant_m
		a.position = Vector3(0, 0.21, 0)
		ap.add_child(a)
		ant_nodes.append(ap)
	for i in range(3):
		for s in [-1, 1]:
			var leg := MeshInstance3D.new()
			var lc := CylinderMesh.new()
			lc.top_radius = 0.012
			lc.bottom_radius = 0.008
			lc.height = 0.36
			leg.mesh = lc
			leg.material_override = ant_m
			leg.position = Vector3(s * 0.12, -0.02, -0.34 + i * 0.16)
			leg.rotation_degrees = Vector3(0, 0, s * 55)
			root.add_child(leg)
	var wing_fore := _wing_tex(true)
	var wing_hind := _wing_tex(false)
	var wm_f := StandardMaterial3D.new()
	wm_f.albedo_texture = wing_fore
	wm_f.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	wm_f.alpha_scissor_threshold = 0.5
	wm_f.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm_f.roughness = 0.85
	wm_f.emission_enabled = true
	wm_f.emission = Color(0.5, 0.44, 0.34)
	wm_f.emission_energy_multiplier = 0.25
	var wm_h := StandardMaterial3D.new()
	wm_h.albedo_texture = wing_hind
	wm_h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	wm_h.alpha_scissor_threshold = 0.5
	wm_h.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm_h.roughness = 0.85
	wm_h.emission_enabled = true
	wm_h.emission = Color(0.45, 0.38, 0.3)
	wm_h.emission_energy_multiplier = 0.25
	var pivots: Array = []
	for s in [-1, 1]:
		var pf := Node3D.new()
		pf.position = Vector3(s * 0.1, 0.18, -0.22)
		if s < 0:
			pf.scale.x = -1.0
		root.add_child(pf)
		var wf := MeshInstance3D.new()
		var fm := PlaneMesh.new()
		fm.size = Vector2(1.15, 0.9)
		wf.mesh = fm
		wf.material_override = wm_f
		wf.rotation_degrees = Vector3(-90, 0, 0)
		wf.position = Vector3(s * 0.55, 0.02, -0.15)
		pf.add_child(wf)
		pivots.append(pf)
		var ph := Node3D.new()
		ph.position = Vector3(s * 0.1, 0.14, 0.04)
		if s < 0:
			ph.scale.x = -1.0
		root.add_child(ph)
		var wh := MeshInstance3D.new()
		var hm := PlaneMesh.new()
		hm.size = Vector2(0.95, 0.85)
		wh.mesh = hm
		wh.material_override = wm_h
		wh.rotation_degrees = Vector3(-90, 0, 0)
		wh.position = Vector3(s * 0.45, -0.02, 0.28)
		ph.add_child(wh)
		pivots.append(ph)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.75, 0.65, 1.0)
	glow.light_energy = 0.9
	glow.omni_range = 6.5
	(root as Node3D).add_child(glow)
	if "glow_light" in cur:
		cur.glow_light = glow
	rig = [pivots[1], pivots[0], pivots[3], pivots[2], head_pivot, ant_nodes[0], ant_nodes[1], root]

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

func _pedestal(cur: Node, pos: Vector3) -> void:
	var p := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.22
	cm.bottom_radius = 0.28
	cm.height = 0.72
	p.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.25, 0.2, 0.16)
	m.roughness = 0.8
	p.material_override = m
	p.position = Vector3(pos.x, 0.36, pos.z)
	cur.add_child(p)

func _decorate(cur: Node) -> void:
	if cur.has_meta("decor_done"):
		return
	cur.set_meta("decor_done", true)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.24, 0.15, 0.09)
	_tex_material(wood)
	var spots := []
	for z in [-9.0, -3.0, 3.0, 9.0]:
		spots.append([Vector3(-13.0, 1.3, z), Vector3(0.5, 2.5, 3.2)])
		spots.append([Vector3(13.0, 1.3, z), Vector3(0.5, 2.5, 3.2)])
	for x in [-6.0, 0.0, 6.0]:
		spots.append([Vector3(x, 1.3, 13.0), Vector3(3.2, 2.5, 0.5)])
		spots.append([Vector3(x, 1.3, -13.0), Vector3(3.2, 2.5, 0.5)])
	_make_shelves(cur, spots, wood)
	for bn in cur.book_nodes:
		if bn is Node3D:
			_pedestal(cur, (bn as Node3D).position)
	_add_battery(cur, Vector3(-11, 1.05, 0))
	_add_battery(cur, Vector3(11, 1.05, -1.5))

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
					b.position.z = -1.4 + i * 0.21
					b.position.x = (size.x * 0.5 + 0.02) * (1.0 if sp[0].x < 0 else -1.0)
				else:
					b.position.x = -1.4 + i * 0.21
					b.position.z = (size.z * 0.5 + 0.02) * (1.0 if sp[0].z > 0 else -1.0)
				var col := Color.from_hsv(rng.randf_range(0.03, 0.12), rng.randf_range(0.3, 0.5), rng.randf_range(0.25, 0.45))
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

func _texbib_material(col: Color, uv: Vector3, tex: String, nrm: String, rough: float, nscale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	var t := _ld("res://assets/tex/" + tex)
	var nn := _ld("res://assets/tex/" + nrm)
	if t != null:
		m.albedo_texture = t
		m.uv1_scale = uv
	if nn != null:
		m.normal_enabled = true
		m.normal_texture = nn
		m.normal_scale = nscale
	return m

func _add_book(mc: Node, pos: Vector3, book_m: Material) -> void:
	var bh := Node3D.new()
	bh.position = pos
	mc.add_child(bh)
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
	var arr = mc.book_nodes
	arr.append(bh)
	_pedestal(mc, pos)

func _book_mat() -> StandardMaterial3D:
	var book_m := StandardMaterial3D.new()
	book_m.albedo_color = Color(0.7, 0.5, 0.25)
	book_m.emission_enabled = true
	book_m.emission = Color(1.0, 0.7, 0.3)
	book_m.emission_energy_multiplier = 2.2
	return book_m

func _enter(cur: Node, idx: int) -> void:
	var ox: float = OX if idx == 1 else OX2
	var holder := Node3D.new()
	holder.name = "Chapter%d" % (idx + 1)
	cur.add_child(holder)
	if idx == 1:
		_build_cellar(holder, ox, cur)
	else:
		_build_attic(holder, ox, cur)
	var door := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(2.2, 3.2, 0.25)
	door.mesh = dm
	var em = cur.exit_mat
	em.emission_energy_multiplier = 0.0
	door.material_override = em
	door.position = Vector3(ox, 1.6, -9.4 if idx == 1 else -6.4)
	cur.add_child(door)
	var el = cur.exit_light
	el.position = Vector3(ox, 2.2, -8.6 if idx == 1 else -5.6)
	el.light_energy = 0.4
	cur.exit_pos = Vector3(ox, 0.0, -9.4 if idx == 1 else -6.4)
	cur.books = 0
	cur.books_needed = 3
	cur.exit_open = false
	cur.hp = 100.0
	cur.battery = min(100.0, float(cur.battery) + 50.0)
	cur.torch_on = true
	cur.torch.visible = true
	cur.hit_cd = 0.0
	cur.flee_t = 0.0
	cur.player.position = Vector3(ox, 0.3, 8.5 if idx == 1 else 5.5)
	cur.yaw = 0.0
	cur.pitch = 0.0
	cur.vel = Vector3.ZERO
	cur.moth.position = Vector3(ox - 6, 2.2, -6)
	cur.state = "playing"
	cur.end_layer.get_meta("dim").visible = false
	cur._update_obj()
	if idx == 1:
		cur._say("Chapter 2 — The Cellar. Find the last three books.")
	else:
		cur._say("Chapter 3 — The Attic. She is faster up here.")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_cellar(holder: Node, ox: float, mc: Node) -> void:
	var floor_m := _texbib_material(Color(0.6, 0.6, 0.62), Vector3(6, 6, 6), "tile_c.jpg", "tile_n.jpg", 0.6, 1.2)
	var wall_m := _texbib_material(Color(0.55, 0.53, 0.5), Vector3(6, 3, 6), "wall_c.jpg", "wall_n.jpg", 0.98, 1.6)
	var pillar_m := _texbib_material(Color(0.5, 0.48, 0.45), Vector3(2, 3, 2), "wall_c.jpg", "wall_n.jpg", 0.95, 1.4)
	_solid(holder, Vector3(20, 0.3, 20), Vector3(ox, -0.15, 0), floor_m)
	_solid(holder, Vector3(20, 0.3, 20), Vector3(ox, 3.95, 0), wall_m)
	_solid(holder, Vector3(20, 4.1, 0.4), Vector3(ox, 1.9, -10), wall_m)
	_solid(holder, Vector3(20, 4.1, 0.4), Vector3(ox, 1.9, 10), wall_m)
	_solid(holder, Vector3(0.4, 4.1, 20), Vector3(ox - 10, 1.9, 0), wall_m)
	_solid(holder, Vector3(0.4, 4.1, 20), Vector3(ox + 10, 1.9, 0), wall_m)
	for px in [-4.0, 4.0]:
		for pz in [-4.0, 0.0, 4.0]:
			if pz == 0.0 and px != -4.0:
				continue
			_solid(holder, Vector3(1.3, 3.6, 1.3), Vector3(ox + px, 1.8, pz), pillar_m)
	for lp in [Vector3(ox - 5.5, 2.9, 5.5), Vector3(ox + 5.5, 2.9, -5.5)]:
		var ol := OmniLight3D.new()
		ol.position = lp
		ol.light_color = Color(1.0, 0.62, 0.35)
		ol.light_energy = 1.5
		ol.omni_range = 9.0
		ol.omni_attenuation = 1.6
		ol.shadow_enabled = true
		holder.add_child(ol)
		lamps.append([ol, 1.5, randf() * 6.28])
	var book_m := _book_mat()
	for bs in [Vector3(ox - 7, 0.9, -7), Vector3(ox, 0.9, 0), Vector3(ox + 7, 0.9, 7)]:
		_add_book(mc, bs, book_m)
	_add_battery(mc, Vector3(ox + 5.5, 1.05, 0))

func _build_attic(holder: Node, ox: float, mc: Node) -> void:
	var floor_m := _texbib_material(Color(0.55, 0.42, 0.3), Vector3(6, 6, 6), "wood_c.jpg", "wood_n.jpg", 0.75, 1.1)
	var wall_m := _texbib_material(Color(0.62, 0.44, 0.28), Vector3(6, 3, 6), "wood_c.jpg", "wood_n.jpg", 0.9, 1.3)
	var beam_m := _texbib_material(Color(0.35, 0.24, 0.15), Vector3(2, 2, 2), "wood_c.jpg", "wood_n.jpg", 0.85, 1.0)
	_solid(holder, Vector3(18, 0.3, 14), Vector3(ox, -0.15, 0), floor_m)
	_solid(holder, Vector3(18, 0.3, 14), Vector3(ox, 3.55, 0), wall_m)
	_solid(holder, Vector3(18, 3.7, 0.4), Vector3(ox, 1.7, -7), wall_m)
	_solid(holder, Vector3(18, 3.7, 0.4), Vector3(ox, 1.7, 7), wall_m)
	_solid(holder, Vector3(0.4, 3.7, 14), Vector3(ox - 9, 1.7, 0), wall_m)
	_solid(holder, Vector3(0.4, 3.7, 14), Vector3(ox + 9, 1.7, 0), wall_m)
	for i in range(5):
		_solid(holder, Vector3(0.35, 0.35, 14), Vector3(ox - 7 + i * 3.5, 3.3, 0), beam_m)
	for px in [-5.0, 5.0]:
		for pz in [-2.5, 2.5]:
			_solid(holder, Vector3(0.4, 3.2, 0.4), Vector3(ox + px, 1.6, pz), beam_m)
	for lp in [Vector3(ox - 4.5, 2.7, 0), Vector3(ox + 4.5, 2.7, 0)]:
		var ol := OmniLight3D.new()
		ol.position = lp
		ol.light_color = Color(1.0, 0.7, 0.42)
		ol.light_energy = 1.3
		ol.omni_range = 8.0
		ol.omni_attenuation = 1.5
		ol.shadow_enabled = true
		holder.add_child(ol)
		lamps.append([ol, 1.3, randf() * 6.28])
	var book_m := _book_mat()
	for bs in [Vector3(ox - 6, 0.9, -4.5), Vector3(ox, 0.9, 1.5), Vector3(ox + 6, 0.9, -4.5)]:
		_add_book(mc, bs, book_m)
	_add_battery(mc, Vector3(ox - 6, 1.05, 4.5))
