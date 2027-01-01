extends Node3D

var state := "menu"
var yaw := 0.0
var pitch := 0.0
var t := 0.0
var hp := 100.0
var stamina := 100.0
var sprinting := false
var crouching := false
var torch_on := true
var battery := 100.0
var books := 0
var books_needed := 3
var hit_cd := 0.0
var flee_t := 0.0
var hurt_t := 0.0
var msg_t := 0.0
var moth_state := "idle"
var exit_open := false

var player: CharacterBody3D
var cam: Camera3D
var torch: SpotLight3D
var moth: Node3D
var wing_pivots: Array = []
var glow_light: OmniLight3D
var book_nodes: Array = []
var exit_pos := Vector3(0.0, 0.0, -12.6)
var exit_light: OmniLight3D
var exit_mat: StandardMaterial3D

var touch_joy := Vector2.ZERO
var joy_origin := Vector2.ZERO
var joy_id := -1
var look_id := -1
var look_last := Vector2.ZERO
var _start_latched := false

var hud: CanvasLayer
var hp_fill: ColorRect
var stamina_fill: ColorRect
var obj_label: Label
var msg_label: Label
var red: ColorRect
var menu_layer: CanvasLayer
var pause_layer: CanvasLayer
var end_layer: CanvasLayer
var end_title: Label
var play_btn: Button

const SPEED := 4.0
const SPRINT_SPEED := 6.4
const CROUCH_SPEED := 2.2

func _ready() -> void:
	_build_world()
	_build_player()
	_build_moth()
	_build_books()
	_build_exit()
	_build_ui()
	_show_menu()

func mat(col: Color, rough := 0.85, metal := 0.0, emit := Color(0, 0, 0), emit_e := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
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

func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.01, 0.02)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.2, 0.22, 0.34)
	env.ambient_light_energy = 0.22
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.12
	env.fog_enabled = true
	env.fog_light_color = Color(0.03, 0.03, 0.06)
	env.fog_density = 0.03
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var floor_m := mat(Color(0.3, 0.21, 0.14), 0.7)
	var wall_m := mat(Color(0.55, 0.5, 0.4), 0.95)
	var wood_m := mat(Color(0.22, 0.14, 0.09), 0.8)
	solid(Vector3(28, 0.3, 28), Vector3(0, -0.15, 0), floor_m)
	solid(Vector3(28, 0.3, 28), Vector3(0, 3.95, 0), wall_m)
	solid(Vector3(28, 4.1, 0.4), Vector3(0, 1.9, -14), wall_m)
	solid(Vector3(28, 4.1, 0.4), Vector3(0, 1.9, 14), wall_m)
	solid(Vector3(0.4, 4.1, 28), Vector3(-14, 1.9, 0), wall_m)
	solid(Vector3(0.4, 4.1, 28), Vector3(14, 1.9, 0), wall_m)
	# interior partitions: library shelves and walls
	solid(Vector3(0.4, 3.2, 12), Vector3(-6, 1.6, -4), wall_m)
	solid(Vector3(0.4, 3.2, 9), Vector3(6, 1.6, 5), wall_m)
	solid(Vector3(10, 3.2, 0.4), Vector3(-9, 1.6, 6), wall_m)
	solid(Vector3(8, 3.2, 0.4), Vector3(10, 1.6, -3), wall_m)
	solid(Vector3(1.4, 2.6, 1.4), Vector3(-8, 1.3, -9), wood_m)
	solid(Vector3(1.4, 2.6, 1.4), Vector3(9, 1.3, 9), wood_m)
	solid(Vector3(1.4, 2.6, 1.4), Vector3(-2, 1.3, 5), wood_m)
	solid(Vector3(3.0, 1.0, 1.2), Vector3(3, 0.5, -8), wood_m)

	var lamp_m := mat(Color(1.0, 0.9, 0.7), 0.5, 0.0, Color(1.0, 0.72, 0.38), 3.0)
	for lp in [Vector3(-9, 3.0, -8), Vector3(9, 3.0, 0), Vector3(-3, 3.0, 9), Vector3(10, 3.0, 10)]:
		var bulb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.09
		sm.height = 0.18
		bulb.mesh = sm
		bulb.material_override = lamp_m
		bulb.position = lp
		add_child(bulb)
		var ol := OmniLight3D.new()
		ol.position = lp + Vector3(0, -0.15, 0)
		ol.light_color = Color(1.0, 0.78, 0.5)
		ol.light_energy = 2.6
		ol.omni_range = 13.0
		ol.omni_attenuation = 1.5
		ol.shadow_enabled = true
		add_child(ol)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 0.2, 11.0)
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
	torch.position = Vector3(0.18, -0.12, 0.05)
	torch.light_color = Color(1.0, 0.94, 0.82)
	torch.light_energy = 6.0
	torch.spot_range = 24.0
	torch.spot_angle = 26.0
	torch.spot_attenuation = 1.1
	torch.shadow_enabled = true
	cam.add_child(torch)

func _build_moth() -> void:
	moth = Node3D.new()
	moth.position = Vector3(-9, 2.0, -8)
	add_child(moth)
	var body_m := mat(Color(0.86, 0.83, 0.74), 0.85, 0.0, Color(0.4, 0.36, 0.28), 0.35)
	var body := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.22
	sph.height = 1.3
	body.mesh = sph
	body.material_override = body_m
	moth.add_child(body)
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.17
	hs.height = 0.34
	head.mesh = hs
	head.material_override = body_m
	head.position = Vector3(0, 0.72, 0.05)
	moth.add_child(head)
	var eye_m := mat(Color(1.0, 0.65, 0.2), 0.4, 0.0, Color(1.0, 0.62, 0.2), 4.5)
	for s in [-1, 1]:
		var eye := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.035
		es.height = 0.07
		eye.mesh = es
		eye.material_override = eye_m
		eye.position = Vector3(s * 0.07, 0.74, 0.19)
		moth.add_child(eye)
	var wing_m := mat(Color(0.78, 0.73, 0.62), 0.9, 0.0, Color(0.3, 0.25, 0.18), 0.5)
	wing_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for s in [-1, 1]:
		var pv := Node3D.new()
		pv.position = Vector3(0, 0.3, 0)
		moth.add_child(pv)
		wing_pivots.append([pv, s])
		for k in [0, 1]:
			var w := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(1.15 - k * 0.35, 0.85 - k * 0.25)
			w.mesh = pm
			w.material_override = wing_m
			w.rotation_degrees = Vector3(-90, 0, 0)
			w.position = Vector3(s * (0.55 - k * 0.18), -k * 0.42, 0)
			pv.add_child(w)
	glow_light = OmniLight3D.new()
	glow_light.light_color = Color(0.75, 0.65, 1.0)
	glow_light.light_energy = 0.9
	glow_light.omni_range = 6.5
	moth.add_child(glow_light)

func _build_books() -> void:
	var book_m := mat(Color(0.7, 0.5, 0.25), 0.7, 0.0, Color(1.0, 0.7, 0.3), 2.2)
	var spots := [Vector3(-10, 0.9, -10), Vector3(10, 0.9, 9), Vector3(-9, 0.9, 9)]
	for sp in spots:
		var holder := Node3D.new()
		holder.position = sp
		add_child(holder)
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.28, 0.36, 0.08)
		b.mesh = bm
		b.material_override = book_m
		holder.add_child(b)
		var gl := OmniLight3D.new()
		gl.light_color = Color(1.0, 0.7, 0.35)
		gl.light_energy = 1.4
		gl.omni_range = 3.2
		holder.add_child(gl)
		book_nodes.append(holder)

func _build_exit() -> void:
	exit_mat = mat(Color(0.3, 0.45, 0.3), 0.6, 0.0, Color(0.2, 0.9, 0.35), 0.0)
	var door := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(2.2, 3.2, 0.25)
	door.mesh = dm
	door.material_override = exit_mat
	door.position = Vector3(exit_pos.x, 1.6, exit_pos.z)
	add_child(door)
	exit_light = OmniLight3D.new()
	exit_light.position = Vector3(exit_pos.x, 2.2, exit_pos.z + 0.8)
	exit_light.light_color = Color(0.3, 1.0, 0.45)
	exit_light.light_energy = 0.4
	exit_light.omni_range = 5.0
	add_child(exit_light)

func _build_ui() -> void:
	hud = CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var hp_bg := ColorRect.new()
	hp_bg.color = Color(0.05, 0.05, 0.08, 0.75)
	hp_bg.position = Vector2(18, 18)
	hp_bg.size = Vector2(228, 20)
	hud.add_child(hp_bg)
	hp_fill = ColorRect.new()
	hp_fill.color = Color(0.82, 0.16, 0.2, 1.0)
	hp_fill.position = Vector2(21, 21)
	hp_fill.size = Vector2(222, 14)
	hud.add_child(hp_fill)
	var st_bg := ColorRect.new()
	st_bg.color = Color(0.05, 0.05, 0.08, 0.75)
	st_bg.position = Vector2(18, 44)
	st_bg.size = Vector2(228, 12)
	hud.add_child(st_bg)
	stamina_fill = ColorRect.new()
	stamina_fill.color = Color(0.95, 0.78, 0.35, 1.0)
	stamina_fill.position = Vector2(21, 47)
	stamina_fill.size = Vector2(222, 6)
	hud.add_child(stamina_fill)

	obj_label = Label.new()
	obj_label.text = "Books 0/3"
	obj_label.position = Vector2(-250, 16)
	obj_label.anchor_left = 1.0
	obj_label.anchor_right = 1.0
	obj_label.offset_left = -250
	obj_label.offset_right = -16
	obj_label.offset_top = 16
	obj_label.offset_bottom = 48
	obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	obj_label.add_theme_font_size_override("font_size", 20)
	obj_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	hud.add_child(obj_label)

	msg_label = Label.new()
	msg_label.text = ""
	msg_label.anchor_left = 0.5
	msg_label.anchor_right = 0.5
	msg_label.anchor_top = 1.0
	msg_label.anchor_bottom = 1.0
	msg_label.offset_left = -300
	msg_label.offset_right = 300
	msg_label.offset_top = -120
	msg_label.offset_bottom = -84
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.add_theme_font_size_override("font_size", 22)
	msg_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.7))
	hud.add_child(msg_label)

	red = ColorRect.new()
	red.color = Color(0.6, 0.02, 0.08, 0.0)
	red.set_anchors_preset(Control.PRESET_FULL_RECT)
	red.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(red)

	# touch action buttons
	var btn_cfg := [
		["TORCH", 1.0, 1.0, -122, -122, -26, -26],
		["RUN", 1.0, 1.0, -122, -218, -26, -126],
		["USE", 1.0, 1.0, -218, -218, -126, -126],
		["II", 1.0, 0.0, -70, 16, -16, 70]
	]
	for bc in btn_cfg:
		var b := Button.new()
		b.text = bc[0]
		b.anchor_left = bc[1]
		b.anchor_top = bc[2]
		b.anchor_right = bc[1]
		b.anchor_bottom = bc[2]
		b.offset_left = bc[3]
		b.offset_top = bc[4]
		b.offset_right = bc[5]
		b.offset_bottom = bc[6]
		b.add_theme_font_size_override("font_size", 16)
		b.focus_mode = Control.FOCUS_NONE
		hud.add_child(b)
		if bc[0] == "TORCH":
			b.pressed.connect(_toggle_torch)
		elif bc[0] == "RUN":
			b.pressed.connect(_toggle_sprint)
		elif bc[0] == "USE":
			b.pressed.connect(_use)
		elif bc[0] == "II":
			b.pressed.connect(_toggle_pause)

	# pause overlay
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
	var pres := Button.new()
	pres.text = "RESUME"
	pres.custom_minimum_size = Vector2(340, 68)
	pres.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pres.add_theme_font_size_override("font_size", 24)
	pres.pressed.connect(_toggle_pause)
	pbox.add_child(pres)
	var pquit := Button.new()
	pquit.text = "QUIT"
	pquit.custom_minimum_size = Vector2(340, 68)
	pquit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pquit.add_theme_font_size_override("font_size", 24)
	pquit.pressed.connect(func() -> void: get_tree().quit())
	pbox.add_child(pquit)

	# end overlay (death or win)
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
	end_title.add_theme_font_size_override("font_size", 60)
	end_title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.77))
	ebox.add_child(end_title)
	var retry := Button.new()
	retry.text = "TRY AGAIN"
	retry.custom_minimum_size = Vector2(340, 68)
	retry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retry.add_theme_font_size_override("font_size", 24)
	retry.pressed.connect(func() -> void: get_tree().reload_current_scene())
	ebox.add_child(retry)

	# main menu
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
	mtitle.add_theme_font_size_override("font_size", 58)
	mtitle.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	mbox.add_child(mtitle)
	var msub := Label.new()
	msub.text = "The Library"
	msub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msub.add_theme_font_size_override("font_size", 22)
	msub.add_theme_color_override("font_color", Color(0.72, 0.6, 0.45))
	mbox.add_child(msub)
	play_btn = Button.new()
	play_btn.text = "PLAY"
	play_btn.custom_minimum_size = Vector2(360, 76)
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_btn.add_theme_font_size_override("font_size", 28)
	play_btn.pressed.connect(_start_game)
	mbox.add_child(play_btn)
	var mquit := Button.new()
	mquit.text = "QUIT"
	mquit.custom_minimum_size = Vector2(360, 64)
	mquit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mquit.add_theme_font_size_override("font_size", 22)
	mquit.pressed.connect(func() -> void: get_tree().quit())
	mbox.add_child(mquit)
	var mhelp := Label.new()
	mhelp.text = "WASD move · Shift run · F torch · E take · Esc pause · gamepad: sticks, A take, X torch, Start pause"
	mhelp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mhelp.add_theme_font_size_override("font_size", 15)
	mhelp.add_theme_color_override("font_color", Color(0.6, 0.58, 0.66))
	mbox.add_child(mhelp)

func _show_menu() -> void:
	state = "menu"
	menu_layer.visible = true
	play_btn.grab_focus()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _start_game() -> void:
	menu_layer.visible = false
	state = "playing"
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _toggle_torch() -> void:
	if battery > 0.0 and state == "playing":
		torch_on = not torch_on
		torch.visible = torch_on

func _toggle_sprint() -> void:
	sprinting = not sprinting

func _use() -> void:
	if state != "playing":
		return
	var best := -1
	var best_d := 2.6
	for i in range(book_nodes.size()):
		var n: Node3D = book_nodes[i]
		var d: float = n.position.distance_to(player.position)
		if d < best_d:
			best_d = d
			best = i
	if best >= 0:
		var bn: Node3D = book_nodes[best]
		bn.queue_free()
		book_nodes.remove_at(best)
		books += 1
		_say("Book taken. " + str(books) + " of " + str(books_needed))
		_update_obj()
		if books >= books_needed:
			exit_open = true
			exit_mat.emission_energy_multiplier = 2.4
			exit_light.light_energy = 2.2
			_say("The front door is open. Get out.")

func _update_obj() -> void:
	if exit_open:
		obj_label.text = "Reach the front door"
	else:
		obj_label.text = "Books " + str(books) + "/" + str(books_needed)

func _say(text: String) -> void:
	msg_label.text = text
	msg_t = 2.6

func _toggle_pause() -> void:
	if state == "playing":
		state = "paused"
		pause_layer.get_meta("dim").visible = true
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif state == "paused":
		state = "playing"
		pause_layer.get_meta("dim").visible = false
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _end_game(won: bool) -> void:
	if state == "dead" or state == "won":
		return
	state = "won" if won else "dead"
	end_title.text = "YOU ESCAPED" if won else "CAUGHT"
	end_layer.get_meta("dim").visible = true
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _damage(amount: float, from: Vector3) -> void:
	hp = max(0.0, hp - amount)
	hurt_t = 0.45
	var push := player.position - from
	push.y = 0.0
	if push.length() > 0.01:
		vel += push.normalized() * 6.0
	if hp <= 0.0:
		_end_game(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and state == "playing":
		yaw -= event.relative.x * 0.0022
		pitch = clamp(pitch - event.relative.y * 0.0022, -1.25, 1.25)
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and state == "playing":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			_toggle_pause()
		elif event.keycode == KEY_F:
			_toggle_torch()
		elif event.keycode == KEY_E:
			_use()
		elif event.keycode == KEY_C:
			crouching = not crouching
	elif event is InputEventScreenTouch:
		if state != "playing":
			return
		var vp: Vector2 = get_viewport().get_visible_rect().size
		var tpos: Vector2 = event.position
		if event.pressed:
			if tpos.x < vp.x * 0.5 and joy_id < 0:
				joy_id = event.index
				joy_origin = tpos
				touch_joy = Vector2.ZERO
			elif look_id < 0:
				look_id = event.index
				look_last = tpos
		else:
			if event.index == joy_id:
				joy_id = -1
				touch_joy = Vector2.ZERO
			elif event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		var dpos: Vector2 = event.position
		if event.index == joy_id:
			var d: Vector2 = (dpos - joy_origin) / 64.0
			touch_joy = d.limit_length(1.0)
		elif event.index == look_id:
			var dd: Vector2 = dpos - look_last
			look_last = dpos
			yaw -= dd.x * 0.005
			pitch = clamp(pitch - dd.y * 0.005, -1.25, 1.25)

var vel := Vector3.ZERO

func _process(delta: float) -> void:
	if Input.is_joy_button_pressed(0, JOY_BUTTON_START):
		if not _start_latched:
			_start_latched = true
			if state == "menu":
				_start_game()
			elif state == "playing" or state == "paused":
				_toggle_pause()
	else:
		_start_latched = false
	if state != "playing":
		return
	t += delta
	# stamina + battery + timers
	var moving := Vector2(vel.x, vel.z).length() > 0.5
	var want_sprint := sprinting or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
	if want_sprint and moving and stamina > 1.0 and not crouching:
		stamina = max(0.0, stamina - 22.0 * delta)
	elif stamina < 100.0:
		stamina = min(100.0, stamina + 12.0 * delta)
	if torch_on:
		battery = max(0.0, battery - 1.5 * delta)
		if battery <= 0.0:
			torch_on = false
			torch.visible = false
			_say("The torch has died.")
	stamina_fill.size.x = 222.0 * stamina / 100.0
	hp_fill.size.x = 222.0 * hp / 100.0
	if hurt_t > 0.0:
		hurt_t -= delta
	red.color.a = clamp(hurt_t * 1.6, 0.0, 0.55)
	if msg_t > 0.0:
		msg_t -= delta
		if msg_t <= 0.0:
			msg_label.text = ""
	# look with gamepad right stick
	var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if abs(rx) > 0.15:
		yaw -= rx * 2.4 * delta
	if abs(ry) > 0.15:
		pitch = clamp(pitch - ry * 1.8 * delta, -1.25, 1.25)
	if Input.is_joy_button_pressed(0, JOY_BUTTON_X):
		if not _x_latched:
			_x_latched = true
			_toggle_torch()
	else:
		_x_latched = false
	if Input.is_joy_button_pressed(0, JOY_BUTTON_A):
		if not _a_latched:
			_a_latched = true
			_use()
	else:
		_a_latched = false
	# prompt when near a book
	if msg_t <= 0.0 and not exit_open:
		var near := false
		for n in book_nodes:
			var n3: Node3D = n
			if n3.position.distance_to(player.position) < 2.6:
				near = true
		msg_label.text = "Press E / USE to take the book" if near else ""
	# wings
	for wp in wing_pivots:
		var pv: Node3D = wp[0]
		var s: int = wp[1]
		pv.rotation.y = float(s) * (0.45 + sin(t * 6.0) * 0.55)
	_moth_ai(delta)

var _x_latched := false
var _a_latched := false

func _moth_ai(delta: float) -> void:
	var target := player.global_position + Vector3(0, 1.3, 0)
	var to_p := target - moth.position
	var dist := to_p.length()
	if dist < 0.01:
		return
	var fwd := -cam.global_transform.basis.z
	var to_moth := (moth.position - cam.global_position).normalized()
	if torch_on and dist > 2.5 and dist < 18.0 and fwd.dot(to_moth) > 0.86:
		flee_t = 3.0
	if flee_t > 0.0:
		flee_t -= delta
		moth_state = "flee"
		moth.position -= to_p.normalized() * 3.2 * delta
		glow_light.light_energy = 0.5
	elif dist < 16.0 and dist > 1.4:
		moth_state = "chase"
		var spd := 2.6 if dist > 5.0 else 3.3
		moth.position += to_p.normalized() * spd * delta
		glow_light.light_energy = 1.3 + sin(t * 5.0) * 0.3
	else:
		moth_state = "idle"
		moth.position.y += sin(t * 1.7) * 0.002
		moth.position.x += cos(t * 0.4) * 0.35 * delta
		moth.position.z += sin(t * 0.3) * 0.35 * delta
		glow_light.light_energy = 0.8
	if dist < 1.9 and hit_cd <= 0.0 and flee_t <= 0.0:
		hit_cd = 2.2
		_damage(25.0, moth.position)
		hurt_t = 0.45
		_say("She touched you!")
	if hit_cd > 0.0:
		hit_cd -= delta
	moth.look_at(target, Vector3.UP)
	# exit check
	if exit_open and player.position.distance_to(exit_pos) < 2.2:
		_end_game(true)

func _physics_process(delta: float) -> void:
	if state != "playing":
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
	ix += touch_joy.x
	iz += touch_joy.y
	player.rotation.y = yaw
	cam.rotation.x = pitch
	var dir := player.transform.basis * Vector3(ix, 0, iz)
	dir.y = 0
	if dir.length() > 1.0:
		dir = dir.normalized()
	var spd := SPEED
	var want_sprint := sprinting or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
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
