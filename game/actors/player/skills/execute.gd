class_name Execute
extends Skill


const PICK_RANGE := 96.0
const WINDUP := 0.14
const STRIKE := 0.06
const TOTAL := 0.4
const MAX_LUNGE := 96.0
const QUAKE_RANGE := 2.5 * 32.0
const QUAKE_STUN := 1.5

var _dir := Vector2.RIGHT
var _target: Actor = null
var _lunge := Vector2.ZERO


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cooldown = SkillDefs.value(id, "cd", 1)


func is_prey(t: Actor) -> bool:
	return t != null and not t.dead and (t.is_stunned() or t.life <= t.max_life * val("low") / 100.0)


func aims_by_drag() -> bool:
	return true


func aim_shape(aim_vec: Variant) -> Dictionary:
	var dd := drag_dir(aim_vec)
	return shape_cone(dd, float(player.weapon["reach"]) + PICK_RANGE, 0.6) if dd != Vector2.ZERO else {}


func _pick(dir := Vector2.ZERO) -> Actor:
	var reach: float = player.weapon["reach"]
	var best: Actor = null
	var best_d := INF
	var pool: Array = player.combat.in_cone(player.global_position, dir, reach + PICK_RANGE, 0.6) if dir != Vector2.ZERO\
	else player.combat.in_circle(player.global_position, reach + PICK_RANGE)
	for t in pool:
		if not is_prey(t):
			continue
		var d := player.global_position.distance_to(t.global_position)
		if d < best_d:
			best = t
			best_d = d
	if best != null:
		return best
	return target_in_dir(dir, reach + PICK_RANGE) if dir != Vector2.ZERO else player.current_target(reach + PICK_RANGE)


func _begin(aim_vec: Variant) -> void:
	var reach: float = player.weapon["reach"]
	var dd := drag_dir(aim_vec)
	_target = _pick(dd)
	_dir = dd if dd != Vector2.ZERO else player.aim_dir()
	var dist := 6.0
	if _target != null:
		var to := _target.global_position - player.global_position
		if to.length() > 0.5:
			_dir = to.normalized()
		dist = clampf(to.length() - reach * 0.6, 0.0, MAX_LUNGE)
	player.set_facing(_dir.x)
	_lunge = _dir * dist / STRIKE
	player.rig.play([[WINDUP, -175.0, Vector2(-2, -3)], [WINDUP + STRIKE, 75.0, Vector2(3, 3)]])
	player.anim.pose_lean = -2.0
	player.anim.pose_stretch = 2.0
	player.set_pose(&"raise")
	if is_prey(_target):
		FxArt.execute_mark(player.combat.feedback, player, _target)


func _update(_delta: float) -> void:
	move_velocity = Vector2.ZERO
	if not recovering and time >= WINDUP:
		move_velocity = _lunge
		if time >= WINDUP + STRIKE:
			recovering = true
			move_velocity = Vector2.ZERO
			player.anim.pose_lean = 0.0
			player.anim.pose_stretch = 0.0
			player.anim.kick(3.0, -3.0)
			player.set_pose(&"chop", 0.25)
			_strike()
	if time >= TOTAL:
		finish()


func _strike() -> void:
	var reach: float = player.weapon["reach"]
	player.combat.smash_cone(player.global_position, _dir, reach + 6.0, 0.7)
	var hit: Actor = null
	if _target != null and is_instance_valid(_target) and not _target.dead\
	and player.global_position.distance_to(_target.global_position) <= reach + _target.radius + 8.0:
		hit = _target
	else:
		var best := INF
		for t in player.combat.in_cone(player.global_position, _dir, reach + 6.0, 0.7):
			var d := player.global_position.distance_to(t.global_position)
			if d < best:
				best = d
				hit = t
	if hit == null:
		player.combat.feedback.play(&"swing_heavy")
		FxArt.slash(player.combat.feedback, player.global_position + Vector2(0, -10), _dir, true)
		return
	var prey := is_prey(hit)
	var mult := val("dmg") / 100.0 * (val("mult") if prey else 1.0)
	player.deal_damage(hit, mult, 8.0, _dir, 60.0 if prey else 20.0)
	if prey:
		FxArt.slash(player.combat.feedback, player.global_position + Vector2(0, -10), _dir, true, true)
		FxArt.execute(player.combat.feedback, hit, _dir, hit.dead)
		player.combat.feedback.hit_stop(stop_frames(4))
		player.combat.feedback.shake(0.75)
	else:
		player.combat.feedback.play(&"swing_heavy")
		FxArt.slash(player.combat.feedback, player.global_position + Vector2(0, -10), _dir, true, true)
		FxArt.melee_hit(player.combat.feedback, hit, _dir, true, "rage")
		player.combat.feedback.hit_stop(stop_frames(2))
	player.combat.feedback.kick(_dir, 4.0)
	if hit.dead:
		cd_left = 0.0
		player.gain_resource(val("rage"))
		trigger(&"executed", hit.global_position)


func _quake(at: Vector2) -> void:
	FxArt.ground_smash(player.combat.feedback, at, QUAKE_RANGE * 0.7, false)
	player.combat.feedback.play(&"enemy_slam", -4.0, 0.08)
	player.combat.feedback.shake(0.45)
	for e in player.combat.in_circle(at, QUAKE_RANGE):
		if e.dead:
			continue
		e.knockback(e.global_position - at, 10.0)
		if not e.heavy():
			e.stun(QUAKE_STUN)
			FxArt.bits(player.combat.feedback, e.center() + Vector2(0, - e.body_height * 0.5), "phys", "spark", 3, Vector2(60.0, 140.0), Vector2(0.12, 0.25), 0.0, 1.2, - PI / 2.0)


func register_effects(rules: Triggers) -> void:
	rules.register(&"executed", "execute_quake", player.effect_level, _quake.unbind(2))
