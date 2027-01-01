extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_d: float) -> void:
	var cur := get_tree().current_scene
	if cur == null:
		return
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
