class_name DemonDarkness


const DARK := Color(0.05, 0.04, 0.06)
const PLAYER_ENERGY := 0.18
const PLAYER_RADIUS := 56.0


static func begin(player: Node, seconds := 0.8) -> Color:
	var ctx := Combat.of(player) if is_instance_valid(player) else null
	var lighting := ctx.lighting if ctx != null else null
	var old := Color.WHITE
	if lighting != null and lighting.enabled:
		old = lighting.ambient
		lighting.fade_to(DARK, seconds)
	for l: LightSource in _player_lights(player):
		if not l.has_meta(&"dark_keep"):
			l.set_meta(&"dark_keep", Vector2(l.radius, l.energy))
		var tw: Tween = l.create_tween().set_parallel()
		tw.tween_property(l, "energy", PLAYER_ENERGY, seconds)
		tw.tween_property(l, "radius", PLAYER_RADIUS, seconds)
	return old


static func end(player: Node, ambient: Color, seconds := 1.2) -> void:
	var ctx := Combat.of(player) if is_instance_valid(player) else null
	var lighting := ctx.lighting if ctx != null else null
	if lighting != null and lighting.is_inside_tree():
		lighting.fade_to(ambient, seconds)
	for l: LightSource in _player_lights(player):
		if not l.has_meta(&"dark_keep"):
			continue
		var keep: Vector2 = l.get_meta(&"dark_keep")
		l.remove_meta(&"dark_keep")
		if not l.is_inside_tree():
			l.radius = keep.x
			l.energy = keep.y
			continue
		var tw: Tween = l.create_tween().set_parallel()
		tw.tween_property(l, "radius", keep.x, seconds)
		tw.tween_property(l, "energy", keep.y, seconds)


static func _player_lights(player: Node) -> Array:
	var out: Array = []
	if player == null or not is_instance_valid(player):
		return out
	for c in player.get_children():
		if c is LightSource:
			out.append(c)
	return out
