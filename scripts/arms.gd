extends Node

var done := false
var inst: Node3D
var base_pos := Vector3.ZERO
var bob_t := 0.0
var last_hp := 100.0
var flinch := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	if not ("state" in cur and "cam" in cur):
		return
	if str(cur.state) != "playing":
		return
	if not done:
		done = true
		_spawn(cur)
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
