extends Node3D

var paused := false
var yaw := 0.0
var pitch := 0.0
var player: CharacterBody3D
var cam: Camera3D
var torch: SpotLight3D
var torch_on := true
var vel := Vector3.ZERO
var moth: Node3D
var wing_pivots := []
var glow_light: OmniLight3D
var t := 0.0
var touch_joy := Vector2.ZERO
var joy_origin := Vector2.ZERO
var joy_id := -1
var look_id := -1
var look_last := Vector2.ZERO
var pause_dim: ColorRect
var hint_label: Label

const SPEED := 4.2
const SPRINT := 6.6

func _ready() -> void:
	_build_world()
	_build_player()
	_build_moth()
	_build_ui()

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
	env.background_color = Color(0.015, 0.015, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.25, 0.27, 0.4)
	env.ambient_light_energy = 0.28
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.12
	env.fog_enabled = true
	env.fog_light_color = Color(0.04, 0.04, 0.08)
	env.fog_density = 0.028
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var floor_m := mat(Color(0.31, 0.22, 0.15), 0.72)
	var wall_m := mat(Color(0.62, 0.56, 0.45), 0.94)
	solid(Vector3(20, 0.3, 20), Vector3(0, -0.15, 0), floor_m)
	solid(Vector3(20, 0.3, 20), Vector3(0, 3.75, 0), wall_m)
	solid(Vector3(20, 3.9, 0.3), Vector3(0, 1.8, -10), wall_m)
	solid(Vector3(20, 3.9, 0.3), Vector3(0, 1.8, 10), wall_m)
	solid(Vector3(0.3, 3.9, 20), Vector3(-10, 1.8, 0), wall_m)
	solid(Vector3(0.3, 3.9, 20), Vector3(10, 1.8, 0), wall_m)

	var lamp_m := mat(Color(1.0, 0.9, 0.7), 0.5, 0.0, Color(1.0, 0.72, 0.38), 3.2)
	for lp in [Vector3(3.5, 2.9, -3.0), Vector3(-4.0, 2.9, 4.5)]:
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
		ol.light_energy = 3.4
		ol.omni_range = 12.0
		ol.omni_attenuation = 1.4
		ol.shadow_enabled = true
		add_child(ol)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 0.2, 6.0)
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
	cam.fov = 72.0
	cam.current = true
	player.add_child(cam)
	torch = SpotLight3D.new()
	torch.position = Vector3(0.18, -0.12, 0.05)
	torch.light_color = Color(1.0, 0.94, 0.82)
	torch.light_energy = 6.0
	torch.spot_range = 24.0
	torch.spot_angle = 27.0
	torch.spot_attenuation = 1.1
	torch.shadow_enabled = true
	cam.add_child(torch)

func _build_moth() -> void:
	moth = Node3D.new()
	moth.position = Vector3(0, 1.8, -6.0)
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
	glow_light.omni_range = 6.0
	moth.add_child(glow_light)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)

	pause_dim = ColorRect.new()
	pause_dim.color = Color(0.02, 0.01, 0.03, 0.8)
	pause_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_dim.visible = false
	layer.add_child(pause_dim)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	pause_dim.add_child(box)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color(0.95, 0.9, 0.77))
	box.add_child(title)

	var resume := Button.new()
	resume.text = "RESUME"
	resume.custom_minimum_size = Vector2(340, 68)
	resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume.add_theme_font_size_override("font_size", 24)
	resume.pressed.connect(_toggle_pause)
	box.add_child(resume)

	var quit := Button.new()
	quit.text = "QUIT"
	quit.custom_minimum_size = Vector2(340, 68)
	quit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quit.add_theme_font_size_override("font_size", 24)
	quit.pressed.connect(func() -> void: get_tree().quit())
	box.add_child(quit)

	hint_label = Label.new()
	hint_label.text = "WASD move · Shift run · F torch · Esc pause      Touch: left half joystick, right half look      Gamepad: left stick move, right stick look, Start pause"
	hint_label.modulate = Color(1, 1, 1, 0.55)
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.offset_top = -34
	layer.add_child(hint_label)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.0022
		pitch -= event.relative.y * 0.0022
		pitch = clamp(pitch, -1.25, 1.25)
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not paused:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_toggle_pause()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F:
		_toggle_torch()
	elif event is InputEventScreenTouch:
		var vp: Vector2 = get_viewport().get_visible_rect().size
		if event.pressed:
			if event.position.x < vp.x * 0.5 and joy_id < 0:
				joy_id = event.index
				joy_origin = event.position
				touch_joy = Vector2.ZERO
			elif look_id < 0:
				look_id = event.index
				look_last = event.position
		else:
			if event.index == joy_id:
				joy_id = -1
				touch_joy = Vector2.ZERO
			elif event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == joy_id:
			var d := (event.position - joy_origin) / 64.0
			ttouch_joy = d.limit_length(1.0)
			touch_joy = d.limit_length(1.0)
		elif event.index == look_id:
			var dd := event.position - look_last
			look_last = event.position
			yaw -= dd.x * 0.005
			pitch = clamp(pitch - dd.y * 0.005, -1.25, 1.25)

func _toggle_torch() -> void:
	torch_on = not torch_on
	torch.visible = torch_on

func _toggle_pause() -> void:
	paused = not paused
	pause_dim.visible = paused
	if paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if Input.is_joy_button_pressed(0, JOY_BUTTON_START):
		if not _start_latched:
			_start_latched = true
			_toggle_pause()
	else:
		_start_latched = false
	if paused or moth == null:
		return
	t += delta
	var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if abs(rx) > 0.15:
		yaw -= rx * 2.4 * delta
	if abs(ry) > 0.15:
		pitch = clamp(pitch - ry * 1.8 * delta, -1.25, 1.25)
	for wp in wing_pivots:
		var pv: Node3D = wp[0]
		var s: int = wp[1]
		pv.rotation.y = float(s) * (0.45 + sin(t * 6.0) * 0.55)
	var target := player.global_position + Vector3(0, 1.5, 0)
	var to_p := target - moth.position
	var dist := to_p.length()
	if dist > 1.3:
		moth.position += to_p.normalized() * min(1.9, dist) * delta
	moth.position.y += sin(t * 2.3) * 0.004
	if dist > 0.05:
		moth.look_at(target, Vector3.UP)
	glow_light.light_energy = 0.8 + sin(t * 4.0) * 0.25

func _physics_process(delta: float) -> void:
	if paused:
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
	if Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK):
		spd = SPRINT
	vel.x = dir.x * spd
	vel.z = dir.z * spd
	if not player.is_on_floor():
		vel.y -= 9.8 * delta
	else:
		vel.y = 0.0
	player.velocity = vel
	player.move_and_slide()

var _start_latched := false
