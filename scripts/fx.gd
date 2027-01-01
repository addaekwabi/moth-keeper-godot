extends Node

var music: AudioStreamPlayer
var heart: AudioStreamPlayer
var sfx: AudioStreamPlayer
var voice: AudioStreamPlayer
var prev_playing := false
var textured := false
var last_hp := 100.0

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
	if st == "playing":
		if not prev_playing:
			_play(music)
			_play(heart)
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
		if prev_playing:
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
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.05, 0.04, 0.05)
	dark.roughness = 0.95
	var spots := [
		[Vector3(-12.9, 1.25, -7.0), Vector3(0.5, 2.5, 3.0)],
		[Vector3(-12.9, 1.25, 3.0), Vector3(0.5, 2.5, 3.0)],
		[Vector3(-12.9, 1.25, 10.2), Vector3(0.5, 2.5, 3.0)],
		[Vector3(12.9, 1.25, -8.0), Vector3(0.5, 2.5, 3.0)],
		[Vector3(12.9, 1.25, 6.5), Vector3(0.5, 2.5, 3.0)],
		[Vector3(-4.0, 1.25, 13.2), Vector3(3.0, 2.5, 0.5)],
		[Vector3(6.0, 1.25, 13.2), Vector3(3.0, 2.5, 0.5)],
		[Vector3(0.0, 1.25, -13.2), Vector3(3.0, 2.5, 0.5)]
	]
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
			var count := 14
			for i in range(count):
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
