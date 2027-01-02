extends Node3D

const SPEED := 3.8
const SPRINT_SPEED := 6.2
const CROUCH_SPEED := 2.0
const EX_START := Vector3(0.0, 0.3, -82.0)
const EX_DOOR := Vector3(0.0, 0.0, -133.2)
const LINES := {
	"v0": "Eli was afraid of the dark. One night I took his lamp away, to teach him. In the morning, his window was open, and the lawn was empty.",
	"v1": "If the moths can bring him back, he will need a body. The night boy is about the right height.",
	"v3": "Little lights burn out. Mothers don't.",
	"v4": "Hold still. The silk is warm.",
	"v5": "Take it away! Take the light away!",
	"v6": "There you are, my son.",
	"v7": "Don't leave me in the dark, Eli.",
	"k0": "If you found my note, don't answer the voices. The moths learn them.",
	"k1": "Keep your light on her. She can't move while you do.",
	"k2": "You didn't listen to it. Good. She heard that.",
	"k3": "Run! The front gate! Don't look back!",
	"k4": "Leave the light on. Please.",
	"e0": "It's me. Turn your light off. Please. It hurts.",
	"e1": "I was so scared out there.",
	"e2": "Don't tell Mum I was scared.",
	"n0": "Three weeks without a word. The house on Alder Row still has a light on.",
	"n1": "Chapter one. The Library. Find her key.",
	"n2": "Chapter two. The Cellar. Find the fuse box.",
	"n3": "Chapter three. The Attic. Find her lantern.",
	"n4": "Chapter four. The Kitchen. Use the phone.",
	"n5": "Chapter five. The Bathroom. The window is the way out.",
	"n6": "Her key. The door waits at the far end.",
	"n7": "Power restored. She cannot stand the light now.",
	"n8": "The lantern is lit. She will not come near it.",
	"n9": "Help is coming. Get to the door!",
	"n10": "The way is open. Go.",
	"v8": "Another one. They always come looking.",
	"v9": "The dark is kinder. You'll see.",
	"v10": "Run then. The house ends at the wall.",
	"v11": "Bright — too bright!",
	"e3": "The one with the teeth is down there.",
	"w0": "Fresh meat. Come closer."
}

const CHAPTER_TITLES := ["Chapter 1 — The Library", "Chapter 2 — The Cellar", "Chapter 3 — The Attic", "Chapter 4 — The Kitchen", "Chapter 5 — The Bathroom"]
const CHAPTER_LINES := [
	"Dust, old paper, and something that breathes above the shelves.",
	"The fuse box hums behind the pillars. Something else is down here.",
	"Old beams. Her lantern still burns — she never lets it go out.",
	"A phone on the wall. She knows you are here.",
	"Cold tile, one small window. It is the way out."
]
const CFG_PATH := "user://settings.cfg"
var state := "menu"
var chapter := 0
var yaw := 0.0
var pitch := 0.0
var t := 0.0
var hp := 100.0
var stamina := 100.0
var torch_on := true
var battery := 100.0
var crouching := false
var sprint_tog := false
var obj_done := false
var power := false
var has_lantern := false
var phone_hold := 0.0
var phone_line := false
var has_key := false
var vel := Vector3.ZERO
var player: CharacterBody3D
var cam: Camera3D
var torch: SpotLight3D
var moth: Node3D
var rig: Array = []
var glow: OmniLight3D
var moth_t := 0.0
var dcine_on := false
var dcine_t := 0.0
var dcine_yaw := 0.0
var dcine_pitch := 0.0
var wcine_on := false
var wcine_t := 0.0
var wcine_yaw := 0.0
var mstate := "patrol"
var last_seen := Vector3.ZERO
var lost_t := 0.0
var search_t := 0.0
var flee_t := 0.0
var hit_cd := 0.0
var ai_lunge_t := 0.0
var ai_lunge_cd := 0.0
var ai_withdraw_t := 0.0
var ai_stalk_t := 0.0
var ai_round := 0
var encounter_t := 0.0
var calm_t := 8.0
var hurt_t := 0.0
var msg_t := 0.0
var flare_have := false
var flare_spent := false
var flare_stag := 0.0
var flare_flash := 0.0
var flare_btn: Button
var flare_pick: Node3D
var flare_light: OmniLight3D
var flare_model: Node3D
var flare_ember: MeshInstance3D
var card_layer: CanvasLayer
var card_title: Label
var card_sub: Label
var card_a := 0.0:
	set(v):
		card_a = v
		if card_title != null:
			card_title.modulate.a = v
		if card_sub != null:
			card_sub.modulate.a = v
var q_hold := false
var play_mode := false
var card_tw: Tween
var reveal_t := 0.0
var intro_bar: ProgressBar
var intro_go: Button
var intro_tw: Tween
var pad_connected := false
var pad_force := false
var pad_t := 0.0
var hint_label: Label
var touch_btns: Array = []
var controls_layer: CanvasLayer
var controls_open := false
var controls_over_pause := false
var bot_i := 0
var bot_stuck_t := 0.0
var bot_last_pos := Vector3.ZERO
var bot_side_t := 0.0
var bot_side_dir := 1.0
var bot_use_t := 0.0
var bot_t0 := 0.0
var bot_hits := 0
var bot_shot_q: Array = []
var bot_shot_cd := 0.0
var bot_retry_t := -1.0
var bot_seen := {}
var bot_win_t := -1.0
var bot_phone_break := 0.0
var bot_probe_on := false
var bot_probe_tgt := Vector3.ZERO
var bot_probe_tag := ""
var bot_restore_pos := Vector3.ZERO
var bot_restore_t := 0.0
var bot_alt_t := 0.0
var cc0_count := 0
var cc0_missing := 0
var bot_gate_t := 0.0
var lamps: Array = []
var waypoints: Array = []
var wpi := 0
var spots: Array = []
var hiding := false
var hide_spot: Array = []
var hide_known := false
var hide_anim := 0.0
var hide_prev := Vector3.ZERO
var bob_t := 0.0
var touch_joy := Vector2.ZERO
var joy_origin := Vector2.ZERO
var joy_id := -1
var look_id := -1
var look_last := Vector2.ZERO
var _start_latched := false
var _use_latched := false
var _torch_latched := false
var use_held := false
var crouch_btn: Button
var smoke_mode := false
var smoke_step := 0
var smoke_hide := false
var shot_mode := false
var movie_mode := false
var house_mode := false
var walk_mode := false
var fp_arms: Node3D = null
var torch_model: Node3D = null
var mm: Control = null
var mm_big := false
var mothclean_mode := false
var movie_t := 0.0
var movie_done := {}
var pres_btn: Button
var pset_btn: Button
var prestart_btn: Button
var settings_layer: CanvasLayer
var settings_open := false
var set_sens_slider: HSlider
var set_master_slider: HSlider
var set_music_slider: HSlider
var set_invert_btn: CheckButton
var set_smooth_btn: CheckButton
var trans_layer: CanvasLayer
var trans_dim: ColorRect
var trans_title: Label
var trans_sub: Label
var trans_t := 0.0
var cfg := ConfigFile.new()
var set_sens := 1.0
var set_master := 0.9
var set_music := 0.8
var set_invert := false
var set_smooth := true
var set_stalker_alt := false
var set_stalker_alt_btn: CheckButton
var alt_root: Node3D = null
var alt_anim: AnimationPlayer = null
var alt_cur := ""
var look_acc := Vector2.ZERO
var _crouch_latched := false
var joy_base: ColorRect
var joy_knob: ColorRect
var sub_layer: CanvasLayer
var end_body: Label
var end_btn: Button
var book_xf: Array = []
var book_col: Array = []
var music: AudioStreamPlayer
var heart: AudioStreamPlayer
var sfx: AudioStreamPlayer
var voice: AudioStreamPlayer
var sfx_click: AudioStreamPlayer
var sfx_step_w: AudioStreamPlayer
var sfx_step_s: AudioStreamPlayer
var sfx_creak: AudioStreamPlayer
var sfx_door: AudioStreamPlayer
var sfx_flare: AudioStreamPlayer
var sfx_growl: AudioStreamPlayer
var step_t := 0.0
var step_n := 0
var hud: CanvasLayer
var hp_fill: Panel
var st_fill: Panel
var obj_label: Label
var msg_label: Label
var sub_label: Label
var red: ColorRect
var menu_layer: CanvasLayer
var intro_layer: CanvasLayer
var pause_layer: CanvasLayer
var end_layer: CanvasLayer
var end_title: Label
var play_btn: Button
var run_btn: Button
var room_doors: Array = []
var room_mats: Array = []
var room_lamps: Array = []
var room_spots: Array = []
var room_wps: Array = []
var room_obj: Array = []
var room_nodes: Array = []
var exterior: Node3D
var moon: DirectionalLight3D
var world_env: Environment
var ex_door: MeshInstance3D
var dlg_queue: Array = []
var dlg_playing := ""
var dlg_fallback := 0.0
var spoken := {}

const RM := [
	{"nm": "The Library", "ox": 0.0, "w": 28.0, "d": 28.0, "obj": "key", "doorz": -13.6, "ft": "wood_c.jpg", "fc": Color(0.42, 0.3, 0.2), "wt": "wall_c.jpg", "wc": Color(0.6, 0.56, 0.47)},
	{"nm": "The Cellar", "ox": 60.0, "w": 20.0, "d": 20.0, "obj": "fuse", "doorz": -9.6, "ft": "tile_c.jpg", "fc": Color(0.55, 0.55, 0.58), "wt": "wall_c.jpg", "wc": Color(0.46, 0.45, 0.43)},
	{"nm": "The Attic", "ox": 120.0, "w": 18.0, "d": 14.0, "obj": "lantern", "doorz": -6.4, "ft": "wood_c.jpg", "fc": Color(0.4, 0.33, 0.27), "wt": "wood_c.jpg", "wc": Color(0.44, 0.36, 0.29)},
	{"nm": "The Kitchen", "ox": 180.0, "w": 16.0, "d": 12.0, "obj": "phone", "doorz": -5.6, "ft": "tile_c.jpg", "fc": Color(0.6, 0.6, 0.62), "wt": "wall_c.jpg", "wc": Color(0.62, 0.58, 0.5)},
	{"nm": "The Bathroom", "ox": 240.0, "w": 10.0, "d": 8.0, "obj": "window", "doorz": 0.0, "ft": "tile_c.jpg", "fc": Color(0.64, 0.66, 0.66), "wt": "tile_c.jpg", "wc": Color(0.68, 0.7, 0.66)}
]

func _ready() -> void:
	_load_settings()
	_env()
	_player()
	_moth()
	for i in range(RM.size()):
		_build_room(i)
	_exterior()
	_ui()
	_audio()
	_attach_fp_arms()
	_mk_minimap()
	if moth != null:
		moth.visible = false
	if OS.get_cmdline_user_args().has("--smoke"):
		smoke_mode = true
	if OS.get_cmdline_user_args().has("--shot"):
		shot_mode = true
	if OS.get_cmdline_user_args().has("--movie"):
		movie_mode = true
	if OS.get_cmdline_user_args().has("--play"):
		play_mode = true
	if OS.get_cmdline_user_args().has("--mothclean"):
		mothclean_mode = true
		_mothclean_run()
		return
	if OS.get_cmdline_user_args().has("--house"):
		house_mode = true
		_house_run()
		return
	if OS.get_cmdline_user_args().has("--walk"):
		walk_mode = true
		_walk_run()
		return
	if smoke_mode or play_mode:
		_ensure_alt()
	if play_mode:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
		if Engine.has_meta("mk_retry_ch"):
			var rc1: int = int(Engine.get_meta("mk_retry_ch"))
			Engine.remove_meta("mk_retry_ch")
			_auto_resume(rc1)
		else:
			_show_menu()
			var okm: bool = state == "menu"
			_toggle_pause()
			_open_settings()
			_close_settings()
			_toggle_run()
			_toggle_crouch()
			_toggle_torch()
			_use()
			var okm2: bool = state == "menu"
			_start_game()
			_begin_intro()
			crouching = false
			sprint_tog = false
			torch_on = true
			torch.visible = true
			print("BOT_CHK probe_menu_tour enter=" + str(okm) + " after=" + str(okm2) + " state=" + str(state))
		bot_last_pos = player.position
	elif Engine.has_meta("mk_retry_ch"):
		var rc: int = int(Engine.get_meta("mk_retry_ch"))
		Engine.remove_meta("mk_retry_ch")
		_auto_resume(rc)
	else:
		_show_menu()
	if shot_mode:
		_shot_run()

func _shot_run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	await get_tree().process_frame
	await _shot_wait(2)
	await _shot_save("menu")
	_start_game()
	_begin_intro()
	player.position = Vector3(0.0, 0.3, -91.0)
	player.rotation.y = 0.0
	await _shot_wait(24)
	await _shot_save("exterior")
	hud.visible = false
	card_title.text = "CHAPTER 1"
	card_sub.text = "THE LIBRARY"
	card_a = 1.0
	await _shot_wait(2)
	await _shot_save("chapter_card")
	card_a = 0.0
	hud.visible = true
	_auto_resume(0)
	card_a = 0.0
	yaw = 0.0
	pitch = 0.0
	player.rotation.y = 0.0
	player.position = Vector3(0.0, 0.3, 10.0)
	if moth != null:
		moth.position = Vector3(0.2, 1.95, 2.0)
	await _shot_wait(16)
	await _shot_save("library")
	player.position = Vector3(-3.4, 0.3, -4.6)
	yaw = atan2(2.38, -3.2)
	pitch = -0.36
	player.rotation.y = yaw
	cam.fov = 46.0
	await _shot_wait(8)
	await _shot_save("library_key")
	cam.fov = 74.0
	pitch = 0.0
	yaw = 0.0
	player.rotation.y = 0.0
	player.position = Vector3(0.0, 0.3, 10.0)
	var ar_live = get_node_or_null("/root/Arms")
	if ar_live != null and "mskel" in ar_live and ar_live.mskel != null and is_instance_valid(ar_live.mskel):
		var skl: Skeleton3D = ar_live.mskel as Skeleton3D
		var bi_h: int = skl.find_bone("LeftUpperArm")
		var bi_c: int = skl.find_bone("Head")
		var h1: float = skl.get_bone_pose_rotation(bi_h).z if bi_h >= 0 else 0.0
		var c1x: float = skl.get_bone_pose_rotation(bi_c).x if bi_c >= 0 else 0.0
		var t1: float = float(ar_live.mt)
		await _shot_wait(14)
		var h2: float = skl.get_bone_pose_rotation(bi_h).z if bi_h >= 0 else 0.0
		var c2x: float = skl.get_bone_pose_rotation(bi_c).x if bi_c >= 0 else 0.0
		print("MK_MOTH_LIVE dt=" + str(snappedf(float(ar_live.mt) - t1, 0.01)) + " arm_z=" + str(snappedf(h1, 0.0001)) + "->" + str(snappedf(h2, 0.0001)) + " head_x=" + str(snappedf(c1x, 0.0001)) + "->" + str(snappedf(c2x, 0.0001)) + " bones=" + str(skl.get_bone_count()) + " mstate=" + str(mstate))
	flare_have = true
	flare_spent = false
	if flare_model != null:
		flare_model.visible = true
	if flare_btn != null:
		flare_btn.set_meta("want_flare", true)
		flare_btn.visible = true
		flare_btn.disabled = false
		flare_btn.modulate = Color(1, 1, 1, 0.94)
	msg_label.text = "FLARE GUN — one shot. Use the flare button."
	msg_t = 8.0
	await _shot_wait(2)
	await _shot_save("flare_ready")
	flare_stag = 0.0
	_fire_flare()
	await _shot_wait(2)
	await _shot_save("flare_flash")
	flare_stag = 0.0
	flare_flash = 0.0
	if flare_light != null and is_instance_valid(flare_light):
		flare_light.queue_free()
		flare_light = null
	if flare_ember != null:
		flare_ember.visible = false
	msg_t = 0.0
	msg_label.text = ""
	if spots.size() > 0:
		var rt: Node3D = spots[0][0]
		var dl: Node3D = spots[0][1]
		var dr: Node3D = spots[0][2]
		dl.rotation.y = -1.55
		dr.rotation.y = 1.55
		player.position = Vector3(rt.position.x + 0.25, 0.3, rt.position.z - 2.3)
		var wdx: float = rt.position.x - player.position.x
		var wdz: float = rt.position.z - player.position.z
		yaw = atan2(-wdx, -wdz)
		pitch = -0.02
		player.rotation.y = yaw
		state = "paused"
		await _shot_wait(4)
		await _shot_save("wardrobe_open")
		state = "playing"
		player.position = rt.position + Vector3(0, 0.3, 0)
		await _shot_wait(2)
		_use()
		await _shot_wait(28)
		await _shot_save("hide_view")
		_hide_exit()
		await _shot_wait(4)
		player.position = Vector3(0.0, 0.3, 10.0)
		yaw = 0.0
		pitch = 0.0
		player.rotation.y = 0.0
		await _shot_wait(2)
	pitch = -0.12
	if sub_label != null:
		sub_label.visible = false
	msg_t = 0.0
	msg_label.text = ""
	player.position = Vector3(0.0, 0.3, 8.55)
	yaw = 0.0
	pitch = 0.0
	player.rotation.y = 0.0
	if moth != null:
		moth.position = Vector3(0.0, 1.8, 6.95)
		moth.look_at(Vector3(0.0, 1.8, 10.0), Vector3.UP)
	state = "paused"
	var ar2 = get_node_or_null("/root/Arms")
	if ar2 != null and "manim" in ar2 and ar2.manim != null:
		ar2.manim.stop()
	if ar2 != null and "mskel" in ar2 and ar2.mskel != null and ar2.mskel.has_method("reset_bone_poses"):
		ar2.mskel.reset_bone_poses()
	var ar3 = get_node_or_null("/root/Arms")
	var stat_test: MeshInstance3D = null
	if ar3 != null and "mobj" in ar3 and ar3.mobj != null:
		var mss = (ar3.mobj as Node).find_children("*", "MeshInstance3D", true, false)
		if mss.size() > 0:
			var srcm := mss[0] as MeshInstance3D
			stat_test = MeshInstance3D.new()
			stat_test.mesh = srcm.mesh
			stat_test.material_override = srcm.get_active_material(0)
			stat_test.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(stat_test)
			var gt: Transform3D = srcm.global_transform
			stat_test.transform = Transform3D(gt.basis, gt.origin + Vector3(-1.8, 0, 0))
	await _shot_wait(4)
	await _shot_save("moth_raw")
	if stat_test != null:
		stat_test.queue_free()
	if ar2 != null and "manim" in ar2 and ar2.manim != null:
		ar2.manim.play("idle")
	await _shot_wait(4)
	await _shot_save("moth_close")
	if moth != null:
		moth.rotation.y += 1.15
		await _shot_wait(3)
		await _shot_save("moth_side")
	player.position = Vector3(1000.0, 0.3, 12.2)
	yaw = 0.0
	pitch = -0.145
	player.rotation.y = 0.0
	cam.fov = 26.0
	cam.rotation.x = -0.145
	if moth != null:
		moth.position = Vector3(1000.0, 1.8, 6.5)
		moth.look_at(Vector3(1000.0, 1.8, 12.2), Vector3.UP)
	state = "paused"
	var ar4 = get_node_or_null("/root/Arms")
	if ar4 != null and not ("moth_bill_on" in ar4 and ar4.moth_bill_on) and "moth_static" in ar4 and ar4.moth_static != null and "moth_meshes" in ar4 and ar4.moth_meshes.has("rest"):
		(ar4.moth_static as MeshInstance3D).mesh = ar4.moth_meshes["rest"]
		(ar4.moth_static as MeshInstance3D).rotation = Vector3.ZERO
		(ar4.moth_static as MeshInstance3D).position.y = 0.0
		if "moth_pose_cur" in ar4:
			ar4.moth_pose_cur = "off"
	var hid_cam: Array = []
	for c in cam.find_children("*", "", true, false):
		if (c is MeshInstance3D or c is OmniLight3D or c is SpotLight3D) and (c as Node3D).visible:
			hid_cam.append(c)
			(c as Node3D).visible = false
	if torch != null and torch.visible:
		hid_cam.append(torch)
		torch.visible = false
	var arm_hidden := false
	if ar4 != null and "inst" in ar4 and ar4.inst != null and ar4.inst.visible:
		ar4.inst.visible = false
		arm_hidden = true
	hud.visible = false
	var kl := OmniLight3D.new()
	kl.light_color = Color(1.0, 0.95, 0.88)
	kl.light_energy = 0.75
	kl.omni_range = 12.0
	kl.omni_attenuation = 1.2
	kl.position = Vector3(998.6, 3.2, 11.6)
	add_child(kl)
	var fl := OmniLight3D.new()
	fl.light_color = Color(0.82, 0.87, 1.0)
	fl.light_energy = 0.3
	fl.omni_range = 12.0
	fl.omni_attenuation = 1.2
	fl.position = Vector3(1001.4, 2.0, 10.2)
	add_child(fl)
	await _shot_wait(4)
	await _shot_save("moth_match")
	cam.fov = 74.0
	kl.queue_free()
	fl.queue_free()
	for c in hid_cam:
		(c as Node3D).visible = true
	if arm_hidden and ar4 != null:
		ar4.inst.visible = true
	hud.visible = true
	state = "playing"
	pitch = 0.0
	if sub_label != null:
		sub_label.visible = true
	player.position = Vector3(0.0, 0.3, 12.8)
	yaw = 0.0
	pitch = -0.24
	player.rotation.y = 0.0
	cam.fov = 42.0
	cam.rotation.x = -0.24
	if moth != null:
		moth.position = Vector3(0.0, 1.5, 9.3)
		moth.look_at(Vector3(0.0, 1.5, 12.8), Vector3.UP)
	state = "paused"
	if ar4 != null and not ("moth_bill_on" in ar4 and ar4.moth_bill_on) and "moth_static" in ar4 and ar4.moth_static != null and "moth_meshes" in ar4 and ar4.moth_meshes.has("reach"):
		(ar4.moth_static as MeshInstance3D).mesh = ar4.moth_meshes["reach"]
		(ar4.moth_static as MeshInstance3D).rotation = Vector3.ZERO
		(ar4.moth_static as MeshInstance3D).position.y = 0.0
	if torch != null:
		torch.visible = false
	var grab_arm := false
	if ar4 != null and "inst" in ar4 and ar4.inst != null and ar4.inst.visible:
		ar4.inst.visible = false
		grab_arm = true
	hud.visible = false
	red.color = Color(0.6, 0.02, 0.08, 0.22)
	await _shot_wait(4)
	await _shot_save("cine_grab")
	red.color = Color(0.6, 0.02, 0.08, 0.0)
	cam.fov = 74.0
	cam.rotation.x = 0.0
	hud.visible = true
	if grab_arm and ar4 != null:
		ar4.inst.visible = true
	if torch != null:
		torch.visible = torch_on
	_auto_resume(1)
	player.position = Vector3(60.3, 0.3, 8.0)
	yaw = 0.0
	player.rotation.y = 0.0
	var ar = get_node_or_null("/root/Arms")
	await _shot_wait(6)
	if ar != null and "wolf" in ar and ar.wolf != null:
		(ar.wolf as Node3D).position = Vector3(59.4, 0.0, 2.6)
	await _shot_wait(8)
	await _shot_save("cellar_wolf")
	player.position = Vector3(50.6, 0.3, -7.1)
	yaw = 0.0
	player.rotation.y = 0.0
	await _shot_wait(8)
	await _shot_save("cellar_fuse")
	hp = 100.0
	hurt_t = 0.0
	player.position = Vector3(60.0, 0.3, 1.6)
	yaw = PI
	player.rotation.y = yaw
	if ar != null and "wolf" in ar and ar.wolf != null:
		(ar.wolf as Node3D).position = Vector3(60.2, 0.0, 8.2)
	await _shot_wait(7)
	await _shot_save("wolf_chase")
	hp = 100.0
	hurt_t = 0.0
	_auto_resume(2)
	player.position = Vector3(120.3, 0.3, 6.0)
	yaw = 0.0
	player.rotation.y = 0.0
	await _shot_wait(16)
	await _shot_save("attic")
	player.position = Vector3(122.6, 0.3, 4.5)
	await _shot_wait(8)
	await _shot_save("attic_lantern")
	_auto_resume(3)
	player.position = Vector3(180.3, 0.3, 4.8)
	yaw = 0.0
	player.rotation.y = 0.0
	await _shot_wait(16)
	await _shot_save("kitchen")
	player.position = Vector3(187.4, 0.3, -2.0)
	yaw = 0.0
	pitch = -0.15
	player.rotation.y = yaw
	await _shot_wait(8)
	await _shot_save("kitchen_phone")
	pitch = 0.0
	_auto_resume(4)
	player.position = Vector3(240.3, 0.3, 2.6)
	yaw = 0.0
	player.rotation.y = 0.0
	await _shot_wait(16)
	await _shot_save("bathroom")
	player.position = Vector3(240.0, 0.3, -1.2)
	await _shot_wait(8)
	await _shot_save("bathroom_window")
	hud.visible = false
	if torch != null:
		torch.visible = false
	var el2 := OmniLight3D.new()
	el2.light_color = Color(0.55, 0.68, 0.92)
	el2.light_energy = 1.0
	el2.omni_range = 6.0
	el2.position = Vector3(240.0, 2.0, -3.6)
	add_child(el2)
	await _shot_wait(3)
	await _shot_save("cine_escape")
	el2.queue_free()
	hud.visible = true
	if torch != null:
		torch.visible = torch_on
	_toggle_pause()
	await _shot_wait(3)
	await _shot_save("pause")
	_open_settings()
	await _shot_wait(3)
	await _shot_save("settings")
	_close_settings()
	_show_controls()
	await _shot_wait(3)
	await _shot_save("controls")
	_close_controls()
	_toggle_pause()
	await _shot_wait(5)
	pad_force = true
	_apply_input_mode()
	await _shot_wait(5)
	await _shot_save("hints_gamepad")
	pad_force = false
	_apply_input_mode()
	await _shot_wait(5)
	await _shot_save("hints_touch")
	state = "playing"
	player.position = Vector3(240.0, 0.3, -1.0)
	yaw = 0.0
	pitch = 0.0
	player.rotation.y = 0.0
	if moth != null:
		moth.position = Vector3(240.0, 1.62, -2.45)
		moth.look_at(Vector3(240.0, 1.6, -1.0), Vector3.UP)
	_end_game(false)
	await _shot_wait(6)
	await _shot_save("cine_death")
	await _shot_wait(40)
	await _shot_save("caught")
	state = "playing"
	cam.fov = 74.0
	cam.position.y = 1.62
	cam.rotation.x = 0.0
	player.position = Vector3(240.0, 0.3, -1.2)
	yaw = 0.0
	pitch = 0.0
	player.rotation.y = 0.0
	_end_game(true)
	await _shot_wait(6)
	await _shot_save("cine_win")
	await _shot_wait(40)
	await _shot_save("won")
	print("MK_SHOTS_DONE")
	get_tree().quit()

func _movie_tick(delta: float) -> void:
	movie_t += delta
	var t := movie_t
	if t >= 2.0 and not movie_done.has("start"):
		movie_done["start"] = true
		_start_game()
		_begin_intro()
		player.position = Vector3(0.0, 0.3, -125.0)
		yaw = 0.0
		pitch = 0.0
		player.rotation.y = 0.0
		msg_t = 0.0
	if state == "intro" and t < 4.6:
		player.position.z = maxf(-131.0, -125.0 - (t - 2.0) * 3.4)
		bob_t += delta * 9.0
	if t >= 4.6 and not movie_done.has("door"):
		movie_done["door"] = true
		_use()
	if t >= 7.2 and not movie_done.has("lib"):
		movie_done["lib"] = true
		if hud != null:
			hud.visible = true
		torch.visible = true
		print("MK_MOVIE_HUD hud=" + str(hud.visible) + " torch=" + str(torch.visible) + " state=" + str(state))
	if state == "play" and hud != null and not hud.visible:
		hud.visible = true
		player.position = Vector3(0.0, 0.3, 10.0)
		yaw = 0.0
		pitch = -0.05
		player.rotation.y = 0.0
		if moth != null:
			moth.position = Vector3(0.35, 1.8, 5.6)
			moth.look_at(Vector3(0.0, 1.8, 10.0), Vector3.UP)
		mstate = "patrol"
	if t >= 9.9 and not movie_done.has("chase"):
		movie_done["chase"] = true
	if t >= 9.9 and t < 11.6:
		mstate = "chase"
		last_seen = Vector3(player.position.x, 1.8, player.position.z)
	if t >= 11.8 and not movie_done.has("cellar"):
		movie_done["cellar"] = true
		_auto_resume(1)
		if hud != null:
			hud.visible = true
		torch.visible = true
	if t >= 13.5 and not movie_done.has("wolfset"):
		movie_done["wolfset"] = true
		player.position = Vector3(60.0, 0.3, -2.0)
		yaw = PI
		pitch = 0.0
		player.rotation.y = yaw
		var ar = get_node_or_null("/root/Arms")
		if ar != null and "wolf" in ar and ar.wolf != null:
			(ar.wolf as Node3D).position = Vector3(60.3, 0.0, 4.4)
	if t >= 15.4:
		get_tree().quit()

func _shot_wait(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _mothclean_run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	_auto_resume(0)
	card_a = 0.0
	await _shot_wait(3)
	var p := "res://assets/moth/moth_clean.glb"
	if not ResourceLoader.exists(p):
		print("MK_MOTH_CLEAN loaded=false")
		get_tree().quit()
		return
	var ps: PackedScene = load(p) as PackedScene
	var nd: Node = null
	if ps != null:
		nd = ps.instantiate()
	if nd == null or not (nd is Node3D):
		print("MK_MOTH_CLEAN loaded=false")
		get_tree().quit()
		return
	add_child(nd)
	var n3: Node3D = nd as Node3D
	if moth != null:
		moth.visible = false
	if hud != null:
		hud.visible = false
	if torch != null:
		torch.visible = false
	if cam != null:
		for c in cam.find_children("*", "", true, false):
			if (c is MeshInstance3D or c is OmniLight3D or c is SpotLight3D) and (c as Node3D).visible:
				(c as Node3D).visible = false
	var ar4 = get_node_or_null("/root/Arms")
	if ar4 != null and "inst" in ar4 and ar4.inst != null:
		ar4.inst.visible = false
	player.position = Vector3(0.0, 0.3, 12.2)
	yaw = 0.0
	pitch = -0.05
	player.rotation.y = 0.0
	cam.fov = 30.0
	cam.rotation.x = -0.05
	n3.position = Vector3(0.0, 0.0, 6.5)
	var kl := OmniLight3D.new()
	kl.light_color = Color(1.0, 0.95, 0.88)
	kl.light_energy = 1.55
	kl.omni_range = 14.0
	kl.position = Vector3(-1.6, 2.4, 9.6)
	add_child(kl)
	var fl := OmniLight3D.new()
	fl.light_color = Color(0.82, 0.87, 1.0)
	fl.light_energy = 0.45
	fl.omni_range = 14.0
	fl.position = Vector3(1.6, 1.6, 9.2)
	add_child(fl)
	var sk: Skeleton3D = null
	var sks: Array = nd.find_children("*", "Skeleton3D", true, false)
	if sks.size() > 0:
		sk = sks[0] as Skeleton3D
	var nb: int = 0
	if sk != null:
		nb = sk.get_bone_count()
	await _shot_wait(8)
	await _shot_save("moth_clean_rest")
	var head_rot := "none"
	if sk != null:
		var hi: int = sk.find_bone("Head")
		if hi >= 0:
			sk.set_bone_pose_rotation(hi, sk.get_bone_rest(hi).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, deg_to_rad(35.0)))
			head_rot = str(snappedf(sk.get_bone_pose_rotation(hi).get_angle(), 0.001))
	await _shot_wait(4)
	print("MK_MOTH_CLEAN loaded=true bones=" + str(nb) + " head_rot=" + head_rot)
	await _shot_save("moth_clean_posed")
	if sk != null:
		var la: int = sk.find_bone("LeftUpperArm")
		if la >= 0:
			sk.set_bone_pose_rotation(la, sk.get_bone_rest(la).basis.get_rotation_quaternion() * Quaternion(Vector3(0, 0, 1), deg_to_rad(55.0)))
		var ra: int = sk.find_bone("RightUpperArm")
		if ra >= 0:
			sk.set_bone_pose_rotation(ra, sk.get_bone_rest(ra).basis.get_rotation_quaternion() * Quaternion(Vector3(0, 0, -1), deg_to_rad(55.0)))
	await _shot_wait(4)
	await _shot_save("moth_clean_arm")
	get_tree().quit()

func _shot_save(nm: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		print("MK_SHOT_FAIL " + nm)
		return
	var path := ProjectSettings.globalize_path("res://shots/" + nm + ".png")
	var err := img.save_png(path)
	print("MK_SHOT " + nm + " " + str(img.get_width()) + "x" + str(img.get_height()) + " err=" + str(err))

func mat(col: Color, rough := 0.85, tex := "", uv := Vector3.ONE, nrm := "", metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if tex != "" and ResourceLoader.exists("res://assets/tex/" + tex):
		m.albedo_texture = load("res://assets/tex/" + tex) as Texture2D
		m.uv1_scale = uv
	if nrm != "" and ResourceLoader.exists("res://assets/tex/" + nrm):
		m.normal_enabled = true
		m.normal_texture = load("res://assets/tex/" + nrm) as Texture2D
		m.normal_scale = 1.2
	return m

func emit_mat(col: Color, e: Color, e_e: float, rough := 0.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.emission_enabled = true
	m.emission = e
	m.emission_energy_multiplier = e_e
	return m

func solid(size: Vector3, pos: Vector3, m: Material) -> StaticBody3D:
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
	add_child(sb)
	return sb

func prop(size: Vector3, pos: Vector3, m: Material, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	if parent == null:
		add_child(mi)
	else:
		parent.add_child(mi)
	return mi

func lamp(idx: int, pos: Vector3, col: Color, energy: float, rng: float) -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	ol.light_color = col
	ol.light_energy = energy
	ol.omni_range = rng
	ol.omni_attenuation = 1.0
	ol.shadow_enabled = true
	add_child(ol)
	var e := [ol, energy, randf() * 6.28, idx, false]
	lamps.append(e)
	room_lamps[idx].append(e)

func _env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.01, 0.02)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.33, 0.52)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.97
	env.glow_enabled = true
	env.glow_intensity = 0.32
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.035, 0.03, 0.055)
	env.fog_density = 0.04
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.98
	world_env = env
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _aabb(n: Node, xf: Transform3D) -> AABB:
	var tt := xf
	if n is Node3D:
		tt = xf * (n as Node3D).transform
	var out := AABB()
	var has := false
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			out = tt * mi.get_aabb()
			has = true
	for c in n.get_children():
		var sub := _aabb(c, tt)
		if sub.size != Vector3.ZERO:
			if has:
				out = out.merge(sub)
			else:
				out = sub
				has = true
	return out

func mdl(mname: String, pos: Vector3, target: float, roty := 0.0) -> void:
	var p: String = "res://Models/Kenney/models/" + mname + ".glb"
	if not ResourceLoader.exists(p):
		return
	var ps = load(p)
	if ps == null:
		return
	var n = ps.instantiate()
	if not (n is Node3D):
		return
	add_child(n)
	var box := _aabb(n, Transform3D.IDENTITY)
	var md: float = max(box.size.x, max(box.size.y, box.size.z))
	if md < 0.0001:
		md = 1.0
	var s: float = target / md
	var nn := n as Node3D
	nn.scale = Vector3(s, s, s)
	nn.rotation_degrees = Vector3(0, roty, 0)
	var c: Vector3 = box.get_center() * s
	nn.position = Vector3(pos.x - c.x, pos.y - box.position.y * s, pos.z - c.z)
	var ml := mname.to_lower()
	var ov := StandardMaterial3D.new()
	if ml.begins_with("bathroommirror"):
		ov.albedo_color = Color(0.24, 0.29, 0.35)
		ov.roughness = 0.12
		ov.metallic = 0.6
	elif ml.begins_with("bathtub") or ml.begins_with("toilet") or ml.begins_with("shower") or ml.begins_with("bathroomsink"):
		ov.albedo_color = Color(0.72, 0.74, 0.72)
		ov.roughness = 0.28
	elif ml.begins_with("kitchenfridge") or ml.begins_with("washer") or ml.begins_with("dryer") or ml.begins_with("kitchenstove") or ml.begins_with("kitchenmicrowave") or ml.begins_with("trashcan") or ml.begins_with("kitchensink"):
		ov.albedo_color = Color(0.56, 0.58, 0.6)
		ov.roughness = 0.45
		ov.metallic = 0.45
	elif ml.begins_with("bed") or ml.begins_with("cabinetbed"):
		ov.albedo_color = Color(0.3, 0.19, 0.14)
		ov.roughness = 0.95
	elif ml.begins_with("cardboard"):
		ov.albedo_color = Color(0.4, 0.3, 0.19)
		ov.roughness = 1.0
	else:
		ov.albedo_color = Color(0.33, 0.23, 0.15)
		ov.roughness = 0.75
		if ResourceLoader.exists("res://assets/tex/wood_c.jpg"):
			ov.albedo_texture = load("res://assets/tex/wood_c.jpg") as Texture2D
			ov.uv1_scale = Vector3(2, 2, 2)
			if ResourceLoader.exists("res://assets/tex/wood_n.jpg"):
				ov.normal_enabled = true
				ov.normal_texture = load("res://assets/tex/wood_n.jpg") as Texture2D
	for mc in n.find_children("*", "MeshInstance3D", true, false):
		(mc as MeshInstance3D).material_override = ov

func _wardrobe(idx: int, pos: Vector3, face_y: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = face_y
	add_child(root)
	var wood := mat(Color(0.3, 0.2, 0.12), 0.8, "wood_c.jpg", Vector3(1, 1, 1), "wood_n.jpg")
	var dark := mat(Color(0.04, 0.035, 0.03), 0.95)
	prop(Vector3(0.14, 2.2, 1.2), Vector3(-0.52, 1.1, 0), wood, root)
	prop(Vector3(0.14, 2.2, 1.2), Vector3(0.52, 1.1, 0), wood, root)
	prop(Vector3(1.18, 0.14, 1.2), Vector3(0, 2.13, 0), wood, root)
	prop(Vector3(1.18, 0.14, 1.2), Vector3(0, 0.07, 0), wood, root)
	prop(Vector3(1.18, 2.2, 0.08), Vector3(0, 1.1, -0.58), dark, root)
	var dl := Node3D.new()
	dl.position = Vector3(-0.5, 1.1, 0.58)
	root.add_child(dl)
	prop(Vector3(0.48, 2.0, 0.06), Vector3(0.24, 0, 0), wood, dl)
	var dr := Node3D.new()
	dr.position = Vector3(0.5, 1.1, 0.58)
	root.add_child(dr)
	prop(Vector3(0.48, 2.0, 0.06), Vector3(-0.24, 0, 0), wood, dr)
	room_spots[idx].append([root, dl, dr, pos])

func _cc0(nm: String, pos: Vector3, yaw: float) -> void:
	var p := "res://assets/cc0/props/" + nm + ".glb"
	if not ResourceLoader.exists(p):
		cc0_missing += 1
		return
	var ps: PackedScene = load(p) as PackedScene
	if ps == null:
		cc0_missing += 1
		return
	var nd: Node = ps.instantiate()
	if nd == null or not (nd is Node3D):
		cc0_missing += 1
		return
	var n3: Node3D = nd as Node3D
	n3.position = pos
	n3.rotation.y = yaw
	add_child(n3)
	if nm != "key_ring" and nm != "phone" and nm != "lantern" and nm != "fuse_box":
		var bb: AABB = _aabb(n3, Transform3D.IDENTITY)
		if bb.size.x > 0.15 and bb.size.z > 0.15:
			var sb2 := StaticBody3D.new()
			var cs2 := CollisionShape3D.new()
			var bs2 := BoxShape3D.new()
			bs2.size = Vector3(maxf(bb.size.x * 0.86, 0.2), maxf(bb.size.y, 0.2), maxf(bb.size.z * 0.86, 0.2))
			cs2.shape = bs2
			sb2.add_child(cs2)
			sb2.position = Vector3(bb.get_center().x, pos.y + bs2.size.y * 0.5, bb.get_center().z)
			add_child(sb2)
	cc0_count += 1

func _cc0_dress(idx: int, ox: float, w: float, d: float) -> void:
	if idx == 0:
		_cc0("desk", Vector3(ox + w * 0.5 - 0.9, 0.0, 6.4), -PI * 0.5)
		_cc0("filing_cabinet", Vector3(ox + w * 0.5 - 0.75, 0.0, 8.6), -PI * 0.5)
		if room_nodes[0].has("pos"):
			var kp: Vector3 = room_nodes[0]["pos"]
			_cc0("nightstand", Vector3(kp.x, 0.0, kp.z), 0.0)
			_cc0("key_ring", Vector3(kp.x + 0.14, 1.015, kp.z + 0.13), 0.4)
	elif idx == 1:
		_cc0("hearth", Vector3(ox - w * 0.5 + 0.55, 0.0, 1.0), PI * 0.5)
		_cc0("table", Vector3(ox + 7.4, 0.0, 7.6), 0.4)
		_cc0("stool", Vector3(ox + 6.4, 0.0, 8.0), 0.0)
		_cc0("farmhouse_sink", Vector3(ox + 1.6, 0.0, -9.45), 0.0)
		if room_nodes[1].has("pos"):
			var fp: Vector3 = room_nodes[1]["pos"]
			_cc0("fuse_box", Vector3(ox - w * 0.5 + 0.5, 0.9, fp.z), PI * 0.5)
	elif idx == 2:
		_cc0("wardrobe", Vector3(ox - w * 0.5 + 0.62, 0.0, 1.0), PI * 0.5)
		_cc0("bed", Vector3(ox + w * 0.5 - 1.55, 0.0, 1.6), -PI * 0.5)
		_cc0("nightstand", Vector3(ox + w * 0.5 - 0.55, 0.0, 3.6), -PI * 0.5)
		_cc0("lantern", Vector3(ox - w * 0.5 + 1.2, 0.86, 3.0), 0.0)
		_cc0("dresser", Vector3(ox - 6.2, 0.0, -1.2), 0.0)
		_cc0("table", Vector3(ox - 2.3, 0.0, 3.4), 0.3)
		_cc0("stool", Vector3(ox + 0.4, 0.0, 3.6), 0.0)
	elif idx == 3:
		_cc0("fridge", Vector3(ox - w * 0.5 + 0.6, 0.0, -3.4), PI * 0.5)
		_cc0("range_cooker", Vector3(ox - w * 0.5 + 0.6, 0.0, -1.6), PI * 0.5)
		_cc0("sink_unit", Vector3(ox - w * 0.5 + 0.6, 0.0, 0.6), PI * 0.5)
		_cc0("desk", Vector3(ox + w * 0.5 - 0.9, 0.0, 2.4), -PI * 0.5)
		_cc0("phone", Vector3(ox + w * 0.5 - 1.0, 0.78, 2.4), -PI * 0.5)
		_cc0("counter", Vector3(ox + w * 0.5 - 0.45, 0.0, -2.2), -PI * 0.5)
		_cc0("oven_bay", Vector3(ox + w * 0.5 - 0.45, 0.0, -4.2), -PI * 0.5)
	elif idx == 4:
		_cc0("bath", Vector3(ox - w * 0.5 + 0.95, 0.0, 2.3), PI * 0.5)
		_cc0("vanity", Vector3(ox + w * 0.5 - 0.45, 0.0, -2.4), -PI * 0.5)
		_cc0("washstand", Vector3(ox + w * 0.5 - 0.4, 0.0, 2.5), -PI * 0.5)
		_cc0("stool", Vector3(ox + 0.8, 0.0, 1.4), 0.0)
	print("MK_CC0_PROPS total=" + str(cc0_count + cc0_missing) + " missing=" + str(cc0_missing))

func _dress(idx: int, ox: float, w: float, d: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + idx * 7
	var beam_m := mat(Color(0.12, 0.09, 0.06), 0.9, "wood_c.jpg", Vector3(4, 1, 1), "wood_n.jpg")
	var crate_m := mat(Color(0.24, 0.17, 0.1), 0.9, "wood_c.jpg", Vector3(1, 1, 1), "wood_n.jpg")
	var frame_m := mat(Color(0.3, 0.22, 0.1), 0.6, "", Vector3.ONE, "", 0.5)
	var paper_m := StandardMaterial3D.new()
	paper_m.albedo_color = Color(0.62, 0.57, 0.47)
	paper_m.roughness = 0.95
	var web_m := StandardMaterial3D.new()
	web_m.albedo_color = Color(0.5, 0.5, 0.52)
	web_m.roughness = 1.0
	var rug_cols := [Color(0.24, 0.07, 0.07), Color(0.09, 0.13, 0.2), Color(0.16, 0.12, 0.08), Color(0.12, 0.16, 0.12), Color(0.2, 0.2, 0.24)]
	var rug_m := StandardMaterial3D.new()
	rug_m.albedo_color = rug_cols[idx % rug_cols.size()]
	rug_m.roughness = 1.0
	var canv_cols := [Color(0.16, 0.12, 0.08), Color(0.1, 0.14, 0.1), Color(0.14, 0.1, 0.12), Color(0.1, 0.12, 0.16), Color(0.16, 0.14, 0.1)]
	var canv_m := StandardMaterial3D.new()
	canv_m.albedo_color = canv_cols[idx % canv_cols.size()]
	canv_m.roughness = 0.95
	var candle_m := emit_mat(Color(0.9, 0.82, 0.6), Color(1.0, 0.75, 0.4), 0.9, 0.6)
	var nb: int = 4 if d < 16.0 else 5
	for i in range(nb):
		var bz: float = -d * 0.36 + float(i) * (d * 0.72 / float(nb - 1))
		prop(Vector3(w - 0.3, 0.2, 0.22), Vector3(ox, 3.7, bz), beam_m)
	prop(Vector3(minf(w * 0.34, 4.6), 0.02, minf(d * 0.24, 3.4)), Vector3(ox, 0.02, 0.4), rug_m)
	if idx <= 2:
		var crs := [[-w * 0.5 + 1.0, d * 0.27, 0.85, 0.82], [w * 0.5 - 1.05, -d * 0.12, 0.7, 0.7], [w * 0.5 - 1.15, d * 0.3, 0.95, 0.92], [-w * 0.5 + 1.15, -d * 0.28, 0.72, 0.76], [-w * 0.5 + 1.05, d * 0.35, 0.55, 0.6]]
		for cr in crs:
			prop(Vector3(cr[2], cr[3], cr[2]), Vector3(ox + cr[0], cr[3] * 0.5, cr[1]), crate_m)
		for i in range(6):
			var side: float = -1.0 if (i % 2) == 0 else 1.0
			var px: float = ox + side * (w * 0.5 - rng.randf_range(0.7, 1.4))
			var pz: float = rng.randf_range(-d * 0.3, d * 0.38)
			var ph: float = rng.randf_range(0.12, 0.34)
			var pp := prop(Vector3(rng.randf_range(0.3, 0.5), ph, rng.randf_range(0.26, 0.4)), Vector3(px, ph * 0.5, pz), paper_m)
			pp.rotation.y = rng.randf_range(0.0, 3.14)
	for i in range(4 if idx <= 2 else 2):
		var plank := prop(Vector3(rng.randf_range(1.0, 1.8), 0.05, 0.2), Vector3(ox + rng.randf_range(-w * 0.36, w * 0.36), 0.06, rng.randf_range(-d * 0.34, d * 0.34)), beam_m)
		plank.rotation.y = rng.randf_range(0.0, 3.14)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			prop(Vector3(1.5, 0.02, 1.5), Vector3(ox + sx * (w * 0.5 - 0.85), 3.5, sz * (d * 0.5 - 0.85)), web_m)
	var bx: float = 3.2 if w < 20.0 else 5.0
	for sx2 in [-1.0, 1.0]:
		prop(Vector3(1.25, 1.55, 0.08), Vector3(ox + sx2 * bx, 2.35, -d * 0.5 + 0.24), frame_m)
		prop(Vector3(1.0, 1.3, 0.05), Vector3(ox + sx2 * bx, 2.35, -d * 0.5 + 0.28), canv_m)
	for i in range(3):
		prop(Vector3(0.05, 0.14 + 0.05 * float(i % 2), 0.05), Vector3(ox + w * 0.5 - 1.5 + float(i) * 0.12, 0.07, d * 0.3 + 0.1 + float(i) * 0.1), candle_m)

func _build_room(idx: int) -> void:
	var r = RM[idx]
	var ox: float = r["ox"]
	var w: float = r["w"]
	var d: float = r["d"]
	room_lamps.append([])
	room_spots.append([])
	room_wps.append([])
	room_obj.append("")
	room_nodes.append({})
	var floor_m := mat(r["fc"], 0.72, r["ft"], Vector3(7, 7, 7), "wood_n.jpg" if r["ft"] == "wood_c.jpg" else "tile_n.jpg")
	var wall_m := mat(r["wc"], 0.95, r["wt"], Vector3(8, 4, 8), "wall_n.jpg" if r["wt"] == "wall_c.jpg" else "wood_n.jpg")
	solid(Vector3(w, 0.3, d), Vector3(ox, -0.15, 0), floor_m)
	solid(Vector3(w, 0.3, d), Vector3(ox, 3.95, 0), wall_m)
	if idx < 4:
		var gw := 1.55
		var seg: float = (w - gw * 2.0) * 0.5
		solid(Vector3(seg, 4.1, 0.4), Vector3(ox - gw - seg * 0.5, 1.9, -d * 0.5), wall_m)
		solid(Vector3(seg, 4.1, 0.4), Vector3(ox + gw + seg * 0.5, 1.9, -d * 0.5), wall_m)
		solid(Vector3(gw * 2.0, 0.75, 0.4), Vector3(ox, 3.725, -d * 0.5), wall_m)
		var jm := mat(Color(0.14, 0.09, 0.06), 0.85, "wood_c.jpg", Vector3(1, 1, 1), "wood_n.jpg")
		prop(Vector3(0.22, 3.4, 0.52), Vector3(ox - gw, 1.7, -d * 0.5), jm)
		prop(Vector3(0.22, 3.4, 0.52), Vector3(ox + gw, 1.7, -d * 0.5), jm)
		prop(Vector3(gw * 2.0 + 0.44, 0.26, 0.54), Vector3(ox, 3.36, -d * 0.5), jm)
	else:
		solid(Vector3(w, 4.1, 0.4), Vector3(ox, 1.9, -d * 0.5), wall_m)
	solid(Vector3(w, 4.1, 0.4), Vector3(ox, 1.9, d * 0.5), wall_m)
	solid(Vector3(0.4, 4.1, d), Vector3(ox - w * 0.5, 1.9, 0), wall_m)
	solid(Vector3(0.4, 4.1, d), Vector3(ox + w * 0.5, 1.9, 0), wall_m)
	var dm := emit_mat(Color(0.3, 0.2, 0.12), Color(0.25, 0.8, 0.4), 0.08, 0.75)
	if ResourceLoader.exists("res://assets/tex/wood_c.jpg"):
		dm.albedo_texture = load("res://assets/tex/wood_c.jpg") as Texture2D
		dm.uv1_scale = Vector3(1.2, 2.4, 1)
	room_mats.append(dm)
	var dn := Node3D.new()
	dn.position = Vector3(ox, 0.0, r["doorz"])
	add_child(dn)
	if idx < 4:
		var dframe := mat(Color(0.15, 0.1, 0.065), 0.85, "wood_c.jpg", Vector3(1, 1, 1), "wood_n.jpg")
		prop(Vector3(0.24, 3.6, 0.4), Vector3(-1.32, 1.8, 0.02), dframe, dn)
		prop(Vector3(0.24, 3.6, 0.4), Vector3(1.32, 1.8, 0.02), dframe, dn)
		prop(Vector3(2.88, 0.3, 0.4), Vector3(0, 3.35, 0.02), dframe, dn)
		prop(Vector3(2.4, 3.2, 0.24), Vector3(0, 1.6, 0), dm, dn)
		prop(Vector3(2.1, 0.16, 0.06), Vector3(0, 2.7, 0.14), dframe, dn)
		prop(Vector3(2.1, 0.16, 0.06), Vector3(0, 0.55, 0.14), dframe, dn)
		prop(Vector3(1.5, 0.16, 0.08), Vector3(0, 3.35, 0.26), emit_mat(Color(0.1, 0.3, 0.15), Color(0.22, 0.95, 0.42), 1.1, 0.4), dn)
		prop(Vector3(0.1, 0.1, 0.3), Vector3(0.85, 1.45, 0.16), mat(Color(0.8, 0.66, 0.32), 0.3, "", Vector3.ONE, "", 0.85), dn)
	room_doors.append(dn)
	if idx == 0:
		_build_library(ox)
	elif idx == 1:
		_build_cellar(ox)
	elif idx == 2:
		_build_attic(ox)
	elif idx == 3:
		_build_kitchen(ox)
	else:
		_build_bath(ox)
	_dress(idx, ox, w, d)
	_cc0_dress(idx, ox, w, d)
	if idx == 2:
		var fg := Node3D.new()
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.78, 0.14, 0.08)
		fmat.emission_enabled = true
		fmat.emission = Color(0.8, 0.18, 0.08)
		fmat.emission_energy_multiplier = 0.9
		var fb := MeshInstance3D.new()
		var fbm := BoxMesh.new()
		fbm.size = Vector3(0.2, 0.06, 0.34)
		fb.mesh = fbm
		fb.material_override = fmat
		fg.add_child(fb)
		var fbl := MeshInstance3D.new()
		var fblm := BoxMesh.new()
		fblm.size = Vector3(0.06, 0.08, 0.12)
		fbl.mesh = fblm
		fbl.position = Vector3(0, 0.05, -0.19)
		fbl.material_override = fmat
		fg.add_child(fbl)
		fg.position = Vector3(ox + 1.7, 0.32, 5.2)
		add_child(fg)
		flare_pick = fg
	room_obj[idx] = r["obj"]
	room_wps[idx].clear()
	if idx == 0:
		room_wps[0] = [Vector3(ox, 1.6, -10.4), Vector3(ox - 9.0, 1.6, -8.4), Vector3(ox - 4.0, 1.6, -8.8), Vector3(ox, 1.6, -10.2), Vector3(ox, 1.6, -6.0), Vector3(ox, 1.6, 0.0), Vector3(ox - 3.2, 1.6, 5.0), Vector3(ox - 9.6, 1.6, 5.0), Vector3(ox - 3.2, 1.6, 5.0), Vector3(ox, 1.6, 2.0), Vector3(ox + 3.2, 1.6, -1.0), Vector3(ox + 9.6, 1.6, -1.0), Vector3(ox + 3.2, 1.6, -1.0), Vector3(ox, 1.6, 8.0)]
	elif idx == 1:
		room_wps[1] = [Vector3(ox, 1.6, -6.2), Vector3(ox, 1.6, 0.0), Vector3(ox, 1.6, 4.2), Vector3(ox - 2.8, 1.6, 5.5), Vector3(ox - 7.6, 1.6, 5.5), Vector3(ox - 8.6, 1.6, -8.6), Vector3(ox - 7.2, 1.6, 6.0), Vector3(ox - 2.8, 1.6, 5.5), Vector3(ox + 2.8, 1.6, 5.5), Vector3(ox + 6.8, 1.6, 5.5), Vector3(ox + 2.8, 1.6, 5.5), Vector3(ox + 1.2, 1.6, 1.0)]
	elif idx == 2:
		room_wps[2] = [Vector3(ox, 1.6, -3.0), Vector3(ox, 1.6, 0.0), Vector3(ox - 5.6, 1.6, 0.0), Vector3(ox, 1.6, 0.0), Vector3(ox + 2.2, 1.6, 2.2), Vector3(ox + 5.6, 1.6, 0.0), Vector3(ox, 1.6, 0.0), Vector3(ox, 1.6, -2.2)]
	elif idx == 3:
		room_wps[3] = [Vector3(ox, 1.6, -2.2), Vector3(ox - 3.6, 1.6, -1.0), Vector3(ox - 1.6, 1.6, 1.8), Vector3(ox + 1.8, 1.6, 3.4), Vector3(ox + 4.6, 1.6, 3.0), Vector3(ox + 4.2, 1.6, -3.6), Vector3(ox + 6.2, 1.6, -4.2)]
	else:
		room_wps[4] = [Vector3(ox, 1.6, 1.0), Vector3(ox, 1.6, -1.2), Vector3(ox + 2.6, 1.6, 1.2)]

func _shelf(pos: Vector3, size: Vector3, wood: Material, rng: RandomNumberGenerator) -> void:
	prop(size, pos, wood)
	var along_z := size.z > size.x
	for row in range(4):
		var y: float = pos.y - 0.95 + row * 0.62
		for i in range(13):
			if rng.randf() < 0.2:
				continue
			var bs := Vector3(0.3, 0.46, 0.32) if along_z else Vector3(0.32, 0.46, 0.3)
			var bpos := Vector3(pos.x, y, pos.z)
			if along_z:
				bpos.z = pos.z - 1.3 + i * 0.21
				bpos.x = pos.x + (size.x * 0.5 + 0.02) * (1.0 if pos.x < 0 else -1.0)
			else:
				bpos.x = pos.x - 1.3 + i * 0.21
				bpos.z = pos.z + (size.z * 0.5 + 0.02) * (-1.0 if pos.z > 0 else 1.0)
			var bc := Color.from_hsv(rng.randf_range(0.03, 0.12), rng.randf_range(0.3, 0.5), rng.randf_range(0.25, 0.45))
			book_xf.append(Transform3D(Basis().scaled(bs), bpos))
			book_col.append(bc)

func _build_books() -> void:
	if book_xf.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	mm.mesh = bm
	mm.instance_count = book_xf.size()
	for i in range(book_xf.size()):
		mm.set_instance_transform(i, book_xf[i])
		mm.set_instance_color(i, book_col[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var bmat := StandardMaterial3D.new()
	bmat.vertex_color_use_as_albedo = true
	bmat.roughness = 0.85
	mmi.material_override = bmat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	book_xf.clear()
	book_col.clear()

func _build_library(ox: float) -> void:
	var wall_m := mat(Color(0.6, 0.56, 0.47), 0.95)
	var wood := mat(Color(0.26, 0.17, 0.1), 0.8, "wood_c.jpg", Vector3(2, 2, 2), "wood_n.jpg")
	var trim := mat(Color(0.3, 0.22, 0.14), 0.8, "wood_c.jpg", Vector3(1, 1, 1), "wood_n.jpg")
	# entrance foyer: open arch on the west, walled gallery on the east
	solid(Vector3(11.6, 4.1, 0.36), Vector3(ox + 8.2, 2.05, -6.0), wall_m)
	solid(Vector3(11.6, 0.85, 0.36), Vector3(ox + 8.2, 3.675, -6.0), wall_m)
	solid(Vector3(1.2, 4.1, 0.36), Vector3(ox - 13.4, 2.05, -6.0), wall_m)
	prop(Vector3(0.24, 3.4, 0.5), Vector3(ox + 2.4, 1.7, -6.0), trim)
	prop(Vector3(11.8, 0.26, 0.52), Vector3(ox + 8.2, 3.3, -6.0), trim)
	# west reading room wall x=-6.5 with a doorway at z=5
	solid(Vector3(0.36, 4.1, 9.8), Vector3(ox - 6.5, 2.05, -1.1), wall_m)
	solid(Vector3(0.36, 4.1, 7.7), Vector3(ox - 6.5, 2.05, 10.15), wall_m)
	solid(Vector3(0.36, 0.85, 2.5), Vector3(ox - 6.5, 3.675, 5.0), wall_m)
	prop(Vector3(0.5, 3.4, 0.24), Vector3(ox - 6.5, 1.7, 3.75), trim)
	prop(Vector3(0.5, 3.4, 0.24), Vector3(ox - 6.5, 1.7, 6.25), trim)
	prop(Vector3(0.52, 0.26, 2.74), Vector3(ox - 6.5, 3.3, 5.0), trim)
	# east archive wall x=+6.8 with a doorway at z=-1
	solid(Vector3(0.36, 4.1, 3.8), Vector3(ox + 6.8, 2.05, -4.1), wall_m)
	solid(Vector3(0.36, 4.1, 13.7), Vector3(ox + 6.8, 2.05, 7.15), wall_m)
	solid(Vector3(0.36, 0.85, 2.5), Vector3(ox + 6.8, 3.675, -1.0), wall_m)
	prop(Vector3(0.5, 3.4, 0.24), Vector3(ox + 6.8, 1.7, -2.25), trim)
	prop(Vector3(0.5, 3.4, 0.24), Vector3(ox + 6.8, 1.7, 0.25), trim)
	prop(Vector3(0.52, 0.26, 2.74), Vector3(ox + 6.8, 3.3, -1.0), trim)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for z in [-9.0, -3.0, 3.0, 9.0]:
		_shelf(Vector3(ox - 13.0, 1.3, z), Vector3(0.5, 2.5, 3.2), wood, rng)
		_shelf(Vector3(ox + 13.0, 1.3, z), Vector3(0.5, 2.5, 3.2), wood, rng)
	for x in [-9.0, 9.0]:
		_shelf(Vector3(ox + x, 1.3, 13.0), Vector3(3.2, 2.5, 0.5), wood, rng)
		_shelf(Vector3(ox + x, 1.3, -13.0), Vector3(3.2, 2.5, 0.5), wood, rng)
	_build_books()
	lamp(0, Vector3(ox - 9, 3.1, -8), Color(1.0, 0.76, 0.46), 2.6, 13.0)
	lamp(0, Vector3(ox + 9, 3.1, 1), Color(1.0, 0.76, 0.46), 2.4, 13.0)
	lamp(0, Vector3(ox - 2, 3.1, 9.5), Color(1.0, 0.72, 0.42), 2.2, 12.0)
	lamp(0, Vector3(ox + 10, 3.1, 10), Color(1.0, 0.7, 0.42), 1.6, 10.0)
	_wardrobe(0, Vector3(ox - 10.5, 0, 11.6), 180.0)
	_wardrobe(0, Vector3(ox + 10.5, 0, 11.6), 180.0)
	_wardrobe(0, Vector3(ox + 11.9, 0, -9.0), 270.0)
	_wardrobe(0, Vector3(ox - 11.9, 0, -8.0), 90.0)
	var km := emit_mat(Color(0.95, 0.8, 0.3), Color(1.0, 0.8, 0.25), 1.5, 0.3)
	var kn := Node3D.new()
	kn.position = Vector3(ox - 5.78, 1.02, -1.4)
	add_child(kn)
	prop(Vector3(0.22, 0.03, 0.05), Vector3(0, 0.03, 0), km, kn)
	prop(Vector3(0.07, 0.03, 0.07), Vector3(0.14, 0.03, 0), km, kn)
	room_nodes[0] = {"node": kn, "pos": kn.position}
	room_wps[0].append(Vector3(ox - 9, 1.6, -8))
	room_wps[0].append(Vector3(ox + 9, 1.6, 6))
	room_wps[0].append(Vector3(ox, 1.6, 0))

func _build_cellar(ox: float) -> void:
	var pillar_m := mat(Color(0.5, 0.48, 0.45), 0.95, "wall_c.jpg", Vector3(2, 3, 2), "wall_n.jpg")
	for px in [-4.0, 4.0]:
		for pz in [-4.0, 4.0]:
			solid(Vector3(1.3, 3.6, 1.3), Vector3(ox + px, 1.8, pz), pillar_m)
	solid(Vector3(0.36, 3.4, 13.8), Vector3(ox + 4.0, 1.7, -3.1), pillar_m)
	solid(Vector3(0.36, 3.4, 3.6), Vector3(ox + 4.0, 1.7, 8.2), pillar_m)
	solid(Vector3(0.36, 0.8, 2.8), Vector3(ox + 4.0, 3.0, 5.5), pillar_m)
	lamp(1, Vector3(ox - 5.5, 2.9, 5.5), Color(1.0, 0.62, 0.35), 1.3, 9.0)
	lamp(1, Vector3(ox + 5.5, 2.9, -5.5), Color(1.0, 0.62, 0.35), 1.3, 9.0)
	_wardrobe(1, Vector3(ox - 8.5, 0, 7.0), 90.0)
	_wardrobe(1, Vector3(ox + 8.5, 0, -7.0), 270.0)
	mdl("washer", Vector3(ox - 7, 0, -8.4), 1.1)
	mdl("dryer", Vector3(ox - 5.2, 0, -8.4), 1.1)
	mdl("cardboardBoxClosed", Vector3(ox + 7.5, 0, 7.5), 0.8)
	mdl("cardboardBoxOpen", Vector3(ox + 9, 0, 7.2), 0.8)
	mdl("trashcan", Vector3(ox - 8.6, 0, -4), 0.9)
	mdl("cabinetBed", Vector3(ox + 8.4, 0, 3), 1.2)
	var fm := emit_mat(Color(0.5, 0.5, 0.52), Color(1.0, 0.6, 0.2), 0.3, 0.6)
	var fn := Node3D.new()
	fn.position = Vector3(ox - 9.4, 1.35, -9.4)
	add_child(fn)
	prop(Vector3(0.7, 0.9, 0.22), Vector3(0, 0, 0), fm, fn)
	prop(Vector3(0.16, 0.5, 0.14), Vector3(0.3, 0.0, 0.16), mat(Color(0.7, 0.2, 0.15), 0.5), fn)
	room_nodes[1] = {"node": fn, "pos": fn.position, "mat": fm}

func _build_attic(ox: float) -> void:
	var beam := mat(Color(0.35, 0.24, 0.15), 0.85, "wood_c.jpg", Vector3(2, 2, 2), "wood_n.jpg")
	for i in range(5):
		solid(Vector3(0.35, 0.35, 14), Vector3(ox - 7 + i * 3.5, 3.3, 0), beam)
	for px in [-5.0, 5.0]:
		for pz in [-2.5, 2.5]:
			solid(Vector3(0.4, 3.2, 0.4), Vector3(ox + px, 1.6, pz), beam)
	for sxw in [-3.6, 3.6]:
		solid(Vector3(0.3, 2.7, 5.6), Vector3(ox + sxw, 1.35, -4.2), beam)
		solid(Vector3(0.3, 2.7, 5.6), Vector3(ox + sxw, 1.35, 4.2), beam)
		solid(Vector3(0.3, 0.6, 2.8), Vector3(ox + sxw, 2.6, 0.0), beam)
	lamp(2, Vector3(ox - 4.5, 2.7, 0), Color(1.0, 0.86, 0.72), 1.0, 9.0)
	lamp(2, Vector3(ox + 4.5, 2.7, 0), Color(1.0, 0.86, 0.72), 1.0, 9.0)
	_wardrobe(2, Vector3(ox - 8.2, 0, 4), 90.0)
	_wardrobe(2, Vector3(ox + 8.2, 0, 4), 270.0)
	mdl("bedSingle", Vector3(ox - 6, 0, -4.5), 1.9)
	mdl("bedDouble", Vector3(ox + 6, 0, -4.5), 2.2)
	mdl("cardboardBoxClosed", Vector3(ox - 7.5, 0, -1.5), 0.9)
	mdl("coatRackStanding", Vector3(ox + 7.6, 0, -1), 1.8)
	mdl("tableCoffee", Vector3(ox + 2.6, 0, 2.5), 1.3)
	var lm := emit_mat(Color(0.9, 0.62, 0.32), Color(1.0, 0.62, 0.26), 1.15, 0.4)
	var ln := Node3D.new()
	ln.position = Vector3(ox + 2.6, 1.15, 2.5)
	add_child(ln)
	prop(Vector3(0.24, 0.34, 0.24), Vector3.ZERO, lm, ln)
	var ll := OmniLight3D.new()
	ll.position = Vector3(0, 0.12, 0)
	ll.light_color = Color(1.0, 0.65, 0.35)
	ll.light_energy = 1.3
	ll.omni_range = 5.5
	ll.omni_attenuation = 1.0
	ln.add_child(ll)
	room_nodes[2] = {"node": ln, "pos": ln.position}

func _build_kitchen(ox: float) -> void:
	lamp(3, Vector3(ox, 2.8, 1.5), Color(1.0, 0.82, 0.55), 1.15, 9.0)
	lamp(3, Vector3(ox - 5.5, 2.5, 3.5), Color(1.0, 0.75, 0.45), 1.0, 8.0)
	_wardrobe(3, Vector3(ox - 7.2, 0, 4.4), 90.0)
	_wardrobe(3, Vector3(ox + 7.2, 0, -3.0), 270.0)
	mdl("kitchenCabinet", Vector3(ox - 6.9, 0, -2.5), 1.0)
	mdl("kitchenCabinetDrawer", Vector3(ox - 6.9, 0, -1.5), 1.0)
	mdl("kitchenStove", Vector3(ox - 6.9, 0, -0.3), 1.0)
	mdl("kitchenSink", Vector3(ox - 6.9, 0, 1.2), 1.0)
	mdl("kitchenFridge", Vector3(ox - 6.9, 0, 3.0), 2.0)
	mdl("kitchenMicrowave", Vector3(ox - 6.9, 1.0, -2.5), 0.5)
	mdl("kitchenCabinetUpper", Vector3(ox - 7.2, 1.5, -1.6), 0.7)
	mdl("table", Vector3(ox + 1.5, 0, 1.0), 1.6)
	mdl("chair", Vector3(ox + 0.1, 0, 1.0), 1.0, 90.0)
	mdl("chair", Vector3(ox + 2.9, 0, 1.0), 1.0, 270.0)
	mdl("trashcan", Vector3(ox + 6.8, 0, 4.6), 0.9)
	var pm := emit_mat(Color(0.15, 0.15, 0.16), Color(0.2, 0.9, 0.4), 1.3, 0.6)
	var pn := Node3D.new()
	pn.position = Vector3(ox + 7.4, 1.25, -4.6)
	add_child(pn)
	prop(Vector3(0.36, 0.58, 0.18), Vector3.ZERO, pm, pn)
	prop(Vector3(0.3, 0.1, 0.2), Vector3(0.02, -0.16, 0.12), mat(Color(0.08, 0.08, 0.09), 0.5), pn)
	room_nodes[3] = {"node": pn, "pos": pn.position}

func _build_bath(ox: float) -> void:
	lamp(4, Vector3(ox, 2.7, 0.6), Color(0.85, 0.92, 1.0), 0.62, 7.5)
	_wardrobe(4, Vector3(ox - 4.1, 0, 2.2), 90.0)
	mdl("bathtub", Vector3(ox - 1.8, 0, -3.2), 1.8)
	mdl("shower", Vector3(ox - 0.2, 0, -3.3), 1.2)
	mdl("toilet", Vector3(ox + 3.4, 0, -3.2), 0.9)
	mdl("bathroomSink", Vector3(ox + 4.3, 0, 0.8), 0.9)
	mdl("bathroomMirror", Vector3(ox + 4.7, 1.4, 0.8), 0.9)
	var wm := emit_mat(Color(0.2, 0.28, 0.4), Color(0.22, 0.34, 0.55), 0.32, 0.3)
	var wn := Node3D.new()
	wn.position = Vector3(ox, 1.8, -3.6)
	add_child(wn)
	prop(Vector3(1.4, 1.1, 0.14), Vector3.ZERO, wm, wn)
	room_nodes[4] = {"node": wn, "pos": wn.position, "mat": wm}

func _esolid(size: Vector3, pos: Vector3, m: Material) -> void:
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
	exterior.add_child(sb)

func _peak(x: float, z: float, h: float, r: float, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 9
	cm.rings = 3
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 1.0
	mi.material_override = m
	mi.position = Vector3(x, h * 0.5 - 1.5, z)
	exterior.add_child(mi)

func _mcyl(pos: Vector3, size: Vector3, m: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = size.x
	cm.bottom_radius = size.y
	cm.height = size.z
	cm.radial_segments = 10
	cm.rings = 2
	mi.mesh = cm
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else exterior).add_child(mi)
	return mi

func _win(x: float, y: float, z: float, w: float, h: float, lit: bool, frame_m: Material, glass_m: Material, dark_m: Material) -> void:
	prop(Vector3(w + 0.34, h + 0.34, 0.12), Vector3(x, y, z + 0.04), frame_m, exterior)
	prop(Vector3(w, h, 0.1), Vector3(x, y, z + 0.1), glass_m if lit else dark_m, exterior)
	prop(Vector3(0.07, h, 0.08), Vector3(x, y, z + 0.14), dark_m, exterior)
	prop(Vector3(w, 0.07, 0.08), Vector3(x, y, z + 0.14), dark_m, exterior)
	prop(Vector3(w + 0.5, 0.14, 0.34), Vector3(x, y - h * 0.5 - 0.14, z + 0.12), frame_m, exterior)

func _ridge(zc: float, span: float, hmax: float, col: Color, snow_col: Color, slfrac: float, sd: float) -> void:
	var n := 72
	var xs: Array = []
	var hs: Array = []
	for i in range(n + 1):
		var x: float = -span * 0.5 + span * float(i) / float(n)
		var u: float = float(i) * 0.11
		var h: float = 0.5 + 0.28 * sin(u + sd) + 0.18 * sin(u * 2.7 + sd * 1.7) + 0.12 * sin(u * 5.3 + sd * 0.6) + 0.08 * sin(u * 9.1 + sd * 2.3)
		h += 0.25 * absf(sin(u * 0.7 + sd * 0.9)) - 0.1
		h = maxf(0.14, h) * hmax
		xs.append(x)
		hs.append(h)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n):
		var x0: float = xs[i]
		var x1: float = xs[i + 1]
		var h0: float = hs[i]
		var h1: float = hs[i + 1]
		st.set_normal(Vector3(0.0, 0.4, 0.9).normalized())
		st.add_vertex(Vector3(x0, -2.0, zc))
		st.add_vertex(Vector3(x1, -2.0, zc))
		st.add_vertex(Vector3(x1, h1, zc + h1 * 0.45))
		st.set_normal(Vector3(0.0, 0.4, 0.9).normalized())
		st.add_vertex(Vector3(x0, -2.0, zc))
		st.add_vertex(Vector3(x1, h1, zc + h1 * 0.45))
		st.add_vertex(Vector3(x0, h0, zc + h0 * 0.45))
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exterior.add_child(mi)
	if slfrac > 0.001:
		var st2 := SurfaceTool.new()
		st2.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(n):
			var x0b: float = xs[i]
			var x1b: float = xs[i + 1]
			var h0b: float = hs[i]
			var h1b: float = hs[i + 1]
			var s0: float = minf(hmax * slfrac + 0.18 * hmax * sin(float(i) * 0.37 + sd * 2.1), h0b - 0.01)
			var s1: float = minf(hmax * slfrac + 0.18 * hmax * sin(float(i + 1) * 0.37 + sd * 2.1), h1b - 0.01)
			var zt0: float = zc + h0b * 0.45 + 0.2
			var zt1: float = zc + h1b * 0.45 + 0.2
			var zs0: float = zc + s0 * 0.45 + 0.2
			var zs1: float = zc + s1 * 0.45 + 0.2
			st2.set_normal(Vector3(0.0, 0.35, 0.94).normalized())
			st2.add_vertex(Vector3(x0b, s0, zs0))
			st2.add_vertex(Vector3(x1b, s1, zs1))
			st2.add_vertex(Vector3(x1b, h1b, zt1))
			st2.set_normal(Vector3(0.0, 0.35, 0.94).normalized())
			st2.add_vertex(Vector3(x0b, s0, zs0))
			st2.add_vertex(Vector3(x1b, h1b, zt1))
			st2.add_vertex(Vector3(x0b, h0b, zt0))
		var m2 := StandardMaterial3D.new()
		m2.albedo_color = snow_col
		m2.roughness = 0.9
		m2.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mi2r := MeshInstance3D.new()
		mi2r.mesh = st2.commit()
		mi2r.material_override = m2
		mi2r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		exterior.add_child(mi2r)

func _exterior() -> void:
	exterior = Node3D.new()
	add_child(exterior)
	exterior.visible = false
	var ground_m := mat(Color(0.34, 0.37, 0.3), 1.0, "ph_grass.jpg", Vector3(30, 30, 1))
	var path_m := mat(Color(0.55, 0.55, 0.52), 0.95, "ph_gravel.jpg", Vector3(8, 1, 22))
	var slab_m := mat(Color(0.55, 0.55, 0.52), 0.9, "ph_cobble.jpg", Vector3(2, 1, 1.2))
	var wall_m := mat(Color(0.58, 0.54, 0.46), 0.95, "ph_wall.jpg", Vector3(5, 2.5, 1))
	var stone_m := mat(Color(0.6, 0.58, 0.54), 0.9, "ph_wall.jpg", Vector3(2, 2, 2))
	var trim_m := mat(Color(0.66, 0.63, 0.56), 0.85)
	var roof_m := mat(Color(0.6, 0.6, 0.64), 0.55, "ph_slate.jpg", Vector3(4, 3, 1), "", 0.15)
	var door_m := mat(Color(0.25, 0.15, 0.08), 0.7, "wood_c.jpg", Vector3(1, 2, 1), "wood_n.jpg")
	var win_m := emit_mat(Color(0.95, 0.68, 0.3), Color(1.0, 0.62, 0.22), 2.1, 0.4)
	var win_dm := emit_mat(Color(0.75, 0.5, 0.22), Color(0.95, 0.55, 0.2), 1.0, 0.5)
	var win_dark := StandardMaterial3D.new()
	win_dark.albedo_color = Color(0.035, 0.04, 0.055)
	win_dark.roughness = 0.15
	win_dark.metallic = 0.3
	var dark_m := StandardMaterial3D.new()
	dark_m.albedo_color = Color(0.04, 0.045, 0.06)
	dark_m.roughness = 0.95
	var iron_m := StandardMaterial3D.new()
	iron_m.albedo_color = Color(0.03, 0.03, 0.035)
	iron_m.roughness = 0.5
	iron_m.metallic = 0.5
	var bark_m := StandardMaterial3D.new()
	bark_m.albedo_color = Color(0.07, 0.055, 0.045)
	bark_m.roughness = 0.95
	var rock_m := StandardMaterial3D.new()
	rock_m.albedo_color = Color(0.19, 0.2, 0.22)
	rock_m.roughness = 0.95
	var ivy_m := StandardMaterial3D.new()
	ivy_m.albedo_color = Color(0.045, 0.075, 0.045)
	ivy_m.roughness = 1.0
	# ground
	_esolid(Vector3(200, 0.4, 140), Vector3(0, -0.2, -112), ground_m)
	# drive with flagstones
	prop(Vector3(5.4, 0.05, 58), Vector3(0, 0.02, -104), path_m, exterior)
	for i in range(24):
		prop(Vector3(4.4, 0.07, 1.5), Vector3(0, 0.035, -77.5 - float(i) * 2.35), slab_m, exterior)
	for sx in [-1.0, 1.0]:
		prop(Vector3(0.55, 0.42, 56), Vector3(sx * 3.1, 0.21, -104.0), stone_m, exterior)
	# ---- mansion ----
	var fz := -133.0
	_esolid(Vector3(16.0, 15.0, 14.0), Vector3(0, 7.5, -140.0), wall_m)
	_esolid(Vector3(9.0, 11.5, 12.0), Vector3(-12.5, 5.75, -140.5), wall_m)
	_esolid(Vector3(9.0, 11.5, 12.0), Vector3(12.5, 5.75, -140.5), wall_m)
	prop(Vector3(34.8, 1.1, 15.6), Vector3(0, 0.55, -140.3), stone_m, exterior)
	for sy in [5.4, 10.6]:
		prop(Vector3(16.5, 0.32, 14.5), Vector3(0, sy, -140.0), trim_m, exterior)
	prop(Vector3(9.5, 0.3, 12.5), Vector3(-12.5, 5.4, -140.5), trim_m, exterior)
	prop(Vector3(9.5, 0.3, 12.5), Vector3(12.5, 5.4, -140.5), trim_m, exterior)
	for cx in [-8.0, 8.0]:
		prop(Vector3(0.8, 15.0, 0.8), Vector3(cx, 7.5, -133.05), trim_m, exterior)
	for cx in [-17.0, -8.0, 8.0, 17.0]:
		prop(Vector3(0.7, 11.5, 0.7), Vector3(cx, 5.75, -134.5), trim_m, exterior)
	# roofs (gable prisms, ridge front-to-back)
	for rf in [[Vector3(0.0, 16.1, -140.0), Vector3(17.2, 3.6, 15.4)], [Vector3(-12.5, 12.3, -140.5), Vector3(10.2, 2.8, 13.4)], [Vector3(12.5, 12.3, -140.5), Vector3(10.2, 2.8, 13.4)]]:
		var rmi := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.left_to_right = 0.5
		pm.size = rf[1]
		rmi.mesh = pm
		rmi.material_override = roof_m
		rmi.position = rf[0]
		rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		exterior.add_child(rmi)
	for cxx in [-13.4, 13.8]:
		prop(Vector3(1.2, 3.2, 1.2), Vector3(cxx, 13.0, -142.5), stone_m, exterior)
		prop(Vector3(1.5, 0.3, 1.5), Vector3(cxx, 14.7, -142.5), trim_m, exterior)
	# windows: central block rows
	for wy in [2.7, 8.2]:
		for wx in [-5.6, -2.9, 2.9, 5.6]:
			var lit: bool = ((int(round(wx)) + int(round(wy))) % 3) != 0
			_win(wx, wy, fz, 1.5, 2.4, lit, trim_m, win_m if lit else win_dark, dark_m)
	_win(-3.6, 12.4, fz, 1.2, 1.5, false, trim_m, win_dark, dark_m)
	_win(0.0, 12.6, fz, 1.2, 1.7, true, trim_m, win_dm, dark_m)
	_win(3.6, 12.4, fz, 1.5, 1.5, false, trim_m, win_dark, dark_m)
	# wings
	for sx in [-1.0, 1.0]:
		for wx in [9.8, 12.6, 15.2]:
			for wy in [2.8, 7.8]:
				var litw: bool = ((int(round(wx * 3.0)) + int(round(wy)) + (1 if sx > 0.0 else 0)) % 4) != 0
				_win(sx * wx, wy, fz, 1.35, 2.2, litw, trim_m, win_m if litw else win_dark, dark_m)
		for wx in [10.6, 14.4]:
			prop(Vector3(1.6, 1.9, 0.14), Vector3(sx * wx, 10.1, -134.42), dark_m, exterior)
			prop(Vector3(1.9, 0.2, 0.3), Vector3(sx * wx, 9.05, -134.36), trim_m, exterior)
	# ivy on the left wing and right corner
	for iv in [[-10.2, 4.5, 2.6, 7.5], [-11.6, 2.0, 3.4, 4.0], [15.8, 6.0, 2.0, 9.0], [6.9, 1.6, 1.6, 2.8]]:
		prop(Vector3(iv[2], iv[3], 0.16), Vector3(iv[0], iv[1], fz + 0.1), ivy_m, exterior)
	# porch: platform, steps, 4 columns, entablature, pediment
	prop(Vector3(9.4, 0.5, 4.4), Vector3(0, 0.25, -131.2), stone_m, exterior)
	for st in [[8.2, 0.16, 0.8, -128.5], [7.2, 0.32, 0.8, -129.2], [6.2, 0.48, 0.8, -129.9]]:
		prop(Vector3(st[0], st[1], st[2]), Vector3(0, st[1] * 0.5, st[3]), stone_m, exterior)
	for cx2 in [-4.1, -1.35, 1.35, 4.1]:
		_mcyl(Vector3(cx2, 4.0, -130.4), Vector3(0.3, 0.34, 6.9), trim_m)
		prop(Vector3(0.86, 0.3, 0.86), Vector3(cx2, 0.72, -130.4), trim_m, exterior)
		prop(Vector3(0.86, 0.3, 0.86), Vector3(cx2, 7.3, -130.4), trim_m, exterior)
	prop(Vector3(9.6, 0.55, 3.6), Vector3(0, 7.72, -130.5), trim_m, exterior)
	var pdm := MeshInstance3D.new()
	var pd = PrismMesh.new()
	pd.left_to_right = 0.5
	pd.size = Vector3(10.2, 2.3, 3.8)
	pdm.mesh = pd
	pdm.material_override = roof_m
	pdm.position = Vector3(0, 9.15, -130.5)
	exterior.add_child(pdm)
	# doorway: recess, frame, double doors, fanlight, lanterns
	prop(Vector3(3.7, 4.5, 0.3), Vector3(0, 2.55, -133.0), dark_m, exterior)
	prop(Vector3(0.3, 4.4, 0.5), Vector3(-1.9, 2.5, -132.8), trim_m, exterior)
	prop(Vector3(0.3, 4.4, 0.5), Vector3(1.9, 2.5, -132.8), trim_m, exterior)
	prop(Vector3(4.1, 0.35, 0.5), Vector3(0, 4.7, -132.8), trim_m, exterior)
	prop(Vector3(2.6, 0.55, 0.16), Vector3(0, 4.18, -132.78), win_dm, exterior)
	ex_door = prop(Vector3(2.6, 3.7, 0.2), Vector3(0, 1.95, -132.85), door_m, exterior)
	prop(Vector3(0.08, 3.6, 0.24), Vector3(0, 1.9, -132.8), iron_m, exterior)
	for sx in [-1.0, 1.0]:
		prop(Vector3(0.12, 0.5, 0.24), Vector3(sx * 0.34, 1.9, -132.72), iron_m, exterior)
		prop(Vector3(0.34, 0.5, 0.34), Vector3(sx * 2.45, 3.1, -132.6), dark_m, exterior)
		prop(Vector3(0.24, 0.36, 0.24), Vector3(sx * 2.45, 3.1, -132.52), win_m, exterior)
		var dl := OmniLight3D.new()
		dl.position = Vector3(sx * 2.45, 3.1, -132.1)
		dl.light_color = Color(1.0, 0.68, 0.36)
		dl.light_energy = 1.8
		dl.omni_range = 9.0
		dl.omni_attenuation = 1.4
		exterior.add_child(dl)
	# gate at the drive mouth
	for sx in [-1.0, 1.0]:
		prop(Vector3(1.2, 4.4, 1.2), Vector3(sx * 3.6, 2.2, -78.0), stone_m, exterior)
		prop(Vector3(1.5, 0.35, 1.5), Vector3(sx * 3.6, 4.55, -78.0), trim_m, exterior)
		prop(Vector3(0.5, 5.2, 0.5), Vector3(sx * 3.6, 5.2, -78.0), iron_m, exterior)
	prop(Vector3(8.2, 0.35, 0.35), Vector3(0, 7.9, -78.0), iron_m, exterior)
	prop(Vector3(2.6, 0.5, 0.16), Vector3(0, 8.45, -78.0), dark_m, exterior)
	for gx in [-2.1, -1.45, 1.45, 2.1]:
		prop(Vector3(0.08, 3.3, 0.08), Vector3(gx, 2.3, -78.0), iron_m, exterior)
	# dead trees along the drive
	for td in [[-7.5, -86.0, 1.15], [7.8, -90.0, 1.3], [-8.6, -99.0, 1.0], [8.8, -104.0, 1.25], [-9.4, -113.0, 1.35], [9.6, -117.0, 1.05], [-12.5, -122.0, 1.2], [13.0, -121.0, 1.3]]:
		var tx: float = td[0]
		var tz: float = td[1]
		var ts: float = td[2]
		_mcyl(Vector3(tx, 2.6 * ts, tz), Vector3(0.14 * ts, 0.3 * ts, 5.2 * ts), bark_m)
		_mcyl(Vector3(tx + 0.7 * ts, 4.3 * ts, tz + 0.1), Vector3(0.05 * ts, 0.13 * ts, 2.6 * ts), bark_m, Vector3(0.0, 0.0, -0.7))
		_mcyl(Vector3(tx - 0.75 * ts, 4.6 * ts, tz - 0.1), Vector3(0.05 * ts, 0.12 * ts, 2.8 * ts), bark_m, Vector3(0.1, 0.0, 0.75))
		_mcyl(Vector3(tx + 0.15 * ts, 5.4 * ts, tz + 0.5), Vector3(0.04 * ts, 0.1 * ts, 2.0 * ts), bark_m, Vector3(0.55, 0.0, -0.25))
	# rocks and shrubs lining the drive
	var rngs2 := RandomNumberGenerator.new()
	rngs2.seed = 21
	for i in range(26):
		var side: float = -1.0 if (i % 2) == 0 else 1.0
		var rz: float = -80.0 - float(i) * 2.1
		var rx: float = side * (4.0 + rngs2.randf_range(0.0, 3.6))
		if absf(rx) < 4.0:
			rx = side * 4.4
		if i % 4 == 0:
			prop(Vector3(1.5, 1.1, 1.3), Vector3(rx, 0.5, rz), rock_m, exterior)
		elif i % 4 == 1:
			prop(Vector3(1.2, 0.7, 1.0), Vector3(rx, 0.32, rz), ivy_m, exterior)
		else:
			_mcyl(Vector3(rx, 0.5, rz), Vector3(0.05, 0.6, 1.0), ivy_m)
	# ---- estate grounds ----
	var hedge_m := StandardMaterial3D.new()
	hedge_m.albedo_color = Color(0.04, 0.075, 0.04)
	hedge_m.roughness = 1.0
	var cyp_m := StandardMaterial3D.new()
	cyp_m.albedo_color = Color(0.035, 0.07, 0.045)
	cyp_m.roughness = 1.0
	var leaf_m := StandardMaterial3D.new()
	leaf_m.albedo_color = Color(0.05, 0.085, 0.05)
	leaf_m.roughness = 1.0
	var water_m := emit_mat(Color(0.14, 0.24, 0.36), Color(0.3, 0.5, 0.78), 1.3, 0.25)
	var lamp_glow := emit_mat(Color(0.95, 0.8, 0.5), Color(1.0, 0.72, 0.38), 2.4, 0.4)
	# gravel widening round the drive
	prop(Vector3(16.0, 0.04, 40.0), Vector3(0.0, 0.015, -104.0), path_m, exterior)
	# roundabout: ring drive, central island, fountain with statue
	_mcyl(Vector3(0.0, 0.03, -112.0), Vector3(9.6, 9.6, 0.06), path_m)
	_mcyl(Vector3(0.0, 0.24, -112.0), Vector3(4.6, 4.8, 0.5), stone_m)
	_mcyl(Vector3(0.0, 0.5, -112.0), Vector3(4.4, 4.4, 0.08), hedge_m)
	_mcyl(Vector3(0.0, 0.62, -112.0), Vector3(2.3, 2.5, 0.7), stone_m)
	_mcyl(Vector3(0.0, 0.95, -112.0), Vector3(2.1, 2.1, 0.06), water_m)
	_mcyl(Vector3(0.0, 1.7, -112.0), Vector3(0.28, 0.42, 2.0), stone_m)
	_mcyl(Vector3(0.0, 2.45, -112.0), Vector3(1.15, 0.5, 0.4), stone_m)
	_mcyl(Vector3(0.0, 2.68, -112.0), Vector3(0.95, 0.95, 0.05), water_m)
	var fl2 := OmniLight3D.new()
	fl2.position = Vector3(0.0, 2.2, -110.4)
	fl2.light_color = Color(0.66, 0.78, 1.0)
	fl2.light_energy = 1.6
	fl2.omni_range = 13.0
	fl2.omni_attenuation = 1.3
	exterior.add_child(fl2)
	prop(Vector3(0.5, 1.9, 0.55), Vector3(0.0, 3.6, -112.0), stone_m, exterior)
	prop(Vector3(0.42, 0.42, 0.5), Vector3(0.0, 4.72, -112.0), stone_m, exterior)
	prop(Vector3(1.15, 0.28, 0.5), Vector3(0.0, 4.35, -112.0), stone_m, exterior)
	prop(Vector3(0.3, 0.9, 0.98), Vector3(0.0, 4.3, -112.0), stone_m, exterior)
	# low stone boundary wall + wrought iron fence along both sides of the estate
	for sx in [-1.0, 1.0]:
		prop(Vector3(0.5, 0.6, 52.0), Vector3(sx * 9.2, 0.3, -104.0), stone_m, exterior)
		prop(Vector3(0.08, 0.08, 52.0), Vector3(sx * 9.2, 1.75, -104.0), iron_m, exterior)
		prop(Vector3(0.06, 0.06, 52.0), Vector3(sx * 9.2, 1.1, -104.0), iron_m, exterior)
		for i in range(18):
			prop(Vector3(0.1, 1.25, 0.1), Vector3(sx * 9.2, 1.25, -79.0 - float(i) * 2.9), iron_m, exterior)
			if i % 3 == 0:
				prop(Vector3(0.55, 1.5, 0.55), Vector3(sx * 9.2, 1.45, -79.0 - float(i) * 2.9), stone_m, exterior)
		prop(Vector3(0.55, 1.7, 0.55), Vector3(sx * 9.2, 1.65, -130.0), stone_m, exterior)
	# gatehouse lodges + iron gates + arch
	for sx in [-1.0, 1.0]:
		prop(Vector3(3.4, 3.9, 3.4), Vector3(sx * 6.6, 1.95, -78.0), stone_m, exterior)
		prop(Vector3(3.8, 0.35, 3.8), Vector3(sx * 6.6, 4.05, -78.0), trim_m, exterior)
		var gpm := MeshInstance3D.new()
		var gpr := PrismMesh.new()
		gpr.left_to_right = 0.5
		gpr.size = Vector3(4.0, 1.7, 4.0)
		gpm.mesh = gpr
		gpm.material_override = roof_m
		gpm.position = Vector3(sx * 6.6, 5.0, -78.0)
		exterior.add_child(gpm)
		_win(sx * 6.6, 2.5, -76.25, 0.9, 1.3, sx < 0.0, trim_m, win_dm, dark_m)
		var gl := OmniLight3D.new()
		gl.position = Vector3(sx * 5.0, 3.4, -75.6)
		gl.light_color = Color(1.0, 0.74, 0.42)
		gl.light_energy = 1.6
		gl.omni_range = 11.0
		gl.omni_attenuation = 1.4
		exterior.add_child(gl)
		prop(Vector3(0.34, 0.5, 0.34), Vector3(sx * 5.0, 3.4, -75.8), dark_m, exterior)
		prop(Vector3(0.24, 0.36, 0.24), Vector3(sx * 5.0, 3.4, -75.66), lamp_glow, exterior)
	for gx in range(-12, 13):
		if absi(gx) < 1:
			continue
		var ggx: float = float(gx) * 0.38
		if absf(ggx) > 4.4:
			continue
		prop(Vector3(0.07, 3.5, 0.07), Vector3(ggx, 2.1, -78.0), iron_m, exterior)
		prop(Vector3(0.07, 0.07, 0.07), Vector3(ggx, 3.9, -78.0), iron_m, exterior)
	prop(Vector3(9.4, 0.12, 0.12), Vector3(0.0, 3.86, -78.0), iron_m, exterior)
	prop(Vector3(9.4, 0.1, 0.1), Vector3(0.0, 2.9, -78.0), iron_m, exterior)
	prop(Vector3(9.4, 0.12, 0.12), Vector3(0.0, 1.2, -78.0), iron_m, exterior)
	# formal hedges and garden beds along the drive
	for sx in [-1.0, 1.0]:
		for i in range(14):
			var hz: float = -83.5 - float(i) * 3.05
			if absf(hz + 112.0) < 10.0:
				continue
			prop(Vector3(0.9, 0.95, 2.9), Vector3(sx * 6.0, 0.48, hz), hedge_m, exterior)
		for bzb in [-92.0, -122.0]:
			prop(Vector3(3.6, 0.32, 5.2), Vector3(sx * 8.2, 0.16, bzb), hedge_m, exterior)
			for k in range(4):
				_mcyl(Vector3(sx * (7.3 + 0.6 * float(k % 2)), 0.62, bzb - 1.8 + float(k) * 1.2), Vector3(0.05, 0.42, 0.6), leaf_m)
	# cypresses and mature trees
	for sx in [-1.0, 1.0]:
		for i in range(5):
			_mcyl(Vector3(sx * 12.5, 2.6, -86.0 - float(i) * 9.0), Vector3(0.05, 0.85, 5.2), cyp_m)
		for i in range(3):
			_mcyl(Vector3(sx * (20.0 + float(i) * 5.0), 2.0, -122.0 - float(i % 2) * 6.0), Vector3(0.05, 0.9, 4.0), cyp_m)
	for td2 in [[-18.0, -96.0, 1.0], [17.5, -100.0, 1.15], [-22.0, -112.0, 1.25], [22.5, -113.0, 1.05], [-19.0, -128.0, 1.1], [19.5, -127.0, 1.2]]:
		var tx2: float = td2[0]
		var tz2: float = td2[1]
		var ts2: float = td2[2]
		_mcyl(Vector3(tx2, 2.2 * ts2, tz2), Vector3(0.22 * ts2, 0.34 * ts2, 4.4 * ts2), bark_m)
		var can := MeshInstance3D.new()
		var csm := SphereMesh.new()
		csm.radius = 2.3 * ts2
		csm.height = 3.8 * ts2
		csm.radial_segments = 10
		csm.rings = 6
		can.mesh = csm
		can.material_override = leaf_m
		can.position = Vector3(tx2, 5.1 * ts2, tz2)
		can.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		exterior.add_child(can)
	# lamp posts along the drive
	for lp in [[-4.6, -86.0], [4.6, -95.0], [-4.6, -103.0], [4.6, -120.5], [-4.6, -127.0], [4.6, -84.0]]:
		var lx: float = lp[0]
		var lz: float = lp[1]
		_mcyl(Vector3(lx, 1.6, lz), Vector3(0.07, 0.11, 3.2), iron_m)
		prop(Vector3(0.34, 0.46, 0.34), Vector3(lx, 3.4, lz), dark_m, exterior)
		prop(Vector3(0.24, 0.34, 0.24), Vector3(lx, 3.4, lz), lamp_glow, exterior)
		var ll := OmniLight3D.new()
		ll.position = Vector3(lx, 3.3, lz)
		ll.light_color = Color(1.0, 0.72, 0.4)
		ll.light_energy = 1.5
		ll.omni_range = 11.0
		ll.omni_attenuation = 1.4
		exterior.add_child(ll)
	# stable / gardener's outbuilding to the right of the house
	_esolid(Vector3(9.0, 4.6, 6.5), Vector3(31.0, 2.3, -120.0), wall_m)
	var opr := MeshInstance3D.new()
	var opm := PrismMesh.new()
	opm.left_to_right = 0.5
	opm.size = Vector3(9.6, 2.4, 7.1)
	opr.mesh = opm
	opr.material_override = roof_m
	opr.position = Vector3(31.0, 5.8, -120.0)
	exterior.add_child(opr)
	_win(28.5, 2.6, -116.72, 1.1, 1.3, true, trim_m, win_m, dark_m)
	_win(33.5, 2.6, -116.72, 1.1, 1.3, false, trim_m, win_dark, dark_m)
	prop(Vector3(1.7, 2.5, 0.16), Vector3(31.0, 1.25, -116.7), door_m, exterior)
	# terrace balustrade and urns at the house front
	for ux in [-6.6, -4.9, 4.9, 6.6]:
		prop(Vector3(0.62, 0.78, 0.62), Vector3(ux, 0.39, -128.9), stone_m, exterior)
		_mcyl(Vector3(ux, 1.06, -128.9), Vector3(0.42, 0.22, 0.56), stone_m)
	for rx in range(-9, 10):
		if absi(rx) < 2:
			continue
		prop(Vector3(0.16, 0.85, 0.16), Vector3(float(rx) * 0.78, 0.62, -128.6), stone_m, exterior)
	prop(Vector3(15.2, 0.16, 0.2), Vector3(0.0, 1.06, -128.6), stone_m, exterior)
	# mountain range behind the mansion (layered)
	_ridge(-138.0, 380.0, 40.0, Color(0.07, 0.085, 0.135), Color(0.34, 0.38, 0.48), 0.74, 1.3)
	_ridge(-170.0, 430.0, 58.0, Color(0.08, 0.098, 0.155), Color(0.38, 0.43, 0.55), 0.7, 4.1)
	_ridge(-206.0, 500.0, 80.0, Color(0.095, 0.115, 0.185), Color(0.43, 0.48, 0.61), 0.68, 7.7)
	_ridge(-252.0, 580.0, 100.0, Color(0.15, 0.178, 0.262), Color(0.0, 0.0, 0.0), 0.0, 2.2)
	_ridge(-318.0, 720.0, 128.0, Color(0.2, 0.225, 0.31), Color(0.0, 0.0, 0.0), 0.0, 5.9)
	# moon disc
	var moon_disc := MeshInstance3D.new()
	var sm2 := SphereMesh.new()
	sm2.radius = 7.5
	sm2.height = 15.0
	sm2.radial_segments = 16
	sm2.rings = 8
	moon_disc.mesh = sm2
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.albedo_color = Color(0.86, 0.9, 1.0)
	moon_disc.material_override = mm
	moon_disc.position = Vector3(-39.0, 103.0, -236.0)
	moon_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exterior.add_child(moon_disc)
	var porch_light := OmniLight3D.new()
	porch_light.position = Vector3(0, 4.6, -131.0)
	porch_light.light_color = Color(1.0, 0.7, 0.4)
	porch_light.light_energy = 3.2
	porch_light.omni_range = 22.0
	porch_light.omni_attenuation = 1.3
	exterior.add_child(porch_light)
	moon = DirectionalLight3D.new()
	moon.light_color = Color(0.5, 0.58, 0.9)
	moon.light_energy = 1.05
	moon.rotation_degrees = Vector3(-38, -28, 0)
	moon.shadow_enabled = false
	moon.visible = false
	add_child(moon)
	var sky_sh := Shader.new()
	sky_sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 zenith_c : source_color = vec3(0.004, 0.008, 0.026);
uniform vec3 mid_c : source_color = vec3(0.016, 0.03, 0.075);
uniform vec3 hor_c : source_color = vec3(0.09, 0.125, 0.2);
uniform vec3 glow_c : source_color = vec3(0.36, 0.38, 0.46);
uniform vec3 moon_dir = vec3(-0.25, 0.64, -0.73);
uniform vec3 moon_c : source_color = vec3(0.92, 0.94, 1.0);
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float a = 0.5; float sm = 0.0;
	for (int i = 0; i < 4; i++) { sm += a * vnoise(p); p = p * 2.03 + vec2(13.1, 7.7); a *= 0.5; }
	return sm;
}
varying vec3 wdir;
void vertex() {
	wdir = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 d = normalize(wdir - vec3(0.0, 0.0, -40.0));
	float y = d.y;
	vec3 col = mix(hor_c, mid_c, smoothstep(0.0, 0.22, y));
	col = mix(col, zenith_c, smoothstep(0.18, 0.72, y));
	float hg = pow(clamp(1.0 - abs(y), 0.0, 1.0), 7.0);
	col += glow_c * hg * 0.55 * smoothstep(-0.12, 0.1, y);
	vec3 md = normalize(moon_dir);
	float mdot = max(dot(d, md), 0.0);
	col += moon_c * (pow(mdot, 90.0) * 0.9 + pow(mdot, 10.0) * 0.16 + pow(mdot, 3.0) * 0.045);
	vec3 bw = normalize(vec3(0.55, 0.42, 0.72));
	float band = exp(-pow(dot(d, bw) / 0.2, 2.0));
	float mott = fbm(d.xz * 3.4 + d.y * 2.1 + 4.0);
	col += vec3(0.05, 0.055, 0.075) * band * (0.35 + 0.65 * mott) * smoothstep(0.02, 0.3, y);
	vec2 cuv = d.xz / (max(y, 0.0) + 0.32) * 0.62 + vec2(TIME * 0.006, TIME * 0.0025);
	float cf = fbm(cuv) * 0.72 + fbm(cuv * 2.3 + 5.0) * 0.28;
	float cmask = smoothstep(0.5, 0.78, cf) * smoothstep(0.015, 0.16, y);
	vec3 ccol = mix(vec3(0.03, 0.038, 0.062), vec3(0.26, 0.29, 0.38), pow(mdot, 5.0));
	ccol = mix(ccol, vec3(0.5, 0.52, 0.58), pow(mdot, 40.0) * 0.6);
	col = mix(col, ccol, cmask * 0.82);
	if (y > 0.02) {
		vec2 sp = vec2(atan(d.x, -d.z) * 73.3, asin(clamp(d.y, -1.0, 1.0)) * 230.0);
		vec2 ci = floor(sp);
		for (int ox = -1; ox <= 1; ox++) {
			for (int oy = -1; oy <= 1; oy++) {
				vec2 cc = ci + vec2(float(ox), float(oy));
				float h1 = h21(cc);
				if (h1 > 0.935) {
					vec2 off = vec2(h21(cc + 17.3), h21(cc + 41.9));
					float dist = length(sp - (cc + off));
					float br = pow((h1 - 0.935) / 0.065, 2.2);
					float tw = 0.72 + 0.28 * sin(TIME * (1.5 + h1 * 3.0) + h1 * 40.0);
					float st = smoothstep(0.16, 0.0, dist) * (0.25 + br * 1.35) * tw;
					col += vec3(0.88, 0.9, 1.0) * st * (1.0 - cmask * 0.8) * smoothstep(0.02, 0.14, y);
				}
			}
		}
	}
	ALBEDO = col;
}
"""
	var skm := ShaderMaterial.new()
	skm.shader = sky_sh
	var dome := MeshInstance3D.new()
	var dsm := SphereMesh.new()
	dsm.radius = 640.0
	dsm.height = 1280.0
	dsm.radial_segments = 32
	dsm.rings = 16
	dome.mesh = dsm
	dome.material_override = skm
	dome.position = Vector3(0.0, 0.0, -40.0)
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exterior.add_child(dome)

func _player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0.0, 0.3, 11.0)
	add_child(player)
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	col.shape = cap
	col.position = Vector3(0, 0.85, 0)
	player.add_child(col)
	cam = Camera3D.new()
	cam.position = Vector3(0, 1.62, 0)
	cam.fov = 74.0
	cam.current = true
	player.add_child(cam)
	torch = SpotLight3D.new()
	torch.position = Vector3(0.12, -0.16, -0.47)
	torch.light_color = Color(1.0, 0.94, 0.82)
	torch.light_energy = 2.5
	torch.spot_range = 38.0
	torch.spot_angle = 42.0
	torch.spot_attenuation = 1.45
	torch.shadow_enabled = true
	torch.light_cull_mask = 1
	cam.add_child(torch)
	_hand_torch()
	_flare_model()

func _hand_torch() -> void:
	var p := "res://assets/torch/flashlight.glb"
	if not ResourceLoader.exists(p):
		print("MK_NO_TORCH_MODEL")
		return
	var ps = load(p)
	if ps == null:
		print("MK_NO_TORCH_MODEL")
		return
	var n = ps.instantiate()
	if not (n is Node3D):
		return
	cam.add_child(n)
	var nn := n as Node3D
	var box := _aabb(n, Transform3D.IDENTITY)
	var md: float = max(box.size.x, max(box.size.y, box.size.z))
	if md < 0.0001:
		md = 1.0
	var s: float = 0.125 / md
	var basis := Basis.from_euler(Vector3(deg_to_rad(90.0), 0.0, 0.0)).scaled(Vector3(s, s, s))
	nn.transform = Transform3D(basis, Vector3.ZERO)
	var c: Vector3 = box.get_center() * s
	var target := Vector3(0.205, -0.335, -0.40)
	nn.position = target - basis * c
	torch_model = nn
	for mc in n.find_children("*", "MeshInstance3D", true, false):
		var tm := mc as MeshInstance3D
		tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if DisplayServer.get_name() != "headless" and tm.mesh != null:
			for si in range(tm.mesh.get_surface_count()):
				var om = tm.mesh.surface_get_material(si)
				if om is StandardMaterial3D:
					var dm := (om as StandardMaterial3D).duplicate() as StandardMaterial3D
					if dm.albedo_texture != null:
						dm.albedo_color = Color(0.24, 0.24, 0.26)
					else:
						dm.albedo_color = Color(0.09, 0.09, 0.1)
					dm.roughness = 0.6
					dm.metallic = 0.35
					tm.set_surface_override_material(si, dm)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.0, -0.05, -0.12)
	fill.light_color = Color(1.0, 0.93, 0.82)
	fill.light_energy = 0.30
	fill.omni_range = 2.2
	fill.omni_attenuation = 1.2
	cam.add_child(fill)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.40, 0.31, 0.26)
	skin.roughness = 0.72
	skin.rim_enabled = true
	skin.rim = 0.35
	var hand := MeshInstance3D.new()
	var hcaps := CapsuleMesh.new()
	hcaps.radius = 0.022
	hcaps.height = 0.082
	hand.mesh = hcaps
	hand.material_override = skin
	hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hand.position = Vector3(0.19, -0.198, -0.375)
	hand.rotation_degrees = Vector3(82, 8, -14)
	cam.add_child(hand)
	var arm := MeshInstance3D.new()
	var acaps := CapsuleMesh.new()
	acaps.radius = 0.030
	acaps.height = 0.30
	arm.mesh = acaps
	arm.material_override = skin
	arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm.position = Vector3(0.29, -0.31, -0.17)
	arm.rotation_degrees = Vector3(64, -8, -38)
	cam.add_child(arm)
	print("MK_TORCH_MODEL ok tris_scaled=" + str(s))

func _flare_model() -> void:
	var g := Node3D.new()
	g.name = "flare_gun"
	cam.add_child(g)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.16, 0.12, 0.1)
	dark.roughness = 0.6
	dark.metallic = 0.4
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.62, 0.14, 0.08)
	red.roughness = 0.55
	red.emission_enabled = true
	red.emission = Color(0.7, 0.16, 0.06)
	red.emission_energy_multiplier = 0.35
	var grip := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.032, 0.075, 0.03)
	grip.mesh = gm
	grip.material_override = dark
	grip.position = Vector3(0.0, -0.035, 0.012)
	grip.rotation_degrees = Vector3(-18, 0, 0)
	g.add_child(grip)
	var bar := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.024
	bm.bottom_radius = 0.02
	bm.height = 0.11
	bar.mesh = bm
	bar.material_override = red
	bar.rotation_degrees = Vector3(-90, 0, 0)
	bar.position = Vector3(0.0, 0.006, -0.05)
	g.add_child(bar)
	var ring := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.02
	rm.outer_radius = 0.032
	ring.mesh = rm
	ring.material_override = dark
	ring.rotation_degrees = Vector3(90, 0, 0)
	ring.position = Vector3(0.0, 0.006, -0.105)
	g.add_child(ring)
	for m in [grip, bar, ring]:
		(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.position = Vector3(-0.135, -0.175, -0.36)
	g.rotation_degrees = Vector3(4, 14, 8)
	g.visible = false
	flare_model = g
	flare_ember = MeshInstance3D.new()
	var em := SphereMesh.new()
	em.radius = 0.05
	em.height = 0.1
	flare_ember.mesh = em
	var emm := StandardMaterial3D.new()
	emm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	emm.albedo_color = Color(1.0, 0.78, 0.42)
	emm.emission_enabled = true
	emm.emission = Color(1.0, 0.62, 0.25)
	emm.emission_energy_multiplier = 6.0
	flare_ember.material_override = emm
	flare_ember.position = Vector3(-0.12, -0.16, -0.5)
	flare_ember.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flare_ember.visible = false
	cam.add_child(flare_ember)

func _fire_flare() -> void:
	if not flare_have or flare_spent or state != "playing":
		return
	flare_spent = true
	flare_stag = 10.0
	if flare_model != null:
		flare_model.visible = false
	if flare_btn != null:
		flare_btn.modulate = Color(0.45, 0.45, 0.45, 0.35)
		flare_btn.disabled = true
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.72, 0.38)
	fl.light_energy = 16.0
	fl.omni_range = 34.0
	fl.omni_attenuation = 1.0
	fl.position = cam.global_position + (-cam.global_transform.basis.z) * 1.4
	add_child(fl)
	flare_light = fl
	flare_flash = 1.0
	if flare_ember != null:
		flare_ember.visible = true
		flare_ember.scale = Vector3.ONE
	if sfx_flare.stream != null:
		sfx_flare.play()
	_speak("v11", false)
	msg_label.text = "FLARE FIRED — she is staggered for 10 seconds."
	msg_t = 3.5

func _show_card(t1: String, t2: String) -> void:
	if card_title == null:
		return
	card_title.text = t1
	card_sub.text = t2
	if card_tw != null and card_tw.is_valid():
		card_tw.kill()
	card_tw = create_tween()
	card_tw.tween_property(self, "card_a", 1.0, 0.45)
	card_tw.tween_interval(1.6)
	card_tw.tween_property(self, "card_a", 0.0, 0.7)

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
			if abs(sin(ang * 7.5)) < 0.14 and x > 0.12:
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

func _moth() -> void:
	moth = Node3D.new()
	moth.position = Vector3(-9, 2.1, -8)
	add_child(moth)
	var root := Node3D.new()
	moth.add_child(root)
	var fur := mat(Color(0.62, 0.55, 0.44), 0.95)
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
	head_pivot.add_child(head)
	var eye_m := emit_mat(Color(1.0, 0.62, 0.2), Color(1.0, 0.58, 0.16), 5.0, 0.4)
	for s in [-1, 1]:
		var eye := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.05
		es.height = 0.1
		eye.mesh = es
		eye.material_override = eye_m
		eye.position = Vector3(s * 0.085, 0.03, -0.1)
		head_pivot.add_child(eye)
	var ant_m := mat(Color(0.3, 0.24, 0.18), 0.9)
	var ants: Array = []
	for s in [-1, 1]:
		var ap := Node3D.new()
		ap.position = Vector3(s * 0.06, 0.12, -0.08)
		ap.rotation_degrees = Vector3(-35, 0, s * 22)
		head_pivot.add_child(ap)
		var a := MeshInstance3D.new()
		var cyc := CylinderMesh.new()
		cyc.top_radius = 0.006
		cyc.bottom_radius = 0.02
		cyc.height = 0.42
		a.mesh = cyc
		a.material_override = ant_m
		a.position = Vector3(0, 0.21, 0)
		ap.add_child(a)
		ants.append(ap)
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
	var wm_f := StandardMaterial3D.new()
	wm_f.albedo_texture = _wing_tex(true)
	wm_f.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	wm_f.alpha_scissor_threshold = 0.5
	wm_f.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm_f.roughness = 0.85
	wm_f.emission_enabled = true
	wm_f.emission = Color(0.5, 0.44, 0.34)
	wm_f.emission_energy_multiplier = 0.25
	var wm_h := StandardMaterial3D.new()
	wm_h.albedo_texture = _wing_tex(false)
	wm_h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	wm_h.alpha_scissor_threshold = 0.5
	wm_h.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm_h.roughness = 0.85
	wm_h.emission_enabled = true
	wm_h.emission = Color(0.45, 0.38, 0.3)
	wm_h.emission_energy_multiplier = 0.25
	var piv: Array = []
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
		piv.append(pf)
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
		piv.append(ph)
	glow = OmniLight3D.new()
	glow.light_color = Color(0.75, 0.65, 1.0)
	glow.light_energy = 0.9
	glow.omni_range = 6.5
	root.add_child(glow)
	rig = [piv[1], piv[0], piv[3], piv[2], head_pivot, ants[0], ants[1], root]

func _audio() -> void:
	music = _mk("res://assets/aud/track_main.mp3", -16.0, true)
	if ResourceLoader.exists("res://assets/aud/sfx/heartbeat.mp3"):
		heart = _mk("res://assets/aud/sfx/heartbeat.mp3", -40.0, true)
	else:
		heart = _mk("res://assets/aud/extra_th.mp3", -40.0, true)
	sfx = _mk("res://assets/aud/wolf_u.mp3", -3.0, false)
	sfx_growl = _mk("res://assets/aud/sfx/wolf_growl.mp3", -8.0, false)
	sfx_click = _mk("res://assets/aud/sfx/torch_click.mp3", -12.0, false)
	sfx_step_w = _mk("res://assets/aud/sfx/step_wood.mp3", -20.0, false)
	sfx_step_s = _mk("res://assets/aud/sfx/step_stone.mp3", -20.0, false)
	sfx_creak = _mk("res://assets/aud/sfx/wardrobe_creak.mp3", -10.0, false)
	sfx_door = _mk("res://assets/aud/sfx/door_unlock.mp3", -8.0, false)
	sfx_flare = _mk("res://assets/aud/sfx/flare_fire.mp3", -4.0, false)
	var miss_v := 0
	for vid in LINES.keys():
		if not ResourceLoader.exists("res://assets/aud/lines/" + str(vid) + ".mp3"):
			miss_v += 1
	print("MK_VOICE total=" + str(LINES.size()) + " missing=" + str(miss_v))
	voice = AudioStreamPlayer.new()
	voice.volume_db = -2.0
	add_child(voice)
	voice.finished.connect(_line_finished)
	var mi := AudioServer.get_bus_index("Music")
	if mi < 0:
		AudioServer.add_bus()
		mi = AudioServer.bus_count - 1
		AudioServer.set_bus_name(mi, "Music")
		AudioServer.set_bus_send(mi, "Master")
	music.bus = "Music"
	heart.bus = "Music"
	_apply_settings()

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

func _speak(id: String, priority := true) -> void:
	if not LINES.has(id):
		return
	if spoken.has(id):
		return
	if not priority and (dlg_playing != "" or dlg_queue.size() > 0):
		return
	dlg_queue.append(id)
	if dlg_playing == "":
		_next_line()

func _next_line() -> void:
	if dlg_queue.is_empty():
		dlg_playing = ""
		dlg_fallback = 0.0
		if sub_label != null:
			sub_label.text = ""
		return
	var id: String = dlg_queue.pop_front()
	spoken[id] = true
	dlg_playing = id
	var txt: String = LINES.get(id, "")
	if sub_label != null:
		sub_label.text = txt
	dlg_fallback = clampf(float(txt.length()) * 0.062 + 1.2, 2.0, 14.0)
	var p := "res://assets/aud/lines/" + id + ".mp3"
	if ResourceLoader.exists(p):
		var st = load(p)
		if st != null:
			voice.stream = st
			voice.volume_db = -2.0
			voice.play()
			return
	voice.stream = null

func _line_finished() -> void:
	if dlg_playing != "":
		_next_line()

func _dialog_tick(delta: float) -> void:
	if dlg_playing == "":
		return
	if voice.stream == null or not voice.playing:
		dlg_fallback -= delta
		if dlg_fallback <= 0.0:
			_next_line()

func _mk_touch_btn(txt: String, al: float, at: float, ar: float, ab: float, ol: float, ot: float, or_: float, ob: float) -> Button:
	var b := Button.new()
	b.text = txt
	b.anchor_left = al
	b.anchor_top = at
	b.anchor_right = ar
	b.anchor_bottom = ab
	b.offset_left = ol
	b.offset_top = ot
	b.offset_right = or_
	b.offset_bottom = ob
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.modulate = Color(1, 1, 1, 0.86)
	hud.add_child(b)
	return b

func _mk_round_sb(bg: Color, br: Color, radius: int, bw: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = br
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	return sb

func _mk_icon_btn(ic: String, al: float, at: float, ar: float, ab: float, ol: float, ot: float, or_: float, ob: float, isz: int = 44) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.anchor_left = al
	b.anchor_top = at
	b.anchor_right = ar
	b.anchor_bottom = ab
	b.offset_left = ol
	b.offset_top = ot
	b.offset_right = or_
	b.offset_bottom = ob
	var nsb := _mk_round_sb(Color(0.035, 0.042, 0.06, 0.44), Color(1, 1, 1, 0.22), 40, 2)
	nsb.shadow_color = Color(0, 0, 0, 0.38)
	nsb.shadow_size = 10
	nsb.shadow_offset = Vector2(0, 3)
	var hsb := _mk_round_sb(Color(0.07, 0.08, 0.11, 0.55), Color(1, 1, 1, 0.34), 40, 2)
	hsb.shadow_color = Color(0, 0, 0, 0.4)
	hsb.shadow_size = 12
	var psb := _mk_round_sb(Color(0.72, 0.5, 0.22, 0.85), Color(1, 0.92, 0.75, 0.8), 40, 2)
	psb.shadow_color = Color(0.9, 0.62, 0.3, 0.45)
	psb.shadow_size = 14
	b.add_theme_stylebox_override("normal", nsb)
	b.add_theme_stylebox_override("hover", hsb)
	b.add_theme_stylebox_override("pressed", psb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_constant_override("icon_max_width", isz)
	var ip := "res://assets/ui/" + ic + ".png"
	if ResourceLoader.exists(ip):
		b.icon = load(ip) as Texture2D
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_color_override("icon_normal_color", Color(0.93, 0.94, 0.98, 0.92))
		b.add_theme_color_override("icon_pressed_color", Color(1.0, 0.88, 0.55, 1.0))
		b.add_theme_color_override("icon_hover_color", Color(1, 1, 1, 1))
	b.modulate = Color(1, 1, 1, 0.94)
	hud.add_child(b)
	return b

func _ui() -> void:
	hud = CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var heart_ic := TextureRect.new()
	heart_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/ic_heart.png"):
		heart_ic.texture = load("res://assets/ui/ic_heart.png") as Texture2D
	heart_ic.position = Vector2(20, 16)
	heart_ic.size = Vector2(24, 24)
	hud.add_child(heart_ic)
	var hp_bg := Panel.new()
	hp_bg.position = Vector2(54, 16)
	hp_bg.size = Vector2(236, 22)
	hp_bg.add_theme_stylebox_override("panel", _mk_round_sb(Color(0.035, 0.04, 0.06, 0.62), Color(1, 1, 1, 0.14), 11))
	hud.add_child(hp_bg)
	hp_fill = Panel.new()
	hp_fill.position = Vector2(3, 3)
	hp_fill.size = Vector2(230, 16)
	hp_fill.add_theme_stylebox_override("panel", _mk_round_sb(Color(0.84, 0.2, 0.24, 1.0), Color(0, 0, 0, 0), 8, 0))
	hp_bg.add_child(hp_fill)
	var st_ic := TextureRect.new()
	st_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	st_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/ic_bolt.png"):
		st_ic.texture = load("res://assets/ui/ic_bolt.png") as Texture2D
	st_ic.position = Vector2(22, 44)
	st_ic.size = Vector2(20, 20)
	hud.add_child(st_ic)
	var st_bg := Panel.new()
	st_bg.position = Vector2(54, 45)
	st_bg.size = Vector2(200, 14)
	st_bg.add_theme_stylebox_override("panel", _mk_round_sb(Color(0.035, 0.04, 0.06, 0.62), Color(1, 1, 1, 0.12), 7))
	hud.add_child(st_bg)
	st_fill = Panel.new()
	st_fill.position = Vector2(3, 3)
	st_fill.size = Vector2(194, 8)
	st_fill.add_theme_stylebox_override("panel", _mk_round_sb(Color(0.96, 0.8, 0.38, 1.0), Color(0, 0, 0, 0), 4, 0))
	st_bg.add_child(st_fill)
	obj_label = Label.new()
	obj_label.text = ""
	obj_label.anchor_left = 1.0
	obj_label.anchor_right = 1.0
	obj_label.offset_left = -520
	obj_label.offset_right = -120
	obj_label.offset_top = 20
	obj_label.offset_bottom = 96
	obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	obj_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obj_label.add_theme_font_size_override("font_size", 20)
	obj_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	hud.add_child(obj_label)
	sub_label = Label.new()
	sub_label.text = ""
	sub_label.anchor_left = 0.5
	sub_label.anchor_right = 0.5
	sub_label.anchor_top = 1.0
	sub_label.anchor_bottom = 1.0
	sub_label.offset_left = -460
	sub_label.offset_right = 460
	sub_label.offset_top = -330
	sub_label.offset_bottom = -220
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_label.add_theme_font_size_override("font_size", 22)
	sub_label.add_theme_color_override("font_color", Color(0.98, 0.93, 0.82))
	sub_layer = CanvasLayer.new()
	sub_layer.layer = 13
	add_child(sub_layer)
	sub_layer.add_child(sub_label)
	msg_label = Label.new()
	msg_label.anchor_left = 0.5
	msg_label.anchor_right = 0.5
	msg_label.anchor_top = 1.0
	msg_label.anchor_bottom = 1.0
	msg_label.offset_left = -360
	msg_label.offset_right = 360
	msg_label.offset_top = -150
	msg_label.offset_bottom = -106
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.add_theme_font_size_override("font_size", 20)
	msg_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.7))
	hud.add_child(msg_label)
	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_top = -34.0
	hint_label.offset_bottom = -8.0
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.68, 0.9))
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hint_label)
	card_layer = CanvasLayer.new()
	card_layer.layer = 12
	add_child(card_layer)
	card_title = Label.new()
	card_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_title.offset_top = -60
	card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card_title.add_theme_font_size_override("font_size", 54)
	card_title.add_theme_color_override("font_color", Color(0.96, 0.9, 0.78))
	card_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	card_title.add_theme_constant_override("outline_size", 10)
	card_layer.add_child(card_title)
	card_sub = Label.new()
	card_sub.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_sub.offset_top = 44
	card_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card_sub.add_theme_font_size_override("font_size", 24)
	card_sub.add_theme_color_override("font_color", Color(0.82, 0.78, 0.68))
	card_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	card_sub.add_theme_constant_override("outline_size", 6)
	card_layer.add_child(card_sub)
	card_a = 0.0
	red = ColorRect.new()
	red.color = Color(0.6, 0.02, 0.08, 0.0)
	red.set_anchors_preset(Control.PRESET_FULL_RECT)
	red.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(red)
	joy_base = ColorRect.new()
	joy_base.color = Color(0.9, 0.86, 0.76, 0.16)
	joy_base.size = Vector2(84, 84)
	joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_base.visible = false
	hud.add_child(joy_base)
	joy_knob = ColorRect.new()
	joy_knob.color = Color(0.95, 0.9, 0.8, 0.45)
	joy_knob.size = Vector2(36, 36)
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_knob.visible = false
	hud.add_child(joy_knob)
	var pause_btn := _mk_icon_btn("ic_pause", 1.0, 0.0, 1.0, 0.0, -82.0, 16.0, -22.0, 76.0, 30)
	pause_btn.pressed.connect(_toggle_pause)
	touch_btns.append(pause_btn)
	var use_btn := _mk_icon_btn("ic_hand", 1.0, 1.0, 1.0, 1.0, -136.0, -136.0, -24.0, -24.0, 56)
	use_btn.button_down.connect(_use_down)
	use_btn.button_up.connect(_use_up)
	use_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	touch_btns.append(use_btn)
	var light_btn := _mk_icon_btn("ic_torch", 1.0, 1.0, 1.0, 1.0, -136.0, -244.0, -40.0, -148.0, 52)
	light_btn.pressed.connect(_toggle_torch)
	touch_btns.append(light_btn)
	var run_btn2 := _mk_icon_btn("ic_run", 1.0, 1.0, 1.0, 1.0, -244.0, -136.0, -148.0, -40.0, 52)
	run_btn = run_btn2
	run_btn.pressed.connect(_toggle_run)
	touch_btns.append(run_btn2)
	crouch_btn = _mk_icon_btn("ic_crouch", 0.0, 1.0, 0.0, 1.0, 22.0, -120.0, 118.0, -24.0, 52)
	crouch_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	crouch_btn.pressed.connect(_toggle_crouch)
	touch_btns.append(crouch_btn)
	flare_btn = _mk_icon_btn("ic_flare", 1.0, 1.0, 1.0, 1.0, -334.0, -136.0, -252.0, -54.0, 44)
	flare_btn.visible = false
	flare_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	flare_btn.pressed.connect(_fire_flare)
	touch_btns.append(flare_btn)
	pause_layer = CanvasLayer.new()
	pause_layer.layer = 10
	add_child(pause_layer)
	var pdim := ColorRect.new()
	pdim.color = Color(0.02, 0.01, 0.03, 0.82)
	pdim.set_anchors_preset(Control.PRESET_FULL_RECT)
	pdim.visible = false
	pause_layer.add_child(pdim)
	pause_layer.set_meta("dim", pdim)
	var pbox := VBoxContainer.new()
	pbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	pbox.alignment = BoxContainer.ALIGNMENT_CENTER
	pbox.add_theme_constant_override("separation", 18)
	pdim.add_child(pbox)
	var ptitle := Label.new()
	ptitle.text = "PAUSED"
	ptitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ptitle.add_theme_font_size_override("font_size", 54)
	ptitle.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	pbox.add_child(ptitle)
	pres_btn = _menu_button("RESUME", pbox, 30)
	pres_btn.pressed.connect(_toggle_pause)
	var pctr := _menu_button("CONTROLS", pbox, 24)
	pctr.pressed.connect(_show_controls)
	pset_btn = _menu_button("SETTINGS", pbox, 22)
	pset_btn.pressed.connect(_open_settings)
	prestart_btn = _menu_button("RESTART CHAPTER", pbox, 22)
	prestart_btn.pressed.connect(_pause_restart)
	var pquit := _menu_button("QUIT", pbox, 20)
	pquit.pressed.connect(func() -> void: get_tree().quit())
	end_layer = CanvasLayer.new()
	end_layer.layer = 12
	add_child(end_layer)
	var edim := ColorRect.new()
	edim.color = Color(0.02, 0.01, 0.03, 0.88)
	edim.set_anchors_preset(Control.PRESET_FULL_RECT)
	edim.visible = false
	end_layer.add_child(edim)
	end_layer.set_meta("dim", edim)
	var ebox := VBoxContainer.new()
	ebox.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebox.alignment = BoxContainer.ALIGNMENT_CENTER
	ebox.add_theme_constant_override("separation", 18)
	edim.add_child(ebox)
	end_title = Label.new()
	end_title.text = "CAUGHT"
	end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_title.add_theme_font_size_override("font_size", 96)
	end_title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.77))
	ebox.add_child(end_title)
	end_body = Label.new()
	end_body.text = ""
	end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	end_body.custom_minimum_size = Vector2(760, 0)
	end_body.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	end_body.add_theme_font_size_override("font_size", 26)
	end_body.add_theme_color_override("font_color", Color(0.86, 0.81, 0.73))
	ebox.add_child(end_body)
	var retry := Button.new()
	retry.text = "TRY AGAIN"
	retry.custom_minimum_size = Vector2(460, 84)
	retry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_btn(retry, 24, true)
	retry.pressed.connect(_end_button)
	end_btn = retry
	ebox.add_child(retry)
	# opening card (from the web build)
	intro_layer = CanvasLayer.new()
	intro_layer.layer = 16
	add_child(intro_layer)
	var idim := ColorRect.new()
	idim.color = Color(0.02, 0.015, 0.03, 0.9)
	idim.set_anchors_preset(Control.PRESET_FULL_RECT)
	intro_layer.add_child(idim)
	var ibox := VBoxContainer.new()
	ibox.set_anchors_preset(Control.PRESET_FULL_RECT)
	ibox.alignment = BoxContainer.ALIGNMENT_CENTER
	ibox.add_theme_constant_override("separation", 22)
	idim.add_child(ibox)
	var ititle := Label.new()
	ititle.text = "THE MOTH KEEPER"
	ititle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ititle.add_theme_font_size_override("font_size", 52)
	ititle.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	ibox.add_child(ititle)
	var ibody := Label.new()
	ibody.text = "Your brother Kofi took a night job here, minding Mrs. Vale's silk moths. Three weeks ago he stopped answering.\n\nKofi sleeps with a light on. He always has.\n\nThe front door was unlocked."
	ibody.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ibody.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ibody.custom_minimum_size = Vector2(780, 0)
	ibody.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ibody.add_theme_font_size_override("font_size", 22)
	ibody.add_theme_color_override("font_color", Color(0.9, 0.86, 0.76))
	ibox.add_child(ibody)
	var gobtn := Button.new()
	gobtn.text = "GO IN"
	gobtn.custom_minimum_size = Vector2(320, 72)
	gobtn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_btn(gobtn, 26, true)
	gobtn.pressed.connect(_begin_intro)
	ibox.add_child(gobtn)
	intro_go = gobtn
	intro_go.visible = false
	var ibar_bg := StyleBoxFlat.new()
	ibar_bg.bg_color = Color(0.1, 0.09, 0.1, 0.95)
	ibar_bg.set_corner_radius_all(6)
	ibar_bg.border_color = Color(0.45, 0.36, 0.25, 0.9)
	ibar_bg.set_border_width_all(1)
	var ibar_fill := StyleBoxFlat.new()
	ibar_fill.bg_color = Color(0.86, 0.62, 0.3, 1.0)
	ibar_fill.set_corner_radius_all(6)
	intro_bar = ProgressBar.new()
	intro_bar.show_percentage = false
	intro_bar.custom_minimum_size = Vector2(560, 12)
	intro_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	intro_bar.add_theme_stylebox_override("background", ibar_bg)
	intro_bar.add_theme_stylebox_override("fill", ibar_fill)
	intro_bar.value = 0.0
	ibox.add_child(intro_bar)
	var iload := Label.new()
	iload.text = "LOADING THE HOUSE..."
	iload.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	iload.add_theme_font_size_override("font_size", 14)
	iload.add_theme_color_override("font_color", Color(0.62, 0.56, 0.46))
	ibox.add_child(iload)
	intro_layer.visible = false
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 14
	add_child(menu_layer)
	var mdim := ColorRect.new()
	mdim.color = Color(0.02, 0.01, 0.03, 0.86)
	mdim.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(mdim)
	var mbox := VBoxContainer.new()
	mbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	mbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mbox.add_theme_constant_override("separation", 20)
	mdim.add_child(mbox)
	var mtitle := Label.new()
	mtitle.text = "THE MOTH KEEPER"
	mtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mtitle.add_theme_font_size_override("font_size", 100)
	mtitle.add_theme_color_override("font_color", Color(0.96, 0.91, 0.78))
	mbox.add_child(mtitle)
	var mline := ColorRect.new()
	mline.color = Color(0.62, 0.5, 0.34, 0.9)
	mline.custom_minimum_size = Vector2(760, 4)
	mline.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mbox.add_child(mline)
	var msub := Label.new()
	msub.text = "One night. One house. Keep the light."
	msub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msub.add_theme_font_size_override("font_size", 28)
	msub.add_theme_color_override("font_color", Color(0.78, 0.66, 0.5))
	mbox.add_child(msub)
	play_btn = _menu_button("PLAY", mbox, 30)
	play_btn.custom_minimum_size = Vector2(560, 92)
	play_btn.pressed.connect(_start_game)
	var mctr := _menu_button("CONTROLS", mbox, 24)
	mctr.pressed.connect(_show_controls)
	var mset := _menu_button("SETTINGS", mbox, 24)
	mset.pressed.connect(_open_settings)
	var mquit := _menu_button("QUIT", mbox, 20)
	mquit.pressed.connect(func() -> void: get_tree().quit())
	var mhelp := Label.new()
	mhelp.text = "Gamepad or touch — controls switch automatically"
	mhelp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mhelp.add_theme_font_size_override("font_size", 18)
	mhelp.add_theme_color_override("font_color", Color(0.6, 0.58, 0.66))
	mbox.add_child(mhelp)
	var mver := Label.new()
	mver.text = "v1.0 · a Pally build"
	mver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mver.add_theme_font_size_override("font_size", 13)
	mver.add_theme_color_override("font_color", Color(0.42, 0.4, 0.48))
	mbox.add_child(mver)
	_build_settings_ui()
	_build_controls_ui()
	_build_trans_ui()

func _btn_box(bg: Color, edge: Color, ew: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(14)
	sb.border_color = edge
	sb.set_border_width_all(ew)
	sb.content_margin_left = 36.0
	sb.content_margin_right = 36.0
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	return sb

func _style_btn(b: Button, fs: int, primary := false) -> void:
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", Color(0.98, 0.94, 0.86) if primary else Color(0.9, 0.85, 0.76))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.9))
	b.add_theme_color_override("font_pressed_color", Color(0.92, 0.7, 0.4))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.97, 0.9))
	if primary:
		b.add_theme_stylebox_override("normal", _btn_box(Color(0.5, 0.33, 0.14, 0.96), Color(0.86, 0.66, 0.36, 1.0), 2))
		b.add_theme_stylebox_override("hover", _btn_box(Color(0.62, 0.42, 0.18, 0.98), Color(1.0, 0.82, 0.5, 1.0), 2))
		b.add_theme_stylebox_override("pressed", _btn_box(Color(0.38, 0.25, 0.1, 1.0), Color(0.86, 0.66, 0.36, 1.0), 2))
	else:
		b.add_theme_stylebox_override("normal", _btn_box(Color(0.09, 0.085, 0.11, 0.88), Color(0.4, 0.34, 0.3, 0.9), 1))
		b.add_theme_stylebox_override("hover", _btn_box(Color(0.16, 0.14, 0.16, 0.95), Color(0.86, 0.66, 0.36, 0.95), 1))
		b.add_theme_stylebox_override("pressed", _btn_box(Color(0.22, 0.17, 0.1, 0.98), Color(0.86, 0.66, 0.36, 1.0), 1))
	if primary:
		b.add_theme_stylebox_override("focus", _btn_box(Color(0.62, 0.42, 0.18, 0.98), Color(1.0, 0.82, 0.5, 1.0), 2))
	else:
		b.add_theme_stylebox_override("focus", _btn_box(Color(0.16, 0.14, 0.16, 0.95), Color(0.86, 0.66, 0.36, 0.95), 1))

func _menu_button(txt: String, parent: Control, fs: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(560, 80)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_btn(b, fs, fs >= 28)
	parent.add_child(b)
	return b

func _build_settings_ui() -> void:
	settings_layer = CanvasLayer.new()
	settings_layer.layer = 15
	add_child(settings_layer)
	var sdim := ColorRect.new()
	sdim.color = Color(0.02, 0.01, 0.03, 0.94)
	sdim.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_layer.add_child(sdim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 20)
	sdim.add_child(box)
	var ttl := Label.new()
	ttl.text = "SETTINGS"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 72)
	ttl.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	box.add_child(ttl)
	set_sens_slider = _slider_row(box, "Look sensitivity", 0.3, 2.5, 0.05, set_sens)
	set_sens_slider.value_changed.connect(func(v: float) -> void:
		set_sens = v
		_save_settings())
	set_master_slider = _slider_row(box, "Master volume", 0.0, 1.0, 0.01, set_master)
	set_master_slider.value_changed.connect(func(v: float) -> void:
		set_master = v
		_apply_settings()
		_save_settings())
	set_music_slider = _slider_row(box, "Music volume", 0.0, 1.0, 0.01, set_music)
	set_music_slider.value_changed.connect(func(v: float) -> void:
		set_music = v
		_apply_settings()
		_save_settings())
	set_invert_btn = _check_row(box, "Invert look (Y)", set_invert)
	set_invert_btn.toggled.connect(func(on: bool) -> void:
		set_invert = on
		_save_settings())
	set_smooth_btn = _check_row(box, "Smooth look (damping)", set_smooth)
	set_smooth_btn.toggled.connect(func(on: bool) -> void:
		set_smooth = on
		_save_settings())
	set_stalker_alt_btn = _check_row(box, "Alt stalker (the spider)", set_stalker_alt)
	set_stalker_alt_btn.toggled.connect(func(on: bool) -> void:
		set_stalker_alt = on
		if on:
			_ensure_alt()
		_save_settings())
	var back := _menu_button("BACK", box, 22)
	back.pressed.connect(_close_settings)
	settings_layer.visible = false

func _build_controls_ui() -> void:
	controls_layer = CanvasLayer.new()
	controls_layer.layer = 17
	add_child(controls_layer)
	var cdim := ColorRect.new()
	cdim.color = Color(0.02, 0.01, 0.03, 0.94)
	cdim.set_anchors_preset(Control.PRESET_FULL_RECT)
	controls_layer.add_child(cdim)
	var cbox := VBoxContainer.new()
	cbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	cbox.alignment = BoxContainer.ALIGNMENT_CENTER
	cbox.add_theme_constant_override("separation", 16)
	cdim.add_child(cbox)
	var ctitle := Label.new()
	ctitle.text = "CONTROLS"
	ctitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctitle.add_theme_font_size_override("font_size", 72)
	ctitle.add_theme_color_override("font_color", Color(0.96, 0.91, 0.78))
	cbox.add_child(ctitle)
	var ghead := Label.new()
	ghead.text = "GAMEPAD (shown automatically when a controller connects)"
	ghead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ghead.add_theme_font_size_override("font_size", 22)
	ghead.add_theme_color_override("font_color", Color(0.9, 0.68, 0.38))
	cbox.add_child(ghead)
	var gbody := Label.new()
	gbody.text = "Left stick  Move        Right stick  Look\nA  Use / Open / Take / Hide        X  Torch\nB  Crouch        Y  Run        START  Pause"
	gbody.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gbody.add_theme_font_size_override("font_size", 26)
	gbody.add_theme_color_override("font_color", Color(0.9, 0.86, 0.76))
	cbox.add_child(gbody)
	var thead := Label.new()
	thead.text = "TOUCH (on-screen buttons, shown when no controller is connected)"
	thead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	thead.add_theme_font_size_override("font_size", 22)
	thead.add_theme_color_override("font_color", Color(0.9, 0.68, 0.38))
	cbox.add_child(thead)
	var tbody := Label.new()
	tbody.text = "Drag left side  Move        Drag right side  Look\nHand button  Use / Open / Take / Hide\nTorch button  Torch        Run button  Run        Crouch button  Crouch\nTop-right  Pause"
	tbody.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tbody.add_theme_font_size_override("font_size", 24)
	tbody.add_theme_color_override("font_color", Color(0.9, 0.86, 0.76))
	cbox.add_child(tbody)
	var cback := _menu_button("BACK", cbox, 24)
	cback.pressed.connect(_close_controls)
	controls_layer.visible = false

func _slider_row(parent: Control, label_text: String, mn: float, mx: float, step: float, val: float) -> HSlider:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	parent.add_child(row)
	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size = Vector2(260, 0)
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.step = step
	sl.value = val
	sl.custom_minimum_size = Vector2(340, 36)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sl)
	return sl

func _check_row(parent: Control, label_text: String, on: bool) -> CheckButton:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	parent.add_child(row)
	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size = Vector2(260, 0)
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	row.add_child(l)
	var c := CheckButton.new()
	c.button_pressed = on
	c.custom_minimum_size = Vector2(120, 40)
	row.add_child(c)
	return c

func _build_trans_ui() -> void:
	trans_layer = CanvasLayer.new()
	trans_layer.layer = 15
	add_child(trans_layer)
	trans_dim = ColorRect.new()
	trans_dim.color = Color(0.02, 0.01, 0.03, 0.0)
	trans_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	trans_layer.add_child(trans_dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	trans_dim.add_child(box)
	trans_title = Label.new()
	trans_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trans_title.add_theme_font_size_override("font_size", 46)
	trans_title.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	box.add_child(trans_title)
	trans_sub = Label.new()
	trans_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trans_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trans_sub.custom_minimum_size = Vector2(760, 0)
	trans_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	trans_sub.add_theme_font_size_override("font_size", 20)
	trans_sub.add_theme_color_override("font_color", Color(0.8, 0.76, 0.68))
	box.add_child(trans_sub)
	trans_layer.visible = false

func _load_settings() -> void:
	var e := cfg.load(CFG_PATH)
	if e == OK:
		set_sens = float(cfg.get_value("input", "sens", 1.0))
		set_invert = bool(cfg.get_value("input", "invert_y", false))
		set_smooth = bool(cfg.get_value("input", "smooth", true))
		set_master = float(cfg.get_value("audio", "master", 0.9))
		set_music = float(cfg.get_value("audio", "music", 0.8))
		set_stalker_alt = bool(cfg.get_value("game", "stalker_alt", false))
	_apply_settings()

func _save_settings() -> void:
	cfg.set_value("input", "sens", set_sens)
	cfg.set_value("input", "invert_y", set_invert)
	cfg.set_value("input", "smooth", set_smooth)
	cfg.set_value("audio", "master", set_master)
	cfg.set_value("audio", "music", set_music)
	cfg.set_value("game", "stalker_alt", set_stalker_alt)
	cfg.save(CFG_PATH)

func _apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, set_master)))
	var mi := AudioServer.get_bus_index("Music")
	if mi >= 0:
		AudioServer.set_bus_volume_db(mi, linear_to_db(maxf(0.0001, set_music)))

func _open_settings() -> void:
	settings_open = true
	settings_layer.visible = true
	if state == "playing":
		state = "paused"
	if pause_layer != null:
		pause_layer.get_meta("dim").visible = false
	if set_sens_slider != null:
		set_sens_slider.grab_focus()

func _close_settings() -> void:
	settings_open = false
	settings_layer.visible = false
	if state == "paused":
		if pause_layer != null:
			pause_layer.get_meta("dim").visible = true
		if pres_btn != null:
			pres_btn.grab_focus()
	elif state == "menu":
		if play_btn != null:
			play_btn.grab_focus()

func _pause_restart() -> void:
	pause_layer.get_meta("dim").visible = false
	_retry_chapter()

func _start_transition(i: int) -> void:
	if trans_layer == null:
		return
	trans_title.text = CHAPTER_TITLES[clampi(i, 0, 4)]
	trans_sub.text = CHAPTER_LINES[clampi(i, 0, 4)]
	trans_t = 0.0
	trans_dim.color = Color(0.02, 0.01, 0.03, 0.0)
	trans_title.modulate.a = 0.0
	trans_sub.modulate.a = 0.0
	trans_layer.visible = true
	state = "trans"

func _say(s: String) -> void:
	msg_label.text = s
	msg_t = 3.2

func _input_mode_tick(delta: float) -> void:
	pad_t -= delta
	if pad_t <= 0.0:
		pad_t = 0.35
		_apply_input_mode()

func _apply_input_mode() -> void:
	var pc: bool = pad_force or Input.get_connected_joypads().size() > 0
	if pc != pad_connected:
		pad_connected = pc
	for b in touch_btns:
		if b != null and is_instance_valid(b):
			if b == flare_btn:
				(b as Button).visible = b.get_meta("want_flare", false) and not pad_connected and not hiding
			else:
				(b as Button).visible = not pad_connected
	if hint_label != null:
		if pad_connected:
			hint_label.text = "A  Use   ·   X  Torch   ·   B  Crouch   ·   Y  Run   ·   START  Pause"
		else:
			hint_label.text = "Left stick move · Right side look · Buttons below"

func _act(what: String) -> String:
	if pad_connected:
		return "Press A to " + what
	return "Tap USE to " + what

func _show_controls() -> void:
	if controls_layer != null:
		controls_layer.visible = true
		controls_open = true
		controls_over_pause = state == "paused"
		if controls_over_pause and pause_layer != null:
			pause_layer.get_meta("dim").visible = false

func _close_controls() -> void:
	if controls_layer != null:
		controls_layer.visible = false
		controls_open = false
		if controls_over_pause and state == "paused" and pause_layer != null:
			pause_layer.get_meta("dim").visible = true
		controls_over_pause = false

func _show_menu() -> void:
	state = "menu"
	menu_layer.visible = true
	if trans_layer != null:
		trans_layer.visible = false
	if settings_layer != null:
		settings_layer.visible = false
	if hud != null:
		hud.visible = false
	if exterior != null:
		exterior.visible = false
	if moon != null:
		moon.visible = false
	if moth != null:
		moth.visible = false
	play_btn.grab_focus()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _auto_resume(rc: int) -> void:
	if card_tw != null and card_tw.is_valid():
		card_tw.kill()
	card_a = 0.0
	menu_layer.visible = false
	intro_layer.visible = false
	if hud != null:
		hud.visible = true
	if exterior != null:
		exterior.visible = false
	if moon != null:
		moon.visible = false
	if world_env != null:
		world_env.fog_density = 0.04
		world_env.background_color = Color(0.01, 0.01, 0.02)
	if music.stream != null and not music.playing:
		music.play()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if sub_label != null:
		sub_label.visible = true
	_enter_chapter(clampi(rc, 0, 4))

func _retry_chapter() -> void:
	Engine.set_meta("mk_retry_ch", chapter)
	get_tree().reload_current_scene()

func _end_button() -> void:
	if state == "dead":
		_retry_chapter()
	else:
		Engine.remove_meta("mk_retry_ch")
		get_tree().reload_current_scene()

func _use_down() -> void:
	use_held = true
	_use()

func _use_up() -> void:
	use_held = false

func _boost_power() -> void:
	for e in lamps:
		if e.size() > 4 and not bool(e[4]):
			e[4] = true
			e[1] = float(e[1]) * 1.9

func _start_game() -> void:
	menu_layer.visible = false
	if hud != null:
		hud.visible = true
	state = "card"
	if sub_label != null:
		sub_label.visible = true
	if exterior != null:
		exterior.visible = true
	if moon != null:
		moon.visible = true
	if world_env != null:
		world_env.fog_density = 0.011
		world_env.fog_light_color = Color(0.07, 0.09, 0.14)
		world_env.background_color = Color(0.01, 0.016, 0.04)
	if moth != null:
		moth.visible = false
	player.position = EX_START
	yaw = 0.0
	pitch = 0.0
	vel = Vector3.ZERO
	player.rotation.y = 0.0
	cam.rotation.x = 0.0
	torch_on = true
	torch.visible = true
	hp = 100.0
	stamina = 100.0
	battery = 100.0
	obj_label.text = "Go to the house on Alder Row"
	intro_layer.visible = true
	if intro_bar != null:
		intro_bar.value = 0.0
	if intro_go != null:
		intro_go.visible = false
	if intro_tw != null and intro_tw.is_valid():
		intro_tw.kill()
	intro_tw = create_tween()
	intro_tw.tween_property(intro_bar, "value", 100.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	intro_tw.tween_callback(func() -> void:
		if intro_go != null:
			intro_go.visible = true
			intro_go.grab_focus())
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _begin_intro() -> void:
	intro_layer.visible = false
	state = "intro"
	if music.stream != null and not music.playing:
		music.play()
	_speak("n0")
	msg_t = 0.0

func _enter_chapter(i: int) -> void:
	if exterior != null:
		exterior.visible = false
	if moon != null:
		moon.visible = false
	if world_env != null:
		world_env.fog_density = 0.04
		world_env.background_color = Color(0.01, 0.01, 0.02)
	if moth != null:
		moth.visible = true
	if hud != null:
		hud.visible = true
	state = "playing"
	chapter = i
	var r = RM[i]
	var ox: float = r["ox"]
	var d: float = r["d"]
	player.position = Vector3(ox, 0.3, d * 0.5 - 2.0)
	yaw = 0.0
	pitch = 0.0
	vel = Vector3.ZERO
	hp = 100.0
	obj_done = false
	phone_hold = 0.0
	phone_line = false
	hiding = false
	crouching = false
	if crouch_btn != null:
		crouch_btn.modulate = Color(1, 1, 1, 0.94)
	use_held = false
	power = i > 1
	has_lantern = i > 2
	has_key = i > 0
	if power:
		_boost_power()
	if heart.stream != null and not heart.playing:
		heart.play()
	moth.position = Vector3(ox + 0.5, 2.05, d * 0.5 - minf(7.5, d * 0.55))
	reveal_t = 4.5
	moth.look_at(Vector3(ox, 1.7, d * 0.5 - 0.5), Vector3.UP)
	mstate = "patrol"
	ai_lunge_t = 0.0
	ai_lunge_cd = 0.0
	ai_withdraw_t = 0.0
	ai_stalk_t = 0.0
	ai_round = 0
	encounter_t = 0.0
	wpi = 0
	waypoints = room_wps[i]
	spots = room_spots[i]
	var o: String = room_obj[i]
	if i == 0:
		obj_label.text = "Find her key"
		_speak("n1")
		_speak("v8")
	elif o == "fuse":
		obj_label.text = "Restore the power"
		_speak("n2")
		_speak("e3")
	elif o == "lantern":
		obj_label.text = "Find her lantern"
		_speak("n3")
	elif o == "phone":
		obj_label.text = "Call for help"
		_speak("n4")
		_speak("k0")
	else:
		obj_label.text = "Climb out the window"
		_speak("n5")
		_speak("k3")
	_show_card("CHAPTER " + str(i + 1), ["THE LIBRARY", "THE CELLAR", "THE ATTIC", "THE KITCHEN", "THE BATHROOM"][i])
	if smoke_mode or shot_mode:
		state = "playing"
	else:
		_start_transition(i)

func _toggle_run() -> void:
	sprint_tog = not sprint_tog
	if run_btn != null:
		run_btn.modulate = Color(1.0, 0.86, 0.52, 1.0) if sprint_tog else Color(1, 1, 1, 0.94)

func _toggle_crouch() -> void:
	if state != "playing" and state != "intro":
		return
	crouching = not crouching
	if crouch_btn != null:
		crouch_btn.modulate = Color(0.62, 0.86, 1.0, 1.0) if crouching else Color(1, 1, 1, 0.94)

func _toggle_torch() -> void:
	if battery > 0.0 and (state == "playing" or state == "intro"):
		torch_on = not torch_on
		torch.visible = torch_on
		if sfx_click.stream != null:
			sfx_click.play()

func _toggle_pause() -> void:
	if settings_open:
		_close_settings()
		return
	if state == "playing":
		state = "paused"
		pause_layer.get_meta("dim").visible = true
		if sub_label != null:
			sub_label.visible = false
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if pres_btn != null:
			pres_btn.grab_focus()
	elif state == "paused":
		state = "playing"
		pause_layer.get_meta("dim").visible = false
		if sub_label != null:
			sub_label.visible = not hiding
		get_viewport().gui_release_focus()
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _end_game(won: bool) -> void:
	if state == "dead" or state == "won":
		return
	state = "won" if won else "dead"
	if play_mode and not won:
		_bot_want("bot_death")
	end_title.text = "YOU ESCAPED" if won else "CAUGHT"
	if won:
		end_body.text = "She stops where the gate lamps begin, and calls a name that is not yours.\n\nIn the car, Kofi sleeps with the cabin light on. A moth taps at his window the whole way home."
	else:
		end_body.text = "\u201cEli,\u201d she whispers, and begins to wrap you."
	if end_btn != null:
		end_btn.text = "PLAY AGAIN" if won else "TRY AGAIN"
	if won:
		wcine_on = true
		wcine_t = 0.0
		end_layer.get_meta("dim").visible = false
		wcine_yaw = yaw
		var wn = room_nodes[4].get("node") if room_nodes.size() > 4 else null
		if wn != null and is_instance_valid(wn):
			var wdx: float = wn.position.x - player.position.x
			var wdz: float = wn.position.z - player.position.z
			if Vector2(wdx, wdz).length() > 0.2:
				wcine_yaw = atan2(-wdx, -wdz)
		if hud != null:
			hud.visible = false
	else:
		dcine_on = true
		dcine_t = 0.0
		dcine_yaw = yaw
		dcine_pitch = -0.06
		if moth != null and is_instance_valid(moth):
			var mdx: float = moth.position.x - player.position.x
			var mdz: float = moth.position.z - player.position.z
			if Vector2(mdx, mdz).length() > 0.2:
				dcine_yaw = atan2(-mdx, -mdz)
		if hud != null:
			hud.visible = false
	if sub_label != null:
		sub_label.visible = false
	music.stop()
	heart.stop()
	if won:
		_speak("v7")
		_speak("k4")
		_speak("e1")
		_speak("e2")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _damage(amount: float, from: Vector3) -> void:
	if play_mode:
		bot_hits += 1
		print("BOT_HIT ch=" + str(chapter) + " dmg=" + str(int(amount)) + " pos=(" + str(snappedf(player.position.x, 0.1)) + "," + str(snappedf(player.position.z, 0.1)) + ")")
		hp = 100.0
		return
	hp = max(0.0, hp - amount)
	hurt_t = 0.5
	if sfx.stream != null:
		sfx.play()
	var push := player.position - from
	push.y = 0.0
	if push.length() > 0.01:
		vel += push.normalized() * 7.0
	if hp <= 0.0:
		_end_game(false)

func _near(p: Vector3, r: float) -> bool:
	return Vector2(p.x - player.position.x, p.z - player.position.z).length() < r

func _nearest_spot() -> int:
	var best := -1
	var bd := 2.4
	for i in range(spots.size()):
		var e = spots[i]
		var c: Vector3 = (e[0] as Node3D).position
		var d: float = Vector2(c.x - player.position.x, c.z - player.position.z).length()
		if d < bd:
			bd = d
			best = i
	return best

func _use() -> void:
	if state == "intro":
		var dd: float = Vector2(player.position.x - EX_DOOR.x, player.position.z - EX_DOOR.z).length()
		if dd < 3.8:
			_enter_chapter(0)
		return
	if state != "playing":
		return
	if hiding:
		_hide_exit()
		return
	if flare_pick != null and is_instance_valid(flare_pick) and _near(flare_pick.position, 2.0):
		flare_have = true
		flare_pick.queue_free()
		flare_pick = null
		if flare_model != null:
			flare_model.visible = true
		if flare_btn != null:
			flare_btn.set_meta("want_flare", true)
			flare_btn.visible = not pad_connected
			flare_btn.disabled = false
			flare_btn.modulate = Color(1, 1, 1, 0.94)
		msg_label.text = "FLARE GUN — one shot. Use the flare button."
		msg_t = 4.0
		return
	if not obj_done:
		if chapter < 4:
			var dn0: Node3D = room_doors[chapter]
			if dn0 != null and _near(dn0.position, 2.4):
				if sfx_door.stream != null:
					sfx_door.play()
				msg_label.text = "Locked. It won't open until the house is done with you."
				msg_t = 3.6
				print("MK_EARLY_EXIT chapter=" + str(chapter))
				_early_exit_alert()
				return
	var o: String = room_obj[chapter]
	if not obj_done:
		if o == "key":
			var nd = room_nodes[0].get("node")
			if nd != null and _near(nd.position, 2.0):
				obj_done = true
				has_key = true
				nd.queue_free()
				room_nodes[0] = {}
				obj_label.text = "Unlock the front door"
				_speak("n6")
				_speak("v0")
				return
		elif o == "fuse":
			var nd2 = room_nodes[1].get("node")
			if nd2 != null and _near(nd2.position, 2.4):
				obj_done = true
				power = true
				var fm = room_nodes[1].get("mat")
				if fm != null:
					(fm as StandardMaterial3D).emission_energy_multiplier = 3.0
				_boost_power()
				obj_label.text = "Get out"
				_speak("n7")
				_speak("k1")
				return
		elif o == "lantern":
			var nd3 = room_nodes[2].get("node")
			if nd3 != null and _near(nd3.position, 2.2):
				obj_done = true
				has_lantern = true
				nd3.queue_free()
				room_nodes[2] = {}
				obj_label.text = "Get out"
				_speak("n8")
				_speak("v1")
				return
		elif o == "phone":
			var pn0 = room_nodes[3].get("node")
			if pn0 != null and _near(pn0.position, 2.6):
				return
		else:
			var nd4 = room_nodes[4].get("node")
			if nd4 != null and _near(nd4.position, 2.4):
				_end_game(true)
				return
	if obj_done and chapter < 4:
		var dn: Node3D = room_doors[chapter]
		if _near(dn.position, 2.4):
			if not door_opened(chapter):
				_light_door(chapter)
				_speak("n10")
				return
	var si := _nearest_spot()
	if si >= 0:
		_hide_enter(si)

func _early_exit_alert() -> void:
	if encounter_t < calm_t:
		encounter_t = calm_t + 0.01
	if mstate == "patrol" or mstate == "search":
		mstate = "stalk"
		ai_withdraw_t = 0.0

func door_opened(i: int) -> bool:
	return (room_mats[i] as StandardMaterial3D).emission_energy_multiplier > 1.0

func _light_door(i: int) -> void:
	(room_mats[i] as StandardMaterial3D).emission_energy_multiplier = 2.6
	if sfx_door.stream != null:
		sfx_door.play()

func _hide_enter(i: int) -> void:
	if sfx_creak.stream != null:
		sfx_creak.play()
	hiding = true
	hide_spot = spots[i]
	hide_anim = 0.0
	hide_prev = player.position
	var root: Node3D = hide_spot[0]
	hide_known = moth.position.distance_to(root.position) < 7.0
	player.position = root.position + Vector3(0, 0.05, 0)
	vel = Vector3.ZERO
	yaw = root.rotation.y + PI
	_say("Hold still. Do not breathe." if hide_known else "Hidden.")
	_speak("v4", false)

func _hide_exit() -> void:
	hiding = false
	player.position = hide_prev
	var dl: Node3D = hide_spot[1]
	var dr: Node3D = hide_spot[2]
	dl.rotation.y = -1.9
	dr.rotation.y = 1.9

func _unhandled_input(event: InputEvent) -> void:
	if settings_open and event.is_action_pressed("ui_cancel"):
		_close_settings()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and state == "playing" and not hiding:
		if set_smooth:
			look_acc += event.relative
		else:
			yaw -= event.relative.x * 0.0022 * set_sens
			pitch = clamp(pitch - event.relative.y * 0.0022 * set_sens * (-1.0 if set_invert else 1.0), -1.25, 1.25)
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and state == "playing":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			if settings_open:
				_close_settings()
			else:
				_toggle_pause()
		elif event.keycode == KEY_F:
			_toggle_torch()
		elif event.keycode == KEY_E:
			_use()
		elif event.keycode == KEY_C:
			_toggle_crouch()
	elif event is InputEventScreenTouch:
		if state != "playing" and state != "intro":
			return
		var vp: Vector2 = get_viewport().get_visible_rect().size
		var tpos: Vector2 = event.position
		if event.pressed:
			if tpos.x < vp.x * 0.46 and joy_id < 0:
				joy_id = event.index
				joy_origin = tpos
				touch_joy = Vector2.ZERO
				if joy_base != null:
					joy_base.position = tpos - Vector2(42, 42)
					joy_base.visible = true
					joy_knob.position = tpos - Vector2(18, 18)
					joy_knob.visible = true
			elif look_id < 0:
				look_id = event.index
				look_last = tpos
		else:
			if event.index == joy_id:
				joy_id = -1
				touch_joy = Vector2.ZERO
				if joy_base != null:
					joy_base.visible = false
					joy_knob.visible = false
			elif event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		if state != "playing" and state != "intro":
			return
		var dpos: Vector2 = event.position
		if event.index == joy_id:
			var dv: Vector2 = (dpos - joy_origin) / 78.0
			touch_joy = dv.limit_length(1.0)
			if joy_knob != null:
				joy_knob.position = joy_origin + touch_joy * 42.0 - Vector2(18, 18)
		elif event.index == look_id:
			var dd: Vector2 = dpos - look_last
			look_last = dpos
			yaw -= dd.x * 0.004
			pitch = clamp(pitch - dd.y * 0.004, -1.25, 1.25)

func _los(from: Vector3, to: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [player.get_rid()]
	var hit := space.intersect_ray(q)
	return hit.is_empty()

func _bot_want(nm: String) -> void:
	if bot_seen.has("shot_" + nm):
		return
	bot_seen["shot_" + nm] = true
	bot_shot_q.append(nm)

func _bot_use_now() -> void:
	bot_use_t = 0.0
	bot_stuck_t = 0.0
	bot_last_pos = player.position
	use_held = true
	_use()
	use_held = false

func _bot_probes() -> bool:
	if chapter == 0:
		if not Engine.has_meta("bot_endprobe_done"):
			Engine.set_meta("bot_endprobe_done", true)
			_end_game(false)
			var st0: String = str(state)
			_toggle_pause()
			print("BOT_CHK probe_pause_end state=" + st0 + " after=" + str(state))
			return true
		if not bot_seen.has("p_exit") and not obj_done:
			bot_seen["p_exit"] = true
			var px: Vector3 = player.position
			var pv: Vector3 = vel
			player.position = room_doors[0].position + Vector3(0.0, 0.3, 1.4)
			_bot_use_now()
			print("BOT_CHK probe_exit_before_obj door=" + str(door_opened(0)) + " obj_done=" + str(obj_done))
			player.position = px
			vel = pv
		if not bot_seen.has("p_hide") and not hiding and spots.size() > 0:
			bot_seen["p_hide"] = true
			var px2: Vector3 = player.position
			var pv2: Vector3 = vel
			var sroot: Vector3 = (spots[0][0] as Node3D).position
			player.position = sroot + Vector3(0.0, 0.3, 0.35)
			moth.position = sroot + Vector3(1.6, 1.8, 0.0)
			_use()
			print("BOT_CHK probe_hide hid=" + str(hiding))
			_hide_exit()
			player.position = px2
			vel = pv2
			moth.position = Vector3(float(RM[0]["ox"]) - 7.0, 2.2, -7.0)
		if not bot_seen.has("p_dtrans"):
			bot_seen["p_dtrans"] = true
			_start_transition(0)
			_start_transition(0)
			print("BOT_CHK probe_double_transition state=" + str(state))
			return true
		if not bot_seen.has("p_outmap"):
			bot_seen["p_outmap"] = true
			bot_restore_pos = player.position
			player.position = Vector3(17.0, 0.3, 0.0)
			vel = Vector3.ZERO
			bot_restore_t = 0.5
			return true
		if not bot_seen.has("p_alt") and alt_root != null:
			bot_seen["p_alt"] = true
			set_stalker_alt = true
			bot_alt_t = 1.4
			_bot_want("bot_alt_stalker")
	elif chapter == 1:
		if not bot_seen.has("p_wolf") and not obj_done and not bot_probe_on:
			bot_seen["p_wolf"] = true
			bot_probe_on = true
			bot_probe_tag = "wolf"
			bot_probe_tgt = Vector3(float(RM[1]["ox"]) - 7.0, 0.3, -7.0)
	return false

func _bot_tick(delta: float) -> void:
	bot_t0 += delta
	bot_shot_cd -= delta
	if bot_alt_t > 0.0:
		bot_alt_t -= delta
		if bot_alt_t <= 0.0:
			print("BOT_CHK probe_alt_stalker anim=" + alt_cur + " spider=" + str(alt_root != null and alt_root.visible) + " moth=" + str(moth.visible))
			set_stalker_alt = false
	if bot_restore_t > 0.0:
		bot_restore_t -= delta
		touch_joy = Vector2.ZERO
		if bot_restore_t <= 0.0:
			print("BOT_CHK probe_out_of_map y=" + str(snappedf(player.position.y, 0.01)) + " ch=" + str(chapter))
			player.position = bot_restore_pos
			vel = Vector3.ZERO
		return
	if bot_shot_cd <= 0.0 and bot_shot_q.size() > 0:
		var nm0: String = bot_shot_q.pop_front()
		bot_shot_cd = 0.5
		_shot_save(nm0)
	if bot_retry_t >= 0.0:
		bot_retry_t -= delta
		if bot_retry_t < 0.0:
			_retry_chapter()
		return
	if bot_t0 < 1.2:
		_bot_want("bot_spawn")
	if bot_t0 > 480.0:
		print("BOT_TIMEOUT ch=" + str(chapter) + " state=" + state + " obj_done=" + str(obj_done) + " pos=(" + str(snappedf(player.position.x, 0.1)) + "," + str(snappedf(player.position.z, 0.1)) + ")")
		get_tree().quit()
		return
	if state == "won":
		if bot_win_t < 0.0:
			_bot_want("bot_win")
			bot_win_t = 1.6
			print("BOT_COMPLETE chapters=5 secs=" + str(int(bot_t0)) + " hits=" + str(bot_hits))
			return
		bot_win_t -= delta
		if bot_win_t < 0.0:
			get_tree().quit()
		return
	if state == "dead":
		print("BOT_DIED ch=" + str(chapter) + " pos=(" + str(snappedf(player.position.x, 0.1)) + "," + str(snappedf(player.position.z, 0.1)) + ")")
		_retry_chapter()
		return
	if state == "trans":
		if not bot_seen.has("probe_trans"):
			bot_seen["probe_trans"] = true
			_toggle_pause()
			_open_settings()
			_close_settings()
			_toggle_pause()
			print("BOT_CHK probe_transition_pause state=" + str(state) + " ch=" + str(chapter))
		touch_joy = Vector2.ZERO
		return
	if state == "card" or state == "menu" or state == "paused":
		touch_joy = Vector2.ZERO
		return
	if bot_phone_break > 0.0:
		bot_phone_break -= delta
		use_held = false
		touch_joy = Vector2(0.0, 1.0)
		if bot_phone_break <= 0.0:
			print("BOT_CHK phone_break phone_hold=" + str(snappedf(phone_hold, 0.01)) + " obj_done=" + str(obj_done))
		return
	if bot_side_t > 0.0:
		bot_side_t -= delta
		touch_joy = Vector2(bot_side_dir * 0.9, -0.55)
		use_held = false
		return
	var tgt := Vector3.ZERO
	var hold_use := false
	var stop_all := false
	if state == "intro":
		var wps: Array = [Vector3(6.4, 0.3, -98.0), Vector3(6.4, 0.3, -121.0), Vector3(0.0, 0.3, -131.0)]
		var wi: int = clampi(bot_i, 0, 2)
		var wpv: Vector3 = wps[wi]
		tgt = wpv
		if Vector2(player.position.x - wpv.x, player.position.z - wpv.z).length() < 1.4:
			if bot_i < 2:
				bot_i += 1
		var dd0: float = Vector2(player.position.x - EX_DOOR.x, player.position.z - EX_DOOR.z).length()
		if dd0 < 3.6:
			_bot_want("bot_door")
		if dd0 < 3.2:
			bot_use_t += delta
			if bot_use_t > 0.3:
				_bot_use_now()
		else:
			bot_use_t = 0.0
	elif state == "playing":
		var o: String = room_obj[chapter]
		if not bot_seen.has("ch" + str(chapter)):
			bot_seen["ch" + str(chapter)] = true
			_bot_want("bot_ch" + str(chapter + 1))
			if chapter == 0:
				_toggle_pause()
				_open_settings()
				_close_settings()
				_toggle_pause()
				for kq in range(6):
					_use()
				print("BOT_CHK probe_pause_settings_spamuse state=" + str(state) + " ch=" + str(chapter) + " hiding=" + str(hiding))
			if chapter == 3 and not bot_seen.has("probe_batt"):
				bot_seen["probe_batt"] = true
				battery = 0.0
				torch_on = true
				torch.visible = true
				_toggle_torch()
				print("BOT_CHK battery_empty torch_on=" + str(torch_on) + " battery=" + str(battery))
				battery = 100.0
				torch_on = true
				torch.visible = true
		if obj_done and not bot_seen.has("obj" + str(chapter)):
			bot_seen["obj" + str(chapter)] = true
			bot_stuck_t = 0.0
			bot_last_pos = player.position
			_bot_want("bot_obj" + str(chapter + 1))
		if chapter < 4 and door_opened(chapter) and not bot_seen.has("ex" + str(chapter)):
			bot_seen["ex" + str(chapter)] = true
			_bot_want("bot_exit" + str(chapter + 1))
		if chapter == 1 and not Engine.has_meta("bot_death_done"):
			Engine.set_meta("bot_death_done", true)
			_end_game(false)
			_bot_want("bot_death")
			bot_retry_t = 1.0
			return
		if _bot_probes():
			return
		if not obj_done:
			var nd = null
			if chapter >= 0 and chapter < room_nodes.size():
				nd = room_nodes[chapter].get("node")
			if nd != null and is_instance_valid(nd):
				tgt = (nd as Node3D).position
				var d2: float = Vector2(player.position.x - tgt.x, player.position.z - tgt.z).length()
				if d2 < 2.0:
					stop_all = true
					if o == "phone":
						if not bot_seen.has("phone_break"):
							bot_seen["phone_break"] = true
							use_held = true
							bot_phone_break = 0.45
							stop_all = false
						else:
							use_held = true
					else:
						use_held = false
						bot_use_t += delta
						if bot_use_t > 0.25:
							_bot_use_now()
				else:
					use_held = false
					bot_use_t = 0.0
			else:
				tgt = Vector3(RM[chapter]["ox"], 0.3, -2.0)
		else:
			use_held = false
			if chapter < 4:
				var dn: Node3D = room_doors[chapter]
				if not door_opened(chapter):
					tgt = dn.position
					if Vector2(player.position.x - tgt.x, player.position.z - tgt.z).length() < 2.2:
						if not bot_seen.has("ex" + str(chapter)):
							bot_seen["ex" + str(chapter)] = true
							_bot_want("bot_exit" + str(chapter + 1))
						if bot_shot_q.size() > 0 or bot_shot_cd > 0.0:
							bot_gate_t += delta
							if bot_gate_t < 1.2:
								use_held = false
								return
						bot_gate_t = 0.0
						bot_use_t += delta
						if bot_use_t > 0.25:
							_bot_use_now()
					else:
						bot_use_t = 0.0
				else:
					tgt = dn.position + Vector3(0.0, 0.0, -2.0)
			else:
				var nd4 = room_nodes[4].get("node")
				if nd4 != null and is_instance_valid(nd4):
					tgt = (nd4 as Node3D).position
					if Vector2(player.position.x - tgt.x, player.position.z - tgt.z).length() < 2.0:
						bot_use_t += delta
						if bot_use_t > 0.25:
							_bot_use_now()
					else:
						bot_use_t = 0.0
	if bot_probe_on and state == "playing":
		tgt = bot_probe_tgt
		if Vector2(player.position.x - tgt.x, player.position.z - tgt.z).length() < 1.3:
			if bot_probe_tag == "wolf":
				print("BOT_CHK probe_wolf_spawn hp=" + str(hp) + " hits=" + str(bot_hits))
				bot_probe_tag = "back"
				bot_probe_tgt = Vector3(float(RM[1]["ox"]) - 8.2, 0.3, float(RM[1]["doorz"]) + 4.0)
			else:
				print("BOT_CHK probe_back_room ch=" + str(chapter) + " state=" + str(state))
				bot_probe_on = false
	var dx: float = tgt.x - player.position.x
	var dz: float = tgt.z - player.position.z
	var dd: float = Vector2(dx, dz).length()
	if stop_all and not hold_use:
		touch_joy = Vector2.ZERO
	elif dd > 0.12:
		var want: float = atan2(-dx, -dz)
		yaw = lerp_angle(yaw, want, clampf(delta * 6.0, 0.0, 1.0))
		pitch = lerpf(pitch, 0.0, clampf(delta * 4.0, 0.0, 1.0))
		touch_joy = Vector2(0.0, -1.0)
	else:
		touch_joy = Vector2.ZERO
	bot_stuck_t += delta
	if bot_stuck_t >= 0.6:
		var moved: float = Vector2(player.position.x - bot_last_pos.x, player.position.z - bot_last_pos.z).length()
		if moved < 0.18 and dd > 2.2 and touch_joy.length() > 0.5 and not use_held:
			print("BOT_STUCK ch=" + str(chapter) + " state=" + state + " pos=(" + str(snappedf(player.position.x, 0.1)) + "," + str(snappedf(player.position.z, 0.1)) + ") tgt=(" + str(snappedf(tgt.x, 0.1)) + "," + str(snappedf(tgt.z, 0.1)) + ") obj_done=" + str(obj_done))
			bot_side_t = 0.9
			bot_side_dir = -bot_side_dir
		bot_last_pos = player.position
		bot_stuck_t = 0.0

func _smoke_tick() -> void:
	use_held = false
	if state == "menu":
		_start_game()
		return
	if state == "card":
		_begin_intro()
		return
	if state == "intro":
		if smoke_step == 0:
			player.position = Vector3(EX_DOOR.x, 0.3, EX_DOOR.z + 1.0)
			_use()
			smoke_step = 1
		return
	if state == "won":
		print("SMOKE_OK chapters=5")
		get_tree().quit()
		return
	if state == "dead":
		print("SMOKE_FAIL died chapter=" + str(chapter))
		get_tree().quit()
		return
	if state != "playing":
		return
	if chapter == 1 and not Engine.has_meta("mk_smoke_retry_done"):
		Engine.set_meta("mk_smoke_retry_done", true)
		_end_game(false)
		_retry_chapter()
		return
	var o: String = room_obj[chapter]
	if not obj_done:
		if o == "phone":
			var pn = room_nodes[3].get("node")
			if pn != null:
				player.position = Vector3(pn.position.x, 0.3, pn.position.z + 0.9)
				use_held = true
				phone_hold += 0.4
			return
		if chapter == 0 and not smoke_hide and spots.size() > 0:
			var rt: Node3D = spots[0][0]
			player.position = rt.position
			_use()
			smoke_hide = true
			return
		var nd = null
		if chapter == 0:
			nd = room_nodes[0].get("node")
		elif chapter == 1:
			nd = room_nodes[1].get("node")
		elif chapter == 2:
			nd = room_nodes[2].get("node")
		elif chapter == 4:
			nd = room_nodes[4].get("node")
		if nd != null:
			player.position = Vector3(nd.position.x, 0.3, nd.position.z + 0.9)
			_use()
		return
	if chapter < 4:
		var dn: Node3D = room_doors[chapter]
		player.position = Vector3(dn.position.x, 0.3, dn.position.z + 1.1)
		if not door_opened(chapter):
			_use()
		return

func _process(delta: float) -> void:
	if mm != null:
		mm.queue_redraw()
	_input_mode_tick(delta)
	if play_mode:
		_bot_tick(delta)
	if flare_stag > 0.0:
		flare_stag = maxf(0.0, flare_stag - delta)
	if flare_flash > 0.0:
		flare_flash = maxf(0.0, flare_flash - delta * 1.25)
		if flare_light != null and is_instance_valid(flare_light):
			flare_light.light_energy = 16.0 * flare_flash * flare_flash
			if flare_flash <= 0.0:
				flare_light.queue_free()
				flare_light = null
		if flare_ember != null:
			flare_ember.visible = flare_flash > 0.02
			var es: float = 1.0 + (1.0 - flare_flash) * 1.6
			flare_ember.scale = Vector3(es, es, es)
	if smoke_mode:
		_smoke_tick()
	if movie_mode:
		_movie_tick(delta)
	if state == "trans":
		trans_t += delta
		var ta := 0.0
		if trans_t < 0.3:
			ta = trans_t / 0.3
		elif trans_t < 1.0:
			ta = 1.0
		else:
			ta = clampf(1.0 - (trans_t - 1.0) / 0.45, 0.0, 1.0)
		trans_dim.color.a = ta
		trans_title.modulate.a = ta
		trans_sub.modulate.a = ta
		if trans_t >= 1.5:
			trans_layer.visible = false
			state = "playing"
			if hud != null:
				hud.visible = true
		return
	if Input.is_joy_button_pressed(0, JOY_BUTTON_START):
		if not _start_latched:
			_start_latched = true
			if settings_open:
				_close_settings()
			elif state == "menu":
				_start_game()
			elif state == "card":
				_begin_intro()
			elif state == "playing" or state == "paused":
				_toggle_pause()
	else:
		_start_latched = false
	if state == "intro":
		t += delta
		_dialog_tick(delta)
		if Input.is_joy_button_pressed(0, JOY_BUTTON_A):
			if not _use_latched:
				_use_latched = true
				_use()
		else:
			_use_latched = false
		if msg_t > 0.0:
			msg_t -= delta
			if msg_t <= 0.0:
				msg_label.text = ""
		else:
			var dd: float = Vector2(player.position.x - EX_DOOR.x, player.position.z - EX_DOOR.z).length()
			msg_label.text = _act("open the door") if dd < 3.8 else "Walk to the house"
		if heart.stream != null and heart.playing:
			heart.volume_db = -40.0
		return
	if state == "menu" or state == "card":
		return
	if state == "paused":
		return
	if state == "won" and wcine_on:
		wcine_t += delta
		yaw = lerp_angle(yaw, wcine_yaw, 0.2)
		pitch = lerpf(pitch, 0.2, 0.2)
		player.rotation.y = yaw
		cam.rotation.x = pitch
		cam.fov = lerpf(cam.fov, 52.0, 0.12)
		cam.position.y = lerpf(cam.position.y, 1.86, 0.12)
		if wcine_t >= 1.2:
			wcine_on = false
			end_layer.get_meta("dim").visible = true
		_dialog_tick(delta)
		return
	if state == "dead" and dcine_on:
		dcine_t += delta
		var dc_k: float = clampf(dcine_t / 1.05, 0.0, 1.0)
		yaw = lerp_angle(yaw, dcine_yaw, 0.22)
		pitch = lerpf(pitch, dcine_pitch, 0.22)
		player.rotation.y = yaw
		cam.rotation.x = pitch
		cam.fov = lerpf(cam.fov, 30.0, 0.14)
		cam.position.y = lerpf(cam.position.y, 1.32, 0.14)
		cam.position.x = sin(dcine_t * 38.0) * 0.025 * (1.0 - dc_k)
		if dcine_t >= 1.05:
			dcine_on = false
			cam.position.x = 0.0
			end_layer.get_meta("dim").visible = true
		_dialog_tick(delta)
		return
	_dialog_tick(delta)
	if state != "playing":
		if msg_t > 0.0:
			msg_t -= delta
			if msg_t <= 0.0:
				msg_label.text = ""
		return
	t += delta
	for e in lamps:
		var l = e[0]
		if is_instance_valid(l):
			(l as OmniLight3D).light_energy = float(e[1]) * (0.86 + 0.1 * sin(t * 9.0 + float(e[2])) + 0.05 * sin(t * 23.0 + float(e[2]) * 2.0))
	if set_smooth and not hiding:
		if look_acc.length_squared() > 0.0001:
			var ls: Vector2 = look_acc * clampf(delta * 16.0, 0.0, 1.0)
			look_acc -= ls
			yaw -= ls.x * 0.0022 * set_sens
			pitch = clamp(pitch - ls.y * 0.0022 * set_sens * (-1.0 if set_invert else 1.0), -1.25, 1.25)
	else:
		look_acc = Vector2.ZERO
	var moving := Vector2(vel.x, vel.z).length() > 0.5
	var want_sprint := sprint_tog or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
	if want_sprint and moving and stamina > 1.0 and not crouching:
		stamina = max(0.0, stamina - 22.0 * delta)
	elif stamina < 100.0:
		stamina = min(100.0, stamina + 12.0 * delta)
	if torch_on:
		battery = max(0.0, battery - 1.2 * delta)
		if battery <= 0.0:
			torch_on = false
			torch.visible = false
			_say("The torch has died.")
	st_fill.size.x = 194.0 * clampf(stamina / 100.0, 0.0, 1.0)
	hp_fill.size.x = 230.0 * clampf(hp / 100.0, 0.0, 1.0)
	if hurt_t > 0.0:
		hurt_t -= delta
	red.color.a = clampf(hurt_t * 1.6, 0.0, 0.55)
	if msg_t > 0.0:
		msg_t -= delta
		if msg_t <= 0.0:
			msg_label.text = ""
	if not hiding:
		var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
		var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
		if abs(rx) > 0.15:
			yaw -= rx * 2.4 * delta * set_sens
		if abs(ry) > 0.15:
			pitch = clamp(pitch - ry * 1.8 * delta * set_sens * (-1.0 if set_invert else 1.0), -1.25, 1.25)
		if Input.is_joy_button_pressed(0, JOY_BUTTON_X):
			if not _torch_latched:
				_torch_latched = true
				_toggle_torch()
		else:
			_torch_latched = false
		if Input.is_joy_button_pressed(0, JOY_BUTTON_B):
			if not _crouch_latched:
				_crouch_latched = true
				_toggle_crouch()
		else:
			_crouch_latched = false
		if Input.is_joy_button_pressed(0, JOY_BUTTON_A):
			if not _use_latched:
				_use_latched = true
				_use()
		else:
			_use_latched = false
	if moving and not hiding:
		bob_t += delta * 9.0
		step_t += delta * (2.1 if crouching else (1.65 if want_sprint else 1.0))
		if step_t >= 0.5:
			step_t = 0.0
			step_n += 1
			var sp: AudioStreamPlayer = sfx_step_w if (chapter == 0 or chapter == 2) else sfx_step_s
			if sp != null and sp.stream != null:
				sp.volume_db = -27.0 if crouching else (-13.0 if want_sprint else -20.0)
				sp.pitch_scale = 0.92 + 0.16 * float(step_n % 2)
				sp.play()
	if chapter == 1 and not hiding:
		var arw = get_node_or_null("/root/Arms")
		if arw != null and "wolf" in arw and arw.wolf != null and is_instance_valid(arw.wolf):
			var wdist: float = player.global_position.distance_to((arw.wolf as Node3D).position)
			if wdist < 11.0 and not spoken.has("w0"):
				_speak("w0")
				if sfx_growl.stream != null:
					sfx_growl.play()
	var camh: float = 1.12 if crouching else 1.62
	cam.position.y = lerpf(cam.position.y, camh + sin(bob_t) * 0.035, 0.35)
	if hiding and not hide_spot.is_empty():
		var dl: Node3D = hide_spot[1]
		var dr: Node3D = hide_spot[2]
		hide_anim = min(1.0, hide_anim + delta * 2.2)
		if hide_anim < 0.55:
			var k: float = hide_anim / 0.55
			dl.rotation.y = lerpf(-1.9, 0.0, k)
			dr.rotation.y = lerpf(1.9, 0.0, k)
			cam.position.y = 1.62 + sin(k * PI) * 0.06
		else:
			dl.rotation.y = 0.0
			dr.rotation.y = 0.0
			cam.position.y = 1.45
	var o: String = room_obj[chapter]
	if o == "phone" and not obj_done and not hiding:
		var pn = room_nodes[3].get("node")
		if pn != null and _near(pn.position, 2.6):
			var held: bool = use_held or Input.is_key_pressed(KEY_E) or Input.is_joy_button_pressed(0, JOY_BUTTON_A)
			if held and not moving:
				if not phone_line:
					phone_line = true
					_speak("e0", false)
				phone_hold += delta
				msg_label.text = "Calling... " + str(int(phone_hold * 100.0 / 3.0)) + "%"
				if phone_hold >= 3.0:
					obj_done = true
					obj_label.text = "Get out"
					_speak("n9")
					_speak("k2")
			else:
				phone_hold = max(0.0, phone_hold - delta)
	elif msg_t <= 0.0:
		var p := ""
		if hiding:
			p = _act("leave the wardrobe")
		elif not obj_done and o == "key" and room_nodes[0].has("node") and _near(room_nodes[0].get("node").position, 2.0):
			p = _act("take the key")
		elif not obj_done and o == "fuse" and room_nodes[1].has("node") and _near(room_nodes[1].get("node").position, 2.4):
			p = _act("throw the fuse")
		elif not obj_done and o == "lantern" and room_nodes[2].has("node") and _near(room_nodes[2].get("node").position, 2.2):
			p = _act("take the lantern")
		elif not obj_done and o == "phone" and room_nodes[3].has("node") and _near(room_nodes[3].get("node").position, 2.6):
			p = ("Hold A to call for help" if pad_connected else "Hold USE to call for help")
		elif not obj_done and o == "window" and room_nodes[4].has("node") and _near(room_nodes[4].get("node").position, 2.4):
			p = _act("climb out")
		elif obj_done and chapter < 4 and _near(room_doors[chapter].position, 2.4):
			p = _act("open the door")
		elif _nearest_spot() >= 0:
			p = _act("hide in the wardrobe")
		msg_label.text = p
	moth_t += delta
	if not rig.is_empty():
		var flap: float = 0.25 + sin(moth_t * 9.0) * 0.55
		var flap2: float = 0.2 + sin(moth_t * 9.0 - 0.7) * 0.45
		(rig[0] as Node3D).rotation.z = -flap
		(rig[1] as Node3D).rotation.z = flap
		(rig[2] as Node3D).rotation.z = -flap2
		(rig[3] as Node3D).rotation.z = flap2
		(rig[4] as Node3D).rotation.y = sin(moth_t * 1.3) * 0.18
		(rig[5] as Node3D).rotation.x = sin(moth_t * 2.1) * 0.18
		(rig[6] as Node3D).rotation.x = sin(moth_t * 2.1 + 0.6) * 0.18
		(rig[7] as Node3D).position.y = sin(moth_t * 2.4) * 0.06
	_ai(delta, moving, want_sprint)
	_alt_tick()
	var dd2: float = player.global_position.distance_to(moth.position)
	heart.volume_db = lerpf(-40.0, -8.0, clampf(1.0 - dd2 / 14.0, 0.0, 1.0))
	if hiding and dd2 < 7.0:
		_speak("v4", false)
	if chapter < 4 and obj_done and door_opened(chapter) and _near(room_doors[chapter].position, 1.6):
		_enter_chapter(chapter + 1)

func _ensure_alt() -> void:
	if alt_root != null:
		return
	var path := "res://assets/cc0/creatures-spider.glb"
	if not ResourceLoader.exists(path):
		print("MK_ALT_STALKER loaded=false")
		return
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		print("MK_ALT_STALKER loaded=false")
		return
	var nd: Node = ps.instantiate()
	if nd == null or not (nd is Node3D):
		print("MK_ALT_STALKER loaded=false")
		return
	alt_root = nd as Node3D
	alt_root.scale = Vector3(2.6, 2.6, 2.6)
	add_child(alt_root)
	alt_root.visible = false
	var names: Array = []
	var aps: Array = alt_root.find_children("*", "AnimationPlayer", true, false)
	if aps.size() > 0:
		alt_anim = aps[0] as AnimationPlayer
	if alt_anim != null:
		for nm0 in ["Idle", "Move"]:
			if alt_anim.has_animation(nm0):
				var an: Animation = alt_anim.get_animation(nm0)
				if an != null:
					an.loop_mode = Animation.LOOP_LINEAR
		for nm1 in alt_anim.get_animation_list():
			names.append(nm1)
	print("MK_ALT_STALKER loaded=true clips=" + ",".join(names))

func _alt_tick() -> void:
	if not set_stalker_alt:
		if alt_root != null and alt_root.visible:
			alt_root.visible = false
			if moth != null:
				moth.visible = true
		return
	if alt_root == null:
		_ensure_alt()
		if alt_root == null:
			return
	if moth != null:
		moth.visible = false
	alt_root.visible = not hiding
	alt_root.position = Vector3(moth.position.x, 0.0, moth.position.z)
	var adx: float = player.global_position.x - alt_root.position.x
	var adz: float = player.global_position.z - alt_root.position.z
	alt_root.rotation.y = atan2(adx, adz)
	if alt_anim != null:
		var adist: float = sqrt(adx * adx + adz * adz)
		var want := "Idle"
		if mstate == "chase":
			want = "Move"
			if adist < 2.0:
				want = "Attack"
		if want != alt_cur and alt_anim.has_animation(want):
			alt_cur = want
			alt_anim.play(want)

func _ai_route_to(tgt: Vector3, speed: float, delta: float) -> void:
	var here: Vector3 = moth.position
	var dir: Vector3 = tgt - here
	dir.y = 0.0
	if dir.length() < 0.05:
		return
	var eye_a := Vector3(here.x, 1.5, here.z)
	var eye_b := Vector3(tgt.x, 1.5, tgt.z)
	if _los(eye_a, eye_b):
		moth.position += dir.normalized() * speed * delta
		return
	var best: int = -1
	var best_score := 1e9
	for i in waypoints.size():
		var wp: Vector3 = waypoints[i]
		var d1: float = Vector2(wp.x - here.x, wp.z - here.z).length()
		if d1 < 0.8:
			continue
		var d2: float = Vector2(tgt.x - wp.x, tgt.z - wp.z).length()
		var sc: float = d1 + d2
		if sc < best_score:
			best_score = sc
			best = i
	if best >= 0:
		var wp2: Vector3 = waypoints[best]
		var d3 := Vector3(wp2.x - here.x, 0.0, wp2.z - here.z)
		if d3.length() > 0.05:
			moth.position += d3.normalized() * speed * delta
	else:
		moth.position += dir.normalized() * speed * delta

func _ai(delta: float, moving: bool, sprinting: bool) -> void:
	encounter_t += delta
	var calm: bool = encounter_t < calm_t
	if reveal_t > 0.0:
		reveal_t -= delta
	if hit_cd > 0.0:
		hit_cd -= delta
	if ai_lunge_cd > 0.0:
		ai_lunge_cd -= delta
	var ppos: Vector3 = player.global_position + Vector3(0, 1.3, 0)
	var mpos: Vector3 = moth.position
	var to_p: Vector3 = ppos - mpos
	var dist: float = to_p.length()
	var flat := Vector3(to_p.x, 0.0, to_p.z)
	var fwd: Vector3 = -cam.global_transform.basis.z
	var looking: bool = fwd.dot((mpos - cam.global_position).normalized()) > 0.9
	if flare_stag > 0.0:
		mstate = "flee"
		return
	if has_lantern and dist < 5.5:
		mstate = "withdraw"
		_ai_route_to(moth.position - flat.normalized() * 3.5, 2.4, delta)
		glow.light_energy = 0.28
		return
	if power and not torch_on and not hiding and dist < 9.0:
		mstate = "withdraw"
		_ai_route_to(moth.position - flat.normalized() * 3.5, 2.4, delta)
		glow.light_energy = 0.28
		return
	var sees := false
	if not hiding:
		if dist < 26.0 and _los(mpos, ppos):
			var noise_r: float = 2.5 if crouching else (11.0 if sprinting else 5.5)
			var lit: bool = torch_on and dist < 13.0 and looking
			if dist < noise_r or lit:
				sees = true
	elif hide_known:
		sees = true
	if sees:
		last_seen = ppos
		lost_t = 0.0
		if calm and reveal_t <= 0.0:
			mstate = "stalk"
			ai_stalk_t = 2.0
		if not calm and mstate != "chase" and mstate != "lunge" and ai_withdraw_t <= 0.0 and mstate != "stalk":
			mstate = "chase"
			ai_round += 1
			if ai_round % 3 == 1:
				_speak("v3", false)
			elif ai_round % 3 == 2:
				_speak("v10", false)
			else:
				_speak("v8", false)
	else:
		lost_t += delta
	if flee_t > 0.0:
		flee_t -= delta
		mstate = "flee"
		_ai_route_to(moth.position - flat.normalized() * 4.0, 3.0, delta)
		glow.light_energy = 0.28
		return
	if reveal_t <= 0.0 and torch_on and not hiding and dist > 2.5 and dist < 9.0 and looking:
		flee_t = 2.2
		ai_lunge_t = 0.0
		ai_withdraw_t = 0.0
		_speak("v5", false)
		_speak("v11", false)
		_speak("v9", false)
	if ai_withdraw_t > 0.0:
		ai_withdraw_t -= delta
		mstate = "withdraw"
		_ai_route_to(moth.position - flat.normalized() * 5.0, 2.6, delta)
		glow.light_energy = 0.28
		if ai_withdraw_t <= 0.0:
			mstate = "stalk"
			ai_stalk_t = 2.4
		return
	if mstate == "lunge":
		ai_lunge_t -= delta
		if flat.length() > 1.75 and flat.length() > 0.05:
			moth.position += flat.normalized() * 6.2 * delta
		if ai_lunge_t <= 0.0:
			if not hiding and dist < 2.4:
				_damage(18.0, moth.position)
				hit_cd = 0.9
				_speak("v6", false)
			ai_lunge_cd = 2.4
			ai_withdraw_t = 2.0
			_speak("v9", false)
			mstate = "withdraw"
		if moth.position.distance_to(ppos) > 0.05:
			moth.look_at(ppos, Vector3.UP)
		return
	if mstate == "chase":
		_ai_route_to(last_seen, 2.7, delta)
		if dist < 2.3 and ai_lunge_cd <= 0.0 and not hiding and not calm:
			mstate = "lunge"
			ai_lunge_t = 0.26
			hit_cd = 1.1
			_speak("v4", false)
			if moth.position.distance_to(ppos) > 0.05:
				moth.look_at(ppos, Vector3.UP)
			return
		if not sees and lost_t > 3.0:
			mstate = "search"
			search_t = 5.0
			_speak("v7", false)
	elif mstate == "stalk":
		ai_stalk_t -= delta
		var ring: float = 7.2 if calm else 5.6
		var ang: float = atan2(moth.position.z - ppos.z, moth.position.x - ppos.x)
		ang += 0.42 * delta * (1.0 if ai_round % 2 == 0 else -1.0)
		var goal := Vector3(ppos.x + cos(ang) * ring, 0.0, ppos.z + sin(ang) * ring)
		if sees and dist < 3.2:
			mstate = "chase"
		elif dist > 9.5:
			_ai_route_to(ppos, 2.2, delta)
		else:
			_ai_route_to(goal, 1.9, delta)
		glow.light_energy = 0.3
		if ai_stalk_t <= 0.0:
			if sees:
				mstate = "chase"
			else:
				mstate = "search"
				search_t = 4.0
	elif mstate == "search":
		_ai_route_to(last_seen, 2.0, delta)
		search_t -= delta
		if search_t <= 0.0:
			mstate = "patrol"
			wpi = 0
		if sees:
			mstate = "chase"
	else:
		mstate = "patrol"
		if reveal_t > 0.0:
			if flat.length() > 0.3:
				moth.look_at(Vector3(player.global_position.x, 1.8, player.global_position.z), Vector3.UP)
			glow.light_energy = 0.4
			return
		if waypoints.size() > 0:
			var wpt: Vector3 = waypoints[wpi]
			var dir3 := Vector3(wpt.x - moth.position.x, 0.0, wpt.z - moth.position.z)
			if dir3.length() < 0.8:
				wpi = (wpi + 1) % waypoints.size()
			else:
				moth.position += dir3.normalized() * 1.5 * delta
		glow.light_energy = 0.35
		if dist < 12.0 and dist > 4.5 and not hiding and ai_lunge_cd <= 0.0 and not calm:
			ai_stalk_t = 2.2
			mstate = "stalk"
	if hiding and hide_known and hide_anim >= 1.0 and Vector2(hide_spot[0].position.x - moth.position.x, hide_spot[0].position.z - moth.position.z).length() < 1.6 and hit_cd <= 0.0:
		hit_cd = 2.4
		_damage(30.0, moth.position)
		_hide_exit()
		_say("She pulled you out!")
		_speak("v6", false)
	# body collision: never overlap the player; stop at arm's reach
	if not hiding:
		var sep := Vector3(moth.position.x - player.position.x, 0.0, moth.position.z - player.position.z)
		var sepd: float = sep.length()
		if sepd < 1.55:
			if sepd < 0.05:
				sep = Vector3(0.0, 0.0, 1.0)
			else:
				sep = sep / sepd
			moth.position.x = player.position.x + sep.x * 1.55
			moth.position.z = player.position.z + sep.z * 1.55
	if moth.position.distance_to(ppos) > 0.05:
		moth.look_at(ppos, Vector3.UP)

func _physics_process(delta: float) -> void:
	if state != "playing" and state != "intro":
		return
	var ix := 0.0
	var iz := 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		iz -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		iz += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		ix -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		ix += 1.0
	var lx := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var ly := Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	if abs(lx) > 0.2:
		ix += lx
	if abs(ly) > 0.2:
		iz += ly
	if Input.is_key_pressed(KEY_Q):
		if not q_hold:
			q_hold = true
			_fire_flare()
	else:
		q_hold = false
	ix += touch_joy.x
	iz += touch_joy.y
	player.rotation.y = yaw
	cam.rotation.x = pitch
	if state == "intro":
		var dir0 := player.transform.basis * Vector3(ix, 0, iz)
		dir0.y = 0.0
		if dir0.length() > 1.0:
			dir0 = dir0.normalized()
		vel.x = dir0.x * SPEED
		vel.z = dir0.z * SPEED
		if not player.is_on_floor():
			vel.y -= 9.8 * delta
		else:
			vel.y = 0.0
		player.velocity = vel
		player.move_and_slide()
		if Vector2(vel.x, vel.z).length() > 0.5:
			bob_t += delta * 9.0
		cam.position.y = lerpf(cam.position.y, 1.62 + sin(bob_t) * 0.035, 0.35)
		return
	if hiding:
		vel.x = 0.0
		vel.z = 0.0
		if not player.is_on_floor():
			vel.y -= 9.8 * delta
		else:
			vel.y = 0.0
		player.velocity = vel
		player.move_and_slide()
		return
	var dir := player.transform.basis * Vector3(ix, 0, iz)
	dir.y = 0.0
	if dir.length() > 1.0:
		dir = dir.normalized()
	var spd := SPEED
	var want_sprint := sprint_tog or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
	if crouching:
		spd = CROUCH_SPEED
	elif want_sprint and stamina > 1.0:
		spd = SPRINT_SPEED
	vel.x = dir.x * spd
	vel.z = dir.z * spd
	if not player.is_on_floor():
		vel.y -= 9.8 * delta
	else:
		vel.y = 0.0
	player.velocity = vel
	player.move_and_slide()


# ==== two-storey mansion from the web build's PLAN (js/part1.js) : 5x5 grid of 8 m rooms, H 4.5 ====
const WH_PLAN0 := ["Spa","Gym","Piano","Gallery","Gym","Cinema","Bar","","Billiards","Closet","Office","Gallery","","Bar","Kitchen","Library","","","","Dining","Lounge","","","","Lounge"]
const WH_PLAN1 := ["Bedroom","Bath","Gallery","Lounge","Office","Bedroom","Bath","","Bath","Bedroom","Bedroom","Bath","","Bath","Bedroom","Closet","","","","Closet","Bedroom","","","","Bedroom"]

func wh_atr(i: int, j: int) -> bool:
	return (i == 2 and j >= 1) or (j >= 3 and i >= 1 and i <= 3)

func wh_floor_mat(nm: String) -> StandardMaterial3D:
	if nm.find("Kitchen") >= 0 or nm.find("Bath") >= 0 or nm.find("Closet") >= 0:
		return mat(Color(0.62, 0.6, 0.56), 0.5, "tile_c.jpg", Vector3(4, 4, 4), "tile_n.jpg")
	if nm.find("Spa") >= 0 or nm.find("Gym") >= 0 or nm.find("Cinema") >= 0:
		return mat(Color(0.34, 0.36, 0.4), 0.6, "tile_c.jpg", Vector3(4, 4, 4), "tile_n.jpg")
	return mat(Color(0.42, 0.29, 0.18), 0.55, "wood_c.jpg", Vector3(4, 4, 4), "wood_n.jpg")

func wh_light(pos: Vector3, en: float, rng: float, col: Color) -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	ol.light_color = col
	ol.light_energy = en
	ol.omni_range = rng
	ol.omni_attenuation = 1.0
	ol.light_cull_mask = 1
	add_child(ol)

func _build_web_mansion(bx: float) -> void:
	var H := 4.5
	var wall_m := mat(Color(0.7, 0.65, 0.55), 0.93)
	var wains_m := mat(Color(0.22, 0.13, 0.08), 0.7, "wood_c.jpg", Vector3(2, 2, 2), "wood_n.jpg")
	var trim_m := mat(Color(0.2, 0.12, 0.07), 0.7, "wood_c.jpg", Vector3(2, 2, 2), "wood_n.jpg")
	var gold_m := mat(Color(0.76, 0.6, 0.32), 0.3, "", Vector3.ONE, "", 0.8)
	var hall_m := mat(Color(0.66, 0.61, 0.5), 0.55, "tile_c.jpg", Vector3(3, 3, 3), "tile_n.jpg")
	var crystal_m := emit_mat(Color(0.95, 0.88, 0.7), Color(1.0, 0.82, 0.5), 1.6, 0.4)
	var win_m := StandardMaterial3D.new()
	win_m.albedo_color = Color(0.55, 0.64, 0.78, 0.20)
	win_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	win_m.roughness = 0.06
	win_m.metallic = 0.15
	win_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var red_m := mat(Color(0.42, 0.1, 0.12), 0.95)
	var rug_cols: Array = [Color(0.12, 0.2, 0.32), Color(0.42, 0.1, 0.12), Color(0.14, 0.28, 0.22), Color(0.5, 0.38, 0.22)]
	for f in range(2):
		var plan: Array = WH_PLAN0 if f == 0 else WH_PLAN1
		for j in range(5):
			for i in range(5):
				var cx := bx + (-16.0 + i * 8.0 + 4.0)
				var cz := -16.0 + j * 8.0 + 4.0
				var voidc := wh_atr(i, j)
				if voidc:
					if f == 0:
						solid(Vector3(8, 0.2, 8), Vector3(cx, -0.1, cz), hall_m)
					continue
				var nm: String = plan[j * 5 + i]
				solid(Vector3(8, 0.2, 8), Vector3(cx, f * H - 0.1, cz), wh_floor_mat(nm))
				prop(Vector3(4.3, 0.02, 3.7), Vector3(cx, f * H + 0.03, cz), mat(rug_cols[(i + 2 * j + f) % 4], 1.0))
				prop(Vector3(0.26, 0.34, 0.26), Vector3(cx, f * H + H - 0.55, cz), crystal_m)
				prop(Vector3(0.5, 0.06, 0.5), Vector3(cx, f * H + H - 0.38, cz), gold_m)
				wh_light(Vector3(cx, f * H + H - 0.9, cz), 1.7, 11.0, Color(1.0, 0.82, 0.6))
				pass
	# walls on grid lines; doorways between rooms, archways onto the ground-floor hall void
	for f in range(2):
		for k in range(6):
			var ext := k == 0 or k == 5
			for n in range(5):
				var ax := bx + (-16.0 + n * 8.0 + 4.0)
				var az := -16.0 + k * 8.0
				var va: bool = wh_atr(n, k - 1) if not ext else false
				var vb: bool = wh_atr(n, k) if not ext else false
				if (not ext) and va and vb:
					pass
				else:
					var openx := false
					if ext:
						openx = f == 0 and k == 0 and n == 2
					elif f == 0:
						openx = not (va and vb)
					else:
						openx = (not va) and (not vb)
					_wh_wall(Vector3(ax, f * H + H * 0.5, az), 8.0, 0.3, true, openx, ext, wall_m, trim_m, win_m)
				var bx2 := bx + (-16.0 + k * 8.0)
				var bz2 := -16.0 + n * 8.0 + 4.0
				var vc: bool = wh_atr(k - 1, n) if not ext else false
				var vd: bool = wh_atr(k, n) if not ext else false
				if (not ext) and vc and vd:
					pass
				else:
					var openz := false
					if ext:
						openz = false
					elif f == 0:
						openz = not (vc and vd)
					else:
						openz = (not vc) and (not vd)
						if k == 1 and n == 2:
							openz = true
					_wh_wall(Vector3(bx2, f * H + H * 0.5, bz2), 8.0, 0.3, false, openz, ext, wall_m, trim_m, win_m)
	_wh_furnish(bx)
	_wh_exterior(bx)
	# roofs, atrium ceiling, stair, columns, gallery balustrade
	prop(Vector3(44, 0.3, 44), Vector3(bx + 4.0, 9.15, 4.0), trim_m)
	prop(Vector3(42, 0.1, 42), Vector3(bx + 4.0, 8.96, 4.0), mat(Color(0.7, 0.65, 0.56), 0.95))
	for hl in [[4.0, 1.0], [4.0, 12.0], [12.0, 16.0], [-4.0, 16.0]]:
		wh_light(Vector3(bx + float(hl[0]), 8.1, float(hl[1])), 3.0, 20.0, Color(1.0, 0.84, 0.64))
	for j in range(5):
		for i in range(5):
			var ccx := bx + (-16.0 + i * 8.0 + 4.0)
			var ccz := -16.0 + j * 8.0 + 4.0
			if not wh_atr(i, j):
				prop(Vector3(8, 0.1, 8), Vector3(ccx, 4.24, ccz), mat(Color(0.72, 0.68, 0.6), 0.95))
				prop(Vector3(8, 0.1, 8), Vector3(ccx, 8.94, ccz), mat(Color(0.72, 0.68, 0.6), 0.95))
	var tread_m := mat(Color(0.56, 0.53, 0.5), 0.4)
	var ocx: float = bx + 4.0
	for i2 in range(24):
		var sz: float = 1.83 - i2 * 8.0 / 24.0
		var sy: float = (i2 + 1) * H / 24.0
		prop(Vector3(4.0, 0.16, 0.4), Vector3(ocx, sy - 0.1, sz), tread_m)
		prop(Vector3(4.04, 0.05, 0.42), Vector3(ocx, sy - 0.02, sz), red_m)
		prop(Vector3(0.3, sy - 0.05, 0.4), Vector3(ocx - 1.85, (sy - 0.05) * 0.5, sz), trim_m)
		prop(Vector3(0.3, sy - 0.05, 0.4), Vector3(ocx + 1.85, (sy - 0.05) * 0.5, sz), trim_m)
	solid(Vector3(4.2, 0.25, 2.4), Vector3(ocx, H - 0.125, -7.3), tread_m)
	prop(Vector3(0.2, 8.8, 10.6), Vector3(ocx - 2.15, 4.4, -3.2), wall_m)
	prop(Vector3(0.2, 8.8, 10.6), Vector3(ocx + 2.15, 4.4, -3.2), wall_m)
	prop(Vector3(4.3, 1.05, 0.14), Vector3(ocx, H + 0.52, -8.45), gold_m)
	for cxs in [-9.0, 9.0]:
		for czs in [11.0, 16.0, 21.0]:
			prop(Vector3(0.7, 8.6, 0.7), Vector3(bx + 4.0 + cxs, 4.3, czs), mat(Color(0.78, 0.76, 0.72), 0.4))
	var bpts: Array = [[2.0, -10.0, 2.0, 6.0], [2.0, 6.0, 10.0, 6.0], [10.0, 6.0, 10.0, 18.0], [10.0, 18.0, -10.0, 18.0], [-10.0, 18.0, -10.0, 6.0], [-10.0, 6.0, -2.0, 6.0], [-2.0, 6.0, -2.0, -10.0]]
	for ln in bpts:
		var x1: float = ln[0]
		var z1: float = ln[1]
		var x2: float = ln[2]
		var z2: float = ln[3]
		var dx: float = x2 - x1
		var dz: float = z2 - z1
		var L: float = sqrt(dx * dx + dz * dz)
		var mxx: float = (x1 + x2) * 0.5
		var mzz: float = (z1 + z2) * 0.5
		var hor: bool = absf(dx) > absf(dz)
		prop(Vector3(L if hor else 0.12, 0.1, 0.12 if hor else L), Vector3(bx + 4.0 + mxx, 5.55, mzz + 4.0), gold_m)
		prop(Vector3(L if hor else 0.16, 0.24, 0.16 if hor else L), Vector3(bx + 4.0 + mxx, 4.42, mzz + 4.0), mat(Color(0.82, 0.8, 0.74), 0.6))
	prop(Vector3(1.8, 0.02, 21.0), Vector3(bx + 4.0, 0.06, 12.5), red_m)

func _wh_wall(pos: Vector3, length: float, th: float, along_x: bool, doorway: bool, exterior: bool, wm: Material, tm: Material, winm: Material) -> void:
	var H := 4.5
	var yy: float = pos.y - H * 0.5
	if not doorway:
		if exterior:
			var ow := 2.06
			var axv := Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)
			solid(Vector3(ow, 0.93, th) if along_x else Vector3(th, 0.93, ow), Vector3(pos.x, yy + 0.465, pos.z), wm)
			var hh2: float = H - 3.07
			solid(Vector3(ow, hh2, th) if along_x else Vector3(th, hh2, ow), Vector3(pos.x, yy + 3.07 + hh2 * 0.5, pos.z), wm)
			var sg2: float = (length - ow) * 0.5
			var szo2 := Vector3(sg2, H, th) if along_x else Vector3(th, H, sg2)
			for sgn2 in [-1.0, 1.0]:
				solid(szo2, pos + axv * (sgn2 * (ow * 0.5 + sg2 * 0.5)), wm)
			var wp := Vector3(pos.x, yy + 2.0, pos.z + (0.18 if pos.z < 0.0 else -0.18)) if along_x else Vector3(pos.x + (0.18 if pos.x < 0.0 else -0.18), yy + 2.0, pos.z)
			var wnrm := Vector3(0.0, 0.0, 1.0) if along_x else Vector3(1.0, 0.0, 0.0)
			prop(Vector3(2.06, 2.14, 0.1) if along_x else Vector3(0.1, 2.14, 2.06), wp, tm)
			prop(Vector3(1.86, 1.94, 0.03) if along_x else Vector3(0.03, 1.94, 1.86), wp + wnrm * 0.02, winm)
			prop(Vector3(0.055, 1.94, 0.08) if along_x else Vector3(0.08, 1.94, 0.055), wp + wnrm * 0.05, tm)
			prop(Vector3(1.86, 0.055, 0.08) if along_x else Vector3(0.08, 0.055, 1.86), wp + wnrm * 0.05, tm)
			return
		var sz3 := Vector3(length, H, th) if along_x else Vector3(th, H, length)
		solid(sz3, pos, wm)
		return
	var gw := 2.6
	var seg: float = (length - gw) * 0.5
	for sgn in [-1.0, 1.0]:
		var off: float = sgn * (gw * 0.5 + seg * 0.5)
		var p2: Vector3 = Vector3(pos.x + off, pos.y, pos.z) if along_x else Vector3(pos.x, pos.y, pos.z + off)
		var s2: Vector3 = Vector3(seg, H, th) if along_x else Vector3(th, H, seg)
		solid(s2, p2, wm)
	var p3: Vector3 = Vector3(pos.x, yy + 3.8, pos.z) if along_x else Vector3(pos.x, yy + 3.8, pos.z)
	var s3: Vector3 = Vector3(gw, 0.7, th) if along_x else Vector3(th, 0.7, gw)
	solid(s3, p3, wm)
	var pj: Vector3 = Vector3(pos.x, yy + 1.7, pos.z) if along_x else Vector3(pos.x, yy + 1.7, pos.z)
	for sgn in [-1.0, 1.0]:
		var p4: Vector3 = Vector3(pj.x + sgn * gw * 0.5, pj.y, pj.z) if along_x else Vector3(pj.x, pj.y, pj.z + sgn * gw * 0.5)
		prop(Vector3(0.2, 3.4, th + 0.12) if along_x else Vector3(th + 0.12, 3.4, 0.2), p4, tm)

func _house_run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	var bx := 400.0
	_build_web_mansion(bx)
	if exterior != null:
		exterior.visible = false
	if moon != null:
		moon.visible = false
	if moth != null:
		moth.visible = false
	if world_env != null:
		world_env.fog_density = 0.003
		world_env.ambient_light_energy = 0.8
		world_env.ambient_light_color = Color(0.44, 0.4, 0.42)
		world_env.background_mode = Environment.BG_COLOR
		world_env.background_color = Color(0.015, 0.02, 0.045)
	hud.visible = false
	torch_on = false
	if torch != null:
		torch.visible = false
	if cam != null:
		for c in cam.find_children("*", "", true, false):
			if c is MeshInstance3D or c is OmniLight3D or c is SpotLight3D:
				(c as Node3D).visible = false
	var ar_h = get_node_or_null("/root/Arms")
	if ar_h != null and "inst" in ar_h and ar_h.inst != null:
		ar_h.inst.visible = false
	menu_layer.visible = false
	if settings_layer != null:
		settings_layer.visible = false
	if trans_layer != null:
		trans_layer.visible = false
	if sub_label != null:
		sub_label.visible = false
	card_title.text = ""
	card_sub.text = ""
	card_a = 0.0
	msg_label.text = ""
	state = "paused"
	player.position = Vector3(bx + 4.0, 0.3, -13.5)
	yaw = PI
	player.rotation.y = yaw
	pitch = 0.06
	cam.rotation.x = pitch
	cam.fov = 78.0
	await _shot_wait(4)
	await _shot_save("house_hall")
	player.position = Vector3(bx - 9.2, 0.3, 9.2)
	yaw = 2.356
	player.rotation.y = yaw
	pitch = -0.04
	cam.rotation.x = pitch
	cam.fov = 74.0
	await _shot_wait(4)
	await _shot_save("house_library")
	player.position = Vector3(bx + 4.0, 0.3, 8.5)
	yaw = 0.0
	player.rotation.y = yaw
	pitch = 0.16
	cam.rotation.x = pitch
	await _shot_wait(4)
	await _shot_save("house_stair")
	player.position = Vector3(bx + 4.0, 4.8, -9.5)
	yaw = PI
	player.rotation.y = yaw
	pitch = -0.10
	cam.rotation.x = pitch
	await _shot_wait(4)
	await _shot_save("house_gallery")
	player.position = Vector3(bx - 14.5, 4.8, -14.5)
	yaw = -2.356
	player.rotation.y = yaw
	pitch = -0.05
	cam.rotation.x = pitch
	await _shot_wait(4)
	await _shot_save("house_bedroom")
	player.position = Vector3(bx - 6.5, 4.8, -6.5)
	yaw = -2.356
	player.rotation.y = yaw
	await _shot_wait(4)
	await _shot_save("house_bath")
	print("MK_HOUSE shots=6 base=" + str(bx))
	get_tree().quit()


# ==== continuous cinematic walkthrough of the new two-storey house (recorded with --write-movie) ====
var walk_path: Array = [
	[4.0, -47.0, 1.75, 4.0, -16.0, 2.2],
	[4.0, -33.0, 1.75, 4.0, -16.0, 1.4],
	[4.0, -22.5, 1.75, 4.0, -16.0, 0.5],
	[4.0, -16.5, 1.75, 4.0, -10.0, 0.0],
	[4.0, -13.0, 1.75, 4.0, -4.0, 0.0],
	[4.0, -3.0, 1.75, 4.0, 6.0, 0.0],
	[4.0, 6.5, 1.75, 0.0, 10.0, 0.0],
	[0.0, 8.8, 1.75, -6.0, 12.0, 0.0],
	[-8.0, 13.2, 1.75, -12.0, 13.0, 0.0],
	[-12.0, 13.0, 1.75, -12.0, 15.8, 0.6],
	[-12.0, 11.0, 1.75, -8.0, 12.0, 0.0],
	[-4.0, 12.0, 1.75, 6.0, 12.0, 0.0],
	[6.0, 12.4, 1.75, 14.0, 12.4, 0.0],
	[16.0, 12.4, 1.75, 20.0, 11.0, 0.0],
	[20.0, 10.5, 1.75, 20.0, 5.0, 0.0],
	[20.0, 4.5, 1.75, 18.4, 1.6, 0.6],
	[20.0, 9.0, 1.75, 16.0, 11.0, 0.0],
	[12.0, 12.0, 1.75, 4.0, 10.0, 0.0],
	[4.0, 8.5, 1.75, 4.0, 2.0, 0.0],
	[4.0, 1.9, 2.05, 4.0, -3.0, 0.0],
	[4.0, -2.0, 3.7, 4.0, -6.0, 0.0],
	[4.0, -6.0, 5.6, 4.0, -9.0, 0.0],
	[4.0, -9.5, 6.15, 4.0, 8.0, 1.2],
	[4.0, -11.6, 6.15, 0.0, -12.0, 0.0],
	[0.0, -12.0, 6.15, -8.0, -12.0, 0.0],
	[-8.0, -12.0, 6.15, -12.0, -12.0, 0.0],
	[-12.5, -12.0, 6.15, -12.0, -15.0, 0.6],
	[-9.0, -12.0, 6.15, -4.0, -8.5, 0.0],
	[-4.0, -9.5, 6.15, -4.0, -4.0, 0.0],
	[-4.0, -5.0, 6.15, -5.5, -2.5, 0.8],
]

func _walk_run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	var bx := 400.0
	_build_web_mansion(bx)
	if exterior != null:
		exterior.visible = false
	if moon != null:
		moon.visible = false
	if moth != null:
		moth.visible = false
	if world_env != null:
		world_env.fog_density = 0.003
		world_env.ambient_light_energy = 0.8
		world_env.ambient_light_color = Color(0.44, 0.4, 0.42)
		world_env.background_mode = Environment.BG_COLOR
		world_env.background_color = Color(0.015, 0.02, 0.045)
	hud.visible = true
	torch_on = true
	if torch != null:
		torch.visible = true
	menu_layer.visible = false
	if settings_layer != null:
		settings_layer.visible = false
	if trans_layer != null:
		trans_layer.visible = false
	if sub_label != null:
		sub_label.visible = false
	card_title.text = ""
	card_sub.text = ""
	card_a = 0.0
	if obj_label != null:
		obj_label.text = "Find her key."
	if msg_label != null:
		msg_label.text = ""
	msg_t = 0.0
	cam.fov = 76.0
	state = "paused"
	hud.visible = true
	print("MK_WALK_HUD_START hud=" + str(hud.visible) + " obj=" + str(obj_label.visible))
	await _shot_wait(6)
	var frames := 0
	var clips := 0
	var qcap := CapsuleShape3D.new()
	qcap.radius = 0.34
	qcap.height = 1.5
	var qp := PhysicsShapeQueryParameters3D.new()
	qp.shape = qcap
	qp.exclude = [player.get_rid()]
	var space := get_world_3d().direct_space_state
	var cur_px: float = float(walk_path[0][0])
	var cur_pz: float = float(walk_path[0][1])
	for i in range(walk_path.size() - 1):
		var a: Array = walk_path[i]
		var b: Array = walk_path[i + 1]
		var dx: float = float(b[0]) - float(a[0])
		var dz: float = float(b[1]) - float(a[1])
		var dy: float = float(b[2]) - float(a[2])
		var dist: float = sqrt(dx * dx + dz * dz + dy * dy)
		var dur: float = maxf(0.3, dist / 2.6)
		var tt := 0.0
		while tt < dur:
			await get_tree().process_frame
			var dt := get_process_delta_time()
			tt += dt
			frames += 1
			if not hud.visible:
				hud.visible = true
			if frames % 60 == 0:
				print("MK_WALK_HUD frame=" + str(frames) + " hud=" + str(hud.visible) + " obj=" + str(obj_label.visible) + " minimap=" + str(mm != null and mm.visible))
			var k: float = clampf(tt / dur, 0.0, 1.0)
			var ks: float = k * k * (3.0 - 2.0 * k)
			var px: float = lerpf(float(a[0]), float(b[0]), ks)
			var pz: float = lerpf(float(a[1]), float(b[1]), ks)
			var pe: float = lerpf(float(a[2]), float(b[2]), ks)
			var lx: float = lerpf(float(a[3]), float(b[3]), ks)
			var lz: float = lerpf(float(a[4]), float(b[4]), ks)
			var tpx: float = bx + px
			var qy: float = pe - 1.62
			qp.transform = Transform3D(Basis(), Vector3(tpx, qy + 0.95, pz))
			var hit: Array = space.intersect_shape(qp, 1)
			if hit.size() > 0:
				clips += 1
				qp.transform = Transform3D(Basis(), Vector3(tpx, qy + 0.95, cur_pz))
				var hitx: Array = space.intersect_shape(qp, 1)
				qp.transform = Transform3D(Basis(), Vector3(cur_px, qy + 0.95, pz))
				var hitz: Array = space.intersect_shape(qp, 1)
				if hitx.size() == 0:
					pz = cur_pz
				elif hitz.size() == 0:
					px = cur_px
				else:
					px = cur_px
					pz = cur_pz
			cur_px = px
			cur_pz = pz
			player.position = Vector3(bx + px, pe - 1.62, pz)
			var ddx: float = lx - px
			var ddz: float = lz - pz
			yaw = atan2(-ddx, -ddz)
			player.rotation.y = yaw
			pitch = -0.04
			cam.rotation.x = pitch
		var hold: float = float(b[5])
		if hold > 0.0:
			var ht := 0.0
			while ht < hold:
				await get_tree().process_frame
				ht += get_process_delta_time()
				frames += 1
	print("MK_WALK done frames=" + str(frames) + " clips=" + str(clips) + " hud=" + str(hud.visible))
	get_tree().quit()


func _attach_fp_arms() -> void:
	var p := "res://assets/arms/first_person_arms.glb"
	if cam == null or not ResourceLoader.exists(p):
		print("MK_FP_ARMS loaded=false")
		return
	var ps: PackedScene = load(p) as PackedScene
	if ps == null:
		print("MK_FP_ARMS loaded=false")
		return
	var nd: Node3D = ps.instantiate() as Node3D
	if nd == null:
		print("MK_FP_ARMS loaded=false")
		return
	cam.add_child(nd)
	nd.position = Vector3.ZERO
	nd.rotation = Vector3(0.0, PI, 0.0)
	var bb: AABB = _aabb(nd, Transform3D.IDENTITY)
	var md: float = maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
	var sc: float = 1.0
	if md > 0.0001:
		sc = 0.52 / md
	nd.scale = Vector3(sc, sc, sc)
	nd.position = Vector3(0.0, -0.33, -0.10)
	for mc in nd.find_children("*", "MeshInstance3D", true, false):
		(mc as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fp_arms = nd
	var ar0 := get_node_or_null("/root/Arms")
	if ar0 != null and "inst" in ar0 and ar0.inst != null:
		ar0.inst.visible = false
	for ch in cam.get_children():
		if ch == fp_arms or ch == torch_model:
			continue
		if ch is MeshInstance3D:
			ch.visible = false
		else:
			for mc in ch.find_children("*", "MeshInstance3D", true, false):
				var mi := mc as MeshInstance3D
				if mi != null and not fp_arms.is_ancestor_of(mi):
					mi.visible = false
	if torch != null:
		torch.position = Vector3(0.205, -0.36, -0.50)
	print("MK_FP_ARMS loaded=true size=" + str(snappedf(bb.size.x, 0.01)) + "," + str(snappedf(bb.size.y, 0.01)) + "," + str(snappedf(bb.size.z, 0.01)) + " scale=" + str(snappedf(sc, 0.0001)))

func _wh_furnish(bx: float) -> void:
	for f in range(2):
		var plan: Array = WH_PLAN0 if f == 0 else WH_PLAN1
		for j in range(5):
			for i in range(5):
				if wh_atr(i, j):
					continue
				var nm: String = plan[j * 5 + i]
				var cx: float = bx + (-12.0 + i * 8.0)
				var cz: float = -12.0 + j * 8.0
				var y0: float = f * 4.5
				var items: Array = []
				if nm == "Bedroom":
					items = [["bed", 0.0, 2.6, PI], ["nightstand", -2.4, 3.1, PI], ["dresser", 2.9, -2.2, -PI * 0.5], ["wardrobe", -2.9, -2.6, PI * 0.5]]
				elif nm == "Bath":
					items = [["bath", -2.5, 2.5, -PI * 0.5], ["vanity", 2.8, 2.4, -PI * 0.5], ["washstand", 2.8, -2.4, -PI * 0.5], ["stool", 0.6, -2.6, 0.0]]
				elif nm == "Kitchen":
					items = [["fridge", 2.7, 2.8, -PI * 0.5], ["range_cooker", 2.7, 0.8, -PI * 0.5], ["sink_unit", 2.7, -1.2, -PI * 0.5], ["counter", 2.7, -3.0, -PI * 0.5], ["table", -1.6, -0.4, 0.3], ["stool", -1.4, 1.3, 0.0]]
				elif nm == "Library":
					items = [["filing_cabinet", 2.9, 2.9, -PI * 0.5], ["desk", -1.8, 2.8, PI], ["desk", 0.8, 2.8, PI], ["table", -1.4, -1.6, 0.2], ["wardrobe", -2.9, 0.4, PI * 0.5]]
				elif nm == "Lounge":
					items = [["hearth", 0.0, 3.2, PI], ["dresser", -2.9, -2.4, PI * 0.5], ["table", 1.8, -1.6, 0.2], ["stool", 1.4, 0.2, 0.0]]
				elif nm == "Dining":
					items = [["table", 0.0, 0.0, 0.0], ["stool", -1.4, -0.9, 0.0], ["stool", 1.4, -0.9, 0.0], ["stool", -1.4, 0.9, 0.0], ["stool", 1.4, 0.9, 0.0]]
				elif nm == "Office":
					items = [["desk", -2.4, 2.6, PI], ["filing_cabinet", 2.9, 2.9, -PI * 0.5], ["table", 1.2, -1.8, 0.3]]
				elif nm == "Closet":
					items = [["wardrobe", -2.6, 2.9, PI], ["dresser", 2.6, 2.9, PI], ["nightstand", 0.0, 3.2, PI]]
				elif nm == "Bar":
					items = [["counter", -2.8, 0.0, PI * 0.5], ["stool", -1.2, -1.2, 0.0], ["stool", -1.2, 1.2, 0.0], ["dresser", 2.9, 2.9, -PI * 0.5]]
				elif nm == "Billiards":
					items = [["table", 0.0, 0.0, PI * 0.5], ["stool", -2.6, 2.6, 0.0], ["dresser", 2.9, -2.6, -PI * 0.5]]
				else:
					items = [["table", -1.6, 1.8, 0.3], ["stool", -1.4, -0.2, 0.0], ["wardrobe", 2.9, 2.6, -PI * 0.5]]
				for it in items:
					_cc0(str(it[0]), Vector3(cx + float(it[1]), y0, cz + float(it[2])), float(it[3]))


func _wh_cyl(r: float, h: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	mi.mesh = cm
	mi.material_override = m
	mi.position = pos
	add_child(mi)
	return mi

func _wh_exterior(bx: float) -> void:
	var grass := mat(Color(0.045, 0.07, 0.045), 0.95)
	var gravel := mat(Color(0.15, 0.14, 0.13), 0.9)
	var stone := mat(Color(0.42, 0.4, 0.37), 0.85)
	var iron := mat(Color(0.05, 0.05, 0.06), 0.45, "", Vector3.ONE, "", 0.7)
	var walnut := mat(Color(0.16, 0.1, 0.06), 0.55)
	var brass := mat(Color(0.75, 0.58, 0.25), 0.3, "", Vector3.ONE, "", 0.8)
	var water := mat(Color(0.08, 0.14, 0.2), 0.05, "", Vector3.ONE, "", 0.4)
	var hedge := mat(Color(0.04, 0.09, 0.045), 0.95)
	var lampem := emit_mat(Color(1.0, 0.8, 0.5), Color(1.0, 0.75, 0.42), 2.2, 0.4)
	# grounds and drive
	prop(Vector3(150, 0.1, 150), Vector3(bx + 4.0, -0.09, -10.0), grass)
	prop(Vector3(5.6, 0.04, 44.0), Vector3(bx + 4.0, 0.02, -37.0), gravel)
	prop(Vector3(30.0, 0.03, 30.0), Vector3(bx + 4.0, 0.015, -30.0), mat(Color(0.05, 0.075, 0.05), 0.95))
	# terrace and steps
	prop(Vector3(16.0, 0.24, 5.6), Vector3(bx + 4.0, 0.12, -18.8), stone)
	prop(Vector3(6.0, 0.16, 1.0), Vector3(bx + 4.0, 0.08, -22.1), stone)
	prop(Vector3(7.0, 0.08, 1.0), Vector3(bx + 4.0, 0.04, -23.0), stone)
	# portico columns, entablature, pediment, open double doors, lamps
	for pcx in [-5.8, -2.5, 2.5, 5.8]:
		prop(Vector3(0.72, 7.4, 0.72), Vector3(bx + 4.0 + pcx, 3.7, -17.1), mat(Color(0.78, 0.76, 0.72), 0.45))
		prop(Vector3(0.95, 0.3, 0.95), Vector3(bx + 4.0 + pcx, 7.55, -17.1), stone)
	prop(Vector3(13.0, 0.7, 1.7), Vector3(bx + 4.0, 7.95, -17.1), mat(Color(0.8, 0.78, 0.74), 0.5))
	prop(Vector3(9.0, 0.5, 1.3), Vector3(bx + 4.0, 8.55, -17.1), mat(Color(0.76, 0.74, 0.7), 0.5))
	prop(Vector3(4.6, 0.45, 1.1), Vector3(bx + 4.0, 9.02, -17.1), mat(Color(0.72, 0.7, 0.66), 0.5))
	for dl in [-1.0, 1.0]:
		prop(Vector3(1.35, 3.55, 0.14), Vector3(bx + 4.0 + dl * 1.95, 1.92, -15.55), walnut)
		prop(Vector3(0.12, 0.5, 0.12), Vector3(bx + 4.0 + dl * 1.45, 1.65, -15.45), brass)
		prop(Vector3(0.8, 0.28, 0.4), Vector3(bx + 4.0 + dl * 1.95, 2.3, -15.44), mat(Color(0.2, 0.13, 0.08), 0.5))
		prop(Vector3(0.34, 0.5, 0.34), Vector3(bx + 4.0 + dl * 1.5, 3.42, -15.4), lampem)
		wh_light(Vector3(bx + 4.0 + dl * 1.5, 3.4, -15.0), 1.8, 12.0, Color(1.0, 0.78, 0.5))
	for hx in [-10.5, 10.5]:
		prop(Vector3(1.4, 1.05, 2.6), Vector3(bx + 4.0 + hx, 0.52, -18.6), hedge)
	# fountain
	var fx: float = bx + 4.0
	var fz: float = -28.0
	_wh_cyl(2.7, 0.55, Vector3(fx, 0.275, fz), stone)
	_wh_cyl(2.35, 0.1, Vector3(fx, 0.55, fz), water)
	_wh_cyl(0.38, 1.9, Vector3(fx, 1.5, fz), stone)
	_wh_cyl(1.15, 0.18, Vector3(fx, 2.5, fz), stone)
	_wh_cyl(0.95, 0.08, Vector3(fx, 2.6, fz), water)
	_wh_cyl(0.14, 0.7, Vector3(fx, 3.0, fz), stone)
	# drive lamps
	for lz in [-24.5, -34.0, -43.5]:
		for ls in [-3.6, 3.6]:
			prop(Vector3(0.24, 2.3, 0.24), Vector3(fx + ls, 1.15, lz), iron)
			prop(Vector3(0.38, 0.44, 0.38), Vector3(fx + ls, 2.48, lz), lampem)
			wh_light(Vector3(fx + ls, 2.5, lz), 1.4, 11.0, Color(1.0, 0.78, 0.52))
	# estate walls and iron gates
	for ws in [-1.0, 1.0]:
		prop(Vector3(0.6, 2.3, 40.0), Vector3(fx + ws * 13.5, 1.15, -36.0), stone)
		prop(Vector3(13.2, 2.3, 0.6), Vector3(fx + ws * 7.2, 1.15, -52.0), stone)
		prop(Vector3(1.05, 3.4, 1.05), Vector3(fx + ws * 3.1, 1.7, -52.0), stone)
		prop(Vector3(0.4, 0.5, 0.4), Vector3(fx + ws * 3.1, 3.62, -52.0), lampem)
		wh_light(Vector3(fx + ws * 3.1, 3.6, -51.4), 1.6, 12.0, Color(1.0, 0.78, 0.5))
		for gb in range(7):
			var gxo: float = ws * (0.35 + gb * 0.38)
			prop(Vector3(0.07, 2.7, 0.07), Vector3(fx + gxo, 1.35, -52.0), iron)
		prop(Vector3(2.75, 0.09, 0.09), Vector3(fx + ws * 1.65, 1.2, -52.0), iron)
		prop(Vector3(2.75, 0.09, 0.09), Vector3(fx + ws * 1.65, 2.3, -52.0), iron)
	prop(Vector3(3.4, 0.3, 0.3), Vector3(fx, 3.1, -52.0), iron)


func _mk_minimap() -> void:
	mm = Control.new()
	mm.size = Vector2(128, 128)
	mm.mouse_filter = Control.MOUSE_FILTER_STOP
	mm.position = Vector2(get_viewport().get_visible_rect().size.x - 140.0, 12.0)
	hud.add_child(mm)
	mm.draw.connect(_draw_minimap)
	mm.gui_input.connect(_mm_input)

func _mm_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		mm_big = not mm_big
		mm.size = Vector2(360, 360) if mm_big else Vector2(128, 128)
		mm.position = Vector2(get_viewport().get_visible_rect().size.x - (372.0 if mm_big else 140.0), 12.0)
	elif ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed:
		mm_big = not mm_big
		mm.size = Vector2(360, 360) if mm_big else Vector2(128, 128)
		mm.position = Vector2(get_viewport().get_visible_rect().size.x - (372.0 if mm_big else 140.0), 12.0)

func _draw_minimap() -> void:
	var w: float = mm.size.x
	var h: float = mm.size.y
	mm.draw_rect(Rect2(0, 0, w, h), Color(0.055, 0.075, 0.16))
	if player == null:
		return
	var relx: float = player.position.x - 400.0 - 4.0
	var relz: float = player.position.z - 4.0
	var f: int = 1 if player.position.y > 2.2 else 0
	var view: float = 44.0 if mm_big else (38.0 if (absf(relx) > 20.0 or relz > 15.0 or relz < -16.0) else 18.0)
	var cx: float = 0.0 if mm_big else relx
	var cz: float = 0.0 if mm_big else relz
	var k: float = w / view
	var ox: float = w * 0.5
	var oy: float = h * 0.5 + 6.0
	# house footprint and rooms
	mm.draw_rect(Rect2(ox + (-20.0 - cx) * k, oy + (-20.0 - cz) * k, 40.0 * k, 40.0 * k), Color("#e9dfc8"))
	var plan: Array = WH_PLAN0 if f == 0 else WH_PLAN1
	for i in range(5):
		for j in range(5):
			var rx: float = ox + ((-20.0 + i * 8.0) - cx) * k
			var rz: float = oy + ((-20.0 + j * 8.0) - cz) * k
			if not wh_atr(i, j):
				var nm: String = plan[j * 5 + i]
				var col := Color("#c6d0b4")
				if nm.findn("Bed") >= 0:
					col = Color("#d9b7b0")
				elif nm.findn("Bath") >= 0 or nm.findn("Spa") >= 0 or nm.findn("Kitchen") >= 0:
					col = Color("#b4d3d6")
				elif nm.findn("Lounge") >= 0 or nm.findn("Dining") >= 0 or nm.findn("Bar") >= 0:
					col = Color("#e6c795")
				mm.draw_rect(Rect2(rx + 1.0, rz + 1.0, 8.0 * k - 2.0, 8.0 * k - 2.0), col)
				# doorway ticks on shared edges with other real rooms
				for d in [[1, 0], [0, 1]]:
					var ni: int = i + int(d[0])
					var nj: int = j + int(d[1])
					if ni < 5 and nj < 5 and not wh_atr(ni, nj):
						var mx: float = rx + (8.0 * k)
						var mz: float = rz + (8.0 * k)
						if int(d[0]) == 1:
							mm.draw_rect(Rect2(mx - 1.5, rz + 4.0 * k - 5.0, 3.0, 10.0), Color("#c9962f"))
						else:
							mm.draw_rect(Rect2(rx + 4.0 * k - 5.0, mz - 1.5, 10.0, 3.0), Color("#c9962f"))
			elif f == 1:
				mm.draw_rect(Rect2(rx + 1.0, rz + 1.0, 8.0 * k - 2.0, 8.0 * k - 2.0), Color("#6d6558"))
	# outer wall
	mm.draw_rect(Rect2(ox + (-20.0 - cx) * k, oy + (-20.0 - cz) * k, 40.0 * k, 40.0 * k), Color("#1d1a17"), false, 2.0)
	# stair (web coords -2..2 x, -10..-2 z) red runner blocks
	for si in range(8):
		mm.draw_rect(Rect2(ox + (-2.0 - cx) * k, oy + ((-10.0 + si) - cz) * k, 4.0 * k, k * 0.62), Color("#7a2430"))
	# player arrow rotated with facing
	var fx: float = -sin(yaw)
	var fz: float = -cos(yaw)
	var ppx: float = ox + (relx - cx) * k
	var ppz: float = oy + (relz - cz) * k
	var sz: float = 11.0 if not mm_big else 16.0
	var tip := Vector2(ppx + fx * sz, ppz + fz * sz)
	var bl := Vector2(ppx - fx * sz * 0.55 - fz * sz * 0.62, ppz - fz * sz * 0.55 + fx * sz * 0.62)
	var br := Vector2(ppx - fx * sz * 0.55 + fz * sz * 0.62, ppz - fz * sz * 0.55 - fx * sz * 0.62)
	var bc := Vector2(ppx - fx * sz * 0.2, ppz - fz * sz * 0.2)
	mm.draw_colored_polygon(PackedVector2Array([tip, br, bc, bl]), Color("#1668ff"))
	mm.draw_polyline(PackedVector2Array([tip, br, bc, bl, tip]), Color(1, 1, 1), 1.6)
	# header label
	var font: Font = ThemeDB.fallback_font
	mm.draw_rect(Rect2(0, 0, w, 16), Color(0, 0, 0, 0.75))
	mm.draw_string(font, Vector2(5, 12), ("Upstairs" if f == 1 else "Ground floor"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1))
