extends Node

var done := false
var props_done := false
var moth_done := false
var inst: Node3D
var base_pos := Vector3.ZERO
var bob_t := 0.0
var last_hp := 100.0
var flinch := 0.0
var chase: AudioStreamPlayer
var vk: AudioStreamPlayer
var ve: AudioStreamPlayer
var key_prev := false
var end_played := false
var wolf: Node3D
var last_ch := -1
var ox := 0.0
var wolf_cd := 0.0
var wolf_t := 0.0
var mskel: Skeleton3D
var mobj: Node3D
var mbase := {}
var mb := {}
var mt := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	chase = _mk("res://assets/aud/extra_ch.mp3", -16.0, true)
	vk = _mk("res://assets/aud/voice_k.mp3", -3.0, false)
	ve = _mk("res://assets/aud/voice_e.mp3", -3.0, false)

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

func _process(delta: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	if not ("state" in cur and "cam" in cur):
		return
	var st := str(cur.state)
	if st == "won" and not end_played:
		end_played = true
		if ve.stream != null:
			ve.play()
	if st != "playing":
		return
	if not done:
		done = true
		_spawn(cur)
	if not props_done:
		props_done = true
		_spawn_props(cur)
	if not moth_done:
		moth_done = true
		_upgrade_moth(cur)
	_anim_moth(cur, delta)
	if "mstate" in cur:
		if str(cur.mstate) == "chase":
			if chase.stream != null and not chase.playing:
				chase.volume_db = -14.0
				chase.play()
		elif chase.playing:
			chase.stop()
	if "has_key" in cur:
		var hk: bool = bool(cur.has_key)
		if hk and not key_prev:
			if vk.stream != null:
				vk.play()
		key_prev = hk
	_wolf(cur, delta)
	if inst == null or not is_instance_valid(inst):
		return
	var cam = cur.cam
	if cam == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var bob := 0.0
	if "player" in cur and cur.player != null:
		var v: Vector3 = cur.player.velocity
		if Vector2(v.x, v.z).length() > 0.6:
			bob_t += delta * 9.0
			bob = sin(bob_t) * 0.012
	if "hp" in cur:
		var hpv: float = float(cur.hp)
		if hpv < last_hp - 0.5:
			flinch = 1.0
		last_hp = hpv
	if flinch > 0.0:
		flinch = max(0.0, flinch - delta * 2.6)
	var sway := Vector3(sin(t * 1.2) * 0.008, bob + sin(t * 1.7) * 0.005, 0.0)
	var kick := Vector3(0.0, 0.06 * flinch, 0.05 * flinch)
	(inst as Node3D).position = base_pos + sway + kick
	(inst as Node3D).rotation.z = sin(t * 1.1) * 0.01 + flinch * 0.1

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var s := _find_skel(c)
		if s != null:
			return s
	return null

func _upgrade_moth(cur: Node) -> void:
	if not ("moth" in cur):
		return
	var mo = cur.moth
	if mo == null:
		return
	var p := "res://assets/moth/moth_rigged.glb"
	if not ResourceLoader.exists(p):
		return
	var ps = load(p)
	if ps == null:
		return
	var n = ps.instantiate()
	if not (n is Node3D):
		return
	for c in mo.get_children():
		if c is Node3D:
			(c as Node3D).visible = false
	(mo as Node3D).add_child(n)
	mobj = n as Node3D
	var box := _aabb(mobj, Transform3D.IDENTITY)
	var md: float = max(box.size.x, max(box.size.y, box.size.z))
	if md < 0.0001:
		md = 1.0
	var s: float = 1.75 / md
	mobj.scale = Vector3(s, s, s)
	var c: Vector3 = box.get_center() * s
	mobj.position = Vector3(-c.x, -box.position.y * s, -c.z)
	mskel = _find_skel(mobj)
	if mskel == null:
		return
	for i in range(mskel.get_bone_count()):
		mbase[i] = mskel.get_bone_pose_rotation(i)
	for bn in ["LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "Spine", "Chest", "Head"]:
		var bi: int = mskel.find_bone(bn)
		if bi >= 0:
			mb[bn] = bi
	_pose_moth(0.0, false)

func _bq(bone: String, axis: Vector3, ang: float) -> void:
	if not mb.has(bone):
		return
	var bi: int = int(mb[bone])
	var base: Quaternion = mbase[bi]
	mskel.set_bone_pose_rotation(bi, base * Quaternion(axis, ang))

func _pose_moth(t: float, chase_on: bool) -> void:
	if mskel == null:
		return
	_bq("LeftUpperArm", Vector3(0, 0, 1), -1.05)
	_bq("RightUpperArm", Vector3(0, 0, 1), 1.05)
	_bq("LeftLowerArm", Vector3(0, 1, 0), 0.35)
	_bq("RightLowerArm", Vector3(0, 1, 0), -0.35)
	var sw: float = 0.28 if chase_on else 0.08
	var sp: float = 7.5 if chase_on else 2.2
	var a: float = sin(t * sp) * sw
	_bq("LeftUpLeg", Vector3(1, 0, 0), a)
	_bq("RightUpLeg", Vector3(1, 0, 0), -a)
	_bq("LeftLeg", Vector3(1, 0, 0), -abs(a) * 0.5)
	_bq("RightLeg", Vector3(1, 0, 0), -abs(a) * 0.5)
	_bq("Spine", Vector3(0, 1, 0), sin(t * sp * 0.5) * sw * 0.5)
	_bq("Head", Vector3(1, 0, 0), sin(t * 1.4) * 0.08)

func _anim_moth(cur: Node, delta: float) -> void:
	if mskel == null or mobj == null:
		return
	mt += delta
	var chasing: bool = ("mstate" in cur) and str(cur.mstate) == "chase"
	_pose_moth(mt, chasing)

func _wolf(cur: Node, delta: float) -> void:
	if not ("chapter" in cur):
		return
	var ch: int = int(cur.chapter)
	if ch != last_ch:
		last_ch = ch
		ox = cur.player.position.x
		if wolf != null and ch != 1:
			wolf.visible = false
	if ch != 1:
		return
	if wolf == null:
		var p := "res://assets/wolf/werewolf.glb"
		if not ResourceLoader.exists(p):
			return
		var ps = load(p)
		if ps == null:
			return
		var n = ps.instantiate()
		if not (n is Node3D):
			return
		cur.add_child(n)
		wolf = n as Node3D
		var box := _aabb(wolf, Transform3D.IDENTITY)
		var md: float = max(box.size.x, max(box.size.y, box.size.z))
		if md < 0.0001:
			md = 1.0
		var s: float = 2.1 / md
		wolf.scale = Vector3(s, s, s)
		wolf.position = Vector3(ox - 7.0, 0.0, -7.0)
	if not wolf.visible:
		return
	wolf_t += delta
	var ppos: Vector3 = cur.player.global_position
	var wp: Vector3 = wolf.position
	var to := Vector3(ppos.x - wp.x, 0.0, ppos.z - wp.z)
	var dist: float = to.length()
	var hiding: bool = bool(cur.hiding)
	var scared: bool = bool(cur.power) and bool(cur.torch_on)
	if wolf_cd > 0.0:
		wolf_cd -= delta
	if hiding:
		wolf.position.y = sin(wolf_t * 2.2) * 0.02
	elif scared and dist < 10.0:
		wolf.position -= to.normalized() * 3.0 * delta
	elif dist > 1.7:
		var spd: float = 3.4 if dist < 14.0 else 2.2
		wolf.position += to.normalized() * spd * delta
		wolf.position.y = abs(sin(wolf_t * 6.5)) * 0.1
		wolf.look_at(Vector3(ppos.x, wp.y + 1.0, ppos.z), Vector3.UP)
		if dist < 2.1 and wolf_cd <= 0.0 and not scared and not hiding:
			wolf_cd = 2.6
			cur.call("_damage", 35.0, wp)

func _spawn_props(cur: Node) -> void:
	var defs := [
		["table", Vector3(3.6, 0.0, 6.5), 1.7],
		["chair", Vector3(2.2, 0.0, 6.4), 1.0],
		["chair", Vector3(5.0, 0.0, 6.6), 1.0],
		["rugSquare", Vector3(3.6, 0.02, 6.5), 2.8],
		["loungeSofa", Vector3(-3.0, 0.0, 1.0), 2.2],
		["lampRoundFloor", Vector3(-11.5, 0.0, 11.5), 1.7],
		["lampRoundFloor", Vector3(11.5, 0.0, -11.0), 1.7],
		["pottedPlant", Vector3(-12.5, 0.0, 1.0), 1.2],
		["pottedPlant", Vector3(12.4, 0.0, 12.4), 1.2],
		["coatRackStanding", Vector3(1.6, 0.0, 12.6), 1.8],
		["bookcaseClosedWide", Vector3(-3.5, 0.0, 12.6), 1.9],
		["sideTable", Vector3(9.0, 0.0, 9.5), 0.9],
		["tableRound", Vector3(-9.5, 0.0, -2.5), 1.3],
		["chairRounded", Vector3(-8.2, 0.0, -2.5), 0.95],
		["stoolBar", Vector3(4.2, 0.0, 6.5), 0.8]
	]
	for d in defs:
		var p: String = "res://Models/Kenney/models/" + str(d[0]) + ".glb"
		if not ResourceLoader.exists(p):
			continue
		var ps = load(p)
		if ps == null:
			continue
		var n = ps.instantiate()
		if not (n is Node3D):
			continue
		cur.add_child(n)
		var box := _aabb(n, Transform3D.IDENTITY)
		var md: float = max(box.size.x, max(box.size.y, box.size.z))
		if md < 0.0001:
			md = 1.0
		var s: float = float(d[2]) / md
		(n as Node3D).scale = Vector3(s, s, s)
		var c: Vector3 = box.get_center() * s
		var pos: Vector3 = d[1]
		(n as Node3D).position = Vector3(pos.x - c.x, pos.y - box.position.y * s, pos.z - c.z)

func _aabb(n: Node, xf: Transform3D) -> AABB:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	var out := AABB()
	var has := false
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			out = t * mi.get_aabb()
			has = true
	for c in n.get_children():
		var sub := _aabb(c, t)
		if sub.size != Vector3.ZERO:
			if has:
				out = out.merge(sub)
			else:
				out = sub
				has = true
	return out

func _spawn(cur: Node) -> void:
	var path := "res://assets/arms/fps_arms.glb"
	if not ResourceLoader.exists(path):
		return
	var ps = load(path)
	if ps == null:
		return
	var node = ps.instantiate()
	if not (node is Node3D):
		return
	var cam = cur.cam
	(cam as Node3D).add_child(node)
	inst = node as Node3D
	var box := _aabb(inst, Transform3D.IDENTITY)
	var md: float = max(box.size.x, max(box.size.y, box.size.z))
	if md < 0.0001:
		md = 1.0
	var s: float = 0.58 / md
	inst.scale = Vector3(s, s, s)
	inst.rotation_degrees = Vector3(0, 180, 0)
	var ctr: Vector3 = box.get_center() * s
	var target := Vector3(0.02, -0.26, -0.42)
	inst.position = target - Vector3(-ctr.x, ctr.y, -ctr.z)
	base_pos = inst.position
