class_name Skill
extends "res://framework/combat/timed_skill.gd"

const Triggers = preload("res://framework/combat/effect_triggers.gd")
var player: Player


func register_effects(_rules: Triggers) -> void:
	pass


func trigger(event: StringName, subject: Variant = null, amount := 0.0) -> int:
	return player._triggers.rules.dispatch(event, subject, amount, Player._frame_key())


func _init(p_player: Player, p_id := "") -> void:
	player = p_player
	id = p_id
	var d := SkillDefs.info(id)
	display_name = String(d.get("name", ""))
	short_name = String(d.get("short", ""))
	aim = {"point": Aim.POINT, "direction": Aim.DIRECTION, "hold": Aim.HOLD}.get(d.get("aim", ""), Aim.TAP)


static var _icons := {}


static func icon_for(skill_id: String) -> Texture2D:
	if not _icons.has(skill_id):
		var p := "res://assets/icons/skills/%s.png" % skill_id
		_icons[skill_id] = load(p) if ResourceLoader.exists(p) else null
	return _icons[skill_id]


func icon() -> Texture2D:
	return icon_for(id)


func level() -> int:
	return player.skill_rank(id)


func val(key: String) -> float:
	return SkillDefs.value(id, key, maxi(level(), 1))


func cooldown_factor() -> float:
	return player.cd_mult()


func spend(cost: float) -> void:
	player.spend_resource(cost)


func radius_px(key := "radius") -> float:
	return val(key) * 32.0 * player.area_mult()


func affordable() -> bool:
	if level() <= 0:
		return false
	return player.combat.options.b(&"infinite_rage") or player.resource >= resource_cost * player.cost_mult()


func _reset_pose() -> void:
	player.anim.pose_lean = 0.0
	player.anim.pose_stretch = 0.0
	if player.anim.pose_name != &"hurt":
		player.set_pose(&"")


func stop_frames(extra := 0) -> int:
	return maxi(player.combat.options.i(&"hit_stop_frames") + extra, 0)


func move_mult() -> float:
	return player.combat.feedback.attack_move_melee


func shape_target(range_px: float, r: float, lane_len: float, lane_w := 6.0, aim_vec: Variant = null) -> Dictionary:
	var dd := drag_dir(aim_vec)
	var t := target_in_dir(dd, range_px) if dd != Vector2.ZERO else player.current_target(range_px)
	if t != null:
		return shape_ring(t.global_position, r if r > 0.0 else t.radius + 4.0)
	return shape_lane([dd if dd != Vector2.ZERO else player.aim_dir()], lane_len, lane_w)


func target_in_dir(dir: Vector2, range_px: float, half := 0.6) -> Actor:
	var best: Actor = null
	var best_d := INF
	for e in player.combat.in_cone(player.global_position, dir, range_px, half):
		if e.dead or not e.targetable():
			continue
		var d := player.global_position.distance_to(e.global_position)
		if d < best_d:
			best = e
			best_d = d
	return best


func aim_direction(aim_vec: Variant) -> Vector2:
	if aim_vec is Vector2:
		var v: Vector2 = aim_vec
		if v.length() > 0.1:
			return v.normalized()
	return player.aim_dir()
