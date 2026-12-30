class_name Thunderstorm
extends Spell


var cloud: StormCloud = null


func _windup(_aim_vec: Variant) -> void:
	var ct := cast_time()
	player.rig.play([[ct, -170.0, Vector2(0, -4)], [ct + 0.08, -160.0, Vector2(0, -3)]])
	player.anim.pose_stretch = 2.0
	player.set_pose(&"raise")


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(val("range") * TILE * (STAR_RANGE if player.effect_level("storm_jump") >= StatBlock.FULL else (STAR_RANGE_WEAK if player.has_effect("storm_jump") else 1.0)))


func _release(_aim_vec: Variant) -> void:
	player.combat.feedback.play(&"thunder_strike", -6.0, 0.1)
	if is_instance_valid(cloud) and not cloud.is_queued_for_deletion():
		cloud.left = dur()
		return
	cloud = StormCloud.new()
	cloud.skill = self
	cloud.left = dur()
	player.combat.add_air(cloud, player.global_position)


func time_left() -> float:
	return cloud.left if is_instance_valid(cloud) and not cloud.is_queued_for_deletion() else 0.0


func strike(e: Actor) -> void:
	var was_shocked := e is Monster and (e as Monster).shock_left > 0.0
	hit(e, dmg())
	if not e.dead and e is Monster:
		(e as Monster).shock(val("shock"))
	if was_shocked:
		trigger(&"storm_shocked", e)


const STAR_RANGE := 1.3
const STAR_RANGE_WEAK := 1.15
const STAR_JUMP := 3.0 * 32.0
const STAR_MULT := 0.6


func _star_jump(from: Actor) -> void:
	var at := from.global_position
	var best: Actor = null
	var best_d := STAR_JUMP
	for o in player.combat.in_circle(at, STAR_JUMP):
		if o == from or o.dead or not player.combat.awake(o):
			continue
		var d := at.distance_to(o.global_position)
		if d < best_d:
			best = o
			best_d = d
	if best == null:
		return
	FxBolt.link(player.combat.feedback, from, Vector2(0, - from.body_height * 0.5), best, 0.18)
	FxArt.zaps(player.combat.feedback, best.center(), "light", 2, 6.0)
	hit(best, dmg() * STAR_MULT)
	if not best.dead and best is Monster:
		(best as Monster).shock(val("shock"))


func _jump(e: Actor, _amount: float, rank: int) -> void:
	if rank >= StatBlock.FULL:
		_star_jump(e)


func register_effects(rules: Triggers) -> void:
	rules.register(&"storm_shocked", "storm_jump", player.effect_level, _jump)
