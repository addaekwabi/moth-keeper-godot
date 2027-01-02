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
var wolf: Node3D
var wskel: Skeleton3D
var wbase := {}
var wb := {}
var wanim: AnimationPlayer
var last_ch := -1
var ox := 0.0
var wolf_cd := 0.0
var wolf_t := 0.0
var wolf_lunge := 0.0
var wolf_circle := 1.0
var mskel: Skeleton3D
var mobj: Node3D
var moth_static: MeshInstance3D
var moth_bill_on := false
var clean_rig := false
var moth_bill: MeshInstance3D
var moth_bill_base_y := 0.0
var moth_mscale := 1.0
var moth_meshes := {}
var moth_pose_cur := ""
var mbase := {}
var mb := {}
var manim: AnimationPlayer
var mt := 0.0
var moth_hit := 0.0
var moth_prev_cd := 0.0
var scene_ref: Node
var glow: OmniLight3D
var moth_arm_l := Quaternion.IDENTITY
var moth_arm_r := Quaternion.IDENTITY
var moth_arm_l_atk := Quaternion.IDENTITY
var moth_arm_r_atk := Quaternion.IDENTITY
var moth_fore_l := Quaternion.IDENTITY
var moth_fore_r := Quaternion.IDENTITY

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	chase = _mk("res://assets/aud/extra_ch.mp3", -16.0, true)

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

func _reset_for(scene: Node) -> void:
	scene_ref = scene
	done = false
	props_done = false
	moth_done = false
	inst = null
	last_hp = 100.0
	flinch = 0.0
	wolf = null
	wskel = null
	wbase = {}
	wb = {}
	wanim = null
	last_ch = -1
	wolf_cd = 0.0
	wolf_t = 0.0
	wolf_lunge = 0.0
	mskel = null
	mobj = null
	mbase = {}
	mb = {}
	manim = null
	mt = 0.0
	moth_hit = 0.0
	moth_prev_cd = 0.0
	glow = null

func _process(delta: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	if cur != scene_ref:
		_reset_for(cur)
	if not ("state" in cur and "cam" in cur):
		return
	var st := str(cur.state)
	if st != "playing" and st != "intro":
		if chase.playing:
			chase.stop()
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
	if st == "playing":
		_anim_moth(cur, delta)
		if "mstate" in cur:
			if str(cur.mstate) == "chase" or str(cur.mstate) == "lunge":
				if chase.stream != null and not chase.playing:
					chase.volume_db = -14.0
					chase.play()
			elif chase.playing:
				chase.stop()
		_wolf(cur, delta)
	else:
		if chase.playing:
			chase.stop()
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

func _hide_shadows(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_hide_shadows(c)

func _setup_skel(sk: Skeleton3D, names: Array, base: Dictionary, bm: Dictionary) -> void:
	base.clear()
	bm.clear()
	for i in range(sk.get_bone_count()):
		base[i] = sk.get_bone_pose_rotation(i)
	for bn in names:
		var bi: int = sk.find_bone(str(bn))
		if bi >= 0:
			bm[bn] = bi

func _arm_side(sk: Skeleton3D, bone: String) -> float:
	var bi: int = sk.find_bone(bone)
	if bi < 0:
		return 1.0
	for k in range(sk.get_bone_count()):
		if sk.get_bone_parent(k) == bi:
			var d: Vector3 = sk.get_bone_global_rest(k).origin - sk.get_bone_global_rest(bi).origin
			return 1.0 if d.x >= 0.0 else -1.0
	return 1.0

func _aim_quat(sk: Skeleton3D, bone: String, dir_target: Vector3) -> Quaternion:
	var bi: int = sk.find_bone(bone)
	if bi < 0:
		return Quaternion.IDENTITY
	var ci: int = -1
	for k in range(sk.get_bone_count()):
		if sk.get_bone_parent(k) == bi:
			ci = k
			break
	if ci < 0:
		return Quaternion.IDENTITY
	var gb: Transform3D = sk.get_bone_global_rest(bi)
	var gc: Transform3D = sk.get_bone_global_rest(ci)
	var cur: Vector3 = gc.origin - gb.origin
	if cur.length() < 0.0001:
		return Quaternion.IDENTITY
	cur = cur.normalized()
	var tgt: Vector3 = dir_target.normalized()
	var ax: Vector3 = cur.cross(tgt)
	var qw := Quaternion.IDENTITY
	if ax.length() > 0.00001:
		qw = Quaternion(ax.normalized(), cur.angle_to(tgt))
	var qp := Quaternion.IDENTITY
	var pi: int = sk.get_bone_parent(bi)
	if pi >= 0:
		qp = sk.get_bone_global_rest(pi).basis.orthonormalized().get_rotation_quaternion()
	var qb0: Quaternion = sk.get_bone_rest(bi).basis.get_rotation_quaternion()
	return qp.inverse() * qw * qp * qb0

func _add_eyes() -> void:
	if mobj == null:
		return
	for sx in [-0.037, 0.037]:
		var em := SphereMesh.new()
		em.radius = 0.014
		em.height = 0.028
		em.radial_segments = 10
		em.rings = 5
		var eye := MeshInstance3D.new()
		eye.mesh = em
		var mm := StandardMaterial3D.new()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.albedo_color = Color(1.0, 0.62, 0.14)
		mm.emission_enabled = true
		mm.emission = Color(1.0, 0.55, 0.1)
		mm.emission_energy_multiplier = 2.2
		eye.material_override = mm
		eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mobj.add_child(eye)
		eye.position = Vector3(float(sx), 0.878, 0.150)

func _qo(pose: Dictionary, base: Dictionary, bm: Dictionary, bone: String, axis: Vector3, ang: float) -> void:
	if not bm.has(bone):
		return
	var bi: int = int(bm[bone])
	var b0: Quaternion = base[bi]
	pose[bone] = b0 * Quaternion(axis, ang)

# ---- moth clips (bone names verified against moth_rigged.glb: 65 joints) ----
func _moth_pose(t: float, mode: int, atk: float) -> Dictionary:
	# Small rotation-only motions on a few safe bones; the rest stays in the model's rest pose.
	var pose := {}
	var spd: float = 1.2
	var sw: float = 0.03
	if mode == 1:
		spd = 2.2
		sw = 0.05
	elif mode == 2:
		spd = 3.4
		sw = 0.07
	var ph: float = t * spd
	var sway: float = sin(ph) * sw
	_qo(pose, mbase, mb, "Spine", Vector3(0, 1, 0), sway)
	_qo(pose, mbase, mb, "Chest", Vector3(1, 0, 0), sin(ph * 2.0) * 0.025)
	_qo(pose, mbase, mb, "Neck", Vector3(0, 1, 0), sin(t * 0.7) * 0.03)
	_qo(pose, mbase, mb, "Head", Vector3(1, 0, 0), sin(t * 1.1) * 0.035)
	_qo(pose, mbase, mb, "Hips", Vector3(0, 0, 1), sway * 0.4)
	_qo(pose, mbase, mb, "LAntenna1", Vector3(1, 0, 0), sin(t * 1.8) * 0.05 + sin(t * 0.8) * 0.03)
	_qo(pose, mbase, mb, "RAntenna1", Vector3(1, 0, 0), sin(t * 1.8 + 0.7) * 0.05 + sin(t * 0.8 + 0.5) * 0.03)
	_qo(pose, mbase, mb, "LAntenna2", Vector3(1, 0, 0), sin(t * 2.1 + 0.4) * 0.04)
	_qo(pose, mbase, mb, "RAntenna2", Vector3(1, 0, 0), sin(t * 2.1 + 1.0) * 0.04)
	if atk > 0.001:
		var k: float = clampf(atk, 0.0, 1.0)
		_qo(pose, mbase, mb, "Spine", Vector3(1, 0, 0), 0.14 * k)
		_qo(pose, mbase, mb, "Head", Vector3(1, 0, 0), 0.1 * k)
	return pose

func _moth_attack_pose(t: float) -> Dictionary:
	var k: float = sin(clampf(t / 0.9, 0.0, 1.0) * PI)
	return _moth_pose(t, 2, k)

# ---- wolf clips (bone names verified against werewolf.glb: 57 joints, no tail bone) ----
func _wolf_pose(t: float, mode: int, lunge: float) -> Dictionary:
	var pose := {}
	var spd := 2.5
	var sw := 0.08
	if mode == 1:
		spd = 5.5
		sw = 0.25
	elif mode == 2:
		spd = 10.0
		sw = 0.55
	var ph: float = t * spd
	var a: float = sin(ph) * sw
	var k: float = lunge
	_qo(pose, wbase, wb, "LeftUpperLeg", Vector3(1, 0, 0), a - 0.5 * k)
	_qo(pose, wbase, wb, "RightUpperLeg", Vector3(1, 0, 0), -a - 0.5 * k)
	_qo(pose, wbase, wb, "LeftLowerLeg", Vector3(1, 0, 0), -abs(a) * 0.7 + 0.6 * k)
	_qo(pose, wbase, wb, "RightLowerLeg", Vector3(1, 0, 0), -abs(a) * 0.7 + 0.6 * k)
	_qo(pose, wbase, wb, "LeftUpperArm", Vector3(1, 0, 0), -a * 0.8 + 0.8 * k)
	_qo(pose, wbase, wb, "RightUpperArm", Vector3(1, 0, 0), a * 0.8 + 0.8 * k)
	_qo(pose, wbase, wb, "LeftLowerArm", Vector3(1, 0, 0), 0.35 * k)
	_qo(pose, wbase, wb, "RightLowerArm", Vector3(1, 0, 0), 0.35 * k)
	_qo(pose, wbase, wb, "Spine", Vector3(1, 0, 0), sin(ph) * 0.08 * mode + 0.25 * k)
	_qo(pose, wbase, wb, "Chest", Vector3(1, 0, 0), -sin(ph + 1.0) * 0.06 * mode + 0.2 * k)
	_qo(pose, wbase, wb, "Neck", Vector3(1, 0, 0), -0.1 * k + sin(ph) * 0.05)
	_qo(pose, wbase, wb, "Head", Vector3(1, 0, 0), 0.15 * k + sin(t * 1.8) * 0.05)
	_qo(pose, wbase, wb, "Hips", Vector3(0, 1, 0), sin(ph) * 0.05)
	return pose

func _wolf_bite_pose(t: float) -> Dictionary:
	var k: float = sin(clampf(t / 0.7, 0.0, 1.0) * PI)
	return _wolf_pose(t, 2, k)

func _make_clip(sk: Skeleton3D, root: Node3D, base: Dictionary, bm: Dictionary, pose_fn: Callable, length: float, keys: int, loop: bool) -> Animation:
	var anim := Animation.new()
	anim.length = length
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var tracks := {}
	var rel := String(root.get_path_to(sk))
	for ki in range(keys + 1):
		var t: float = length * float(ki) / float(max(1, keys))
		var pose: Dictionary = pose_fn.call(t)
		for bone in pose.keys():
			if not tracks.has(bone):
				var tr := anim.add_track(Animation.TYPE_ROTATION_3D)
				anim.track_set_path(tr, NodePath(rel + ":" + str(bone)))
				anim.track_set_interpolation_type(tr, Animation.INTERPOLATION_LINEAR)
				tracks[bone] = tr
			anim.rotation_track_insert_key(int(tracks[bone]), t, pose[bone])
	return anim

func _build_anim_player(root: Node3D, sk: Skeleton3D, base: Dictionary, bm: Dictionary, kind: String) -> AnimationPlayer:
	if sk == null or bm.is_empty():
		return null
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	var lib := AnimationLibrary.new()
	if kind == "moth":
		lib.add_animation("idle", _make_clip(sk, root, base, bm, Callable(self, "_moth_pose").bind(0, 0.0), 2.4, 8, true))
		lib.add_animation("walk", _make_clip(sk, root, base, bm, Callable(self, "_moth_pose").bind(1, 0.0), 1.15, 8, true))
		lib.add_animation("run", _make_clip(sk, root, base, bm, Callable(self, "_moth_pose").bind(2, 0.0), 0.7, 8, true))
		lib.add_animation("attack", _make_clip(sk, root, base, bm, Callable(self, "_moth_attack_pose"), 0.9, 8, false))
	else:
		lib.add_animation("prowl", _make_clip(sk, root, base, bm, Callable(self, "_wolf_pose").bind(0, 0.0), 1.6, 8, true))
		lib.add_animation("gallop", _make_clip(sk, root, base, bm, Callable(self, "_wolf_pose").bind(2, 0.0), 0.55, 8, true))
		lib.add_animation("bite", _make_clip(sk, root, base, bm, Callable(self, "_wolf_bite_pose"), 0.7, 8, false))
	ap.add_animation_library("", lib)
	return ap

func _upgrade_moth(cur: Node) -> void:
	if not ("moth" in cur):
		return
	var mo = cur.moth
	if mo == null:
		return
	var p := "res://assets/moth/moth_rigged.glb"
	if ResourceLoader.exists("res://assets/moth/moth_clean.glb"):
		p = "res://assets/moth/moth_clean.glb"
	clean_rig = p.ends_with("moth_clean.glb")
	if not ResourceLoader.exists(p):
		print("MK_NO_MOTH")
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
	for mh in mobj.find_children("*", "MeshInstance3D", true, false):
		(mh as MeshInstance3D).layers = 2
	var box := _aabb(mobj, Transform3D.IDENTITY)
	var md: float = max(box.size.x, max(box.size.y, box.size.z))
	if md < 0.0001:
		md = 1.0
	var s: float = 2.15 / md
	var rot := Basis(Vector3.UP, PI)
	mobj.transform = Transform3D(rot.scaled(Vector3(s, s, s)), Vector3.ZERO)
	var c: Vector3 = rot * (box.get_center() * s)
	var base_y: float = (mo as Node3D).position.y
	mobj.position = Vector3(-c.x, -base_y - box.position.y * s + 0.02, -c.z)
	_hide_shadows(mobj)
	# his mesh, material and texture stay exactly as he exported them
	var src_mi: MeshInstance3D = null
	for mc0 in mobj.find_children("*", "MeshInstance3D", true, false):
		var mi0 := mc0 as MeshInstance3D
		if mi0.mesh != null and mi0.visible:
			src_mi = mi0
			break
	if src_mi != null:
		var em: StandardMaterial3D = null
		if ResourceLoader.exists("res://assets/tex/moth_albedo.jpg") and ResourceLoader.exists("res://assets/tex/moth_normal.png"):
			em = StandardMaterial3D.new()
			em.albedo_texture = load("res://assets/tex/moth_albedo.jpg") as Texture2D
			em.normal_enabled = true
			em.normal_texture = load("res://assets/tex/moth_normal.png") as Texture2D
			em.normal_scale = 1.4
			em.roughness = 0.62
			em.metallic = 0.0
			em.rim_enabled = true
			em.rim = 0.25
			em.rim_tint = 0.5
			print("MK_MOTH_ENH on")
		var st := MeshInstance3D.new()
		st.name = "moth_static"
		st.mesh = src_mi.mesh
		for si2 in range(src_mi.mesh.get_surface_count()):
			var ov = src_mi.get_surface_override_material(si2)
			if ov != null:
				st.set_surface_override_material(si2, ov)
			if em != null:
				st.set_surface_override_material(si2, em)
		st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		st.transform = src_mi.transform
		mobj.add_child(st)
		moth_static = st
		_build_moth_poses(src_mi)
		if clean_rig:
			st.visible = false
			src_mi.visible = true
			moth_bill_on = false
			var base_sm = null
			for mh2 in mobj.find_children("*", "MeshInstance3D", true, false):
				var sm2 = (mh2 as MeshInstance3D).get_active_material(0)
				if sm2 is StandardMaterial3D:
					base_sm = sm2
					break
			if base_sm != null:
				var dm := base_sm.duplicate() as StandardMaterial3D
				dm.albedo_color = Color(0.80, 0.78, 0.74)
				dm.roughness = 0.86
				dm.metallic = 0.0
				dm.emission_enabled = false
				dm.rim_enabled = false
				for mh2 in mobj.find_children("*", "MeshInstance3D", true, false):
					var mi2 := mh2 as MeshInstance3D
					if mi2.mesh != null:
						for si3 in range(mi2.mesh.get_surface_count()):
							mi2.set_surface_override_material(si3, dm)
			var tree := (mo as Node).get_tree()
			if tree != null and tree.current_scene != null:
				for lnode in tree.current_scene.find_children("*", "Light3D", true, false):
					var lt := lnode as Light3D
					lt.light_cull_mask = lt.light_cull_mask & ~2
					if lt.light_cull_mask == 0:
						lt.light_cull_mask = 1
			print("MK_MOTH_CLEAN_RIG on")
		elif ResourceLoader.exists("res://assets/tex/moth_blender.jpg"):
			src_mi.visible = false
			moth_bill_on = true
			st.visible = false
			var bxf := Transform3D(Basis.IDENTITY, Vector3(box.get_center().x, box.position.y + (2.15 / s) * 0.5, box.get_center().z))
			var quad := QuadMesh.new()
			quad.size = Vector2(1.66 / s, 2.12 / s)
			var bsh := Shader.new()
			bsh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D tex : source_color;
uniform vec3 keyc = vec3(0.306, 0.306, 0.306);
uniform float th = 0.09;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(sc.x, 0.0, 0.0, 0.0), vec4(0.0, sc.y, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}
void fragment() {
	vec4 c = texture(tex, UV);
	if (distance(c.rgb, keyc) < th) { discard; }
	ALBEDO = c.rgb * vec3(0.82, 0.86, 0.96);
}
"""
			var bm := ShaderMaterial.new()
			bm.shader = bsh
			bm.set_shader_parameter("tex", load("res://assets/tex/moth_blender.jpg") as Texture2D)
			var bill := MeshInstance3D.new()
			bill.name = "moth_bill"
			bill.mesh = quad
			bill.material_override = bm
			bill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bill.extra_cull_margin = 4.0
			bill.transform = bxf
			mobj.add_child(bill)
			moth_bill = bill
			moth_bill_base_y = bxf.origin.y
			print("MK_MOTH_BILL on")
		elif moth_meshes.has("idle"):
			src_mi.visible = false
			st.mesh = moth_meshes["idle"]
			moth_pose_cur = "idle"
		print("MK_MOTH_STATIC on poses=" + str(moth_meshes.keys()))
	mskel = _find_skel(mobj)
	glow = OmniLight3D.new()
	glow.light_color = Color(0.72, 0.62, 1.0)
	glow.light_energy = 0.4
	glow.omni_range = 5.0
	glow.light_cull_mask = 1
	glow.position = Vector3(0, 1.45, 0.85)
	(mo as Node3D).add_child(glow)
	var mkey := OmniLight3D.new()
	mkey.light_color = Color(1.0, 0.9, 0.8)
	mkey.light_energy = 0.38
	mkey.omni_range = 4.8
	mkey.omni_attenuation = 1.3
	mkey.light_cull_mask = 2
	mkey.position = Vector3(0.6, 2.3, 1.2)
	(mo as Node3D).add_child(mkey)
	if mskel == null:
		print("MK_NO_MOTH_SKEL")
		return
	_setup_skel(mskel, ["LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Spine", "Chest", "Head", "Neck", "Hips", "LAntenna1", "LAntenna2", "RAntenna1", "RAntenna2"], mbase, mb)
	var ls := _arm_side(mskel, "LeftUpperArm")
	var rs := _arm_side(mskel, "RightUpperArm")
	moth_arm_l = _aim_quat(mskel, "LeftUpperArm", Vector3(ls * 0.2, -1.0, 0.08))
	moth_arm_r = _aim_quat(mskel, "RightUpperArm", Vector3(rs * 0.2, -1.0, 0.08))
	moth_fore_l = _aim_quat(mskel, "LeftLowerArm", Vector3(ls * 0.1, -1.0, 0.16))
	moth_fore_r = _aim_quat(mskel, "RightLowerArm", Vector3(rs * 0.1, -1.0, 0.16))
	moth_arm_l_atk = _aim_quat(mskel, "LeftUpperArm", Vector3(ls * 0.35, -0.15, 0.85))
	moth_arm_r_atk = _aim_quat(mskel, "RightUpperArm", Vector3(rs * 0.35, -0.15, 0.85))
	manim = null
	print("MK_MOTH_DBG mobj=" + str(mobj.transform) + " mo=" + str((mo as Node3D).transform))
	if mskel != null:
		print("MK_MOTH_DBG skel=" + str(mskel.transform))
	for mc2 in mobj.find_children("*", "MeshInstance3D", true, false):
		print("MK_MOTH_DBG mi=" + str((mc2 as Node).name) + " " + str((mc2 as MeshInstance3D).transform) + " skelpath=" + str((mc2 as MeshInstance3D).skeleton))

func _build_moth_poses(src: MeshInstance3D) -> void:
	# Runtime-only pose of his untouched GLB mesh: rotate arm-rod vertices down about the
	# shoulder Z axis (blended by distance to the arm line, wings excluded), then reach forward.
	# The file on disk is never changed.
	var m: Mesh = src.mesh
	if m == null or not (m is ArrayMesh):
		return
	var am_src := m as ArrayMesh
	if am_src.get_surface_count() < 1:
		return
	var base = am_src.surface_get_arrays(0)
	var V: PackedVector3Array = base[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = base[Mesh.ARRAY_NORMAL]
	var cnt: int = V.size()
	var wts := PackedFloat32Array()
	wts.resize(cnt)
	var sv := Vector3(0.136, 0.693, 0.054)
	var ev := Vector3(0.44, 0.67, 0.075)
	var dvec := ev - sv
	var L: float = dvec.length()
	var dn := dvec / L
	for i in range(cnt):
		var p: Vector3 = V[i]
		var q := Vector3(absf(p.x), p.y, p.z)
		var proj: float = clampf((q - sv).dot(dn) / L, 0.0, 1.0)
		var closest: Vector3 = sv + dn * (proj * L)
		var w: float = clampf((0.062 - q.distance_to(closest)) / 0.03, 0.0, 1.0)
		w *= clampf((q.y - 0.60) / 0.04, 0.0, 1.0)
		if q.z <= 0.015:
			w = 0.0
		wts[i] = w
	var om = src.get_active_material(0)
	moth_meshes["rest"] = m
	for pose_def in [["idle", 0.95, 0.10], ["reach", 0.62, 0.95]]:
		var nm: String = pose_def[0]
		var down: float = pose_def[1]
		var fwd: float = pose_def[2]
		var V2 := V.duplicate()
		var N2 := N.duplicate()
		for i in range(cnt):
			var w: float = wts[i]
			if w <= 0.001:
				continue
			var p: Vector3 = V[i]
			var sx: float = signf(p.x)
			if sx == 0.0:
				continue
			var piv := Vector3(0.136 * sx, 0.693, 0.054)
			var a: float = -sx * w * down
			var ca: float = cos(a)
			var sa: float = sin(a)
			var rel: Vector3 = p - piv
			var x1: float = piv.x + ca * rel.x - sa * rel.y
			var y1: float = piv.y + sa * rel.x + ca * rel.y
			var z1: float = piv.z + rel.z
			var b: float = -w * fwd
			var cb: float = cos(b)
			var sb: float = sin(b)
			var y2: float = y1
			var z2: float = z1
			if fwd != 0.0:
				var ry: float = y1 - piv.y
				var rz: float = z1 - piv.z
				y2 = piv.y + cb * ry - sb * rz
				z2 = piv.z + sb * ry + cb * rz
			V2[i] = Vector3(x1, y2, z2)
			if i < N.size():
				var nn: Vector3 = N[i]
				if nn.length() > 0.001:
					var nx1: float = ca * nn.x - sa * nn.y
					var ny1: float = sa * nn.x + ca * nn.y
					var nz1: float = nn.z
					if fwd != 0.0:
						var ny2: float = cb * ny1 - sb * nz1
						var nz2: float = sb * ny1 + cb * nz1
						N2[i] = Vector3(nx1, ny2, nz2)
					else:
						N2[i] = Vector3(nx1, ny1, nz1)
		var arrs = base.duplicate()
		arrs[Mesh.ARRAY_VERTEX] = V2
		if N.size() == cnt:
			arrs[Mesh.ARRAY_NORMAL] = N2
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs)
		if om != null:
			am.surface_set_material(0, om)
		moth_meshes[nm] = am

func _anim_moth(cur: Node, delta: float) -> void:
	if mobj == null or not is_instance_valid(mobj):
		return
	mt += delta
	var mode := 0
	if "mstate" in cur:
		var ms := str(cur.mstate)
		if ms == "chase" or ms == "lunge":
			mode = 2
		elif ms == "flee" or ms == "search" or ms == "stalk" or ms == "withdraw":
			mode = 1
	var hc: float = 0.0
	if "hit_cd" in cur:
		hc = float(cur.hit_cd)
	if hc > moth_prev_cd + 0.5:
		moth_hit = 1.0
	moth_prev_cd = hc
	var sway: float = sin(mt * (1.1 + float(mode) * 0.5)) * (0.02 + 0.014 * float(mode))
	var bob: float = absf(sin(mt * (1.4 + float(mode) * 1.1))) * (0.012 + 0.02 * float(mode))
	var lean: float = -(0.10 if mode == 2 else (0.045 if mode == 1 else 0.0))
	if moth_hit > 0.001:
		lean -= 0.26 * moth_hit
		moth_hit = maxf(0.0, moth_hit - delta * 2.6)
	if clean_rig and mskel != null and is_instance_valid(mskel):
		var atk_p: float = moth_hit
		if mode == 2:
			atk_p = maxf(atk_p, 0.6)
		var pose_c: Dictionary = _moth_pose(mt, mode, atk_p)
		for bn_k in pose_c.keys():
			var bi_k: int = mskel.find_bone(str(bn_k))
			if bi_k >= 0:
				mskel.set_bone_pose_rotation(bi_k, pose_c[bn_k])
		var bi_la: int = mskel.find_bone("LeftUpperArm")
		var bi_ra: int = mskel.find_bone("RightUpperArm")
		var bi_ll: int = mskel.find_bone("LeftLowerArm")
		var bi_rl: int = mskel.find_bone("RightLowerArm")
		if bi_la >= 0:
			var ql: Quaternion = moth_arm_l_atk if mode == 2 else moth_arm_l
			mskel.set_bone_pose_rotation(bi_la, ql * Quaternion(Vector3(0, 0, 1), sin(mt * 1.3) * 0.04))
		if bi_ra >= 0:
			var qr: Quaternion = moth_arm_r_atk if mode == 2 else moth_arm_r
			mskel.set_bone_pose_rotation(bi_ra, qr * Quaternion(Vector3(0, 0, 1), -sin(mt * 1.3) * 0.04))
		if bi_ll >= 0:
			mskel.set_bone_pose_rotation(bi_ll, moth_fore_l)
		if bi_rl >= 0:
			mskel.set_bone_pose_rotation(bi_rl, moth_fore_r)
		return
	var want_pose: String = "reach" if (mode == 2 or moth_hit > 0.05) else "idle"
	if not moth_bill_on and want_pose != moth_pose_cur and moth_meshes.has(want_pose) and moth_static != null and is_instance_valid(moth_static):
		moth_static.mesh = moth_meshes[want_pose]
		moth_pose_cur = want_pose
	if moth_bill_on and moth_bill != null and is_instance_valid(moth_bill):
		moth_bill.rotation = Vector3(lean, 0.0, sway)
		moth_bill.position.y = moth_bill_base_y + bob
	elif moth_static != null and is_instance_valid(moth_static):
		moth_static.rotation = Vector3(lean, 0.0, sway)
		moth_static.position.y = bob

func _los_world(cur: Node, from: Vector3, to: Vector3) -> bool:
	var space = cur.get_world_3d().direct_space_state
	if space == null:
		return true
	var q := PhysicsRayQueryParameters3D.create(from, to)
	if "player" in cur and cur.player != null:
		q.exclude = [cur.player.get_rid()]
	var hit = space.intersect_ray(q)
	return hit.is_empty()

func _wolf(cur: Node, delta: float) -> void:
	if not ("chapter" in cur):
		return
	var ch: int = int(cur.chapter)
	if ch != last_ch:
		last_ch = ch
		ox = cur.player.position.x
		if wolf != null and is_instance_valid(wolf) and ch != 1:
			wolf.visible = false
	if ch != 1:
		return
	if wolf == null or not is_instance_valid(wolf):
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
		_hide_shadows(wolf)
		var box := _aabb(wolf, Transform3D.IDENTITY)
		var md: float = max(box.size.x, max(box.size.y, box.size.z))
		if md < 0.0001:
			md = 1.0
		var s: float = 2.1 / md
		wolf.scale = Vector3(s, s, s)
		wolf.position = Vector3(ox - 7.0, 0.0, -7.0)
		wskel = _find_skel(wolf)
		if wskel != null:
			_setup_skel(wskel, ["LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Spine", "Chest", "Head", "Neck", "Hips", "Tail1"], wbase, wb)
			wanim = _build_anim_player(wolf, wskel, wbase, wb, "wolf")
			if wanim != null:
				wanim.play("prowl")
				print("MK_WOLF_ANIMS " + str(wanim.get_animation_list()) + " bones=" + str(wb.size()))
	if not wolf.visible:
		return
	wolf_t += delta
	wolf_circle = 1.0 if int(wolf_t / 2.8) % 2 == 0 else -1.0
	var ppos: Vector3 = cur.player.global_position
	var wp: Vector3 = wolf.position
	var to := Vector3(ppos.x - wp.x, 0.0, ppos.z - wp.z)
	var dist: float = to.length()
	var hiding: bool = bool(cur.hiding)
	var scared: bool = bool(cur.power) and bool(cur.torch_on)
	if wolf_cd > 0.0:
		wolf_cd -= delta
	var run := 0
	if hiding:
		wolf.position.y = sin(wolf_t * 2.2) * 0.02
	elif scared and dist < 10.0:
		wolf.position -= to.normalized() * 3.0 * delta
		run = 1
	elif dist > 1.7:
		var can_see: bool = dist < 9.0 or _los_world(cur, wp + Vector3(0, 1.0, 0), ppos + Vector3(0, 1.0, 0))
		var backoff: bool = wolf_cd > 1.1
		if backoff and dist < 6.0:
			wolf.position -= to.normalized() * 2.8 * delta
			run = 1
		elif can_see:
			var spd: float = 3.4 if dist < 14.0 else 2.2
			wolf.position += to.normalized() * spd * delta
			run = 2 if dist < 14.0 else 1
		else:
			wolf.position += to.normalized() * 2.0 * delta
			run = 1
		if dist < 7.5:
			var side := Vector3(-to.z, 0.0, to.x).normalized()
			wolf.position += side * wolf_circle * (1.7 if backoff else 0.8) * delta
		if can_see:
			wolf.position.y = abs(sin(wolf_t * 6.5)) * 0.1 if run == 2 else abs(sin(wolf_t * 3.0)) * 0.03
		else:
			wolf.position.y = abs(sin(wolf_t * 3.0)) * 0.03
		if Vector2(ppos.x - wp.x, ppos.z - wp.z).length() > 0.05:
			wolf.look_at(Vector3(ppos.x, wp.y + 1.0, ppos.z), Vector3.UP)
			wolf.rotate_object_local(Vector3.UP, PI)
		if dist < 2.1 and wolf_cd <= 0.0 and not scared and not hiding and wolf_t > 2.5:
			wolf_cd = 2.8
			wolf_lunge = 1.0
			cur.call("_damage", 30.0, wp)
			if wanim != null:
				wanim.play("bite", 0.08)
				wanim.queue("prowl")
	if wolf_lunge > 0.0:
		wolf_lunge = max(0.0, wolf_lunge - delta * 2.2)
	if wanim != null and wanim.current_animation != "bite":
		var want := "prowl"
		if run == 2:
			want = "gallop"
		if wanim.assigned_animation != want or not wanim.is_playing():
			wanim.play(want, 0.25)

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
		var nml: String = str(d[0]).to_lower()
		var ov := StandardMaterial3D.new()
		if nml.contains("sofa") or nml.contains("rug"):
			ov.albedo_color = Color(0.22, 0.2, 0.19) if nml.contains("sofa") else Color(0.22, 0.12, 0.11)
			ov.roughness = 0.95
		elif nml.contains("plant"):
			ov.albedo_color = Color(0.12, 0.2, 0.12)
			ov.roughness = 0.9
		elif nml.contains("lamp"):
			ov.albedo_color = Color(0.3, 0.27, 0.22)
			ov.roughness = 0.6
		else:
			ov.albedo_color = Color(0.3, 0.2, 0.13)
			ov.roughness = 0.8
			if ResourceLoader.exists("res://assets/tex/wood_c.jpg"):
				ov.albedo_texture = load("res://assets/tex/wood_c.jpg") as Texture2D
				ov.uv1_scale = Vector3(2, 2, 2)
		for mc in n.find_children("*", "MeshInstance3D", true, false):
			(mc as MeshInstance3D).material_override = ov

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
	var s: float = 0.33 / md
	inst.scale = Vector3(s, s, s)
	inst.rotation_degrees = Vector3(0, 180, 0)
	inst.visible = false
	var ctr: Vector3 = box.get_center() * s
	var target := Vector3(0.07, -0.2, -0.45)
	inst.position = Vector3(target.x + ctr.x, target.y - ctr.y, target.z + ctr.z)
	base_pos = inst.position
	_hide_shadows(inst)
	var warm := StandardMaterial3D.new()
	warm.albedo_color = Color(0.86, 0.76, 0.66)
	warm.roughness = 0.8
	warm.emission_enabled = true
	warm.emission = Color(0.34, 0.28, 0.24)
	warm.emission_energy_multiplier = 0.22
	var tex_found: Texture2D = null
	for c in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.extra_cull_margin = 4.0
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var sm = mi.get_active_material(0)
			if sm is StandardMaterial3D and tex_found == null:
				tex_found = (sm as StandardMaterial3D).albedo_texture
		mi.material_override = warm
	if tex_found != null:
		warm.albedo_texture = tex_found
		warm.albedo_color = Color(0.92, 0.84, 0.76)
