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
	var wood: Texture2D = null
	var wall: Texture2D = null
	if ResourceLoader.exists("res://assets/tex/wood_c.jpg"):
		wood = load("res://assets/tex/wood_c.jpg")
	if ResourceLoader.exists("res://assets/tex/wall_c.jpg"):
		wall = load("res://assets/tex/wall_c.jpg")
	if c.r > 0.5 and c.g > 0.45 and c.b > 0.35 and wall != null:
		m.albedo_texture = wall
		m.uv1_scale = Vector3(8, 4, 8)
		m.roughness = 0.95
	elif c.r < 0.35 and c.g < 0.3 and wood != null:
		m.albedo_texture = wood
		m.uv1_scale = Vector3(6, 6, 6)
		m.roughness = 0.75
