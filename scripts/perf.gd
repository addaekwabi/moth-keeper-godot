extends Node

var voice_owner: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_d: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
	_audio_gate(cur)
	if not ("lamps" in cur and "chapter" in cur and "player" in cur):
		return
	if cur.player == null:
		return
	var ch: int = int(cur.chapter)
	var ppos: Vector3 = cur.player.global_position
	var best: Node = null
	var bd := 99999.0
	for e in cur.lamps:
		var ol = e[0]
		if not is_instance_valid(ol):
			continue
		var idx: int = int(e[3])
		var on: bool = idx == ch
		if (ol as Node3D).visible != on:
			(ol as Node3D).visible = on
		if on:
			var d: float = (ol as Node3D).position.distance_to(ppos)
			if d < bd:
				bd = d
				best = ol
	for e in cur.lamps:
		var ol2 = e[0]
		if is_instance_valid(ol2):
			var want: bool = (ol2 == best)
			if (ol2 as OmniLight3D).shadow_enabled != want:
				(ol2 as OmniLight3D).shadow_enabled = want

func _audio_gate(cur: Node) -> void:
	var main_v: AudioStreamPlayer = cur.voice if "voice" in cur else null
	var a := get_node_or_null("/root/Arms")
	var vk: AudioStreamPlayer = null
	var ve: AudioStreamPlayer = null
	if a != null:
		vk = a.get("vk")
		ve = a.get("ve")
	var list: Array = []
	if main_v != null:
		list.append(main_v)
	if vk != null:
		list.append(vk)
	if ve != null:
		list.append(ve)
	var playing: AudioStreamPlayer = null
	for p in list:
		var pl: AudioStreamPlayer = p
		if pl.stream != null and pl.playing:
			if playing == null:
				playing = pl
			else:
				pl.stop()
