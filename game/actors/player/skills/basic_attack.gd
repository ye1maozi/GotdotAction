class_name BasicAttack
extends Skill


const RAGE_GAIN := 8.0
const HALF_ANGLE := 1.13
const KNOCKBACK := 6.0

var _interval := 0.5
var _hit_at := 0.2
var _dir := Vector2.RIGHT


func _begin(aim_vec: Variant) -> void:
	_interval = float(player.weapon["interval"]) / maxf(player.attack_speed_factor(), 0.1)
	var windup := _interval * 0.35
	_hit_at = windup + _interval * 0.12
	_dir = aim_direction(aim_vec)
	player.set_facing(_dir.x)
	var raised := -165.0 if player.weapon["two_handed"] else -150.0
	player.rig.play([[windup, raised, Vector2(-2, -1)], [_hit_at, 40.0, Vector2(2, 1)]])
	player.anim.pose_lean = -1.0
	player.anim.pose_stretch = 1.0
	player.set_pose(&"windup")


func full_time() -> float:
	return _interval


func aim_shape(aim_vec: Variant) -> Dictionary:
	if aim_vec is Vector2 and (aim_vec as Vector2).length() > 0.1:
		return shape_cone(aim_direction(aim_vec), float(player.weapon["reach"]), HALF_ANGLE)
	return {}


func _update(_delta: float) -> void:
	if not recovering and time >= _hit_at:
		recovering = true
		player.anim.pose_lean = 0.0
		player.anim.pose_stretch = 0.0
		player.anim.kick(2.0, -1.0)
		player.set_pose(&"strike", 0.14)
		_strike()
	if time >= _interval:
		finish()


func _strike() -> void:
	var reach: float = player.weapon["reach"]
	var heavy: bool = player.weapon["two_handed"]
	player.combat.feedback.play(&"swing_heavy" if heavy else &"swing_light", 0.0, 0.12)
	FxArt.slash(player.combat.feedback, player.global_position + Vector2(0, -10), _dir, heavy, player.enraged())
	var targets := player.combat.in_cone(player.global_position, _dir, reach, HALF_ANGLE)
	player.combat.smash_cone(player.global_position, _dir, reach, HALF_ANGLE)
	if targets.is_empty():
		return
	for t in targets:
		player.deal_damage(t, 1.0, KNOCKBACK, Vector2.ZERO, 40.0 if heavy else 0.0)
		FxArt.melee_hit(player.combat.feedback, t, _dir, false, "rage" if player.enraged() else "phys")
	player.gain_resource(RAGE_GAIN)
	player.sword_swing(targets, 1.0, _dir)
	player.combat.feedback.hit_stop(stop_frames(1 if heavy else 0))
	player.combat.feedback.kick(_dir, 3.0 if heavy else 2.0)
	if heavy:
		player.combat.feedback.shake(0.2)
